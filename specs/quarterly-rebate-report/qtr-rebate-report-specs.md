# Quarterly Rebate Report Specification

## Document Information
- **Document Title**: Quarterly Rebate Report Specification
- **Version**: 1.0
- **Last Updated**: April 8, 2026
- **Status**: Draft

---

## 1. Overview

### 1.1 Purpose
This document outlines the specifications for the Quarterly Rebate Report feature in the CapsPay system. The report tracks and calculates rebate amounts for eligible payroll transactions on a quarterly basis.

### 1.2 Scope
The Quarterly Rebate Report will:
- Calculate rebates based on payroll transactions within a specified quarter
- Support multiple rebate types and calculation methods
- Generate detailed and summary reports
- Provide export functionality for accounting and finance teams

### 1.3 Background
The Quarterly Rebate Report integrates with Oracle A/P system to track and report rebates for two main categories:
- **Handling Fee Rebates**: Rebates on administrative handling fees charged to clients
- **Workers Comp Rebates**: Rebates on workers' compensation insurance premiums

This report is essential for accurate financial reconciliation between CapsPay and Oracle Accountmate systems, ensuring proper credit allocation to clients based on their rebate percentages.

---

## 2. Functional Requirements

### 2.1 Report Parameters

#### 2.1.1 Required Parameters
- **Quarter**: Q1, Q2, Q3, or Q4
- **Year**: YYYY format (e.g., 2026)
- **Invoice Date From**: Start date of the reporting period (default: First day of quarter)
- **Invoice Date To**: End date of the reporting period (default: Last day of quarter)
- **User ID**: User requesting the report (for audit purposes)

#### 2.1.2 Optional Parameters
- **Office ID From**: Filter by specific office(s)
- **Client Name From/To**: Filter by client name range
- **Project Name From/To**: Filter by project name range
- **Invoice Group ID From/To**: Filter by invoice group range
- **Invoice Number From/To**: Filter by specific invoice numbers
- **Batch ID From/To**: Filter by batch ID range
- **Check Date From/To**: Filter by check date range
- **Invoice State**: Filter by invoice status (0=Sent to A/C, 1=Finalized only, 2=Unfinalized, 3=Any State)
- **Order By**: Sort preference
- **EOR ID**: Employer of Record identifier

### 2.2 Rebate Calculation Rules

#### 2.2.1 Eligible Transactions
- Transactions must fall within the specified quarter date range (based on pay_date)
- Only transactions with pay_code containing 'rebate' are included
- GL account must start with '2' (liability accounts)
- Rebate percentage is extracted from the item_description field using pattern matching
- Transactions are sourced from `CapsPay.Pr_AR_Invoice` table

#### 2.2.2 Calculation Methods
- **Rebate Amount Extraction**: Rebate percentage is parsed from the item_description field using PATINDEX to find numeric values followed by '%' symbol
- **Amount Calculation**: Negative of item_amount from the AR invoice (rebates are credits)
- **Grouping**: Rebates are grouped by AP_Invoice_ID, which is derived from quarter, EOR_ID, CC_ProdCo, and Client_ID

#### 2.2.3 Rebate Types
- **Handling Fee Rebate**: Identified by pay_code = 'HF Rebate'
  - Vendor Name 2: "Handling Fee Rebate"
- **Workers Comp Rebate**: Identified by pay_code = 'WC Rebate'
  - Vendor Name 2: "Workers Comp Rebate"

### 2.3 Report Output

