SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_casting_audit] @P_Office_Id          VARCHAR(50),
                                         @P_Client_Id          VARCHAR(Max),
                                         @P_Project_Id         VARCHAR(Max),
                                         @P_Batch_Id_From      BIGINT,
                                         @P_Batch_Id_To            BIGINT,
                                         @P_Invoice_Num_From   BIGINT,
                                         @P_Invoice_Num_To     BIGINT,
                                         @P_Invoice_Group_From BIGINT,
                                         @P_Invoice_Group_To   BIGINT,
                                         @P_Invoice_Date_From  DATE,
                                         @P_Invoice_Date_To    DATE,
                                         @P_Work_Date_From     DATE,
                                         @P_Work_Date_To       DATE,
                                         @P_Printparams        SMALLINT,
                                         @P_Eor_Id             TINYINT,
                                         @P_User_Id            INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      --Handling empty string and zeoroes
      IF @P_Office_Id = ''
        SET @P_Office_Id = NULL;

      IF @P_Client_Id = ''
        SET @P_Client_Id = NULL;

      IF @P_Project_Id = ''
        SET @P_Project_Id = NULL;

      IF @P_Batch_Id_From = ''
        SET @P_Batch_Id_From = NULL;

      IF @P_Batch_Id_To = ''
        SET @P_Batch_Id_To = NULL;

      IF @P_Invoice_Num_From = ''
        SET @P_Invoice_Num_From = NULL;

      IF @P_Invoice_Num_To = ''
        SET @P_Invoice_Num_To = NULL;

      IF @P_Invoice_Group_From = ''
        SET @P_Invoice_Group_From = NULL;

      IF @P_Invoice_Group_To = ''
        SET @P_Invoice_Group_To = NULL;

      IF @P_Invoice_Date_From = ''
        SET @P_Invoice_Date_From = NULL;

      IF @P_Invoice_Date_To = ''
        SET @P_Invoice_Date_To = NULL;

      IF @P_Work_Date_From = ''
        SET @P_Work_Date_From = NULL;

      IF @P_Work_Date_To = ''
        SET @P_Work_Date_To = NULL;

      -- --------------------------------------------------------------------------------
      --  ---------------------------
      --  Development
      --  ---------------------------
      DECLARE @Paramstr VARCHAR(Max)
      DECLARE @Idoffice VARCHAR(8)
      DECLARE @Username VARCHAR(100)
      DECLARE @Eor VARCHAR(45)
      DECLARE @Reporttitle VARCHAR(30)
      DECLARE @Swgv_Idodffice VARCHAR(Max)
      DECLARE @Sql NVARCHAR(Max)

      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = '' -- running from CR, not Application
        BEGIN
            SET @P_Office_Id = NULL
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Batch_Id_From = NULL
            SET @P_Batch_Id_To = NULL
            SET @P_Invoice_Num_From = NULL
            SET @P_Invoice_Num_To = NULL
            SET @P_Invoice_Group_From = 383
            SET @P_Invoice_Group_To = 383
            SET @P_Invoice_Date_From = NULL
            SET @P_Invoice_Date_To = NULL
            SET @P_Work_Date_From = NULL
            SET @P_Work_Date_To = NULL
            SET @P_Printparams = 1
            SET @P_Eor_Id = '57' -- set to 57 when finished Dev - used for faster 'Database Verify'    
            SET @P_User_Id = 8
        END

      IF @P_Batch_Id_To IS NULL
        SET @P_Batch_Id_To = @P_Batch_Id_From

      IF @P_Invoice_Num_To IS NULL
        SET @P_Invoice_Num_To = @P_Invoice_Num_From

      IF @P_Invoice_Group_To IS NULL
        SET @P_Invoice_Group_To = @P_Invoice_Group_From

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @Sql='INSERT INTO #tmp_client_id Select '
                     + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @Sql='INSERT INTO #tmp_project_id Select '
                     + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END

      --  -----------------------------------
      --  check for valid parameters
      --  -----------------------------------
      --  --------------------------
      --  Parameter/criteria string
      --  --------------------------
      SET @Paramstr = ''

      IF @P_Office_Id IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Office: ', @P_Office_Id, ';    ')

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                concat(';', icl.am_customer_num)
                                                                         FROM   Capspay.Cl_Client icl
                                                                         JOIN   #tmp_client_id tc ON tc.client_id = icl.client_id
                                                                         ORDER  BY
                                                                          concat(';', icl.am_customer_num)
                                                                         FOR Xml Path ('')), 1, 1, '') AS Am_Customer_Num), ';    ')
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Project: ', (SELECT STUFF((SELECT DISTINCT
                                                                                 concat(';', icl.proj_name)
                                                                          FROM   Capspay.Cl_Project icl
                                                                          JOIN   #tmp_project_id tc ON tc.project_id = icl.project_id
                                                                          ORDER  BY
                                                                           concat(';', icl.proj_name)
                                                                          FOR Xml Path ('')), 1, 1, '') AS Proj_Name), ';    ')
        END

      IF @P_Batch_Id_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Batch: ', @P_Batch_Id_From)

            IF @P_Batch_Id_To IS NOT NULL
               AND @P_Batch_Id_To != @P_Batch_Id_From
              SET @Paramstr = concat(@Paramstr, ' to ', @P_Batch_Id_To, ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @P_Invoice_Group_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Invoice Group: ', @P_Invoice_Group_From)

            IF @P_Invoice_Group_To IS NOT NULL
               AND @P_Invoice_Group_To != @P_Invoice_Group_From
              SET @Paramstr = concat(@Paramstr, ' to ', @P_Invoice_Group_To, ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @P_Invoice_Num_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Invoice: ', @P_Invoice_Num_From)

            IF @P_Invoice_Num_To IS NOT NULL
               AND @P_Invoice_Num_To != @P_Invoice_Num_From
              SET @Paramstr = concat(@Paramstr, ' to ', @P_Invoice_Num_To, ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Invoice Date: ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @Paramstr = concat(@Paramstr, ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Work Date: ', format(CONVERT(DATE, @P_Work_Date_From), 'MM/dd/yyyy'))

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @Paramstr = concat(@Paramstr, ' to ', format(CONVERT(DATE, @P_Work_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      --  --------------------------
      --  Variables, Temp tables 
      --  --------------------------
      SET @Idoffice = (SELECT office_id
                       FROM   Capspay.Ax_Office
                       WHERE  office_id = @P_Office_Id
                              AND is_deleted = 0)
      SET @Username = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                       FROM   Capspay.Sys_Security_User usr
                       WHERE  usr.security_user_id = @P_User_Id)
      SET @Eor = (SELECT corp_name
                  FROM   Capspay.Aa_Eor
                  WHERE  eor_id = @P_Eor_Id
                         AND is_deleted = 0)
      SET @Reporttitle = 'Casting Timecard Audit Listing'

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      IF OBJECT_ID('tempdb..#pc_pay_card_gross') IS NOT NULL
        DROP TABLE #pc_pay_card_gross

      CREATE TABLE #treport
        (
           ccompany       VARCHAR(100),
           cjobno         VARCHAR(50),
           cjobname       VARCHAR(50),
           cinvno         VARCHAR(50),
           dinvoice       DATE,
           cinvtrans      VARCHAR(50),
           dweekend       DATE,
           cempname       VARCHAR(50),
           cperfesc       VARCHAR(200),
           cssn           VARCHAR(50),
           cfedid         VARCHAR(50),
           cempyco        VARCHAR(50),
           dworkstart     DATE,
           dworkend       DATE,
           cpaytype       VARCHAR(50),
           nunits         DECIMAL(16, 2),
           cpaydesc       VARCHAR(50),
           cp001lab       VARCHAR(50),
           cp005lab       VARCHAR(50),
           np001paid      DECIMAL(16, 2),
           np005paid      DECIMAL(16, 2),
           am_creportuser VARCHAR(50),
           am_ccompany    VARCHAR(100),
           am_ctitle      VARCHAR(50),
           paramstr       VARCHAR(512)
        )

      CREATE TABLE #pc_pay_card_gross
        (
           eor_employee_id    INT,
           timecard_header_id BIGINT,
           work_start_date    DATE,
           work_end_date      DATE,
           pay_units          DECIMAL(9, 2),
           pay_amount         DECIMAL(20, 2),
           pay_type           VARCHAR(20),
           description        VARCHAR(40),
           occupation         VARCHAR(255),
           is_session         BIT
        )

      --
      --Gross Amounts
      --
      INSERT #pc_pay_card_gross
      SELECT     tched.eor_employee_id,
                 tched.timecard_header_id,
                 tcgross.work_start_date,
                 tcgross.work_end_date,
                 tcgross.g_hours AS pay_units,
                 tcgross.g_gross AS pay_amount,
                 payType.pay_type,
                 payType.description,
                 hg.description AS occupation,
                 tcgross.Is_Expense AS is_session
      FROM       Capspay.Pr_Invoice_Group prgroup
      INNER JOIN Capspay.Pr_Invoice inv ON prgroup.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                     AND tched.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Gross tcgross ON tched.timecard_header_id = tcgross.timecard_header_id
                                                      AND tcgross.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type payType ON tcgross.pay_type_id = payType.pay_type_id
      INNER JOIN Capspay.Ax_Office office ON prgroup.office_id = office.office_id
      INNER JOIN Capspay.Cl_Project proj ON prgroup.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client clc ON proj.client_id = clc.client_id
      INNER JOIN Capspay.Hg_Schedule_Occupation hg ON tcGross.schedule_occupation_id = hg.schedule_occupation_id
      WHERE      prgroup.eor_id = @P_Eor_Id
                 AND (@P_Invoice_Group_From IS NULL
                       OR (prgroup.invoice_group_id >= @P_Invoice_Group_From
                           AND prgroup.invoice_group_id <= @P_Invoice_Group_To))
                 AND (@P_Invoice_Num_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_Num_From
                           AND inv.invoice_num <= @P_Invoice_Num_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (batch.batch_id >= @P_Batch_Id_From
                           AND batch.batch_id <= @P_Batch_Id_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (prgroup.pay_date >= @P_Invoice_Date_From
                           AND prgroup.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Work_Date_From IS NULL
                       OR (tcgross.work_start_date >= @P_Work_Date_From
                           AND tcgross.work_start_date <= @P_Work_Date_To))
                 AND (@P_Office_Id IS NULL
                       OR (prgroup.office_id = @P_Office_Id))
                 AND (@P_Client_Id IS NULL
                       OR (clc.client_id IN (SELECT *
                                             FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT *
                                               FROM   #tmp_project_id)))
                 --    AND (pCPJob_from IS NULL OR (cliProd.prod_job_num >= pCPJob_from AND cliProd.prod_job_num <= pCPJob_to))
                 AND (prgroup.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_From IS NOT NULL
                            AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                            OR (@P_Invoice_Num_From IS NOT NULL
                                AND @P_Invoice_Num_From = @P_Invoice_Num_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))
                 AND prgroup.is_deleted = 0

      INSERT #pc_pay_card_gross
      SELECT     tched.eor_employee_id,
                 tched.timecard_header_id,
                 expense.expense_date AS Work_Start_Date,
                 expense.expense_date AS Work_End_Date,
                 1 AS pay_units,
                 expense.expense_amount AS pay_amount,
                 payType.pay_type,
                 payType.description,
                 '' AS occupation,
                 1 AS is_session
      FROM       Capspay.Pr_Invoice_Group prgroup
      INNER JOIN Capspay.Pr_Invoice inv ON prgroup.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                     AND tched.is_deleted = 0
      INNER JOIN Capspay.Tc_Expense expense ON tched.timecard_header_id = expense.timecard_header_id
                                               AND expense.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type payType ON expense.pay_type_id = payType.pay_type_id
      INNER JOIN Capspay.Ax_Office office ON prgroup.office_id = office.office_id
      INNER JOIN Capspay.Cl_Project proj ON prgroup.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client clc ON proj.client_id = clc.client_id
      WHERE      prgroup.eor_id = @P_Eor_Id
                 AND (@P_Invoice_Group_From IS NULL
                       OR (prgroup.invoice_group_id >= @P_Invoice_Group_From
                           AND prgroup.invoice_group_id <= @P_Invoice_Group_To))
                 AND (@P_Invoice_Num_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_Num_From
                           AND inv.invoice_num <= @P_Invoice_Num_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (batch.batch_id >= @P_Batch_Id_From
                           AND batch.batch_id <= @P_Batch_Id_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (prgroup.pay_date >= @P_Invoice_Date_From
                           AND prgroup.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Work_Date_From IS NULL
                       OR (Expense.expense_date >= @P_Work_Date_From
                           AND Expense.expense_date <= @P_Work_Date_To))
                 AND (@P_Office_Id IS NULL
                       OR (prgroup.office_id = @P_Office_Id))
                 AND (@P_Client_Id IS NULL
                       OR (clc.client_id IN (SELECT *
                                             FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT *
                                               FROM   #tmp_project_id)))
                 --    AND (pCPJob_from IS NULL OR (cliProd.prod_job_num >= pCPJob_from AND cliProd.prod_job_num <= pCPJob_to))
                 AND (prgroup.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_From IS NOT NULL
                            AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                            OR (@P_Invoice_Num_From IS NOT NULL
                                AND @P_Invoice_Num_From = @P_Invoice_Num_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))
                 AND prgroup.is_deleted = 0

      INSERT #pc_pay_card_gross
      SELECT     tched.eor_employee_id,
                 tched.timecard_header_id,
                 other.other_pay_date AS Work_Start_Date,
                 other.other_pay_date AS Work_End_Date,
                 1 AS pay_units,
                 other.other_pay_total_gross AS pay_amount,
                 payType.pay_type,
                 payType.description,
                 '' AS occupation,
                 1 AS is_session
      FROM       Capspay.Pr_Invoice_Group prgroup
      INNER JOIN Capspay.Pr_Invoice inv ON prgroup.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                     AND tched.is_deleted = 0
      INNER JOIN Capspay.Tc_Other_Pay other ON tched.timecard_header_id = other.timecard_header_id
                                               AND other.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type payType ON other.pay_type_id = payType.pay_type_id
      INNER JOIN Capspay.Ax_Office office ON prgroup.office_id = office.office_id
      INNER JOIN Capspay.Cl_Project proj ON prgroup.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client clc ON proj.client_id = clc.client_id
      WHERE      prgroup.eor_id = @P_Eor_Id
                 AND (@P_Invoice_Group_From IS NULL
                       OR (prgroup.invoice_group_id >= @P_Invoice_Group_From
                           AND prgroup.invoice_group_id <= @P_Invoice_Group_To))
                 AND (@P_Invoice_Num_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_Num_From
                           AND inv.invoice_num <= @P_Invoice_Num_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (batch.batch_id >= @P_Batch_Id_From
                           AND batch.batch_id <= @P_Batch_Id_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (prgroup.pay_date >= @P_Invoice_Date_From
                           AND prgroup.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Work_Date_From IS NULL
                       OR (other.other_pay_date >= @P_Work_Date_From
                           AND other.other_pay_date <= @P_Work_Date_To))
                 AND (@P_Office_Id IS NULL
                       OR (prgroup.office_id = @P_Office_Id))
                 AND (@P_Client_Id IS NULL
                       OR (clc.client_id IN (SELECT *
                                             FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT *
                                               FROM   #tmp_project_id)))
                 --    AND (pCPJob_from IS NULL OR (cliProd.prod_job_num >= pCPJob_from AND cliProd.prod_job_num <= pCPJob_to))
                 AND (prgroup.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_From IS NOT NULL
                            AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                            OR (@P_Invoice_Num_From IS NOT NULL
                                AND @P_Invoice_Num_From = @P_Invoice_Num_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))
                 AND prgroup.is_deleted = 0

      --  ---------------------------
      --  Main query
      --  ---------------------------
      INSERT #treport
             (ccompany,
              cjobno,
              cjobname,
              cinvno,
              dinvoice,
              cinvtrans,
              dweekend,
              cempname,
              cperfesc,
              cssn,
              cfedid,
              cempyco,
              dworkstart,
              dworkend,
              cpaytype,
              nunits,
              cpaydesc,
              cp001lab,
              cp005lab,
              np001paid,
              np005paid,
              am_creportuser,
              am_ccompany,
              am_ctitle,
              paramstr)
      SELECT     clc.client_name AS client_name,
                 isnull(proj.job_number, '') AS job_number,
                 proj.proj_name AS proj_name,
                 inv.invoice_num AS invoice_num,
                 prgroup.pay_date AS pay_date,
                 STUFF((SELECT DISTINCT
                               concat(',', MAX(batch_id))
                        FROM   Capspay.Pa_Batch pb1
                        WHERE  MAX(inv.invoice_id) = pb1.invoice_id
                               AND pb1.is_deleted = 0
                        FOR Xml Path ('')), 1, 1, '') AS batch,
                 MIN(pcGross.work_end_date) AS week_ending,
                 concat((isnull(concat(eomast.last_name, ', '), '')), isnull(eomast.first_name, ''), (isnull(concat(' ', eomast.middle_initial), ''))) AS employee_name,
                 MAX(pcGross.occupation) AS occ_description,
                 concat('xxx-xx-', SUBSTRING(eomast.ssn, 6, 4)) AS SSN_masked,
                 loan.fed_id AS fed_id,
                 loan.corp_name AS corp_name,
                 pcGross.work_start_date AS work_start_date,
                 pcGross.work_end_date AS work_end_date,
                 pcGross.pay_type AS pay_type,
                 SUM(isnull(pcGross.pay_units, 0)) AS pay_units,
                 isnull(pcGross.description, '(missing description)') AS pay_description,
                 'Base' AS pay_label,
                 'Reimb Allow' AS exp_label,
                 SUM(CASE
                       WHEN isnull(pcGross.is_session, 0) = 0 THEN
                         isnull(pcGross.pay_amount, 0)
                       ELSE
                         0
                     END) AS pay_base,
                 SUM(CASE
                       WHEN isnull(pcGross.is_session, 0) = 1 THEN
                         isnull(pcGross.pay_amount, 0)
                       ELSE
                         0
                     END) AS pay_expense,
                 @Username AS AM_cReportUser,
                 @Eor AS AM_cCompany,
                 @Reporttitle AS AM_cTitle,
                 CASE
                   WHEN @P_Printparams = 1 THEN
                     @Paramstr
                   ELSE
                     ''
                 END
      FROM       #pc_pay_card_gross pcGross
      INNER JOIN Capspay.Tc_Timecard_Header tcHed ON pcGross.timecard_header_id = tcHed.timecard_header_id
                                                     AND tcHed.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group prgroup ON inv.invoice_group_id = prgroup.invoice_group_id
                                                     AND prgroup.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet paysht ON tcHed.pay_sheet_id = paysht.pay_sheet_id
                                                AND paysht.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON prgroup.project_id = proj.project_id
      INNER JOIN Capspay.Cl_Client clc ON proj.client_id = clc.client_id
      INNER JOIN Capspay.Eo_Eor_Employee eor ON tcHed.eor_employee_id = eor.eor_employee_id
      INNER JOIN Capspay.Eo_Eor_Employee_Master eomast ON eor.eor_employee_master_id = eomast.eor_employee_master_id
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor.eor_loan_out_corp_id = loan.eor_loan_out_corp_id
                                                      AND loan.is_deleted = 0
      GROUP      BY
        clc.client_name,
        isnull(proj.job_number, ''),
        proj.proj_name,
        inv.invoice_num,
        prgroup.pay_date,
        concat((isnull(concat(eomast.last_name, ', '), '')), isnull(eomast.first_name, ''), (isnull(concat(' ', eomast.middle_initial), ''))),
        concat('xxx-xx-', SUBSTRING(eomast.ssn, 6, 4)),
        loan.fed_id,
        loan.corp_name,
        pcGross.work_start_date,
        pcGross.work_end_date,
        pcGross.pay_type,
        isnull(pcGross.description, '(missing description)')

      --
      --  final	summaraized and sorted resultset
      --
      SELECT ccompany,
             cjobno,
             cjobname,
             cinvno,
             format(dinvoice, 'M/d/yy') AS dinvoice,
             cinvtrans,
             format(dweekend, 'M/d/yy') AS dweekend,
             cempname,
             cperfesc,
             cssn,
             cfedid,
             cempyco,
             format(dworkstart, 'M/d/yy') AS dworkstart,
             format(dworkend, 'M/d/yy') dworkend,
             cpaytype,
             nunits,
             cpaydesc,
             cp001lab,
             cp005lab,
             np001paid,
             np005paid,
             am_creportuser,
             am_ccompany,
             am_ctitle,
             paramstr
      FROM   #treport
      ORDER  BY
        ccompany,
        cjobno,
        cjobname,
        cinvno,
        cempname,
        cssn,
        #treport.dworkstart,
        #treport.dworkend,
        cpaytype

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

      IF OBJECT_ID('tempdb..#pc_pay_card_gross') IS NOT NULL
        DROP TABLE #pc_pay_card_gross

      IF OBJECT_ID('tempdb..#tmp_client_Id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_Id') IS NOT NULL
        DROP TABLE #tmp_project_id
  END

GO
