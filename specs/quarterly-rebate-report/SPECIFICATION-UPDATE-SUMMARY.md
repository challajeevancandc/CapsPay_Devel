# Quarterly Rebate Report Specification Update Summary

**Date**: April 8, 2026  
**Ticket**: CPY-4071 - Generate rebate files for Q4 2025  
**Updated By**: AI Assistant

## Overview
The quarterly rebate report specification has been significantly enhanced with detailed implementation information from actual SQL queries, analysis files, and the CPY-4071 JIRA ticket investigation.

## Key Updates Made

### 1. Background and Context (Section 1.3)
- Added clarification on two rebate types: Handling Fee and Workers Comp
- Documented integration with Oracle AccountMate system
- Explained purpose for financial reconciliation

### 2. Report Parameters (Section 2.1)
**Required Parameters**:
- Quarter (Q1-Q4)
- Year (YYYY format)
- Invoice Date From/To
- User ID for audit purposes

**Optional Parameters** (from actual stored procedure):
- Office ID, Client Name range, Project Name range
- Invoice Group ID range, Invoice Number range
- Batch ID range, Check Date range
- Invoice State (0=Sent to A/C, 1=Finalized, 2=Unfinalized, 3=Any)
- Order By preference
- EOR ID

### 3. Rebate Calculation Rules (Section 2.2)
**Eligible Transactions**:
- Must have Pay_Code containing 'Rebate'
- GL Account must start with '2' (liability accounts)
- Date range based on Hold_Release_On (not Pay_Date or Posted_To_AR)
- Source: CapsPay.Pr_AR_Invoice table

**Calculation Methods**:
- Rebate percentage extracted using PATINDEX from Item_Description
- Amount is negative of Item_Amount (converts liability to credit)
- Grouping by AP_Invoice_ID (quarter + EOR + ProdCo + Client)

**Rebate Types**:
- HF Rebate (Handling Fee): GL 2255-00-00
- WC Rebate (Workers Comp): GL 2258-00-00

### 4. Report Output Details (Section 2.3)
**Detail Report Columns** - Documented 40+ actual output columns including:
- Invoice identifiers, dates, client information
- Amount calculations, GL accounts
- Address fields from client billing contact
- Rebate percentage and type classification

**Summary Report** - Aggregation by:
- AP Rebate Invoice ID
- AM Customer Number
- CC ProdCo
- Pay Code
- Client ID

**Export Format**:
- CSV file naming: `ap_CAPS_YYMMDD_YYMMDDHHmm.csv`
- Example: `ap_CAPS_260127_2601270740.csv`
- UTF-8 encoding, comma delimited, with header row

### 5. Technical Requirements (Section 3)
**Database Tables** - Added complete list including:
- Pr_AR_Invoice (source), Pr_Invoice, Pr_Invoice_Group
- Pr_Ap_Rebate_Invoice_Detail (output tables)
- Cl_Client, Cl_Client_Billing_Contact, Cl_Client_Fee
- Pa_Batch, Ps_Pay_Sheet, Tc_Timecard_* tables
- Aa_Tca_Hierarchy (TCA production company mapping)

**Stored Procedures**:
- Main: `CapsPay.rp_ap_interface_to_oracle_rebates`
- Supporting: HF Rebate Rate Report query for validation

**Temporary Tables**:
- #rp_invoice_rebates (main processing)
- #tmptx_rebates (intermediate processing)

### 6. Business Rules (Section 4)
**Date Handling**:
- Quarter definitions (Q1-Q4 with specific date ranges)
- AR Date = 5th of month following quarter end
- **Critical**: Uses Hold_Release_On for filtering, not Posted_To_AR
- **Prior Year Adjustments**: 2025 batches processed in Jan 2026 included in Q4 2025
- Due date: 5th of month following quarter end

**Data Validation**:
- Deduplication using DENSE_RANK on File_Name and Created_On
- Primary billing address (Addr_Type='P') lookup
- Pattern matching for rebate percentage extraction

### 7. Integration Points (Section 6)
**TCA Hierarchy Import**:
- Solution: `\TCA_Hierarchy_Import\TCA_Hierarchy_Import.sln`
- Imports AR invoice files into Pr_AR_Invoice table
- Table: Aa_Tca_Hierarchy provides production company mapping

**Data Flow Process** (7 steps):
1. AR Invoice Import
2. Rebate Identification
3. Data Deduplication
4. Rebate Calculation
5. Client Information Enrichment
6. CSV Export
7. Oracle Integration

### 8. Data Dictionary (Section 8)
Added comprehensive field definitions:
- 20+ key database fields with data types, lengths, constraints
- 5 calculated fields with formulas
- Examples: rebate percentage extraction, amount calculation, vendor_no2 logic

