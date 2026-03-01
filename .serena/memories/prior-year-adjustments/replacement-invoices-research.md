# Prior Year Adjustments and Replacement Invoices Research

## Key Scenario
Original invoice exists in prior year (e.g., 2024), but replacement invoice is created in 2025. The 2025 replacement must be EXCLUDED from 2025 year-end tax forms because the income was earned in the prior year.

## Database Table Structures

### Tc_Timecard_Header (Timecard records)
Location: `/Users/rsmolgov/Library/CloudStorage/OneDrive-Cast&Crew/workspace/CAPSPay/CapsPayDB/Tables/CapsPay.Tc_Timecard_Header.sql`

Key columns:
- **Timecard_Header_Id** [bigint] - Primary key
- **Timecard_Header_Adjusted_From_Id** [bigint] - FOREIGN KEY to original timecard. When a replacement timecard is created, this column points to the original timecard's ID (the one being adjusted/replaced)
- **Pay_Sheet_Id** [bigint] - FK to Ps_Pay_Sheet
- **Batch_Id** [bigint] - References the batch that created this timecard
- **Start_Of_Week** [date] - Work week date
- Other fields: Total_Gross, Total_Expenses, Total_Otherpay, etc.

### Tc_Timecard_Header_Adjustment (Adjustment metadata)
Location: `/Users/rsmolgov/Library/CloudStorage/OneDrive-Cast&Crew/workspace/CAPSPay/CapsPayDB/Tables/CapsPay.Tc_Timecard_Header_Adjustment.sql`

Key columns for replacement detection:
- **Timecard_Header_Id** [bigint] - FK to the REPLACEMENT/ADJUSTMENT timecard
- **Is_Check_Reissue** [bit] - Flag = 1 when this is a check reissue (replacement)
- **Is_Void_Check** [bit] - Flag = 1 when original check was voided
- **Is_Negative_Adjustment** [bit] - Flag = 1 when this is a negative adjustment (reversal)
- **Void_Type** [varchar(10)] - Type of void (e.g., 'REISSUE', 'ADJUSTMENT')
- **Adjustment_Type** [varchar(20)] - Type of adjustment

### Pr_Invoice_Group (Invoice groups for billing)
Location: `/Users/rsmolgov/Library/CloudStorage/OneDrive-Cast&Crew/workspace/CAPSPay/CapsPayDB/Tables/CapsPay.Pr_Invoice_Group.sql`

Key columns:
- **Invoice_Group_Id** [bigint] - Primary key
- **Is_Check_Reissue** [bit] - Flag indicating check reissue invoice group
- **Is_Prior_Year_W2** [bit] - Flag for prior year W2
- **Is_Adjusted_Pre_Close_W2** [bit] - Flag for adjustments made pre-close
- **Pay_Date** [date] - Invoice pay date
- **Is_Sent_To_Accounting** [bit] - Indicates finalized/sent status
- **Is_Deleted** [bit] - Soft delete flag

### Pr_Invoice (Individual invoices)
Location: `/Users/rsmolgov/Library/CloudStorage/OneDrive-Cast&Crew/workspace/CAPSPay/CapsPayDB/Tables/CapsPay.Pr_Invoice.sql`

Key columns:
- **Invoice_Id** [bigint] - Primary key
- **Invoice_Num** [bigint] - Invoice number
- **Invoice_Group_Id** [bigint] - FK to Pr_Invoice_Group
- **Is_Deleted** [bit] - Soft delete flag

NOTE: The table structure shows NO direct column like "Replaced_By" or "Original_Invoice_Id". Replacement relationships are tracked through:
1. Tc_Timecard_Header.Timecard_Header_Adjusted_From_Id (links replacement to original timecard)
2. Pr_Invoice_Group.Is_Check_Reissue flag (indicates the invoice group is for a reissue)
3. Tc_Timecard_Header_Adjustment records (metadata about the adjustment/reissue)

### Ps_Pay_Sheet (Payroll sheets/timecards mapping)
Location: `/Users/rsmolgov/Library/CloudStorage/OneDrive-Cast&Crew/workspace/CAPSPay/CapsPayDB/Tables/CapsPay.Ps_Pay_Sheet.sql`

Key columns:
- **Pay_Sheet_Id** [bigint] - Primary key
- **Invoice_Group_Id** [bigint] - FK to Pr_Invoice_Group (the invoice group for this paycheck)
- **Eor_Employee_Id** [int] - Employee ID
- **Pay_Date** [date] - Payment date
- **Pay_Year** [int] - Year for payroll calculations
- Timecard_Header_Id [bigint] - Reference to timecard

## Relationship Chain: How Replacements Work

Replacement invoices are created through the `usp_void_check_timecards` stored procedure:

