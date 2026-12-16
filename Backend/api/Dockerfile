FROM node:22-bookworm-slim

WORKDIR /app

# ffmpeg für Video/Thumbnails, LibreOffice/Poppler für Dokument-Vorschauen,
# Chromium-Bibliotheken für HyperFrames/Remotion.
RUN apt-get update && apt-get install -y --no-install-recommends \
        ffmpeg \
        libreoffice-writer \
        libreoffice-calc \
        libreoffice-impress \
        poppler-utils \
        zbar-tools \
        fonts-liberation \
        ca-certificates \
        curl \
        python3 \
        python3-venv \
        fonts-dejavu-core \
        libasound2 \
        libatk-bridge2.0-0 \
        libatk1.0-0 \
        libcairo2 \
        libcups2 \
        libdbus-1-3 \
        libdrm2 \
        libexpat1 \
        libfontconfig1 \
        libgbm1 \
        libglib2.0-0 \
        libnspr4 \
        libnss3 \
        libpango-1.0-0 \
        libpangocairo-1.0-0 \
        libx11-6 \
        libx11-xcb1 \
        libxcb1 \
        libxcomposite1 \
        libxdamage1 \
        libxfixes3 \
        libxkbcommon0 \
        libxrandr2 \
        libxrender1 \
        libxss1 \
    && rm -rf /var/lib/apt/lists/*

# Lokale Sprachausgabe: Piper TTS + deutsches Stimmmodell.
ENV PIPER_DIR=/opt/piper
RUN python3 -m venv "$PIPER_DIR/venv" \
    && "$PIPER_DIR/venv/bin/pip" install --no-cache-dir --upgrade pip \
    && "$PIPER_DIR/venv/bin/pip" install --no-cache-dir piper-tts \
    && mkdir -p "$PIPER_DIR/models" \
    && curl -fsSL --retry 3 -o "$PIPER_DIR/models/de_DE-thorsten-medium.onnx" \
        https://huggingface.co/rhasspy/piper-voices/resolve/main/de/de_DE/thorsten/medium/de_DE-thorsten-medium.onnx \
    && curl -fsSL --retry 3 -o "$PIPER_DIR/models/de_DE-thorsten-medium.onnx.json" \
        https://huggingface.co/rhasspy/piper-voices/resolve/main/de/de_DE/thorsten/medium/de_DE-thorsten-medium.onnx.json \
    && chown -R node:node "$PIPER_DIR"

# Nur Produktions-Abhängigkeiten installieren (inkl. HyperFrames & Remotion).
COPY package*.json ./
RUN npm ci --omit=dev

# Chrome für HyperFrames einmalig in das Image laden.
ENV HYPERFRAMES_CACHE_DIR=/opt/hyperframes
RUN node node_modules/hyperframes/bin/hyperframes.mjs browser ensure \
    && chown -R node:node /opt/hyperframes

COPY src ./src

ENV NODE_ENV=production
ENV API_PORT=4000
ENV MEDIA_DIR=/app/media
ENV HYPERFRAMES_CHROME_SANDBOX=0
ENV PIPER_BIN=/opt/piper/venv/bin/piper
ENV PIPER_MODEL=/opt/piper/models/de_DE-thorsten-medium.onnx

EXPOSE 4000

USER node

CMD ["node", "src/index.js"]
