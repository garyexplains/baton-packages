# Rust 1.85.0 for Baton x86-64

This separate preview contains rustc, Cargo, the target standard library, static startup and linker inputs and license files. Requires a milestone 97 Developer system with GNU ld and 1536 MiB RAM. Use a current Developer installation with the format 2 package client, 1 GiB free under /usr and working HTTPS. In the operator console run

    pkg update
    pkg info rust
    pkg install rust
    limits memory 512
    sh

Then check `rustc --version` and `cargo --version`. Installation takes several minutes and needs no reboot. The memory command explicitly raises the machine-wide per-process ceiling. The package manager leaves that policy unchanged.

Use `pkg verify rust` to check the 58 installed files, `pkg upgrade rust` after refreshing the catalog and `pkg remove rust` to uninstall. An interrupted installation can be retried.

## Optional host installation for older milestone 97 clients

Download both release assets into the Baton checkout's target directory. Shut down the VM. From the Baton checkout in PowerShell run

    ./tools/install-rust.ps1 -Source target/dev/data.img -Destination target/dev/rust.img

Use a raw Developer DATA image or a raw Unified installation with at least 1 GiB free. The installer verifies the signature, creates a new disk and sets its process memory ceiling to 512 MiB. Keep the original and attach the copy in its place.

In sh, try a dependency-free binary project with `cargo build --offline`. Run the resulting file under target/debug. Cache history can report SQLite advisory locking error 3850. This release targets simple binaries with static linking and abort on panic. Registry access, procedural macros, test harnesses and general crate compatibility are unverified.

## Recipe

After building the matching Baton Developer SDK, run `bash ../baton-packages/recipes/rust/build.sh` from the Baton tree in Linux or WSL. The staging script pins upstream archives by SHA-256. The native binder uses the Baton SDK, binutils, GCC and Python 3. The maintainer can pass the preview signing key path as the only argument to produce the signed ZIP. The key stays outside both repositories. Test on a fresh Developer disk before publication.

## Signed bundle catalog

The new client fetches `catalog-v2-x86_64.bpkg` from the latest GitHub release. Generation 3 references the existing Python and QuickJS assets in repo-2 and the Rust ZIP in rust-1.85.0-1. The earlier catalogs are unchanged. Include all three catalog names in future releases and keep existing asset URLs available.

To reproduce the generation 3 index using Python 3.11 or later and OpenSSL, run the following with the two released inputs and the maintainer signing key. The script checks the exact input digests.

    python3 recipes/rust/catalog.py catalog-full-x86_64.bpkg rust-1.85.0-1-x86_64.zip "$BATON_SIGNING_KEY" catalog-v2-x86_64.bpkg

The signed BATON2 index uses tag/asset paths. Rust member rows beginning with + bind the archive name, compressed offset and length, uncompressed length and SHA-256. Guest paths come from the Rust layout in the client. A changed package needs a new signed generation. Test installation and execution in a disposable guest before publication.
