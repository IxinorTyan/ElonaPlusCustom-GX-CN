; The ten number keys and their modified bank are the existing save slots.
	goto *gxQuickEnd

*gxInitCommands
	; Negative entries store the key_buff action index, independent of the configured key.
	gxCommands = "", "", "鉴定", "上页", "下页", "取消", "帮助", "日志", "确认", "菜单", "北", "东北", "东", "东南", "南", "西南", "西", "西北", "技能", "关门", "魔法", "", "饮用", "阅读", "挥杖", "射击", "搜索", "瞄准", "挖掘", "", "等待", "背包", "放下", "拾取", "范围技能", "角色", "进食", "装备", "下楼", "上楼", "交互", "休息", "使用", "撞击", "打开", "浸泡", "祈祷", "献祭", "手记", "材料", "更多", "拾取", "特性", "查看", "交付", "", "", "快捷背包", "投掷", "返回", "", "", "弹药", "", "堆叠", "跳跃"
	return

#defcfunc gxSlotKey int slot
	if (slot >= 10 & cn) : return "Ctrl+" + (slot \ 10)
	return str(slot)

#defcfunc gxSlotName int entry
	if entry == 0 : return "—"
	if entry < 0 : return gxCommands(-entry)
	if entry >= 10000 : return cnvitemname(entry \ 10000)
	return skillname(entry)

#defcfunc gxFindSlot int entry, local found
	found = -1
	repeat RANGE_GDATA_SHORTCUT
		if gdata(STARTING_GDATA_SHORTCUT + cnt) == entry {
			found = cnt
			break
		}
	loop
	return found

#defcfunc gxOver int x0, int y0, int bw, int bh
	return (mousex >= x0 & mousex < x0 + bw & mousey >= y0 & mousey < y0 + bh)

#deffunc gxButton int x0, int y0, int bw, str caption, int active
	color 119, 85, 52
	boxf x0, y0, x0 + bw - 1, y0 + 31
	color 231, 211, 176
	if active : color 99, 61, 37
	boxf x0 + 1, y0 + 1, x0 + bw - 2, y0 + 30
	color 68, 42, 26
	if active : color 255, 232, 184
	pos x0 + bw / 2 - textWidth(caption) * 4, y0 + 8
	mes caption
	return

*gxCheckSlots
	if gxLastBank != gxBank : gxBarHover = -2
	gxLastBank = gxBank
	repeat 10
		gxEntry = gdata(STARTING_GDATA_SHORTCUT + gxBank * 10 + cnt)
		if gxEntry != gxShown(cnt) : gxBarHover = -2
		gxShown(cnt) = gxEntry
	loop
	return

*gxDrawQuick
	gsel 995
	font cfg_font1, 15, 1
	gmode 0
	repeat 6
		pos cnt * 192, 0
		gcopy 996, 40, 58, 192, GX_QUICK_H
	loop
	gmode 2
	window2 0, 0, GX_QUICK_W, GX_QUICK_H, 0, -1
	repeat 12
		gxQX = 82 + (cnt - 1) * 90
		gxLit = (gxHot == 16 + cnt)
		if (cnt == 0 | cnt == 11) {
			if cnt == 0 : gxQX = 0
			gxCaption = "切组 " + (gxBank + 1)
			if cnt == 11 : gxCaption = "绑定"
			window2 gxQX + 6, 12, 70, 32, 1, 1
			color 30, 15, 5
			pos gxQX + 41 - textWidth(gxCaption) * 4, 20
			bmes gxCaption, 255, 245 - gxLit * 35, 218 - gxLit * 110
			continue
		}
		if cnt > 1 {
			color 194, 170, 146
			line gxQX, 10, gxQX, 45
			color 255, 249, 229
			line gxQX + 1, 10, gxQX + 1, 45
		}
		gxDigit = cnt \ 10
		gxEntry = gxShown(gxDigit)
		gxCaption = gxSlotKey(gxBank * 10 + gxDigit)
		if gxBank {
			repeat 3
				pos gxQX + 18 + cnt * 10, 7
				gcopy 3, 0, 30, 10, 18
			loop
		}
		pos gxQX + 33 + gxBank * 15, 7
		gcopy 3, 0, 30, 24, 18
		color 50, 60, 80
		pos gxQX + 44 - textWidth(gxCaption) * 4, 8
		bmes gxCaption, 255, 248, 232
		gxCaption = gxSlotName(gxEntry)
		if textWidth(gxCaption) > 10 : gxCaption = textLeft(gxCaption, 8) + "…"
		color 54, 34, 20
		if gxEntry == 0 : color 168, 140, 112
		if gxLit {
			pos gxQX + 14 - gxBank * 10, 10
			gcopy 3, 49, 362, 13, 12
			color 151, 39, 17
		}
		pos gxQX + 45 - textWidth(gxCaption) * 4, 29
		mes gxCaption
	loop
	gsel 0
	return

