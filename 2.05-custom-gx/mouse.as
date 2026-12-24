; Map input: keep the clicked tile fixed while the pointer moves over the menu.
	goto *gxMouseEnd

*gxReadTile
	gxMX = mousex
	gxMY = mousey
	gxMapTop = (inf_ver == 0) * inf_verh
	gxTileX = scx + (gxMX - inf_screenx) / inf_tiles
	gxTileY = scy + (gxMY - inf_screeny) / inf_tiles
	gxOnMap = (gxMX >= 0 & gxMX < windoww & gxMY >= gxMapTop & gxMY < gxMapTop + windowh - inf_verh)
	gxOnMap &= (gxTileX >= 0 & gxTileX < mdata(MDATA_WIDTH) & gxTileY >= 0 & gxTileY < mdata(MDATA_HEIGHT))
	return

; Draw inside the visible part of the tile, including the cut-off top row.
#deffunc gxTileFrame int tileX, int tileY, local leftX, local topY, local rightX, local bottomY, local arm, local cornerX, local cornerY, local barX, local barY
	leftX = (tileX - scx) * inf_tiles + inf_screenx
	topY = (tileY - scy) * inf_tiles + inf_screeny
	rightX = limit(leftX + inf_tiles, 0, windoww) - 2
	bottomY = limit(topY + inf_tiles, 0, (inf_ver == 0) * inf_verh + windowh - inf_verh) - 2
	leftX = limit(leftX, 0, windoww) + 1
	topY = limit(topY, (inf_ver == 0) * inf_verh, windowh) + 1
	arm = limit((rightX - leftX) / 2, 0, 11)
	arm = limit((bottomY - topY) / 2, 0, arm)
	if arm < 2 : return
	repeat 4
		cornerX = leftX + (rightX - leftX - arm) * (cnt & 1)
		cornerY = topY + (bottomY - topY - arm) * (cnt / 2)
		barX = cornerX + (arm - 3) * (cnt & 1)
		barY = cornerY + (arm - 3) * (cnt / 2)
		color 40, 26, 13
		boxf cornerX, barY, cornerX + arm, barY + 3
		boxf barX, cornerY, barX + 3, cornerY + arm
		color 255, 226, 116
		boxf cornerX + 1, barY + 1, cornerX + arm - 1, barY + 2
		boxf barX + 1, cornerY + 1, barX + 2, cornerY + arm - 1
	loop
	return

