# Quick Test Status Check - One-Liner Commands

## Check if Tests Are Done (Run This First)

```powershell
Test-Path "D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\test_results\report.html"
```
- **Returns True** = Tests complete! ✅
- **Returns False** = Still running ⏳

---

## Open Results (When Complete)

```powershell
Start-Process "D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\test_results\report.html"
```

---

## Monitor Progress (While Running)

```powershell
Get-ChildItem "D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\test_results\pabot_results" -Recurse -File | Measure-Object | Select-Object -ExpandProperty Count
```
Shows number of files created (increases as tests run)

---

## Check Processes

```powershell
(Get-Process python -ErrorAction SilentlyContinue).Count
```
Shows number of Python processes (0 = tests done)

---

## View Recent Activity

```powershell
Get-ChildItem "D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\test_results\pabot_results" -Recurse -File | Sort-Object LastWriteTime -Descending | Select-Object Name, LastWriteTime -First 5
```

---

## All-in-One Status Check

```powershell
cd D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert
$done = Test-Path "test_results\report.html"
$procs = (Get-Process python -ErrorAction SilentlyContinue).Count
$files = (Get-ChildItem "test_results\pabot_results" -Recurse -File -ErrorAction SilentlyContinue | Measure-Object).Count

Write-Host "`n=== TEST STATUS ===" -ForegroundColor Cyan
if ($done) {
    Write-Host "Status: COMPLETE ✅" -ForegroundColor Green
    Write-Host "Action: Open report.html" -ForegroundColor Yellow
} else {
    Write-Host "Status: RUNNING ⏳" -ForegroundColor Yellow
    Write-Host "Python Processes: $procs" -ForegroundColor White
    Write-Host "Files Created: $files" -ForegroundColor White
    Write-Host "Action: Wait 5 more minutes" -ForegroundColor Yellow
}
```

---

## Emergency Stop

```powershell
Get-Process python | Stop-Process -Force
```

---

**Use these commands to check test progress at any time!**

