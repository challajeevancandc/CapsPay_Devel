DECLARE @pay_year INT = 2025,
        @eor INT = 3;

DROP TABLE IF EXISTS #fake;
SELECT DISTINCT
       ee.Eor_Employee_Id
INTO #fake
FROM CapsPay.Pr_Invoice_Group ig
    INNER JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
           AND ps.Is_Deleted = 0
    INNER JOIN CapsPay.Eo_Eor_Employee ee
        ON ps.Eor_Employee_Id = ee.Eor_Employee_Id
           AND ee.Is_Deleted = 0
    INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_master
        ON emp_master.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
           AND emp_master.Is_Deleted = 0
    INNER JOIN CapsPay.Aa_Employee_Type et
        ON et.Employee_Type_Id = ps.Employee_Type_Id
           AND et.Is_Deleted = 0
WHERE ig.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND YEAR(ps.Pay_Date) = @pay_year
      AND ps.Is_Deleted = 0
      AND ig.Is_Deleted = 0
      AND et.Employee_Type NOT LIKE '%CORP%'
      AND
      (
          emp_master.SSN LIKE '8888%'
          OR emp_master.SSN LIKE '999%'
      );


DROP TABLE IF EXISTS #tax_details;
CREATE TABLE #tax_details
(
    Timecard_Header_Id BIGINT,
    Pay_Sheet_Id BIGINT,
    Eor_Loan_Out_Corp_Id INT,
    Eor_Employee_Id INT,
    Amount DECIMAL(20, 6)
);

DROP TABLE IF EXISTS #taxes;
CREATE TABLE #taxes
(
    Eor_Employee_Id INT,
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
FROM CapsPay.Pr_Invoice_Group ig
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Ps_Eor_Tax tax
        ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tax.Is_Deleted = 0
    JOIN CapsPay.Aa_Eor eor
        ON eor.Eor_Id = ig.Eor_Id
           AND eor.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Address addr
        ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
           AND addr.Is_Deleted = 0
WHERE YEAR(ig.Pay_Date) = @pay_year
      AND ig.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND tax.Tax_Type_Id = 13181
      AND ig.Eor_Id = @eor
      AND NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Tc_Timecard_Header tcho
        JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = tcho.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
    WHERE tch.Timecard_Header_Adjusted_From_Id = tcho.Timecard_Header_Id
          AND tcho.Is_Deleted = 0
          AND ps.Pay_Year < @pay_year
);
INSERT INTO #taxes
(
    Eor_Employee_Id,
    Eor_Loan_Out_Corp_Id,
    Amount
)
SELECT Eor_Employee_Id,
       Eor_Loan_Out_Corp_Id,
       SUM(Amount) AS Amount
FROM #tax_details
WHERE Eor_Loan_Out_Corp_Id IS NULL
GROUP BY Eor_Employee_Id,
         Eor_Loan_Out_Corp_Id;

INSERT INTO #taxes
(
    Eor_Employee_Id,
    Eor_Loan_Out_Corp_Id,
    Amount
)
SELECT NULL AS Eor_Employee_Id,
       Eor_Loan_Out_Corp_Id,
       SUM(Amount) AS Amount
FROM #tax_details
WHERE Eor_Loan_Out_Corp_Id IS NOT NULL
GROUP BY Eor_Employee_Id,
         Eor_Loan_Out_Corp_Id;

DROP TABLE IF EXISTS #employee_gross_details;

CREATE TABLE #employee_gross_details
(
    Eor_Employee_Id INT,
    Eor_Loan_Out_Corp_Id INT,
    Payee VARCHAR(200),
    Eor_Employee_Address_Res_Id BIGINT,
    Employee_Type_Id INT,
    ssn VARCHAR(10),
    Gross DECIMAL(20, 6)
);

DROP TABLE IF EXISTS #employee_gross;