### 9. Assumptions and Dependencies (Section 9)
**Assumptions**:
- AR data imported via TCA solution before report generation
- Rebate percentages formatted consistently in Item_Description
- GL accounts for rebates start with '2'
- Hold_Release_On accurately reflects release timing
- First AR invoice record per invoice number is correct

**Dependencies**:
- TCA Hierarchy Import must complete successfully
- Pr_AR_Invoice table must be populated
- Invoice groups must have Hold_Release_On dates set
- Client master data must be current
- Quarter end close completed before 5th of following month

### 10. Open Issues (Section 10)
**JIRA Ticket CPY-4071**:
- Generate rebate files for Q4 2025
- Issue: Missing invoices due to Posted_To_AR date filter
- Example: Invoice 1001397657 with timestamp 2025-12-31 23:02:36.587
- Resolution: Use Hold_Release_On instead of Posted_To_AR

**Additional Issues Documented**:
- Deduplication logic for multiple AR invoice records
- Prior year adjustments handling
- NULL billing contact addresses
- Mid-quarter rebate rate changes

### 11. New Section Added: Query Logic and Deduplication (Section 13)

#### 13.1 AR Invoice Deduplication Logic
- DENSE_RANK windowing function
- Partition by Invoice_Num
- Order by File_Name and Created_On
- Filter rownum = 1

#### 13.2 Date Filtering Strategy
- Current: Hold_Release_On >= start AND < end
- Rationale: Captures actual release timing
- Handles prior year adjustments
- Avoids timestamp issues with Posted_To_AR

#### 13.3 Aggregation and Grouping
- Detail level grouping by invoice and pay code
- Summary level grouping by customer

#### 13.4 Client Address Lookup
- LEFT JOIN to Cl_Client_Billing_Contact
- Primary address (Addr_Type='P')
- Returns NULL if no address

#### 13.5 Rebate Percentage Extraction
- PATINDEX pattern matching
- Example: "Handling Fee Rebate 1.125%" → "1.125"

### 12. Appendices Enhanced

#### Appendix A: Sample Reports
- Actual CSV output from Q4 2025
- Sample records showing both HF and WC rebates
- Key field observations

#### Appendix B: SQL Scripts
- Main quarterly rebate report query location
- HF Rebate Rate Report (validation)
- Analysis query for investigation

#### Appendix C: Related Documentation
- TCA Hierarchy Import solution reference
- Oracle interface integration
- CNC Interface application
- Q4 2025 example files (4 versions documented)
- Key tables and columns reference
- JIRA ticket details

## Files Referenced
1. `cpy-4071 quarterly HF rebate data generation query.sql` (178 lines)
2. `HF Rebate Rate Report.sql` (186 lines)
3. `analysis query.sql` (58 lines)
4. `analysis.txt` (32 lines)
5. `ap_CAPS_260127_2601270740.csv` (3,840 lines - main export)
6. `CapsPay.rp_ap_interface_to_oracle_rebates.sql` (1,183 lines)
7. Notes from OneDrive rebate files folder

## Critical Findings

### Date Filter Issue Resolution
**Problem**: Using Posted_To_AR with <= comparison excluded invoices posted late on last day of quarter
**Example**: Invoice 1001397657 posted at 2025-12-31 23:02:36.587
**Solution**: Changed to Hold_Release_On with exclusive upper bound (<)
**Impact**: Ensures all quarter-end invoices included, plus prior year adjustments

### Prior Year Adjustments
- 2025 Q4 batches adjusted in January 2026 must be included
- Pay_Date shows 2025-12-31 but Hold_Release_On is in 2026
- Using Hold_Release_On filter captures these correctly

### Deduplication Requirement
- Multiple AR invoice imports create duplicate records
- DENSE_RANK ensures consistent selection of first record
- Critical for accurate rebate amounts

## Next Steps
1. Review specification with stakeholders
2. Confirm Hold_Release_On is correct filter vs Posted_To_AR
3. Validate handling of NULL billing addresses
4. Document process for mid-quarter rebate rate changes
5. Create formal test cases based on Q4 2025 actual data
6. Set up automated quarterly report generation
7. Implement monitoring for missing invoices at quarter boundaries

## Questions for Stakeholders
1. Confirm Hold_Release_On is preferred over Posted_To_AR for date filtering
2. How to handle clients with NULL billing contact addresses?
3. Process for clients with multiple rebate rates in same quarter?
4. Handling of corrections/reversals after quarter close but before 5th?
5. Validation process for rebate percentage extraction accuracy?

---
**Specification Version**: 1.1  
**Last Updated**: April 8, 2026  
**Status**: Enhanced with implementation details from CPY-4071

