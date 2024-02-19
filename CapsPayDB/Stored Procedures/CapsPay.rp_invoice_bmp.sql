SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_invoice_bmp]  @P_Office                TINYINT,
                                           @P_Client_Id             VARCHAR(MAX),
                                           @P_Project_Id            VARCHAR(MAX),
                                           @P_Invoice_Group_Id_From BIGINT,
                                           @P_Invoice_Group_Id_To   BIGINT,
                                           @P_Invoice_Id_From       BIGINT,
                                           @P_Invoice_Id_To         BIGINT,
                                           @P_Batch_Id_From         BIGINT,
                                           @P_Batch_Id_To           BIGINT,
                                           @P_Invoice_Date_From     DATE,
                                           @P_Invoice_Date_To       DATE,
                                           @P_Work_Date_From        DATE,
                                           @P_Work_Date_To          DATE,
                                           @P_Invoice_State         SMALLINT,--  0 = sent to A/C; 1 = finalized only (default), but not sent to A/C; 2 = unfinalized; 3 = Any State 
                                           @P_Radio_Button          SMALLINT,-- show batch comments (0 = default)
                                           @P_Order_By              VARCHAR(50),
                                           @P_Eor_Id                TINYINT,
                                           @P_User_Id               INT,
										   @P_Is_Gtn				BIT 
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      --  variables
      DECLARE @V_Include_Comments VARCHAR(8000)
      DECLARE @Sql NVARCHAR(Max);

      IF isnull(@P_Eor_Id, 0) = 0 -- test/dev  
        BEGIN
            SET @P_Office = NULL
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Invoice_Group_Id_From = NULL
            SET @P_Invoice_Group_Id_To = NULL
            SET @P_Invoice_Id_From = NULL
            SET @P_Invoice_Id_To = NULL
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
                             FROM   Sys_Security_User
                             WHERE  user_id = 'manusd'
                                    AND is_deleted = 0)
        END

      IF @P_Invoice_State IS NULL
        SET @P_Invoice_State = 0 --  default to 'Sent to A/C'
      IF @P_Order_By IS NULL
        SET @P_Order_By = 'Invoice'

      SET @V_Include_Comments = isnull(@P_Radio_Button, 0)

      ----------------------------------------------------------------------------------------------------
      -- temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpkeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpkeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpTotals') IS NOT NULL
        DROP TABLE #tmptotals;

      IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL
        DROP TABLE #tmpresult;

      IF OBJECT_ID('tempdb..#tmpInvCr') IS NOT NULL
        DROP TABLE #tmpinvcr;

      IF OBJECT_ID('tempdb..#tmpInvCrAmt') IS NOT NULL
        DROP TABLE #tmpinvcramt;

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmpkeys
        (
           invoice_group_id BIGINT,
           invoice_id       BIGINT,
           client_id        BIGINT
        )

      CREATE INDEX Ix_tmpkeys_invoice_id
        ON #tmpkeys(invoice_id)

      CREATE INDEX Ix_tmpkeys_client_id
        ON #tmpkeys(client_id)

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

      --  --------------------------
      --  Grab the keys
      --  --------------------------
      INSERT #tmpkeys
      SELECT invoice_group_id,
             invoice_id,
             MAX(client_id) AS Client_Id
      FROM   (SELECT     inv_grp.invoice_group_id AS Invoice_Group_Id,
                         inv.invoice_id AS Invoice_Id,
                         cli.client_id AS Client_Id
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
                                                       AND sheet.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                  AND cli.is_deleted = 0
              INNER JOIN Capspay.Ax_Office office ON batch.office_id = office.office_id
                                                     AND office.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tched ON sheet.pay_sheet_id = tched.pay_sheet_id
                                                             AND tched.is_deleted = 0
              INNER JOIN CapsPay.tc_timecard_gross tcgross ON tched.timecard_header_id = tcgross.timecard_header_id
                                                              AND tcgross.is_deleted = 0
              WHERE      inv_grp.eor_id = @P_Eor_Id
                         AND (@P_Invoice_Group_Id_From IS NULL
                               OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                                   AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                         AND (@P_Invoice_Id_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_Id_From
                                   AND inv.invoice_num <= @P_Invoice_Id_To))
                         AND (@P_Batch_Id_From IS NULL
                               OR (batch.batch_id >= @P_Batch_Id_From
                                   AND batch.batch_id <= @P_Batch_Id_To))
                         AND (@P_Office IS NULL
                               OR (office.Office_Id = @P_Office))
                         AND (@P_Client_Id IS NULL
                               OR (cli.client_id IN (SELECT client_id
                                                     FROM   #tmp_client_id)))
                         AND (@P_Project_Id IS NULL
                               OR (Proj.project_id IN (SELECT project_id
                                                       FROM   #tmp_project_id)))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Work_Date_From IS NULL
                               OR (tcgross.work_start_date >= @P_Work_Date_From
                                   AND tcgross.work_start_date <= @P_Work_Date_To))
                         AND ((@P_Invoice_State = 0
                               AND inv_grp.is_sent_to_accounting = 1) -- sent to A/C 
                               OR (@P_Invoice_State = 1
                                   AND (inv_grp.is_sent_to_accounting = 0
                                        AND inv_grp.is_finalized = 1)) -- finalized only
                               OR (@P_Invoice_State = 2
                                   AND inv_grp.is_finalized = 0) -- unfinalized
                               OR (isnull(@P_Invoice_State, 3) = 3)-- don't care
                             )
                         AND inv_grp.is_deleted = 0
              UNION --  ignore Invoice State if a single Invoice Group, Invoice Number or Batch is specified (auto report or pre-check stage)
              SELECT     inv_grp.invoice_group_id AS Invoice_Id_group,
                         inv.invoice_id AS Invoice_Id,
                         cli.client_id AS Client_Id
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
                               AND @P_Invoice_Id_From IS NULL)
                               OR (@P_Invoice_Id_From = @P_Invoice_Id_To
                                   AND inv.invoice_num = @P_Invoice_Id_From)
                               OR (@P_Batch_Id_From = @P_Batch_Id_To
                                   AND batch.batch_id = @P_Batch_Id_From))
                         AND inv_grp.is_deleted = 0
              UNION --  no gross pay (e.g., fee only invoice)
              SELECT     inv_grp.invoice_group_id AS Invoice_Group_Id,
                         inv.invoice_id AS Invoice_Id,
                         cli.client_id AS Client_Id
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              --  capture all invoices/batches when a single invoice number/batch is supplied            
              INNER JOIN Capspay.Pr_Invoice inv2 ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                                    AND inv2.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch2 ON inv2.invoice_id = inv2.invoice_id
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
                         AND (@P_Invoice_Id_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_Id_From
                                   AND inv.invoice_num <= @P_Invoice_Id_To))
                         AND (@P_Batch_Id_From IS NULL
                               OR (batch.batch_id >= @P_Batch_Id_From
                                   AND batch.batch_id <= @P_Batch_Id_To))
                         AND (@P_Office IS NULL
                               OR (office.Office_Id = @P_Office))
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
                               OR (isnull(@P_Invoice_State, 3) = 3)-- don't care
                             )
                         AND inv_grp.is_deleted = 0) k
    GROUP BY k.Invoice_Group_Id, k.Invoice_Id

      SELECT *
      INTO   #tmp_gross_lines
      FROM   (SELECT     #tmpkeys.invoice_id,
                         iif(eor.employee_type_id = 2, 1, 0) AS is_corp,
                         payType.is_holiday,
                         payType.is_vacation,
                         payType.is_taxable,
                         tcgross.pay_type_id,
                         ROUND(SUM(tcgross.g_gross), 2) pay_amount,
                         tcgross.work_start_date,
                         tcgross.work_end_date,
                         tcgross.timecard_header_id,
                         tcgross.work_state,
                         tcgross.is_misc
              FROM       #tmpkeys
              INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys.invoice_id = inv.invoice_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                             AND inv_grp.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                             AND tched.is_deleted = 0
              INNER JOIN CapsPay.vw_tc_timecard_gross tcgross ON tched.timecard_header_id = tcgross.timecard_header_id
                                                              AND tcgross.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee eor ON tched.eor_employee_id = eor.eor_employee_id
                                                        AND eor.is_deleted = 0
              INNER JOIN Capspay.Pr_Pay_Type payType ON tcgross.pay_type_id = payType.pay_type_id AND payType.Is_Deleted = 0
              GROUP      BY
                #tmpkeys.invoice_id,
                iif(eor.employee_type_id = 2, 1, 0),
                payType.is_holiday,
                payType.is_vacation,
                payType.is_taxable,
                tcgross.pay_type_id,
                tcgross.work_start_date,
                tcgross.work_end_date,
                tcgross.timecard_header_id,
                tcgross.work_state,
                tcgross.is_misc
              UNION ALL
              SELECT     #tmpkeys.invoice_id,
                         iif(eor.employee_type_id = 2, 1, 0) AS is_corp,
                         tce.is_holiday,
                         tce.is_vacation,
                         tce.is_taxable,
                         tce.pay_type_id,
                         ROUND(SUM(tce.expense_amount), 2) pay_amount,
                         tce.expense_date AS work_start_date,
                         tce.expense_date AS work_end_date,
                         tched.timecard_header_id,
                         loc.loc_state AS work_state,
                         tce.is_misc
              FROM       #tmpkeys
              INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys.invoice_id = inv.invoice_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                             AND inv_grp.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                             AND tched.is_deleted = 0
              INNER JOIN CapsPay.vw_tc_expense tce ON tched.timecard_header_id = tce.timecard_header_id
                                                   AND tce.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee eor ON tched.eor_employee_id = eor.eor_employee_id
                                                        AND eor.is_deleted = 0
              INNER JOIN Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = isnull(tce.project_location_id, tched.project_location_id)
                                                                 AND proj_loc.is_deleted = 0
              INNER JOIN Capspay.Su_Location loc ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tched.location_id)
                                                    AND loc.is_deleted = 0
              GROUP      BY
                #tmpkeys.invoice_id,
                iif(eor.employee_type_id = 2, 1, 0),
                tce.is_holiday,
                tce.is_vacation,
                tce.is_taxable,
                tce.pay_type_id,
                tce.expense_date,
                tched.timecard_header_id,
                loc.loc_state,
                tce.is_misc
              UNION ALL
              SELECT     #tmpkeys.invoice_id,
                         iif(eor.employee_type_id = 2, 1, 0) AS is_corp,
                         tco.is_holiday,
                         tco.is_vacation,
                         tco.is_taxable,
                         tco.pay_type_id,
                         ROUND(SUM(tco.other_pay_total_gross), 2) pay_amount,
                         tco.other_pay_date AS work_start_date,
                         tco.other_pay_date AS work_end_date,
                         tched.timecard_header_id,
                         loc.loc_state AS work_state,
                         tco.is_misc
              FROM       #tmpkeys
              INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys.invoice_id = inv.invoice_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                             AND inv_grp.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                             AND tched.is_deleted = 0
              INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON tched.timecard_header_id = tco.timecard_header_id
                                                     AND tco.is_deleted = 0
              INNER JOIN Capspay.Eo_Eor_Employee eor ON tched.eor_employee_id = eor.eor_employee_id
                                                        AND eor.is_deleted = 0
              INNER JOIN Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tched.project_location_id
                                                                 AND proj_loc.is_deleted = 0
              INNER JOIN Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                    AND loc.is_deleted = 0
              GROUP      BY
                #tmpkeys.invoice_id,
                iif(eor.employee_type_id = 2, 1, 0),
                tco.is_holiday,
                tco.is_vacation,
                tco.is_taxable,
                tco.pay_type_id,
                tco.other_pay_date,
                tched.timecard_header_id,
                loc.loc_state,
                tco.is_misc) AS a

      CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
        ON #tmp_gross_lines(timecard_header_id)

      --  --------------------------
      --  invoice totals
      --  --------------------------
      --  total billed
      SELECT invoice_id,
             CAST(0 AS DECIMAL(18, 2)) AS total_billed,
             CAST(0 AS DECIMAL(18, 2)) AS vacation_paid,
             CAST(0 AS DECIMAL(18, 2)) AS holiday_accrued
      INTO   #tmptotals
      FROM   #tmpkeys
      GROUP  BY
        invoice_id

      --  --------------------------
      --  final resultset
      --  --------------------------
      SELECT     isnull(office_inv.is_virtual_office, 0) AS is_virtual_office,
                 office_inv.process_center_name AS Process_Center_Name,
                 isnull(office_inv.addr_line_1, '') AS Addr_Line_1,
                 isnull(office_inv.addr_line_2, '') AS Addr_Line_2,
                 isnull(office_inv.addr_city, '') AS Addr_City,
                 isnull(office_inv.addr_state, '') AS Addr_State,
                 isnull(office_inv.addr_zip, '') AS Addr_Zip,
                 isnull(office_inv.addr_country, '') AS Addr_Country,
                 isnull(office_inv.phone, '') AS phone,
                 isnull(office_inv.fax, '') AS fax,
                 '' AS email,
                 isnull(office_remit.process_center_name, '') AS remit_Process_Center_Name,
                 isnull(office_remit.addr_line_1, '') AS remit_Addr_Line_1,
                 isnull(office_remit.addr_line_2, '') AS remit_Addr_Line_2,
                 isnull(office_remit.addr_city, '') AS remit_Addr_City,
                 isnull(office_remit.addr_state, '') AS remit_Addr_State,
                 isnull(office_remit.addr_zip, '') AS remit_Addr_Zip,
                 isnull(office_remit.addr_country, '') AS remit_Country,
                 isnull(office_remit.phone, '') AS remit_phone,
                 isnull(office_remit.fax, '') AS remit_fax,
                 '' AS remit_email,
                 cli.client_id AS idclient,
                 cli.am_customer_num AS am_customer_num,
                 CASE
                   WHEN isnull(clAddr.production_company, '') != '' THEN
                     clAddr.production_company
                   ELSE
                     cli.client_name
                 END AS Client_Name,
                 hg.contract_type AS client_type,
                 COALESCE(pjAddr.addr_line_1, clAddr.addr_line_1, '') AS billTo_Addr_Line_1,
                 COALESCE(pjAddr.addr_line_2, clAddr.addr_line_2, '') AS billTo_Addr_Line_2,
                 COALESCE(pjAddr.city, clAddr.city, '') AS billTo_Addr_City,
                 COALESCE(pjAddr.state, clAddr.state, '') AS billTo_Addr_State,
                 COALESCE(pjAddr.zip, clAddr.zip, '') AS billTo_Addr_Zip,
                 COALESCE(pjAddr.country, clAddr.country, '') AS billTo_Addr_Country,
                 CASE
                   WHEN pjAddr.contact_first_name IS NOT NULL THEN
                     concat(isnull(concat(pjAddr.contact_first_name, ' '), ''), isnull(pjAddr.contact_last_name, ''))
                   ELSE
                     concat(isnull(concat(clAddr.contact_first_name, ' '), ''), isnull(clAddr.contact_last_name, ''))
                 END AS billTo_contact,
                 REPLACE((STUFF((SELECT DISTINCT
                                        concat(',', proj3.proj_name)
                                 FROM   Capspay.Cl_Project proj3
                                 WHERE  MAX(batch.project_id) = proj3.project_id AND proj3.Is_Deleted =0
                                 ORDER  BY
                                  concat(',', proj3.proj_name)
                                 FOR Xml Path ('')), 1, 1, '')), '&amp;', '&') AS Proj_Name,
                 STUFF((SELECT DISTINCT
                               concat(',', proj3.job_number)
                        FROM   Capspay.Cl_Project proj3
                        WHERE  MAX(batch.project_id) = proj3.project_id AND proj3.Is_Deleted =0
                        ORDER  BY
                         concat(',', proj3.job_number)
                        FOR Xml Path ('')), 1, 1, '') AS job_number,
                 STUFF((SELECT DISTINCT
                               concat(',', batch1.batch_id)
                        FROM   Capspay.Pa_Batch batch1
                        WHERE  inv.invoice_id = batch1.invoice_id AND batch1.Is_Deleted =0
                               AND MAX(CAST(batch.is_deleted AS TINYINT)) = 0
                        ORDER  BY
                         concat(',', batch1.batch_id)
                        FOR Xml Path ('')), 1, 1, '') AS batches,
                 inv_grp.invoice_group_id AS idinvoice_group,
                 inv_grp.pay_date AS pay_date,
                 inv.invoice_id AS idinvoice,
                 inv.invoice_num AS invoice_num,
                 CASE
                   WHEN isnull(inv_grp.is_finalized, 0) = 1 THEN
                     'Invoice'
                   ELSE
                     'Pre-Invoice'
                 END AS invoice_title,
                 dates.min_work_date AS min_work_date,
                 dates.max_work_date AS max_work_date,
                 isnull(gross.taxable_gross, 0) AS taxable_gross,
                 isnull(gross.taxable_vacation, 0) AS taxable_vacation,
                 isnull(gross.taxable_holiday, 0) AS taxable_holiday,
                 isnull(gross.corporate_gross, 0) AS corporate_gross,
                 isnull(gross.corporate_vacation, 0) AS corporate_vacation,
                 isnull(gross.corporate_holiday, 0) AS corporate_holiday,
                 isnull(gross.total_gross, 0) AS total_gross,
                 SUM(#tmptotals.total_billed) AS total_billed,
                 SUM(#tmptotals.vacation_paid) AS vacation_paid,
                 SUM(#tmptotals.holiday_accrued) AS holiday_accrued,
                 concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, '')) AS UserName,
                 inv.invoice_num AS aggregate_by,
                 CASE
                   WHEN eor.logo_path IS NULL
                         OR eor.logo_path = '' THEN
                     ''
                   ELSE
                     eor.logo_path
                 END AS logo_path,
                 CASE
					WHEN eor.Eor_Id = 1 AND (office_inv.process_center_name = 'NEW YORK' OR office_inv.process_center_name = 'LA OFFICE') THEN
						'NEW C.A.P.S., LLC'
					ELSE
						eor.corp_name
                 END AS eor_name,
                 invMsg.inv_comment AS COMMENT
      INTO       #tmpresult
      FROM       #tmpkeys
      INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN #tmptotals ON #tmpkeys.invoice_id = #tmptotals.invoice_id
      INNER JOIN Capspay.Cl_Client cli ON #tmpkeys.client_id = cli.client_id
                                          AND cli.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cli.client_id = clAddr.client_id
                                                             AND clAddr.addr_type = 'P'
                                                             AND clAddr.is_deleted = 0
      INNER JOIN Capspay.Cl_Project pj ON pj.project_id = inv_grp.project_id
                                          AND pj.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact pjAddr ON pj.client_billing_contact_id = pjAddr.client_billing_contact_id AND pjAddr.Is_Deleted = 0
      LEFT JOIN  (SELECT invoice_id AS Invoice_Id,
                         MIN(min_work_date) AS min_work_date,
                         MAX(max_work_date) AS max_work_date
                  FROM   (SELECT     inv1.invoice_id,
                                     MIN(tcGross.work_start_date) AS min_work_date,
                                     MAX(tcGross.work_end_date) AS max_work_date
                          FROM       #tmpkeys
                          INNER JOIN Capspay.Pr_Invoice inv1 ON #tmpkeys.invoice_id = inv1.invoice_id
                                                                AND inv1.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv1.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv1.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                                         AND tched.is_deleted = 0
                          INNER JOIN CapsPay.tc_timecard_gross tcgross ON tched.timecard_header_id = tcgross.timecard_header_id
                                                                          AND tcgross.is_deleted = 0
                          GROUP      BY
                            inv1.invoice_id
                          UNION
                          SELECT     inv1.invoice_id,
                                     tce.expense_date AS min_work_date,
                                     tce.expense_date AS max_work_date
                          FROM       #tmpkeys
                          INNER JOIN Capspay.Pr_Invoice inv1 ON #tmpkeys.invoice_id = inv1.invoice_id
                                                                AND inv1.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv1.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv1.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                                         AND tched.is_deleted = 0
                          INNER JOIN CapsPay.tc_expense tce ON tched.timecard_header_id = tce.timecard_header_id
                                                               AND tce.is_deleted = 0
                          UNION
                          SELECT     inv1.invoice_id,
                                     tco.other_pay_date AS min_work_date,
                                     tco.other_pay_date AS max_work_date
                          FROM       #tmpkeys
                          INNER JOIN Capspay.Pr_Invoice inv1 ON #tmpkeys.invoice_id = inv1.invoice_id
                                                                AND inv1.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv1.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv1.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                                         AND tched.is_deleted = 0
                          INNER JOIN CapsPay.Tc_Other_Pay tco ON tched.timecard_header_id = tco.timecard_header_id
                                                                 AND tco.is_deleted = 0)zz
                  GROUP  BY
                   invoice_id) dates ON inv.invoice_id = dates.invoice_id
      LEFT JOIN  (SELECT invoice_id,
                         MIN(zz.work_start_date) AS min_work_date,
                         MAX(zz.work_end_date) AS max_work_date,
                         SUM(CASE
                               WHEN isnull(is_corp, 0) = 0
                                    AND NOT(isnull(is_holiday, 0) = 1
                                             OR isnull(is_vacation, 0) = 1) THEN
                                 isnull(pay_amount, 0)
                               ELSE
                                 0
                             END) AS taxable_gross,
                         SUM(CASE
                               WHEN isnull(is_corp, 0) = 0
                                    AND isnull(is_vacation, 0) = 1 THEN
                                 isnull(pay_amount, 0)
                               ELSE
                                 0
                             END) AS taxable_vacation,
                         SUM(CASE
                               WHEN isnull(is_corp, 0) = 0
                                    AND isnull(is_holiday, 0) = 1 THEN
                                 isnull(pay_amount, 0)
                               ELSE
                                 0
                             END) AS taxable_holiday,
                         SUM(CASE
                               WHEN isnull(is_corp, 0) = 1
                                    AND NOT(isnull(is_holiday, 0) = 1
                                             OR isnull(is_vacation, 0) = 1) THEN
                                 isnull(pay_amount, 0)
                               ELSE
                                 0
                             END) AS corporate_gross,
                         SUM(CASE
                               WHEN isnull(is_corp, 0) = 1
                                    AND isnull(is_vacation, 0) = 1 THEN
                                 isnull(pay_amount, 0)
                               ELSE
                                 0
                             END) AS corporate_vacation,
                         SUM(CASE
                               WHEN isnull(is_corp, 0) = 1
                                    AND isnull(is_holiday, 0) = 1 THEN
                                 isnull(pay_amount, 0)
                               ELSE
                                 0
                             END) AS corporate_holiday,
                         SUM(isnull(pay_amount, 0)) AS total_gross
                  FROM   #tmp_gross_lines zz
                  WHERE  zz.is_misc = 0
                         AND zz.is_taxable = 1
                  GROUP  BY
                   invoice_id) gross ON inv.invoice_id = gross.invoice_id
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Hg_Contract_Type hg ON proj.contract_type_id = hg.contract_type_id AND hg.Is_Deleted = 0
      INNER JOIN Capspay.Ax_Office office_remit ON batch.office_id = office_remit.office_id
                                                   AND office_remit.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office_inv ON COALESCE(inv_grp.Invoice_Office_Id, batch.office_id, inv_grp.office_id) = office_inv.office_id
                                                 AND office_inv.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
                                       AND eor.is_deleted = 0
      LEFT JOIN  (SELECT     #tmpkeys.invoice_id,
                             REPLACE(STUFF((SELECT DISTINCT
                                                   concat(';', MAX(s.comment))
                                            FROM   Capspay.Su_Text s1
                                            WHERE s1.Is_Deleted =0 AND MAX(b.batch_id) = s1.parent_key
                                            FOR Xml Path ('')), 1, 1, ''), '&amp;', '&') AS inv_comment
                  FROM       #tmpkeys
                  INNER JOIN Capspay.Pa_Batch b ON #tmpkeys.invoice_id = b.invoice_id
                                                   AND b.is_deleted = 0
                  INNER JOIN Capspay.Su_Text s ON b.batch_id = s.parent_key
                                                  AND s.parent_table IN('VABN', 'BAT')
                                                  AND (s.is_show_on_invoice = 1
                                                        OR @V_Include_Comments = 1)
                                                  AND s.is_deleted = 0
                  GROUP      BY
                   #tmpkeys.invoice_id) invMsg ON #tmpkeys.invoice_id = invMsg.invoice_id
      INNER JOIN Capspay.Sys_Security_User usr ON usr.security_user_id = @P_User_Id
      GROUP      BY
        isnull(office_inv.is_virtual_office, 0),
        office_inv.process_center_name,
        isnull(office_inv.addr_line_1, ''),
        isnull(office_inv.addr_line_2, ''),
        isnull(office_inv.addr_city, ''),
        isnull(office_inv.addr_state, ''),
        isnull(office_inv.addr_zip, ''),
        isnull(office_inv.addr_country, ''),
        isnull(office_inv.phone, ''),
        isnull(office_inv.fax, ''),
        isnull(office_remit.process_center_name, ''),
        isnull(office_remit.addr_line_1, ''),
        isnull(office_remit.addr_line_2, ''),
        isnull(office_remit.addr_city, ''),
        isnull(office_remit.addr_state, ''),
        isnull(office_remit.addr_zip, ''),
        isnull(office_remit.addr_country, ''),
        isnull(office_remit.phone, ''),
        isnull(office_remit.fax, ''),
        cli.client_id,
        cli.am_customer_num,
        CASE
          WHEN isnull(clAddr.production_company, '') != '' THEN
            clAddr.production_company
          ELSE
            cli.client_name
        END,
        hg.contract_type,
        COALESCE(pjAddr.addr_line_1, clAddr.addr_line_1, ''),
        COALESCE(pjAddr.addr_line_2, clAddr.addr_line_2, ''),
        COALESCE(pjAddr.city, clAddr.city, ''),
        COALESCE(pjAddr.state, clAddr.state, ''),
        COALESCE(pjAddr.zip, clAddr.zip, ''),
        COALESCE(pjAddr.country, clAddr.country, ''),
        CASE
          WHEN pjAddr.contact_first_name IS NOT NULL THEN
            concat(isnull(concat(pjAddr.contact_first_name, ' '), ''), isnull(pjAddr.contact_last_name, ''))
          ELSE
            concat(isnull(concat(clAddr.contact_first_name, ' '), ''), isnull(clAddr.contact_last_name, ''))
        END,
        inv_grp.invoice_group_id,
        inv_grp.pay_date,
        inv.invoice_id,
        inv.invoice_num,
        CASE
          WHEN isnull(inv_grp.is_finalized, 0) = 1 THEN
            'Invoice'
          ELSE
            'Pre-Invoice'
        END,
        dates.min_work_date,
        dates.max_work_date,
        isnull(gross.taxable_gross, 0),
        isnull(gross.taxable_vacation, 0),
        isnull(gross.taxable_holiday, 0),
        isnull(gross.corporate_gross, 0),
        isnull(gross.corporate_vacation, 0),
        isnull(gross.corporate_holiday, 0),
        isnull(gross.total_gross, 0),
        concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, '')),
        inv.invoice_num,
        CASE
          WHEN eor.logo_path IS NULL
                OR eor.logo_path = '' THEN
            ''
          ELSE
            eor.logo_path
        END,
        CASE
		  WHEN eor.Eor_Id = 1 AND (office_inv.process_center_name = 'NEW YORK' OR office_inv.process_center_name = 'LA OFFICE') THEN
			'NEW C.A.P.S., LLC'
		  ELSE
			eor.corp_name
        END,
        invMsg.inv_comment
      ORDER      BY
        CASE
          WHEN @P_Order_By = 'Invoice' THEN
            inv.invoice_num
        END

      CREATE TABLE #tmpinvcr
        (
           invoice_id       BIGINT,
           item_description VARCHAR(50),
           sort_order       BIGINT,
           amount           DECIMAL(18, 2),
		   is_adjustment	bit
        )

      INSERT #tmpinvcr
      SELECT     batch.invoice_id,
                 CAST(isnull(dedType.description, '') AS CHAR(50)) AS item_description,
                 billing.deduction_type_id AS sort_order,
                 SUM(isnull(billing.amount, 0)) AS amount,
				 0
      FROM       Capspay.Pa_Batch batch
      INNER JOIN #tmpresult ON batch.invoice_id = #tmpresult.idinvoice
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON batch.batch_id = tcHeader.batch_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Deduction billing ON tcHeader.timecard_header_id = billing.timecard_header_id
                                                                  AND billing.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Type dedType ON billing.deduction_type_id = dedType.deduction_type_id AND dedType.Is_Deleted =0
      -- *D            AND billing.Deleted = 0
      WHERE      batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        CAST(isnull(dedType.description, '') AS CHAR(50)),
        billing.deduction_type_id

      --  Earnings: Misc
      INSERT #tmpinvcr
             (invoice_id,
              item_description,
              sort_order,
              amount,
			  is_adjustment)
      SELECT     batch.invoice_id,
                 payType.description AS item_description,
                 MAX(payType.sort_order),
                 SUM(isnull(pcGross.pay_amount, 0)) AS amount,
				 0
      FROM       Capspay.Pa_Batch batch
      INNER JOIN #tmpresult ON batch.invoice_id = #tmpresult.idinvoice
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON batch.batch_id = tcHeader.batch_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN #tmp_gross_lines pcGross ON tcHeader.timecard_header_id = pcGross.timecard_header_id
      INNER JOIN Capspay.Pr_Pay_Type payType ON pcGross.pay_type_id = payType.pay_type_id AND payType.Is_Deleted = 0
      INNER JOIN Capspay.Vw_Gross_Pay ON payType.pay_type_id = Vw_Gross_Pay.pay_type_id
      WHERE      Vw_Gross_Pay.is_taxable_pay_inv = 0
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        payType.description,
        pcGross.work_state

		UPDATE inv
		SET is_adjustment=1
		FROM #tmpinvcr inv
		JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.invoice_id AND pb.Is_Deleted=0
		WHERE pb.Batch_Type='Adjustment'

      SELECT     #tmpinvcr.invoice_id,
                 SUM(CASE
                       WHEN isnull(amount, 0) > 0 THEN
                         amount
                       ELSE
                         0
                     END) AS amount
      INTO       #tmpinvcramt
      FROM       #tmpinvcr	  
      WHERE      amount != 0 AND is_adjustment=0
