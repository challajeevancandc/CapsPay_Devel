# CPY-2727: Sick Time Live Balances Specification

**Project:** CapsPay  
**Feature:** Sick Time Live Balances on Check Stubs  
**Date Created:** April 5, 2026  
**Status:** In Development  
**Priority:** High  

---

## Table of Contents

1. [Executive Summary](#executive-summary)
2. [Business Requirements](#business-requirements)
3. [Technical Architecture](#technical-architecture)
4. [Schema Changes](#schema-changes)
5. [Stored Procedure Enhancements](#stored-procedure-enhancements)
6. [Java Integration](#java-integration)
7. [Reporting Updates](#reporting-updates)
8. [Test Cases](#test-cases)
9. [Performance Optimization](#performance-optimization)
10. [Deployment Plan](#deployment-plan)
11. [Rollback Strategy](#rollback-strategy)

---

## Executive Summary

### Overview
This specification outlines the implementation of real-time sick time balance calculations on employee check stubs. The current system displays stale sick time balances from the last scheduled job run. The new system will calculate and display live balances that include:

- Current sick time balance
- New accruals from the current timecard
- Hours paid out in the current timecard
- Final updated balance reflecting the current check

### Goals
- **Accuracy**: Display real-time sick time balances on check stubs
- **Transparency**: Show employees their exact sick time status including accruals and usage
- **Compliance**: Meet regulatory requirements for sick time disclosure
- **Performance**: Maintain system performance during invoice processing
- **Reliability**: Ensure calculations remain consistent across reprints and adjustments

### Success Criteria
✅ Check stubs display accurate sick time balances reflecting current check activity  
✅ Accrued hours are properly added to balances  
✅ Used hours are properly deducted from balances  
✅ Reprinted checks show identical balances  
✅ Void/reissue operations handle balances correctly  
✅ Legacy automated jobs do not interfere with new process  
✅ Performance impact is minimal (< 5% increase in GTN processing time)  

---

## Business Requirements

### BR-001: Live Sick Time Balance Display
**Priority:** P0 (Critical)  
**Description:** Check stubs must display the updated sick leave balance based on current totals plus new accruals minus pay-out hours.

**Acceptance Criteria:**
- Balance calculation formula: `Final Balance = Current Balance + Accrued Hours - Used Hours`
- Balance updates occur during invoice group finalization
- Balance is frozen at pay sheet generation time
- Balance remains constant for reprints

### BR-002: Sick Time Accrual Display
**Priority:** P0 (Critical)  
**Description:** Display sick time accrued within the check's pay period.

**Acceptance Criteria:**
- Accrued hours are calculated per jurisdiction rules
- Accrual amount is visible on check stub
- Accrual logic supports multiple sick time types (Regular, Chicago, West Hollywood, SF, General)

### BR-003: Sick Time Usage Reflection
**Priority:** P0 (Critical)  
**Description:** If an employee uses sick time, the balance must reflect the deducted hours.

**Acceptance Criteria:**
- Sick time usage is deducted from balance
- Usage is tracked at pay sheet level
- Multiple usage entries on same check are aggregated correctly

### BR-004: Backward Compatibility
**Priority:** P1 (High)  
**Description:** The automated sick time job must not affect clients using the new process.

**Acceptance Criteria:**
- Legacy jobs can be disabled without breaking existing functionality
- Clients not migrated to new process continue working as before
- Migration path is clear and documented

### BR-005: Adjustment Handling
**Priority:** P0 (Critical)  
**Description:** All payroll adjustments must correctly handle sick time balances.

**Adjustment Types:**
| Adjustment Type | Expected Behavior |
|----------------|-------------------|
| **Void** | Balances reduced by original check amounts |
| **Void & Reissue** | Balances remain identical to original |
| **Reprint** | Balances remain identical to original |
| **Reissue** | Balances remain identical to original |
| **Delete Pay Sheet** | Balances recalculated, history entry marked as deleted |

---

## Technical Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Invoice Processing                        │
│                                                               │
│  ┌───────────────────────────────────────────────────────┐  │
│  │ PreInvoiceAuditServiceImpl.runGtn()                    │  │
│  │                                                         │  │
│  │  1. Calculate Chicago Sick Time                        │  │
│  │  2. Calculate West Hollywood Sick Time                 │  │
│  │  3. Calculate SF Public Health EL Sick Time            │  │
│  │  4. Calculate Regular Sick Time                        │  │
│  │  5. Calculate General Regular Sick Time                │  │
│  │  6. Calculate General Pool Sick Time                   │  │
│  │  7. Post GTN                                            │  │
│  └───────────────────────────────────────────────────────┘  │
│                           │                                   │
└───────────────────────────┼───────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                 Stored Procedure Layer                       │
│                                                               │
│  ┌─────────────────────┐  ┌──────────────────────────────┐  │
│  │ Invoice Group Level │  │ Pay Sheet Level              │  │
│  │                     │  │                              │  │
│  │ • Calculate accruals│  │ • Finalize balances          │  │
│  │ • Process usage     │  │ • Store to history table     │  │
│  │ • Determine balance │  │ • Generate check stub data   │  │
│  └─────────────────────┘  └──────────────────────────────┘  │
│                                                               │
└───────────────────────────┼───────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                    Data Persistence                          │
│                                                               │
│  ┌──────────────────────────────────────────────────────┐   │
│  │ Sick_Time_Pay_Sheet_History                          │   │
│  │                                                       │   │
│  │ • Pay_Sheet_Id                                       │   │
│  │ • Sick_Time_Processed_History_Id                     │   │
│  │ • Eor_Employee_Id                                    │   │
│  │ • Is_Deleted                                         │   │
│  │ • Audit fields                                       │   │
│  └──────────────────────────────────────────────────────┘   │
│                                                               │
└───────────────────────────────────────────────────────────────┘
                            │
                            ▼
┌─────────────────────────────────────────────────────────────┐
│                    Reporting Layer                           │
│                                                               │
│  • rp_sick_time_accrual_data                                │
│  • rp_sick_time_accrual_data_excel                          │
│  • usp_checkstub_sick_time                                  │
│  • usp_checkstub_sick_balance                               │
│                                                               │
└─────────────────────────────────────────────────────────────┘
```

---

## Schema Changes

### New Table: Sick_Time_Pay_Sheet_History

**Purpose:** Track sick time accruals, usage, and final balances at the pay sheet (check) level.

**Schema Definition:**

```sql
CREATE TABLE CapsPay.Sick_Time_Pay_Sheet_History (
    Sick_Time_Pay_Sheet_History_Id BIGINT IDENTITY(1,1) PRIMARY KEY,
    Pay_Sheet_Id BIGINT NOT NULL,
    Sick_Time_Processed_History_Id BIGINT NOT NULL,
    Eor_Employee_Id BIGINT NOT NULL,
    Is_Deleted BIT NOT NULL DEFAULT 0,
    Created_By BIGINT NOT NULL,
    Created_On DATETIME NOT NULL DEFAULT GETDATE(),
    Updated_On DATETIME NULL,
    
    CONSTRAINT FK_SickTimePaySheet_PaySheet 
        FOREIGN KEY (Pay_Sheet_Id) 
        REFERENCES CapsPay.Pay_Sheet(Pay_Sheet_Id),
        
    CONSTRAINT FK_SickTimePaySheet_ProcessedHistory 
        FOREIGN KEY (Sick_Time_Processed_History_Id) 
        REFERENCES CapsPay.Sick_Time_Processed_History(Sick_Time_Processed_History_Id),
        
    CONSTRAINT FK_SickTimePaySheet_EorEmployee 
        FOREIGN KEY (Eor_Employee_Id) 
        REFERENCES CapsPay.Eor_Employee(Eor_Employee_Id)
);

-- Indexes for performance
CREATE NONCLUSTERED INDEX IX_SickTimePaySheet_PaySheetId 
    ON CapsPay.Sick_Time_Pay_Sheet_History(Pay_Sheet_Id) 
    INCLUDE (Sick_Time_Processed_History_Id, Eor_Employee_Id)
    WHERE Is_Deleted = 0;

CREATE NONCLUSTERED INDEX IX_SickTimePaySheet_ProcessedHistoryId 
    ON CapsPay.Sick_Time_Pay_Sheet_History(Sick_Time_Processed_History_Id)
    WHERE Is_Deleted = 0;

CREATE NONCLUSTERED INDEX IX_SickTimePaySheet_EorEmployeeId 
    ON CapsPay.Sick_Time_Pay_Sheet_History(Eor_Employee_Id)
    WHERE Is_Deleted = 0;
```

**Column Descriptions:**

| Column Name | Data Type | Nullable | Description |
|------------|-----------|----------|-------------|
| Sick_Time_Pay_Sheet_History_Id | BIGINT | No | Primary key, auto-increment |
| Pay_Sheet_Id | BIGINT | No | Foreign key to Pay_Sheet table |
| Sick_Time_Processed_History_Id | BIGINT | No | Foreign key to Sick_Time_Processed_History table |
| Eor_Employee_Id | BIGINT | No | Foreign key to Eor_Employee table |
| Is_Deleted | BIT | No | Soft delete flag (default: 0) |
| Created_By | BIGINT | No | User ID who created the record |
| Created_On | DATETIME | No | Timestamp of record creation |
| Updated_On | DATETIME | Yes | Timestamp of last update |

---

## Stored Procedure Enhancements

### Core Processing Procedures

The following stored procedures will be updated to support pay sheet-level sick time processing:

1. **usp_update_sick_time_hours** - Central procedure for updating sick time hours
2. **usp_sick_time_process_Chicago** - Chicago sick time rules
3. **usp_sick_time_process_west_hollywood** - West Hollywood sick time rules
4. **usp_sick_time_process** - Regular sick time rules
5. **usp_general_sick_time** - General sick time rules
6. **usp_general_pool_sick_time** - General pool sick time rules
7. **usp_get_sick_time_data_for_weekly_processing_chicago** - Data retrieval for Chicago
8. **usp_get_sick_time_data_for_weekly_processing_west_hollywood** - Data retrieval for West Hollywood
9. **usp_sick_time_calculations_west_hollywood** - Calculations for West Hollywood
10. **usp_get_sick_time_data_for_weekly_processing** - Data retrieval for regular
11. **usp_sick_time_calculations** - Calculations for regular
12. **usp_gtn_delete_taxes_fees_by_invg** - Deletion handling
13. **usp_checkstub_sick_time** - Check stub data retrieval
14. **usp_checkstub_sick_balance** - Check stub balance retrieval

### Key Changes:
- Add `@User_Id` parameter to all processing procedures for audit trail
- Change from batch-based to invoice-group-based processing
- Remove "Sent to GL" filter dependency
- Move paycode update logic into stored procedures
- Move SF Sick Time logic entirely into stored procedures
- Add pay sheet linking to history table

---

## Java Integration

### PreInvoiceAuditServiceImpl.java

The Java application will automatically trigger sick time calculation during invoice group processing.

**Services Integrated (called before post GTN):**

```java
gtnService.calculateChicagoSickTime(invoiceGroupId, userId);
gtnService.calculateWestHollywoodSickTime(invoiceGroupId, userId);
gtnService.calculateSFPublicHealthELSickTime(invoiceGroupId, userId);
gtnService.calculateRegularSickTime(invoiceGroupId, userId);
gtnService.calculateGeneralRegularSickTime(invoiceGroupId, userId);
gtnService.calculateGeneralPoolSickTime(invoiceGroupId, userId);
```

**Processing Flow:**
1. Sick time calculated when invoice processing runs
2. Balances finalized at pay sheet generation
3. Ensures accuracy per payroll check and prevents stale data

---

## Reporting Updates

### Updated Reports

The following reports will be updated to use the new `Sick_Time_Pay_Sheet_History` table:

1. **rp_sick_time_accrual_data** - Main sick time accrual report
2. **rp_sick_time_accrual_data_excel** - Excel export version
3. **rp_sick_time_accrual_data_excel_west_holly** - West Hollywood Excel report
4. **rp_sick_time_accrual_data_holly** - West Hollywood report
5. **rp_Sick_Time_Accural_Group** - Grouped sick time accrual report

### Stored Procedures:
- **usp_checkstub_sick_time** - Retrieve sick time data for check stub display
- **usp_checkstub_sick_balance** - Retrieve aggregated balance for check stub

---

## Test Cases

### Functional Test Cases

#### TC-001: Basic Accrual and Display
- Verify sick time accrues correctly and displays on check stub
- Priority: P0

#### TC-002: Sick Time Usage Deduction
- Verify sick time usage is deducted from balance
- Priority: P0

#### TC-003: Multiple Employees Same Invoice
- Verify sick time calculated correctly for multiple employees
- Priority: P0

#### TC-004: Check Reprint - Balance Unchanged
- Verify reprinted check shows same balance as original
- Priority: P0

#### TC-005: Void Check - Balance Reversal
- Verify voiding a check reverses sick time changes
- Priority: P0

#### TC-006: Void and Reissue - Balance Maintained
- Verify void and reissue maintains the same balance
- Priority: P0

#### TC-007: Automated Job Non-Interference
- Verify legacy automated job doesn't affect new process
- Priority: P0

### Edge Case Test Cases

#### TC-008: Same Day Multiple Checks
- Multiple checks for same employee on same day
- Priority: P1

#### TC-009: Partial Hour Accrual
- Accrual results in partial hours
- Priority: P1

#### TC-010: Delete Pay Sheet - Sick Time Recalculation
- Verify sick time recalculates when pay sheet deleted
- Priority: P0

---

## Performance Optimization

### Database Optimization

**Indexing Strategy:**
- Pay Sheet lookup index (most common query)
- Employee history lookup index
- Processed history lookup index
- Invoice group processing index

**Query Optimization:**
- Move from batch-based to pay-sheet-based queries
- Estimated: 80% reduction in query time

### Application Optimization

**Batch Processing:**
- Process sick time calculations in batches per invoice group
- Estimated savings: 15% reduction in GTN processing time

**Caching Strategy:**
- Cache sick time type configurations
- Cache for 24 hours

---

## Deployment Plan

### Phase 1: Database Changes
- Backup database
- Create new table
- Create indexes
- Update stored procedures
- Duration: ~30 minutes

### Phase 2: Application Deployment
- Deploy new WAR file
- Update configuration
- Smoke tests
- Duration: ~15 minutes

### Phase 3: Legacy Job Disable
- Disable old sick time jobs
- Verify jobs disabled
- Duration: ~5 minutes

### Phase 4: Validation
- Process test invoice
- Verify database records
- Run reports
- Check application logs
- Duration: ~30 minutes

---

## Rollback Strategy

### Rollback Decision Criteria

**Rollback Required If:**
- Critical errors preventing invoice processing
- Data corruption detected
- Performance degradation > 25%
- Incorrect sick time calculations discovered
- More than 3 P0 bugs identified

### Rollback Procedures

**Quick Rollback (Application Only):**
- Stop application
- Restore previous version
- Re-enable legacy jobs
- Duration: ~10 minutes

**Full Rollback (Database + Application):**
- Restore database from backup
- Rollback application
- Re-enable legacy jobs
- Duration: ~45 minutes

---

## Disable Legacy Sick Time Jobs

### Jobs to Disable

The following legacy batch jobs must be disabled after successful deployment:

1. Sick Time Process
2. usp_sick_time_process_Chicago
3. usp_sick_time_process_west_hollywood
4. usp_sick_time_process
5. usp_general_sick_time
6. usp_general_pool_sick_time

**Rationale:**
- Legacy logic conflicts with redesigned invoice-group processing
- Prevents double calculations in production
- Disable only after full validation of the new workflow

---

## References

1. [Chicago Sick Leave Ordinance](https://www.chicago.gov/)
2. [West Hollywood Sick Leave Requirements](https://www.weho.org/)
3. [California Paid Sick Leave Law](https://www.dir.ca.gov/)
4. CapsPay Technical Architecture Document
5. CapsPay Database Schema Documentation

---

**Document Version:** 1.0  
**Last Updated:** April 5, 2026  
**Status:** Draft for Review

---

**End of Specification Document**

