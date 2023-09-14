SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_invoice_fee_summary_bmp] @P_Office                TINYINT,
                                                       @P_Client_Id             VARCHAR(Max),
                                                       @P_Project_Id            VARCHAR(Max),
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
                                                       @P_Aggregate_By          VARCHAR(50),
                                                       @P_Order_By              VARCHAR(50),
                                                       @P_Eor_Id                TINYINT,
                                                       @P_User_Id               INT,
													   @P_Is_Gtn				BIT
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpKeys3') IS NOT NULL
        DROP TABLE #tmpkeys3;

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

      DECLARE @Sql NVARCHAR(Max);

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
      SELECT DISTINCT
             idinvoice_group,
             idinvoice,
             MAX(idclient) AS idclient
      FROM   (SELECT     inv_grp.invoice_group_id AS idInvoice_Group,
                         inv.invoice_id AS idInvoice,
                         cli.client_id AS idClient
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
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN CapsPay.tc_timecard_gross tcGross ON tcHed.timecard_header_id = tcGross.timecard_header_id
                                                              AND tcGross.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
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
                               OR (office.process_center_name = @P_Office))
                         AND (@P_Client_Id IS NULL
                               OR (cli.client_id IN (SELECT *
                                                     FROM   #tmp_client_id)))
                         AND (@P_Project_Id IS NULL
                               OR (Proj.project_id IN (SELECT *
                                                       FROM   #tmp_project_id)))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Work_Date_From IS NULL
                               OR (tcGross.work_start_date >= @P_Work_Date_From
                                   AND tcGross.work_start_date <= @P_Work_Date_To))
                         AND inv_grp.is_finalized = 1
                         AND inv_grp.is_deleted = 0
              UNION ALL
              SELECT     inv_grp.invoice_group_id AS idInvoice_Group,
                         inv.invoice_id AS idInvoice,
                         cli.client_id AS idClient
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
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN CapsPay.tc_expense tce ON tcHed.timecard_header_id = tce.timecard_header_id
                                                   AND tce.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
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
                               OR (office.process_center_name = @P_Office))
                         AND (@P_Client_Id IS NULL
                               OR (cli.client_id IN (SELECT *
                                                     FROM   #tmp_client_id)))
                         AND (@P_Project_Id IS NULL
                               OR (Proj.project_id IN (SELECT *
                                                       FROM   #tmp_project_id)))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Work_Date_From IS NULL
                               OR (tce.expense_date >= @P_Work_Date_From
                                   AND tce.expense_date <= @P_Work_Date_To))
                         AND inv_grp.is_finalized = 1
                         AND inv_grp.is_deleted = 0
              UNION ALL
              SELECT     inv_grp.invoice_group_id AS idInvoice_Group,
                         inv.invoice_id AS idInvoice,
                         cli.client_id AS idClient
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
              INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                             AND tcHed.is_deleted = 0
              INNER JOIN CapsPay.Tc_Other_Pay tcother ON tcHed.timecard_header_id = tcother.timecard_header_id
                                                         AND tcother.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                       AND sheet.is_deleted = 0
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
                               OR (office.process_center_name = @P_Office))
                         AND (@P_Client_Id IS NULL
                               OR (cli.client_id IN (SELECT *
                                                     FROM   #tmp_client_id))
                                  AND (@P_Project_Id IS NULL
                                        OR (Proj.project_id IN (SELECT *
                                                                FROM   #tmp_project_id))))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Work_Date_From IS NULL
                               OR (tcother.other_pay_date >= @P_Work_Date_From
                                   AND tcother.other_pay_date <= @P_Work_Date_To))
                         AND inv_grp.is_finalized = 1
                         AND inv_grp.is_deleted = 0
              UNION ALL--  ignore Invoice State if Invoice Group, Invoice Number or Batch is specified (auto report or pre-check stage)
              SELECT     inv_grp.invoice_group_id AS idInvoice_Group,
                         inv.invoice_id AS idInvoice,
                         cli.client_id AS idClient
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
                         AND ((inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                               AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To
                               AND @P_Invoice_Id_From IS NULL)
                               OR (inv.invoice_num >= @P_Invoice_Id_From
                                   AND inv.invoice_num <= @P_Invoice_Id_To)
                               OR (batch.batch_id >= @P_Batch_Id_From
                                   AND batch.batch_id <= @P_Batch_Id_To))
                         AND inv_grp.is_deleted = 0
              UNION ALL --  no gross pay (e.g., fee only invoice)
              SELECT     inv_grp.invoice_group_id AS idInvoice_group,
                         inv.invoice_id AS idInvoice,
                         cli.client_id AS idClient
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
                         AND (@P_Invoice_Id_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_Id_From
                                   AND inv.invoice_num <= @P_Invoice_Id_To))
                         AND (@P_Batch_Id_From IS NULL
                               OR (batch.batch_id >= @P_Batch_Id_From
                                   AND batch.batch_id <= @P_Batch_Id_To))
                         AND (@P_Office IS NULL
                               OR (office.process_center_name = @P_Office))
                         AND (@P_Client_Id IS NULL
                               OR (cli.client_id IN (SELECT *
                                                     FROM   #tmp_client_id)))
                         AND (@P_Project_Id IS NULL
                               OR (Proj.project_id IN (SELECT *
                                                       FROM   #tmp_project_id)))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND inv_grp.is_finalized = 1
                         AND inv_grp.is_deleted = 0) k
     GROUP BY k.idInvoice_Group, k.idInvoice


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
              INNER JOIN Capspay.Pr_Pay_Type payType ON tcgross.pay_type_id = payType.pay_type_id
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
      --  final resultset
      --  --------------------------
      SELECT TOP 0 *
      INTO   #tmpkeys3
      FROM   #tmpkeys

      INSERT #tmpkeys3
      SELECT *
      FROM   #tmpkeys

      SELECT     office.process_center_name AS Process_Center_Name,
                 isnull(office.addr_line_1, '') AS Addr_Line_1,
                 isnull(office.addr_line_2, '') AS Addr_Line_2,
                 isnull(office.addr_city, '') AS Addr_City,
                 isnull(office.addr_state, '') AS Addr_State,
                 isnull(office.addr_zip, '') AS Addr_Zip,
                 isnull(office.addr_country, '') AS Addr_Country,
                 isnull(office.phone, '') AS phone,
                 isnull(office.fax, '') AS fax,
                 '' AS email,
                 cli.client_id AS idClient,
                 cli.am_customer_num AS am_customer_num,
                 CASE
                   WHEN isnull(clAddr.production_company, '') != '' THEN
                     clAddr.production_company
                   ELSE
                     cli.client_name
                 END AS Client_Name,
                 cont.contract_type AS client_type,
                 REPLACE((STUFF((SELECT DISTINCT
                                        concat(',', proj3.proj_name)
                                 FROM   Capspay.Cl_Project proj3
                                 WHERE  MAX(batch.project_id) = proj3.project_id
                                 ORDER  BY
                                  concat(',', proj3.proj_name)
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
                        WHERE  MAX(inv.invoice_id) = batch1.invoice_id
                               AND MAX(CAST(batch.is_deleted AS INT)) = 0
                        ORDER  BY
                         concat(',', batch1.batch_id)
                        FOR Xml Path ('')), 1, 1, '') AS batches,
                 inv_grp.invoice_group_id AS idInvoice_group,
                 inv_grp.pay_date AS pay_date,
                 inv.invoice_id AS idInvoice,
                 inv.invoice_num,
                 MAX(dates.min_work_date) AS min_work_date,
                 MAX(dates.max_work_date) AS max_work_date,
                 isnull(gross.taxable_gross, 0) AS taxable_gross,
                 isnull(gross.taxable_vacation, 0) AS taxable_vacation,
                 isnull(gross.taxable_holiday, 0) AS taxable_holiday,
                 isnull(gross.corporate_gross, 0) AS corporate_gross,
                 isnull(gross.corporate_vacation, 0) AS corporate_vacation,
                 isnull(gross.corporate_holiday, 0) AS corporate_holiday,
                 isnull(gross.total_gross, 0) AS total_gross,
                 0.00 AS total_billed,
                 concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, '')) AS UserName,
                 inv.invoice_num AS aggregate_by,
                 CASE
                   WHEN MAX(aeor.logo_path) IS NULL
                         OR MAX(aeor.logo_path) = '' THEN
                     ''
                   ELSE
                     MAX(aeor.logo_path)
                 END AS logo_path,
                 aeor.corp_name AS eor_name
      INTO       #tmpresult
      FROM       #tmpkeys
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON #tmpkeys.invoice_group_id = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON #tmpkeys.client_id = cli.client_id
                                          AND cli.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cli.client_id = clAddr.client_id
                                                             AND clAddr.addr_type = 'P'
                                                             AND clAddr.is_deleted = 0
      INNER JOIN Capspay.Ax_Office office ON COALESCE(inv_grp.invoice_office_id, batch.invoice_office_id) = office.office_id
                                             AND office.is_deleted = 0
      LEFT JOIN  (SELECT invoice_id AS idInvoice,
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
                          INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                                         AND tcHed.is_deleted = 0
                          INNER JOIN CapsPay.tc_timecard_gross tcGross ON tcHed.timecard_header_id = tcGross.timecard_header_id
                                                                          AND tcGross.is_deleted = 0
                          GROUP      BY
                            inv1.invoice_id
                          UNION ALL
                          SELECT     inv1.invoice_id,
                                     MIN(tce.expense_date) AS min_work_date,
                                     MAX(tce.expense_date) AS max_work_date
                          FROM       #tmpkeys
                          INNER JOIN Capspay.Pr_Invoice inv1 ON #tmpkeys.invoice_id = inv1.invoice_id
                                                                AND inv1.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv1.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv1.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                                         AND tcHed.is_deleted = 0
                          INNER JOIN CapsPay.tc_expense tce ON tcHed.timecard_header_id = tce.timecard_header_id
                                                               AND tce.is_deleted = 0
                          GROUP      BY
                            inv1.invoice_id
                          UNION ALL
                          SELECT     inv1.invoice_id,
                                     MIN(tcOther.other_pay_date) AS min_work_date,
                                     MAX(tcOther.other_pay_date) AS max_work_date
                          FROM       #tmpkeys
                          INNER JOIN Capspay.Pr_Invoice inv1 ON #tmpkeys.invoice_id = inv1.invoice_id
                                                                AND inv1.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv1.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv1.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                                         AND tcHed.is_deleted = 0
                          INNER JOIN CapsPay.Tc_Other_Pay tcOther ON tcHed.timecard_header_id = tcOther.timecard_header_id
                                                                     AND tcOther.is_deleted = 0
                          GROUP      BY
                            inv1.invoice_id)zz
                  GROUP  BY
                   invoice_id) dates ON inv.invoice_id = dates.idinvoice
      LEFT JOIN  (SELECT invoice_id AS idInvoice,
                         MIN(CASE
                               WHEN is_negative_adjustment = 1 THEN
                                 NULL
                               ELSE
                                 min_work_date
                             END) AS min_work_date,
                         MAX(CASE
                               WHEN is_negative_adjustment = 1 THEN
                                 NULL
                               ELSE
                                 max_work_date
                             END) AS max_work_date,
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
                  FROM   (SELECT     inv.invoice_id,
                                     iif(eor.employee_type_id = 2, 1, 0) AS Is_Corp,
                                     payType.is_holiday,
                                     payType.is_vacation,
                                     isnull(tcAdj.is_negative_adjustment, 0) AS Is_Negative_Adjustment,
                                     MIN(tcGross.work_start_date) AS min_work_date,
                                     MAX(tcGross.work_end_date) AS max_work_date,
                                     tcgross.pay_type_id,
                                     ROUND(SUM(isnull(tcGross.g_gross, 0)), 2) AS pay_amount
                          FROM       #tmpkeys
                          INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys.invoice_id = inv.invoice_id
                                                               AND inv.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                                         AND tcHed.is_deleted = 0
                          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcAdj ON tcHed.timecard_header_id = tcAdj.Timecard_Header_Id
                                                                                    AND tcAdj.is_deleted = 0
                          INNER JOIN CapsPay.vw_tc_timecard_gross tcGross ON tcHed.timecard_header_id = tcGross.timecard_header_id
                                                                          AND tcGross.is_deleted = 0
                          INNER JOIN Capspay.Pr_Pay_Type payType ON tcGross.pay_type_id = payType.pay_type_id
                                                                    AND payType.is_deleted = 0
                          INNER JOIN Capspay.Eo_Eor_Employee eor ON tcHed.eor_employee_id = eor.eor_employee_id
                                                                    AND eor.is_deleted = 0
                          WHERE      payType.is_misc = 0
                                     AND payType.is_taxable = 1
                          GROUP      BY
                            inv.invoice_id,
                            iif(eor.employee_type_id = 2, 1, 0),
                            payType.is_holiday,
                            payType.is_vacation,
                            isnull(tcAdj.is_negative_adjustment, 0),
                            tcgross.pay_type_id
                          UNION ALL
                          SELECT     inv.invoice_id,
                                     iif(eor.employee_type_id = 2, 1, 0) AS is_corp,
                                     tce.is_holiday,
                                     tce.is_vacation,
                                     isnull(tcAdj.is_negative_adjustment, 0) AS Is_Negative_Adjustment,
                                     MIN(tce.expense_date) AS min_work_date,
                                     MAX(tce.expense_date) AS max_work_date,
                                     tce.pay_type_id,
                                     ROUND(SUM(isnull(tce.expense_amount, 0)), 2) AS pay_amount
                          FROM       #tmpkeys
                          INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys.invoice_id = inv.invoice_id
                                                               AND inv.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                                         AND tcHed.is_deleted = 0
                          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcAdj ON tcHed.timecard_header_id = tcAdj.Timecard_Header_Id
                                                                                    AND tcAdj.is_deleted = 0
                          INNER JOIN CapsPay.vw_tc_expense tce ON tcHed.timecard_header_id = tce.timecard_header_id
                                                               AND tce.is_deleted = 0
                          INNER JOIN Capspay.Eo_Eor_Employee eor ON tcHed.eor_employee_id = eor.eor_employee_id
                                                                    AND eor.is_deleted = 0
                          WHERE      tce.is_misc = 0
                                     AND tce.is_taxable = 1
                          GROUP      BY
                            inv.invoice_id,
                            iif(eor.employee_type_id = 2, 1, 0),
                            tce.is_holiday,
                            tce.is_vacation,
                            isnull(tcAdj.is_negative_adjustment, 0),
                            tce.pay_type_id
                          UNION ALL
                          SELECT     inv.invoice_id,
                                     iif(eor.employee_type_id = 2, 1, 0) AS is_corp,
                                     tcOther.is_holiday,
                                     tcOther.is_vacation,
                                     isnull(tcAdj.is_negative_adjustment, 0) AS Is_Negative_Adjustment,
                                     MIN(tcOther.other_pay_date) AS min_work_date,
                                     MAX(tcOther.other_pay_date) AS max_work_date,
                                     tcOther.pay_type_id,
                                     ROUND(SUM(isnull(tcOther.other_pay_total_gross, 0)), 2) AS pay_amount
                          FROM       #tmpkeys
                          INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys.invoice_id = inv.invoice_id
                                                               AND inv.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                                         AND tcHed.is_deleted = 0
                          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcAdj ON tcHed.timecard_header_id = tcAdj.Timecard_Header_Id
                                                                                    AND tcAdj.is_deleted = 0
                          INNER JOIN CapsPay.vw_Tc_Other_Pay tcOther ON tcHed.timecard_header_id = tcOther.timecard_header_id
                                                                     AND tcOther.is_deleted = 0
                          INNER JOIN Capspay.Eo_Eor_Employee eor ON tcHed.eor_employee_id = eor.eor_employee_id
                                                                    AND eor.is_deleted = 0
                          WHERE      tcOther.is_misc = 0
                                     AND tcOther.is_taxable = 1
                          GROUP      BY
                            inv.invoice_id,
                            iif(eor.employee_type_id = 2, 1, 0),
                            tcOther.is_holiday,
                            tcOther.is_vacation,
                            isnull(tcAdj.is_negative_adjustment, 0),
                            tcOther.pay_type_id)zz
                  GROUP  BY
                   invoice_id) gross ON inv.invoice_id = gross.idinvoice
      INNER JOIN Capspay.Aa_Eor aeor ON inv_grp.eor_id = aeor.eor_id
                                        AND aeor.is_deleted = 0
      LEFT JOIN  Capspay.Sys_Security_User usr ON usr.security_user_id = @P_User_Id
      INNER JOIN Capspay.Hg_Contract_Type cont ON proj.contract_type_id = cont.contract_type_id
      GROUP      BY
        inv.invoice_num,
        office.process_center_name,
        isnull(office.addr_line_1, ''),
        isnull(office.addr_line_2, ''),
        isnull(office.addr_city, ''),
        isnull(office.addr_state, ''),
        isnull(office.addr_zip, ''),
        isnull(office.addr_country, ''),
        isnull(office.phone, ''),
        isnull(office.fax, ''),
        cli.client_id,
        cli.am_customer_num,
        cont.contract_type,
        CASE
          WHEN isnull(clAddr.production_company, '') != '' THEN
            clAddr.production_company
          ELSE
            cli.client_name
        END,
        inv_grp.invoice_group_id,
        inv_grp.pay_date,
        inv.invoice_id,
        inv.invoice_num,
        isnull(gross.taxable_gross, 0),
        isnull(gross.taxable_vacation, 0),
        isnull(gross.taxable_holiday, 0),
        isnull(gross.corporate_gross, 0),
        isnull(gross.corporate_vacation, 0),
        isnull(gross.corporate_holiday, 0),
        isnull(gross.total_gross, 0),
        concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, '')),
        inv.invoice_num,
        aeor.corp_name
      ORDER      BY
        inv.invoice_num

      CREATE TABLE #tmpinvcr
        (
           invoice_id       BIGINT,
           item_description VARCHAR(50),
           sort_order       BIGINT,
           amount           DECIMAL(18, 2)
        )

      INSERT #tmpinvcr
      SELECT     batch.invoice_id,
                 CAST(isnull(dedType.description, '') AS CHAR(50)) AS item_description,
                 billing.deduction_type_id AS sort_order,
                 SUM(isnull(billing.amount, 0)) AS amount
      FROM       Capspay.Pa_Batch batch
      INNER JOIN #tmpresult ON batch.invoice_id = #tmpresult.idinvoice
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON batch.batch_id = tcHeader.batch_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Billing_Deduction billing ON tcHeader.timecard_header_id = billing.timecard_header_id
                                                                  AND billing.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Type dedType ON billing.deduction_type_id = dedType.deduction_type_id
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
              amount)
      SELECT     batch.invoice_id,
                 payType.description AS item_description,
                 MAX(payType.sort_order),
                 SUM(isnull(pcGross.pay_amount, 0)) AS amount
      FROM       Capspay.Pa_Batch batch
      INNER JOIN #tmpresult ON batch.invoice_id = #tmpresult.idinvoice
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON batch.batch_id = tcHeader.batch_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN #tmp_gross_lines pcGross ON tcHeader.timecard_header_id = pcGross.timecard_header_id
      INNER JOIN Capspay.Pr_Pay_Type payType ON pcGross.pay_type_id = payType.pay_type_id
      INNER JOIN Capspay.Vw_Gross_Pay ON payType.pay_type_id = Vw_Gross_Pay.pay_type_id
      WHERE      Vw_Gross_Pay.is_taxable_pay_inv = 0
                 AND batch.is_deleted = 0
      GROUP      BY
        batch.invoice_id,
        payType.description,
        pcGross.work_state

      SELECT     #tmpinvcr.invoice_id,
                 SUM(CASE
                       WHEN isnull(amount, 0) > 0 THEN
                         amount
                       ELSE
                         0
                     END) AS amount
      INTO       #tmpinvcramt
      FROM       #tmpinvcr
      INNER JOIN CapsPay.Pa_Batch pb ON pb.invoice_id = #tmpinvcr.invoice_id
                                AND pb.is_deleted = 0
      WHERE      amount != 0
                 AND pb.batch_type != 'Adjustment'
      GROUP      BY
        #tmpinvcr.invoice_id

      UPDATE #tmpinvcramt
      SET    amount = 0.00
      WHERE  invoice_id IN ('177644', '189436')


      SELECT    *
	  INTO #tmp_final
      FROM      #tmpresult
      LEFT JOIN #tmpinvcramt ON #tmpresult.idinvoice = #tmpinvcramt.invoice_id

	  DECLARE @V_Is_Finalize BIT=0;
		 SELECT
				@V_Is_Finalize=ISNULL(ig.Is_Finalized,0) 
		 FROM CapsPay.Pr_Invoice_Group ig
		 WHERE ig.Invoice_Group_Id=@P_Invoice_Group_Id_From
		 AND @P_Is_Gtn=1
		 AND ig.Is_Deleted=0;
		 
		IF(@V_Is_Finalize=0 AND @P_Is_Gtn = 1)
		Begin
		BEGIN TRY
        BEGIN TRANSACTION IGT_inv_fee_summary_bmp;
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
		t1.idinvoice_group AS Invoice_Group_Id,
		762 AS Report_Id,
		'CapsPay.rp_invoice_fee_summary_bmp' as SP_Name,
		(ISNULL(t1.taxable_gross,0)+ISNULL(t1.taxable_vacation,0)+ISNULL(t1.taxable_holiday,0)+ISNULL(t1.corporate_gross,0)+ISNULL(t1.corporate_vacation,0)+ISNULL(t1.corporate_holiday,0)+ISNULL(t1.amount,0)) AS Invoice_Total,
		0 AS Is_Deleted,
		GETDATE() AS Created_On,
		@P_User_Id AS Created_By,
		1 AS Sub_Report_Id
		 FROM #tmp_final t1
	     COMMIT TRANSACTION IGT_inv_fee_summary_bmp;
         END TRY
         BEGIN CATCH
             ROLLBACK TRANSACTION IGT_inv_fee_summary_bmp;
             THROW;
         END CATCH;
		 END;

		 SELECT * FROM #tmp_final

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpKeys3') IS NOT NULL
        DROP TABLE #tmpkeys3;

      IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL
        DROP TABLE #tmpresult;

      IF OBJECT_ID('tempdb..#tmpInvCr') IS NOT NULL
        DROP TABLE #tmpinvcr;

      IF OBJECT_ID('tempdb..#tmpInvCrAmt') IS NOT NULL
        DROP TABLE #tmpinvcramt;
  ----------------------------------------------------------------------------------------------------
  END