*gxQuickClick
	key = ""
	if gxBarClick == 16 {
		gxPinned = 1 - gxBank
		return
	}
	sc = gxBank * 10 + ((gxBarClick - 16) \ 10)
	if (gxBarClick != 27 & gxBarEdit == 0 & gdata(STARTING_GDATA_SHORTCUT + sc) != 0) {
		key = "sc"
		return
	}
	gosub *gxBindings
	gxBarDirty = 1
	gosub *screen_draw
	key = ""
	return

; A candidate may replace an occupied key and also move from another key.
*gxAssign
	gxOld = gdata(STARTING_GDATA_SHORTCUT + sc)
	gxFrom = gxFindSlot(gxCandidate)
	gxAccepted = 0
	if (cn & gxCandidate != gxOld & (gxOld != 0 | gxFrom >= 0)) {
		gosub *gxConflict
		if gxAccepted == 0 : return
	}
	if gxFrom >= 0 : gdata(STARTING_GDATA_SHORTCUT + gxFrom) = 0
	if gxCandidate != gxOld : gdata(STARTING_GDATA_SHORTCUT + sc) = gxCandidate
	gxAccepted = 1
	gxBarDirty = 1
	snd SOUNDLIST_OK1
	return

*gxConflict
	gxTargetSlot = sc
	gxCX = (windoww - 512) / 2
	gxCY = (windowh - 192) / 2
	redraw 0
	gmode 2
	window2 gxCX, gxCY, 512, 192, 0, 0
	font cfg_font1, 18, 1
	color 151, 47, 26
	pos gxCX + 24, gxCY + 17
	mes "按键冲突"
	font cfg_font1, 16, 0
	color 64, 40, 28
	if gxOld != 0 {
		pos gxCX + 24, gxCY + 52
		mes gxSlotKey(sc) + " 已绑定「" + textLeft(gxSlotName(gxOld), 36) + "」"
	}
	gxChange = "绑定到 " + gxSlotKey(sc)
	if gxFrom >= 0 : gxChange = "从 " + gxSlotKey(gxFrom) + " 移至 " + gxSlotKey(sc)
	pos gxCX + 24, gxCY + 86
	mes "「" + textLeft(gxSlotName(gxCandidate), 27) + "」" + gxChange
	gxButton gxCX + 136, gxCY + 132, 112, "确认改绑", 1
	gxButton gxCX + 264, gxCY + 132, 112, "取消", 0
	redraw 1
	repeat
		await 16
		key_check
		if (key == key_cancel | click_right@MMAH) : break
		if (key == key_enter | (click_left@MMAH & gxOver(gxCX + 136, gxCY + 132, 112, 32))) {
			gxAccepted = 1
			break
		}
		if (click_left@MMAH & gxOver(gxCX + 264, gxCY + 132, 112, 32)) : break
	loop
	sc = gxTargetSlot
	return

