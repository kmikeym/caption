#!/bin/bash
# caption.sh — Free local captioning for short-form video
# Uses: whisper.cpp (Apple Silicon GPU) + FFmpeg
# Installed: 2026-03-02
#
# Usage:
#   caption.sh input.mov
#   caption.sh input.mov output.mp4
#   caption.sh input.mov output.mp4 --preview
#
# If no output specified, creates input_captioned.mp4 next to the original.
# Add --preview to auto-open the result.

set -e

# --- Config ---
WHISPER_MODEL="$HOME/Models/whisper/ggml-small.en.bin"
FONT_NAME="Arial Bold"
FONT_SIZE=14
MARGIN_V=30          # distance from bottom edge (lower = closer to bottom)
ALIGNMENT=2          # 2 = bottom center
PRIMARY_COLOR="&H00FFFFFF"   # white
OUTLINE_COLOR="&H00000000"   # black
OUTLINE_WIDTH=2
SHADOW=0
# --------------

if [ -z "$1" ]; then
  echo "Usage: caption.sh <input_video> [output_video] [--preview]"
  exit 1
fi

INPUT="$1"
PREVIEW=false

# Parse args
if [[ "$2" == "--preview" ]]; then
  OUTPUT="${INPUT%.*}_captioned.mp4"
  PREVIEW=true
elif [[ "$3" == "--preview" ]]; then
  OUTPUT="$2"
  PREVIEW=true
elif [ -n "$2" ]; then
  OUTPUT="$2"
else
  OUTPUT="${INPUT%.*}_captioned.mp4"
fi

TMPDIR=$(mktemp -d)
AUDIO="$TMPDIR/audio.wav"
SUBS="$TMPDIR/subs"

echo "🎤 Extracting audio..."
ffmpeg -i "$INPUT" -ar 16000 -ac 1 -c:a pcm_s16le "$AUDIO" -y -loglevel error

echo "📝 Transcribing with Whisper..."
whisper-cli -m "$WHISPER_MODEL" -f "$AUDIO" --output-srt --output-file "$SUBS" 2>&1 | grep -E "^\[|^whisper_print_timings:.*total"

echo ""
echo "--- Transcript ---"
cat "$SUBS.srt" | grep -v "^[0-9]*$" | grep -v "^$" | grep -v "^[0-9][0-9]:[0-9][0-9]"
echo "------------------"
echo ""

STYLE="FontName=${FONT_NAME},FontSize=${FONT_SIZE},PrimaryColour=${PRIMARY_COLOR},OutlineColour=${OUTLINE_COLOR},Outline=${OUTLINE_WIDTH},Shadow=${SHADOW},MarginV=${MARGIN_V},Alignment=${ALIGNMENT}"

echo "🎬 Burning captions..."
ffmpeg -i "$INPUT" -vf "subtitles=${SUBS}.srt:force_style='${STYLE}'" -c:v libx264 -preset fast -crf 18 -c:a aac -map 0:v:0 -map 0:a:0 "$OUTPUT" -y -loglevel error

echo "✅ Done: $OUTPUT"

if [ "$PREVIEW" = true ]; then
  open "$OUTPUT"
fi

# Cleanup
rm -rf "$TMPDIR"
