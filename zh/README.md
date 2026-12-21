# Elona+ Custom-GX 2.33R.1.1 简中自用版

上游：BitingChicken/ElonaPlusCustom-GX，标签 2.33R.1.1，提交 a8d2d5b4e21004f59fe5c3d966c417499edaa28b。保留上游历史；脚本在副本中加入简中翻译和鼠标菜单并编译。使用 Git 正常检出（依赖 .gitattributes 的 CP932 转码，不能用 GitHub 源码 ZIP 代替）。

启动 elonapluscgx.exe，默认简中。主菜单 → 设置 → 语言（Language），切换后重启游戏。config.txt 的 language 值：0 日文、1 英文、2 简体中文、-1 启动时选择。简中自动使用 ElonaGXSC 和 data/cn/，日文使用 font1。日文与简中的画布文本按 CP932 解码后通过 Unicode 绘制，适用于系统代码页为 UTF-8 的 Windows。字体由游戏进程临时加载，不写系统字体。启动时不显示使用说明弹窗；使用前请阅读随附的 Elona 和 ElonaPlus 说明书。进入游戏后 Esc → 玩法调整 → 玩法设置 → 自由存读档。启用会关闭自动保存并影响稀有掉落。F1 保存，F2 读档。

## 鼠标操作

默认开启。已有设置优先，可在设置中的「(MMAH) 鼠标操作扩展」切换，或在退出游戏后将 config.txt 的 `MMAH_mouseoperation.` 设为 `"1"`（开）或 `"0"`（关）。

- 左键点相邻八格走一步，点自己执行脚下动作。点远处朝该方向走一步，按住持续走，松开停止，不自动绕路。
- 右键点身旁的人，选「交互 / 对话」→「搭话」或「交付物品」。点相邻的门、墙或空地，可按地形开关门、挖掘或移动，选中后不用再输入方向。
- 右键点自己，可拾取、放下、打开容器、休息或走楼梯。右键菜单也能打开背包、装备、技能、魔法和游戏菜单，或等待一回合。
- 左键选菜单项。再按右键、按 Esc 或点菜单外可取消。选择「更多指令」或右键点状态栏打开原快捷栏，左键点消息区查看日志。

## 本地输入

所有命令在仓库父目录执行，检出目录取名 GX-CN。使用 64 位 Windows、Python 3.11+、fontTools、7-Zip、.NET Framework 4 的 csc。

- base.zip：上游 README 对应的 Elona+ 2.33R 原包。gx.zip：上游 2.33R.1.1 补丁。另将 GX 包解压到 gx/，保留原顶层目录。准备一份原版 GX 安装目录，供 align.py 读取 data。
- free230/elonaplus2.30/：自备 2.30 免费版的 data/ 文本和 0_readme.txt，不使用旧程序。亦可跳过对齐步骤，直接使用已生成的 matched.zip。
- cn/：解压 [ClarkWard711/elona-gx-chs](https://github.com/ClarkWard711/elona-gx-chs/tree/c52d292136b31b5d2dcbb76f713d3a00f92f454b) 的源码包，保持 cn/子目录/data/*.json。该项目含机器翻译，部分译文参考 ivanlin630/elonaplus-cgx-cht。
- hsp36/：[HSP 3.6](https://www.onionsoft.net/hsp/file/hsp36.zip) 的 hspcmp.dll、hsprt 与 common/ 等文件。
- [Noto Sans CJK SC Regular](https://github.com/notofonts/noto-cjk/tree/main/Sans/OTF/SimplifiedChinese) 重命名为 noto-sc.otf；将 Sans/LICENSE 存为 OFL.md。构建仅生成更名后的游戏字体子集，随附 OFL。

## 构建与安装

```powershell
python GX-CN/zh/align.py free230/elonaplus2.30/data E:/Somethings/elonaplus2.33R/data matched.zip
C:/Windows/Microsoft.NET/Framework/v4.0.30319/csc.exe /nologo /platform:x86 /out:Compile.exe GX-CN/zh/Compile.cs
python GX-CN/zh/build.py matched.zip
python GX-CN/zh/install.py E:/Somethings/ElonaPlus-GX-2.33R-CN matched.zip
```

install.py 仅创建新目录。game-i18n/ 是本次覆盖层，translated/ 是中间源码与编译日志。重新构建前备份存档。不要直接改输出的 CP932 文件；修改 additions.json、tweaks.json 或 align.py 后重新构建。新增版本需要重新检查 scene1 的行号、角色 ID、变量、文本长度以及字形映射。保留 zh/glyphs.json 的旧槽位，新增字符后把 translated/glyphs.json 中的新映射同步回来。暂未覆盖全部 GX 英文设置和系统对话框。

## 后续维护

首次克隆后添加 upstream 指向 https://github.com/BitingChicken/ElonaPlusCustom-GX.git 。更新前先获取新标签，再在独立分支验证。上游部分 dist 文本在 Windows 检出时会出现全角波浪号的编码差异，按路径提交，不要一并暂存。自备译文和存档放在仓库外。