CREATE TABLE #employee_gross
(
    Eor_Employee_Id INT,
    Eor_Loan_Out_Corp_Id INT,
    Payee VARCHAR(200),
    Eor_Employee_Address_Res_Id BIGINT,
    Employee_Type_Id INT,
    ssn VARCHAR(10),
    Gross DECIMAL(20, 6)
);

INSERT INTO #employee_gross_details
(
    Eor_Employee_Id,
    Eor_Loan_Out_Corp_Id,
    Payee,
    Gross,
    Eor_Employee_Address_Res_Id,
    Employee_Type_Id,
    ssn
)
SELECT ps.Eor_Employee_Id,
       ps.Eor_Loan_Out_Corp_Id,
       ps.Payee,
       tcg.G_Gross,
       ps.Eor_Employee_Address_Res_Id,
       emp.Employee_Type_Id,
       empm.SSN
FROM
(
    SELECT DISTINCT
           Timecard_Header_Id,
           Pay_Sheet_Id,
           Eor_Employee_Id
    FROM #tax_details
) t
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = t.Pay_Sheet_Id
           AND ps.Eor_Employee_Id = t.Eor_Employee_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Timecard_Header_Id = t.Timecard_Header_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
           AND emp.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
           AND empm.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
	ON projloc.Project_Location_Id = tcg.Project_Location_Id
	AND projloc.Is_Deleted=0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0
           AND ig.Is_Sent_To_Accounting = 1
		   WHERE projloc.Country='US'

INSERT INTO #employee_gross_details
(
    Eor_Employee_Id,
    Eor_Loan_Out_Corp_Id,
    Payee,
    Gross,
    Eor_Employee_Address_Res_Id,
    Employee_Type_Id,
    ssn
)
SELECT ps.Eor_Employee_Id,
       ps.Eor_Loan_Out_Corp_Id,
       ps.Payee,
       tcg.Expense_Amount,
       ps.Eor_Employee_Address_Res_Id,
       emp.Employee_Type_Id,
       empm.SSN
FROM
(
    SELECT DISTINCT
           Timecard_Header_Id,
           Pay_Sheet_Id,
           Eor_Employee_Id
    FROM #tax_details
) t
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = t.Pay_Sheet_Id
           AND ps.Eor_Employee_Id = t.Eor_Employee_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Timecard_Header_Id = t.Timecard_Header_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Expense tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
           AND emp.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
           AND empm.Is_Deleted = 0
   JOIN CapsPay.Cl_Project_Location projloc
	ON projloc.Project_Location_Id = tcg.Project_Location_Id
	AND projloc.Is_Deleted=0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0
           AND ig.Is_Sent_To_Accounting = 1
		   WHERE projloc.Country='US'

INSERT INTO #employee_gross_details
(
    Eor_Employee_Id,
    Eor_Loan_Out_Corp_Id,
    Payee,
    Gross,
    Eor_Employee_Address_Res_Id,
    Employee_Type_Id,
    ssn
)
SELECT ps.Eor_Employee_Id,
       ps.Eor_Loan_Out_Corp_Id,
       ps.Payee,
       tcg.Other_Pay_Total_Gross,
       ps.Eor_Employee_Address_Res_Id,
       emp.Employee_Type_Id,
       empm.SSN
FROM
(
    SELECT DISTINCT
           Timecard_Header_Id,
           Pay_Sheet_Id,
           Eor_Employee_Id
    FROM #tax_details
) t
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = t.Pay_Sheet_Id
           AND ps.Eor_Employee_Id = t.Eor_Employee_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Timecard_Header_Id = t.Timecard_Header_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Other_Pay tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
           AND emp.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
           AND empm.Is_Deleted = 0
   JOIN CapsPay.Cl_Project_Location projloc
	ON projloc.Project_Location_Id = tch.Project_Location_Id
	AND projloc.Is_Deleted=0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0
           AND ig.Is_Sent_To_Accounting = 1
		   WHERE projloc.Country='US'

