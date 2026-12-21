# Baton packages

Experimental x86-64 packages for the Baton Developer system. These are native Baton programs. They do not run as Linux executables. QuickJS comes from https://bellard.org/quickjs/ and is distributed under its MIT license. The recipe checks the source hash and includes the notice in the executable.

From the operator console on a package-enabled Baton Developer installation:

    pkg update
    pkg install javascript
    sh

In the shell:

    echo 'console.log("Hello from Baton!")' > hello.js
    js hello.js

## Python

On a Developer installation with the milestone 96 package client, run
`pkg update` and `pkg install python` as operator. In sh or SSH try
`python -c 'import json, math; print(math.isqrt(json.loads("1764")))'`.

The package embeds CPython 3.11.14, its license, static extension modules and a
ZIP of Python library sources. The recipe pins the upstream python.org source
archive. GUI modules, ensurepip, tests, dynamic extensions and site initialization
are omitted. Modules requiring unavailable native libraries such as OpenSSL or
SQLite cannot be used. The runtime inherits Baton process and filesystem limits.

## Build and publish

Check this project out beside Baton. From the Baton checkout with the small musl SDK built, run `bash ../baton-packages/recipes/quickjs/build.sh`. This requires Linux or WSL with GCC, Make, Python 3, curl, tar and xz. The result is target/js.elf.

Build CPython with `bash ../baton-packages/recipes/python/build.sh` after
preparing the Baton Developer musl sysroot and native zlib. The cross build
first compiles a matching host interpreter. Logs are written to target/py*.log.

For maintainers only, run `bash ../baton-packages/release.sh N` with an increasing positive decimal generation. The private RSA-3072 key designated by BATON_SIGNING_KEY must correspond to preview.pub. Keep signing keys outside both repositories. Test on a disposable disk. Keep the signed generation 1 catalog and its assets in target/repo-1 for verification. Legacy clients follow the frozen generation 1 catalog. Upload catalog-full-x86_64.bpkg, catalog-x86_64.bpkg, all executable assets and license notices from target/repo-N to a GitHub Release tagged repo-N. Use a new generation for every change. Promote only after all assets are present.

## Format 1

The catalog consists of a 384-byte RSA PKCS#1 v1.5 SHA-256 signature followed by the exact signed ASCII index, with LF line endings. Header: BATON1 x86_64 N. Each subsequent line specifies name, version, executable basename, decimal byte count, SHA-256 hex and release asset basename separated by spaces. The signature authenticates the payload hashes. Trust is pinned in the Baton client, not acquired from the download server.

Each package is one static executable with no install scripts. No dependencies or embedded filesystem paths are supported in this preview. A .bpkg executable asset is the raw native file. Verify against the signed index before use.

## Adding a package

Create `recipes/NAME/package.txt` with three whitespace-separated fields for package name, version and executable basename. The corresponding `build.sh` runs in the Baton source directory. Pin the source digest, build the executable as `target/BASENAME.elf` and place its license in `target/NAME-LICENSE`. Review the build script before signing. Build only on a trusted machine. The release builder collects the recipes into one signed catalog and checks each executable.

## Checking a release

Download the catalog and its assets to a clean directory, then run:

    python3 catalog.py 1 --verify /path/to/downloads

Use the tag's numeric generation in place of 1. This needs OpenSSL and an independently trusted copy of preview.pub. Verify the pinned key from Baton by comparing its DER encoding to sdk/src/pkg-key.inc. The initial QuickJS release uses the original recipe at commit 2c563ab. Subsequent builds normalize source paths and therefore may have a different digest. Never replace the assets of an earlier generation.