; Both strips share one offscreen bitmap, separate from the map and menu buffers.
*gxUpdateBars
	if cfg_mmah_mouseoperation == 0 {
		gxSetBars 0
		return
	}
	if gxBarDC == 0 {
		buffer 997, GX_BAR_W * 2, GX_BAR_H
		gxBarDC = hdc
		font cfg_font1, 16, 1
		buffer 995, GX_QUICK_W, GX_QUICK_H
		gxQuickDC = hdc
		dim gxShown, 10
		sdim gxBarText, 16, 16
		gxBarText = "角色", "背包", "装备", "手记", "进食", "饮用", "使用", "菜单", "射击", "魔法", "技能", "拾取", "搜索", "等待", "休息", "更多"
		; Cache the two scrolls below the source art. Only the labels change during play.
		buffer 996, 272, 192 + GX_BAR_H
		picload exedir + "graphic\\ie_scroll.bmp", 1
		gmode 0
		repeat 10
			pos 0, 192 + cnt * 60
			gcopy 3, 496, 532, GX_BAR_W, 60
		loop
		gmode 2
		repeat 2
			gxBX = cnt * 66
			gxSrc = cnt * (268 - 66)
			pos gxBX, 192
			gcopy 996, gxSrc, 0, 66, 24
			pos gxBX, 192 + 576
			gcopy 996, gxSrc, 168, 66, 24
			gxEdge = 12 - cnt * 24
			pos gxBX, 192 + 24
			gcopy 996, gxSrc + gxEdge, 24, 66, 40
			repeat 7
				pos gxBX, 192 + 64 + cnt * 68
				gcopy 996, gxSrc + gxEdge, 56, 66, 68
			loop
			pos gxBX, 192 + 540
			gcopy 996, gxSrc + gxEdge, 132, 66, 36
		loop
		repeat 7
			gxBY = 192 + 98 + cnt * 64 + (cnt >= 3) * 10 + (cnt >= 4) * 10
			color 181, 158, 130
			line 24, gxBY, 107, gxBY
			color 246, 231, 200
			line 24, gxBY + 1, 107, gxBY + 1
		loop
		pos 54, 192 + 292
		gcopy 3, 120, 360, 24, 16
		gmode 0
		pos GX_BAR_W, 192
		gcopy 996, 0, 192, GX_BAR_W, GX_BAR_H
		gxIcons = 11, 8, 10, 15, 2, 0, 5, 19, -1, 13, 14, 4, 7, -2, -3, 9
		repeat 16
			gxBX = cnt / 8 * GX_BAR_W + 15
			gxBY = 192 + 42 + (cnt \ 8) * 64 + (cnt \ 8 / 4) * 20
			gmode 2
			; Skip the atlas row shared with the keyboard labels.
			pos gxBX, gxBY + 2
			gxIcon = gxIcons(cnt)
			if gxIcon < 0 : gxIcon = 9
			gcopy 3, 288 + gxIcon * 48, 50, 48, 44
			if gxIcons(cnt) >= 0 : continue
			; Keep the menu diamond around the bow, hourglass and bed.
			pos gxBX + 24, gxBY + 24
			gmode 0, 26, 26
			grotate 3, 498, 532, 0.785398, 26, 26
			gmode 2
			if gxIcons(cnt) == -2 {
				pos gxBX + 12, gxBY + 12
				gcopy 3, 72, 392, 24, 24
			} else {
				pos gxBX + 24, gxBY + 24
				gmode 2, inf_tiles, inf_tiles
				if gxIcons(cnt) == -1 : grotate 1, 21 * inf_tiles, inf_tiles, 0, 32, 32
				if gxIcons(cnt) == -3 : grotate 1, 0, 2 * inf_tiles, 0, 26, 26
			}
		loop
		gsel 0
		gxBarHover = -2
	}
	gxSetBars gxBarDC, gxQuickDC
	gxHot = gxBarHit()
	if ginfo(2) != 0 : gxHot = -1
	gxBank = gxPinned
	if ( key_ctrl | key_shift ) : gxBank = 1
	if ( gxBank != gxLastBank | gxBarDirty ) : gosub *gxCheckSlots
	if gxBarDirty {
		gosub *gxUnderfoot
		gxLabel = "搜索"
		if ( gxFeature >= CELL_FEATURE_SAMPLING_SPOT_DETECTION & gxFeature <= CELL_FEATURE_SAMPLING_SPOT_GARDENING ) : gxLabel = "采集"
		if gxHere == key_godown : gxLabel = "下楼"
		if mdata(MDATA_TYPE) == MAP_TYPE_WORLD : gxLabel = "进入"
		if gxHere == key_goup : gxLabel = "上楼"
		if gxHere == key_open : gxLabel = "开箱"
		if gxHere == key_dip : gxLabel = "浸泡"
		if gxHere == key_offer : gxLabel = "献祭"
		if gxHere == key_pray : gxLabel = "祈祷"
		if gxHere == key_use : gxLabel = "使用"
		if gxHere == key_read : gxLabel = "阅读"
		if gxBarText(12) != gxLabel : gxBarHover = -2
		gxBarText(12) = gxLabel
		gxBarDirty = 0
	}
	if gxHot == gxBarHover : return
	if ( (gxHot >= 16 & gxHot < 28) | (gxBarHover >= 16 & gxBarHover < 28) | gxBarHover == -2 ) : gosub *gxDrawQuick
	gsel 997
	gmode 0
	pos 0, 0
	gcopy 996, 0, 192, GX_BAR_W * 2, GX_BAR_H
	gmode 2
	if gxSL {
		font cfg_font1, 14, 1
		repeat 2
			gxBX = cnt * GX_BAR_W
			color 55, 33, 18
			if gxHot == 28 + cnt : color 151, 39, 17
			pos gxBX + 42, 7
			if cnt == 0 : mes "快存 F1"
			if cnt == 1 {
				pos gxBX + 38, 7
				mes "最近存档"
			}
		loop
		font cfg_font1, 16, 1
	}
	repeat 16
		gxBX = cnt / 8 * GX_BAR_W
		gxBY = 39 + (cnt \ 8) * 64 + (cnt \ 8 / 4) * 20
		color 54, 34, 20
		if cnt == gxHot {
			pos gxBX + 101, gxBY + 21
			gcopy 3, 49, 362, 13, 12
			color 151, 39, 17
		}
		pos gxBX + 66, gxBY + 19
		mes gxBarText(cnt)
	loop
	gsel 0
	gxBarHover = gxHot
	gxRefreshBars
	return

