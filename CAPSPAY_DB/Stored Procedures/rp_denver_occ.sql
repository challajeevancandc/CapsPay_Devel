SET QUOTED_IDENTIFIER OFF

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [Capspay].[rp_denver_occ] @P_Workstate_From    VARCHAR(MAX),
                                           @P_Workstate_To      VARCHAR(2),-- Dummy
                                           @P_Res_State_From    VARCHAR(2),
                                           @P_Res_State_To      VARCHAR(2),
                                           @P_Office_Id         INTEGER,
                                           @P_Client_From       VARCHAR(MAX),
                                           @P_Client_To         VARCHAR(50),-- Dummy
                                           @P_Project_From      VARCHAR(MAX),
                                           @P_Project_To        VARCHAR(50),-- Dummy
                                           @P_Invoice_Date_From DATE,
                                           @P_Invoice_Date_To   DATE,
                                           @P_Check_Date_From   DATE,
                                           @P_Check_Date_To     DATE,
                                           @P_Work_Date_From    DATE,
                                           @P_Work_Date_To      DATE,
                                           @P_Aggregate_By      VARCHAR(3),
                                           @P_Sort_By           VARCHAR(50),-- Employee name, SSN
                                           @P_Eor_Id            SMALLINT,
                                           @P_User_Id           INTEGER,
                                           @P_Print_Params      SMALLINT 
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_Print_Params VARCHAR(MAX)
      DECLARE @Sql NVARCHAR(MAX)

	 SET @P_Workstate_From = '''' + REPLACE(@P_Workstate_From, ',', ''',''')
                        + ''''

      CREATE TABLE #tmp_work_state
        (
           work_state VARCHAR(2)
        )

      SET @Sql='INSERT INTO #tmp_work_state Select '
               + REPLACE(@P_Workstate_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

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

      IF ISNULL(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from CR, not Application
        -- SET peor = '1';
        BEGIN
            SET @P_Workstate_From = ''
            SET @P_Workstate_From = ''
            SET @P_Res_State_From = ''
            SET @P_Res_State_To = ''
            SET @P_Office_Id = ''
            SET @P_Client_From = 'ANONYMOUS CONTENT - ANON01'
            SET @P_Client_From = 'ANONYMOUS CONTENT - ANON01'
            SET @P_Project_From = '90062'
            SET @P_Project_From = '90062'
            SET @P_Invoice_Date_From = ''
            SET @P_Invoice_Date_To = ''
            SET @P_Check_Date_From = ''
            SET @P_Check_Date_To = ''
            SET @P_Work_Date_From = ''
            SET @P_Work_Date_To = ''
            SET @P_Aggregate_By = '(1)'
            SET @P_Sort_By = 'EMPLOYEE NAME'
            SET @P_Eor_Id = 1
            SET @P_User_Id = 8
        END

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @V_Print_Params = ''

      IF @P_Eor_Id IS NOT NULL
        SET @V_Print_Params = CONCAT(@V_Print_Params, 'Corp: ', (SELECT corp_name
                                                                 FROM   Capspay.Aa_Eor
                                                                 WHERE  eor_id = @P_Eor_Id), ';    ')

      IF @P_Workstate_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = CONCAT(@V_Print_Params, 'Work State: ', (SELECT STUFF((SELECT DISTINCT
                                                                                                CONCAT(';', tws.work_state)
                                                                                         FROM   #tmp_work_state tws
                                                                                         FOR XML PATH('')), 1, 1, '') AS work_state), ';    ')
        END

      IF @P_Res_State_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = CONCAT(@V_Print_Params, 'Residence State: ', @P_Res_State_From)

            IF @P_Res_State_To IS NOT NULL
               AND @P_Res_State_To != @P_Res_State_From
              SET @V_Print_Params = CONCAT(@V_Print_Params, ' to ', @P_Res_State_To, ';    ')
            ELSE
              SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ')
        END

      IF @P_Office_Id IS NOT NULL
        SET @V_Print_Params = CONCAT(@V_Print_Params, 'Office: ', @P_Office_Id)
      ELSE
        SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ')

      IF @P_Client_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = CONCAT(@V_Print_Params, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                            CONCAT(';', icl.am_customer_num)
                                                                                     FROM   Capspay.Cl_Client icl
                                                                                     JOIN   #tmp_client_id tc ON tc.client_id = icl.client_id
                                                                                     ORDER  BY
                                                                                      CONCAT(';', icl.am_customer_num)
                                                                                     FOR XML PATH ('')), 1, 1, '') AS Client_name), ';    ')
        END

      IF @P_Project_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = CONCAT(@V_Print_Params, 'Job: ', (SELECT DISTINCT
                                                                           STUFF((SELECT DISTINCT
                                                                                         CONCAT(';', icl.proj_name)
                                                                                  FROM   Capspay.Cl_Project icl
                                                                                  JOIN   #tmp_project_id tp ON tp.project_id = icl.project_id
                                                                                  ORDER  BY
                                                                                   CONCAT(';', icl.proj_name)
                                                                                  FOR XML PATH ('')), 1, 1, '') AS Proj_Name), ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = CONCAT(@V_Print_Params, 'Invoice Date: ', FORMAT(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Print_Params = CONCAT(@V_Print_Params, ' to ', FORMAT(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ')
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = CONCAT(@V_Print_Params, 'Check Date: ', FORMAT(CONVERT(DATE, @P_Check_Date_From), 'MM/dd/yyyy'))

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @V_Print_Params =CONCAT(@V_Print_Params, ' to ', FORMAT(CONVERT(DATE, @P_Check_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ')
        END

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @V_Print_Params =CONCAT(@V_Print_Params, 'Work Date: ', FORMAT(CONVERT(DATE, @P_Work_Date_From), 'MM/dd/yyyy'))

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @V_Print_Params = CONCAT(@V_Print_Params, ' to ', FORMAT(CONVERT(DATE, @P_Work_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ')
        END

      IF @P_Aggregate_By IS NOT NULL
        SET @V_Print_Params = CONCAT(@V_Print_Params, 'Aggregate By: ', @P_Aggregate_By)
      ELSE
        SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ')

      IF @P_Sort_By IS NOT NULL
        SET @V_Print_Params = CONCAT(@V_Print_Params, 'Sort By: ', @P_Sort_By)
      ELSE
        SET @V_Print_Params =CONCAT(@V_Print_Params, ';    ')

      --  -----------------------------------
      --  Build Report Table
      --  -----------------------------------
      IF OBJECT_ID('tempdb..#tmp_deduction') IS NOT NULL
        DROP TABLE #tmp_deduction

      IF OBJECT_ID('tempdb..#tmp_amounts') IS NOT NULL
        DROP TABLE #tmp_amounts

      IF OBJECT_ID('tempdb..#tmp_working') IS NOT NULL
        DROP TABLE #tmp_working

      IF OBJECT_ID('tempdb..#tmp_final') IS NOT NULL
        DROP TABLE #tmp_final

      -- Create final report table
      CREATE TABLE #tmp_deduction
        (
           idclient          BIGINT,
           idproject         BIGINT,
           job_number        VARCHAR(20),
           idtimecard_header BIGINT,
           idpay_sheet       BIGINT,
           ideor_employee    BIGINT,
           ndedamt           DECIMAL(16, 2)
        )

      -- Get the deductions
      INSERT INTO #tmp_deduction
                  (idclient,
                   idproject,
                   job_number,
                   idtimecard_header,
                   idpay_sheet,
                   ideor_employee,
                   ndedamt)
      -- Denver tax, also called Occupational Privilege Tax
      SELECT     DISTINCT
                 cp.client_id,
                 cp.project_id,
                 cp.job_number,
                 MAX(tch.timecard_header_id) AS idTimecard_header,
                 MAX(pps.pay_sheet_id) AS idpay_sheet,
                 pps.eor_employee_id,
                 SUM(ISNULL(tc_ded.amount, 0)) AS ndedamt
      FROM       Capspay.Tc_Timecard_Deduction tc_ded
      INNER JOIN Capspay.Pr_Deduction_Type ded_type ON tc_ded.deduction_type_id = ded_type.deduction_type_id
                                                       AND tc_ded.is_deleted = 0
                                                       AND tc_ded.is_not_taken = 0
                                                       AND ded_type.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                   AND tch.is_deleted = 0
      LEFT JOIN  Capspay.Ps_Pay_Sheet pps ON tch.pay_sheet_id = pps.pay_sheet_id
                                             AND pps.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Invoice_Group invg ON pps.invoice_group_id = invg.invoice_group_id
                                                  AND invg.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Project cp ON invg.project_id = cp.project_id
                                          AND cp.is_deleted = 0
      WHERE      ded_type.deduction_type = 'OPT'
      GROUP      BY
        cp.client_id,
        cp.project_id,
        cp.job_number,
        pps.eor_employee_id

      -- Create Earnings table
      CREATE TABLE #tmp_amounts
        (
           ideor_employee    BIGINT,
           idpay_sheet       BIGINT,
           idtimecard_header BIGINT,
           npaid             DECIMAL(16, 2),
           npaidopen         DECIMAL(16, 2)
        )

      INSERT INTO #tmp_amounts
                  (ideor_employee,
                   idpay_sheet,
                   idtimecard_header,
                   npaid,
                   npaidopen)
      -- Gross wages
      SELECT earnings.eor_employee_id,
             earnings.pay_sheet_id,
             MIN(earnings.timecard_header_id) AS idTimecard_header,
             SUM(earnings.pay_amount) AS npaid,
             0 AS npaidopen
      FROM   (
             -- Regular Pay
             SELECT     tch.eor_employee_id,
                        tch.pay_sheet_id,
                        tcg.timecard_header_id,
                        tcg.g_gross AS pay_amount
             FROM       Capspay.Tc_Timecard_Header tch
             INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                         AND tcg.is_deleted = 0
             INNER JOIN Capspay.Pr_Pay_Type ppt ON tcg.pay_type_id = ppt.pay_type_id
                                                   AND ppt.is_deleted = 0
                                                   AND tcg.is_deleted = 0
                                                   AND ppt.is_regular_pay = 1
             WHERE      (@P_Workstate_From IS NULL
                          OR tcg.work_state IN (SELECT *
                                                FROM   #tmp_work_state))
                        AND (@P_Work_Date_From IS NULL
                              OR tcg.work_start_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To)
             UNION ALL
             SELECT     tch.eor_employee_id,
                        tch.pay_sheet_id,
                        tco.timecard_header_id,
                        tco.other_pay_total_gross AS pay_amount
             FROM       Capspay.Tc_Timecard_Header tch
             INNER JOIN Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                    AND tco.is_deleted = 0
             INNER JOIN Capspay.Pr_Pay_Type ppt ON tco.pay_type_id = ppt.pay_type_id
                                                   AND ppt.is_deleted = 0
                                                   AND tco.is_deleted = 0
                                                   AND ppt.is_regular_pay = 1
             WHERE      (@P_Workstate_From IS NULL
                          OR tco.work_state IN (SELECT *
                                                FROM   #tmp_work_state))
                        AND (@P_Work_Date_From IS NULL
                              OR tco.other_pay_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To)
              UNION ALL
              SELECT     tch.eor_employee_id,
                         tch.pay_sheet_id,
                         tce.timecard_header_id,
                         tce.expense_amount AS pay_amount
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                   AND tce.is_deleted = 0
              INNER JOIN Capspay.Pr_Pay_Type ppt ON tce.pay_type_id = ppt.pay_type_id
                                                    AND ppt.is_deleted = 0
                                                    AND tce.is_deleted = 0
                                                    AND ppt.is_regular_pay = 1
              WHERE      (@P_Workstate_From IS NULL
                           OR tce.work_state IN (SELECT *
                                                 FROM   #tmp_work_state))
                         AND (@P_Work_Date_From IS NULL
                               OR tce.expense_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To)) earnings
      GROUP  BY
        earnings.eor_employee_id,
        earnings.pay_sheet_id

      -- Build working table
      CREATE TABLE #tmp_working
        (
           -- Join IDs
           idpay_sheet     BIGINT,
           ideor_employee  BIGINT,
           ideor           BIGINT,
           idproject       BIGINT,
           idclient        BIGINT,
           idinvoice_group BIGINT,
           idinvoice       BIGINT,
           cjobno          VARCHAR(50),
           cjobtrans       BIGINT,
           ccustno         VARCHAR(50),
           ccompany        VARCHAR(100),
           cjobname        VARCHAR(50),
           cempno          VARCHAR(50),
           cempname        VARCHAR(50),
           cssn            VARCHAR(50),
           cfedid          VARCHAR(25),
           cempyco         VARCHAR(50),
           -- additional columns for AM variables    
           am_creportuser  VARCHAR(50),
           am_ccompany     VARCHAR(100),
           am_ctitle       VARCHAR(50),
           paramstr        VARCHAR(255)
        )

      INSERT INTO #tmp_working
                  (
      -- Join IDs
      idpay_sheet,
                   ideor_employee,
                   ideor,
                   idproject,
                   idclient,
                   idinvoice_group,
                   idinvoice,
                   cjobno,
                   cjobtrans,
                   ccustno,
                   ccompany,
                   cjobname,
                   cempno,
                   cempname,
                   cssn,
                   cfedid,
                   cempyco,
                   -- additional columns for AM variables    
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr)
      SELECT
      -- Pickup IDs
      pps.pay_sheet_id,
      emp.eor_employee_id,
      invg.eor_id,
      cp.project_id,
      cc.client_id,
      invg.invoice_group_id,
      inv.invoice_id,
      cp.job_number AS cjobno,
      pb.batch_id AS cjobtrans,
      cc.am_customer_num AS ccustno,
      cc.client_name AS ccompany,
      cp.proj_name AS cjobname,
      cl_emp.am_employee_num AS cempno,
      CONCAT(emp_master.last_name, ', ', emp_master.first_name, ' ', emp_master.middle_initial) AS cempname,
      CONCAT('xxx', '-', 'xx', '-', ISNULL(SUBSTRING(emp_master.ssn, 6, 4), 'xxxx')) AS cssn,
      ISNULL(emp_corp.fed_id, NULL) AS cfedid,
      ISNULL(emp_corp.addr_line_1, NULL) AS cempyco,
      -- additional columns for AM variables
      CONCAT(ISNULL((ss_user.first_name), ''), ' ', ISNULL((ss_user.last_name), '')) AS AM_cReportUser,
      eor.corp_name AS AM_cCompany,
      'Denver Occupational Tax Report' AS AM_cTitle,
      CASE
        WHEN @P_Print_Params = 1 THEN
          @V_Print_Params
        ELSE
          ''
      END AS paramStr
      FROM            Capspay.Pr_Invoice_Group invg
      INNER JOIN      Capspay.Pr_Invoice inv ON invg.invoice_group_id = inv.invoice_group_id
                                                AND inv.is_deleted = 0
                                                AND invg.is_deleted = 0
      INNER JOIN      Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                             AND pb.is_deleted = 0
      INNER JOIN      Capspay.Cl_Client cc ON invg.client_id = cc.client_id
                                              AND cc.is_deleted = 0
      INNER JOIN      Capspay.Cl_Project cp ON invg.project_id = cp.project_id
                                               AND cp.is_deleted = 0
      LEFT JOIN       Capspay.Cl_Client_Prod_Job_Num cpjn ON cp.client_prod_job_num_id = cpjn.client_prod_job_num_id
                                                             AND cpjn.is_deleted = 0
      INNER JOIN      Capspay.Ps_Pay_Sheet pps ON invg.invoice_group_id = pps.invoice_group_id
                                                  AND pps.is_deleted = 0
      INNER JOIN      Capspay.Em_Project_Employee proj_emp ON pps.project_employee_id = proj_emp.project_employee_id
                                                              AND proj_emp.is_deleted = 0
      INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                    AND cl_emp.is_deleted = 0
      INNER JOIN      Capspay.Eo_Eor_Employee emp ON pps.eor_employee_id = emp.eor_employee_id
                                                     AND emp.is_deleted = 0
      INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                                   AND emp_master.is_deleted = 0
      INNER JOIN      Capspay.Eo_Eor_Employee_Address emp_addr ON emp.eor_employee_id = emp_addr.eor_employee_id
                                                                  AND emp_addr.is_deleted = 0
      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                           AND emp_type.is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp emp_corp ON emp.eor_loan_out_corp_id = emp_corp.eor_loan_out_corp_id
                                                               AND emp_corp.is_deleted = 0
      LEFT JOIN       Capspay.Aa_Eor eor ON invg.eor_id = eor.eor_id
                                            AND eor.is_deleted = 0
      LEFT JOIN       Capspay.Ax_Office ofc ON pb.office_id = ofc.office_id
                                               AND ofc.is_deleted = 0
      LEFT JOIN       Capspay.Sys_Security_User ss_user ON ss_user.security_user_id = @P_User_Id
                                                           AND ss_user.is_deleted = 0
      WHERE           invg.eor_id = @P_Eor_Id
                      AND (@P_Res_State_From IS NULL
                            OR emp_addr.[state] = @P_Res_State_From
                            OR emp_addr.[state] = @P_Res_State_To)
                      AND (@P_Office_Id IS NULL
                            OR ofc.office_id = @P_Office_Id)
                      AND (@P_Client_From IS NULL
                            OR cc.client_id IN (SELECT *
                                                FROM   #tmp_client_id))
                      AND (@P_Project_From IS NULL
                            OR cp.project_id IN (SELECT *
                                                 FROM   #tmp_project_id))
                      AND (@P_Invoice_Date_From IS NULL
                            OR invg.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
                      AND (@P_Check_Date_From IS NULL
                            OR pps.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To)

      CREATE TABLE #tmp_final
        (
           ccustno        VARCHAR(50),
           cjobno         VARCHAR(50),-- Unused in report
           cssn           VARCHAR(25),
           cempname       VARCHAR(100),
           ccompany       VARCHAR(100),
           cjobname       VARCHAR(100),
           cfedid         VARCHAR(50),
           cempyco        VARCHAR(100),
           npaid          DECIMAL(16, 2),
           npaidopen      DECIMAL(16, 2),
           ded            DECIMAL(16, 2),
           -- additional columns for AM variables    
           am_creportuser VARCHAR(50),
           am_ccompany    VARCHAR(100),
           am_ctitle      VARCHAR(50),
           paramstr       VARCHAR(255)
        )

      INSERT INTO #tmp_final
                  (ccustno,
                   cjobno,
                   cssn,
                   cempname,
                   ccompany,
                   cjobname,
                   cfedid,
                   cempyco,
                   npaid,
                   npaidopen,
                   ded,
                   -- additional columns for AM variables    
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr)
      SELECT     DISTINCT
                 tw.ccustno,
                 tw.cjobno,
                 tw.cssn,
                 tw.cempname,
                 tw.ccompany,
                 tw.cjobname,
                 tw.cfedid,
                 tw.cempyco,
                 ta.npaid,
                 ta.npaidopen,
                 ISNULL(td.ndedamt, 0) AS ded,
                 -- additional columns for AM variables    
                 tw.am_creportuser,
                 tw.am_ccompany,
                 tw.am_ctitle,
                 tw.paramstr
      FROM       #tmp_working tw
      INNER JOIN #tmp_amounts ta ON tw.ideor_employee = ta.ideor_employee
                                    AND tw.idpay_sheet = ta.idpay_sheet
      LEFT JOIN  #tmp_deduction td ON tw.idclient = td.idclient
                                      AND tw.idproject = td.idproject
                                      AND tw.cjobno = td.job_number
                                      AND tw.ideor_employee = td.ideor_employee

      SELECT ccustno,
             cjobno,
             cssn,
             cempname,
             ccompany,
             cjobname,
             cfedid,
             cempyco,
             npaid,
             npaidopen,
             ded,
             -- additional columns for AM variables    
             am_creportuser,
             am_ccompany,
             am_ctitle,
             paramstr
      FROM   #tmp_final
      --GROUP BY 
      --CASE @P_Aggregate_By WHEN '(1)' THEN cjobno ELSE NULL END, 
      --CASE @P_Aggregate_By WHEN '(1)' THEN cjobname ELSE NULL END, 
      --CASE @P_Aggregate_By WHEN '(1)' THEN ccustno WHEN '(2)' THEN ccustno ELSE NULL END, cssn, cempname, cfedid, cempyco
      ORDER  BY
        ccompany,
        cjobname,
        CASE @P_Sort_By
          WHEN 'SSN' THEN
            cssn
          ELSE
            NULL
        END,
        CASE @P_Sort_By
          WHEN 'Employee Name' THEN
            cempname
          ELSE
            NULL
        END

      IF OBJECT_ID('tempdb..#tmp_work_state') IS NOT NULL
        DROP TABLE #tmp_work_state

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_deduction') IS NOT NULL
        DROP TABLE #tmp_deduction

      IF OBJECT_ID('tempdb..#tmp_amounts') IS NOT NULL
        DROP TABLE #tmp_amounts

      IF OBJECT_ID('tempdb..#tmp_working') IS NOT NULL
        DROP TABLE #tmp_working

      IF OBJECT_ID('tempdb..#tmp_final') IS NOT NULL
        DROP TABLE #tmp_final
  END

GO 
