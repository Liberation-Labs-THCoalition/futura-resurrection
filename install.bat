@echo off
echo ============================================
echo  Singer Futura CE-100/CE-200 Resurrection Kit
echo  For machines orphaned by discontinued software
echo ============================================
echo.

:: Check admin
net session >/dev/null 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Please run as Administrator
    echo Right-click this file and select "Run as administrator"
    pause
    exit /b 1
)

:: Set install directory
set INSTALL_DIR=C:\Futura
echo Installing to %INSTALL_DIR%...
mkdir "%INSTALL_DIR%" 2>/dev/null

:: Copy application files
echo.
echo [1/4] Copying Futura application files...
echo   You need the original Futura application files (futura.exe, etc.)
echo   from your Singer Futura CD or an existing installation.
echo   Place them in %INSTALL_DIR% before continuing.
echo.

:: Copy stub DLLs
echo [2/4] Installing compatibility DLLs...
copy /Y "%~dp0dlls\stubs\*" "%INSTALL_DIR%\" >/dev/null
copy /Y "%~dp0dlls\shims\*" "%INSTALL_DIR%\" >/dev/null
copy /Y "%~dp0dlls\real\*" "%INSTALL_DIR%\" >/dev/null
echo   Done.

:: Install WINTAB32 to system
echo [3/4] Installing system DLLs...
copy /Y "%~dp0dlls\stubs\WINTAB32.dll" "%SystemRoot%\System32\" >/dev/null
echo   Done.

:: Import registry keys
echo [4/4] Setting up registry...
regedit /s "%~dp0registry\futura-registry.reg"
echo   Done.

:: Set PATH for this session
set PATH=%INSTALL_DIR%;%PATH%

echo.
echo ============================================
echo  Installation complete!
echo.
echo  To run Futura:
echo    1. Open a Command Prompt
echo    2. cd %INSTALL_DIR%
echo    3. set PATH=%INSTALL_DIR%;%%PATH%%
echo    4. futura.exe
echo.
echo  Or use the included launcher:
echo    run-futura.bat
echo ============================================
pause
