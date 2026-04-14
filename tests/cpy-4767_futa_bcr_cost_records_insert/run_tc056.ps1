# Run only TC056 to verify the SQL syntax fix

$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$outputDir = "D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\test_results_tc056_$timestamp"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Running TC056 - SQL Syntax Fix Verification" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Output directory: $outputDir" -ForegroundColor Gray
Write-Host ""

New-Item -ItemType Directory -Path $outputDir -Force | Out-Null

robot --test TC056_PAI_Employee_Works_Multiple_States `
      --outputdir $outputDir `
      --output tc056.xml `
      --log tc056.html `
      --report tc056_report.html `
      --loglevel INFO `
      D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\futa_bcr_cost_records_tests_performance_by_year.robot

$exitCode = $LASTEXITCODE

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
if ($exitCode -eq 0) {
    Write-Host "✓ TC056 PASSED - SQL syntax fix successful!" -ForegroundColor Green
} else {
    Write-Host "✗ TC056 FAILED - Exit code: $exitCode" -ForegroundColor Red
}
Write-Host "Results: $outputDir" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

exit $exitCode