GROUP      BY
        #tmpinvcr.invoice_id

		DECLARE @ig_totals_sp_call BIT=0;
	   IF OBJECT_ID('tempdb..#getInvoiceGroupTotalsByReport') IS NOT NULL
	  BEGIN

	  SELECT @ig_totals_sp_call=1
	  WHERE EXISTS(SELECT 1 FROM #getInvoiceGroupTotalsByReport WHERE gatherTotals=1);

	  END;

        
		IF(@ig_totals_sp_call=1 AND @P_Is_Gtn = 1)
		Begin
		SELECT 
		#tmpresult.idinvoice_group AS Invoice_Group_Id,
		995 AS Report_Id,
		'CapsPay.rp_invoice_bmp' as SP_Name,
		(ISNULL(#tmpresult.taxable_gross,0)+ISNULL(#tmpresult.taxable_vacation,0)+ISNULL(#tmpresult.taxable_holiday,0)
		+ISNULL(#tmpresult.corporate_gross,0)+ISNULL(#tmpresult.corporate_vacation,0)+ISNULL(#tmpresult.corporate_holiday,0)
		+ISNULL(#tmpinvcramt.amount,0)) AS Invoice_Total,
		1 AS Sub_Report_Id
		 FROM #tmpresult 
		 LEFT JOIN #tmpinvcramt ON #tmpresult.idinvoice = #tmpinvcramt.invoice_id
		 END;
		 ELSE
         BEGIN

      SELECT    *
      FROM      #tmpresult
      LEFT JOIN #tmpinvcramt ON #tmpresult.idinvoice = #tmpinvcramt.invoice_id
      ORDER     BY
        CASE
          WHEN @P_Order_By = 'Invoice' THEN
            #tmpresult.aggregate_by
        END

	END;

      ----------------------------------------------------------------------------------------------------
      -- Drop temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpkeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpkeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpTotals') IS NOT NULL
        DROP TABLE #tmptotals;
  ----------------------------------------------------------------------------------------------------        
  END