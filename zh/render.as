; HSP 3.6 stores strings in CP932. Draw with the Unicode API regardless of ACP.
#uselib "kernel32.dll"
#func gxWide "MultiByteToWideChar" int,int,str,int,var,int
#func gxFileAttributesW "GetFileAttributesW" var
#func gxCreateDirectoryW "CreateDirectoryW" var,int
#uselib "gdi32.dll"
#func gxText "TextOutW" int,int,int,var,int
#func gxInk "SetTextColor" int,int
#func gxBackground "SetBkMode" int,int
#func gxSize "GetTextExtentPoint32W" int,var,int,var

    goto *gxReady
#defcfunc gxLoc str gxOriginal, str gxChinese
    if gxCN : return gxChinese
    return gxOriginal

#defcfunc gxPathExists str gxPath
    sdim gxWidePath, (strlen(gxPath) + 1) * 2
    gxWide 932, 0, gxPath, -1, gxWidePath, strlen(gxPath) + 1
    gxFileAttributesW gxWidePath
    return (stat != -1)

#deffunc gxMes str gxString
    if en {
        mes@HSP gxString
        return
    }
    dim gxXY, 2
    gxSize hdc, gxSpace, 1, gxXY
    gxBackground hdc, 1
    gxInk hdc, ginfo_r + (ginfo_g << 8) + (ginfo_b << 16)
    gxSource = gxString
    split gxSource, "\n", gxLines
    gxCount = stat
    sdim gxBuf, (strlen(gxString) + 1) * 2
    repeat gxCount
        gxWide 932, 0, gxLines(cnt), -1, gxBuf, strlen(gxString) + 1
        gxChars = stat - 1
        gxText hdc, ginfo(22), ginfo(23), gxBuf, gxChars
        pos@HSP ginfo(22), ginfo(23) + gxXY(1)
    loop
    return

*gxReady
gxSpace = 32
