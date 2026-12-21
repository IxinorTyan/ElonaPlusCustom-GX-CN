@echo off
setlocal
pushd "%~dp0.local" || exit /b 1
"%SystemRoot%\Microsoft.NET\Framework\v4.0.30319\csc.exe" /nologo /platform:x86 /out:Compile.exe "..\zh\Compile.cs" && python -X utf8 "..\zh\build.py"
set "buildStatus=%errorlevel%"
popd
exit /b %buildStatus%
