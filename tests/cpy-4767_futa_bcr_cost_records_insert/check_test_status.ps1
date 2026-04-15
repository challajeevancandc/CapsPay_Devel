# Quick Test Status Check Script
# Run this anytime to see the current status of test execution

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "FUTA BCR Test Status Check" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check for running processes
Write-Host "1. Checking for running test processes..." -ForegroundColor Yellow
$processes = Get-Process | Where-Object {$_.ProcessName -like "*python*" -or $_.ProcessName -like "*robot*"} |
    Where-Object {$_.StartTime -gt (Get-Date).AddHours(-2)}

if ($processes) {
    Write-Host "   ✓ Found $($processes.Count) active test processes" -ForegroundColor Green
    $processes | Select-Object ProcessName, Id, @{Name="Runtime";Expression={(New-TimeSpan -Start $_.StartTime).ToString("hh':'mm':'ss")}}, @{Name="CPU(s)";Expression={[math]::Round($_.CPU,1)}} | Format-Table
} else {
    Write-Host "   ℹ No recent test processes found" -ForegroundColor Gray
}

Write-Host ""

# Find latest test results directory
Write-Host "2. Checking latest test results..." -ForegroundColor Yellow
$latestDir = Get-ChildItem "D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert" -Directory |
    Where-Object {$_.Name -like "test_results_*"} |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if ($latestDir) {
    Write-Host "   Directory: $($latestDir.Name)" -ForegroundColor Cyan
    Write-Host "   Created: $($latestDir.LastWriteTime)" -ForegroundColor Gray

    $files = Get-ChildItem $latestDir.FullName -File
    if ($files) {
        Write-Host "   Files:" -ForegroundColor Gray
        $files | ForEach-Object {
            $sizeMB = [math]::Round($_.Length/1MB, 2)
            $sizeKB = [math]::Round($_.Length/1KB, 1)
            if ($sizeMB -gt 0.1) {
                Write-Host "      - $($_.Name): $sizeMB MB (Updated: $($_.LastWriteTime.ToString('HH:mm:ss')))" -ForegroundColor Green
            } elseif ($_.Length -gt 0) {
                Write-Host "      - $($_.Name): $sizeKB KB (Updated: $($_.LastWriteTime.ToString('HH:mm:ss')))" -ForegroundColor Yellow
            } else {
                Write-Host "      - $($_.Name): 0 bytes (empty)" -ForegroundColor DarkGray
            }
        }

        # Check if tests are complete
        $reportFile = $files | Where-Object {$_.Name -eq "report.html"}
        $logFile = $files | Where-Object {$_.Name -eq "log.html"}

        if ($reportFile -and $reportFile.Length -gt 1000) {
            Write-Host ""
            Write-Host "   ✓ Tests appear to be COMPLETE!" -ForegroundColor Green
            Write-Host "   📊 View results: $($latestDir.FullName)\report.html" -ForegroundColor Cyan

            # Try to extract test summary from output.xml
            $outputXml = Join-Path $latestDir.FullName "output.xml"
            if (Test-Path $outputXml) {
                try {
                    [xml]$xml = Get-Content $outputXml
                    $stats = $xml.robot.statistics.total.stat
                    if ($stats) {
                        Write-Host ""
                        Write-Host "   Test Summary:" -ForegroundColor Yellow
                        Write-Host "      Total: $($stats.pass + $stats.fail)" -ForegroundColor White
                        Write-Host "      Passed: $($stats.pass)" -ForegroundColor Green
                        Write-Host "      Failed: $($stats.fail)" -ForegroundColor $(if ($stats.fail -gt 0) {"Red"} else {"Green"})
                    }
                } catch {
                    # XML might not be complete yet
                }
            }
        } elseif ($logFile -and $logFile.Length -gt 100) {
            Write-Host ""
            Write-Host "   ⏳ Tests are IN PROGRESS..." -ForegroundColor Yellow
            Write-Host "   💡 Run this script again in a few minutes to check progress" -ForegroundColor Gray
        } else {
            Write-Host ""
            Write-Host "   ⏳ Tests are STARTING..." -ForegroundColor Yellow
        }
    } else {
        Write-Host "   ⚠ No files found yet" -ForegroundColor Yellow
    }
} else {
    Write-Host "   ⚠ No test results directories found" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "💡 Tips:" -ForegroundColor Cyan
Write-Host "   - Rerun this script anytime: .\check_test_status.ps1" -ForegroundColor Gray
Write-Host "   - Monitor continuously: .\monitor_current_tests.ps1" -ForegroundColor Gray
Write-Host "   - Open results folder: explorer '$($latestDir.FullName)'" -ForegroundColor Gray
Write-Host "========================================" -ForegroundColor Cyan

