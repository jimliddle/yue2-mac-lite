#!/bin/zsh
# Copyright 2026 YuE2 Mac Lite contributors
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail

project_dir="${0:A:h}"
cli="$project_dir/runtime/audio.cpp/audiocpp_cli"
model="$project_dir/models/SheetSage2-GGUF/sheetsage2-orig.gguf"

usage() {
  print -u2 "Usage: ./transcribe-audio.sh AUDIO_FILE [OUTPUT_ABC]"
  print -u2 "Example: ./transcribe-audio.sh demo.wav outputs/demo-score.abc"
}

if (( $# < 1 || $# > 2 )); then
  usage
  exit 2
fi

[[ -x "$cli" ]] || { print -u2 "YuE2 Mac Lite is not installed. Run ./Install-YuE2.command first."; exit 1; }
[[ -f "$model" ]] || { print -u2 "Transcription is not installed. Run ./Install-Transcription.command first."; exit 1; }

input="${1:A}"
[[ -f "$input" ]] || { print -u2 "Audio file not found: $1"; exit 1; }

output="${2:-$project_dir/outputs/${input:t:r}-score.abc}"
output="${output:A}"
/bin/mkdir -p "${output:h}"

audio="$input"
temp_dir=""
cleanup() {
  [[ -n "$temp_dir" && -d "$temp_dir" ]] && /bin/rm -rf "$temp_dir"
}
trap cleanup EXIT INT TERM

if [[ "${input:e:l}" != "wav" ]]; then
  [[ -x /usr/bin/afconvert ]] || { print -u2 "This format needs Apple's afconvert utility."; exit 1; }
  temp_dir="$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/yue2-transcribe.XXXXXX")"
  audio="$temp_dir/input.wav"
  print "Converting ${input:t} to WAV..."
  /usr/bin/afconvert -f WAVE -d LEI16@44100 "$input" "$audio"
fi

print "Transcribing ${input:t}..."
cd "$project_dir"
"$cli" \
  --task midi \
  --family sheetsage2 \
  --model "$model" \
  --backend metal \
  --threads 12 \
  --audio "$audio" \
  --session-option sheetsage2.attention_tile_rows=1024 \
  --out "$output" \
  --log

[[ -s "$output" ]] || { print -u2 "Transcription finished without producing a score."; exit 1; }
print "Score written to: $output"