#### 2.3.1 Detail Report Columns
- **Accountmate DB**: Database identifier
- **Invoice Number**: AP Rebate Invoice ID
- **Pay Date**: Payment date
- **AR Date**: Accounts Receivable date (5th of the month following quarter end)
- **Min Work Date**: Start of the quarter
- **Max Work Date**: End of the quarter
- **CC ProdCo**: Production Company code (defaults to '00000')
- **CC Project**: Project code (defaults to '00000')
- **AM Customer Number**: AccountMate customer number
- **Invoice Group**: Invoice group identifier (nullable)
- **Batch**: Batch identifier (nullable)
- **Project Name**: Name of the project
- **Client Name**: Name of the client
- **Remit Process Center Name**: Processing center name
- **Client Type**: Type of client
- **Type**: Transaction type
- **Employee Name**: Client name (used as employee name for rebates)
- **SSN**: Social Security Number (null for rebates)
- **Amount**: Rebate amount (negative of original amount)
- **Vendor No**: Customer ZIP code
- **Vendor Name**: Customer address line 1
- **Vendor No2**: Rebate type description
- **Vendor Name2**: Additional address info (truncated to 15 chars)
- **Additional Info**: Customer city
- **State**: Customer state
- **LIA GL Account**: Liability GL account
- **EXP GL Account**: Expense GL account
- **Pay Code**: 'HF Rebate' or 'WC Rebate'
- **Rebate**: Rebate percentage extracted from description
- **Pay Code Type**: Type classification
- **AP Invoice ID**: Unique identifier for the AP invoice
- **AP Invoice Row Number**: Row number within the AP invoice
- **AP Invoice Detail Line ID**: Detail line identifier

#### 2.3.2 Summary Report Sections
- **By AP Rebate Invoice ID**: Aggregated by unique invoice identifier
- **By Client (AM Customer Number)**: Grouped by AccountMate customer
- **By CC ProdCo**: Aggregated by production company code
- **By Pay Code**: Separated totals for 'HF Rebate' and 'WC Rebate'
- **By Client ID**: Internal client identifier grouping
- **Grand Total**: Overall rebate amount for the quarter

