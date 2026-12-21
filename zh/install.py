"""Lay down a new install only; never copy or replace an existing save."""
import sys
from pathlib import Path
from zipfile import ZipFile
from hashlib import sha256

target = Path(sys.argv[1])
target.mkdir(exist_ok=False)
expected = {}

def save(name, content):
    path = target/name
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(content)
    expected[path] = sha256(content).digest()

for archive in ('base.zip','gx.zip'):
    with ZipFile(archive, metadata_encoding='cp932') as z:
        for entry in z.infolist():
            parts = Path(entry.filename).parts
            assert not Path(entry.filename).anchor and '..' not in parts
            if len(parts)<2:
                continue
            name = Path(*parts[1:])
            if entry.is_dir():
                (target/name).mkdir(parents=True,exist_ok=True)
            else:
                content = z.read(entry)
                if name.parent == Path('data') and name.suffix in ('.txt', '.csv'):
                    content = content.decode('cp932').encode('utf8')
                save(name, content)

patch = Path('native-game')
for path in patch.rglob('*'):
    if path.is_file():
        save(path.relative_to(patch),path.read_bytes())
for path, digest in expected.items():
    assert sha256(path.read_bytes()).digest()==digest, path
print(target, len(expected), 'files verified')
