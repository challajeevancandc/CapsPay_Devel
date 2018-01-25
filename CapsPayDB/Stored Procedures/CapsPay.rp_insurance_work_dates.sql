SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE [CapsPay].[rp_insurance_work_dates] @P_Client_Ids            VARCHAR(MAX),
                                                     @P_Project_Ids           VARCHAR(MAX),
                                                     @P_Invoice_Group_Id_From BIGINT,
                                                     @P_Invoice_Group_Id_To   BIGINT,
                                                     @P_Invoice_Id_From       BIGINT,
                                                     @P_Invoice_Id_To         BIGINT,
                                                     @P_Batch_Id_From         BIGINT,
                                                     @P_Batch_Id_To           BIGINT,
                                                     @P_Ssn_From              VARCHAR(10),
                                                     @P_Ssn_To                VARCHAR(10),
                                                     @P_Work_States           VARCHAR(MAX),
                                                     @P_Invoice_Date_From     DATE,
                                                     @P_Invoice_Date_To       DATE,
                                                     @P_Work_Date_From        DATE,
                                                     @P_Work_Date_To          DATE,
                                                     @P_Print_Params          SMALLINT,
                                                     @P_Eor_Id                BIGINT,
                                                     @P_User_Id               BIGINT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @Swgv_Paramstr VARCHAR(MAX);
    DECLARE @V_User_Name VARCHAR(100);
    DECLARE @V_Eor_Name VARCHAR(45);
    DECLARE @Swgv_Reporttitle VARCHAR(21);
    DECLARE @Sql NVARCHAR(MAX);

    IF COALESCE(CONVERT(VARCHAR, @P_Eor_Id), '') = '57' -- running from CR, not Application
      BEGIN
          SET @P_Client_Ids = NULL;
          SET @P_Project_Ids = NULL;
          SET @P_Invoice_Group_Id_From = NULL;
          SET @P_Invoice_Group_Id_To = NULL;
          SET @P_Invoice_Id_From = NULL;
          SET @P_Invoice_Id_To = NULL;
          SET @P_Batch_Id_From = NULL;
          SET @P_Batch_Id_To = NULL;
          SET @P_Ssn_From = NULL;
          SET @P_Ssn_To = NULL;
          SET @P_Work_States = 'AL';
          SET @P_Work_Date_From = '2014-01-01';
          SET @P_Work_Date_To = '2014-01-31';
          SET @P_Invoice_Date_From = NULL;
          SET @P_Invoice_Date_To = NULL;
          SET @P_Print_Params = 1;
          SET @P_Eor_Id = 1;
          SET @P_User_Id = 1779;
      END;

    ----------------------------------------------------------------------------------------------------
    -- Temp tables
    IF OBJECT_ID('tempdb..#tmp_treport') IS NOT NULL
      DROP TABLE #tmp_treport;

    IF OBJECT_ID('tempdb..#tmp_tmpKeys') IS NOT NULL
      DROP TABLE #tmp_tmpkeys;

    IF OBJECT_ID('tempdb..#tmp_generic_keys') IS NOT NULL
      DROP TABLE #tmp_generic_keys;

    IF OBJECT_ID('tempdb..#tmp_agg_TC') IS NOT NULL
      DROP TABLE #tmp_agg_tc;

    IF OBJECT_ID('tempdb..#tmp_agg_keys') IS NOT NULL
      DROP TABLE #tmp_agg_keys;

    IF OBJECT_ID('tempdb..#tmp_generic_dates') IS NOT NULL
      DROP TABLE #tmp_generic_dates;

    IF OBJECT_ID('tempdb..#tmp_ssn_delete') IS NOT NULL
      DROP TABLE #tmp_ssn_delete;

    IF OBJECT_ID('tempdb..#tmp_generic_dates_stuff') IS NOT NULL
      DROP TABLE #tmp_generic_dates_stuff;

    IF OBJECT_ID('tempdb..#tmp_generic_dates_stuff2') IS NOT NULL
      DROP TABLE #tmp_generic_dates_stuff2;

    IF OBJECT_ID('tempdb..#tmp_generic_dates_stuff3') IS NOT NULL
      DROP TABLE #tmp_generic_dates_stuff3;

    IF OBJECT_ID('tempdb..#tmp_generic_dates_stuff4') IS NOT NULL
      DROP TABLE #tmp_generic_dates_stuff4;

    ----------------------------------------------------------------------------------------------------
    CREATE TABLE #tmp_agg_tc
      (
         ssn                VARCHAR(20),
         eor_employee_id    BIGINT,
         timecard_header_id BIGINT,
         timecard_day_id    BIGINT,
         work_dates         VARCHAR(4000),
         work_start_date    DATE,
         work_end_date      DATE,
         work_days          INT DEFAULT NULL
      );

    CREATE INDEX Ix_agg_tc_ssn
      ON #tmp_agg_tc(ssn);

    CREATE INDEX Ix_agg_tc_tc
      ON #tmp_agg_tc(timecard_header_id, timecard_day_id);

    CREATE TABLE #tmp_agg_keys
      (
         eor_employee_id BIGINT,
         ssn             VARCHAR(20),
         work_state      VARCHAR(20),
         work_dates      VARCHAR(4000),
         work_start_date DATE,
         work_end_date   DATE,
         work_days       INT DEFAULT NULL
      );

    CREATE INDEX Ix_agg_keys_emp
      ON #tmp_agg_keys(eor_employee_id);

    CREATE INDEX Ix_agg_keys_ssn
      ON #tmp_agg_keys(ssn);

    CREATE TABLE #tmp_treport
      (
         pay_sheet_id   BIGINT,
         client_name    VARCHAR(100),
         project_name   VARCHAR(75),
         payee          VARCHAR(75),
         ssn            VARCHAR(15),
         ssn_masked     VARCHAR(15),
         sex            CHAR(1),
         work_state     VARCHAR(20),
         days           DECIMAL(10, 0),
         dates          VARCHAR(4024),
         -- additional columns for AM variables
         am_creportuser VARCHAR(50),
         am_ccompany    VARCHAR(100),
         am_ctitle      VARCHAR(50),
         paramstr       VARCHAR(MAX)
      );

    CREATE TABLE #tmp_generic_dates
      (
         ssn               VARCHAR(20),
         work_date         DATE,
         work_dates_string VARCHAR(4000)
      );

    CREATE INDEX Ix_generic_dates_ssn
      ON #tmp_generic_dates(ssn);

    CREATE TABLE #tmp_client_id
      (
         client_id INT
      );

    SET @Sql = 'INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Ids, ',', ' UNION ALL Select ');

    EXEC sp_executesql
      @Sql;

    CREATE TABLE #tmp_project_id
      (
         project_id INT
      );

    SET @Sql = 'INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_Ids, ',', ' UNION ALL Select ');

    EXEC sp_executesql
      @Sql;

    CREATE TABLE #tmp_work_state_id
      (
         work_state_id VARCHAR(20)
      );

    SET @Sql = 'INSERT INTO #tmp_work_state_id Select '
                         + ''''
                         + REPLACE(@P_Work_States, ',', ''' UNION ALL SELECT ''')
                         + ''''

    EXEC sp_executesql
      @Sql;

    IF @P_Eor_Id IS NULL
      BEGIN
          SELECT *
          FROM   #tmp_treport;

          RETURN;
      END;

    SET @Swgv_Paramstr = '';

    IF @P_Client_Ids IS NOT NULL
      BEGIN
          SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Clients: ', (SELECT STUFF((SELECT DISTINCT
                                                                                         CONCAT(';', icl.am_customer_num)
                                                                                  FROM   Capspay.Cl_Client icl
                                                                                  JOIN   #tmp_client_id tc ON tc.client_id = icl.client_id
                                                                                  ORDER  BY
                                                                                   CONCAT(';', icl.am_customer_num)
                                                                                  FOR XML PATH ('')), 1, 1, '') AS Client_name), ';   ');
      END;

    IF @P_Project_Ids IS NOT NULL
      BEGIN
          SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Projects: ', (SELECT DISTINCT
                                                                            STUFF((SELECT DISTINCT
                                                                                          CONCAT(';', icl.proj_name)
                                                                                   FROM   Capspay.Cl_Project icl
                                                                                   JOIN   #tmp_project_id tp ON tp.project_id = icl.project_id
                                                                                   ORDER  BY
                                                                                    CONCAT(';', icl.proj_name)
                                                                                   FOR XML PATH ('')), 1, 1, '') AS Proj_Name), ';    ');
      END;

    IF @P_Invoice_Group_Id_From IS NOT NULL
      BEGIN
          SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Invoice Group: ', @P_Invoice_Group_Id_From);

          IF @P_Invoice_Group_Id_To IS NOT NULL
             AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ', @P_Invoice_Group_Id_To, ';    ');
          ELSE
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');
      END;

    IF @P_Invoice_Id_From IS NOT NULL
      BEGIN
          SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Invoice: ', @P_Invoice_Id_From);

          IF @P_Invoice_Id_To IS NOT NULL
             AND @P_Invoice_Id_To != @P_Invoice_Id_From
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ', @P_Invoice_Id_To, ';    ');
          ELSE
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');
      END;

    IF @P_Batch_Id_From IS NOT NULL
      BEGIN
          SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Batch: ', @P_Batch_Id_From);

          IF @P_Batch_Id_To IS NOT NULL
             AND @P_Batch_Id_To != @P_Batch_Id_From
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ', @P_Batch_Id_To, ';    ');
          ELSE
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');
      END;

    IF @P_Ssn_From IS NOT NULL
      BEGIN
          SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'SSN: ', @P_Ssn_From);

          IF @P_Ssn_To IS NOT NULL
             AND @P_Ssn_To != @P_Ssn_From
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ', @P_Ssn_To, ';    ');
          ELSE
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');
      END;

    IF @P_Work_States IS NOT NULL
      SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Work State: ', @P_Work_States, ';    ');

    IF @P_Invoice_Date_From IS NOT NULL
      BEGIN
          SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Invoice Date: ', FORMAT(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'));

          IF @P_Invoice_Date_To IS NOT NULL
             AND @P_Invoice_Date_To != @P_Invoice_Date_From
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ', FORMAT(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ');
          ELSE
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');
      END;

    IF @P_Work_Date_From IS NOT NULL
      BEGIN
          SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, 'Work Date: ', FORMAT(CONVERT(DATE, @P_Work_Date_From), 'MM/dd/yyyy'));

          IF @P_Work_Date_To IS NOT NULL
             AND @P_Work_Date_To != @P_Work_Date_From
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ' to ', FORMAT(CONVERT(DATE, @P_Work_Date_To), 'MM/dd/yyyy'), ';    ');
          ELSE
            SET @Swgv_Paramstr = CONCAT(@Swgv_Paramstr, ';    ');
      END;

    --  -----------------------------------
    --  Variables/Temp tables 
    --  -----------------------------------
    --
    --  variables 
    --
    SET @V_User_Name = (SELECT CONCAT(COALESCE(usr.first_name, ''), ' ', COALESCE(usr.last_name, ''))
                        FROM   Capspay.Sys_Security_User usr
                        WHERE  usr.security_user_id = @P_User_Id);
    SET @V_Eor_Name = (SELECT corp_name
                       FROM   Capspay.Aa_Eor
                       WHERE  eor_id = @P_Eor_Id
                              AND is_deleted = 0);
    SET @Swgv_Reporttitle = 'INSURANCE WORK REPORT';

    SELECT     MAX(sheet.pay_sheet_id) AS Pay_Sheet_Id,
               MAX(tch.eor_employee_id) AS Eor_Employee_Id,
               RTRIM(LTRIM(CONCAT(COALESCE(emp_master.ssn, ''), COALESCE(tcg.work_state, '')))) AS ssn,
               COALESCE(MAX(sheet.eor_loan_out_corp_id), 0) AS ideor_loan_out_corp,
               tch.timecard_header_id,
               COALESCE(tcg.timecard_day_id, 0) AS Timecard_Day_Id,
               CASE
                 WHEN COALESCE(MAX(tcg.work_state), '') = '' THEN
                   ''
                 ELSE
                   MAX(tcg.work_state)
               END AS work_state,
               MIN(tcg.work_start_date) AS work_start_date,
               MAX(tcg.work_end_date) AS work_end_date,
               CASE
                 WHEN DATEDIFF(Dd, MAX(tcg.work_end_date), MIN(tcg.work_start_date)) <> 0 THEN
                   1
                 ELSE
                   0
               END AS is_date_range,
               CASE
                 WHEN MAX(tc_type.timecard_type) = 'HRC'
                      AND MAX(tcg.work_end_date) != MIN(tcg.work_start_date) THEN
                   DATEDIFF(Dd, MAX(tcg.work_end_date), MIN(tcg.work_start_date))
                   + 1
                 ELSE
                   COUNT(DISTINCT CASE
                                    WHEN COALESCE(tcg.actual_work_hours, 0) != 0
                                          OR (tch.rate_units = 'H'
                                              AND COALESCE(tcg.g_hours, 0) != 0) THEN
                                      tcg.work_start_date
                                    ELSE
                                      NULL
                                  END)
               END AS work_days
    INTO       #tmp_tmpkeys
    FROM       Capspay.Tc_Timecard_Header tch
    INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                AND tcg.is_deleted = 0
    INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tch.pay_sheet_id = sheet.pay_sheet_id
                                             AND sheet.is_deleted = 0
    INNER JOIN Capspay.Pa_Batch batch ON tch.batch_id = batch.batch_id
                                         AND batch.is_deleted = 0
    INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
    INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                         AND inv.is_deleted = 0
    INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                   AND inv_grp.is_deleted = 0
    INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                  AND eor_emp.is_deleted = 0
    INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = eor_emp.eor_employee_master_id
                                                            AND emp_master.is_deleted = 0
    LEFT JOIN  Capspay.Su_Location location ON tcg.location_id = location.location_id
    LEFT JOIN  Capspay.Tc_Timecard_Type tc_type ON tc_type.timecard_type_id = tch.prev_timecard_type_id
                                                   AND tc_type.is_deleted = 0
    WHERE      (inv_grp.eor_id = @P_Eor_Id)
               AND (@P_Work_Date_From IS NULL
                     OR (tcg.work_start_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To))
               AND (@P_Work_States IS NULL
                     OR (tcg.work_state IN (SELECT work_state_id FROM #tmp_work_state_id)))
               AND (inv_grp.is_sent_to_accounting = 1)
               AND (@P_Invoice_Date_From IS NULL
                     OR (inv_grp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To))
               AND (@P_Ssn_From IS NULL
                     OR (emp_master.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To))
               AND (@P_Invoice_Group_Id_From IS NULL
                     OR (inv_grp.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
               AND (@P_Invoice_Id_From IS NULL
                     OR (inv.invoice_num BETWEEN @P_Invoice_Id_From AND @P_Invoice_Id_To))
               AND (@P_Client_Ids IS NULL
                     OR (cli.client_id IN (SELECT *
                                           FROM   #tmp_client_id)))
               AND (@P_Project_Ids IS NULL
                     OR (proj.project_id IN (SELECT *
                                             FROM   #tmp_project_id)))
               AND (@P_Batch_Id_From IS NULL
                     OR (batch.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To))
    GROUP      BY
      tch.timecard_header_id,
      COALESCE(tcg.timecard_day_id, 0),
      CONCAT(COALESCE(emp_master.ssn, ''), COALESCE(tcg.work_state, ''));

    CREATE INDEX Ix_tmpkeys_ssn
      ON #tmp_tmpkeys(ssn);

    CREATE INDEX Ix_tmpkeys_paysheet
      ON #tmp_tmpkeys(pay_sheet_id);

    CREATE INDEX Ix_tmpkeys_tch
      ON #tmp_tmpkeys(timecard_header_id);

    SELECT ssn,
           MAX(eor_employee_id) AS Eor_Employee_Id,
           MAX(pay_sheet_id) AS Pay_Sheet_Id,
           timecard_header_id,
           timecard_day_id,
           MAX(is_date_range) AS is_date_range
    INTO   #tmp_generic_keys
    FROM   #tmp_tmpkeys
    GROUP  BY
      timecard_header_id,
      timecard_day_id,
      ssn;

    CREATE INDEX Ix_generic_keys_idtc
      ON #tmp_generic_keys(timecard_header_id, timecard_day_id);

    CREATE INDEX Ix_generic_keys_ideor
      ON #tmp_generic_keys(eor_employee_id);

    INSERT #tmp_agg_tc
           (ssn,
            eor_employee_id,
            timecard_header_id,
            timecard_day_id,
            work_start_date,
            work_end_date,
            work_days)
    SELECT #tmp_Tmpkeys.ssn,
           MAX(#tmp_Tmpkeys.eor_employee_id) AS Eor_Employee_Id,
           #tmp_Tmpkeys.timecard_header_id,
           #tmp_Tmpkeys.timecard_day_id,
           MIN(#tmp_Tmpkeys.work_start_date) AS work_start_date,
           MAX(#tmp_Tmpkeys.work_end_date) AS work_end_date,
           MAX(COALESCE(#tmp_Tmpkeys.work_days, 0)) AS work_days
    FROM   #tmp_tmpkeys
    GROUP  BY
      #tmp_Tmpkeys.timecard_day_id,
      #tmp_Tmpkeys.ssn,
      #tmp_Tmpkeys.timecard_header_id;

    INSERT #tmp_agg_keys
           (ssn,
            eor_employee_id,
            work_state,
            work_start_date,
            work_end_date,
            work_days)
    SELECT #tmp_Tmpkeys.ssn,
           MAX(#tmp_Tmpkeys.eor_employee_id) AS Eor_Employee_Id,
           MAX(#tmp_Tmpkeys.work_state) AS work_state,
           MIN(#tmp_Tmpkeys.work_start_date) AS work_start_date,
           MAX(#tmp_Tmpkeys.work_end_date) AS work_end_date,
           MAX(COALESCE(#tmp_Tmpkeys.work_days, 0)) AS work_days
    FROM   #tmp_tmpkeys
    GROUP  BY
      #tmp_Tmpkeys.ssn;

    INSERT #tmp_generic_dates
    SELECT DISTINCT
           ssn,
           work_start_date,
           NULL
    FROM   #tmp_tmpkeys
    UNION
    SELECT DISTINCT
           wd.ssn,
           wd.work_date,
           NULL
    FROM   #tmp_agg_tc agg,
           (SELECT     k.ssn,
                       k.timecard_header_id,
                       tcd.timecard_day_id,
                       DATEADD(DAY, (a.a + (10 * b.a)), th.start_of_week) AS work_date
            FROM       #tmp_generic_keys k
            INNER JOIN Capspay.Tc_Timecard_Header th ON k.timecard_header_id = th.timecard_header_id
                                                        AND th.is_deleted = 0
            LEFT JOIN  Capspay.Tc_Timecard_Type type_tc ON type_tc.timecard_type_id = th.prev_timecard_type_id
            LEFT JOIN  Capspay.Tc_Timecard_Day tcd ON k.timecard_header_id = tcd.timecard_header_id
                                                      AND k.timecard_day_id = tcd.timecard_day_id
                                                      AND tcd.is_deleted = 0,
                       (SELECT 0 AS a
                        UNION ALL
                        SELECT 1
                        UNION ALL
                        SELECT 2
                        UNION ALL
                        SELECT 3
                        UNION ALL
                        SELECT 4
                        UNION ALL
                        SELECT 5
                        UNION ALL
                        SELECT 6
                        UNION ALL
                        SELECT 7
                        UNION ALL
                        SELECT 8
                        UNION ALL
                        SELECT 9) AS a,
                       (SELECT 0 AS a
                        UNION ALL
                        SELECT 1
                        UNION ALL
                        SELECT 2
                        UNION ALL
                        SELECT 3
                        UNION ALL
                        SELECT 4
                        UNION ALL
                        SELECT 5
                        UNION ALL
                        SELECT 6
                        UNION ALL
                        SELECT 7
                        UNION ALL
                        SELECT 8
                        UNION ALL
                        SELECT 9) AS b
            WHERE      type_tc.timecard_type = 'HRC'
                       AND k.is_date_range = 1) wd
    WHERE  agg.ssn = wd.ssn
           AND agg.timecard_header_id = wd.timecard_header_id
           AND agg.timecard_day_id = wd.timecard_day_id
           AND wd.work_date BETWEEN agg.work_start_date AND agg.work_end_date
           AND agg.work_start_date != agg.work_end_date
    GROUP  BY
      wd.ssn,
      wd.work_date;

    -- MY SQL-> GROUP BY ssn,work_date;
    --
    SELECT ssn,
           DATENAME(DAY, work_date) AS dt,
           MONTH(work_date) AS dm,
           YEAR(work_date) AS dy
    INTO   #tmp_generic_dates_stuff
    FROM   #tmp_generic_dates;

    SELECT DISTINCT
           ssn,
           DENSE_RANK()
             OVER (
               ORDER BY dy, dm ) AS rk,
           dy,
           CONCAT(' ', dm, '/', STUFF((SELECT CONCAT(', ', dt)
                                       FROM   #tmp_generic_dates_stuff AS t1
                                       WHERE  t1.ssn = t2.ssn
                                              AND t1.dm = t2.dm
                                              AND t1.dy = t2.dy
                                       GROUP  BY
                                        dt
                                       ORDER  BY
                                        CONVERT(INT, dt)
                                       FOR XML PATH('')), 1, 1, '')) AS returnval
    INTO   #tmp_generic_dates_stuff2
    FROM   #tmp_generic_dates_stuff AS t2;

    SELECT DISTINCT
           ssn,
           DENSE_RANK()
             OVER (
               ORDER BY dy ) AS rk,
           CONCAT(STUFF((SELECT CONCAT(',', t1.returnval)
                         FROM   #tmp_generic_dates_stuff2 t1
                         WHERE  t1.ssn = t2.ssn
                                AND t1.dy = t2.dy
                         ORDER  BY
                          rk
                         FOR XML PATH('')), 1, 1, ''), '/', dy) AS returnval
    INTO   #tmp_generic_dates_stuff3
    FROM   #tmp_generic_dates_stuff2 t2;

    SELECT DISTINCT
           ssn,
           STUFF((SELECT CONCAT(',', t1.returnval)
                  FROM   #tmp_generic_dates_stuff3 t1
                  WHERE  t1.ssn = t2.ssn
                  ORDER  BY
                   rk
                  FOR XML PATH('')), 1, 1, '') AS returnval
    INTO   #tmp_generic_dates_stuff4
    FROM   #tmp_generic_dates_stuff3 t2;

    UPDATE #tmp_generic_dates
    SET    work_dates_string = REPLACE(IIF(LEFT(returnval, 1) = '', STUFF(returnval, 1, 1, ''), returnval), '/ ', '/')
    FROM   #tmp_generic_dates gd
           JOIN #tmp_generic_dates_stuff4 gds2 ON gd.ssn = gds2.ssn;

    ----------------------------------------------------------------------------
    --	update SSN agg with dates string
    --
    UPDATE #tmp_agg_keys
    SET    work_dates = wd.work_dates_string
    FROM   #tmp_agg_keys agg
           INNER JOIN #tmp_generic_dates wd ON agg.ssn = wd.ssn;

    --	and days worked
    UPDATE #tmp_agg_keys
    SET    work_days = wd.work_days
    FROM   #tmp_agg_keys agg
           INNER JOIN (SELECT ssn,
                              COUNT(DISTINCT (work_date)) AS work_days
                       FROM   #tmp_generic_dates
                       GROUP  BY
                        ssn) wd ON agg.ssn = wd.ssn;

    --
    --	final results
    --	
    INSERT #tmp_treport
           (pay_sheet_id,
            client_name,
            project_name,
            payee,
            ssn,
            ssn_masked,
            sex,
            work_state,
            days,
            dates,
            am_creportuser,
            am_ccompany,
            am_ctitle,
            paramstr)
    SELECT     0 AS Pay_Sheet_Id,
               NULL AS client_name,
               NULL AS project_name,
               CONCAT((COALESCE(CONCAT(MAX(eor_master.last_name), ', '), '')), COALESCE(MAX(eor_master.first_name), ''), (COALESCE(CONCAT(' ', MAX(eor_master.middle_initial)), ''))) AS payee,
               CASE
                 WHEN LEN(COALESCE(eor_master.ssn, '')) > 8 THEN
                   STUFF((STUFF(eor_master.ssn, 4, 0, '-')), 7, 0, '-')
                 ELSE
                   eor_master.ssn
               END AS SSN,
               CONCAT('xxx-xx-', SUBSTRING(eor_master.ssn, 6, 4)) AS SSN_masked,
               MAX(eor_master.gender) AS gender,
               MAX(#tmp_Agg_Keys.work_state) AS work_state,
               MAX(#tmp_Agg_Keys.work_days) AS days,
               MAX(#tmp_Agg_Keys.work_dates) AS dates,
               @V_User_Name AS AM_cReportUser,
               @V_Eor_Name AS AM_cCompany,
               @Swgv_Reporttitle AS AM_cTitle,
               CASE
                 WHEN @P_Print_Params = 1 THEN
                   @Swgv_Paramstr
                 ELSE
                   ''
               END
    FROM       #tmp_agg_keys
    INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON #tmp_Agg_Keys.eor_employee_id = eor_emp.eor_employee_id
                                                  AND eor_emp.is_deleted = 0
    INNER JOIN Capspay.Eo_Eor_Employee_Master eor_master ON eor_master.eor_employee_master_id = eor_emp.eor_employee_master_id
                                                            AND eor_master.is_deleted = 0
    GROUP      BY
      eor_master.ssn,
      #tmp_Agg_Keys.work_state;

    --  -----------------------------------
    --  final sorted resultset
    --  -----------------------------------
    SELECT pay_sheet_id AS idPay_sheet,
           client_name AS client_name,
           project_name AS project_name,
           payee AS payee,
           ssn AS SSN,
           ssn_masked AS SSN_MASKED,
           sex AS sex,
           work_state AS work_state,
           days AS days,
           dates AS dates,
           am_creportuser AS AM_cReportUser,
           am_ccompany AS AM_cCompany,
           am_ctitle AS AM_cTitle,
           paramstr AS paramStr
    FROM   #tmp_treport
    ORDER  BY
      work_state,
      ssn;

    ----------------------------------------------------------------------------------------------------
    -- Drop Temp tables
    IF OBJECT_ID('tempdb..#tmp_treport') IS NOT NULL
      DROP TABLE #tmp_treport;

    IF OBJECT_ID('tempdb..#tmp_tmpKeys') IS NOT NULL
      DROP TABLE #tmp_tmpkeys;

    IF OBJECT_ID('tempdb..#tmp_generic_keys') IS NOT NULL
      DROP TABLE #tmp_generic_keys;

    IF OBJECT_ID('tempdb..#tmp_agg_TC') IS NOT NULL
      DROP TABLE #tmp_agg_tc;

    IF OBJECT_ID('tempdb..#tmp_agg_keys') IS NOT NULL
      DROP TABLE #tmp_agg_keys;

    IF OBJECT_ID('tempdb..#tmp_generic_dates') IS NOT NULL
      DROP TABLE #tmp_generic_dates;

    IF OBJECT_ID('tempdb..#tmp_ssn_delete') IS NOT NULL
      DROP TABLE #tmp_ssn_delete;

    IF OBJECT_ID('tempdb..#tmp_generic_dates_stuff') IS NOT NULL
      DROP TABLE #tmp_generic_dates_stuff;

    IF OBJECT_ID('tempdb..#tmp_generic_dates_stuff2') IS NOT NULL
      DROP TABLE #tmp_generic_dates_stuff2;

    IF OBJECT_ID('tempdb..#tmp_generic_dates_stuff3') IS NOT NULL
      DROP TABLE #tmp_generic_dates_stuff3;

    IF OBJECT_ID('tempdb..#tmp_generic_dates_stuff4') IS NOT NULL
      DROP TABLE #tmp_generic_dates_stuff4;

    IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
      DROP TABLE #tmp_project_id;

    IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
      DROP TABLE #tmp_client_id;

----------------------------------------------------------------------------------------------------
GO
