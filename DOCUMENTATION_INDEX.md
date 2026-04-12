# TC047 & TC049 Documentation Index

## Quick Navigation

### 📋 Start Here
- **[WORK_COMPLETION_SUMMARY.md](./WORK_COMPLETION_SUMMARY.md)** - Overall completion status and deliverables

### 🔄 Combined Documentation
- **[TC047_TC049_REWRITE_SUMMARY.md](./TC047_TC049_REWRITE_SUMMARY.md)** - Combined summary of both test rewrites

---

## TC047: Late Posted Prior Year Payment

### 📚 Technical Documentation
- **[TC047_REWRITE_SUMMARY.md](./TC047_REWRITE_SUMMARY.md)**
  - Test scenarios explained (3 scenarios)
  - SQL query patterns
  - Business logic validation
  - Database tables used
  - Expected outputs

### ⚡ Quick Reference
- **[TC047_QUICK_COMMANDS.md](./TC047_QUICK_COMMANDS.md)**
  - Command-line examples
  - Sample outputs
  - Common issues & solutions
  - Parameter reference

### 🎯 What TC047 Tests
1. **Late-Posted Records Detection** - Records where Created_On year != Pay_Year
2. **YTD Wage Cap Tracking** - Verify wage caps tracked by Pay_Year
3. **Cross-Year Boundary** - Dec work posted in Jan validation

### 🔑 Key Command
```powershell
robot --variable PAY_YEAR:2026 --variable EOR_ID:1 --test TC047_Late_Posted_Prior_Year_Payment futa_bcr_cost_records_tests_performance_by_year.robot
```

---

## TC049: Leap Year Handling

### 📚 Technical Documentation
- **[TC049_REWRITE_SUMMARY.md](./TC049_REWRITE_SUMMARY.md)**
  - Leap year logic explained
  - Test scenarios detailed (3 scenarios)
  - Feb 29 validation
  - Date range validation
  - Leap year reference table

### ⚡ Quick Reference
- **[TC049_QUICK_COMMANDS.md](./TC049_QUICK_COMMANDS.md)**
  - Command-line examples for leap/non-leap years
  - Leap year quick reference table
  - Sample outputs
  - Validation checklist

### 🎯 What TC049 Tests
1. **Late February Records** - Feb 28-29 date handling
2. **Feb 29 Leap Day** - Validates Feb 29 only exists in leap years
3. **All February Records** - Comprehensive February date validation

### 🔑 Key Commands
```powershell
# Leap Year (2024)
robot --variable PAY_YEAR:2024 --variable EOR_ID:1 --test TC049_Leap_Year_Handling futa_bcr_cost_records_tests_performance_by_year.robot

# Non-Leap Year (2026)
robot --variable PAY_YEAR:2026 --variable EOR_ID:1 --test TC049_Leap_Year_Handling futa_bcr_cost_records_tests_performance_by_year.robot
```

---

## Test File Location

**Main Test File:**
```
D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert\futa_bcr_cost_records_tests_performance_by_year.robot
```

**Test Locations in File:**
- TC047: Lines 2488-2776 (289 lines)
- TC049: Lines 2784-3069 (286 lines)

---

## Quick Start Guide

### Run Both Tests
```powershell
cd D:\newcaps\tests\cpy-4767_futa_bcr_cost_records_insert
robot --variable PAY_YEAR:2026 --variable EOR_ID:1 --test TC047* --test TC049* futa_bcr_cost_records_tests_performance_by_year.robot
```

### Run with Verbose Logging
```powershell
robot --variable PAY_YEAR:2026 --variable EOR_ID:1 --test TC047* --test TC049* --loglevel DEBUG futa_bcr_cost_records_tests_performance_by_year.robot
```

### View Results
```powershell
Start-Process report.html
Start-Process log.html
```

---

## Documentation Structure

```
TC047 & TC049 Documentation/
│
├── DOCUMENTATION_INDEX.md (This file)
│   └── Navigation guide for all documentation
│
├── WORK_COMPLETION_SUMMARY.md
│   └── Overall completion status and deliverables
│
├── TC047_TC049_REWRITE_SUMMARY.md
│   └── Combined summary of both test rewrites
│
├── TC047_REWRITE_SUMMARY.md
│   ├── Test scenarios (3)
│   ├── SQL patterns
│   ├── Business logic
│   └── Expected outputs
│
├── TC047_QUICK_COMMANDS.md
│   ├── Command examples
│   ├── Sample outputs
│   └── Troubleshooting
│
├── TC049_REWRITE_SUMMARY.md
│   ├── Leap year logic
│   ├── Test scenarios (3)
│   ├── Feb 29 validation
│   └── Date validation
│
└── TC049_QUICK_COMMANDS.md
    ├── Command examples
    ├── Leap year reference
    └── Validation checklist
```

---

## Common Use Cases

