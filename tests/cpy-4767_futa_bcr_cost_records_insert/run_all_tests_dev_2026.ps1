# Run All Tests in DEV for CAPS Year 2026
# This script runs all tests for both CAPS and PAI EORs in DEV environment for year 2026

$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$baseDir = "D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "FUTA BCR Cost Records - Full Test Suite" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Environment: DEV" -ForegroundColor Yellow
Write-Host "Year: 2026" -ForegroundColor Yellow
Write-Host "Timestamp: $timestamp" -ForegroundColor Gray
Write-Host ""

# Test 1: Run all tests for CAPS EOR (EOR_ID=1)
Write-Host "========================================"
Write-Host "1. Running Tests for CAPS EOR (ID=1)" -ForegroundColor Cyan
Write-Host "========================================"
$outputDirCAPS = "$baseDir\test_results_CAPS_2026_DEV_$timestamp"
New-Item -ItemType Directory -Path $outputDirCAPS -Force | Out-Null

robot --variable PAY_YEAR:2026 `
      --variable EOR_ID:1 `
      --variable ENVIRONMENT:DEV `
      --outputdir $outputDirCAPS `
      --output caps_output.xml `
      --log caps_log.html `
      --report caps_report.html `
      --loglevel INFO `
      --name "CAPS_EOR_2026_DEV" `
      "$baseDir\futa_bcr_cost_records_tests_performance_by_year.robot"

$capsExitCode = $LASTEXITCODE

Write-Host ""
Write-Host "CAPS EOR Results:" -ForegroundColor Cyan
if ($capsExitCode -eq 0) {
    Write-Host "  ✓ CAPS Tests PASSED" -ForegroundColor Green
} else {
    Write-Host "  ✗ CAPS Tests FAILED - Exit code: $capsExitCode" -ForegroundColor Red
}
Write-Host "  Results: $outputDirCAPS" -ForegroundColor Gray
Write-Host ""

# Test 2: Run all tests for PAI EOR (EOR_ID=3)
Write-Host "========================================"
Write-Host "2. Running Tests for PAI EOR (ID=3)" -ForegroundColor Cyan
Write-Host "========================================"
$outputDirPAI = "$baseDir\test_results_PAI_2026_DEV_$timestamp"
New-Item -ItemType Directory -Path $outputDirPAI -Force | Out-Null

robot --variable PAY_YEAR:2026 `
      --variable EOR_ID:3 `
      --variable ENVIRONMENT:DEV `
      --outputdir $outputDirPAI `
      --output pai_output.xml `
      --log pai_log.html `
      --report pai_report.html `
      --loglevel INFO `
      --name "PAI_EOR_2026_DEV" `
      "$baseDir\futa_bcr_cost_records_tests_performance_by_year.robot"

$paiExitCode = $LASTEXITCODE

Write-Host ""
Write-Host "PAI EOR Results:" -ForegroundColor Cyan
if ($paiExitCode -eq 0) {
    Write-Host "  ✓ PAI Tests PASSED" -ForegroundColor Green
} else {
    Write-Host "  ✗ PAI Tests FAILED - Exit code: $paiExitCode" -ForegroundColor Red
}
Write-Host "  Results: $outputDirPAI" -ForegroundColor Gray
Write-Host ""

# Summary
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Test Execution Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Environment: DEV" -ForegroundColor White
Write-Host "Year: 2026" -ForegroundColor White
Write-Host ""

if ($capsExitCode -eq 0) {
    Write-Host "CAPS EOR (ID=1): ✓ PASSED" -ForegroundColor Green
} else {
    Write-Host "CAPS EOR (ID=1): ✗ FAILED" -ForegroundColor Red
}

if ($paiExitCode -eq 0) {
    Write-Host "PAI EOR (ID=3):  ✓ PASSED" -ForegroundColor Green
} else {
    Write-Host "PAI EOR (ID=3):  ✗ FAILED" -ForegroundColor Red
}

Write-Host ""
Write-Host "Test Reports:" -ForegroundColor Cyan
Write-Host "  CAPS: $outputDirCAPS\caps_report.html" -ForegroundColor Gray
Write-Host "  PAI:  $outputDirPAI\pai_report.html" -ForegroundColor Gray
Write-Host ""

# Open reports if tests completed
Write-Host "Opening test reports..." -ForegroundColor Yellow
if (Test-Path "$outputDirCAPS\caps_report.html") {
    Start-Process "$outputDirCAPS\caps_report.html"
}
if (Test-Path "$outputDirPAI\pai_report.html") {
    Start-Process "$outputDirPAI\pai_report.html"
}

Write-Host "========================================" -ForegroundColor Cyan

# Exit with failure if either test suite failed
if ($capsExitCode -ne 0 -or $paiExitCode -ne 0) {
    exit 1
} else {
    exit 0
}

