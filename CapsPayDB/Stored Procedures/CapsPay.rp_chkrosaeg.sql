SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_chkrosaeg] @P_Invoice_Group_From BIGINT,
                                         @P_Invoice_Group_To   BIGINT,
                                         @P_Office             TINYINT,-- CAP Office
                                         @P_Client_Id          VARCHAR(Max),-- Customer or Client Number
                                         @P_Invoice_From       BIGINT,-- Invoice number
                                         @P_Invoice_To         BIGINT,-- Invoice number
                                         @P_Project_Id         VARCHAR(Max),-- Job number
                                         @P_Batch_From         BIGINT,-- Transaction or Batch number
                                         @P_Batch_To           BIGINT,-- Transaction or Batch number
                                         @P_Invoice_Date_From  DATE,-- invoice date
                                         @P_Invoice_Date_To    DATE,-- invoice date
                                         @P_Due_Date_From      DATE,-- Due Date
                                         @P_Due_Date_To        DATE,-- Due Date
                                         @P_Check_Date_From    DATE,-- Deposit Check date
                                         @P_Check_Date_To      DATE,-- Deposit Check date    
                                         @P_Sort_By            VARCHAR(50),-- Sort by
                                         @P_Eor                TINYINT,-- peor
                                         @P_Userid             INT,-- User running report
                                         @P_Printparams        SMALLINT -- Report parameters
