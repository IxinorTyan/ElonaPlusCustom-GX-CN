# Elona+ Custom-GX 2.33R.1.1 简体中文版

运行 elonapluscgx.exe。默认简中，主菜单 → 设置 → 语言，修改后重启。config.txt 的 language. 值：0 日文、1 英文、2 简体中文、-1 启动时选择。简中直接使用微软雅黑，底部消息栏为 12 号字，每行 16 像素。使用前请阅读随附的 Elona 和 ElonaPlus 说明书，启动时不再弹出使用说明。

「继续冒险」选中角色后，可按时间从新到旧选择最近 5 次保存（最新存档和前 4 次记录）。手动保存、自动保存和保存退出共用这 5 条。旧角色从已有存档开始积累历史。

普通模式下，F1 快存，F2 读取最新存档，右上角「最近存档」可回到更早的记录。也可以使用上下键选择、回车读取、Esc 返回。读取旧记录后再保存，新进度排在最前。无需开启「自由存读档」；该选项会关闭自动保存并影响稀有掉落。

## 鼠标操作

默认开启。已有设置优先，可在设置中的「(MMAH) 鼠标操作扩展」切换，或在退出游戏后将 config.txt 的 `MMAH_mouseoperation.` 设为 `"1"`（开）或 `"0"`（关）。

- 简中窗口模式进入地图后，左右两侧各有 8 个可点击的按钮。左侧管理角色和物品，右侧用于战斗和探索。「搜索」会根据脚下的地形和物品变成进入、上下楼、开箱等动作。最大化后仍可使用。
- 底部快捷栏显示按键和名称。左键使用，右键改绑，点空位或「绑定」打开管理页。「切组」切换数字键和 Ctrl + 数字键两组，Shift + 数字键与 Ctrl 共用第二组。需要目标的技能仍需瞄准。
- 在管理页点选快捷位或按对应数字组合，再点技能或魔法。红色叹号表示数字键也分配给了其他指令，选中可查看详情。覆盖或移动已有绑定需要确认。快捷位随角色存档保存。
- 左键点相邻八格走一步，点自己执行脚下动作。点远处朝该方向走一步，按住持续走，松开停止，不自动绕路。
- 右键点身旁的人，选「交互 / 对话」→「搭话」或「交付物品」。点相邻的门、墙或空地，可按地形开关门、挖掘或移动，选中后不用再输入方向。
- 右键点自己，可拾取、放下、打开容器、休息或走楼梯。右键菜单也能打开背包、装备、技能、魔法和游戏菜单，或等待一回合。
- 左键选菜单项。再按右键、按 Esc 或点菜单外可取消。选择「更多指令」或右键点状态栏打开原快捷栏，左键点消息区查看日志。

## 构建和全新安装

Windows、Python 3.11+、.NET Framework 4。仓库根目录下新建 .local，放入以下文件：

- base.zip：上游 README 中的 Elona+ 2.33R 原包；gx.zip：上游 Custom-GX 2.33R.1.1 补丁，两者都保留原顶层目录。
- hsp36/：解压 [HSP 3.6](https://www.onionsoft.net/hsp/file/hsp36.zip)，包含 hspcmp.dll、common/、runtime/hsp3utf.hrt 等。

在仓库根目录运行（最后一个参数必须是尚不存在的新目录）：

    .\Build-CN.cmd
    cd .local
    python -X utf8 ..\zh\install.py E:\Games\ElonaPlus-GX-CN

构建器直接编译 2.05-custom-gx 下的 UTF-8 游戏源码，产物在 .local/native-game，编译日志在 .local/native-src。中文剧情见 scene-cn.hsp，书籍、对话等资源见 zh/data。安装时会把上游 data 的日英文本转成 UTF-8。请完整安装，勿混用旧版程序和新版数据。

## 从旧版 GX-CN 迁移

退出游戏，保留旧目录。仅对本仓库旧版专用字体存档运行一次下列命令，输出目录必须不存在。不要对新版 UTF-8 存档重复转换。在新安装目录里将原有的空 save 目录改名，再将 save-utf8 改名为 save。

    python -X utf8 zh/migrate.py E:\OldGX-CN\save E:\Games\ElonaPlus-GX-CN\save-utf8

glyphs.json 仅供迁移时还原旧字位。游戏运行不加载映射表或专用字体。旧档中已经丢失的字符无法通过转码找回。

## 来源

上游 [BitingChicken/ElonaPlusCustom-GX](https://github.com/BitingChicken/ElonaPlusCustom-GX) 2.33R.1.1，提交 a8d2d5b4e21004f59fe5c3d966c417499edaa28b。移植参考 [ClarkWard711/elona-gx-chs](https://github.com/ClarkWard711/elona-gx-chs/tree/c52d292136b31b5d2dcbb76f713d3a00f92f454b)、ivanlin630/elonaplus-cgx-cht 和 2.30 免费版的文本。部分文本由机器翻译，仍有未校对或未翻译之处。
