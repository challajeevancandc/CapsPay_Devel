DECLARE @P_Pay_Year INT = 2025,
        @P_Eor_Id TINYINT = 3;

-- FIX-1: Select NRA employees by Employee_Type_Id (not SSN pattern)
-- FIX-8: Exclude test employees
DROP TABLE IF EXISTS #nra_employees;
SELECT DISTINCT
       ee.Eor_Employee_Id,
       ee.Eor_Loan_Out_Corp_Id
INTO #nra_employees
FROM CapsPay.Pr_Invoice_Group ig
    INNER JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
           AND ps.Is_Deleted = 0
    INNER JOIN CapsPay.Eo_Eor_Employee ee
        ON ps.Eor_Employee_Id = ee.Eor_Employee_Id
           AND ee.Is_Deleted = 0
    INNER JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
           AND empm.Is_Deleted = 0
WHERE ig.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND ps.Pay_Year = @P_Pay_Year
      AND ig.Eor_Id = @P_Eor_Id
      AND ee.Employee_Type_Id IN (3, 13)
      AND empm.Last_Name != 'Test';


DROP TABLE IF EXISTS #tax_details;
CREATE TABLE #tax_details
(
    Timecard_Header_Id BIGINT,
    Pay_Sheet_Id BIGINT,
    Eor_Loan_Out_Corp_Id INT,
    Eor_Employee_Id INT,
    Amount DECIMAL(20, 6)
);

DROP TABLE IF EXISTS #individual_taxes;
CREATE TABLE #individual_taxes
(
    Eor_Employee_Id INT,
    Amount DECIMAL(20, 6)
);

DROP TABLE IF EXISTS #loan_out_taxes;
CREATE TABLE #loan_out_taxes
(
    Eor_Loan_Out_Corp_Id INT,
    Amount DECIMAL(20, 6)
);

INSERT INTO #tax_details
(
    Timecard_Header_Id,
    Pay_Sheet_Id,
    Eor_Loan_Out_Corp_Id,
    Eor_Employee_Id,
    Amount
)
SELECT tch.Timecard_Header_Id,
       ps.Pay_Sheet_Id,
       ps.Eor_Loan_Out_Corp_Id,
       ps.Eor_Employee_Id,
       tax.Amount
FROM #nra_employees nra
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Eor_Employee_Id = nra.Eor_Employee_Id
           AND ps.Is_Deleted = 0 AND ps.Pay_Year = @P_Pay_Year
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0 AND ig.Is_Sent_To_Accounting = 1
           AND ig.Eor_Id = @P_Eor_Id
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Ps_Eor_Tax tax
        ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tax.Is_Deleted = 0
WHERE tax.Tax_Type_Id = 13181
      AND NOT EXISTS (
          SELECT 1 FROM CapsPay.Tc_Timecard_Header tcho
              JOIN CapsPay.Ps_Pay_Sheet pso
                  ON pso.Pay_Sheet_Id = tcho.Pay_Sheet_Id AND pso.Is_Deleted = 0
          WHERE tch.Timecard_Header_Adjusted_From_Id = tcho.Timecard_Header_Id
                AND tcho.Is_Deleted = 0 AND pso.Pay_Year < @P_Pay_Year
      );
INSERT INTO #individual_taxes
(
    Eor_Employee_Id,
    Amount
)
SELECT Eor_Employee_Id,
       SUM(Amount) AS Amount
FROM #tax_details
WHERE Eor_Loan_Out_Corp_Id IS NULL
GROUP BY Eor_Employee_Id;

INSERT INTO #loan_out_taxes
(
    Eor_Loan_Out_Corp_Id,
    Amount
)
SELECT Eor_Loan_Out_Corp_Id,
       SUM(Amount) AS Amount
FROM #tax_details
WHERE Eor_Loan_Out_Corp_Id IS NOT NULL
GROUP BY Eor_Loan_Out_Corp_Id;

DROP TABLE IF EXISTS #gross_details;

