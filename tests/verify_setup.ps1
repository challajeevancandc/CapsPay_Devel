# FUTA BCR Test Environment Setup Verification Script
# This script verifies all prerequisites are installed and configured

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "FUTA BCR Test Environment Verification" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$allChecksPassed = $true

# Check 1: Python Installation
Write-Host "1. Checking Python installation..." -ForegroundColor Yellow
try {
    $pythonVersion = python --version 2>&1
    Write-Host "   [OK] $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "   [FAIL] Python is not installed or not in PATH" -ForegroundColor Red
    $allChecksPassed = $false
}

# Check 2: pip Installation
Write-Host "2. Checking pip installation..." -ForegroundColor Yellow
try {
    $pipVersion = pip --version 2>&1
    Write-Host "   [OK] pip is installed" -ForegroundColor Green
} catch {
    Write-Host "   [FAIL] pip is not installed or not in PATH" -ForegroundColor Red
    $allChecksPassed = $false
}

# Check 3: Robot Framework
Write-Host "3. Checking Robot Framework..." -ForegroundColor Yellow
try {
    $robotVersion = robot --version 2>&1
    if ($robotVersion -match "Robot Framework") {
        Write-Host "   [OK] $($robotVersion)" -ForegroundColor Green
    } else {
        Write-Host "   [FAIL] Robot Framework not installed" -ForegroundColor Red
        Write-Host "   Install with: pip install robotframework==6.1.1" -ForegroundColor Yellow
        $allChecksPassed = $false
    }
} catch {
    Write-Host "   [FAIL] Robot Framework not installed" -ForegroundColor Red
    Write-Host "   Install with: pip install robotframework==6.1.1" -ForegroundColor Yellow
    $allChecksPassed = $false
}

# Check 4: pyodbc
Write-Host "4. Checking pyodbc..." -ForegroundColor Yellow
try {
    $pyodbcCheck = python -c "import pyodbc; print(f'pyodbc {pyodbc.version}')" 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   [OK] $pyodbcCheck" -ForegroundColor Green
    } else {
        Write-Host "   [FAIL] pyodbc not installed" -ForegroundColor Red
        Write-Host "   Install with: pip install pyodbc==5.0.1" -ForegroundColor Yellow
        $allChecksPassed = $false
    }
} catch {
    Write-Host "   [FAIL] pyodbc not installed" -ForegroundColor Red
    Write-Host "   Install with: pip install pyodbc==5.0.1" -ForegroundColor Yellow
    $allChecksPassed = $false
}

# Check 5: Robot Framework Database Library
Write-Host "5. Checking Robot Framework Database Library..." -ForegroundColor Yellow
try {
    $dbLibCheck = python -c "import DatabaseLibrary; print('DatabaseLibrary installed')" 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   [OK] $dbLibCheck" -ForegroundColor Green
    } else {
        Write-Host "   [FAIL] DatabaseLibrary not installed" -ForegroundColor Red
        Write-Host "   Install with: pip install robotframework-databaselibrary==1.2.4" -ForegroundColor Yellow
        $allChecksPassed = $false
    }
} catch {
    Write-Host "   [FAIL] DatabaseLibrary not installed" -ForegroundColor Red
    Write-Host "   Install with: pip install robotframework-databaselibrary==1.2.4" -ForegroundColor Yellow
    $allChecksPassed = $false
}