*gxMapMouse
	gxAimed = 0
	mousemove = 0
	if gxBarClick >= 0 {
		gxWalking = 0
		if ( gdata(GDATA_FLAG_MAIN) >= 875 & gdata(GDATA_FLAG_MAIN) < 900 ) : return
		if gxBarClick >= 16 {
			gosub *gxQuickClick
			return
		}
		gxBarKeys = key_charainfo, key_inventory, key_wear, key_journal, key_eat, key_drink, key_use, key_save, key_fire, key_cast, key_skill, key_get, key_enter, key_wait, key_rest, key_quick
		key = gxBarKeys(gxBarClick)
		return
	}
	getkey gxDownLeft, 1
	if ( gxDownLeft == 0 ) : gxWalking = 0
	if ( click_right@MMAH ) : gxWalking = 0
	if ( click_left@MMAH == 0 & click_right@MMAH == 0 & gxWalking == 0 ) : return
	gosub *gxReadTile
	if ( gxMX < 0 | gxMX >= windoww | gxMY < 0 | gxMY >= windowh ) {
		gxWalking = 0
		return
	}
	if ( gxMY >= inf_ver & gxMY < inf_ver + inf_verh ) {
		gxWalking = 0
		if ( click_left@MMAH & gxMX >= inf_msgx & gxMY >= inf_msgy & gxMY < inf_msgy + inf_msgh ) : key = key_msglog
		if ( click_right@MMAH ) : key = key_quick
		return
	}
	gxDX = gxTileX - cdata(CDATA_X, CHARA_PLAYER)
	gxDY = gxTileY - cdata(CDATA_Y, CHARA_PLAYER)
	gxNear = (abs(gxDX) <= 1 & abs(gxDY) <= 1)
	gxSelf = (gxDX == 0 & gxDY == 0)
	; Use eight sectors for distant clicks, but keep adjacent tiles exact.
	if ( abs(gxDX) * 100 < abs(gxDY) * 41 ) : gxDX = 0
	if ( abs(gxDY) * 100 < abs(gxDX) * 41 ) : gxDY = 0
	gxDirections = key_northwest, key_north, key_northeast, key_west, key_enter, key_east, key_southwest, key_south, key_southeast
	gxStep = gxDirections(4 + limit(gxDY, -1, 1) * 3 + limit(gxDX, -1, 1))
	if ( click_right@MMAH ) {
		if ( gdata(GDATA_FLAG_MAIN) >= 875 & gdata(GDATA_FLAG_MAIN) < 900 ) : return
		if gxOnMap == 0 : return
		gosub *gxMapMenu
		return
	}
	if ( click_left@MMAH ) {
		gxWalking = (gxNear == 0)
		gxNextStep = timeGetTime() + 300
		key = gxStep
		return
	}
	if ( gxSelf | key != "" ) {
		gxWalking = 0
		return
	}
	if ( timeGetTime() - gxNextStep >= 0 ) {
		gxNextStep = timeGetTime() + 120
		key = gxStep
	}
	return

#deffunc gxChoice str gxJPLabel, str gxENLabel, str gxCNLabel, str gxCommand, int gxAim
	gxLabels(gxRows) = lang3(gxJPLabel, gxENLabel, gxCNLabel)
	gxKeys(gxRows) = gxCommand
	gxDirect(gxRows) = gxAim
	gxRows++
	return

