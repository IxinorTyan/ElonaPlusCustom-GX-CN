"""Build a private Chinese edition from local, separately sourced assets."""
from pathlib import Path
from zipfile import ZipFile
import json, re, shutil, sys, subprocess, collections
from fontTools.ttLib import TTFont
from fontTools import subset
from languages import NOTICE, localize

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent / '2.05-custom-gx'
WORK = Path.cwd()
SRC = WORK / 'translated'
GAME = WORK / 'game-i18n'
DATA = next((WORK/'cn').glob('*/data'))
DRAFT = Path(sys.argv[1]).resolve()
FAMILY = 'ElonaGXSC'
LIT = re.compile(r'"((?:[^"\\\n]|\\.)*)"')
JP = re.compile('[ぁ-ヿ一-鿿]')
stats = collections.Counter()

def load(p):
    return json.loads(p.read_bytes())

def make_table():
    tr = {}
    for suffix in ('','2','3'):
        values = load(DATA/f'translations{suffix}.json')
        for row in load(DATA/f'strings{suffix}.json'):
            if values.get(row['id']):
                tr[row['jp']] = values[row['id']]
    tr.update(load(HERE/'additions.json'))
    tr.update({'ｶｰｿﾙ [選択]  ':'方向键 [选择]  ', '微調整':'玩法调整', 'する':'要', 'しない':'不要',
               'MP消費し周囲の敵のゲージ-50％':'消耗最大MP的50%，周围敌人的能量槽减少50点',
               '自分で見つけろ。俺が教えたら意味がない。':'自己去找吧。我要是说了，还有什么意思？',
               'ありがとうねぇ、アリだけに。':'多谢蚁兄，真是够蚁气！',
               '冒険者':'冒险者','セーブ':'保存','エーテル病':'以太病'})
    return tr

tr = make_table()
tweaks = load(HERE/'tweaks.json')
scenes = {int(k):v for k,v in load(DATA/'scene1_tr.json').items()}
keep = {'男性','女性','自称男性','自称女性','両性具有','なし'}
terms = {'帕尔米亚':'帕罗米亚','维尔尼斯':'韦尔尼斯','扎南':'泽纳恩','希耶拉·泰尔':'西埃尔·泰尔'}
def clean(s):
    for a,b in terms.items():
        s = s.replace(a,b)
    return s.replace('"','＂').replace('\r','').replace('\n',r'\n').replace('\t',' ')

def translate_line(line, name):
    # Native dialogs do not use the game's private font. Use the ASCII
    # version of single-literal bilingual messages on non-Japanese Windows.
    if line.lstrip().startswith('dialog '):
        return re.sub(r'lang\("(?:[^"\\]|\\.)*",\s*("(?:(?:[ -!#-\[\]-~])|\\.)*")\)',r'\1',line)
    if line.lstrip().startswith(('//',';','#include','#pack','font "')):
        return line
    def pair(m, value):
        if value==m[1]:
            return m[0]
        return f'gxLoc({m[0]}, "{value}")'

    def sub(m):
        key = m[1]
        if name=='custom_tweaks' and key in tweaks:
            stats['tweaks'] += 1
            return pair(m, tweaks[key])
        if key not in tr or key in keep or re.fullmatch(r'(?:[頭首体背手指腕腰足]\|)+',key):
            return m[0]
        prefix = line[:m.start()].rstrip()
        if prefix.endswith(('==','!=')) or line[m.end():].lstrip().startswith(('==','!=')) or re.search(r'\b(?:instr\s*\(|case\s*$)',prefix):
            return m[0]
        new = clean(tr[key])
        if name=='config' and key in ('する','しない'):
            new = '是' if key=='する' else '否'
        if key.count('|')!=new.count('|') or not new or new.endswith('\\'):
            return m[0]
        stats['strings'] += 1
        return pair(m, new)
    return LIT.sub(sub,line)

def source(f):
    name = f.stem
    original = f.read_text('cp932')
    lines = original.split('\n')
    if name=='scene1':
        assert all(JP.search(lines[i]) and not lines[i].startswith('{') for i in scenes)
    for i,line in enumerate(lines):
        if name=='scene1' and i in scenes:
            lines[i] = clean(scenes[i])
            stats['scene'] += 1
        elif name!='scene2' and (JP.search(line) or name=='custom_tweaks'):
            lines[i] = translate_line(line,name)
    text = '\n'.join(lines)
    if name in ('scene1','scene2'):
        return text
    text = localize(name, text)
    if name=='main':
        text = text.replace('#include "highdpi.hsp"', '#include "highdpi.hsp"\n' + (HERE/'render.as').read_text('ascii'))
        hook = '\tdevfile = ""'
        assert text.count(hook)==1
        text = text.replace(hook,'\tGXLoadFont exedir + "ElonaGXSC.otf", 16, 0\n'+hook)
        text = text.replace('Elona+ Custom-GX 2.33R.1.1"', 'Elona+ Custom-GX 2.33R.1.1 CN"')
    if name=='uselib':
        text = text.replace('#uselib "gdi32.dll"','#uselib "gdi32.dll"\n#func GXLoadFont "AddFontResourceExA" str,int,int')
    return text

