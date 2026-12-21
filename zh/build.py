"""Compile the UTF-8 game sources, without transforming code or fonts."""
from pathlib import Path
import re
import shutil
import subprocess
from zipfile import ZipFile

here = Path(__file__).resolve().parent
work = Path.cwd()
src = work / 'native-src'
out = work / 'native-game'
shutil.copytree(here.parent / '2.05-custom-gx', src, dirs_exist_ok=True)
subprocess.run([work / 'Compile.exe', work / 'hsp36', src], check=True)
out.mkdir(exist_ok=True)
shutil.copyfile(src / 'elonapluscgx.exe', out / 'elonapluscgx.exe')
shutil.copyfile(here / 'README.md', out / 'README-CN.md')
shutil.copytree(here / 'data', out / 'data' / 'cn', dirs_exist_ok=True)
with ZipFile(work / 'gx.zip', metadata_encoding='cp932') as gx:
    cfg = gx.read(next(n for n in gx.namelist() if n.endswith('/config.txt'))).decode('cp932')
cfg = cfg.replace('\r\n', '\n')
cfg = re.sub(r'(?m)^(language\.\s*)"1"', r'\g<1>"2"', cfg)
cfg = cfg.replace('0=Japanese 1=English', '0=Japanese 1=English 2=Simplified Chinese')
(out / 'config.txt').write_text(cfg.replace('ＭＳ ゴシック', 'MS Gothic'), encoding='utf8', newline='\r\n')
