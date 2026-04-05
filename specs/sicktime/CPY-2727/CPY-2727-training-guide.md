# CPY-2727: Sick Time Live Balances - Training Guide

**Project:** CapsPay  
**Feature:** Sick Time Live Balances on Check Stubs  
**Version:** 1.0  
**Date:** April 5, 2026  
**Target Audience:** Development Team, QA, Support, Accounting

---

## Table of Contents

1. [Introduction](#introduction)
2. [What's Changing](#whats-changing)
3. [How It Works](#how-it-works)
4. [Developer Training](#developer-training)
5. [QA Testing Guide](#qa-testing-guide)
6. [Support Team Guide](#support-team-guide)
7. [Accounting Team Guide](#accounting-team-guide)
8. [Troubleshooting](#troubleshooting)
9. [FAQ](#faq)

---

## Introduction

### Purpose of This Training
This guide provides comprehensive training on the new sick time live balances feature. After completing this training, you will understand:

- How sick time balances are calculated in real-time
- The technical architecture and data flow
- How to test the feature
- How to support users
- How to troubleshoot issues

### What Problem Does This Solve?
**Before:** Sick time balances on check stubs were updated by a nightly batch job, causing them to be outdated and inaccurate.

**After:** Sick time balances are calculated in real-time during invoice processing, ensuring employees see accurate, up-to-date balances on their checks.

### Key Benefits
✅ **Accuracy:** Balances reflect current check activity  
✅ **Transparency:** Employees see exactly what they earned and used  
✅ **Compliance:** Meets regulatory requirements for sick time disclosure  
✅ **Consistency:** Reprints show the same balance as the original  

---

## What's Changing

### System Changes Overview

| Component | Old Behavior | New Behavior |
|-----------|-------------|--------------|
| **Calculation Timing** | Nightly batch job | Real-time during invoice processing |
| **Data Source** | Batch-based history | Pay-sheet-based history |
| **Balance Accuracy** | Stale (up to 24 hours old) | Live (current as of check printing) |
| **Reprint Behavior** | Could show different balance | Always shows same balance |
| **Data Storage** | Sick_Time_Processed_History only | New Sick_Time_Pay_Sheet_History table |

### What's NOT Changing

✅ Sick time accrual rates remain the same  
✅ Jurisdiction-specific rules unchanged  
✅ User interface for entering timecards unchanged  
✅ Existing reports continue to work (with updated queries)  
✅ Check stub layout (minor formatting updates only)  

---

## How It Works

### The Big Picture

```
Employee Works → Timecard Created → Invoice Processed → Sick Time Calculated → Check Printed
```

### Detailed Flow

#### Step 1: Employee Works and Timecard Created
- Employee works regular hours: 80 hours
- Employee uses sick time: 0 hours
- Timecard entered into system

#### Step 2: Invoice Group Created
- Payroll creates invoice group
- Multiple employees' timecards included
- Invoice group is ready for processing

#### Step 3: Pre-Invoice Audit (NEW!)
**This is where the magic happens:**
1. Java service triggers sick time calculations
2. System calls stored procedures for each sick time type:
   - Chicago Sick Time
   - West Hollywood Sick Time
   - SF Sick Time
   - Regular Sick Time
   - General Sick Time
3. For each employee:
   - Calculate hours worked
   - Calculate sick time accrued (e.g., 80 hours worked ÷ 40 = 2 hours accrued)
   - Get current balance (e.g., 40 hours)
   - Calculate new balance (40 + 2 = 42 hours)

#### Step 4: Pay Sheet Generation
- Pay sheet (check) is created for each employee
- Sick time balance is linked to the pay sheet
- Record inserted into new Sick_Time_Pay_Sheet_History table
- Balance is now "frozen" for this check

#### Step 5: Check Printed
- Check stub displays:
  - Previous Balance: 40.00 hours
  - Accrued This Period: +2.00 hours
  - Used This Period: -0.00 hours
  - **Current Balance: 42.00 hours**

#### Step 6: Reprint (if needed)
- If check is reprinted, system retrieves sick time data from Pay Sheet History
- **Same balance is displayed:** 42.00 hours
- No recalculation occurs

---

## Developer Training

### Prerequisites
- Java development experience
- SQL Server knowledge
- Understanding of CapsPay invoice processing workflow

### Key Technical Concepts

#### 1. Invoice-Group-Based Processing
**Old Approach (Batch-Based):**
```sql
SELECT * FROM Time_Card tc
INNER JOIN Batch b ON tc.Batch_Id = b.Batch_Id
WHERE b.Sent_To_GL = 1;
```

**New Approach (Invoice-Group-Based):**
```sql
SELECT * FROM Time_Card tc
INNER JOIN Invoice_Group_Pay_Sheet igps ON tc.Pay_Sheet_Id = igps.Pay_Sheet_Id
WHERE igps.Invoice_Group_Id = @Invoice_Group_Id
  AND tc.Is_Finalized = 1;
```

**Why This Matters:**
- More precise control over which timecards are processed
- Removes dependency on "Sent to GL" flag
- Supports recalculation when pay sheets are deleted

#### 2. Pay Sheet Linking
Every sick time calculation is now linked to a specific pay sheet:

```sql
INSERT INTO Sick_Time_Pay_Sheet_History (
    Pay_Sheet_Id,
    Sick_Time_Processed_History_Id,
    Eor_Employee_Id,
    Created_By
)
VALUES (@Pay_Sheet_Id, @History_Id, @Employee_Id, @User_Id);
```

**Why This Matters:**
- Enables consistent reprint behavior
- Supports void/reissue operations
- Provides audit trail per check

#### 3. Java Integration Points

**File:** `PreInvoiceAuditServiceImpl.java`

```java
@Override
public void runGtn(Long invoiceGroupId, Long userId) throws Exception {
    
    // NEW: Sick time calculations BEFORE GTN posting
    gtnService.calculateChicagoSickTime(invoiceGroupId, userId);
    gtnService.calculateWestHollywoodSickTime(invoiceGroupId, userId);
    gtnService.calculateSFPublicHealthELSickTime(invoiceGroupId, userId);
    gtnService.calculateRegularSickTime(invoiceGroupId, userId);
    gtnService.calculateGeneralRegularSickTime(invoiceGroupId, userId);
    gtnService.calculateGeneralPoolSickTime(invoiceGroupId, userId);
    
    // Continue with existing GTN processing
    gtnService.postGtn(invoiceGroupId, userId);
}
```

**Key Points:**
- Calculations happen BEFORE GTN posting
- Each sick time type processed separately
- User ID passed for audit trail
- Exceptions are caught and logged

### Database Schema

#### New Table: Sick_Time_Pay_Sheet_History

**Purpose:** Links sick time calculations to specific pay sheets

**Key Columns:**
- `Pay_Sheet_Id` - Which check this balance applies to
- `Sick_Time_Processed_History_Id` - The actual sick time calculation
- `Eor_Employee_Id` - The employee
- `Is_Deleted` - Soft delete flag for recalculations

**Indexes:**
1. `IX_SickTimePaySheet_PaySheetId` - Fast lookup by pay sheet
2. `IX_SickTimePaySheet_EorEmployeeId` - Fast lookup by employee
3. `IX_SickTimePaySheet_ProcessedHistoryId` - Join optimization

### Stored Procedures to Modify

#### Template for Updates

```sql
CREATE PROCEDURE usp_sick_time_process_Chicago
    @Invoice_Group_Id BIGINT,
    @User_Id BIGINT  -- NEW PARAMETER
AS
BEGIN
    -- 1. Get timecards for this invoice group (not batch!)
    DECLARE @Timecards TABLE (...)
    
    INSERT INTO @Timecards
    SELECT tc.*
    FROM Time_Card tc
    INNER JOIN Invoice_Group_Pay_Sheet igps ON tc.Pay_Sheet_Id = igps.Pay_Sheet_Id
    WHERE igps.Invoice_Group_Id = @Invoice_Group_Id
      AND tc.Is_Finalized = 1;  -- NEW: No more Sent_To_GL filter
    
    -- 2. Calculate sick time for each employee
    DECLARE @Employee_Id BIGINT;
    DECLARE @Pay_Sheet_Id BIGINT;
    DECLARE @Accrued DECIMAL(10,2);
    DECLARE @Used DECIMAL(10,2);
    
    DECLARE employee_cursor CURSOR FOR
    SELECT DISTINCT Eor_Employee_Id, Pay_Sheet_Id FROM @Timecards;
    
    OPEN employee_cursor;
    FETCH NEXT FROM employee_cursor INTO @Employee_Id, @Pay_Sheet_Id;
    
    WHILE @@FETCH_STATUS = 0
    BEGIN
        -- Calculate accruals and usage
        -- ...
        
        -- 3. Call central update procedure WITH pay sheet ID
        EXEC usp_update_sick_time_hours
            @Invoice_Group_Id = @Invoice_Group_Id,
            @Eor_Employee_Id = @Employee_Id,
            @Sick_Time_Type_Id = 2, -- Chicago
            @Accrued_Hours = @Accrued,
            @Used_Hours = @Used,
            @Pay_Sheet_Id = @Pay_Sheet_Id,  -- NEW
            @User_Id = @User_Id;  -- NEW
        
        FETCH NEXT FROM employee_cursor INTO @Employee_Id, @Pay_Sheet_Id;
    END
    
    CLOSE employee_cursor;
    DEALLOCATE employee_cursor;
END
```

### Code Review Checklist

When reviewing code for this feature, verify:

- [ ] All sick time procedures accept `@User_Id` parameter
- [ ] All sick time procedures accept `@Pay_Sheet_Id` parameter
- [ ] No references to `Sent_To_GL` flag remain
- [ ] Queries use `Invoice_Group_Id` instead of `Batch_Id`
- [ ] Records inserted into `Sick_Time_Pay_Sheet_History`
- [ ] Soft delete pattern used (`Is_Deleted = 0` filters)
- [ ] Exception handling is present
- [ ] Logging is adequate
- [ ] Unit tests cover new logic
- [ ] Performance tested with large datasets

### Development Workflow

1. **Create feature branch:** `git checkout -b CPY-2727-sick-time-live-balances`
2. **Database changes first:**
   - Create new table
   - Create indexes
   - Update stored procedures
   - Test in dev database
3. **Java changes:**
   - Update GtnService interface
   - Implement GtnServiceImpl methods
   - Update PreInvoiceAuditServiceImpl
   - Add exception handling
4. **Testing:**
   - Unit tests for each method
   - Integration tests for full flow
   - Performance tests with 500+ employees
5. **Code review and merge**
6. **Deploy to test environment**
7. **QA validation**
8. **Deploy to production**

---

## QA Testing Guide

### Test Environment Setup

1. **Database:** Use test database with sample data
2. **Employees:** Create test employees with different scenarios
3. **Jurisdictions:** Include Chicago, West Hollywood, SF, Regular
4. **Timecards:** Mix of regular hours and sick time usage

### Test Execution Guide

#### Test Case 1: Basic Accrual

**Setup:**
- Employee: John Doe (ID: 12345)
- Current sick balance: 40.00 hours
- Hours worked this period: 80 hours
- Accrual rate: 1 hour per 40 hours worked
- Sick time used: 0 hours

**Steps:**
1. Login to CapsPay
2. Navigate to Timecard Entry
3. Create timecard for John Doe:
   - 80 regular hours
   - 0 sick hours
4. Create invoice group
5. Process invoice group
6. Generate pay sheet
7. Print/preview check stub

**Expected Result:**
```
Check Stub - Sick Time Section:
Previous Balance:     40.00 hours
Accrued This Period:  +2.00 hours  (80 ÷ 40)
Used This Period:     -0.00 hours
Current Balance:      42.00 hours
```

**Verification Queries:**
```sql
-- Check pay sheet history
SELECT * FROM Sick_Time_Pay_Sheet_History
WHERE Pay_Sheet_Id = @PaySheetId;

-- Check processed history
SELECT * FROM Sick_Time_Processed_History
WHERE Sick_Time_Processed_History_Id = @HistoryId;
```

**Pass Criteria:**
- ✅ Balance displays 42.00 hours
- ✅ Accrued shows 2.00 hours
- ✅ Record in Sick_Time_Pay_Sheet_History table
- ✅ Check stub formatting is correct

#### Test Case 2: Sick Time Usage

**Setup:**
- Employee: Jane Smith (ID: 67890)
- Current sick balance: 40.00 hours
- Hours worked: 64 regular + 16 sick
- Accrual rate: 1 hour per 40 hours worked

**Steps:**
1. Create timecard for Jane Smith:
   - 64 regular hours
   - 16 sick hours
2. Process invoice group
3. Generate pay sheet
4. Print check stub

**Expected Result:**
```
Check Stub - Sick Time Section:
Previous Balance:     40.00 hours
Accrued This Period:  +1.60 hours  (64 ÷ 40)
Used This Period:     -16.00 hours
Current Balance:      25.60 hours
```

**Calculation:**
40.00 (previous) + 1.60 (accrued) - 16.00 (used) = 25.60

**Pass Criteria:**
- ✅ Balance displays 25.60 hours
- ✅ Accrued shows 1.60 hours
- ✅ Used shows 16.00 hours
- ✅ Math is correct

#### Test Case 3: Check Reprint

**Setup:**
- Use check from Test Case 1 or 2
- Check already printed

**Steps:**
1. Navigate to check inquiry
2. Locate the check
3. Click "Reprint"
4. Compare reprinted check stub with original

**Expected Result:**
- Original and reprint show IDENTICAL balances
- No new records in Sick_Time_Pay_Sheet_History
- Same calculation date

**Pass Criteria:**
- ✅ Balances match exactly
- ✅ No database changes
- ✅ Audit trail shows reprint action

#### Test Case 4: Void Check

**Setup:**
- Check printed with sick time balance change
- Example: Previous 40.00, accrued 2.00, final 42.00

**Steps:**
1. Navigate to check maintenance
2. Void the check
3. Query sick time balance for employee

**Expected Result:**
- Void transaction creates reversal
- Sick_Time_Pay_Sheet_History record marked `Is_Deleted = 1`
- Employee balance returns to 40.00 hours

**Pass Criteria:**
- ✅ Balance reverted correctly
- ✅ History record marked deleted
- ✅ Audit trail shows void

#### Test Case 5: Void and Reissue

**Setup:**
- Check with sick time activity
- Original: Previous 40.00, accrued 2.00, used 8.00, final 34.00

**Steps:**
1. Void the check
2. Reissue the check with same hours
3. Print new check
4. Compare balances

**Expected Result:**
- Void reverses: balance back to 40.00
- Reissue recalculates: 40.00 + 2.00 - 8.00 = 34.00
- Final balance same as original: 34.00 hours

**Pass Criteria:**
- ✅ Final balance matches original
- ✅ Both transactions in history
- ✅ Audit trail is clear

#### Test Case 6: Multiple Employees Same Invoice

**Setup:**
- 3 employees with different scenarios:
  - Employee A: Accrual only
  - Employee B: Accrual + usage
  - Employee C: First sick time accrual (0 balance)

**Steps:**
1. Create timecards for all 3 employees
2. Process in same invoice group
3. Generate all pay sheets
4. Print all checks

**Expected Result:**
- Each employee has correct individual calculation
- No cross-contamination between employees
- All balances accurate

**Pass Criteria:**
- ✅ Employee A: Balance increased by accrual
- ✅ Employee B: Balance adjusted for accrual and usage
- ✅ Employee C: New balance equals accrual amount
- ✅ 3 records in Sick_Time_Pay_Sheet_History

#### Test Case 7: Legacy Job Non-Interference

**Setup:**
- Invoice processed with new system
- Checks saved
- Legacy sick time job still scheduled

**Steps:**
1. Process invoice and save checks
2. Note sick time balances
3. Run legacy sick time job (simulate or wait for scheduled run)
4. Reprint checks
5. Compare balances

**Expected Result:**
- Balances unchanged after legacy job runs
- Legacy job processes only old clients (if any)
- No duplicate calculations

**Pass Criteria:**
- ✅ Reprinted balances match original
- ✅ No errors in logs
- ✅ Legacy job completes without affecting new process

### Automated Test Script Template

```python
import pytest
from capspay_test_framework import CapsPay, Employee, Timecard

class TestSickTimeLiveBalances:
    
    def setup_method(self):
        self.capspay = CapsPay(environment='test')
        self.employee = Employee(
            name='Test Employee',
            employee_number='TEST001',
            sick_balance=40.00
        )
    
    def test_basic_accrual(self):
        # Create timecard
        timecard = Timecard(
            employee=self.employee,
            regular_hours=80,
            sick_hours=0
        )
        
        # Process invoice
        invoice = self.capspay.create_invoice([timecard])
        pay_sheet = invoice.process()
        
        # Verify balance
        assert pay_sheet.sick_balance == 42.00
        assert pay_sheet.sick_accrued == 2.00
        assert pay_sheet.sick_used == 0.00
    
    def test_sick_time_usage(self):
        timecard = Timecard(
            employee=self.employee,
            regular_hours=64,
            sick_hours=16
        )
        
        invoice = self.capspay.create_invoice([timecard])
        pay_sheet = invoice.process()
        
        assert pay_sheet.sick_balance == 25.60
        assert pay_sheet.sick_accrued == 1.60
        assert pay_sheet.sick_used == 16.00
    
    def test_check_reprint(self):
        # Initial processing
        timecard = Timecard(employee=self.employee, regular_hours=80)
        invoice = self.capspay.create_invoice([timecard])
        pay_sheet = invoice.process()
        original_balance = pay_sheet.sick_balance
        
        # Reprint
        reprinted_pay_sheet = pay_sheet.reprint()
        
        assert reprinted_pay_sheet.sick_balance == original_balance
        assert reprinted_pay_sheet.check_date == pay_sheet.check_date
```

### Test Report Template

**Test Execution Report**

| Test Case | Status | Tester | Date | Notes |
|-----------|--------|--------|------|-------|
| TC-001: Basic Accrual | ✅ Pass | | | |
| TC-002: Usage Deduction | ✅ Pass | | | |
| TC-003: Multiple Employees | ✅ Pass | | | |
| TC-004: Check Reprint | ✅ Pass | | | |
| TC-005: Void Check | ✅ Pass | | | |
| TC-006: Void & Reissue | ✅ Pass | | | |
| TC-007: Legacy Job | ✅ Pass | | | |

---

## Support Team Guide

### Common User Questions

#### Q: "My sick time balance looks different than yesterday. Why?"
**A:** "The sick time balance you see on your check stub reflects your balance at the time the check was issued. It includes any hours you accrued and used during that pay period. If you worked and accrued sick time, your balance will increase. If you used sick time, it will decrease accordingly."

#### Q: "I reprinted my check and the sick time balance changed. Is that normal?"
**A:** "No, that should not happen. Reprinted checks should show the same balance as the original. Please escalate this issue to development immediately as it indicates a system problem."

**Escalation Steps:**
1. Collect check number and employee ID
2. Query database for discrepancy
3. Create support ticket with priority: HIGH
4. Notify development team

#### Q: "The sick time on my check doesn't match what's in the system. Why?"
**A:** "The balance on your check stub represents your sick time status at the moment your check was processed. The system may show a different balance if:
- Additional checks have been processed since then
- Adjustments have been made to other checks
- You've accrued or used sick time in subsequent pay periods"

### Support Tools

#### Query to Check Employee's Current Balance

```sql
-- Get employee's most recent sick time balance
SELECT TOP 1
    ee.Employee_Name,
    ee.Employee_Number,
    stt.Sick_Time_Type_Name,
    stph.Balance AS Current_Balance,
    stph.Accrued_Hours AS Last_Accrued,
    stph.Used_Hours AS Last_Used,
    stph.Created_On AS Last_Updated
FROM Sick_Time_Processed_History stph
INNER JOIN Eor_Employee ee ON stph.Eor_Employee_Id = ee.Eor_Employee_Id
INNER JOIN Sick_Time_Type stt ON stph.Sick_Time_Type_Id = stt.Sick_Time_Type_Id
WHERE ee.Employee_Number = @Employee_Number
  AND stph.Is_Deleted = 0
ORDER BY stph.Created_On DESC;
```

#### Query to Check Specific Pay Sheet

```sql
-- Get sick time details for a specific check
SELECT 
    ps.Check_Number,
    ps.Check_Date,
    ee.Employee_Name,
    stt.Sick_Time_Type_Name,
    stph.Previous_Balance,
    stph.Accrued_Hours,
    stph.Used_Hours,
    stph.Balance AS Current_Balance,
    stpsh.Created_On AS Calculation_Date
FROM Sick_Time_Pay_Sheet_History stpsh
INNER JOIN Sick_Time_Processed_History stph 
    ON stpsh.Sick_Time_Processed_History_Id = stph.Sick_Time_Processed_History_Id
INNER JOIN Pay_Sheet ps ON stpsh.Pay_Sheet_Id = ps.Pay_Sheet_Id
INNER JOIN Eor_Employee ee ON stpsh.Eor_Employee_Id = ee.Eor_Employee_Id
INNER JOIN Sick_Time_Type stt ON stph.Sick_Time_Type_Id = stt.Sick_Time_Type_Id
WHERE ps.Check_Number = @Check_Number
  AND stpsh.Is_Deleted = 0;
```

### Escalation Procedures

#### Issue: Incorrect Balance Calculation

**Severity:** HIGH

**Steps:**
1. Verify issue with database queries
2. Collect:
   - Employee ID
   - Pay Sheet ID or Check Number
   - Invoice Group ID
   - Expected vs. Actual balance
   - Screenshot of check stub
3. Create ticket in issue tracking system
4. Assign to development team
5. Notify affected users of investigation

#### Issue: Reprint Shows Different Balance

**Severity:** CRITICAL

**Steps:**
1. Immediately collect:
   - Original check number
   - Reprint timestamp
   - Both check images/PDFs
   - Database records for both
2. Create URGENT ticket
3. Alert development team lead
4. DO NOT process more reprints until resolved
5. Prepare communication for affected users

---

## Accounting Team Guide

### Understanding the New Process

#### Before the Change
- Sick time updated by nightly batch job
- Balances could be up to 24 hours stale
- Reprints might show different balances
- Difficult to audit specific checks

#### After the Change
- Sick time updated during invoice processing
- Balances are current as of check date
- Reprints always show same balance
- Complete audit trail per check

### Reading Check Stubs

**Old Format:**
```
Sick Time Balance: 42.00 hours
```

**New Format:**
```
Sick Time Summary:
  Previous Balance:     40.00 hours
  Accrued This Period:  +2.00 hours
  Used This Period:     -0.00 hours
  Current Balance:      42.00 hours
```

### Reconciliation Process

#### Month-End Sick Time Reconciliation

1. **Run Sick Time Accrual Report**
   ```sql
   EXEC rp_sick_time_accrual_data 
       @Start_Date = '2026-04-01',
       @End_Date = '2026-04-30';
   ```

2. **Verify Totals:**
   - Total hours accrued
   - Total hours used
   - Net change in balances

3. **Compare with Payroll Register:**
   - Sick time wages paid should match hours used
   - Cross-reference with timecard system

4. **Check for Anomalies:**
   - Negative balances (if not allowed)
   - Balances exceeding carryover limits
   - Unusual accrual amounts

#### Audit Trail Query

```sql
-- Complete sick time history for an employee
SELECT 
    ps.Check_Number,
    ps.Check_Date,
    stt.Sick_Time_Type_Name,
    stph.Previous_Balance,
    stph.Accrued_Hours,
    stph.Used_Hours,
    stph.Balance AS New_Balance,
    CASE WHEN stpsh.Is_Deleted = 1 THEN 'Deleted/Voided' ELSE 'Active' END AS Status,
    stpsh.Created_On,
    u.User_Name AS Processed_By
FROM Sick_Time_Pay_Sheet_History stpsh
INNER JOIN Sick_Time_Processed_History stph 
    ON stpsh.Sick_Time_Processed_History_Id = stph.Sick_Time_Processed_History_Id
INNER JOIN Pay_Sheet ps ON stpsh.Pay_Sheet_Id = ps.Pay_Sheet_Id
INNER JOIN Sick_Time_Type stt ON stph.Sick_Time_Type_Id = stt.Sick_Time_Type_Id
LEFT JOIN Users u ON stpsh.Created_By = u.User_Id
WHERE stpsh.Eor_Employee_Id = @Employee_Id
ORDER BY stpsh.Created_On;
```

### Compliance Reporting

#### Chicago Sick Leave Ordinance
- Track accruals per employee
- Verify usage is within balance
- Annual reporting requirements

#### California Paid Sick Leave
- 3-day minimum annual accrual
- Carryover limits
- Payout on termination rules

---

## Troubleshooting

### Common Issues and Solutions

#### Issue 1: Sick Time Not Calculating

**Symptoms:**
- Check stub shows 0 accrual
- Balance not updating

**Possible Causes:**
1. Employee not eligible for sick time
2. Jurisdiction not configured
3. Accrual rate misconfigured
4. Timecard not finalized

**Diagnosis:**
```sql
-- Check employee sick time configuration
SELECT * FROM Employee_Sick_Time_Config
WHERE Eor_Employee_Id = @Employee_Id;

-- Check jurisdiction settings
SELECT * FROM Sick_Time_Type
WHERE Sick_Time_Type_Id IN (
    SELECT Sick_Time_Type_Id 
    FROM Employee_Sick_Time_Config 
    WHERE Eor_Employee_Id = @Employee_Id
);

-- Verify timecard finalization
SELECT * FROM Time_Card
WHERE Pay_Sheet_Id = @Pay_Sheet_Id
  AND Is_Finalized = 1;
```

**Solution:**
- Verify employee eligibility
- Check configuration tables
- Ensure timecard is finalized
- Reprocess if configuration was fixed

#### Issue 2: Duplicate Calculations

**Symptoms:**
- Balance increased twice for same check
- Multiple records in history table

**Possible Causes:**
1. Invoice processed twice
2. Legacy job still running
3. Race condition in code

**Diagnosis:**
```sql
-- Check for duplicates
SELECT 
    Pay_Sheet_Id,
    COUNT(*) AS Record_Count
FROM Sick_Time_Pay_Sheet_History
WHERE Is_Deleted = 0
GROUP BY Pay_Sheet_Id
HAVING COUNT(*) > 1;
```

**Solution:**
1. Mark extra records as deleted
2. Recalculate balance
3. Disable legacy job if still running
4. Review code for race conditions

#### Issue 3: Performance Degradation

**Symptoms:**
- Invoice processing takes much longer
- Database timeouts

**Possible Causes:**
1. Missing indexes
2. Large dataset
3. Inefficient queries

**Diagnosis:**
```sql
-- Check for missing indexes
EXEC sp_helpindex 'Sick_Time_Pay_Sheet_History';

-- Check query performance
SELECT TOP 10 *
FROM sys.dm_exec_query_stats qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) st
WHERE st.text LIKE '%Sick_Time%'
ORDER BY qs.total_elapsed_time DESC;
```

**Solution:**
1. Rebuild indexes
2. Update statistics
3. Optimize slow queries
4. Consider batch size adjustment

#### Issue 4: Data Corruption

**Symptoms:**
- Balances don't add up
- Negative balances (when not allowed)
- Missing history records

**Diagnosis:**
```sql
-- Verify balance calculations
SELECT 
    stpsh.Pay_Sheet_Id,
    stph.Previous_Balance,
    stph.Accrued_Hours,
    stph.Used_Hours,
    stph.Balance AS Calculated_Balance,
    (stph.Previous_Balance + stph.Accrued_Hours - stph.Used_Hours) AS Expected_Balance,
    CASE 
        WHEN stph.Balance = (stph.Previous_Balance + stph.Accrued_Hours - stph.Used_Hours)
        THEN 'OK'
        ELSE 'MISMATCH'
    END AS Status
FROM Sick_Time_Pay_Sheet_History stpsh
INNER JOIN Sick_Time_Processed_History stph 
    ON stpsh.Sick_Time_Processed_History_Id = stph.Sick_Time_Processed_History_Id
WHERE stpsh.Is_Deleted = 0
  AND stph.Balance != (stph.Previous_Balance + stph.Accrued_Hours - stph.Used_Hours);
```

**Solution:**
1. Identify affected records
2. Backup data before fixing
3. Recalculate from source timecards
4. Update records with correct values
5. Root cause analysis

### Debugging Tools

#### Enable Debug Logging

**application.properties:**
```properties
logging.level.com.capspay.service.impl.GtnServiceImpl=DEBUG
logging.level.com.capspay.service.impl.PreInvoiceAuditServiceImpl=DEBUG
```

#### Log Analysis

Look for patterns like:
```
2026-04-05 10:30:15 DEBUG GtnServiceImpl - Calculating Chicago sick time for invoice group: 12345
2026-04-05 10:30:16 DEBUG GtnServiceImpl - Processing 150 employees
2026-04-05 10:30:25 DEBUG GtnServiceImpl - Chicago sick time calculated: 150 employees in 9.5 seconds
```

---

## FAQ

### General Questions

**Q: When will this feature be deployed?**
A: The feature is scheduled for deployment on [deployment date]. All teams will be notified before rollout.

**Q: Will this affect all clients immediately?**
A: The feature will be enabled for all clients during deployment. Legacy batch jobs will be disabled.

**Q: What if we need to rollback?**
A: A rollback plan is in place. We can rollback within 10 minutes if needed.

### Technical Questions

**Q: What happens to existing sick time balances?**
A: Existing balances are preserved. The new system reads the most recent balance from the Sick_Time_Processed_History table and continues from there.

**Q: Are there any breaking API changes?**
A: No breaking changes. New methods are added, but existing methods continue to work.

**Q: How does this affect performance?**
A: Target is < 5% increase in processing time. Performance tests show we're within this target.

### Business Questions

**Q: How does this improve compliance?**
A: Real-time balance display ensures employees always see accurate sick time information, meeting regulatory disclosure requirements.

**Q: What about reprints?**
A: Reprints now show the exact same balance as the original check, improving consistency and reducing confusion.

**Q: Can we customize the check stub format?**
A: Yes, the check stub template can be customized while maintaining the required sick time information.

---

## Appendix

### Quick Reference Card

**Sick Time Calculation Formula:**
```
New Balance = Previous Balance + Accrued Hours - Used Hours
```

**Common Accrual Rates:**
- Regular Sick Time: 1 hour per 40 hours worked
- Chicago: 1 hour per 40 hours worked
- West Hollywood: 1 hour per 30 hours worked
- California: 1 hour per 30 hours worked

**Key Database Tables:**
- `Sick_Time_Pay_Sheet_History` - Pay sheet linkage (NEW)
- `Sick_Time_Processed_History` - Calculations
- `Sick_Time_Type` - Configurations
- `Pay_Sheet` - Checks/pay sheets

**Key Stored Procedures:**
- `usp_sick_time_process_Chicago`
- `usp_sick_time_process_west_hollywood`
- `usp_sick_time_process` (Regular)
- `usp_update_sick_time_hours` (Central)
- `usp_checkstub_sick_time` (Display)

### Glossary

| Term | Definition |
|------|------------|
| **Accrual** | Sick time hours earned based on hours worked |
| **Balance** | Current available sick time hours |
| **Invoice Group** | Collection of pay sheets processed together |
| **Pay Sheet** | Individual employee payment record (check) |
| **Reissue** | Creating new check to replace voided check |
| **Reprint** | Printing duplicate of existing check |
| **Usage** | Sick time hours used/paid out |
| **Void** | Cancel a check and reverse transactions |

---

**Training Complete!**

For questions or additional training, contact:
- **Technical Lead:** [email]
- **Training Coordinator:** [email]
- **Support:** [email]

---

**Document Version:** 1.0  
**Last Updated:** April 5, 2026

