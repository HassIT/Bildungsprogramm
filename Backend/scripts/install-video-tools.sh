#!/usr/bin/env bash
# =============================================================================
# Bildungsprogramm – Video-Tools installieren
# =============================================================================
# Installiert die Werkzeuge für Erklär-Videos:
#   * ffmpeg (Video/Thumbnails)
#   * HyperFrames (HTML → Video)
#   * Remotion (React-Video-Framework)
#   * Chrome für HyperFrames
#
# Das Docker-Image (api/Dockerfile) enthält diese Werkzeuge bereits. Dieses
# Skript ist für lokale Entwicklungsrechner bzw. Installationen ohne Docker.
#
# Verwendung:
#   ./scripts/install-video-tools.sh
# =============================================================================

set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'
log()  { echo -e "${GREEN}[VIDEO]${NC} $1"; }
warn() { echo -e "${YELLOW}[VIDEO]${NC} $1"; }
err()  { echo -e "${RED}[VIDEO]${NC} $1" >&2; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
API_DIR="$(dirname "$SCRIPT_DIR")/api"

# -----------------------------------------------------------------------------
# 1. ffmpeg
# -----------------------------------------------------------------------------
if command -v ffmpeg >/dev/null 2>&1 && command -v ffprobe >/dev/null 2>&1; then
    log "ffmpeg ist bereits installiert ($(ffmpeg -version 2>/dev/null | head -1 | cut -d' ' -f3))."
else
    log "Installiere ffmpeg ..."
    if command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update
        sudo apt-get install -y ffmpeg
    elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y ffmpeg
    elif command -v pacman >/dev/null 2>&1; then
        sudo pacman -Sy --noconfirm ffmpeg
    else
        err "ffmpeg konnte nicht automatisch installiert werden. Bitte manuell installieren."
        exit 1
    fi
fi

# -----------------------------------------------------------------------------
# 2. Node.js >= 22
# -----------------------------------------------------------------------------
if ! command -v node >/dev/null 2>&1; then
    err "Node.js wurde nicht gefunden. HyperFrames benötigt Node.js >= 22.19."
    exit 1
fi

NODE_MAJOR="$(node -p 'process.versions.node.split(".")[0]')"
if [ "$NODE_MAJOR" -lt 22 ]; then
    err "Node.js $NODE_MAJOR ist zu alt. HyperFrames benötigt Node.js >= 22.19."
    exit 1
fi
log "Node.js $(node -v) gefunden."

# -----------------------------------------------------------------------------
# 3. HyperFrames + Remotion (npm-Abhängigkeiten der API)
# -----------------------------------------------------------------------------
cd "$API_DIR"
if [ -d node_modules/hyperframes ] && [ -d node_modules/remotion ] && [ -d node_modules/@remotion/renderer ]; then
    log "HyperFrames und Remotion sind bereits installiert."
else
    log "Installiere HyperFrames und Remotion ..."
    if [ -f package-lock.json ]; then
        npm ci --omit=dev
    else
        npm install --omit=dev
    fi
fi

# -----------------------------------------------------------------------------
# 4. Piper TTS (lokale Sprachausgabe) + deutsches Stimmmodell
# -----------------------------------------------------------------------------
PIPER_DIR="$API_DIR/.tools/piper-venv"
PIPER_MODEL_DIR="$API_DIR/models/piper"
PIPER_MODEL_FILE="$PIPER_MODEL_DIR/de_DE-thorsten-medium.onnx"

if command -v piper >/dev/null 2>&1 || [ -x "$PIPER_DIR/bin/piper" ]; then
    log "Piper TTS ist bereits installiert."
else
    log "Installiere Piper TTS (lokal) ..."
    if command -v python3 >/dev/null 2>&1; then
        if ! python3 -m venv --help >/dev/null 2>&1; then
            if command -v apt-get >/dev/null 2>&1; then
                sudo apt-get install -y python3-venv
            fi
        fi
        mkdir -p "$API_DIR/.tools"
        python3 -m venv "$PIPER_DIR"
        "$PIPER_DIR/bin/pip" install --upgrade pip >/dev/null
        "$PIPER_DIR/bin/pip" install piper-tts
    else
        warn "python3 fehlt – Piper TTS wird nicht installiert. Videos laufen ohne Sprachtext."
    fi
fi

if [ -f "$PIPER_MODEL_FILE" ]; then
    log "Deutsches Piper-Stimmmodell ist vorhanden."
else
    log "Lade deutsches Piper-Stimmmodell (ca. 61 MB) ..."
    mkdir -p "$PIPER_MODEL_DIR"
    curl -fsSL --retry 3 \
        -o "$PIPER_MODEL_FILE" \
        "https://huggingface.co/rhasspy/piper-voices/resolve/main/de/de_DE/thorsten/medium/de_DE-thorsten-medium.onnx" \
        && curl -fsSL --retry 3 \
        -o "$PIPER_MODEL_FILE.json" \
        "https://huggingface.co/rhasspy/piper-voices/resolve/main/de/de_DE/thorsten/medium/de_DE-thorsten-medium.onnx.json" \
        || warn "Stimmmodell konnte nicht geladen werden. Videos laufen ohne Sprachtext."
fi

# -----------------------------------------------------------------------------
# 5. Chrome für HyperFrames
# -----------------------------------------------------------------------------
log "Stelle Chrome für HyperFrames bereit (einmaliger Download) ..."
node node_modules/hyperframes/bin/hyperframes.mjs browser ensure

log "Video-Tools sind einsatzbereit: ffmpeg, HyperFrames, Remotion, Piper TTS."
