SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_invoice_bmp] @P_Office            VARCHAR(50),
                                        @P_Client_Id       VARCHAR(max),
                                        @P_Project_Id       VARCHAR(max),
                                        @Pinvoicegroup_From VARCHAR(50),
                                        @Pinvoicegroup_To   VARCHAR(50),
                                        @Pinvoice_From      VARCHAR(50),
                                        @Pinvoice_To        VARCHAR(50),
                                        @Pbatch_From        BIGINT,
                                        @Pbatch_To          BIGINT,
                                        @Pinvoicedate_From  DATETIME,
                                        @Pinvoicedate_To    DATETIME,
                                        @Pworkdate_From     DATETIME,
                                        @Pworkdate_To       DATETIME,
                                        @Pinvoicestate      SMALLINT,--  0 = sent to A/C; 1 = finalized only (default), but not sent to A/C; 2 = unfinalized; 3 = Any State 
                                        @Pradiobutton       SMALLINT,-- show batch comments (0 = default)
                                        @Porderby           VARCHAR(50),
                                        @Peor               BIGINT,
                                        @Puserid            BIGINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Swgv_Includecomments VARCHAR(8000)
	  DECLARE @Sql NVARCHAR(Max);

      IF isnull(@Peor, 0) = 0 -- test/dev  
        BEGIN
            SET @P_Office = NULL
            SET @P_Client_Id = NULL
            SET @P_Project_Id  = NULL
            SET @Pinvoicegroup_From = NULL
            SET @Pinvoicegroup_To = NULL
            SET @Pinvoice_From = NULL
            SET @Pinvoice_To = NULL
            SET @Pbatch_From = '56415'
            SET @Pbatch_To = '56415'
            SET @Pinvoicedate_From = NULL
            SET @Pinvoicedate_To = NULL
            SET @Pworkdate_From = NULL
            SET @Pworkdate_To = NULL
            SET @Pinvoicestate = NULL --  0 = sent to A/C; 1 = finalized only, but not sent to A/C; 2 = unfinalized; 3 = don't care (default)
            SET @Porderby = NULL
            SET @Peor = 1
            SET @Puserid =(SELECT security_user_id
                           FROM   Sys_Security_User
                           WHERE  user_id = 'manusd'
                                  AND is_deleted = 0)
        END

      IF @Pinvoicestate IS NULL
        SET @Pinvoicestate = 0 --  default to 'Sent to A/C'
      IF @Porderby IS NULL
        SET @Porderby = 'Invoice'

      SET @Swgv_Includecomments = isnull(@Pradiobutton, 0)

      ----------------------------------------------------------------------------------------------------
      -- temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpkeys2;

      IF OBJECT_ID('tempdb..#tmpKeys3') IS NOT NULL
        DROP TABLE #tmpkeys3;

      IF OBJECT_ID('tempdb..#tmpTotals') IS NOT NULL
        DROP TABLE #tmptotals;

	  IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL
        DROP TABLE #tmpResult;

      IF OBJECT_ID('tempdb..#tmpInvCr') IS NOT NULL
        DROP TABLE #tmpInvCr;

      IF OBJECT_ID('tempdb..#tmpInvCrAmt') IS NOT NULL
        DROP TABLE #tmpInvCrAmt;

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
             client_id AS Client_Id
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
                                                       AND inv_grp.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                  AND cli.is_deleted = 0
              INNER JOIN Capspay.Ax_Office office ON batch.office_id = office.office_id
                                                     AND office.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tched ON sheet.pay_sheet_id = tched.pay_sheet_id
                                                             AND tched.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Gross tcgross ON tched.timecard_header_id = tcgross.timecard_header_id
                                                              AND tcgross.is_deleted = 0
              WHERE      inv_grp.eor_id = @Peor
                         AND (@Pinvoicegroup_From IS NULL
                               OR (inv_grp.invoice_group_id >= @Pinvoicegroup_From
                                   AND inv_grp.invoice_group_id <= @Pinvoicegroup_To))
                         AND (@Pinvoice_From IS NULL
                               OR (inv.invoice_num >= @Pinvoice_From
                                   AND inv.invoice_num <= @Pinvoice_To))
                         AND (@Pbatch_From IS NULL
                               OR (batch.batch_id >= @Pbatch_From
                                   AND batch.batch_id <= @Pbatch_To))
                         AND (@P_Office IS NULL
                               OR (office.process_center_name = @P_Office))
                         AND (@P_Client_Id IS NULL
                               OR (cli.Client_Id IN  (SELECT *
                                                       FROM   #tmp_client_id)))
                         AND (@P_Project_Id  IS NULL
                               OR (Proj.project_id IN (SELECT *
                                                          FROM   #tmp_project_id)))
                         AND (@Pinvoicedate_From IS NULL
                               OR (inv_grp.pay_date >= @Pinvoicedate_From
                                   AND inv_grp.pay_date <= @Pinvoicedate_To))
                         AND (@Pworkdate_From IS NULL
                               OR (tcgross.work_start_date >= @Pworkdate_From
                                   AND tcgross.work_start_date <= @Pworkdate_To))
                         AND ((@Pinvoicestate = 0
                               AND inv_grp.is_sent_to_accounting = 1) -- sent to A/C 
                               OR (@Pinvoicestate = 1
                                   AND (inv_grp.is_sent_to_accounting = 0
                                        AND inv_grp.is_finalized = 1)) -- finalized only
                               OR (@Pinvoicestate = 2
                                   AND inv_grp.is_finalized = 0) -- unfinalized
                               OR (isnull(@Pinvoicestate, 3) = 3)-- don't care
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
              WHERE      inv_grp.eor_id = @Peor
                         AND ((@Pinvoicegroup_From = @Pinvoicegroup_To
                               AND inv_grp.invoice_group_id = @Pinvoicegroup_From
                               AND @Pinvoice_From IS NULL)
                               OR (@Pinvoice_From = @Pinvoice_To
                                   AND inv.invoice_num = @Pinvoice_From)
                               OR (@Pbatch_From = @Pbatch_To
                                   AND batch.batch_id = @Pbatch_From))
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
              WHERE      inv_grp.eor_id = @Peor
                         AND (@Pinvoicegroup_From IS NULL
                               OR (inv_grp.invoice_group_id >= @Pinvoicegroup_From
                                   AND inv_grp.invoice_group_id <= @Pinvoicegroup_To))
                         AND (@Pinvoice_From IS NULL
                               OR (inv.invoice_num >= @Pinvoice_From
                                   AND inv.invoice_num <= @Pinvoice_To))
                         AND (@Pbatch_From IS NULL
                               OR (batch.batch_id >= @Pbatch_From
                                   AND batch.batch_id <= @Pbatch_To))
                         AND (@P_Office IS NULL
                               OR (office.process_center_name = @P_Office))
                         AND (@P_Client_Id IS NULL
                               OR (cli.Client_Id IN  (SELECT *
                                                       FROM   #tmp_client_id)))
                         AND (@P_Project_Id  IS NULL
                               OR (Proj.project_id IN (SELECT *
                                                          FROM   #tmp_project_id)))
                         AND (@Pinvoicedate_From IS NULL
                               OR (inv_grp.pay_date >= @Pinvoicedate_From
                                   AND inv_grp.pay_date <= @Pinvoicedate_To))
                         AND ((@Pinvoicestate = 0
                               AND inv_grp.is_sent_to_accounting = 1) -- sent to A/C 
                               OR (@Pinvoicestate = 1
                                   AND (inv_grp.is_sent_to_accounting = 0
                                        AND inv_grp.is_finalized = 1)) -- finalized only
                               OR (@Pinvoicestate = 2
                                   AND inv_grp.is_finalized = 0) -- unfinalized
                               OR (isnull(@Pinvoicestate, 3) = 3)-- don't care
                             )
                         AND inv_grp.is_deleted = 0) k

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
      SELECT TOP 0 *
      INTO   #tmpkeys2
      FROM   #tmpkeys

      INSERT #tmpkeys2
      SELECT *
      FROM   #tmpkeys

      SELECT TOP 0 *
      INTO   #tmpkeys3
      FROM   #tmpkeys

      INSERT #tmpkeys3
      SELECT *
      FROM   #tmpkeys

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
                                 WHERE  MAX(batch.project_id) = proj3.project_id
								 ORDER  BY
                                 concat(',', proj3.Proj_Name)
                                 FOR Xml Path ('')), 1, 1, '')), '&amp;', '&') AS Proj_Name,
                 STUFF((SELECT DISTINCT
                               concat(',', proj3.job_number)
                        FROM   Capspay.Cl_Project proj3
                        WHERE  MAX(batch.project_id) = proj3.project_id
					    ORDER  BY
                        concat(',', proj3.job_number)
                        FOR Xml Path ('')), 1, 1, '') AS job_number,
                 STUFF((SELECT DISTINCT
                               concat(',', batch1.batch_id)
                        FROM   Capspay.Pa_Batch batch1
                        WHERE  inv.invoice_id = batch1.invoice_id
                               AND MAX(CAST(batch.is_deleted AS TINYINT)) = 0
						ORDER  BY
                        concat(',', batch1.idBatch)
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
                 eor.corp_name AS eor_name,
                 invMsg.inv_comment AS COMMENT
	  INTO		 #tmpResult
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
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact pjAddr ON pj.client_billing_contact_id = pjAddr.client_billing_contact_id
      LEFT JOIN  (SELECT invoice_id AS Invoice_Id,
                         MIN(min_work_date) AS min_work_date,
                         MAX(max_work_date) AS max_work_date
                  FROM   (SELECT     inv1.invoice_id,
                                     MIN(tcGross.work_start_date) AS min_work_date,
                                     MAX(tcGross.work_end_date) AS max_work_date
                          FROM       #tmpkeys3
                          INNER JOIN Capspay.Pr_Invoice inv1 ON #tmpkeys3.invoice_id = inv1.invoice_id
                                                                AND inv1.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv1.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv1.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                                         AND tched.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Gross tcgross ON tched.timecard_header_id = tcgross.timecard_header_id
                                                                          AND tcgross.is_deleted = 0
                          GROUP      BY
                            inv1.invoice_id
                          UNION
                          SELECT     inv1.invoice_id,
                                     tce.expense_date AS min_work_date,
                                     tce.expense_date AS max_work_date
                          FROM       #tmpkeys3
                          INNER JOIN Capspay.Pr_Invoice inv1 ON #tmpkeys3.invoice_id = inv1.invoice_id
                                                                AND inv1.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv1.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv1.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                                         AND tched.is_deleted = 0
                          INNER JOIN Capspay.Tc_Expense tce ON tched.timecard_header_id = tce.timecard_header_id
                                                               AND tce.is_deleted = 0
                          UNION
                          SELECT     inv1.invoice_id,
                                     tco.other_pay_date AS min_work_date,
                                     tco.other_pay_date AS max_work_date
                          FROM       #tmpkeys3
                          INNER JOIN Capspay.Pr_Invoice inv1 ON #tmpkeys3.invoice_id = inv1.invoice_id
                                                                AND inv1.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv1.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv1.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                                         AND tched.is_deleted = 0
                          INNER JOIN Capspay.Tc_Other_Pay tco ON tched.timecard_header_id = tco.timecard_header_id
                                                                 AND tco.is_deleted = 0)zz
                  GROUP  BY
                   invoice_id) dates ON inv.invoice_id = dates.invoice_id
      LEFT JOIN  (SELECT invoice_id,
	                     MIN(pcGross.work_start_date) AS min_work_date,
                         MAX(pcGross.work_end_date) AS max_work_date,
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
                  FROM   (SELECT     #tmpkeys3.invoice_id,
                                     iif(eor.employee_type_id = 2, 1, 0) AS is_corp,
                                     payType.is_holiday,
                                     payType.is_vacation,
                                     payType.is_taxable,
									 tcgross.Pay_Type_Id,
                                     ROUND(SUM(tcgross.g_gross),2) pay_amount
                          FROM       #tmpkeys3
                          INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys3.invoice_id = inv.invoice_id
                                                               AND inv.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                                         AND tched.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Gross tcgross ON tched.timecard_header_id = tcgross.timecard_header_id
                                                                          AND tcgross.is_deleted = 0
                          INNER JOIN Capspay.Eo_Eor_Employee eor ON tched.eor_employee_id = eor.eor_employee_id
                                                                    AND eor.is_deleted = 0
                          INNER JOIN Capspay.Pr_Pay_Type payType ON tcgross.pay_type_id = payType.pay_type_id
						  WHERE tcgross.is_misc = 0 and tcgross.is_taxable = 1
                          GROUP      BY
                            #tmpkeys3.invoice_id,
                            iif(eor.employee_type_id = 2, 1, 0),
                            payType.is_holiday,
                            payType.is_vacation,
                            payType.is_taxable,
							tcgross.Pay_Type_Id
                          UNION ALL
                          SELECT     #tmpkeys3.invoice_id,
                                     iif(eor.employee_type_id = 2, 1, 0) AS is_corp,
                                     tce.is_holiday,
                                     tce.is_vacation,
                                     tce.is_taxable,
									 tce.Pay_Type_Id,
                                     ROUND(SUM(tce.expense_amount),2) pay_amount
                          FROM       #tmpkeys3
                          INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys3.invoice_id = inv.invoice_id
                                                               AND inv.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                                         AND tched.is_deleted = 0
                          INNER JOIN Capspay.Tc_Expense tce ON tched.timecard_header_id = tce.timecard_header_id
                                                               AND tce.is_deleted = 0
                          INNER JOIN Capspay.Eo_Eor_Employee eor ON tched.eor_employee_id = eor.eor_employee_id
                                                                    AND eor.is_deleted = 0
						  WHERE tce.is_misc = 0 and tce.is_taxable = 1	
                          GROUP      BY
                            #tmpkeys3.invoice_id,
                            iif(eor.employee_type_id = 2, 1, 0),
                            tce.is_holiday,
                            tce.is_vacation,
                            tce.is_taxable,
							tce.Pay_Type_Id
                          UNION ALL
                          SELECT     #tmpkeys3.invoice_id,
                                     iif(eor.employee_type_id = 2, 1, 0) AS is_corp,
                                     tco.is_holiday,
                                     tco.is_vacation,
                                     tco.is_taxable,
									 tco.Pay_Type_Id,
                                     Round(SUM(tco.other_pay_total_gross),2) pay_amount
                          FROM       #tmpkeys3
                          INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys3.invoice_id = inv.invoice_id
                                                               AND inv.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tched ON batch.batch_id = tched.batch_id
                                                                         AND tched.is_deleted = 0
                          INNER JOIN Capspay.Tc_Other_Pay tco ON tched.timecard_header_id = tco.timecard_header_id
                                                                 AND tco.is_deleted = 0
                          INNER JOIN Capspay.Eo_Eor_Employee eor ON tched.eor_employee_id = eor.eor_employee_id
                                                                    AND eor.is_deleted = 0
						  WHERE tco.is_misc = 0 and tco.is_taxable = 1
                          GROUP      BY
                            #tmpkeys3.invoice_id,
                            iif(eor.employee_type_id = 2, 1, 0),
                            tco.is_holiday,
                            tco.is_vacation,
                            tco.is_taxable,
							tco.Pay_Type_Id)zz
                  GROUP  BY
                   invoice_id) gross ON inv.invoice_id = gross.invoice_id
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Hg_Contract_Type hg ON proj.contract_type_id = hg.contract_type_id
      INNER JOIN Capspay.Ax_Office office_remit ON batch.office_id = office_remit.office_id
                                                   AND office_remit.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office_inv ON COALESCE(inv_grp.office_id, batch.office_id, inv_grp.office_id) = office_inv.office_id
                                                 AND office_inv.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
                                       AND eor.is_deleted = 0
      LEFT JOIN  (SELECT     #tmpkeys2.invoice_id,
                             REPLACE(STUFF((SELECT DISTINCT
                                                   concat(';', MAX(s.comment))
                                            FROM   Capspay.Su_Text s1
                                            WHERE  MAX(b.batch_id) = s1.parent_key
                                            FOR Xml Path ('')), 1, 1, ''), '&amp;', '&')
                             /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT s.comment SEPARATOR '; ')*/ AS inv_comment
                  FROM       #tmpkeys2
                  INNER JOIN Capspay.Pa_Batch b ON #tmpkeys2.invoice_id = b.invoice_id
                                                   AND b.is_deleted = 0
                  INNER JOIN Capspay.Su_Text s ON b.batch_id = s.parent_key
                                                  AND s.parent_table IN('VABN', 'BAT')
                                                  AND (s.is_show_on_invoice = 1
                                                        OR @Swgv_Includecomments = 1)
                                                  AND s.is_deleted = 0
                  GROUP      BY
                   #tmpkeys2.invoice_id) invMsg ON #tmpkeys.invoice_id = invMsg.invoice_id
      INNER JOIN Capspay.Sys_Security_User usr ON usr.security_user_id = @Puserid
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
        --REPLACE((STUFF((SELECT DISTINCT
        --                       concat(',', proj3.Proj_Name)
        --                FROM   CapsPay.Cl_Project proj3
        --                WHERE  batch.Project_Id = proj3.Project_Id
        --                FOR XML PATH ('')), 1, 1, '')), '&amp;', '&'),
        --STUFF((SELECT DISTINCT
        --              concat(',', proj3.job_number)
        --       FROM   CapsPay.Cl_Project proj3
        --       WHERE  batch.Project_Id = proj3.Project_Id
        --       FOR XML PATH ('')), 1, 1, ''),
        --STUFF((SELECT DISTINCT
        --              concat(',', batch1.Batch_Id)
        --       FROM   CapsPay.Pa_Batch batch1
        --       WHERE  inv.Invoice_Id = batch1.Invoice_Id
        --              AND batch.Is_Deleted = 0
        --       FOR XML PATH ('')), 1, 1, ''),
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
        eor.corp_name,
        invMsg.inv_comment
      ORDER      BY
        CASE
          WHEN @Porderby = 'Invoice' THEN
            inv.invoice_num
        END
	 CREATE TABLE #tmpInvCr
        (
           idInvoice        BIGINT,
           item_description VARCHAR(50),
           sort_order       BIGINT,
           amount           DECIMAL(18, 2)
        )

      INSERT #tmpInvCr
      SELECT     batch.Invoice_Id,
                 CAST(isnull(dedType.description, '') AS CHAR(50)) AS item_description,
                 billing.idDeduction_type AS sort_order,
                 SUM(isnull(billing.amount, 0)) AS amount
      FROM       Capspay.pa_batch batch
      INNER JOIN #tmpResult ON batch.invoiceId = #tmpResult.invoiceId
      INNER JOIN Capspay.tc_timecard_header tcHeader ON batch.batchId = tcHeader.batchId
                                                AND tcHeader.Is_Deleted = 0
      INNER JOIN Capspay.ps_pay_sheet sheet ON tcHeader.pay = sheet.Pay_Sheet_Id
                                       AND sheet.Is_Deleted = 0
      INNER JOIN Capspay.tc_timecard_billing billing ON tcHeader.Timecard_Header_Id = billing.Timecard_Header_Id
                                                AND billing.Is_Deleted = 0
      INNER JOIN Capspay.pr_deduction_type dedType ON billing.Deduction_Type_Id = dedType.Deduction_Type_Id
      -- *D            AND billing.Deleted = 0
      WHERE      billing.line_type = 'D'
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.Invoice_Id,
        CAST(isnull(dedType.description, '') AS CHAR(50)),
        billing.Deduction_Type_Id

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --  
      --  Earnings: Misc
      --
      INSERT #tmpInvCr
             (Invoice_Id,
              item_description,
              sort_order,
              amount)
      SELECT     batch.Invoice_Id,
                 payType.description AS item_description,
                 MAX(payType.sort_order),
                 SUM(isnull(pcGross.pay_amount, 0)) AS amount
      FROM       capspay.pa_batch batch
      INNER JOIN #tmpResult ON batch.Invoice_Id = #tmpResult.Invoice_Id
      INNER JOIN Capspay.tc_timecard_header tcHeader ON batch.Batch_Id = tcHeader.Batch_Id
                                                AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.ps_pay_sheet sheet ON tcHeader.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                       AND sheet.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Gross pcGross ON tcHeader.Timecard_Header_Id = pcGross.Timecard_Header_Id
                                              AND pcGross.is_deleted = 0
      INNER JOIN Capspay.pr_pay_type payType ON pcGross.Pay_Type_Id = payType.Pay_Type_Id
      INNER JOIN Capspay.vw_gross_pay ON payType.Pay_Type_Id = vw_gross_pay.Pay_Type_Id
      WHERE      vw_gross_pay.is_taxable_pay_INV = 0
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        payType.description,
        pcGross.work_state

      --,payType.description,
      --payType.sort_order
      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      SELECT     #tmpInvCr.invoice_Id,
                 SUM(CASE
                       WHEN isnull(amount, 0) > 0 THEN
                         amount
                       ELSE
                         0
                     END) AS amount
      INTO       #tmpInvCrAmt
      FROM       #tmpInvCr
      INNER JOIN pa_batch pb ON pb.invoice_Id = #tmpInvCr.invoice_Id
                                AND pb.is_deleted = 0
      WHERE      amount != 0
                 AND pb.Batch_Type != 'Adjustment'
      GROUP      BY
        #tmpInvCr.invoice_Id

      SELECT    *
      FROM      #tmpResult
      LEFT JOIN #tmpInvCrAmt ON #tmpResult.invoiceId = #tmpInvCrAmt.invoice_id
      ORDER     BY
        CASE
          WHEN @pOrderBy = 'Invoice' THEN
            #tmpResult.aggregate_by
        END
      ----------------------------------------------------------------------------------------------------
      -- Drop temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpkeys2;

      IF OBJECT_ID('tempdb..#tmpKeys3') IS NOT NULL
        DROP TABLE #tmpkeys3;

      IF OBJECT_ID('tempdb..#tmpTotals') IS NOT NULL
        DROP TABLE #tmptotals;
  ----------------------------------------------------------------------------------------------------	  
  END
  GO

