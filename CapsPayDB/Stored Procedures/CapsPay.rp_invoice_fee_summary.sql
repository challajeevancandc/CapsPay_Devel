SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_invoice_fee_summary] @P_Office             TINYINT,
                                                    @P_Client_Id          VARCHAR(MAX),
                                                    @P_Project_Id         VARCHAR(MAX),
                                                    @P_Invoice_Group_From BIGINT,
                                                    @P_Invoice_Group_To   BIGINT,
                                                    @P_Invoice_Num_From   BIGINT,
                                                    @P_Invoice_Num_To     BIGINT,
                                                    @P_Batch_From         BIGINT,
                                                    @P_Batch_To           BIGINT,
                                                    @P_Invoice_Date_From  DATE,
                                                    @P_Invoice_Date_To    DATE,
                                                    @P_Work_Date_From     DATE,
                                                    @P_Work_Date_To       DATE,
                                                    @P_Aggregate_By       VARCHAR(50),
                                                    @P_Order_By           VARCHAR(50),
                                                    @P_Eor                TINYINT,
                                                    @P_User_Id            INT,
													@P_Is_Gtn			  BIT
AS
    SET NOCOUNT ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAY_PAYROLL
      --
      -- Description: Returns Invoice fee header data for a range of parameters
      --
      -- Params:      see above
      --
      -- Test:       
  /*
  rp_invoice_fee_summary
  NULL, -- pOffice           
  NULL, -- pClient_from      
  NULL, -- pClient_to        
  NULL, -- pProject_from     
  NULL, -- pProject_to       
  NULL, -- pInvoiceGroup_from
  NULL, -- pInvoiceGroup_to  
  1000475511, -- pInvoice_from     
  1000475511, -- pInvoice_to       
  NULL, -- pBatch_from       
  NULL, -- pBatch_to         
  NULL, -- pInvoiceDate_from 
  NULL, -- pInvoiceDate_to   
  NULL, -- pWorkDate_from    
  NULL, -- pWorkDate_to      
  NULL, -- pAggregateBy      
  NULL, -- pOrderBy          
  1, -- peor              
  6737 -- pUserId           
  */
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpKeys3') IS NOT NULL
        DROP TABLE #tmpkeys3;

      DECLARE @Sql NVARCHAR(Max);

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmpkeys
        (
           idinvoice_group BIGINT,
           idinvoice       BIGINT,
           idclient        BIGINT
        )

      CREATE INDEX Ix_tmpkeys_idinvoice
        ON #tmpkeys(idinvoice)

      CREATE INDEX Ix_tmpkeys_idclient
        ON #tmpkeys(idclient)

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
              WHERE      inv_grp.eor_id = @P_Eor
                         AND (@P_Invoice_Group_From IS NULL
                               OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                                   AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                         AND (@P_Invoice_Num_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_Num_From
                                   AND inv.invoice_num <= @P_Invoice_Num_To))
                         AND (@P_Batch_From IS NULL
                               OR (batch.batch_id >= @P_Batch_From
                                   AND batch.batch_id <= @P_Batch_To))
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
              WHERE      inv_grp.eor_id = @P_Eor
                         AND (@P_Invoice_Group_From IS NULL
                               OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                                   AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                         AND (@P_Invoice_Num_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_Num_From
                                   AND inv.invoice_num <= @P_Invoice_Num_To))
                         AND (@P_Batch_From IS NULL
                               OR (batch.batch_id >= @P_Batch_From
                                   AND batch.batch_id <= @P_Batch_To))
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
              WHERE      inv_grp.eor_id = @P_Eor
                         AND (@P_Invoice_Group_From IS NULL
                               OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                                   AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                         AND (@P_Invoice_Num_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_Num_From
                                   AND inv.invoice_num <= @P_Invoice_Num_To))
                         AND (@P_Batch_From IS NULL
                               OR (batch.batch_id >= @P_Batch_From
                                   AND batch.batch_id <= @P_Batch_To))
                         AND (@P_Office IS NULL
                               OR (office.office_id = @P_Office))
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
              WHERE      inv_grp.eor_id = @P_Eor
                         AND ((inv_grp.invoice_group_id >= @P_Invoice_Group_From
                               AND inv_grp.invoice_group_id <= @P_Invoice_Group_To
                               AND @P_Invoice_Num_From IS NULL)
                               OR (inv.invoice_num >= @P_Invoice_Num_From
                                   AND inv.invoice_num <= @P_Invoice_Num_To)
                               OR (batch.batch_id >= @P_Batch_From
                                   AND batch.batch_id <= @P_Batch_To))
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
              WHERE      inv_grp.eor_id = @P_Eor
                         AND (@P_Invoice_Group_From IS NULL
                               OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                                   AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                         AND (@P_Invoice_Num_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_Num_From
                                   AND inv.invoice_num <= @P_Invoice_Num_To))
                         AND (@P_Batch_From IS NULL
                               OR (batch.batch_id >= @P_Batch_From
                                   AND batch.batch_id <= @P_Batch_To))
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
                         AND inv_grp.is_finalized = 1
                         AND inv_grp.is_deleted = 0) k
	 GROUP BY K.idInvoice_Group, K.idInvoice

	 DROP TABLE IF EXISTS #tmp_final
      --  --------------------------
      --  final resultset
      --  --------------------------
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
	  INTO #tmp_final
      FROM       #tmpkeys
      INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON #tmpkeys.idinvoice_group = inv_grp.invoice_group_id
                                                     AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys.idinvoice = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON #tmpkeys.idclient = cli.client_id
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
                          INNER JOIN Capspay.Pr_Invoice inv1 ON #tmpkeys.idinvoice = inv1.invoice_id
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
                          INNER JOIN Capspay.Pr_Invoice inv1 ON #tmpkeys.idinvoice = inv1.invoice_id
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
                          INNER JOIN Capspay.Pr_Invoice inv1 ON #tmpkeys.idinvoice = inv1.invoice_id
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
                          INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys.idinvoice = inv.invoice_id
                                                               AND inv.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                                         AND tcHed.is_deleted = 0
                          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcAdj ON tcHed.timecard_header_id = tcAdj.timecard_header_id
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
                          INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys.idinvoice = inv.invoice_id
                                                               AND inv.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                                         AND tcHed.is_deleted = 0
                          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcAdj ON tcHed.timecard_header_id = tcAdj.timecard_header_id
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
                          INNER JOIN Capspay.Pr_Invoice inv ON #tmpkeys.idinvoice = inv.invoice_id
                                                               AND inv.is_deleted = 0
                          INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                                         AND inv_grp.is_deleted = 0
                          INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                               AND batch.is_deleted = 0
                          INNER JOIN Capspay.Tc_Timecard_Header tcHed ON batch.batch_id = tcHed.batch_id
                                                                         AND tcHed.is_deleted = 0
                          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcAdj ON tcHed.timecard_header_id = tcAdj.timecard_header_id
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

		DECLARE @V_Is_Finalize BIT=0;
		 SELECT
				@V_Is_Finalize=ISNULL(ig.Is_Finalized,0) 
		 FROM CapsPay.Pr_Invoice_Group ig
		 WHERE ig.Invoice_Group_Id=@P_Invoice_Group_From
		 AND @P_Is_Gtn=1
		 AND ig.Is_Deleted=0;

		IF(@V_Is_Finalize=0 AND @P_Is_Gtn = 1)
		Begin
		BEGIN TRY
        BEGIN TRANSACTION IGT_Invoice_fee_Summary;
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
		#tmp_final.idInvoice_group AS Invoice_Group_Id,
		992 AS Report_Id,
		'CapsPay.rp_invoice_fee_summary' as SP_Name,
		(taxable_gross+taxable_vacation+taxable_holiday+corporate_gross+corporate_vacation+corporate_holiday) AS Invoice_Total,
		0 AS Is_Deleted,
		GETDATE() AS Created_On,
		@P_User_Id AS Created_By,
		1 AS Sub_Report_Id
		 FROM #tmp_final
	     COMMIT TRANSACTION IGT_Invoice_fee_Summary;
         END TRY
         BEGIN CATCH
             ROLLBACK TRANSACTION IGT_Invoice_fee_Summary;
             THROW;
         END CATCH;
		 END;

		 SELECT Process_Center_Name,
                 Addr_Line_1,
                 Addr_Line_2,
                 Addr_City,
                 Addr_State,
                 Addr_Zip,
                 Addr_Country,
                 phone,
                 fax,
                 email,
                 idClient,
                 am_customer_num,
                 Client_Name,
                 client_type,
                 Proj_Name,
                 job_number,
                 batches,
                 idInvoice_group,
                 pay_date,
                 idInvoice,
                 invoice_num,
                 min_work_date,
                 max_work_date,
                 taxable_gross,
                 taxable_vacation,
                 taxable_holiday,
                 corporate_gross,
                 corporate_vacation,
                 corporate_holiday,
                 total_gross,
                 total_billed,
                 UserName,
                 aggregate_by,
                 logo_path,
                 eor_name

		  FROM #tmp_final
      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpKeys3') IS NOT NULL
        DROP TABLE #tmpkeys3;
  ----------------------------------------------------------------------------------------------------
  END



