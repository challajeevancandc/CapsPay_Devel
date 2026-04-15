# Monitor Current Test Execution
# This script monitors the most recent test execution directory

$testBaseDir = "D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert"

# Find the most recent test_results directory
$latestDir = Get-ChildItem $testBaseDir -Directory |
    Where-Object {$_.Name -like "test_results_*"} |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if (-not $latestDir) {
    Write-Host "No test results directory found!" -ForegroundColor Red
    exit 1
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Monitoring Test Execution" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Directory: $($latestDir.Name)" -ForegroundColor Yellow
Write-Host "Started: $($latestDir.LastWriteTime)" -ForegroundColor Gray
Write-Host ""

$iteration = 0
$maxIterations = 60  # Monitor for up to 60 iterations (about 30 minutes if checking every 30 seconds)

while ($iteration -lt $maxIterations) {
    $iteration++

    # Check for files
    $files = Get-ChildItem $latestDir.FullName -File -ErrorAction SilentlyContinue

    Write-Host "[$($iteration)] $(Get-Date -Format 'HH:mm:ss') - Checking progress..." -ForegroundColor Cyan

    if ($files) {
        $files | ForEach-Object {
            $sizeKB = [math]::Round($_.Length/1KB, 2)
            $sizeMB = [math]::Round($_.Length/1MB, 2)

            if ($sizeMB -gt 1) {
                Write-Host "  $($_.Name): $sizeMB MB" -ForegroundColor Green
            } else {
                Write-Host "  $($_.Name): $sizeKB KB" -ForegroundColor Yellow
            }
        }

        # Check if log.html exists and has content (test completed)
        $logFile = $files | Where-Object {$_.Name -eq "log.html"}
        if ($logFile -and $logFile.Length -gt 1000) {
            Write-Host ""
            Write-Host "========================================" -ForegroundColor Green
            Write-Host "✓ Tests appear to be complete!" -ForegroundColor Green
            Write-Host "========================================" -ForegroundColor Green
            Write-Host "Results location: $($latestDir.FullName)" -ForegroundColor Cyan
            Write-Host ""
            Write-Host "Opening report..." -ForegroundColor Yellow

            $reportFile = Join-Path $latestDir.FullName "report.html"
            if (Test-Path $reportFile) {
                Start-Process $reportFile
            }

            break
        }
    } else {
        Write-Host "  No files yet..." -ForegroundColor Gray
    }

    Write-Host ""
    Start-Sleep -Seconds 30
}

if ($iteration -ge $maxIterations) {
    Write-Host "Monitoring timeout reached. Check results manually." -ForegroundColor Yellow
    Write-Host "Results location: $($latestDir.FullName)" -ForegroundColor Cyan
}

