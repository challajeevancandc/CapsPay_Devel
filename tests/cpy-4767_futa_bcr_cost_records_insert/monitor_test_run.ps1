# Monitor Test Execution Script
# Run this script to check the status of running tests

$resultsPath = "D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\results"

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "TEST EXECUTION MONITOR" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "EOR ID: 1 (CAPS)" -ForegroundColor White
Write-Host "Year: 2026" -ForegroundColor White
Write-Host "Environment: TEST" -ForegroundColor White
Write-Host "Excluded Tests: TC029, TC031" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if output.xml exists
if (Test-Path "$resultsPath\output.xml") {
    Write-Host "Tests are running..." -ForegroundColor Green

    # Show recent log entries
    if (Test-Path "$resultsPath\log.html") {
        $logSize = (Get-Item "$resultsPath\log.html").Length / 1MB
        Write-Host ""
        Write-Host "Log file size: $([math]::Round($logSize, 2)) MB" -ForegroundColor White
    }

} else {
    Write-Host "Test execution starting..." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "To view results when complete:" -ForegroundColor White
Write-Host "  Open: $resultsPath\report.html" -ForegroundColor Gray
Write-Host "To stop tests (if needed):" -ForegroundColor White
Write-Host "  Press Ctrl+C in the test terminal" -ForegroundColor Gray
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

