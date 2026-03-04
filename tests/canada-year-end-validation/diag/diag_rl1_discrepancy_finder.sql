-- ============================================================
-- RL-1 DISCREPANCY FINDER: Report vs Our RL-1 Script
-- Finds QC employees that differ between the systems.
-- ============================================================
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @P_Year INT = 2025,
        @start_date DATE = '2025-01-01',
        @end_date DATE = '2025-12-31',
        @Us_To_CA_exchange_rate DECIMAL(8, 4) = 1.3978;

-- ============================================================
-- DIAG RL1-1: tc_other_pay amounts for QC employees
-- Report includes; our RL-1 script does not.
-- ============================================================
PRINT '=== DIAG RL1-1: tc_other_pay (in report, not in our RL-1) ===';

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
WHERE ps.Pay_Date BETWEEN @start_date AND @end_date
      AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND prloc.Country = 'CA'
      AND prloc.State = 'QC'          -- QC only for RL-1
      AND tco.Is_Taxable = 1
      AND emp.Employee_Type_Id != 2   -- Non-corporate (T4/RL-1)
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
-- DIAG RL1-2: QC identification difference
-- Report: Loc_Code LIKE '%qc%' OR '%quebec%'
-- Our RL-1: projloc.State = 'QC' AND tcg.Work_State = 'QC'
-- Show QC records that report includes but our script misses.
-- ============================================================
PRINT '=== DIAG RL1-2: QC identification mismatch ===';

-- Records where Loc_Code matches QC but Work_State or projloc.State dont
SELECT ps.Eor_Employee_Id,
       empm.Last_Name,
       empm.First_Name,
       loc.Loc_Code,
       tcg.Work_State,
       prloc.State AS ProjLoc_State,
       SUM(tcg.G_Gross) AS Gross_USD,
       'In report (Loc_Code match) but NOT in our RL-1' AS Issue
FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location prloc
        ON prloc.Project_Location_Id = tcg.Project_Location_Id AND prloc.Is_Deleted = 0
    JOIN CapsPay.Su_Location loc
        ON loc.Location_Id = prloc.Location_Id
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted = 0
WHERE ps.Pay_Year = @P_Year
      AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND prloc.Country = 'CA'
      AND tcg.Is_Taxable = 1
      AND emp.Employee_Type_Id != 2
      AND empm.Last_Name != 'Test'
      AND (loc.Loc_Code LIKE '%qc%' OR loc.Loc_Code LIKE '%quebec%')
      AND (prloc.State != 'QC' OR tcg.Work_State != 'QC')
GROUP BY ps.Eor_Employee_Id, empm.Last_Name, empm.First_Name,
         loc.Loc_Code, tcg.Work_State, prloc.State
HAVING SUM(tcg.G_Gross) != 0
ORDER BY ps.Eor_Employee_Id;

-- ============================================================
-- DIAG RL1-3: RL-1 tax type difference
-- Report: all AUTO Symmetry Deductions for QC employees
-- Our RL-1: Tax_Type_Id = 13330 ONLY (QC provincial income tax)
-- Show other CA taxes for QC employees excluded by our RL-1.
-- ============================================================
PRINT '=== DIAG RL1-3: QC employee taxes excluded (not 13330) ===';

SELECT ps.Eor_Employee_Id,
       empm.Last_Name,
       empm.First_Name,
       pt.Tax_Type_Id,
       pt.Description AS Tax_Type,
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
WHERE ps.Pay_Year = @P_Year
      AND ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND pt.Country = 'CA'
      AND pt.Tax_Type_Id != 13330     -- Excluded by our RL-1
      AND tax.Is_Employee_Tax = 1
      AND emp.Employee_Type_Id != 2
      AND empm.Last_Name != 'Test'
      -- Only QC employees (have QC gross)
      AND ps.Eor_Employee_Id IN (
          SELECT DISTINCT ps2.Eor_Employee_Id
          FROM CapsPay.Ps_Pay_Sheet ps2
              JOIN CapsPay.Tc_Timecard_Header tch2
                  ON tch2.Pay_Sheet_Id = ps2.Pay_Sheet_Id AND tch2.Is_Deleted = 0
              JOIN CapsPay.Tc_Timecard_Gross tcg2
                  ON tcg2.Timecard_Header_Id = tch2.Timecard_Header_Id AND tcg2.Is_Deleted = 0
              JOIN CapsPay.Cl_Project_Location pl2
                  ON pl2.Project_Location_Id = tcg2.Project_Location_Id AND pl2.Is_Deleted = 0
          WHERE ps2.Pay_Year = @P_Year AND ps2.Is_Deleted = 0
                AND pl2.Country = 'CA' AND pl2.State = 'QC'
                AND tcg2.Work_State = 'QC'
      )
GROUP BY ps.Eor_Employee_Id, empm.Last_Name, empm.First_Name,
         pt.Tax_Type_Id, pt.Description
HAVING SUM(tax.Amount) != 0
ORDER BY ps.Eor_Employee_Id, ABS(SUM(tax.Amount)) DESC;

-- ============================================================
-- DIAG RL1-4: Pay_Year vs pay_date mismatch for QC employees
-- ============================================================
PRINT '=== DIAG RL1-4: Pay_Year vs Date Range mismatch (RL-1) ===';

SELECT 'In date range but Pay_Year != 2025' AS Issue,
       ps.Eor_Employee_Id,
       empm.Last_Name,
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
WHERE ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND prloc.Country = 'CA'
      AND prloc.State = 'QC'
      AND tcg.Work_State = 'QC'
      AND ps.Pay_Date BETWEEN @start_date AND @end_date
      AND ps.Pay_Year != @P_Year
      AND emp.Employee_Type_Id != 2
      AND empm.Last_Name != 'Test'
GROUP BY ps.Eor_Employee_Id, empm.Last_Name
HAVING SUM(tcg.G_Gross) != 0
ORDER BY ps.Eor_Employee_Id;

-- ============================================================
-- DIAG RL1-5: Employer taxes for QC employees
-- Report: is_employee_tax=1; our RL-1: no filter
-- ============================================================
PRINT '=== DIAG RL1-5: Employer taxes on 13330 for QC employees ===';

SELECT ps.Eor_Employee_Id,
       empm.Last_Name,
       empm.First_Name,
       SUM(tax.Amount) AS Employer_Tax_13330_USD,
       SUM(tax.Amount) * @Us_To_CA_exchange_rate AS Employer_Tax_13330_CAD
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
      AND pt.Tax_Type_Id = 13330
      AND tax.Is_Employee_Tax = 0    -- EMPLOYER taxes only
      AND emp.Employee_Type_Id != 2
      AND empm.Last_Name != 'Test'
GROUP BY ps.Eor_Employee_Id, empm.Last_Name, empm.First_Name
HAVING SUM(tax.Amount) != 0
ORDER BY ABS(SUM(tax.Amount)) DESC;

PRINT '=== RL-1 DIAGNOSTICS COMPLETE ===';
