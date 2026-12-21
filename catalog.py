"""Build or verify Baton v1 single-executable release assets. Run from Baton."""
import argparse
import hashlib
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent
LEGACY = "catalog-x86_64.bpkg"
CATALOG = "catalog-full-x86_64.bpkg"
PUB = ROOT / "preview.pub"
SIG = 384


def check(ok, message):
    if not ok:
        raise SystemExit(message)


def token(value, limit):
    check(len(value) <= limit and re.fullmatch(r"[a-zA-Z0-9_-][a-zA-Z0-9._-]*", value),
          "Invalid package field: " + value)
    return value


def fingerprint(file):
    size = file.stat().st_size
    check(64 <= size <= 8 * 1024**2, "Unsupported file size")
    data = file.read_bytes()
    check(data.startswith(b"\x7fELF\x02\x01\x01\xba\x01") and data[18:20] == b">\0",
          "Expected a native x86-64 Baton executable")
    return str(size), hashlib.sha256(data).hexdigest()


def verify(directory, serial):
    path = directory / (LEGACY if serial == 1 else CATALOG)
    check(SIG < path.stat().st_size <= 32768, "Catalog size")
    raw = path.read_bytes()
    with tempfile.TemporaryDirectory() as tmp:
        sig = Path(tmp) / "signature"
        sig.write_bytes(raw[:SIG])
        subprocess.run(["openssl", "dgst", "-sha256", "-verify", PUB,
                        "-signature", sig], input=raw[SIG:], check=True)
    lines = raw[SIG:].decode("ascii").splitlines()
    check(raw.endswith(b"\n") and 2 <= len(lines) <= 129 and
          lines[0] == f"BATON1 x86_64 {serial}", "Wrong catalog generation or format")
    names, tools = set(), set()
    for line in lines[1:]:
        name, version, tool, size, digest, asset = line.split(" ")
        check(name not in names and tool not in tools, "Package name or destination collision")
        names.add(token(name, 31))
        tools.add(token(tool, 31))
        token(version, 31)
        check(fingerprint(directory / token(asset, 99)) == (size, digest),
              "Payload mismatch: " + name)
        print("Verified", name, version, digest)


def build(directory, serial, key):
    check(serial > 1, "Generation 1 is frozen for legacy clients")
    legacy = Path("target/repo-1")
    verify(legacy, 1)
    directory.mkdir()
    shutil.copyfile(legacy / LEGACY, directory / LEGACY)
    lines = [f"BATON1 x86_64 {serial}"]
    for recipe in sorted((ROOT / "recipes").glob("*/package.txt")):
        name, version, tool = recipe.read_text().split()
        token(name, 31)
        token(version, 31)
        token(tool, 31)
        asset = token(f"{name}-{version}-x86_64.bpkg", 99)
        subprocess.run(["bash", recipe.with_name("build.sh")], check=True)
        dst = directory / asset
        shutil.copyfile(f"target/{tool}.elf", dst)
        shutil.copyfile(f"target/{recipe.parent.name}-LICENSE", directory / f"{name}-LICENSE.txt")
        lines.append(" ".join([name, version, tool, *fingerprint(dst), asset]))
    index = ("\n".join(lines) + "\n").encode("ascii")
    sig = subprocess.check_output(["openssl", "dgst", "-sha256", "-sign", key], input=index)
    (directory / CATALOG).write_bytes(sig + index)
    verify(directory, serial)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("generation", type=int)
    parser.add_argument("--verify", type=Path, help="verify this release directory without a private key")
    parser.add_argument("--key", type=Path, default=Path.home()/".config/baton-packages/preview.pem")
    args = parser.parse_args()
    check(1 <= args.generation <= 999999999, "Invalid generation")
    if args.verify:
        verify(args.verify, args.generation)
    else:
        build(Path(f"target/repo-{args.generation}"), args.generation, args.key)
