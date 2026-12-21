#!/bin/bash
# Run in a clean Baton milestone 97 build tree after building the Developer SDK.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
test -s target/ports/small/lib/libc.a
test -s sdk/src/rust-driver.c
bash "$here/stage-rust.sh"
python3 tools/rust-native.py
if [[ $# == 1 ]]; then
    python3 tools/rust-package.py target/rust-1.85.0-1-x86_64.zip --sign "$1"
fi
