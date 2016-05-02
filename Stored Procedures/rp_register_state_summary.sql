DROP PROCEDURE [CapsPay].[rp_register_state_summary]

Go

CREATE PROCEDURE [CapsPay].[rp_register_state_summary] @P_Office             TINYINT,
                                                       @P_Client_From        VARCHAR(50),
                                                       @P_Client_To          VARCHAR(50),
                                                       @P_Project_From       VARCHAR(45),
                                                       @P_Project_To         VARCHAR(45),
                                                       @P_Prod_Job_From      VARCHAR(50),
                                                       @P_Prod_Job_To        VARCHAR(50),
                                                       @P_Invoice_Group_From BIGINT,
                                                       @P_Invoice_Group_To   BIGINT,
                                                       @P_Invoice_From       BIGINT,
                                                       @P_Invoice_To         BIGINT,
                                                       @P_Batch_From         BIGINT,
                                                       @P_Batch_To           BIGINT,
                                                       @P_Ssn_From           VARCHAR(10),
                                                       @P_Ssn_To             VARCHAR(10),
                                                       @P_Invoice_Date_From  DATE,
                                                       @P_Invoice_Date_To    DATE,
                                                       @P_Work_Date_From     DATE,
                                                       @P_Work_Date_To       DATE,
                                                       @P_Check_Date_From    DATE,
                                                       @P_Check_Date_To      DATE,
                                                       @P_Aggregate_By       VARCHAR(50),
                                                       @P_Eor                TINYINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      ----------------------------------------------------------------------------------------------------
      -- Temp tables   
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmpkeys
        (
           pay_sheet_id       BIGINT,
           timecard_header_id BIGINT
        )

      --  
      --  keys
      --  
      INSERT #tmpkeys
      SELECT     pcGross.pay_sheet_id,
                 pcGross.timecard_header_id
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.idinvoice_group = inv.idinvoice_group
                                           AND inv.deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.idinvoice = batch.idinvoice
                                           AND batch.deleted = 0
      --  capture all invoices/batches when a single invoice number/batch is supplied            
      INNER JOIN Capspay.Pr_Invoice inv2 ON inv_grp.idinvoice_group = inv2.idinvoice_group
                                            AND inv2.deleted = 0
      INNER JOIN Capspay.Pa_Batch batch2 ON inv2.idinvoice = batch2.idinvoice
                                            AND batch2.deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON inv_grp.idproject = proj.idproject
                                            AND proj.deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON inv_grp.idclient = cli.idclient
                                          AND cli.deleted = 0
      INNER JOIN Capspay.Ax_Office office ON batch2.idoffice = office.idoffice
                                             AND office.deleted = 0
      INNER JOIN Capspay.Pc_Pay_Card payCard ON batch2.idbatch = payCard.idbatch
                                                AND payCard.deleted = 0
      INNER JOIN Capspay.Pc_Pay_Card_Gross pcGross ON payCard.idpay_card = pcGross.idpay_card
                                                      AND pcGross.deleted = 0
      -- Added by Peter Sperling on 8/7/12 to eliminate rows associated to deleted pay cards
      INNER JOIN Capspay.Pc_Pay_Card pc ON pcGross.idpay_card = pc.idpay_card
                                           AND pc.deleted = 0
      -- End       
      INNER JOIN Capspay.Em_Project_Employee proj_emp ON pcGross.idproject_employee = proj_emp.idproject_employee
      --    AND proj_emp.Deleted = 0
      INNER JOIN Capspay.Em_Employee emp ON proj_emp.idemployee = emp.idemployee
      --    AND emp.Deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON pcGross.ideor_employee = eor_emp.ideor_employee
      --    AND eor_emp.Deleted = 0
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliProd ON pcGross.idclient_prod_job_num = cliProd.idclient_prod_job_num
                                                           AND cliProd.deleted = 0
      WHERE      inv_grp.ideor = @P_Eor
                 AND (@P_Invoice_Group_From IS NULL
                       OR (inv_grp.idinvoice_group >= @P_Invoice_Group_From
                           AND inv_grp.idinvoice_group <= @P_Invoice_Group_To))
                 AND (@P_Invoice_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_From
                           AND inv.invoice_num <= @P_Invoice_To))
                 AND (@P_Batch_From IS NULL
                       OR (batch.idbatch >= @P_Batch_From
                           AND batch.idbatch <= @P_Batch_To))
                 AND (@P_Ssn_From IS NULL
                       OR (eor_emp.ssn >= @P_Ssn_From
                           AND eor_emp.ssn <= @P_Ssn_To))
                 AND (@P_Office IS NULL
                       OR (office.process_center_name = @P_Office))
                 AND (@P_Client_From IS NULL
                       OR (cli.am_customer_num >= @P_Client_From
                           AND cli.am_customer_num <= @P_Client_To))
                 AND (@P_Project_From IS NULL
                       OR (proj.proj_name >= @P_Project_From
                           AND proj.proj_name <= @P_Project_To))
                 AND ((@P_Prod_Job_From IS NULL
                        OR (cliProd.prod_job_num >= @P_Prod_Job_From
                            AND cliProd.prod_job_num <= @P_Prod_Job_To))
                       OR (@P_Aggregate_By = 'CPJN'
                           AND @P_Prod_Job_From = ''
                           AND pcGross.idclient_prod_job_num IS NULL))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (inv_grp.pay_date >= @P_Invoice_Date_From
                           AND inv_grp.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Work_Date_From IS NULL
                       OR (pcGross.work_start_date >= @P_Work_Date_From
                           AND pcGross.work_start_date <= @P_Work_Date_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (inv_grp.pay_date >= @P_Check_Date_From
                           AND inv_grp.pay_date <= @P_Check_Date_To))
                 AND (inv_grp.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_From IS NOT NULL
                            AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                            OR (@P_Invoice_From IS NOT NULL
                                AND @P_Invoice_From = @P_Invoice_To)
                            OR (@P_Batch_From IS NOT NULL
                                AND @P_Batch_From = @P_Batch_To)))
                 AND inv_grp.deleted = 0
      GROUP      BY
        pcGross.timecard_header_id,
        pcGross.pay_sheet_id

      --  taxable and non-taxable gross earnings by Work State
      SELECT     pcGross.work_state,
                 SUM(CASE
                       WHEN isnull(payCard.is_corp, 0) = 0
                            AND isnull(pcGross.is_taxable, 1) = 1 THEN
                         isnull(pcGross.pay_amount, 0)
                       ELSE
                         0
                     END) AS taxable_gross,
                 SUM(CASE
                       WHEN isnull(pcGross.is_taxable, 1) = 0 THEN
                         isnull(pcGross.pay_amount, 0)
                       ELSE
                         0
                     END) AS nontaxable_gross,
                 SUM(CASE
                       WHEN isnull(payCard.is_corp, 0) = 1
                            AND isnull(pcGross.is_taxable, 1) = 1 THEN
                         isnull(pcGross.pay_amount, 0)
                       ELSE
                         0
                     END) AS corporate_gross,
                 SUM(isnull(pcGross.pay_amount, 0)) AS total_gross
      FROM       #tmpkeys
      INNER JOIN Pc_Pay_Card payCard ON #tmpkeys.timecard_header_id = payCard.timecard_header_id
                                        AND payCard.deleted = 0
      INNER JOIN Pc_Pay_Card_Gross pcGross ON #tmpkeys.timecard_header_id = pcGross.timecard_header_id
                                              AND pcGross.deleted = 0
      GROUP      BY
        pcGross.work_state
      ORDER      BY
        pcGross.work_state

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables   
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys
  ----------------------------------------------------------------------------------------------------
  END

Go 
