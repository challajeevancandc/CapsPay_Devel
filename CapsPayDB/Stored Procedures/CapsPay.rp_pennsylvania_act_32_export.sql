SET QUOTED_IDENTIFIER ON;;

GO

SET ANSI_NULLS ON;

GO

CREATE PROCEDURE [CapsPay].[rp_pennsylvania_act_32_export] @P_Year_Month VARCHAR(10),
                                                          @P_Rpt_Fmt    VARCHAR(50),
                                                          @P_User_Id    INTEGER,
                                                          @P_Eor_Id     SMALLINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @Swgv_Field_Delimiter VARCHAR(8000);
      DECLARE @Swgv_User_Name VARCHAR(500);

      ----------------------------------------------------------------------------------------------------
      -- Temp tables   
      IF OBJECT_ID('tempdb..#tmp_pay_sheet') IS NOT NULL
        DROP TABLE #tmp_pay_sheet;

      IF OBJECT_ID('tempdb..#tmp_taxes') IS NOT NULL
        DROP TABLE #tmp_taxes;

      IF OBJECT_ID('tempdb..#tmp_earnings') IS NOT NULL
        DROP TABLE #tmp_earnings;

      IF OBJECT_ID('tempdb..#tmp_employer') IS NOT NULL
        DROP TABLE #tmp_employer;

      IF OBJECT_ID('tempdb..#tmp_employee') IS NOT NULL
        DROP TABLE #tmp_employee;

      IF OBJECT_ID('tempdb..#tmp_employee_totals') IS NOT NULL
        DROP TABLE #tmp_employee_totals;

      IF OBJECT_ID('tempdb..#tmp_export') IS NOT NULL
        DROP TABLE #tmp_export;

      ----------------------------------------------------------------------------------------------------
      IF UPPER(@P_Rpt_Fmt) = 'CSV'
        SET @Swgv_Field_Delimiter = '|';
      ELSE
        SET @Swgv_Field_Delimiter = '|';

      SET @Swgv_User_Name = (SELECT ISNULL(first_name, '') + ' '
                                    + ISNULL(first_name, '')
                             FROM   Capspay.Sys_Security_User
                             WHERE  is_deleted = 0
                                    AND security_user_id = @P_User_Id);

      CREATE TABLE #tmp_export
        (
           rec_id       BIGINT IDENTITY NOT NULL,
           record_order INT,
           data_record  VARCHAR(1000),
           PRIMARY KEY ( rec_id )
        );

      CREATE TABLE #tmp_employee
        (
           idpay_sheet       BIGINT,
           employee_ssn      VARCHAR(10),
           employee_name     VARCHAR(100),
           employee_address  VARCHAR(100),
           employee_city     VARCHAR(50),
           employee_state    VARCHAR(2),
           employee_zip      VARCHAR(10),
           tax_year          VARCHAR(4),
           tax_month         VARCHAR(2),
           employee_wages    DECIMAL(18, 2),
           employee_taxes    DECIMAL(18, 2),
           employee_psd_code VARCHAR(6)
        );

      CREATE TABLE #tmp_employee_totals
        (
           employee_ssn      VARCHAR(10),
           employee_name     VARCHAR(100),
           employee_address  VARCHAR(100),
           employee_city     VARCHAR(50),
           employee_state    VARCHAR(2),
           employee_zip      VARCHAR(10),
           tax_year          VARCHAR(4),
           tax_month         VARCHAR(2),
           employee_wages    DECIMAL(18, 2),
           employee_taxes    DECIMAL(18, 2),
           employee_psd_code VARCHAR(6)
        );

      CREATE TABLE #tmp_pay_sheet
        (
           idpay_sheet    BIGINT,
           ideor_employee BIGINT,
           tax_year       VARCHAR(4),
           tax_month      VARCHAR(2)
        );

      CREATE TABLE #tmp_taxes
        (
           idpay_sheet       BIGINT,
           employee_taxes    DECIMAL(18, 2),
           employee_psd_code VARCHAR(6)
        );

      CREATE TABLE #tmp_earnings
        (
           idpay_sheet    BIGINT,
           employee_wages DECIMAL(18, 2)
        );

      CREATE TABLE #tmp_employer
        (
           tax_year          VARCHAR(4),
           tax_month         VARCHAR(2),
           employer_fed_id   VARCHAR(10),
           employer_name     VARCHAR(45),
           employer_address  VARCHAR(100),
           employer_city     VARCHAR(45),
           employer_state    VARCHAR(15),
           employer_zip      VARCHAR(10),
           employer_psd_code VARCHAR(50)
        );

      INSERT INTO #tmp_employer
                  (tax_year,
                   tax_month,
                   employer_fed_id,
                   employer_name,
                   employer_address,
                   employer_city,
                   employer_state,
                   employer_zip,
                   employer_psd_code)
      SELECT SUBSTRING(@P_Year_Month, 3, 2) AS tax_year,
             SUBSTRING(@P_Year_Month, 5, 2) AS tax_month,
             REPLACE(fed_id, '-', '') AS employer_fed_id,
             corp_name AS employer_name,
             CONCAT(addr_line_1, ' ', addr_line_2) AS employer_address,
             city AS employer_city,
             state AS employer_state,
             LEFT(zip, 5) AS employer_zip,
             NULL employer_psd_code
      FROM   Capspay.Aa_Eor
      WHERE  Aa_Eor.is_deleted = 0
             AND Aa_Eor.eor_id = @P_Eor_Id;

      INSERT INTO #tmp_pay_sheet
                  (idpay_sheet,
                   ideor_employee,
                   tax_year,
                   tax_month)
      SELECT     pps.pay_sheet_id,
                 pps.eor_employee_id,
                 pps.pay_year,
                 RIGHT(pps.pay_year_month, 2) AS tax_month
      FROM       Capspay.Ps_Pay_Sheet pps
      INNER JOIN Capspay.Pr_Invoice_Group invg ON invg.invoice_group_id = pps.invoice_group_id
                                                  AND invg.is_deleted = 0
                                                  AND pps.is_deleted = 0
      WHERE      invg.eor_id = @P_Eor_Id
                 AND pps.pay_year = SUBSTRING(@P_Year_Month, 1, 4)
                 AND SUBSTRING(CAST(pps.pay_year_month AS VARCHAR), 5, 2) = SUBSTRING(@P_Year_Month, 5, 2)
      GROUP      BY
        pps.pay_sheet_id,
        pps.eor_employee_id,
        pps.pay_year,
        RIGHT(pps.pay_year_month, 2);

      INSERT INTO #tmp_taxes
                  (idpay_sheet,
                   employee_taxes,
                   employee_psd_code)
      SELECT     tch.pay_sheet_id,
                 SUM(eor_tax.amount) AS employee_taxes,
                 RIGHT(tax.tax_type, 6) AS employee_psd_code
      FROM       Capspay.Ps_Eor_Tax eor_tax
      INNER JOIN Capspay.Pr_Tax_Type tax ON tax.tax_type_id = eor_tax.tax_type_id
                                            AND tax.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = eor_tax.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN #tmp_pay_sheet ON #tmp_Pay_Sheet.idpay_sheet = tch.pay_sheet_id
      WHERE      tax.state = 'PA'
                 AND tax.tax_type LIKE '%eit%'
                 AND eor_tax.is_deleted = 0
      GROUP      BY
        tch.pay_sheet_id,
        RIGHT(tax.tax_type, 6);

      INSERT INTO #tmp_earnings
                  (idpay_sheet,
                   employee_wages)
      SELECT gross.pay_sheet_id,
             SUM(gross.employee_wages)
      FROM   (SELECT     tch.pay_sheet_id,
                         SUM(tcg.g_gross) AS employee_wages
              FROM       CapsPay.vw_tc_timecard_gross tcg
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                           AND tch.is_deleted = 0
                                                           AND tcg.is_deleted = 0
              INNER JOIN #tmp_pay_sheet ON #tmp_Pay_Sheet.idpay_sheet = tch.pay_sheet_id
              GROUP      BY
                tch.pay_sheet_id
              UNION ALL
              SELECT     tch.pay_sheet_id,
                         SUM(tce.expense_amount) AS employee_wages
              FROM       CapsPay.vw_tc_expense tce
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tce.timecard_header_id
                                                           AND tch.is_deleted = 0
                                                           AND tce.is_deleted = 0
              INNER JOIN #tmp_pay_sheet ON #tmp_Pay_Sheet.idpay_sheet = tch.pay_sheet_id
              GROUP      BY
                tch.pay_sheet_id
              UNION ALL
              SELECT     tch.pay_sheet_id,
                         SUM(tco.other_pay_total_gross) AS employee_wages
              FROM       CapsPay.vw_Tc_Other_Pay tco
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tco.timecard_header_id
                                                           AND tch.is_deleted = 0
                                                           AND tco.is_deleted = 0
              INNER JOIN #tmp_pay_sheet ON #tmp_Pay_Sheet.idpay_sheet = tch.pay_sheet_id
              GROUP      BY
                tch.pay_sheet_id) AS gross
      GROUP  BY
        gross.pay_sheet_id;

      INSERT INTO #tmp_employee
                  (idpay_sheet,
                   employee_ssn,
                   employee_name,
                   employee_address,
                   employee_city,
                   employee_state,
                   employee_zip,
                   tax_year,
                   tax_month,
                   employee_wages,
                   employee_taxes,
                   employee_psd_code)
      SELECT     tmp_ps.idpay_sheet,
                 emp_master.ssn AS employee_ssn,
                 CONCAT(emp_master.first_name, ' ', emp_master.middle_initial, ' ', emp_master.last_name) AS employee_name,
                 CONCAT(emp_addr.addr_line_1, ' ', emp_addr.addr_line_2) AS employee_address,
                 emp_addr.city AS employee_city,
                 emp_addr.state AS employee_state,
                 emp_addr.zip AS employee_zip,
                 RIGHT(tmp_ps.tax_year, 2) AS tax_year,
                 tmp_ps.tax_month,
                 tmp_erns.employee_wages,
                 tmp_tax.employee_taxes,
                 tmp_tax.employee_psd_code
      FROM       #tmp_pay_sheet tmp_ps
      INNER JOIN #tmp_earnings tmp_erns ON tmp_erns.idpay_sheet = tmp_ps.idpay_sheet
      INNER JOIN #tmp_taxes tmp_tax ON tmp_tax.idpay_sheet = tmp_ps.idpay_sheet
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tmp_ps.ideor_employee
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_master.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address emp_addr ON emp_addr.eor_employee_id = emp.eor_employee_id
      WHERE      (emp_addr.eor_employee_id IS NULL
                   OR EXISTS (SELECT 1
                              FROM   Capspay.Eo_Eor_Employee_Address emp_address
                              WHERE  emp_address.is_deleted = 0
                                     AND emp_address.addr_type = 'P'
                                     AND emp_address.eor_employee_id = emp_addr.eor_employee_id
                                     AND emp_address.effective_date <= GETDATE()
                              HAVING
                               MAX(emp_address.effective_date) = emp_addr.effective_date));

      INSERT INTO #tmp_employee_totals
                  (employee_ssn,
                   employee_name,
                   employee_address,
                   employee_city,
                   employee_state,
                   employee_zip,
                   tax_year,
                   tax_month,
                   employee_wages,
                   employee_taxes,
                   employee_psd_code)
      SELECT employee_ssn,
             employee_name,
             employee_address,
             employee_city,
             employee_state,
             employee_zip,
             tax_year,
             tax_month,
             SUM(employee_wages) AS employee_wages,
             SUM(employee_taxes) AS employee_taxes,
             employee_psd_code
      FROM   #tmp_employee
      GROUP  BY
        employee_ssn,
        employee_name,
        employee_address,
        employee_city,
        employee_state,
        employee_zip,
        tax_year,
        tax_month,
        employee_psd_code;

      INSERT #tmp_export
             (record_order,
              data_record)
      SELECT 1 AS record_order,
             REPLACE(REPLACE('E' + @Swgv_Field_Delimiter
                             + ISNULL(tax_year, '') + @Swgv_Field_Delimiter
                             + ISNULL(tax_month, '')
                             + @Swgv_Field_Delimiter
                             + ISNULL(employer_fed_id, '')
                             + @Swgv_Field_Delimiter
                             + ISNULL(employer_name, '')
                             + @Swgv_Field_Delimiter
                             + ISNULL(employer_address, '')
                             + @Swgv_Field_Delimiter
                             + ISNULL(employer_city, '')
                             + @Swgv_Field_Delimiter
                             + ISNULL(employer_state, '')
                             + @Swgv_Field_Delimiter
                             + ISNULL(employer_zip, '')
                             + @Swgv_Field_Delimiter
                             + ISNULL(employer_psd_code, ''), ',', ''), '  ', ' ')
      FROM   #tmp_employer;

      INSERT #tmp_export
             (record_order,
              data_record)
      SELECT 2 AS record_order,
             ISNULL(employee_ssn, '')
             + @Swgv_Field_Delimiter
             + ISNULL(employee_name, '')
             + @Swgv_Field_Delimiter
             + ISNULL(employee_address, '')
             + @Swgv_Field_Delimiter
             + ISNULL(employee_city, '')
             + @Swgv_Field_Delimiter
             + ISNULL(employee_state, '')
             + @Swgv_Field_Delimiter
             + ISNULL(employee_zip, '')
             + @Swgv_Field_Delimiter + ISNULL(tax_year, '')
             + @Swgv_Field_Delimiter
             + ISNULL(tax_month, '')
             + @Swgv_Field_Delimiter
             + ISNULL(CAST(employee_wages AS VARCHAR(30)), '0')
             + @Swgv_Field_Delimiter
             + ISNULL(CAST(employee_taxes AS VARCHAR(30)), '0')
             + @Swgv_Field_Delimiter
             + ISNULL(employee_psd_code, '')
      FROM   #tmp_employee_totals
      ORDER  BY
        employee_ssn;

      SELECT REPLACE(data_record, '|', ',') AS data_record
      FROM   #tmp_export
      ORDER  BY
        record_order,
        rec_id;

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables   
      IF OBJECT_ID('tempdb..#tmp_pay_sheet') IS NOT NULL
        DROP TABLE #tmp_pay_sheet;

      IF OBJECT_ID('tempdb..#tmp_taxes') IS NOT NULL
        DROP TABLE #tmp_taxes;

      IF OBJECT_ID('tempdb..#tmp_earnings') IS NOT NULL
        DROP TABLE #tmp_earnings;

      IF OBJECT_ID('tempdb..#tmp_employer') IS NOT NULL
        DROP TABLE #tmp_employer;

      IF OBJECT_ID('tempdb..#tmp_employee') IS NOT NULL
        DROP TABLE #tmp_employee;

      IF OBJECT_ID('tempdb..#tmp_employee_totals') IS NOT NULL
        DROP TABLE #tmp_employee_totals;

      IF OBJECT_ID('tempdb..#tmp_export') IS NOT NULL
        DROP TABLE #tmp_export;
  ----------------------------------------------------------------------------------------------------
  END;

GO 