AS
    SPROC:

  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Paramstr VARCHAR(8000)

      IF isnull(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from CR, not Application
        BEGIN
            SET @P_Eor = '57'
            SET @P_Office = NULL
            SET @P_Client_Id = 'ANONYMOUS CONTENT - ANON01'
            SET @P_Invoice_From = NULL
            SET @P_Invoice_To = NULL
            SET @P_Project_Id = '90062'
            SET @P_Batch_From = NULL
            SET @P_Batch_To = NULL
            SET @P_Invoice_Date_From = NULL
            SET @P_Invoice_Date_To = NULL
            SET @P_Due_Date_From = NULL
            SET @P_Due_Date_To = NULL
            SET @P_Check_Date_From = NULL
            SET @P_Check_Date_To = NULL
            SET @P_Sort_By = 'Invoice #'
            SET @P_Userid = '8'
        END

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      DECLARE @Sql NVARCHAR(Max);
      DECLARE @Sqlproj NVARCHAR(Max);

      SET @Paramstr = ''

      IF @P_Eor IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Corp: ', (SELECT corp_name
                                                     FROM   Capspay.Aa_Eor
                                                     WHERE  eor_id = @P_Eor), ';    ')

      IF @P_Office IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Office: ', @P_Office)
        END

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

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

      IF @P_Invoice_Group_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Invoice Group: ', @P_Invoice_Group_From)

            IF @P_Invoice_Group_To IS NOT NULL
               AND @P_Invoice_Group_To != @P_Invoice_Group_From
              SET @Paramstr = concat(@Paramstr, ' to ', @P_Invoice_Group_To, ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Invoice #: ', @P_Invoice_From)

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @Paramstr = concat(@Paramstr, ' to ', @P_Invoice_To, ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      --IF @P_Project_Id IS NOT NULL
      --  BEGIN
      --      CREATE TABLE #tmp_project_id
      --        (
      --           project_id INT
      --        )

      --      SET @Sqlproj='INSERT INTO #tmp_project_id Select '
      --                   + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      --      EXEC sp_executesql
      --        @Sqlproj
      --  END

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Batch #: ', @P_Batch_From)

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @Paramstr = concat(@Paramstr, ' to ', @P_Batch_To, ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Invoice Date: ', CONVERT(VARCHAR, CONVERT(DATETIME, @P_Invoice_Date_From), 100))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @Paramstr = concat(@Paramstr, ' to ', CONVERT(VARCHAR, CONVERT(DATETIME, @P_Invoice_Date_To), 100), ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @P_Due_Date_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Due Date: ', CONVERT(VARCHAR, CONVERT(DATETIME, @P_Due_Date_From), 100))

            IF @P_Due_Date_To IS NOT NULL
               AND @P_Due_Date_To != @P_Due_Date_From
              SET @Paramstr = concat(@Paramstr, ' to ', CONVERT(VARCHAR, CONVERT(DATETIME, @P_Due_Date_To), 100), ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @Paramstr = concat(@Paramstr, 'Check Date: ', CONVERT(VARCHAR, CONVERT(DATETIME, @P_Check_Date_From), 100))

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @Paramstr = concat(@Paramstr, ' to ', CONVERT(VARCHAR, CONVERT(DATETIME, @P_Check_Date_To), 100), ';    ')
            ELSE
              SET @Paramstr = concat(@Paramstr, ';    ')
        END

      IF @P_Sort_By IS NOT NULL
        SET @Paramstr = concat(@Paramstr, 'Sort By: ', @P_Sort_By)
      ELSE
        SET @Paramstr = concat(@Paramstr, ';    ')

      -- Drop temp tables.
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tfinal

      CREATE TABLE #tmpkeys
        (
           idpay_sheet   BIGINT,
           dinvworkstart DATE,
           dinvworkend   DATE
        )

      -- Create final report table
      CREATE TABLE #tfinal
        (
           caggregate     VARCHAR(50),-- This is cinvno or Invoice Number
           cjobno         VARCHAR(50),
           cinvtrans      VARCHAR(20),
           dinvoice       DATE,
           dinvworkstart  DATE,
           dinvworkend    DATE,
           ccompany       VARCHAR(100),
           cjobname       VARCHAR(50),
           cpono          VARCHAR(50),
           cjobprod       VARCHAR(50),
           ccustprdno     VARCHAR(50),
           cprddesc       VARCHAR(Max),-- NULL, Unused in report
           pgrp           INT,-- Set to 2 in original stored procedure    
           cchkno         VARCHAR(50),
           cstatus        VARCHAR(10),
           chomedept      VARCHAR(10),
           dcheck         DATE,
           nchkamt        DECIMAL(16, 2),-- NULL, unused in report
           nepamt         DECIMAL(16, 2),-- NULL, unused in report    
           chktype        VARCHAR(50),
           clname         VARCHAR(50),
           cfname         VARCHAR(50),
           -- additional columns for AM variables
           am_creportuser VARCHAR(50),
           am_ccompany    VARCHAR(100),
           am_ctitle      VARCHAR(50),
           paramstr       VARCHAR(255)
        )

      --IF @P_Eor IS NULL
      --  BEGIN
      --      SELECT caggregate,
      --             cjobno,
      --             cinvtrans,
      --             dinvoice,
      --             dinvworkstart,
      --             dinvworkend,
      --             ccompany,
      --             cjobname,
      --             cpono,
      --             cjobprod,
      --             ccustprdno,
      --             cprddesc,
      --             pgrp,
      --             cchkno,
      --             cstatus,
      --             chomedept,
      --             dcheck,
      --             nchkamt,
      --             nepamt,
      --             chktype,
      --             clname,
      --             cfname,
      --             -- additional columns for AM variables
      --             AM_cReportUser,
      --             AM_cCompany,
      --             AM_cTitle,
      --             paramStr
      --      FROM   tResult
      --      RETURN
      --  END
      INSERT INTO #tmpkeys
                  (idpay_sheet,
                   dinvworkstart,
                   dinvworkend)
      SELECT pay_sheet_id AS idpay_sheet,
             MIN(work_start_date) AS dinvworkstart,
             MAX(work_end_date) AS dinvworkend
      FROM   (SELECT     sheet.pay_sheet_id,
                         tcgross.work_start_date,
                         tcgross.work_end_date
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
                                                   AND inv_grp.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON inv_grp.invoice_group_id = sheet.invoice_group_id
                                                       AND sheet.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tched ON sheet.pay_sheet_id = tched.pay_sheet_id
                                                             AND tched.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Gross tcgross ON tched.timecard_header_id = tcgross.timecard_header_id
                                                              AND tcgross.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                  AND cli.is_deleted = 0
              INNER JOIN Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
                                                     AND office.is_deleted = 0
              WHERE      inv_grp.eor_id = @P_Eor
                         AND (@P_Invoice_Group_From IS NULL
                               OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                                   AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                         AND (@P_Invoice_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_From
                                   AND inv.invoice_num <= @P_Invoice_To))
                         AND (@P_Batch_From IS NULL
                               OR (batch.batch_id >= @P_Batch_From
                                   AND batch.batch_id <= @P_Batch_To))
                         AND (@P_Office IS NULL
                               OR (office.office_id = @P_Office))
                         AND (@P_Client_Id IS NULL
                               OR (cli.client_id IN (SELECT *
                                                     FROM   #tmp_client_id)))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Check_Date_From IS NULL
                               OR (sheet.pay_date >= @P_Check_Date_From
                                   AND sheet.pay_date <= @P_Check_Date_To))
                         AND (inv_grp.is_sent_to_accounting = 1
                               OR ((@P_Invoice_Group_From IS NOT NULL
                                    AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                    OR (@P_Invoice_From IS NOT NULL
                                        AND @P_Invoice_From = @P_Invoice_To)
                                    OR (@P_Batch_From IS NOT NULL
                                        AND @P_Batch_From = @P_Batch_To)))
                         AND inv_grp.is_deleted = 0
              UNION ALL
              SELECT     sheet.pay_sheet_id,
                         expense.expense_date AS work_start_date,
                         expense.expense_date AS work_end_date
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
                                                   AND inv_grp.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON inv_grp.invoice_group_id = sheet.invoice_group_id
                                                       AND sheet.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tched ON sheet.pay_sheet_id = tched.pay_sheet_id
                                                             AND tched.is_deleted = 0
              INNER JOIN Capspay.Tc_Expense expense ON tched.timecard_header_id = expense.timecard_header_id
                                                       AND expense.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                  AND cli.is_deleted = 0
              INNER JOIN Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
                                                     AND office.is_deleted = 0
              WHERE      inv_grp.eor_id = @P_Eor
                         AND (@P_Invoice_Group_From IS NULL
                               OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                                   AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                         AND (@P_Invoice_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_From
                                   AND inv.invoice_num <= @P_Invoice_To))
                         AND (@P_Batch_From IS NULL
                               OR (batch.batch_id >= @P_Batch_From
                                   AND batch.batch_id <= @P_Batch_To))
                         AND (@P_Office IS NULL
                               OR (office.office_id = @P_Office))
                         AND (@P_Client_Id IS NULL
                               OR (cli.client_id IN (SELECT *
                                                     FROM   #tmp_client_id)))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Check_Date_From IS NULL
                               OR (sheet.pay_date >= @P_Check_Date_From
                                   AND sheet.pay_date <= @P_Check_Date_To))
                         AND (inv_grp.is_sent_to_accounting = 1
                               OR ((@P_Invoice_Group_From IS NOT NULL
                                    AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                    OR (@P_Invoice_From IS NOT NULL
                                        AND @P_Invoice_From = @P_Invoice_To)
                                    OR (@P_Batch_From IS NOT NULL
                                        AND @P_Batch_From = @P_Batch_To)))
                         AND inv_grp.is_deleted = 0
              UNION ALL
              SELECT     sheet.pay_sheet_id,
                         other.other_pay_date AS work_start_date,
                         other.other_pay_date AS work_end_date
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
                                                   AND inv_grp.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON inv_grp.invoice_group_id = sheet.invoice_group_id
                                                       AND sheet.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tched ON sheet.pay_sheet_id = tched.pay_sheet_id
                                                             AND tched.is_deleted = 0
              INNER JOIN Capspay.Tc_Other_Pay other ON tched.timecard_header_id = other.timecard_header_id
                                                       AND other.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                  AND cli.is_deleted = 0
              INNER JOIN Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
                                                     AND office.is_deleted = 0
              WHERE      inv_grp.eor_id = @P_Eor
                         AND (@P_Invoice_Group_From IS NULL
                               OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                                   AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                         AND (@P_Invoice_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_From
                                   AND inv.invoice_num <= @P_Invoice_To))
                         AND (@P_Batch_From IS NULL
                               OR (batch.batch_id >= @P_Batch_From
                                   AND batch.batch_id <= @P_Batch_To))
                         AND (@P_Office IS NULL
                               OR (office.office_id = @P_Office))
                         AND (@P_Client_Id IS NULL
                               OR (cli.client_id IN (SELECT *
                                                     FROM   #tmp_client_id)))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Check_Date_From IS NULL
                               OR (sheet.pay_date >= @P_Check_Date_From
                                   AND sheet.pay_date <= @P_Check_Date_To))
                         AND (inv_grp.is_sent_to_accounting = 1
                               OR ((@P_Invoice_Group_From IS NOT NULL
                                    AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                                    OR (@P_Invoice_From IS NOT NULL
                                        AND @P_Invoice_From = @P_Invoice_To)
                                    OR (@P_Batch_From IS NOT NULL
                                        AND @P_Batch_From = @P_Batch_To)))
                         AND inv_grp.is_deleted = 0)zz
      GROUP  BY
        pay_sheet_id

      INSERT INTO #tfinal
                  (caggregate,
                   cjobno,
                   cinvtrans,
                   dinvoice,
                   dinvworkstart,
                   dinvworkend,
                   ccompany,
                   cjobname,
                   cpono,
                   cjobprod,
                   ccustprdno,
                   cprddesc,
                   pgrp,
                   cchkno,
                   cstatus,
                   chomedept,
                   dcheck,
                   nchkamt,
                   nepamt,
                   chktype,
                   clname,
                   cfname,
                   am_creportuser,
                   am_ccompany,
                   am_ctitle,
                   paramstr)
      SELECT          isnull(CONVERT(VARCHAR, MAX(pri.invoice_num)), '') AS caggregate,
                      MAX(clp.job_number) AS cjobno,
                      MAX(pab.batch_id) AS cinvtrans,
                      MAX(prig.pay_date) AS invoice_date,
                      MAX(#tmpkeys.dinvworkstart) AS dinvworkstart,
                      MAX(#tmpkeys.dinvworkend) AS dinvworkend,
                      CASE
                        WHEN isnull(CONVERT(VARCHAR, MAX(clAddr.production_company)), '') != '' THEN
                          MAX(clAddr.production_company)
                        ELSE
                          MAX(clc.client_name)
                      END AS ccompany,
                     MAX(clp.proj_name) AS cjobname,
                      NULL AS cpono,
                     MAX(hType.contract_type) AS cjobprod,
                      isnull(CONVERT(VARCHAR, concat(MAX(clcpjn.prod_job_num), ' : ', MAX(clcpjn.description))), '') AS ccustprdno,
                      MAX(clp.description) AS cprddesc,
                      2 AS pgrp,
                      pspa.check_number AS cchkno,
                      MAX(eorem.status) AS cstatus,
                      MAX(home_department) AS chomedept,
                      MAX(pps.pay_date) AS dcheck,
                      SUM(CASE
                            WHEN payment_type = 'D' THEN
                              0
                            ELSE
                              pspa.amount
                          END) AS nchkamt,
                      SUM(CASE
                            WHEN payment_type = 'D' THEN
                              pspa.amount
                            ELSE
                              0
                          END) AS nepamt,
                      CASE MAX(payment_type)
                        WHEN 'C' THEN
                          'R'
                        ELSE
                          MAX(payment_type)
                      END AS chktype,
                      MAX(mast.last_name) AS last_name,
                      MAX(mast.first_name) AS first_name,
                      concat(isnull(MAX(ss_user.first_name), ''), ' ', isnull(MAX(ss_user.last_name), '')) AS AM_cReportUser,
                      MAX(eor.corp_name) AS AM_cCompany,
                      'Rose Quarter Check Roster' AS AM_cTitle,
                      @Paramstr AS paramStr
      FROM            #tmpkeys
      INNER JOIN      Capspay.Ps_Pay_Sheet pps ON #tmpkeys.idpay_sheet = pps.pay_sheet_id
                                                  AND pps.is_deleted = 0
      INNER JOIN      Capspay.Pr_Invoice_Group prig ON pps.invoice_group_id = prig.invoice_group_id
                                                       AND prig.is_deleted = 0
      INNER JOIN      Capspay.Pr_Invoice pri ON prig.invoice_group_id = pri.invoice_group_id
                                                AND pri.is_deleted = 0
      INNER JOIN      Capspay.Pa_Batch pab ON pri.invoice_id = pab.invoice_id
                                              AND pab.is_deleted = 0
      INNER JOIN      Capspay.Cl_Project clp ON pab.project_id = clp.project_id
      INNER JOIN      Capspay.Cl_Client clc ON clp.client_id = clc.client_id
      LEFT JOIN       Capspay.Cl_Client_Billing_Contact clAddr ON clc.client_id = clAddr.client_id
                                                                  AND clAddr.addr_type = 'P'
                                                                  AND clAddr.is_deleted = 0
      INNER JOIN      Capspay.Ps_Payment pspa ON pps.pay_sheet_id = pspa.pay_sheet_id
                                                 AND pspa.is_deleted = 0
      INNER JOIN      Capspay.Eo_Eor_Employee eorem ON pps.eor_employee_id = eorem.eor_employee_id
      INNER JOIN      Capspay.Eo_Eor_Employee_Master mast ON eorem.eor_employee_master_id = mast.eor_employee_master_id
      INNER JOIN      Capspay.Aa_Employee_Type emp_type ON pps.employee_type_id = emp_type.employee_type_id
      INNER JOIN      Capspay.Tc_Timecard_Header tched ON pps.pay_sheet_id = tched.pay_sheet_id
                                                          AND tched.is_deleted = 0
      LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num clcpjn ON tched.client_prod_job_num_id = clcpjn.client_prod_job_num_id
                                                               AND prig.client_id = clcpjn.client_id
                                                               AND clcpjn.is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_Eor_Loan_Out_Corp eorloc ON pps.eor_loan_out_corp_id = eorloc.eor_loan_out_corp_id
                                                             AND eorloc.is_deleted = 0
      LEFT JOIN       Capspay.Aa_Eor eor ON prig.eor_id = eor.eor_id
      LEFT JOIN       Capspay.Ax_Office axo ON pab.office_id = axo.office_id
      LEFT JOIN       Capspay.Sys_Security_User ss_user ON ss_user.security_user_id = @P_Userid
      INNER JOIN      Capspay.Hg_Contract_Type hType ON clp.contract_type_id = hType.contract_type_id
      GROUP           BY
        #tmpkeys.idpay_sheet,
        pspa.check_number

      SELECT *
      FROM   #tfinal
      ORDER  BY
        caggregate,
        cchkno

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tfinal

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id
  END 
GO
