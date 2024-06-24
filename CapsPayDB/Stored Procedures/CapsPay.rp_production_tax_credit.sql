SET Ansi_nulls ON

Go

SET QUOTED_IDENTIFIER ON;

Go

CREATE PROCEDURE [CapsPay].[rp_production_tax_credit] @P_Work_State            VARCHAR(Max),
                                                      @P_Res_State             VARCHAR(Max),
                                                      @P_Office_Id             VARCHAR(Max),
                                                      @P_Client_Id             VARCHAR(Max),
                                                      @P_Project_Id            VARCHAR(Max),
                                                      @P_Job_Number            VARCHAR(Max),
                                                      @P_Invoice_Group_Id_From BIGINT,
                                                      @P_Invoice_Group_Id_To   BIGINT,
                                                      @P_Invoice_Id_From       BIGINT,
                                                      @P_Invoice_Id_To         BIGINT,
                                                      @P_Batch_Id_From         BIGINT,
                                                      @P_Batch_Id_To           BIGINT,
                                                      @P_Invoice_Date_From     DATE,
                                                      @P_Invoice_Date_To       DATE,
                                                      @P_Check_Date_From       DATE,
                                                      @P_Check_Date_To         DATE,
                                                      @P_Work_Date_From        DATE,
                                                      @P_Work_Date_To          DATE,
                                                      @P_Eor_Id                TINYINT,
                                                      @P_User_Id               INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Print_Params VARCHAR(Max)
      DECLARE @V_User_Name VARCHAR(8000)
      DECLARE @V_Eor VARCHAR(8000)
      DECLARE @V_Report_Title VARCHAR(8000)
      DECLARE @Sql NVARCHAR(Max)

      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = '57' -- running from CR, not Application
        BEGIN
            SET @P_Office_Id = NULL
            SET @P_Client_Id = 'REMOTE BROADCASTING "GAFFIGAN"'
            SET @P_Project_Id = NULL
            SET @P_Job_Number = NULL
            SET @P_Work_State = NULL
            SET @P_Invoice_Group_Id_From = NULL
            SET @P_Invoice_Group_Id_To = NULL
            SET @P_Invoice_Id_From = NULL
            SET @P_Invoice_Id_To = NULL
            SET @P_Batch_Id_From = NULL
            SET @P_Batch_Id_To = NULL
            SET @P_Invoice_Date_From = '2014-01-01'
            SET @P_Invoice_Date_To = '2014-02-28'
            SET @P_Check_Date_From = NULL
            SET @P_Check_Date_To = NULL
            SET @P_Work_Date_From = NULL
            SET @P_Work_Date_To = NULL
            SET @P_Eor_Id = 1
            SET @P_User_Id = 8
        END

      -- Temp tables
      IF OBJECT_ID('tempdb..#tmp_keys_st') IS NOT NULL
        DROP TABLE #tmp_keys_st

      IF OBJECT_ID('tempdb..#tmp_Keys_PS') IS NOT NULL
        DROP TABLE #tmp_keys_ps

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      IF OBJECT_ID('tempdb..#tmp_fees') IS NOT NULL
        DROP TABLE #tmp_fees

      IF OBJECT_ID('tempdb..#tmp_report') IS NOT NULL
        DROP TABLE #tmp_report

      IF OBJECT_ID('tempdb..#tmp_count') IS NOT NULL
        DROP TABLE #tmp_count

      IF OBJECT_ID('tempdb..#tmp_office_id') IS NOT NULL
        DROP TABLE #tmp_office_id

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_job_number') IS NOT NULL
        DROP TABLE #tmp_job_number

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmppreresults') IS NOT NULL
        DROP TABLE #tmppreresults

      IF OBJECT_ID('tempdb..#tmp_ps_occ') IS NOT NULL
        DROP TABLE #tmp_ps_occ

      IF OBJECT_ID('tempdb..#tmp_ps_concatenated_occ') IS NOT NULL
        DROP TABLE #tmp_ps_concatenated_occ

      IF OBJECT_ID('tempdb..#tmp_nswt') IS NOT NULL
        DROP TABLE #tmp_nswt

      IF OBJECT_ID('tempdb..#tmp_work_state') IS NOT NULL
        DROP TABLE #tmp_work_state

      IF OBJECT_ID('tempdb..#tmp_res_state') IS NOT NULL
        DROP TABLE #tmp_res_state

      CREATE TABLE #tmp_office_id
        (
           office_id TINYINT
        )

      SET @Sql='INSERT INTO #tmp_office_id Select '
               + REPLACE(@P_Office_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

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

      CREATE TABLE #tmp_job_number
        (
           job_number VARCHAR(20)
        )

      SET @P_Job_Number='''' + REPLACE(@P_Job_Number, ',', ''',''')
                        + ''''
      SET @Sql='INSERT INTO #tmp_job_number Select '
               + REPLACE(@P_Job_Number, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      --  Parameter/criteria string
      SET @V_Print_Params = ''

      IF @P_Work_State IS NOT NULL
        SET @V_Print_Params = concat(@V_Print_Params, 'Work State: ', @P_Work_State, ';    ')

      IF @P_Res_State IS NOT NULL
        SET @V_Print_Params = concat(@V_Print_Params, 'Res State: ', @P_Res_State, ';    ')

      IF @P_Office_Id IS NOT NULL
        SET @V_Print_Params = concat(@V_Print_Params, 'Office: ', @P_Office_Id, ';    ')

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Client : ', (SELECT STUFF((SELECT DISTINCT
                                                                                             concat(';', client_name)
                                                                                      FROM   Capspay.Cl_Client icl
                                                                                      JOIN   #tmp_client_id ON #tmp_Client_Id.client_id = icl.client_id
                                                                                      ORDER  BY
                                                                                       concat(';', client_name)
                                                                                      FOR Xml Path ('')), 1, 1, '') AS Client_name), ';    ')
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Project : ', (SELECT DISTINCT
                                                                                STUFF((SELECT DISTINCT
                                                                                              concat(';', icl.proj_name)
                                                                                       FROM   Capspay.Cl_Project icl
                                                                                       JOIN   #tmp_project_id ON #tmp_Project_Id.project_id = icl.project_id
                                                                                       ORDER  BY
                                                                                        concat(';', icl.proj_name)
                                                                                       FOR Xml Path ('')), 1, 1, '') AS Proj_Name), ';    ')
        END

      IF @P_Job_Number IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Job: ', (SELECT DISTINCT
                                                                           STUFF((SELECT DISTINCT
                                                                                         concat(';', icl.job_number)
                                                                                  FROM   Capspay.Cl_Project icl
                                                                                  JOIN   #tmp_job_number ON #tmp_Job_Number.job_number = icl.job_number
                                                                                  ORDER  BY
                                                                                   concat(';', icl.job_number)
                                                                                  FOR Xml Path ('')), 1, 1, '') AS Job_Number), ';    ')
        END

      IF @P_Invoice_Group_Id_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Invoice Group: ', @P_Invoice_Group_Id_From)

            IF @P_Invoice_Group_Id_To IS NOT NULL
               AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', @P_Invoice_Group_Id_To, ';    ')
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @P_Invoice_Id_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Invoice: ', @P_Invoice_Id_From)

            IF @P_Invoice_Id_To IS NOT NULL
               AND @P_Invoice_Id_To != @P_Invoice_Id_From
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', @P_Invoice_Id_To, ';    ')
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @P_Batch_Id_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Batch: ', @P_Batch_Id_From)

            IF @P_Batch_Id_To IS NOT NULL
               AND @P_Batch_Id_To != @P_Batch_Id_From
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', @P_Batch_Id_To, ';    ')
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Invoice Date: ', @P_Invoice_Date_From)

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', @P_Invoice_Date_To, ';    ')
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Check Date: ', @P_Check_Date_From)

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', @P_Check_Date_To, ';    ')
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Work Date: ', @P_Work_Date_From)

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', @P_Work_Date_To, ';    ')
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      --  Variables/Temp tables 
      SET @V_User_Name = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  usr.security_user_id = @P_User_Id)
      SET @V_Eor = (SELECT corp_name
                    FROM   Capspay.Aa_Eor
                    WHERE  eor_id = @P_Eor_Id
                           AND is_deleted = 0)
      SET @V_Report_Title = CASE
                              WHEN (@P_Work_State IS NOT NULL
                                     OR @P_Res_State IS NOT NULL) THEN
                                'Production Tax Credit Report - by State'
                              ELSE
                                'Production Tax Credit Report'
                            END
      SET @P_Work_State='''' + REPLACE(@P_Work_State, ',', ''',''')
                        + ''''
      SET @P_Res_State='''' + REPLACE(@P_Res_State, ',', ''',''')
                       + ''''

      CREATE TABLE #tmp_work_state
        (
           work_state VARCHAR(20)
        )

      SET @Sql='INSERT INTO #tmp_work_state Select '
               + REPLACE(@P_Work_State, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_res_state
        (
           res_state VARCHAR(20)
        )

      SET @Sql='INSERT INTO #tmp_res_state Select '
               + REPLACE(@P_Res_State, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      --	keys
      SELECT *
      INTO   #tmp_keys_ps
      FROM   (SELECT     DISTINCT
                         ps.pay_sheet_id AS pay_sheet_id,
                         proj.project_id AS project_id,
                         cl.client_id AS client_id
              FROM       Capspay.Pr_Invoice_Group ig
              INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                           AND tch.is_deleted = 0
              INNER JOIN CapsPay.tc_timecard_gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                          AND tcg.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON tch.eor_employee_id = eor_emp.eor_employee_id
                                                            AND eor_emp.is_deleted = 0
              LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON ps.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
              WHERE      ig.eor_id = @P_Eor_Id
                         AND (@P_Client_Id IS NULL
                               OR (cl.client_id IN (SELECT client_id
                                                    FROM   #tmp_client_id)))
                         AND (@P_Project_Id IS NULL
                               OR (proj.project_id IN (SELECT project_id
                                                       FROM   #tmp_project_id)))
                         AND (@P_Job_Number IS NULL
                               OR (proj.job_number IN (SELECT job_number
                                                       FROM   #tmp_job_number)))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (ig.pay_date >= @P_Invoice_Date_From
                                   AND ig.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Work_Date_From IS NULL
                               OR (tcg.work_start_date >= @P_Work_Date_From
                                   AND tcg.work_start_date <= @P_Work_Date_To))
                         AND (@P_Check_Date_From IS NULL
                               OR (ig.pay_date >= @P_Check_Date_From
                                   AND ig.pay_date <= @P_Check_Date_To))
                         AND (@P_Work_State IS NULL
                               OR (tcg.work_state IN (SELECT work_state
                                                      FROM   #tmp_work_state)))
                         AND (@P_Res_State IS NULL
                               OR (eor_emp_addr.state IN (SELECT res_state
                                                          FROM   #tmp_res_state)))
                         AND (@P_Invoice_Group_Id_From IS NULL
                               OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                   AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                         AND (@P_Invoice_Id_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_Id_From
                                   AND inv.invoice_num <= @P_Invoice_Id_To))
                         AND (@P_Batch_Id_From IS NULL
                               OR (pb.batch_id >= @P_Batch_Id_From
                                   AND pb.batch_id <= @P_Batch_Id_To))
                         AND (@P_Office_Id IS NULL
                               OR (COALESCE(ig.invoice_office_id, ig.office_id) IN (SELECT office_id
                                                                                    FROM   #tmp_office_id)))
                         AND ig.is_sent_to_accounting = 1
                         AND ig.is_deleted = 0
              UNION
              SELECT     DISTINCT
                         ps.pay_sheet_id AS pay_sheet_id,
                         proj.project_id AS project_id,
                         cl.client_id AS client_id
              FROM       Capspay.Pr_Invoice_Group ig
              INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                           AND tch.is_deleted = 0
              INNER JOIN CapsPay.tc_expense tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                   AND tcg.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON tch.eor_employee_id = eor_emp.eor_employee_id
                                                            AND eor_emp.is_deleted = 0
              LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON ps.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
              WHERE      ig.eor_id = @P_Eor_Id
                         AND (@P_Client_Id IS NULL
                               OR (cl.client_id IN (SELECT client_id
                                                    FROM   #tmp_client_id)))
                         AND (@P_Project_Id IS NULL
                               OR (proj.project_id IN (SELECT project_id
                                                       FROM   #tmp_project_id)))
                         AND (@P_Job_Number IS NULL
                               OR (proj.job_number IN (SELECT job_number
                                                       FROM   #tmp_job_number)))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (ig.pay_date >= @P_Invoice_Date_From
                                   AND ig.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Work_Date_From IS NULL
                               OR (tcg.expense_date >= @P_Work_Date_From
                                   AND tcg.expense_date <= @P_Work_Date_To))
                         AND (@P_Check_Date_From IS NULL
                               OR (ig.pay_date >= @P_Check_Date_From
                                   AND ig.pay_date <= @P_Check_Date_To))
                         AND (@P_Work_State IS NULL
                               OR (tcg.work_state IN (SELECT work_state
                                                      FROM   #tmp_work_state)))
                         AND (@P_Res_State IS NULL
                               OR (eor_emp_addr.state IN (SELECT res_state
                                                          FROM   #tmp_res_state)))
                         AND (@P_Invoice_Group_Id_From IS NULL
                               OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                   AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                         AND (@P_Invoice_Id_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_Id_From
                                   AND inv.invoice_num <= @P_Invoice_Id_To))
                         AND (@P_Batch_Id_From IS NULL
                               OR (pb.batch_id >= @P_Batch_Id_From
                                   AND pb.batch_id <= @P_Batch_Id_To))
                         AND (@P_Office_Id IS NULL
                               OR (COALESCE(ig.invoice_office_id, ig.office_id) IN (SELECT office_id
                                                                                    FROM   #tmp_office_id)))
                         AND ig.is_sent_to_accounting = 1
                         AND ig.is_deleted = 0
              UNION
              SELECT     DISTINCT
                         ps.pay_sheet_id AS pay_sheet_id,
                         proj.project_id AS project_id,
                         cl.client_id AS client_id
              FROM       Capspay.Pr_Invoice_Group ig
              INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tch ON pb.batch_id = tch.batch_id
                                                           AND tch.is_deleted = 0
              INNER JOIN CapsPay.Tc_Other_Pay tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                     AND tcg.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON tch.eor_employee_id = eor_emp.eor_employee_id
                                                            AND eor_emp.is_deleted = 0
              LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON ps.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
              WHERE      ig.eor_id = @P_Eor_Id
                         AND (@P_Client_Id IS NULL
                               OR (cl.client_id IN (SELECT client_id
                                                    FROM   #tmp_client_id)))
                         AND (@P_Project_Id IS NULL
                               OR (proj.project_id IN (SELECT project_id
                                                       FROM   #tmp_project_id)))
                         AND (@P_Job_Number IS NULL
                               OR (proj.job_number IN (SELECT job_number
                                                       FROM   #tmp_job_number)))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (ig.pay_date >= @P_Invoice_Date_From
                                   AND ig.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Work_Date_From IS NULL
                               OR (tcg.other_pay_date >= @P_Work_Date_From
                                   AND tcg.other_pay_date <= @P_Work_Date_To))
                         AND (@P_Check_Date_From IS NULL
                               OR (ig.pay_date >= @P_Check_Date_From
                                   AND ig.pay_date <= @P_Check_Date_To))
                         AND (@P_Work_State IS NULL
                               OR (tcg.work_state IN (SELECT work_state
                                                      FROM   #tmp_work_state)))
                         AND (@P_Res_State IS NULL
                               OR (eor_emp_addr.state IN (SELECT res_state
                                                          FROM   #tmp_res_state)))
                         AND (@P_Invoice_Group_Id_From IS NULL
                               OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                   AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                         AND (@P_Invoice_Id_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_Id_From
                                   AND inv.invoice_num <= @P_Invoice_Id_To))
                         AND (@P_Batch_Id_From IS NULL
                               OR (pb.batch_id >= @P_Batch_Id_From
                                   AND pb.batch_id <= @P_Batch_Id_To))
                         AND (@P_Office_Id IS NULL
                               OR (COALESCE(ig.invoice_office_id, ig.office_id) IN (SELECT office_id
                                                                                    FROM   #tmp_office_id)))
                         AND ig.is_sent_to_accounting = 1
                         AND ig.is_deleted = 0) AS a

      CREATE INDEX Ix_tmpkeysps_pay_sheet_id
        ON #tmp_keys_ps(pay_sheet_id)

      --occ code and description by pay_sheets
      SELECT DISTINCT
             pay_sheet_id,
             a.occ_code,
             a.description AS occ_description
      INTO   #tmp_ps_occ
      FROM   (SELECT     tch.pay_sheet_id,
                         sched_occ.occ_code,
                         sched_occ.description
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN #tmp_keys_ps ON #tmp_Keys_Ps.pay_sheet_id = tch.pay_sheet_id
              INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                          AND tcg.is_deleted = 0
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcg.schedule_occupation_id
                                                                     AND sched_occ.is_deleted = 0
              WHERE      tch.is_deleted = 0
              UNION ALL
              SELECT     tch.pay_sheet_id,
                         sched_occ.occ_code,
                         sched_occ.description
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN #tmp_keys_ps ON #tmp_Keys_Ps.pay_sheet_id = tch.pay_sheet_id
              INNER JOIN CapsPay.tc_expense tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                   AND tcg.is_deleted = 0
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcg.schedule_occupation_id
                                                                     AND sched_occ.is_deleted = 0
              WHERE      tch.is_deleted = 0
              UNION ALL
              SELECT     tch.pay_sheet_id,
                         sched_occ.occ_code,
                         sched_occ.description
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN #tmp_keys_ps ON #tmp_Keys_Ps.pay_sheet_id = tch.pay_sheet_id
              INNER JOIN CapsPay.Tc_Other_Pay tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                     AND tcg.is_deleted = 0
              INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcg.schedule_occupation_id
                                                                     AND sched_occ.is_deleted = 0) AS a

      SELECT DISTINCT
             pay_sheet_id,
             STUFF((SELECT DISTINCT
                           concat(',', i.occ_code)
                    FROM   #tmp_ps_occ i
                    WHERE  i.pay_sheet_id = o.pay_sheet_id
                    FOR Xml Path('')), 1, 1, '') AS occ_code,
             STUFF((SELECT DISTINCT
                           concat(',', i.occ_description)
                    FROM   #tmp_ps_occ i
                    WHERE  i.pay_sheet_id = o.pay_sheet_id
                    FOR Xml Path('')), 1, 1, '') AS occ_description
      INTO   #tmp_ps_concatenated_occ
      FROM   #tmp_ps_occ o

      --  Grab the PC Gross data
      SELECT     project_id,
                 client_id,
                 invoice_group_id,
                 eor_employee_id,
                 a.pay_sheet_id,
                 work_state,
                 res_state,
                 #tmp_Ps_Concatenated_Occ.occ_code AS occ_code,
                 #tmp_Ps_Concatenated_Occ.occ_description AS occ_description,
                 MIN(work_start_date) AS work_start_date,
                 MAX(work_end_date) AS work_end_date,
                 SUM(hours_worked) AS hours_worked,
                 SUM(iif((timecard_type='HRC' AND isnull(work_start_date, '')!=isnull(work_end_date, '')), DATEDIFF(Day, work_start_date, work_end_date)+1, 0))
                 + isnull(COUNT(DISTINCT iif((timecard_type!='HRC' OR (timecard_type='HRC' AND isnull(work_start_date, '')=isnull(work_end_date, ''))), work_start_date, NULL)), 0) AS days_worked,
                 SUM(taxable_gross) AS taxable_gross,
                 SUM(total_gross) AS total_gross,
                 CAST(0 AS DECIMAL(18, 2)) AS wc_amount,
                 CAST(0 AS DECIMAL(18, 2)) AS emplr_tax_amount,
                 CAST(0 AS DECIMAL(18, 2)) AS pension_amount,
                 CAST(0 AS DECIMAL(18, 2)) AS handling_fee,
                 NULL AS CityTaxCode
      INTO       #tmp_gross_lines
      FROM       (SELECT     #tmp_Keys_Ps.project_id AS project_id,
                             #tmp_Keys_Ps.client_id AS client_id,
                             ps.invoice_group_id AS invoice_group_id,
                             eor_emp.eor_employee_id,
                             ps.pay_sheet_id,
                             tcg.work_state,
                             eor_emp_addr.state AS res_state,
                             tcg.work_start_date AS work_start_date,
                             tcg.work_end_date AS work_end_date,
                             CASE
                               WHEN tcg.is_pensionable = 1
                                    AND tcg.is_expense = 0 THEN
                                 CASE
                                   WHEN isnull(tcg.actual_work_hours, 0) != 0 THEN
                                     tcg.actual_work_hours
                                   ELSE
                                     CASE WHEN tch.rate_units = 'H' THEN isnull(tcg.g_hours, 0) ELSE 0 END + CASE WHEN tch.rate_units = 'W' THEN isnull(tcg.g_hours, 0) ELSE 0 END+CASE WHEN tch.rate_units = 'D' AND sched_occ.Description LIKE '%exempt%' THEN isnull(tcg.g_hours, 0)*8 ELSE 0 END
                                 END
                               ELSE
                                 0
                             END AS hours_worked,
                             CASE
                               WHEN isnull(tcg.actual_work_hours, 0) != 0
                                     OR ((tch.rate_units = 'H'
                                           OR tch.rate_units = 'W')
                                         AND isnull(tcg.g_hours, 0) != 0) THEN
                                 tcg.work_start_date
                               ELSE
                                 NULL
                             END AS days_worked,
                             CASE
                               WHEN isnull(tcg.is_taxable, 0) = 1 THEN
                                 isnull(tcg.g_gross, 0)
                               ELSE
                                 0
                             END AS taxable_gross,
                             isnull(tcg.g_gross, 0) AS total_gross,
                             tc_type.timecard_type
                  FROM       #tmp_keys_ps
                  INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = #tmp_Keys_Ps.pay_sheet_id
                                                        AND ps.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                               AND tch.is_deleted = 0
                  INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                              AND tcg.is_deleted = 0
                  INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                       AND pt.is_deleted = 0
                  INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON ps.eor_employee_id = eor_emp.eor_employee_id
                                                                AND eor_emp.is_deleted = 0
                  LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON ps.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
                  LEFT JOIN  Capspay.Tc_Timecard_Type tc_type ON tc_type.timecard_type_id = tch.timecard_type_id
                                                                 AND tc_type.is_deleted = 0
                  LEFT JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id AND sched_occ.Is_Deleted=0
			   WHERE      (@P_Work_Date_From IS NULL
                               OR (tcg.work_start_date >= @P_Work_Date_From
                                   AND tcg.work_start_date <= @P_Work_Date_To))
                             AND (@P_Work_State IS NULL
                                   OR (tcg.work_state IN (SELECT work_state
                                                          FROM   #tmp_work_state)))
                  UNION ALL
                  SELECT     #tmp_Keys_Ps.project_id AS project_id,
                             #tmp_Keys_Ps.client_id AS client_id,
                             ps.invoice_group_id AS invoice_group_id,
                             eor_emp.eor_employee_id,
                             ps.pay_sheet_id,
                             tcg.work_state,
                             eor_emp_addr.state AS res_state,
                             tcg.expense_date AS work_start_date,
                             tcg.expense_date AS work_end_date,
                             CASE
                               WHEN tcg.is_fringeable = 1
                                    AND tcg.is_expense = 0 THEN
                                 CASE WHEN tch.rate_units = 'H' THEN isnull(tcg.expense_quantity, 0) ELSE 0 END + CASE WHEN tch.rate_units = 'W' THEN isnull(tcg.expense_quantity, 0) ELSE 0 END
                               ELSE
                                 0
                             END AS hours_worked,
                             CASE
                               WHEN ((tch.rate_units = 'H'
                                       OR tch.rate_units = 'W')
                                     AND isnull(tcg.expense_quantity, 0) != 0) THEN
                                 tcg.expense_date
                               ELSE
                                 NULL
                             END AS days_worked,
                             CASE
                               WHEN isnull(tcg.is_taxable, 0) = 1 THEN
                                 isnull(tcg.expense_amount, 0)
                               ELSE
                                 0
                             END AS taxable_gross,
                             isnull(tcg.expense_amount, 0) AS total_gross,
                             tc_type.timecard_type
                  FROM       #tmp_keys_ps
                  INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = #tmp_Keys_Ps.pay_sheet_id
                                                        AND ps.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                               AND tch.is_deleted = 0
                  INNER JOIN CapsPay.vw_tc_expense tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                       AND tcg.is_deleted = 0
                  INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                       AND pt.is_deleted = 0
                  INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON ps.eor_employee_id = eor_emp.eor_employee_id
                                                                AND eor_emp.is_deleted = 0
                  LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON ps.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
                  LEFT JOIN  Capspay.Tc_Timecard_Type tc_type ON tc_type.timecard_type_id = tch.timecard_type_id
                                                                 AND tc_type.is_deleted = 0
                  WHERE      (@P_Work_Date_From IS NULL
                               OR (tcg.expense_date >= @P_Work_Date_From
                                   AND tcg.expense_date <= @P_Work_Date_To))
                             AND (@P_Work_State IS NULL
                                   OR (tcg.work_state IN (SELECT work_state
                                                          FROM   #tmp_work_state)))
                  UNION ALL
                  SELECT     #tmp_Keys_Ps.project_id AS project_id,
                             #tmp_Keys_Ps.client_id AS client_id,
                             ps.invoice_group_id AS invoice_group_id,
                             eor_emp.eor_employee_id,
                             ps.pay_sheet_id,
                             tcg.work_state,
                             eor_emp_addr.state AS res_state,
                             tcg.other_pay_date AS work_start_date,
                             tcg.other_pay_date AS work_end_date,
                             CASE
                               WHEN tcg.is_fringeable = 1
                                    AND tcg.is_expense = 0 THEN
                                 CASE WHEN tch.rate_units = 'H' THEN isnull(tcg.other_pay_quantity, 0) ELSE 0 END + CASE WHEN tch.rate_units = 'W' THEN isnull(tcg.other_pay_quantity, 0) ELSE 0 END
                               ELSE
                                 0
                             END AS hours_worked,
                             CASE
                               WHEN ((tch.rate_units = 'H'
                                       OR tch.rate_units = 'W')
                                     AND isnull(tcg.other_pay_quantity, 0) != 0) THEN
                                 tcg.other_pay_date
                               ELSE
                                 NULL
                             END AS days_worked,
                             CASE
                               WHEN isnull(tcg.is_taxable, 0) = 1 THEN
                                 isnull(tcg.other_pay_total_gross, 0)
                               ELSE
                                 0
                             END AS taxable_gross,
                             isnull(tcg.other_pay_total_gross, 0) AS total_gross,
                             tc_type.timecard_type
                  FROM       #tmp_keys_ps
                  INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = #tmp_Keys_Ps.pay_sheet_id
                                                        AND ps.is_deleted = 0
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                               AND tch.is_deleted = 0
                  INNER JOIN CapsPay.vw_Tc_Other_Pay tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                         AND tcg.is_deleted = 0
                  INNER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                       AND pt.is_deleted = 0
                  INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON ps.eor_employee_id = eor_emp.eor_employee_id
                                                                AND eor_emp.is_deleted = 0
                  LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON ps.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
                  LEFT JOIN  Capspay.Tc_Timecard_Type tc_type ON tc_type.timecard_type_id = tch.timecard_type_id
                                                                 AND tc_type.is_deleted = 0
                  WHERE      (@P_Work_Date_From IS NULL
                               OR (tcg.other_pay_date >= @P_Work_Date_From
                                   AND tcg.other_pay_date <= @P_Work_Date_To))
                             AND (@P_Work_State IS NULL
                                   OR (tcg.work_state IN (SELECT work_state
                                                          FROM   #tmp_work_state)))) AS a
      INNER JOIN #tmp_ps_concatenated_occ ON #tmp_Ps_Concatenated_Occ.pay_sheet_id = a.pay_sheet_id
      GROUP      BY
        project_id,
        client_id,
        invoice_group_id,
        eor_employee_id,
        a.pay_sheet_id,
        work_state,
        res_state,
        occ_code,
        occ_description

      CREATE INDEX Ix_tmpdata_pay_sheet_id
        ON #tmp_gross_lines(pay_sheet_id)

      --  pick out the keys
      SELECT DISTINCT
             pay_sheet_id,
             project_id AS project_id,
             client_id AS client_id,
             work_state AS min_work_state,
             invoice_group_id AS invoice_group_id
      INTO   #tmp_keys_st
      FROM   #tmp_gross_lines

      CREATE INDEX Ix_tmpkeysst_pay_sheet_id
        ON #tmp_keys_st(pay_sheet_id)

      --  taxes and fees
      SELECT     #tmp_Keys_Ps.pay_sheet_id,
                 ps.eor_employee_id,
                 CASE
                   WHEN isnull((billing.tk_work_state), '') != '' THEN
                     billing.tk_work_state
                   ELSE
                     (CASE
                        WHEN isnull((billing.work_state), '') != '' THEN
                          billing.work_state
                        ELSE
                          billing.state
                      END)
                 END AS work_state,
                 SUM(CASE
                       WHEN billing.line_type = 'W' THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS wc_amount,
                 SUM(CASE
                       WHEN billing.line_type = 'T' THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS emplr_tax_amount,
                 CAST(0 AS DECIMAL(18, 2)) AS pension_amount,
                 SUM(CASE
                       WHEN billing.line_type IN('H', 'F', 'R') THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS handling_fee
      INTO       #tmp_fees
      FROM       #tmp_keys_ps
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmp_Keys_Ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND 0 = tch.is_deleted
      INNER JOIN Capspay.Vw_Timecard_Billing billing ON tch.timecard_header_id = billing.timecard_header_id
                                                        AND 0 = billing.is_deleted
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = #tmp_Keys_Ps. pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Address addr ON ps.eor_employee_address_res_id = addr.eor_employee_address_id
      WHERE      (@P_Res_State IS NULL
                   OR (addr.state IN (SELECT res_state
                                      FROM   #tmp_res_state)))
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
                           END IN (SELECT work_state
                                   FROM   #tmp_work_state)))
      GROUP      BY
        #tmp_Keys_Ps.pay_sheet_id,
        ps.eor_employee_id,
        CASE
          WHEN isnull((billing.tk_work_state), '') != '' THEN
            billing.tk_work_state
          ELSE
            (CASE
               WHEN isnull((billing.work_state), '') != '' THEN
                 billing.work_state
               ELSE
                 billing.state
             END)
        END

      CREATE INDEX Ix_pay_sheet_id
        ON #tmp_fees(pay_sheet_id)

      --  pension
      UPDATE #tmp_fees
      SET    #tmp_fees.pension_amount = fringe.pension_amount
      FROM   #tmp_fees
             INNER JOIN(SELECT     tch.Pay_sheet_id,
                                   ps.eor_employee_id,
                                   COALESCE(loc.loc_state, tch.Min_work_state) AS min_work_state,
                                   SUM(isnull(tcf.fringe_amount, 0)) AS pension_amount
                        FROM       (SELECT     DISTINCT tch.Pay_Sheet_Id,
                                               tch.timecard_header_id,
                                               tcd.timecard_day_id,
                                               isnull(tcd.location_id, tch.location_id) AS Location_Id,
									  #tmp_keys_st.Min_work_state
                                    FROM       #tmp_keys_st
                                    INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmp_Keys_St.pay_sheet_id = tch.pay_sheet_id
                                                                                 AND 0 = tch.is_deleted
                                    INNER JOIN Capspay.Tc_Timecard_Day tcd ON tch.timecard_header_id = tcd.timecard_header_id
                                                                              AND tcd.is_deleted = 0
							 INNER JOIN Capspay.Su_Location loc ON isnull(tcd.location_id, tch.location_id) = loc.location_id
															   AND loc.Loc_State=#tmp_Keys_St.min_work_state
                                                                              AND tcd.is_deleted = 0) AS tch
                        INNER JOIN Capspay.Tc_Fringe tcf ON tch.timecard_header_id = tcf.timecard_header_id
                                                            AND tch.timecard_day_id = tcf.timecard_day_id
                                                            AND 0 = tcf.is_deleted
                        INNER JOIN Capspay.Fr_Fringe_Line frLine ON tcf.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                                    AND frLine.is_bill_to_client = 1 AND frLine.Is_Info_Only=0
                        INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
                        INNER JOIN Capspay.Su_Location loc ON tch.location_id = loc.location_id
                        INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.Pay_sheet_id = ps.pay_sheet_id
                        WHERE      frType.is_holiday = 0
                                   AND frType.is_vacation = 0
                        GROUP      BY
                         tch.Pay_sheet_id,
                         COALESCE(loc.loc_state, tch.Min_work_state),
                         ps.eor_employee_id) fringe ON #tmp_Fees.pay_sheet_id = fringe.pay_sheet_id
                                                       AND #tmp_Fees.work_state = fringe.min_work_state
                                                       AND fringe.eor_employee_id = #tmp_Fees.eor_employee_id

      --  update the main resultset
      UPDATE #tmp_gross_lines
      SET    #tmp_gross_lines.wc_amount = #tmp_Fees.wc_amount,
             #tmp_gross_lines.emplr_tax_amount = #tmp_Fees.emplr_tax_amount,
             #tmp_gross_lines.pension_amount = #tmp_Fees.pension_amount,
             #tmp_gross_lines.handling_fee = #tmp_Fees.handling_fee
      FROM   #tmp_gross_lines
             INNER JOIN #tmp_fees ON #tmp_Fees.pay_sheet_id = #tmp_Gross_Lines.pay_sheet_id
                                     AND #tmp_Gross_Lines.work_state = #tmp_Fees.work_state
                                     AND #tmp_Gross_Lines.eor_employee_id = #tmp_Fees.eor_employee_id

      --  Aggregated results
      CREATE TABLE #tmp_report
        (
           ccustno        VARCHAR(1000) NULL,
           cjobno         VARCHAR(1000) NULL,
           cjobname       VARCHAR(1000) NULL,
           cpono          VARCHAR(1000) NULL,
           nempcount      INT,
           cempno         VARCHAR(1000) NULL,
           csex           VARCHAR(1000) NULL,
           caddress       VARCHAR(1000) NULL,
           cmarry         VARCHAR(1000) NULL,
           nsallow        NUMERIC(5, 0) NULL,
           cempname       VARCHAR(1000) NULL,
           cworkstate     CHAR(2) NULL,
           cresstate      CHAR(2) NULL,
           cltaxcd        VARCHAR(1000) NULL,
           cperftype      VARCHAR(4000) NULL,
           cperfdesc      VARCHAR(4000) NULL,
           np001units     DECIMAL(16, 2) NULL,
           npaid          DECIMAL(16, 2) NULL,
           nwcamt         DECIMAL(16, 2) NULL,
           ncustfees      DECIMAL(16, 2) NULL,
           nconttfees     DECIMAL(16, 2) NULL,
           ccompany       VARCHAR(1000) NULL,
           cstateid       VARCHAR(1000) NULL,
           cssn           VARCHAR(1000) NULL,
           cfedid         VARCHAR(1000) NULL,
           dworkstart     DATETIME NULL,
           dworkend       DATETIME NULL,
           npaid_tax      DECIMAL(16, 2),
           nswt           DECIMAL(16, 2),
           ndays          INT,
           -- additional columns for AM variables
           am_creportuser VARCHAR(1000),
           am_ccompany    VARCHAR(1000),
           am_ctitle      VARCHAR(1000),
           paramstr       VARCHAR(8000)
        )

      SELECT     #tmp_Keys_Ps.pay_sheet_id,
                 emp_tax.state,
                 SUM(isnull(emp_tax.amount, 0)) AS nswt
      INTO       #tmp_nswt
      FROM       #tmp_keys_ps
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = #tmp_Keys_Ps.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Ps_Eor_Tax emp_tax ON emp_tax.timecard_header_id = tch.timecard_header_id
                                               AND emp_tax.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type tax_type ON emp_tax.tax_type_id = tax_type.tax_type_id
                                                 AND tax_type.is_deleted = 0
      WHERE      emp_tax.is_employee_tax = 1
                 AND (@P_Res_State IS NULL
                       OR (emp_tax.state IN (SELECT res_state
                                             FROM   #tmp_res_state)))
                 AND (@P_Work_State IS NULL
                       OR (emp_tax.state IN (SELECT work_state
                                             FROM   #tmp_work_state)))
                 AND tax_type.is_state = 1
                 AND emp_tax.is_deleted = 0
      GROUP      BY
        #tmp_Keys_Ps.pay_sheet_id,
        emp_tax.state

      SELECT     cl.am_customer_num AS ccustno,
                 proj.job_number AS job_number,
                 proj.proj_name AS proj_name,
                 proj.job_number AS job_number2,
                 NULL AS nempcount,
                 emp_m.ssn AS employee_number,
                 emp_m.gender AS gender,
                 NULL AS caddress,
                 --w4lu.description AS filing_status,
				CASE WHEN w4_fed.is_fwt_exempt = 1
                           AND w4_fed.exempt_expiry >= ps.pay_date THEN 'Exempt' ELSE w4lu.description end AS filing_status,
                 w4_fed.num_allowances AS num_allowances,
                 concat((isnull(concat(emp_m.last_name, ', '), '')), isnull(emp_m.first_name, ''), (isnull(concat(' ', emp_m.middle_initial), ''))) AS employee_name,
                 #tmp_Gross_Lines.work_state AS work_state,
                 #tmp_Gross_Lines.res_state AS res_state,
                 #tmp_Gross_Lines.citytaxcode AS cltaxcd,
                 #tmp_Gross_Lines.occ_code AS occ_code,
                 #tmp_Gross_Lines.occ_description AS occ_description,
                 SUM(isnull(#tmp_Gross_Lines.hours_worked, 0)) AS hours_worked,
                 SUM(isnull(#tmp_Gross_Lines.total_gross, 0)) AS total_gross,
                 SUM(isnull(#tmp_Gross_Lines.wc_amount, 0)) AS wc_amount,
                 SUM(isnull(#tmp_Gross_Lines.emplr_tax_amount, 0)
                     + isnull(#tmp_Gross_Lines.handling_fee, 0)) AS emplr_tax_amount,
                 SUM(isnull(#tmp_Gross_Lines.pension_amount, 0)) AS pension_amount,
                 CASE
                   WHEN isnull((cl_addr.production_company), '') != '' THEN
                     cl_addr.production_company
                   ELSE
                     cl.client_name
                 END AS ccompany,
                 NULL AS cstateid,
                 emp_m.ssn AS SSN,
                 loan_out.fed_id AS fed_id,
                 MIN(#tmp_Gross_Lines.work_start_date) AS work_start_date,
                 MAX(#tmp_Gross_Lines.work_end_date) AS work_end_date,
                 SUM(isnull(#tmp_Gross_Lines.taxable_gross, 0)) AS npaid_tax,
                 SUM(#tmp_Nswt.nswt) AS nswt,
                 SUM(isnull(#tmp_Gross_Lines.days_worked, 0)) AS ndays
      INTO       #tmppreresults
      FROM       #tmp_keys_ps
      INNER JOIN #tmp_gross_lines ON #tmp_Keys_Ps.pay_sheet_id = #tmp_Gross_Lines.pay_sheet_id
      INNER JOIN Capspay.Pr_Invoice_Group ig ON #tmp_Gross_Lines.invoice_group_id = ig.invoice_group_id
                                                AND 0 = ig.is_deleted
      INNER JOIN Capspay.Cl_Client cl ON #tmp_Gross_Lines.client_id = cl.client_id
                                         AND cl.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact cl_addr ON cl.client_id = cl_addr.client_id
                                                              AND cl_addr.addr_type = 'P'
                                                              AND cl_addr.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON #tmp_Gross_Lines.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmp_Keys_Ps.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office_inv ON COALESCE(ig.invoice_office_id, ig.office_id) = office_inv.office_id
                                                 AND office_inv.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON ps.eor_employee_id = eor_emp.eor_employee_id
                                                    AND eor_emp.is_deleted = 0
      LEFT JOIN  Capspay.Aa_Employee_Type emp_type ON ps.employee_type_id = emp_type.employee_type_id
                                                      AND emp_type.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON ps.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
                                                          AND loan_out.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_W4_Fed w4_fed ON ps.eor_employee_w4_fed_id = w4_fed.eor_employee_w4_fed_id
                                                          AND w4_fed.is_deleted = 0
      LEFT JOIN  Capspay.Su_Lookup w4lu ON w4lu.lookup_name = 'FED_FILING_STATUS'
                                           AND w4lu.value = w4_fed.filing_status
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON ps.eor_employee_address_res_id = eor_emp_addr.eor_employee_address_id
                                                                 AND eor_emp_addr.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = eor_emp.eor_employee_master_id
                                                         AND emp_m.is_deleted = 0
      LEFT JOIN  #tmp_nswt ON #tmp_Nswt.pay_sheet_id = ps.pay_sheet_id
                              AND #tmp_Nswt.state = #tmp_Gross_Lines.work_state
      GROUP      BY
        cl.am_customer_num,
        proj.job_number,
        proj.proj_name,
        proj.job_number,
        emp_m.ssn,
        emp_m.gender,
        w4lu.description,
        w4_fed.num_allowances,
        concat((isnull(concat(emp_m.last_name, ', '), '')), isnull(emp_m.first_name, ''), (isnull(concat(' ', emp_m.middle_initial), ''))),
        #tmp_Gross_Lines.work_state,
        #tmp_Gross_Lines.res_state,
        #tmp_Gross_Lines.citytaxcode,
        #tmp_Gross_Lines.occ_code,
        #tmp_Gross_Lines.occ_description,
        CASE
          WHEN isnull((cl_addr.production_company), '') != '' THEN
            cl_addr.production_company
          ELSE
            cl.client_name
        END,
        emp_m.ssn,
        loan_out.fed_id,
		CASE WHEN w4_fed.is_fwt_exempt = 1
                           AND w4_fed.exempt_expiry >= ps.pay_date THEN 'Exempt' ELSE w4lu.description END
		

      INSERT #tmp_report
             (ccustno,
              cjobno,
              cjobname,
              cpono,
              nempcount,
              cempno,
              csex,
              caddress,
              cmarry,
              nsallow,
              cempname,
              cworkstate,
              cresstate,
              cltaxcd,
              cperftype,
              cperfdesc,
              np001units,
              npaid,
              nwcamt,
              ncustfees,
              nconttfees,
              ccompany,
              cstateid,
              cssn,
              cfedid,
              dworkstart,
              dworkend,
              npaid_tax,
              nswt,
              ndays,
              -- additional columns for AM variables
              am_creportuser,
              am_ccompany,
              am_ctitle,
              paramstr)
      SELECT ccustno,
             job_number,
             proj_name,
             job_number2,
             nempcount,
             employee_number,
             gender,
             caddress,
             filing_status,
             num_allowances,
             employee_name,
             work_state,
             res_state,
             cltaxcd,
             STUFF((SELECT DISTINCT
                           concat(',', i.occ_code)
                    FROM   #tmppreresults i
                    WHERE  i.employee_number = o.employee_number
                    FOR Xml Path('')), 1, 1, '') AS occ_code,
             STUFF((SELECT DISTINCT
                           concat(',', i.occ_description)
                    FROM   #tmppreresults i
                    WHERE  i.employee_number = o.employee_number
                    FOR Xml Path('')), 1, 1, '') AS occ_description,
             SUM(hours_worked) AS hours_worked,
             SUM(total_gross) AS total_gross,
             SUM(wc_amount) AS wc_amount,
             SUM(emplr_tax_amount) AS emplr_tax_amount,
             SUM(pension_amount) AS pension_amount,
             ccompany,
             cstateid,
             ssn,
             fed_id,
             MIN(work_start_date),
             MAX(work_end_date),
             SUM(npaid_tax) AS npaid_tax,
             SUM(nswt) AS nswt,
             SUM(ndays) AS ndays,
             @V_User_Name AS AM_cReportUser,
             @V_Eor AS AM_cCompany,
             @V_Report_Title AS AM_cTitle,
             @V_Print_Params AS paramStr
      FROM   #tmppreresults o
      GROUP  BY
        ccustno,
        job_number,
        proj_name,
        job_number2,
        nempcount,
        employee_number,
        gender,
        caddress,
        filing_status,
        num_allowances,
        employee_name,
        work_state,
        res_state,
        cltaxcd,
        ccompany,
        cstateid,
        ssn,
        fed_id

      --  employee counts
      SELECT ccustno,
             cjobno,
             cworkstate,
             COUNT(DISTINCT cempno) AS nempcount
      INTO   #tmp_count
      FROM   #tmp_report
      GROUP  BY
        ccustno,
        cjobno,
        cworkstate

      INSERT #tmp_report
             (ccustno,
              cjobno,
              cjobname,
              cpono,
              nempcount,
              cempno,
              csex,
              caddress,
              cmarry,
              nsallow,
              cempname,
              cworkstate,
              cresstate,
              cltaxcd,
              cperftype,
              cperfdesc,
              np001units,
              npaid,
              nwcamt,
              ncustfees,
              nconttfees,
              ccompany,
              cstateid,
              cssn,
              cfedid,
              dworkstart,
              dworkend,
              npaid_tax,
              nswt,
              ndays,
              -- additional columns for AM variables
              am_creportuser,
              am_ccompany,
              am_ctitle,
              paramstr)
      SELECT     'ZZZZ' AS ccustno,
                 proj.job_number AS job_number,
                 proj.proj_name AS proj_name,
                 NULL AS job_number,
                 NULL AS nempcount,
                 NULL AS employee_number,
                 NULL AS gender,
                 NULL AS caddress,
                 NULL AS filing_status,
                 NULL AS num_allowances,
                 feeType.description AS fee_description,
                 NULL AS work_state,
                 NULL AS res_state,
                 NULL AS cltaxcd,
                 NULL AS occ_code,
                 NULL AS occ_description,
                 0 AS hours_worked,
                 0 AS total_gross,
                 0 AS wc_amount,
                 SUM(CASE
                       WHEN OHType.overhead_type <> 'PW' THEN
                         isnull(pbb.amount, 0)
                       ELSE
                         0
                     END) AS emplr_tax_amount,
                 SUM(CASE
                       WHEN OHType.overhead_type = 'PW' THEN
                         isnull(pbb.amount, 0)
                       ELSE
                         0
                     END) AS pension_amount,
                 NULL AS ccompany,
                 NULL AS cstateid,
                 NULL AS SSN,
                 NULL AS fed_id,
                 NULL AS work_start_date,
                 NULL AS work_end_date,
                 0 AS npaid_tax,
                 0 AS nswt,
                 0 AS ndays,
                 @V_User_Name AS AM_cReportUser,
                 @V_Eor AS AM_cCompany,
                 @V_Report_Title AS AM_cTitle,
                 @V_Print_Params
      FROM       Capspay.Pa_Batch pb
      INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                         AND cl.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch_Billing pbb ON pb.batch_id = pbb.batch_id
                                                 AND pbb.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type feeType ON pbb.fee_type_id = feeType.fee_type_id
                                                AND feetype.is_deleted = 0
      LEFT JOIN  Capspay.Cc_Overhead_Type OHType ON feeType.overhead_type_id = OHType.overhead_type_id
                                                    AND ohtype.is_deleted = 0
      WHERE      ig.eor_id = @P_Eor_Id
                 AND (@P_Client_Id IS NULL
                       OR (cl.client_id IN (SELECT client_id
                                            FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT project_id
                                               FROM   #tmp_project_id)))
                 AND (@P_Job_Number IS NULL
                       OR (proj.job_number IN (SELECT job_number
                                               FROM   #tmp_job_number)))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (ig.pay_date >= @P_Invoice_Date_From
                           AND ig.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (ig.pay_date >= @P_Check_Date_From
                           AND ig.pay_date <= @P_Check_Date_To))
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_Id_From
                           AND inv.invoice_num <= @P_Invoice_Id_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (pb.batch_id >= @P_Batch_Id_From
                           AND pb.batch_id <= @P_Batch_Id_To))
                 AND (@P_Office_Id IS NULL
                       OR (COALESCE(ig.invoice_office_id, ig.office_id) IN (SELECT office_id
                                                                            FROM   #tmp_office_id)))
                 AND ig.is_sent_to_accounting = 1
                 AND pb.is_deleted = 0
      GROUP      BY
        proj.job_number,
        proj.proj_name,
        feeType.description

      --  final	summaraized and sorted resultset
      SELECT    #tmp_Report.ccustno AS ccustno,
                MAX(#tmp_Report.cjobno) AS cjobno,
                REPLACE(cjobname, '&amp;', '&') AS cjobname,
                MAX(cpono) AS cpono,
                MAX(#tmp_Count.nempcount) nempcount,
                cempno,
                csex,
                caddress,
                MAX(cmarry) AS cmarry,
                MAX(nsallow) AS nsallow,
                cempname,
                #tmp_Report.cworkstate,
                MAX(cresstate) AS cresstate,
                MAX(cltaxcd) AS cltaxcd,
                cperftype AS cperftype,
                REPLACE(REPLACE(cperfdesc, '&amp;', '&'), '&amp;', '&') AS cperfdesc,
                SUM(np001units) AS nP001units,
                SUM(npaid) AS npaid,
                SUM(nwcamt) AS nwcamt,
                SUM(ncustfees) AS ncustfees,
                SUM(nconttfees) AS nconttfees,
                MAX(ccompany) AS ccompany,
                MAX(cstateid) AS cstateid,
                cssn,
                cfedid,
                MIN(dworkstart) AS dworkstart,
                MAX(dworkend) AS dworkend,
                DATEDIFF(Week, MIN(dworkstart), MAX(dworkend)) AS dworkweeks,
                SUM(npaid_tax) AS npaid_tax,
                SUM(nswt) AS nswt,
                SUM(ndays) AS ndays,
                MAX(am_creportuser) AS AM_cReportUser,
                MAX(am_ccompany) AS AM_cCompany,
                MAX(am_ctitle) AS AM_cTitle,
                MAX(paramstr) AS paramStr
      FROM      #tmp_report
      LEFT JOIN #tmp_count ON isnull(#tmp_Report.ccustno, '') = isnull(#tmp_Count.ccustno, '')
                              AND isnull(#tmp_Report.cjobno, '') = isnull(#tmp_Count.cjobno, '')
                              AND isnull(#tmp_Report.cworkstate, '') = isnull(#tmp_Count.cworkstate, '')
      GROUP     BY
        #tmp_Report.ccustno,
        cjobname,
        #tmp_Report.cworkstate,
        cempno,
        csex,
        caddress,
        cempname,
        cssn,
        cfedid,
        cperftype,
        cperfdesc
      ORDER     BY
        ccustno,
        cjobname,
        #tmp_Report.cworkstate,
        cempname,
        cempno;

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmp_keys_st') IS NOT NULL
        DROP TABLE #tmp_keys_st

      IF OBJECT_ID('tempdb..#tmp_Keys_PS') IS NOT NULL
        DROP TABLE #tmp_keys_ps

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      IF OBJECT_ID('tempdb..#tmp_fees') IS NOT NULL
        DROP TABLE #tmp_fees

      IF OBJECT_ID('tempdb..#tmp_report') IS NOT NULL
        DROP TABLE #tmp_report

      IF OBJECT_ID('tempdb..#tmp_count') IS NOT NULL
        DROP TABLE #tmp_count
  ----------------------------------------------------------------------------------------------------
  END

Go 