*gxBindings
	gxPX = (windoww - 768) / 2
	gxPY = (inf_ver == 0) * inf_verh + (windowh - inf_verh - 512) / 2
	dim gxChoices, MAX_SKILL
	gxCount = 0
	repeat MAX_SKILL_ACTIVE - STARTING_SKILL_ACTIVE, STARTING_SKILL_ACTIVE
		if sdata(cnt, CHARA_PLAYER) != 0 {
			gxChoices(gxCount) = cnt
			gxCount++
		}
	loop
	repeat MAX_SKILL - STARTING_SKILL_SPACT
		if spact(cnt) == 1 {
			gxChoices(gxCount) = cnt + STARTING_SKILL_SPACT
			gxCount++
		}
	loop
	dim gxStarts, 4
	gxStarts(1) = gxCount
	repeat MAX_SPELL_COUNT
		if (spell(cnt) > 0 & spells(cnt) == 0) {
			gxChoices(gxCount) = cnt + STARTING_SKILL_SPELL
			gxCount++
		}
	loop
	gxStarts(2) = gxCount
	gxActions = 25, 27, 33, 30, 26, 40, 28, 43, 19, 41, 31, 35, 37, 48, 36, 22, 42, 58, 38, 39, 53, 62, 45, 46, 47, 23, 24, 44, 7, 65
	repeat length(gxActions)
		gxChoices(gxCount) = -gxActions(cnt)
		gxCount++
	loop
	gxStarts(3) = gxCount
	sdim gxTaken, 128, 10
	repeat length(key_buff)
		if (strlen(key_buff(cnt)) != 1 | gxCommands(cnt) == "") : continue
		gxDigit = int(key_buff(cnt))
		if key_buff(cnt) == str(gxDigit) : gxTaken(gxDigit) += " " + gxCommands(cnt)
	loop
	gxPage = 0
	gxTab = 2
	gxSelected = sc

