#!/bin/bash
set -euo pipefail
recipe=$(cd "$(dirname "$0")" && pwd)
archive="$PWD/target/ports/Python-3.11.14.tar.xz"
if ! test -f "$archive"; then
    curl -fsSL https://www.python.org/ftp/python/3.11.14/Python-3.11.14.tar.xz -o "$archive"
fi
echo "8d3ed8ec5c88c1c95f5e558612a725450d2452813ddad5e58fdb1a53b1209b78  $archive" | sha256sum -c -
. tools/cross-env.sh
mkdir host
tar xf "$archive" -C host
host=$tmp/host/Python-3.11.14/python
(cd "$(dirname "$host")"
 unset CC CFLAGS AR RANLIB
 ./configure --without-ensurepip --disable-test-modules && make -j10 python
) > "$base/target/pyhost.log" 2>&1
export SOURCE_DATE_EPOCH=1760000000
export CFLAGS="$CFLAGS -ffile-prefix-map=$tmp=/build -ffile-prefix-map=$base=/baton"
tar xf "$base/target/ports/Python-3.11.14.tar.xz"
cd Python-3.11.14
export ac_cv_func_dlopen=no ac_cv_func_posix_spawn=no ac_cv_func_posix_spawnp=no ac_cv_file__dev_ptmx=no ac_cv_file__dev_ptc=no ac_cv_buggy_getaddrinfo=no ac_cv_func_getentropy=no ac_cv_func_getrandom=yes ac_cv_func_sigaltstack=no ac_cv_func_forkpty=no ac_cv_func_openpty=no
for lib in m pthread util dl resolv; do ar rcs "$tmp/lib$lib.a"; done
cp "$dest/include/"{zlib,zconf}.h "$tmp/sys/include/"
export READELF=/usr/bin/readelf PKG_CONFIG=/bin/false CPPFLAGS="-I$tmp/sys/include" LDFLAGS="-L$tmp -L$dest/lib"
./configure -C --build=x86_64-pc-linux-gnu --host=x86_64-linux-musl --with-build-python="$host" --disable-test-modules --without-ensurepip --prefix=/usr >"$base/target/pyconfig.log" 2>&1
sed -nE 's/^@MODULE_[A-Z0-9_]+_TRUE@//p' Modules/Setup.stdlib.in | grep -E '^(_asyncio|array|_bisect|_contextvars|_csv|_heapq|_json|_lsprof|_opcode|_pickle|_queue|_random|_struct|_typing|_zoneinfo|math|cmath|_statistics|_datetime|binascii|zlib|_md5|_sha1|_sha256|_sha512|_sha3|_blake2|unicodedata|fcntl|grp|mmap|_posixsubprocess|resource|select|_socket|termios|_multiprocessing) ' >Modules/Setup.local
make -j10 libpython3.11.a > "$base/target/pycompile.log" 2>&1

src=$PWD
cd "$base"
BATON_MODEL=small BATON_SYSROOT="$PWD/target/ports/small" sh sdk/bin/baton-posix target/python.elf -I"$src" -I"$src/Include" "$recipe/main.c" "$src/libpython3.11.a" "$PWD/target/ports/native/lib/libz.a" -Wl,--gc-sections,-s
python3 "$recipe/stdlib.py" "$src" target/python.elf
cp "$src/LICENSE" target/python-LICENSE
