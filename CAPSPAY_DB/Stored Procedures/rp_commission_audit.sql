SET Quoted_identifier OFF

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_commission_audit] @P_Office_Id             TINYINT,
                                                 @P_Client_Id             VARCHAR(Max),
                                                 @P_Project_Id            VARCHAR(Max),
                                                 @P_Invoice_Group_Id_From BIGINT,
                                                 @P_Invoice_Group_Id_To   BIGINT,
                                                 @P_Invoice_Num_From      BIGINT,
                                                 @P_Invoice_Num_To        BIGINT,
                                                 @P_Batch_Id_From         BIGINT,
                                                 @P_Batch_Id_To           BIGINT,
                                                 @P_Invoice_Date_From     DATE,
                                                 @P_Invoice_Date_To       DATE,
                                                 @P_Print_Params          BIT,
                                                 @P_Eor_Id                TINYINT,
                                                 @P_User_Id               INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      -- Development
      DECLARE @V_Param_String VARCHAR(8000)
      DECLARE @V_User_Name VARCHAR(200)
      DECLARE @V_Eor_Name VARCHAR(100)
      DECLARE @V_Report_Title VARCHAR(100)
      DECLARE @Sql NVARCHAR(Max);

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

      IF OBJECT_ID('tempdb..#tmp_Keys') IS NOT NULL
        DROP TABLE #tmp_keys

      IF OBJECT_ID('tempdb..#tmp_Keys_PS') IS NOT NULL
        DROP TABLE #tmp_keys_ps

      IF OBJECT_ID('tempdb..#tmp_Keys_PC') IS NOT NULL
        DROP TABLE #tmp_keys_pc

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      CREATE TABLE #treport
        (
           invoice_group_id BIGINT,
           invoice_date     DATE,
           min_invoice      VARCHAR(20),
           pay_sheet_id     BIGINT,
           client_name      VARCHAR(100),
           project_name     VARCHAR(75),
           payee            VARCHAR(75),
           ssn              VARCHAR(15),
           ssn_masked       VARCHAR(15),
           invoice          VARCHAR(75),
           batch            VARCHAR(75),
           dinvworkstart    DATE,
           dinvworkend      DATE,
           occupation       VARCHAR(100),
           cempco           VARCHAR(100),
           cfedid           VARCHAR(75),
           gross            DECIMAL(20, 2),
           commission       DECIMAL(20, 2),
           net              DECIMAL(20, 2),
           -- additional columns for AM variables
           am_creportuser   VARCHAR(50),
           am_ccompany      VARCHAR(50),
           am_ctitle        VARCHAR(50),
           paramstr         VARCHAR(255)
        )

      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
        BEGIN
            SELECT *
            FROM   #treport

            RETURN
        END

      --  -----------------------------------
      --  check for valid parameters/set defaults
      --  -----------------------------------
      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @V_Param_String =''

      IF @P_Office_Id IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Office: ', @P_Office_Id, ';    ')

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Client: ', @P_Client_Id)
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Project: ', @P_Project_Id)
        END

      IF @P_Invoice_Group_Id_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Invoice Group: ', @P_Invoice_Group_Id_From)

            IF @P_Invoice_Group_Id_To IS NOT NULL
               AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', @P_Invoice_Group_Id_To, ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Invoice_Num_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Invoice: ', @P_Invoice_Num_From)

            IF @P_Invoice_Num_To IS NOT NULL
               AND @P_Invoice_Num_To != @P_Invoice_Num_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', @P_Invoice_Num_To, ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Batch_Id_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Batch: ', @P_Batch_Id_From)

            IF @P_Batch_Id_To IS NOT NULL
               AND @P_Batch_Id_To != @P_Batch_Id_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', @P_Batch_Id_To, ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Invoice Date: ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      --  -----------------------------------
      --  Variables/Temp tables 
      --  -----------------------------------
      --
      --  variables 
      --
      SET @V_User_Name = (SELECT concat(isnull((usr.first_name), ''), ' ', isnull((usr.last_name), ''))
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  usr.security_user_id = @P_User_Id)
      SET @V_Eor_Name = (SELECT corp_name
                         FROM   Capspay.Aa_Eor
                         WHERE  eor_id = @P_Eor_Id
                                AND is_deleted = 0)
      SET @V_Report_Title = 'COMMISSION AUDIT REPORT'

      CREATE TABLE #tmp_keys
        (
           pay_sheet_id       BIGINT,
           timecard_header_id BIGINT,
           invoice_group_id   BIGINT,
           client_name        VARCHAR(1000),
           project_name       VARCHAR(1000),
           min_invoice        VARCHAR(20),
           batch              VARCHAR(1000),
           invoice            VARCHAR(1000),
           occupation         VARCHAR(1000),
           min_work_date      DATE,
           max_work_date      DATE
        )

      CREATE INDEX Ix_pay_sheet_id
        ON #tmp_keys(pay_sheet_id)

      CREATE TABLE #tmp_keys_ps
        (
           pay_sheet_id BIGINT
        )

      CREATE INDEX Ix_pay_sheet_id
        ON #tmp_keys_ps(pay_sheet_id)

      CREATE TABLE #tmp_keys_pc
        (
           timecard_header_id BIGINT
        )

      CREATE INDEX Ix_timecard_header_id
        ON #tmp_keys_pc(timecard_header_id)

      --  -----------------------------------
      --  Grab all the keys
      --  -----------------------------------
      SELECT DISTINCT
             pay_sheet_id,
             timecard_header_id,
             invoice_group_id,
             client_name,
             project_name,
             min_invoice,
             batch,
             invoice,
             occupation AS occupation,
             min_work_date,
             max_work_date
      INTO   #tmp_pre_keys1
      FROM   (SELECT     ps.pay_sheet_id,
                         tch.timecard_header_id,
                         ig.invoice_group_id,
                         cl.client_name AS client_name,
                         proj.proj_name AS project_name,
                         inv.invoice_num AS min_invoice,
                         pb.batch_id AS batch,
                         inv.invoice_num AS invoice,
                         occ.description AS occupation,
                         tcg.work_start_date AS min_work_date,
                         tcg.work_end_date AS max_work_date
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                          AND tcg.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                        AND ig.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Ax_Office office ON pb.office_id = office.office_id
                                                     AND office.is_deleted = 0
              INNER JOIN Capspay.Hg_Schedule_Occupation occ ON occ.schedule_occupation_id = tcg.schedule_occupation_id
              WHERE      tch.is_deleted = 0
                         AND (ig.eor_id = @P_Eor_Id
                              AND (@P_Office_Id IS NULL
                                    OR (pb.office_id = @P_Office_Id))
                              AND (@P_Invoice_Group_Id_From IS NULL
                                    OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                        AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                              AND (@P_Invoice_Num_From IS NULL
                                    OR (inv.invoice_num >= @P_Invoice_Num_From
                                        AND inv.invoice_num <= @P_Invoice_Num_To))
                              AND (@P_Client_Id IS NULL
                                    OR (cl.client_id IN (SELECT client_id
                                                         FROM   #tmp_client_id)))
                              AND (@P_Project_Id IS NULL
                                    OR proj.project_id IN (SELECT project_id
                                                           FROM   #tmp_project_id))
                              AND (@P_Batch_Id_From IS NULL
                                    OR (pb.batch_id >= @P_Batch_Id_From
                                        AND pb.batch_id <= @P_Batch_Id_To))
                              AND (@P_Invoice_Date_From IS NULL
                                    OR (ig.pay_date >= @P_Invoice_Date_From
                                        AND ig.pay_date <= @P_Invoice_Date_To))
                              AND (ig.is_sent_to_accounting = 1
                                    OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                         AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                         OR (@P_Invoice_Num_From IS NOT NULL
                                             AND @P_Invoice_Num_From = @P_Invoice_Num_To)
                                         OR (@P_Batch_Id_From IS NOT NULL
                                             AND @P_Batch_Id_From = @P_Batch_Id_To)))
                              AND ig.is_deleted = 0)
              UNION ALL
              SELECT     ps.pay_sheet_id,
                         tch.timecard_header_id,
                         ig.invoice_group_id,
                         cl.client_name AS client_name,
                         proj.proj_name AS project_name,
                         inv.invoice_num AS min_invoice,
                         pb.batch_id AS batch,
                         inv.invoice_num AS invoice,
                         occ.description AS occupation,
                         tcg.expense_date AS min_work_date,
                         tcg.expense_date AS max_work_date
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN Capspay.Tc_Expense tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                   AND tcg.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                        AND ig.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Ax_Office office ON pb.office_id = office.office_id
                                                     AND office.is_deleted = 0
              INNER JOIN Capspay.Hg_Schedule_Occupation occ ON occ.schedule_occupation_id = tcg.schedule_occupation_id
              WHERE      tch.is_deleted = 0
                         AND (ig.eor_id = @P_Eor_Id
                              AND (@P_Office_Id IS NULL
                                    OR (pb.office_id = @P_Office_Id))
                              AND (@P_Invoice_Group_Id_From IS NULL
                                    OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                        AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                              AND (@P_Invoice_Num_From IS NULL
                                    OR (inv.invoice_num >= @P_Invoice_Num_From
                                        AND inv.invoice_num <= @P_Invoice_Num_To))
                              AND (@P_Client_Id IS NULL
                                    OR (cl.client_id IN (SELECT client_id
                                                         FROM   #tmp_client_id)))
                              AND (@P_Project_Id IS NULL
                                    OR proj.project_id IN (SELECT project_id
                                                           FROM   #tmp_project_id))
                              AND (@P_Batch_Id_From IS NULL
                                    OR (pb.batch_id >= @P_Batch_Id_From
                                        AND pb.batch_id <= @P_Batch_Id_To))
                              AND (@P_Invoice_Date_From IS NULL
                                    OR (ig.pay_date >= @P_Invoice_Date_From
                                        AND ig.pay_date <= @P_Invoice_Date_To))
                              AND (ig.is_sent_to_accounting = 1
                                    OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                         AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                         OR (@P_Invoice_Num_From IS NOT NULL
                                             AND @P_Invoice_Num_From = @P_Invoice_Num_To)
                                         OR (@P_Batch_Id_From IS NOT NULL
                                             AND @P_Batch_Id_From = @P_Batch_Id_To)))
                              AND ig.is_deleted = 0)
              UNION ALL
              SELECT     ps.pay_sheet_id,
                         tch.timecard_header_id,
                         ig.invoice_group_id,
                         cl.client_name AS client_name,
                         proj.proj_name AS project_name,
                         inv.invoice_num AS min_invoice,
                         pb.batch_id AS batch,
                         inv.invoice_num AS invoice,
                         occ.description AS occupation,
                         tcg.other_pay_date AS min_work_date,
                         tcg.other_pay_date AS max_work_date
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN Capspay.Tc_Other_Pay tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                     AND tcg.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                        AND ig.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                    AND ps.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Ax_Office office ON pb.office_id = office.office_id
                                                     AND office.is_deleted = 0
              INNER JOIN Capspay.Hg_Schedule_Occupation occ ON occ.schedule_occupation_id = tcg.schedule_occupation_id
              WHERE      tch.is_deleted = 0
                         AND (ig.eor_id = @P_Eor_Id
                              AND (@P_Office_Id IS NULL
                                    OR (pb.office_id = @P_Office_Id))
                              AND (@P_Invoice_Group_Id_From IS NULL
                                    OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                                        AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                              AND (@P_Invoice_Num_From IS NULL
                                    OR (inv.invoice_num >= @P_Invoice_Num_From
                                        AND inv.invoice_num <= @P_Invoice_Num_To))
                              AND (@P_Client_Id IS NULL
                                    OR (cl.client_id IN (SELECT client_id
                                                         FROM   #tmp_client_id)))
                              AND (@P_Project_Id IS NULL
                                    OR proj.project_id IN (SELECT project_id
                                                           FROM   #tmp_project_id))
                              AND (@P_Batch_Id_From IS NULL
                                    OR (pb.batch_id >= @P_Batch_Id_From
                                        AND pb.batch_id <= @P_Batch_Id_To))
                              AND (@P_Invoice_Date_From IS NULL
                                    OR (ig.pay_date >= @P_Invoice_Date_From
                                        AND ig.pay_date <= @P_Invoice_Date_To))
                              AND (ig.is_sent_to_accounting = 1
                                    OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                         AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                         OR (@P_Invoice_Num_From IS NOT NULL
                                             AND @P_Invoice_Num_From = @P_Invoice_Num_To)
                                         OR (@P_Batch_Id_From IS NOT NULL
                                             AND @P_Batch_Id_From = @P_Batch_Id_To)))
                              AND ig.is_deleted = 0)) AS a

      SELECT DISTINCT
             pay_sheet_id,
             timecard_header_id,
             invoice_group_id,
             client_name,
             project_name,
             min_invoice,
             batch,
             invoice,
             REPLACE(STUFF((SELECT DISTINCT
                                   concat(',', occupation)
                            FROM   #tmp_pre_keys1 i
                            WHERE  #tmp_Pre_Keys1.timecard_header_id = i.timecard_header_id
                            ORDER  BY
                             concat(',', occupation)
                            FOR Xml Path('')), 1, 1, ''), '&amp;', '&') AS occupation,
             min_work_date,
             max_work_date
      INTO   #tmp_pre_keys
      FROM   #tmp_pre_keys1

      INSERT #tmp_keys
      SELECT pay_sheet_id,
             timecard_header_id,
             invoice_group_id,
             client_name,
             project_name,
             min_invoice,
             batch,
             invoice,
             occupation,
             MIN(min_work_date) AS min_work_date,
             MAX(max_work_date) AS max_work_date
      FROM   #tmp_pre_keys
      GROUP  BY
        pay_sheet_id,
        timecard_header_id,
        invoice_group_id,
        client_name,
        project_name,
        min_invoice,
        batch,
        invoice,
        occupation

      INSERT #tmp_keys_ps
      SELECT DISTINCT
             pay_sheet_id
      FROM   #tmp_keys

      INSERT #tmp_keys_pc
      SELECT DISTINCT
             timecard_header_id
      FROM   #tmp_keys

      --  -----------------------------------
      --  Aggregated results
      --  -----------------------------------
      INSERT #treport
             (invoice_group_id,
              invoice_date,
              min_invoice,
              pay_sheet_id,
              client_name,
              project_name,
              payee,
              ssn,
              ssn_masked,
              invoice,
              batch,
              dinvworkstart,
              dinvworkend,
              occupation,
              cempco,
              cfedid,
              gross,
              commission,
              net,
              am_creportuser,
              am_ccompany,
              am_ctitle,
              paramstr)
      SELECT     ig.invoice_group_id AS Invoice_group_id,
                 ig.pay_date,
                 #tmp_Keys.min_invoice,
                 #tmp_Keys.pay_sheet_id,
                 REPLACE(#tmp_Keys.client_name, '&amp;', '&'),
                 #tmp_Keys.project_name,
                 concat((isnull(concat(ps.last_name, ', '), '')), isnull((ps.first_name), ''), (isnull(concat(' ', ps.middle_initial), ''))) AS payee,
                 CASE
                   WHEN LEN(isnull((ps.ssn), '')) > 8 THEN
                     STUFF((STUFF(ps.ssn, 4, 0, '-')), 7, 0, '-')
                   ELSE
                     ps.ssn
                 END AS SSN,
                 concat('xxx-xx-', SUBSTRING(ps.ssn, 6, 4)) AS SSN_masked,
                 #tmp_Keys.invoice,
                 #tmp_Keys.batch,
                 MIN(#tmp_Keys.min_work_date)AS min_work_date,
                 MAX(#tmp_Keys.max_work_date) AS max_work_date,
                 REPLACE(MIN(#tmp_Keys.occupation), '&amp;', '&'),
                 loan_out.corp_name,
                 loan_out.fed_id AS corp_number,
                 SUM((isnull(tcg.pay_amount, 0))) AS gross,
                 NULL AS commission,
                 isnull(pp.Amount, 0) AS net_check,
                 @V_User_Name AS AM_cReportUser,
                 @V_Eor_Name AS AM_cCompany,
                 @V_Report_Title AS AM_cTitle,
                 CASE
                   WHEN @P_Print_Params = 1 THEN
                     @V_Param_String
                   ELSE
                     ''
                 END
      FROM       #tmp_keys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = #tmp_Keys.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON ps.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
                                                          AND loan_out.is_deleted = 0
      LEFT JOIN  (SELECT     ps.pay_sheet_id,
                             SUM(pp.amount) AS amount
                  FROM       #tmp_keys_ps ps
                  INNER JOIN Capspay.Ps_Payment pp ON ps.pay_sheet_id = pp.Pay_sheet_id
                                                      AND pp.is_deleted = 0
                  GROUP      BY
                   ps.pay_sheet_id) pp ON tch.pay_sheet_id = pp.pay_sheet_id
      LEFT JOIN  (SELECT timecard_header_id,
                         SUM(tc_gross.pay_amount) AS pay_amount
                  FROM   (SELECT     pc.timecard_header_id,
                                     tcg.g_gross AS pay_amount
                          FROM       #tmp_keys_pc pc
                          INNER JOIN Capspay.Tc_Timecard_Gross tcg ON pc.timecard_header_id = tcg.timecard_header_id
                                                                      AND tcg.is_deleted = 0
                          UNION ALL
                          SELECT     pc.timecard_header_id,
                                     tcg.expense_amount AS gross
                          FROM       #tmp_keys_pc pc
                          INNER JOIN Capspay.Tc_Expense tcg ON pc.timecard_header_id = tcg.timecard_header_id
                                                               AND tcg.is_deleted = 0
                          UNION ALL
                          SELECT     pc.timecard_header_id,
                                     tcg.other_pay_total_gross AS gross
                          FROM       #tmp_keys_pc pc
                          INNER JOIN Capspay.Tc_Other_Pay tcg ON pc.timecard_header_id = tcg.timecard_header_id
                                                                 AND tcg.is_deleted = 0) AS tc_gross
                  GROUP  BY
                   timecard_header_id) tcg ON #tmp_Keys.timecard_header_id = tcg.timecard_header_id
      GROUP      BY
        ig.invoice_group_id,
        ig.pay_date,
        #tmp_Keys.min_invoice,
        #tmp_Keys.pay_sheet_id,
        REPLACE(#tmp_Keys.client_name, '&amp;', '&'),
        #tmp_Keys.project_name,
        concat((isnull(concat(ps.last_name, ', '), '')), isnull((ps.first_name), ''), (isnull(concat(' ', ps.middle_initial), ''))),
        CASE
          WHEN LEN(isnull((ps.ssn), '')) > 8 THEN
            STUFF((STUFF(ps.ssn, 4, 0, '-')), 7, 0, '-')
          ELSE
            ps.ssn
        END,
        concat('xxx-xx-', SUBSTRING(ps.ssn, 6, 4)),
        #tmp_Keys.invoice,
        #tmp_Keys.batch,
        loan_out.corp_name,
        loan_out.fed_id,
        isnull(pp.Amount, 0)

      --  -----------------------------------
      --  final sorted resultset
      --  -----------------------------------
      SELECT invoice_group_id,
             format(invoice_date, 'M/d/yy') AS invoice_date,
             pay_sheet_id,
             client_name,
             project_name,
             payee,
             ssn,
             ssn_masked,
             invoice,
             batch,
             format(dinvworkstart, 'M/d/yy') AS dinvworkstart,
             format(dinvworkend, 'M/d/yy') AS dinvworkend,
             occupation,
             cempco,
             cfedid,
             gross,
             commission,
             net,
             am_creportuser,
             am_ccompany,
             am_ctitle,
             paramstr
      FROM   #treport
      ORDER  BY
        batch,
        invoice,
        min_invoice,
        payee

      IF OBJECT_ID('tempdb..#tmp_Keys') IS NOT NULL
        DROP TABLE #tmp_keys

      IF OBJECT_ID('tempdb..#tmp_Keys_PS') IS NOT NULL
        DROP TABLE #tmp_keys_ps

      IF OBJECT_ID('tempdb..#tmp_Keys_PC') IS NOT NULL
        DROP TABLE #tmp_keys_pc

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport
  END

Go 
