# Test Rerun Script - CPY-4767 FUTA BCR
# Rerun specific failed tests individually for faster feedback

param(
    [Parameter(Mandatory=$false)]
    [ValidateSet('critical','high','medium','low','all')]
    [string]$Priority = 'critical',

    [Parameter(Mandatory=$false)]
    [int]$PayYear = 2026,

    [Parameter(Mandatory=$false)]
    [int]$EorId = 1
)

$ErrorActionPreference = "Continue"

# Define failed tests by priority
$CriticalTests = @(
    'TC012_Validate_Cost_Billing_Alignment',
    'TC016_Multi_Client_Cost_Cap_Per_EOR',
    'TC022_Verify_Tax_Rate_Application_By_Date',
    'TC025_Execute_Mode_Inserts_Records',
    'TC028_Data_Integrity_Orphaned_Cost_Records'
)

$HighTests = @(
    'TC021_Taxable_Gross_Continues_After_Cap',
    'TC023_Performance_Cost_Generation_Stored_Procedure',
    'TC029_Billing_Cost_Tax_Amount_Comparison'
)

$MediumTests = @(
    'TC008_Scenario1_YTD_Less_Than_Cap_Cost_Record_Creation',
    'TC010_Scenario3_YTD_Caps_On_Current_Timecard',
    'TC011_Validate_No_Employee_Exceeds_Cap',
    'TC015_Billing_Pool_Multi_Client_Billing',
    'TC018_Bill_Bailey_Example_Non_CA_Resident_CAPS_EOR',
    'TC019_John_Smith_Example_PAI_EOR_Resident_State',
    'TC020_Cost_Record_After_Cap_Has_Zero_Values',
    'TC027_Chronological_Processing_Verification'
)

$LowTests = @(
    'TC026_Idempotent_Execution_No_Duplicates',
    'TC032_Preview_Returns_Debug_Columns',
    'TC033_EOR_Parameter_Filtering'
)

# Select tests to run based on priority
$TestsToRun = switch ($Priority) {
    'critical' { $CriticalTests }
    'high' { $HighTests }
    'medium' { $MediumTests }
    'low' { $LowTests }
    'all' { $CriticalTests + $HighTests + $MediumTests + $LowTests }
}

Write-Host "`n╔════════════════════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║               RERUNNING FAILED TESTS - CPY-4767 FUTA BCR                  ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════════════════════╝`n" -ForegroundColor Cyan

Write-Host "Priority Level: " -NoNewline; Write-Host $Priority.ToUpper() -ForegroundColor Yellow
Write-Host "Tests to Run:   " -NoNewline; Write-Host $TestsToRun.Count -ForegroundColor White
Write-Host "Pay Year:       " -NoNewline; Write-Host $PayYear -ForegroundColor White
Write-Host "EOR ID:         " -NoNewline; Write-Host "$EorId ($(if($EorId -eq 1){'CAPS'}else{'PAI'}))" -ForegroundColor White
Write-Host ""

# Create output directory
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$outputDir = "D:\newcaps\results\rerun_${Priority}_${timestamp}"
New-Item -ItemType Directory -Path $outputDir -Force | Out-Null

Write-Host "Output Directory: $outputDir`n" -ForegroundColor Gray
Write-Host "═══════════════════════════════════════════════════════════════════════════`n" -ForegroundColor DarkGray

$results = @()
$passed = 0
$failed = 0
$testNum = 0