INSERT INTO #employee_gross
(
    Eor_Employee_Id,
    Eor_Loan_Out_Corp_Id,
    Payee,
    Eor_Employee_Address_Res_Id,
    Employee_Type_Id,
    Gross,
    ssn
)
SELECT Eor_Employee_Id,
       NULL AS Eor_Loan_Out_Corp_Id,
       Payee,
       Eor_Employee_Address_Res_Id,
       Employee_Type_Id,
       SUM(Gross) AS Gross,
       ssn
FROM #employee_gross_details
WHERE Eor_Loan_Out_Corp_Id IS NULL
GROUP BY Eor_Employee_Id,
         Payee,
         Eor_Employee_Address_Res_Id,
         Employee_Type_Id,
         ssn;

INSERT INTO #employee_gross
(
    Eor_Employee_Id,
    Eor_Loan_Out_Corp_Id,
    Payee,
    Eor_Employee_Address_Res_Id,
    Employee_Type_Id,
    Gross,
    ssn
)
SELECT NULL AS Eor_Employee_Id,
       e.Eor_Loan_Out_Corp_Id,
       loc.Corp_Name,
       NULL AS Eor_Employee_Address_Res_Id,
       Employee_Type_Id,
       SUM(Gross) AS Gross,
       loc.Fed_Id
FROM #employee_gross_details e
    JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc
        ON loc.Eor_Loan_Out_Corp_Id = e.Eor_Loan_Out_Corp_Id
WHERE e.Eor_Loan_Out_Corp_Id IS NOT NULL
GROUP BY e.Eor_Loan_Out_Corp_Id,
         loc.Corp_Name,
         --Eor_Employee_Address_Res_Id,
         Employee_Type_Id,
         loc.Fed_Id;

SELECT CONCAT(
                 'CastCrew_',
                 IIF(DB_NAME() = 'Caps_Pay_Payroll_Prod', 'P', 'T'),
                 'CAPS1042s_Data_file',
                 IIF(@eor = 1, '1_', '2_'),
                 FORMAT(GETDATE(), 'MMddyyyyhhmm')
             ) AS fileName;

SELECT CONCAT(IIF(@eor = 1, '00001', '00003'), '-2025-', FORMAT(ROW_NUMBER() OVER (ORDER BY emp.Payee), '0000')) UNIQUE_FORM_IDENTIFIER,
       'N' AMENDED,
       '' AMENDMENT_NO,
       @pay_year TAX_YEAR,
       '23' BOX_1_INCOME_CODE,
       emp.Gross BOX_2_GROSS_INCOME,
       '3' BOX_3_CHAPTER_INDICATOR,
       '' BOX_3A_EXEMPTION_CODE,
       30 BOX_3B_TAX_RATE,
       '15' BOX_4A_EXEMPTION_CODE,
       0 BOX_4B_TAX_RATE,
       '' BOX_5_WITHHOLDING_ALLOWANCE,
       '' BOX_6_NET_INCOME,
       t.Amount AS BOX_7A_FEDERAL_TAX_WITHHELD,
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
       UPPER(emp.Payee) BOX_13A_RECIPIENT_NAME,
       UPPER(addr.Country) BOX_13B_RECIPIENT_COUNTRY_CODE,
       UPPER(CONCAT(addr.Addr_Line_1, IIF(eor.Addr_Line_2 IS NULL, '', ' '), ISNULL(eor.Addr_Line_2, ''))) BOX_13C_RECIPIENT_ADDRESS,
       UPPER(addr.City) BOX_13D_RECIPIENT_CITY,
       UPPER(addr.State) BOX_13D_RECIPIENT_State_Or_Province,
       UPPER(addr.Zip) BOX_13D_ZIP_OR_FOREIGN_POSTAL_CODE,
       UPPER(addr.Country) BOX_13D_RECIPIENT_COUNTRY,
       emp.ssn BOX_13E_RECIPIENT_US_TIN,
       IIF(emp.Employee_Type_Id = 2, '15', '16') AS BOX_13F_RECIPIENT_CH3_STATUS_CODE,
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
FROM #employee_gross emp
    JOIN #taxes t
        ON t.Eor_Employee_Id = emp.Eor_Employee_Id
    JOIN CapsPay.Eo_Eor_Employee_Address addr
        ON addr.Eor_Employee_Id = emp.Eor_Employee_Id
           AND addr.Eor_Employee_Address_Id = emp.Eor_Employee_Address_Res_Id
    JOIN CapsPay.Aa_Eor eor
        ON eor.Eor_Id = @eor
    LEFT JOIN #fake f
        ON f.Eor_Employee_Id = emp.Eor_Employee_Id
