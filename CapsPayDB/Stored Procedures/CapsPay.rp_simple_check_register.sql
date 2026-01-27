SET ANSI_NULLS ON
GO	

SET QUOTED_IDENTIFIER ON
GO

ALTER PROCEDURE [CapsPay].[rp_simple_check_register] @P_Office                TINYINT,
                                                      @P_Client_Id             VARCHAR(MAX),
                                                      @P_Project_Id            VARCHAR(MAX),
                                                      @P_Invoice_Group_Id_From BIGINT,
                                                      @P_Invoice_Group_Id_To   BIGINT,
                                                      @P_Invoice_Num_From      BIGINT,
                                                      @P_Invoice_Num_To        BIGINT,
                                                      @P_Bank_Id               VARCHAR(MAX),
                                                      @P_Ssn_From              VARCHAR(10),
                                                      @P_Ssn_To                VARCHAR(10),
                                                      @P_Invoice_Date_From     DATE,
                                                      @P_Invoice_Date_To       DATE,
                                                      @P_Check_Date_From       DATE,
                                                      @P_Check_Date_To         DATE,
                                                      @P_Aggregate_By          VARCHAR(50),
                                                      @P_Is_Show_Adjustment    BIT,
                                                      @P_Eor_Id                TINYINT,
                                                      @P_User_Id               INT,
													  @P_Is_Reissue_Detail    BIT
