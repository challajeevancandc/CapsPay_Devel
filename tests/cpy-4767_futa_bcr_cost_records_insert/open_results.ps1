# Open Test Results - Quick Viewer
# This script opens the test results in your browser

$testDir = Get-ChildItem "D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert" -Directory |
    Where-Object {$_.Name -like "test_results_ALL_*"} |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if ($testDir) {
    $reportFile = Join-Path $testDir.FullName "report.html"
    $logFile = Join-Path $testDir.FullName "log.html"

    Write-Host "Opening test results from: $($testDir.Name)" -ForegroundColor Cyan

    if (Test-Path $reportFile) {
        Write-Host "✓ Opening report.html..." -ForegroundColor Green
        Start-Process $reportFile
    } else {
        Write-Host "⚠ report.html not found - tests may still be running" -ForegroundColor Yellow
    }

    Start-Sleep -Seconds 2

    if (Test-Path $logFile) {
        Write-Host "✓ Opening log.html..." -ForegroundColor Green
        Start-Process $logFile
    }

    Write-Host ""
    Write-Host "Results folder: $($testDir.FullName)" -ForegroundColor Gray
} else {
    Write-Host "No test results found!" -ForegroundColor Red
}

