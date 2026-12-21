"""Import saves from the old GX-CN font-mapped edition into a new directory."""
import json
import shutil
import sys
from pathlib import Path

glyphs = json.loads(Path(__file__).with_name("glyphs.json").read_bytes())
original = str.maketrans({v: k for k, v in glyphs.items()})
patterns = ("header.txt", "gene_header.txt", "cdatan.s1", "gdatan.s1",
            "qname.s1", "cdatan_*.s2", "mdatan_*.s2", "art.log", "news.log")


def import_save(source, destination):
    shutil.copytree(source, destination)
    for folder in destination.iterdir():
        if not folder.is_dir():
            continue
        for pattern in patterns:
            for path in folder.glob(pattern):
                raw = path.read_bytes()
                header = path.name.endswith("header.txt")
                if header:
                    raw = raw.split(b"\0", 1)[0]
                data = raw.decode("cp932").translate(original).encode("utf8")
                path.write_bytes(data.ljust(100, b"\0") if header else data)
        if (folder / "header.txt").exists():
            name = (folder / "cdatan.s1").read_text("utf8").splitlines()[0]
            new = destination / ("sav_" + name)
            if new != folder and not new.exists():
                folder.rename(new)


if __name__ == "__main__":
    import_save(Path(sys.argv[1]), Path(sys.argv[2]))