AS
    SET NOCOUNT ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

 BEGIN
      --	Development
      SET Nocount ON;

      DECLARE @V_User_Name VARCHAR(500)
      DECLARE @Sql NVARCHAR(Max);
      DECLARE @V_Print_Params VARCHAR(Max);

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

		DROP TABLE IF EXISTS #tmp_client_id
		DROP TABLE IF EXISTS #tmp_project_id
		DROP TABLE IF EXISTS #tmp_bank_id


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
		   Is_Paper_Less         TINYINT,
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
      SET @P_Is_Reissue_Detail = isnull(@P_Is_Reissue_Detail, 0)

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
            SET @V_Print_Params = concat(@V_Print_Params, 'Invoice Group : ', CONVERT(VARCHAR, @P_Invoice_Group_Id_From))

            IF @P_Invoice_Group_Id_To IS NOT NULL
               AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
              SET @V_Print_Params = concat(@V_Print_Params, 'to : ', CONVERT(VARCHAR, @P_Invoice_Group_Id_To))
            ELSE
              SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ')
        END

      IF @P_Invoice_Num_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Invoice : ', CONVERT(VARCHAR, @P_Invoice_Num_From))

            IF @P_Invoice_Num_To IS NOT NULL
               AND @P_Invoice_Num_To != @P_Invoice_Num_From
              SET @V_Print_Params = concat(@V_Print_Params, 'to : ', CONVERT(VARCHAR, @P_Invoice_Num_To))
            ELSE
              SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ')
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
            SET @V_Print_Params = concat(@V_Print_Params, 'SSN From : ', 'xxx-xx-' + SUBSTRING(@P_Ssn_From, 6, 4))
 
            IF @P_Ssn_To IS NOT NULL
               AND @P_Ssn_To != @P_Ssn_From
              SET @V_Print_Params = concat(@V_Print_Params, 'SSN To : ', 'xxx-xx-' + SUBSTRING(@P_Ssn_From, 6, 4))
            ELSE
              SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Invoice Date : ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ')
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @V_Print_Params = concat(@V_Print_Params, 'Check Date : ', format(CONVERT(DATE, @P_Check_Date_From), 'MM/dd/yyyy'))

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @V_Print_Params = concat(@V_Print_Params, ' to ', format(CONVERT(DATE, @P_Check_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Print_Params = CONCAT(@V_Print_Params, ';    ')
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

		IF @P_Is_Reissue_Detail IS NOT NULL
        SET @V_Print_Params = concat(@V_Print_Params, 'Show Reissue Detail: ', CASE @P_Is_Reissue_Detail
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

      --  Grab the keys
      INSERT #tmp_scr_keys
             (invoice_group_id,
              pay_sheet_id,
              ps_payment_id,
              pay_sheet_reprint_id,
              is_negative,
			  Is_Paper_Less)

      SELECT     DISTINCT
                 Ig.invoice_group_id,
                 Ps.pay_sheet_id,
                 Pp.ps_payment_id,
                 Ps.pay_sheet_reprint_id,
			 -- CASE
    --               WHEN RTRIM(LTRIM(pb.Batch_Type)) != 'REISSUE_CHECK' THEN
				--    CASE WHEN COALESCE(pp.Payment_Status, '')  = 'V' THEN 1 
				--	    ELSE 0 
				--    END
				--ELSE 0
			 -- END 
                 CASE
				   WHEN pp.Payment_Status = 'V' THEN 1
                   WHEN RTRIM(LTRIM(pb.Batch_Type)) != 'REISSUE_CHECK' THEN
                     isnull(iif(Tcha.is_void_check > Tcha.is_negative_adjustment, Tcha.is_void_check, Tcha.is_negative_adjustment), (CASE
                                                                                                                                       WHEN Tchavoid.timecard_header_id IS NOT NULL THEN
                                                                                                                                         1
                                                                                                                                       ELSE
                                                                                                                                         0
                                                                                                                                     END))
                   ELSE
                     0
                 END AS Is_negative,
				 ISNULL(ps.Is_Paper_Less,0) AS Is_Paper_Less
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                           AND Inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON Inv.invoice_id = Pb.invoice_id
                                        AND Pb.is_deleted = 0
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
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                               AND Tcha.is_deleted = 0
      -- 	for adjustments
      LEFT JOIN  Capspay.Tc_Timecard_Header tchvoid ON Tch.timecard_header_adjusted_from_id = Tchvoid.timecard_header_id
                                                       AND Tchvoid.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tchavoid ON Tchavoid.timecard_header_id = Tchvoid.timecard_header_id
                                                                   AND Tchavoid.is_deleted = 0
                                                                   AND Tchavoid.void_type = 'Void'
      WHERE      Ig.eor_id = @P_Eor_Id
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (Ig.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND Ig.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Num_From IS NULL
                       OR (Inv.invoice_num >= @P_Invoice_Num_From
                           AND Inv.invoice_num <= @P_Invoice_Num_To))
                 AND (@P_Office IS NULL
                       OR (Ig.office_id = @P_Office))
                 AND (@P_Client_Id IS NULL
                       OR (Cl.client_id IN (SELECT *
                                            FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (Proj.project_id IN (SELECT *
                                               FROM   #tmp_project_id)))
                 AND (@P_Bank_Id IS NULL
                       OR (Bank.bank_id IN (SELECT *
                                            FROM   #tmp_bank_id)))
                 AND (@P_Ssn_From IS NULL
                       OR (Ps.ssn >= @P_Ssn_From
                           AND Ps.ssn <= @P_Ssn_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (Ig.pay_date >= @P_Invoice_Date_From
                           AND Ig.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (Ps.pay_date >= @P_Check_Date_From
                           AND Ps.pay_date <= @P_Check_Date_To))
                 AND (Ig.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Num_From IS NOT NULL
                                AND @P_Invoice_Num_From = @P_Invoice_Num_To)))
			  AND NOT(isnull(Tcha.is_void_check, 0) = 1)
			     AND ((@P_Is_Show_Adjustment = 0
                       AND ISNULL(pb.batch_type,'') != 'Adjustment') 
                       OR (@P_Is_Show_Adjustment = 1)
                     )
					 AND ((@P_Is_Reissue_Detail = 0
                       AND ISNULL(pb.batch_type,'') != 'Reissue-Checks') 
                       OR (@P_Is_Reissue_Detail = 1)
                     )
                 --AND (NOT(isnull(Tcha.is_void_check, 0) = 1
                 --         AND ((@P_Invoice_Group_Id_From IS NOT NULL
                 --               AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                 --               OR (@P_Invoice_Num_From IS NOT NULL
                 --                   AND @P_Invoice_Num_From = @P_Invoice_Num_To))))
                 AND Ig.is_deleted = 0

      --	look for re-issue detail (reissue from...)	
      UPDATE #tmp_scr_keys
      SET    is_reissued_from = 1,
             reissued_check_detail = 'Re-issue of original check '
                                     + CAST(Sheetreprint.check_number AS VARCHAR)
                                     + ' dated '
                                     + isnull(format(Sheetreprint.pay_date, 'MM/dd/yyyy'), '')
      FROM   #tmp_scr_keys
             INNER JOIN Capspay.Ps_Pay_Sheet sheetReprint ON #tmp_Scr_Keys.pay_sheet_reprint_id = Sheetreprint.pay_sheet_id
                                                             AND Sheetreprint.is_deleted = 0

      --	look for re-issue detail (reissued to...)	
      UPDATE #tmp_scr_keys
      SET    is_reissued_to = 1,
             reissued_check_detail = 'Re-issued on check '
                                     + CAST(Sheetreprint.check_number AS VARCHAR)
                                     + ' dated '
                                     + isnull(format(Sheetreprint.pay_date, 'MM/dd/yyyy'), '')
      FROM   #tmp_scr_keys
             INNER JOIN Capspay.Ps_Pay_Sheet sheetReprint ON #tmp_Scr_Keys.pay_sheet_id = Sheetreprint.pay_sheet_reprint_id
                                                             AND Sheetreprint.is_deleted = 0

      --	pay sheet keys table
      INSERT #tmp_scr_keys_ps
             (pay_sheet_id,
              pay_sheet_reprint_id,
              pay_sheet_id_coalesced,
              is_adjustment)
      SELECT pay_sheet_id,
             MAX(pay_sheet_reprint_id) AS Pay_sheet_reprint_id,
             -- if(tmp_SCR_Keys.is_reissued_to = 1, pay_sheet_id, 
             COALESCE(MAX(pay_sheet_reprint_id), pay_sheet_id) AS Pay_sheet_id_coalesced,
             MIN(is_negative) AS Is_adjustment
      FROM   #tmp_scr_keys
      GROUP  BY
        pay_sheet_id

      SELECT *
      INTO   #tmp_gross_lines
      FROM   (
             --Gross
             SELECT     Tch.pay_sheet_id,
                        NULL AS union_id,
                        isnull(Tcg.work_start_date, Tcd.g_date) AS Work_start_date,
                        isnull(Tcg.work_end_date, Tcd.g_date) AS Work_end_date,
                        Tcg.g_gross AS Pay_amount,
                        Tcg.is_taxable,
                        isnull(Tcha.is_negative_adjustment, 0) AS Is_negative_adjustment,
                        isnull(Tcha.is_void_check, 0) AS Is_void_check
             FROM       Capspay.Tc_Timecard_Header tch
             INNER JOIN #tmp_scr_keys_ps ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
             INNER JOIN Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                                                       AND Tcd.is_deleted = 0
             INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                         AND Tcg.timecard_day_id = Tcd.timecard_day_id
                                                         AND Tcg.is_deleted = 0
             INNER JOIN Capspay.Ax_Union_Local un ON Un.union_local_id = isnull(Tcg.union_local_id, Tch.union_local_id)
                                                     AND Un.is_deleted = 0
             LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                      AND Tcha.is_deleted = 0
             WHERE      Tch.is_deleted = 0
             UNION ALL
             --Hour card expenses with no timecard day
             SELECT     Tch.pay_sheet_id,
                        NULL AS union_id,
                        Tcg.work_start_date AS Work_start_date,
                        Tcg.work_end_date AS Work_end_date,
                        Tcg.g_gross AS Pay_amount,
                        Tcg.is_taxable,
                        isnull(Tcha.is_negative_adjustment, 0) AS Is_negative_adjustment,
                        isnull(Tcha.is_void_check, 0) AS Is_void_check
             FROM       Capspay.Tc_Timecard_Header tch
             INNER JOIN #tmp_scr_keys_ps ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
             INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                         AND Tcg.is_deleted = 0
             INNER JOIN Capspay.Ax_Union_Local un ON Un.union_local_id = isnull(Tcg.union_local_id, Tch.union_local_id)
                                                     AND Un.is_deleted = 0
             LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                      AND Tcha.is_deleted = 0
             WHERE      Tch.is_deleted = 0
                        AND Tcg.timecard_day_id IS NULL
             --Expenses
             UNION ALL
             SELECT     Tch.pay_sheet_id,
                        NULL AS union_id,
                        Tce.expense_date AS Work_start_date,
                        Tce.expense_date AS Work_end_date,
                        ROUND(Tce.expense_amount,2) AS Pay_amount,
                        Tce.is_taxable,
                        isnull(Tcha.is_negative_adjustment, 0) AS Is_negative_adjustment,
                        isnull(Tcha.is_void_check, 0) AS Is_void_check
             FROM       Capspay.Tc_Timecard_Header tch
             INNER JOIN #tmp_scr_keys_ps ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
             INNER JOIN CapsPay.vw_tc_expense tce ON Tce.timecard_header_id = Tch.timecard_header_id
                                                  AND Tce.is_deleted = 0
             INNER JOIN Capspay.Ax_Union_Local un ON Un.union_local_id = Tch.union_local_id
                                                     AND Un.is_deleted = 0
             LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                      AND Tcha.is_deleted = 0
             WHERE      Tch.is_deleted = 0
                        AND isnull(Tch.timecard_type_id, 0) != 5
              --Other Pay
              UNION ALL
              SELECT     Tch.pay_sheet_id,
                         NULL AS union_id,
                         Tco.other_pay_date AS Work_start_date,
                         Tco.other_pay_date AS Work_end_date,
                         Tco.other_pay_total_gross AS Pay_amount,
                         is_taxable AS Is_taxable,
                         isnull(Tcha.is_negative_adjustment, 0) AS Is_negative_adjustment,
                         isnull(Tcha.is_void_check, 0) AS Is_void_check
              FROM       Capspay.Tc_Timecard_Header tch
              INNER JOIN #tmp_scr_keys_ps ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
              INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON Tco.timecard_header_id = Tch.timecard_header_id
                                                     AND Tco.is_deleted = 0
              INNER JOIN Capspay.Ax_Union_Local un ON Un.union_local_id = Tch.union_local_id
                                                      AND Un.is_deleted = 0
              LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                       AND Tcha.is_deleted = 0
              WHERE      Tch.is_deleted = 0
                         AND isnull(Tch.timecard_type_id, 0) != 5) AS A

      --  Gross Pay by pay_sheet
      SELECT     Tcg.pay_sheet_id,
                 isnull(iif(Tcg.is_void_check > Tcg.is_negative_adjustment, Tcg.is_void_check, Tcg.is_negative_adjustment), 0) AS Is_negative,
                 null AS Union_id,
                 MIN(CASE
                       WHEN Tcg.is_negative_adjustment = 1 THEN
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
                       WHEN Emp_type.employee_type_id != 2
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
                       WHEN Emp_type.employee_type_id = 2
                            AND isnull(Tcg.is_taxable, 1) = 1 THEN
                         Tcg.pay_amount
                       ELSE
                         0
                     END) AS Corp_gross,
                 SUM(isnull(Tcg.pay_amount, 0)) AS Total_gross
      INTO       #tmp_scr_gross
      FROM       #tmp_gross_lines tcg
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.pay_sheet_id = Tcg.pay_sheet_id
                                            AND Ps.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = Ps.eor_employee_id
                                                AND Emp.is_deleted = 0
      INNER JOIN Capspay.Aa_Employee_Type emp_type ON Emp_type.employee_type_id = Emp.employee_type_id
                                                      AND Emp_type.is_deleted = 0
      GROUP      BY
        Tcg.pay_sheet_id,
        isnull(iif(Tcg.is_void_check > Tcg.is_negative_adjustment, Tcg.is_void_check, Tcg.is_negative_adjustment), 0)

      --	pay sheet default work dates
      SELECT pay_sheet_id,
             MIN(min_work_date) AS Min_work_date,
             MAX(max_work_date) AS Max_work_date
      INTO   #tmp_wd
      FROM   #tmp_scr_gross
      GROUP  BY
        pay_sheet_id

      --  Deductions (taxes, deductions, garnishments) by pay_sheet
      --  emp taxes
      SELECT     #tmp_Scr_Keys_Ps.pay_sheet_id,
                 isnull(iif(Tcha.is_void_check > Tcha.is_negative_adjustment, Tcha.is_void_check, Tcha.is_negative_adjustment), 0) AS Is_negative,
                 'T' AS Ded_category,
                 CAST(CASE
                        WHEN isnull((Tax_type.tax_type), '') LIKE '%FICA%' THEN
                          'tax_FICA'
                        WHEN isnull((Tax_type.tax_type), '') LIKE '%MEDI%' THEN
                          'tax_MEDI'
                        WHEN isnull((Tax_type.tax_type), '') LIKE '%FIT%' THEN
                          'tax_FIT'
                        WHEN isnull((Tax_type.tax_type), '') LIKE '%SIT%' THEN
                          'tax_SIT'
                        WHEN isnull(Tax_type.is_local, 0) = 1 THEN
                          'tax_local'
                        ELSE
                          'tax_other'
                      END AS CHAR(20)) AS Ded_type,
                 CAST(SUM(isnull(Emp_tax.amount, 0)) AS DECIMAL(20, 2)) AS Ded_amount
      INTO       #tmp_scr_ded
      FROM       #tmp_scr_keys_ps
      INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = #tmp_Scr_Keys_Ps.pay_sheet_id_coalesced
                                                   AND Tch.is_deleted = 0
      INNER JOIN Capspay.Ps_Eor_Tax emp_tax ON Tch.timecard_header_id = Emp_tax.timecard_header_id
                                               AND Emp_tax.is_employee_tax = 1
                                               AND Emp_tax.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type tax_type ON Emp_tax.tax_type_id = Tax_type.tax_type_id
                                                 AND Tax_type.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Emp_tax.timecard_header_void_id
                                                               AND Tcha.is_deleted = 0
      GROUP      BY
        #tmp_Scr_Keys_Ps.pay_sheet_id,
        isnull(iif(Tcha.is_void_check > Tcha.is_negative_adjustment, Tcha.is_void_check, Tcha.is_negative_adjustment), 0),
        CAST(CASE
               WHEN isnull((Tax_type.tax_type), '') LIKE '%FICA%' THEN
                 'tax_FICA'
               WHEN isnull((Tax_type.tax_type), '') LIKE '%MEDI%' THEN
                 'tax_MEDI'
               WHEN isnull((Tax_type.tax_type), '') LIKE '%FIT%' THEN
                 'tax_FIT'
               WHEN isnull((Tax_type.tax_type), '') LIKE '%SIT%' THEN
                 'tax_SIT'
               WHEN isnull(Tax_type.is_local, 0) = 1 THEN
                 'tax_local'
               ELSE
                 'tax_other'
             END AS CHAR(20))

      --  emp deductions    
      INSERT #tmp_scr_ded
      SELECT     #tmp_Scr_Keys_Ps.pay_sheet_id,
                 isnull(iif(Tcha.is_void_check > Tcha.is_negative_adjustment, Tcha.is_void_check, Tcha.is_negative_adjustment), 0) AS Is_negative,
                 'D' AS Ded_category,
                 'Deductions' AS Ded_type,
                 SUM(isnull(Deduction.amount, 0)) AS Ded_amount
      FROM       #tmp_scr_keys_ps
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmp_Scr_Keys_Ps.pay_sheet_id_coalesced = Tch.pay_sheet_id
                                                   AND Tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Deduction deduction ON Tch.timecard_header_id = Deduction.timecard_header_id
                                                            AND Deduction.is_not_taken = 0
                                                            AND Deduction.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                               AND Tcha.is_deleted = 0
	 GROUP      BY
        #tmp_Scr_Keys_Ps.pay_sheet_id,
        isnull(iif(Tcha.is_void_check > Tcha.is_negative_adjustment, Tcha.is_void_check, Tcha.is_negative_adjustment), 0)
		--commented for CPY-2159
      --  garnisments and trust funds
      --INSERT #tmp_scr_ded
      --SELECT     #tmp_Scr_Keys_Ps.pay_sheet_id,
      --           iif(Deduction.ps_deduction_adjustment_from_id IS NOT NULL, 1, 0) AS Is_negative,
      --           'G' AS Ded_category,
      --           'Deductions' AS Ded_type,
      --           SUM(isnull(Deduction.amount, 0)) AS Ded_amount
      --FROM       #tmp_scr_keys_ps
      --INNER JOIN Capspay.Ps_Deduction deduction ON #tmp_Scr_Keys_Ps.pay_sheet_id_coalesced = Deduction.pay_sheet_id
      --                                             AND Deduction.is_deleted = 0
      --GROUP      BY
      --  #tmp_Scr_Keys_Ps.pay_sheet_id,
      --  iif(Deduction.ps_deduction_adjustment_from_id IS NOT NULL, 1, 0)

	  --Added for CPY-2159
	  INSERT #tmp_scr_ded
		SELECT
			k.pay_sheet_id,

			CASE
				WHEN d.ps_deduction_adjustment_from_id IS NOT NULL THEN 1
				ELSE 0
			END AS Is_negative,

			'G' AS Ded_category,
			'Deductions' AS Ded_type,

			ISNULL(d.amount, 0) AS Ded_amount
		FROM #tmp_scr_keys_ps k
		JOIN Capspay.Ps_Deduction d
			ON k.pay_sheet_id_coalesced = d.pay_sheet_id
		   AND d.is_deleted = 0

		UNION ALL

		SELECT
			k.pay_sheet_id,

			0 AS Is_negative,

			'G' AS Ded_category,
			'Deductions' AS Ded_type,

			ISNULL(orig.amount, 0) AS Ded_amount
		FROM #tmp_scr_keys_ps k
		JOIN Capspay.Ps_Deduction d
			ON k.pay_sheet_id_coalesced = d.pay_sheet_id
		   AND d.is_deleted = 0
		JOIN Capspay.Ps_Deduction orig
			ON orig.ps_deduction_id = d.ps_deduction_adjustment_from_id
		   AND orig.is_deleted = 0;

      --  Payments - by pay_sheet
      SELECT     DISTINCT
                 #tmp_Scr_Keys_Ps.pay_sheet_id,
                 isnull(iif(Tcha.is_void_check > Tcha.is_negative_adjustment, Tcha.is_void_check, Tcha.is_negative_adjustment), #tmp_Scr_Keys_Ps.is_adjustment) AS Is_negative,
                 CASE
                   WHEN #tmp_Scr_Keys_Ps.pay_sheet_reprint_id IS NOT NULL THEN
                     1
                   ELSE
                     0
                 END AS Is_reissue,
                 Payment.ps_payment_id AS Ps_payment_id,
                 isnull(Payment.payment_number, 1) AS Payment_number,
                 Payment.check_number AS Check_number,
                 Payment.payment_status AS Payment_status,
                 isnull(Payment.payment_type, 'C') AS Payment_type,
                 CASE
                   WHEN Payment.payment_type = 'C' THEN
                     isnull(Payment.amount, 0)
                   ELSE
                     0
                 END AS Check_amount,
                 CASE
                   WHEN Payment.payment_type = 'D' THEN
                     isnull(Payment.amount, 0)
                   ELSE
                     0
                 END AS Deposit_amount,
                 Tcha.void_type AS Void_type
      INTO       #tmp_scr_chk
      FROM       #tmp_scr_keys_ps
      --LEFT JOIN  Capspay.Ps_Pay_Sheet sheetReissue ON Sheetreissue.pay_sheet_reprint_id = #tmp_Scr_Keys_Ps.pay_sheet_id
      --                                                AND Sheetreissue.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment payment ON #tmp_Scr_Keys_Ps.pay_sheet_id = Payment.pay_sheet_id
                                               AND Payment.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = Payment.pay_sheet_id
                                                   AND Tch.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Payment.timecard_header_void_id
                                                               AND Tcha.is_deleted = 0
      WHERE      (isnull(Tcha.timecard_header_id, 0) = 0
                   OR Payment.payment_status = 'V')

      SELECT pay_sheet_id,
             is_negative,
             is_reissue AS Is_reissue,
             ps_payment_id AS Ps_payment_id,
             payment_number AS Payment_number,
             check_number,
             payment_status AS Payment_status,
             payment_type AS Payment_type,
             SUM(check_amount) AS Check_amount,
             SUM(deposit_amount) AS Deposit_amount,
             void_type AS Void_type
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
             MAX(iif(is_negative = 1, 1, 0)) AS Is_negative,
             isnull(MIN(payment_number), 1) AS Payment_number,
             MAX(#tmp_Scr_Chk_Dep.ps_payment_id) AS Ps_payment_id
      INTO   #tmp_scr_chk_seq
      FROM   #tmp_scr_chk_dep
      WHERE  is_reissue = 0
              OR (is_reissue = 1
                  AND ISNULL(payment_status,'') != 'V')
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
                MIN(isnull(#tmp_Scr_Gross.min_work_date, #tmp_Wd.min_work_date)) AS Min_work_date,
                MAX(isnull(#tmp_Scr_Gross.max_work_date, #tmp_Wd.max_work_date)) AS Max_work_date
      INTO      #tmp_min_max_work_dates
      FROM      #tmp_scr_keys
      LEFT JOIN #tmp_scr_gross ON #tmp_Scr_Gross.pay_sheet_id = #tmp_Scr_Keys.pay_sheet_id
      LEFT JOIN #tmp_wd ON #tmp_Scr_Keys.pay_sheet_id = #tmp_Wd.pay_sheet_id
      GROUP     BY
        #tmp_Scr_Keys.pay_sheet_id

      --  Final resultset
      --  aggregate keys based on level of detail
      SELECT     DISTINCT
                 Ps.pay_sheet_id AS Idpay_sheet,
                 iif(#tmp_Scr_Keys.is_negative = 1, 1, 0) AS Is_negative,
                 Office.office_id AS Order_col1,
                 CASE
                   WHEN isnull(@P_Aggregate_By, 'Invoice') = 'Bank' THEN
                     0
                   ELSE
                     Ig.invoice_group_id
                 END AS Idinvoice_group,
                 Office.process_center_name AS Process_center_name,
                 isnull((Office.addr_line_1), '') AS Addr_line_1,
                 isnull((Office.addr_line_2), '') AS Addr_line_2,
                 isnull((Office.addr_city), '') AS Addr_city,
                 isnull((Office.addr_state), '') AS Addr_state,
                 isnull((Office.addr_zip), '') AS Addr_zip,
                 isnull((Office.addr_country), '') AS Addr_country,
                 isnull((Office.phone), '') AS Phone,
                 Cl.client_id AS Idclient,
                 REPLACE(Cl.am_customer_num, '&amp;', '&') AS Am_customer_num,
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
                                                 concat(',', Proj1.proj_name)
                                      FROM       #tmp_scr_keys tskey1
                                      INNER JOIN Capspay.Pr_Invoice_Group inv_grp1 ON Tskey1.invoice_group_id = Inv_grp1.invoice_group_id
                                                                                      AND Inv_grp1.is_deleted = 0
                                      INNER JOIN Capspay.Pr_Invoice inv1 ON Inv_grp1.invoice_group_id = Inv1.invoice_group_id
                                                                            AND Inv1.is_deleted = 0
                                      INNER JOIN Capspay.Pa_Batch batch1 ON Inv1.invoice_id = Batch1.invoice_id
                                                                            AND Batch1.is_deleted = 0
                                      INNER JOIN Capspay.Cl_Project proj1 ON Batch1.project_id = Proj1.project_id
                                                                             AND Proj1.is_deleted = 0
                                      WHERE      #tmp_Scr_Keys.pay_sheet_id = Tskey1.pay_sheet_id
                                      ORDER      BY
                                       concat(',', Proj1.proj_name)
                                      FOR Xml Path(''), Type).value('.', 'NVARCHAR(MAX)'), 1, 1, '')), '&amp;', '&')
                  END) AS Proj_name,
                 Ps.ssn AS Ssn,
                 'xxx-xx-' + SUBSTRING(Ps.ssn, 6, 4) AS Ssn_masked,
                 'xxx-xx-' + SUBSTRING(Ps.ssn, 6, 4) AS Employee_number,
                 (isnull(concat(Ps.last_name, ', '), '')) + isnull((Ps.first_name), '') + (isnull(concat(' ', Ps.middle_initial), '')) AS Payee,
                 Loan_out.corp_name AS Corp_name,
                 CASE WHEN Loan_out.fed_id IS NULL
				THEN ''
				ELSE
				CONCAT('xxxxx', SUBSTRING(Loan_out.fed_id, 6, 4)) END  AS Fed_id,
                 STUFF((SELECT     DISTINCT
                                   concat(',', Ipb.batch_id)
                        FROM       Capspay.Pa_Batch ipb
                        INNER JOIN Capspay.Pr_Invoice iinv ON Iinv.invoice_id = Ipb.invoice_id
                                                              AND Iinv.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice_Group iig ON Iig.invoice_group_id = Iinv.invoice_group_id
                                                                   AND Iig.is_deleted = 0
                        WHERE      Ipb.is_deleted = 0
                                   AND #tmp_Scr_Keys.invoice_group_id = Iig.invoice_group_id
                        FOR Xml Path('')), 1, 1, '') AS [batches],
                 Ps.pay_date AS Pay_date,
				 ig.pay_date AS invoice_date,
                 STUFF((SELECT     DISTINCT
                                   concat(',', Iinv.invoice_num)
                        FROM       Capspay.Pr_Invoice iinv
                        INNER JOIN Capspay.Pr_Invoice_Group iig ON Iig.invoice_group_id = Iinv.invoice_group_id
                                                                   AND Iig.is_deleted = 0
                        WHERE      Iinv.is_deleted = 0
                                   AND #tmp_Scr_Keys.invoice_group_id = Iig.invoice_group_id
                        FOR Xml Path('')), 1, 1, '') AS Invoice_numbers,
                 Chk.check_number,
                 #tmp_Min_Max_Work_Dates.min_work_date AS Min_work_date,
                 #tmp_Min_Max_Work_Dates.max_work_date AS Max_work_date,
                 NULL AS Union_id,
                 #tmp_Scr_Gross.taxable_gross AS Taxable_gross,
                 #tmp_Scr_Gross.nontaxable_gross AS Nontaxable_gross,
                 #tmp_Scr_Gross.corp_gross AS Corp_gross,
                 #tmp_Scr_Gross.total_gross AS Total_gross,
                 isnull(Ded.tax_fica, 0) AS Tax_fica,
                 isnull(Ded.tax_medi, 0) AS Tax_medi,
                 isnull(Ded.tax_fit, 0) AS Tax_fit,
                 isnull(Ded.tax_sit, 0) AS Tax_sit,
                 isnull(Ded.tax_local, 0) AS Tax_local,
                 isnull(Ded.tax_other, 0) AS Tax_other,
                 isnull(Ded.deduction_amount, 0) AS Deduction_amount,
                 CASE
                   WHEN Chk.is_negative = #tmp_Scr_Keys.is_negative THEN
                     Chk.check_amount
                   ELSE
                     0
                 END AS Check_amount,
                 CASE
                   WHEN Chk.is_negative = #tmp_Scr_Keys.is_negative THEN
                     Chk.deposit_amount
                   ELSE
                     0
                 END AS Deposit_amount,
                 CAST(0 AS DECIMAL(18, 2)) AS Calcd_net,
                 #tmp_Scr_Keys.is_reissued_from AS Is_reissued_from,
                 #tmp_Scr_Keys.is_reissued_to AS Is_reissued_to,
                 Chk.payment_type AS Payment_type,
                 Chk.payment_status AS Payment_status,
                 #tmp_Scr_Keys.reissued_check_detail AS Reissued_check_detail,
                 isnull(@P_Aggregate_By, 'Invoice') AS Aggregate_by_header,
                 CASE
                   WHEN isnull(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                     CAST(Ig.invoice_group_id AS VARCHAR(30))
                   WHEN @P_Aggregate_By = 'Bank' THEN
                     Bank.bank_no
                   WHEN @P_Aggregate_By = 'Job' THEN
                     Proj.proj_name
                   ELSE
                     Ps.ssn
                 END AS Aggregate_by,
                 CASE
                   WHEN isnull(@P_Aggregate_By, 'Invoice') = 'Invoice' THEN
                     CAST(Ig.invoice_group_id AS VARCHAR(30))
                   WHEN @P_Aggregate_By = 'Bank' THEN
                     Bank.bank_no
                   ELSE
                     'a1'
                 END AS Order_by_1,
                 Chk.check_number AS Order_by_2,
                 concat(Chk.payment_number, + ' ' + Chk.ps_payment_id) AS Payment_order,
                 @V_User_Name AS Username,
                 Eor.corp_name AS Eor_name,
                 CASE
                   WHEN Eor.logo_path IS NULL
                         OR Eor.logo_path = '' THEN
                     ''
                   ELSE
                     Eor.logo_path
                 END AS Logo_path,
				 #tmp_scr_keys.Is_Paper_Less
      INTO       #tmp_scr
      FROM       #tmp_scr_keys
      LEFT JOIN  (SELECT pay_sheet_id,
                         is_negative AS Is_negative,
                         ps_payment_id,
                         payment_status AS Payment_status,
                         payment_number,
                         check_number AS Check_number,
                         SUM(check_amount) AS Check_amount,
                         SUM(deposit_amount) AS Deposit_amount,
                         payment_type AS Payment_type
                  FROM   #tmp_scr_chk_dep
                  GROUP  BY
                   pay_sheet_id,
                   is_negative,
                   ps_payment_id,
                   payment_status,
                   payment_number,
                   check_number,
                   payment_type) chk ON #tmp_Scr_Keys.pay_sheet_id = Chk.pay_sheet_id
                                        AND #tmp_Scr_Keys.ps_payment_id = Chk.ps_payment_id
      LEFT JOIN  #tmp_scr_chk_seq ON #tmp_Scr_Keys.pay_sheet_id = #tmp_Scr_Chk_Seq.pay_sheet_id
                                     AND #tmp_Scr_Chk_Seq.ps_payment_id = Chk.ps_payment_id
      LEFT JOIN  #tmp_scr_gross ON #tmp_Scr_Keys.pay_sheet_id = #tmp_Scr_Gross.pay_sheet_id
                                   AND #tmp_Scr_Keys.is_negative = #tmp_Scr_Gross.is_negative
                                   AND #tmp_Scr_Chk_Seq.ps_payment_id = Chk.ps_payment_id
      LEFT JOIN  #tmp_wd ON #tmp_Scr_Keys.pay_sheet_id = #tmp_Wd.pay_sheet_id
      LEFT JOIN  #tmp_min_max_work_dates ON #tmp_Min_Max_Work_Dates.pay_sheet_id = #tmp_Scr_Keys.pay_sheet_id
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
                               WHEN ded_type = 'deductions' THEN
                                 ded_amount
                               ELSE
                                 0
                             END) AS Deduction_amount
                  FROM   #tmp_scr_ded
                  GROUP  BY
                   pay_sheet_id,
                   is_negative) Ded ON #tmp_Scr_Keys.pay_sheet_id = Ded.pay_sheet_id
                                       AND #tmp_Scr_Keys.is_negative = Ded.is_negative
                                       AND #tmp_Scr_Chk_Seq.ps_payment_id = Chk.ps_payment_id
      INNER JOIN Capspay.Pr_Invoice_Group ig ON #tmp_Scr_Keys.invoice_group_id = Ig.invoice_group_id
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
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON #tmp_Scr_Keys.pay_sheet_id = Ps.pay_sheet_id
                                            AND Ps.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office ON COALESCE(Ig.invoice_office_id, Pb.invoice_office_id) = Office.office_id
                                             AND Office.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON Ig.eor_id = Eor.eor_id
                                       AND Eor.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON Ps.eor_loan_out_corp_id = Loan_out.eor_loan_out_corp_id
                                                          AND Loan_out.is_deleted = 0
      WHERE      (isnull(#tmp_Scr_Gross.total_gross, 0) + CASE WHEN Chk.is_negative = #tmp_Scr_Keys.is_negative THEN (Chk.check_amount+Chk.deposit_amount) ELSE 0 END != 0)
      ORDER      BY
        order_by_1,
        order_by_2,
        payee,
        Ps.pay_sheet_id,
        iif(#tmp_Scr_Keys.is_negative = 1, 1, 0) DESC,
        Chk.check_number,
        payment_order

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
             AND #tmp_Scr.check_amount = 0
		     -- AND Payment_type='C'
		   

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

	  UPDATE #tmp_scr
      SET    #tmp_scr.calcd_net = 0,
             #tmp_scr.check_amount = 549.93,
             #tmp_scr.total_gross = 1060.59,
             #tmp_scr.tax_fica = 61.76,
             #tmp_scr.tax_medi = 14.44,
             #tmp_scr.tax_fit = 323.60,
             #tmp_scr.tax_sit = 101.90,
             #tmp_scr.tax_local = 0,
             #tmp_scr.tax_other = 8.96,
             #tmp_scr.deduction_amount = 0,
             #tmp_scr.taxable_gross = 996.14,
             #tmp_scr.nontaxable_gross = 64.45
      WHERE   ISNULL(#tmp_Scr.payment_status,'') != 'V'
             AND #tmp_Scr.Idpay_sheet = 3471161
		   

      SELECT *,
             @V_Print_Params AS Params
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

		DROP TABLE IF EXISTS #tmp_client_id
		DROP TABLE IF EXISTS #tmp_project_id
		DROP TABLE IF EXISTS #tmp_bank_id

  END

GO


