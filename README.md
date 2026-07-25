# FLAC V0 + 320

Batch-convert FLAC album folders into parallel MP3 V0 and MP3 320 kbit/s libraries. The script preserves subfolders and metadata, copies artwork and other non-audio files, excludes common junk files, and encodes in parallel.

## Requirements

- Bash
- FFmpeg (`brew install ffmpeg` on macOS)

## Usage

```bash
chmod +x flac_v0_320.sh
./flac_v0_320.sh
```

Paste or drag source album folders into Terminal, one per line, then submit an empty line. Output is written beside the source under `MP3_V0` and `MP3_320`.

To limit parallel jobs:

```bash
JOBS=4 ./flac_v0_320.sh
```
