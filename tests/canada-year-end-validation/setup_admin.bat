@echo off
REM ===================================================================
REM  setup_admin.bat — One-time ODBC Driver 17 installation (Windows)
REM  Run as Administrator: Right-click -> "Run as administrator"
REM ===================================================================
setlocal

echo === Canada Year-End Validation — Admin Setup ===
echo.

REM 1. Check admin privileges
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: This script must be run as Administrator.
    echo Right-click setup_admin.bat and select "Run as administrator".
    echo.
    pause
    exit /b 1
)

REM 2. Check if ODBC Driver 17 is already installed
reg query "HKLM\SOFTWARE\ODBC\ODBCINST.INI\ODBC Driver 17 for SQL Server" >nul 2>&1
if %errorlevel% equ 0 (
    echo ODBC Driver 17 for SQL Server is already installed.
    echo No action needed. Run setup.bat to continue.
    echo.
    pause
    exit /b 0
)

REM 3. Download MSI
echo ODBC Driver 17 not found. Downloading installer...
powershell -Command "Invoke-WebRequest -Uri 'https://go.microsoft.com/fwlink/?linkid=2266538' -OutFile '%TEMP%\msodbcsql17.msi'"
if %errorlevel% neq 0 (
    echo ERROR: Download failed. Install manually from:
    echo   https://go.microsoft.com/fwlink/?linkid=2266538
    echo.
    pause
    exit /b 1
)

REM 4. Install silently
echo Installing ODBC Driver 17...
msiexec /i "%TEMP%\msodbcsql17.msi" /quiet /norestart IACCEPTMSODBCSQLLICENSETERMS=YES
if %errorlevel% neq 0 (
    echo ERROR: Installation failed (exit code %errorlevel%).
    echo Try installing manually: %TEMP%\msodbcsql17.msi
    echo.
    pause
    exit /b 1
)

REM 5. Verify installation
reg query "HKLM\SOFTWARE\ODBC\ODBCINST.INI\ODBC Driver 17 for SQL Server" >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Driver installed but not found in registry. Restart may be needed.
    echo.
    pause
    exit /b 1
)

echo.
echo === ODBC Driver 17 installed successfully ===
echo Now run setup.bat to set up the Python environment.
echo.
pause