# Check 6: ODBC Drivers
Write-Host "6. Checking ODBC drivers..." -ForegroundColor Yellow
try {
    $odbcDrivers = python -c "import pyodbc; print('\n'.join(pyodbc.drivers()))" 2>&1
    if ($odbcDrivers -match "ODBC Driver 17 for SQL Server") {
        Write-Host "   [OK] ODBC Driver 17 for SQL Server is installed" -ForegroundColor Green
    } elseif ($odbcDrivers -match "ODBC Driver 18 for SQL Server") {
        Write-Host "   [OK] ODBC Driver 18 for SQL Server is installed" -ForegroundColor Green
        Write-Host "   [INFO] Update test file to use 'ODBC Driver 18 for SQL Server'" -ForegroundColor Yellow
    } elseif ($odbcDrivers -match "SQL Server") {
        Write-Host "   [WARNING] Only 'SQL Server' driver found (older version)" -ForegroundColor Yellow
        Write-Host "   Consider installing ODBC Driver 17 or 18 for SQL Server" -ForegroundColor Yellow
    } else {
        Write-Host "   [FAIL] No suitable SQL Server ODBC driver found" -ForegroundColor Red
        Write-Host "   Available drivers:" -ForegroundColor Yellow
        Write-Host "   $odbcDrivers" -ForegroundColor Gray
        Write-Host "   Download from: https://docs.microsoft.com/en-us/sql/connect/odbc/download-odbc-driver-for-sql-server" -ForegroundColor Yellow
        $allChecksPassed = $false
    }

    Write-Host "`n   Available ODBC Drivers:" -ForegroundColor Cyan
    $odbcDrivers -split "`n" | ForEach-Object { Write-Host "   - $_" -ForegroundColor Gray }
} catch {
    Write-Host "   [FAIL] Unable to check ODBC drivers" -ForegroundColor Red
    $allChecksPassed = $false
}

# Check 7: Database Connectivity
Write-Host "`n7. Checking database connectivity..." -ForegroundColor Yellow
$serverName = "cpas-db-dev1.dev.aws.castandcrew.com"
$databaseName = "Caps_Pay_Payroll_Dev_Redesign"

try {
    $testQuery = "SELECT DB_NAME() AS CurrentDatabase"
    $result = sqlcmd -S $serverName -d $databaseName -E -Q $testQuery -h -1 -W 2>&1

    if ($LASTEXITCODE -eq 0 -and $result -match $databaseName) {
        Write-Host "   [OK] Successfully connected to database: $databaseName" -ForegroundColor Green
    } else {
        Write-Host "   [FAIL] Unable to connect to database" -ForegroundColor Red
        Write-Host "   Server: $serverName" -ForegroundColor Gray
        Write-Host "   Database: $databaseName" -ForegroundColor Gray
        Write-Host "   Error: $result" -ForegroundColor Gray
        $allChecksPassed = $false
    }
} catch {
    Write-Host "   [WARNING] sqlcmd not available - skipping database connectivity test" -ForegroundColor Yellow
    Write-Host "   Database connectivity will be tested when running Robot tests" -ForegroundColor Gray
}

# Check 8: Test Files Exist
Write-Host "`n8. Checking test files..." -ForegroundColor Yellow
$testFile = "D:\newcaps\tests\futa_bcr_cost_records_tests.robot"
$reqFile = "D:\newcaps\tests\requirements.txt"

if (Test-Path $testFile) {
    Write-Host "   [OK] Test file exists: $testFile" -ForegroundColor Green
} else {
    Write-Host "   [FAIL] Test file not found: $testFile" -ForegroundColor Red
    $allChecksPassed = $false
}

if (Test-Path $reqFile) {
    Write-Host "   [OK] Requirements file exists: $reqFile" -ForegroundColor Green
} else {
    Write-Host "   [FAIL] Requirements file not found: $reqFile" -ForegroundColor Red
    $allChecksPassed = $false
}

# Summary
Write-Host "`n========================================" -ForegroundColor Cyan
if ($allChecksPassed) {
    Write-Host "Environment Check: PASSED" -ForegroundColor Green
    Write-Host "You are ready to run the tests!" -ForegroundColor Green
    Write-Host "`nTo run tests:" -ForegroundColor Cyan
    Write-Host "  cd D:\newcaps\tests" -ForegroundColor White
    Write-Host "  robot futa_bcr_cost_records_tests.robot" -ForegroundColor White
} else {
    Write-Host "Environment Check: FAILED" -ForegroundColor Red
    Write-Host "Please install missing prerequisites before running tests." -ForegroundColor Yellow
    Write-Host "`nQuick Install:" -ForegroundColor Cyan
    Write-Host "  cd D:\newcaps\tests" -ForegroundColor White
    Write-Host "  pip install -r requirements.txt" -ForegroundColor White
}
Write-Host "========================================" -ForegroundColor Cyan

