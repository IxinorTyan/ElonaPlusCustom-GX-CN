from pathlib import Path
import re,collections,sys
z=Path(sys.argv[1])
j=Path(sys.argv[2])
names=['board.txt','book.txt','exhelp.txt','manual_JP.txt','name.csv','ndata.csv','talk.txt']
def get(n,p):
 return (p/n).read_bytes().decode('gbk' if p==z else 'cp932').splitlines()

def blocks(n,p):
 d={}; k=None
 for i,line in enumerate(get(n,p),1):
  a=line.strip()
  if a.startswith('%END'): k=None
  elif a.startswith('%') or a.startswith('{}'):
   k=a.split()[0] if not a.startswith('{}') else str(len(d)+1)
   if k in d: print("duplicate",k)
   d[k]=[i,a,[]]
  elif k: d[k][2].append(line)
 return d

from zipfile import ZipFile, ZIP_DEFLATED
import json
out=Path(sys.argv[3])
pairs=[]
extra={
 '%PIGEON,JP':{1:'居然让鸽子来上班，脑子里到底在想什么啊？',2:'靠地磁我倒是能辨出方向，可具体住址还得问卫兵才知道啊。',3:'好好的邮政，非要改成鸟营，真是气死我了！',4:'发薪日的补给品归鹈鹕送，不在我的管辖范围内。',5:'听说送小宝宝的是鹳，真的假的？'},
 '%PERSONALITY,0,JP':{8:'暴食海狮好像很喜欢吃鱼呢。',10:'一到六月，野外就会冒出些屁股发光的小虫子。夜里看可漂亮了。'},
 '%PERSONALITY,1,JP':{9:'冒险走得越远，哪怕碰上同一件事，能拿到的经验值也会越多哦。',10:'听说在技能和能力赶上你攻略过的最深层数之前，获得的经验值都会有所增加。'}}
edits={('%DETECTIVE,JP',3):'{me}们侦探能通过调查看穿假扮成人类的魔物。不过，偶尔也有假扮成侦探的狼，还有脑子不太正常的侦探。',
('%ABITCH,JP',2):'啊～啦，好一位美{sex}。……还真是位难得一见的美{sex}呢。',
('%COLLECT,JP',1):'超想要的东西:『{client}』最近一直拿着『{ref}』到处晒。{me}也好想要『{ref}』啊！只要你能弄到手，我就给你『{reward}』。至于怎么弄到的，嘿嘿，我才不问呢。'}
def tags(s):return sorted(re.findall(r'\{[a-zA-Z0-9_]+\}',s))
def add(n,k,i,src,old,draft,note='旧译候选'):
 pairs.append(dict(file=n,section=k,line_233=i,jp=src,zh_230=old,zh_draft=draft,note=note))
def merge(n):
 from functools import partial
 record=partial(add,n)
 if n.endswith('.csv'):
  old=get(n,z)
  result=[]
  for i,s in enumerate(get(n,j),1):
   if not s.strip():result.append(s);continue
   row=s.split(','); cn=old[i-1].split(',')
   if n=='name.csv': assert row[1::2]==cn[1::2]
   else:
    cn[-1]=row[-1]
    if i==58: cn[6:9]=['探求永恒的','永久的','无论何时都']
    if i==316: cn[1:4]=['','最后的','最后']
   assert list(map(bool,row))==list(map(bool,cn))
   draft=','.join(cn)
   record('CSV',i,s,old[i-1],draft,'修正列错位，保留分类键' if n=='ndata.csv' and i in (58,316) else '按列匹配，保留新版分类键或拉丁拼写')
   result.append(draft)
  return result
 a,b=blocks(n,z),blocks(n,j)
 lines=get(n,j)
 changes=[]
 for k,(start,head,body) in b.items():
  if k.endswith(',EN'):continue
  prior=a[k][2] if k in a else []
  if k=='%DEFINE':
   translated=[]
   for t,x in enumerate(body):
    f=x.split(','); g=prior[t].split(',')
    assert f[0]==g[0]
    f[1]=g[1]
    translated.append(','.join(f))
    record(k,start+t+1,x,prior[t],translated[-1],'仅替换书名')
  elif n in ('board.txt','talk.txt'):
   translated=[]; pool=iter(prior)
   if k=='%COOKIE1,JP':pool=iter(prior[:18]+prior[19:])
   for t,x in enumerate(body,1):
    if t in extra.get(k,{}):
     old=None; v=extra[k][t];status='补译'
    else:
     old=next(pool); v=edits.get((k,t),old);status='旧译候选' if v==old else '按新版变量修订'
    assert tags(x)==tags(v),(k,x,v)
    translated.append(v)
    record(k,start+t,x,old,v,status)
   assert next(pool,None)==None
  else:
   translated=prior
   label='按章节匹配，内容待校对'
   if n=='manual_JP.txt':
    lines[start-1]=a[k][1]
    record(k,start,head,a[k][1],a[k][1],'章节标题')
   if n=='exhelp.txt' and k=='%1,JP':
    translated=['嗨，你就是新来的冒险者吧？欢迎来到伊尔瓦，现在是西埃尔·泰尔的时代！','我是<emp1>向导诺伦。<def>','我的工作就是帮你踏上旅途。需要时我会给你些建议，今后请多关照啦。','','先说几个简单的窍门吧。','道具是有<emp1>重量<def>的，带得太多就会拖慢行动速度。放在家里的东西很安全，记得时不时回家卸点货哦。','','读深奥的魔法书时，可能会发生意想不到的事故，所以还是别在家里读魔法书了。','除此之外，家里还能种蔬菜和药草、练习咏唱，用处可多了。']
    label='按新版重译向导开场'
   record(k,start+1,'\n'.join(body),'\n'.join(prior),'\n'.join(translated),label)
  changes.append((start,start+len(body),translated))
 for l,r,d in reversed(changes):lines[l:r]=d
 return lines