WHERE IIF(f.Eor_Employee_Id IS NOT NULL AND t.Amount = 0, 0, 1) = 1 --cpy-3562 remove fake ssn logic
      AND emp.Eor_Loan_Out_Corp_Id IS NULL
      AND
      (
          emp.Gross != 0
          --AND t.Amount != 0
      )
UNION ALL
SELECT CONCAT(IIF(@eor = 1, '00001', '00003'), '-2025-', FORMAT(ROW_NUMBER() OVER (ORDER BY emp.Payee), '0000')) UNIQUE_FORM_IDENTIFIER,
       'N' AMENDED,
       '' AMENDMENT_NO,
       @pay_year TAX_YEAR,
       '23' BOX_1_INCOME_CODE,
       emp.Gross BOX_2_GROSS_INCOME,
       '3' BOX_3_CHAPTER_INDICATOR,
       '' BOX_3A_EXEMPTION_CODE,
       30 BOX_3B_TAX_RATE,
       '15' BOX_4A_EXEMPTION_CODE,
       0 BOX_4B_TAX_RATE,
       '' BOX_5_WITHHOLDING_ALLOWANCE,
       '' BOX_6_NET_INCOME,
       t.Amount AS BOX_7A_FEDERAL_TAX_WITHHELD,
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
       UPPER(emp.Payee) BOX_13A_RECIPIENT_NAME,
       UPPER(loc.Country) BOX_13B_RECIPIENT_COUNTRY_CODE,
       UPPER(CONCAT(loc.Addr_Line_1, IIF(loc.Addr_Line_2 IS NULL, '', ' '), ISNULL(loc.Addr_Line_2, ''))) BOX_13C_RECIPIENT_ADDRESS,
       UPPER(loc.City) BOX_13D_RECIPIENT_CITY,
       UPPER(loc.State) BOX_13D_RECIPIENT_State_Or_Province,
       UPPER(loc.Zip) BOX_13D_ZIP_OR_FOREIGN_POSTAL_CODE,
       UPPER(loc.Country) BOX_13D_RECIPIENT_COUNTRY,
       loc.Fed_Id BOX_13E_RECIPIENT_US_TIN,
       IIF(emp.Employee_Type_Id = 2, '15', '16') AS BOX_13F_RECIPIENT_CH3_STATUS_CODE,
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
FROM #employee_gross emp
    JOIN
    (
        SELECT Eor_Loan_Out_Corp_Id,
               SUM(Amount) AS Amount
        FROM #taxes
        GROUP BY Eor_Loan_Out_Corp_Id
    ) t
        ON t.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
    JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc
        ON loc.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
           AND loc.Is_Deleted = 0
    JOIN CapsPay.Aa_Eor eor
        ON eor.Eor_Id = @eor
    LEFT JOIN #fake f
        ON f.Eor_Employee_Id = emp.Eor_Employee_Id
WHERE IIF(f.Eor_Employee_Id IS NOT NULL AND t.Amount = 0, 0, 1) = 1 --cpy-3562 remove fake ssn logic
      AND t.Eor_Loan_Out_Corp_Id IS NOT NULL
      AND
      (
          emp.Gross != 0
          --AND t.Amount != 0
      );