CREATE TABLE #gross_details
(
    Eor_Employee_Id INT,
    Eor_Loan_Out_Corp_Id INT,
    Eor_Employee_Address_Res_Id BIGINT,
    Gross DECIMAL(20, 6)
);

DROP TABLE IF EXISTS #individual_employee_gross;

CREATE TABLE #individual_employee_gross
(
    Eor_Employee_Id INT,
    Gross DECIMAL(20, 6)
);

DROP TABLE IF EXISTS #loan_out_gross;

CREATE TABLE #loan_out_gross
(
    Eor_Loan_Out_Corp_Id INT,
    Gross DECIMAL(20, 6)
);

INSERT INTO #gross_details
(
    Eor_Employee_Id,
    Eor_Loan_Out_Corp_Id,
    Gross
)
-- FIX-2: Source gross from #nra_employees (not #tax_details) so employees
-- with gross>0 but no tax records are included
SELECT nra.Eor_Employee_Id,
       nra.Eor_Loan_Out_Corp_Id,
       tcg.G_Gross
FROM #nra_employees nra
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Eor_Employee_Id = nra.Eor_Employee_Id
           AND ps.Is_Deleted = 0 AND ps.Pay_Year = @P_Pay_Year
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0 AND ig.Is_Sent_To_Accounting = 1
           AND ig.Eor_Id = @P_Eor_Id
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
           AND tcg.Is_Taxable = 1
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
WHERE projloc.Country = 'US'
      AND NOT EXISTS (
          SELECT 1 FROM CapsPay.Tc_Timecard_Header tcho
              JOIN CapsPay.Ps_Pay_Sheet pso ON pso.Pay_Sheet_Id = tcho.Pay_Sheet_Id AND pso.Is_Deleted = 0
          WHERE tch.Timecard_Header_Adjusted_From_Id = tcho.Timecard_Header_Id
                AND tcho.Is_Deleted = 0 AND pso.Pay_Year < @P_Pay_Year
      );

INSERT INTO #gross_details
(
    Eor_Employee_Id,
    Eor_Loan_Out_Corp_Id,
    Gross
)
SELECT nra.Eor_Employee_Id,
       nra.Eor_Loan_Out_Corp_Id,
       tcg.Expense_Amount
FROM #nra_employees nra
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Eor_Employee_Id = nra.Eor_Employee_Id
           AND ps.Is_Deleted = 0 AND ps.Pay_Year = @P_Pay_Year
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0 AND ig.Is_Sent_To_Accounting = 1
           AND ig.Eor_Id = @P_Eor_Id
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Expense tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
WHERE projloc.Country = 'US'
      AND NOT EXISTS (
          SELECT 1 FROM CapsPay.Tc_Timecard_Header tcho
              JOIN CapsPay.Ps_Pay_Sheet pso ON pso.Pay_Sheet_Id = tcho.Pay_Sheet_Id AND pso.Is_Deleted = 0
          WHERE tch.Timecard_Header_Adjusted_From_Id = tcho.Timecard_Header_Id
                AND tcho.Is_Deleted = 0 AND pso.Pay_Year < @P_Pay_Year
      );

INSERT INTO #gross_details
(
    Eor_Employee_Id,
    Eor_Loan_Out_Corp_Id,
    Gross
)
SELECT nra.Eor_Employee_Id,
       nra.Eor_Loan_Out_Corp_Id,
       tcg.Other_Pay_Total_Gross
FROM #nra_employees nra
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Eor_Employee_Id = nra.Eor_Employee_Id
           AND ps.Is_Deleted = 0 AND ps.Pay_Year = @P_Pay_Year
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0 AND ig.Is_Sent_To_Accounting = 1
           AND ig.Eor_Id = @P_Eor_Id
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Other_Pay tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tch.Project_Location_Id
           AND projloc.Is_Deleted = 0
