#!/usr/bin/env python3
"""Sign the generation 3 index using the published generation 2 and Rust assets."""
import argparse
import hashlib
from pathlib import Path
import struct
import subprocess
import zipfile

def sha(data):
    return hashlib.sha256(data).hexdigest()

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ("previous","bundle","key","output"):
        parser.add_argument(key,type=Path)
    args = parser.parse_args()
    base = args.previous.read_bytes()
    if sha(base) != "6c9c98edbd231d445802ed4167f6ef9eff1c472edbaccc5f83b5cf0f93ddb30f":
        raise ValueError("Expected released generation 2 catalog")
    lines = ["BATON2 x86_64 3"]
    for row in base[384:].decode("ascii").splitlines()[1:]:
        meta,asset = row.rsplit(" ",1)
        lines.append(meta+" repo-2/"+asset)
    path = args.bundle
    with path.open("rb") as src:
        digest = hashlib.file_digest(src,"sha256").hexdigest()
        if digest != "7e59899a2ca2725e1fdbd63b2adbbed6204adfd768768803fcb2ba10a2f3e13f":
            raise ValueError("Expected released Rust 1.85.0-1 ZIP")
        lines.append(f"rust 1.85.0-1 rustc {path.stat().st_size} {digest} rust-1.85.0-1/{path.name}")
        with zipfile.ZipFile(src) as z:
            for item in z.infolist():
                if item.compress_type != zipfile.ZIP_DEFLATED or item.flag_bits & 1:
                    raise ValueError(item.filename)
                src.seek(item.header_offset+26)
                offset = item.header_offset+30+sum(struct.unpack("<HH",src.read(4)))
                with z.open(item) as f:
                    content = hashlib.file_digest(f,"sha256").hexdigest()
                lines.append(f"+{item.filename} {offset} {item.compress_size} {item.file_size} {content}")
    body = ("\n".join(lines)+"\n").encode("ascii")
    sig = subprocess.check_output(["openssl","dgst","-sha256","-sign",args.key],input=body)
    if len(sig)!=384 or len(body)+384>32768:
        raise ValueError("Bad signing key or oversized index")
    with args.output.open("xb") as out:
        out.write(sig+body)

if __name__=="__main__":
    main()