*gxMapMenu
	sdim gxLabels, 48, 20
	sdim gxKeys, 8, 20
	dim gxDirect, 20
	gxRows = 0
	gxWorld = (mdata(MDATA_TYPE) == MAP_TYPE_WORLD)
	if ( gxSelf ) {
		cell_featread gxTileX, gxTileY
		if ( gxWorld | feat(1) == CELL_FEATURE_DOWNSTAIRS ) {
			gxChoice "入る・降りる", "Enter / descend", "进入 / 下楼", key_godown, 0
		} else {
			if ( feat(1) == CELL_FEATURE_UPSTAIRS ) {
				gxChoice "上る", "Go upstairs", "上楼", key_goup, 0
			} else {
				gxChoice "足元を調べる", "Use here", "脚下交互", key_enter, 0
			}
		}
		if ( gxWorld == 0 ) {
			gxChoice "拾う", "Pick up", "拾取", key_get, 0
			gxChoice "置く", "Drop", "放下", key_drop, 0
			gxChoice "開ける", "Open", "打开容器", key_open, 0
		}
		gxChoice "休息", "Rest", "休息", key_rest, 0
	} else {
		if ( gxNear & gxWorld == 0 ) {
			gxNPC = charaIsVisible(map(gxTileX, gxTileY, MAP_CHARA_INDEX_PLUS_ONE) - 1)
			cell_featread gxTileX, gxTileY
			if ( gxNPC > 0 ) {
				gxChoice "干渉", "Interact", "交互 / 对话", key_interact, 1
				gxChoice "渡す", "Give", "交付物品", key_give, 1
			} else {
				if ( feat(1) == CELL_FEATURE_DOOR_OPENED ) : gxChoice "閉める", "Close door", "关门", key_close, 1
				if ( feat(1) == CELL_FEATURE_DOOR_CLOSED ) {
					gxChoice "開ける", "Open door", "开门", gxStep, 0
				} else {
					if ( chipm(CHIPM_ATTRIB, map(gxTileX, gxTileY, MAP_TILE_ID)) & CHIPM_ATTRIB_CANT_PASS ) {
						gxChoice "掘る", "Dig", "挖掘", key_dig, 1
					} else {
						gxChoice "移動", "Move", "移动", gxStep, 0
					}
				}
			}
			gxChoice "体当たり", "Bash", "撞击", key_bash, 1
		} else {
			gxChoice "一歩進む", "Step towards", "朝这里走一步", gxStep, 0
		}
		if ( gxWorld == 0 ) : gxChoice "照準", "Aim here", "瞄准这里", key_target, 1
	}
	gxChoice "待機", "Wait one turn", "等待一回合", key_wait, 0
	gxChoice "所持品", "Inventory", "背包", key_inventory, 0
	gxChoice "装備", "Equipment", "装备", key_wear, 0
	if ( gxWorld == 0 ) {
		gxChoice "技能", "Skills", "技能", key_skill, 0
		gxChoice "魔法", "Spells", "魔法", key_cast, 0
	}
	gxChoice "コマンド", "More actions", "更多指令", key_quick, 0
	gxChoice "メニュー", "Game menu", "游戏菜单", key_save, 0

	gxMenuW = 176
	gxRowH = 26
	gxMenuH = gxRows * gxRowH + 24
	gxMenuX = gxMX + 12
	if ( gxMenuX + gxMenuW > windoww ) : gxMenuX = gxMX - gxMenuW - 12
	gxMenuY = limit(gxMY - 24, gxMapTop, gxMapTop + windowh - inf_verh - gxMenuH - 16)
	gxLast = -2
	snd SOUNDLIST_POP2
	repeat
		await 12
		key_check 1
		gxHover = -1
		gxLocalX = mousex - gxMenuX
		gxLocalY = mousey - gxMenuY - 12
		if ( gxLocalX >= 10 & gxLocalX < gxMenuW - 10 & gxLocalY >= 0 & gxLocalY < gxRows * gxRowH ) : gxHover = gxLocalY / gxRowH
		if ( gxHover != gxLast ) {
			redraw 0
			gxTileFrame gxTileX, gxTileY
			gmode 2
			window2 gxMenuX, gxMenuY, gxMenuW, gxMenuH, 0, 0
			font lang(cfg_font1, cfg_font2), 16, 0
			repeat gxRows
				gxRowY = gxMenuY + 12 + cnt * gxRowH
				color 58, 40, 27
				if ( cnt == gxHover ) {
					color 103, 63, 37
					boxf gxMenuX + 10, gxRowY, gxMenuX + gxMenuW - 11, gxRowY + gxRowH - 1
					color 255, 246, 209
				}
				pos gxMenuX + 21, gxRowY + 4
				mes gxLabels(cnt)
			loop
			redraw 1
			gxLast = gxHover
		}
		if ( ginfo(2) != 0 | click_right@MMAH | key == key_cancel ) {
			gxHover = -1
			break
		}
		if ( click_left@MMAH | (key == key_enter & gxHover >= 0) ) : break
	loop
	click_left@MMAH = 0
	click_right@MMAH = 0
	gosub *screen_draw
	key = ""
	if ( gxHover >= 0 ) {
		key = gxKeys(gxHover)
		gxAimed = gxDirect(gxHover)
	}
	return

*gxMouseEnd
