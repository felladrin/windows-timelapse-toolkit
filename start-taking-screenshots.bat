@ECHO off

IF NOT EXIST "%cd%\screenshots" MKDIR "%cd%\screenshots"

FOR /F "tokens=* usebackq" %%i IN ("%cd%\config.ini") DO SET %%i

FOR /f %%a IN ('powershell -NoProfile -Command "Get-Date -Format yyyyMMddHHmmss"') DO SET DTS=%%a
SET SessionId=%DTS:~0,4%-%DTS:~4,2%-%DTS:~6,2%_%DTS:~8,2%-%DTS:~10,2%-%DTS:~12,2%

IF NOT EXIST "%cd%\screenshots\%SessionId%" MKDIR "%cd%\screenshots\%SessionId%"

ECHO Started Taking Screenshots...
ECHO/
ECHO A screenshot will be taken every %ScreenshotInterval% seconds and saved to the following folder:
ECHO %cd%\screenshots\%SessionId%

IF %UseRBTray%==true (
	IF NOT EXIST "%cd%\tools\RBTray.exe" (
		ECHO Info: RBTray is missing. If you want to be able to minimize this window to the system tray, please 
		ECHO download RBTray from http://rbtray.sourceforge.net and place 'RBTray.exe' and 'RBHook.dll' in the folder %cd%\tools
	) ELSE (
		TASKLIST /NH /FI "IMAGENAME eq RBTray.exe" | FIND /I "RBTray.exe" >NUL || (
			REM RBTray keeps running after this script is stopped, and while it runs Windows won't
			REM let this folder be renamed or deleted. This watcher runs in its own console, so it
			REM survives Ctrl+C: it waits for this script to end, then asks RBTray to exit itself.
			REM The watcher inherits this folder as its working directory, hence .\tools below.
			START "" "%cd%\tools\RBTray.exe"
			START "RBTray watchdog" /MIN powershell -NoProfile -WindowStyle Hidden -Command "Get-CimInstance Win32_Process | Where-Object ProcessId -eq $PID | Select-Object -ExpandProperty ParentProcessId | ForEach-Object { Wait-Process -Id $_ -ErrorAction SilentlyContinue; Get-Process RBTray -ErrorAction SilentlyContinue | Select-Object -First 1 | ForEach-Object { .\tools\RBTray.exe --exit } }"
		)
		ECHO/
		ECHO To hide this window in the system tray press the minimize button with the RIGHT Mouse Button.
	)
)

SET /A Counter=0

:loop

TIMEOUT /nobreak /t %ScreenshotInterval%

FOR /f %%a IN ('powershell -NoProfile -Command "Get-Date -Format yyyyMMddHHmmss"') DO SET DTS=%%a
SET DateTime=%DTS:~0,4%-%DTS:~4,2%-%DTS:~6,2%_%DTS:~8,2%-%DTS:~10,2%-%DTS:~12,2%

SET /A Counter+=1

IF %UsePictureCounter%==true (
	SET ScreenshotPath=%cd%\screenshots\%SessionId%\%Counter%.jpg
) ELSE (
	SET ScreenshotPath=%cd%\screenshots\%SessionId%\%DateTime%.jpg
)

CALL "%cd%\tools\screenCapture.bat" "%ScreenshotPath%"

GOTO loop
