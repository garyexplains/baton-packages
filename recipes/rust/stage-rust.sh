#!/bin/bash
# Prepare pinned upstream inputs for the Baton Rust port. These Linux ELF
# objects require a Baton loader before they can be released as a package.
set -euo pipefail
version=1.85.0
target=x86_64-unknown-linux-musl
out=${1:-target/rust-stage}
mkdir -p target/ports
mkdir "$out"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT

component() {
    local tool=$1 digest=$2 name="$1-$version-$target"
    local archive="target/ports/$tool-1.85-musl.tar.xz"
    if ! test -s "$archive"; then
        curl -fsSL --retry 2 "https://static.rust-lang.org/dist/2025-02-20/$name.tar.xz" -o "$archive"
    fi
    echo "$digest  $archive" | sha256sum -c -
    tar xf "$archive" -C "$tmp"
    mkdir -p "$out/licenses/$tool"
    cp "$tmp/$name"/LICENSE-* "$out/licenses/$tool/"
}
component rustc 229735169a7dfdd460cc36e3a7f44729555d7de10af88494b77a93ce767d86c3
component cargo 097bf46bb15bf8af3e33f7720fd14d6d02bbbf7dddcef926b773a52535c2c8a3
component rust-std 27cebed8bafcb07c1c61a3dfc548efc3c032720d953375391896b664f8fe06f5

mkdir -p "$out/bin" "$out/lib"
compiler="$tmp/rustc-$version-$target/rustc"
cp "$compiler/bin/rustc" "$tmp/cargo-$version-$target/cargo/bin/cargo" "$out/bin/"
cp "$compiler"/lib/librustc_driver-*.so "$out/lib/"
cp -r "$tmp/rust-std-$version-$target/rust-std-$target/lib/rustlib" "$out/lib/"
cd "$out"
for file in bin/rustc bin/cargo lib/*.so; do
    strip --strip-debug "$file"
    readelf -lWd "$file" | grep -E 'LOAD|interpreter|NEEDED|TLS'
done
test -s lib/rustlib/"$target"/lib/libstd-*.rlib
find bin lib licenses -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum > SHA256SUMS
sha256sum --quiet -c SHA256SUMS
du -sh bin lib
