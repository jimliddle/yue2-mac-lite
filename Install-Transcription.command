#!/bin/zsh
# Copyright 2026 YuE2 Mac Lite contributors
# SPDX-License-Identifier: Apache-2.0

set -euo pipefail

project_dir="${0:A:h}"
model_revision="4e88814450385334524e50df43724af583f74206"
model_name="sheetsage2-orig.gguf"
model_sha256="d858bfdf5ac7be16261ac6ee38754d6fca502149131b44a5262b4039fb72876e"
model_url="https://huggingface.co/audio-cpp/SheetSage2-GGUF/resolve/$model_revision/$model_name?download=true"
download_cache="${YUE2_DOWNLOAD_CACHE:-}"

finish() {
  local exit_code=$?
  if (( exit_code != 0 )); then
    print -u2 ""
    print -u2 "Installation failed. The error above should identify the problem."
  fi
  if [[ -t 0 ]]; then
    print ""
    read -r "?Press Return to close..."
  fi
  return $exit_code
}
trap finish EXIT

fail() {
  print -u2 "Error: $*"
  exit 1
}

sha256() {
  /usr/bin/shasum -a 256 "$1" | /usr/bin/awk '{print $1}'
}

is_valid() {
  local file="$1"
  local expected="$2"
  [[ -f "$file" ]] && [[ "$(sha256 "$file")" == "$expected" ]]
}

copy_from_cache() {
  local cache_file="$1"
  local destination="$2"
  /bin/cp -c "$cache_file" "$destination" 2>/dev/null || /bin/cp "$cache_file" "$destination"
}

fetch() {
  local label="$1"
  local url="$2"
  local destination="$3"
  local expected="$4"
  local cache_file=""
  local partial="$destination.part"

  /bin/mkdir -p "${destination:h}"

  if is_valid "$destination" "$expected"; then
    print "Verified: $label"
    return
  fi

  if [[ -n "$download_cache" ]]; then
    cache_file="$download_cache/${destination:t}"
    if is_valid "$cache_file" "$expected"; then
      print "Using verified cache: $label"
      /bin/rm -f "$partial"
      copy_from_cache "$cache_file" "$partial"
    fi
  fi

  if ! is_valid "$partial" "$expected"; then
    print "Downloading: $label"
    if ! /usr/bin/curl \
      --fail \
      --location \
      --retry 5 \
      --retry-delay 2 \
      --continue-at - \
      --output "$partial" \
      "$url"; then
      print "The partial file could not be resumed; retrying from the beginning."
      /bin/rm -f "$partial"
      /usr/bin/curl \
        --fail \
        --location \
        --retry 5 \
        --retry-delay 2 \
        --output "$partial" \
        "$url"
    fi
  fi

  if ! is_valid "$partial" "$expected"; then
    /bin/rm -f "$partial"
    fail "checksum mismatch for $label; the partial download was removed"
  fi

  /bin/mv "$partial" "$destination"
  print "Installed: $label"
}

[[ "$(/usr/bin/uname -s)" == "Darwin" ]] || fail "macOS is required"
[[ "$(/usr/bin/uname -m)" == "arm64" ]] || fail "an Apple Silicon Mac is required"

cli="$project_dir/runtime/audio.cpp/audiocpp_cli"
[[ -x "$cli" ]] || fail "install YuE2 Mac Lite with Install-YuE2.command first"
"$cli" --version | /usr/bin/grep -q '^audio.cpp 0.9.7$' || \
  fail "transcription requires the audio.cpp 0.9.7 runtime from Install-YuE2.command"

available_kb="$(/bin/df -Pk "$project_dir" | /usr/bin/awk 'NR == 2 {print $4}')"
required_kb=$((4 * 1024 * 1024))
(( available_kb >= required_kb )) || fail "at least 4 GB of free disk space is required"

print "YuE2 Mac Lite transcription installer"
print ""
print "This adds the 2.71 GB SheetSage2 GGUF model."
print "It transcribes recordings into editable ABC scores locally."
print "The model weights are licensed CC BY-NC 4.0."
print ""

model_dir="$project_dir/models/SheetSage2-GGUF"
fetch "SheetSage2 transcription model" "$model_url" "$model_dir/$model_name" "$model_sha256"

print ""
print "Installation complete."
print "Double-click Start-Transcription.command to use the browser interface."
print "You can also run ./transcribe-audio.sh recording.wav"