**Summary Aggregations Include:**
- Accountmate DB
- AP Rebate Invoice ID (as INVOICE#)
- AR Date
- Min/Max Work Dates
- ProdCo Code (displayed as '0000')
- Project Code
- Customer Number
- Invoice Group, Batch, Project Name, Client Name (MAX values)
- Remit Process Center Name, Client Type, Type (MAX values)
- Employee Name, SSN (MAX values)
- **Total Amount** (SUM of all rebate amounts)
- Vendor information (MAX values)
- GL Accounts, Pay Code, Item Type, Rebate %, Pay Code Type (MAX values)

#### 2.3.3 Export Formats
- **CSV (Primary Format)**: Main export format for Oracle AccountMate integration
  - File naming convention: `ap_CAPS_YYMMDD_YYMMDDHHmm.csv`
  - Example: `ap_CAPS_260127_2601270740.csv` (generated on 2026-01-27 at 07:40)
  - Delimiter: Comma
  - Text qualifier: None (fields are unquoted unless they contain commas)
  - Header row: Included with column names
  - Character encoding: UTF-8
- **Additional Formats** (if needed):
  - Excel (XLSX) for manual review
  - PDF for audit trail

---

## 3. Technical Requirements

### 3.1 Database Objects

#### 3.1.1 Required Tables
- **CapsPay.Pr_AR_Invoice**: Source table containing AR invoice transactions with rebate information
- **CapsPay.Pr_Ap_Rebate_Invoice_Detail**: Stores AP rebate invoice header records with grouping by quarter, EOR, ProdCo, and Client
- **CapsPay.Pr_Ap_Rebate_Invoice_Detail**: Stores detailed rebate transaction records for AP interface
- **CapsPay.Pr_Invoice**: Main invoice table
- **CapsPay.Pr_Invoice_Group**: Invoice grouping table
- **CapsPay.Pa_Batch**: Batch processing table
- **CapsPay.Cl_Project**: Project master table
- **CapsPay.Cl_Client**: Client master table
- **CapsPay.Cl_Client_Type**: Client type classification table
- **CapsPay.Cl_Client_Billing_Contact**: Client billing contact and address information
- **CapsPay.Ax_Office**: Office/processing center table
- **CapsPay.Ax_Product_Line**: Product line and account mask configuration
- **CapsPay.Aa_Eor**: Employer of Record table
- **CapsPay.Ps_Pay_Sheet**: Pay sheet master table
- **CapsPay.Tc_Timecard_Header**: Timecard header table
- **CapsPay.Tc_Timecard_Gross**: Timecard gross pay details
- **CapsPay.Tc_Expense**: Timecard expense records
- **CapsPay.Tc_Other_Pay**: Other pay entries
- **CapsPay.Tc_Timecard_Billing_Fee**: Billing fees including handling fees
- **CapsPay.Pr_Pay_Type**: Pay type definitions with taxability indicators
- **CapsPay.Cf_Fee_Type**: Fee type master table
- **CapsPay.Cc_Overhead_Type**: Overhead type classifications (HAND = Handling Fee)
- **CapsPay.Cl_Client_Fee**: Client-specific fee rates including rebate rates

#### 3.1.2 Stored Procedures
- **CapsPay.rp_ap_interface_to_oracle_rebates**: Main report generation procedure that:
  - Extracts rebate transactions from Pr_AR_Invoice table
  - Calculates AR date as 5th of the month following quarter end
  - Parses rebate percentages from item descriptions
  - Groups transactions by AP_Invoice_ID (based on quarter, EOR, ProdCo, Client)
  - Generates unique identifiers (AP_Invoice_Row_Number, AP_Invoice_Detail_Line_ID)
  - Inserts data into Pr_Ap_Rebate_Invoice and Pr_Ap_Rebate_Invoice_Detail tables
  - Returns summarized result set for export

**HF Rebate Rate Report** (Supporting Analysis Query):
- Purpose: Validates rebate rates and calculates expected rebate amounts
- Key Logic:
  - Aggregates wages by type: Taxable_Gross, NonTaxable_Gross, Corp_Gross
  - Includes timecard gross (Tc_Timecard_Gross), expenses (Tc_Expense), and other pay (Tc_Other_Pay)
  - Calculates handling fees from Tc_Timecard_Billing_Fee where overhead_type = 'HAND'
  - Retrieves rebate rates from Cl_Client_Fee table
  - Computes billing rate: (handling_fees / Applicable_wages) * 100
  - Calculates rebate_amount: (Applicable_wages * rebate_rate) / 100
- Filter: Posted_To_AR date range (note: different from Hold_Release_On used in main query)
- Output: Invoice-level detail with gross breakdowns and rebate calculations

#### 3.1.3 Views
- No specific views are defined; reporting uses direct table queries and temporary tables

#### 3.1.4 Temporary Tables
- **#rp_invoice_rebates**: Main temporary table holding all rebate records during processing
- **#tmptx_rebates**: Temporary table for intermediate transaction processing

### 3.2 Performance Requirements
- Report generation should complete within [X] seconds for standard data volumes
- Support concurrent report generation by multiple users
- Optimize queries for large datasets (millions of transactions)

### 3.3 Security Requirements
- Role-based access control (RBAC)
- Audit logging for report generation
- Data encryption for sensitive information
- Compliance with privacy regulations

---

## 4. Business Rules

### 4.1 Date Handling
- **Quarter Definitions**:
  - Q1: January 1 - March 31
  - Q2: April 1 - June 30
  - Q3: July 1 - September 30
  - Q4: October 1 - December 31
- **Transaction Date Logic**:
  - Primary filter: `ig.Hold_Release_On` (Invoice Group Hold/Release date) between quarter start and end
  - AR Date calculation: 5th of the month following quarter end (e.g., Q4 2025 → AR Date = 2026-01-05)
  - Min Work Date: First day of quarter (e.g., 2025-10-01 for Q4)
  - Max Work Date: Last day of quarter (e.g., 2025-12-31 for Q4)
- **Prior Year Adjustments**: 
  - Adjustments processed in first week of new year (e.g., January 2026) are included for previous year quarter (e.g., Q4 2025)
  - These batches have Pay_Date as last working day of previous year but Hold_Release_On in the new year
  - Filter uses `Hold_Release_On` to capture these adjustments properly
- **Due Date**: Report must be generated by the 5th of the month following quarter end

### 4.2 Data Validation
- Validate all input parameters
- Ensure date ranges are valid
- Verify user permissions before report generation
- Check for data completeness

### 4.3 Error Handling
- Graceful error messages for invalid inputs
- Logging of errors and exceptions
- Retry mechanism for transient failures
- Notification to administrators for critical errors

---

## 5. User Interface Requirements

### 5.1 Report Selection Screen
- Intuitive parameter selection interface
- Date pickers for quarter/year selection
- Multi-select dropdowns for filtering
- Save/load filter presets
- Preview option before full generation

### 5.2 Report Display
- Grid view with sorting and filtering
- Column customization (show/hide columns)
- Pagination for large datasets
- Export button with format selection
- Print-friendly view

### 5.3 Navigation
- Breadcrumb navigation
- Back to parameters option
- Direct links to related reports
- Help/documentation links

---

## 6. Integration Points

### 6.1 Internal Systems
- **Payroll Module**: Source of transaction data through Invoice Groups and Batches
- **Employee Master**: Employee information (not applicable for rebate reports)
- **Corporation/Project Master**: Organization hierarchy via Cl_Client and Cl_Project tables
- **Accounting System**: Export integration via CSV files for Oracle AccountMate
- **TCA Hierarchy Import System**: 
  - Solution: `\TCA_Hierarchy_Import\TCA_Hierarchy_Import.sln`
  - Purpose: Imports AR invoice files into `CapsPay.Pr_AR_Invoice` table
  - Table: `CapsPay.Aa_Tca_Hierarchy` provides production company and producer name mapping
  - AR Invoice data is the source for rebate calculations

### 6.2 Data Flow Process
1. **AR Invoice Import**: TCA Hierarchy Import solution loads AR data into Pr_AR_Invoice table
2. **Rebate Identification**: Records with Pay_Code LIKE '%Rebate%' and GL_Account starting with '2' are identified
3. **Data Deduplication**: Uses DENSE_RANK to select first instance of AR invoice per invoice number and file
4. **Rebate Calculation**: Extracts rebate percentage from Item_Description field
5. **Client Information Enrichment**: Joins with client billing contact for address details
6. **CSV Export**: Generates AP rebate file in format `ap_CAPS_YYMMDD_YYMMDDHHmm.csv`
7. **Oracle Integration**: CSV file is imported into Oracle AccountMate for AP processing

---

## 7. Test Cases

### 7.1 Functional Test Cases
| Test Case ID | Description | Input | Expected Output | Priority |
|--------------|-------------|-------|-----------------|----------|
| TC-001 | Generate Q1 2026 report | Q1, 2026 | Report with Q1 data | High |
| TC-002 | Filter by corporation | Corp ID: 123 | Filtered results | High |
| TC-003 | Export to Excel | Report data | XLSX file | Medium |
| [Add more test cases] | | | | |

### 7.2 Performance Test Cases
- Load testing with [X] concurrent users
- Stress testing with [X] million records
- Response time validation

### 7.3 Security Test Cases
- Unauthorized access attempts
- Role-based access validation
- SQL injection prevention
- Cross-site scripting (XSS) prevention

---

## 8. Data Dictionary

### 8.1 Key Fields
| Field Name | Data Type | Length | Description | Constraints |
|------------|-----------|--------|-------------|-------------|
| AR_Invoice_Id | BIGINT | - | Unique AR invoice identifier | Primary Key |
| Invoice_Id | BIGINT | - | Related invoice ID | Foreign Key to Pr_Invoice |
| Invoice_Num | VARCHAR | 10 | Invoice number | NOT NULL |
| Invoice_Group_Id | BIGINT | - | Invoice group identifier | Foreign Key |
| Pay_Date | DATE | - | Payment date | NOT NULL |
| Hold_Release_On | DATETIME | - | Date invoice was released from hold | Used for quarter filtering |
| GL_Account | VARCHAR | 50 | General ledger account | Must start with '2' for rebates |
| Pay_Code | VARCHAR | 50 | Payment code | Must contain 'Rebate' |
| Item_Amount | DECIMAL | 18,2 | Transaction amount | NOT NULL |
| Item_Description | VARCHAR | MAX | Description containing rebate % | Contains rebate rate pattern |
| Type | VARCHAR | 20 | Transaction type | 'REBATE' for rebate records |
| Client_Id | INT | - | Client identifier | Foreign Key |
| Am_Customer_Num | VARCHAR | 15 | AccountMate customer number | NOT NULL |
| CC_ProdCo | VARCHAR | 10 | Production company code | From TCA Hierarchy |
| Accountmate_DB | VARCHAR | 45 | AccountMate database name | Database identifier |
| Remit_Process_Center_Name | VARCHAR | 45 | Processing center name | From Ax_Office |
| Client_Type | VARCHAR | 20 | Type of client | From Cl_Client_Type |
| Rebate_Rate | DECIMAL | 18,4 | Rebate percentage rate | From Cl_Client_Fee |
| File_Name | VARCHAR | 255 | Source AR file name | Used for deduplication |
| Created_On | DATETIME | - | Record creation timestamp | System generated |

### 8.2 Calculated Fields
| Field Name | Calculation | Description |
|------------|-------------|-------------|
| amount | Item_Amount * -1 | Rebate amount (negative becomes positive credit) |
| rebate | SUBSTRING(Item_Description, PATINDEX('%[0-9]%', Item_Description), PATINDEX('%[%]%', Item_Description) - PATINDEX('%[0-9]%', Item_Description)) | Extracted rebate percentage |
| ar_date | FORMAT(AR_Date, 'yyyy-MM-dd') | Formatted AR date (5th of following month) |
| vendor_no2 | CASE WHEN Pay_Code = 'WC Rebate' THEN 'Workers Comp Rebate' ELSE 'Handling Fee Rebate' END | Rebate type description |
| rownum | DENSE_RANK() OVER (PARTITION BY Invoice_Num ORDER BY File_Name, Created_On) | Deduplication ranking |

---

## 9. Assumptions and Dependencies

### 9.1 Assumptions
- AR invoice data is imported via TCA Hierarchy Import solution before rebate report generation
- Rebate percentages are consistently formatted in Item_Description field as numeric value followed by '%'
- GL accounts for rebates always start with '2' (liability accounts: 2255-00-00 for HF, 2258-00-00 for WC)
- Hold_Release_On date accurately reflects when adjustments are released, including prior year adjustments
- First AR invoice record per invoice number (ordered by File_Name and Created_On) is the correct record to use
- Client billing contact information with Addr_Type='P' contains current primary address
- AccountMate database name (accountmate_db) is consistently populated for all clients
- Rebate rates in Cl_Client_Fee table are kept current and accurate

### 9.2 Dependencies
- **TCA Hierarchy Import Process**: Must complete successfully before rebate report can be generated
- **Pr_AR_Invoice Table**: Must contain complete and accurate AR invoice data for the quarter
- **Invoice Group Processing**: Invoice groups must have Hold_Release_On dates properly set
- **Client Master Data**: Client billing contacts and fee structures must be up to date
- **Aa_Tca_Hierarchy Table**: TCA hierarchy mappings for production companies must exist
- **Quarter End Close**: All adjustments and corrections for the quarter must be finalized before 5th of following month
- **Pre-Close Processing**: Prior year adjustments processed in first week of new year must be included

---

## 10. Open Issues and Questions

### 10.1 Open Issues
| Issue ID | Description | Owner | Status | Priority |
|----------|-------------|-------|--------|----------|
| CPY-4071 | Generate rebate files for Q4 2025 | IT Team | In Progress | High |
| Analysis-001 | Missing invoices due to Posted_To_AR date filter not including end date properly | Mahesh/IT | Identified | High |
| Analysis-002 | Invoice 1001397657 with Posted_To_AR = 2025-12-31 23:02:36.587 excluded due to date range logic | IT | Identified | High |
| Data-001 | Deduplication logic needed - multiple AR invoice records per invoice number from different files | IT | Resolved | High |
| Process-001 | Prior year adjustments (2025 batches processed in Jan 2026) must be included in Q4 2025 report | IT | Documented | High |

### 10.2 Questions for Stakeholders
- Should the report use `Posted_To_AR` or `Hold_Release_On` for quarter filtering? (Current solution: Hold_Release_On)
- How to handle invoices with NULL billing contact addresses (vendor fields)?
- Should mid-quarter client fee rate changes affect historical rebates or use rate at time of processing?
- How to handle corrections/reversals posted after quarter end but before 5th of following month?
- Confirmation needed: Are workers comp rebates always at GL account 2258-00-00 and handling fee rebates at 2255-00-00?
- Process for clients with multiple rebate rates within same quarter?

---

## 11. Approval and Sign-off

| Role | Name | Date | Signature |
|------|------|------|-----------|
| Business Owner | | | |
| Product Manager | | | |
| Development Lead | | | |
| QA Lead | | | |
| Database Administrator | | | |

---

## 12. Revision History

| Version | Date | Author | Description |
|---------|------|--------|-------------|
| 1.0 | 2026-04-08 | [Author] | Initial draft created |
| 1.1 | 2026-04-08 | AI Assistant | Added details from CPY-4071, Oracle Quarterly ARINT Rebate Process, SQL queries, and analysis files |

---

## 13. Query Logic and Deduplication

### 13.1 AR Invoice Deduplication Logic
**Problem**: Multiple AR invoice records may exist for the same invoice number due to multiple file imports.

**Solution**: Use DENSE_RANK windowing function to select only the first record:
```sql
DENSE_RANK() OVER (
    PARTITION BY inv.Invoice_Num
    ORDER BY prarinv.File_Name, CONVERT(DATE, prarinv.Created_On)
) AS rownum
```
- Partition by Invoice_Num ensures each invoice is ranked independently
- Order by File_Name and Created_On ensures consistent selection
- Filter WHERE rownum = 1 selects only the first occurrence

### 13.2 Date Filtering Strategy
**Current Implementation**:
```sql
WHERE ig.Hold_Release_On >= @P_Invoice_Date_From
  AND ig.Hold_Release_On < @P_Invoice_Date_To
```

**Rationale**:
- `Hold_Release_On` captures when invoice was actually released for processing
- Includes prior year adjustments (e.g., 2025 batches released in Jan 2026)
- Exclusive upper bound (`<`) ensures clean quarter boundaries
- Previous implementation using `Posted_To_AR` missed invoices posted at end of day (23:00+ timestamps)

**Example Edge Case**:
- Invoice 1001397657 with Posted_To_AR = 2025-12-31 23:02:36.587
- Would be excluded with `Posted_To_AR <= '2025-12-31'` due to time component
- Included properly with Hold_Release_On date filter

### 13.3 Aggregation and Grouping
**Detail Level**: Group by invoice and pay code to sum multiple line items:
```sql
GROUP BY accountmate_db, inv.Invoice_Id, Am_Customer_Num, 
         Pay_Code, GL_Account, Item_Description, [other fields]
```

**Summary Level**: Further aggregate by customer for export:
```sql
GROUP BY accountmate_db, ar_date, Am_Customer_Num, 
         Pay_Code, Client_Id
```

### 13.4 Client Address Lookup
**Join Logic**:
- LEFT JOIN to Cl_Client_Billing_Contact
- Filter: Addr_Type = 'P' (Primary address)
- Filter: Is_Deleted = 0
- Returns NULL for vendor fields if no primary address exists

### 13.5 Rebate Percentage Extraction
**Pattern Matching**:
```sql
SUBSTRING(
    Item_Description,
    PATINDEX('%[0-9]%', Item_Description),
    PATINDEX('%[%]%', Item_Description) - PATINDEX('%[0-9]%', Item_Description)
)
```
- Finds first numeric character position
- Finds '%' symbol position
- Extracts substring between them
- Example: "Handling Fee Rebate 1.125%" → "1.125"

---

## Appendices

### Appendix A: Sample Reports

#### A.1 Sample CSV Output (Q4 2025)
**File**: ap_CAPS_260127_2601270740.csv

**Sample Records**:
```csv
accountmate_db,INVOICE#,ar_date,min_work_date,max_work_date,ProdCo,Project,am_custmer_num,invoice_group,batch,proj_name,client_name,remit_process_center_name,client_type,type,employee_name,ssn,amount,vendor_no,vendor_name,vendor_no2,vendor_name2,additional_info,state,lia_gl_acct,exp_gl_acct,project_id,idproduct_line,acct_mask,Pay_Code,item_type,Rebate,Pay_Code_Type
CAPSUNIV,1421672,05-01-2026,01-10-2025,31-12-2025,0000,00000,3MC01,,,FINANCE DEFAULT PROJECT,FINANCE DEFAULT PROJECT,LA OFFICE,COMMERCIAL,REBATE,"HUNGRY HEART MEDIA, INC. DBA WONDROS",,58,90016,"5450 W WASHINGTON BLVD,",Handling Fee Rebate, ,LOS ANGELES,CA,2255-00-00,2255-00-00,,,,HF Rebate,GL,1,REBATE
CAPSUNIV,1429991,05-01-2026,01-10-2025,31-12-2025,0000,00000,MJZI01,,,FINANCE DEFAULT PROJECT,FINANCE DEFAULT PROJECT,LA OFFICE,COMMERCIAL,REBATE,"MORTON JANKEL ZANDER, INC.",,219499.16,90064,2223B CARMELINA AVE,Workers Comp Rebate,,Los Angeles,CA,2258-00-00,2258-00-00,,,,WC Rebate,GL,3,REBATE
```

**Key Observations**:
- AR Date: 05-01-2026 (5th of January, month following Q4 2025)
- Min/Max Work Dates: Cover entire Q4 2025 quarter
- ProdCo and Project: Default to '0000' and '00000' for rebate records
- GL Accounts: 2255-00-00 for HF Rebate, 2258-00-00 for WC Rebate
- Rebate rates vary by client (1%, 1.25%, 1.8%, 2.5%, 3%, etc.)

#### A.2 Sample Query Output Format
The report produces two primary outputs:
1. **Detail Export**: All individual rebate line items (one row per invoice/pay code combination)
2. **Summary by Customer**: Aggregated totals grouped by AM Customer Number and Pay Code

### Appendix B: SQL Scripts

#### B.1 Main Quarterly Rebate Report Query
Located at: `D:\newcaps\specs\quarterly-rebate-report\cpy-4071 quarterly HF rebate data generation query.sql`

**Key Features**:
- Deduplication using DENSE_RANK
- Hold_Release_On date filtering
- Rebate percentage extraction via PATINDEX
- Client billing contact address lookup
- Grouping and aggregation for summary output

#### B.2 HF Rebate Rate Report (Validation Query)
Located at: `D:\newcaps\specs\quarterly-rebate-report\HF Rebate Rate Report.sql`

**Purpose**: Validates expected rebate amounts by:
- Calculating actual wages by category (Taxable, NonTaxable, Corp)
- Summing handling fees from billing fee records
- Computing billing rate percentage
- Applying client rebate rate to calculate expected rebate amount

#### B.3 Analysis Query (Invoice Investigation)
Located at: `C:\Users\sasealu\OneDrive - Cast & Crew\cpy-4071 generate rebate files q4, 2025\analysis query.sql`

**Purpose**: Investigates specific client invoices and handling fee calculations

### Appendix C: Related Documentation

#### C.1 Integration Points
- **TCA Hierarchy Import Solution**: `\TCA_Hierarchy_Import\TCA_Hierarchy_Import.sln`
- **AR Invoice Insert Command**: Used by TCA Import to populate `CapsPay.Pr_AR_Invoice`
- **Oracle Interface**: `rp_ap_interface_to_oracle_rebates` stored procedure
- **CNC Interface Application**: `D:\capspayinterfaces\CapsPay_CNC_Interface\CapsPay_CNC_Interface\Form1.Designer.cs`

#### C.2 Reference Files (Q4 2025 Example)
- `ap_CAPS_260127_2601270740.csv` - Final Q4 2025 rebate export (3,840 lines)
- `ap_CAPS_260127_2601270940.csv` - Interim version (68 lines)
- `ap_CAPS_260123_2601230700.csv` - Earlier iteration (60 lines)
- `ap_CAPS_251001_2601130155.csv` - Test run (53 lines)

#### C.3 Key Tables and Columns Reference
**Primary Tables**:
- `CapsPay.Pr_AR_Invoice` - Source AR invoice data
- `CapsPay.Pr_Invoice` - Invoice master
- `CapsPay.Pr_Invoice_Group` - Invoice groupings with Hold_Release_On date
- `CapsPay.Cl_Client` - Client master with AM customer numbers
- `CapsPay.Cl_Client_Billing_Contact` - Client address information
- `CapsPay.Cl_Client_Fee` - Client fee structures including rebate rates
- `CapsPay.Aa_Tca_Hierarchy` - TCA production company hierarchy

**Key Filter Columns**:
- `Pay_Code` LIKE '%Rebate%'
- `GL_Account` LIKE '2%'
- `Type` = 'REBATE'
- `Hold_Release_On` - Quarter date range filter
- `Addr_Type` = 'P' - Primary billing address

#### C.4 JIRA References
- **CPY-4071**: Generate rebate files for Q4 2025
  - Identified issue with Posted_To_AR date filter excluding end-of-day timestamps
  - Resolved by using Hold_Release_On instead
  - Documented need for deduplication logic
  - Clarified prior year adjustment handling

