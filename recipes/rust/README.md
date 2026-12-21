# Rust 1.85.0 for Baton x86-64

This separate preview contains rustc, Cargo, the target standard library, static startup and linker inputs and license files. Requires a milestone 97 Developer system with GNU ld and 1536 MiB RAM. The current single-executable catalog cannot deliver this multi-file toolchain.

Download both release assets into the Baton checkout's target directory. Shut down the VM. From the Baton checkout in PowerShell run

    ./tools/install-rust.ps1 -Source target/dev/data.img -Destination target/dev/rust.img

Use a raw Developer DATA image or a raw Unified installation with at least 1 GiB free. The installer verifies the signature, creates a new disk and sets its process memory ceiling to 512 MiB. Keep the original and attach the copy in its place.

In sh, try a dependency-free binary project with `cargo build --offline`. Run the resulting file under target/debug. Cache history can report SQLite advisory locking error 3850. This release targets simple binaries with static linking and abort on panic. Registry access, procedural macros, test harnesses and general crate compatibility are unverified.

## Recipe

After building the matching Baton Developer SDK, run `bash ../baton-packages/recipes/rust/build.sh` from the Baton tree in Linux or WSL. The staging script pins upstream archives by SHA-256. The native binder uses the Baton SDK, binutils, GCC and Python 3. The maintainer can pass the preview signing key path as the only argument to produce the signed ZIP. The key stays outside both repositories. Test on a fresh Developer disk before publication.