WHERE projloc.Country = 'US'
      AND NOT EXISTS (
          SELECT 1 FROM CapsPay.Tc_Timecard_Header tcho
              JOIN CapsPay.Ps_Pay_Sheet pso ON pso.Pay_Sheet_Id = tcho.Pay_Sheet_Id AND pso.Is_Deleted = 0
          WHERE tch.Timecard_Header_Adjusted_From_Id = tcho.Timecard_Header_Id
                AND tcho.Is_Deleted = 0 AND pso.Pay_Year < @P_Pay_Year
      );

INSERT INTO #individual_employee_gross
(
    Eor_Employee_Id,
    Gross
)
SELECT Eor_Employee_Id,
       SUM(Gross) AS gross
FROM #gross_details
WHERE Eor_Loan_Out_Corp_Id IS NULL
GROUP BY Eor_Employee_Id;

INSERT INTO #loan_out_gross
(
    Eor_Loan_Out_Corp_Id,
    Gross
)
SELECT e.Eor_Loan_Out_Corp_Id,
       SUM(Gross) AS Gross
FROM #gross_details e
    JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc
        ON loc.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
WHERE e.Eor_Loan_Out_Corp_Id IS NOT NULL
GROUP BY e.Eor_Loan_Out_Corp_Id;

SELECT CONCAT(
                 'CastCrew_',
                 IIF(DB_NAME() = 'Caps_Pay_Payroll_Prod', 'P', 'T'),
                 'CAPS1042s_Data_file',
                 IIF(@P_Eor_Id = 1, '1_', '2_'),
                 FORMAT(GETDATE(), 'MMddyyyyhhmm')
             ) AS fileName;

-- FIX-4: Use @P_Pay_Year instead of hardcoded year
SELECT CONCAT(
                 IIF(@P_Eor_Id = 1, '00001', '00003'),
                 '-', CAST(@P_Pay_Year AS VARCHAR), '-',
                 FORMAT(ROW_NUMBER() OVER (ORDER BY a.BOX_13A_RECIPIENT_NAME), '0000')
             ) UNIQUE_FORM_IDENTIFIER,
       a.AMENDED,
       a.AMENDMENT_NO,
       a.TAX_YEAR,
       a.BOX_1_INCOME_CODE,
       a.BOX_2_GROSS_INCOME,
       a.BOX_3_CHAPTER_INDICATOR,
       a.BOX_3A_EXEMPTION_CODE,
       a.BOX_3B_TAX_RATE,
       a.BOX_4A_EXEMPTION_CODE,
       a.BOX_4B_TAX_RATE,
       a.BOX_5_WITHHOLDING_ALLOWANCE,
       a.BOX_6_NET_INCOME,
       a.BOX_7A_FEDERAL_TAX_WITHHELD,
       a.BOX_7B_ESCROW_PROCEDURES,
       a.BOX_7C_SUBSEQUENT_YEAR_PARTNERSHIP,
       a.BOX_7D_QI_WFP_WFT_REVISING,
       a.BOX_8_TAX_WITHHELD_OTHER_AGENTS,
       a.BOX_9_OVERWITHHELD_TAX_REPAID,
       a.BOX_10_TOTAL_WITHHOLDING_CREDIT,
       a.BOX_11_TAX_PAID_BY_WA,
       a.BOX_12A_WA_EIN,
       a.BOX_12B_WA_CH3_STATUS_CODE,
       a.BOX_12C_WA_CH4_STATUS_CODE,
       a.BOX_12D_WA_NAME,
       a.BOX_12E_WA_GIIN,
       a.BOX_12F_WA_COUNTRY_CODE,
       a.BOX_12G_WA_FOREIGN_TIN,
       a.BOX_12H_WA_ADDRESS,
       a.BOX_12I_WA_CITY,
       a.BOX_12I_WA_State,
       a.BOX_12I_WA_ZIP,
       a.BOX_12I_WA_COUNTRY,
       a.BOX_13A_RECIPIENT_NAME,
       a.BOX_13B_RECIPIENT_COUNTRY_CODE,
       a.BOX_13C_RECIPIENT_ADDRESS,
       a.BOX_13D_RECIPIENT_CITY,
       a.BOX_13D_RECIPIENT_State_Or_Province,
       a.BOX_13D_ZIP_OR_FOREIGN_POSTAL_CODE,
       a.BOX_13D_RECIPIENT_COUNTRY,
       a.BOX_13E_RECIPIENT_US_TIN,
       a.BOX_13F_RECIPIENT_CH3_STATUS_CODE,
       a.BOX_13G_RECIPIENT_CH4_STATUS_CODE,
       a.BOX_13H_RECIPIENT_GIIN,
       a.BOX_13I_RECIPIENT_FOREIGN_TIN,
       a.BOX_13J_LOB_CODE,
       a.BOX_13K_RECIPIENT_ACCOUNT_NUMBER,
       a.BOX_13L_RECIPIENT_DATE_OF_BIRTH,
       a.BOX_14A_PRIMARY_WA_NAME,
       a.BOX_14B_PRIMARY_WA_EIN,
       a.BOX_15_PRO_RATA_BASIS_REPORTING,
       a.BOX_15A_INTERMEDIARY_EIN,
       a.BOX_15B_INTERMEDIARY_CH3_STATUS_CODE,
       a.BOX_15C_INTERMEDIARY_CH4_STATUS_CODE,
       a.BOX_15D_INTERMEDIARY_NAME,
       a.BOX_15E_INTERMEDIARY_GIIN,
       a.BOX_15F_INTERMEDIARY_COUNTRY_CODE,
       a.BOX_15G_INTERMEDIARY_FOREIGN_TIN,
       a.BOX_15H_INTERMEDIARY_ADDRESS,
       a.BOX_15I_INTERMEDIARY_CITY_STATE_ZIP_COUNTRY,
       a.BOX_16A_PAYER_NAME,
       a.BOX_16B_PAYER_TIN,
       a.BOX_16C_PAYER_GIIN,
       a.BOX_16D_PAYER_CH3_STATUS_CODE,
       a.BOX_16E_PAYER_CH4_STATUS_CODE,
       a.BOX_17A_STATE_TAX_WITHHELD,
       a.BOX_17B_PAYER_STATE_TAX_NO,
       a.BOX_17C_NAME_OF_STATE