*gxBindDraw
	gxFirst = gxStarts(gxTab)
	gxTotal = gxStarts(gxTab + 1) - gxFirst
	gxPages = (gxTotal + 9) / 10
	if gxPages == 0 : gxPages = 1
	redraw 0
	gmode 2
	window2 gxPX, gxPY, 768, 512, 0, 0
	font cfg_font1, 19, 1
	color 69, 40, 23
	pos gxPX + 24, gxPY + 21
	mes "快捷绑定"
	font cfg_font1, 15, 0
	pos gxPX + 142, gxPY + 24
	mes "选择按键，再点右侧项目绑定"
	gxButton gxPX + 652, gxPY + 16, 90, "关闭", 0
	color 95, 61, 38
	pos gxPX + 24, gxPY + 65
	mes "数字键"
	pos gxPX + 234, gxPY + 65
	mes "Ctrl / Shift + 数字键"
	gxButton gxPX + 466, gxPY + 56, 88, "动作", gxTab == 2
	gxButton gxPX + 560, gxPY + 56, 88, "技能", gxTab == 0
	gxButton gxPX + 654, gxPY + 56, 88, "魔法", gxTab == 1
	repeat 20
		gxIndex = cnt / 10 * 10 + ((cnt + 1) \ 10)
		gxX = gxPX + 24 + cnt / 10 * 210
		gxY = gxPY + 96 + cnt \ 10 * 33
		gxEntry = gdata(STARTING_GDATA_SHORTCUT + gxIndex)
		gxMarked = (gxSelected == gxIndex)
		color 235, 216, 183
		if gxMarked : color 107, 68, 42
		boxf gxX, gxY, gxX + 203, gxY + 30
		color 91, 50, 29
		if gxMarked : color 255, 234, 192
		pos gxX + 9, gxY + 8
		mes gxSlotKey(gxIndex)
		pos gxX + 67, gxY + 8
		mes textLeft(gxSlotName(gxEntry), 15)
		if (gxIndex < 10 & gxTaken(gxIndex \ 10) != "") {
			color 184, 45, 22
			if gxMarked : color 255, 179, 109
			pos gxX + 39, gxY + 8
			mes "!"
		}
	loop
	repeat 10
		gxI = gxPage * 10 + cnt
		if gxI >= gxTotal : break
		gxEntry = gxChoices(gxFirst + gxI)
		gxY = gxPY + 96 + cnt * 33
		color 234, 215, 180
		boxf gxPX + 466, gxY, gxPX + 741, gxY + 30
		color 65, 41, 27
		pos gxPX + 475, gxY + 8
		mes textLeft(gxSlotName(gxEntry), 24)
		gxFrom = gxFindSlot(gxEntry)
		if gxFrom >= 0 {
			color 142, 65, 29
			pos gxPX + 672, gxY + 8
			mes gxSlotKey(gxFrom)
		}
	loop
	if gxTotal == 0 {
		color 105, 78, 55
		pos gxPX + 499, gxPY + 111
		if gxTab : mes "暂无可绑定的魔法"
		if gxTab == 0 : mes "暂无可绑定的技能"
	}
	color 70, 41, 24
	pos gxPX + 24, gxPY + 437
	mes gxSlotKey(gxSelected) + "   " + textLeft(gxSlotName(gdata(STARTING_GDATA_SHORTCUT + gxSelected)), 29)
	if (gxSelected < 10 & gxTaken(gxSelected \ 10) != "") {
		color 158, 42, 21
		pos gxPX + 24, gxPY + 464
		mes "按键冲突：" + textLeft(gxTaken(gxSelected), 27)
	}
	gxButton gxPX + 334, gxPY + 445, 104, "解除绑定", 0
	if gxPages > 1 {
		gxButton gxPX + 466, gxPY + 445, 86, "上一页", 0
		gxButton gxPX + 656, gxPY + 445, 86, "下一页", 0
		color 85, 56, 35
		pos gxPX + 580, gxPY + 453
		mes "" + (gxPage + 1) + " / " + gxPages
	}
	redraw 1
	gxClosePage = 0
	repeat
		await 16
		key_check
		gxClosePage = (click_right@MMAH | key_escape | (key == key_cancel & key_shift == 0))
		if (click_left@MMAH & gxOver(gxPX + 652, gxPY + 16, 90, 32)) : gxClosePage = 1
		if gxClosePage : break
		if key == "sc" {
			gxSelected = sc
			break
		}
		if click_left@MMAH == 0 : continue
		if gxOver(gxPX + 24, gxPY + 96, 414, 330) {
			gxSelected = (mousex - gxPX - 24) / 210 * 10 + (((mousey - gxPY - 96) / 33 + 1) \ 10)
			break
		}
		if gxOver(gxPX + 466, gxPY + 56, 276, 32) {
			gxTab = ((mousex - gxPX - 466) / 94 + 2) \ 3
			gxPage = 0
			break
		}
		if gxOver(gxPX + 334, gxPY + 445, 104, 32) {
			gdata(STARTING_GDATA_SHORTCUT + gxSelected) = 0
			break
		}
		if gxOver(gxPX + 466, gxPY + 445, 86, 32) {
			gxPage = (gxPage + gxPages - 1) \ gxPages
			break
		}
		if gxOver(gxPX + 656, gxPY + 445, 86, 32) {
			gxPage = (gxPage + 1) \ gxPages
			break
		}
		if gxOver(gxPX + 466, gxPY + 96, 276, 330) {
			gxI = gxPage * 10 + (mousey - gxPY - 96) / 33
			if gxI >= gxTotal : continue
			sc = gxSelected
			gxCandidate = gxChoices(gxFirst + gxI)
			if gxCandidate != gdata(STARTING_GDATA_SHORTCUT + sc) : gosub *gxAssign
			if gdata(STARTING_GDATA_SHORTCUT + sc) == gxCandidate : gxPinned = sc / 10
			break
		}
	loop
	if gxClosePage == 0 : goto *gxBindDraw
	return

*gxQuickEnd
