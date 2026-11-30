#!/bin/zsh
# Copyright 2026 YuE2 Mac Lite contributors
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail

project_dir="${0:A:h}"
cli="$project_dir/runtime/audio.cpp/audiocpp_cli"
model_dir="$project_dir/models/Yue2-3B-GGUF"

usage() {
  print -u2 "Usage: ./create-cover.sh AUDIO_FILE LYRICS_FILE STYLE [OUTPUT_WAV]"
  print -u2 'Example: ./create-cover.sh demo.wav lyrics.txt "acoustic folk, warm vocal"'
}

if (( $# < 3 || $# > 4 )); then
  usage
  exit 2
fi

audio="${1:A}"
lyrics_file="${2:A}"
style="$3"
output="${4:-$project_dir/outputs/${audio:t:r}-cover.wav}"
output="${output:A}"
score="${output:r}-score.abc"

[[ -x "$cli" ]] || { print -u2 "YuE2 Mac Lite is not installed. Run ./Install-YuE2.command first."; exit 1; }
[[ -f "$audio" ]] || { print -u2 "Audio file not found: $1"; exit 1; }
[[ -f "$lyrics_file" ]] || { print -u2 "Lyrics file not found: $2"; exit 1; }

/bin/mkdir -p "${output:h}"
"$project_dir/transcribe-audio.sh" "$audio" "$score"
lyrics="$(command cat -- "$lyrics_file")"

print "Generating a cover from ${score:t}..."
cd "$project_dir"
"$cli" \
  --task gen \
  --family yue2 \
  --model "$model_dir" \
  --backend metal \
  --threads 12 \
  --lyrics "$lyrics" \
  --request-option "style=$style" \
  --request-option cot=melody \
  --request-option "abc_file=$score" \
  --request-option num_inference_steps=8 \
  --session-option yue2.model_gguf=yue2-3b-bf16.gguf \
  --session-option yue2.vae_gguf=yue2-vae-f32.gguf \
  --out "$output" \
  --log

[[ -s "$output" ]] || { print -u2 "Cover generation finished without producing audio."; exit 1; }
print "Cover written to: $output"
print "Transcribed score retained at: $score"
