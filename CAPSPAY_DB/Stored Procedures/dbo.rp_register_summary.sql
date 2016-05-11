SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE [dbo].[rp_register_summary] @pOffice            VARCHAR(50),
                                            @pClient_from       VARCHAR(50),
                                            @pClient_to         VARCHAR(50),
                                            @pProject_from      VARCHAR(1000),
                                            @pProject_to        VARCHAR(1000),
                                            @pCPJob_from        VARCHAR(50),
                                            @pCPJob_to          VARCHAR(50),
                                            @pInvoiceGroup_from VARCHAR(50),
                                            @pInvoiceGroup_to   VARCHAR(50),
                                            @pInvoice_from      VARCHAR(50),
                                            @pInvoice_to        VARCHAR(50),
                                            @pBatch_from        VARCHAR(50),
                                            @pBatch_to          VARCHAR(50),
                                            @pSSN_from          VARCHAR(50),
                                            @pSSN_to            VARCHAR(50),
                                            @pInvoiceDate_from  VARCHAR(50),
                                            @pInvoiceDate_to    VARCHAR(50),
                                            @pWorkDate_from     VARCHAR(50),
                                            @pWorkDate_to       VARCHAR(50),
                                            @pCheckDate_from    VARCHAR(50),
                                            @pCheckDate_to      VARCHAR(50),
                                            @pAggregateBy       VARCHAR(50),
                                            @pOrderBy           VARCHAR(50),
                                            @peor               BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAY_PAYROLL
      --
      -- Description: Returns payroll register summary for a range of parameters
      --
      -- Params:      see above
      --
      -- Test:       
  /*
  CALL rp_register_summary (
      null, -- office
      null, -- client
      null, 
      null, -- project
      null,
      null, -- CPjob
      null,
      null, -- invoice group
      null,
      null, -- invoice
      null,
      24897, -- batch
      24897,
      null, -- SSN
      null,
      null, -- Invoice Date
      null, 
      null, -- Work Date
      null,
      null, -- Check Date
      null,
      null, -- Aggregate By
      null, -- Order By
      1);   -- EOR
  */
      -- History: 11/09/2011 - Manus Dennison
      --              Created SP
      --          11/17/2011 - Manus Dennison
      --              Updated JOINS
      --          12/01/2011 - Manus Dennison
      --              Updated JOINS to optimize
      --          03/15/2012 - Manus
      --              Deduction schema change
      --          04/25/2012 - Manus
      --              Corrections to JOINs causing duplicates
      --          5/18/2012 - Manus
      --              Emp No/SSN change; ps_garnishment;
      --          5/30/2012 - Manus
      --              remove 0 $ rows
      --          7/6/2012 - Manus    
      --              tweaks for consolidated batch grouping
      --          8/7/2012 - Peter Sperling 
      --              added inner join to pc_pay_card to eliminate rows associated to deleted pay cards
      --          8/31/2012 - Manus 
      --              add grouping by State
      --          10/4/2012 - Manus
      --              replace Job with CPJob param
      --          10/29/2012 - Manus
      --              fix duplicates on eor_tax
      --          11/30/2012 - Manus
      --              Supp taxes
      --			5/7/2013 - Manus
      --				remove 'Deleted' filter on proj_emp, emp and eor_emp joins
      --			5/15/2013 - Manus
      --				allow for a NULL CPJN when running by CPJN
      --			8/22/2013 - Manus
      --				--1920: "All the Child Trust/Garnishment deductions should be grouped together..."
      --			9/7/2013 - Manus
      --				fiter on invoice state (sent to acc.) 
      --			09/26/2013 - Manus
      --				performance tweaks  
      --			11/20/2013 - Manus
      --				for void/adjustments ignore the negative paycard(s) (VOID)  
      --			12/19/2013 - Manus
      --				--2251: split out deductions by ded type
      --			12/28/2013 - Manus
      --				remove filters for adjustments (Deepthi email "Testing Adj")
      -- --------------------------------------------------------------------------------
	
	----------------------------------------------------------------------------------------------------
	-- Temp tables
      IF OBJECT_ID('tempdb..#tmpTable') IS NOT NULL
        DROP TABLE #tmpTable

      IF OBJECT_ID('tempdb..#tmpTable2') IS NOT NULL
        DROP TABLE #tmpTable2

      IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL
        DROP TABLE #tmpResult

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys

      IF OBJECT_ID('tempdb..#tmpKeysPS') IS NOT NULL
        DROP TABLE #tmpKeysPS
	----------------------------------------------------------------------------------------------------

      CREATE TABLE #tmpKeys
        (
           idPay_sheet            BIGINT,
           idTimecard_header      BIGINT,
           is_delete_zero_rows_ok SMALLINT
        )

      CREATE TABLE #tmpKeysPS
        (
           idPay_sheet            BIGINT,
           is_delete_zero_rows_ok SMALLINT
        )

      CREATE TABLE #tmpResult
        (
           idtable              BIGINT IDENTITY,
           idPay_sheet          BIGINT NOT NULL,
           rowNum               BIGINT,
           pay_type_order       VARCHAR(10),
           pay_type_code        VARCHAR(150),
           pay_state            VARCHAR(20),
           pay_units            DECIMAL(10, 4),
           pay_rate             DECIMAL(20, 6),
           pay_gross            DECIMAL(10, 2),
           pay_taxable_gross    DECIMAL(10, 2),
           pay_nontaxable_gross DECIMAL(10, 2),
           pay_taxable_units    DECIMAL(10, 2),
           pay_nontaxable_units DECIMAL(10, 2),
           ded_type_code        VARCHAR(150),
           ded_pay_state        VARCHAR(20),
           ded_units            DECIMAL(10, 4),
           ded_rate             DECIMAL(10, 4),
           ded_gross            DECIMAL(10, 2),
           PRIMARY KEY(idtable)
        )

      CREATE TABLE #tmpTable
        (
           idtable              BIGINT IDENTITY,
           idPay_sheet          BIGINT,
           tx_type              VARCHAR(10),
           rowNum               BIGINT NULL,
           pay_type_code        VARCHAR(150),
           pay_state            VARCHAR(20),
           pay_units            DECIMAL(10, 4),
           pay_rate             DECIMAL(20, 6),
           sort_order           BIGINT,
           pay_gross            DECIMAL(10, 2),
           pay_taxable_gross    DECIMAL(10, 2),
           pay_nontaxable_gross DECIMAL(10, 2),
           pay_taxable_units    DECIMAL(10, 2),
           pay_nontaxable_units DECIMAL(10, 2),
           PRIMARY KEY(idtable)
        )

      INSERT #tmpKeys
      SELECT DISTINCT
             pcGross.idPay_sheet,
             pcGross.idTimecard_header,
             CASE
               WHEN (MAX(payCard.is_void_check) = 1
                     AND MAX(payCard.adjustment_type) != 'CREDIT_DEBIT') THEN
                 0
               ELSE
                 1
             END AS is_delete_zero_rows_ok
      FROM   pr_invoice_group inv_grp
             INNER JOIN pr_invoice inv ON inv_grp.idInvoice_group = inv.idInvoice_group
                                          AND inv.deleted = 0
             INNER JOIN pa_batch batch ON inv.idInvoice = batch.idInvoice
                                          AND batch.Deleted = 0
             --  capture all invoices/batches when a single invoice number/batch is supplied            
             INNER JOIN pr_invoice inv2 ON inv_grp.idInvoice_group = inv2.idInvoice_group
                                           AND inv2.deleted = 0
             INNER JOIN pa_batch batch2 ON inv2.idInvoice = batch2.idInvoice
                                           AND batch2.Deleted = 0
             INNER JOIN cl_project proj ON inv_grp.idProject = proj.idProject
                                           AND proj.Deleted = 0
             INNER JOIN cl_client cli ON inv_grp.idClient = cli.idClient
                                         AND cli.Deleted = 0
             INNER JOIN ax_office office ON batch2.idOffice = office.idOffice
                                            AND office.deleted = 0
             INNER JOIN pc_pay_card payCard ON batch2.idBatch = payCard.idBatch
                                               AND payCard.Deleted = 0
             INNER JOIN pc_pay_card_gross pcGross ON payCard.idPay_card = pcGross.idPay_card
                                                     AND pcGross.deleted = 0
             -- Added by Peter Sperling on 8/7/12 to eliminate rows associated to deleted pay cards
             INNER JOIN pc_pay_card pc ON pcGross.idPay_card = pc.idPay_card
                                          AND pc.Deleted = 0
             -- End       
             INNER JOIN em_project_employee proj_emp ON pcGross.idProject_employee = proj_emp.idproject_employee
             --    AND proj_emp.Deleted = 0
             INNER JOIN em_employee emp ON proj_emp.idEmployee = emp.idEmployee
             --    AND emp.Deleted = 0
             INNER JOIN eo_eor_employee eor_emp ON pcGross.ideor_employee = eor_emp.ideor_employee
             --    AND eor_emp.Deleted = 0
             LEFT JOIN cl_client_prod_job_num cliProd ON pcGross.idclient_prod_job_num = cliProd.idclient_prod_job_num
                                                         AND cliProd.deleted = 0
      WHERE  inv_grp.ideor = @peor
             AND (@pInvoiceGroup_from IS NULL
                   OR (inv_grp.idInvoice_group >= @pInvoiceGroup_from
                       AND inv_grp.idInvoice_group <= @pInvoiceGroup_to))
             AND (@pInvoice_from IS NULL
                   OR (inv.invoice_num >= @pInvoice_from
                       AND inv.invoice_num <= @pInvoice_to))
             AND (@pBatch_from IS NULL
                   OR (batch.idBatch >= @pBatch_from
                       AND batch.idBatch <= @pBatch_to))
             AND (@pSSN_from IS NULL
                   OR (eor_emp.SSN >= @pSSN_from
                       AND eor_emp.SSN <= @pSSN_to))
             AND (@pOffice IS NULL
                   OR (office.Process_Center_Name = @pOffice))
             AND (@pClient_from IS NULL
                   OR (cli.am_customer_num >= @pClient_from
                       AND cli.am_customer_num <= @pClient_to))
             AND (@pProject_from IS NULL
                   OR (proj.proj_name >= @pProject_from
                       AND proj.proj_name <= @pProject_to))
             AND ((@pCPJob_from IS NULL
                    OR (cliProd.prod_job_num >= @pCPJob_from
                        AND cliProd.prod_job_num <= @pCPJob_to))
                   OR (@pAggregateBy = 'CPJN'
                       AND @pCPJob_from = ''
                       AND pcGross.idclient_prod_job_num IS NULL))
             AND (@pInvoiceDate_from IS NULL
                   OR (inv_grp.pay_date >= @pInvoiceDate_from
                       AND inv_grp.pay_date <= @pInvoiceDate_to))
             AND (@pWorkDate_from IS NULL
                   OR (pcGross.work_start_date >= @pWorkDate_from
                       AND pcGross.work_start_date <= @pWorkDate_to))
             AND (@pCheckDate_from IS NULL
                   OR (inv_grp.pay_date >= @pCheckDate_from
                       AND inv_grp.pay_date <= @pCheckDate_to))
             AND (inv_grp.is_sent_to_accounting = 1
                   OR ((@pInvoiceGroup_from IS NOT NULL
                        AND @pInvoiceGroup_from = @pInvoiceGroup_to)
                        OR (@pInvoice_from IS NOT NULL
                            AND @pInvoice_from = @pInvoice_to)
                        OR (@pBatch_from IS NOT NULL
                            AND @pBatch_from = @pBatch_to)))
             AND inv_grp.deleted = 0
      GROUP  BY
        pcGross.idTimecard_header,
        pcGross.idPay_sheet

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      INSERT #tmpKeysPS
      SELECT DISTINCT
             idPay_sheet,
             is_delete_zero_rows_ok
      FROM   #tmpKeys

      --  ---------------------------
      --  Look for records in each transaction type
      --  ---------------------------
      --  
      --  Gross - earnings
      --
      INSERT INTO #tmpTable
                  (idPay_sheet,
                   tx_type,
                   pay_type_code,
                   pay_state,
                   pay_units,
                   pay_rate,
                   sort_order,
                   pay_gross,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT 0 AS idPay_sheet,
             'PAY' AS tx_type,
             payType.description AS payment_type,
             pcGross.work_state AS pay_state,
             SUM(isnull(pcGross.pay_units, 0)) AS pay_units,
             0 AS pay_rate,-- pcGross.calc_rate AS pay_rate,
             CASE
               WHEN isnull(payType.sort_order, 0) = 0 THEN
                 9999
               ELSE
                 payType.sort_order
             END AS sort_order,
             SUM(isnull(pcGross.pay_amount, 0)) AS pay_gross,
             SUM(CASE
                   WHEN isnull(pcGross.is_taxable, 1) = 1 THEN
                     isnull(pcGross.pay_amount, 0)
                   ELSE
                     0
                 END) AS pay_taxable_gross,
             SUM(CASE
                   WHEN isnull(pcGross.is_taxable, 1) = 0 THEN
                     isnull(pcGross.pay_amount, 0)
                   ELSE
                     0
                 END) AS pay_nontaxable_gross,
             SUM(CASE
                   WHEN isnull(pcGross.is_taxable, 1) = 1 THEN
                     isnull(pcGross.pay_units, 0)
                   ELSE
                     0
                 END) AS pay_taxable_units,
             SUM(CASE
                   WHEN isnull(pcGross.is_taxable, 1) = 0 THEN
                     isnull(pcGross.pay_units, 0)
                   ELSE
                     0
                 END) AS pay_nontaxable_units
      FROM   #tmpKeys
             INNER JOIN pc_pay_card payCard ON #tmpKeys.idTimecard_header = payCard.idTimecard_header
                                               AND payCard.Deleted = 0
             INNER JOIN pc_pay_card_gross pcGross ON payCard.idTimecard_header = pcGross.idTimecard_header
                                                     AND pcGross.deleted = 0
             INNER JOIN pr_pay_type payType ON pcGross.idPay_type = payType.idPay_type
      GROUP  BY
        payType.description,
        pcGross.work_state,
        CASE
          WHEN isnull(payType.sort_order, 0) = 0 THEN
            9999
          ELSE
            payType.sort_order
        END,
        payType.description,
        pcGross.work_state
      ORDER  BY
        sort_order,
        payment_type,
        pay_state

      --  
      --  Deductions - Tax
      --
      INSERT INTO #tmpTable
                  (idPay_sheet,
                   tx_type,
                   pay_type_code,
                   pay_state,
                   pay_units,
                   pay_rate,
                   sort_order,
                   pay_gross,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT 0 AS idPay_sheet,
             'DED' AS tx_type,
             tax_type.description + CASE WHEN is_supplemental_pay = 1 THEN ' (Sup)' ELSE '' END AS payment_type,
             emp_tax.state AS pay_state,
             0 AS pay_units,
             0 AS pay_rate,
             tax_type.sort_order,
             SUM(isnull(emp_tax.amount, 0)) AS pay_gross,
             0 AS taxable_gross,
             0 AS nontaxable_gross,
             0 AS taxable_units,
             0 AS nontaxable_units
      FROM   #tmpKeys
             INNER JOIN tc_timecard_header tcHeader ON #tmpKeys.idTimecard_header = tcHeader.idTimecard_header
                                                       AND tcHeader.deleted = 0
             INNER JOIN ps_eor_tax emp_tax ON --tcHeader.idPay_sheet = emp_tax.idPay_sheet AND 
             #tmpKeys.idTimecard_header = emp_tax.idTimecard_header
             AND emp_tax.is_employee_tax = 1
             AND emp_tax.Deleted = 0
             INNER JOIN ps_pay_sheet ps ON emp_tax.idPay_sheet = ps.idpay_sheet
                                           AND ps.deleted = 0
             INNER JOIN pr_tax_type tax_type ON emp_tax.idtax_type = tax_type.idtax_type
                                                AND tax_type.deleted = 0
      GROUP  BY
        tax_type.description + CASE WHEN is_supplemental_pay = 1 THEN ' (Sup)' ELSE '' END,
        emp_tax.state,
        emp_tax.state,
        tax_type.sort_order
      ORDER  BY
        sort_order,
        payment_type,
        pay_state

      --  
      --  Deductions - regular
      --
      INSERT INTO #tmpTable
                  (idPay_sheet,
                   tx_type,
                   pay_type_code,
                   pay_units,
                   pay_rate,
                   sort_order,
                   pay_gross,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT 0 AS idPay_sheet,
             'DED' AS tx_type,
             ded_type.description AS payment_type,
             0 AS pay_units,
             0 AS pay_rate,
             ded.idDeduction_type AS sort_order,
             --    ded_type.sort_order,
             SUM(isnull(ded.amount, 0)) AS pay_gross,
             0 AS taxable_gross,
             0 AS nontaxable_gross,
             0 AS taxable_units,
             0 AS nontaxable_units
      FROM   #tmpKeys
             INNER JOIN tc_timecard_deduction ded ON #tmpKeys.idTimecard_header = ded.idTimecard_header
                                                     AND ded.deleted = 0
                                                     AND ded.is_not_taken = 0
             INNER JOIN pr_deduction_type ded_type ON ded.idDeduction_type = ded_type.idDeduction_type
                                                      AND ded_type.deleted = 0
      GROUP  BY
        ded_type.description,
        ded.idDeduction_type,
        ded_type.description,
        ded.idDeduction_type
      ORDER  BY
        payment_type,
        sort_order

      --  
      --  Deductions - garnishments
      --
      INSERT INTO #tmpTable
                  (idPay_sheet,
                   tx_type,
                   pay_type_code,
                   pay_units,
                   pay_rate,
                   sort_order,
                   pay_gross,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT DISTINCT
             0 AS idPay_sheet,
             'DED' AS tx_type,
             --    eo_garn.garnishment_type AS payment_type,    
             'Garnishments' AS payment_type,
             0 AS pay_units,
             0 AS pay_rate,
             100000 AS sort_order,
             --    eor_garn.sort_order,
             SUM(isnull(garn.amount, 0)) AS pay_gross,
             0 AS taxable_gross,
             0 AS nontaxable_gross,
             0 AS taxable_units,
             0 AS nontaxable_units
      FROM   #tmpKeysPS tmpKeys
             INNER JOIN ps_pay_sheet sheet ON tmpKeys.idPay_sheet = sheet.idpay_sheet
             INNER JOIN ps_deduction garn ON sheet.idpay_sheet = garn.idpay_sheet
                                             AND garn.deleted = 0
             INNER JOIN eo_eor_employee_garnishment eo_garn ON garn.ideor_employee_garnishment = eo_garn.ideor_employee_garnishment
                                                               AND eo_garn.deleted = 0
      --GROUP BY 'Garnishments'
      ORDER  BY
        sort_order,
        payment_type

      --  
      --  Deductions - trust fund
      --
      INSERT INTO #tmpTable
                  (idPay_sheet,
                   tx_type,
                   pay_type_code,
                   pay_units,
                   pay_rate,
                   sort_order,
                   pay_gross,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT DISTINCT
             0 AS idPay_sheet,
             'DED' AS tx_type,
             --    COALESCE(vendor.vendor_name, 'Trust Fund') AS payment_type,    
             'Trust Fund' AS payment_type,
             0 AS pay_units,
             0 AS pay_rate,
             100000 AS sort_order,
             --    eor_garn.sort_order,
             SUM(isnull(trust.amount, 0)) AS pay_gross,
             0 AS taxable_gross,
             0 AS nontaxable_gross,
             0 AS taxable_units,
             0 AS nontaxable_units
      FROM   #tmpKeysPS tmpKeys
             INNER JOIN ps_pay_sheet sheet ON tmpKeys.idPay_sheet = sheet.idpay_sheet
             INNER JOIN ps_deduction trust ON sheet.idpay_sheet = trust.idpay_sheet
                                              AND trust.deleted = 0
             INNER JOIN eo_eor_employee_minor_trust_fund eo_trust ON trust.ideor_employee_minor_trust_fund = eo_trust.ideor_employee_minor_trust_fund
                                                                     AND eo_trust.deleted = 0
             LEFT JOIN pr_vendor vendor ON eo_trust.idpr_vendor = vendor.idpr_vendor
                                           AND vendor.Deleted = 0
      --GROUP BY 'Trust Fund'
      ORDER  BY
        sort_order,
        payment_type

      -- SELECT * FROM tmpTable WHERE tx_type = 'PAY' order by sort_order, rowNum;
      --
      --  work-around for issue with referencing temp table more than once in same query: clone the table
      --
      --  remove rows with 0 amount
      DELETE t
      FROM   #tmpTable t
             INNER JOIN #tmpKeysPS k ON t.idPay_sheet = k.idPay_sheet
                                        AND k.is_delete_zero_rows_ok = 1
      WHERE  t.pay_gross = 0

      DELETE t
      FROM   #tmpTable t
      WHERE  t.pay_gross IS NULL

      --
      --  now we can do the sequence number within timecard bit
      --
      UPDATE #tmpTable
      SET    rowNum = t2.rowNumber
      FROM   #tmpTable t1
             INNER JOIN (SELECT row_number()
                                  OVER(
                                    PARTITION BY idPay_sheet, tx_type
                                    ORDER BY idtable) rowNumber,
                                idPay_sheet,
                                tx_type,
                                idtable
                         FROM   #tmpTable) t2 ON t1.idPay_sheet = t2.idPay_sheet
                                                 AND t1.tx_type = t2.tx_type
                                                 AND t1.idtable = t2.idtable

      SELECT *
      INTO   #tmpTable2
      FROM   #tmpTable

      --
      --  create cross-tab result set (Pay and Ded items side-by-side)
      --
      INSERT #tmpResult
             (idPay_sheet,
              rowNum,
              pay_type_code,
              pay_state,
              pay_units,
              pay_rate,
              pay_gross,
              pay_taxable_gross,
              pay_nontaxable_gross,
              pay_taxable_units,
              pay_nontaxable_units,
              ded_type_code,
              ded_units,
              ded_rate,
              ded_gross)
      SELECT t1.idPay_sheet,
             COALESCE(t1.rowNum, t2.rowNum) AS sequence,
             NULL AS pay_type_code,
             NULL AS pay_state,
             NULL AS pay_units,
             NULL AS pay_rate,
             NULL AS pay_gross,
             NULL AS pay_taxable_gross,
             NULL AS pay_nontaxable_gross,
             NULL AS pay_taxable_units,
             NULL AS pay_nontaxable_units,
             NULL AS ded_type_code,
             NULL AS ded_units,
             NULL AS ded_rate,
             NULL AS ded_gross
      FROM   #tmpTable t1
             LEFT JOIN #tmpTable2 t2 ON t1.idPay_sheet = t2.idPay_sheet
                                        AND t1.rowNum = t2.rowNum
      GROUP  BY
        t1.idPay_sheet,
        COALESCE(t1.rowNum, t2.rowNum)

      UPDATE #tmpResult
      SET    pay_type_code = t1.pay_type_code,
             pay_state = t1.pay_state,
             pay_units = t1.pay_units,
             pay_rate = t1.pay_rate,
             pay_gross = t1.pay_gross,
             pay_taxable_gross = t1.pay_taxable_gross,
             pay_nontaxable_gross = t1.pay_nontaxable_gross,
             pay_taxable_units = t1.pay_taxable_units,
             pay_nontaxable_units = t1.pay_nontaxable_units
      FROM   #tmpResult tr,
             #tmpTable t1
      WHERE  tr.idPay_sheet = t1.idPay_sheet
             AND tr.rowNum = t1.rowNum
             AND t1.tx_type = 'PAY'

      UPDATE #tmpResult
      SET    ded_type_code = t1.pay_type_code,
             ded_pay_state = t1.pay_state,
             ded_units = t1.pay_units,
             ded_rate = t1.pay_rate,
             ded_gross = t1.pay_gross
      FROM   #tmpResult tr,
             #tmpTable t1
      WHERE  tr.idPay_sheet = t1.idPay_sheet
             AND tr.rowNum = t1.rowNum
             AND t1.tx_type = 'DED';

      --	--------------------------------------------
      --	final select
      --	--------------------------------------------    
      SELECT #tmpResult.*
      FROM   #tmpResult
      ORDER  BY
        idPay_sheet,
        rowNum

	----------------------------------------------------------------------------------------------------
	-- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmpTable') IS NOT NULL
        DROP TABLE #tmpTable

      IF OBJECT_ID('tempdb..#tmpTable2') IS NOT NULL
        DROP TABLE #tmpTable2

      IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL
        DROP TABLE #tmpResult

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys

      IF OBJECT_ID('tempdb..#tmpKeysPS') IS NOT NULL
        DROP TABLE #tmpKeysPS
	----------------------------------------------------------------------------------------------------
  END 














GO
GRANT EXECUTE ON  [dbo].[rp_register_summary] TO [db_executor]
GO
