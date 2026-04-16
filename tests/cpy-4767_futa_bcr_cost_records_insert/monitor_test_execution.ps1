# Monitor Test Execution Progress
# Monitors CAPS and PAI test execution for 2026 in DEV

$baseDir = "D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert"
$timestamp = "20260416_014738"  # Current execution timestamp

$capsDir = "$baseDir\test_results_CAPS_2026_DEV_$timestamp"
$paiDir = "$baseDir\test_results_PAI_2026_DEV_$timestamp"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Test Execution Monitor" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Monitoring test execution for:"
Write-Host "  Environment: DEV" -ForegroundColor Yellow
Write-Host "  Year: 2026" -ForegroundColor Yellow
Write-Host "  Timestamp: $timestamp" -ForegroundColor Gray
Write-Host ""

# Check if robot process is running
$robotProcess = Get-Process -Name "robot" -ErrorAction SilentlyContinue

if ($robotProcess) {
    Write-Host "✓ Robot Framework is RUNNING" -ForegroundColor Green
    Write-Host "  Process ID: $($robotProcess.Id)" -ForegroundColor Gray
    Write-Host "  Start Time: $($robotProcess.StartTime)" -ForegroundColor Gray
    $runTime = (Get-Date) - $robotProcess.StartTime
    Write-Host "  Running for: $([math]::Round($runTime.TotalMinutes, 1)) minutes" -ForegroundColor Gray
} else {
    Write-Host "✗ Robot Framework is NOT RUNNING" -ForegroundColor Red
    Write-Host "  Tests may have completed or stopped" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "CAPS EOR (ID=1) Status" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

if (Test-Path $capsDir) {
    Write-Host "✓ CAPS output directory exists" -ForegroundColor Green
    Write-Host "  Location: $capsDir" -ForegroundColor Gray

    $capsXmlPath = Join-Path $capsDir "caps_output.xml"
    if (Test-Path $capsXmlPath) {
        $capsXml = Get-Item $capsXmlPath
        Write-Host "  XML Size: $([math]::Round($capsXml.Length/1MB, 2)) MB" -ForegroundColor Yellow
        Write-Host "  Last Modified: $($capsXml.LastWriteTime)" -ForegroundColor Gray
    }

    $capsReportPath = Join-Path $capsDir "caps_report.html"
    if (Test-Path $capsReportPath) {
        Write-Host "✓ CAPS report generated" -ForegroundColor Green
    } else {
        Write-Host "⏳ CAPS tests still running (report not generated yet)" -ForegroundColor Yellow
    }
} else {
    Write-Host "⏳ CAPS tests not started yet" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "PAI EOR (ID=3) Status" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

if (Test-Path $paiDir) {
    Write-Host "✓ PAI output directory exists" -ForegroundColor Green
    Write-Host "  Location: $paiDir" -ForegroundColor Gray

    $paiXmlPath = Join-Path $paiDir "pai_output.xml"
    if (Test-Path $paiXmlPath) {
        $paiXml = Get-Item $paiXmlPath
        Write-Host "  XML Size: $([math]::Round($paiXml.Length/1MB, 2)) MB" -ForegroundColor Yellow
        Write-Host "  Last Modified: $($paiXml.LastWriteTime)" -ForegroundColor Gray
    }

    $paiReportPath = Join-Path $paiDir "pai_report.html"
    if (Test-Path $paiReportPath) {
        Write-Host "✓ PAI report generated" -ForegroundColor Green
    } else {
        Write-Host "⏳ PAI tests still running (report not generated yet)" -ForegroundColor Yellow
    }
} else {
    Write-Host "⏳ PAI tests not started yet (waiting for CAPS to complete)" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Next Steps" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Run this script again to check progress:" -ForegroundColor White
Write-Host "  .\monitor_test_execution.ps1" -ForegroundColor Gray
Write-Host ""
Write-Host "To check if tests are complete:" -ForegroundColor White
Write-Host "  Get-Process robot -ErrorAction SilentlyContinue" -ForegroundColor Gray
Write-Host ""
Write-Host "When complete, reports will be available at:" -ForegroundColor White
Write-Host "  CAPS: $capsDir" -ForegroundColor Gray
Write-Host "  PAI:  $paiDir" -ForegroundColor Gray
Write-Host ""




