SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE  PROCEDURE [CapsPay].[rp_workmans_comp_common] @P_Work_State        VARCHAR(50),
                                                @P_Res_State         VARCHAR(50),
                                                @P_Client_From      VARCHAR(50),
                                                @P_Client_To        VARCHAR(50),
                                                @P_Project_From     VARCHAR(50),
                                                @P_Project_To       VARCHAR(50),
                                                @P_WCCode_From      VARCHAR(50),
                                                @P_WCCode_To        VARCHAR(50),
                                                @P_Invoice_Date_From VARCHAR(50),
                                                @P_Invoice_Date_To   VARCHAR(50),
                                                @P_Print_Params      VARCHAR(1),
                                                @P_Eor_Id              VARCHAR(50),
                                                @P_User_Id           VARCHAR(50)
AS
    SPROC:

    BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_Param_Str  VARCHAR(8000)
      DECLARE @V_User_Name  VARCHAR(100)
      DECLARE @V_Logo_Path  VARCHAR(8000)
      DECLARE @V_Corp_Name  VARCHAR(100)
      DECLARE @V_Report_Title  VARCHAR(100)
	  DECLARE @Sql NVARCHAR(Max);

      IF isnull(@P_Eor_Id, '') = '57' -- running from CR (dev mode)
        BEGIN
            SET @P_Work_State = 'AL'
            SET @P_Res_State = NULL
            SET @P_Client_From = NULL
            SET @P_Client_To = NULL
            SET @P_Project_From = NULL
            SET @P_Project_To = NULL
            SET @P_WCCode_From = NULL
            SET @P_WCCode_To = NULL
            SET @P_Invoice_Date_From = '2014-01-01'
            SET @P_Invoice_Date_To = '2014-01-31'
            SET @P_Eor_Id = 1
            SET @P_User_Id = 1779
        END

      --
      --	temp tables and variables
      --
      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tCommon') IS NOT NULL
        DROP TABLE #tCommon

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys

      IF OBJECT_ID('tempdb..#tmpGross') IS NOT NULL
        DROP TABLE #tmpGross
		
      --IF OBJECT_ID('tempdb..#tmpRes') IS NOT NULL
      --  DROP TABLE #tmpRes
		      IF OBJECT_ID('tempdb..#tmpWC') IS NOT NULL
        DROP TABLE #tmpWC
      IF OBJECT_ID('tempdb..#wc_State_effective') IS NOT NULL
        DROP TABLE #wc_State_effective

      IF OBJECT_ID('tempdb..#tmpGross_final') IS NOT NULL
        DROP TABLE #tmpGross_final

      IF OBJECT_ID('tempdb..#tmpWC_final') IS NOT NULL
        DROP TABLE #tmpWC_final

	       IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql
      ----------------------------------------------------------------------------------------------------
      SET @V_Param_Str  = ''

      IF @P_Work_State IS NOT NULL
        SET @V_Param_Str  = concat(@V_Param_Str , 'Work State: ', @P_Work_State, ';    ')

      IF @P_Res_State IS NOT NULL
        SET @V_Param_Str  = concat(@V_Param_Str , 'Res State: ', @P_Res_State, ';    ')

      IF @P_Client_From IS NOT NULL
        BEGIN
            SET @V_Param_Str  = concat(@V_Param_Str , 'Client: ', @P_Client_From)

            IF @P_Client_To IS NOT NULL
               AND @P_Client_To != @P_Client_From
              SET @V_Param_Str  = concat(@V_Param_Str , ' to ', @P_Client_To, ';    ')
            ELSE
              SET @V_Param_Str  = CONCAT(@V_Param_Str , ';    ')
        END

      IF @P_Project_From IS NOT NULL
        BEGIN
            SET @V_Param_Str  = concat(@V_Param_Str , 'Project: ', @P_Project_From)

            IF @P_Project_To IS NOT NULL
               AND @P_Project_To != @P_Project_From
              SET @V_Param_Str  = concat(@V_Param_Str , ' to ', @P_Project_To, ';    ')
            ELSE
              SET @V_Param_Str  = CONCAT(@V_Param_Str , ';    ')
        END

      IF @P_WCCode_From IS NOT NULL
        BEGIN
            SET @V_Param_Str  = concat(@V_Param_Str , 'Workers Comp Code: ', @P_WCCode_From)

            IF @P_WCCode_To IS NOT NULL
               AND @P_WCCode_To != @P_WCCode_From
              SET @V_Param_Str  = concat(@V_Param_Str , @P_WCCode_To, ';   ')
            ELSE
              SET @V_Param_Str  = CONCAT(@V_Param_Str , ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str  = concat(@V_Param_Str , 'Invoice Date: ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Param_Str  = concat(@V_Param_Str , ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyy'), ';    ')
            ELSE
              SET @V_Param_Str  = CONCAT(@V_Param_Str , ';    ')
        END

      SET @V_User_Name  = (SELECT concat(isnull(usr.first_Name, ''), ' ', isnull(usr.last_name, ''))
                            FROM   CapsPay.sys_security_user usr
                            WHERE  usr.Security_User_Id = @P_User_Id)
      SET @V_Logo_Path  = (SELECT isnull(logo_path, '')
                             FROM   CapsPay.aa_eor
                             WHERE  Eor_Id = @P_Eor_Id
                                    AND Is_Deleted = 0)
      SET @V_Corp_Name  = (SELECT corp_name
                             FROM   CapsPay.aa_eor
                             WHERE  Eor_Id = @P_Eor_Id
                                    AND Is_Deleted = 0)
      SET @V_Report_Title  = 'Workmans Compensation Report'

      CREATE TABLE #tCommon
        (
           cstate        VARCHAR(50),
           cstatename    VARCHAR(50),
           cwcgrp        VARCHAR(10),
           cgrpdesc      VARCHAR(40),
           lotpremium    SMALLINT,
           cexpacct      VARCHAR(30),
           cliaacct      VARCHAR(30),
           cwccode       VARCHAR(10),
           ccodedesc     VARCHAR(40),
           nrate         DECIMAL(16, 2),
           cempno        VARCHAR(10),
           cempname      VARCHAR(50),
           nhrs          DECIMAL(16, 2),
           nwages        DECIMAL(16, 2),
           nexclot       DECIMAL(16, 2),
           nwchrs        DECIMAL(16, 2),
           nwcwages      DECIMAL(16, 2),
           namount       DECIMAL(16, 2),
           nexwages      DECIMAL(16, 2),
           cfedid        VARCHAR(50),
           cempyco       VARCHAR(50),
           nunits        DECIMAL(18, 2),
           cP001col      VARCHAR(50),
           cP005col      VARCHAR(50),
           cP010col      VARCHAR(50),
           cP015col      VARCHAR(50),
           cP020col      VARCHAR(50),
           nP001paid     DECIMAL(18, 2),
           nP005paid     DECIMAL(18, 2),
           nP010paid     DECIMAL(18, 2),
           nP015paid     DECIMAL(18, 2),
           nP020paid     DECIMAL(18, 2),
           eor_corp_name VARCHAR(50),
           parameters    VARCHAR(1000),
           user_name     VARCHAR(100)
        )

      --
      --  effective dated WC rates
      --
      SELECT ws.Wc_Group_Id,
             ws.Wc_Code_Id,
             MAX(wcc.wc_code) AS wc_code,
             ws.State,
             MAX(ws.effective_date) AS effective_date
      INTO   #wc_State_effective
      FROM   CapsPay.pr_invoice_group ig
             INNER JOIN CapsPay.pr_invoice inv ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                          AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.pa_batch pb ON inv.Invoice_Id = pb.Invoice_Id
                                          AND pb.Is_Deleted = 0
             INNER JOIN CapsPay.cl_project proj ON pb.Project_Id = proj.Project_Id
             INNER JOIN CapsPay.cl_client cli ON proj.Client_Id = cli.Client_Id
             INNER JOIN CapsPay.cf_wc_state ws ON COALESCE(ig.Wc_Group_Id, proj.Wc_Group_Id, cli.Wc_Group_Id) = ws.Wc_Group_Id
             INNER JOIN CapsPay.cf_wc_code wcc ON ws.Wc_Code_Id = wcc.Wc_Code_Id
      WHERE  ig.Eor_Id = @P_Eor_Id
             AND (@P_Invoice_Date_From IS NULL
                   OR (ig.pay_date >= @P_Invoice_Date_From
                       AND ig.pay_date <= @P_Invoice_Date_To))
             AND (@P_Client_From IS NULL
                   OR (cli.client_id IN (SELECT * FROM #tmp_client_id)))
             AND (@P_Project_From IS NULL
                   OR (proj.project_id IN (SELECT * FROM #tmp_project_id)))
             AND (@P_Work_State IS NULL
                   OR (ws.State = @P_Work_State))
             AND ig.is_sent_to_accounting = 1
             AND CONVERT(DATE, ws.effective_date) <= ig.pay_date
             AND ws.Is_Employee_Workers_Comp = 0
      GROUP  BY
        ws.Wc_Group_Id,
        ws.Wc_Code_Id,
        ws.State --,wcc.wc_code
      --
      --	keys
      --	
      SELECT ig.Invoice_Group_Id AS idInvoice_group,
             ps.pay_sheet_id AS idPay_sheet,
             ps.Eor_Employee_Id,
			 tch.Project_Employee_Id AS idProject_employee,
             inv.invoice_id AS idInvoice,
             tch.batch_id AS idBatch,
             tch.Timecard_Header_Id AS idTimecard_header,
             tcg.work_state,
             MAX(st.state_code) AS state,
             isnull(MAX(tcg.Schedule_Occupation_Id), 0) AS idScheduleOccupation,
             MIN(CASE
                   WHEN tch_adj.is_negative_adjustment = 1 THEN
                     NULL
                   ELSE
                     tcg.work_start_date
                 END) AS min_work_date,
             MAX(CASE
                   WHEN tch_adj.is_negative_adjustment = 1 THEN
                     NULL
                   ELSE
                     tcg.work_end_date
                 END) AS max_work_date,
             MAX(wcState.Wc_Code_Id) AS idwcCode,
             SUM(CASE
                   WHEN tcg.is_compable = 1 THEN
                     CASE
                       WHEN tcg.actual_work_hours > 0 THEN
                         tcg.actual_work_hours
                       ELSE
                         tcg.G_Hours
                     END
                   ELSE
                     0
                 END) AS CompableHours,
             SUM(CASE
                   WHEN tcg.actual_work_hours > 0 THEN
                     tcg.actual_work_hours
                   ELSE
                     tcg.G_Hours
                 END) AS TotalHours,
             SUM(CASE
                   WHEN tcg.is_compable = 1
                 -- REMOVE COMMENTS BELOW
                 THEN
                     CASE
                       WHEN wcGroup.is_ot_premium = 0 THEN
                         tcg.G_Gross
                       WHEN tcg.is_expense = 1 THEN
                         tcg.G_Gross
                       WHEN tcg.actual_work_hours = 0
                            AND tcg.G_Hours = 0 THEN
                         tcg.G_Gross
                       WHEN tcg.Pay_Type_Code = '940'
                             OR tcg.Pay_Type_Code = '47' THEN
                         tcg.G_Gross
                       WHEN tcg.Pay_Type_Code = '950' THEN
                         (tcg.G_Gross * 0.666667)
                       WHEN tcg.pay_rate = tcg.hourly_pay_rate
                            AND tch.rate_units = 'D'
                            AND tchType.timecard_type != 'HRC'
                            AND tcg.scale = 1 THEN
                         tcg.G_Gross
                       WHEN tch.rate_units = 'W'
                            AND tcg.actual_work_hours = 1
                            AND tchType.timecard_type != 'HRC' THEN
                         tcg.G_Gross
                       WHEN tcg.actual_work_hours > 0 THEN
                         (tcg.actual_work_hours * tcg.hourly_pay_rate)
                       WHEN tcg.scale = 1 THEN
                         tcg.G_Gross
                       WHEN tcg.scale > 1 THEN
                         (tcg.G_Gross / tcg.Scale)
                       ELSE
                         (tcg.G_Hours * tcg.Hourly_Pay_Rate)
                     END
                   ELSE
                     0
                 END) AS CompableAmount,
             SUM(isnull(tcg.G_Gross, 0)) AS TotalAmount,
             SUM(CASE
                   WHEN (payType.is_expense = 0
                         AND payType.is_holiday = 0
                         AND payType.is_vacation = 0)
                        AND tch.rate_units = 'H' THEN
                     isnull(tcg.G_Hours, 0)
                   WHEN payType.is_expense = 0
                        AND payType.is_holiday = 0
                        AND payType.is_vacation = 0 THEN
                     isnull(tcg.Actual_Work_Hours, 0)
                   ELSE
                     0
                 END) AS total_hours,
             CAST(0 AS DECIMAL(18, 2)) AS excluded_ot,
             SUM(CASE
                   WHEN (tcg.Pay_Type_Code = 'REG') THEN
                     tcg.G_Gross
                   ELSE
                     0
                 END) AS reg_pay,
             SUM(CASE
                   WHEN (tcg.pay_type_code = 'OREG'
                         AND (tcg.G_Mult >= 150
                              AND tcg.G_Mult < 200)) THEN
                     tcg.G_Gross
                   ELSE
                     0
                 END) AS ot15_pay,
             SUM(CASE
                   WHEN (tcg.pay_type_code = 'OREG'
                         AND (tcg.G_Mult >= 200
                              AND tcg.G_Mult < 300)) THEN
                     tcg.G_Gross
                   ELSE
                     0
                 END) AS ot20_pay,
             SUM(CASE
                   WHEN (tcg.pay_type_code = 'OREG'
                         AND tcg.G_Mult >= 300) THEN
                     tcg.G_Gross
                   ELSE
                     0
                 END) AS ot30_pay,
             SUM(CASE
                   WHEN (NOT(tcg.Pay_Type_Code = 'REG'
                              OR tcg.pay_type_code = 'OREG')) THEN
                     tcg.G_Gross
                   ELSE
                     0
                 END) AS other_pay
      INTO   #tmpGross
      FROM   CapsPay.pr_invoice_group ig
             INNER JOIN CapsPay.pr_invoice inv ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                          AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.pa_batch pb ON inv.Invoice_Id = pb.Invoice_Id
                                          AND pb.Is_Deleted = 0
             INNER JOIN CapsPay.cl_project proj ON pb.Project_Id = proj.Project_Id
             INNER JOIN CapsPay.cl_client cli ON proj.Client_Id = cli.Client_Id
             INNER JOIN CapsPay.Tc_Timecard_Header tch ON pb.Batch_Id = tch.Batch_Id
                                               AND tch.Is_Deleted = 0
			 LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tch_adj ON tch_adj.Timecard_Header_Id = tch.Timecard_Header_Id
		AND tch_adj.Is_Deleted = 0
             INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                     AND tcg.Is_Deleted = 0
             INNER JOIN CapsPay.pr_pay_type payType ON payType.Pay_Type_Id = tcg.Pay_Type_Id

             INNER JOIN CapsPay.su_location loc ON tcg.Location_Id = loc.Location_Id
             INNER JOIN CapsPay.ps_pay_sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                              AND ps.Is_Deleted = 0
             LEFT JOIN CapsPay.eo_eor_employee_address res_addr ON ps.Eor_Employee_Address_Res_Id = res_addr.Eor_Employee_Address_Id
             INNER JOIN CapsPay.eo_eor_employee eor_emp ON ps.Eor_Employee_Id = eor_emp.Eor_Employee_Id
             INNER JOIN CapsPay.em_project_employee proj_emp ON tch.Project_Employee_Id = proj_emp.Project_Employee_Id
             INNER JOIN CapsPay.em_employee emp ON proj_emp.Employee_Id = emp.Employee_Id
             LEFT OUTER JOIN CapsPay.eo_eor_employee_w4_fed w4fed ON ps.Eor_Employee_W4_Fed_Id = w4fed.Eor_Employee_W4_Fed_Id
                                                             AND w4fed.Is_Deleted = 0
             LEFT JOIN CapsPay.eo_eor_loan_out_corp loanOut ON ps.Eor_Loan_Out_Corp_Id = loanOut.Eor_Loan_Out_Corp_Id
             INNER JOIN CapsPay.aa_employee_type etype ON ps.Employee_Type_Id = etype.Employee_Type_Id
                                                  AND etype.Is_Deleted = 0
			 INNER JOIN CapsPay.Tc_Timecard_Type tchType ON tchType.Timecard_Type_Id = tch.Timecard_Type_Id
             INNER JOIN CapsPay.pr_tax_states st ON st.State_Code = CASE
                                                         WHEN tcg.Work_State = 'WA' THEN
                                                           'WA'
                                                         WHEN cli.is_force_wc_on_res = 1
                                                              AND COALESCE(w4fed.is_specify_sui_state, 0) = 1
                                                              AND w4fed.sui_state != 'WA' THEN
                                                           w4fed.sui_state
                                                         WHEN cli.is_force_wc_on_res = 1
                                                              AND res_addr.country = 'US'
                                                              AND res_addr.state != 'WA' THEN
                                                           res_addr.state
                                                         WHEN COALESCE(tcg.Geocode, '') <= ' '
                                                              AND COALESCE(w4fed.is_specify_sui_state, 0) = 1
                                                              AND w4fed.sui_state != 'WA' THEN
                                                           w4fed.sui_state
                                                         WHEN COALESCE(tcg.geocode, '') <= ' '
                                                              AND res_addr.country = 'US'
                                                              AND res_addr.state != 'WA' THEN
                                                           res_addr.state
                                                         WHEN COALESCE(tcg.geocode, '') <= ' '
                                                              AND res_addr.country != 'US' THEN
                                                           'XX'
                                                         ELSE
                                                           tcg.work_state
                                                       END
             INNER JOIN CapsPay.hg_schedule_occupation occ ON tcg.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                                                      AND occ.Is_Deleted = 0
             LEFT JOIN CapsPay.ax_work_comp_def wcdef ON proj.Contract_Type_Id = wcdef.Contract_Type_Id
                                                 AND occ.wcomp_type_code = wcdef.work_comp_type
                                                 AND wcdef.Is_Deleted = 0
             LEFT JOIN CapsPay.ax_work_comp_mapping wcmap ON wcdef.Ax_Work_Comp_Def_Id = wcmap.Ax_Work_Comp_Def_Id
                                                     AND st.State_Code = wcmap.state
                                                     AND wcmap.Is_Deleted = 0
             LEFT JOIN CapsPay.cf_wc_group wcGroup ON wcGroup.Wc_Group_Id = COALESCE(ig.Wc_Group_Id, proj.Wc_Group_Id, cli.Wc_Group_Id)
                                              AND (etype.employee_type != 'CORP'
                                                    OR wcGroup.is_exclude_corp = 0)
                                              AND wcGroup.is_active = 1
                                              AND wcGroup.Is_Deleted = 0
             LEFT JOIN #wc_State_effective ON wcGroup.Wc_Group_Id = #wc_State_effective.Wc_Group_Id
                                              AND wcmap.am_wcomp_code = #wc_State_effective.wc_code
                                              AND st.State_Code = #wc_State_effective.State
             LEFT JOIN CapsPay.cf_wc_state wcState ON #wc_State_effective.Wc_Group_Id = wcState.Wc_Group_Id
                                              AND #wc_State_effective.Wc_Code_Id = wcState.Wc_Code_Id
                                              AND #wc_State_effective.state = wcState.state
                                              AND #wc_State_effective.effective_date = wcState.effective_date
                                              AND wcState.Is_Deleted = 0
                                              AND wcState.Is_Employee_Workers_Comp = 0
             LEFT JOIN CapsPay.cf_wc_code wcCode ON wcState.Wc_Code_Id = wcCode.Wc_Code_Id
      WHERE  (ig.Eor_Id = @P_Eor_Id
             AND (@P_Client_From IS NULL
                   OR (cli.client_id IN (SELECT * FROM #tmp_client_id)))
             AND (@P_Project_From IS NULL
                   OR (proj.project_id IN (SELECT * FROM #tmp_project_id)))
              --    AND (pBatch_from IS NULL OR (batch.idBatch >= pBatch_from AND batch.idBatch <= pBatch_to))
              AND (@P_Invoice_Date_From IS NULL
                    OR (ig.pay_date >= @P_Invoice_Date_From
                        AND ig.pay_date <= @P_Invoice_Date_To))
              --    AND (pWorkDate_from IS NULL OR (tcg.work_start_date >= pWorkDate_from AND tcg.work_start_date <= pWorkDate_to))
              --    AND (pSSN_from IS NULL OR (sheet.ssn >= pSSN_from AND sheet.ssn <= pSSN_to))
              AND (@P_Work_State IS NULL
                    OR (tcg.work_state = @P_Work_State))
              AND (@P_Res_State IS NULL
                    OR (res_addr.state = @P_Res_State))
              AND (@P_WCCode_From IS NULL
                    OR (wcCode.wc_code >= @P_WCCode_From
                        AND wcCode.wc_code <= @P_WCCode_To))
              AND ig.is_sent_to_accounting = 1
              AND ig.Is_Deleted = 0)
      GROUP  BY
        ig.Invoice_Group_Id,
        ps.Eor_Employee_Id,
        ps.Pay_Sheet_Id,
        inv.Invoice_Id,
        tch.batch_id,
        tch.Timecard_Header_Id,
        tch.Project_Employee_Id,
        tcg.work_state,
        wcGroup.wc_group,
        wcCode.wc_code

      SELECT t1.*,
             cwg.wc_group AS wc_group,
             cwg.description AS wc_grp_descript,
             cwg.is_ot_premium AS isExcludeOtPremium,
             cwg.is_exclude_corp AS isExcludeCorpGroup,
             cwg.exp_gl_acct AS exp_acct,
             cwg.lia_gl_acct AS liab_acct,
             wcState.is_exclude_corp AS isExcludeCorp,
             wcState.is_based_on_hours AS isBasedOnHours,
             CASE
               WHEN t1.work_state != 'WA' THEN
                 wcState.rate
               ELSE
                 0.00
             END AS wcRate,
             wcState.limit AS wclimit,
             COALESCE(cwc.wc_code, 'N/A') AS wc_code,
             isnull(cwc.description, 'No WC Code available') AS wc_code_descript,
             emp.SSN AS SSN,
             concat('xxx-xx-', SUBSTRING(emp.SSN, 6, 4)) AS SSN_masked,
             emp.SSN AS emp_no,
             concat(emp.last_name, ', ', emp.first_name, ' ', emp.middle_initial) AS emp_name,
             loanOut.fed_id AS fedid,
             loanOut.corp_name AS empyco,
             ps.Eor_Loan_Out_Corp_Id AS ideor_loan_out_corp
      INTO   #tmpGross_final
      FROM   #tmpGross t1
             INNER JOIN CapsPay.pr_invoice_group ig ON ig.Invoice_Group_Id = t1.idInvoice_group
             INNER JOIN CapsPay.eo_eor_employee eo ON eo.Eor_Employee_Id = t1.Eor_Employee_Id
			 INNER JOIN CapsPay.Eo_Eor_Employee_Master emp ON emp.Eor_Employee_Master_Id = eo.Eor_Employee_Master_Id
             INNER JOIN CapsPay.ps_pay_sheet ps ON ps.Pay_Sheet_Id = t1.idPay_sheet
             LEFT JOIN CapsPay.eo_eor_loan_out_corp loanOut ON ps.Eor_Loan_Out_Corp_Id = loanOut.Eor_Loan_Out_Corp_Id
                                                       AND loanOut.Is_Deleted = 0
             INNER JOIN CapsPay.cl_client cl ON cl.Client_Id = ig.Client_Id
             INNER JOIN CapsPay.cf_wc_group cwg ON cwg.Wc_Group_Id = cl.Wc_Group_Id
             INNER JOIN CapsPay.cf_wc_code cwc ON cwc.Wc_Code_Id = t1.idwcCode
             LEFT JOIN #wc_State_effective ON cwg.Wc_Group_Id = #wc_State_effective.Wc_Group_Id
                                              AND cwc.wc_code = #wc_State_effective.wc_code
                                              AND t1.state = #wc_State_effective.state
             LEFT JOIN CapsPay.cf_wc_state wcState ON #wc_State_effective.Wc_Group_Id = wcState.Wc_Group_Id
                                              AND #wc_State_effective.Wc_Code_Id = wcState.Wc_Code_Id
                                              AND #wc_State_effective.state = wcState.state
                                              AND #wc_State_effective.effective_date = wcState.effective_date
                                              AND wcState.Is_Deleted = 0
                                              AND wcState.Is_Employee_Workers_Comp = 0
                                              
      WHERE  ig.Is_Deleted = 0
             AND cl.Is_Deleted = 0
             AND cwg.Is_Deleted = 0
             AND cwc.Is_Deleted = 0
             AND eo.Is_Deleted = 0
             AND ps.Is_Deleted = 0

      --	
      --	keys
      --	
      SELECT DISTINCT
             idTimecard_header
      INTO   #tmpKeys
      FROM   #tmpGross

      --
      --	billed WC
      --
      SELECT ps.Eor_Employee_Id AS ideor_employee,
             ps.Pay_Sheet_Id,
             ps.Invoice_Group_Id,
             tch.Timecard_Header_Id,
             billing.work_state,
             MAX(billing.state) AS state,
             wcGroup.Wc_Group_Id,
             wcCode.Wc_Code_Id,
             -- ISNULL(wcGroup.wc_group, 'N/A') AS wc_group,            
             SUM(isnull(billing.Amount_Billed_On, 0)) AS wc_billed_on,
             SUM(isnull(billing.amount, 0)) AS wc_amount
      INTO   #tmpWC
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Header tch ON #tmpKeys.idTimecard_header= tch.Timecard_Header_Id
                                               AND tch.Is_Deleted = 0
             LEFT JOIN CapsPay.Vw_Timecard_Billing billing ON tch.Timecard_Header_Id = billing.Timecard_Header_Id
                                                      AND billing.Is_Deleted= 0
             INNER JOIN CapsPay.ps_pay_sheet ps ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                              AND ps.Is_Deleted = 0
             INNER JOIN CapsPay.pa_batch batch ON batch.Batch_Id = tch.Batch_Id
                                          AND batch.Is_Deleted = 0
             INNER JOIN CapsPay.cl_project proj ON batch.Project_Id = proj.Project_Id
             INNER JOIN CapsPay.cl_client cli ON proj.Client_Id = cli.Client_Id
             INNER JOIN CapsPay.pr_invoice_group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
             INNER JOIN CapsPay.cf_wc_code wcCode ON billing.Wc_Code_Id = wcCode.Wc_Code_Id
             INNER JOIN CapsPay.cf_wc_group wcGroup ON ig.Wc_Group_Id = wcGroup.Wc_Group_Id
             INNER JOIN CapsPay.cf_wc_code wcType ON billing.Wc_Code_Id = wcType.Wc_Code_Id
             LEFT JOIN #wc_State_effective ON wcGroup.Wc_Group_Id = #wc_State_effective.Wc_Group_Id
                                              AND billing.Wc_Code_Id = #wc_State_effective.Wc_Code_Id
                                              AND billing.work_state = #wc_State_effective.state
             LEFT JOIN CapsPay.cf_wc_state wcState ON #wc_State_effective.Wc_Group_Id = wcState.Wc_Group_Id
                                              AND #wc_State_effective.Wc_Code_Id = wcState.Wc_Code_Id
                                              AND #wc_State_effective.state = wcState.state
                                              AND #wc_State_effective.effective_date = wcState.effective_date
                                              AND wcState.Is_Deleted = 0
                                               AND wcState.Is_Employee_Workers_Comp = 0
             INNER JOIN CapsPay.eo_eor_employee eor_emp ON ps.Eor_Employee_Id = eor_emp.Eor_Employee_Id
             INNER JOIN CapsPay.em_project_employee proj_emp ON proj_emp.Project_Employee_Id = tch.Project_Employee_Id
             INNER JOIN CapsPay.em_employee emp ON proj_emp.Employee_Id = emp.Employee_Id
             LEFT JOIN CapsPay.eo_eor_employee_address eor_emp_addr ON ps.Eor_Employee_Address_Res_Id = eor_emp_addr.Eor_Employee_Address_Id
             LEFT JOIN CapsPay.eo_eor_loan_out_corp loanOut ON ps.Eor_Loan_Out_Corp_Id = loanOut.Eor_Loan_Out_Corp_Id
      WHERE  ig.Eor_Id = @P_Eor_Id
             AND billing.Line_Type = 'W'
             AND (@P_Work_State IS NULL
                   OR (CASE
                         WHEN isnull((billing.tk_work_state), '') != '' THEN
                           billing.tk_work_state
                         ELSE
                           (CASE
                              WHEN isnull((billing.work_state), '') != '' THEN
                                billing.work_state
                              ELSE
                                billing.state
                            END)
                       END = @P_Work_State))
             AND (@P_Res_State IS NULL
                   OR (eor_emp_addr.state = @P_Res_State))
             AND (@P_Client_From IS NULL
                   OR (cli.client_id IN (SELECT * FROM #tmp_client_id)))
             AND (@P_Project_From IS NULL
                   OR (proj.project_id IN (SELECT * FROM #tmp_project_id)))
             AND (@P_Invoice_Date_From IS NULL
                   OR (ig.pay_date >= @P_Invoice_Date_From
                       AND ig.pay_date <= @P_Invoice_Date_To))
             AND (@P_WCCode_From IS NULL
                   OR (wcCode.wc_code >= @P_WCCode_From
                       AND wcCode.wc_code <= @P_WCCode_To))
             AND (@P_Invoice_Date_From IS NULL
                   OR (ig.pay_date >= @P_Invoice_Date_From
                       AND ig.pay_date <= @P_Invoice_Date_To))
             AND ig.is_sent_to_accounting = 1
      GROUP  BY
        ps.Eor_Employee_Id,
        ps.Pay_Sheet_Id,
        ps.Invoice_Group_Id,
        tch.Timecard_Header_Id,
        billing.Work_State,
        wcGroup.Wc_Group_Id,
        wcCode.Wc_Code_Id,
        wcGroup.Wc_Group,
        wcCode.Wc_Code

      SELECT t1.*,
             isnull(wcGroup.wc_group, 'N/A') AS wc_group,
             wcGroup.description AS wc_grp_descript,
             wcGroup.is_ot_premium AS isExcludeOtPremium,
             wcGroup.is_exclude_corp AS isExcludeCorpGroup,
             wcGroup.exp_gl_acct AS exp_acct,
             wcGroup.lia_gl_acct AS liab_acct,
             wcState.is_exclude_corp AS isExcludeCorp,
             wcState.is_based_on_hours AS isBasedOnHours,
             CASE
               WHEN t1.work_state != 'WA' THEN
                 wcState.rate
               ELSE
                 0.00
             END AS wcRate,
             wcState.limit AS wclimit,
             isnull(wcCode.wc_code, 'N/A') AS wc_code,
             isnull(wcCode.description, 'No WC Code available') AS wc_code_descript,
             emp.SSN AS SSN,
             concat('xxx-xx-', SUBSTRING(emp.SSN, 6, 4)) AS SSN_masked,
             emp.SSN AS emp_no,
             concat(emp.last_name, ', ', emp.first_name, ' ', emp.middle_initial) AS emp_name,
             loanOut.fed_id AS fedid,
             loanOut.corp_name AS empyco
      INTO   #tmpWC_final
      FROM   #tmpWC t1
             INNER JOIN CapsPay.eo_eor_employee eo ON eo.Eor_Employee_Id = t1.ideor_employee
			 INNER JOIN CapsPay.Eo_Eor_Employee_Master emp ON emp.Eor_Employee_Master_Id = eo.Eor_Employee_Master_Id
             INNER JOIN CapsPay.ps_pay_sheet ps ON ps.Pay_Sheet_Id = t1.Pay_Sheet_Id
             LEFT JOIN CapsPay.eo_eor_loan_out_corp loanOut ON ps.Eor_Loan_Out_Corp_Id = loanOut.Eor_Loan_Out_Corp_Id
                                                       AND loanOut.Is_Deleted = 0
             INNER JOIN CapsPay.pr_invoice_group ig ON ig.Invoice_Group_Id = t1.Invoice_Group_Id
             INNER JOIN CapsPay.cl_client cl ON cl.Client_Id = ig.Client_Id
             INNER JOIN CapsPay.cf_wc_group wcGroup ON wcGroup.Wc_Group_Id = cl.Wc_Group_Id
             INNER JOIN CapsPay.cf_wc_code wcCode ON t1.Wc_Code_Id = wcCode.Wc_Code_Id
             LEFT JOIN #wc_State_effective ON wcGroup.Wc_Group_Id = #wc_State_effective.Wc_Group_Id
                                              AND t1.Wc_Code_Id = #wc_State_effective.Wc_Code_Id
                                              AND t1.work_state = #wc_State_effective.state
             LEFT JOIN CapsPay.cf_wc_state wcState ON #wc_State_effective.Wc_Group_Id = wcState.Wc_Group_Id
                                              AND #wc_State_effective.Wc_Code_Id = wcState.Wc_Code_Id
                                              AND #wc_State_effective.state = wcState.state
                                              AND #wc_State_effective.effective_date = wcState.effective_date
                                              AND wcState.Is_Deleted = 0
                                              AND wcState.Is_Employee_Workers_Comp = 0

      --
      --	pull results together
      --
      --INSERT INTO #tmpRes
      --            (ideor_employee,
      --             idTimecardHeader,
      --             wc_group,
      --             wc_grp_descript,
      --             isExcludeOtPremium,
      --             exp_acct,
      --             liab_acct,
      --             wc_code,
      --             wc_code_descript,
      --             wcRate,
      --             state,
      --             emp_no,
      --             emp_name,
      --             total_hours,
      --             total_wages,
      --             excluded_ot,
      --             CompableHours,
      --             CompableAmount,
      --             wc_billed_on,
      --             wc_amount,
      --             fedid,
      --             empyco,
      --             nunits,
      --             col1_label,
      --             col2_label,
      --             col3_label,
      --             col4_label,
      --             col5_label,
      --             reg_pay,
      --             ot15_pay,
      --             ot20_pay,
      --             ot30_pay,
      --             other_pay,
      --             eor_corp_name,
      --             parameters,
      --             user_name)
      SELECT DISTINCT
             t1.Eor_Employee_Id AS ideor_employee,
             t1.idTimecard_header,
             COALESCE(t2.wc_group, t1.wc_group) AS wc_group,
             COALESCE(t2.wc_grp_descript, t1.wc_grp_descript) AS wc_grp_descript,
             COALESCE(t2.isExcludeOtPremium, t1.isExcludeOtPremium) AS isExcludeOtPremium,
             COALESCE(t2.exp_acct, t1.exp_acct) AS exp_acct,
             COALESCE(t2.liab_acct, t1.liab_acct) AS liab_acct,
             COALESCE(t2.wc_code, t1.wc_code) AS wc_code,
             -- cdescript
             COALESCE(t2.wc_code_descript, t1.wc_code_descript) AS wc_code_descript,
             COALESCE(t2.wcRate, t1.wcRate) AS wcRate,
             COALESCE(t2.state, t1.state) AS state,
             COALESCE(t2.ssn, t1.ssn) AS emp_no,
             COALESCE(t2.emp_name, t1.emp_name) AS emp_name,
             ISNULL(t1.TotalHours, 0) AS total_hours,
             ISNULL(t1.TotalAmount, 0) AS total_wages,
             CASE
               WHEN COALESCE(t2.isExcludeOtPremium, t1.isExcludeOtPremium) = 1 THEN
                 ISNULL(t1.excluded_ot, 0)
               ELSE
                 0
             END AS excluded_ot,
             ISNULL(t1.CompableHours, 0) AS CompableHours,
             COALESCE(t2.wc_billed_on, t1.CompableAmount) AS CompableAmount,
             COALESCE(t2.wc_billed_on, t1.CompableAmount) AS wc_billed_on,
             ISNULL(t2.wc_amount, 0) AS wc_amount,
             COALESCE(t2.fedid, t1.fedid) AS fedid,
             COALESCE(t2.empyco, t1.empyco) AS empyco,
             ISNULL(t1.CompableHours, 0) AS nunits,
             'Reg Dol' AS col1_label,
             '1.5 Dol' AS col2_label,
             '2.0 Dol' AS col3_label,
             '3.0 Dol' AS col4_label,
             'Other Dol' AS col5_label,
             t1.reg_pay AS reg_pay,
             t1.ot15_pay AS ot15_pay,
             t1.ot20_pay AS ot20_pay,
             t1.ot30_pay AS ot30_pay,
             t1.other_pay AS other_pay,
             @V_Corp_Name  AS eor_corp_name,
             @V_Param_Str  AS parameters,
             @V_User_Name  AS user_name
		INTO #tmpRes
      FROM   #tmpGross_final t1
             LEFT JOIN #tmpWC_final t2 ON t1.idTimecard_header = t2.Timecard_Header_Id
                                          AND t1.work_state = t2.work_state
                                          AND t1.wc_group = t2.wc_group
                                          AND t1.wc_code = t2.wc_code
      ORDER  BY
        t1.Eor_Employee_Id


      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tCommon') IS NOT NULL
        DROP TABLE #tCommon

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys

      IF OBJECT_ID('tempdb..#tmpGross') IS NOT NULL
        DROP TABLE #tmpGross

      IF OBJECT_ID('tempdb..#tmpWC') IS NOT NULL
        DROP TABLE #tmpWC

      IF OBJECT_ID('tempdb..#wc_State_effective') IS NOT NULL
        DROP TABLE #wc_State_effective

      IF OBJECT_ID('tempdb..#tmpGross_final') IS NOT NULL
        DROP TABLE #tmpGross_final

      IF OBJECT_ID('tempdb..#tmpWC_final') IS NOT NULL
        DROP TABLE #tmpWC_final
  ----------------------------------------------------------------------------------------------------
  END 


GO


