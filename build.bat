@echo off
setlocal
cd /d "%~dp0"
title JebCasino - budowanie moda

set "TOOLS=%~dp0.tools"
set "JDK=%TOOLS%\jdk"
set "GRADLE_VER=9.2.1"
set "GRADLE=%TOOLS%\gradle-%GRADLE_VER%"

if not exist "%TOOLS%" mkdir "%TOOLS%"

rem ---------- 1/3 Java 21 ----------
if exist "%JDK%\bin\java.exe" goto :mam_java
echo [1/3] Pobieram Java 21 (Temurin)...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -UseBasicParsing 'https://api.adoptium.net/v3/binary/latest/21/ga/windows/x64/jdk/hotspot/normal/eclipse' -OutFile '%TOOLS%\jdk.zip'"
if errorlevel 1 goto :blad
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; Expand-Archive -Force '%TOOLS%\jdk.zip' '%TOOLS%\jdk-tmp'; $d=Get-ChildItem '%TOOLS%\jdk-tmp' -Directory | Select-Object -First 1; Move-Item $d.FullName '%JDK%'; Remove-Item -Recurse -Force '%TOOLS%\jdk-tmp','%TOOLS%\jdk.zip'"
if errorlevel 1 goto :blad
:mam_java

rem ---------- 2/3 Gradle ----------
if exist "%GRADLE%\bin\gradle.bat" goto :mam_gradle
echo [2/3] Pobieram Gradle %GRADLE_VER%...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -UseBasicParsing 'https://services.gradle.org/distributions/gradle-%GRADLE_VER%-bin.zip' -OutFile '%TOOLS%\gradle.zip'"
if errorlevel 1 goto :blad
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ProgressPreference='SilentlyContinue'; Expand-Archive -Force '%TOOLS%\gradle.zip' '%TOOLS%'; Remove-Item -Force '%TOOLS%\gradle.zip'"
if errorlevel 1 goto :blad
:mam_gradle

rem ---------- strona: jesli obok folderu mod jest index.html, uzyj jej w modzie ----------
if exist "%~dp0..\index.html" copy /y "%~dp0..\index.html" "%~dp0src\main\resources\web\index.html" >nul

rem ---------- 3/3 budowanie ----------
set "JAVA_HOME=%JDK%"
set "PATH=%JDK%\bin;%PATH%"
echo [3/3] Buduje moda. Za pierwszym razem trwa to kilka minut (Gradle pobiera Minecrafta i biblioteki).
call "%GRADLE%\bin\gradle.bat" build --no-daemon --console=plain
if errorlevel 1 goto :blad

if not exist "%~dp0dist" mkdir "%~dp0dist"
powershell -NoProfile -Command "Get-ChildItem '%~dp0build\libs\*.jar' | Where-Object { $_.Name -notmatch 'sources|dev' } | Copy-Item -Destination '%~dp0dist' -Force"
echo.
echo ==================================================
echo  GOTOWE! Mod jest w folderze: dist
echo  Wrzuc plik .jar do .minecraft\mods (potrzebny Fabric Loader + Fabric API)
echo ==================================================
pause
exit /b 0

:blad
echo.
echo ==================================================
echo  BLAD! Przewin wyzej i zobacz co poszlo nie tak.
echo  Najczesciej: brak internetu albo antywirus blokuje pobieranie.
echo ==================================================
pause
exit /b 1