def write():
 drafts={n:merge(n) for n in names}
 for n,ls in drafts.items():
  orig=get(n,j)
  assert [l for l in orig if l.startswith('%')]==[l for l in ls if l.startswith('%')]
  assert sum(x.startswith('{}') for x in ls)==sum(x.startswith('{}') for x in orig)
  def en(rows):return re.findall(r'(?ms)^%[^\n]*,EN[^\n]*\n.*?^%END','\n'.join(rows))
  assert en(ls)==en(orig)
  if n in ('talk.txt','board.txt'):
   assert len(orig)==len(ls)
   assert all(tags(x)==tags(y) for x,y in zip(orig,ls))
 assert len(pairs)==1458
 assert sum(r['note']=='补译' for r in pairs)==9
 info="""Elona+ Custom-GX 2.33R.1.1｜简体中文外部文本底稿
来源：Elona+ 2.30 汉化免费版（CRC32 22F2D200）及当前安装的 2.33R.1.1 data。仅供个人校对。原译者名单见「原包说明」。
本包为 UTF-8 编辑稿，不能直接覆盖游戏 data。尚未做 Shift-JIS 字形映射、编译或游戏内显示验证。仅覆盖独立文本，未提取主程序中的剧情、技能、菜单等。
「中文底稿」以新版段落为准，中文填入 JP 位置，保留新版英文段落。书籍和帮助沿用旧译换行，仍需逐章核对版本差异和排版。
「日中对照」分别提供 TSV 和 JSONL，按资源文件、段落与新版行号查找。共 1458 条记录，单位混合单行、整章和 CSV 行，不代表译文总句数。TSV 中换行和制表符用转义符表示；JSONL 保留原值。
talk：新版 89 组，559 行；补译信鸽 5 句和闲聊 4 句，移除旧 COOKIE1 第 19 句，修订两句人物变量。
board：25 组，63 行委托；补齐 COLLECT 中重复引用的物品名。已按行核对全部对话和委托的拉丁字母变量。日语语尾标记不按变量处理。
book：33 本及标题，保留新版英文名和标志。exhelp：18 组，按新版重译向导开场。manual：50 个章节，汉化组额外鸣谢保留在原稿。
name：264 行，保留原拉丁拼写。ndata：388 行，保留新版末列分类键和空列，修订第 58 行与第 316 行。
「原译备查」只转码，保留旧版翻译与原有分段。旧译与新版同编号不保证语义相同。
"""
 import csv,io
 table=io.StringIO(newline='')
 w=csv.writer(table,delimiter='\t')
 w.writerow(['文件','段落','新版行号','日文原文','旧版简中','新版底稿','说明'])
 for row in pairs:
  w.writerow([str(x if x is not None else '').replace('\\','\\\\').replace('\n','\\n').replace('\t','\\t') for x in row.values()])
 with ZipFile(out,'w',ZIP_DEFLATED) as f:
  f.writestr('说明.txt',info.encode('utf-8-sig'))
  f.writestr('原包说明.txt',(z.parent/'0_readme.txt').read_bytes())
  f.writestr('日中对照.tsv',table.getvalue().encode('utf-8-sig'))
  f.writestr('日中对照.jsonl',''.join(json.dumps(row,ensure_ascii=False)+'\n' for row in pairs))
  for n,ls in drafts.items():
   f.writestr('中文底稿/'+n,'\r\n'.join(ls)+'\r\n')
   f.writestr('原译备查/'+n,(z/n).read_bytes().decode('gbk'))
 with ZipFile(out) as f:
  assert f.testzip() is None
  assert len(list(csv.reader(io.StringIO(f.read('日中对照.tsv').decode('utf-8-sig')),delimiter='\t')))==1459
  assert [json.loads(l) for l in f.read('日中对照.jsonl').splitlines()]==pairs
  print(out,out.stat().st_size,len(f.namelist()),collections.Counter(r['note'] for r in pairs))
if __name__=='__main__': write()
