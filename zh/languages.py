# Localize the existing GX language selector and title screen.
import re

NOTICE = '''《使用说明》

ElonaPlus 是基于 Elona 创作的免费同人游戏。
· 游戏仍在开发中，可能存在缺陷，平衡性也可能大幅调整。
· 本作无意否定原作或其他同人作品的作者、平衡性及设定。
· 游戏包含较多暴力、性及猎奇内容。
· 使用本软件所造成的任何损失由使用者自行承担，作者概不负责。
· 请勿向不感兴趣的人过度推荐游戏，提供百科链接即可。
· 测试期间可以正常游玩，没有调试义务。如遇错误，欢迎自愿按模板提供详细信息，协助复现。

请阅读随附的 Elona 和 ElonaPlus 说明书，理解并同意以上内容后再使用本软件。'''

SELECTOR = '''        p = 2
        gxHeld = 0
*config_load_WHILE1
        redraw 0
        color 0, 0, 0
        boxf
        color 255, 255, 255
        font "ElonaGXSC", 18, 0
        pos 210, 170
        mes "Language"
        pos 210, 210
        mes "日本語"
        pos 210, 238
        mes "English"
        pos 210, 266
        mes "简体中文"
        pos 180, 210 + p * 28
        mes ">"
        redraw 1
        await 30
        getkey gxDown, 40
        getkey gxDownPad, 98
        getkey gxUp, 38
        getkey gxUpPad, 104
        gxDir = (gxDown | gxDownPad) - (gxUp | gxUpPad)
        if gxDir != gxHeld : p = limit(p + gxDir, 0, 2)
        gxHeld = gxDir
'''

def config(text):
    start = text.index('\t\tredraw 0', text.index('if ( cfg_language == (-1) )'))
    end = text.index('\t\tgetkey a, 13', start)
    text = text[:start] + SELECTOR + text[end:]
    text = text.replace('if ( cfg_language == 0 ) {', '''gxCN = (cfg_language == 2)
    if gxCN : cfg_font1 = "ElonaGXSC"
    if ( cfg_language != 1 ) {''')
    text = text.replace('s = "Japanese", "English"', '''s = "Japanese", "English", "Chinese (Simplified)"
                if gxCN : s = "日语", "英语", "简体中文"''')
    return text.replace('cfg_language > 1', 'cfg_language > 2').replace('cfg_language = 1\n', 'cfg_language = 2\n')

def title(text):
    start = text.index('\t\tdialog ', text.index('\n*game_title\n'))
    end = text.index('\n', start)
    text = text[:start] + '''        if en {
    ''' + text[start:end] + '''
        }
        else {
            gxNoticeFile = gxLoc("notice-jp.bin", "notice-cn.bin")
            exist gxNoticeFile
            sdim gxNotice, strsize
            bload gxNoticeFile, gxNotice
            sdim gxCaption, 128
            gxWide 932, 0, VARIANT_TITLE, -1, gxCaption, 64
            gxBox hwnd, gxNotice, gxCaption, 0
        }''' + text[end:]
    start = text.index('\tif ( jp ) {\n\t\ts = "Restore an adventurer"')
    text = text[:start] + '''    if gxCN {
        s = "继续冒险", "创建冒险者", "继承冒险者", "访问 Elona 主页", "设置", "退出游戏"
    }
''' + text[start:].replace('if ( jp ) {','if ( jp & (gxCN == 0) ) {',2)
    return text

def localize(name, text):
    if name=='config':
        text=config(text)
    if name=='system':
        text=title(text)
    if name=='main':
        text=text.replace('#pack "scene1.hsp"', '''#pack "scene1.hsp"
#pack "scene-cn.hsp"
#pack "notice-cn.bin"
#pack "notice-jp.bin"''')
    else:
        text=text.replace('"scene1.hsp"', 'gxLoc("scene1.hsp","scene-cn.hsp")')
    text=re.sub(r'"data\\\\(board\.txt|book\.txt|exhelp\.txt|name\.csv|ndata\.csv|talk\.txt)"',
                lambda m: 'gxLoc('+m[0]+', "data\\\\cn\\\\'+m[1]+'")',text)
    text=text.replace('"manual_JP.txt"',r'gxLoc("manual_JP.txt","cn\\manual_JP.txt")')
    return re.sub(r'(?im)^([ \t]*)mes(?:@HSP)?[ \t]+',r'\1gxMes ',text)
