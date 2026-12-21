; Text and filenames are UTF-8 in HSP3UTF. Only Win32 W APIs take UTF-16.
#uselib "kernel32.dll"
#func gxWide "MultiByteToWideChar" int,int,str,int,var,int
#func gxFileAttributesW "GetFileAttributesW" var
#func gxCreateDirectoryW "CreateDirectoryW" var,int
	goto *unicodeReady

#defcfunc gxPathExists str gxPath
	sdim gxWidePath, (strlen(gxPath) + 1) * 2
	gxWide 65001, 0, gxPath, -1, gxWidePath, strlen(gxPath) + 1
	gxFileAttributesW gxWidePath
	return (stat != -1)

#defcfunc lang3 str japaneseText, str englishText, str chineseText
	if cn : return chineseText
	if en : return englishText
	return japaneseText

#defcfunc localText str originalText, str translatedText
	if cn : return translatedText
	return originalText

#defcfunc utfBytes int leadByte
	return 1 + (leadByte >= 192) + (leadByte >= 224) + (leadByte >= 240)

; Layout uses half-width columns. Slicing and file I/O use byte offsets.
#defcfunc textWidth str widthText, local widthBuf, local widthPos, local widthCols, local widthByte
	widthBuf = widthText
	repeat
		widthByte = peek(widthBuf, widthPos)
		if widthByte == 0 : break
		widthCols += 1 + (widthByte >= 192)
		widthPos += utfBytes(widthByte)
	loop
	return widthCols

#defcfunc fitBytes str fitText, int fitCols, int fitWrap, local fitBuf, local fitPos, local fitByte, local fitChar, local remaining, local punctuation
	remaining = fitCols
	fitBuf = fitText
	repeat
		fitByte = peek(fitBuf, fitPos)
		if fitByte == 0 : break
		if ( fitWrap & fitByte == 10 ) : return fitPos + 1
		remaining -= 1 + (fitByte >= 192)
		if ( remaining < 0 & fitPos > 0 ) {
			if fitWrap {
				fitChar = strmid(fitBuf, fitPos, utfBytes(fitByte))
				punctuation = "。，、」』！？…：；）”"
				if instr(punctuation, 0, fitChar) >= 0 : fitPos += utfBytes(fitByte)
			}
			break
		}
		fitPos += utfBytes(fitByte)
	loop
	return fitPos

#defcfunc textLeft str leftText, int leftCols, local leftBuf
	leftBuf = leftText
	return strmid(leftBuf, 0, fitBytes(leftBuf, leftCols, 0))

*unicodeReady
