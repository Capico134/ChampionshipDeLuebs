@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul

:: 1. Ins Verzeichnis der Batch-Datei wechseln (NAS/Netzlaufwerk-sicher)
set "PROG_DIR=%~dp0"
pushd "%PROG_DIR%"

:: =========================================================================
:: 2. REQUIREMENTS-CHECK (Sauber ohne Fehlermeldung bei Erstausführung)
:: =========================================================================
if exist "requirements.txt" (
    powershell -NoProfile -Command "$cur = (Get-FileHash 'requirements.txt').Hash; $old = if (Test-Path '.requirements_hash') { (Get-Content '.requirements_hash' -Raw).Trim() } else { '' }; if ($cur -ne $old) { exit 1 } else { exit 0 }"
    
    if errorlevel 1 (
        echo [INFO] Neue oder geaenderte Modulanforderungen erkannt.
        echo Installiere benoetigte Pakete via pip...
        python -m pip install -r requirements.txt
        if not errorlevel 1 (
            powershell -NoProfile -Command "(Get-FileHash 'requirements.txt').Hash | Out-File -Encoding ascii -NoNewline '.requirements_hash'"
        )
        echo.
    )
)

:: =========================================================================
:: 3. FRAMEWORK ODER MEISTERSCHAFT PRUEFEN
:: =========================================================================
:: Standardwert definieren
set "PROGRAM=MeisterschaftDeLuebs.py"

:: Prüfen, ob config.ini existiert
if exist config.ini (
    :: Finde Zeilen, die EXAKT mit "StartFramework" beginnen (keine Leerzeichen davor!)
    for /f "tokens=1,2 delims==" %%A in ('findstr /i "^StartFramework" config.ini') do (
        
        :: Den Wert auf der rechten Seite nehmen und alle Leerzeichen entfernen
        set "VALUE=%%B"
        set "VALUE=!VALUE: =!"
        
        :: Prüfen, ob die ERSTEN 4 BUCHSTABEN "True" sind (das ignoriert unsichtbare Zeilenumbrüche!)
        if /i "!VALUE:~0,4!"=="True" (
            set "PROGRAM=StartFramework.py"
        )
    )
) else (
    echo [HINWEIS] Keine config.ini gefunden. Starte Standard-Modus.
)

:: =========================================================================
:: 4. HAUPTANWENDUNG STARTEN
:: =========================================================================
echo ==================================================
echo Starte: !PROGRAM!
echo ==================================================
echo.

python !PROGRAM!

popd
pause