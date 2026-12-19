#!/usr/bin/env python3
"""Erzeugt kurze Lernclips (MP4) für alle Videos aus der Datenbank.

Die Seed-Daten enthalten keine echten Video-Dateien. Damit die App trotzdem
eine echte Wiedergabe anbietet, wird für jeden Eintrag ein kurzer thematischer
Clip (Titel, Beschreibung, Kanal, Thema) erzeugt und über die API ausgeliefert.

Voraussetzungen:
  * ffmpeg inkl. libx264 und DejaVu-Schriften
  * laufender MariaDB-Container (bdp_mariadb)

Aufruf:
  python3 scripts/generate-videos.py            # nur fehlende Clips
  python3 scripts/generate-videos.py --force    # alles neu erzeugen
  python3 scripts/generate-videos.py --limit 5  # zum Testen
"""

from __future__ import annotations

import argparse
import subprocess
import sys
import tempfile
import textwrap
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "api" / "media" / "videos"
FONT_BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
FONT_REG = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
DURATION = 6


def db_rows() -> list[tuple[str, str, str, str, str, str]]:
    query = (
        "SELECT v.id, v.titel, COALESCE(v.beschreibung, ''), v.kanal, "
        "COALESCE(v.dauer, ''), t.titel "
        "FROM youtube_videos v JOIN joshua_tree t ON t.id = v.tree_id "
        "WHERE v.url LIKE '/api/media/videos/%' "
        "ORDER BY v.id"
    )
    result = subprocess.run(
        [
            "docker", "exec", "-i", "bdp_mariadb", "mariadb",
            "-u", "root", "-pbildungsprogramm_root", "bildungsprogramm",
            "-N", "-B", "-e", query,
        ],
        capture_output=True,
        text=True,
        check=True,
    )
    rows = []
    for line in result.stdout.splitlines():
        parts = line.split("\t")
        if len(parts) >= 6:
            rows.append(tuple(parts[:6]))  # type: ignore[arg-type]
    return rows


def wrap(text: str, width: int, max_lines: int) -> str:
    lines = textwrap.wrap(text.strip(), width=width) or [""]
    if len(lines) > max_lines:
        lines = lines[:max_lines]
        lines[-1] = lines[-1].rstrip(" .,;:") + " …"
    return "\n".join(lines)


def render(row: tuple[str, str, str, str, str, str], force: bool) -> bool:
    video_id, titel, beschreibung, kanal, dauer, thema = row
    target = OUT_DIR / f"{video_id}.mp4"
    if target.exists() and not force:
        return False

    title_text = wrap(titel, 30, 3)
    desc_text = wrap(beschreibung, 60, 3)
    meta_text = " · ".join(part for part in [kanal, dauer, "Lernclip"] if part)
    label_text = wrap(f"LERNVIDEO · {thema}", 55, 1)

    with tempfile.TemporaryDirectory() as tmp:
        tmp_path = Path(tmp)
        (tmp_path / "title.txt").write_text(title_text, encoding="utf-8")
        (tmp_path / "desc.txt").write_text(desc_text, encoding="utf-8")
        (tmp_path / "meta.txt").write_text(meta_text, encoding="utf-8")
        (tmp_path / "label.txt").write_text(label_text, encoding="utf-8")

        filters = [
            "drawtext=fontfile=%s:textfile=label.txt:fontcolor=0x5eead4:"
            "fontsize=20:x=(w-text_w)/2:y=54" % FONT_REG,
            "drawtext=fontfile=%s:textfile=title.txt:fontcolor=white:"
            "fontsize=44:x=(w-text_w)/2:y=150:line_spacing=14" % FONT_BOLD,
            "drawtext=fontfile=%s:textfile=desc.txt:fontcolor=0xcbd5e1:"
            "fontsize=22:x=(w-text_w)/2:y=330:line_spacing=10" % FONT_REG,
            "drawtext=fontfile=%s:textfile=meta.txt:fontcolor=0x99f6e4:"
            "fontsize=20:x=(w-text_w)/2:y=464" % FONT_REG,
            "fade=t=in:st=0:d=0.6",
            f"fade=t=out:st={DURATION - 0.6}:d=0.6",
            "format=yuv420p",
        ]

        cmd = [
            "ffmpeg", "-y", "-hide_banner", "-loglevel", "error",
            "-f", "lavfi", "-i",
            "gradients=s=960x540:c0=0x0f172a:c1=0x0f766e:x0=0:y0=0:x1=960:y1=540",
            "-f", "lavfi", "-i", "anullsrc=r=44100:cl=stereo",
            "-t", str(DURATION),
            "-vf", ",".join(filters),
            "-c:v", "libx264", "-preset", "veryfast", "-crf", "29",
            "-c:a", "aac", "-b:a", "48k",
            "-movflags", "+faststart", "-shortest",
            str(target),
        ]
        subprocess.run(cmd, cwd=tmp_path, check=True)

    return True


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--force", action="store_true", help="vorhandene Clips überschreiben")
    parser.add_argument("--limit", type=int, default=0, help="nur die ersten N Clips erzeugen")
    args = parser.parse_args()

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    rows = db_rows()
    if args.limit:
        rows = rows[: args.limit]
    print(f"{len(rows)} Video-Einträge gefunden, Ziel: {OUT_DIR}")

    created = 0
    for index, row in enumerate(rows, start=1):
        if render(row, args.force):
            created += 1
        if index % 20 == 0 or index == len(rows):
            print(f"  {index}/{len(rows)} verarbeitet")
    print(f"Fertig: {created} neue Clips.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
