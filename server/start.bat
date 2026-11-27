@echo off
setlocal
cd /d "%~dp0"

REM --- Heap: 4G is plenty for a small server; raise only if you have the RAM free ---
set "MEM=4G"

REM --- Java: prefer the bootstrap-installed JDK 25, else JAVA_HOME, else PATH ---
set "JAVA=%~dp0..\tools\java25\bin\java.exe"
if not exist "%JAVA%" if defined JAVA_HOME set "JAVA=%JAVA_HOME%\bin\java.exe"
if not exist "%JAVA%" set "JAVA=java"

echo Using Java: %JAVA%
echo Starting Paper 26.3 with %MEM% heap...

"%JAVA%" -Xms%MEM% -Xmx%MEM% ^
 -XX:+UseG1GC -XX:+ParallelRefProcEnabled -XX:MaxGCPauseMillis=200 ^
 -XX:+UnlockExperimentalVMOptions -XX:+DisableExplicitGC -XX:+AlwaysPreTouch ^
 -XX:G1NewSizePercent=30 -XX:G1MaxNewSizePercent=40 -XX:G1HeapRegionSize=8M ^
 -XX:G1ReservePercent=20 -XX:G1HeapWastePercent=5 -XX:G1MixedGCCountTarget=4 ^
 -XX:InitiatingHeapOccupancyPercent=15 -XX:G1MixedGCLiveThresholdPercent=90 ^
 -XX:G1RSetUpdatingPauseTimePercent=5 -XX:SurvivorRatio=32 ^
 -XX:+PerfDisableSharedMem -XX:MaxTenuringThreshold=1 ^
 -Dusing.aikars.flags=https://mcflags.emc.gs -Daikars.new.flags=true ^
 -jar paper-26.3.jar nogui

echo.
echo Server stopped (exit code %ERRORLEVEL%).
pause
