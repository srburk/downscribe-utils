#!/usr/bin/env bash
set -euo pipefail

WHISPER=~/Developer/Tools/whisper.cpp/build/bin/whisper-cli
MODEL=~/Developer/Tools/whisper.cpp/models/ggml-base.en.bin

if [ $# -lt 1 ]; then
  echo "Usage: $0 <url> [output_basename]"
  exit 1
fi

URL="$1"
BASENAME="${2:-output}"

# 1. Download best MP4 (video+audio)
yt-dlp -f "bv*+ba/b" -o "${BASENAME}-temp.mp4" "$URL"

# 2. Extract audio (16kHz mono WAV) for whisper.cpp
ffmpeg -y -i "${BASENAME}-temp.mp4" -ar 16000 -ac 1 -c:a pcm_s16le "${BASENAME}-temp.wav"

# 3. Run whisper.cpp to get subtitles
~/Developer/Tools/whisper.cpp/build/bin/whisper-cli \
  --model ~/Developer/Tools/whisper.cpp/models/ggml-base.en.bin \
  -f "${BASENAME}-temp.wav" \
  -osrt

# 4. Mux subtitles into MP4 without re-encoding
ffmpeg -y -i "${BASENAME}-temp.mp4" -i "${BASENAME}-temp.wav.srt" \
  -vf "zscale=t=bt709:m=bt709:r=tv,format=yuv420p" \
  -c:v libx264 -crf 18 -preset fast \
  -c:a copy -c:s mov_text \
  -metadata:s:s:0 language=eng \
  -metadata:s:s:0 title="English" \
  "${BASENAME}.mp4"
  
# 5. Clean up intermediates
rm -f "${BASENAME}-temp.mp4" "${BASENAME}-temp.wav" "${BASENAME}-temp.wav.srt"

echo "✅ Done: ${BASENAME}.mp4"