### Use Case 1: First Time User
1. Read **WORK_COMPLETION_SUMMARY.md** for overview
2. Read **TC047_TC049_REWRITE_SUMMARY.md** for combined details
3. Review individual test summaries as needed
4. Use quick command files to run tests

### Use Case 2: Run TC047 Test
1. Check **TC047_QUICK_COMMANDS.md** for command syntax
2. Run test with appropriate parameters
3. Review **TC047_REWRITE_SUMMARY.md** if issues arise
4. Check output summary format

### Use Case 3: Run TC049 Test
1. Determine if test year is leap year
2. Check **TC049_QUICK_COMMANDS.md** for command syntax
3. Run test with appropriate year parameter
4. Review **TC049_REWRITE_SUMMARY.md** for leap year logic

### Use Case 4: Debugging Test Failures
1. Check **TC047_QUICK_COMMANDS.md** or **TC049_QUICK_COMMANDS.md** for troubleshooting
2. Review technical summary for expected behavior
3. Enable verbose logging
4. Check log.html for detailed execution

### Use Case 5: Understanding Business Logic
1. Read **TC047_REWRITE_SUMMARY.md** → "Business Logic Validated"
2. Read **TC049_REWRITE_SUMMARY.md** → "Business Logic Validated"
3. Review SQL query patterns section
4. Check specification reference

---

## Key Concepts

### TC047 Key Concepts
- **Late Posting**: Work performed in one year, posted in another
- **Pay_Year Attribution**: Wages count against work year, not posting year
- **YTD Tracking**: Running total by Employee + State + Pay_Year
- **Cross-Year Boundary**: December → January transition

### TC049 Key Concepts
- **Leap Year**: Year divisible by 4 (except century years not divisible by 400)
- **Feb 29**: Only valid in leap years
- **Date Validation**: Feb has 28 or 29 days based on year type
- **Late February**: Feb 28-29 edge case handling

---

## Test Parameters

| Parameter | Options | Description |
|-----------|---------|-------------|
| PAY_YEAR | 2024, 2025, 2026, etc. | Year to test |
| EOR_ID | 1 (CAPS), 3 (PAI) | Employer of Record |
| ENVIRONMENT | DEV, TEST | Database environment |

---

## Success Indicators

### Test Passes When:
- ✅ All SQL queries execute successfully
- ✅ No syntax errors
- ✅ Validation assertions pass
- ✅ Summary report generated
- ✅ Expected metrics in acceptable range

### Test Fails When:
- ❌ Database connection error
- ❌ Assertion failure (data integrity issue)
- ❌ Invalid dates detected (TC049)
- ❌ Feb 29 in non-leap year (TC049)
- ❌ Incorrect year attribution (TC047)

---

## Related Files

### Test Suite
- `futa_bcr_cost_records_tests_performance_by_year.robot` - Main test file

### Specification
- `CPY-4767_futa-bcr_cost_records_insert_spec.md` - Business requirements

### Other Documentation
- `Business_Test_Cases_Simple_Guide.html` - Business test guide
- `TEST_COVERAGE_GAP_ANALYSIS.md` - Coverage tracking

---

## Recommended Reading Order

### For Developers
1. WORK_COMPLETION_SUMMARY.md
2. TC047_REWRITE_SUMMARY.md
3. TC049_REWRITE_SUMMARY.md
4. TC047_TC049_REWRITE_SUMMARY.md

### For Testers
1. WORK_COMPLETION_SUMMARY.md
2. TC047_QUICK_COMMANDS.md
3. TC049_QUICK_COMMANDS.md
4. TC047_TC049_REWRITE_SUMMARY.md

### For Business Analysts
1. WORK_COMPLETION_SUMMARY.md
2. TC047_REWRITE_SUMMARY.md → "Business Logic Validated"
3. TC049_REWRITE_SUMMARY.md → "Business Logic Validated"
4. TC047_TC049_REWRITE_SUMMARY.md → "Test Coverage"

---

## Statistics

### Documentation Files
- Total Files: 7 (including this index)
- Total Lines: ~2,200 lines
- Total Size: Comprehensive coverage

### Code Changes
- Lines Modified: 575 lines (TC047: 289, TC049: 286)
- Lines Added: +482 (from original 93 lines)
- Test Scenarios: 6 (3 per test)
- SQL Queries: 6-7 independent queries

---

## Version Information

| Component | Version | Date |
|-----------|---------|------|
| TC047 Test | 1.0 | 2026-04-12 |
| TC049 Test | 1.0 | 2026-04-12 |
| Documentation | 1.0 | 2026-04-12 |
| Index | 1.0 | 2026-04-12 |

---

## Support

For questions or issues:
1. Check relevant documentation file
2. Review quick commands for examples
3. Enable verbose logging for debugging
4. Review log.html for detailed execution trace

---

## Last Updated
**Date:** April 12, 2026  
**Author:** GitHub Copilot  
**Status:** Complete

---

*End of Documentation Index*

