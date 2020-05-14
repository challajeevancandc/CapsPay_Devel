CREATE PROCEDURE [CapsPay].[rp_qtd_tax_withholding] @P_Corp            TINYINT,
                                                   @P_Tax_State       VARCHAR(50),
                                                   @P_Client_Id       VARCHAR(Max),
                                                   @P_Project_Id      VARCHAR(Max),
                                                   @P_Ssn_From        VARCHAR(10),
                                                   @P_Ssn_To          VARCHAR(10),
                                                   @P_Quarter         CHAR(1),
                                                   @P_Year            CHAR(4),
                                                   @P_Check_Date_From DATE,
                                                   @P_Check_Date_To   DATE,
                                                   @P_Radio_Button    VARCHAR(50),-- Include 0 gross records?
                                                   @P_Aggregate_By    VARCHAR(50),-- Check, Employee with Check, Employee, State, Corp
                                                   @P_Order_By        VARCHAR(50),-- Name, SSN
                                                   @P_Show_Adjustment SMALLINT,-- 0 - exclude, 1 - include (default), 2 - adjustments only
                                                   @P_Print_Params    SMALLINT,
                                                   @P_Eor_Id          TINYINT,
                                                   @P_User_Id         INT
AS
   BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Pay_Period_Q VARCHAR(8000)
      DECLARE @V_Is_Include_Zero_Gross VARCHAR(8000)
      DECLARE @V_Param_Str VARCHAR(8000)
      DECLARE @V_User_Name VARCHAR(8000)
      DECLARE @V_Report_Title VARCHAR(8000)
      DECLARE @Sql NVARCHAR(Max);

      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from CR, not Application
        BEGIN
            SET @P_Corp = '1'
            SET @P_Tax_State = NULL
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Ssn_From = NULL
            SET @P_Ssn_To = NULL
            SET @P_Quarter = NULL
            SET @P_Year = '2013'
            SET @P_Check_Date_From = NULL
            SET @P_Check_Date_To = NULL
            SET @P_Aggregate_By = 'Employee'
            SET @P_Show_Adjustment = 1 -- 0 - exclude, 1 - include (default), 2 - adjustments only
            SET @P_User_Id = 8
        END

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      --  -----------------------------------
      --  check for valid parameters
      --  -----------------------------------
      --  if year is null, set to current year
      IF @P_Year IS NULL
        SET @P_Year = YEAR(GETDATE())

      --  if dates entered, set year and don't allow cross year
      IF @P_Check_Date_From IS NOT NULL
        SET @P_Year = YEAR(@P_Check_Date_From)

      --  check quarter and year
      IF @P_Quarter = '5'
        SET @P_Quarter = NULL

      SET @V_Pay_Period_Q = NULL

      IF isnull(CONVERT(VARCHAR, @P_Quarter), '') != ''
        SET @V_Pay_Period_Q = concat(CAST(@P_Year AS CHAR(4)), CapsPay.lpad(CAST(@P_Quarter AS CHAR(2)), 2, '0'))

      -- +RIGHT(REPLICATE('0', 2) + LEFT(CAST(@P_Quarter  AS  CHAR(2)), 2), 2) )
      SET @V_Is_Include_Zero_Gross = 1

      IF isnull(@P_Radio_Button, 'Yes') = 'No'
        SET @V_Is_Include_Zero_Gross = 0

      IF @P_Aggregate_By IS NULL
        SET @P_Aggregate_By = 'Employee'

      IF @P_Show_Adjustment IS NULL
        SET @P_Show_Adjustment = 1 -- include
      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @V_Param_Str = ''

      IF @P_Corp IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Corp: ', (SELECT corp_name
                                                           FROM   Capspay.Aa_Eor
                                                           WHERE  eor_id = @P_Corp), ';    ')

      IF @P_Tax_State IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'State: ', @P_Tax_State, ';    ')

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Client : ', (SELECT STUFF((SELECT DISTINCT
                                                                                       concat(';', client_name)
                                                                                FROM   Capspay.Cl_Client icl
                                                                                JOIN   #tmp_client_id ON #tmp_Client_Id.client_id = icl.client_id
                                                                                ORDER  BY
                                                                                 concat(';', client_name)
                                                                                FOR Xml Path ('')), 1, 1, '') AS Client_name), ';    ')
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Project : ', (SELECT DISTINCT
                                                                          STUFF((SELECT DISTINCT
                                                                                        concat(';', icl.proj_name)
                                                                                 FROM   Capspay.Cl_Project icl
                                                                                 JOIN   #tmp_project_id ON #tmp_Project_Id.project_id = icl.project_id
                                                                                 ORDER  BY
                                                                                  concat(';', icl.proj_name)
                                                                                 FOR Xml Path ('')), 1, 1, '') AS Proj_Name), ';    ')
        END

      IF @P_Ssn_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'SSN: ', @P_Ssn_From)

            IF @P_Ssn_To IS NOT NULL
               AND @P_Ssn_To != @P_Ssn_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Ssn_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      SET @V_Param_Str = concat(@V_Param_Str, 'Quarter: ', CASE
                                                             WHEN @P_Quarter IS NULL THEN
                                                               'Full Year'
                                                             ELSE
                                                               @P_Quarter
                                                           END, ';    ')

      IF @P_Year IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Year: ', @P_Year, ';    ')

      IF @P_Radio_Button IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Include 0 Gross?: ', @P_Radio_Button, ';    ')

      IF @P_Aggregate_By IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      IF @P_Order_By IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Order By: ', @P_Order_By, ';    ')

      IF @P_Show_Adjustment IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Adjustments: ', (CASE @P_Show_Adjustment
                                                                    WHEN 0 THEN
                                                                      'Exclude'
                                                                    WHEN 1 THEN
                                                                      'Include'
                                                                    WHEN 2 THEN
                                                                      'Adjustments only'
                                                                  END), ';    ')

      --
      --  Variables
      --
      SET @V_User_Name = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  usr.security_user_id = @P_User_Id)
      SET @V_Report_Title = 'QTD/YTD Tax Withholding'

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpKeysPS') IS NOT NULL
        DROP TABLE #tmpkeysps

      IF OBJECT_ID('tempdb..#tmpTax') IS NOT NULL
        DROP TABLE #tmptax

      IF OBJECT_ID('tempdb..#tmpTaxSum') IS NOT NULL
        DROP TABLE #tmptaxsum

      IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL
        DROP TABLE #tmpresult

      IF OBJECT_ID('tempdb..#tmpTotals') IS NOT NULL
        DROP TABLE #tmptotals

      IF OBJECT_ID('tempdb..#tmpDetail') IS NOT NULL
        DROP TABLE #tmpdetail

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmptax
        (
           idtable         BIGINT IDENTITY,
           idinvoice_group BIGINT,
           ideor_employee  BIGINT,
           idpay_sheet     BIGINT,
           is_negative     SMALLINT,
           tx_type         VARCHAR(20),
           tx_state        VARCHAR(50),
           tx_code         VARCHAR(100),
           is_employee_tax SMALLINT,
           tx_code_sort    SMALLINT,
           tx_taxable      DECIMAL(20, 2),
           tx_gross        DECIMAL(20, 2),
           tx_amount       DECIMAL(20, 2),
		   is_tax_relief   BIT NULL,
           rownum          SMALLINT,
           PRIMARY KEY(idtable)
        )

      CREATE INDEX Ix_idinvoice_group
        ON #tmptax(idinvoice_group)

      CREATE INDEX Ix_idpay_sheet
        ON #tmptax(idpay_sheet)

      --  -----------------------------------
      --  Grab all the keys
      --  -----------------------------------
      SELECT     inv.invoice_group_id AS idInvoice_group,
                 ps.eor_employee_id AS ideor_employee,
                 ps.pay_sheet_id AS idpay_sheet,
                 (SELECT SUM(isnull(pay_amount, 0))
                  FROM   (--Gross
                         SELECT          tcg.g_gross AS pay_amount,
                                         ps.pay_sheet_id
                         FROM            Capspay.Tc_Timecard_Header tch
                         INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                        AND tcd.is_deleted = 0
                         INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                          AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                          AND tcg.is_deleted = 0
                         LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                    AND ps.is_deleted = 0
                         WHERE           tch.is_deleted = 0
                         UNION ALL
                         --Hour card expenses with no timecard day
                         SELECT          tcg.g_gross AS pay_amount,
                                         ps.pay_sheet_id
                         FROM            Capspay.Tc_Timecard_Header tch
                         INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                          AND tcg.is_deleted = 0
                         LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                    AND ps.is_deleted = 0
                         WHERE           tch.is_deleted = 0
                                         AND tcg.timecard_day_id IS NULL
                         --Expenses
                         UNION ALL
                         SELECT          tce.expense_amount AS pay_amount,
                                         ps.pay_sheet_id
                         FROM            Capspay.Tc_Timecard_Header tch
                         INNER JOIN      Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                                   AND tce.is_deleted = 0
                         LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                    AND ps.is_deleted = 0
                         WHERE           tch.is_deleted = 0
                                         AND isnull(tch.timecard_type_id, 0) != 5
                          --Other Pay
                          UNION ALL
                          SELECT          tco.other_pay_total_gross AS pay_amount,
                                          ps.pay_sheet_id
                          FROM            Capspay.Tc_Timecard_Header tch
                          INNER JOIN      Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                                      AND tco.is_deleted = 0
                          LEFT OUTER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                     AND ps.is_deleted = 0
                          WHERE           tch.is_deleted = 0
                                          AND isnull(tch.timecard_type_id, 0) != 5) pcGross
                  WHERE  pcGross.pay_sheet_id = ps.pay_sheet_id) AS total_gross,
                 iif(tcha.is_void_check > tcha.is_negative_adjustment, isnull(tcha.is_void_check, 0), isnull(tcha.is_negative_adjustment, 0)) AS is_negative,
				 ISNULL(eor_tax.Is_Tax_Relief, 0) AS Is_Tax_Relief
      INTO       #tmpkeys
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Cl_Client cli ON ig.client_id = cli.client_id
                                          AND cli.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON ig.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.invoice_group_id = ig.invoice_group_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
      INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                  AND tcg.is_deleted = 0
      INNER JOIN Capspay.Ps_Eor_Tax eor_tax ON tcg.timecard_header_id = eor_tax.timecard_header_id
                                               AND eor_tax.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON ps.eor_employee_id = eor_emp.eor_employee_id
                                                    AND eor_emp.is_direct_deposit = 0
      WHERE      ig.eor_id = isnull(@P_Corp, ig.eor_id)
                 AND (@P_Client_Id IS NULL
                       OR (cli.client_id IN (SELECT *
                                             FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT *
                                               FROM   #tmp_project_id)))
                 AND (@P_Ssn_From IS NULL
                       OR (ps.ssn >= @P_Ssn_From
                           AND ps.ssn <= @P_Ssn_To))
                 AND eor_tax.state = isnull(@P_Tax_State, eor_tax.state)
                 AND (@P_Check_Date_From IS NULL
                       OR (ps.pay_date >= @P_Check_Date_From
                           AND ps.pay_date <= @P_Check_Date_To))
                 AND (@V_Pay_Period_Q IS NULL
                       OR (concat(CAST(LEFT(eor_tax.pay_year_month, 4) AS CHAR(4)), Capspay.lpad(CAST(FLOOR(((RIGHT(eor_tax.pay_year_month, 2) - 1) / 3) + 1) AS CHAR(2)), 2, '0')) = @V_Pay_Period_Q))
                 AND LEFT(eor_tax.pay_year_month, 4) = @P_Year
                 AND ig.is_sent_to_accounting = 1
                 AND ((@P_Show_Adjustment = 0
                       AND pb.batch_type != 'Adjustment') -- exclude adjustments 
                       OR (@P_Show_Adjustment = 2
                           AND pb.batch_type = 'Adjustment') -- adjustments only
                       OR (@P_Show_Adjustment = 1)-- include (default)
                     )
                 AND ig.is_deleted = 0
      GROUP      BY
        ps.pay_sheet_id,
        iif(tcha.is_void_check > tcha.is_negative_adjustment, isnull(tcha.is_void_check, 0), isnull(tcha.is_negative_adjustment, 0)),
        inv.invoice_group_id,
        ps.eor_employee_id,
		ISNULL(eor_tax.Is_Tax_Relief, 0)

      CREATE INDEX Ix_tmpkeys_idpay_sheet
        ON #tmpkeys(idpay_sheet)

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --  remove 0 gross records, if flagged
      IF @V_Is_Include_Zero_Gross = 0
        DELETE FROM #tmpkeys
        WHERE  total_gross = 0

      SELECT idinvoice_group,
             ideor_employee,
             idpay_sheet,
             total_gross
      INTO   #tmpkeysps
      FROM   #tmpkeys
      GROUP  BY
        idpay_sheet,
        idinvoice_group,
        ideor_employee,
        total_gross

      CREATE INDEX Ix_tmpkeysps_idpay_sheet
        ON #tmpkeysps(idpay_sheet)

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --  -----------------------------------
      --  EOR Fed taxes (EE and ER)
      --  -----------------------------------
      INSERT INTO #tmptax
                  (idinvoice_group,
                   ideor_employee,
                   idpay_sheet,
                   is_negative,
                   tx_type,
                   tx_state,
                   tx_code,
                   is_employee_tax,
                   tx_code_sort,
                   tx_taxable,
                   tx_gross,
                   tx_amount,
				   is_tax_relief)
      SELECT     MAX(#tmpkeysps.idinvoice_group) AS idInvoice_group,
                 MAX(#tmpkeysps.ideor_employee) AS ideor_employee,
                 #tmpkeysps.idpay_sheet,
                 iif(tcha.is_void_check > tcha.is_negative_adjustment, isnull(tcha.is_void_check, 0), isnull(tcha.is_negative_adjustment, 0)) AS is_negative,
                 '01-fed' AS tx_type,
                 '' AS tx_state,
                 CASE
                   WHEN isnull(MAX(taxType.tax_type), '') LIKE '%FIT%' THEN
                     'FWT'
                   WHEN isnull(MAX(taxType.tax_type), '') LIKE '%-FICA%' THEN
                     'EE_FICA'
                   WHEN isnull(MAX(taxType.tax_type), '') LIKE '%-MEDI-%' THEN
                     'EE_MEDI'
                   WHEN isnull(MAX(taxType.tax_type), '') LIKE '%-MEDI2%' THEN
                     'EE_MEDI2'
                   WHEN isnull(MAX(taxType.tax_type), '') LIKE '%-ER_FICA%' THEN
                     'ER_FICA'
                   WHEN isnull(MAX(taxType.tax_type), '') LIKE '%-ER_MEDI%' THEN
                     'ER_MEDI'
                   WHEN isnull(MAX(taxType.tax_type), '') LIKE '%-ER_FUTA%' THEN
                     'ER_FUTA'
                   ELSE
                     'OTHER'
                 END AS tx_code,
                 eor_tax.is_employee_tax,
                 CASE
                   WHEN isnull(MAX(taxType.tax_type), '') LIKE '%FICA%' THEN
                     1
                   WHEN isnull(MAX(taxType.tax_type), '') LIKE '%MEDI-%' THEN
                     2
                   WHEN isnull(MAX(taxType.tax_type), '') LIKE '%FIT%' THEN
                     3
                   WHEN isnull(MAX(taxType.tax_type), '') LIKE '%FUTA%' THEN
                     3
                   WHEN isnull(MAX(taxType.tax_type), '') LIKE '%MEDI2%' THEN
                     4
                   ELSE
                     1
                 END AS tx_code_sort,
                 SUM(CASE
                       WHEN isnull(taxType.tax_type, '') LIKE '%-ER_FUTA-SUP%' THEN
                         0
                       ELSE
                         isnull(eor_tax.amount_calculated_on, 0)
                     END) AS tx_taxable,
                 (CASE
                    WHEN isnull(MIN(taxType.tax_type), '') LIKE '%-ER_FUTA-SUP%' THEN
                      0
                    ELSE
                      isnull(MAX(#tmpkeysps.total_gross), 0)
                  END) AS tx_gross,
                 --    SUM(IF(IFNULL(taxType.tax_type,'') LIKE '---ER_FUTA-SUP--',0,IFNULL(eor_tax.taxable,0)) AS tx_gross,     
                 SUM(isnull(eor_tax.amount, 0)) AS tx_amount,
				 ISNULL(eor_tax.Is_Tax_Relief, 0) AS is_tax_relief
      FROM       #tmpkeysps
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = #tmpkeysps.idpay_sheet
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
      INNER JOIN Capspay.Ps_Eor_Tax eor_tax ON tch.timecard_header_id = eor_tax.timecard_header_id
                                               AND 0 = eor_tax.is_deleted
      INNER JOIN Capspay.Pr_Tax_Type taxType ON eor_tax.tax_type_id = taxType.tax_type_id
                                                AND taxType.is_fed = 1
                                                AND 0 = taxType.is_deleted
      GROUP      BY
        #tmpkeysps.idpay_sheet,
        iif(tcha.is_void_check > tcha.is_negative_adjustment, isnull(tcha.is_void_check, 0), isnull(tcha.is_negative_adjustment, 0)),
        CASE
          WHEN isnull(taxType.tax_type, '') LIKE '%FIT%' THEN
            'FWT'
          WHEN isnull(taxType.tax_type, '') LIKE '%-FICA%' THEN
            'EE_FICA'
          WHEN isnull(taxType.tax_type, '') LIKE '%-MEDI-%' THEN
            'EE_MEDI'
          WHEN isnull(taxType.tax_type, '') LIKE '%-MEDI2%' THEN
            'EE_MEDI2'
          WHEN isnull(taxType.tax_type, '') LIKE '%-ER_FICA%' THEN
            'ER_FICA'
          WHEN isnull(taxType.tax_type, '') LIKE '%-ER_MEDI%' THEN
            'ER_MEDI'
          WHEN isnull(taxType.tax_type, '') LIKE '%-ER_FUTA%' THEN
            'ER_FUTA'
          ELSE
            'OTHER'
        END,
        #tmpkeysps.idinvoice_group,
        #tmpkeysps.ideor_employee,
        eor_tax.is_employee_tax,
		ISNULL(eor_tax.Is_Tax_Relief, 0)

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --  -----------------------------------
      --  EOR State taxes (EE and ER)
      --  -----------------------------------
      INSERT INTO #tmptax
                  (idinvoice_group,
                   ideor_employee,
                   idpay_sheet,
                   is_negative,
                   tx_type,
                   tx_state,
                   tx_code,
                   is_employee_tax,
                   tx_code_sort,
                   tx_taxable,
                   tx_gross,
                   tx_amount,
				   is_tax_relief
				   )
      SELECT     #tmpkeysps.idinvoice_group,
                 #tmpkeysps.ideor_employee,
                 #tmpkeysps.idpay_sheet,
                 iif(tcha.is_void_check > tcha.is_negative_adjustment, isnull(tcha.is_void_check, 0), isnull(tcha.is_negative_adjustment, 0)) AS is_negative,
                 '02-state' AS tx_type,
                 eor_tax.state AS tx_state,
                 CASE
                   WHEN isnull(MAX(taxType.tax_type), '') LIKE '%-SIT-%' THEN
                     'SWT'
                   WHEN isnull(MAX(taxType.tax_type), '') LIKE '%-SDI-%' THEN
                     'SDI'
                   WHEN isnull(MAX(taxType.tax_type), '') LIKE '%-ER_SUTA-%' THEN
                     'SUTA'
                   ELSE
                     MAX(taxType.description)
                 END AS tx_code,
                 eor_tax.is_employee_tax,
                 CASE
                   WHEN isnull(MAX(taxType.tax_type), '') LIKE '%SIT%' THEN
                     1
                   WHEN isnull(MAX(taxType.tax_type), '') LIKE '%SDI%' THEN
                     2
                   WHEN isnull(MAX(taxType.tax_type), '') LIKE '%SUTA%' THEN
                     1
                   ELSE
                     1
                 END AS tx_code_sort,
                 SUM(isnull(eor_tax.amount_calculated_on, 0)) AS tx_taxable,
                 isnull(MAX(#tmpkeysps.total_gross), 0) AS tx_gross,
                 --  SUM(IFNULL(eor_tax.taxable,0)) AS tx_gross,     
                 SUM(isnull(eor_tax.amount, 0)) AS tx_amount,
				 ISNULL(eor_tax.Is_Tax_Relief, 0) AS is_tax_relief
      FROM       #tmpkeysps
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = #tmpkeysps.idpay_sheet
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
      INNER JOIN Capspay.Ps_Eor_Tax eor_tax ON tch.timecard_header_id = eor_tax.timecard_header_id
                                               AND 0 = eor_tax.is_deleted
      INNER JOIN Capspay.Pr_Tax_Type taxType ON eor_tax.tax_type_id = taxType.tax_type_id
                                                AND taxType.is_state = 1
                                                AND taxType.is_fed = 0
      WHERE      eor_tax.state = isnull(@P_Tax_State, eor_tax.state)
      GROUP      BY
        #tmpkeysps.idpay_sheet,
        iif(tcha.is_void_check > tcha.is_negative_adjustment, isnull(tcha.is_void_check, 0), isnull(tcha.is_negative_adjustment, 0)),
        eor_tax.state,
        CASE
          WHEN isnull(taxType.tax_type, '') LIKE '%-SIT-%' THEN
            'SWT'
          WHEN isnull(taxType.tax_type, '') LIKE '%-SDI-%' THEN
            'SDI'
          WHEN isnull(taxType.tax_type, '') LIKE '%-ER_SUTA-%' THEN
            'SUTA'
          ELSE
            taxType.description
        END,
        #tmpkeysps.idinvoice_group,
        #tmpkeysps.ideor_employee,
        eor_tax.is_employee_tax,
		ISNULL(eor_tax.Is_Tax_Relief, 0)

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --  -----------------------------------
      --  EOR Local taxes (EE and ER)
      --  -----------------------------------
      INSERT INTO #tmptax
                  (idinvoice_group,
                   ideor_employee,
                   idpay_sheet,
                   is_negative,
                   tx_type,
                   tx_state,
                   tx_code,
                   is_employee_tax,
                   tx_code_sort,
                   tx_taxable,
                   tx_gross,
                   tx_amount,
				   is_tax_relief
				   )
      SELECT     MAX(#tmpkeysps.idinvoice_group) AS idInvoice_group,
                 MAX(#tmpkeysps.ideor_employee) AS ideor_employee,
                 #tmpkeysps.idpay_sheet,
                 iif(tcha.is_void_check > tcha.is_negative_adjustment, isnull(tcha.is_void_check, 0), isnull(tcha.is_negative_adjustment, 0)) AS is_negative,
                 '03-local' AS tx_type,
                 eor_tax.state AS tx_state,
                 isnull(taxType.description, '') AS tx_code,
                 eor_tax.is_employee_tax,
                 1 AS tx_code_sort,
                 SUM(isnull(eor_tax.amount_calculated_on, 0)) AS tx_taxable,
                 isnull(MAX(#tmpkeysps.total_gross), 0) AS tx_gross,
                 --    SUM(IFNULL(eor_tax.taxable,0)) AS tx_gross,     
                 SUM(isnull(eor_tax.amount, 0)) AS tx_amount,
				 ISNULL(eor_tax.Is_Tax_Relief, 0) AS is_tax_relief
      FROM       #tmpkeysps
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = #tmpkeysps.idpay_sheet
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
      INNER JOIN Capspay.Ps_Eor_Tax eor_tax ON tch.timecard_header_id = eor_tax.timecard_header_id
                                               AND eor_tax.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type taxType ON eor_tax.tax_type_id = taxType.tax_type_id
                                                AND taxType.is_local = 1
      WHERE      eor_tax.state = isnull(@P_Tax_State, eor_tax.state)
      GROUP      BY
        #tmpkeysps.idpay_sheet,
        iif(tcha.is_void_check > tcha.is_negative_adjustment, isnull(tcha.is_void_check, 0), isnull(tcha.is_negative_adjustment, 0)),
        eor_tax.state,
        isnull(taxType.description, ''),
        is_employee_tax,
		ISNULL(eor_tax.Is_Tax_Relief, 0)

      --  ------------------------------------
      --  aggregate taxes to pay_sheet
      --  ------------------------------------
      SELECT     #tmpkeys.ideor_employee,
                 #tmpkeys.idpay_sheet,
                 #tmpkeys.is_negative,
                 SUM(#tmpkeys.total_gross) AS total_gross,
                 SUM(CASE
                       WHEN tx_code = 'EE_FICA' THEN
                         isnull(tx_gross, 0)
                       ELSE
                         0
                     END) AS FICA_gross,
                 SUM(CASE
                       WHEN tx_code = 'EE_FICA' THEN
                         isnull(tx_taxable, 0)
                       ELSE
                         0
                     END) AS FICA_EE_taxable,
                 SUM(CASE
                       WHEN tx_code = 'EE_FICA' THEN
                         isnull(tx_amount, 0)
                       ELSE
                         0
                     END) AS EE_FICA,
                 SUM(CASE
                       WHEN tx_code = 'ER_FICA' THEN
                         isnull(tx_amount, 0)
                       ELSE
                         0
                     END) AS ER_FICA,
                 SUM(CASE
                       WHEN tx_code = 'EE_MEDI' THEN
                         isnull(tx_gross, 0)
                       ELSE
                         0
                     END) AS MEDI_gross,
                 SUM(CASE
                       WHEN tx_code = 'EE_MEDI' THEN
                         isnull(tx_taxable, 0)
                       ELSE
                         0
                     END) AS MEDI_EE_taxable,
                 SUM(CASE
                       WHEN tx_code = 'EE_MEDI' THEN
                         isnull(tx_amount, 0)
                       ELSE
                         0
                     END) AS EE_MEDI,
                 SUM(CASE
                       WHEN tx_code = 'ER_MEDI' THEN
                         isnull(tx_amount, 0)
                       ELSE
                         0
                     END) AS ER_MEDI,
                 SUM(CASE
                       WHEN tx_code = 'EE_MEDI2' THEN
                         isnull(tx_gross, 0)
                       ELSE
                         0
                     END) AS MEDI2_gross,
                 SUM(CASE
                       WHEN tx_code = 'EE_MEDI2' THEN
                         isnull(tx_taxable, 0)
                       ELSE
                         0
                     END) AS MEDI2_EE_taxable,
                 SUM(CASE
                       WHEN tx_code = 'EE_MEDI2' THEN
                         isnull(tx_amount, 0)
                       ELSE
                         0
                     END) AS EE_MEDI2,
                 SUM(CASE
                       WHEN tx_code = 'FWT' THEN
                         isnull(tx_gross, 0)
                       ELSE
                         0
                     END) AS FWT_gross,
                 SUM(CASE
                       WHEN tx_code = 'FWT' THEN
                         isnull(tx_taxable, 0)
                       ELSE
                         0
                     END) AS FWT_taxable,
                 SUM(CASE
                       WHEN tx_code = 'FWT' THEN
                         isnull(tx_amount, 0)
                       ELSE
                         0
                     END) AS FWT,
                 SUM(CASE
                       WHEN tx_code = 'ER_FUTA' THEN
                         isnull(tx_gross, 0)
                       ELSE
                         0
                     END) AS FUTA_gross,
                 SUM(CASE
                       WHEN tx_code = 'ER_FUTA' THEN
                         isnull(tx_taxable, 0)
                       ELSE
                         0
                     END) AS FUTA_taxable,
                 SUM(CASE
                       WHEN tx_code = 'ER_FUTA' THEN
                         isnull(tx_amount, 0)
                       ELSE
                         0
                     END) AS FUTA,
                 tx_state,
                 SUM(CASE
                       WHEN tx_code = 'SWT' THEN
                         isnull(tx_gross, 0)
                       ELSE
                         0
                     END) AS SWT_gross,
                 SUM(CASE
                       WHEN tx_code = 'SWT' THEN
                         isnull(tx_taxable, 0)
                       ELSE
                         0
                     END) AS SWT_taxable,
                 SUM(CASE
                       WHEN tx_code = 'SWT' THEN
                         isnull(tx_amount, 0)
                       ELSE
                         0
                     END) AS SWT,
                 SUM(CASE
                       WHEN tx_code = 'SDI' THEN
                         isnull(tx_gross, 0)
                       ELSE
                         0
                     END) AS SDI_gross,
                 SUM(CASE
                       WHEN tx_code = 'SDI' THEN
                         isnull(tx_taxable, 0)
                       ELSE
                         0
                     END) AS SDI_taxable,
                 SUM(CASE
                       WHEN tx_code = 'SDI' THEN
                         isnull(tx_amount, 0)
                       ELSE
                         0
                     END) AS SDI,
                 SUM(CASE
                       WHEN tx_code = 'SUTA' THEN
                         isnull(tx_gross, 0)
                       ELSE
                         0
                     END) AS SUTA_gross,
                 SUM(CASE
                       WHEN tx_code = 'SUTA' THEN
                         isnull(tx_taxable, 0)
                       ELSE
                         0
                     END) AS SUTA_taxable,
                 SUM(CASE
                       WHEN tx_code = 'SUTA' THEN
                         isnull(tx_amount, 0)
                       ELSE
                         0
                     END) AS SUTA,
                 CASE
                   WHEN MAX(tx_type) != '01-fed' THEN
                     MAX(tx_type)
                   ELSE
                     NULL
                 END other_state_local_type,
                 CASE
                   WHEN MAX(tx_type) != '01-fed'
                        AND MAX(tx_code) NOT IN('SWT', 'SDI', 'SUTA') THEN
                     MAX(tx_code)
                   ELSE
                     ''
                 END AS other_state_local_tax,
                 SUM(CASE
                       WHEN tx_type != '01-fed'
                            AND tx_code NOT IN('SWT', 'SDI', 'SUTA') THEN
                         isnull(tx_gross, 0)
                       ELSE
                         0
                     END) AS other_state_local_gross,
                 SUM(CASE
                       WHEN tx_type != '01-fed'
                            AND tx_code NOT IN('SWT', 'SDI', 'SUTA') THEN
                         isnull(tx_taxable, 0)
                       ELSE
                         0
                     END) AS other_state_local_taxable,
                 SUM(CASE
                       WHEN tx_type != '01-fed'
                            AND tx_code NOT IN('SWT', 'SDI', 'SUTA')
                            AND is_employee_tax = 1 THEN
                         isnull(tx_amount, 0)
                       ELSE
                         0
                     END) AS other_state_local_EE_amount,
                 SUM(CASE
                       WHEN tx_type != '01-fed'
                            AND tx_code NOT IN('SWT', 'SDI', 'SUTA')
                            AND is_employee_tax = 0 THEN
                         isnull(tx_amount, 0)
                       ELSE
                         0
                     END) AS other_state_local_ER_amount,
					#tmpkeys.Is_Tax_Relief AS is_tax_relief
      INTO       #tmptaxsum
      FROM       #tmpkeys
      INNER JOIN #tmptax ON #tmpkeys.idpay_sheet = #tmptax.idpay_sheet
                            AND #tmpkeys.is_negative = #tmptax.is_negative
      GROUP      BY
        #tmpkeys.ideor_employee,
        #tmpkeys.idpay_sheet,
        #tmpkeys.is_negative,
        tx_state,
        CASE
          WHEN tx_type != '01-fed'
               AND tx_code NOT IN('SWT', 'SDI', 'SUTA') THEN
            tx_code
          ELSE
            ''
        END,
		#tmpkeys.Is_Tax_Relief

      --,tmpKeys.total_gross
      --  -----------------------------------
      --  Pull in emp and check detail
      --  -----------------------------------
      SELECT     isnull(@P_Aggregate_By, 'Employee') AS aggregate_by,
                 CONVERT(VARCHAR, 'detail') AS aggregate_level,
                 eor.corp_name AS eor_name,
                 tx_state AS tax_state,
                 CASE
                   WHEN @P_Aggregate_By IN('Check', 'Employee with Check', 'Employee') THEN
                     #tmpkeys.ideor_employee
                   ELSE
                     0
                 END AS ideor_employee,
                 CASE
                   WHEN @P_Aggregate_By IN('State', 'Corp') THEN
                     ''
                   ELSE
                     CASE
                       WHEN LEN(isnull(MAX(emp.ssn), '')) > 8 THEN
                         STUFF((STUFF(MAX(emp.ssn), 4, 0, '-')), 7, 0, '-')
                       ELSE
                         MAX(emp.ssn)
                     END
                 END AS SSN,
                 CASE
                   WHEN @P_Aggregate_By IN('State', 'Corp') THEN
                     ''
                   ELSE
                     concat((isnull(concat(MAX(emp.last_name), ', '), '')), isnull(MAX(emp.first_name), ''), (isnull(concat(' ', MAX(emp.middle_initial)), '')))
                 END AS eor_emp_name,
                 CASE
                   WHEN @P_Aggregate_By = 'Check'
                         OR @P_Aggregate_By = 'Employee with Check' THEN
                     #tmpkeys.idpay_sheet
                   ELSE
                     0
                 END AS idPay_sheet,
                 COUNT(DISTINCT #tmpkeys.idpay_sheet) AS pay_sheet_count,
                 CASE
                   WHEN @P_Aggregate_By = 'Check'
                         OR @P_Aggregate_By = 'Employee with Check' THEN
                     MAX(payment.check_number)
                   ELSE
                     ''
                 END AS check_number,
                 CASE
                   WHEN @P_Aggregate_By = 'Check'
                         OR @P_Aggregate_By = 'Employee with Check' THEN
                     MAX(sheet.pay_date)
                   ELSE
                     NULL
                 END AS check_date,
                 CASE
                   WHEN @P_Aggregate_By = 'Check'
                         OR @P_Aggregate_By = 'Employee with Check' THEN
                     MAX(payment.payment_status)
                   ELSE
                     ''
                 END AS check_status,
                 CASE
                   WHEN @P_Aggregate_By = 'Check'
                         OR @P_Aggregate_By = 'Employee with Check' THEN
                     #tmpkeys.is_negative
                   ELSE
                     0
                 END AS is_void_check,
                 CASE
                   WHEN @P_Aggregate_By = 'Check'
                         OR @P_Aggregate_By = 'Employee with Check' THEN
                     #tmpkeys.is_negative
                   ELSE
                     0
                 END AS is_negative_adjustment,
                 SUM(isnull(#tmpkeys.total_gross, 0)) AS total_gross,
                 SUM(isnull(fica_gross, 0)) AS FICA_gross,
                 SUM(isnull(fica_ee_taxable, 0)) AS FICA_EE_taxable,
                 SUM(isnull(ee_fica, 0)) AS EE_FICA,
                 SUM(isnull(er_fica, 0)) AS ER_FICA,
                 SUM(isnull(medi_gross, 0)) AS MEDI_gross,
                 SUM(isnull(medi_ee_taxable, 0)) AS MEDI_EE_taxable,
                 SUM(isnull(ee_medi, 0)) AS EE_MEDI,
                 SUM(isnull(er_medi, 0)) AS ER_MEDI,
                 SUM(isnull(fwt_gross, 0)) AS FWT_gross,
                 SUM(isnull(fwt_taxable, 0)) AS FWT_taxable,
                 SUM(isnull(fwt, 0)) AS FWT,
                 SUM(isnull(futa_gross, 0)) AS FUTA_gross,
                 SUM(isnull(futa_taxable, 0)) AS FUTA_taxable,
                 SUM(isnull(futa, 0)) AS FUTA,
                 SUM(isnull(medi2_gross, 0)) AS MEDI2_gross,
                 SUM(isnull(medi2_ee_taxable, 0)) AS MEDI2_EE_taxable,
                 SUM(isnull(ee_medi2, 0)) AS EE_MEDI2,
                 SUM(isnull(swt_gross, 0)) AS SWT_gross,
                 SUM(isnull(swt_taxable, 0)) AS SWT_taxable,
                 SUM(isnull(swt, 0)) AS SWT,
                 SUM(isnull(sdi_gross, 0)) AS SDI_gross,
                 SUM(isnull(sdi_taxable, 0)) AS SDI_taxable,
                 SUM(isnull(sdi, 0)) AS SDI,
                 SUM(isnull(suta_gross, 0)) AS SUTA_gross,
                 SUM(isnull(suta_taxable, 0)) AS SUTA_taxable,
                 SUM(isnull(suta, 0)) AS SUTA,
                 other_state_local_type,
                 other_state_local_tax,
                 SUM(isnull(other_state_local_gross, 0)) AS other_state_local_gross,
                 SUM(isnull(other_state_local_taxable, 0)) AS other_state_local_taxable,
                 SUM(isnull(other_state_local_ee_amount, 0)) AS other_state_local_EE_amount,
                 SUM(isnull(other_state_local_er_amount, 0)) AS other_state_local_ER_amount,
                 @V_User_Name AS UserName,
                 @V_Report_Title AS ReportTitle,
                 LTRIM(RTRIM(isnull(MAX(eor.logo_path), ''))) AS logo_path,
                 CASE
                   WHEN @P_Print_Params = 1 THEN
                     @V_Param_Str
                   ELSE
                     ''
                 END AS params,
				 #tmpkeys.Is_Tax_Relief
      INTO       #tmpdetail
      FROM       #tmpkeys
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON #tmpkeys.idpay_sheet = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON sheet.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON ig.eor_id = eor.eor_id
                                       AND ig.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON ig.client_id = cli.client_id
                                          AND cli.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON ig.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN #tmptaxsum ON #tmpkeys.idpay_sheet = #tmptaxsum.idpay_sheet
                               AND #tmpkeys.is_negative = #tmptaxsum.is_negative
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON #tmpkeys.ideor_employee = eor_emp.eor_employee_id
                                                    AND eor_emp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp ON emp.eor_employee_master_id = eor_emp.eor_employee_master_id
                                                       AND emp.is_deleted = 0
      LEFT JOIN  (SELECT     ps.idpay_sheet,
                             iif(tcha.is_void_check > tcha.is_negative_adjustment, isnull(tcha.is_void_check, 0), isnull(tcha.is_negative_adjustment, 0)) AS is_negative,
                             MAX(payment_status) AS payment_status,
                             MIN(isnull(CAST(pay.check_number AS VARCHAR(Max)), 'N/A')) AS check_number
                  FROM       #tmpkeysps ps
                  INNER JOIN Capspay.Ps_Payment pay ON ps.idpay_sheet = pay.pay_sheet_id
                                                       AND pay.is_deleted = 0
                  LEFT JOIN  Capspay.Tc_Timecard_Header tch ON pay.pay_sheet_id = tch.pay_sheet_id
                                                               AND tch.is_deleted = 0
                  LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                  GROUP      BY
                   ps.idpay_sheet,
                   iif(tcha.is_void_check > tcha.is_negative_adjustment, isnull(tcha.is_void_check, 0), isnull(tcha.is_negative_adjustment, 0))) payment ON
      #tmpkeys.idpay_sheet = payment.idpay_sheet
      AND #tmpkeys.is_negative = payment.is_negative
      GROUP      BY
        eor.corp_name,
        tx_state,
        CASE
          WHEN @P_Aggregate_By IN('Check', 'Employee with Check', 'Employee') THEN
            #tmpkeys.ideor_employee
          ELSE
            0
        END,
        CASE
          WHEN @P_Aggregate_By = 'Check'
                OR @P_Aggregate_By = 'Employee with Check' THEN
            #tmpkeys.idpay_sheet
          ELSE
            0
        END,
        CASE
          WHEN @P_Aggregate_By = 'Check'
                OR @P_Aggregate_By = 'Employee with Check' THEN
            #tmpkeys.is_negative
          ELSE
            0
        END,
        CASE
          WHEN @P_Aggregate_By = 'Check'
                OR @P_Aggregate_By = 'Employee with Check' THEN
            #tmpkeys.is_negative
          ELSE
            0
        END,
        other_state_local_type,
        other_state_local_tax,
		#tmpkeys.Is_Tax_Relief

      --,eor.corp_name,tx_state,@V_User_Name,
      --@V_Report_Title
      --  -----------------------------------
      --  check level of aggregation
      --  -----------------------------------
      SELECT TOP 0 *
      INTO   #tmpresult
      FROM   #tmpdetail

      INSERT #tmpresult
      SELECT MAX(aggregate_by) AS aggregate_by,
             'a-check' AS aggregate_level,
             MAX(eor_name) AS eor_name,
             tax_state,
             ideor_employee,
             MAX(ssn) AS SSN,
             MAX(eor_emp_name) AS eor_emp_name,
             idpay_sheet,
             COUNT(DISTINCT idpay_sheet) AS pay_sheet_count,
             MAX(check_number) AS check_number,
             MAX(check_date) AS check_date,
             MAX(check_status) AS check_status,
             is_void_check,
             is_negative_adjustment,
             SUM(isnull(total_gross, 0)) AS total_gross,
             SUM(isnull(fica_gross, 0)) AS FICA_gross,
             SUM(isnull(fica_ee_taxable, 0)) AS FICA_EE_taxable,
             SUM(isnull(ee_fica, 0)) AS EE_FICA,
             SUM(isnull(er_fica, 0)) AS ER_FICA,
             SUM(isnull(medi_gross, 0)) AS MEDI_gross,
             SUM(isnull(medi_ee_taxable, 0)) AS MEDI_EE_taxable,
             SUM(isnull(ee_medi, 0)) AS EE_MEDI,
             SUM(isnull(er_medi, 0)) AS ER_MEDI,
             SUM(isnull(fwt_gross, 0)) AS FWT_gross,
             SUM(isnull(fwt_taxable, 0)) AS FWT_taxable,
             SUM(isnull(fwt, 0)) AS FWT,
             SUM(isnull(futa_gross, 0)) AS FUTA_gross,
             SUM(isnull(futa_taxable, 0)) AS FUTA_taxable,
             SUM(isnull(futa, 0)) AS FUTA,
             SUM(isnull(medi2_gross, 0)) AS MEDI2_gross,
             SUM(isnull(medi2_ee_taxable, 0)) AS MEDI2_EE_taxable,
             SUM(isnull(ee_medi2, 0)) AS EE_MEDI2,
             SUM(isnull(swt_gross, 0)) AS SWT_gross,
             SUM(isnull(swt_taxable, 0)) AS SWT_taxable,
             SUM(isnull(swt, 0)) AS SWT,
             SUM(isnull(sdi_gross, 0)) AS SDI_gross,
             SUM(isnull(sdi_taxable, 0)) AS SDI_taxable,
             SUM(isnull(sdi, 0)) AS SDI,
             SUM(isnull(suta_gross, 0)) AS SUTA_gross,
             SUM(isnull(suta_taxable, 0)) AS SUTA_taxable,
             SUM(isnull(suta, 0)) AS SUTA,
             other_state_local_type,
             other_state_local_tax,
             SUM(isnull(other_state_local_gross, 0)) AS other_state_local_gross,
             SUM(isnull(other_state_local_taxable, 0)) AS other_state_local_taxable,
             SUM(isnull(other_state_local_ee_amount, 0)) AS other_state_local_EE_amount,
             SUM(isnull(other_state_local_er_amount, 0)) AS other_state_local_ER_amount,
             MAX(username) AS UserName,
             MAX(reporttitle) AS ReportTitle,
             MAX(logo_path) AS logo_path,
             MAX(params) AS params,
			is_tax_relief
      FROM   #tmpdetail
      WHERE  @P_Aggregate_By = 'Check'
              OR @P_Aggregate_By = 'Employee with Check'
      GROUP  BY
        ideor_employee,
        idpay_sheet,
        tax_state,
        is_void_check,
        is_negative_adjustment,
        other_state_local_type,
        other_state_local_tax,
		is_tax_relief

      --  create 'Totals' for each employee, state and eor (based on aggregation requested)
      SELECT TOP 0 *
      INTO   #tmptotals
      FROM   #tmpdetail

      INSERT #tmptotals
      SELECT MAX(aggregate_by) AS aggregate_by,
             'b-emp' AS aggregate_level,
             eor_name,
             tax_state,
             ideor_employee,
             MAX(ssn) AS SSN,
             MAX(eor_emp_name) AS eor_emp_name,
             0 AS idPay_sheet,
             COUNT(DISTINCT idpay_sheet) AS pay_sheet_count,
             '' AS check_number,
             NULL AS check_date,
             '' AS check_status,
             0 AS is_void_check,
             0 AS is_negative_adjustment,
             SUM(isnull(total_gross, 0)) AS total_gross,
             SUM(isnull(fica_gross, 0)) AS FICA_gross,
             SUM(isnull(fica_ee_taxable, 0)) AS FICA_EE_taxable,
             SUM(isnull(ee_fica, 0)) AS EE_FICA,
             SUM(isnull(er_fica, 0)) AS ER_FICA,
             SUM(isnull(medi_gross, 0)) AS MEDI_gross,
             SUM(isnull(medi_ee_taxable, 0)) AS MEDI_EE_taxable,
             SUM(isnull(ee_medi, 0)) AS EE_MEDI,
             SUM(isnull(er_medi, 0)) AS ER_MEDI,
             SUM(isnull(fwt_gross, 0)) AS FWT_gross,
             SUM(isnull(fwt_taxable, 0)) AS FWT_taxable,
             SUM(isnull(fwt, 0)) AS FWT,
             SUM(isnull(futa_gross, 0)) AS FUTA_gross,
             SUM(isnull(futa_taxable, 0)) AS FUTA_taxable,
             SUM(isnull(futa, 0)) AS FUTA,
             SUM(isnull(medi2_gross, 0)) AS MEDI2_gross,
             SUM(isnull(medi2_ee_taxable, 0)) AS MEDI2_EE_taxable,
             SUM(isnull(ee_medi2, 0)) AS EE_MEDI2,
             SUM(isnull(swt_gross, 0)) AS SWT_gross,
             SUM(isnull(swt_taxable, 0)) AS SWT_taxable,
             SUM(isnull(swt, 0)) AS SWT,
             SUM(isnull(sdi_gross, 0)) AS SDI_gross,
             SUM(isnull(sdi_taxable, 0)) AS SDI_taxable,
             SUM(isnull(sdi, 0)) AS SDI,
             SUM(isnull(suta_gross, 0)) AS SUTA_gross,
             SUM(isnull(suta_taxable, 0)) AS SUTA_taxable,
             SUM(isnull(suta, 0)) AS SUTA,
             other_state_local_type,
             other_state_local_tax,
             SUM(isnull(other_state_local_gross, 0)) AS other_state_local_gross,
             SUM(isnull(other_state_local_taxable, 0)) AS other_state_local_taxable,
             SUM(isnull(other_state_local_ee_amount, 0)) AS other_state_local_EE_amount,
             SUM(isnull(other_state_local_er_amount, 0)) AS other_state_local_ER_amount,
             MAX(username) AS UserName,
             MAX(reporttitle) AS ReportTitle,
             LTRIM(RTRIM(MAX(logo_path))) AS logo_path,
             MAX(params) AS params,
			 is_tax_relief
      FROM   #tmpdetail
      WHERE  @P_Aggregate_By = 'Employee'
              OR @P_Aggregate_By = 'Employee with Check'
      GROUP  BY
        eor_name,
        ideor_employee,
        tax_state,
        other_state_local_type,
        other_state_local_tax,
		is_tax_relief

      --  remove unneccessary subtotals (emp subtotal if there's only 1 check)    
      DELETE FROM #tmptotals
      WHERE  aggregate_by = 'Employee with Check'
             AND aggregate_level = 'b-emp'
             AND pay_sheet_count = 1

      --  eor totals
      INSERT #tmptotals
      SELECT LTRIM(RTRIM(MAX(aggregate_by))) AS aggregate_by,
             'd-eor' AS aggregate_level,
             eor_name,
             tax_state,
             0 AS ideor_employee,
             '9999999999' AS SSN,
             'zzzzzzzzzz' AS eor_emp_name,
             0 AS idPay_sheet,
             COUNT(DISTINCT idpay_sheet) AS pay_sheet_count,
             '' AS check_number,
             NULL AS check_date,
             '' AS check_status,
             0 AS is_void_check,
             0 AS is_negative_adjustment,
             SUM(isnull(total_gross, 0)) AS total_gross,
             SUM(isnull(fica_gross, 0)) AS FICA_gross,
             SUM(isnull(fica_ee_taxable, 0)) AS FICA_EE_taxable,
             SUM(isnull(ee_fica, 0)) AS EE_FICA,
             SUM(isnull(er_fica, 0)) AS ER_FICA,
             SUM(isnull(medi_gross, 0)) AS MEDI_gross,
             SUM(isnull(medi_ee_taxable, 0)) AS MEDI_EE_taxable,
             SUM(isnull(ee_medi, 0)) AS EE_MEDI,
             SUM(isnull(er_medi, 0)) AS ER_MEDI,
             SUM(isnull(fwt_gross, 0)) AS FWT_gross,
             SUM(isnull(fwt_taxable, 0)) AS FWT_taxable,
             SUM(isnull(fwt, 0)) AS FWT,
             SUM(isnull(futa_gross, 0)) AS FUTA_gross,
             SUM(isnull(futa_taxable, 0)) AS FUTA_taxable,
             SUM(isnull(futa, 0)) AS FUTA,
             SUM(isnull(medi2_gross, 0)) AS MEDI2_gross,
             SUM(isnull(medi2_ee_taxable, 0)) AS MEDI2_EE_taxable,
             SUM(isnull(ee_medi2, 0)) AS EE_MEDI2,
             SUM(isnull(swt_gross, 0)) AS SWT_gross,
             SUM(isnull(swt_taxable, 0)) AS SWT_taxable,
             SUM(isnull(swt, 0)) AS SWT,
             SUM(isnull(sdi_gross, 0)) AS SDI_gross,
             SUM(isnull(sdi_taxable, 0)) AS SDI_taxable,
             SUM(isnull(sdi, 0)) AS SDI,
             SUM(isnull(suta_gross, 0)) AS SUTA_gross,
             SUM(isnull(suta_taxable, 0)) AS SUTA_taxable,
             SUM(isnull(suta, 0)) AS SUTA,
             other_state_local_type,
             other_state_local_tax,
             SUM(isnull(other_state_local_gross, 0)) AS other_state_local_gross,
             SUM(isnull(other_state_local_taxable, 0)) AS other_state_local_taxable,
             SUM(isnull(other_state_local_ee_amount, 0)) AS other_state_local_EE_amount,
             SUM(isnull(other_state_local_er_amount, 0)) AS other_state_local_ER_amount,
             MAX(username) AS UserName,
             MAX(reporttitle) AS ReportTitle,
             LTRIM(RTRIM(MAX(RTRIM(LTRIM(logo_path))))) AS logo_path,
             MAX(params) AS params,
			 is_tax_relief
      FROM   #tmpdetail
      GROUP  BY
        eor_name,
        tax_state,
        other_state_local_type,
        other_state_local_tax,
		is_tax_relief

      --,aggregate_by,
      --UserName,ReportTitle,logo_path,params
      --  -----------------------------------
      --  final sorted resultset
      --  -----------------------------------
      SELECT TOP 0 *
      INTO   #tmpfinalresult
      FROM   #tmpdetail;

      INSERT INTO #tmpfinalresult
      SELECT *
      FROM   #tmpresult
      UNION
      SELECT *
      FROM   #tmptotals;

      SELECT aggregate_by,
             aggregate_level,
             eor_name,
             tax_state,
             ideor_employee,
             CASE
               WHEN aggregate_level = 'd-eor' THEN
                 ''
               ELSE
                 ssn
             END AS SSN,
             CASE
               WHEN aggregate_level = 'd-eor' THEN
                 ''
               ELSE
                 eor_emp_name
             END AS eor_emp_name,
             idpay_sheet,
             pay_sheet_count,
             check_number,
             check_date,
             check_status,
             is_void_check,
             is_negative_adjustment,
             total_gross,
             fica_gross,
             fica_ee_taxable,
             ee_fica,
             er_fica,
             medi_gross,
             medi_ee_taxable,
             ee_medi,
             er_medi,
             fwt_gross,
             fwt_taxable,
             fwt,
             futa_gross,
             futa_taxable,
             futa,
             medi2_gross,
             medi2_ee_taxable,
             ee_medi2,
             swt_gross,
             swt_taxable,
             swt,
             sdi_gross,
             sdi_taxable,
             sdi,
             suta_gross,
             suta_taxable,
             suta,
             other_state_local_type,
             other_state_local_tax,
             other_state_local_gross,
             other_state_local_taxable,
             other_state_local_ee_amount,
             other_state_local_er_amount,
             username,
             reporttitle,
             logo_path,
             params,
			 is_tax_relief
      FROM   #tmpfinalresult tt
      ORDER  BY
        tt.eor_name,
        CASE
          WHEN @P_Order_By = 'SSN' THEN
            tt.ssn
          ELSE
            tt.eor_emp_name
        END,
        tt.aggregate_level,
        CASE
          WHEN @P_Show_Adjustment = 2 THEN
            tt.idpay_sheet
          ELSE
            0
        END,
        CASE
          WHEN @P_Aggregate_By = 'Check' THEN
            tt.check_number
          ELSE
            tt.ssn
        END,
        tt.check_date,
        tt.check_number,
        tt.idpay_sheet,
        tt.is_negative_adjustment DESC,
        tt.tax_state,
        tt.other_state_local_type,
        tt.other_state_local_tax,
        tt.total_gross

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpKeysPS') IS NOT NULL
        DROP TABLE #tmpkeysps

      IF OBJECT_ID('tempdb..#tmpTax') IS NOT NULL
        DROP TABLE #tmptax

      IF OBJECT_ID('tempdb..#tmpTaxSum') IS NOT NULL
        DROP TABLE #tmptaxsum

      IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL
        DROP TABLE #tmpresult

      IF OBJECT_ID('tempdb..#tmpTotals') IS NOT NULL
        DROP TABLE #tmptotals

      IF OBJECT_ID('tempdb..#tmpDetail') IS NOT NULL
        DROP TABLE #tmpdetail
  ----------------------------------------------------------------------------------------------------
  END 