FROM
(
    -- Individual employees (Box 13F = '16')
    SELECT 'N' AMENDED,
           '' AMENDMENT_NO,
           @P_Pay_Year TAX_YEAR,
           '23' BOX_1_INCOME_CODE,
           ISNULL(emp.Gross, 0) BOX_2_GROSS_INCOME,
           '3' BOX_3_CHAPTER_INDICATOR,
           '' BOX_3A_EXEMPTION_CODE,
           -- FIX-7: Calculate actual tax rate from tax/gross
           CASE WHEN ISNULL(emp.Gross, 0) = 0 THEN 0
                ELSE ROUND(ABS(ISNULL(t.Amount, 0)) / emp.Gross * 100, 2)
           END BOX_3B_TAX_RATE,
           '15' BOX_4A_EXEMPTION_CODE,
           0 BOX_4B_TAX_RATE,
           '' BOX_5_WITHHOLDING_ALLOWANCE,
           '' BOX_6_NET_INCOME,
           ISNULL(t.Amount, 0) AS BOX_7A_FEDERAL_TAX_WITHHELD,
           '' BOX_7B_ESCROW_PROCEDURES,
           '' BOX_7C_SUBSEQUENT_YEAR_PARTNERSHIP,
           '' BOX_7D_QI_WFP_WFT_REVISING,
           '' BOX_8_TAX_WITHHELD_OTHER_AGENTS,
           '' BOX_9_OVERWITHHELD_TAX_REPAID,
           '' BOX_10_TOTAL_WITHHOLDING_CREDIT,
           '' BOX_11_TAX_PAID_BY_WA,
           eor.Fed_Id BOX_12A_WA_EIN,
           '15' BOX_12B_WA_CH3_STATUS_CODE,
           '' BOX_12C_WA_CH4_STATUS_CODE,
           UPPER(eor.Corp_Name) BOX_12D_WA_NAME,
           '' BOX_12E_WA_GIIN,
           '' BOX_12F_WA_COUNTRY_CODE,
           '' BOX_12G_WA_FOREIGN_TIN,
           UPPER(CONCAT(eor.Addr_Line_1, ' ', eor.Addr_Line_2)) BOX_12H_WA_ADDRESS,
           UPPER(eor.City) BOX_12I_WA_CITY,
           UPPER(eor.State) BOX_12I_WA_State,
           UPPER(eor.Zip) BOX_12I_WA_ZIP,
           UPPER(eor.Country) BOX_12I_WA_COUNTRY,
           UPPER(CONCAT(empm.First_Name, ' ', ISNULL(empm.Middle_Initial, ''), ' ', empm.Last_Name)) BOX_13A_RECIPIENT_NAME,
           UPPER(addr.Country) BOX_13B_RECIPIENT_COUNTRY_CODE,
           -- FIX-5: Use addr.Addr_Line_2 (not eor.Addr_Line_2) for recipient address
           UPPER(CONCAT(addr.Addr_Line_1, IIF(addr.Addr_Line_2 IS NULL, '', ' '), ISNULL(addr.Addr_Line_2, ''))) BOX_13C_RECIPIENT_ADDRESS,
           UPPER(addr.City) BOX_13D_RECIPIENT_CITY,
           UPPER(ISNULL(addr.State, '')) BOX_13D_RECIPIENT_State_Or_Province,
           UPPER(addr.Zip) BOX_13D_ZIP_OR_FOREIGN_POSTAL_CODE,
           UPPER(addr.Country) BOX_13D_RECIPIENT_COUNTRY,
           -- FIX-11: CAPS does not store TIN for NRA individuals — leave blank
           '' BOX_13E_RECIPIENT_US_TIN,
           '16' AS BOX_13F_RECIPIENT_CH3_STATUS_CODE,
           '' BOX_13G_RECIPIENT_CH4_STATUS_CODE,
           '' BOX_13H_RECIPIENT_GIIN,
           '' BOX_13I_RECIPIENT_FOREIGN_TIN,
           '' BOX_13J_LOB_CODE,
           '' BOX_13K_RECIPIENT_ACCOUNT_NUMBER,
           '' BOX_13L_RECIPIENT_DATE_OF_BIRTH,
           '' BOX_14A_PRIMARY_WA_NAME,
           '' BOX_14B_PRIMARY_WA_EIN,
           '' BOX_15_PRO_RATA_BASIS_REPORTING,
           '' BOX_15A_INTERMEDIARY_EIN,
           '' BOX_15B_INTERMEDIARY_CH3_STATUS_CODE,
           '' BOX_15C_INTERMEDIARY_CH4_STATUS_CODE,
           '' BOX_15D_INTERMEDIARY_NAME,
           '' BOX_15E_INTERMEDIARY_GIIN,
           '' BOX_15F_INTERMEDIARY_COUNTRY_CODE,
           '' BOX_15G_INTERMEDIARY_FOREIGN_TIN,
           '' BOX_15H_INTERMEDIARY_ADDRESS,
           '' BOX_15I_INTERMEDIARY_CITY_STATE_ZIP_COUNTRY,
           '' BOX_16A_PAYER_NAME,
           '' BOX_16B_PAYER_TIN,
           '' BOX_16C_PAYER_GIIN,
           '' BOX_16D_PAYER_CH3_STATUS_CODE,
           '' BOX_16E_PAYER_CH4_STATUS_CODE,
           '' BOX_17A_STATE_TAX_WITHHELD,
           '' BOX_17B_PAYER_STATE_TAX_NO,
           '' BOX_17C_NAME_OF_STATE
    -- FIX-2/10: Use #nra_employees as base, LEFT JOIN tax, remove #fake
    FROM (SELECT * FROM #nra_employees WHERE Eor_Loan_Out_Corp_Id IS NULL) nra
        LEFT JOIN #individual_employee_gross emp
            ON emp.Eor_Employee_Id = nra.Eor_Employee_Id
        LEFT JOIN #individual_taxes t
            ON t.Eor_Employee_Id = nra.Eor_Employee_Id
        JOIN CapsPay.Eo_Eor_Employee employee
            ON employee.Eor_Employee_Id = nra.Eor_Employee_Id
               AND employee.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee_Master empm
            ON empm.Eor_Employee_Master_Id = employee.Eor_Employee_Master_Id
               AND empm.Is_Deleted = 0
        OUTER APPLY (
            SELECT TOP 1 addr.Country, addr.Addr_Line_1, addr.Addr_Line_2,
                   addr.City, addr.State, addr.Zip
            FROM CapsPay.Eo_Eor_Employee_Address addr
            WHERE addr.Eor_Employee_Id = nra.Eor_Employee_Id
                  AND addr.Is_Latest = 1
            ORDER BY addr.Eor_Employee_Address_Id DESC
        ) addr
        JOIN CapsPay.Aa_Eor eor
            ON eor.Eor_Id = @P_Eor_Id
    WHERE NOT (ISNULL(emp.Gross, 0) = 0 AND ISNULL(t.Amount, 0) = 0)
    UNION ALL
    -- Loan-out corporations (Box 13F = '15')
    SELECT 'N' AMENDED,
           '' AMENDMENT_NO,
           @P_Pay_Year TAX_YEAR,
           '23' BOX_1_INCOME_CODE,
           ISNULL(emp.Gross, 0) BOX_2_GROSS_INCOME,
           '3' BOX_3_CHAPTER_INDICATOR,
           '' BOX_3A_EXEMPTION_CODE,
           -- FIX-7: Calculate actual tax rate from tax/gross
           CASE WHEN ISNULL(emp.Gross, 0) = 0 THEN 0
                ELSE ROUND(ABS(ISNULL(t.Amount, 0)) / emp.Gross * 100, 2)
           END BOX_3B_TAX_RATE,
           '15' BOX_4A_EXEMPTION_CODE,
           0 BOX_4B_TAX_RATE,
           '' BOX_5_WITHHOLDING_ALLOWANCE,
           '' BOX_6_NET_INCOME,
           ISNULL(t.Amount, 0) AS BOX_7A_FEDERAL_TAX_WITHHELD,
           '' BOX_7B_ESCROW_PROCEDURES,
           '' BOX_7C_SUBSEQUENT_YEAR_PARTNERSHIP,
           '' BOX_7D_QI_WFP_WFT_REVISING,
           '' BOX_8_TAX_WITHHELD_OTHER_AGENTS,
           '' BOX_9_OVERWITHHELD_TAX_REPAID,
           '' BOX_10_TOTAL_WITHHOLDING_CREDIT,
           '' BOX_11_TAX_PAID_BY_WA,
           eor.Fed_Id BOX_12A_WA_EIN,
           '15' BOX_12B_WA_CH3_STATUS_CODE,
           '' BOX_12C_WA_CH4_STATUS_CODE,
           UPPER(eor.Corp_Name) BOX_12D_WA_NAME,
           '' BOX_12E_WA_GIIN,
           '' BOX_12F_WA_COUNTRY_CODE,
           '' BOX_12G_WA_FOREIGN_TIN,
           UPPER(CONCAT(eor.Addr_Line_1, ' ', eor.Addr_Line_2)) BOX_12H_WA_ADDRESS,
           UPPER(eor.City) BOX_12I_WA_CITY,
           UPPER(eor.State) BOX_12I_WA_State,
           UPPER(eor.Zip) BOX_12I_WA_ZIP,
           UPPER(eor.Country) BOX_12I_WA_COUNTRY,
           UPPER(loc.Corp_Name) BOX_13A_RECIPIENT_NAME,
           UPPER(ISNULL(loc.Country, '')) BOX_13B_RECIPIENT_COUNTRY_CODE,
           UPPER(CONCAT(loc.Addr_Line_1, IIF(loc.Addr_Line_2 IS NULL, '', ' '), ISNULL(loc.Addr_Line_2, ''))) BOX_13C_RECIPIENT_ADDRESS,
           UPPER(ISNULL(loc.City, '')) BOX_13D_RECIPIENT_CITY,
           UPPER(ISNULL(loc.State, '')) BOX_13D_RECIPIENT_State_Or_Province,
           UPPER(ISNULL(loc.Zip, '')) BOX_13D_ZIP_OR_FOREIGN_POSTAL_CODE,
           UPPER(ISNULL(loc.Country, '')) BOX_13D_RECIPIENT_COUNTRY,
           loc.Fed_Id BOX_13E_RECIPIENT_US_TIN,
           '15' AS BOX_13F_RECIPIENT_CH3_STATUS_CODE,
           '' BOX_13G_RECIPIENT_CH4_STATUS_CODE,
           '' BOX_13H_RECIPIENT_GIIN,
           '' BOX_13I_RECIPIENT_FOREIGN_TIN,
           '' BOX_13J_LOB_CODE,
           '' BOX_13K_RECIPIENT_ACCOUNT_NUMBER,
           '' BOX_13L_RECIPIENT_DATE_OF_BIRTH,
           '' BOX_14A_PRIMARY_WA_NAME,
           '' BOX_14B_PRIMARY_WA_EIN,
           '' BOX_15_PRO_RATA_BASIS_REPORTING,
           '' BOX_15A_INTERMEDIARY_EIN,
           '' BOX_15B_INTERMEDIARY_CH3_STATUS_CODE,
           '' BOX_15C_INTERMEDIARY_CH4_STATUS_CODE,
           '' BOX_15D_INTERMEDIARY_NAME,
           '' BOX_15E_INTERMEDIARY_GIIN,
           '' BOX_15F_INTERMEDIARY_COUNTRY_CODE,
           '' BOX_15G_INTERMEDIARY_FOREIGN_TIN,
           '' BOX_15H_INTERMEDIARY_ADDRESS,
           '' BOX_15I_INTERMEDIARY_CITY_STATE_ZIP_COUNTRY,
           '' BOX_16A_PAYER_NAME,
           '' BOX_16B_PAYER_TIN,
           '' BOX_16C_PAYER_GIIN,
           '' BOX_16D_PAYER_CH3_STATUS_CODE,
           '' BOX_16E_PAYER_CH4_STATUS_CODE,
           '' BOX_17A_STATE_TAX_WITHHELD,
           '' BOX_17B_PAYER_STATE_TAX_NO,
           '' BOX_17C_NAME_OF_STATE
    -- FIX-2/10: Use #nra_employees as base, LEFT JOIN tax, remove #fake
    FROM (SELECT DISTINCT Eor_Loan_Out_Corp_Id FROM #nra_employees WHERE Eor_Loan_Out_Corp_Id IS NOT NULL) nra
        LEFT JOIN #loan_out_gross emp
            ON emp.Eor_Loan_Out_Corp_Id = nra.Eor_Loan_Out_Corp_Id
        LEFT JOIN #loan_out_taxes t
            ON t.Eor_Loan_Out_Corp_Id = nra.Eor_Loan_Out_Corp_Id
        JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc
            ON loc.Eor_Loan_Out_Corp_Id = nra.Eor_Loan_Out_Corp_Id
               AND loc.Is_Deleted = 0
        JOIN CapsPay.Aa_Eor eor
            ON eor.Eor_Id = @P_Eor_Id
    WHERE NOT (ISNULL(emp.Gross, 0) = 0 AND ISNULL(t.Amount, 0) = 0)
) AS a;