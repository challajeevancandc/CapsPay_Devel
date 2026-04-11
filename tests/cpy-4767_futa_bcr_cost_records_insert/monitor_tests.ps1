$testStartTime = Get-Date "08:18:07"

Write-Host "`n===================================================" -ForegroundColor Cyan
Write-Host "   TEST EXECUTION MONITOR - PAI 2026 DEV" -ForegroundColor Cyan
Write-Host "===================================================`n" -ForegroundColor Cyan

Write-Host "Configuration:" -ForegroundColor Yellow
Write-Host "  EOR:         PAI (ID=3)" -ForegroundColor White
Write-Host "  Year:        2026" -ForegroundColor White
Write-Host "  Environment: DEV" -ForegroundColor White
Write-Host "  Started:     $($testStartTime.ToString('HH:mm:ss'))`n" -ForegroundColor White

# Check if tests are complete
$reportExists = Test-Path "$OutputDir\report.html"
$logExists = Test-Path "$OutputDir\log.html"
$outputExists = Test-Path "$OutputDir\output.xml"

if ($reportExists -and $logExists) {
    Write-Host "TESTS COMPLETE!" -ForegroundColor Green -BackgroundColor DarkGreen
    Write-Host "`nOpening test results...`n" -ForegroundColor Cyan

    # Analyze results using Python
    python -u analyze_test_results.py "$OutputDir/output.xml"

    Write-Host "`nOpening HTML report..." -ForegroundColor Cyan
    Start-Process "$OutputDir\report.html"

} elseif ($outputExists) {
    # Tests still running
    $runtime = (Get-Date) - $testStartTime
    $outputFile = Get-Item "$OutputDir\output.xml"

    Write-Host "Tests Still Running" -ForegroundColor Green
    Write-Host "`nProgress:" -ForegroundColor Yellow
    Write-Host "  Runtime:        $([math]::Round($runtime.TotalMinutes,1)) minutes" -ForegroundColor White
    Write-Host "  Output Size:    $([math]::Round($outputFile.Length/1MB,1)) MB" -ForegroundColor White
    Write-Host "  Last Updated:   $($outputFile.LastWriteTime.ToString('HH:mm:ss'))" -ForegroundColor White
    Write-Host "  Expected Time:  30-60 minutes total" -ForegroundColor White

    $estimatedCompletion = $testStartTime.AddMinutes(45)
    Write-Host "`n  Est. Completion: $($estimatedCompletion.ToString('HH:mm'))" -ForegroundColor Cyan

    Write-Host "`nTip: Run this script again to check progress" -ForegroundColor Yellow
    Write-Host "   .\monitor_tests.ps1`n" -ForegroundColor Gray

} else {
    Write-Host "Output files not found" -ForegroundColor Yellow
    Write-Host "   Tests may not have started or encountered an error`n" -ForegroundColor White
}

Write-Host "===================================================`n" -ForegroundColor Gray

