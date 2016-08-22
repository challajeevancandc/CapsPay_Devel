SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

<<<<<<< .mine
Go

SET Quoted_identifier ON

GO

=======
>>>>>>> .r6645
CREATE PROCEDURE [CapsPay].[rp_simple_check_register] @P_Office                TINYINT,
                                                      @P_Client_Id             VARCHAR(Max),
                                                      @P_Project_Id            VARCHAR(Max),
                                                      @P_Invoice_Group_Id_From BIGINT,
                                                      @P_Invoice_Group_Id_To   BIGINT,
                                                      @P_Invoice_Num_From      BIGINT,
                                                      @P_Invoice_Num_To        BIGINT,
                                                      @P_Bank_Id               VARCHAR(Max),
                                                      @P_Ssn_From              VARCHAR(10),
                                                      @P_Ssn_To                VARCHAR(10),
                                                      @P_Invoice_Date_From     DATE,
                                                      @P_Invoice_Date_To       DATE,
                                                      @P_Check_Date_From       DATE,
                                                      @P_Check_Date_To         DATE,
                                                      @P_Aggregate_By          VARCHAR(50),
                                                      @P_Is_Show_Adjustment    BIT,
                                                      @P_Eor_Id                TINYINT,
                                                      @P_User_Id               INT
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      --	Development
      SET Nocount ON;

      DECLARE @V_Office_Id TINYINT
      DECLARE @V_User_Name VARCHAR(500)
      DECLARE @Sql NVARCHAR(Max);

      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
        SET @P_Eor_Id = '57'

      --  Variables/Temp tables 
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmp_SCR') IS NOT NULL
        DROP TABLE #tmp_scr

      IF OBJECT_ID('tempdb..#tmp_SCR_Keys') IS NOT NULL
        DROP TABLE #tmp_scr_keys

      IF OBJECT_ID('tempdb..#tmp_SCR_Keys_PS') IS NOT NULL
        DROP TABLE #tmp_scr_keys_ps

      IF OBJECT_ID('tempdb..#tmp_SCR_Gross') IS NOT NULL
        DROP TABLE #tmp_scr_gross

      IF OBJECT_ID('tempdb..#tmp_SCR_Ded') IS NOT NULL
        DROP TABLE #tmp_scr_ded

      IF OBJECT_ID('tempdb..#tmp_SCR_Chk') IS NOT NULL
        DROP TABLE #tmp_scr_chk

      IF OBJECT_ID('tempdb..#tmp_SCR_Chk_Dep') IS NOT NULL
        DROP TABLE #tmp_scr_chk_dep

      IF OBJECT_ID('tempdb..#tmp_SCR_Chk_Seq') IS NOT NULL
        DROP TABLE #tmp_scr_chk_seq

      IF OBJECT_ID('tempdb..#tmp_WD') IS NOT NULL
        DROP TABLE #tmp_wd

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      IF OBJECT_ID('tempdb..#tmp_min_max_work_dates') IS NOT NULL
        DROP TABLE #tmp_min_max_work_dates

      CREATE TABLE #tmp_scr_keys
        (
           table_id              BIGINT IDENTITY,
           invoice_group_id      BIGINT,
           pay_sheet_id          BIGINT,
           ps_payment_id         BIGINT,
           pay_sheet_reprint_id  BIGINT,
           reissued_check_detail VARCHAR(500),
           is_negative           SMALLINT DEFAULT 0,
           is_adjustment         SMALLINT DEFAULT 0,
           is_reissued_from      SMALLINT DEFAULT 0,
           is_reissued_to        SMALLINT DEFAULT 0,
           PRIMARY KEY(table_id)
        )

      CREATE TABLE #tmp_scr_keys_ps
        (
           pay_sheet_id           BIGINT,
           pay_sheet_reprint_id   BIGINT,
           pay_sheet_id_coalesced BIGINT,
           is_adjustment          SMALLINT DEFAULT 0,
           PRIMARY KEY(pay_sheet_id)
        )

      CREATE INDEX Ix_tmpscrkeys_idpay_sheet
        ON #tmp_scr_keys(pay_sheet_id)

      CREATE INDEX Ix_tmpscrkeysps_idpay_sheet_reprint
        ON #tmp_scr_keys_ps(pay_sheet_reprint_id)

      CREATE INDEX Ix_tmpscrkeysps_idpay_sheet_coalesced
        ON #tmp_scr_keys_ps(pay_sheet_id_coalesced)

      SET @P_Is_Show_Adjustment = isnull(@P_Is_Show_Adjustment, 0)
      SET @V_Office_Id = (SELECT office_id
                          FROM   Capspay.Ax_Office
                          WHERE  process_center_name = @P_Office
                                 AND is_deleted = 0)
      SET @V_User_Name = (SELECT isnull(usr.first_name, '') + ' '
                                 + isnull(usr.last_name, '')
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  usr.security_user_id = @P_User_Id)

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

      CREATE TABLE #tmp_bank_id
        (
           bank_id TINYINT
        )

      SET @Sql='INSERT INTO #tmp_bank_id Select '
               + REPLACE(@P_Bank_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      --  Grab the keys
      INSERT #tmp_scr_keys
             (invoice_group_id,
              pay_sheet_id,
              ps_payment_id,
              pay_sheet_reprint_id,
              is_negative)
      SELECT     DISTINCT
                 ig.invoice_group_id,
                 ps.pay_sheet_id,
                 pp.ps_payment_id,
                 ps.pay_sheet_reprint_id,
                 CASE
                   WHEN RTRIM(LTRIM(tcha.adjustment_type)) != 'REISSUE_CHECK' THEN
                     isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), (CASE
                                                                                                                                       WHEN tchavoid.timecard_header_id IS NOT NULL THEN
                                                                                                                                         1
                                                                                                                                       ELSE
                                                                                                                                         0
                                                                                                                                     END))
                   ELSE
                     0
                 END AS is_negative
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                         AND cl.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON ig.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment pp ON pp.pay_sheet_id = ps.pay_sheet_id
                                          AND pp.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      LEFT JOIN  Capspay.Aa_Bank bank ON ig.bank_id = bank.bank_id
                                         AND bank.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      -- 	for adjustments
      LEFT JOIN  Capspay.Tc_Timecard_Header tchvoid ON tch.timecard_header_adjusted_from_id = tchvoid.timecard_header_id
                                                       AND tchvoid.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tchavoid ON tchavoid.timecard_header_id = tchvoid.timecard_header_id
                                                                   AND tchavoid.is_deleted = 0
                                                                   AND tchavoid.void_type = 'Void'
      WHERE      ig.eor_id = @P_Eor_Id
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (ig.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Num_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_Num_From
                           AND inv.invoice_num <= @P_Invoice_Num_To))
                 AND (@P_Office IS NULL
                       OR (ig.office_id = @V_Office_Id))
                 AND (@P_Client_Id IS NULL
                       OR (cl.client_id IN (SELECT *
                                            FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (Proj.project_id IN (SELECT *
                                               FROM   #tmp_project_id)))
                 AND (@P_Bank_Id IS NULL
                       OR (bank.Bank_Id IN (SELECT *
                                               FROM   #tmp_bank_id)))
                 AND (@P_Ssn_From IS NULL
                       OR (ps.ssn >= @P_Ssn_From
                           AND ps.ssn <= @P_Ssn_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (ig.pay_date >= @P_Invoice_Date_From
                           AND ig.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (ps.pay_date >= @P_Check_Date_From
                           AND ps.pay_date <= @P_Check_Date_To))
                 AND (ig.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Num_From IS NOT NULL
                                AND @P_Invoice_Num_From = @P_Invoice_Num_To)))
                 AND (NOT(isnull(tcha.is_void_check, 0) = 1
                          AND ((@P_Invoice_Group_Id_From IS NOT NULL
                                AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                OR (@P_Invoice_Num_From IS NOT NULL
                                    AND @P_Invoice_Num_From = @P_Invoice_Num_To))))
                 AND ig.is_deleted = 0

      --	look for re-issue detail (reissue from...)	
      UPDATE #tmp_scr_keys
      SET    is_reissued_from = 1,
             reissued_check_detail = 'Re-issue of original check '
                                     + CAST(sheetReprint.check_number AS VARCHAR)
                                     + ' dated '
                                     + isnull(format(sheetReprint.pay_date, 'MM/dd/yyyy'), '')
      FROM   #tmp_scr_keys
             INNER JOIN Capspay.Ps_Pay_Sheet sheetReprint ON #tmp_Scr_Keys.pay_sheet_reprint_id = sheetReprint.pay_sheet_id
                                                             AND sheetReprint.is_deleted = 0

      --	look for re-issue detail (reissued to...)	
      UPDATE #tmp_scr_keys
      SET    is_reissued_to = 1,
             reissued_check_detail = 'Re-issued on check '
                                     + CAST(sheetReprint.check_number AS VARCHAR)
                                     + ' dated '
                                     + isnull(format(sheetReprint.pay_date, 'MM/dd/yyyy'), '')
      FROM   #tmp_scr_keys
             INNER JOIN Capspay.Ps_Pay_Sheet sheetReprint ON #tmp_Scr_Keys.pay_sheet_id = sheetReprint.pay_sheet_reprint_id
                                                             AND sheetReprint.is_deleted = 0

      --	pay sheet keys table
      INSERT #tmp_scr_keys_ps
             (pay_sheet_id,
              pay_sheet_reprint_id,
              pay_sheet_id_coalesced,
              is_adjustment)
      SELECT pay_sheet_id,
             MAX(pay_sheet_reprint_id) AS pay_sheet_reprint_id,
             -- if(tmp_SCR_Keys.is_reissued_to = 1, pay_sheet_id, 
             COALESCE(MAX(pay_sheet_reprint_id), pay_sheet_id) AS pay_sheet_id_coalesced,
             MIN(is_negative) AS is_adjustment
      FROM   #tmp_scr_keys
      GROUP  BY
        pay_sheet_id

      SELECT *
      INTO   #tmp_gross_lines
      FROM   (
             --Gross
             SELECT     tch.pay_sheet_id,
                        un.union_id,
                        isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                        isnull(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
                        tcg.g_gross AS pay_amount,
                        tcg.is_taxable,
                        isnull(tcha.is_negative_adjustment, 0) AS Is_Negative_Adjustment,
                        isnull(tcha.is_void_check, 0) AS Is_Void_Check
             FROM       Capspay.Tc_Timecard_Header tch
             INNER JOIN #tmp_scr_keys_ps ps ON ps.pay_sheet_id = tch.pay_sheet_id
             INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                       AND tcd.is_deleted = 0
             INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                         AND tcg.timecard_day_id = tcd.timecard_day_id
                                                         AND tcg.is_deleted = 0
             INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                     AND un.is_deleted = 0
             LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                      AND tcha.is_deleted = 0
             WHERE      tch.is_deleted = 0
             UNION ALL
             --Hour card expenses with no timecard day
             SELECT     tch.pay_sheet_id,
                        un.union_id,
                        tcg.work_start_date AS Work_Start_Date,
                        tcg.work_end_date AS Work_End_Date,
                        tcg.g_gross AS pay_amount,
                        tcg.is_taxable,
                        isnull(tcha.is_negative_adjustment, 0) AS Is_Negative_Adjustment,
                        isnull(tcha.is_void_check, 0) AS Is_Void_Check
             FROM       Capspay.Tc_Timecard_Header tch
             INNER JOIN #tmp_scr_keys_ps ps ON ps.pay_sheet_id = tch.pay_sheet_id
             INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                         AND tcg.is_deleted = 0
             INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                     AND un.is_deleted = 0
             LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                      AND tcha.is_deleted = 0
             WHERE      tch.is_deleted = 0
                        AND tcg.timecard_day_id IS NULL
             --Expenses
             UNION ALL
             SELECT     tch.pay_sheet_id,
                        un.union_id,
                        tce.expense_date AS Work_Start_Date,
                        tce.expense_date AS Work_End_Date,
                        tce.expense_amount AS pay_amount,
                        tce.is_taxable,
                        isnull(tcha.is_negative_adjustment, 0) AS Is_Negative_Adjustment,
                        isnull(tcha.is_void_check, 0) AS Is_Void_Check
             FROM       Capspay.Tc_Timecard_Header tch
             INNER JOIN #tmp_scr_keys_ps ps ON ps.pay_sheet_id = tch.pay_sheet_id
             INNER JOIN Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                  AND tce.is_deleted = 0
             INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                     AND un.is_deleted = 0
             LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                      AND tcha.is_deleted = 0
             WHERE      tch.is_deleted = 0
                        AND isnull(tch.timecard_type_id, 0) != 5
              --Other Pay
              UNION ALL
              SELECT     tch.pay_sheet_id,
                         un.union_id,
                         tco.other_pay_date AS Work_Start_Date,
                         tco.other_pay_date AS Work_End_Date,
                         tco.other_pay_total_gross AS pay_amount,
                         is_taxable AS is_taxable,
                         isnull(tcha.is_negative_adjustment, 0) AS Is_Negative_Adjustment,
                         isnull(tcha.is_void_check, 0) AS Is_Void_Check
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN #tmp_scr_keys_ps ps ON ps.pay_sheet_id = tch.pay_sheet_id
              INNER JOIN Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                     AND tco.is_deleted = 0
              INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                      AND un.is_deleted = 0
              LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                       AND tcha.is_deleted = 0
              WHERE      tch.is_deleted = 0
                         AND isnull(tch.timecard_type_id, 0) != 5) AS a

      --  Gross Pay by pay_sheet
      SELECT     tcg.pay_sheet_id,
                 isnull(iif(tcg.is_void_check > tcg.is_negative_adjustment, tcg.is_void_check, tcg.is_negative_adjustment), 0) AS is_negative,
                 tcg.union_id AS union_id,
                 MIN(CASE
                       WHEN tcg.is_negative_adjustment = 1 THEN
                         NULL
                       ELSE
                         tcg.work_start_date
                     END) AS min_work_date,
                 MAX(CASE
                       WHEN tcg.is_negative_adjustment = 1 THEN
                         NULL
                       ELSE
                         tcg.work_end_date
                     END) AS max_work_date,
                 SUM(CASE
                       WHEN emp_type.employee_type_id != 2
                            AND isnull(tcg.is_taxable, 1) = 1 THEN
                         tcg.pay_amount
                       ELSE
                         0
                     END) AS taxable_gross,
                 SUM(CASE
                       WHEN isnull(tcg.is_taxable, 1) = 0 THEN
                         tcg.pay_amount
                       ELSE
                         0
                     END) AS nontaxable_gross,
                 SUM(CASE
                       WHEN emp_type.employee_type_id = 2
                            AND isnull(tcg.is_taxable, 1) = 1 THEN
                         tcg.pay_amount
                       ELSE
                         0
                     END) AS corp_gross,
                 SUM(isnull(tcg.pay_amount, 0)) AS total_gross
      INTO       #tmp_scr_gross
      FROM       #tmp_gross_lines tcg
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tcg.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = emp.employee_type_id
                                                      AND emp_type.is_deleted = 0
      GROUP      BY
        tcg.pay_sheet_id,
        tcg.union_id,
        isnull(iif(tcg.is_void_check > tcg.is_negative_adjustment, tcg.is_void_check, tcg.is_negative_adjustment), 0)

      --	pay sheet default work dates
      SELECT pay_sheet_id,
             MIN(min_work_date) AS min_work_date,
             MAX(max_work_date) AS max_work_date
      INTO   #tmp_wd
      FROM   #tmp_scr_gross
      GROUP  BY
        pay_sheet_id

      --  Deductions (taxes, deductions, garnishments) by pay_sheet
      --  emp taxes
      SELECT     #tmp_Scr_Keys_Ps.pay_sheet_id,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 'T' AS ded_category,
                 CAST(CASE
                        WHEN isnull((tax_type.tax_type), '') LIKE '%FICA%' THEN
                          'tax_FICA'
                        WHEN isnull((tax_type.tax_type), '') LIKE '%MEDI%' THEN
                          'tax_MEDI'
                        WHEN isnull((tax_type.tax_type), '') LIKE '%FIT%' THEN
                          'tax_FIT'
                        WHEN isnull((tax_type.tax_type), '') LIKE '%SIT%' THEN
                          'tax_SIT'
                        WHEN isnull(tax_type.is_local, 0) = 1 THEN
                          'tax_local'
                        ELSE
                          'tax_other'
                      END AS CHAR(20)) AS ded_type,
                 CAST(SUM(isnull(emp_tax.amount, 0)) AS DECIMAL(20, 2)) AS ded_amount
      INTO       #tmp_scr_ded
      FROM       #tmp_scr_keys_ps
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = #tmp_Scr_Keys_Ps.pay_sheet_id_coalesced
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Ps_Eor_Tax emp_tax ON tch.timecard_header_id = emp_tax.timecard_header_id
                                               AND emp_tax.is_employee_tax = 1
                                               AND emp_tax.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type tax_type ON emp_tax.tax_type_id = tax_type.tax_type_id
                                                 AND tax_type.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = emp_tax.timecard_header_void_id
                                                               AND tcha.is_deleted = 0
      GROUP      BY
        #tmp_Scr_Keys_Ps.pay_sheet_id,
        isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0),
        CAST(CASE
               WHEN isnull((tax_type.tax_type), '') LIKE '%FICA%' THEN
                 'tax_FICA'
               WHEN isnull((tax_type.tax_type), '') LIKE '%MEDI%' THEN
                 'tax_MEDI'
               WHEN isnull((tax_type.tax_type), '') LIKE '%FIT%' THEN
                 'tax_FIT'
               WHEN isnull((tax_type.tax_type), '') LIKE '%SIT%' THEN
                 'tax_SIT'
               WHEN isnull(tax_type.is_local, 0) = 1 THEN
                 'tax_local'
               ELSE
                 'tax_other'
             END AS CHAR(20))

      --  emp deductions    
      INSERT #tmp_scr_ded
      SELECT     #tmp_Scr_Keys_Ps.pay_sheet_id,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 'D' AS ded_category,
                 'Deductions' AS ded_type,
                 SUM(isnull(deduction.amount, 0)) AS ded_amount
      FROM       #tmp_scr_keys_ps
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmp_Scr_Keys_Ps.pay_sheet_id_coalesced = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Deduction deduction ON tch.timecard_header_id = deduction.timecard_header_id
                                                            AND deduction.is_not_taken = 0
                                                            AND deduction.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      GROUP      BY
        #tmp_Scr_Keys_Ps.pay_sheet_id,
        isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0)

      --  garnisments and trust funds
      INSERT #tmp_scr_ded
      SELECT     #tmp_Scr_Keys_Ps.pay_sheet_id,
                 IIF(deduction.Ps_Deduction_Adjustment_From_Id IS NOT NULL,1,0) AS is_negative,
                 'G' AS ded_category,
                 'Deductions' AS ded_type,
                 SUM(isnull(deduction.amount, 0)) AS ded_amount
      FROM       #tmp_scr_keys_ps
      INNER JOIN Capspay.Ps_Deduction deduction ON #tmp_Scr_Keys_Ps.pay_sheet_id_coalesced = deduction.pay_sheet_id
                                                   AND deduction.is_deleted = 0
      GROUP      BY
        #tmp_Scr_Keys_Ps.pay_sheet_id,
        IIF(deduction.Ps_Deduction_Adjustment_From_Id IS NOT NULL,1,0)

      --  Payments - by pay_sheet
      SELECT     DISTINCT
                 #tmp_Scr_Keys_Ps.pay_sheet_id,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), #tmp_Scr_Keys_Ps.is_adjustment) AS is_negative,
                 CASE
                   WHEN #tmp_Scr_Keys_Ps.pay_sheet_reprint_id IS NOT NULL THEN
                     1
                   ELSE
                     0
                 END AS is_reissue,
                 payment.ps_payment_id AS ps_payment_id,
                 isnull(payment.payment_number, 1) AS payment_number,
                 payment.check_number AS check_number,
                 payment.payment_status AS payment_status,
                 isnull(payment.payment_type, 'C') AS payment_type,
                 CASE
                   WHEN payment.payment_type = 'C' THEN
                     isnull(payment.amount, 0)
                   ELSE
                     0
                 END AS check_amount,
                 CASE
                   WHEN payment.payment_type = 'D' THEN
                     isnull(payment.amount, 0)
                   ELSE
                     0
                 END AS deposit_amount,
                 tcha.void_type AS void_type
      INTO       #tmp_scr_chk
      FROM       #tmp_scr_keys_ps
      LEFT JOIN  Capspay.Ps_Pay_Sheet sheetReissue ON sheetReissue.pay_sheet_reprint_id = #tmp_Scr_Keys_Ps.pay_sheet_id
                                                      AND sheetReissue.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment payment ON COALESCE(sheetReissue.pay_sheet_id, #tmp_Scr_Keys_Ps.pay_sheet_id) = payment.pay_sheet_id
                                               AND payment.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = payment.pay_sheet_id
                                                   AND tch.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = payment.timecard_header_void_id
                                                               AND tcha.is_deleted = 0
      WHERE      (isnull(tcha.timecard_header_id, 0) = 0
                   OR payment.payment_status = 'V')

      SELECT pay_sheet_id,
             is_negative,
             is_reissue AS is_reissue,
             ps_payment_id AS ps_payment_id,
             payment_number AS payment_number,
             check_number,
             payment_status AS payment_status,
             payment_type AS payment_type,
             SUM(check_amount) AS check_amount,
             SUM(deposit_amount) AS deposit_amount,
             void_type AS void_type
      INTO   #tmp_scr_chk_dep
      FROM   #tmp_scr_chk
      GROUP  BY
        pay_sheet_id,
        is_negative,
        is_reissue,
        ps_payment_id,
        payment_number,
        check_number,
        payment_status,
        payment_type,
        void_type

      --	first check for each pay_sheet (in case we have dup payment_number)
      SELECT #tmp_Scr_Chk_Dep.pay_sheet_id,
             MAX(iif(is_negative = 1, 1, 0)) AS is_negative,
             isnull(MIN(payment_number), 1) AS payment_number,
             MAX(#tmp_Scr_Chk_Dep.ps_payment_id) AS ps_payment_id
      INTO   #tmp_scr_chk_seq
      FROM   #tmp_scr_chk_dep
      WHERE  is_reissue = 0
              OR (is_reissue = 1
                  AND payment_status != 'V')
      GROUP  BY
        #tmp_Scr_Chk_Dep.pay_sheet_id,
        CASE
          WHEN void_type = 'Void' THEN
            void_type
          ELSE
            ''
        END -- ,	is_negative
      ORDER  BY
        MAX(check_number);

      SELECT    #tmp_Scr_Keys.pay_sheet_id,
                MIN(isnull(#tmp_Scr_Gross.min_work_date, #tmp_Wd.min_work_date)) AS min_work_date,
                MAX(isnull(#tmp_Scr_Gross.max_work_date, #tmp_Wd.max_work_date)) AS max_work_date
      INTO      #tmp_min_max_work_dates
      FROM      #tmp_scr_keys
      LEFT JOIN #tmp_scr_gross ON #tmp_Scr_Gross.pay_sheet_id = #tmp_Scr_Keys.pay_sheet_id
      LEFT JOIN #tmp_wd ON #tmp_Scr_Keys.pay_sheet_id = #tmp_Wd.pay_sheet_id
      GROUP     BY
        #tmp_Scr_Keys.pay_sheet_id

      --  Final resultset
      --  aggregate keys based on level of detail
      SELECT     DISTINCT
                 ps.pay_sheet_id AS idpay_sheet,
                 iif(#tmp_Scr_Keys.is_negative = 1, 1, 0) AS is_negative,
                 office.office_id AS order_col1,
                 CASE
                   WHEN isnull(@P_Aggregate_By, 'Invoice') = 'Bank' THEN
                     0
                   ELSE
                     ig.invoice_group_id
                 END AS idInvoice_group,
                 office.process_center_name AS Process_Center_Name,
                 isnull((office.addr_line_1), '') AS Addr_Line_1,
                 isnull((office.addr_line_2), '') AS Addr_Line_2,
                 isnull((office.addr_city), '') AS Addr_City,
                 isnull((office.addr_state), '') AS Addr_State,
                 isnull((office.addr_zip), '') AS Addr_Zip,
                 isnull((office.addr_country), '') AS Addr_Country,
                 isnull((office.phone), '') AS phone,
                 cl.client_id AS idClient,
                 REPLACE(cl.am_customer_num, '&amp;', '&') AS am_customer_num,
                 REPLACE((CASE
                            WHEN isnull(@P_Aggregate_By, 'Invoice') = 'Bank' THEN
                              ''
                            ELSE
                              CASE
                                WHEN isnull(CONVERT(VARCHAR, clAddr.production_company), '') != '' THEN
                                  clAddr.production_company
                                ELSE
                                  cl.client_name
                              END
                          END), '&amp;', '&') AS Client_Name,
                 (CASE
                    WHEN isnull(@P_Aggregate_By, 'Invoice') = 'Bank' THEN
                      ''
                    ELSE
                      REPLACE((STUFF((SELECT     DISTINCT
                                                 concat(',', proj1.proj_name)
                                      FROM       #tmp_scr_keys tskey1
                                      INNER JOIN Capspay.Pr_Invoice_Group inv_grp1 ON tskey1.invoice_group_id = inv_grp1.invoice_group_id
                                                                                      AND inv_grp1.is_deleted = 0
                                      INNER JOIN Capspay.Pr_Invoice inv1 ON inv_grp1.invoice_group_id = inv1.invoice_group_id
                                                                            AND inv1.is_deleted = 0
                                      INNER JOIN Capspay.Pa_Batch batch1 ON inv1.invoice_id = batch1.invoice_id
                                                                            AND batch1.is_deleted = 0
                                      INNER JOIN Capspay.Cl_Project proj1 ON batch1.project_id = proj1.project_id
                                                                             AND proj1.is_deleted = 0
                                      WHERE      #tmp_Scr_Keys.pay_sheet_id = tskey1.pay_sheet_id
                                      ORDER      BY
                                       concat(',', proj1.proj_name)
                                      FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 1, '')), '&amp;', '&')
                  END) AS Proj_Name,
                 ps.ssn AS SSN,
                 'xxx-xx-' + SUBSTRING(ps.ssn, 6, 4) AS SSN_masked,
                 'xxx-xx-' + SUBSTRING(ps.ssn, 6, 4) AS employee_number,
                 (isnull(concat(ps.last_name, ', '), '')) + isnull((ps.first_name), '') + (isnull(concat(' ', ps.middle_initial), '')) AS payee,
                 loan_out.corp_name AS corp_name,
                 loan_out.fed_id AS fed_id,
                 STUFF((SELECT     DISTINCT
                                   concat(',', ipb.batch_id)
                        FROM       Capspay.Pa_Batch ipb
                        INNER JOIN Capspay.Pr_Invoice iinv ON iinv.invoice_id = ipb.invoice_id
                                                              AND iinv.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice_Group iig ON iig.invoice_group_id = iinv.invoice_group_id
                                                                   AND iig.is_deleted = 0
                        WHERE      ipb.is_deleted = 0
                                   AND #tmp_Scr_Keys.invoice_group_id = iig.invoice_group_id
                        FOR Xml Path('')), 1, 1, '') AS [batches],
                 ps.pay_date AS pay_date,
                 STUFF((SELECT     DISTINCT
                                   concat(',', iinv.invoice_num)
                        FROM       Capspay.Pr_Invoice iinv
                        INNER JOIN Capspay.Pr_Invoice_Group iig ON iig.invoice_group_id = iinv.invoice_group_id
                                                                   AND iig.is_deleted = 0
                        WHERE      iinv.is_deleted = 0
                                   AND #tmp_Scr_Keys.invoice_group_id = iig.invoice_group_id
                        FOR Xml Path('')), 1, 1, '') AS invoice_numbers,
                 chk.check_number,
                 #tmp_Min_Max_Work_Dates.min_work_date AS min_work_date,
                 #tmp_Min_Max_Work_Dates.max_work_date AS max_work_date,
                 #tmp_Scr_Gross.union_id AS union_id,
                 #tmp_Scr_Gross.taxable_gross AS taxable_gross,
                 #tmp_Scr_Gross.nontaxable_gross AS nontaxable_gross,
                 #tmp_Scr_Gross.corp_gross AS corp_gross,
                 #tmp_Scr_Gross.total_gross AS total_gross,
                 isnull(Ded.tax_fica, 0) AS tax_FICA,
                 isnull(Ded.tax_medi, 0) AS tax_MEDI,
                 isnull(Ded.tax_fit, 0) AS tax_FIT,
                 isnull(Ded.tax_sit, 0) AS tax_SIT,
                 isnull(Ded.tax_local, 0) AS tax_local,
                 isnull(Ded.tax_other, 0) AS tax_other,
                 isnull(Ded.deduction_amount, 0) AS deduction_amount,
                 CASE
                   WHEN chk.is_negative = #tmp_Scr_Keys.is_negative THEN
                     chk.check_amount
                   ELSE
                     0
                 END AS check_amount,
                 CASE
                   WHEN chk.is_negative = #tmp_Scr_Keys.is_negative THEN
                     chk.deposit_amount
                   ELSE
                     0
                 END AS deposit_amount,
                 CAST(0 AS DECIMAL(18, 2)) AS calcd_net,
                 #tmp_Scr_Keys.is_reissued_from AS is_reissued_from,
                 #tmp_Scr_Keys.is_reissued_to AS is_reissued_to,
                 chk.payment_type AS payment_type,
                 chk.payment_status AS payment_status,
                 #tmp_Scr_Keys.reissued_check_detail AS reissued_check_detail,
                 isnull(@P_Aggregate_By, 'Invoice') AS aggregate_by_header,
                 CASE
                   WHEN isnull(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                     CAST(ig.invoice_group_id AS VARCHAR(30))
                   WHEN @P_Aggregate_By = 'Bank' THEN
                     bank.bank_no
                   WHEN @P_Aggregate_By = 'Job' THEN
                     proj.proj_name
                   ELSE
                     ps.ssn
                 END AS aggregate_by,
                 CASE
                   WHEN isnull(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                     CAST(ig.invoice_group_id AS VARCHAR(30))
                   WHEN @P_Aggregate_By = 'Bank' THEN
                     bank.bank_no
                   ELSE
                     'a1'
                 END AS order_by_1,
                 chk.check_number AS order_by_2,
                 concat(chk.payment_number, + ' ' + chk.ps_payment_id) AS payment_order,
                 @V_User_Name AS UserName,
                 eor.corp_name AS eor_name,
                 CASE
                   WHEN eor.logo_path IS NULL
                         OR eor.logo_path = '' THEN
                     ''
                   ELSE
                     eor.logo_path
                 END AS logo_path
      INTO       #tmp_scr
      FROM       #tmp_scr_keys
      LEFT JOIN  (SELECT pay_sheet_id,
                         is_negative AS is_negative,
                         ps_payment_id,
                         payment_status AS payment_status,
                         payment_number,
                         check_number AS check_number,
                         SUM(check_amount) AS check_amount,
                         SUM(deposit_amount) AS deposit_amount,
                         payment_type AS payment_type
                  FROM   #tmp_scr_chk_dep
                  GROUP  BY
                   pay_sheet_id,
                   is_negative,
                   ps_payment_id,
                   payment_status,
                   payment_number,
                   check_number,
                   payment_type) chk ON #tmp_Scr_Keys.pay_sheet_id = chk.pay_sheet_id
                                        AND #tmp_Scr_Keys.ps_payment_id = chk.ps_payment_id
      LEFT JOIN  #tmp_scr_chk_seq ON #tmp_Scr_Keys.pay_sheet_id = #tmp_Scr_Chk_Seq.pay_sheet_id
                                     AND #tmp_Scr_Chk_Seq.ps_payment_id = chk.ps_payment_id
      LEFT JOIN  #tmp_scr_gross ON #tmp_Scr_Keys.pay_sheet_id = #tmp_Scr_Gross.pay_sheet_id
                                   AND #tmp_Scr_Keys.is_negative = #tmp_Scr_Gross.is_negative
                                   AND #tmp_Scr_Chk_Seq.ps_payment_id = chk.ps_payment_id
      LEFT JOIN  #tmp_wd ON #tmp_Scr_Keys.pay_sheet_id = #tmp_Wd.pay_sheet_id
      LEFT JOIN  #tmp_min_max_work_dates ON #tmp_Min_Max_Work_Dates.pay_sheet_id = #tmp_Scr_Keys.pay_sheet_id
      LEFT JOIN  (SELECT pay_sheet_id,
                         is_negative,
                         SUM(CASE
                               WHEN ded_type = 'tax_FICA' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS tax_FICA,
                         SUM(CASE
                               WHEN ded_type = 'tax_MEDI' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS tax_MEDI,
                         SUM(CASE
                               WHEN ded_type = 'tax_FIT' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS tax_FIT,
                         SUM(CASE
                               WHEN ded_type = 'tax_SIT' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS tax_SIT,
                         SUM(CASE
                               WHEN ded_type = 'tax_local' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS tax_local,
                         SUM(CASE
                               WHEN ded_type = 'tax_other' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS tax_other,
                         SUM(CASE
                               WHEN ded_type = 'deductions' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS deduction_amount
                  FROM   #tmp_scr_ded
                  GROUP  BY
                   pay_sheet_id,
                   is_negative) Ded ON #tmp_Scr_Keys.pay_sheet_id = Ded.pay_sheet_id
                                       AND #tmp_Scr_Keys.is_negative = Ded.is_negative
                                       AND #tmp_Scr_Chk_Seq.ps_payment_id = chk.ps_payment_id
      INNER JOIN Capspay.Pr_Invoice_Group ig ON #tmp_Scr_Keys.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      LEFT JOIN  Capspay.Aa_Bank bank ON ig.bank_id = bank.bank_id
                                         AND bank.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON ig.client_id = cl.client_id
                                         AND cl.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cl.client_id = clAddr.client_id
                                                             AND clAddr.addr_type = 'P'
                                                             AND clAddr.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmp_Scr_Keys.pay_sheet_id = ps.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office ON COALESCE(ig.invoice_office_id, pb.invoice_office_id) = office.office_id
                                             AND office.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON ig.eor_id = eor.eor_id
                                       AND eor.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON ps.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
                                                          AND loan_out.is_deleted = 0
      WHERE      (isnull(#tmp_Scr_Gross.total_gross, 0) + CASE WHEN chk.is_negative = #tmp_Scr_Keys.is_negative THEN (chk.check_amount+chk.deposit_amount) ELSE 0 END != 0)
      ORDER      BY
        order_by_1,
        order_by_2,
        payee,
        ps.pay_sheet_id,
        iif(#tmp_Scr_Keys.is_negative = 1, 1, 0) DESC,
        chk.check_number,
        payment_order

      --chk.payment_number,
      --chk.ps_payment_id
      --chk.payment_number,
      --chk.ps_payment_id
      -- Make all values zero if payment status is Void
      UPDATE #tmp_scr
      SET    #tmp_scr.calcd_net = 0,
             #tmp_scr.check_amount = 0,
             #tmp_scr.total_gross = 0,
             #tmp_scr.tax_fica = 0,
             #tmp_scr.tax_medi = 0,
             #tmp_scr.tax_fit = 0,
             #tmp_scr.tax_sit = 0,
             #tmp_scr.tax_local = 0,
             #tmp_scr.tax_other = 0,
             #tmp_scr.deduction_amount = 0,
             #tmp_scr.taxable_gross = 0,
             #tmp_scr.nontaxable_gross = 0
      WHERE  #tmp_Scr.is_reissued_to = 0
             AND #tmp_Scr.payment_status = 'V'
             AND #tmp_Scr.check_amount = 0;

      --	---------------------------------    
      --	calc the net and flag variances (with some exceptions)
      --	---------------------------------
      PRINT '17 - calc the net and flag variances';

      UPDATE #tmp_scr
      SET    calcd_net = ((check_amount + deposit_amount) - (total_gross - (tax_fica + tax_medi + tax_fit + tax_sit + tax_local
                                                                            + tax_other + deduction_amount)))
      WHERE  NOT (is_reissued_to = 1
                  AND payment_status = 'V'
                  AND (check_amount + deposit_amount) = 0)

      SELECT *
      FROM   #tmp_scr
      ORDER  BY
        order_by_1,
        order_by_2,
        payee,
        idpay_sheet,
        is_negative DESC,
        check_number,
        payment_order

      -- Temp tables
      IF OBJECT_ID('tempdb..#tmp_SCR') IS NOT NULL
        DROP TABLE #tmp_scr

      IF OBJECT_ID('tempdb..#tmp_SCR_Keys') IS NOT NULL
        DROP TABLE #tmp_scr_keys

      IF OBJECT_ID('tempdb..#tmp_SCR_Keys_PS') IS NOT NULL
        DROP TABLE #tmp_scr_keys_ps

      IF OBJECT_ID('tempdb..#tmp_SCR_Gross') IS NOT NULL
        DROP TABLE #tmp_scr_gross

      IF OBJECT_ID('tempdb..#tmp_SCR_Ded') IS NOT NULL
        DROP TABLE #tmp_scr_ded

      IF OBJECT_ID('tempdb..#tmp_SCR_Chk') IS NOT NULL
        DROP TABLE #tmp_scr_chk

      IF OBJECT_ID('tempdb..#tmp_SCR_Chk_Dep') IS NOT NULL
        DROP TABLE #tmp_scr_chk_dep

      IF OBJECT_ID('tempdb..#tmp_SCR_Chk_Seq') IS NOT NULL
        DROP TABLE #tmp_scr_chk_seq

      IF OBJECT_ID('tempdb..#tmp_WD') IS NOT NULL
        DROP TABLE #tmp_wd

      IF OBJECT_ID('tempdb..#tmp_min_max_work_dates') IS NOT NULL
        DROP TABLE #tmp_min_max_work_dates
  END

GO
