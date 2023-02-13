SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_simple_check_register_bmp] @P_Office                TINYINT,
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
      DECLARE @V_Show_Adjustment BIT
      DECLARE @V_User_Name VARCHAR(500)
      DECLARE @Sql NVARCHAR(Max);
      DECLARE @V_Print_Params VARCHAR(Max);

      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
        SET @P_Eor_Id = '57'

      --  Variables/Temp tables 
      --
      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpSCR') IS NOT NULL
        DROP TABLE #tmpscr

      IF OBJECT_ID('tempdb..#tmpSCRKeys') IS NOT NULL
        DROP TABLE #tmpscrkeys

      IF OBJECT_ID('tempdb..#tmpSCRKeysPS') IS NOT NULL
        DROP TABLE #tmpscrkeysps

      IF OBJECT_ID('tempdb..#tmpSCRGross') IS NOT NULL
        DROP TABLE #tmpscrgross

      IF OBJECT_ID('tempdb..#tmpSCRDed') IS NOT NULL
        DROP TABLE #tmpscrded

      IF OBJECT_ID('tempdb..#tmpSCRChk') IS NOT NULL
        DROP TABLE #tmpscrchk

      IF OBJECT_ID('tempdb..#tmpSCRChkDep') IS NOT NULL
        DROP TABLE #tmpscrchkdep

      IF OBJECT_ID('tempdb..#tmpSCRChkSeq') IS NOT NULL
        DROP TABLE #tmpscrchkseq

      IF OBJECT_ID('tempdb..#tmpWD') IS NOT NULL
        DROP TABLE #tmpwd

      IF OBJECT_ID('tempdb..#tmpWD') IS NOT NULL
        DROP TABLE #tmpwd

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      IF OBJECT_ID('tempdb..#tmp_min_max_work_dates') IS NOT NULL
        DROP TABLE #tmp_min_max_work_dates

      IF OBJECT_ID('tempdb..#tmp_bank_id') IS NOT NULL
        DROP TABLE #tmp_bank_id

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmpscrkeys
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
		   Is_Paper_Less         TINYINT,
           PRIMARY KEY(table_id)
        )

      CREATE INDEX Ix_pay_sheet_id
        ON #tmpscrkeys(pay_sheet_id)

      CREATE TABLE #tmpscrkeysps
        (
           pay_sheet_id           BIGINT,
           pay_sheet_reprint_id   BIGINT,
           pay_sheet_coalesced_id BIGINT,
           is_adjustment          SMALLINT DEFAULT 0,
           PRIMARY KEY(pay_sheet_id)
        )

      CREATE INDEX Ix_pay_sheet_reprint_id
        ON #tmpscrkeysps(pay_sheet_reprint_id)

      CREATE INDEX Ix_pay_sheet_coalesced_id
        ON #tmpscrkeysps(pay_sheet_coalesced_id)

      SET @V_Show_Adjustment = 0
      SET @V_User_Name = (SELECT isnull(Usr.first_name, '') + ' '
                                 + isnull(Usr.last_name, '')
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  Usr.security_user_id = @P_User_Id)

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


      IF @P_Office IS NOT NULL
        SET @V_Print_Params = concat(@V_Print_Params, 'Office : ', (SELECT process_center_name
                                                                    FROM   Capspay.Ax_Office
                                                                    WHERE  office_id = @P_Office), ';    ')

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

      IF @P_Invoice_Group_Id_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Invoice Group: ', CONVERT(VARCHAR, @P_Invoice_Group_Id_From))

            IF @P_Invoice_Group_Id_To IS NOT NULL
               AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
              SET @V_Print_Params = concat(@V_Print_Params, 'to : ', CONVERT(VARCHAR, @P_Invoice_Group_Id_To))
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @P_Invoice_Num_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Invoice : ', CONVERT(VARCHAR, @P_Invoice_Num_From))

            IF @P_Invoice_Num_To IS NOT NULL
               AND @P_Invoice_Num_To != @P_Invoice_Num_From
              SET @V_Print_Params = concat(@V_Print_Params, 'to : ', CONVERT(VARCHAR, @P_Invoice_Num_To))
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @P_Bank_Id IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Bank Numbers : ', (SELECT STUFF((SELECT concat(',', icl.bank_no)
                                                                                            FROM   Capspay.Aa_Bank icl
                                                                                            JOIN   #tmp_bank_id ON #tmp_Bank_Id.bank_id = icl.bank_id
                                                                                            ORDER  BY
                                                                                             concat(',', icl.bank_no)
                                                                                            FOR Xml Path ('')), 1, 1, '') AS Bank_No), ';    ')
        END

      IF @P_Ssn_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'SSN From : ', @P_Ssn_From)

            IF @P_Ssn_To IS NOT NULL
               AND @P_Ssn_To != @P_Ssn_From
              SET @V_Print_Params = concat(@V_Print_Params, 'SSN To : ', @P_Ssn_To)
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Invoice Date : ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Check Date : ', format(CONVERT(DATE, @P_Check_Date_From), 'MM/dd/yyyy'))

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', format(CONVERT(DATE, @P_Check_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Print_Params = concat(@V_Print_Params, ';    ')
        END

      IF @P_Aggregate_By IS NOT NULL
        SET @V_Print_Params = concat(@V_Print_Params, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      IF @P_Is_Show_Adjustment IS NOT NULL
        SET @V_Print_Params = concat(@V_Print_Params, 'Show Adjustment: ', CASE @P_Is_Show_Adjustment
                                                                              WHEN 0 THEN
                                                                                'No'
                                                                              WHEN 1 THEN
                                                                                'Yes'
                                                                              ELSE
                                                                                'No'
                                                                            END, ';    ')

      IF @P_Eor_Id IS NOT NULL
        SET @V_Print_Params = concat(@V_Print_Params, 'Corp : ', (SELECT corp_name
                                                                  FROM   Capspay.Aa_Eor
                                                                  WHERE  eor_id = @P_Eor_Id), ';    ')


      --  ---------------------
      --  Grab the keys
      --  ---------------------
      INSERT #tmpscrkeys
             (invoice_group_id,
              pay_sheet_id,
              ps_payment_id,
              pay_sheet_reprint_id,
              is_negative,
			  Is_Paper_Less)
      SELECT     DISTINCT Ig.invoice_group_id,
                 Ps.pay_sheet_id,
                 Pp.ps_payment_id,
                 Ps.pay_sheet_reprint_id,
                 CASE
                   WHEN RTRIM(LTRIM(tcha.adjustment_type)) != 'REISSUE_CHECK' THEN
                     isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), (
                     CASE
                       WHEN tchavoid.Timecard_Header_Id IS NOT NULL THEN
                         1
                       ELSE
                         0
                     END))
                   ELSE
                     0
                 END AS is_negative,
				 ISNULL(ps.Is_Paper_Less,0) AS Is_Paper_Less
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                           AND Inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON Inv.invoice_id = Pb.invoice_id
                                        AND Pb.is_deleted = 0
      --  capture all invoices/batches in the group when a single invoice number/batch is supplied            
      INNER JOIN Capspay.Pr_Invoice inv2 ON Ig.invoice_group_id = Inv2.invoice_group_id
                                            AND Inv2.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch2 ON Inv2.invoice_id = Batch2.invoice_id
                                            AND Batch2.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON Ig.client_id = Cl.client_id
                                         AND Cl.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON Ig.project_id = Proj.project_id
                                            AND Proj.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                            AND Ps.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment pp ON Pp.pay_sheet_id = Ps.pay_sheet_id
                                          AND Pp.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                   AND Tch.is_deleted = 0
      LEFT JOIN  Capspay.Aa_Bank bank ON Ig.bank_id = Bank.bank_id
                                         AND Bank.is_deleted = 0
      LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
      -- 	for adjustments
      LEFT JOIN  Capspay.Tc_Timecard_Header tchvoid ON tch.timecard_header_adjusted_from_id = tchvoid.timecard_header_id
                                                       AND tchvoid.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tchavoid ON tchavoid.Timecard_Header_Id = tchvoid.timecard_header_id
                                                                   AND tchavoid.is_deleted = 0
                                                                   AND tchavoid.void_type = 'Void'
      WHERE      Ig.eor_id = @P_Eor_Id
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (Ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Num_From IS NULL
                       OR (Inv.invoice_num BETWEEN @P_Invoice_Num_From AND @P_Invoice_Num_To))
                 AND (@P_Office IS NULL
                       OR (Ig.office_id = @P_Office))
                 AND (@P_Client_Id IS NULL
                       OR (Cl.client_id IN (SELECT *
                                            FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (Proj.project_id IN (SELECT *
                                               FROM   #tmp_project_id)))
                 AND (@P_Bank_Id IS NULL
                       OR (bank.Bank_Id IN (SELECT *
                                               FROM   #tmp_bank_id)))
                 AND (@P_Ssn_From IS NULL
                       OR (Ps.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (Ig.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (Ps.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To))
                 AND (Ig.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Num_From IS NOT NULL
                                AND @P_Invoice_Num_From = @P_Invoice_Num_To)))
                 AND (NOT(isnull(Tcha.is_void_check, 0) = 1
                          AND ((@P_Invoice_Group_Id_From IS NOT NULL
                                AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                OR (@P_Invoice_Num_From IS NOT NULL
                                    AND @P_Invoice_Num_From = @P_Invoice_Num_To))))
                 AND Ig.is_deleted = 0

      --	look for re-issue detail (reissue from...)	
      UPDATE #tmpscrkeys
      SET    is_reissued_from = 1,
             reissued_check_detail = 'Re-issue of original check '
                                     + CAST(Sheetreprint.check_number AS CHAR)
                                     + ' dated '
                                     + isnull(CONVERT(VARCHAR, CONVERT(VARCHAR, Sheetreprint.pay_date, 100)), '')
      FROM   #tmpscrkeys
             INNER JOIN Capspay.Ps_Pay_Sheet sheetReprint ON #tmpscrkeys.pay_sheet_reprint_id = Sheetreprint.pay_sheet_id
                                                             AND Sheetreprint.is_deleted = 0

      --	look for re-issue detail (reissued to...)	
      UPDATE #tmpscrkeys
      SET    is_reissued_to = 1,
             reissued_check_detail = 'Re-issued on check '
                                     + CAST(Sheetreprint.check_number AS CHAR)
                                     + ' dated '
                                     + isnull(CONVERT(VARCHAR, CONVERT(VARCHAR, Sheetreprint.pay_date, 100)), '')
      FROM   #tmpscrkeys
             INNER JOIN Capspay.Ps_Pay_Sheet sheetReprint ON #tmpscrkeys.pay_sheet_id = Sheetreprint.pay_sheet_reprint_id
                                                             AND Sheetreprint.is_deleted = 0

      -- ," on Invoice ", CAST(inv.invoice_num AS CHAR));
      --
      --	pay sheet keys table
      --
      INSERT #tmpscrkeysps
             (pay_sheet_id,
              pay_sheet_reprint_id,
              pay_sheet_coalesced_id,
              is_adjustment)
      SELECT pay_sheet_id,
             pay_sheet_reprint_id,
             COALESCE(pay_sheet_reprint_id, pay_sheet_id) AS Pay_sheet_coalesced_id,
             MIN(is_negative) AS Is_adjustment
      FROM   #tmpscrkeys
      GROUP  BY
        pay_sheet_id,
        pay_sheet_reprint_id

      SELECT *
      INTO   #tmp_gross_lines
      FROM   (
             --Gross
             SELECT     Tch.pay_sheet_id,
                        tch.timecard_header_id,
                        un.union_local_id,
                        NULL AS union_id,
                        isnull(Tcg.work_start_date, Tcd.g_date) AS Work_start_date,
                        isnull(Tcg.work_end_date, Tcd.g_date) AS Work_end_date,
                        Tcg.g_gross AS Pay_amount,
                        Tcg.is_taxable,
                        isnull(Tcha.is_negative_adjustment, 0) AS Is_negative_adjustment,
                        isnull(Tcha.is_void_check, 0) AS Is_void_check
             FROM       Capspay.Tc_Timecard_Header tch
             INNER JOIN #tmpscrkeysps ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
             INNER JOIN Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                       AND Tcd.is_deleted = 0
             INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                         AND Tcg.timecard_day_id = Tcd.timecard_day_id
                                                         AND Tcg.is_deleted = 0
             INNER JOIN Capspay.Ax_Union_Local un ON Un.union_local_id = isnull(Tcg.union_local_id, Tch.union_local_id)
                                                     AND Un.is_deleted = 0
             LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.Timecard_Header_Id = Tch.timecard_header_id
                                                                      AND Tcha.is_deleted = 0
             WHERE      Tch.is_deleted = 0
             UNION ALL
             --Hour card expenses with no timecard day
             SELECT     Tch.pay_sheet_id,
                        tch.timecard_header_id,
                        un.union_local_id,
                        NULL AS union_id,
                        Tcg.work_start_date AS Work_start_date,
                        Tcg.work_end_date AS Work_end_date,
                        Tcg.g_gross AS Pay_amount,
                        Tcg.is_taxable,
                        isnull(Tcha.is_negative_adjustment, 0) AS Is_negative_adjustment,
                        isnull(Tcha.is_void_check, 0) AS Is_void_check
             FROM       Capspay.Tc_Timecard_Header tch
             INNER JOIN #tmpscrkeysps ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
             INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                         AND Tcg.is_deleted = 0
             INNER JOIN Capspay.Ax_Union_Local un ON Un.union_local_id = isnull(Tcg.union_local_id, Tch.union_local_id)
                                                     AND Un.is_deleted = 0
             LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.Timecard_Header_Id = Tch.timecard_header_id
                                                                      AND Tcha.is_deleted = 0
             WHERE      Tch.is_deleted = 0
                        AND Tcg.timecard_day_id IS NULL
             --Expenses
             UNION ALL
             SELECT     Tch.pay_sheet_id,
                        tch.timecard_header_id,
                        un.union_local_id,
                        NULL AS union_id,
                        Tce.expense_date AS Work_start_date,
                        Tce.expense_date AS Work_end_date,
                        ROUND(Tce.expense_amount,2) AS Pay_amount,
                        Tce.is_taxable,
                        isnull(Tcha.is_negative_adjustment, 0) AS Is_negative_adjustment,
                        isnull(Tcha.is_void_check, 0) AS Is_void_check
             FROM       Capspay.Tc_Timecard_Header tch
             INNER JOIN #tmpscrkeysps ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
             INNER JOIN CapsPay.vw_tc_expense tce ON Tce.timecard_header_id = Tch.timecard_header_id
                                                  AND Tce.is_deleted = 0
             INNER JOIN Capspay.Ax_Union_Local un ON Un.union_local_id = Tch.union_local_id
                                                     AND Un.is_deleted = 0
             LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.Timecard_Header_Id = Tch.timecard_header_id
                                                                      AND Tcha.is_deleted = 0
             WHERE      Tch.is_deleted = 0
                        AND isnull(Tch.timecard_type_id, 0) != 5
              --Other Pay
              UNION ALL
              SELECT     Tch.pay_sheet_id,
                         tch.timecard_header_id,
                         un.union_local_id,
                         NULL AS union_id,
                         Tco.other_pay_date AS Work_start_date,
                         Tco.other_pay_date AS Work_end_date,
                         Tco.other_pay_total_gross AS Pay_amount,
                         is_taxable AS Is_taxable,
                         isnull(Tcha.is_negative_adjustment, 0) AS Is_negative_adjustment,
                         isnull(Tcha.is_void_check, 0) AS Is_void_check
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN #tmpscrkeysps ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
              INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON Tco.timecard_header_id = Tch.timecard_header_id
                                                     AND Tco.is_deleted = 0
              INNER JOIN Capspay.Ax_Union_Local un ON Un.union_local_id = Tch.union_local_id
                                                      AND Un.is_deleted = 0
              LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.Timecard_Header_Id = Tch.timecard_header_id
                                                                       AND Tcha.is_deleted = 0
              WHERE      Tch.is_deleted = 0
                         AND isnull(Tch.timecard_type_id, 0) != 5) AS A

      --  ---------------------
      --  Gross Pay by pay_sheet
      --  ---------------------
      SELECT     tcg.pay_sheet_id,
                 isnull(iif(Tcg.is_void_check > Tcg.is_negative_adjustment, Tcg.is_void_check, Tcg.is_negative_adjustment), 0) AS Is_negative,
                 NULL AS union_id,
                 MIN(CASE
                       WHEN tcg.is_negative_adjustment = 1 THEN
                         NULL
                       ELSE
                         Tcg.work_start_date
                     END) AS Min_work_date,
                 MAX(CASE
                       WHEN Tcg.is_negative_adjustment = 1 THEN
                         NULL
                       ELSE
                         Tcg.work_end_date
                     END) AS Max_work_date,
                 SUM(CASE
                       WHEN iif(emp_type.employee_type_id = 2, 1, 0) = 0
                            AND isnull(Tcg.is_taxable, 1) = 1 THEN
                         Tcg.pay_amount
                       ELSE
                         0
                     END) AS Taxable_gross,
                 SUM(CASE
                       WHEN isnull(Tcg.is_taxable, 1) = 0 THEN
                         Tcg.pay_amount
                       ELSE
                         0
                     END) AS Nontaxable_gross,
                 SUM(CASE
                       WHEN iif(emp_type.employee_type_id = 2, 1, 0) = 1
                            AND isnull(Tcg.is_taxable, 1) = 1 THEN
                         Tcg.pay_amount
                       ELSE
                         0
                     END) AS Corp_gross,
                 SUM(isnull(Tcg.pay_amount, 0)) AS Total_gross
      INTO       #tmpscrgross
      FROM       #tmp_gross_lines tcg
      INNER JOIN Capspay.Tc_Timecard_Header tch ON Tcg.Timecard_Header_Id = Tch.Timecard_Header_Id
                                                   AND Tch.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                AND emp.is_deleted = 0
      INNER JOIN Capspay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = emp.employee_type_id
                                                      AND emp_type.is_deleted = 0
      LEFT JOIN  Capspay.Ax_Union_Local un ON Tcg.union_local_id = Un.union_local_id
                                              AND Un.is_deleted = 0
      GROUP      BY
        tcg.pay_sheet_id,
        isnull(iif(Tcg.is_void_check > Tcg.is_negative_adjustment, Tcg.is_void_check, Tcg.is_negative_adjustment), 0)

      CREATE INDEX Ix_tmpscrgross_pay_sheet_id_is_negative
        ON #tmpscrgross(pay_sheet_id, is_negative)

      --	pay sheet default work dates
      SELECT pay_sheet_id,
             MIN(min_work_date) AS Min_work_date,
             MAX(max_work_date) AS Max_work_date
      INTO   #tmpwd
      FROM   #tmpscrgross
      GROUP  BY
        pay_sheet_id

      CREATE INDEX Ix_tmpwd_pay_sheet_id
        ON #tmpwd(pay_sheet_id)

      --  Deductions (taxes, deductions, garnishments) by pay_sheet
      --  emp taxes
      SELECT     #tmpscrkeysps.pay_sheet_id,
                 isnull(iif(Tcha.is_void_check > Tcha.is_negative_adjustment, Tcha.is_void_check, Tcha.is_negative_adjustment), 0) AS Is_negative,
                 'T' AS Ded_category,
                 CAST(CASE
                        WHEN isnull(CONVERT(VARCHAR, Tax_type.tax_type), '') LIKE '%FICA%' THEN
                          'tax_FICA'
                        WHEN isnull(CONVERT(VARCHAR, Tax_type.tax_type), '') LIKE '%MEDI%' THEN
                          'tax_MEDI'
                        WHEN isnull(CONVERT(VARCHAR, Tax_type.tax_type), '') LIKE '%FIT%' THEN
                          'tax_FIT'
                        WHEN isnull(CONVERT(VARCHAR, Tax_type.tax_type), '') LIKE '%SIT%' THEN
                          'tax_SIT'
                        WHEN isnull(Tax_type.is_local, 0) = 1 THEN
                          'tax_local'
                        ELSE
                          'tax_other'
                      END AS CHAR(20)) AS Ded_type,
                 CAST(SUM(isnull(Emp_tax.amount, 0)) AS DECIMAL(20, 2)) AS Ded_amount
      INTO       #tmpscrded
      FROM       #tmpscrkeysps
      INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = #tmpscrkeysps.pay_sheet_id
                                                   AND Tch.is_deleted = 0
      INNER JOIN Capspay.Ps_Eor_Tax emp_tax ON Emp_tax.Timecard_Header_Id = Tch.timecard_header_id
                                               AND Emp_tax.is_employee_tax = 1
                                               AND Emp_tax.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type tax_type ON Emp_tax.tax_type_id = Tax_type.tax_type_id
                                                 AND Tax_type.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.Timecard_Header_Id = Emp_tax.timecard_header_void_id 
                                                               AND Tcha.is_deleted = 0
      GROUP      BY
        #tmpscrkeysps.pay_sheet_id,
        isnull(iif(Tcha.is_void_check > Tcha.is_negative_adjustment, Tcha.is_void_check, Tcha.is_negative_adjustment), 0),
        CAST(CASE
               WHEN isnull(CONVERT(VARCHAR, Tax_type.tax_type), '') LIKE '%FICA%' THEN
                 'tax_FICA'
               WHEN isnull(CONVERT(VARCHAR, Tax_type.tax_type), '') LIKE '%MEDI%' THEN
                 'tax_MEDI'
               WHEN isnull(CONVERT(VARCHAR, Tax_type.tax_type), '') LIKE '%FIT%' THEN
                 'tax_FIT'
               WHEN isnull(CONVERT(VARCHAR, Tax_type.tax_type), '') LIKE '%SIT%' THEN
                 'tax_SIT'
               WHEN isnull(Tax_type.is_local, 0) = 1 THEN
                 'tax_local'
               ELSE
                 'tax_other'
             END AS CHAR(20))

      CREATE INDEX Ix_tmpscrded_pay_sheet_id_is_negative
        ON #tmpscrded(pay_sheet_id, is_negative)

      --  emp deductions    
      PRINT '10 - emp deductions';

      INSERT #tmpscrded
      SELECT     #tmpscrkeysps.pay_sheet_id,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS Is_negative,
                 'D' AS Ded_category,
                 'Pre-Tax Deductions' AS Ded_type,
                 SUM(isnull(Deduction.amount, 0)) AS Ded_amount
      FROM       #tmpscrkeysps
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmpscrkeysps.pay_sheet_coalesced_id = Tch.pay_sheet_id
                                                   AND Tch.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Deduction deduction ON Tch.timecard_header_id = Deduction.timecard_header_id
                                                            AND Deduction.is_not_taken = 0
                                                            AND Deduction.is_deleted = 0
                                                            AND Deduction.is_not_taken = 0
      LEFT JOIN  Capspay.Pr_Deduction_Type deductionType ON Deduction.deduction_type_id = Deductiontype.deduction_type_id
                                                            AND Deductiontype.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Deduction_Class deductionClass ON Deductiontype.deduction_class_id = Deductionclass.deduction_class_id
                                                              AND Deductionclass.is_deleted = 0
      WHERE      Deductionclass.description IN ('S125', '401K', 'FSA', 'HSA', 'Pre-tax. All Taxes.')
      GROUP      BY
        #tmpscrkeysps.pay_sheet_id,
        isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0)

      INSERT #tmpscrded
      SELECT     #tmpscrkeysps.pay_sheet_id,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS Is_negative,
                 'D' AS Ded_category,
                 'Post-Tax Deductions' AS Ded_type,
                 SUM(isnull(Deduction.amount, 0)) AS Ded_amount
      FROM       #tmpscrkeysps
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmpscrkeysps.pay_sheet_coalesced_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Deduction deduction ON tch.timecard_header_id = Deduction.timecard_header_id
                                                            AND Deduction.is_not_taken = 0
                                                            AND Deduction.is_deleted = 0
                                                            AND Deduction.is_not_taken = 0
      LEFT JOIN  Capspay.Pr_Deduction_Type deductionType ON Deduction.deduction_type_id = Deductiontype.deduction_type_id
                                                            AND Deductiontype.is_deleted = 0
      LEFT JOIN  Capspay.Pr_Deduction_Class deductionClass ON Deductiontype.deduction_class_id = Deductionclass.deduction_class_id
                                                              AND Deductionclass.is_deleted = 0
      WHERE      Deductionclass.description NOT IN ('S125', '401K', 'FSA', 'HSA', 'Pre-tax. All Taxes.')
      GROUP      BY
        #tmpscrkeysps.pay_sheet_id,
        isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0)

      --  garnisments and trust funds
      INSERT #tmpscrded
      SELECT     #tmpscrkeysps.pay_sheet_id,
                 IIF(deduction.Ps_Deduction_Adjustment_From_Id IS NOT NULL,1,0) AS Is_negative,
                 'G' AS Ded_category,
                 'Post-Tax Deductions' AS Ded_type,
                 SUM(isnull(Deduction.amount, 0)) AS Ded_amount
      FROM       #tmpscrkeysps
      INNER JOIN Capspay.Ps_Deduction deduction ON #tmpscrkeysps.pay_sheet_coalesced_id = Deduction.pay_sheet_id
                                                   AND Deduction.is_deleted = 0
                                                               
      GROUP      BY
        #tmpscrkeysps.pay_sheet_id,
        IIF(deduction.Ps_Deduction_Adjustment_From_Id IS NOT NULL,1,0)

      --  Payments - by pay_sheet
      PRINT '12 - payments by pay sheet';

      SELECT     DISTINCT #tmpscrkeysps.pay_sheet_id,
                 isnull(iif(Tcha.is_void_check > Tcha.is_negative_adjustment, Tcha.is_void_check, Tcha.is_negative_adjustment), 0)AS Is_negative,
                 CASE
                   WHEN #tmpscrkeysps.pay_sheet_reprint_id IS NOT NULL THEN
                     1
                   ELSE
                     0
                 END AS Is_reissue,
                 Payment.ps_payment_id,
                 isnull(Payment.payment_number, 1) AS Payment_number,
                 Payment.check_number AS Check_number,
                 Payment.payment_status AS Payment_status,
                 isnull(Payment.payment_type, 'C') AS Payment_type,
                 iif(Payment.payment_type = 'C', SUM(isnull(Payment.amount, 0)), 0) AS Check_amount,
                 iif(Payment.payment_type = 'D', SUM(isnull(Payment.amount, 0)), 0) AS Deposit_amount,
                 tcha.void_type
      INTO       #tmpscrchk
      FROM       #tmpscrkeysps
      --LEFT JOIN  Capspay.Ps_Pay_Sheet sheetReissue ON Sheetreissue.pay_sheet_reprint_id = #tmpscrkeysps.pay_sheet_id
      --                                                AND Sheetreissue.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment payment ON #tmpscrkeysps.pay_sheet_id = Payment.pay_sheet_id
                                               AND Payment.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header tch ON Payment.timecard_header_void_id = Tch.timecard_header_id
                                                   AND Tch.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.Timecard_Header_Id = payment.Timecard_Header_Void_Id
                                                               AND Tcha.is_deleted = 0
      WHERE      (Payment.ps_payment_void_from_id IS NULL
                   OR Payment.payment_status = 'V')
      GROUP      BY
        #tmpscrkeysps.pay_sheet_id,
        Payment.check_number,
        Payment.payment_type,
        isnull(iif(Tcha.is_void_check > Tcha.is_negative_adjustment, Tcha.is_void_check, Tcha.is_negative_adjustment), 0),
        Payment.ps_payment_id,
        Payment.check_number,
        Payment.payment_status,
        tcha.void_type,
        #tmpscrkeysps.pay_sheet_reprint_id,
        Payment.payment_number

      CREATE INDEX Ix_tmpscrchk_pay_sheet_id_is_negative
        ON #tmpscrchk(pay_sheet_id, is_negative)

      SELECT pay_sheet_id,
             is_negative,
             MAX(is_reissue) AS Is_reissue,
             MAX(ps_payment_id) AS Ps_payment_id,
             MAX(payment_number) AS Payment_number,
             check_number,
             MAX(payment_status) AS Payment_status,
             MAX(payment_type) AS Payment_type,
             SUM(check_amount) AS Check_amount,
             SUM(deposit_amount) AS Deposit_amount,
             MAX(void_type) AS Void_type
      INTO   #tmpscrchkdep
      FROM   #tmpscrchk
      GROUP  BY
        pay_sheet_id,
        check_number,
        is_negative;

      --	first check for each pay_sheet (in case we have dup payment_number)
      SELECT #tmpscrchkdep.pay_sheet_id,
             is_negative,
             isnull(MIN(payment_number), 1) AS Payment_number,
             #tmpscrchkdep.ps_payment_id
      INTO   #tmpscrchkseq
      FROM   #tmpscrchkdep
      WHERE  is_reissue = 0
              OR (is_reissue = 1
                  AND ISNULL(payment_status,0) != 'V')
      GROUP  BY
        #tmpscrchkdep.pay_sheet_id,
        CASE
          WHEN void_type = 'Void' THEN
            void_type
          ELSE
            ''
        END,
        is_negative,
        #tmpscrchkdep.ps_payment_id -- ,	is_negative
      CREATE INDEX Ix_tmpscrchkseq_pay_sheet_id_is_negative
        ON #tmpscrchkseq(pay_sheet_id, is_negative)

      SELECT    #tmpscrkeys.pay_sheet_id,
                MIN(isnull(#tmpscrgross.min_work_date, #tmpwd.min_work_date)) AS min_work_date,
                MAX(isnull(#tmpscrgross.max_work_date, #tmpwd.max_work_date)) AS max_work_date
      INTO      #tmp_min_max_work_dates
      FROM      #tmpscrkeys
      LEFT JOIN #tmpscrgross ON #tmpscrgross.pay_sheet_id = #tmpscrkeys.pay_sheet_id
      LEFT JOIN #tmpwd ON #tmpscrkeys.pay_sheet_id = #tmpwd.pay_sheet_id
      GROUP     BY
        #tmpscrkeys.pay_sheet_id

      --  ---------------------
      --  Final resultset
      --  ---------------------
      --  aggregate keys based on level of detail
      PRINT '15 - aggregate keys';

      SELECT     DISTINCT
                 Ps.pay_sheet_id AS Pay_sheet_id,
                 #tmpscrkeys.is_negative AS Is_negative,
                 Office.office_id AS Order_col1,
                 CASE
                   WHEN isnull(@P_Aggregate_By, 'Invoice') = 'Bank' THEN
                     0
                   ELSE
                     Ig.invoice_group_id
                 END AS Invoice_group_id,
                 Office.process_center_name AS Process_center_name,
                 isnull((Office.addr_line_1), '') AS Addr_line_1,
                 isnull((Office.addr_line_2), '') AS Addr_line_2,
                 isnull((Office.addr_city), '') AS Addr_city,
                 isnull((Office.addr_state), '') AS Addr_state,
                 isnull((Office.addr_zip), '') AS Addr_zip,
                 isnull((Office.addr_country), '') AS Addr_country,
                 isnull((Office.phone), '') AS Phone,
                 Cl.client_id AS Client_id,
                 Cl.am_customer_num AS Am_customer_num,
                 REPLACE((CASE
                            WHEN isnull(@P_Aggregate_By, 'Invoice') = 'Bank' THEN
                              ''
                            ELSE
                              CASE
                                WHEN isnull(CONVERT(VARCHAR, Claddr.production_company), '') != '' THEN
                                  Claddr.production_company
                                ELSE
                                  Cl.client_name
                              END
                          END), '&amp;', '&') AS Client_name,
                 (CASE
                    WHEN isnull(@P_Aggregate_By, 'Invoice') = 'Bank' THEN
                      ''
                    ELSE
                      REPLACE((STUFF((SELECT     DISTINCT
                                                 concat(',', proj1.proj_name)
                                      FROM       #tmpscrkeys tskey1
                                      INNER JOIN Capspay.Pr_Invoice_Group inv_grp1 ON tskey1.invoice_group_id = inv_grp1.invoice_group_id
                                                                                      AND inv_grp1.is_deleted = 0
                                      INNER JOIN Capspay.Pr_Invoice inv1 ON inv_grp1.invoice_group_id = inv1.invoice_group_id
                                                                            AND inv1.is_deleted = 0
                                      INNER JOIN Capspay.Pa_Batch batch1 ON inv1.invoice_id = batch1.invoice_id
                                                                            AND batch1.is_deleted = 0
                                      INNER JOIN Capspay.Cl_Project proj1 ON batch1.project_id = proj1.project_id
                                                                             AND proj1.is_deleted = 0
                                      WHERE      #tmpscrkeys.pay_sheet_id = tskey1.pay_sheet_id
                                      ORDER      BY
                                       concat(',', proj1.proj_name)
                                      FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 1, '')), '&amp;', '&')
                  END) AS Proj_Name,
                 Ps.ssn AS Ssn,
                 'xxx-xx-' + SUBSTRING(Ps.ssn, 6, 4) AS Ssn_masked,
                 'xxx-xx-' + SUBSTRING(Ps.ssn, 6, 4) AS Employee_number,
                 (isnull(CONVERT(VARCHAR, Ps.last_name + ', '), '')) + isnull(CONVERT(VARCHAR, Ps.first_name), '') + (isnull(CONVERT(VARCHAR, ' ' + Ps.middle_initial), '')) AS Payee,
                 Loan_out.corp_name AS Corp_name,
                 Loan_out.fed_id AS Fed_id,
                 STUFF((SELECT     DISTINCT
                                   concat(',', ipb.batch_id)
                        FROM       Capspay.Pa_Batch ipb
                        INNER JOIN Capspay.Pr_Invoice iinv ON iinv.invoice_id = ipb.invoice_id
                                                              AND iinv.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice_Group iig ON iig.invoice_group_id = iinv.invoice_group_id
                                                                   AND iig.is_deleted = 0
                        WHERE      ipb.is_deleted = 0
                                   AND #tmpscrkeys.invoice_group_id = iig.invoice_group_id
                        FOR Xml Path('')), 1, 1, '') AS [batches],
                 Ps.pay_date AS Pay_date,
                 STUFF((SELECT     DISTINCT
                                   concat(',', iinv.invoice_num)
                        FROM       Capspay.Pr_Invoice iinv
                        INNER JOIN Capspay.Pr_Invoice_Group iig ON iig.invoice_group_id = iinv.invoice_group_id
                                                                   AND iig.is_deleted = 0
                        WHERE      iinv.is_deleted = 0
                                   AND #tmpscrkeys.invoice_group_id = iig.invoice_group_id
                        FOR Xml Path('')), 1, 1, '') AS invoice_numbers,
                 Chk.check_number,
                 #tmp_Min_Max_Work_Dates.min_work_date AS min_work_date,
                 #tmp_Min_Max_Work_Dates.max_work_date AS max_work_date,
                 NULL AS Union_id,
                 #tmpscrgross.taxable_gross AS Taxable_gross,
                 #tmpscrgross.nontaxable_gross AS Nontaxable_gross,
                 #tmpscrgross.corp_gross AS Corp_gross,
                 #tmpscrgross.total_gross AS Total_gross,
                 isnull(Ded.tax_fica, 0) AS Tax_fica,
                 isnull(Ded.tax_medi, 0) AS Tax_medi,
                 isnull(Ded.tax_fit, 0) AS Tax_fit,
                 isnull(Ded.tax_sit, 0) AS Tax_sit,
                 isnull(Ded.tax_local, 0) AS Tax_local,
                 isnull(Ded.tax_other, 0) AS Tax_other,
                 isnull(Ded.pre_deduction_amount, 0) AS Pre_deduction_amount,
                 isnull(Ded.post_deduction_amount, 0) AS Post_deduction_amount,
                 CASE
                   WHEN chk.is_negative = #tmpscrkeys.is_negative THEN
                     chk.check_amount
                   ELSE
                     0
                 END AS check_amount,
                 CASE
                   WHEN chk.is_negative = #tmpscrkeys.is_negative THEN
                     chk.deposit_amount
                   ELSE
                     0
                 END AS deposit_amount,
                 CAST(0 AS DECIMAL(18, 2)) AS Calcd_net,
                 #tmpscrkeys.is_reissued_from AS Is_reissued_from,
                 #tmpscrkeys.is_reissued_to AS Is_reissued_to,
                 Chk.payment_type AS Payment_type,
                 Chk.payment_status AS Payment_status,
                 #tmpscrkeys.reissued_check_detail AS Reissued_check_detail,
                 isnull(@P_Aggregate_By, 'Invoice') AS Aggregate_by_header,
                 CASE
                   WHEN isnull(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                     CAST(Ig.invoice_group_id AS VARCHAR)
                   WHEN @P_Aggregate_By = 'Bank' THEN
                     Bank.bank_no
                   WHEN @P_Aggregate_By = 'Job' THEN
                     Proj.proj_name
                   ELSE
                     Ps.ssn
                 END AS Aggregate_by,
                 CASE
                   WHEN isnull(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                     CAST(Ig.invoice_group_id AS VARCHAR)
                   WHEN @P_Aggregate_By = 'Bank' THEN
                     Bank.bank_no
                   ELSE
                     'a1'
                 END AS Order_by_1,
                 Chk.check_number AS Order_by_2,
                 CAST(Chk.payment_number AS CHAR) + ' '
                 + CAST(Chk.ps_payment_id AS CHAR) AS Payment_order,
                 @V_User_Name AS Username,
                 Eor.corp_name AS Eor_name,
                 CASE
                   WHEN Eor.logo_path IS NULL
                         OR Eor.logo_path = '' THEN
                     ''
                   ELSE
                     Eor.logo_path
                 END AS Logo_path,
				 #tmpscrkeys.Is_Paper_Less
      INTO       #tmpscr
      FROM       #tmpscrkeys
      LEFT JOIN  (SELECT pay_sheet_id,
                         is_negative,
                         ps_payment_id,
                         payment_status,
                         payment_number,
                         check_number,
                         SUM(CONVERT(DECIMAL(18, 2), check_amount)) AS Check_amount,
                         SUM(CONVERT(DECIMAL(18, 2), deposit_amount)) AS Deposit_amount,
                         payment_type
                  FROM   #tmpscrchkdep
                  GROUP  BY
                   pay_sheet_id,
                   ps_payment_id,
                   payment_number,
                   is_negative,
                   payment_status,
                   check_number,
                   payment_type) chk ON #tmpscrkeys.pay_sheet_id = Chk.pay_sheet_id
                                        AND #tmpscrkeys.ps_payment_id = Chk.ps_payment_id
      LEFT JOIN  #tmpscrchkseq ON #tmpscrkeys.pay_sheet_id = #tmpscrchkseq.pay_sheet_id
                                  AND #tmpscrchkseq.ps_payment_id = Chk.ps_payment_id
      LEFT JOIN  #tmpscrgross ON #tmpscrkeys.pay_sheet_id = #tmpscrgross.pay_sheet_id
                                 AND #tmpscrkeys.is_negative = #tmpscrgross.is_negative
                                 AND #tmpscrchkseq.ps_payment_id = Chk.ps_payment_id
      LEFT JOIN  #tmpwd ON #tmpscrkeys.pay_sheet_id = #tmpwd.pay_sheet_id
      LEFT JOIN  #tmp_min_max_work_dates ON #tmp_Min_Max_Work_Dates.pay_sheet_id = #tmpscrkeys.pay_sheet_id
      LEFT JOIN  (SELECT pay_sheet_id,
                         is_negative,
                         SUM(CASE
                               WHEN ded_type = 'tax_FICA' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS Tax_fica,
                         SUM(CASE
                               WHEN ded_type = 'tax_MEDI' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS Tax_medi,
                         SUM(CASE
                               WHEN ded_type = 'tax_FIT' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS Tax_fit,
                         SUM(CASE
                               WHEN ded_type = 'tax_SIT' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS Tax_sit,
                         SUM(CASE
                               WHEN ded_type = 'tax_local' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS Tax_local,
                         SUM(CASE
                               WHEN ded_type = 'tax_other' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS Tax_other,
                         SUM(CASE
                               WHEN ded_type = 'Pre-Tax Deductions' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS Pre_deduction_amount,
                         SUM(CASE
                               WHEN ded_type = 'Post-Tax Deductions' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS Post_deduction_amount
                  FROM   #tmpscrded
                  GROUP  BY
                   pay_sheet_id,
                   is_negative) Ded ON #tmpscrkeys.pay_sheet_id = Ded.pay_sheet_id
                                       AND #tmpscrkeys.is_negative = Ded.is_negative
                                       AND #tmpscrchkseq.ps_payment_id = Chk.ps_payment_id
      INNER JOIN Capspay.Pr_Invoice_Group ig ON #tmpscrkeys.invoice_group_id = Ig.invoice_group_id
                                                AND Ig.is_deleted = 0
      LEFT JOIN  Capspay.Aa_Bank bank ON Ig.bank_id = Bank.bank_id
                                         AND Bank.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                           AND Inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON Inv.invoice_id = Pb.invoice_id
                                        AND Pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                            AND Proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON Ig.client_id = Cl.client_id
                                         AND Cl.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON Cl.client_id = Claddr.client_id
                                                             AND Claddr.addr_type = 'P'
                                                             AND Claddr.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmpscrkeys.pay_sheet_id = Ps.pay_sheet_id
                                            AND Ps.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office ON COALESCE(Ig.invoice_office_id, Pb.invoice_office_id) = Office.office_id
                                             AND Office.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON Ig.eor_id = Eor.eor_id
                                       AND Eor.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON Ps.eor_loan_out_corp_id = Loan_out.eor_loan_out_corp_id
                                                          AND Loan_out.is_deleted = 0
      WHERE      (isnull(#tmpscrgross.total_gross, 0) + CASE WHEN isnull(Chk.is_negative, 0) = isnull(#tmpscrkeys.is_negative, 0) THEN (isnull(Chk.check_amount, 0)+isnull(Chk.deposit_amount, 0)) ELSE
                  0
                  END != 0)
      ORDER      BY
        order_by_1,
        order_by_2,
        payee,
        Ps.pay_sheet_id,
        #tmpscrkeys.is_negative DESC,
        Chk.check_number,
        payment_order

      CREATE INDEX Ix_tmpscr_pay_sheet_id_is_negative
        ON #tmpscr(pay_sheet_id, is_negative)

      -- Make all values zero if payment status is Void
      UPDATE #tmpscr
      SET    calcd_net = 0,
             check_amount = 0,
             total_gross = 0,
             tax_fica = 0,
             tax_medi = 0,
             tax_fit = 0,
             tax_sit = 0,
             tax_local = 0,
             tax_other = 0,
             pre_deduction_amount = 0,
             post_deduction_amount = 0,
             taxable_gross = 0,
             nontaxable_gross = 0
      WHERE  is_reissued_to = 0
             AND payment_status = 'V'
             AND check_amount = 0;

      --	---------------------------------    
      --	calc the net and flag variances (with some exceptions)
      --	---------------------------------
      PRINT '17 - calc the net and flag variances';

      UPDATE #tmpscr
      SET    calcd_net = ((check_amount + deposit_amount) - (total_gross - (tax_fica + tax_medi + tax_fit + tax_sit + tax_local
                                                                            + tax_other + pre_deduction_amount
                                                                            + post_deduction_amount)))
      WHERE  NOT (is_reissued_to = 1
                  AND payment_status = 'V'
                  AND (check_amount + deposit_amount) = 0)

      SELECT pay_sheet_id AS idpay_sheet,
             is_negative AS is_negative,
             order_col1 AS order_col1,
             invoice_group_id AS idInvoice_group,
             process_center_name AS Process_Center_Name,
             addr_line_1 AS Addr_Line_1,
             addr_line_2 AS Addr_Line_2,
             addr_city AS Addr_City,
             addr_state AS Addr_State,
             addr_zip AS Addr_Zip,
             addr_country AS Addr_Country,
             phone AS phone,
             client_id AS idClient,
             am_customer_num AS am_customer_num,
             client_name AS Client_Name,
             proj_name AS Proj_Name,
             ssn AS SSN,
             ssn_masked AS SSN_masked,
             employee_number AS employee_number,
             payee AS payee,
             corp_name AS corp_name,
             fed_id AS fed_id,
             batches AS batches,
             pay_date AS pay_date,
             invoice_numbers AS invoice_numbers,
             check_number AS check_number,
             min_work_date AS min_work_date,
             max_work_date AS max_work_date,
             union_id AS union_id,
             taxable_gross AS taxable_gross,
             nontaxable_gross AS nontaxable_gross,
             corp_gross AS corp_gross,
             total_gross AS total_gross,
             tax_fica AS tax_FICA,
             tax_medi AS tax_MEDI,
             tax_fit AS tax_FIT,
             tax_sit AS tax_SIT,
             tax_local AS tax_local,
             tax_other AS tax_other,
             pre_deduction_amount AS pre_deduction_amount,
             post_deduction_amount AS post_deduction_amount,
             check_amount AS check_amount,
             deposit_amount AS deposit_amount,
             calcd_net AS calcd_net,
             is_reissued_from AS is_reissued_from,
             is_reissued_to AS is_reissued_to,
             payment_type AS payment_type,
             payment_status AS payment_status,
             reissued_check_detail AS reissued_check_detail,
             aggregate_by_header AS aggregate_by_header,
             aggregate_by AS aggregate_by,
             order_by_1 AS order_by_1,
             order_by_2 AS order_by_2,
             payment_order AS payment_order,
             username AS UserName,
             eor_name AS eor_name,
             logo_path AS logo_path,
			 Is_Paper_Less AS Is_Paper_Less,
		   @V_Print_Params AS params
      FROM   #tmpscr
      ORDER  BY
        order_by_1,
        order_by_2,
        payee,
        pay_sheet_id,
        is_negative DESC,
        check_number,
        payment_order

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpSCR') IS NOT NULL
        DROP TABLE #tmpscr

      IF OBJECT_ID('tempdb..#tmpSCRKeys') IS NOT NULL
        DROP TABLE #tmpscrkeys

      IF OBJECT_ID('tempdb..#tmpSCRKeysPS') IS NOT NULL
        DROP TABLE #tmpscrkeysps

      IF OBJECT_ID('tempdb..#tmpSCRGross') IS NOT NULL
        DROP TABLE #tmpscrgross

      IF OBJECT_ID('tempdb..#tmpSCRDed') IS NOT NULL
        DROP TABLE #tmpscrded

      IF OBJECT_ID('tempdb..#tmpSCRChk') IS NOT NULL
        DROP TABLE #tmpscrchk

      IF OBJECT_ID('tempdb..#tmpSCRChkDep') IS NOT NULL
        DROP TABLE #tmpscrchkdep

      IF OBJECT_ID('tempdb..#tmpSCRChkSeq') IS NOT NULL
        DROP TABLE #tmpscrchkseq

      IF OBJECT_ID('tempdb..#tmpWD') IS NOT NULL
        DROP TABLE #tmpwd

      IF OBJECT_ID('tempdb..#tmpWD') IS NOT NULL
        DROP TABLE #tmpwd

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      IF OBJECT_ID('tempdb..#tmp_min_max_work_dates') IS NOT NULL
        DROP TABLE #tmp_min_max_work_dates

      IF OBJECT_ID('tempdb..#tmp_bank_id') IS NOT NULL
        DROP TABLE #tmp_bank_id
  ----------------------------------------------------------------------------------------------------
  END

Go 