1. **Original Timecard** (e.g., created 2024):
   - Tc_Timecard_Header with Pay_Sheet_Id linking to 2024 Ps_Pay_Sheet
   - Ps_Pay_Sheet.Invoice_Group_Id links to 2024 Pr_Invoice_Group
   - Pr_Invoice records tied to 2024 Pr_Invoice_Group

2. **Adjustment Process (in 2025)**:
   - User initiates void/reissue in 2025
   - System creates NEGATIVE adjustment timecard with:
     - Timecard_Header_Adjusted_From_Id = original_timecard.Timecard_Header_Id
     - Batch in 2025
     - Values all negated (-gross, -expenses, etc.)
   - Creates REPLACEMENT timecard with:
     - Timecard_Header_Adjusted_From_Id = original_timecard.Timecard_Header_Id
     - Batch in 2025
     - Positive values for reissued amounts
   - Creates Tc_Timecard_Header_Adjustment record with:
     - Timecard_Header_Id = replacement_timecard.id
     - Is_Check_Reissue = 1
     - Void_Type set appropriately

3. **New Invoice Group (in 2025)**:
   - New 2025 Pr_Invoice_Group created for this adjustment batch
   - Pr_Invoice_Group.Is_Check_Reissue = 1 (flag indicating reissue)
   - New Ps_Pay_Sheet created linking to 2025 Pr_Invoice_Group
   - New Pr_Invoice records created

## Current Year-End Script Handling (CPY-2685_Canada_Data_Extracts.sql)

File: `/Users/rsmolgov/Library/CloudStorage/OneDrive-Cast&Crew/workspace/CAPSPay/Scripts/Year_End_Scripts/2025/CPY-2685_Canada_Data_Extracts.sql`

Current exclusion logic (lines 64-74, 114-124):
- The script DOES exclude timecards that are adjustments to prior year work
- It uses: `NOT EXISTS (SELECT 1 FROM Tc_Timecard_Header WHERE Timecard_Header_Adjusted_From_Id = tch.Timecard_Header_Adjusted_From_Id AND Pay_Year < @P_Year)`
- This means: "Exclude THIS timecard if there exists an ORIGINAL timecard with Pay_Year < current year"

PROBLEM: This logic only works if we're looking at the ADJUSTMENT/REPLACEMENT timecard, not the ORIGINAL timecard.
- The script filters on `ps.Pay_Year = @P_Year` (must be 2025)
- Then checks if `tch.Timecard_Header_Adjusted_From_Id` exists with `Pay_Year < @P_Year`

## Issue: Prior Year Original Invoices Are NOT Excluded

The current mechanism works ONLY for replacement timecards created in the current year. However:

1. If an original invoice from 2024 is included in 2024 year-end forms
2. Then a replacement is created in 2025
3. The 2025 replacement timecard (the adjustment) is correctly excluded from 2025 forms by the logic above

BUT if somehow an original 2024 invoice is being picked up as part of 2025 timecards (due to data issue or late invoice processing), there is NO direct check to exclude it based on the Pr_Invoice_Group having a reissue.

## Stored Procedures Using Adjustments

1. **usp_void_check_timecards** - Creates void/reissue adjustment timecards
   - Sets Timecard_Header_Adjusted_From_Id on adjustment timecards
   - Creates Tc_Timecard_Header_Adjustment records with Is_Check_Reissue = 1
   - Creates negatives and replacements in new batch (potentially new year)

2. **usp_adjust_inv_group_negatives** - Handles invoice group adjustments

3. **usp_get_timecard_header_details_by_batch_id** - Retrieves timecard details with adjustment information

## Key Index Structures

Indexes support efficient lookup of adjustments:
- `Ix_tc_timecard_header_timecard_header_adjusted_from_id_is_deleted` - Indexes on Timecard_Header_Adjusted_From_Id
- `IX_Tc_Timecard_Header_Adjustment_Is_Check_Reissue_Is_Deleted` - Indexes on Is_Check_Reissue flag
- `IX_Pr_Invoice_Group_Is_Deleted` - Includes Is_Check_Reissue column

## Summary: How To Identify Prior Year Replacement Invoices

To find replacement invoices created in 2025 that adjust 2024 income:

1. Start with 2025 Tc_Timecard_Header records
2. Check if Timecard_Header_Adjusted_From_Id IS NOT NULL
3. Join to Tc_Timecard_Header_Adjustment and check Is_Check_Reissue = 1
4. Join original timecard via Timecard_Header_Adjusted_From_Id
5. Check if original timecard's Ps_Pay_Sheet has Pay_Year < 2025
6. If yes, EXCLUDE this record from 2025 tax year-end forms

Alternative check using invoice groups:
1. Check Pr_Invoice_Group.Is_Check_Reissue = 1
2. Join to Ps_Pay_Sheet and Tc_Timecard_Header
3. Check if Tc_Timecard_Header.Timecard_Header_Adjusted_From_Id exists
4. Verify original timecard is from prior year
5. EXCLUDE these timecards/invoices from current year tax forms
