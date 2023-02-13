SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[rp_wagebrk] @P_Client_Id              VARCHAR(MAX),-- Customer or Client Number
                                       @P_Client_Prod_Job_Num_Id VARCHAR(MAX),-- Customer Job Number
                                       @P_Batch_From             BIGINT,-- transaction or batch number
                                       @P_Batch_To               BIGINT,-- transaction or batch number
                                       @P_Checkdate_From         DATE,-- Check date
                                       @P_Checkdate_To           DATE,-- Check date 
                                       @P_Workdate_From          DATE,-- Work date
                                       @P_Workdate_To            DATE,-- Work date
                                       @P_Sort_By                VARCHAR(50),-- Sort by
                                       @P_Eor_Id                 TINYINT,-- peor
                                       @P_User_Id                INT,-- User running report
                                       @P_Print_Params           TINYINT -- Report parameters
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Paramstr VARCHAR(Max)
      DECLARE @Sql NVARCHAR(Max)

      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from CR, not Application
        BEGIN
            SET @P_Client_Id = '5991'
            SET @P_Client_Prod_Job_Num_Id = '90062'
            SET @P_Batch_From = NULL
            SET @P_Batch_To = NULL
            SET @P_Checkdate_From = NULL
            SET @P_Checkdate_To = NULL
            SET @P_Workdate_From = NULL
            SET @P_Workdate_To = NULL
            SET @P_Sort_By = 'Job #'
            SET @P_Eor_Id = '1'
            SET @P_User_Id = '8'
            SET @P_Print_Params = '1'
        END

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_job_num') IS NOT NULL
        DROP TABLE #tmp_job_num

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_job_num
        (
           client_prod_job_num_id VARCHAR(15)
        )

      SET @Sql='INSERT INTO #tmp_job_num Select '
               + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @V_Paramstr = ''

      IF @P_Eor_Id IS NOT NULL
        SET @V_Paramstr = concat(@V_Paramstr, 'Corp: ', (SELECT Corp_name
                                                         FROM   CapsPay.Aa_Eor
                                                         WHERE  Eor_Id = @P_Eor_Id), ';    ')

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Paramstr = concat(@V_Paramstr, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                    concat(';', icl.am_customer_num)
                                                                             FROM   Capspay.Cl_Client icl
                                                                             JOIN   #tmp_client_id ON #tmp_Client_Id.client_id = icl.client_id
                                                                             ORDER  BY
                                                                              concat(';', icl.am_customer_num)
                                                                             FOR Xml Path ('')), 1, 1, '') AS Client_name), ';    ')
        END

      IF @P_Client_Prod_Job_Num_Id IS NOT NULL
        BEGIN
            SET @V_Paramstr = concat(@V_Paramstr, 'Job: ', (SELECT DISTINCT
                                                                   STUFF((SELECT DISTINCT
                                                                                 concat(';', icl.prod_job_num)
                                                                          FROM   Capspay.Cl_Client_Prod_Job_Num icl
                                                                          JOIN   #tmp_job_num ON #tmp_Job_Num.client_prod_job_num_id = icl.prod_job_num
                                                                          ORDER  BY
                                                                           concat(';', icl.prod_job_num)
                                                                          FOR Xml Path ('')), 1, 1, '') AS Prod_Job_Num), ';    ')
        END

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @V_Paramstr = concat(@V_Paramstr, 'Batch #: ', @P_Batch_From)

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @V_Paramstr = concat(@V_Paramstr, ' to ', @P_Batch_To, ';    ')
            ELSE
              SET @V_Paramstr = CONCAT(@V_Paramstr, ';    ')
        END

      IF @P_Checkdate_From IS NOT NULL
        BEGIN
            SET @V_Paramstr = concat(@V_Paramstr, 'Check Date: ', format(CONVERT(DATE, @P_Checkdate_From), 'MM/dd/yyyy'))

            IF @P_Checkdate_To IS NOT NULL
               AND @P_Checkdate_To != @P_Checkdate_From
              SET @V_Paramstr = concat(@V_Paramstr, ' to ', format(CONVERT(DATE, @P_Checkdate_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Paramstr = CONCAT(@V_Paramstr, ';    ')
        END

      IF @P_Workdate_From IS NOT NULL
        BEGIN
            SET @V_Paramstr = concat(@V_Paramstr, 'Work Date: ', format(CONVERT(DATE, @P_Workdate_From), 'MM/dd/yyyy'))

            IF @P_Workdate_To IS NOT NULL
               AND @P_Workdate_To != @P_Workdate_From
              SET @V_Paramstr = concat(@V_Paramstr, ' to ', format(CONVERT(DATE, @P_Workdate_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Paramstr = CONCAT(@V_Paramstr, ';    ')
        END

      IF @P_Sort_By IS NOT NULL
        SET @V_Paramstr = concat(@V_Paramstr, 'Sort By: ', @P_Sort_By)
      ELSE
        SET @V_Paramstr = CONCAT(@V_Paramstr, ';    ')

      -- Drop temp tables
      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tfinal

      SELECT *
      INTO   #tmp_gross_lines
      FROM   (SELECT     cl.client_id AS idclient,
                         proj.project_id AS idProject,
                         tch.pay_sheet_id AS idpay_sheet,
                         tch.batch_id AS idbatch,
                         tcg.work_start_date,
                         tcg.work_end_date,
                         tcg.g_gross AS pay_amount,
                         pt.description,
                         pt.is_overtime_pay,
                         pt.is_regular_pay,
                         sched_occ.description AS occ_description
              FROM       CapsPay.vw_tc_timecard_gross tcg
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcg.schedule_occupation_id
              INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                   AND pt.is_deleted = 0
              WHERE      (@P_Client_Id IS NULL
                           OR cl.client_id IN (SELECT *
                                               FROM   #tmp_client_id))
                         AND (@P_Client_Prod_Job_Num_Id IS NULL
                               OR proj.job_number IN (SELECT *
                                                      FROM   #tmp_job_num))
                         AND (@P_Batch_From IS NULL
                               OR pb.batch_id BETWEEN @P_Batch_From AND @P_Batch_To)
                         AND (@P_Checkdate_From IS NULL
                               OR ps.pay_date BETWEEN @P_Checkdate_From AND @P_Checkdate_To)
                         AND (@P_Workdate_From IS NULL
                               OR tcg.work_start_date BETWEEN @P_Workdate_From AND @P_Workdate_To)
                         AND sched_occ.occ_code IN ('EX', 'SI')
              UNION ALL
              SELECT     cl.client_id,
                         proj.project_id,
                         tch.pay_sheet_id,
                         tch.batch_id,
                         tce.expense_date AS Work_Start_Date,
                         tce.expense_date AS Work_End_Date,
                         tce.expense_amount AS pay_amount,
                         pt.[description],
                         pt.is_overtime_pay,
                         pt.is_regular_pay,
                         sched_occ.description AS occ_description
              FROM       CapsPay.vw_tc_expense tce
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tce.timecard_header_id
                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tce.schedule_occupation_id
              INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tce.pay_type_id
                                                   AND pt.is_deleted = 0
              WHERE      (@P_Client_Id IS NULL
                           OR cl.client_id IN (SELECT *
                                               FROM   #tmp_client_id))
                         AND (@P_Client_Prod_Job_Num_Id IS NULL
                               OR proj.job_number IN (SELECT *
                                                      FROM   #tmp_job_num))
                         AND (@P_Batch_From IS NULL
                               OR pb.batch_id BETWEEN @P_Batch_From AND @P_Batch_To)
                         AND (@P_Checkdate_From IS NULL
                               OR ps.pay_date BETWEEN @P_Checkdate_From AND @P_Checkdate_To)
                         AND (@P_Workdate_From IS NULL
                               OR tce.expense_date BETWEEN @P_Workdate_From AND @P_Workdate_To)
                         AND sched_occ.occ_code IN ('EX', 'SI')
              UNION ALL
              SELECT     cl.client_id AS idclient,
                         proj.project_id AS idProject,
                         tch.pay_sheet_id AS idpay_sheet,
                         tch.batch_id AS idbatch,
                         tco.other_pay_date AS Work_Start_Date,
                         tco.other_pay_date AS Work_Start_Date,
                         tco.other_pay_total_gross AS pay_amount,
                         pt.description,
                         pt.is_overtime_pay,
                         pt.is_regular_pay,
                         sched_occ.description AS occ_description
              FROM       CapsPay.vw_Tc_Other_Pay tco
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tco.timecard_header_id
                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tco.schedule_occupation_id
              INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tco.pay_type_id
                                                   AND pt.is_deleted = 0
              WHERE      (@P_Client_Id IS NULL
                           OR (cl.client_id IN (SELECT *
                                               FROM   #tmp_client_id)))
                         AND (@P_Client_Prod_Job_Num_Id IS NULL
                               OR proj.job_number IN (SELECT *
                                                      FROM   #tmp_job_num))
                         AND (@P_Batch_From IS NULL
                               OR pb.batch_id BETWEEN @P_Batch_From AND @P_Batch_To)
                         AND (@P_Checkdate_From IS NULL
                               OR ps.pay_date BETWEEN @P_Checkdate_From AND @P_Checkdate_To)
                         AND (@P_Workdate_From IS NULL
                               OR tco.other_pay_date BETWEEN @P_Workdate_From AND @P_Workdate_To)
                         AND sched_occ.occ_code IN ('EX', 'SI')) AS a

      -- SELECT * from tFilter_client_project;
      CREATE TABLE #tfinal
        (
           client_name    VARCHAR(45),
           proj_name      VARCHAR(45),
           performance    VARCHAR(Max),
           cp001col       VARCHAR(45),
           cp005col       VARCHAR(45),
           cp010col       VARCHAR(45),
           straight_time  DECIMAL(16, 2),
           over_time      DECIMAL(16, 2),
           penalty        DECIMAL(16, 2),
           -- additional columns for AM variables
           am_creportuser VARCHAR(100),
           am_ccompany    VARCHAR(100),
           am_ctitle      VARCHAR(100),
           paramstr       VARCHAR(255)
        )

      INSERT INTO #tfinal
                  (client_name,
                   proj_name,
                   performance,
                   cp001col,
                   cp005col,
                   cp010col,
                   straight_time,
                   over_time,
                   penalty,
                   -- additional columns for AM variables
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr)
      SELECT client_name,
             proj_name,
             amounts.performance,
             'Straight-Time' AS cP001col,
             'Overtime' AS cP005col,
             'Penalty' AS cP010col,
             amounts.straight_time,
             amounts.over_time,
             amounts.penalty,
             -- additional columns for AM variables
             CONCAT(ISNULL(first_name, ''), ' ', ISNULL(last_name, '')) AS AM_cReportUser,
             corp_name AS AM_cCompany,
             'Wage Breakdown for Background Talent' AS AM_cTitle,
             CASE
               WHEN @P_Print_Params = 1 THEN
                 @V_Paramstr
               ELSE
                 ''
             END AS paramStr
      FROM   (SELECT pen.idclient,
                     (pen.idproject) AS idproject,
                     MAX(pen.idpay_sheet) AS idpay_sheet,
                     MAX(pen.idbatch) AS idBatch,
                     MAX(pen.occ_description) AS performance,
                     MAX(client_name) AS client_name,
                     MAX(proj_name) AS proj_name,
                     MAX(pen.first_name) AS first_Name,
                     MAX(pen.last_name) AS last_name,
                     MAX(pen.corp_name) AS corp_name,
                     SUM(straight_time) AS straight_time,
                     SUM(over_time) AS over_time,
                     SUM(penalty) AS penalty
              FROM   (SELECT     sysuser.client_id AS idSysClient,
                                 sysuser.project_id AS idSysproject,
                                 amts.idclient AS idclient,
                                 amts.idproject AS idproject,
                                 amts.idpay_sheet,
                                 amts.idbatch,
                                 amts.work_start_date,
                                 amts.occ_description AS occ_description,
                                 cli.Client_name,
                                 proj.Proj_name,
                                 sysuser.first_name AS first_Name,
                                 sysuser.last_name AS last_name,
                                 eor.corp_name,
                                 (CASE amts.desct
                                    WHEN 1 THEN
                                      amts.pay_amount
                                    ELSE
                                      0
                                  END) AS straight_time,
                                 (CASE amts.desct
                                    WHEN 2 THEN
                                      amts.pay_amount
                                    ELSE
                                      0
                                  END) AS over_time,
                                 (CASE amts.desct
                                    WHEN 3 THEN
                                      amts.pay_amount
                                    ELSE
                                      0
                                  END) AS penalty
                      FROM       (
                                 -- Meal Penalty
                                 SELECT DISTINCT
                                        gross_lines.idclient,
                                        gross_lines.idproject,
                                        gross_lines.idpay_sheet,
                                        gross_lines.idbatch,
                                        gross_lines.work_start_date,
                                        3 AS desct,
                                        gross_lines.occ_description,
                                        gross_lines.pay_amount
                                 FROM   #tmp_gross_lines gross_lines
                                 WHERE  gross_lines.description = 'MEAL PENALTY'
                                 UNION ALL
                                 -- overtime pay        
                                 SELECT DISTINCT
                                        Gross_Lines.idclient,
                                        Gross_Lines.idproject,
                                        Gross_Lines.idpay_sheet,
                                        Gross_Lines.idbatch,
                                        Gross_Lines.work_start_date,
                                        2 AS desct,
                                        Gross_Lines.occ_description,
                                        Gross_Lines.pay_amount
                                 FROM   #tmp_gross_lines gross_lines
                                 WHERE  Gross_Lines.is_overtime_pay = 1
                                  UNION ALL
                                  -- straight pay
                                  SELECT DISTINCT
                                         Gross_Lines.idclient,
                                         Gross_Lines.idproject,
                                         Gross_Lines.idpay_sheet,
                                         Gross_Lines.idbatch,
                                         Gross_Lines.work_start_date,
                                         1 AS desct,
                                         Gross_Lines.occ_description,
                                         Gross_Lines.pay_amount --,ps_pay_sheet.idpay_sheet AS idpay_sheet
                                  FROM   #tmp_gross_lines gross_lines
                                  WHERE  Gross_Lines.is_regular_pay = 1
                                         AND Gross_Lines.description = 'STRAIGHT-TIME') amts
                      INNER JOIN Capspay.Pa_Batch pb ON amts.idbatch = pb.batch_id
                                                        AND pb.is_deleted = 0
                      INNER JOIN Capspay.Ps_Pay_Sheet ps ON amts.idpay_sheet = ps.pay_sheet_id
                                                            AND ps.is_deleted = 0
                      INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.Invoice_Id
                                                           AND inv.is_deleted = 0
                      INNER JOIN Capspay.Pr_Invoice_Group prig ON inv.invoice_group_id = prig.invoice_group_id
                                                                  AND prig.is_deleted = 0
                      INNER JOIN Capspay.Cl_Project proj ON amts.idProject = proj.Project_Id
                                                            AND proj.is_deleted = 0
                      INNER JOIN Capspay.Cl_Client cli ON amts.idclient = cli.client_id
                                                          AND cli.is_deleted = 0
                      INNER JOIN Capspay.Aa_Eor eor ON prig.eor_id = eor.eor_id
                                                       AND eor.is_deleted = 0
                      LEFT JOIN  Capspay.Sys_Security_User sysuser ON sysuser.security_user_id = @P_User_Id -- user id     
                                                                      AND sysuser.is_deleted = 0
                      WHERE      ps.pay_date BETWEEN ISNULL(@P_Checkdate_From, ps.pay_date) AND ISNULL(@P_Checkdate_To, ps.pay_date)
                                 AND pb.batch_id BETWEEN ISNULL(@P_Batch_From, pb.batch_id) AND ISNULL(@P_Batch_To, pb.batch_id)
                                 AND amts.work_start_date BETWEEN ISNULL(@P_Workdate_From, amts.work_start_date) AND ISNULL(@P_Workdate_To, amts.work_start_date)
                                 AND (@P_Client_Id IS NULL OR (cli.Client_Id IN (SELECT * FROM #tmp_client_id)))
                                 AND (@P_Client_Prod_Job_Num_Id IS NULL OR (proj.Client_Prod_Job_Num_Id IN (SELECT * FROM #tmp_job_num)))
                                 AND eor.eor_id = ISNULL(@P_Eor_Id, eor.eor_id)) pen
              GROUP  BY
               pen.idclient,
               pen.idproject,
               pen.occ_description
             --,psps.idpay_sheet,
             --   pab.idBatch,ppcg.occ_description,client_name,proj_name,sysuser.first_Name,
             --   sysuser.last_name,eor.corp_name
             ) amounts

      SELECT *
      FROM   #tfinal
      ORDER  BY
        CASE @P_Sort_By
          WHEN 'Job #' THEN
            proj_name
        --else performance 
        END

      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tfinal
  END


GO


