SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_recoup] @P_Client_Id    VARCHAR(MAX),
                                       @P_Invoice_Num_From   VARCHAR(50),-- Recoup Invoice --
                                       @P_Invoice_Num_To     VARCHAR(50),
                                       @P_Invoice1_Num_From  VARCHAR(50),-- Credit Invoice --
                                       @P_Invoice1_Num_To    VARCHAR(50),
                                       @P_Invoice2_Num_From  VARCHAR(50),-- Original Invoice --
                                       @P_Invoice2_Num_To    VARCHAR(50),
                                       @P_Ssn_From       VARCHAR(50),
                                       @P_Ssn_To         VARCHAR(50),
                                       @P_Date_Range_From VARCHAR(50),
                                       @P_Date_Range_To   VARCHAR(50),
                                       @P_Radio_Button    VARCHAR(50),-- recoup status (active, inactive, deleted)
                                       @P_Aggregate_By    VARCHAR(50),-- SSN
                                       @P_Print_Params    SMALLINT,
                                       @P_Eor_Id            BIGINT,
                                       @P_User_Id         BIGINT
AS
    SPROC:

  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      -- Development
      DECLARE @V_Param_Str VARCHAR(8000)
      DECLARE @V_Sql NVARCHAR(Max);
      DECLARE @V_User_Name VARCHAR(8000)
      DECLARE @V_Eor VARCHAR(200)
      DECLARE @V_Report_Title VARCHAR(8000)

      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = '57' -- running from dev ide, not Application
        BEGIN
            SET @P_Client_Id = NULL
            SET @P_Ssn_From = NULL
            SET @P_Ssn_To = NULL
            SET @P_Date_Range_From = '2014-01-01'
            SET @P_Date_Range_To = '2014-12-31'
            SET @P_Aggregate_By = 'SSN'
            SET @P_Radio_Button = NULL
            SET @P_Print_Params = 1
            SET @P_Eor_Id = '1'
            SET @P_User_Id = 8
        END

	   --Handling empty string and zeoroes
        IF @P_Client_Id = ''
            SET @P_Client_Id = NULL;
        IF @P_Invoice_Num_From = ''
            SET @P_Invoice_Num_From = NULL;
        IF @P_Invoice_Num_To = ''
            SET @P_Invoice_Num_To = NULL;
        IF @P_Invoice1_Num_From = ''
            SET @P_Invoice1_Num_From = NULL;
        IF @P_Invoice1_Num_To = ''
            SET @P_Invoice1_Num_To = NULL;
        IF @P_Invoice2_Num_From = ''
            SET @P_Invoice2_Num_From = NULL;
        IF @P_Invoice2_Num_To = ''
            SET @P_Invoice2_Num_To = NULL;
        IF @P_Ssn_From = ''
            SET @P_Ssn_From = NULL;
        IF @P_Ssn_To = ''
            SET @P_Ssn_To = NULL;
        IF @P_Date_Range_From = ''
            SET @P_Date_Range_From = NULL;
        IF @P_Date_Range_To = ''
            SET @P_Date_Range_To = NULL;

	   --Handling empty to parameter
	   IF @P_Invoice_Num_To IS NULL SET @P_Invoice_Num_To=@P_Invoice_Num_From
	   IF @P_Invoice1_Num_To IS NULL SET @P_Invoice1_Num_To=@P_Invoice1_Num_From
	   IF @P_Invoice2_Num_To IS NULL SET @P_Invoice2_Num_To=@P_Invoice2_Num_From
	   IF @P_Ssn_To IS NULL SET @P_Ssn_To=@P_Ssn_From

	         ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpOrig') IS NOT NULL
        DROP TABLE #tmporig

      IF OBJECT_ID('tempdb..#tmpOrig1') IS NOT NULL
        DROP TABLE #tmporig1

      IF OBJECT_ID('tempdb..#tmpRecoup') IS NOT NULL
        DROP TABLE #tmprecoup

      IF OBJECT_ID('tempdb..#tmpRecoup2') IS NOT NULL
        DROP TABLE #tmprecoup2

      IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL
        DROP TABLE #tmpresult

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      --  -----------------------------------
      --  check for valid parameters/set defaults
      --  -----------------------------------
      IF @P_Aggregate_By IS NULL
        SET @P_Aggregate_By = 'SSN'

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @V_Param_Str = ''

	        CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @V_Sql='INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      IF @P_Client_Id IS NOT NULL
        BEGIN
			SET @V_Param_Str = concat(@V_Param_Str, 'Client: ',  (SELECT STUFF((SELECT DISTINCT
                                                                                                   concat(';', icl.Am_Customer_Num)
                                                                                            FROM   Capspay.Cl_Client icl
                                                                                            JOIN   #tmp_client_id ON #tmp_client_id.client_id = icl.client_id
                                                                                            ORDER  BY
                                                                                             concat(';', icl.Am_Customer_Num)
                                                                                            FOR Xml Path ('')), 1, 1, '') AS Client_name), ';    ')
        END

      IF @P_Invoice_Num_From IS NOT NULL
        BEGIN
            SET @V_Param_Str =concat(@V_Param_Str, 'Recoup Invoice: ', @P_Invoice_Num_From)

            IF @P_Invoice_Num_To IS NOT NULL
               AND @P_Invoice_Num_To != @P_Invoice_Num_From
              SET @V_Param_Str =concat(@V_Param_Str, ' to ', @P_Invoice_Num_To, ';    ')
            ELSE
              SET @V_Param_Str =concat(@V_Param_Str, ';    ')
        END

      IF @P_Invoice1_Num_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Credit Invoice: ', @P_Invoice1_Num_From)

            IF @P_Invoice1_Num_To IS NOT NULL
               AND @P_Invoice1_Num_To != @P_Invoice1_Num_From
              SET @V_Param_Str =concat(@V_Param_Str, ' to ', @P_Invoice1_Num_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Invoice2_Num_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Original Invoice: ', @P_Invoice2_Num_From)

            IF @P_Invoice2_Num_To IS NOT NULL
               AND @P_Invoice2_Num_To != @P_Invoice2_Num_From
              SET @V_Param_Str =concat(@V_Param_Str, ' to ', @P_Invoice2_Num_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Ssn_From IS NOT NULL
        BEGIN
            SET @V_Param_Str =concat(@V_Param_Str, 'SSN: ', @P_Ssn_From)

            IF @P_Ssn_To IS NOT NULL
               AND @P_Ssn_To != @P_Ssn_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Ssn_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Date_Range_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Date: ', format(CAST(@P_Date_Range_From AS DATETIME), 'MM/dd/yyyy'))

            IF @P_Date_Range_To IS NOT NULL
               AND @P_Date_Range_To != @P_Date_Range_From
              SET @V_Param_Str =concat(@V_Param_Str, ' to ', format(CAST(@P_Date_Range_To AS DATETIME), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Radio_Button IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Recoup Status: ',  CASE
                   WHEN @P_Radio_Button = 1 THEN
                     'Active'
				   WHEN @P_Radio_Button = 0 THEN
				   'Inactive'
				   WHEN @P_Radio_Button = 2 THEN
				   'Outstanding'
                   ELSE
                     'All'
					 END, ';    ')

      IF @P_Aggregate_By IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      SET @V_User_Name = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  usr.security_user_id = @P_User_Id)
      SET @V_Eor = (SELECT corp_name
                    FROM   Capspay.Aa_Eor
                    WHERE  eor_id = @P_Eor_Id
                           AND is_deleted = 0)
      SET @V_Report_Title = 'Recoup Report'


      ----------------------------------------------------------------------------------------------------
      --
      --	find emp deductions for recoups
      --
      SELECT     DISTINCT
                 emp_ded.eor_employee_deduction_id,
                 emp_ded.eor_employee_id AS ideor_employee,
                 concat(isnull(concat(emp.last_name, ', '), ''), isnull(emp.first_name, ''), isnull(concat(' ', emp.middle_initial), '')) AS employee_name,
                 CASE
                   WHEN LEN(isnull(CONVERT(VARCHAR, emp.ssn), '')) > 8 THEN
                     STUFF((STUFF(emp.ssn, 4, 0, '-')), 7, 0, '-')
                   ELSE
                     emp.ssn
                 END AS SSN,
                 'xxx-xx-' + SUBSTRING(emp.ssn, 6, 4) AS SSN_masked,
                 cli.am_customer_num AS am_customer_num,
                 CASE
                   WHEN isnull(CONVERT(VARCHAR, clAddr.production_company), '') != '' THEN
                     clAddr.production_company
                   ELSE
                     cli.client_name
                 END AS Client_Name,
                 ded_type.description AS ded_desc,
                 emp_ded.description AS emp_ded_desc,
                 emp_ded.calc_by AS calc_by,
                 emp_ded.cap_lifetime_amt AS recoup_amount,
                 emp_ded.effective_date AS effective_date,
                 CASE
                   WHEN isnull(emp_ded.is_active, 0) = 1 THEN
                     'Y'
                   ELSE
                     'N'
                 END AS is_active,
                 emp_ded.inactive_reason AS inactive_reason,
                 emp_ded.is_deleted AS emp_ded_deleted,
                 ig.eor_id AS ideor,
                 eor.corp_name AS eor_name,
                 ig.invoice_group_id AS ded_idInvoice_group,
                 ig.is_deleted AS ig_deleted,
                 ig.pay_date AS ded_pay_date,
                 inv.invoice_num AS ded_invoice_num,
                 NULL AS idTimecard_header
      INTO       #tmpkeys
      FROM       Capspay.Eo_Eor_Employee_Deduction emp_ded
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON emp_ded.eor_employee_id = eor_emp.eor_employee_id
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp ON emp.eor_employee_master_id = eor_emp.eor_employee_master_id
      INNER JOIN Capspay.Pr_Deduction_Type ded_type ON emp_ded.deduction_type_id = ded_type.deduction_type_id
      LEFT JOIN  Capspay.Pr_Invoice_Group ig ON emp_ded.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      LEFT JOIN  Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                          AND cli.is_deleted = 0 AND (@P_Client_Id IS NULL OR cli.Client_Id IN 
										  (@P_Client_Id))
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cli.client_id = clAddr.client_id
                                                             AND clAddr.addr_type = 'P'
                                                             AND clAddr.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header tch ON tch.batch_id = batch.batch_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON eor_emp.eor_id = eor.eor_id
                                       AND eor.is_deleted = 0
      WHERE      ig.eor_id = @P_Eor_Id
                 AND (@P_Client_Id IS NULL
                       OR (cli.client_id IN (SELECT *
                                             FROM   #tmp_client_id)))
                 AND (@P_Ssn_From IS NULL
                       OR (emp.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To))
                 AND (@P_Date_Range_From IS NULL
                       OR (emp_ded.effective_date >= @P_Date_Range_From
                           AND emp_ded.effective_date <= @P_Date_Range_To))
                 AND RTRIM(LTRIM(UPPER(ded_type.description))) LIKE 'RECOUP%'
                 AND ((@P_Radio_Button = '0'
                       AND emp_ded.is_active = 0)
                       OR (@P_Radio_Button = '1'
                           AND emp_ded.is_active = 1)
                       OR (isnull(@P_Radio_Button, '3') IN('2', '3'))-- outstanding or all
                     )

      --	
      --	original invoice
      --	
      SELECT     DISTINCT
                 #tmpkeys.ded_idinvoice_group,
                 tch.eor_employee_id,
                 invAdj.invoice_num,
                 format(igAdj.pay_date, 'MM/dd/yyyy') AS pay_date,
                 sheetAdj.check_number
      INTO       #tmporig1
      FROM       #tmpkeys
      INNER JOIN Capspay.Pr_Invoice_Group ig ON #tmpkeys.ded_idinvoice_group = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON ig.invoice_group_id = sheet.invoice_group_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tcHeaderAdj ON tch.Timecard_Header_Adjusted_From_Id = tcHeaderAdj.timecard_header_id
                                                           AND tcHeaderAdj.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheetAdj ON tcHeaderAdj.pay_sheet_id = sheetAdj.pay_sheet_id
                                                  AND sheetAdj.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batchAdj ON tcHeaderAdj.batch_id = batchAdj.batch_id
                                              AND batchAdj.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice invAdj ON batchAdj.invoice_id = invAdj.invoice_id
                                              AND invAdj.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group igAdj ON invAdj.invoice_group_id = igAdj.invoice_group_id
                                                   AND igAdj.is_deleted = 0

      --
      --	find TC deductions for Recoups
      --
      SELECT DISTINCT
             ded_idinvoice_group,
             o.eor_employee_id,
             STUFF((SELECT concat(',', invoice_num)
                    FROM   #tmporig1 i
                    WHERE  i.ded_idinvoice_group = o.ded_idinvoice_group
                           AND i.eor_employee_id = o.eor_employee_id
                    GROUP  BY
                     invoice_num
                    ORDER  BY
                     invoice_num
                    FOR Xml Path('')), 1, 1, '') AS orig_invoice_num,
             STUFF((SELECT concat(',', pay_date)
                    FROM   #tmporig1 i
                    WHERE  i.ded_idinvoice_group = o.ded_idinvoice_group
                           AND i.eor_employee_id = o.eor_employee_id
                    GROUP  BY
                     pay_date
                    ORDER  BY
                     pay_date
                    FOR Xml Path('')), 1, 1, '') AS orig_pay_date,
             STUFF((SELECT concat(',', check_number)
                    FROM   #tmporig1 i
                    WHERE  i.ded_idinvoice_group = o.ded_idinvoice_group
                           AND i.eor_employee_id = o.eor_employee_id
                    GROUP  BY
                     check_number
                    ORDER  BY
                     check_number
                    FOR Xml Path('')), 1, 1, '') AS orig_check_number
      INTO   #tmporig
      FROM   #tmporig1 o

      SELECT     row_number()
                   OVER(
                     ORDER BY MAX(emp_ded.eor_employee_deduction_id), MAX(ig.pay_date), ps.check_number) AS idRow,
                 NULL AS rowNum,
                 MAX(cli.am_customer_num) AS am_customer_num,
                 CASE
                   WHEN isnull(CONVERT(VARCHAR, MAX(clAddr.production_company)), '') != '' THEN
                     MAX(clAddr.production_company)
                   ELSE
                     MAX(cli.client_name)
                 END AS Client_Name,
                 #tmpkeys.ideor_employee,
                 MAX(emp_ded.eor_employee_deduction_id) AS ideor_employee_deduction,
                 MAX(ig.invoice_group_id) AS idInvoice_group,
                 MAX(inv.invoice_num) AS invoice_num,
                 MAX(ig.pay_date) AS pay_date,
                 MAX(ps.pay_sheet_id) AS idpay_sheet,
                 ps.check_number,
                 MAX(loan_out.corp_name) AS corp_name,
                 MAX(loan_out.fed_id) AS fed_id,
                 SUM(ded.amount) AS ded_amount
      INTO       #tmprecoup
      FROM       #tmpkeys
      INNER JOIN Capspay.Eo_Eor_Employee_Deduction emp_ded ON #tmpkeys.eor_employee_deduction_id = emp_ded.eor_employee_deduction_id
      INNER JOIN Capspay.Tc_Timecard_Deduction ded ON emp_ded.eor_employee_deduction_id = ded.eor_employee_deduction_id
                                                      AND ded.is_not_taken = 0
                                                      AND ded.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON ded.timecard_header_id = tch.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                          AND cli.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cli.client_id = clAddr.client_id
                                                             AND clAddr.addr_type = 'P'
                                                             AND clAddr.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON ps.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id,
                 (SELECT 0 AS SWA_ColAl) r
      WHERE      ig.is_sent_to_accounting = 1
      GROUP      BY
        #tmpkeys.ideor_employee,
        #tmpkeys.employee_name,
        ps.check_number
      HAVING
        SUM(ded.amount) <> 0
      ORDER      BY
        pay_date,
        ps.check_number

      SELECT *
      INTO   #tmprecoup2
      FROM   #tmprecoup;

      --
      --	rownumbers
      --
      UPDATE #tmprecoup
      SET    rownum = (SELECT COUNT(*)
                       FROM   #tmprecoup2 t2
                       WHERE  t2.ideor_employee_deduction = #tmprecoup.ideor_employee_deduction
                              AND t2.idrow <= #tmprecoup.idrow);

      --
      --	pull together emp deds and TC deds
      -- 
      SELECT    MAX(#tmpkeys.eor_name) AS eor_name,
                COALESCE(MAX(#tmpkeys.am_customer_num), MAX(#tmprecoup.am_customer_num)) AS am_customer_num,
                COALESCE(MAX(#tmpkeys.client_name), MAX(#tmprecoup.client_name)) AS Client_Name,
                COALESCE(#tmprecoup.pay_date, MAX(#tmpkeys.ded_pay_date)) AS tx_date,
                MAX(#tmpkeys.employee_name) AS employee_name,
                MAX(#tmpkeys.ssn) AS SSN,
                MAX(#tmpkeys.ideor_employee) AS ideor_employee,
                #tmpkeys.eor_employee_deduction_id,
                NULL AS idTimecard_header,
                #tmpkeys.emp_ded_deleted AS emp_ded_deleted,
                MAX(#tmporig.orig_invoice_num) AS orig_invoice_num,
                MAX(#tmporig.orig_pay_date) AS orig_pay_date,
                MAX(#tmporig.orig_check_number) AS orig_check_number,
                MAX(#tmpkeys.ded_pay_date) AS ded_pay_date,
                MAX(#tmpkeys.ded_idinvoice_group) AS ded_idInvoice_group,
                MAX(#tmpkeys.ded_invoice_num) AS ded_invoice_num,
                MAX(#tmpkeys.ded_desc) AS ded_desc,
                CASE
                  WHEN MAX(#tmpkeys.ded_idinvoice_group) IS NULL THEN
                    'User Generated'
                  ELSE
                    'System Generated'
                END AS emp_ded_desc,
                CASE
                  WHEN isnull(MAX(#tmprecoup.rownum), 1) = 1 THEN
                    SUM(#tmpkeys.recoup_amount)
                  ELSE
                    0
                END AS recoup_amount,
                MAX(#tmpkeys.effective_date) AS effective_date,
                MAX(#tmpkeys.is_active) AS is_active,
                MAX(#tmpkeys.inactive_reason) AS inactive_reason,
                isnull(MAX(#tmprecoup.rownum), 1) AS rowNum,
                MAX(#tmprecoup.idinvoice_group) AS idInvoice_group,
                MAX(#tmprecoup.invoice_num) AS invoice_num,
                #tmprecoup.pay_date AS pay_date,
                #tmprecoup.idpay_sheet AS idPay_sheet,
                #tmprecoup.check_number AS check_number,
                MAX(#tmprecoup.corp_name) AS corp_name,
                MAX(#tmprecoup.fed_id) AS fed_id,
                isnull(SUM(#tmprecoup.ded_amount), 0) AS ded_amount,
                MAX(@V_User_Name) AS AM_cReportUser,
                MAX(@V_Eor) AS AM_cCompany,
                MAX(@V_Report_Title) AS AM_cTitle,
                MAX(@V_Param_Str) AS paramStr
      INTO      #tmpresult
      FROM      #tmpkeys
      LEFT JOIN #tmprecoup ON #tmpkeys.eor_employee_deduction_id = #tmprecoup.ideor_employee_deduction
      LEFT JOIN #tmporig ON #tmpkeys.ideor_employee = #tmporig.eor_employee_id
                            AND #tmpkeys.ded_idinvoice_group = #tmporig.ded_idinvoice_group
      WHERE     (@P_Invoice_Num_From IS NULL
                  OR (#tmpkeys.ded_invoice_num >= @P_Invoice_Num_From
                      AND #tmpkeys.ded_invoice_num <= @P_Invoice_Num_To)) -- recoup
                AND (@P_Invoice1_Num_From IS NULL
                      OR (ded_invoice_num >= @P_Invoice1_Num_From
                          AND ded_invoice_num <= @P_Invoice1_Num_To)) -- credit
                AND (@P_Invoice2_Num_From IS NULL
                      OR (CHARINDEX(@P_Invoice2_Num_From, #tmporig.orig_invoice_num) > 0)) -- original
      GROUP     BY
        #tmpkeys.eor_employee_deduction_id,
        #tmprecoup.pay_date,
        #tmprecoup.idpay_sheet,
        #tmprecoup.check_number,
        #tmpkeys.emp_ded_deleted

      DELETE FROM #tmpresult
      WHERE  emp_ded_deleted != 0
             AND isnull(ded_amount, 0) = 0

      --
      -- 	delete 0 balance rows if 'Outstanding' selected
      --
      IF OBJECT_ID('tempdb..#tmpBal') IS NOT NULL
        DROP TABLE #tmpbal

      SELECT ideor_employee,
             SUM(isnull(recoup_amount, 0)) AS total_recoup_amount,
             SUM(isnull(ded_amount, 0)) AS total_recouped
      INTO   #tmpbal
      FROM   #tmpresult
      GROUP  BY
        ideor_employee

      DELETE FROM #tmpresult
      WHERE  (@P_Radio_Button = '2'
              AND ideor_employee IN(SELECT ideor_employee
                                    FROM   #tmpbal
                                    WHERE  total_recoup_amount - total_recouped = 0))

      --  -----------------------------------
      --  final sorted resultset
      --  -----------------------------------
      SELECT eor_name,
             am_customer_num,
             client_name,
             format(CAST(tx_date AS DATETIME), 'MM/dd/yyyy') AS tx_date,
             employee_name,
             ssn,
             ideor_employee,
             eor_employee_deduction_id AS ideor_employee_deduction,
             idtimecard_header,
             emp_ded_deleted,
             orig_invoice_num,
             orig_pay_date AS orig_pay_date,
             orig_check_number,
             format(CAST(ded_pay_date AS DATETIME), 'MM/dd/yyyy') AS ded_pay_date,
             ded_idinvoice_group,
             ded_invoice_num,
             ded_desc,
             emp_ded_desc,
             recoup_amount,
             format(effective_date, 'MM/dd/yyyy') AS effective_date,
             is_active,
             inactive_reason,
             rownum,
             idinvoice_group,
             invoice_num,
             pay_date,
             idpay_sheet,
             check_number,
             corp_name,
             fed_id,
             ded_amount,
             am_creportuser,
             am_ccompany,
             am_ctitle,
             paramstr
      FROM   #tmpresult
      ORDER  BY
        ssn,
        fed_id,
        employee_name,
        eor_employee_deduction_id,
        rownum,
        pay_date,
        idpay_sheet,
        check_number

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tmpOrig') IS NOT NULL
        DROP TABLE #tmporig

      IF OBJECT_ID('tempdb..#tmpOrig1') IS NOT NULL
        DROP TABLE #tmporig1

      IF OBJECT_ID('tempdb..#tmpRecoup') IS NOT NULL
        DROP TABLE #tmprecoup

      IF OBJECT_ID('tempdb..#tmpRecoup2') IS NOT NULL
        DROP TABLE #tmprecoup2

      IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL
        DROP TABLE #tmpresult
  ----------------------------------------------------------------------------------------------------
  END 
GO
