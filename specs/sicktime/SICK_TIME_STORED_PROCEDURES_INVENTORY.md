# Sick Time Stored Procedures - Complete Inventory

**Date:** April 8, 2026  
**Status:** Verified and Documented  

---

## All Sick Time Stored Procedures (26+)

### Main Processing Procedures (6)

| # | Procedure Name | Purpose | Rule Filter | Location |
|---|----------------|---------|-------------|----------|
| 1 | `usp_update_sick_time_hours` | Updates sick time hours on timecard gross lines based on exempt/non-exempt logic | All | CapsPayDB/Stored Procedures/CapsPay.usp_update_sick_time_hours.sql |
| 2 | `usp_sick_time_process_Chicago` | Processes Chicago sick leave | `'IL CHICAGO PAID LEAVE'`, `'IL CHICAGO PAID SICK LEAVE'` | CapsPayDB/Stored Procedures/CapsPay.usp_sick_time_process_Chicago.sql |
| 3 | `usp_sick_time_process_west_hollywood` | Processes West Hollywood sick leave | `'CA West Hollywood Compensated Sick'`, `'CA West Hollywood Compensated PTO'`, `'CA West Hollywood Uncompensated Leave'`, `'CA SICK TIME'` | CapsPayDB/Stored Procedures/CasPay.usp_sick_time_process_west_hollywood.sql |
| 4 | `usp_sick_time_process` | Processes regular/standard sick time (excludes Chicago, West Hollywood, SF Public Health, General) | Excludes specific rules | CapsPayDB/Stored Procedures/CapsPay.usp_sick_time_process.sql |
| 5 | `usp_general_sick_time` | Processes general sick time (client-based, non-jurisdictional) | `'GENERAL SICK TIME'` | CapsPayDB/Stored Procedures/CapsPay.usp_general_sick_time.sql |
| 6 | `usp_general_pool_sick_time` | Processes general sick time (pool-based, non-jurisdictional) | `'GENERAL SICK TIME'` | CapsPayDB/Stored Procedures/CapsPay.usp_general_pool_sick_time.sql |

---

### Sub-Procedures - Weekly Data Collection (3)

| # | Procedure Name | Called By | Purpose |
|---|----------------|-----------|---------|
| 7 | `usp_get_sick_time_data_for_weekly_processing_chicago` | `usp_sick_time_process_Chicago` | Retrieves and prepares weekly work data for Chicago |
| 8 | `usp_get_sick_time_data_for_weekly_processing_west_hollywood` | `usp_sick_time_process_west_hollywood` | Retrieves weekly work data for West Hollywood |
| 9 | `usp_get_sick_time_data_for_weekly_processing` | `usp_sick_time_process` | Retrieves weekly work data for regular sick time |

---

### Sub-Procedures - Accrual Calculations (2)

| # | Procedure Name | Called By | Purpose |
|---|----------------|-----------|---------|
| 10 | `usp_sick_time_calculations_west_hollywood` | `usp_sick_time_process_west_hollywood` | Performs accrual calculations for West Hollywood |
| 11 | `usp_sick_time_calculations` | `usp_sick_time_process` | Performs accrual calculations for regular sick time |

---

### Check Stub Procedures (2)

| # | Procedure Name | Purpose | Parameters |
|---|----------------|---------|------------|
| 12 | `usp_checkstub_sick_time` | Retrieves sick time balance data for check stub display | `@P_Pay_Sheet_Id` |
| 13 | `usp_checkstub_sick_balance` | Simplified balance retrieval for check stubs | `@P_Pay_Sheet_Id`, `@P_Invoice_Group_ID` |

---

### GTN Delete Procedure (1)

| # | Procedure Name | Purpose | Tables Modified |
|---|----------------|---------|-----------------|
| 14 | `usp_gtn_delete_taxes_fees_by_invg` | Soft deletes taxes, fees, and sick time data when GTN is deleted | Sick_Time_Pay_Sheet, billing tables, tax tables, deduction tables, vacation accrual |

---

### Reporting Procedures - CapsPay Schema (5)

