-- ============================================================
-- T4 DISCREPANCY FINDER: Report vs Our T4 Script
-- Run this on the database to find which employees differ
-- and WHY they differ between the two systems.
-- ============================================================
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @P_Year INT = 2025,
        @start_date DATE = '2025-01-01',
        @end_date DATE = '2025-12-31',
        @Us_To_CA_exchange_rate DECIMAL(8, 4) = 1.3978;

-- ============================================================
-- DIAGNOSTIC 1: tc_other_pay amounts
-- Report INCLUDES these in gross; our T4 script DOES NOT.
-- Any employee with nonzero other_pay will show a gross
-- discrepancy of exactly this amount.
-- ============================================================
PRINT '=== DIAG 1: tc_other_pay (in report, not in our T4) ===';

SELECT ps.Eor_Employee_Id,
       empm.Last_Name,
       empm.First_Name,
       SUM(tco.Other_Pay_Total_Gross) AS Other_Pay_USD,
       SUM(tco.Other_Pay_Total_Gross) * @Us_To_CA_exchange_rate AS Other_Pay_CAD
FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Other_Pay tco
        ON tco.Timecard_Header_Id = tch.Timecard_Header_Id AND tco.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location prloc
        ON prloc.Project_Location_Id = tch.Project_Location_Id AND prloc.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted = 0
WHERE ps.Pay_Date BETWEEN @start_date AND @end_date
      AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND prloc.Country = 'CA'
      AND tco.Is_Taxable = 1
      AND emp.Employee_Type_Id != 2   -- T4 employees only
      AND empm.Last_Name != 'Test'
      AND NOT EXISTS (
          SELECT 1
          FROM CapsPay.Tc_Timecard_Header tchadj
              JOIN CapsPay.Ps_Pay_Sheet pso
                  ON pso.Pay_Sheet_Id = tchadj.Pay_Sheet_Id AND pso.Is_Deleted = 0
          WHERE tchadj.Is_Deleted = 0
                AND tchadj.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
                AND pso.Pay_Year < @P_Year
      )
GROUP BY ps.Eor_Employee_Id, empm.Last_Name, empm.First_Name
HAVING SUM(tco.Other_Pay_Total_Gross) != 0
ORDER BY ABS(SUM(tco.Other_Pay_Total_Gross)) DESC;

-- ============================================================
-- DIAGNOSTIC 2: Pay_Year vs pay_date filter mismatch
-- Report uses: pay_date BETWEEN '2025-01-01' AND '2025-12-31'
-- Our T4 uses: Pay_Year = 2025
-- Show records that exist in one but not the other.
-- ============================================================
PRINT '=== DIAG 2: Pay_Year vs Date Range mismatch ===';

SELECT 'In date range but Pay_Year != 2025' AS Issue,
       ps.Eor_Employee_Id, empm.Last_Name, empm.First_Name,
       ps.Pay_Year, ps.Pay_Date,
       COUNT(*) AS Paysheet_Count
FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location prloc
        ON prloc.Project_Location_Id = tcg.Project_Location_Id AND prloc.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted = 0
WHERE ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND prloc.Country = 'CA'
      AND ps.Pay_Date BETWEEN @start_date AND @end_date
      AND ps.Pay_Year != @P_Year
      AND empm.Last_Name != 'Test'
GROUP BY ps.Eor_Employee_Id, empm.Last_Name, empm.First_Name,
         ps.Pay_Year, ps.Pay_Date
UNION ALL
SELECT 'Pay_Year=2025 but date outside range' AS Issue,
       ps.Eor_Employee_Id, empm.Last_Name, empm.First_Name,
       ps.Pay_Year, ps.Pay_Date,
       COUNT(*) AS Paysheet_Count
FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location prloc
        ON prloc.Project_Location_Id = tcg.Project_Location_Id AND prloc.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted = 0
