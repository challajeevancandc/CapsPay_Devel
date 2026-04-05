# Script Usage Guide - CPY-4767 Test Suite

**Last Updated:** April 5, 2026

---

## 🎯 Quick Start

### Recommended: Use the Master Script

```powershell
# Apply all schema fixes in one go
python fix_test_schema_master.py

# Or specify a file
python fix_test_schema_master.py path/to/test_file.robot
```

**This replaces all the old fix scripts!**

---

## 📁 Available Scripts

### ✅ **RECOMMENDED**

#### `fix_test_schema_master.py` ⭐ NEW
**Purpose:** Consolidated master script that replaces all other fix scripts  
**What it does:**
- ✅ Fixes all column names
- ✅ Removes non-existent column references
- ✅ Fixes table names
- ✅ Fixes JOIN-dependent columns
- ✅ Fixes date columns
- ✅ Fixes Robot Framework syntax
- ✅ Creates timestamped backups
- ✅ Validates fixes
- ✅ Full error handling

**Usage:**
```powershell
python fix_test_schema_master.py [filepath]
```

**Output:**
- Creates backup: `filename.robot.backup_YYYYMMDD_HHMMSS`
- Applies all fixes
- Shows summary of changes
- Validates results

---

### 📊 **UTILITY SCRIPTS**

#### `read_results.py`
**Purpose:** Parse and display Robot Framework test results  
**Usage:**
```powershell
# Default: reads results/output.xml
python read_results.py

# Specify file
python read_results.py path/to/output.xml
```

**Output:**
- Test pass/fail counts
- Failed test details
- Sample passed tests
- Link to full report

---

### ⚠️ **LEGACY SCRIPTS** (Deprecated - Use Master Script Instead)

These scripts are kept for reference but should NOT be used. Use `fix_test_schema_master.py` instead.

| Script | Status | Replacement |
|--------|--------|-------------|
| `apply_schema_fixes.py` | ⚠️ DEPRECATED | Use `fix_test_schema_master.py` |
| `advanced_schema_fixes.py` | ⚠️ DEPRECATED | Use `fix_test_schema_master.py` |
| `fix_all_schema_issues.py` | ⚠️ DEPRECATED | Use `fix_test_schema_master.py` |
| `fix_queries.py` | ⚠️ DEPRECATED | Use `fix_test_schema_master.py` |
| `fix_structure.py` | ⚠️ DEPRECATED | Use `fix_test_schema_master.py` |
| `fix_sp_tests.py` | ⚠️ DEPRECATED | Use `fix_test_schema_master.py` |
| `simplify_sp_tests.py` | ⚠️ DEPRECATED | Use `fix_test_schema_master.py` |

---

## 🔄 Typical Workflow

### 1. Make Changes to Tests
```powershell
# Edit the Robot test file
notepad futa_bcr_cost_records_tests.robot
```

### 2. Apply Schema Fixes (if needed)
```powershell
# Use master script to fix any schema issues
python fix_test_schema_master.py
```

### 3. Run Tests
```powershell
# Run all tests
robot --outputdir test_results futa_bcr_cost_records_tests.robot

# Or run specific categories
robot --include smoke futa_bcr_cost_records_tests.robot
robot --include critical futa_bcr_cost_records_tests.robot
```

### 4. Check Results
```powershell
# Parse results quickly
python read_results.py test_results/output.xml

# Or open full report
Start-Process test_results/report.html
```

---

## 🛟 Troubleshooting

### Issue: Schema fixes broke my tests

**Solution:**
```powershell
# Restore from backup (look for newest backup file)
Get-ChildItem *.backup* | Sort-Object LastWriteTime -Descending | Select-Object -First 1

# Copy it back
Copy-Item "futa_bcr_cost_records_tests.robot.backup_YYYYMMDD_HHMMSS" "futa_bcr_cost_records_tests.robot"
```

### Issue: Python script says "File not found"

**Solution:**
```powershell
# Make sure you're in the right directory
cd D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert

# Verify file exists
Get-ChildItem futa_bcr_cost_records_tests.robot

# Then run script
python fix_test_schema_master.py
```

### Issue: Tests timeout

**Solution:**
The test suite now has a 10-minute timeout per test. If tests still timeout:

1. **Run specific test categories:**
   ```powershell
   robot --include smoke futa_bcr_cost_records_tests.robot
   robot --include critical futa_bcr_cost_records_tests.robot
   ```

2. **Run individual tests:**
   ```powershell
   robot --test "TC001*" futa_bcr_cost_records_tests.robot
   ```

3. **Add database indexes** (if you have DBA access):
   ```sql
   CREATE INDEX IX_Ps_Eor_Tax_Tax_Type_Id ON CapsPay.Ps_Eor_Tax(Tax_Type_Id)
   CREATE INDEX IX_Ps_Eor_Tax_Created_On ON CapsPay.Ps_Eor_Tax(Created_On)
   ```

---

## 📝 What Changed in Code Review Fixes?

### 🔴 Critical Fixes Applied

1. **Fixed bug in `advanced_schema_fixes.py`**
   - Added missing return statement
   
2. **Added error handling to all Python scripts**
   - Try-except blocks
   - File backup before modification
   - Restore on error

3. **Added transaction rollback to Robot tests**
   - Tests that modify data now rollback on failure
   - Prevents test data pollution

4. **Added test timeout**
   - 10-minute timeout prevents hanging tests

### 🟡 High Priority Fixes Applied

5. **Extracted magic numbers to variables**
   - `${FUTA_BCR_TAX_TYPE_ID}` = 13341
   - `${EOR_CAPS}` = 1
   - `${EOR_PAI}` = 2
   - `${EOR_PAI_ALT}` = 3
   - `${PERFORMANCE_THRESHOLD_SECONDS}` = 60

6. **Created consolidated master script**
   - `fix_test_schema_master.py` replaces 7+ old scripts
   - Includes all fixes in proper order
   - Better error handling and logging

---

## 📚 Additional Resources

- **Test Execution Guide:** [TEST_EXECUTION_GUIDE.md](./TEST_EXECUTION_GUIDE.md)
- **Code Review Report:** [CODE_REVIEW_REPORT.md](./CODE_REVIEW_REPORT.md)
- **README:** [README.md](./README.md)

---

## ✅ Best Practices

1. **Always create backups** - The master script does this automatically
2. **Run smoke tests first** - Quick validation before full test run
3. **Use specific test tags** - Faster execution and easier debugging
4. **Check for errors immediately** - Use `read_results.py` or open `report.html`
5. **Restore from backup if needed** - Backups are timestamped for easy identification

---

**Questions?** See [CODE_REVIEW_REPORT.md](./CODE_REVIEW_REPORT.md) for detailed analysis.

