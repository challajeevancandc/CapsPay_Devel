@echo off
REM ===================================================================
REM  setup.bat — Developer setup for Canada Year-End Validation tests
REM  No admin required. Run from tests\canada-year-end-validation\
REM ===================================================================
setlocal

cd /d "%~dp0"
echo === Canada Year-End Validation — Setup ===
echo.

REM 1. Check Python
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Python not found. Install Python 3.9+ and add to PATH.
    echo   https://www.python.org/downloads/
    echo.
    pause
    exit /b 1
)
echo Python found:
python --version
echo.

REM 2. Check ODBC Driver 17
reg query "HKLM\SOFTWARE\ODBC\ODBCINST.INI\ODBC Driver 17 for SQL Server" >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: ODBC Driver 17 for SQL Server is not installed.
    echo Run setup_admin.bat first (as Administrator).
    echo.
    pause
    exit /b 1
)
echo ODBC Driver 17 found.
echo.

REM 3. Create fresh virtual environment
if exist .venv (
    echo Removing old virtual environment...
    rmdir /s /q .venv
)
echo Creating virtual environment...
python -m venv .venv
if %errorlevel% neq 0 (
    echo ERROR: Failed to create virtual environment.
    pause
    exit /b 1
)

REM 4. Install Python dependencies
echo Installing Python dependencies...
call .venv\Scripts\activate
python -m pip install --upgrade pip -q
pip install -r requirements.txt -q
pip install --force-reinstall --no-cache-dir pyodbc -q

REM 5. Check .env
if exist .env (
    findstr /C:"TEST_DB_SERVER=" .env >nul 2>&1
    if %errorlevel% neq 0 (
        echo.
        echo === ACTION REQUIRED ===
        echo Edit .env and fill in your database credentials:
        echo   %cd%\.env
        echo.
    )
) else (
    echo.
    echo === ACTION REQUIRED ===
    echo Create .env with your database credentials.
    echo Required variables:
    echo   TEST_DB_SERVER=your_server
    echo   TEST_DB_NAME=your_database
    echo   TEST_DB_SCHEMA=CapsPay
    echo   TEST_DB_USER=your_user
    echo   TEST_DB_PASSWORD=your_password
    echo.
)

REM 6. Verify driver is accessible from Python
echo Verifying ODBC driver from Python...
python -c "import pyodbc; drivers = pyodbc.drivers(); print('Available drivers:', drivers); assert 'ODBC Driver 17 for SQL Server' in drivers, 'Driver not found!'"
if %errorlevel% neq 0 (
    echo ERROR: pyodbc cannot find ODBC Driver 17. Try reinstalling pyodbc:
    echo   pip install --force-reinstall --no-cache-dir pyodbc
    echo.
    pause
    exit /b 1
)

echo.
echo === Setup complete ===
echo.
echo To run tests:
echo   cd %cd%
echo   .venv\Scripts\activate
echo   pytest -v --tb=short
echo.
pause
