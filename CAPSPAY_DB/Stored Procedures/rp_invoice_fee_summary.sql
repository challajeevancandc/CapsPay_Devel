SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_invoice_fee_summary] @pOffice            VARCHAR(50),
												   @P_Client_Id       VARCHAR(max),
                                                   @P_Project_Id       VARCHAR(max),
                                                   @pInvoiceGroup_from VARCHAR(50),
                                                   @pInvoiceGroup_to   VARCHAR(50),
                                                   @pInvoice_from      VARCHAR(50),
                                                   @pInvoice_to        VARCHAR(50),
                                                   @pBatch_from        BIGINT,
                                                   @pBatch_to          BIGINT,
                                                   @pInvoiceDate_from  DATETIME,
                                                   @pInvoiceDate_to    DATETIME,
                                                   @pWorkDate_from     DATETIME,
                                                   @pWorkDate_to       DATETIME,
                                                   @pAggregateBy       VARCHAR(50),
                                                   @pOrderBy           VARCHAR(50),
                                                   @peor               BIGINT,
                                                   @pUserId            BIGINT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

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
      IF Object_id('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys;

      IF Object_id('tempdb..#tmpKeys3') IS NOT NULL
        DROP TABLE #tmpKeys3;

	  DECLARE @Sql NVARCHAR(Max);

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmpKeys
        (
           idInvoice_group BIGINT,
           idInvoice       BIGINT,
           idClient        BIGINT
        )

      CREATE INDEX ix_tmpKeys_idInvoice
        ON #tmpKeys(idInvoice)

      CREATE INDEX ix_tmpKeys_idClient
        ON #tmpKeys(idClient)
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
      INSERT #tmpKeys
      SELECT DISTINCT idInvoice_group,
                      idInvoice,
                      idClient
      FROM   (SELECT inv_grp.Invoice_Group_Id AS idInvoice_Group,
                     inv.Invoice_Id           AS idInvoice,
                     cli.Client_Id            AS idClient
              FROM   CapsPay.Pr_Invoice_Group inv_grp
                     INNER JOIN CapsPay.Pr_Invoice inv
                             ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                                AND inv.Is_Deleted = 0
                     INNER JOIN CapsPay.Pa_Batch batch
                             ON inv.Invoice_Id = batch.Invoice_Id
                                AND batch.Is_Deleted = 0
                     --  capture all invoices/batches when a single invoice number/batch is supplied            
                     INNER JOIN CapsPay.Pr_Invoice inv2
                             ON inv_grp.Invoice_Group_Id = inv2.Invoice_Group_Id
                                AND inv2.Is_Deleted = 0
                     INNER JOIN CapsPay.Pa_Batch batch2
                             ON inv2.Invoice_Id = batch2.Invoice_Id
                                AND batch2.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                             ON batch.Batch_Id = tcHed.Batch_Id
                                AND tcHed.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Timecard_Gross tcGross
                             ON tcHed.Timecard_Header_Id = tcGross.Timecard_Header_Id
                                AND tcGross.Is_Deleted = 0
                     INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                             ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                AND sheet.Is_Deleted = 0
                     INNER JOIN CapsPay.Cl_Project proj
                             ON batch.Project_Id = proj.Project_Id
                                AND proj.Is_Deleted = 0
                     INNER JOIN CapsPay.Cl_Client cli
                             ON proj.Client_Id = cli.Client_Id
                                AND cli.Is_Deleted = 0
                     INNER JOIN CapsPay.Ax_Office office
                             ON batch.Office_Id = office.Office_Id
                                AND office.Is_Deleted = 0
              WHERE  inv_grp.Eor_Id = @peor
                     AND ( @pInvoiceGroup_from IS NULL
                            OR ( inv_grp.Invoice_Group_Id >= @pInvoiceGroup_from
                                 AND inv_grp.Invoice_Group_Id <= @pInvoiceGroup_to ) )
                     AND ( @pInvoice_from IS NULL
                            OR ( inv.invoice_num >= @pInvoice_from
                                 AND inv.invoice_num <= @pInvoice_to ) )
                     AND ( @pBatch_from IS NULL
                            OR ( batch.Batch_Id >= @pBatch_from
                                 AND batch.Batch_Id <= @pBatch_to ) )
                     AND ( @pOffice IS NULL
                            OR ( office.Process_Center_Name = @pOffice ) )
                     AND ( @P_Client_Id IS NULL
                            OR (cli.Client_Id IN  (SELECT *
                                                       FROM   #tmp_client_id)) )
                     AND ( @P_Project_Id IS NULL
                            OR ( Proj.project_id IN (SELECT *
                                                          FROM   #tmp_project_id)) )
                     AND ( @pInvoiceDate_from IS NULL
                            OR ( inv_grp.pay_date >= @pInvoiceDate_from
                                 AND inv_grp.pay_date <= @pInvoiceDate_to ) )
                     AND ( @pWorkDate_from IS NULL
                            OR ( tcGross.work_start_date >= @pWorkDate_from
                                 AND tcGross.work_start_date <= @pWorkDate_to ) )
                     AND inv_grp.is_finalized = 1
                     AND inv_grp.Is_Deleted = 0
              UNION ALL
              SELECT inv_grp.Invoice_Group_Id AS idInvoice_Group,
                     inv.Invoice_Id           AS idInvoice,
                     cli.Client_Id            AS idClient
              FROM   CapsPay.Pr_Invoice_Group inv_grp
                     INNER JOIN CapsPay.Pr_Invoice inv
                             ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                                AND inv.Is_Deleted = 0
                     INNER JOIN CapsPay.Pa_Batch batch
                             ON inv.Invoice_Id = batch.Invoice_Id
                                AND batch.Is_Deleted = 0
                     --  capture all invoices/batches when a single invoice number/batch is supplied            
                     INNER JOIN CapsPay.Pr_Invoice inv2
                             ON inv_grp.Invoice_Group_Id = inv2.Invoice_Group_Id
                                AND inv2.Is_Deleted = 0
                     INNER JOIN CapsPay.Pa_Batch batch2
                             ON inv2.Invoice_Id = batch2.Invoice_Id
                                AND batch2.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                             ON batch.Batch_Id = tcHed.Batch_Id
                                AND tcHed.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Expense tce
                             ON tcHed.Timecard_Header_Id = tce.Timecard_Header_Id
                                AND tce.Is_Deleted = 0
                     INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                             ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                AND sheet.Is_Deleted = 0
                     INNER JOIN CapsPay.Cl_Project proj
                             ON batch.Project_Id = proj.Project_Id
                                AND proj.Is_Deleted = 0
                     INNER JOIN CapsPay.Cl_Client cli
                             ON proj.Client_Id = cli.Client_Id
                                AND cli.Is_Deleted = 0
                     INNER JOIN CapsPay.Ax_Office office
                             ON batch.Office_Id = office.Office_Id
                                AND office.Is_Deleted = 0
              WHERE  inv_grp.Eor_Id = @peor
                     AND ( @pInvoiceGroup_from IS NULL
                            OR ( inv_grp.Invoice_Group_Id >= @pInvoiceGroup_from
                                 AND inv_grp.Invoice_Group_Id <= @pInvoiceGroup_to ) )
                     AND ( @pInvoice_from IS NULL
                            OR ( inv.invoice_num >= @pInvoice_from
                                 AND inv.invoice_num <= @pInvoice_to ) )
                     AND ( @pBatch_from IS NULL
                            OR ( batch.Batch_Id >= @pBatch_from
                                 AND batch.Batch_Id <= @pBatch_to ) )
                     AND ( @pOffice IS NULL
                            OR ( office.Process_Center_Name = @pOffice ) )
                     AND ( @P_Client_Id IS NULL
                            OR (cli.Client_Id IN  (SELECT *
                                                       FROM   #tmp_client_id)))
                     AND ( @P_Project_Id IS NULL
                            OR (Proj.project_id IN (SELECT *
                                                          FROM   #tmp_project_id)))
                     AND ( @pInvoiceDate_from IS NULL
                            OR ( inv_grp.pay_date >= @pInvoiceDate_from
                                 AND inv_grp.pay_date <= @pInvoiceDate_to ) )
                     AND ( @pWorkDate_from IS NULL
                            OR ( tce.Expense_Date >= @pWorkDate_from
                                 AND tce.Expense_Date <= @pWorkDate_to ) )
                     AND inv_grp.is_finalized = 1
                     AND inv_grp.Is_Deleted = 0
              UNION ALL
              SELECT inv_grp.Invoice_Group_Id AS idInvoice_Group,
                     inv.Invoice_Id           AS idInvoice,
                     cli.Client_Id            AS idClient
              FROM   CapsPay.Pr_Invoice_Group inv_grp
                     INNER JOIN CapsPay.Pr_Invoice inv
                             ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                                AND inv.Is_Deleted = 0
                     INNER JOIN CapsPay.Pa_Batch batch
                             ON inv.Invoice_Id = batch.Invoice_Id
                                AND batch.Is_Deleted = 0
                     --  capture all invoices/batches when a single invoice number/batch is supplied            
                     INNER JOIN CapsPay.Pr_Invoice inv2
                             ON inv_grp.Invoice_Group_Id = inv2.Invoice_Group_Id
                                AND inv2.Is_Deleted = 0
                     INNER JOIN CapsPay.Pa_Batch batch2
                             ON inv2.Invoice_Id = batch2.Invoice_Id
                                AND batch2.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                             ON batch.Batch_Id = tcHed.Batch_Id
                                AND tcHed.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Other_Pay tcother
                             ON tcHed.Timecard_Header_Id = tcother.Timecard_Header_Id
                                AND tcother.Is_Deleted = 0
                     INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                             ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
                                AND sheet.Is_Deleted = 0
                     INNER JOIN CapsPay.Cl_Project proj
                             ON batch.Project_Id = proj.Project_Id
                                AND proj.Is_Deleted = 0
                     INNER JOIN CapsPay.Cl_Client cli
                             ON proj.Client_Id = cli.Client_Id
                                AND cli.Is_Deleted = 0
                     INNER JOIN CapsPay.Ax_Office office
                             ON batch.Office_Id = office.Office_Id
                                AND office.Is_Deleted = 0
              WHERE  inv_grp.Eor_Id = @peor
                     AND ( @pInvoiceGroup_from IS NULL
                            OR ( inv_grp.Invoice_Group_Id >= @pInvoiceGroup_from
                                 AND inv_grp.Invoice_Group_Id <= @pInvoiceGroup_to ) )
                     AND ( @pInvoice_from IS NULL
                            OR ( inv.invoice_num >= @pInvoice_from
                                 AND inv.invoice_num <= @pInvoice_to ) )
                     AND ( @pBatch_from IS NULL
                            OR ( batch.Batch_Id >= @pBatch_from
                                 AND batch.Batch_Id <= @pBatch_to ) )
                     AND ( @pOffice IS NULL
                            OR ( office.Process_Center_Name = @pOffice ) )
                     AND ( @P_Client_Id IS NULL
                            OR ( (cli.Client_Id IN  (SELECT *
                                                       FROM   #tmp_client_id)) )
                     AND ( @P_Project_Id IS NULL
                            OR (Proj.project_id IN (SELECT *
                                                          FROM   #tmp_project_id))) )
                     AND ( @pInvoiceDate_from IS NULL
                            OR ( inv_grp.pay_date >= @pInvoiceDate_from
                                 AND inv_grp.pay_date <= @pInvoiceDate_to ) )
                     AND ( @pWorkDate_from IS NULL
                            OR ( tcother.Other_Pay_Date >= @pWorkDate_from
                                 AND tcother.Other_Pay_Date <= @pWorkDate_to ) )
                     AND inv_grp.is_finalized = 1
                     AND inv_grp.Is_Deleted = 0
              UNION ALL--  ignore Invoice State if Invoice Group, Invoice Number or Batch is specified (auto report or pre-check stage)
              SELECT inv_grp.Invoice_Group_Id AS idInvoice_Group,
                     inv.Invoice_Id           AS idInvoice,
                     cli.Client_id            AS idClient
              FROM   CapsPay.Pr_Invoice_Group inv_grp
                     INNER JOIN Capspay.Pr_Invoice inv
                             ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                                AND inv.Is_Deleted = 0
                     INNER JOIN CapsPay.Pa_Batch batch
                             ON inv.Invoice_Id = batch.Invoice_Id
                                AND batch.Is_Deleted = 0
                     --  capture all invoices/batches when a single invoice number/batch is supplied            
                     INNER JOIN CapsPay.Pr_Invoice inv2
                             ON inv_grp.Invoice_Group_Id = inv2.Invoice_Group_Id
                                AND inv2.Is_Deleted = 0
                     INNER JOIN CapsPay.Pa_Batch batch2
                             ON inv2.Invoice_Id = batch2.Invoice_Id
                                AND batch2.Is_Deleted = 0
                     INNER JOIN CapsPay.Cl_Project proj
                             ON batch.Project_Id = proj.Project_Id
                                AND proj.Is_Deleted = 0
                     INNER JOIN CapsPay.Cl_Client cli
                             ON proj.Client_Id = cli.Client_Id
                                AND cli.Is_Deleted = 0
              WHERE  inv_grp.Eor_Id = @peor
                     AND ( ( inv_grp.Invoice_Group_Id >= @pInvoiceGroup_from
                             AND inv_grp.Invoice_Group_Id <= @pInvoiceGroup_to
                             AND @pInvoice_from IS NULL )
                            OR ( inv.invoice_num >= @pInvoice_from
                                 AND inv.invoice_num <= @pInvoice_to )
                            OR ( batch.Batch_Id >= @pBatch_from
                                 AND batch.Batch_Id <= @pBatch_to ) )
                     AND inv_grp.Is_Deleted = 0
              UNION ALL --  no gross pay (e.g., fee only invoice)
              SELECT inv_grp.Invoice_Group_Id AS idInvoice_group,
                     inv.Invoice_Id           AS idInvoice,
                     cli.Client_Id            AS idClient
              FROM   CapsPay.Pr_Invoice_Group inv_grp
                     INNER JOIN Capspay.Pr_Invoice inv
                             ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
                                AND inv.Is_Deleted = 0
                     INNER JOIN CapsPay.Pa_Batch batch
                             ON inv.Invoice_Id = batch.Invoice_Id
                                AND batch.Is_Deleted = 0
                     --  capture all invoices/batches when a single invoice number/batch is supplied            
                     INNER JOIN CapsPay.Pr_Invoice inv2
                             ON inv_grp.Invoice_Group_Id = inv2.Invoice_Group_Id
                                AND inv2.Is_Deleted = 0
                     INNER JOIN CapsPay.Pa_Batch batch2
                             ON inv2.Invoice_Id = batch2.Invoice_Id
                                AND batch2.Is_Deleted = 0
                     INNER JOIN CapsPay.Cl_Project proj
                             ON batch.Project_Id = proj.Project_Id
                                AND proj.Is_Deleted = 0
                     INNER JOIN CapsPay.Cl_Client cli
                             ON proj.Client_Id = cli.Client_Id
                                AND cli.Is_Deleted = 0
                     INNER JOIN CapsPay.Ax_Office office
                             ON batch.Office_Id = office.Office_Id
                                AND office.Is_Deleted = 0
              WHERE  inv_grp.Eor_Id = @peor
                     AND ( @pInvoiceGroup_from IS NULL
                            OR ( inv_grp.Invoice_Group_Id >= @pInvoiceGroup_from
                                 AND inv_grp.Invoice_Group_Id <= @pInvoiceGroup_to ) )
                     AND ( @pInvoice_from IS NULL
                            OR ( inv.invoice_num >= @pInvoice_from
                                 AND inv.invoice_num <= @pInvoice_to ) )
                     AND ( @pBatch_from IS NULL
                            OR ( batch.Batch_Id >= @pBatch_from
                                 AND batch.Batch_Id <= @pBatch_to ) )
                     AND ( @pOffice IS NULL
                            OR ( office.Process_Center_Name = @pOffice ) )
                     AND ( @P_Client_Id IS NULL
                            OR (cli.Client_Id IN  (SELECT *
                                                       FROM   #tmp_client_id)) )
                     AND ( @P_Project_Id IS NULL
                            OR (Proj.project_id IN (SELECT *
                                                          FROM   #tmp_project_id)) )
                     AND ( @pInvoiceDate_from IS NULL
                            OR ( inv_grp.pay_date >= @pInvoiceDate_from
                                 AND inv_grp.pay_date <= @pInvoiceDate_to ) )
                     AND inv_grp.is_finalized = 1
                     AND inv_grp.Is_Deleted = 0) k

      --  --------------------------
      --  final resultset
      --  --------------------------
      SELECT office.Process_Center_Name                                         AS Process_Center_Name,
             Isnull(office.Addr_Line_1, '')                                     AS Addr_Line_1,
             Isnull(office.Addr_Line_2, '')                                     AS Addr_Line_2,
             Isnull(office.Addr_City, '')                                       AS Addr_City,
             Isnull(office.Addr_State, '')                                      AS Addr_State,
             Isnull(office.Addr_Zip, '')                                        AS Addr_Zip,
             Isnull(office.Addr_Country, '')                                    AS Addr_Country,
             Isnull(office.phone, '')                                           AS phone,
             Isnull(office.fax, '')                                             AS fax,
             ''                                                                 AS email,
             cli.Client_Id                                                      AS idClient,
             cli.am_customer_num                                                AS am_customer_num,
             CASE
               WHEN Isnull(clAddr.production_company, '') != '' THEN clAddr.production_company
               ELSE cli.client_name
             END                                                                AS Client_Name,
             cont.contract_type                                                 AS client_type,
             Replace(( Stuff((SELECT DISTINCT Concat(',', proj3.Proj_Name)
                              FROM   CapsPay.Cl_Project proj3
                              WHERE  Max(batch.Project_Id) = proj3.Project_Id
                              ORDER  BY Concat(',', proj3.Proj_Name)
                              FOR XML PATH ('')), 1, 1, '') ), '&amp;', '&')    AS Proj_Name,
             Stuff((SELECT DISTINCT Concat(',', proj3.job_number)
                    FROM   CapsPay.Cl_Project proj3
                    WHERE  Max(batch.Project_Id) = proj3.Project_Id
                    ORDER  BY Concat(',', proj3.job_number)
                    FOR XML PATH ('')), 1, 1, '')                               AS job_number,
             Stuff((SELECT DISTINCT Concat(',', batch1.Batch_Id)
                    FROM   CapsPay.Pa_Batch batch1
                    WHERE  Max(inv.Invoice_Id) = batch1.Invoice_Id
                           AND Max(Cast(batch.Is_Deleted AS INT)) = 0
                    ORDER  BY Concat(',', batch1.Batch_Id)
                    FOR XML PATH ('')), 1, 1, '')                               AS batches,
             inv_grp.Invoice_Group_Id                                           AS idInvoice_group,
             inv_grp.pay_date                                                   AS pay_date,
             inv.Invoice_Id                                                     AS idInvoice,
             inv.invoice_num,
             Max(dates.min_work_date)                                           AS min_work_date,
             Max(dates.max_work_date)                                           AS max_work_date,
             Isnull(gross.taxable_gross, 0)                                     AS taxable_gross,
             Isnull(gross.taxable_vacation, 0)                                  AS taxable_vacation,
             Isnull(gross.taxable_holiday, 0)                                   AS taxable_holiday,
             Isnull(gross.corporate_gross, 0)                                   AS corporate_gross,
             Isnull(gross.corporate_vacation, 0)                                AS corporate_vacation,
             Isnull(gross.corporate_holiday, 0)                                 AS corporate_holiday,
             Isnull(gross.total_gross, 0)                                       AS total_gross,
             0.00                                                               AS total_billed,
             Concat(Isnull(usr.first_Name, ''), ' ', Isnull(usr.last_name, '')) AS UserName,
             inv.invoice_num                                                    AS aggregate_by,
             CASE
               WHEN Max(aeor.logo_path) IS NULL
                     OR Max(aeor.logo_path) = '' THEN ''
               ELSE Max(aeor.logo_path)
             END                                                                AS logo_path,
             aeor.corp_name                                                     AS eor_name
      FROM   #tmpKeys
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp
                     ON #tmpKeys.idInvoice_Group = inv_grp.Invoice_Group_Id
                        AND inv_grp.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice inv
                     ON #tmpKeys.idInvoice = inv.Invoice_Id
                        AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Pa_Batch batch
                     ON inv.Invoice_Id = batch.Invoice_Id
                        AND batch.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Project proj
                     ON batch.Project_Id = proj.Project_Id
                        AND proj.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Client cli
                     ON #tmpKeys.idClient = cli.Client_Id
                        AND cli.Is_Deleted = 0
             LEFT JOIN CapsPay.Cl_Client_Billing_Contact clAddr
                    ON cli.Client_Id = clAddr.Client_Id
                       AND clAddr.addr_type = 'P'
                       AND clAddr.Is_Deleted = 0
             INNER JOIN CapsPay.Ax_Office office
                     ON COALESCE(inv_grp.Invoice_Office_Id, batch.Invoice_Office_Id) = office.Office_Id
                        AND office.Is_Deleted = 0
             LEFT JOIN (SELECT Invoice_Id         AS idInvoice,
                               Min(min_work_date) AS min_work_date,
                               Max(max_work_date) AS max_work_date
                        FROM   (SELECT inv1.Invoice_Id,
                                       Min(tcGross.work_start_date) AS min_work_date,
                                       Max(tcGross.work_end_date)   AS max_work_date
                                FROM   #tmpKeys
                                       INNER JOIN CapsPay.Pr_Invoice inv1
                                               ON #tmpKeys.idInvoice = inv1.Invoice_Id
                                                  AND inv1.Is_Deleted = 0
                                       INNER JOIN CapsPay.Pr_Invoice_Group inv_grp
                                               ON inv1.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                                                  AND inv_grp.Is_Deleted = 0
                                       INNER JOIN CapsPay.Pa_Batch batch
                                               ON inv1.Invoice_Id = batch.Invoice_Id
                                                  AND batch.Is_Deleted = 0
                                       INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                                               ON batch.Batch_Id = tcHed.Batch_Id
                                                  AND tcHed.Is_Deleted = 0
                                       INNER JOIN CapsPay.Tc_Timecard_Gross tcGross
                                               ON tcHed.Timecard_Header_Id = tcGross.Timecard_Header_Id
                                                  AND tcGross.Is_Deleted = 0
                                GROUP  BY inv1.Invoice_Id
                                UNION ALL
                                SELECT inv1.Invoice_Id,
                                       Min(tce.Expense_Date) AS min_work_date,
                                       Max(tce.Expense_Date) AS max_work_date
                                FROM   #tmpKeys
                                       INNER JOIN CapsPay.Pr_Invoice inv1
                                               ON #tmpKeys.idInvoice = inv1.Invoice_Id
                                                  AND inv1.Is_Deleted = 0
                                       INNER JOIN CapsPay.Pr_Invoice_Group inv_grp
                                               ON inv1.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                                                  AND inv_grp.Is_Deleted = 0
                                       INNER JOIN CapsPay.Pa_Batch batch
                                               ON inv1.Invoice_Id = batch.Invoice_Id
                                                  AND batch.Is_Deleted = 0
                                       INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                                               ON batch.Batch_Id = tcHed.Batch_Id
                                                  AND tcHed.Is_Deleted = 0
                                       INNER JOIN CapsPay.Tc_Expense tce
                                               ON tcHed.Timecard_Header_Id = tce.Timecard_Header_Id
                                                  AND tce.Is_Deleted = 0
                                GROUP  BY inv1.Invoice_Id
                                UNION ALL
                                SELECT inv1.Invoice_Id,
                                       Min(tcOther.Other_Pay_Date) AS min_work_date,
                                       Max(tcOther.Other_Pay_Date) AS max_work_date
                                FROM   #tmpKeys
                                       INNER JOIN CapsPay.Pr_Invoice inv1
                                               ON #tmpKeys.idInvoice = inv1.Invoice_Id
                                                  AND inv1.Is_Deleted = 0
                                       INNER JOIN CapsPay.Pr_Invoice_Group inv_grp
                                               ON inv1.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                                                  AND inv_grp.Is_Deleted = 0
                                       INNER JOIN CapsPay.Pa_Batch batch
                                               ON inv1.Invoice_Id = batch.Invoice_Id
                                                  AND batch.Is_Deleted = 0
                                       INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                                               ON batch.Batch_Id = tcHed.Batch_Id
                                                  AND tcHed.Is_Deleted = 0
                                       INNER JOIN CapsPay.Tc_Other_Pay tcOther
                                               ON tcHed.Timecard_Header_Id = tcOther.Timecard_Header_Id
                                                  AND tcOther.Is_Deleted = 0
                                GROUP  BY inv1.Invoice_Id)zz
                        GROUP  BY Invoice_Id) dates
                    ON inv.Invoice_Id = dates.idInvoice
             LEFT JOIN (SELECT Invoice_Id                 AS idInvoice,
                               Min(CASE
                                     WHEN is_negative_adjustment = 1 THEN NULL
                                     ELSE min_work_date
                                   END)                   AS min_work_date,
                               Max(CASE
                                     WHEN is_negative_adjustment = 1 THEN NULL
                                     ELSE max_work_date
                                   END)                   AS max_work_date,
                               Sum(CASE
                                     WHEN Isnull(is_corp, 0) = 0
                                          AND NOT( Isnull(is_holiday, 0) = 1
                                                    OR Isnull(is_vacation, 0) = 1 ) THEN Isnull(pay_amount, 0)
                                     ELSE 0
                                   END)                   AS taxable_gross,
                               Sum(CASE
                                     WHEN Isnull(is_corp, 0) = 0
                                          AND Isnull(is_vacation, 0) = 1 THEN Isnull(pay_amount, 0)
                                     ELSE 0
                                   END)                   AS taxable_vacation,
                               Sum(CASE
                                     WHEN Isnull(is_corp, 0) = 0
                                          AND Isnull(is_holiday, 0) = 1 THEN Isnull(pay_amount, 0)
                                     ELSE 0
                                   END)                   AS taxable_holiday,
                               Sum(CASE
                                     WHEN Isnull(is_corp, 0) = 1
                                          AND NOT( Isnull(is_holiday, 0) = 1
                                                    OR Isnull(is_vacation, 0) = 1 ) THEN Isnull(pay_amount, 0)
                                     ELSE 0
                                   END)                   AS corporate_gross,
                               Sum(CASE
                                     WHEN Isnull(is_corp, 0) = 1
                                          AND Isnull(is_vacation, 0) = 1 THEN Isnull(pay_amount, 0)
                                     ELSE 0
                                   END)                   AS corporate_vacation,
                               Sum(CASE
                                     WHEN Isnull(is_corp, 0) = 1
                                          AND Isnull(is_holiday, 0) = 1 THEN Isnull(pay_amount, 0)
                                     ELSE 0
                                   END)                   AS corporate_holiday,
                               Sum(Isnull(pay_amount, 0)) AS total_gross
                        FROM   (SELECT inv.Invoice_Id,
                                       Iif(eor.Employee_Type_Id = 2, 1, 0)     AS Is_Corp,
                                       payType.Is_Holiday,
                                       payType.Is_Vacation,
                                       Isnull(tcAdj.Is_Negative_Adjustment, 0) AS Is_Negative_Adjustment,
                                       Min(tcGross.Work_Start_Date)            AS min_work_date,
                                       Max(tcGross.Work_End_Date)              AS max_work_date,
									   tcgross.Pay_Type_Id,
                                       ROUND(Sum(Isnull(tcGross.G_Gross, 0)),2)         AS pay_amount
                                FROM   #tmpKeys
                                       INNER JOIN CapsPay.Pr_Invoice inv
                                               ON #tmpKeys.idInvoice = inv.Invoice_Id
                                                  AND inv.Is_Deleted = 0
                                       INNER JOIN CapsPay.Pr_Invoice_Group inv_grp
                                               ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                                                  AND inv_grp.Is_Deleted = 0
                                       INNER JOIN CapsPay.Pa_Batch batch
                                               ON inv.Invoice_Id = batch.Invoice_Id
                                                  AND batch.Is_Deleted = 0
                                       INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                                               ON batch.Batch_Id = tcHed.Batch_Id
                                                  AND tcHed.Is_Deleted = 0
                                       LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcAdj
                                              ON tcHed.Timecard_Header_Id = tcAdj.Timecard_Header_Adjustment_Id
                                                 AND tcAdj.Is_Deleted = 0
                                       INNER JOIN CapsPay.Tc_Timecard_Gross tcGross
                                               ON tcHed.Timecard_Header_Id = tcGross.Timecard_Header_Id
                                                  AND tcGross.Is_Deleted = 0
                                       INNER JOIN CapsPay.Pr_Pay_Type payType
                                               ON tcGross.Pay_Type_Id = payType.Pay_Type_Id
                                                  AND payType.Is_Deleted = 0
                                       INNER JOIN CapsPay.Eo_Eor_Employee eor
                                               ON tcHed.Eor_Employee_Id = eor.Eor_Employee_Id
                                                  AND eor.Is_Deleted = 0
                                WHERE  payType.is_misc = 0
                                       AND payType.is_taxable = 1
                                GROUP  BY inv.Invoice_Id,
                                          Iif(eor.Employee_Type_Id = 2, 1, 0),
                                          payType.Is_Holiday,
                                          payType.Is_Vacation,
                                          Isnull(tcAdj.Is_Negative_Adjustment, 0),
										  tcgross.Pay_Type_Id
                                UNION ALL
                                SELECT inv.Invoice_Id,
                                       Iif(eor.Employee_Type_Id = 2, 1, 0)     AS is_corp,
                                       tce.Is_Holiday,
                                       tce.Is_Vacation,
                                       Isnull(tcAdj.Is_Negative_Adjustment, 0) AS Is_Negative_Adjustment,
                                       Min(tce.Expense_Date)                   AS min_work_date,
                                       Max(tce.Expense_Date)                   AS max_work_date,
									   tce.Pay_Type_Id,
                                       ROUND(Sum(Isnull(tce.Expense_Amount, 0)),2)      AS pay_amount
                                FROM   #tmpKeys
                                       INNER JOIN CapsPay.Pr_Invoice inv
                                               ON #tmpKeys.idInvoice = inv.Invoice_Id
                                                  AND inv.Is_Deleted = 0
                                       INNER JOIN CapsPay.Pr_Invoice_Group inv_grp
                                               ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                                                  AND inv_grp.Is_Deleted = 0
                                       INNER JOIN CapsPay.Pa_Batch batch
                                               ON inv.Invoice_Id = batch.Invoice_Id
                                                  AND batch.Is_Deleted = 0
                                       INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                                               ON batch.Batch_Id = tcHed.Batch_Id
                                                  AND tcHed.Is_Deleted = 0
                                       LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcAdj
                                              ON tcHed.Timecard_Header_Id = tcAdj.Timecard_Header_Adjustment_Id
                                                 AND tcAdj.Is_Deleted = 0
                                       INNER JOIN CapsPay.Tc_Expense tce
                                               ON tcHed.Timecard_Header_Id = tce.Timecard_Header_Id
                                                  AND tce.Is_Deleted = 0
                                       INNER JOIN CapsPay.Eo_Eor_Employee eor
                                               ON tcHed.Eor_Employee_Id = eor.Eor_Employee_Id
                                                  AND eor.Is_Deleted = 0
                                WHERE  tce.is_misc = 0
                                       AND tce.is_taxable = 1
                                GROUP  BY inv.Invoice_Id,
                                          Iif(eor.Employee_Type_Id = 2, 1, 0),
                                          tce.Is_Holiday,
                                          tce.Is_Vacation,
                                          Isnull(tcAdj.Is_Negative_Adjustment, 0),
										  tce.Pay_Type_Id
                                UNION ALL
                                SELECT inv.Invoice_Id,
                                       Iif(eor.Employee_Type_Id = 2, 1, 0)           AS is_corp,
                                       tcOther.Is_Holiday,
                                       tcOther.Is_Vacation,
                                       Isnull(tcAdj.Is_Negative_Adjustment, 0)       AS Is_Negative_Adjustment,
                                       Min(tcOther.Other_Pay_Date)                   AS min_work_date,
                                       Max(tcOther.Other_Pay_Date)                   AS max_work_date,
									   tcOther.Pay_Type_Id,
                                       ROUND(Sum(Isnull(tcOther.Other_Pay_Total_Gross, 0)),2) AS pay_amount
                                FROM   #tmpKeys
                                       INNER JOIN CapsPay.Pr_Invoice inv
                                               ON #tmpKeys.idInvoice = inv.Invoice_Id
                                                  AND inv.Is_Deleted = 0
                                       INNER JOIN CapsPay.Pr_Invoice_Group inv_grp
                                               ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                                                  AND inv_grp.Is_Deleted = 0
                                       INNER JOIN CapsPay.Pa_Batch batch
                                               ON inv.Invoice_Id = batch.Invoice_Id
                                                  AND batch.Is_Deleted = 0
                                       INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                                               ON batch.Batch_Id = tcHed.Batch_Id
                                                  AND tcHed.Is_Deleted = 0
                                       LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcAdj
                                              ON tcHed.Timecard_Header_Id = tcAdj.Timecard_Header_Adjustment_Id
                                                 AND tcAdj.Is_Deleted = 0
                                       INNER JOIN CapsPay.Tc_Other_Pay tcOther
                                               ON tcHed.Timecard_Header_Id = tcOther.Timecard_Header_Id
                                                  AND tcOther.Is_Deleted = 0
                                       INNER JOIN CapsPay.Eo_Eor_Employee eor
                                               ON tcHed.Eor_Employee_Id = eor.Eor_Employee_Id
                                                  AND eor.Is_Deleted = 0
                                WHERE  tcOther.is_misc = 0
                                       AND tcOther.is_taxable = 1
                                GROUP  BY inv.Invoice_Id,
                                          Iif(eor.Employee_Type_Id = 2, 1, 0),
                                          tcOther.Is_Holiday,
                                          tcOther.Is_Vacation,
                                          Isnull(tcAdj.Is_Negative_Adjustment, 0),
										  tcOther.Pay_Type_Id)zz
                        GROUP  BY Invoice_Id) gross
                    ON inv.Invoice_Id = gross.idInvoice
             INNER JOIN CapsPay.Aa_Eor aeor
                     ON inv_grp.Eor_Id = aeor.Eor_Id
                        AND aeor.Is_Deleted = 0
             LEFT JOIN CapsPay.Sys_Security_User usr
                    ON usr.Security_User_Id = @pUserId
             INNER JOIN CapsPay.Hg_Contract_Type cont
                     ON proj.Contract_Type_Id = cont.Contract_Type_Id
      GROUP  BY inv.invoice_num,
                office.Process_Center_Name,
                Isnull(office.Addr_Line_1, ''),
                Isnull(office.Addr_Line_2, ''),
                Isnull(office.Addr_City, ''),
                Isnull(office.Addr_State, ''),
                Isnull(office.Addr_Zip, ''),
                Isnull(office.Addr_Country, ''),
                Isnull(office.phone, ''),
                Isnull(office.fax, ''),
                cli.Client_Id,
                cli.am_customer_num,
                cont.contract_type,
                CASE
                  WHEN Isnull(clAddr.production_company, '') != '' THEN clAddr.production_company
                  ELSE cli.client_name
                END,
                inv_grp.Invoice_Group_Id,
                inv_grp.pay_date,
                inv.Invoice_ID,
                inv.invoice_num,
                Isnull(gross.taxable_gross, 0),
                Isnull(gross.taxable_vacation, 0),
                Isnull(gross.taxable_holiday, 0),
                Isnull(gross.corporate_gross, 0),
                Isnull(gross.corporate_vacation, 0),
                Isnull(gross.corporate_holiday, 0),
                Isnull(gross.total_gross, 0),
                Concat(Isnull(usr.first_Name, ''), ' ', Isnull(usr.last_name, '')),
                inv.invoice_num,
                aeor.corp_name
      ORDER  BY inv.invoice_num

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF Object_id('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys;

      IF Object_id('tempdb..#tmpKeys3') IS NOT NULL
        DROP TABLE #tmpKeys3;
  ----------------------------------------------------------------------------------------------------
  END 

  GO


