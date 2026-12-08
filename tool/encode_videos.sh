#!/usr/bin/env bash
# Codifica los fotogramas de test/video_capture_test.dart (.scratch/video/<clip>/0001.png…) en
# .scratch/video/<clip>.mp4 (H.264, 60 fps, yuv420p, crf 20, faststart) y .scratch/video/<clip>.gif (respaldo, < 4 MB).
set -euo pipefail
FFMPEG="${FFMPEG:-/opt/homebrew/bin/ffmpeg}"
DIR="${1:-.scratch/video}"
for d in "$DIR"/*/; do
  clip="$(basename "$d")"
  "$FFMPEG" -y -loglevel error -framerate 60 -i "$d/%04d.png" \
    -c:v libx264 -pix_fmt yuv420p -crf 20 -r 60 -movflags +faststart "$DIR/$clip.mp4"
  # GIF en bucle: 24 fps, ancho decreciente hasta que quepa en 4 MB.
  for w in 300 270 240 210 180; do
    "$FFMPEG" -y -loglevel error -framerate 60 -i "$d/%04d.png" \
      -vf "fps=24,scale=$w:-2:flags=lanczos,split[a][b];[a]palettegen=max_colors=128:stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=4" \
      -loop 0 "$DIR/$clip.gif"
    size=$(stat -f%z "$DIR/$clip.gif" 2>/dev/null || stat -c%s "$DIR/$clip.gif")
    [ "$size" -lt 4000000 ] && break
  done
  echo "$clip: mp4 $(stat -f%z "$DIR/$clip.mp4" 2>/dev/null || stat -c%s "$DIR/$clip.mp4") B, gif $size B (ancho $w)"
done
