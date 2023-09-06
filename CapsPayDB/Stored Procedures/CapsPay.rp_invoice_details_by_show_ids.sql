SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[rp_invoice_details_by_show_ids]@P_Office                TINYINT,
                                                            @P_Client_Id             BIGINT,
                                                            @P_Project_Id            BIGINT,
                                                            @P_Invoice_Group_Id_From BIGINT,
                                                            @P_Invoice_Group_Id_To   BIGINT,
                                                            @P_Invoice_Num_From      BIGINT,
                                                            @P_Invoice_Num_To        BIGINT,
                                                            @P_Batch_Id_From         BIGINT,
                                                            @P_Batch_Id_To           BIGINT,
                                                            @P_Invoice_Date_From     DATE,
                                                            @P_Invoice_Date_To       DATE,
                                                            @P_Work_Date_From        DATE,
                                                            @P_Work_Date_To          DATE,
                                                            @P_Invoice_State         TINYINT,--  0 = sent to A/C; 1 = finalized only (default), but not sent to A/C; 2 = unfinalized; 3 = Any State 
                                                            @P_Order_By              VARCHAR(50),
                                                            @P_Eor_Id                TINYINT,
                                                            @P_User_Id               INT,
															@P_Is_Gtn				 BIT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Sql NVARCHAR(Max);
      DECLARE @V_Client_Id INT
      DECLARE @V_Parent_Client_Id INT

      IF isnull(@P_Eor_Id, 0) = 0 -- test/dev  
        BEGIN
            SET @P_Office = NULL
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Invoice_Group_Id_From = NULL
            SET @P_Invoice_Group_Id_To = NULL
            SET @P_Invoice_Num_From = NULL
            SET @P_Invoice_Num_To = NULL
            SET @P_Batch_Id_From = '56415'
            SET @P_Batch_Id_To = '56415'
            SET @P_Invoice_Date_From = NULL
            SET @P_Invoice_Date_To = NULL
            SET @P_Work_Date_From = NULL
            SET @P_Work_Date_To = NULL
            SET @P_Invoice_State = NULL --  0 = sent to A/C; 1 = finalized only, but not sent to A/C; 2 = unfinalized; 3 = don't care (default)
            SET @P_Order_By = NULL
            SET @P_Eor_Id = 1
            SET @P_User_Id =(SELECT security_user_id
                             FROM   Capspay.Sys_Security_User
                             WHERE  user_id = 'manusd'
                                    AND is_deleted = 0)
        END

      IF @P_Invoice_State IS NULL
        SET @P_Invoice_State = 0 --  default to 'Sent to A/C'
      IF @P_Order_By IS NULL
        SET @P_Order_By = 'Invoice'

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      IF OBJECT_ID('tempdb..#tmp_gross_lines1') IS NOT NULL
        DROP TABLE #tmp_gross_lines1

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#invoice_shows') IS NOT NULL
        DROP TABLE #invoice_shows

      CREATE TABLE #tmpkeys
        (
           invoice_id BIGINT
        )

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

      CREATE INDEX Ix_tmpkeys_invoice_id
        ON #tmpkeys(invoice_id)

      --  --------------------------
      --  Grab the keys
      --  --------------------------
      IF (@P_Work_Date_From IS NOT NULL)
        BEGIN
            --gross
            SELECT *
            INTO   #tmp_gross_lines
            FROM   (SELECT          tch.timecard_header_id,
                                    isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                                    COALESCE(tcg.tk2_val, tcd.tk2_val, tch_tk.tk2_val) AS tk2_val,
                                    ROUND(tcg.g_gross, 2) AS pay_amount,
                                    tch.pay_sheet_id
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                   AND tcd.is_deleted = 0
                    INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                     AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                     AND tcg.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                            AND tch_tk.is_deleted = 0
                    WHERE           tch.is_deleted = 0
                                    AND (@P_Work_Date_From IS NULL
                                          OR (isnull(tcg.work_start_date, tcd.g_date) >= @P_Work_Date_From
                                              AND isnull(tcg.work_start_date, tcd.g_date) <= @P_Work_Date_To))
                    UNION ALL
                    --Hour card expenses with no timecard day
                    SELECT          tch.timecard_header_id,
                                    tcg.work_start_date AS Work_Start_Date,
                                    COALESCE(tcg.tk2_val, tch_tk.tk2_val) AS tk2_val,
                                    ROUND(tcg.g_gross, 2) AS pay_amount,
                                    tch.pay_sheet_id
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                     AND tcg.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                            AND tch_tk.is_deleted = 0
                    WHERE           tch.is_deleted = 0
                                    AND tcg.timecard_day_id IS NULL
                                    AND (@P_Work_Date_From IS NULL
                                          OR (tcg.work_start_date >= @P_Work_Date_From
                                              AND tcg.work_start_date <= @P_Work_Date_To))
                    UNION ALL
                    SELECT          tch.timecard_header_id,
                                    tce.expense_date AS Work_Start_Date,
                                    COALESCE(tce.tk2_val, tch_tk.tk2_val) AS tk2_val,
                                    ROUND(tce.expense_amount, 2) AS pay_amount,
                                    tch.pay_sheet_id
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      CapsPay.vw_tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                              AND tce.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                            AND tch_tk.is_deleted = 0
                    WHERE           tch.is_deleted = 0
                                    AND (@P_Work_Date_From IS NULL
                                          OR (tce.expense_date >= @P_Work_Date_From
                                              AND tce.expense_date <= @P_Work_Date_To))
                    --Other Pay
                    UNION ALL
                    SELECT          tch.timecard_header_id,
                                    tco.other_pay_date AS Work_Start_Date,
                                    COALESCE(tco.tk2_val, tch_tk.tk2_val) AS tk2_val,
                                    ROUND(tco.other_pay_total_gross, 2) AS pay_amount,
                                    tch.pay_sheet_id
                    FROM            Capspay.Tc_Timecard_Header tch
                    INNER JOIN      CapsPay.vw_Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                                AND tco.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                            AND tch_tk.is_deleted = 0
                    WHERE           tch.is_deleted = 0
                                    AND (@P_Work_Date_From IS NULL
                                          OR (tco.other_pay_date >= @P_Work_Date_From
                                              AND tco.other_pay_date <= @P_Work_Date_To))) AS a

            INSERT #tmpkeys
            SELECT invoice_id
            FROM   (SELECT     inv_grp.invoice_group_id,
                               inv.invoice_id,
                               MAX(cli.client_id) AS idClient
                    FROM       Capspay.Pr_Invoice_Group inv_grp
                    INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                         AND inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                         AND batch.is_deleted = 0
                    --  capture all invoices/batches when a single invoice number/batch is supplied            
                    INNER JOIN Capspay.Pr_Invoice inv2 ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                                          AND inv2.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch batch2 ON inv2.invoice_id = batch2.invoice_id
                                                          AND batch2.is_deleted = 0
                    INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                             AND inv_grp.is_deleted = 0
                    INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                                          AND proj.is_deleted = 0
                    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                        AND cli.is_deleted = 0
                    INNER JOIN Capspay.Ax_Office office ON batch.office_id = office.office_id
                                                           AND office.is_deleted = 0
                    INNER JOIN #tmp_gross_lines pcGross ON sheet.pay_sheet_id = pcGross.pay_sheet_id
                    WHERE      inv_grp.eor_id = @P_Eor_Id
                               AND (@P_Invoice_Group_Id_From IS NULL
                                     OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                                         AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                               AND (@P_Invoice_Num_From IS NULL
                                     OR (inv.invoice_num >= @P_Invoice_Num_From
                                         AND inv.invoice_num <= @P_Invoice_Num_To))
                               AND (@P_Batch_Id_From IS NULL
                                     OR (batch.batch_id >= @P_Batch_Id_From
                                         AND batch.batch_id <= @P_Batch_Id_To))
                               AND (@P_Office IS NULL
                                     OR (office.office_id = @P_Office))
                               AND (@P_Client_Id IS NULL
                                     OR (cli.client_id IN (SELECT *
                                                           FROM   #tmp_client_id)))
                               AND (@P_Project_Id IS NULL
                                     OR (Proj.project_id IN (SELECT *
                                                             FROM   #tmp_project_id)))
                               AND (@P_Invoice_Date_From IS NULL
                                     OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                         AND inv_grp.pay_date <= @P_Invoice_Date_To))
                               AND ((@P_Invoice_State = 0
                                     AND inv_grp.is_sent_to_accounting = 1) -- sent to A/C 
                                     OR (@P_Invoice_State = 1
                                         AND (inv_grp.is_sent_to_accounting = 0
                                              AND inv_grp.is_finalized = 1)) -- finalized only
                                     OR (@P_Invoice_State = 2
                                         AND inv_grp.is_finalized = 0) -- unfinalized
                                     OR (ISNULL(@P_Invoice_State, 3) = 3)-- don't care
                                   )
                               AND inv_grp.is_deleted = 0
                    GROUP      BY
                      inv_grp.invoice_group_id,
                      inv.invoice_id --,cli.idClient
                    UNION --  ignore Invoice State if a single Invoice Group, Invoice Number or Batch is specified (auto report or pre-check stage)
                    SELECT     inv_grp.invoice_group_id,
                               inv.invoice_id,
                               MAX(cli.client_id) AS idClient
                    FROM       Capspay.Pr_Invoice_Group inv_grp
                    INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                         AND inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                         AND batch.is_deleted = 0
                    --  capture all invoices/batches when a single invoice number/batch is supplied            
                    INNER JOIN Capspay.Pr_Invoice inv2 ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                                          AND inv2.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch batch2 ON inv2.invoice_id = batch2.invoice_id
                                                          AND batch2.is_deleted = 0
                    INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                                          AND proj.is_deleted = 0
                    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                        AND cli.is_deleted = 0
                    WHERE      inv_grp.eor_id = @P_Eor_Id
                               AND ((@P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To
                                     AND inv_grp.invoice_group_id = @P_Invoice_Group_Id_From
                                     AND @P_Invoice_Num_From IS NULL)
                                     OR (@P_Invoice_Num_From = @P_Invoice_Num_To
                                         AND inv.invoice_num = @P_Invoice_Num_From)
                                     OR (@P_Batch_Id_From = @P_Batch_Id_To
                                         AND batch.batch_id = @P_Batch_Id_From))
                               AND inv_grp.is_deleted = 0
                    GROUP      BY
                      inv_grp.invoice_group_id,
                      inv.invoice_id --,cli.idClient
                    UNION --  no gross pay (e.g., fee only invoice)
                    SELECT     inv_grp.invoice_group_id,
                               inv.invoice_id,
                               MAX(cli.client_id) AS idClient
                    FROM       Pr_Invoice_Group inv_grp
                    INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                         AND inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                         AND batch.is_deleted = 0
                    --  capture all invoices/batches when a single invoice number/batch is supplied            
                    INNER JOIN Capspay.Pr_Invoice inv2 ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                                          AND inv2.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch batch2 ON inv2.invoice_id = batch2.invoice_id
                                                          AND batch2.is_deleted = 0
                    INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                                          AND proj.is_deleted = 0
                    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                        AND cli.is_deleted = 0
                    INNER JOIN Capspay.Ax_Office office ON batch.office_id = office.office_id
                                                           AND office.is_deleted = 0
                    WHERE      inv_grp.eor_id = @P_Eor_Id
                               AND (@P_Invoice_Group_Id_From IS NULL
                                     OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                                         AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                               AND (@P_Invoice_Num_From IS NULL
                                     OR (inv.invoice_num >= @P_Invoice_Num_From
                                         AND inv.invoice_num <= @P_Invoice_Num_To))
                               AND (@P_Batch_Id_From IS NULL
                                     OR (batch.batch_id >= @P_Batch_Id_From
                                         AND batch.batch_id <= @P_Batch_Id_To))
                               AND (@P_Office IS NULL
                                     OR (office.office_id = @P_Office))
                               AND (@P_Client_Id IS NULL
                                     OR (cli.client_id IN (SELECT *
                                                           FROM   #tmp_client_id)))
                               AND (@P_Project_Id IS NULL
                                     OR (Proj.project_id IN (SELECT *
                                                             FROM   #tmp_project_id)))
                               AND (@P_Invoice_Date_From IS NULL
                                     OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                         AND inv_grp.pay_date <= @P_Invoice_Date_To))
                               AND ((@P_Invoice_State = 0
                                     AND inv_grp.is_sent_to_accounting = 1) -- sent to A/C 
                                     OR (@P_Invoice_State = 1
                                         AND (inv_grp.is_sent_to_accounting = 0
                                              AND inv_grp.is_finalized = 1)) -- finalized only
                                     OR (@P_Invoice_State = 2
                                         AND inv_grp.is_finalized = 0) -- unfinalized
                                     OR (ISNULL(@P_Invoice_State, 3) = 3)-- don't care
                                   )
                               AND inv_grp.is_deleted = 0
                    GROUP      BY
                      inv_grp.invoice_group_id,
                      inv.invoice_id) k
            GROUP  BY
              invoice_id
        END
      ELSE
        BEGIN
            INSERT #tmpkeys
            SELECT invoice_id
            FROM   (SELECT     inv_grp.invoice_group_id,
                               inv.invoice_id,
                               MAX(cli.client_id) AS idClient
                    FROM       Capspay.Pr_Invoice_Group inv_grp
                    INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                         AND inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                         AND batch.is_deleted = 0
                    --  capture all invoices/batches when a single invoice number/batch is supplied            
                    INNER JOIN Capspay.Pr_Invoice inv2 ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                                          AND inv2.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch batch2 ON inv2.invoice_id = batch2.invoice_id
                                                          AND batch2.is_deleted = 0
                    INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                             AND inv_grp.is_deleted = 0
                    INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                                          AND proj.is_deleted = 0
                    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                        AND cli.is_deleted = 0
                    INNER JOIN Capspay.Ax_Office office ON batch.office_id = office.office_id
                                                           AND office.is_deleted = 0
                    WHERE      inv_grp.eor_id = @P_Eor_Id
                               AND (@P_Invoice_Group_Id_From IS NULL
                                     OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                                         AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                               AND (@P_Invoice_Num_From IS NULL
                                     OR (inv.invoice_num >= @P_Invoice_Num_From
                                         AND inv.invoice_num <= @P_Invoice_Num_To))
                               AND (@P_Batch_Id_From IS NULL
                                     OR (batch.batch_id >= @P_Batch_Id_From
                                         AND batch.batch_id <= @P_Batch_Id_To))
                               AND (@P_Office IS NULL
                                     OR (office.office_id = @P_Office))
                               AND (@P_Client_Id IS NULL
                                     OR (cli.client_id IN (SELECT *
                                                           FROM   #tmp_client_id)))
                               AND (@P_Project_Id IS NULL
                                     OR (Proj.project_id IN (SELECT *
                                                             FROM   #tmp_project_id)))
                               AND (@P_Invoice_Date_From IS NULL
                                     OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                         AND inv_grp.pay_date <= @P_Invoice_Date_To))
                               AND ((@P_Invoice_State = 0
                                     AND inv_grp.is_sent_to_accounting = 1) -- sent to A/C 
                                     OR (@P_Invoice_State = 1
                                         AND (inv_grp.is_sent_to_accounting = 0
                                              AND inv_grp.is_finalized = 1)) -- finalized only
                                     OR (@P_Invoice_State = 2
                                         AND inv_grp.is_finalized = 0) -- unfinalized
                                     OR (ISNULL(@P_Invoice_State, 3) = 3)-- don't care
                                   )
                               AND inv_grp.is_deleted = 0
                    GROUP      BY
                      inv_grp.invoice_group_id,
                      inv.invoice_id --,cli.idClient
                    UNION --  ignore Invoice State if a single Invoice Group, Invoice Number or Batch is specified (auto report or pre-check stage)
                    SELECT     inv_grp.invoice_group_id,
                               inv.invoice_id,
                               MAX(cli.client_id) AS idClient
                    FROM       Capspay.Pr_Invoice_Group inv_grp
                    INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                         AND inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                         AND batch.is_deleted = 0
                    --  capture all invoices/batches when a single invoice number/batch is supplied            
                    INNER JOIN Capspay.Pr_Invoice inv2 ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                                          AND inv2.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch batch2 ON inv2.invoice_id = batch2.invoice_id
                                                          AND batch2.is_deleted = 0
                    INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                                          AND proj.is_deleted = 0
                    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                        AND cli.is_deleted = 0
                    WHERE      inv_grp.eor_id = @P_Eor_Id
                               AND ((@P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To
                                     AND inv_grp.invoice_group_id = @P_Invoice_Group_Id_From
                                     AND @P_Invoice_Num_From IS NULL)
                                     OR (@P_Invoice_Num_From = @P_Invoice_Num_To
                                         AND inv.invoice_num = @P_Invoice_Num_From)
                                     OR (@P_Batch_Id_From = @P_Batch_Id_To
                                         AND batch.batch_id = @P_Batch_Id_From))
                               AND inv_grp.is_deleted = 0
                    GROUP      BY
                      inv_grp.invoice_group_id,
                      inv.invoice_id --,cli.idClient
                    UNION --  no gross pay (e.g., fee only invoice)
                    SELECT     inv_grp.invoice_group_id,
                               inv.invoice_id,
                               MAX(cli.client_id) AS idClient
                    FROM       Capspay.Pr_Invoice_Group inv_grp
                    INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                         AND inv.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                         AND batch.is_deleted = 0
                    --  capture all invoices/batches when a single invoice number/batch is supplied            
                    INNER JOIN Capspay.Pr_Invoice inv2 ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                                          AND inv2.is_deleted = 0
                    INNER JOIN Capspay.Pa_Batch batch2 ON inv2.invoice_id = batch2.invoice_id
                                                          AND batch2.is_deleted = 0
                    INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                                          AND proj.is_deleted = 0
                    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                        AND cli.is_deleted = 0
                    INNER JOIN Capspay.Ax_Office office ON batch.office_id = office.office_id
                                                           AND office.is_deleted = 0
                    WHERE      inv_grp.eor_id = @P_Eor_Id
                               AND (@P_Invoice_Group_Id_From IS NULL
                                     OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                                         AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                               AND (@P_Invoice_Num_From IS NULL
                                     OR (inv.invoice_num >= @P_Invoice_Num_From
                                         AND inv.invoice_num <= @P_Invoice_Num_To))
                               AND (@P_Batch_Id_From IS NULL
                                     OR (batch.batch_id >= @P_Batch_Id_From
                                         AND batch.batch_id <= @P_Batch_Id_To))
                               AND (@P_Office IS NULL
                                     OR (office.office_id = @P_Office))
                               AND (@P_Client_Id IS NULL
                                     OR (cli.client_id IN (SELECT *
                                                           FROM   #tmp_client_id)))
                               AND (@P_Project_Id IS NULL
                                     OR (Proj.project_id IN (SELECT *
                                                             FROM   #tmp_project_id)))
                               AND (@P_Invoice_Date_From IS NULL
                                     OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                         AND inv_grp.pay_date <= @P_Invoice_Date_To))
                               AND ((@P_Invoice_State = 0
                                     AND inv_grp.is_sent_to_accounting = 1) -- sent to A/C 
                                     OR (@P_Invoice_State = 1
                                         AND (inv_grp.is_sent_to_accounting = 0
                                              AND inv_grp.is_finalized = 1)) -- finalized only
                                     OR (@P_Invoice_State = 2
                                         AND inv_grp.is_finalized = 0) -- unfinalized
                                     OR (ISNULL(@P_Invoice_State, 3) = 3)-- don't care
                                   )
                               AND inv_grp.is_deleted = 0
                    GROUP      BY
                      inv_grp.invoice_group_id,
                      inv.invoice_id) k
            GROUP  BY
              invoice_id
        END

      --gross
      SELECT *
      INTO   #tmp_gross_lines1
      FROM   (SELECT          tch.timecard_header_id,
                              isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                              COALESCE(tcg.tk2_val, tcd.tk2_val, tch_tk.tk2_val) AS tk2_val,
                              tcg.g_gross AS pay_amount,
                              tch.pay_sheet_id
              FROM            Capspay.Tc_Timecard_Header tch
              INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                             AND tcd.is_deleted = 0
              INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                               AND tcg.timecard_day_id = tcd.timecard_day_id
                                                               AND tcg.is_deleted = 0
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                      AND tch_tk.is_deleted = 0
              INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                     AND pb.is_deleted = 0
              INNER JOIN      #tmpkeys t ON t.invoice_id = pb.invoice_id
              WHERE           tch.is_deleted = 0
              UNION ALL
              --Hour card expenses with no timecard day
              SELECT          tch.timecard_header_id,
                              tcg.work_start_date AS Work_Start_Date,
                              COALESCE(tcg.tk2_val, tch_tk.tk2_val) AS tk2_val,
                              tcg.g_gross AS pay_amount,
                              tch.pay_sheet_id
              FROM            Capspay.Tc_Timecard_Header tch
              INNER JOIN      CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                               AND tcg.is_deleted = 0
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                      AND tch_tk.is_deleted = 0
              INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                     AND pb.is_deleted = 0
              INNER JOIN      #tmpkeys t ON t.invoice_id = pb.invoice_id
              WHERE           tch.is_deleted = 0
                              AND tcg.timecard_day_id IS NULL
              UNION ALL
              SELECT          tch.timecard_header_id,
                              tce.expense_date AS Work_Start_Date,
                              COALESCE(tce.tk2_val, tch_tk.tk2_val) AS tk2_val,
                              tce.expense_amount AS pay_amount,
                              tch.pay_sheet_id
              FROM            Capspay.Tc_Timecard_Header tch
              INNER JOIN      CapsPay.vw_tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                        AND tce.is_deleted = 0
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                      AND tch_tk.is_deleted = 0
              INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                     AND pb.is_deleted = 0
              INNER JOIN      #tmpkeys t ON t.invoice_id = pb.invoice_id
              WHERE           tch.is_deleted = 0
              --Other Pay
              UNION ALL
              SELECT          tch.timecard_header_id,
                              tco.other_pay_date AS Work_Start_Date,
                              COALESCE(tco.tk2_val, tch_tk.tk2_val) AS tk2_val,
                              tco.other_pay_total_gross AS pay_amount,
                              tch.pay_sheet_id
              FROM            Capspay.Tc_Timecard_Header tch
              INNER JOIN      CapsPay.vw_Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                          AND tco.is_deleted = 0
              LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                      AND tch_tk.is_deleted = 0
              INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                     AND pb.is_deleted = 0
              INNER JOIN      #tmpkeys t ON t.invoice_id = pb.invoice_id
              WHERE           tch.is_deleted = 0) AS a
			
      SELECT t1.invoicenum,
			 t1.idinvoicegroup,
             t1.tk2_val,
             SUM(pay_amount) AS pay_amount
      INTO   #invoice_shows
      FROM   (SELECT     inv.invoice_num AS invoiceNum,
						 inv.Invoice_Group_Id AS idinvoicegroup,
                         pcg.tk2_val,
                         ROUND(pcg.pay_amount, 2) AS pay_amount
              FROM       #tmpkeys
              INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys.invoice_id = inv.invoice_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project cp ON pb.project_id = cp.project_id
              INNER JOIN Capspay.Cl_Client cl ON cl.client_id = cp.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN #tmp_gross_lines1 pcg ON pcg.timecard_header_id = tch.timecard_header_id
              UNION ALL
              SELECT     inv.invoice_num AS invoiceNum,
						 inv.Invoice_Group_Id AS idinvoicegroup,
                         tcb.tk2_val,
                         ROUND(tcb.amount, 2) AS pay_amount
              FROM       #tmpkeys
              INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys.invoice_id = inv.invoice_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project cp ON pb.project_id = cp.project_id
              INNER JOIN Capspay.Cl_Client cl ON cl.client_id = cp.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Vw_Timecard_Billing tcb ON tcb.timecard_header_id = tch.timecard_header_id
                                                            AND tcb.is_deleted = 0
              UNION ALL
              SELECT     inv.invoice_num AS invoiceNum,
						 inv.Invoice_Group_Id AS idinvoicegroup,
                         tcf.tk2_val,
                         ROUND(tcf.fringe_amount, 2) AS pay_amount
              FROM       #tmpkeys
              INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys.invoice_id = inv.invoice_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                AND pb.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                           AND tch.is_deleted = 0
              INNER JOIN Capspay.Cl_Project cp ON pb.project_id = cp.project_id
              INNER JOIN Capspay.Cl_Client cl ON cl.client_id = cp.client_id
                                                 AND cl.is_deleted = 0
              INNER JOIN Capspay.Tc_Fringe tcf ON tcf.timecard_header_id = tch.timecard_header_id
                                                  AND tcf.is_deleted = 0
			  INNER JOIN CapsPay.Fr_Fringe_Line fline ON tcf.Fr_Fringe_line_Id = fline.fr_fringe_line_Id
														and fline.is_bill_to_client = 1
			  UNION ALL
			  SELECT	inv.invoice_num AS invoiceNum,
						inv.Invoice_Group_Id AS idinvoicegroup,
						pab.tk2_val,
						ROUND(pab.amount,2) AS pay_amount
			  FROM		#tmpkeys
			  INNER JOIN CapsPay.Pr_Invoice inv on #tmpkeys.invoice_id = inv.invoice_id
												and inv.is_deleted = 0
			  INNER JOIN CapsPay.Pa_Batch batch	on inv.invoice_id = batch.invoice_id
												and batch.is_deleted = 0
			  INNER JOIN CapsPay.Pa_Batch_Billing pab on batch.batch_id = pab.batch_id
														and pab.is_deleted = 0) t1
      GROUP  BY
        t1.invoicenum,
		t1.idinvoicegroup,
        t1.tk2_val

      SELECT     TOP(1) @V_Client_Id = ig.client_id,
                        @V_Parent_Client_Id = CASE WHEN ig.client_id = 10570 THEN 10570 ELSE cl.client_parent_id END
      FROM       #invoice_shows t1
      INNER JOIN Capspay.Pr_Invoice inv ON t1.invoicenum = inv.invoice_num
      INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
      INNER JOIN Capspay.Cl_Client cl ON cl.client_id = ig.client_id
      WHERE      cl.is_deleted = 0
                 AND ig.is_deleted = 0
      ORDER      BY
        cl.client_parent_id,
        cl.client_id

		DROP TABLE IF EXISTS  #zz_client_ids
      SELECT cl.client_id
      INTO   #zz_client_ids
      FROM   Capspay.Cl_Client cl
      WHERE  cl.is_deleted = 0
             AND (cl.client_id = @V_Client_Id
                   OR cl.client_parent_id = @V_Parent_Client_Id
                   OR cl.client_id = @V_Parent_Client_Id)
      
	   DROP TABLE IF EXISTS #tempresult
      SELECT     t1.invoicenum,
				 t1.idinvoicegroup,
                 t1.tk2_val,
                 cp.proj_name AS showName,
                 t1.pay_amount
	  INTO #tempresult
     FROM       #invoice_shows t1
      INNER JOIN Capspay.Cl_Project_Show cps ON cps.project_show_id = t1.tk2_val
      INNER JOIN Capspay.Cl_Project cp ON cp.project_id = cps.project_id
      INNER JOIN #zz_client_ids ON #zz_Client_Ids.client_id = cp.client_id
      WHERE      cp.is_deleted = 0
      ORDER      BY
        t1.tk2_val

		DECLARE @V_Is_Finalize BIT=0;
		 SELECT
				@V_Is_Finalize=ISNULL(ig.Is_Finalized,0) 
		 FROM CapsPay.Pr_Invoice_Group ig
		 WHERE ig.Invoice_Group_Id=@P_Invoice_Group_Id_From
		 AND @P_Is_Gtn=1
		 AND ig.Is_Deleted=0;

		 IF(@V_Is_Finalize=0 AND @P_Is_Gtn = 1)
		 BEGIN
		BEGIN TRY
        BEGIN TRANSACTION IGT_invoice_details_by_show_ids;
		INSERT INTO CapsPay.Invoice_Group_Totals
	  (
	      Invoice_Group_Id,
	      Report_Id,
	      SP_Name,
	      Invoice_Total,
	      Is_Deleted,
	      Created_On,
	      Created_By,
		  Sub_Report_Id
	  )
	  SELECT 
	  #tempresult.idinvoicegroup AS Invoice_Group_Id,
	  1011 AS Report_Id,
	  'CapsPay.rp_invoice_details_by_show_ids' AS SP_Name,
	  SUM(ISNULL(#tempresult.pay_amount,0)) AS Invoice_Total,
	  0 AS Is_Deleted,
	  GETDATE() AS Created_On,
	  @P_User_Id AS Created_By,
	  NULL AS Sub_Report_Id
	   FROM #tempresult
	   GROUP BY #tempresult.idinvoicegroup

	   COMMIT TRANSACTION IGT_invoice_details_by_show_ids;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION IGT_invoice_details_by_show_ids;
        THROW;
    END CATCH;
	END;

	   SELECT invoiceNum,
	   tk2_val,
	   showName,
	   pay_amount
	   FROM #tempresult

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      IF OBJECT_ID('tempdb..#tmp_gross_lines1') IS NOT NULL
        DROP TABLE #tmp_gross_lines1

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#invoice_shows') IS NOT NULL
        DROP TABLE #invoice_shows
  END

GO


