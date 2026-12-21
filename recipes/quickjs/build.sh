#!/bin/bash
# Run from a Baton checkout with the small musl sysroot built.
set -euo pipefail
export BATON_MODEL=small BATON_SYSROOT="$PWD/target/ports/small"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
archive=target/ports/quickjs.tar.xz
if ! test -f "$archive"; then
    curl -fsSL https://bellard.org/quickjs/quickjs-2025-09-13-2.tar.xz -o "$archive"
fi
echo "996c6b5018fc955ad4d06426d0e9cb713685a00c825aa5c0418bd53f7df8b0b4  $archive" | sha256sum -c -
tar xf "$archive" -C "$tmp"
q="$tmp/quickjs-2025-09-13"
make -C "$q" -j4 repl.c >target/quickjs-host.log
# Include upstream copyright and permission notice in the distributed ELF.
python3 - "$q" <<'PY'
import json,pathlib,sys
q=pathlib.Path(sys.argv[1])
(q/'notice.c').write_text('__attribute__((used,retain)) const char notice[]='+json.dumps((q/'LICENSE').read_text())+';')
PY
sh sdk/bin/baton-posix target/js.elf -D_GNU_SOURCE '-DCONFIG_VERSION="2025-09-13"' \
    -ffile-prefix-map="$q"=quickjs -ffunction-sections -fdata-sections -fwrapv "$q"/{notice,qjs,repl,quickjs,dtoa,libregexp,libunicode,cutils,quickjs-libc}.c -Wl,--gc-sections,-s
cp "$q/LICENSE" target/quickjs-LICENSE
