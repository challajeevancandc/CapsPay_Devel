-- ============================================================
-- T4A DISCREPANCY FINDER: Report vs Our T4A Script
-- Finds corps that differ between the report and our T4A.
-- ============================================================
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @P_Year INT = 2025,
        @start_date DATE = '2025-01-01',
        @end_date DATE = '2025-12-31',
        @Us_To_CA_exchange_rate DECIMAL(8, 4) = 1.3978;

-- ============================================================
-- DIAG T4A-1: tc_other_pay amounts for T4A employees
-- Report includes; our T4A script does not.
-- ============================================================
PRINT '=== DIAG T4A-1: tc_other_pay (in report, not in our T4A) ===';

SELECT loc.Corp_Name,
       loc.Fed_Id,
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
    LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc
        ON loc.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
WHERE ps.Pay_Date BETWEEN @start_date AND @end_date
      AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND prloc.Country = 'CA'
      AND tco.Is_Taxable = 1
      AND emp.Employee_Type_Id = 2   -- T4A employees only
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
GROUP BY loc.Corp_Name, loc.Fed_Id
HAVING SUM(tco.Other_Pay_Total_Gross) != 0
ORDER BY ABS(SUM(tco.Other_Pay_Total_Gross)) DESC;

-- ============================================================
-- DIAG T4A-2: T4A tax type filter difference
-- Report: (tt.Country='CA' OR tt.Tax_Type_Id=9074)
-- Our T4A: Tax_Type_Id = 9074 ONLY
-- Show CA taxes excluded by our T4A (Country='CA' but Id!=9074)
-- ============================================================
PRINT '=== DIAG T4A-2: CA taxes excluded by our T4A (not 9074) ===';

SELECT loc.Corp_Name,
       pt.Tax_Type_Id,
       pt.Description AS Tax_Type,
       pt.Tax_Type AS Tax_Code,
       SUM(tax.Amount) AS Excluded_Tax_USD,
       SUM(tax.Amount) * @Us_To_CA_exchange_rate AS Excluded_Tax_CAD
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
    LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc
        ON loc.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
WHERE ps.Pay_Year = @P_Year
      AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND pt.Country = 'CA'
      AND pt.Tax_Type_Id != 9074       -- Excluded by our T4A
      AND tax.Is_Employee_Tax = 1
      AND emp.Employee_Type_Id = 2
      AND empm.Last_Name != 'Test'
GROUP BY loc.Corp_Name, pt.Tax_Type_Id, pt.Description, pt.Tax_Type
HAVING SUM(tax.Amount) != 0
ORDER BY ABS(SUM(tax.Amount)) DESC;

-- ============================================================
-- DIAG T4A-3: Classification mismatch
-- Report: T4A if Corp_Name NOT NULL
-- Our T4A: Employee_Type_Id = 2
-- ============================================================
PRINT '=== DIAG T4A-3: T4A classification mismatch ===';

SELECT DISTINCT
       ps.Eor_Employee_Id,
       empm.Last_Name,
       empm.First_Name,
       emp.Employee_Type_Id,
       loc.Corp_Name,
       CASE WHEN emp.Employee_Type_Id = 2 THEN 'T4A' ELSE 'T4' END AS Our_Class,
       CASE WHEN loc.Corp_Name IS NOT NULL THEN 'T4A' ELSE 'T4' END AS Report_Class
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
          (emp.Employee_Type_Id = 2 AND loc.Corp_Name IS NULL)
          OR (emp.Employee_Type_Id != 2 AND loc.Corp_Name IS NOT NULL)
      )
ORDER BY ps.Eor_Employee_Id;

-- ============================================================
-- DIAG T4A-4: Employer taxes for T4A employees
-- Report: is_employee_tax=1; our T4A: no filter
-- (Note: our T4A only uses Tax_Type_Id=9074 anyway)
-- ============================================================
PRINT '=== DIAG T4A-4: Employer taxes on 9074 for T4A employees ===';

SELECT loc.Corp_Name,
       SUM(tax.Amount) AS Employer_Tax_9074_USD,
       SUM(tax.Amount) * @Us_To_CA_exchange_rate AS Employer_Tax_9074_CAD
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
    LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc
        ON loc.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
WHERE ps.Pay_Year = @P_Year
      AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND pt.Tax_Type_Id = 9074
      AND tax.Is_Employee_Tax = 0    -- EMPLOYER taxes only
      AND emp.Employee_Type_Id = 2
      AND empm.Last_Name != 'Test'
GROUP BY loc.Corp_Name
HAVING SUM(tax.Amount) != 0
ORDER BY ABS(SUM(tax.Amount)) DESC;

-- ============================================================
-- DIAG T4A-5: Pay_Year vs pay_date mismatch for T4A
-- ============================================================
PRINT '=== DIAG T4A-5: Pay_Year vs Date Range mismatch (T4A) ===';

SELECT 'In date range but Pay_Year != 2025' AS Issue,
       loc.Corp_Name,
       COUNT(DISTINCT ps.Pay_Sheet_Id) AS Paysheet_Count,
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
    LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc
        ON loc.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
WHERE ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND prloc.Country = 'CA'
      AND ps.Pay_Date BETWEEN @start_date AND @end_date
      AND ps.Pay_Year != @P_Year
      AND emp.Employee_Type_Id = 2
      AND empm.Last_Name != 'Test'
GROUP BY loc.Corp_Name
HAVING SUM(tcg.G_Gross) != 0
ORDER BY loc.Corp_Name;

PRINT '=== T4A DIAGNOSTICS COMPLETE ===';
