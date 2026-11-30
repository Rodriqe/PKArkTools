#!/usr/bin/env bash
# Intro video, generated offscreen (no windows, no emulator):
#
#   cd apps/pkarktools && flutter test test/intro_video_test.dart --dart-define=INTRO_VIDEO=true
#   tool/make_intro_video.sh
#
# The test renders synthetic-save scenes with the real fonts and sprites to
# .scratch/video/frames/*.png (1920x1080, 60 fps); this script encodes them.
# Outputs: docs/media/pkarktools-demo.mp4 (H.264, no audio) and
# docs/media/pkarktools-demo.webp (600 px wide, README preview).
# ffmpeg: FFMPEG, or .ref/ffmpeg/bin/ffmpeg, or the one on PATH.
set -euo pipefail
cd "$(dirname "$0")/.."
FFMPEG="${FFMPEG:-.ref/ffmpeg/bin/ffmpeg}"
[ -x "$FFMPEG" ] || FFMPEG=ffmpeg
FR=.scratch/video/frames
"$FFMPEG" -hide_banner -loglevel error -y -framerate 60 -i "$FR/%05d.png" \
  -c:v libx264 -preset slow -crf 26 -pix_fmt yuv420p -movflags +faststart -map_metadata -1 \
  docs/media/pkarktools-demo.mp4
"$FFMPEG" -hide_banner -loglevel error -y -framerate 60 -i "$FR/%05d.png" \
  -vf "fps=15,scale=600:-1:flags=lanczos" -c:v libwebp -lossless 0 -quality 45 \
  -compression_level 6 -loop 0 -map_metadata -1 docs/media/pkarktools-demo.webp
ls -l docs/media/pkarktools-demo.mp4 docs/media/pkarktools-demo.webp