| # | Procedure Name | Purpose | Output Format | Location |
|---|----------------|---------|---------------|----------|
| 15 | `rp_sick_time_accrual_data` | Sick time accrual data report | Dataset | CapsPayDB/Stored Procedures/CapsPay.rp_sick_time_accrual_data.sql |
| 16 | `rp_sick_time_accrual_data_excel` | Sick time accrual data export | CSV | CapsPayDB/Stored Procedures/CapsPay.rp_sick_time_accrual_data_excel.sql |
| 17 | `rp_Sick_Time_Accural_Group` | Grouped report by rule type | Dataset | CapsPayDB/Stored Procedures/CapsPay.rp_Sick_Time_Accural_Group.sql |
| 18 | `rp_sick_time_accrual_data_holly` | West Hollywood specific report | Dataset | CapsPayDB/Stored Procedures/CapsPay.rp_sick_time_accrual_data_holly.sql |
| 19 | `rp_sick_time_accrual_data_excel_west_holly` | West Hollywood Excel export | CSV | CapsPayDB/Stored Procedures/CapsPay.rp_sick_time_accrual_data_excel_west_holly.sql |

**Common Parameters:**
- `@P_Client_Sick_Time_Pool_Ids` - Pool filter
- `@P_Client_Ids` - Client filter
- `@P_Invoice_Date_From`, `@P_Invoice_Date_To` - Date range
- `@P_Ssn_From`, `@P_Ssn_To` - SSN range
- `@P_Show_SSN` - Show full SSN flag
- `@P_Eor_Id` - EOR filter
- `@P_Rule_Id` / `@P_RuleName_from` - Rule filter
- `@P_Work_State` / `@P_WorkState_from` - State filter

---

### FMS+ Reporting Procedures (4)

| # | Procedure Name | Purpose | Client/Pool Filter | Location |
|---|----------------|---------|-------------------|----------|
| 20 | `fms_rp_bmp_sick_time_rpt` | BMP sick time usage report | `Client_Billing_Pool_Id = 94` | CapsPayDB/Stored Procedures/fmsplus.fms_rp_bmp_sick_time_rpt.sql |
| 21 | `fms_rp_bmp_sick_balance_rpt` | BMP sick time balance report with YTD tracking | `Client_Sick_Time_Pool_Id = 5` | CapsPayDB/Stored Procedures/fmsplus.fms_rp_bmp_sick_balance_rpt.sql |
| 22 | `fms_rp_bmp_ytd_sick_rpt` | BMP YTD sick time report | BMP specific | CapsPayDB/Stored Procedures/fmsplus.fms_rp_bmp_ytd_sick_rpt.sql |
| 23 | `fms_rp_ripc01_quarterly_or_sick_time_rpt` | RIPC quarterly sick time report | RIPC specific | CapsPayDB/Stored Procedures/fmsplus.fms_rp_ripc01_quarterly_or_sick_time_rpt.sql |

**Note:** FMS+ procedures are legacy reports for specific clients (BMP Corporation, RIPC)

---

### Data Repair Utilities (3)

| # | Procedure Name | Purpose | Location |
|---|----------------|---------|----------|
| 24 | `usp_sick_time_process_data_repair_sm` | Data repair for sick time processing (SM) | CapsPayDB/Stored Procedures/CapsPay.usp_sick_time_process_data_repair_sm.sql |
| 25 | `usp_get_sick_time_data_for_weekly_processing_data_repair_sm` | Weekly data repair (SM) | CapsPayDB/Stored Procedures/CapsPay.usp_get_sick_time_data_for_weekly_processing_data_repair_sm.sql |
| 26 | `usp_get_sick_time_data_for_weekly_processing_data_repair_ev` | Weekly data repair (EV) | CapsPayDB/Stored Procedures/CapsPay.usp_get_sick_time_data_for_weekly_processing_data_repair_ev.sql |

---

## Execution Flow

### Standard Sick Time Processing

```
1. Invoice Group Created/Posted
   ↓
2. usp_update_sick_time_hours (called first)
   - Updates Tc_Timecard_Gross.Sick_Time_Hours
   - Sets Tc_Timecard_Header.Is_Sick_Time_Accrual flag
   ↓
3. Jurisdiction-Specific Main Procedures (called from Java)
   ├─→ usp_sick_time_process_Chicago (IL rules)
   ├─→ usp_sick_time_process_west_hollywood (CA West Hollywood rules)
   ├─→ usp_sick_time_process (Regular state/city rules)
   ├─→ usp_general_sick_time (General non-jurisdictional)
   └─→ usp_general_pool_sick_time (General pool-based)
   ↓
4. Each Main Procedure Calls Sub-Procedures:
   Step 1: usp_get_sick_time_data_for_weekly_processing_[jurisdiction]
           - Populates Sick_Time_Accrual_Caps_Weekly_Data
           - Aggregates work hours by week
   Step 2: usp_sick_time_calculations_[jurisdiction]
           - Calculates accruals
           - Updates Sick_Time_Accrual_Processed_Data
           - Inserts Sick_Time_Accrual_Processed_History_Data
           - ⭐ Inserts Sick_Time_Pay_Sheet (links to history)
           - Marks Is_Sick_Time_Processed = 1
   ↓
5. Check Stub Generation
   - usp_checkstub_sick_time / usp_checkstub_sick_balance
   - Reads Sick_Time_Pay_Sheet for frozen balance
   - Displays on check stub
   ↓
6. GTN Delete/Void (if needed)
   - usp_gtn_delete_taxes_fees_by_invg
   - Soft deletes Sick_Time_Pay_Sheet
   - Allows recalculation on reprocessing
```