WHERE ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND prloc.Country = 'CA'
      AND ps.Pay_Year = @P_Year
      AND ps.Pay_Date NOT BETWEEN @start_date AND @end_date
      AND empm.Last_Name != 'Test'
GROUP BY ps.Eor_Employee_Id, empm.Last_Name, empm.First_Name,
         ps.Pay_Year, ps.Pay_Date
ORDER BY Issue, Eor_Employee_Id;

-- ============================================================
-- DIAGNOSTIC 3: T4/T4A classification mismatch
-- Report: T4A if Corp_Name IS NOT NULL (loan-out corp exists)
-- Our T4: Employee_Type_Id != 2
-- Show employees where classification differs.
-- ============================================================
PRINT '=== DIAG 3: T4/T4A classification mismatch ===';

SELECT DISTINCT
       ps.Eor_Employee_Id,
       empm.Last_Name,
       empm.First_Name,
       emp.Employee_Type_Id,
       CASE WHEN emp.Employee_Type_Id = 2 THEN 'T4A' ELSE 'T4' END AS Our_Classification,
       loc.Corp_Name,
       CASE WHEN loc.Corp_Name IS NOT NULL THEN 'T4A' ELSE 'T4' END AS Report_Classification,
       'MISMATCH' AS Status
FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location prloc
        ON prloc.Project_Location_Id = tcg.Project_Location_Id AND prloc.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted = 0
    LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc
        ON loc.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
WHERE ps.Pay_Year = @P_Year
      AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND prloc.Country = 'CA'
      AND empm.Last_Name != 'Test'
      AND (
          (emp.Employee_Type_Id = 2 AND loc.Corp_Name IS NULL)     -- Our=T4A, Report=T4
          OR (emp.Employee_Type_Id != 2 AND loc.Corp_Name IS NOT NULL) -- Our=T4, Report=T4A
      )
ORDER BY ps.Eor_Employee_Id;

-- ============================================================
-- DIAGNOSTIC 4: Employer taxes (is_employee_tax=0)
-- Report filters is_employee_tax=1; our T4 does NOT.
-- Show per-employee employer tax amounts our script includes.
-- ============================================================
PRINT '=== DIAG 4: Employer taxes (in our T4, not in report) ===';

SELECT ps.Eor_Employee_Id,
       empm.Last_Name,
       empm.First_Name,
       pt.Description AS Tax_Type,
       SUM(tax.Amount) AS Employer_Tax_USD,
       SUM(tax.Amount) * @Us_To_CA_exchange_rate AS Employer_Tax_CAD
FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
    JOIN CapsPay.Ps_Eor_Tax tax
        ON tax.Timecard_Header_Id = tch.Timecard_Header_Id AND tax.Is_Deleted = 0
    JOIN CapsPay.Pr_Tax_Type pt
        ON pt.Tax_Type_Id = tax.Tax_Type_Id AND pt.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted = 0
WHERE ps.Pay_Year = @P_Year
      AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND pt.Country = 'CA'
      AND tax.Is_Employee_Tax = 0    -- EMPLOYER taxes only
      AND emp.Employee_Type_Id != 2  -- T4 employees
      AND empm.Last_Name != 'Test'
GROUP BY ps.Eor_Employee_Id, empm.Last_Name, empm.First_Name, pt.Description
HAVING SUM(tax.Amount) != 0
ORDER BY ABS(SUM(tax.Amount)) DESC;

-- ============================================================
-- DIAGNOSTIC 5: Expense Work_State filter
-- Our T4 has: tcg.Work_State = projloc.State (for expenses)
-- Report does NOT have this filter.
-- Show expenses excluded by our filter.
-- ============================================================
PRINT '=== DIAG 5: Expenses excluded by Work_State filter ===';

SELECT ps.Eor_Employee_Id,
       empm.Last_Name,
       empm.First_Name,
       tce.Work_State AS Expense_Work_State,
       prloc.State AS ProjLoc_State,
       SUM(tce.Expense_Amount) AS Excluded_Expense_USD,
       SUM(tce.Expense_Amount) * @Us_To_CA_exchange_rate AS Excluded_Expense_CAD
FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Expense tce
        ON tce.Timecard_Header_Id = tch.Timecard_Header_Id AND tce.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location prloc
        ON prloc.Project_Location_Id = tce.Project_Location_Id AND prloc.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted = 0
WHERE ps.Pay_Year = @P_Year
      AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND prloc.Country = 'CA'
      AND tce.Is_Taxable = 1
      AND tce.Work_State != prloc.State  -- mismatched = excluded by our T4
      AND emp.Employee_Type_Id != 2
      AND empm.Last_Name != 'Test'
GROUP BY ps.Eor_Employee_Id, empm.Last_Name, empm.First_Name,
         tce.Work_State, prloc.State
HAVING SUM(tce.Expense_Amount) != 0
ORDER BY ABS(SUM(tce.Expense_Amount)) DESC;

-- ============================================================
-- DIAGNOSTIC 6: Is_Error expenses
-- Report checks Is_Error=0 for expenses; our T4 does not.
-- Show expenses on error invoices our T4 includes.
-- ============================================================
PRINT '=== DIAG 6: Error invoice expenses (in our T4, not in report) ===';

SELECT ps.Eor_Employee_Id,
       empm.Last_Name,
       empm.First_Name,
       SUM(tce.Expense_Amount) AS Error_Expense_USD,
       SUM(tce.Expense_Amount) * @Us_To_CA_exchange_rate AS Error_Expense_CAD
FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Expense tce
        ON tce.Timecard_Header_Id = tch.Timecard_Header_Id AND tce.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location prloc
        ON prloc.Project_Location_Id = tce.Project_Location_Id AND prloc.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted = 0
WHERE ps.Pay_Year = @P_Year
      AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND ig.Is_Error = 1              -- ERROR invoices
      AND prloc.Country = 'CA'
      AND tce.Is_Taxable = 1
      AND emp.Employee_Type_Id != 2
      AND empm.Last_Name != 'Test'
GROUP BY ps.Eor_Employee_Id, empm.Last_Name, empm.First_Name
HAVING SUM(tce.Expense_Amount) != 0
ORDER BY ABS(SUM(tce.Expense_Amount)) DESC;

-- ============================================================
-- DIAGNOSTIC 7: EOR assignment differences
-- Report: ISNULL(ig.Eor_Id, cli.Eor_Id) - falls back to client EOR
-- Our T4: ig.Eor_Id = @P_Eor_Id - strict invoice group filter
-- Show records where ig.Eor_Id IS NULL but client has an EOR.
-- ============================================================
PRINT '=== DIAG 7: NULL ig.Eor_Id with client EOR fallback ===';

SELECT ps.Eor_Employee_Id,
       empm.Last_Name,
       empm.First_Name,
       ig.Eor_Id AS InvoiceGroup_EorId,
       cl.Eor_Id AS Client_EorId,
       eor.Corp_Code AS Would_Be_EOR,
       SUM(tcg.G_Gross) AS Gross_USD
FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location prloc
        ON prloc.Project_Location_Id = tcg.Project_Location_Id AND prloc.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project pr
        ON pr.Project_Id = pb.Project_Id
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = pr.Client_Id
    LEFT JOIN CapsPay.Aa_Eor eor
        ON eor.Eor_Id = cl.Eor_Id
WHERE ps.Pay_Year = @P_Year
      AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND prloc.Country = 'CA'
      AND ig.Eor_Id IS NULL        -- No EOR on invoice group
      AND cl.Eor_Id IS NOT NULL    -- But client has EOR
      AND empm.Last_Name != 'Test'
GROUP BY ps.Eor_Employee_Id, empm.Last_Name, empm.First_Name,
         ig.Eor_Id, cl.Eor_Id, eor.Corp_Code
ORDER BY ps.Eor_Employee_Id;

PRINT '=== DIAGNOSTICS COMPLETE ===';