foreach ($testName in $TestsToRun) {
    $testNum++
    Write-Host "[$testNum/$($TestsToRun.Count)] Running: " -NoNewline -ForegroundColor Cyan
    Write-Host $testName -ForegroundColor White

    $testOutputDir = Join-Path $outputDir $testName
    New-Item -ItemType Directory -Path $testOutputDir -Force | Out-Null

    $startTime = Get-Date

    # Run the test
    $robotArgs = @(
        '--outputdir', $testOutputDir,
        '--test', $testName,
        '--variable', "PAY_YEAR:$PayYear",
        '--variable', "EOR_ID:$EorId",
        '--loglevel', 'INFO',
        'D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\futa_bcr_cost_records_tests_performance_by_year.robot'
    )

    try {
        $process = Start-Process -FilePath 'robot' -ArgumentList $robotArgs -NoNewWindow -Wait -PassThru
        $endTime = Get-Date
        $duration = ($endTime - $startTime).TotalSeconds

        # Check if test passed
        $outputXml = Join-Path $testOutputDir 'output.xml'
        if (Test-Path $outputXml) {
            [xml]$xml = Get-Content $outputXml
            $testStatus = $xml.robot.suite.test.status.status

            if ($testStatus -eq 'PASS') {
                $dur = [math]::Round($duration,1)
                Write-Host "   [PASS] ($dur sec)" -ForegroundColor Green
                $passed++
                $results += [PSCustomObject]@{
                    Test = $testName
                    Status = 'PASS'
                    Duration = [math]::Round($duration, 1)
                    Error = ''
                }
            } else {
                $dur = [math]::Round($duration,1)
                Write-Host "   [FAIL] ($dur sec)" -ForegroundColor Red
                $errorMsg = $xml.robot.suite.test.status.'#text'
                if ($errorMsg.Length -gt 100) {
                    $errorMsg = $errorMsg.Substring(0, 100) + "."
                }
                Write-Host "      Error: $errorMsg" -ForegroundColor DarkGray
                $failed++
                $results += [PSCustomObject]@{
                    Test = $testName
                    Status = 'FAIL'
                    Duration = [math]::Round($duration, 1)
                    Error = $errorMsg
                }
            }
        } else {
            Write-Host "   [NO OUTPUT]" -ForegroundColor Yellow
            $failed++
            $results += [PSCustomObject]@{
                Test = $testName
                Status = 'ERROR'
                Duration = [math]::Round($duration, 1)
                Error = 'No output file generated'
            }
        }
    }
    catch {
        Write-Host "   [EXCEPTION]" -ForegroundColor Red
        Write-Host "      $($_.Exception.Message)" -ForegroundColor DarkGray
        $failed++
        $results += [PSCustomObject]@{
            Test = $testName
            Status = 'ERROR'
            Duration = 0
            Error = $_.Exception.Message
        }
    }

    Write-Host ""
}

# Summary
Write-Host "═══════════════════════════════════════════════════════════════════════════" -ForegroundColor DarkGray
Write-Host "`n📊 RERUN SUMMARY" -ForegroundColor Cyan
Write-Host "═══════════════════════════════════════════════════════════════════════════`n" -ForegroundColor DarkGray

Write-Host "Total Tests:  $($TestsToRun.Count)" -ForegroundColor White
Write-Host "Passed:       " -NoNewline; Write-Host "$passed " -NoNewline -ForegroundColor Green
Write-Host "($([math]::Round(100*$passed/$TestsToRun.Count,1))%)" -ForegroundColor Gray
Write-Host "Failed:       " -NoNewline; Write-Host "$failed " -NoNewline -ForegroundColor Red
Write-Host "($([math]::Round(100*$failed/$TestsToRun.Count,1))%)" -ForegroundColor Gray

if ($passed -eq $TestsToRun.Count) {
    Write-Host "`n[SUCCESS] ALL TESTS PASSED!" -ForegroundColor Green
} elseif ($passed > 0) {
    Write-Host "`n[PARTIAL] SOME TESTS PASSED" -ForegroundColor Yellow
} else {
    Write-Host "`n[FAILED] ALL TESTS FAILED" -ForegroundColor Red
}

Write-Host "`nResults saved to: $outputDir" -ForegroundColor Gray
Write-Host "═══════════════════════════════════════════════════════════════════════════`n" -ForegroundColor DarkGray

# Export results to CSV
$results | Export-Csv -Path (Join-Path $outputDir "summary.csv") -NoTypeInformation
Write-Host "Summary exported to: summary.csv`n" -ForegroundColor Gray

# Return results
return $results

