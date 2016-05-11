SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


-- Batch submitted through debugger: SQLQuery1.sql|7|0|C:\Users\dbilka\AppData\Local\Temp\~vsB39A.sql



CREATE PROCEDURE [dbo].[rp_register] @pOffice            VARCHAR(50),
                                    @pClient_from       VARCHAR(50),
                                    @pClient_to         VARCHAR(50),
                                    @pProject_from      VARCHAR(50),
                                    @pProject_to        VARCHAR(50),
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
                                    @peor               BIGINT,
                                    @pUserId            BIGINT
AS

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAY_PAYROLL
      --
      -- Description: Returns payroll register header data for a range of parameters
      --
      -- Params:      see above
      --
      -- Test:       
  /*
  exec rp_register                    
  NULL, -- pOffice           
  'EURO01', -- pClient_from      
  'EURO01', -- pClient_to        
  'Multiple Jobs', -- pProject_from     
  'Multiple Jobs', -- pProject_to       
  NULL, -- pCPJob_from       
  NULL, -- pCPJob_to         
  NULL, -- pInvoiceGroup_from
  NULL, -- pInvoiceGroup_to  
  NULL, -- pInvoice_from     
  NULL, -- pInvoice_to       
  NULL, -- pBatch_from       
  NULL, -- pBatch_to         
  609342526, -- pSSN_from         
  609342526, -- pSSN_to           
  NULL, -- pInvoiceDate_from 
  NULL, -- pInvoiceDate_to   
  NULL, -- pWorkDate_from 
  NULL, -- pWorkDate_to   
  '2015-01-01', -- pCheckDate_from
  '2015-01-15', -- pCheckDate_to  
  'CPJN', -- pAggregateBy   
  'Check', -- pOrderBy       
  1,  -- peor             
  6737  -- pUserId      
  
  
  
  
  exec rp_register
  NULL, -- pOffice           
  NULL, -- pClient_from      
  NULL, -- pClient_to        
  NULL, -- pProject_from     
  NULL, -- pProject_to       
  NULL, -- pCPJob_from       
  NULL, -- pCPJob_to         
  155335, -- pInvoiceGroup_from
  155335, -- pInvoiceGroup_to  
  NULL, -- pInvoice_from     
  NULL, -- pInvoice_to       
  NULL, -- pBatch_from       
  NULL, -- pBatch_to         
  NULL, -- pSSN_from         
  NULLL, -- pSSN_to           
  NULL, -- pInvoiceDate_from 
  NULL, -- pInvoiceDate_to   
  NULL, -- pWorkDate_from 
  NULL, -- pWorkDate_to   
  NULL, -- pCheckDate_from
  NULL, -- pCheckDate_to  
  'Invoice', -- pAggregateBy   
  'Check', -- pOrderBy       
  3,  -- peor             
  707  -- pUserId     
  
  */
      -- History: 4/5/2011 - Manus Dennison
      --              Created SP
      --          5/18/2012 - Manus
      --              Emp No/SSN change; ps_garnishment; handle multiple payments
      --          5/29/2012 - Manus
      --              effective dating on W4 data; filter loan-out based on emp type
      --              remove 0 $ rows
      --          7/6/2012 - Manus    
      --              tweaks for consolidated batch grouping
      --          9/10/2012 - Manus
      --              R7 fix for DD check numbers
      --          9/28/2012 - Manus
      --              R8 fix for dd_amount (total of DDs)
      --              optimiz. for payee; w4_fed; address 
      --          10/4/2012 - Manus
      --              add CPJob param
      --          10/24/2012 - Manus
      --              is_not_taken flag for deductions                         
      --          11/05/2012 - Manus
      --              various per Deepthi    
      --          11/30/2012 - Manus
      --              Supplemental/new MEDI taxes 
      --          12/19/2012 - Manus
      --              Fix for doubling garnishments; void detail
      --          03/21/2013 - Manus
      --              Invoice state filtering
      --              cross-project consolidation
      --          04/11/2013 - Manus
      --              Garnishment Case--; Agent address
      --          04/30/2013 - Manus
      --              Use the client on pr_invoice_group
      --			06/29/2013 - Manus
      --				--1403 Res and Work state allowances
      --			09/03/2013 - Manus
      --				fix state allow. dups for consolidated invoices
      --			09/26/2013 - Manus
      --				performance tweaks 
      --			10/3/2013 - Manus
      --				--1424 - show the negatives for adjustments 
      --			10/8/2013 - Manus
      --				--1595 - show the reissued check in place of the original 
      --			10/15/2013 - Manus
      --				--2023 - Processing vs Invoicing office
      --			11/11/2013 - Manus
      --				--991, --1673 CPJN processing
      --			12/19/2013 - Manus
      --				--2251: split out deductions by ded type
      --			1/8/2014 - Manus
      --				zero_net filtering
      --			1/15/2013 - Manus
      --				coalesce the mail and perm address
      --			1/29/2014 - Manus
      --				remove Deleted = 0 filters;	add joins to pc_pay_card to check for Deleted rows
      --			2/21/2014 - Manus
      --				do not include work dates on negative pay cards
      --			2/27/2014 - Manus
      --				comment-out the split payment check insert (tmpIWRPayments) for now; re-visit this
      --			3/5/2014 - Manus
      --				--2306: coalesce the mail and corp address
      --			8/4/2015 - Dwayne
      --				ticket #5587 : change numeric colum size from (10,2) to (18,2)
      -- --------------------------------------------------------------------------------
      -- Development
      DECLARE @SWGV_username VARCHAR(8000)
      DECLARE @SWGV_eor VARCHAR(8000)

      IF isnull(CONVERT(VARCHAR, @peor), '') = '' -- running from dev IDE, not Application
        BEGIN
            SET @pOffice = NULL
            SET @pClient_from = NULL
            SET @pClient_to = NULL
            SET @pProject_from = NULL
            SET @pProject_to = NULL
            SET @pCPJob_from = NULL
            SET @pCPJob_to = NULL
            SET @pInvoiceGroup_from = NULL
            SET @pInvoiceGroup_to = NULL
            SET @pInvoice_from = NULL
            SET @pInvoice_to = NULL
            SET @pBatch_from = 58808
            SET @pBatch_to = 58808
            SET @pSSN_from = NULL
            SET @pSSN_to = NULL
            SET @pInvoiceDate_from = NULL
            SET @pInvoiceDate_to = NULL
            SET @pWorkDate_from = NULL
            SET @pWorkDate_to = NULL
            SET @pCheckDate_from = NULL
            SET @pCheckDate_to = NULL
            SET @pAggregateBy = 'Invoice'
            SET @pOrderBy = 'Check'
            SET @peor = '1'
            SET @pUserId = 1799
        END

      --  -----------------------------------
      --  temp tables and variables
      --  -----------------------------------
      IF isnull(@pCPJob_from, '') != ''
         AND (@pCPJob_from = @pCPJob_to)
        SET @pAggregateBy = 'CPJN'

      IF isnull(@pAggregateBy, '') = ''
        SET @pAggregateBy = 'Invoice'

      SET @SWGV_username = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                            FROM   sys_security_user usr
                            WHERE  usr.idsecurity_user = @pUserId)
      SET @SWGV_eor = (SELECT corp_name
                       FROM   aa_eor
                       WHERE  ideor = @peor
                              AND deleted = 0)

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpIWRKeys') IS NOT NULL
        DROP TABLE #tmpIWRKeys

      IF OBJECT_ID('tempdb..#tmpIWRTx') IS NOT NULL
        DROP TABLE #tmpIWRTx

      IF OBJECT_ID('tempdb..#tmpIWRTx2') IS NOT NULL
        DROP TABLE #tmpIWRTx2

      IF OBJECT_ID('tempdb..#tmpIWRCTab') IS NOT NULL
        DROP TABLE #tmpIWRCTab

      IF OBJECT_ID('tempdb..#tmpIWRRegister') IS NOT NULL
        DROP TABLE #tmpIWRRegister

      IF OBJECT_ID('tempdb..#tmpIWRPayments') IS NOT NULL
        DROP TABLE #tmpIWRPayments

      IF OBJECT_ID('tempdb..#tmpChkSeq') IS NOT NULL
        DROP TABLE #tmpChkSeq

      IF OBJECT_ID('tempdb..#tmpIWRKeys1') IS NOT NULL
        DROP TABLE #tmpIWRKeys1

      IF OBJECT_ID('tempdb..#tmpIWRKeys2') IS NOT NULL
        DROP TABLE #tmpIWRKeys2

      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tmpIWRCTab
        (
           idtable               BIGINT IDENTITY,
           idpay_sheet           BIGINT NOT NULL,
           is_negative           SMALLINT,
           idclient_prod_job_num BIGINT,
           rownum                BIGINT,
           pay_type_order        VARCHAR(10),
           pay_type_code         VARCHAR(150),
           work_state            VARCHAR(20),
           pay_units             DECIMAL(18, 4),
           pay_rate              DECIMAL(18, 4),
           pay_gross             DECIMAL(18, 2),
           pay_taxable_gross     DECIMAL(18, 2),
           pay_nontaxable_gross  DECIMAL(18, 2),
           pay_taxable_units     DECIMAL(18, 2),
           pay_nontaxable_units  DECIMAL(18, 2),
           ded_type_code         VARCHAR(150),
           ded_units             DECIMAL(18, 4),
           ded_rate              DECIMAL(18, 4),
           ded_gross             DECIMAL(18, 2),
           PRIMARY KEY(idtable)
        )

      CREATE INDEX ix_tmpIWRCTab_idPay_sheet
        ON #tmpIWRCTab(idpay_sheet)

      CREATE INDEX ix_tmpIWRCTab_idPay_sheet_rowNum
        ON #tmpIWRCTab(idpay_sheet, rownum)

      CREATE TABLE #tmpIWRTx
        (
           idtable               BIGINT IDENTITY,
           idpay_sheet           BIGINT,
           is_negative           SMALLINT,
           zero_net              SMALLINT,
           idclient_prod_job_num BIGINT,
           tx_type               VARCHAR(10),
           rownum                BIGINT NULL,
           pay_type_code         VARCHAR(150),
           work_state            VARCHAR(20),
           pay_units             DECIMAL(18, 4),
           pay_rate              DECIMAL(18, 4),
           sort_order            VARCHAR(20),--BIGINT,
           pay_gross             DECIMAL(18, 2),
           pay_taxable_gross     DECIMAL(18, 2),
           pay_nontaxable_gross  DECIMAL(18, 2),
           pay_taxable_units     DECIMAL(18, 2),
           pay_nontaxable_units  DECIMAL(18, 2),
           PRIMARY KEY(idtable)
        )

      CREATE INDEX ix_tmpIWRTx_idPay_sheet
        ON #tmpIWRTx(idpay_sheet)

      CREATE INDEX ix_tmpIWRTx_idPay_sheet_rowNum_tx_type
        ON #tmpIWRTx(idpay_sheet, rownum, tx_type)

      CREATE TABLE #tmpIWRKeys
        (
           idtable               BIGINT IDENTITY,
           idpay_sheet           BIGINT,
           idclient_prod_job_num BIGINT,
           ideor_employee        BIGINT,
           as_of_date            DATETIME,
           is_corp               SMALLINT,
           PRIMARY KEY(idtable)
        )

      CREATE INDEX ix_tmpIWRKeys_idPay_sheet
        ON #tmpIWRKeys(idpay_sheet)
        INCLUDE (is_corp, ideor_employee, idclient_prod_job_num)

      CREATE TABLE #tmpChkSeq
        (
           idpay_sheet  BIGINT,
           idps_payment BIGINT,
           PRIMARY KEY(idpay_sheet)
        )

      CREATE INDEX ix_tmpChkSeq_idPay_sheet_payment
        ON #tmpChkSeq(idpay_sheet, idps_payment)

      CREATE TABLE #tmpIWRRegister
        (
           idpay_sheet          BIGINT DEFAULT '0' NOT NULL,
           process_center_name  VARCHAR(45) NOT NULL,
           addr_line_1          VARCHAR(45) DEFAULT '' NOT NULL,
           addr_line_2          VARCHAR(45) DEFAULT '' NOT NULL,
           addr_city            VARCHAR(45) DEFAULT '' NOT NULL,
           addr_state           VARCHAR(15) DEFAULT '' NOT NULL,
           addr_zip             VARCHAR(10) DEFAULT '' NOT NULL,
           addr_country         VARCHAR(25) DEFAULT '' NOT NULL,
           phone                VARCHAR(20) DEFAULT '' NOT NULL,
           am_customer_num      VARCHAR(15) DEFAULT NULL,
           idclient             BIGINT DEFAULT '0' NOT NULL,
           client_name          VARCHAR(4000),
           client_type          VARCHAR(4000),
           proj_name            VARCHAR(4000),
           job_number           VARCHAR(4000),
           idproject            BIGINT DEFAULT NULL,
           idproject_employee   BIGINT DEFAULT NULL,
           ideor_employee       BIGINT NOT NULL,
           ssn                  VARCHAR(10) DEFAULT NULL,
           ssn_masked           VARCHAR(11) DEFAULT NULL,
           payee                VARCHAR(95) DEFAULT '' NOT NULL,
           emp_address          VARCHAR(171) DEFAULT NULL,
           agent_name           VARCHAR(40),
           agent_address        VARCHAR(157) DEFAULT NULL,
           corp_name            VARCHAR(45) DEFAULT NULL,
           fed_id               VARCHAR(11) DEFAULT NULL,
           corp_address         VARCHAR(192) DEFAULT NULL,
           is_corp              INT DEFAULT NULL,
           employee_type        VARCHAR(200),
           res_state            VARCHAR(2) DEFAULT NULL,
           filing_status        VARCHAR(255),
           num_allowances       SMALLINT DEFAULT '0',
           res_statetaxfiling   VARCHAR(Max),
           other_statetaxfiling VARCHAR(Max),
           pay_date             DATE DEFAULT NULL,
           idinvoice_group      BIGINT DEFAULT '0' NOT NULL,
           prod_job_num         VARCHAR(15) DEFAULT '' NOT NULL,
           prod_job_desc        VARCHAR(60) DEFAULT '' NOT NULL,
           invoices             VARCHAR(2000),
           batches              VARCHAR(2000),
           occ_description      VARCHAR(2000),
           pay_frequency        VARCHAR(2) DEFAULT NULL,
           unionlocal           VARCHAR(2000),
           work_states          VARCHAR(2000),
           min_work_date        DATE,
           max_work_date        DATE,
           work_days            VARCHAR(2000),
           idps_payment         BIGINT DEFAULT NULL,
           payment_type         VARCHAR(1) DEFAULT NULL,
           check_number         VARCHAR(40) DEFAULT NULL,
           check_status         VARCHAR(1) DEFAULT NULL,
           check_amount         DECIMAL(38, 2) DEFAULT NULL,
           dd_amount            DECIMAL(38, 2) DEFAULT NULL,
           aggregate_by         VARCHAR(75) DEFAULT NULL,
           aggregate_by_header  VARCHAR(75) DEFAULT NULL,
           order_by_1           VARCHAR(115) DEFAULT NULL,
           order_by_2           VARCHAR(115) DEFAULT NULL,
           eor_name             VARCHAR(45) DEFAULT NULL,
           logo_path            VARCHAR(8000) DEFAULT '' NOT NULL,
           username             VARCHAR(50)
        --    PRIMARY KEY (idPay_sheet),
        )

      CREATE INDEX ix_tmpIWRRegister_idPay_sheet
        ON #tmpIWRRegister(idpay_sheet)
        INCLUDE (idPs_payment, check_number)

      --  -----------------------------------
      --  Grab the keys
      --  -----------------------------------
      INSERT #tmpIWRKeys
             (idpay_sheet,
              idclient_prod_job_num,
              ideor_employee,
              as_of_date,
              is_corp)
      SELECT     sheet.idpay_sheet,
                 isnull(MAX(cliProd.idclient_prod_job_num), 0) AS idclient_prod_job_num,
                 MAX(sheet.ideor_employee) AS ideor_employee,
                 COALESCE(MAX(inv_grp.finalized_date), concat(MAX(inv_grp.pay_date), ' 23:59:59')) AS as_of_date,
                 CASE
                   WHEN MAX(sheet.ideor_loan_out_corp) IS NULL THEN
                     0
                   ELSE
                     1
                 END AS is_corp
      FROM       pr_invoice_group inv_grp
      INNER JOIN pr_invoice inv ON inv_grp.idinvoice_group = inv.idinvoice_group
                                   AND inv.deleted = 0
      INNER JOIN pa_batch batch ON inv.idinvoice = batch.idinvoice
                                   AND batch.deleted = 0
      --  capture all invoices/batches when a single invoice number/batch is supplied            
      INNER JOIN pr_invoice inv2 ON inv_grp.idinvoice_group = inv2.idinvoice_group
                                    AND inv2.deleted = 0
      INNER JOIN pa_batch batch2 ON inv2.idinvoice = batch2.idinvoice
                                    AND batch2.deleted = 0
      INNER JOIN ps_pay_sheet sheet ON sheet.idinvoice_group = inv_grp.idinvoice_group
                                       AND inv_grp.deleted = 0
      INNER JOIN pc_pay_card_gross pcGross ON sheet.idpay_sheet = pcGross.idpay_sheet
                                              AND pcGross.deleted = 0
      INNER JOIN pc_pay_card payCard ON pcGross.idpay_card = payCard.idpay_card
                                        AND payCard.deleted = 0
      INNER JOIN cl_project proj ON batch2.idproject = proj.idproject
                                    AND proj.deleted = 0
      INNER JOIN cl_client cli ON inv_grp.idclient = cli.idclient
                                  AND cli.deleted = 0
      INNER JOIN ax_office office ON batch2.idoffice = office.idoffice
                                     AND office.deleted = 0
      LEFT JOIN  cl_client_prod_job_num cliProd ON COALESCE(pcGross.idclient_prod_job_num, batch.idclient_prod_job_num, proj.idclient_prod_job_num, 0) = cliProd.idclient_prod_job_num
                                                   AND cliProd.deleted = 0
      WHERE      inv_grp.ideor = @peor
                 AND (@pInvoiceGroup_from IS NULL
                       OR (inv_grp.idinvoice_group >= @pInvoiceGroup_from
                           AND inv_grp.idinvoice_group <= @pInvoiceGroup_to))
                 AND (@pInvoice_from IS NULL
                       OR (inv.invoice_num >= @pInvoice_from
                           AND inv.invoice_num <= @pInvoice_to))
                 AND (@pBatch_from IS NULL
                       OR (batch.idbatch >= @pBatch_from
                           AND batch.idbatch <= @pBatch_to))
                 AND (@pSSN_from IS NULL
                       OR (sheet.ssn >= @pSSN_from
                           AND sheet.ssn <= @pSSN_to))
                 AND (@pOffice IS NULL
                       OR (office.process_center_name = @pOffice))
                 AND (@pClient_from IS NULL
                       OR (cli.am_customer_num >= @pClient_from
                           AND cli.am_customer_num <= @pClient_to))
                 AND (@pProject_from IS NULL
                       OR (proj.proj_name >= @pProject_from
                           AND proj.proj_name <= @pProject_to))
                 AND (@pCPJob_from IS NULL
                       OR (cliProd.prod_job_num >= @pCPJob_from
                           AND cliProd.prod_job_num <= @pCPJob_to))
                 AND (@pInvoiceDate_from IS NULL
                       OR (inv_grp.pay_date >= @pInvoiceDate_from
                           AND inv_grp.pay_date <= @pInvoiceDate_to))
                 AND (@pWorkDate_from IS NULL
                       OR (pcGross.work_start_date >= @pWorkDate_from
                           AND pcGross.work_start_date <= @pWorkDate_to))
                 AND (@pCheckDate_from IS NULL
                       OR (sheet.pay_date >= @pCheckDate_from
                           AND sheet.pay_date <= @pCheckDate_to))
                 AND (inv_grp.is_sent_to_accounting = 1
                       OR ((@pInvoiceGroup_from IS NOT NULL
                            AND @pInvoiceGroup_from = @pInvoiceGroup_to)
                            OR (@pInvoice_from IS NOT NULL
                                AND @pInvoice_from = @pInvoice_to)
                            OR (@pBatch_from IS NOT NULL
                                AND @pBatch_from = @pBatch_to)))
                 AND inv_grp.deleted = 0
      GROUP      BY
        sheet.idpay_sheet

      --,sheet.ideor_employee
      -- ,Isnull((cliProd.idclient_prod_job_num), 0)
      --SELECT idclient_prod_job_num,* FROM #tmpIWRKeys
      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --  create copies for the sub-queries later
      SELECT *
      INTO   #tmpIWRKeys1
      FROM   #tmpIWRKeys

      CREATE INDEX ix_tmpIWRKeys1_idPay_sheet
        ON #tmpIWRKeys1(idpay_sheet)
        INCLUDE (is_corp, ideor_employee, idclient_prod_job_num)

      SELECT *
      INTO   #tmpIWRKeys2
      FROM   #tmpIWRKeys

      CREATE INDEX ix_tmpIWRKeys2_idPay_sheet
        ON #tmpIWRKeys2(idpay_sheet)
        INCLUDE (is_corp, ideor_employee, idclient_prod_job_num)

      --  -------------------------------
      --  Transactions
      --  -------------------------------
      --
      --  Earnings - gross pay
      --    
      INSERT INTO #tmpIWRTx
                  (idpay_sheet,
                   is_negative,
                   tx_type,
                   pay_type_code,
                   work_state,
                   pay_units,
                   pay_rate,
                   sort_order,
                   pay_gross,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT     #tmpiwrkeys.idpay_sheet,
                 dbo.greatest(payCard.is_void_check, payCard.is_negative_adjustment) AS is_negative,
                 'PAY' AS tx_type,
                 pt.description AS pay_type_code,
                 loc.loc_code AS work_state,
                 SUM(pcGross.pay_units) AS pay_units,
                 pcGross.calc_rate AS tx_rate,
                 MAX(pt.sort_order) AS sort_order,
                 SUM(pcGross.pay_amount) AS pay_gross,
                 SUM(CASE
                       WHEN isnull(pcGross.is_taxable, 1) = 1 THEN
                         pcGross.pay_amount
                       ELSE
                         0
                     END) AS pay_taxable_gross,
                 SUM(CASE
                       WHEN isnull(pcGross.is_taxable, 1) = 0 THEN
                         pcGross.pay_amount
                       ELSE
                         0
                     END) AS pay_nontaxable_gross,
                 SUM(CASE
                       WHEN isnull(pcGross.is_taxable, 1) = 1 THEN
                         pcGross.pay_units
                       ELSE
                         0
                     END) AS pay_taxable_units,
                 SUM(CASE
                       WHEN isnull(pcGross.is_taxable, 1) = 0 THEN
                         pcGross.pay_units
                       ELSE
                         0
                     END) AS pay_nontaxable_units
      FROM       #tmpIWRKeys
      INNER JOIN pc_pay_card_gross pcGross ON #tmpiwrkeys.idpay_sheet = pcGross.idpay_sheet
                                              AND pcGross.deleted = 0
      INNER JOIN pc_pay_card payCard ON pcGross.idpay_card = payCard.idpay_card
                                        AND payCard.deleted = 0
      LEFT JOIN  pr_pay_type pt ON pcGross.idpay_type = pt.idpay_type
      LEFT JOIN  su_location loc ON pcGross.idlocation = loc.idlocation
      GROUP      BY
        #tmpiwrkeys.idpay_sheet,
        dbo.greatest(payCard.is_void_check, payCard.is_negative_adjustment),
        pt.description,
        pcGross.work_state,
        loc.loc_code,
        pcGross.calc_rate
      --pcGross.calc_rate,
      --pt.sort_order
      ORDER      BY
        #tmpiwrkeys.idpay_sheet,
        sort_order,
        pt.description,
        pcGross.work_state,
        is_negative DESC,
        tx_rate

      --  
      --  Deductions - employee tax
      --
      INSERT INTO #tmpIWRTx
                  (idpay_sheet,
                   is_negative,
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
      SELECT     #tmpiwrkeys.idpay_sheet,
                 isnull(dbo.greatest(payCardVoid.is_void_check, payCardVoid.is_negative_adjustment), 0) AS is_negative,
                 'DED' AS tx_type,
                 concat(MAX(tax_type.description), CASE
                                                     WHEN MAX(is_supplemental_pay) = 1 THEN
                                                       ' (Sup)'
                                                     ELSE
                                                       ''
                                                   END) AS pay_type_code,
                 0 AS pay_units,
                 0 AS pay_rate,
                 concat(CASE
                          WHEN MAX(tax_type.is_fed) = 1 THEN
                            'a'
                          WHEN MAX(emp_tax.state) = MAX(empAddr.state) THEN
                            'b'
                          ELSE
                            'c'
                        END, isnull(MAX(tax_type.sort_order), '1')) AS sort_order,
                 SUM(isnull(emp_tax.amount, 0)) AS pay_gross,
                 0 AS taxable_gross,
                 0 AS nontaxable_gross,
                 0 AS taxable_units,
                 0 AS nontaxable_units
      FROM       #tmpIWRKeys
      INNER JOIN ps_pay_sheet sheet ON #tmpiwrkeys.idpay_sheet = sheet.idpay_sheet
                                       AND sheet.deleted = 0
      INNER JOIN tc_timecard_header tch ON tch.idpay_sheet = sheet.idpay_sheet
                                           AND tch.deleted = 0
      INNER JOIN ps_eor_tax emp_tax ON tch.idtimecard_header = emp_tax.idtimecard_header
                                       AND emp_tax.is_employee_tax = 1
                                       AND emp_tax.deleted = 0
      INNER JOIN pr_tax_type tax_type ON emp_tax.idtax_type = tax_type.idtax_type
      --            AND tax_type.Deleted = 0
      LEFT JOIN  pc_pay_card payCardVoid ON emp_tax.idpay_card_void = payCardVoid.idpay_card
                                            AND payCardVoid.deleted = 0
      LEFT JOIN  eo_eor_employee_address empAddr ON sheet.ideor_employee_address_res = ideor_employee_address
      --            AND empAddr.Deleted = 0
      GROUP      BY
        #tmpiwrkeys.idpay_sheet,
        isnull(dbo.greatest(payCardVoid.is_void_check, payCardVoid.is_negative_adjustment), 0),
        -- tx_type,
        concat(CASE
                 WHEN tax_type.is_fed = 1 THEN
                   'a'
                 WHEN emp_tax.state = empAddr.state THEN
                   'b'
                 ELSE
                   'c'
               END, isnull(tax_type.sort_order, '1')),-- AS SORT_ORDER
        concat(tax_type.description, CASE
                                       WHEN is_supplemental_pay = 1 THEN
                                         ' (Sup)'
                                       ELSE
                                         ''
                                     END) -- AS pay_type_code,
      ORDER      BY
        #tmpiwrkeys.idpay_sheet,
        -- tx_type,
        sort_order,
        -- tax_type.description, -- + CASE WHEN is_supplemental_pay = 1 THEN ' (Sup)' ELSE '' END,
        is_negative DESC

      -- PRINT '01'
      --  
      --  Deductions - regular
      --
      INSERT INTO #tmpIWRTx
                  (idpay_sheet,
                   is_negative,
                   tx_type,
                   zero_net,
                   pay_type_code,
                   pay_units,
                   pay_rate,
                   sort_order,
                   pay_gross,
                   pay_taxable_gross,
                   pay_nontaxable_gross,
                   pay_taxable_units,
                   pay_nontaxable_units)
      SELECT     #tmpiwrkeys.idpay_sheet,
                 isnull(dbo.greatest(payCard.is_void_check, payCard.is_negative_adjustment), 0) AS is_negative,
                 'DED' AS tx_type,
                 SUM(ded.zero_net) AS zero_net,
                 ded_type.description AS payment_type,
                 0 AS pay_units,
                 0 AS pay_rate,
                 ded.iddeduction_type AS sort_order,
                 --    ded_type.sort_order,
                 SUM(isnull(ded.amount, 0)) AS pay_gross,
                 0 AS taxable_gross,
                 0 AS nontaxable_gross,
                 0 AS taxable_units,
                 0 AS nontaxable_units
      FROM       #tmpIWRKeys
      INNER JOIN ps_pay_sheet sheet ON #tmpiwrkeys.idpay_sheet = sheet.idpay_sheet
                                       AND sheet.deleted = 0
      INNER JOIN tc_timecard_header tcHeader ON sheet.idpay_sheet = tcHeader.idpay_sheet
                                                AND tcHeader.deleted = 0
      INNER JOIN pc_pay_card payCard ON tcHeader.idtimecard_header = payCard.idtimecard_header
                                        AND payCard.deleted = 0
      INNER JOIN tc_timecard_deduction ded ON tcHeader.idtimecard_header = ded.idtimecard_header
                                              AND ded.is_not_taken = 0
                                              AND ded.deleted = 0
                                              AND ded.is_not_taken = 0
      INNER JOIN pr_deduction_type ded_type ON ded.iddeduction_type = ded_type.iddeduction_type
      GROUP      BY
        #tmpiwrkeys.idpay_sheet,
        isnull(dbo.greatest(payCard.is_void_check, payCard.is_negative_adjustment), 0),
        -- tx_type,
        ded.iddeduction_type,
        ded_type.description
      --ded.zero_net,
      --ded.idDeduction_type
      ORDER      BY
        #tmpiwrkeys.idpay_sheet,
        tx_type,
        sort_order,
        ded_type.description,
        is_negative

      --  
      --  Deductions - garnishments
      --
      INSERT INTO #tmpIWRTx
                  (idpay_sheet,
                   is_negative,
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
      SELECT     #tmpiwrkeys.idpay_sheet,
                 CASE
                   WHEN payCardVoid.idpay_card IS NOT NULL THEN
                     1
                   ELSE
                     0
                 END AS is_negative,
                 'DED' AS tx_type,
                 concat(eo_garn.garnishment_type, isnull(concat(' - ', COALESCE(CASE
                                                                                  WHEN eo_garn.case_identifier = '' THEN
                                                                                    NULL
                                                                                  ELSE
                                                                                    eo_garn.case_identifier
                                                                                END, CASE
                                                                                       WHEN eo_garn.order_identifier = '' THEN
                                                                                         NULL
                                                                                       ELSE
                                                                                         eo_garn.order_identifier
                                                                                     END, CASE
                                                                                            WHEN eo_garn.identifier = '' THEN
                                                                                              NULL
                                                                                            ELSE
                                                                                              eo_garn.identifier
                                                                                          END)), '')) AS pay_type_code,
                 0 AS pay_units,
                 0 AS pay_rate,
                 100000 AS sort_order,
                 --    eor_garn.sort_order,
                 SUM(isnull(garn.amount, 0)) AS pay_gross,
                 0 AS taxable_gross,
                 0 AS nontaxable_gross,
                 0 AS taxable_units,
                 0 AS nontaxable_units
      FROM       #tmpIWRKeys
      INNER JOIN ps_pay_sheet sheet ON #tmpiwrkeys.idpay_sheet = sheet.idpay_sheet
                                       AND sheet.deleted = 0
      INNER JOIN ps_deduction garn ON sheet.idpay_sheet = garn.idpay_sheet
                                      AND garn.deleted = 0
      INNER JOIN eo_eor_employee_garnishment eo_garn ON garn.ideor_employee_garnishment = eo_garn.ideor_employee_garnishment
      --            AND eo_garn.Deleted = 0
      LEFT JOIN  pc_pay_card payCardVoid ON garn.idpay_card_void = payCardVoid.idpay_card
                                            AND payCardVoid.deleted = 0
      GROUP      BY
        #tmpiwrkeys.idpay_sheet,
        CASE
          WHEN payCardVoid.idpay_card IS NOT NULL THEN
            1
          ELSE
            0
        END,
        -- tx_type,
        concat(eo_garn.garnishment_type, isnull(concat(' - ', COALESCE(CASE
                                                                         WHEN eo_garn.case_identifier = '' THEN
                                                                           NULL
                                                                         ELSE
                                                                           eo_garn.case_identifier
                                                                       END, CASE
                                                                              WHEN eo_garn.order_identifier = '' THEN
                                                                                NULL
                                                                              ELSE
                                                                                eo_garn.order_identifier
                                                                            END, CASE
                                                                                   WHEN eo_garn.identifier = '' THEN
                                                                                     NULL
                                                                                   ELSE
                                                                                     eo_garn.identifier
                                                                                 END)), '')) --AS pay_type_code,
      -- sort_order
      ORDER      BY
        #tmpiwrkeys.idpay_sheet,
        tx_type,
        sort_order,
        pay_type_code,
        is_negative

      --  
      --  Deductions - minor trust
      --
      INSERT INTO #tmpIWRTx
                  (idpay_sheet,
                   is_negative,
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
      SELECT     #tmpiwrkeys.idpay_sheet,
                 CASE
                   WHEN payCardVoid.idpay_card IS NOT NULL THEN
                     1
                   ELSE
                     0
                 END AS is_negative,
                 'DED' AS tx_type,
                 concat('Trust Fund', isnull(concat(' - ', CASE
                                                             WHEN COALESCE(vendor2.vendor_name, vendor.vendor_name) = '' THEN
                                                               NULL
                                                             ELSE
                                                               COALESCE(vendor2.vendor_name, vendor.vendor_name)
                                                           END), '')) AS pay_type_code,
                 0 AS pay_units,
                 0 AS pay_rate,
                 1000000 AS sort_order,
                 --    eor_garn.sort_order,
                 SUM(isnull(trust.amount, 0)) AS pay_gross,
                 0 AS taxable_gross,
                 0 AS nontaxable_gross,
                 0 AS taxable_units,
                 0 AS nontaxable_units
      FROM       #tmpIWRKeys
      INNER JOIN ps_pay_sheet sheet ON #tmpiwrkeys.idpay_sheet = sheet.idpay_sheet
                                       AND sheet.deleted = 0
      INNER JOIN ps_deduction trust ON sheet.idpay_sheet = trust.idpay_sheet
                                       AND trust.deleted = 0
      INNER JOIN eo_eor_employee_minor_trust_fund eo_trust ON trust.ideor_employee_minor_trust_fund = eo_trust.ideor_employee_minor_trust_fund
      --            AND eo_trust.Deleted = 0
      LEFT JOIN  pc_pay_card payCardVoid ON trust.idpay_card_void = payCardVoid.idpay_card
                                            AND payCardVoid.deleted = 0
      LEFT JOIN  pr_vendor vendor ON eo_trust.idpr_vendor = vendor.idpr_vendor
      --            AND vendor.Deleted = 0
      LEFT JOIN  pr_vendor vendor2 ON eo_trust.idpr_vendor2 = vendor2.idpr_vendor
      --            AND vendor2.Deleted = 0
      GROUP      BY
        #tmpiwrkeys.idpay_sheet,
        CASE
          WHEN payCardVoid.idpay_card IS NOT NULL THEN
            1
          ELSE
            0
        END,
        -- tx_type,
        -- sort_order,
        concat('Trust Fund', isnull(concat(' - ', CASE
                                                    WHEN COALESCE(vendor2.vendor_name, vendor.vendor_name) = '' THEN
                                                      NULL
                                                    ELSE
                                                      COALESCE(vendor2.vendor_name, vendor.vendor_name)
                                                  END), ''))
      ORDER      BY
        #tmpiwrkeys.idpay_sheet,
        tx_type,
        sort_order,
        pay_type_code,
        is_negative

      --  -------------------------------
      --  cross-tab transactions
      --  -------------------------------
      --  remove rows with 0 amount
      DELETE FROM #tmpIWRTx
      WHERE  pay_gross = 0 --  AND IFNULL(zero_net,0) = 0;

      --
      --  work-around for issue with referencing temp table more than once in same query: clone the table
      --
      --  sequence number within the pay sheet
      UPDATE #tmpIWRTx
      SET    rownum = t2.rownumber
      FROM   #tmpIWRTx t1
             INNER JOIN (SELECT row_number()
                                  OVER(
                                    PARTITION BY idpay_sheet, tx_type
                                    ORDER BY idtable) rowNumber,
                                idpay_sheet,
                                tx_type,
                                idtable
                         FROM   #tmpIWRTx) t2 ON t1.idpay_sheet = t2.idpay_sheet
                                                 AND t1.tx_type = t2.tx_type
                                                 AND t1.idtable = t2.idtable

      SELECT *
      INTO   #tmpIWRTx2
      FROM   #tmpIWRTx

      CREATE INDEX ix_tmpIWRTx2_idPay_sheet
        ON #tmpIWRTx2(idpay_sheet)

      CREATE INDEX ix_tmpIWRTx2_idPay_sheet_rowNum
        ON #tmpIWRTx2(idpay_sheet, rownum)

      --
      --  create cross-tab result set (Pay and Ded items side-by-side)
      --
      INSERT #tmpIWRCTab
             (idpay_sheet,
              rownum,
              is_negative,
              pay_type_code,
              work_state,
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
      SELECT    t1.idpay_sheet,
                COALESCE(t1.rownum, t2.rownum) AS sequence,
                NULL AS is_negative,
                NULL AS pay_type_code,
                NULL AS work_state,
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
      FROM      #tmpIWRTx t1
      LEFT JOIN #tmpIWRTx2 t2 ON t1.idpay_sheet = t2.idpay_sheet
                                 AND t1.rownum = t2.rownum
      GROUP     BY
        t1.idpay_sheet,
        COALESCE(t1.rownum, t2.rownum)

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      UPDATE #tmpIWRCTab
      SET    pay_type_code = t1.pay_type_code,
             is_negative = t1.is_negative,
             work_state = t1.work_state,
             pay_units = t1.pay_units,
             pay_rate = t1.pay_rate,
             pay_gross = t1.pay_gross,
             pay_taxable_gross = t1.pay_taxable_gross,
             pay_nontaxable_gross = t1.pay_nontaxable_gross,
             pay_taxable_units = t1.pay_taxable_units,
             pay_nontaxable_units = t1.pay_nontaxable_units
      FROM   #tmpIWRCTab tr,
             #tmpIWRTx t1
      WHERE  tr.idpay_sheet = t1.idpay_sheet
             AND tr.rownum = t1.rownum
             AND t1.tx_type = 'PAY'

      UPDATE #tmpIWRCTab
      SET    ded_type_code = t1.pay_type_code,
             ded_units = t1.pay_units,
             ded_rate = t1.pay_rate,
             ded_gross = t1.pay_gross
      FROM   #tmpIWRCTab tr,
             #tmpIWRTx t1
      WHERE  tr.idpay_sheet = t1.idpay_sheet
             AND tr.rownum = t1.rownum
             AND t1.tx_type = 'DED'

  /* WARNING: THE UPDATE STATEMENT WAS COMMENTED, BECAUSE SYNTAX ERROR OR ACCESS VIOLATION: COLUMN '' FOUND IN MORE THAN ONE TABLE.
  UPDATE TMPIWRCTAB TR, TMPIWRTX T1
  SET DED_TYPE_CODE = T1.PAY_TYPE_CODE,
   DED_UNITS = T1.PAY_UNITS,
   DED_RATE = T1.PAY_RATE,
   DED_GROSS = T1.PAY_GROSS
  WHERE TR.IDPAY_SHEET = T1.IDPAY_SHEET 
       AND TR.ROWNUM = T1.ROWNUM
       AND T1.TX_TYPE = 'DED';*/
      --	-------------------------------------
      --	allowances for res state, work states
      --	-------------------------------------
      IF OBJECT_ID('tempdb..#zz_ig_employee_states') IS NOT NULL
        DROP TABLE #zz_ig_employee_states

      CREATE TABLE #zz_ig_employee_states
        (
           ideor_employee BIGINT,
           state          VARCHAR(15),
           idpay_sheet    BIGINT,
           info_date      DATETIME
        )

      CREATE INDEX ix_zz_ig_employee_states_ideor_employee
        ON #zz_ig_employee_states(ideor_employee ASC, state)

      INSERT INTO #zz_ig_employee_states
                  (ideor_employee,
                   state,
                   idpay_sheet,
                   info_date)
      --	res state
      SELECT     DISTINCT
                 #tmpiwrkeys.ideor_employee,
                 eor_emp_addr.state,
                 #tmpiwrkeys.idpay_sheet,
                 #tmpiwrkeys.as_of_date
      FROM       #tmpIWRKeys
      INNER JOIN ps_pay_sheet sheet ON #tmpiwrkeys.idpay_sheet = sheet.idpay_sheet
                                       AND sheet.deleted = 0
      LEFT JOIN  eo_eor_employee_address eor_emp_addr ON sheet.ideor_employee_address_res = eor_emp_addr.ideor_employee_address
      WHERE      #tmpiwrkeys.is_corp = 0
      UNION -- work states
      SELECT     DISTINCT
                 #tmpiwrkeys1.ideor_employee,
                 loc.loc_code AS work_state,
                 #tmpiwrkeys1.idpay_sheet,
                 MAX(#tmpiwrkeys1.as_of_date) AS as_of_date
      FROM       #tmpIWRKeys1
      INNER JOIN pc_pay_card_gross pcGross ON #tmpiwrkeys1.idpay_sheet = pcGross.idpay_sheet
                                              AND pcGross.deleted = 0
      LEFT JOIN  su_location loc ON pcGross.idlocation = loc.idlocation
      WHERE      #tmpiwrkeys1.is_corp = 0
      GROUP      BY
        #tmpiwrkeys1.ideor_employee,
        pcGross.work_state,
        loc.loc_code,
        #tmpiwrkeys1.idpay_sheet

      --,
      --            #tmpIWRKeys1.as_of_date
      --	       
      IF OBJECT_ID('tempdb..#zz_ig_employee_state_w4') IS NOT NULL
        DROP TABLE #zz_ig_employee_state_w4

      CREATE TABLE #zz_ig_employee_state_w4
        (
           ideor_employee BIGINT,
           state          VARCHAR(5),
           info_date      DATETIME,
           w4source       VARCHAR(15),
           w4_parms       VARCHAR(MAX)
        )

      EXECUTE rp_get_allowances_for_states

      --	duplicate for non-res
      IF OBJECT_ID('tempdb..#zz_ig_employee_state_w42') IS NOT NULL
        DROP TABLE #zz_ig_employee_state_w42

      SELECT *
      INTO   #zz_ig_employee_state_w42
      FROM   #zz_ig_employee_state_w4

--Occ Description

SELECT sheet.idpay_Sheet,
REPLACE(STUFF((SELECT DISTINCT
concat(',', pcGross.occ_description)
FROM   pc_pay_card_gross pcGross
WHERE  pcGross.idpay_sheet = sheet.idpay_sheet
AND pcGross.deleted = 0
FOR XML PATH ('')), 1, 1, ''), '&amp;', '&') AS occ_description
INTO #tocc_desc
FROM dbo.ps_pay_sheet sheet JOIN #tmpIWRKeys tkeys ON tkeys.idpay_sheet = sheet.idpay_sheet

--unionlocal
SELECT sheet.idpay_Sheet,
REPLACE(STUFF((SELECT     DISTINCT
concat(',', unionLocal11.description)
FROM       #tmpIWRKeys tmpIWRKeys11
INNER JOIN ps_pay_sheet sheet11 ON tmpIWRKeys11.idpay_sheet = sheet11.idpay_sheet
AND sheet11.deleted = 0
INNER JOIN pr_invoice_group inv_grp11 ON sheet11.idinvoice_group = inv_grp11.idinvoice_group
AND inv_grp11.deleted = 0
INNER JOIN pr_invoice inv11 ON inv_grp11.idinvoice_group = inv11.idinvoice_group
AND inv11.deleted = 0
INNER JOIN pa_batch batch11 ON inv11.idinvoice = batch11.idinvoice
AND batch11.deleted = 0
INNER JOIN cl_project proj11 ON batch11.idproject = proj11.idproject
AND proj11.deleted = 0
INNER JOIN cl_client cli11 ON inv_grp11.idclient = cli11.idclient
AND cli11.deleted = 0
LEFT JOIN  cl_client_billing_contact clAddr11 ON cli11.idclient = clAddr11.idclient
AND clAddr11.addr_type = 'P'
AND clAddr11.deleted = 0
INNER JOIN ax_office office11 ON COALESCE(inv_grp11.idoffice_invoice, batch11.idoffice_invoice) = office11.idoffice
AND office11.deleted = 0
INNER JOIN pc_pay_card_gross pcGross11 ON sheet11.idpay_sheet = pcGross11.idpay_sheet
AND pcGross11.deleted = 0
LEFT JOIN  ax_union_local unionLocal11 ON pcGross11.idunionlocal = unionLocal11.idunionlocal
AND unionLocal11.deleted = 0
WHERE      sheet.idpay_sheet = sheet11.idpay_sheet
AND unionLocal11.deleted = 0
ORDER      BY
concat(',', unionLocal11.description)
FOR XML PATH ('')), 1, 1, ''), '&amp;', '&') AS unionLocal
INTO #tunionlocal
FROM dbo.ps_pay_sheet sheet JOIN #tmpIWRKeys tkeys ON tkeys.idpay_sheet = sheet.idpay_sheet


--Work States
SELECT sheet.idpay_sheet,
STUFF((SELECT    DISTINCT
loc.loc_code AS work_state
FROM      pc_pay_card_gross pcGross
LEFT JOIN su_location loc ON pcGross.idlocation = loc.idlocation
WHERE     pcGross.idpay_sheet = sheet.idpay_sheet
AND pcGross.deleted = 0
ORDER     BY
loc.loc_code
FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS work_states
INTO #tworkstates
FROM dbo.ps_pay_sheet sheet JOIN #tmpIWRKeys tkeys ON tkeys.idpay_sheet = sheet.idpay_sheet

      -- ALTER TABLE zz_ig_employee_state_w42 Add INDEX ix_ideor_employee(ideor_employee));
      --
      --  ---------------------------------
      --  pay sheet header data
      --  ---------------------------------
      INSERT #tmpIWRRegister
      SELECT     MAX(#tmpiwrkeys.idpay_sheet) AS idPay_sheet,
                 MAX(office.process_center_name) AS Process_Center_Name,
                 isnull(MAX(office.addr_line_1), '') AS Addr_Line_1,
                 isnull(MAX(office.addr_line_2), '') AS Addr_Line_2,
                 isnull(MAX(office.addr_city), '') AS Addr_City,
                 isnull(MAX(office.addr_state), '') AS Addr_State,
                 isnull(MAX(office.addr_zip), '') AS Addr_Zip,
                 isnull(MAX(office.addr_country), '') AS Addr_Country,
                 isnull(MAX(office.phone), '') AS phone,
                 MAX(cli.am_customer_num) AS am_customer_num,
                 MAX(cli.idclient) AS idClient,
                 /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT IF(ISNULL(clAddr.production_company,'') != '', clAddr.production_company, cli.Client_Name) 
                                                       		ORDER BY IF(ISNULL(clAddr.production_company,'') != '', clAddr.production_company, cli.Client_Name))*/
                 STUFF((SELECT     DISTINCT
                                   -- cl.client_name 
                                   CASE
                                     WHEN isnull(clAddr1.production_company, '') != '' THEN
                                       clAddr1.production_company
                                     ELSE
                                       cli1.client_name
                                   END
                        FROM       #tmpIWRKeys keys
                        INNER JOIN ps_pay_sheet sheet1 ON keys.idpay_sheet = sheet1.idpay_sheet
                                                          AND sheet1.deleted = 0
                        INNER JOIN pr_invoice_group inv_grp1 ON sheet1.idinvoice_group = inv_grp1.idinvoice_group
                                                                AND inv_grp1.deleted = 0
                        INNER JOIN pr_invoice inv1 ON inv_grp1.idinvoice_group = inv1.idinvoice_group
                                                      AND inv1.deleted = 0
                        INNER JOIN pa_batch batch1 ON inv1.idinvoice = batch1.idinvoice
                                                      AND batch1.deleted = 0
                        INNER JOIN cl_project proj1 ON batch1.idproject = proj1.idproject
                                                       AND proj1.deleted = 0
                        INNER JOIN cl_client cli1 ON inv_grp1.idclient = cli1.idclient
                                                     AND cli1.deleted = 0
                        LEFT JOIN  cl_client_billing_contact clAddr1 ON cli1.idclient = clAddr1.idclient
                                                                        AND clAddr1.addr_type = 'P'
                                                                        AND clAddr1.deleted = 0
                        INNER JOIN ax_office office1 ON COALESCE(inv_grp1.idoffice_invoice, batch1.idoffice_invoice) = office1.idoffice
                                                        AND office1.deleted = 0
                        INNER JOIN pc_pay_card_gross pcGross1 ON sheet1.idpay_sheet = pcGross1.idpay_sheet
                                                                 AND pcGross1.deleted = 0
                        INNER JOIN tc_timecard_header tcHeader1 ON pcGross1.idtimecard_header = tcHeader1.idtimecard_header
                                                                   AND tcHeader1.deleted = 0
                        INNER JOIN pc_pay_card payCard1 ON tcHeader1.idtimecard_header = payCard1.idtimecard_header
                                                           AND payCard1.deleted = 0
                        INNER JOIN aa_eor eor1 ON inv_grp1.ideor = eor1.ideor
                                                  AND eor1.deleted = 0
                        LEFT JOIN  cl_client_prod_job_num cliProd1 ON keys.idclient_prod_job_num = cliProd1.idclient_prod_job_num
                                                                      AND cliProd1.deleted = 0
                        WHERE      sheet.idpay_sheet = sheet1.idpay_sheet
                                   AND (CASE
                                          WHEN @pAggregateBy = 'CPJN' THEN
                                            concat(cliProd.prod_job_num, ' : ', cliProd.description)
                                          ELSE
                                            ''
                                        END) = (CASE
                                                  WHEN @pAggregateBy = 'CPJN' THEN
                                                    concat(cliProd1.prod_job_num, ' : ', cliProd1.description)
                                                  ELSE
                                                    ''
                                                END)
                        ORDER      BY
                         CASE
                           WHEN isnull(clAddr1.production_company, '') != '' THEN
                             clAddr1.production_company
                           ELSE
                             cli1.client_name
                         END
                        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS Client_Name,
                 /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT proj.contract_type ORDER BY proj.contract_type)*/
                 STUFF((SELECT DISTINCT
                               cp.contract_type
                        FROM   cl_project cp
                        WHERE  cp.idproject = MAX(batch.idproject)
                               AND cp.deleted = 0
                        ORDER  BY
                         cp.contract_type
                        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS client_type,
                 /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT proj.Proj_Name ORDER BY proj.Proj_Name)*/
                 REPLACE(STUFF((SELECT     DISTINCT
                                           concat(',', proj12.proj_name)
                                FROM       #tmpIWRKeys tmpIWRKeys12
                                INNER JOIN ps_pay_sheet sheet12 ON tmpIWRKeys12.idpay_sheet = sheet12.idpay_sheet
                                                                   AND sheet12.deleted = 0
                                INNER JOIN pr_invoice_group inv_grp12 ON sheet12.idinvoice_group = inv_grp12.idinvoice_group
                                                                         AND inv_grp12.deleted = 0
                                INNER JOIN pr_invoice inv12 ON inv_grp12.idinvoice_group = inv12.idinvoice_group
                                                               AND inv12.deleted = 0
                                INNER JOIN pa_batch batch12 ON inv12.idinvoice = batch12.idinvoice
                                                               AND batch12.deleted = 0
                                INNER JOIN cl_project proj12 ON batch12.idproject = proj12.idproject
                                                                AND proj12.deleted = 0
                                WHERE      sheet.idpay_sheet = sheet12.idpay_sheet
                                           AND proj12.deleted = 0
                                ORDER      BY
                                 concat(',', proj12.proj_name)
                                FOR XML PATH ('')), 1, 1, ''), '&amp;', '&') AS Proj_Name,
                 /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT proj.job_number ORDER BY proj.job_number)*/
                 STUFF((SELECT DISTINCT
                               cp.job_number
                        FROM   cl_project cp
                        WHERE  cp.idproject = MAX(batch.idproject)
                               AND cp.deleted = 0
                        ORDER  BY
                         cp.job_number
                        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS job_number,
                 MAX(inv_grp.idproject) AS idProject,
                 MAX(sheet.idproject_employee) AS idproject_employee,
                 MAX(sheet.ideor_employee) AS ideor_employee,
                 MAX(sheet.ssn) AS SSN,
                 concat('xxx-xx-', SUBSTRING(MAX(sheet.ssn), 6, 4)) AS SSN_masked,
                 concat((isnull(concat(MAX(sheet.last_name), ', '), '')), isnull(MAX(sheet.first_name), ''), (isnull(concat(' ', MAX(sheet.middle_initial)), ''))) AS payee,
                 COALESCE((CASE
                             WHEN MAX(eor_emp_addr_mail.address_1) IS NULL THEN
                               NULL
                             ELSE
                               concat(MAX(eor_emp_addr_mail.address_1), (CASE
                                                                           WHEN (isnull(MAX(eor_emp_addr_mail.address_2), '') = '') THEN
                                                                             ', '
                                                                           ELSE
                                                                             concat(' ', MAX(eor_emp_addr_mail.address_2), ', ')
                                                                         END), isnull(MAX(eor_emp_addr_mail.city), ''), ', ', isnull(MAX(eor_emp_addr_mail.state), ''), ' ',
                               isnull(MAX(eor_emp_addr_mail.zip), ''), ' ',
                                      isnull(MAX(eor_emp_addr_mail.country), ''))
                           END), (CASE
                                    WHEN MAX(eor_emp_addr.address_1) IS NULL THEN
                                      NULL
                                    ELSE
                                      concat(MAX(eor_emp_addr.address_1), (CASE
                                                                             WHEN (isnull(MAX(eor_emp_addr.address_2), '') = '') THEN
                                                                               ', '
                                                                             ELSE
                                                                               concat(' ', MAX(eor_emp_addr.address_2), ', ')
                                                                           END), isnull(MAX(eor_emp_addr.city), ''), ', ', isnull(MAX(eor_emp_addr.state), ''), ' ', isnull(MAX(eor_emp_addr.zip), ''),
                                      ' ',
                                             isnull(MAX(eor_emp_addr.country), ''))
                                  END)) AS emp_address,
                 MAX(agent.agent_name) AS agent_name,
                 CASE
                   WHEN MAX(agent.address1) IS NULL THEN
                     NULL
                   ELSE
                     -- RTRIM(LTRIM(Isnull(MAX(agent.address1), NULL))),
                     concat(MAX(agent.address1), (CASE
                                                    WHEN RTRIM(LTRIM(isnull(MAX(agent.address2), ''))) = '' THEN
                                                      ', '
                                                    ELSE
                                                      concat(' ', MAX(agent.address2), ', ')
                                                  END), isnull(MAX(agent.city), ''), ', ', isnull(MAX(agent.state), ''), ' ', isnull(MAX(agent.zip), ''), ' ', (CASE
                                                                                                                                                                  WHEN (
                     isnull(MAX(agent.country), 'US') = 'US') THEN
                                                                                                                                                                    ''
                                                                                                                                                                  ELSE
                                                                                                                                                                    MAX(agent.country)
                                                                                                                                                                END))
                 END AS agent_address,
                 MAX(loan_out.corp_name) AS corp_name,
                 MAX(loan_out.fed_id) AS fed_id,
                 COALESCE((CASE
                             WHEN MAX(eor_emp_addr_mail.address_1) IS NULL THEN
                               NULL
                             ELSE
                               concat(MAX(eor_emp_addr_mail.address_1), (CASE
                                                                           WHEN (isnull(MAX(eor_emp_addr_mail.address_2), '') = '') THEN
                                                                             ', '
                                                                           ELSE
                                                                             concat(' ', MAX(eor_emp_addr_mail.address_2), ', ')
                                                                         END), isnull(MAX(eor_emp_addr_mail.city), ''), ', ', isnull(MAX(eor_emp_addr_mail.state), ''), ' ',
                               isnull(MAX(eor_emp_addr_mail.zip), ''), ' ',
                                      isnull(MAX(eor_emp_addr_mail.country), ''))
                           END), (CASE
                                    WHEN MAX(loan_out.address_1) IS NULL THEN
                                      NULL
                                    ELSE
                                      concat(MAX(loan_out.address_1), (CASE
                                                                         WHEN (isnull(MAX(loan_out.address_2), '') = '') THEN
                                                                           ', '
                                                                         ELSE
                                                                           concat(' ', MAX(loan_out.address_2), ', ')
                                                                       END), isnull(MAX(loan_out.city), ''), ', ', isnull(MAX(loan_out.state), ''), ' ', isnull(MAX(loan_out.zip), ''), ' ',
                                      isnull(MAX(loan_out.country), ''))
                                  END)) AS corp_address,
                 CASE
                   WHEN UPPER(MAX(emp_type.description)) = 'CORPORATION' THEN
                     1
                   ELSE
                     0
                 END AS is_corp,
                 MAX(emp_type.description) AS employee_type,
                 MAX(eor_emp_addr.state) AS res_state,
                 MAX(w4lu.description) AS filing_status,
                 MAX(w4_fed.num_allowances) AS num_allowances,
                 concat('<SPAN STYLE="white-space: pre">', REPLACE(dbo.rpad('Res State:', 15, '^'), '^', '&nbsp;'), '<b>',
                 -- + Replace(Rpad(NULL/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT ISNULL(eor_emp_addr.state,'') ORDER BY eor_emp_addr.state)*/, 20, '^'), '^', '&nbsp;')
                 REPLACE(dbo.rpad(STUFF((SELECT     DISTINCT
                                                    eor_emp_addr2.state
                                         FROM       #tmpIWRKeys keys
                                         INNER JOIN ps_pay_sheet sheet2 ON keys.idpay_sheet = sheet2.idpay_sheet
                                                                           AND sheet2.deleted = 0
                                         INNER JOIN pr_invoice_group inv_grp2 ON sheet2.idinvoice_group = inv_grp2.idinvoice_group
                                                                                 AND inv_grp2.deleted = 0
                                         INNER JOIN pr_invoice inv2 ON inv_grp2.idinvoice_group = inv2.idinvoice_group
                                                                       AND inv2.deleted = 0
                                         INNER JOIN pa_batch batch2 ON inv2.idinvoice = batch2.idinvoice
                                                                       AND batch2.deleted = 0
                                         INNER JOIN cl_project proj2 ON batch2.idproject = proj2.idproject
                                                                        AND proj2.deleted = 0
                                         INNER JOIN cl_client cli2 ON inv_grp2.idclient = cli2.idclient
                                                                      AND cli2.deleted = 0
                                         INNER JOIN ax_office office2 ON COALESCE(inv_grp2.idoffice_invoice, batch2.idoffice_invoice) = office2.idoffice
                                                                         AND office2.deleted = 0
                                         INNER JOIN pc_pay_card_gross pcGross2 ON sheet2.idpay_sheet = pcGross2.idpay_sheet
                                                                                  AND pcGross2.deleted = 0
                                         INNER JOIN tc_timecard_header tcHeader2 ON pcGross2.idtimecard_header = tcHeader2.idtimecard_header
                                                                                    AND tcHeader2.deleted = 0
                                         INNER JOIN pc_pay_card payCard2 ON tcHeader2.idtimecard_header = payCard2.idtimecard_header
                                                                            AND payCard2.deleted = 0
                                         INNER JOIN aa_eor eor2 ON inv_grp2.ideor = eor2.ideor
                                                                   AND eor2.deleted = 0
                                         LEFT JOIN  eo_eor_employee_address eor_emp_addr2 ON sheet2.ideor_employee_address_res = eor_emp_addr2.ideor_employee_address
                                         LEFT JOIN  cl_client_prod_job_num cliProd2 ON keys.idclient_prod_job_num = cliProd2.idclient_prod_job_num
                                                                                       AND cliProd2.deleted = 0
                                         WHERE      sheet.idpay_sheet = sheet2.idpay_sheet
                                                    AND CASE
                                                          WHEN @pAggregateBy = 'CPJN' THEN
                                                            concat(cliProd.prod_job_num, ' : ', cliProd.description)
                                                          ELSE
                                                            ''
                                                        END = CASE
                                                                WHEN @pAggregateBy = 'CPJN' THEN
                                                                  concat(cliProd2.prod_job_num, ' : ', cliProd2.description)
                                                                ELSE
                                                                  ''
                                                              END
                                         ORDER      BY
                                          eor_emp_addr2.state
                                         FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, ''), 20, '^'), '^', '&nbsp;'), '</b>',
                 /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT ISNULL(w4_res.W4_parms,'') ORDER BY w4_res.W4_parms)*/
                 STUFF((SELECT     DISTINCT
                                   isnull(w4_res2.w4_parms, '')
                        FROM       #tmpIWRKeys keys
                        INNER JOIN ps_pay_sheet sheet2 ON keys.idpay_sheet = sheet2.idpay_sheet
                                                          AND sheet2.deleted = 0
                        INNER JOIN pr_invoice_group inv_grp2 ON sheet2.idinvoice_group = inv_grp2.idinvoice_group
                                                                AND inv_grp2.deleted = 0
                        INNER JOIN pr_invoice inv2 ON inv_grp2.idinvoice_group = inv2.idinvoice_group
                                                      AND inv2.deleted = 0
                        INNER JOIN pa_batch batch2 ON inv2.idinvoice = batch2.idinvoice
                                                      AND batch2.deleted = 0
                        INNER JOIN cl_project proj2 ON batch2.idproject = proj2.idproject
                                                       AND proj2.deleted = 0
                        INNER JOIN cl_client cli2 ON inv_grp2.idclient = cli2.idclient
                                                     AND cli2.deleted = 0
                        INNER JOIN ax_office office2 ON COALESCE(inv_grp2.idoffice_invoice, batch2.idoffice_invoice) = office2.idoffice
                                                        AND office2.deleted = 0
                        INNER JOIN pc_pay_card_gross pcGross2 ON sheet2.idpay_sheet = pcGross2.idpay_sheet
                                                                 AND pcGross2.deleted = 0
                        INNER JOIN tc_timecard_header tcHeader2 ON pcGross2.idtimecard_header = tcHeader2.idtimecard_header
                                                                   AND tcHeader2.deleted = 0
                        INNER JOIN pc_pay_card payCard2 ON tcHeader2.idtimecard_header = payCard2.idtimecard_header
                                                           AND payCard2.deleted = 0
                        INNER JOIN aa_eor eor2 ON inv_grp2.ideor = eor2.ideor
                                                  AND eor2.deleted = 0
                        LEFT JOIN  eo_eor_employee_address eor_emp_addr2 ON sheet2.ideor_employee_address_res = eor_emp_addr2.ideor_employee_address
                        LEFT JOIN  #zz_ig_employee_state_w4 w4_res2 ON eor_emp_addr2.ideor_employee = w4_res2.ideor_employee
                                                                       AND eor_emp_addr2.state = w4_res2.state
                        LEFT JOIN  cl_client_prod_job_num cliProd2 ON keys.idclient_prod_job_num = cliProd2.idclient_prod_job_num
                                                                      AND cliProd2.deleted = 0
                        WHERE      sheet.idpay_sheet = sheet2.idpay_sheet
                                   AND CASE
                                         WHEN @pAggregateBy = 'CPJN' THEN
                                           concat(cliProd.prod_job_num, ' : ', cliProd.description)
                                         ELSE
                                           ''
                                       END = CASE
                                               WHEN @pAggregateBy = 'CPJN' THEN
                                                 concat(cliProd2.prod_job_num, ' : ', cliProd2.description)
                                               ELSE
                                                 ''
                                             END
                        ORDER      BY
                         isnull(w4_res2.w4_parms, '')
                        FOR XML PATH ('')), 1, 1, ''), '</SPAN>') AS res_stateTaxFiling,
                 CASE
                   WHEN MAX(w4_non_res.state) IS NULL THEN
                     NULL
                   ELSE
                     concat('<SPAN STYLE="white-space: pre">',
                     /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT 
                     REPLACE(RPAD('Oth State:',15,'^'),'^','&nbsp;'), 
                     '<b>', REPLACE(RPAD(ISNULL(w4_non_res.state,''),20,'^'),'^','&nbsp;'),'</b>',
                     ISNULL(w4_non_res.W4_parms,'') ORDER BY ISNULL(w4_non_res.state,''), ISNULL(w4_non_res.W4_parms,'') SEPARATOR '<br>')*/
                     STUFF((SELECT     DISTINCT
                                       'Oth State:' + REPLICATE('&nbsp;', 5) + '<b>'
                                       + isnull(w4_non_res2.state, '') + '</b>'
                                       + REPLICATE('&nbsp;', 18)
                                       + isnull(w4_non_res2.w4_parms, '') + '<br>'
                            FROM       #tmpIWRKeys keys
                            INNER JOIN ps_pay_sheet sheet2 ON keys.idpay_sheet = sheet2.idpay_sheet
                                                              AND sheet2.deleted = 0
                            INNER JOIN pr_invoice_group inv_grp2 ON sheet2.idinvoice_group = inv_grp2.idinvoice_group
                                                                    AND inv_grp2.deleted = 0
                            INNER JOIN pr_invoice inv2 ON inv_grp2.idinvoice_group = inv2.idinvoice_group
                                                          AND inv2.deleted = 0
                            INNER JOIN pa_batch batch2 ON inv2.idinvoice = batch2.idinvoice
                                                          AND batch2.deleted = 0
                            INNER JOIN cl_project proj2 ON batch2.idproject = proj2.idproject
                                                           AND proj2.deleted = 0
                            INNER JOIN cl_client cli2 ON inv_grp2.idclient = cli2.idclient
                                                         AND cli2.deleted = 0
                            INNER JOIN ax_office office2 ON COALESCE(inv_grp2.idoffice_invoice, batch2.idoffice_invoice) = office2.idoffice
                                                            AND office2.deleted = 0
                            INNER JOIN pc_pay_card_gross pcGross2 ON sheet2.idpay_sheet = pcGross2.idpay_sheet
                                                                     AND pcGross2.deleted = 0
                            INNER JOIN tc_timecard_header tcHeader2 ON pcGross2.idtimecard_header = tcHeader2.idtimecard_header
                                                                       AND tcHeader2.deleted = 0
                            INNER JOIN pc_pay_card payCard2 ON tcHeader2.idtimecard_header = payCard2.idtimecard_header
                                                               AND payCard2.deleted = 0
                            INNER JOIN aa_eor eor2 ON inv_grp2.ideor = eor2.ideor
                                                      AND eor2.deleted = 0
                            LEFT JOIN  eo_eor_employee_address eor_emp_addr2 ON sheet2.ideor_employee_address_res = eor_emp_addr2.ideor_employee_address
                            LEFT JOIN  #zz_ig_employee_state_w42 w4_non_res2 ON eor_emp_addr2.ideor_employee = w4_non_res2.ideor_employee
                                                                                AND eor_emp_addr2.state != w4_non_res2.state
                            LEFT JOIN  cl_client_prod_job_num cliProd2 ON keys.idclient_prod_job_num = cliProd2.idclient_prod_job_num
                                                                          AND cliProd2.deleted = 0
                            WHERE      sheet.idpay_sheet = sheet2.idpay_sheet
                                       AND CASE
                                             WHEN @pAggregateBy = 'CPJN' THEN
                                               concat(cliProd.prod_job_num, ' : ', cliProd.description)
                                             ELSE
                                               ''
                                           END = CASE
                                                   WHEN @pAggregateBy = 'CPJN' THEN
                                                     concat(cliProd2.prod_job_num, ' : ', cliProd2.description)
                                                   ELSE
                                                     ''
                                                 END
                            ORDER      BY
                             'Oth State:' + REPLICATE('&nbsp;', 5) + '<b>'
                             + isnull(w4_non_res2.state, '') + '</b>'
                             + REPLICATE('&nbsp;', 18)
                             + isnull(w4_non_res2.w4_parms, '') + '<br>'
                            FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, ''), '</SPAN>')
                 END AS other_stateTaxFiling,
                 MAX(inv_grp.pay_date) pay_date,
                 MAX(inv_grp.idinvoice_group) AS idInvoice_group,
                 CASE
                   WHEN (@pAggregateBy = 'CPJN'
                          OR isnull(@pCPJob_from, '') != '') THEN
                     isnull(MAX(cliProd.prod_job_num), '')
                   ELSE
                     ''
                 END AS prod_job_num,
                 CASE
                   WHEN (@pAggregateBy = 'CPJN'
                          OR isnull(@pCPJob_from, '') != '') THEN
                     isnull(MAX(cliProd.description), '')
                   ELSE
                     ''
                 END AS prod_job_desc,
                 /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT inv.invoice_num ORDER BY inv.invoice_num)*/
                 STUFF((SELECT DISTINCT
                               inv.invoice_num
                        FROM   pr_invoice inv
                        WHERE  inv.idinvoice_group = MAX(inv_grp.idinvoice_group)
                               AND inv.deleted = 0
                        ORDER  BY
                         inv.invoice_num
                        FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS invoices,
                 /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT batch.idBatch ORDER BY batch.idBatch)*/
                 STUFF((SELECT DISTINCT
                               concat(',', batch.idbatch)
                        FROM   pa_batch batch
                        WHERE  batch.idinvoice = MAX(inv.idinvoice)
                               AND batch.deleted = 0
                        ORDER  BY
                         concat(',', batch.idbatch)
                        FOR XML PATH ('')), 1, 1, '') AS batches,
                 /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT pcGross.occ_description)*/
                 --REPLACE(STUFF((SELECT DISTINCT
                 --                      concat(',', pcGross.occ_description)
                 --               FROM   pc_pay_card_gross pcGross
                 --               WHERE  pcGross.idpay_sheet = sheet.idpay_sheet
                 --                      AND pcGross.deleted = 0
                 --               FOR XML PATH ('')), 1, 1, ''), '&amp;', '&') AS occ_description,
			  MAX(occ.occ_description),
                 MAX(sheet.pay_frequency) AS pay_frequency,
                 /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT unionlocal.description)*/
                 --REPLACE(STUFF((SELECT     DISTINCT
                 --                          concat(',', unionLocal11.description)
                 --               FROM       #tmpIWRKeys tmpIWRKeys11
                 --               INNER JOIN ps_pay_sheet sheet11 ON tmpIWRKeys11.idpay_sheet = sheet11.idpay_sheet
                 --                                                  AND sheet11.deleted = 0
                 --               INNER JOIN pr_invoice_group inv_grp11 ON sheet11.idinvoice_group = inv_grp11.idinvoice_group
                 --                                                        AND inv_grp11.deleted = 0
                 --               INNER JOIN pr_invoice inv11 ON inv_grp11.idinvoice_group = inv11.idinvoice_group
                 --                                              AND inv11.deleted = 0
                 --               INNER JOIN pa_batch batch11 ON inv11.idinvoice = batch11.idinvoice
                 --                                              AND batch11.deleted = 0
                 --               INNER JOIN cl_project proj11 ON batch11.idproject = proj11.idproject
                 --                                               AND proj11.deleted = 0
                 --               INNER JOIN cl_client cli11 ON inv_grp11.idclient = cli11.idclient
                 --                                             AND cli11.deleted = 0
                 --               LEFT JOIN  cl_client_billing_contact clAddr11 ON cli11.idclient = clAddr11.idclient
                 --                                                                AND clAddr11.addr_type = 'P'
                 --                                                                AND clAddr11.deleted = 0
                 --               INNER JOIN ax_office office11 ON COALESCE(inv_grp11.idoffice_invoice, batch11.idoffice_invoice) = office11.idoffice
                 --                                                AND office11.deleted = 0
                 --               INNER JOIN pc_pay_card_gross pcGross11 ON sheet11.idpay_sheet = pcGross11.idpay_sheet
                 --                                                         AND pcGross11.deleted = 0
                 --               LEFT JOIN  ax_union_local unionLocal11 ON pcGross11.idunionlocal = unionLocal11.idunionlocal
                 --                                                         AND unionLocal11.deleted = 0
                 --               WHERE      sheet.idpay_sheet = sheet11.idpay_sheet
                 --                          AND unionLocal11.deleted = 0
                 --               ORDER      BY
                 --                concat(',', unionLocal11.description)
                 --               FOR XML PATH ('')), 1, 1, ''), '&amp;', '&') AS unionLocal,
				MAX(ulc.unionLocal),
                 /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT pcGross.work_state ORDER BY pcGross.work_state)*/
                 --STUFF((SELECT    DISTINCT
                 --                 loc.loc_code AS work_state
                 --       FROM      pc_pay_card_gross pcGross
                 --       LEFT JOIN su_location loc ON pcGross.idlocation = loc.idlocation
                 --       WHERE     pcGross.idpay_sheet = sheet.idpay_sheet
                 --                 AND pcGross.deleted = 0
                 --       ORDER     BY
                 --        loc.loc_code
                 --       FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 0, '') AS work_states,
				    MAX(ws.work_states),
                 MIN(CASE
                       WHEN payCard.is_negative_adjustment = 1 THEN
                         NULL
                       ELSE
                         pcGross.work_start_date
                     END) AS min_work_date,
                 MAX(CASE
                       WHEN payCard.is_negative_adjustment = 1 THEN
                         NULL
                       ELSE
                         pcGross.work_end_date
                     END) AS max_work_date,
                 -- '2015-01-01' AS work_days,
                 dbo.fn_paysheet_days_worked(sheet.idpay_sheet) AS work_days,
                 NULL AS idps_payment,
                 NULL AS payment_type,
                 NULL AS check_number,
                 NULL AS check_status,
                 (SELECT SUM(isnull(payment.amount, 0))
                  FROM   ps_payment payment
                  WHERE  payment.idpay_sheet = sheet.idpay_sheet
                         AND isnull(payment.check_number, 0) = isnull(MAX(sheet.check_number), 0)
                         AND payment.deleted = 0
                         AND payment.payment_type = 'C') AS check_amount,
                 (SELECT SUM(isnull(payment.amount, 0))
                  FROM   ps_payment payment
                  WHERE  payment.idpay_sheet = sheet.idpay_sheet
                         AND payment.deleted = 0
                         AND payment.payment_type = 'D') AS dd_amount,
                 CASE
                   WHEN isnull(@pAggregateBy, 'Invoice') = 'Invoice' THEN
                     CAST(MAX(inv_grp.idinvoice_group) AS CHAR)
                   WHEN @pAggregateBy = 'CPJN' THEN
                     isnull(concat(MAX(cliProd.prod_job_num), ' : ', MAX(cliProd.description)), '')
                   WHEN @pAggregateBy = 'Project' THEN
                     REPLACE(MAX(proj.proj_name), '&amp;', '&')
                   WHEN @pAggregateBy = 'Employee' THEN
                     MAX(sheet.ssn)
                   ELSE
                     MAX(inv.invoice_num)
                 END AS aggregate_by,
                 @pAggregateBy AS aggregate_by_header,
                 CASE
                   WHEN isnull(@pAggregateBy, 'Invoice') = 'Invoice' THEN
                     CAST(MAX(inv_grp.idinvoice_group) AS CHAR)
                   WHEN @pAggregateBy = 'Project' THEN
                     REPLACE(MAX(proj.proj_name), '&amp;', '&')
                   WHEN @pAggregateBy = 'CPJN' THEN
                     isnull(concat(MAX(cliProd.prod_job_num), ' : ', MAX(cliProd.description)), '')
                   WHEN @pAggregateBy = 'Employee' THEN
                     concat((isnull(concat(MAX(sheet.last_name), ', '), '')), isnull(MAX(sheet.first_name), ''), (isnull(concat(' ', MAX(sheet.middle_initial)), '')), isnull(MAX(sheet.ssn), CAST(
                                                            MAX(sheet.ideor_employee) AS CHAR)))
                   ELSE
                     'a1'
                 END AS order_by_1,
                 CASE
                   WHEN isnull(@pAggregateBy, 'Invoice') = 'Invoice' THEN
                     concat((isnull(concat(MAX(sheet.last_name), ', '), '')), isnull(MAX(sheet.first_name), ''), (isnull(concat(' ', MAX(sheet.middle_initial)), '')), isnull(MAX(sheet.ssn), CAST(
                                                                              MAX(sheet.ideor_employee) AS CHAR)))
                   WHEN @pAggregateBy = 'CPJN' THEN
                     CAST(MAX(inv_grp.idinvoice_group) AS VARCHAR)
                   WHEN @pAggregateBy = 'Employee' THEN
                     CAST(sheet.idpay_sheet AS VARCHAR)
                   ELSE
                     'a1'
                 END AS order_by_2,
                 MAX(eor.corp_name) AS eor_name,
                 CASE
                   WHEN MAX(eor.logo_path) IS NULL
                         OR MAX(eor.logo_path) = '' THEN
                     ''
                   ELSE
                     MAX(eor.logo_path)
                 END AS logo_path,
                 @SWGV_username AS UserName
      FROM       #tmpIWRKeys
      INNER JOIN ps_pay_sheet sheet ON #tmpiwrkeys.idpay_sheet = sheet.idpay_sheet
                                       AND sheet.deleted = 0
      INNER JOIN pr_invoice_group inv_grp ON sheet.idinvoice_group = inv_grp.idinvoice_group
                                             AND inv_grp.deleted = 0
      INNER JOIN pr_invoice inv ON inv_grp.idinvoice_group = inv.idinvoice_group
                                   AND inv.deleted = 0
      INNER JOIN pa_batch batch ON inv.idinvoice = batch.idinvoice
                                   AND batch.deleted = 0
      INNER JOIN cl_project proj ON batch.idproject = proj.idproject
                                    AND proj.deleted = 0
      INNER JOIN cl_client cli ON inv_grp.idclient = cli.idclient
                                  AND cli.deleted = 0
      LEFT JOIN  cl_client_billing_contact clAddr ON cli.idclient = clAddr.idclient
                                                     AND clAddr.addr_type = 'P'
                                                     AND clAddr.deleted = 0
      INNER JOIN ax_office office ON COALESCE(inv_grp.idoffice_invoice, batch.idoffice_invoice) = office.idoffice
                                     AND office.deleted = 0
      INNER JOIN pc_pay_card_gross pcGross ON sheet.idpay_sheet = pcGross.idpay_sheet
                                              AND pcGross.deleted = 0
      INNER JOIN tc_timecard_header tcHeader ON pcGross.idtimecard_header = tcHeader.idtimecard_header
                                                AND tcHeader.deleted = 0
      INNER JOIN pc_pay_card payCard ON tcHeader.idtimecard_header = payCard.idtimecard_header
                                        AND payCard.deleted = 0
      INNER JOIN aa_eor eor ON inv_grp.ideor = eor.ideor
                               AND eor.deleted = 0
      LEFT JOIN  aa_employee_type emp_type ON sheet.idemployee_type = emp_type.idemployee_type
                                              AND emp_type.deleted = 0
      LEFT JOIN  eo_eor_loan_out_corp loan_out ON sheet.ideor_loan_out_corp = loan_out.ideor_loan_out_corp
                                                  AND loan_out.deleted = 0
      LEFT JOIN  eo_eor_employee_w4_fed w4_fed ON sheet.ideor_employee_w4_fed = w4_fed.ideor_employee_w4_fed
      LEFT JOIN  su_lookup w4lu ON w4lu.lookup_name = 'FED_FILING_STATUS'
                                   AND w4lu.value = w4_fed.filing_status
      LEFT JOIN  eo_eor_employee_address eor_emp_addr ON sheet.ideor_employee_address_res = eor_emp_addr.ideor_employee_address
      LEFT JOIN  eo_eor_employee_address eor_emp_addr_mail ON sheet.ideor_employee_address_mail = eor_emp_addr_mail.ideor_employee_address
                                                              AND eor_emp_addr_mail.is_mailing_active = 1
      LEFT JOIN  ax_union_local unionLocal ON pcGross.idunionlocal = unionLocal.idunionlocal
                                              AND unionLocal.deleted = 0
      LEFT JOIN  cl_client_prod_job_num cliProd ON #tmpiwrkeys.idclient_prod_job_num = cliProd.idclient_prod_job_num
                                                   AND cliProd.deleted = 0
      LEFT JOIN  ax_agent agent ON sheet.idagent = agent.idagent
                                   AND sheet.is_pay_to_agent = 1
                                   AND agent.deleted = 0
      LEFT JOIN  #zz_ig_employee_state_w4 w4_res ON eor_emp_addr.ideor_employee = w4_res.ideor_employee
                                                    AND eor_emp_addr.state = w4_res.state
      LEFT JOIN  #zz_ig_employee_state_w42 w4_non_res ON eor_emp_addr.ideor_employee = w4_non_res.ideor_employee
                                                         AND eor_emp_addr.state != w4_non_res.state
      LEFT JOIN #tocc_desc occ ON occ.idpay_sheet = sheet.idpay_sheet
	 LEFT JOIN #tunionlocal ulc ON ulc.idpay_sheet = sheet.idpay_sheet
	 LEFT JOIN #tworkstates ws ON ws.idpay_sheet = sheet.idpay_sheet
      GROUP      BY
        sheet.idpay_sheet,
        CASE
          WHEN @pAggregateBy = 'CPJN' THEN
            concat(cliProd.prod_job_num, ' : ', cliProd.description)
          ELSE
            ''
        END

      -- SELECT description FROM 
      --,
      --            #tmpIWRKeys.idPay_sheet,
      --            office.Process_Center_Name,
      --            cli.am_customer_num,
      --            cli.idClient,
      --            inv_grp.idProject,
      --            sheet.idproject_employee,
      --            sheet.ideor_employee,
      --            sheet.SSN,
      --            sheet.idemployee_type,
      --            agent.agent_name,
      --            loan_out.corp_name,
      --            loan_out.fed_id,
      --            emp_type.description,
      --            -- eor_emp_addr.state,
      --            w4lu.description,
      --            w4_fed.num_allowances,
      --            inv_grp.pay_date,
      --            inv_grp.idInvoice_group,
      --            sheet.pay_frequency,
      --            eor.corp_name,
      --            sheet.first_name,
      --            sheet.last_name,
      --            sheet.middle_initial,
      --            batch.idProject,
      --inv.idInvoice
      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      --  
      --  payments (much better perf. as a separate update)
      --
      --  find first payment for each pay_sheet (incl reissue)
      INSERT #tmpChkSeq
      SELECT     #tmpiwrkeys.idpay_sheet,
                 MIN(COALESCE(paymentReissue.idps_payment, payment.idps_payment)) AS idps_payment
      FROM       #tmpIWRKeys
      INNER JOIN ps_payment payment ON #tmpiwrkeys.idpay_sheet = payment.idpay_sheet
                                       AND payment.deleted = 0
      LEFT JOIN  ps_payment paymentReissue ON payment.idps_payment = paymentReissue.idps_payment_reissue_from
                                              AND paymentReissue.deleted = 0
      LEFT JOIN  pc_pay_card payCard ON payment.idpay_card_void = payCard.idpay_card
                                        AND payCard.deleted = 0
      WHERE      (payment.idps_payment_void_from IS NULL
                   OR (payment.payment_status = 'V'
                       AND payCard.adjustment_type != 'CREDIT_DEBIT'))
      GROUP      BY
        #tmpiwrkeys.idpay_sheet

      -- ORDER BY NULL
      -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
      UPDATE #tmpIWRRegister
      SET    idps_payment = #tmpchkseq.idps_payment,
             payment_type = payment.payment_type,
             check_number = concat(isnull(payment.check_prefix, ''), isnull(CAST(payment.check_number AS VARCHAR), 'N/A')),
             check_status = payment.payment_status
      FROM   #tmpIWRRegister reg
             INNER JOIN #tmpChkSeq ON reg.idpay_sheet = #tmpchkseq.idpay_sheet
             INNER JOIN ps_payment payment ON #tmpchkseq.idps_payment = payment.idps_payment
                                              AND payment.deleted = 0

      --  PRINT 'TEST000'
      -- 
      --  additional checks 
      --
      SELECT     #tmpiwrregister.idpay_sheet,
                 aggregate_by,
                 order_by_1,
                 order_by_2,
                 #tmpiwrregister.ssn,
                 #tmpiwrregister.payee,
                 #tmpiwrregister.pay_date,
                 payment.idps_payment,
                 payment.payment_type,
                 concat(isnull(payment.check_prefix, ''), isnull(CONVERT(VARCHAR, payment.check_number), 'N/A')) AS check_number,
                 payment.payment_status AS check_status,
                 payment.amount AS check_amount
      INTO       #tmpIWRPayments
      FROM       #tmpIWRRegister
      INNER JOIN ps_payment paymentOne ON #tmpiwrregister.idps_payment = paymentOne.idps_payment
                                          AND paymentOne.deleted = 0
      INNER JOIN ps_payment payment ON paymentOne.idpay_sheet = payment.idpay_sheet
                                       AND payment.deleted = 0
      WHERE      concat(isnull(payment.check_prefix, ''), isnull(CONVERT(VARCHAR, payment.check_number), 'N/A')) != #tmpiwrregister.check_number
                 AND payment.idps_payment_void_from IS NULL
                 AND payment.payment_type = 'C'

  /*INSERT tmpIWRRegister (
      idPay_sheet ,
      aggregate_by ,
      order_by_1 ,
      order_by_2 ,
      SSN ,
      payee ,
      pay_date ,
      idps_payment ,
      payment_type ,
      check_number ,
      check_status ,
      check_amount)
  SELECT idPay_sheet ,
      aggregate_by ,
      order_by_1 ,
      order_by_2 ,
      SSN ,
      payee ,
      pay_date ,
      idps_payment ,
      payment_type ,
      check_number ,
      check_status ,
      check_amount
  FROM tmpIWRPayments;
  */
      --  -------------------------
      --  final resultset
      --  -------------------------
      SELECT    #tmpiwrregister.*,
                #tmpiwrctab.pay_type_code,
                #tmpiwrctab.work_state,
                #tmpiwrctab.pay_units,
                #tmpiwrctab.pay_rate,
                #tmpiwrctab.pay_gross,
                #tmpiwrctab.pay_taxable_gross,
                #tmpiwrctab.pay_nontaxable_gross,
                #tmpiwrctab.pay_taxable_units,
                #tmpiwrctab.pay_nontaxable_units,
                #tmpiwrctab.ded_type_code,
                #tmpiwrctab.ded_units,
                #tmpiwrctab.ded_rate,
                ISNULL(#tmpiwrctab.ded_gross, 0) AS ded_gross
      -- prod_job_num,prod_job_desc
      FROM      #tmpIWRRegister
      LEFT JOIN #tmpChkSeq ON #tmpiwrregister.idpay_sheet = #tmpchkseq.idpay_sheet
      LEFT JOIN #tmpIWRCTab ON #tmpiwrregister.idpay_sheet = #tmpiwrctab.idpay_sheet
                               AND #tmpiwrregister.idps_payment = #tmpchkseq.idps_payment
      ORDER     BY
        #tmpiwrregister.order_by_1,
        #tmpiwrregister.order_by_2,
        CASE
          WHEN ISNULL(@pOrderBy, 'Check') = 'Check' THEN
            #tmpiwrregister.check_number
          WHEN @pOrderBy = 'Employee Number' THEN
            #tmpiwrregister.ssn
          ELSE
            #tmpiwrregister.payee
        END,
        #tmpiwrregister.payee,
        #tmpiwrregister.pay_date,
        #tmpiwrregister.idpay_sheet,
        #tmpiwrregister.idps_payment,
        #tmpiwrctab.rownum

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tmpIWRKeys') IS NOT NULL
        DROP TABLE #tmpIWRKeys

      IF OBJECT_ID('tempdb..#tmpIWRTx') IS NOT NULL
        DROP TABLE #tmpIWRTx

      IF OBJECT_ID('tempdb..#tmpIWRTx2') IS NOT NULL
        DROP TABLE #tmpIWRTx2

      IF OBJECT_ID('tempdb..#tmpIWRCTab') IS NOT NULL
        DROP TABLE #tmpIWRCTab

      IF OBJECT_ID('tempdb..#tmpIWRRegister') IS NOT NULL
        DROP TABLE #tmpIWRRegister

      IF OBJECT_ID('tempdb..#tmpIWRPayments') IS NOT NULL
        DROP TABLE #tmpIWRPayments

      IF OBJECT_ID('tempdb..#tmpChkSeq') IS NOT NULL
        DROP TABLE #tmpChkSeq

      IF OBJECT_ID('tempdb..#tmpIWRKeys1') IS NOT NULL
        DROP TABLE #tmpIWRKeys1

      IF OBJECT_ID('tempdb..#tmpIWRKeys2') IS NOT NULL
        DROP TABLE #tmpIWRKeys2
  ----------------------------------------------------------------------------------------------------
  END


GO
GRANT EXECUTE ON  [dbo].[rp_register] TO [db_executor]
GO
