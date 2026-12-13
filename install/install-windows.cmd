@echo off
REM =============================================================================
REM Bildungsprogramm – Windows Install Skript
REM =============================================================================
REM Installiert alle Abhaengigkeiten fuer die Flutter-Build-Umgebung unter Windows.
REM Startet die App nach erfolgreicher Installation.
REM
REM Verwendung (als Administrator in PowerShell oder CMD):
REM   .\install-windows.ps1   (PowerShell)
REM   oder doppelklick auf die .cmd-Datei
REM =============================================================================

setlocal EnableDelayedExpansion

echo ============================================================
echo   [BOOT] Bildungsprogramm -- Windows Installation
echo ============================================================
echo.

REM --- Hilfsfunktionen ---
set GREEN=
set YELLOW=
set RED=
set NC=

call :log "Pruefe Systemvoraussetzungen..."

REM =============================================================================
REM Schritt 1: Git installieren (falls nicht vorhanden)
REM =============================================================================
call :check_command git || (
    echo [WARN] Git nicht gefunden. Installiere Git mit Chocolatey...
    choco install git -y
    if !errorlevel! neq 0 (
        echo [WARN] Chocolatey nicht verfuegbar. Bitte manuell installieren:
        echo https://git-scm.com/download/win
    )
)

REM =============================================================================
REM Schritt 2: Flutter SDK herunterladen und installieren
REM =============================================================================
call :log "Pruefe Flutter SDK..."

where flutter >nul 2>nul
if !errorlevel! == 0 (
    echo [INFO] Flutter ist bereits installiert.
    flutter --version
) else (
    echo [INFO] Installiere Flutter SDK...

    REM Flutter SDK Download-Verzeichnis
    set FLUTTER_DIR=%USERPROFILE%\flutter
    set DOWNLOAD_URL=https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.24.3-stable.zip

    if not exist "%FLUTTER_DIR%" (
        mkdir "%FLUTTER_DIR%" 2>nul || (
            echo [ERROR] Verzeichnis konnte nicht erstellt werden: %FLUTTER_DIR%
            exit /b 1
        )

        echo [INFO] Lade Flutter SDK herunter...
        curl -L -o "%TEMP%\flutter.zip" %DOWNLOAD_URL% || (
            echo [ERROR] Flutter SDK Download fehlgeschlagen
            exit /b 1
        )

        echo [INFO] Entpacke Flutter SDK...
        powershell -Command "Expand-Archive -Path '%TEMP%\flutter.zip' -DestinationPath '%FLUTTER_DIR%\..' -Force"
        del "%TEMP%\flutter.zip"
        echo [INFO] Flutter SDK entpackt nach: %FLUTTER_DIR%
    )

    echo [INFO] Flutter wird zu PATH hinzugelegt...
    setx PATH "%PATH%;%FLUTTER_DIR%\bin" /M
    set PATH=%PATH%;%FLUTTER_DIR%\bin
)

REM =============================================================================
REM Schritt 3: Windows-spezifische Abhaengigkeiten (Visual Studio Build Tools)
REM =============================================================================
call :log "Installiere Visual Studio Build Tools..."

:: Pruefen ob Build Tools installiert sind
if not exist "C:\Program Files (x86)\Microsoft Visual Studio\Installer\vswhere.exe" (
    echo [INFO] Installiere Visual Studio Build Tools...
    curl -L -o "%TEMP%\vs_buildtools.exe" https://aka.ms/vs/17/release/vs_BuildTools.exe || (
        echo [WARN] Build Tools Download fehlgeschlagen
    )
    start "" "%TEMP%\vs_buildtools.exe" --add Microsoft.VisualStudio.Workload.VCTools --add Microsoft.Net.ComponentSet.4.8.1 --passive
) else (
    echo [INFO] Visual Studio Build Tools scheinen installiert zu sein.
)

REM =============================================================================
REM Schritt 4: Android SDK installieren
REM =============================================================================
call :log "Installiere Android SDK..."

set ANDROID_HOME=%USERPROFILE%\AppData\Local\Android\Sdk
if not exist "%ANDROID_HOME%" (
    echo [INFO] Android SDK wird erstellt: %ANDROID_HOME%
    mkdir "%ANDROID_HOME%"
)

REM =============================================================================
REM Schritt 4b: Video-Tools fuer Erklaer-Videos (ffmpeg, HyperFrames, Remotion)
REM =============================================================================
call :log "Richte Video-Tools ein (ffmpeg, HyperFrames, Remotion) ..."

where ffmpeg >nul 2>nul
if errorlevel 1 (
    where choco >nul 2>nul
    if !errorlevel! equ 0 (
        echo [INFO] Installiere ffmpeg mit Chocolatey...
        choco install ffmpeg -y
    )
)

where node >nul 2>nul
if errorlevel 1 (
    where choco >nul 2>nul
    if !errorlevel! equ 0 (
        echo [INFO] Installiere Node.js LTS mit Chocolatey...
        choco install nodejs-lts -y
    )
)

set "PROJECT_ROOT=%~dp0.."
set "API_DIR=%PROJECT_ROOT%\Backend\api"
if exist "%API_DIR%\package.json" (
    pushd "%API_DIR%"
    echo [INFO] Installiere HyperFrames und Remotion ...
    call npm ci --omit=dev
    if !errorlevel! neq 0 call npm install --omit=dev
    echo [INFO] Stelle Chrome fuer HyperFrames bereit ...
    call node node_modules\hyperframes\bin\hyperframes.mjs browser ensure
    popd
) else (
    echo [WARN] Backend\api\package.json nicht gefunden - Video-Tools uebersprungen.
)

echo.

REM =============================================================================
REM Schritt 5: Projekt initialisieren
REM =============================================================================
set PROJECT_ROOT=%~dp0..
set APP_DIR=%PROJECT_ROOT%\Projekt

cd /d "%APP_DIR%" || (
    echo [ERROR] Verzeichniswechsel fehlgeschlagen: %APP_DIR%
    exit /b 1
)

call :log "Installiere Flutter-Abhaengigkeiten..."
flutter pub get

echo.

REM =============================================================================
REM Schritt 6: Gerat-Pruefung
REM =============================================================================
call :log "Pruefe verfuegbare Gerate..."
flutter devices

echo.

REM =============================================================================
REM Schritt 7: Zusammenfassung
REM =============================================================================
echo ============================================================
echo   [INFO] Installation abgeschlossen!
echo ============================================================
echo.
echo Verfuegbare Befehle:
echo   flutter run                     → App starten
echo   flutter run -d chrome           → Im Browser starten
echo   flutter test                    → Tests ausfuehren
echo   flutter analyze                 → Code-Qualitaet pruefen
echo   flutter doctor                  → Flutter-Diagnose
echo.
echo ============================================================

pause
exit /b 0

REM --- Hilfslabel ---
:check_command
where %1 >nul 2>nul
if !errorlevel! == 0 (
    echo [INFO] %1 ist installiert.
    exit /b 0
)
exit /b 1

:log
echo. %~1
exit /b 0
