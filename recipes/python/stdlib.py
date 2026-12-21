import sys
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

lib = Path(sys.argv[1]) / 'Lib'
with ZipFile(sys.argv[2], 'a') as archive:
    for file in sorted(lib.rglob('*.py')):
        path = file.relative_to(lib)
        if set(path.parts) & {'test', 'tests', 'idlelib', 'tkinter', 'turtledemo', 'ensurepip', 'site-packages'}:
            continue
        archive.writestr(ZipInfo(path.as_posix()), file.read_bytes(), ZIP_DEFLATED, 9)
    archive.writestr(ZipInfo('LICENSE'), (lib.parent / 'LICENSE').read_bytes(), ZIP_DEFLATED, 9)