---

## Rule Categories

### By Jurisdiction

| Category | Rules | Procedure |
|----------|-------|-----------|
| **Illinois - Chicago** | IL CHICAGO PAID LEAVE, IL CHICAGO PAID SICK LEAVE | usp_sick_time_process_Chicago |
| **California - West Hollywood** | CA West Hollywood Compensated Sick, CA West Hollywood Compensated PTO, CA West Hollywood Uncompensated Leave, CA SICK TIME | usp_sick_time_process_west_hollywood |
| **Regular State/City** | All other state/city specific rules (excludes Chicago, West Hollywood, SF Public Health, General, CA SB variants) | usp_sick_time_process |
| **General** | GENERAL SICK TIME | usp_general_sick_time, usp_general_pool_sick_time |
| **SF Public Health** | SF PUBLIC HEALTH EMERGENCY LEAVE | (Part of usp_checkstub_sick_time - Pay Type 675) |

### Special Handling

- **CA SB 95** - Excluded from regular processing
- **CA SB 95 VARIABLE** - Excluded from regular processing
- **CA SB 114** - Excluded from regular processing
- **CA SB 114 VARIABLE** - Excluded from regular processing

---

## Key Tables by Function

### Configuration
1. **Sick_Time_Accrual_Rule** - Base rules by state/city
2. **Client_Sick_Time_Accrual_Rule** - Client overrides
3. **Client_Employee_Sick_Time_Accrual** - Employee-specific settings
4. **Pool_Sick_Time_Accrual_Rule** - Pool rules
5. **Pool_Employee_Sick_Time_Accrual** - Pool employee settings
6. **Sick_Time_City_Zip_Code_Mapping** - Zip to city mapping

### Current Balances
1. **Sick_Time_Accrual_Processed_Data** - Client-based balances
2. **Pool_Sick_Time_Accrual_Processed_Data** - Pool-based balances

### Historical Tracking
1. **Sick_Time_Accrual_Processed_History_Data** - Client-based history
2. **Pool_Sick_Time_Accrual_Processed_History_Data** - Pool-based history
3. **Sick_Time_Pay_Sheet** ⭐ - Links pay sheets to history (NEW - CPY-2727)

### Weekly Processing
1. **Sick_Time_Accrual_Caps_Weekly_Data** - Weekly aggregated work data

### Transactional
1. **Sick_Time_Data** - Granular tracking (General Sick Time only)

### Audit
1. **Sick_Time_Audit** - Processing audit trail

---

## Report Types

### Balance Reports
- `rp_sick_time_accrual_data` - Current balances
- `rp_sick_time_accrual_data_excel` - Excel export
- `rp_Sick_Time_Accural_Group` - By rule type
- `rp_sick_time_accrual_data_holly` - West Hollywood specific
- `rp_sick_time_accrual_data_excel_west_holly` - West Hollywood Excel

### Usage Reports (FMS+)
- `fms_rp_bmp_sick_time_rpt` - BMP usage
- `fms_rp_bmp_sick_balance_rpt` - BMP balance with YTD
- `fms_rp_bmp_ytd_sick_rpt` - BMP YTD
- `fms_rp_ripc01_quarterly_or_sick_time_rpt` - RIPC quarterly

---

## Verification Summary

✅ **26+ Stored Procedures Verified**  
✅ **55+ Tables Documented**  
✅ **All Table Relationships Mapped**  
✅ **Complete Table Matrix Created**  
✅ **All Procedures Cross-Referenced**  

**Main Documentation:** `SICK_TIME_TABLES_AND_RELATIONSHIPS.md`

---

**End of Inventory**

