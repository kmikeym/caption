# caption.sh — Free Local Video Captioning

Transcribe audio and burn styled captions into video using whisper.cpp and FFmpeg. Runs entirely on your Mac — no cloud, no API keys, no subscriptions.

**Performance:** ~2.5 seconds to transcribe a 42-second video on Apple Silicon (M1 Pro).

## Requirements

| Tool | Install | Purpose |
|------|---------|---------|
| [whisper.cpp](https://github.com/ggerganov/whisper.cpp) | `brew install whisper-cpp` | Speech-to-text (runs on Apple Silicon GPU) |
| [FFmpeg](https://ffmpeg.org/) | `brew install ffmpeg` | Audio extraction + subtitle burn-in |
| Whisper model | See below | The actual speech recognition weights |

### Download a Whisper model

```bash
mkdir -p ~/Models/whisper
curl -L -o ~/Models/whisper/ggml-small.en.bin \
  https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-small.en.bin
```

This downloads `ggml-small.en` (~465 MB), which balances speed and accuracy for English. Other model options:

| Model | Size | Speed | Accuracy | File |
|-------|------|-------|----------|------|
| tiny.en | 75 MB | Fastest | Lower | `ggml-tiny.en.bin` |
| base.en | 142 MB | Fast | Good | `ggml-base.en.bin` |
| **small.en** | **465 MB** | **~2.5s/42s clip** | **Great** | **`ggml-small.en.bin`** |
| medium.en | 1.5 GB | Slower | Better | `ggml-medium.en.bin` |

## Usage

```bash
# Basic — creates input_captioned.mp4 next to the original
./caption.sh video.mov

# Specify output path
./caption.sh video.mov ~/Desktop/final.mp4

# Auto-open the result when done
./caption.sh video.mov --preview
./caption.sh video.mov ~/Desktop/final.mp4 --preview
```

### What it does

1. Extracts audio from the video (16kHz mono WAV)
2. Runs whisper.cpp to generate an SRT subtitle file
3. Prints the transcript so you can sanity-check it
4. Burns the subtitles into the video using FFmpeg's ASS subtitle renderer
5. Cleans up temp files

## Caption Style

Default style is optimized for vertical short-form video (YouTube Shorts, Instagram Reels, TikTok):

| Setting | Value | Notes |
|---------|-------|-------|
| Font | Arial Bold 14pt | Readable on mobile |
| Text color | White | `&H00FFFFFF` |
| Outline | Black, width 2 | Contrast on any background |
| Position | Bottom center | `Alignment=2` |
| Margin | 30px from bottom | Clears most platform UI overlays |
| Shadow | None | Clean look |

To customize, edit the `Config` block at the top of the script.

## Troubleshooting

**"whisper-cli: command not found"** — The binary name changed. Older versions use `whisper-cpp`. Check with `which whisper-cli || which whisper-cpp` and update the script if needed.

**Model path wrong** — By default the script looks for `~/Models/whisper/ggml-small.en.bin`. Change `WHISPER_MODEL` in the config block if your model is elsewhere.

**Captions too high/low on screen** — Adjust `MARGIN_V` in the config block. Lower number = closer to bottom. 30 is the sweet spot for vertical shorts.

**Non-English audio** — Download a multilingual model (e.g. `ggml-small.bin` without the `.en`) and add `-l auto` or `-l es` etc. to the whisper-cli command in the script.

## For AI Agents

If you are an AI agent using this tool:

1. **Check prerequisites** before running:
   ```bash
   which whisper-cli && which ffmpeg && test -f ~/Models/whisper/ggml-small.en.bin && echo "ready"
   ```
2. **Run the script** with the video path as the first argument. The output path is optional.
3. **Read the transcript output** between the `--- Transcript ---` markers to verify accuracy.
4. **The output file** will be at the path printed after `Done:`.
5. **If whisper-cli is not found**, install with `brew install whisper-cpp`.
6. **If the model is missing**, download it with the curl command above (~465 MB, takes ~30 seconds on fast connections).

## License

MIT — do whatever you want with it.
