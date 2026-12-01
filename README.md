# YuE2 Mac Lite

YuE2 Mac Lite runs YuE2 on Apple Silicon through the Metal backend in
[audio.cpp](https://github.com/0xShug0/audio.cpp).

I made this package because the usual Python setup is more than I need for
running YuE2 on a Mac. It provides a small native launcher, downloads a known
set of model files and checks every download before using it. Once installed,
everything runs locally.

## What it includes

- Native C++ and Metal support for Apple Silicon
- No Python environment
- Finder launchers for installation and startup
- Full BF16 YuE2 model and F32 decoder
- Optional local transcription from audio to an editable score
- Cover generation using a transcribed score
- audio.cpp 0.9.7

The repository contains the installer, launchers and configuration. The
audio.cpp binaries and YuE2 model files are downloaded during installation and
checked against pinned SHA-256 hashes.

## Requirements

- Apple Silicon Mac
- macOS
- 12 GB of free disk space
- Internet connection for the initial 7.8 GB download

The default setup uses the BF16 YuE2-3B model and F32 VAE. It favours output
quality over low memory use.

## Installation

1. Download the repository and unzip it if necessary.
2. Double-click `Install-YuE2.command` in Finder.
3. When installation has finished, double-click `Start-YuE2.command`.

The launcher starts a local server and opens <http://127.0.0.1:8080>. Leave the
Terminal window open while the server is in use. Press Control-C in that window
to stop it.

## Optional transcription

Double-click `Install-Transcription.command` after the main installation to add
SheetSage2. This is a separate 2.71 GB download and is not required for ordinary
song generation. Keeping it optional avoids adding another large model to the
basic installation.

Once installed, double-click `Start-Transcription.command` to open its local
browser interface at <http://127.0.0.1:8081>. Drop in a recording to produce an
editable ABC score containing the detected melody, chords, beats, key and song
structure.

The command-line helper accepts WAV, MP3, M4A, AIFF and other formats supported
by macOS. Non-WAV inputs are converted temporarily with `afconvert`:

```sh
./transcribe-audio.sh recording.wav
./transcribe-audio.sh recording.mp3 outputs/recording-score.abc
```

The original recording is not changed. Transcription is an estimate and its
notes, chords and section boundaries should be checked before production use.

## Covers from recordings

`create-cover.sh` first transcribes a recording, then gives the resulting melody
score to YuE2 with new lyrics and a style description:

```sh
./create-cover.sh recording.wav lyrics.txt \
  "English, acoustic soul, restrained vocal, upright bass and light drums"
```

The default files are written to `outputs/recording-cover.wav` and
`outputs/recording-cover-score.abc`. A different WAV destination can be supplied
as the fourth argument.

This creates a new performance from the transcribed score. It does not edit the
source recording, preserve its waveform or copy the original singer's voice.
Only use recordings and lyrics for which you have the necessary rights.

If macOS blocks one of the `.command` files, Control-click it, choose **Open**,
then confirm **Open**.

## Command-line use

Put the lyrics in a UTF-8 text file and pass that file and a style description
to `generate-song.sh`:

```sh
./generate-song.sh lyrics.txt "acoustic folk, warm, intimate"
```

The default output is `outputs/song.wav`. A different path can be supplied as
the third argument:

```sh
./generate-song.sh lyrics.txt "synth pop, energetic" outputs/demo.wav
```

Lyrics can use section labels understood by YuE2:

```text
[Verse]
First verse

[Chorus]
Chorus
```

## Installed versions

- audio.cpp `0.9.7`, macOS arm64 Metal build
- `audio-cpp/Yue2-3B-GGUF` revision
  `eb116220931de5f373d024d48800338178c7de51`
- YuE2-3B BF16 model
- YuE2 VAE F32 model
- Optional `audio-cpp/SheetSage2-GGUF` revision
  `4e88814450385334524e50df43724af583f74206`

Interrupted downloads are resumed where possible. Running the installer again
checks the existing files and only replaces files that fail verification.

An existing download cache can be used by setting `YUE2_DOWNLOAD_CACHE`:

```sh
YUE2_DOWNLOAD_CACHE=/path/to/cache ./Install-YuE2.command
```

## Limits

The package handles song generation, optional audio-to-score transcription and
covers based on a transcribed score. It does not include humming input, stem
separation or voice cloning. It also does not contain the project library or
score editor from the separate YuE2 Studio application.

## Licences

The files in this repository are licensed under Apache-2.0. Downloaded software
and model files keep their own licences.

The YuE2 weights are licensed under CC BY-NC 4.0 with additional permission
from the YuE2 authors for individual creators to publish and monetise generated
outputs. That permission does not allow companies to use the model weights
commercially, or allow commercial redistribution of the weights. Check the
current upstream terms before relying on those permissions.

The optional SheetSage2 weights are separately licensed under CC BY-NC 4.0 and
do not include the additional YuE2 permission for generated output.

Full source and attribution details are in
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