def font_map(chars):
    # Japanese uses its own font. Keep the original Chinese save slots stable.
    mapping = load(HERE/'glyphs.json')
    chars.update(mapping.values())
    need = sorted(c for c in chars if c not in mapping and not c.encode('cp932','ignore'))
    slots = []
    for hi in range(0x98,0xf0):
        for lo in range(0x40,0xfd):
            if lo==0x5c: continue
            raw=bytes((hi,lo))
            slot=raw.decode('cp932','ignore')
            if len(slot)==1 and '\u4e00'<=slot<='\u9fff' and slot not in chars and slot.encode('cp932')==raw:
                slots.append(slot)
    assert len(slots)>=len(need), (len(slots),len(need))
    mapping.update(zip(need,slots))
    (SRC/'glyphs.json').write_text(json.dumps(mapping,ensure_ascii=False),encoding='utf8')
    return str.maketrans(mapping)

def make_font(chars, mapping):
    font=TTFont(WORK/'noto-sc.otf')
    cmap=font.getBestCmap().copy()
    missing = sorted(chr(c) for c in mapping if c not in cmap)
    print('unavailable:',missing)
    assert not missing
    for table in font['cmap'].tables:
        if table.isUnicode() and table.format in (4,12):
            table.cmap[ord('≒')]=cmap[ord('≈')]
            for code,slot in mapping.items():
                table.cmap[ord(slot)]=cmap[code]
    chars.update(chr(i) for i in range(32,127))
    chars.update(mapping.values())
    options=subset.Options()
    options.layout_features=[]
    options.name_IDs=['*']
    options.name_languages=['*']
    sub=subset.Subsetter(options=options)
    sub.populate(unicodes={ord(c) for c in chars})
    sub.subset(font)
    names=font['name']
    for rec in names.names:
        if rec.nameID in (1,3,4,6,16):
            rec.string=FAMILY.encode(rec.getEncoding())
    font['OS/2'].ulCodePageRange1 |= (1<<17)|(1<<18)
    font['CFF '].cff.fontNames[0]=FAMILY
    top=font['CFF '].cff.topDictIndex[0]
    top.FamilyName=top.FullName=FAMILY
    path=GAME/'ElonaGXSC.otf'
    font.save(path)
    check=TTFont(path)
    cm=check.getBestCmap()
    assert check['name'].getDebugName(1)==FAMILY
    assert all(cm[ord(slot)]==cm[code] for code,slot in mapping.items())
    assert not {c for c in chars if ord(c)>127 and ord(c) not in cm}
    shutil.copyfile(WORK/'OFL.md',GAME/'ElonaGXSC-OFL.md')

def run():
    shutil.copytree(ROOT,SRC,dirs_exist_ok=True)
    GAME.mkdir(exist_ok=True)
    (GAME/'data'/'cn').mkdir(parents=True,exist_ok=True)
    translated={SRC/f.name:source(f) for f in ROOT.glob('*.hsp')}
    translated[SRC/'scene-cn.hsp']=translated.pop(SRC/'scene1.hsp')
    intro=(ROOT/'system.hsp').read_text('cp932').split('\n*game_title\n')[1]
    japanese=LIT.search(intro)[1].replace(r'\n','\n')
    for lang, notice in [('jp',japanese), ('cn',NOTICE)]:
        (SRC/f'notice-{lang}.bin').write_bytes((notice+'\0').encode('utf-16le'))
    with ZipFile(DRAFT) as z:
        for entry in z.namelist():
            if entry.startswith('中文底稿/') and not entry.endswith('/'):
                translated[GAME/'data'/'cn'/Path(entry).name]=z.read(entry).decode('utf-8-sig').replace('\r\n','\n')
    assert sum(p.parent==GAME/'data'/'cn' for p in translated)==7
    chars=set().union(*(set(t) for t in translated.values()))
    mapping=font_map(chars)
    print(stats,'glyphs',len(mapping),flush=True)
    for path,text in translated.items():
        path.write_bytes(text.translate(mapping).replace('\n','\r\n').encode('cp932'))
    make_font(chars,mapping)
    cfg=next((WORK/'gx').glob('*/config.txt')).read_text('cp932')
    cfg=re.sub(r'(?m)^(language\.\s*)"1"',r'\g<1>"2"',cfg)
    cfg=cfg.replace('0=Japanese 1=English','0=Japanese 1=English 2=Simplified Chinese')
    cfg=cfg.replace('ＭＳ ゴシック','MS Gothic')
    (GAME/'config.txt').write_bytes(cfg.replace('\n','\r\n').encode('cp932'))
    subprocess.run([str(WORK/'Compile.exe'),str(WORK/'hsp36'),str(SRC)],check=True)
    shutil.copyfile(SRC/'elonapluscgx.exe',GAME/'elonapluscgx.exe')

if __name__=='__main__':
    run()
