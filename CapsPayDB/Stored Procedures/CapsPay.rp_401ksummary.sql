SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_401ksummary] @P_Client_Id         VARCHAR(Max),
                                            @P_Project_Id        VARCHAR(Max),
                                            @P_Invoice_From      BIGINT,
                                            @P_Invoice_To        BIGINT,
                                            @P_Batch_From        BIGINT,
                                            @P_Batch_To          BIGINT,
                                            @P_Invoice_Date_From DATE,
                                            @P_Invoice_Date_To   DATE,
                                            @P_Check_Date_From   DATE,
                                            @P_Check_Date_To     DATE,
                                            @P_Pay_Year          SMALLINT,
                                            @P_Sort_By           VARCHAR(50),
                                            @P_Print_Params      BIT,
                                            @P_Eor               TINYINT,
                                            @P_User_Id           INT
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      DECLARE @V_Mindate DATE
      DECLARE @V_Maxdate DATE
      DECLARE @V_Param_Str VARCHAR(8000)
      DECLARE @V_User_Name VARCHAR(100)
      DECLARE @V_Logo_Path VARCHAR(200)
      DECLARE @V_Corp_Name VARCHAR(45)
      DECLARE @V_Report_Title VARCHAR(19)
      DECLARE @Sql NVARCHAR(Max)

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

      -- Development
      IF isnull(@P_Eor, '') = '57' -- running from CR, not Application (or DB verify)
        BEGIN
            SET @P_Eor = '1'
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Invoice_From = NULL
            SET @P_Invoice_To = NULL
            SET @P_Batch_From = NULL
            SET @P_Batch_To = NULL
            SET @P_Invoice_Date_From = '2014-05-01'
            SET @P_Invoice_Date_To = '2014-05-31'
            SET @P_Check_Date_From = NULL
            SET @P_Check_Date_To = NULL
            SET @P_Pay_Year = NULL
            SET @P_Sort_By = 'Invoice'
            SET @P_User_Id =(SELECT security_user_id
                             FROM   Capspay.Sys_Security_User
                             WHERE  [user_id] = 'manusd'
                                    AND is_deleted = 0)
        END

      --  -----------------------------------
      --  check for valid parameters/set defaults
      --  -----------------------------------
      --  if year is null, set to year of date params, or current year
      IF @P_Pay_Year IS NULL
        BEGIN
            IF @P_Check_Date_From IS NOT NULL
              SET @P_Pay_Year = YEAR(@P_Check_Date_From)

            IF @P_Invoice_Date_From IS NOT NULL
              SET @P_Pay_Year = YEAR(@P_Invoice_Date_From)

            IF @P_Pay_Year IS NULL
              SET @P_Pay_Year = YEAR(GETDATE())
        END

      IF @P_Sort_By IS NULL
        SET @P_Sort_By = 'SSN'

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @V_Param_Str = ''

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Client: ', @P_Client_Id)
        --IF @Pclient_To IS NOT NULL
        --   AND @Pclient_To != @P_Client_Id
        --  SET @V_Param_Str = concat(@V_Param_Str, ' to ', @Pclient_To, ';    ')
        --ELSE
        --  SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Project: ', @P_Project_Id)
        --IF @Pproject_To IS NOT NULL
        --   AND @Pproject_To != @P_Project_Id
        --  SET @V_Param_Str = concat(@V_Param_Str, ' to ', @Pproject_To, ';    ')
        --ELSE
        --  SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice: ', @P_Invoice_From)

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Invoice_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Batch: ', @P_Batch_From)

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Batch_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Date: ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Check Date: ', format(CONVERT(DATE, @P_Check_Date_From), 'MM/dd/yyyy'))

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', format(CONVERT(DATE, @P_Check_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Pay_Year IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Year: ', @P_Pay_Year, ';    ')

      IF @P_Sort_By IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Sort By: ', @P_Sort_By)
      ELSE
        SET @V_Param_Str = concat(@V_Param_Str, ';    ')

      --	---------------------------
      -- 	Temporary tables/globals
      --	---------------------------
      SET @V_User_Name = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  usr.security_user_id = @P_User_Id)
      SET @V_Logo_Path = (SELECT logo_path
                          FROM   Capspay.Aa_Eor
                          WHERE  eor_id = @P_Eor
                                 AND is_deleted = 0)
      SET @V_Corp_Name = (SELECT corp_name
                          FROM   Capspay.Aa_Eor
                          WHERE  eor_id = @P_Eor
                                 AND is_deleted = 0)
      SET @V_Report_Title = '401K Summary Report'

      --	-----------------------
      --	date range for YTD based on dates entered or other params (invoice, batch, client...)
      --	-----------------------
      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Mindate = @P_Invoice_Date_From
            SET @V_Maxdate = @P_Invoice_Date_To
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @V_Mindate = @P_Check_Date_From
            SET @V_Maxdate = @P_Check_Date_To
        END

      IF @P_Invoice_Date_From IS NULL
         AND @P_Check_Date_From IS NULL --	full year 
        BEGIN
            SET @V_Mindate = concat(@P_Pay_Year, '-01-01 00:00:00')
            SET @V_Maxdate = concat(@P_Pay_Year, '-12-31 23:59:59')
        END

      IF OBJECT_ID('tempdb..#tblPeriodKeys') IS NOT NULL
        DROP TABLE #tblperiodkeys

      IF OBJECT_ID('tempdb..#tblKeys') IS NOT NULL
        DROP TABLE #tblkeys

      IF OBJECT_ID('tempdb..#tblTx') IS NOT NULL
        DROP TABLE #tbltx

      IF OBJECT_ID('tempdb..#tblTx2') IS NOT NULL
        DROP TABLE #tbltx2

      IF OBJECT_ID('tempdb..#tblXc') IS NOT NULL
        DROP TABLE #tblxc

      IF OBJECT_ID('tempdb..#tblXc2') IS NOT NULL
        DROP TABLE #tblxc2

      IF OBJECT_ID('tempdb..#tblTxSum') IS NOT NULL
        DROP TABLE #tbltxsum

      IF @V_Mindate IS NULL
        SELECT     @V_Mindate = MIN(ig.pay_date),
                   @V_Maxdate = MAX(ig.pay_date)
        FROM       Capspay.Tc_Timecard_Header tch
        INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                 AND sheet.is_deleted = 0
        INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                          AND pb.is_deleted = 0
        INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                             AND inv.is_deleted = 0
        INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                  AND ig.is_deleted = 0
        INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
        INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
        WHERE      (@P_Invoice_From IS NULL
                     OR (inv.invoice_num >= @P_Invoice_From
                         AND inv.invoice_num <= @P_Invoice_To))
                   AND (@P_Batch_From IS NULL
                         OR (pb.batch_id >= @P_Batch_From
                             AND pb.batch_id <= @P_Batch_To))
                   AND (@P_Client_Id IS NULL
                         OR (Cl.client_id IN (SELECT *
                                              FROM   #tmp_client_id)))
                   AND (@P_Project_Id IS NULL
                         OR (Proj.project_id IN (SELECT *
                                                 FROM   #tmp_project_id)))
                   AND (@P_Invoice_Date_From IS NULL
                         OR (ig.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To))
                   AND (@P_Pay_Year IS NULL
                         OR (YEAR(ig.pay_date) = @P_Pay_Year))
                   AND ig.is_sent_to_accounting = 1
                   AND ig.eor_id = @P_Eor

      -- keys
      SELECT     DISTINCT
                 cl.client_id AS Client_id,
                 CASE
                   WHEN isnull(clAddr.production_company, '') != '' THEN
                     clAddr.production_company
                   ELSE
                     cl.client_name
                 END AS Client_Name,
                 proj.project_id AS Project_id,
                 proj.proj_name AS Proj_Name,
                 sheet.eor_employee_id AS eor_employee_id,
                 sheet.project_employee_id AS Project_employee_id,
                 pb.batch_id AS Batch_id,
                 tch.timecard_header_id,
                 ig.pay_date AS pay_date,
                 1 AS is_in_period
      INTO       #tblperiodkeys
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                        AND pb.is_deleted = 0
                                        AND tch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cl.client_id = clAddr.client_id
                                                             AND clAddr.addr_type = 'P'
                                                             AND clAddr.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tch.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Deduction deduction ON tch.timecard_header_id = deduction.timecard_header_id
                                                            AND deduction.is_not_taken = 0
                                                            AND deduction.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Type ded_type ON deduction.deduction_type_id = ded_type.deduction_type_id
                                                       AND ded_type.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                         AND ded_class.is_deleted = 0
      WHERE      (@P_Invoice_From IS NULL
                   OR (inv.invoice_num >= @P_Invoice_From
                       AND inv.invoice_num <= @P_Invoice_To))
                 AND (@P_Batch_From IS NULL
                       OR (pb.batch_id >= @P_Batch_From
                           AND pb.batch_id <= @P_Batch_To))
                 AND (@P_Client_Id IS NULL
                       OR (Cl.client_id IN (SELECT *
                                            FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (Proj.project_id IN (SELECT *
                                               FROM   #tmp_project_id)))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (ig.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To))
                 AND (@P_Pay_Year IS NULL
                       OR (YEAR(ig.pay_date) = @P_Pay_Year))
                 AND ded_class.deduction_class_id IN(2, 3, 5, 6)
                 AND ig.is_sent_to_accounting = 1
                 AND ig.eor_id = @P_Eor

      CREATE INDEX Idx_tblperiodkeys_timecard_header_id
        ON #tblperiodkeys(timecard_header_id)

      SELECT DISTINCT
             client_name AS Client_Name,
             proj_name AS Proj_Name,
             project_employee_id
      INTO   #tblkeys
      FROM   #tblperiodkeys

      SELECT *
      INTO   #tmp_gross_work_end_dates
      FROM   (SELECT     tch.timecard_header_id,
                         tcg.work_end_date
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN #tblkeys ON #tblkeys.project_employee_id = tch.project_employee_id
              INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                          AND tcg.is_deleted = 0
              UNION ALL
              SELECT     tch.timecard_header_id,
                         tce.expense_date
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN #tblkeys ON #tblkeys.project_employee_id = tch.project_employee_id
              INNER JOIN Capspay.Tc_Expense tce ON tch.timecard_header_id = tce.timecard_header_id
                                                   AND tce.is_deleted = 0
              UNION ALL
              SELECT     tch.timecard_header_id,
                         tco.other_pay_date
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN #tblkeys ON #tblkeys.project_employee_id = tch.project_employee_id
              INNER JOIN Capspay.Tc_Other_Pay tco ON tch.timecard_header_id = tco.timecard_header_id
                                                     AND tco.is_deleted = 0) AS a

      CREATE INDEX Idx_tblkeys_project_employee_id
        ON #tblkeys(project_employee_id)

      --	employee deductions
      SELECT     #tblkeys.client_name AS Client_Name,
                 #tblkeys.proj_name AS Proj_Name,
                 tch.timecard_header_id,
                 eor_emp.eor_employee_id AS eor_employee_id,
                 emp_m.ssn AS SSN,
                 tch.project_employee_id AS Project_employee_id,
                 concat('xxx-xx-', SUBSTRING(emp_m.ssn, 6, 4)) AS SSN_masked,
                 concat((isnull(concat(emp_m.last_name, ', '), '')), isnull(emp_m.first_name, ''), (isnull(concat(' ', emp_m.middle_initial), ''))) AS employee_name,
                 loan_out.fed_id AS fed_id,
                 loan_out.corp_name AS corp_name,
                 tcg.work_end_date AS due_date,
                 ded_class.description AS x401_type,
                 ded_type.description AS x401_description,
                 SUM(CASE
                       WHEN is_in_period = 1 THEN
                         isnull(deduction.amount_calculated_on, 0)
                       ELSE
                         0
                     END) AS x401_quantity,
                 SUM(CASE
                       WHEN is_in_period = 1 THEN
                         isnull(deduction.amount, 0)
                       ELSE
                         0
                     END) AS x401_amount,
                 SUM(isnull(deduction.amount_calculated_on, 0)) AS x401YTD_quantity,
                 SUM(isnull(deduction.amount, 0)) AS x401YTD_amount
      INTO       #tbltx
      FROM       #tblkeys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tblkeys.project_employee_id = tch.project_employee_id
                                                   AND tch.is_deleted = 0
      INNER JOIN #tmp_gross_work_end_dates tcg ON tcg.timecard_header_id = tch.timecard_header_id
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tch.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                    AND eor_emp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = eor_emp.eor_employee_master_id
                                                         AND emp_m.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON sheet.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
                                                          AND loan_out.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Deduction deduction ON tch.timecard_header_id = deduction.timecard_header_id
                                                            AND deduction.is_not_taken = 0
                                                            AND deduction.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Type ded_type ON deduction.deduction_type_id = ded_type.deduction_type_id
                                                       AND ded_type.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
                                                         AND ded_class.is_deleted = 0
      INNER JOIN #tblperiodkeys ON tch.timecard_header_id = #tblperiodkeys.timecard_header_id
      INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_Deduction emp_ded ON deduction.eor_employee_deduction_id = emp_ded.eor_employee_deduction_id
                                                              AND emp_ded.is_deleted = 0
      WHERE      ig.pay_date <= @V_Maxdate
                 AND @P_Pay_Year = YEAR(ig.pay_date)
                 AND ded_class.deduction_class_id IN(2, 3, 5, 6)
                 AND ig.is_sent_to_accounting = 1
                 AND ig.eor_id = @P_Eor
      GROUP      BY
        #tblkeys.client_name,
        #tblkeys.proj_name,
        tch.timecard_header_id,
        eor_emp.eor_employee_id,
        emp_m.ssn,
        tch.project_employee_id,
        concat('xxx-xx-', SUBSTRING(emp_m.ssn, 6, 4)),
        concat((isnull(concat(emp_m.last_name, ', '), '')), isnull(emp_m.first_name, ''), (isnull(concat(' ', emp_m.middle_initial), ''))),
        loan_out.fed_id,
        loan_out.corp_name,
        tcg.work_end_date,
        ded_class.description,
        ded_type.description

      CREATE INDEX Idx_tbltx_project_employee_id
        ON #tbltx(project_employee_id)

      --	---------------------
      --	employer contrib
      --	---------------------
      INSERT #tbltx
      SELECT     #tblkeys.client_name AS Client_Name,
                 #tblkeys.proj_name AS Proj_Name,
                 tch.timecard_header_id,
                 eor_emp.eor_employee_id AS eor_employee_id,
                 emp_m.ssn AS SSN,
                 tch.project_employee_id AS Project_employee_id,
                 concat('xxx-xx-', SUBSTRING(emp_m.ssn, 6, 4)) AS SSN_masked,
                 concat((isnull(concat(emp_m.last_name, ', '), '')), isnull(emp_m.first_name, ''), (isnull(concat(' ', emp_m.middle_initial), ''))) AS employee_name,
                 loan_out.fed_id AS fed_id,
                 loan_out.corp_name AS corp_name,
                 tcg.work_end_date AS due_date,
                 '401K' AS x401_type,
                 frType.description AS x401_description,
                 SUM(CASE
                       WHEN is_in_period = 1 THEN
                         isnull(billing.fringe_quantity, 0)
                       ELSE
                         0
                     END) AS x401_quantity,
                 SUM(CASE
                       WHEN is_in_period = 1 THEN
                         isnull(billing.fringe_amount, 0)
                       ELSE
                         0
                     END) AS x401_amount,
                 SUM(isnull(billing.fringe_quantity, 0)) AS x401YTD_quantity,
                 SUM(isnull(billing.fringe_amount, 0)) AS x401YTD_amount
      FROM       #tblkeys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tblkeys.project_employee_id = tch.project_employee_id
                                                   AND tch.is_deleted = 0
      INNER JOIN #tmp_gross_work_end_dates tcg ON tcg.timecard_header_id = tch.timecard_header_id
      INNER JOIN Capspay.Tc_Fringe billing ON tch.timecard_header_id = billing.timecard_header_id
                                              AND billing.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON billing.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                  --AND frline.is_deleted = 0
										/*removed is_deleted=0, because used fringe lines deleted */
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
                                                  AND frType.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tch.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                    AND eor_emp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = eor_emp.eor_employee_master_id
                                                         AND emp_m.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON sheet.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
                                                          AND loan_out.is_deleted = 0
      INNER JOIN #tblperiodkeys ON tch.timecard_header_id = #tblperiodkeys.timecard_header_id
      INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      WHERE      (frType.is_401k = 1
                  AND frLine.is_pay_to_employee = 0)
                 AND ig.pay_date <= @V_Maxdate
                 AND @P_Pay_Year = YEAR(ig.pay_date)
                 AND ig.is_sent_to_accounting = 1
                 AND ig.eor_id = @P_Eor
      GROUP      BY
        #tblkeys.client_name,
        #tblkeys.proj_name,
        tch.timecard_header_id,
        eor_emp.eor_employee_id,
        emp_m.ssn,
        tch.project_employee_id,
        concat('xxx-xx-', SUBSTRING(emp_m.ssn, 6, 4)),
        concat((isnull(concat(emp_m.last_name, ', '), '')), isnull(emp_m.first_name, ''), (isnull(concat(' ', emp_m.middle_initial), ''))),
        loan_out.fed_id,
        loan_out.corp_name,
        tcg.work_end_date,
        frType.description

      --	YTD headers and amount
      SELECT *
      INTO   #tbltx2
      FROM   #tbltx

      INSERT #tbltx
      SELECT #tbltx2.client_name,
             #tbltx2.proj_name,
             #tbltx2.timecard_header_id,
             #tbltx2.eor_employee_id,
             #tbltx2.ssn,
             #tbltx2.project_employee_id,
             #tbltx2.ssn_masked,
             #tbltx2.employee_name,
             #tbltx2.fed_id,
             #tbltx2.corp_name,
             #tbltx2.due_date,
             #tbltx2.x401_type,
             concat('YTD ', #tbltx2.x401_description) AS x401_description,
             #tbltx2.x401ytd_quantity AS x401_quantity,
             #tbltx2.x401ytd_amount AS x401_amount,
             NULL AS x401YTD_quantity,
             NULL AS x401YTD_amount
      FROM   #tbltx2

      --  find distinct 401Ks within grouping
      SELECT client_name,
             proj_name,
             x401_description,
             0 AS rowNum
      INTO   #tblxc
      FROM   #tbltx
      GROUP  BY
        client_name,
        proj_name,
        x401_description
      ORDER  BY
        client_name,
        proj_name,
        x401_description

      CREATE INDEX Idx_#tblxc_x401_description
        ON #tblxc(x401_description)

      SELECT TOP 0 *
      INTO   #tblxc2
      FROM   #tblxc

      INSERT #tblxc2
      SELECT *
      FROM   #tblxc

      --  sequence number within the pay sheet
      UPDATE #tblxc
      SET    rownum = (SELECT COUNT(*)
                       FROM   #tblxc2 t2
                       WHERE  t2.client_name = #tblxc.client_name
                              AND t2.proj_name = #tblxc.proj_name
                              AND t2.x401_description <= #tblxc.x401_description)

      --	aggregate taxes
      SELECT client_name,
             proj_name,
             MAX(period_begin) AS period_begin,
             MAX(period_end) AS period_end,
             MAX(tx.due_date) AS due_date,
             ssn,
             --	tch.Project_employee_id,
             MAX(ssn_masked) AS SSN_masked,
             MAX(employee_name) AS employee_name,
             MAX(t1_hdr) AS t1_hdr,
             MAX(t2_hdr) AS t2_hdr,
             MAX(t3_hdr) AS t3_hdr,
             MAX(t4_hdr) AS t4_hdr,
             MAX(t5_hdr) AS t5_hdr,
             MAX(t6_hdr) AS t6_hdr,
             MAX(t7_hdr) AS t7_hdr,
             MAX(t8_hdr) AS t8_hdr,
             SUM(t1_amount) AS t1_amount,
             SUM(t2_amount) AS t2_amount,
             SUM(t3_amount) AS t3_amount,
             SUM(t4_amount) AS t4_amount,
             SUM(t5_amount) AS t5_amount,
             SUM(t6_amount) AS t6_amount,
             SUM(t7_amount) AS t7_amount,
             SUM(t8_amount) AS t8_amount,
             @V_User_Name AS AM_cReportUser,
             @V_Corp_Name AS AM_cCompany,
             @V_Report_Title AS AM_cTitle,
             CASE
               WHEN @P_Print_Params = 1 THEN
                 @V_Param_Str
               ELSE
                 ''
             END AS paramStr
      INTO   #tbltxsum
      FROM   (SELECT    #tbltx.client_name,
                        #tbltx.proj_name,
                        @V_Mindate AS period_begin,
                        @V_Maxdate AS period_end,
                        #tbltx.due_date,
                        ssn,
                        ssn_masked,
                        employee_name,
                        CASE
                          WHEN #tblxc.rownum = 1 THEN
                            #tblxc.x401_description
                          ELSE
                            NULL
                        END AS t1_hdr,
                        CASE
                          WHEN #tblxc.rownum = 2 THEN
                            #tblxc.x401_description
                          ELSE
                            NULL
                        END AS t2_hdr,
                        CASE
                          WHEN #tblxc.rownum = 3 THEN
                            #tblxc.x401_description
                          ELSE
                            NULL
                        END AS t3_hdr,
                        CASE
                          WHEN #tblxc.rownum = 4 THEN
                            #tblxc.x401_description
                          ELSE
                            NULL
                        END AS t4_hdr,
                        CASE
                          WHEN #tblxc.rownum = 5 THEN
                            #tblxc.x401_description
                          ELSE
                            NULL
                        END AS t5_hdr,
                        CASE
                          WHEN #tblxc.rownum = 6 THEN
                            #tblxc.x401_description
                          ELSE
                            NULL
                        END AS t6_hdr,
                        CASE
                          WHEN #tblxc.rownum = 7 THEN
                            #tblxc.x401_description
                          ELSE
                            NULL
                        END AS t7_hdr,
                        CASE
                          WHEN #tblxc.rownum = 8 THEN
                            #tblxc.x401_description
                          ELSE
                            NULL
                        END AS t8_hdr,
                        CASE
                          WHEN #tblxc.rownum = 1 THEN
                            #tbltx.x401_amount
                          ELSE
                            0
                        END AS t1_amount,
                        CASE
                          WHEN #tblxc.rownum = 2 THEN
                            #tbltx.x401_amount
                          ELSE
                            0
                        END AS t2_amount,
                        CASE
                          WHEN #tblxc.rownum = 3 THEN
                            #tbltx.x401_amount
                          ELSE
                            0
                        END AS t3_amount,
                        CASE
                          WHEN #tblxc.rownum = 4 THEN
                            #tbltx.x401_amount
                          ELSE
                            0
                        END AS t4_amount,
                        CASE
                          WHEN #tblxc.rownum = 5 THEN
                            #tbltx.x401_amount
                          ELSE
                            0
                        END AS t5_amount,
                        CASE
                          WHEN #tblxc.rownum = 6 THEN
                            #tbltx.x401_amount
                          ELSE
                            0
                        END AS t6_amount,
                        CASE
                          WHEN #tblxc.rownum = 7 THEN
                            #tbltx.x401_amount
                          ELSE
                            0
                        END AS t7_amount,
                        CASE
                          WHEN #tblxc.rownum = 8 THEN
                            #tbltx.x401_amount
                          ELSE
                            0
                        END AS t8_amount
              FROM      #tbltx
              LEFT JOIN #tblxc ON #tbltx.client_name = #tblxc.client_name
                                  AND #tbltx.proj_name = #tblxc.proj_name
                                  AND #tbltx.x401_description = #tblxc.x401_description) tx
      GROUP  BY
        client_name,
        proj_name,
        ssn

      -- 	update null col headers
      UPDATE #tbltxsum
      SET    t1_hdr = h.t1_hdr,
             t2_hdr = h.t2_hdr,
             t3_hdr = h.t3_hdr,
             t4_hdr = h.t4_hdr,
             t5_hdr = h.t5_hdr,
             t6_hdr = h.t6_hdr,
             t7_hdr = h.t7_hdr,
             t8_hdr = h.t8_hdr
      FROM   #tbltxsum t
             INNER JOIN(SELECT client_name,
                               proj_name,
                               MAX(CASE
                                     WHEN #tblxc.rownum = 1 THEN
                                       #tblxc.x401_description
                                     ELSE
                                       NULL
                                   END) AS t1_hdr,
                               MAX(CASE
                                     WHEN #tblxc.rownum = 2 THEN
                                       #tblxc.x401_description
                                     ELSE
                                       NULL
                                   END) AS t2_hdr,
                               MAX(CASE
                                     WHEN #tblxc.rownum = 3 THEN
                                       #tblxc.x401_description
                                     ELSE
                                       NULL
                                   END) AS t3_hdr,
                               MAX(CASE
                                     WHEN #tblxc.rownum = 4 THEN
                                       #tblxc.x401_description
                                     ELSE
                                       NULL
                                   END) AS t4_hdr,
                               MAX(CASE
                                     WHEN #tblxc.rownum = 5 THEN
                                       #tblxc.x401_description
                                     ELSE
                                       NULL
                                   END) AS t5_hdr,
                               MAX(CASE
                                     WHEN #tblxc.rownum = 6 THEN
                                       #tblxc.x401_description
                                     ELSE
                                       NULL
                                   END) AS t6_hdr,
                               MAX(CASE
                                     WHEN #tblxc.rownum = 7 THEN
                                       #tblxc.x401_description
                                     ELSE
                                       NULL
                                   END) AS t7_hdr,
                               MAX(CASE
                                     WHEN #tblxc.rownum = 8 THEN
                                       #tblxc.x401_description
                                     ELSE
                                       NULL
                                   END) AS t8_hdr
                        FROM   #tblxc
                        GROUP  BY
                         client_name,
                         proj_name) h ON t.client_name = h.client_name
                                         AND t.proj_name = h.proj_name

      SELECT *
      FROM   #tbltxsum
      ORDER  BY
        client_name,
        proj_name,
        CASE
          WHEN @P_Sort_By = 'SSN' THEN
            ssn
          ELSE
            ''
        END,
        employee_name,
        ssn

      IF OBJECT_ID('tempdb..#tblPeriodKeys') IS NOT NULL
        DROP TABLE #tblperiodkeys

      IF OBJECT_ID('tempdb..#tblKeys') IS NOT NULL
        DROP TABLE #tblkeys

      IF OBJECT_ID('tempdb..#tblTx') IS NOT NULL
        DROP TABLE #tbltx

      IF OBJECT_ID('tempdb..#tblTx2') IS NOT NULL
        DROP TABLE #tbltx2

      IF OBJECT_ID('tempdb..#tblXc') IS NOT NULL
        DROP TABLE #tblxc

      IF OBJECT_ID('tempdb..#tblXc2') IS NOT NULL
        DROP TABLE #tblxc2

      IF OBJECT_ID('tempdb..#tblTxSum') IS NOT NULL
        DROP TABLE #tbltxsum
  END





GO
