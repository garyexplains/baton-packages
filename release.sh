#!/bin/bash
# Called from the Baton source directory. Private key stays outside both repos.
set -euo pipefail
repo=$(cd "$(dirname "$0")" && pwd)
key=${BATON_SIGNING_KEY:-$HOME/.config/baton-packages/preview.pem}
serial=${1:?supply a monotonically increasing release number}
[[ $serial =~ ^[1-9][0-9]{0,8}$ ]]
cmp "$repo/preview.pub" <(openssl pkey -in "$key" -pubout)
bash "$repo/recipes/quickjs/build.sh"
out=target/repo-$serial
mkdir "$out"
asset=javascript-2025-09-13-2-x86_64.bpkg
cp target/js.elf "$out/$asset"
cp target/quickjs-LICENSE "$out/QuickJS-LICENSE.txt"
cd "$out"
printf 'BATON1 x86_64 %s\n' "$serial" >index
printf 'javascript 2025-09-13-2 js %s %s %s\n' "$(stat -c%s "$asset")" "$(sha256sum "$asset"|cut -d' ' -f1)" "$asset" >>index
openssl dgst -sha256 -sign "$key" -out signature index
openssl dgst -sha256 -verify "$repo/preview.pub" -signature signature index
cat signature index >catalog-x86_64.bpkg
