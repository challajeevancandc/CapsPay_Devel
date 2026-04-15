# Monitor PAI EOR Tests for 2026 in DEV
# This script checks the status of running tests

$testDir = "D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert"
$outputDir = "test_results_PAI_2026_DEV_20260415_233820"
$outputPath = Join-Path $testDir $outputDir

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "PAI EOR Test Execution Monitor" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Environment: DEV" -ForegroundColor Yellow
Write-Host "EOR: PAI (ID=3)" -ForegroundColor Yellow
Write-Host "Year: 2026" -ForegroundColor Yellow
Write-Host ""

# Check if robot process is running
$robotProcess = Get-Process -Name "robot" -ErrorAction SilentlyContinue
$pythonProcesses = Get-Process -Name "python" -ErrorAction SilentlyContinue

if ($robotProcess) {
    Write-Host "✓ Robot Framework is RUNNING" -ForegroundColor Green
    Write-Host "  Process ID: $($robotProcess.Id)" -ForegroundColor Gray
    $runtime = (Get-Date) - $robotProcess.StartTime
    Write-Host "  Runtime: $($runtime.ToString('hh\:mm\:ss'))" -ForegroundColor Gray
    Write-Host "  CPU Time: $($robotProcess.TotalProcessorTime.ToString('hh\:mm\:ss'))" -ForegroundColor Gray
} else {
    Write-Host "✗ Robot Framework process not found" -ForegroundColor Red
    Write-Host "  Tests may have completed or failed to start" -ForegroundColor Yellow
}

Write-Host ""

# Check output files
if (Test-Path $outputPath) {
    Write-Host "Output Directory: $outputDir" -ForegroundColor Cyan
    Write-Host ""

    $files = Get-ChildItem -Path $outputPath -File | Select-Object Name, Length, LastWriteTime

    if ($files) {
        Write-Host "Files in output directory:" -ForegroundColor White
        foreach ($file in $files) {
            $sizeKB = [math]::Round($file.Length / 1KB, 2)
            $sizeMB = [math]::Round($file.Length / 1MB, 2)

            if ($sizeMB -gt 1) {
                Write-Host "  $($file.Name) - ${sizeMB} MB - Updated: $($file.LastWriteTime.ToString('HH:mm:ss'))" -ForegroundColor Gray
            } else {
                Write-Host "  $($file.Name) - ${sizeKB} KB - Updated: $($file.LastWriteTime.ToString('HH:mm:ss'))" -ForegroundColor Gray
            }
        }
    } else {
        Write-Host "  No files created yet..." -ForegroundColor Yellow
    }
} else {
    Write-Host "✗ Output directory not found: $outputPath" -ForegroundColor Red
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan

# Check if tests have completed
if (-not $robotProcess -and (Test-Path "$outputPath\pai_report.html")) {
    Write-Host ""
    Write-Host "✓ Tests appear to be COMPLETE!" -ForegroundColor Green
    Write-Host ""
    Write-Host "View results:" -ForegroundColor Cyan
    Write-Host "  HTML Report: $outputPath\pai_report.html" -ForegroundColor White
    Write-Host "  Log File: $outputPath\pai_log.html" -ForegroundColor White
    Write-Host "  XML Output: $outputPath\pai_output.xml" -ForegroundColor White
    Write-Host ""

    $openReport = Read-Host "Open HTML report? (Y/N)"
    if ($openReport -eq "Y" -or $openReport -eq "y") {
        Start-Process "$outputPath\pai_report.html"
    }
}

Write-Host ""

