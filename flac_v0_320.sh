#!/usr/bin/env bash
set -euo pipefail

command -v ffmpeg >/dev/null || { echo "ffmpeg is required" >&2; exit 1; }
CORES="$(sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo 2)"
JOBS="${JOBS:-$((CORES > 2 ? CORES - 2 : 1))}"

echo "Paste or drag FLAC album folders, one per line."
echo "Press ENTER on an empty line to start."
albums=()
while IFS= read -r line; do
  [[ -z "$line" ]] && break
  albums+=("$line")
done

for src in "${albums[@]}"; do
  [[ -d "$src" ]] || { echo "Skipped: $src"; continue; }
  src="$(cd "$src" && pwd)"
  parent="$(dirname "$src")"
  album="$(basename "$src" | sed -E 's/[[:space:]]*\[FLAC[^]]*\][[:space:]]*$//')"
  v0="$parent/MP3_V0/$album [MP3 V0]"
  c320="$parent/MP3_320/$album [MP3 320]"
  tmp_v0="$(dirname "$v0")/.tmp-$(basename "$v0")"
  tmp_320="$(dirname "$c320")/.tmp-$(basename "$c320")"
  rm -rf "$tmp_v0" "$tmp_320"
  mkdir -p "$tmp_v0" "$tmp_320"

  while IFS= read -r -d '' f; do
    rel="${f#$src/}"
    case "$(basename "$f")" in .DS_Store|Thumbs.db|*.ini|*.nfo) continue ;; esac
    mkdir -p "$(dirname "$tmp_v0/$rel")" "$(dirname "$tmp_320/$rel")"
    cp -p "$f" "$tmp_v0/$rel"
    cp -p "$f" "$tmp_320/$rel"
  done < <(find "$src" -type f ! -iname '*.flac' -print0)

  export src tmp_v0 tmp_320
  find "$src" -type f -iname '*.flac' -print0 |
    xargs -0 -n 1 -P "$JOBS" bash -c '
      input="$1"; rel="${input#$src/}"; dir="$(dirname "$rel")"; base="$(basename "$input" .flac)"
      mkdir -p "$tmp_v0/$dir" "$tmp_320/$dir"
      ffmpeg -v error -y -i "$input" -map_metadata 0 -id3v2_version 3 -c:a libmp3lame -q:a 0 "$tmp_v0/$dir/$base.mp3"
      ffmpeg -v error -y -i "$input" -map_metadata 0 -id3v2_version 3 -c:a libmp3lame -b:a 320k "$tmp_320/$dir/$base.mp3"
      echo "Encoded: $rel"
    ' _

  rm -rf "$v0" "$c320"
  mv "$tmp_v0" "$v0"; mv "$tmp_320" "$c320"
  echo "Completed: $v0"
  echo "Completed: $c320"
done
