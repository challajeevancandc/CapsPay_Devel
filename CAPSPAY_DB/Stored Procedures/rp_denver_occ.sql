SET QUOTED_IDENTIFIER OFF

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [Capspay].[rp_denver_occ] @pWorkState_from   VARCHAR(2),
                                           @pWorkState_to     VARCHAR(2),
                                           @pResState_from    VARCHAR(2),
                                           @pResState_to      VARCHAR(2),
                                           @pOffice           VARCHAR(50),
                                           @pClient_from      VARCHAR(50),
                                           @pClient_to        VARCHAR(50),
                                           @pProject_from     VARCHAR(50),
                                           @pProject_to       VARCHAR(50),
                                           @pInvoiceDate_from VARCHAR(50),
                                           @pInvoiceDate_to   VARCHAR(50),
                                           @pCheckDate_from   VARCHAR(50),
                                           @pCheckDate_to     VARCHAR(50),
                                           @pWorkDate_from    VARCHAR(50),
                                           @pWorkDate_to      VARCHAR(50),
                                           @pAggregateBy      VARCHAR(3),
                                           @pSortBy           VARCHAR(50),
                                           @peor              SMALLINT,
                                           @pUserId           BIGINT,
                                           @pPrintParams      SMALLINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_Print_Params VARCHAR(MAX)
      DECLARE @Sql NVARCHAR(MAX)

      --Handling empty string and zeoroes
      IF @pWorkState_from = ''
        SET @pWorkState_from = NULL;

      IF @pWorkState_to = ''
        SET @pWorkState_to = NULL;

      IF @pResState_from = ''
        SET @pResState_from = NULL;

      IF @pResState_to = ''
        SET @pResState_to = NULL;

      IF @pOffice = ''
        SET @pOffice = NULL;

      IF @pClient_from = ''
        SET @pClient_from = NULL;

      IF @pClient_to = ''
        SET @pClient_to = NULL;

      IF @pProject_from = ''
        SET @pProject_from = NULL;

      IF @pProject_to = ''
        SET @pProject_to = NULL;

      IF @pInvoiceDate_from = ''
        SET @pInvoiceDate_from = NULL;

      IF @pInvoiceDate_to = ''
        SET @pInvoiceDate_to = NULL;

      IF @pCheckDate_from = ''
        SET @pCheckDate_from = NULL;

      IF @pCheckDate_to = ''
        SET @pCheckDate_to = NULL;

      IF @pWorkDate_from = ''
        SET @pWorkDate_from = NULL;

      IF @pWorkDate_to = ''
        SET @pWorkDate_to = NULL;

      IF @pAggregateBy = ''
        SET @pAggregateBy = NULL;

      SET @pWorkState_from = ''''
                             + REPLACE(@pWorkState_from, ',', ''',''')
                             + ''''

      CREATE TABLE #tmp_work_state
        (
           work_state VARCHAR(2)
        )

      SET @Sql='INSERT INTO #tmp_work_state Select '
               + REPLACE(@pWorkState_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@pClient_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@pProject_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      IF isnull(CONVERT(VARCHAR, @peor), '') = '' -- running from CR, not Application
        -- SET peor = '1';
        BEGIN
            SET @pWorkState_from = ''
            SET @pWorkState_from = ''
            SET @pResState_from = ''
            SET @pResState_to = ''
            SET @pOffice = ''
            SET @pClient_from = 'ANONYMOUS CONTENT - ANON01'
            SET @pClient_from = 'ANONYMOUS CONTENT - ANON01'
            SET @pProject_from = '90062'
            SET @pProject_from = '90062'
            SET @pInvoiceDate_from = ''
            SET @pInvoiceDate_to = ''
            SET @pCheckDate_from = ''
            SET @pCheckDate_to = ''
            SET @pWorkDate_from = ''
            SET @pWorkDate_to = ''
            SET @pAggregateBy = '(1)'
            SET @pSortBy = 'EMPLOYEE NAME'
            SET @peor = 1
            SET @pUserId = 8
        END

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @V_Print_Params = ''

      IF @peor IS NOT NULL
        SET @V_Print_Params = concat(@V_Print_Params, 'Corp: ', (SELECT corp_name
                                                                 FROM   Capspay.Aa_eor
                                                                 WHERE  eor_id = @peor), ';    ')

      IF @pWorkState_from IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Work State: ', (SELECT STUFF((SELECT DISTINCT
                                                                                                concat(';', tws.work_state)
                                                                                         FROM   #tmp_work_state tws
                                                                                         FOR XML PATH('')), 1, 1, '') AS work_state), ';    ')
        END

      IF @pResState_from IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Residence State: ', @pResState_from)

            IF @pResState_to IS NOT NULL
               AND @pResState_to != @pResState_from
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', @pResState_to, ';    ')
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @pOffice IS NOT NULL
        SET @V_Print_Params = concat(@V_Print_Params, 'Office: ', @pOffice)
      ELSE
        SET @V_Print_Params = concat(@V_Print_Params, ';    ')

      IF @pClient_from IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                            concat(';', icl.am_customer_num)
                                                                                     FROM   Capspay.Cl_client icl
                                                                                     JOIN   #tmp_client_id tc ON tc.client_id = icl.client_id
                                                                                     ORDER  BY
                                                                                      concat(';', icl.am_customer_num)
                                                                                     FOR XML PATH ('')), 1, 1, '') AS Client_name), ';    ')
        END

      IF @pProject_from IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Job: ', (SELECT DISTINCT
                                                                           STUFF((SELECT DISTINCT
                                                                                         concat(';', icl.proj_name)
                                                                                  FROM   Capspay.Cl_project icl
                                                                                  JOIN   #tmp_project_id tp ON tp.project_id = icl.project_id
                                                                                  ORDER  BY
                                                                                   concat(';', icl.proj_name)
                                                                                  FOR XML PATH ('')), 1, 1, '') AS Proj_Name), ';    ')
        END

      IF @pInvoiceDate_from IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Invoice Date: ', format(CONVERT(DATE, @pInvoiceDate_from), 'MM/dd/yyyy'))

            IF @pInvoiceDate_to IS NOT NULL
               AND @pInvoiceDate_to != @pInvoiceDate_from
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', format(CONVERT(DATE, @pInvoiceDate_to), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @pCheckDate_from IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Check Date: ', format(CONVERT(DATE, @pCheckDate_from), 'MM/dd/yyyy'))

            IF @pCheckDate_to IS NOT NULL
               AND @pCheckDate_to != @pCheckDate_from
              SET @V_Print_Params =concat(@V_Print_Params, ' to ', format(CONVERT(DATE, @pCheckDate_to), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @pWorkDate_from IS NOT NULL
        BEGIN
            SET @V_Print_Params =concat(@V_Print_Params, 'Work Date: ', format(CONVERT(DATE, @pWorkDate_from), 'MM/dd/yyyy'))

            IF @pWorkDate_to IS NOT NULL
               AND @pWorkDate_to != @pWorkDate_from
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', format(CONVERT(DATE, @pWorkDate_to), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @pAggregateBy IS NOT NULL
        SET @V_Print_Params = concat(@V_Print_Params, 'Aggregate By: ', @pAggregateBy)
      ELSE
        SET @V_Print_Params = concat(@V_Print_Params, ';    ')

      IF @pSortBy IS NOT NULL
        SET @V_Print_Params = concat(@V_Print_Params, 'Sort By: ', @pSortBy)
      ELSE
        SET @V_Print_Params =concat(@V_Print_Params, ';    ')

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
                 SUM(isnull(tc_ded.amount, 0)) AS ndedamt
      FROM       Capspay.Tc_timecard_deduction tc_ded
      INNER JOIN Capspay.Pr_deduction_type ded_type ON tc_ded.deduction_type_id = ded_type.deduction_type_id
                                                       AND tc_ded.is_deleted = 0
                                                       AND tc_ded.is_not_taken = 0
                                                       AND ded_type.is_deleted = 0
      INNER JOIN Capspay.Tc_timecard_header tch ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                   AND tch.is_deleted = 0
      LEFT JOIN  Capspay.Ps_pay_sheet pps ON tch.pay_sheet_id = pps.pay_sheet_id
                                             AND pps.is_deleted = 0
      LEFT JOIN  Capspay.Pr_invoice_group invg ON pps.invoice_group_id = invg.invoice_group_id
                                                  AND invg.is_deleted = 0
      LEFT JOIN  Capspay.Cl_project cp ON invg.project_id = cp.project_id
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
             FROM       Capspay.Tc_timecard_header tch
             INNER JOIN Capspay.Tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                         AND tcg.is_deleted = 0
             INNER JOIN Capspay.Pr_pay_type ppt ON tcg.pay_type_id = ppt.pay_type_id
                                                   AND ppt.is_deleted = 0
                                                   AND tcg.is_deleted = 0
                                                   AND ppt.is_regular_pay = 1
             WHERE      (@pWorkState_from IS NULL
                          OR tcg.work_state IN (SELECT *
                                                FROM   #tmp_work_state))
                        AND (@pWorkDate_from IS NULL
                              OR tcg.work_start_date BETWEEN @pWorkDate_from AND @pWorkDate_to)
             UNION ALL
             SELECT     tch.eor_employee_id,
                        tch.pay_sheet_id,
                        tco.timecard_header_id,
                        tco.other_pay_total_gross AS pay_amount
             FROM       Capspay.Tc_timecard_header tch
             INNER JOIN Capspay.Tc_other_pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                    AND tco.is_deleted = 0
             INNER JOIN Capspay.Pr_pay_type ppt ON tco.pay_type_id = ppt.pay_type_id
                                                   AND ppt.is_deleted = 0
                                                   AND tco.is_deleted = 0
                                                   AND ppt.is_regular_pay = 1
             WHERE      (@pWorkState_from IS NULL
                          OR tco.work_state IN (SELECT *
                                                FROM   #tmp_work_state))
                        AND (@pWorkDate_from IS NULL
                              OR tco.other_pay_date BETWEEN @pWorkDate_from AND @pWorkDate_to)
              UNION ALL
              SELECT     tch.eor_employee_id,
                         tch.pay_sheet_id,
                         tce.timecard_header_id,
                         tce.expense_amount AS pay_amount
              FROM       Capspay.Tc_timecard_header tch
              INNER JOIN Capspay.Tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                   AND tce.is_deleted = 0
              INNER JOIN Capspay.Pr_pay_type ppt ON tce.pay_type_id = ppt.pay_type_id
                                                    AND ppt.is_deleted = 0
                                                    AND tce.is_deleted = 0
                                                    AND ppt.is_regular_pay = 1
              WHERE      (@pWorkState_from IS NULL
                           OR tce.work_state IN (SELECT *
                                                 FROM   #tmp_work_state))
                         AND (@pWorkDate_from IS NULL
                               OR tce.expense_date BETWEEN @pWorkDate_from AND @pWorkDate_to)) earnings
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
      concat(emp_master.last_name, ', ', emp_master.first_name, ' ', emp_master.middle_initial) AS cempname,
      concat('xxx', '-', 'xx', '-', isnull(SUBSTRING(emp_master.ssn, 6, 4), 'xxxx')) AS cssn,
      isnull(emp_corp.fed_id, NULL) AS cfedid,
      isnull(emp_corp.addr_line_1, NULL) AS cempyco,
      -- additional columns for AM variables
      concat(isnull((ss_user.first_name), ''), ' ', isnull((ss_user.last_name), '')) AS AM_cReportUser,
      eor.corp_name AS AM_cCompany,
      'Denver Occupational Tax Report' AS AM_cTitle,
      CASE
        WHEN @pPrintParams = 1 THEN
          @V_Print_Params
        ELSE
          ''
      END AS paramStr
      FROM            Capspay.Pr_invoice_group invg
      INNER JOIN      Capspay.Pr_invoice inv ON invg.invoice_group_id = inv.invoice_group_id
                                                AND inv.is_deleted = 0
                                                AND invg.is_deleted = 0
      INNER JOIN      Capspay.Pa_batch pb ON inv.invoice_id = pb.invoice_id
                                             AND pb.is_deleted = 0
      INNER JOIN      Capspay.Cl_client cc ON invg.client_id = cc.client_id
                                              AND cc.is_deleted = 0
      INNER JOIN      Capspay.Cl_project cp ON invg.project_id = cp.project_id
                                               AND cp.is_deleted = 0
      LEFT JOIN       Capspay.Cl_client_prod_job_num cpjn ON cp.client_prod_job_num_id = cpjn.client_prod_job_num_id
                                                             AND cpjn.is_deleted = 0
      INNER JOIN      Capspay.Ps_pay_sheet pps ON invg.invoice_group_id = pps.invoice_group_id
                                                  AND pps.is_deleted = 0
      INNER JOIN      Capspay.Em_project_employee proj_emp ON pps.project_employee_id = proj_emp.project_employee_id
                                                              AND proj_emp.is_deleted = 0
      INNER JOIN      Capspay.Em_employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                    AND cl_emp.is_deleted = 0
      INNER JOIN      Capspay.Eo_eor_employee emp ON pps.eor_employee_id = emp.eor_employee_id
                                                     AND emp.is_deleted = 0
      INNER JOIN      Capspay.Eo_eor_employee_master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                                   AND emp_master.is_deleted = 0
      INNER JOIN      Capspay.Eo_eor_employee_address emp_addr ON emp.eor_employee_id = emp_addr.eor_employee_id
                                                                  AND emp_addr.is_deleted = 0
      INNER JOIN      Capspay.Aa_employee_type emp_type ON emp.employee_type_id = emp_type.employee_type_id
                                                           AND emp_type.is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_eor_loan_out_corp emp_corp ON emp.eor_loan_out_corp_id = emp_corp.eor_loan_out_corp_id
                                                               AND emp_corp.is_deleted = 0
      LEFT JOIN       Capspay.Aa_eor eor ON invg.eor_id = eor.eor_id
                                            AND eor.is_deleted = 0
      LEFT JOIN       Capspay.Ax_office ofc ON pb.office_id = ofc.office_id
                                               AND ofc.is_deleted = 0
      LEFT JOIN       Capspay.Sys_security_user ss_user ON ss_user.security_user_id = @pUserId
                                                           AND ss_user.is_deleted = 0
      WHERE           invg.eor_id = @peor
                      AND (@pResState_from IS NULL
                            OR emp_addr.[state] = @pResState_from
                            OR emp_addr.[state] = @pResState_to)
                      AND (@pOffice IS NULL
                            OR ofc.office_id = @pOffice)
                      AND (@pClient_from IS NULL
                            OR cc.client_id IN (SELECT client_id
                                                FROM   #tmp_client_id))
                      AND (@pProject_from IS NULL
                            OR cp.project_id IN (SELECT project_id
                                                 FROM   #tmp_project_id))
                      AND (@pInvoiceDate_from IS NULL
                            OR invg.pay_date BETWEEN @pInvoiceDate_from AND @pInvoiceDate_to)
                      AND (@pCheckDate_from IS NULL
                            OR pps.pay_date BETWEEN @pCheckDate_from AND @pCheckDate_to)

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
                 isnull(td.ndedamt, 0) AS ded,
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
      --CASE @pAggregateBy WHEN '(1)' THEN cjobno ELSE NULL END, 
      --CASE @pAggregateBy WHEN '(1)' THEN cjobname ELSE NULL END, 
      --CASE @pAggregateBy WHEN '(1)' THEN ccustno WHEN '(2)' THEN ccustno ELSE NULL END, cssn, cempname, cfedid, cempyco
      ORDER  BY
        ccompany,
        cjobname,
        CASE @pSortBy
          WHEN 'SSN' THEN
            cssn
          ELSE
            NULL
        END,
        CASE @pSortBy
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
