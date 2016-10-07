SET QUOTED_IDENTIFIER OFF

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_monthly_union_720] @pOffice            VARCHAR(50),
                                                  @pClient_from       VARCHAR(50),
                                                  @pClient_to         VARCHAR(50),
                                                  @pProject_from      VARCHAR(50),
                                                  @pProject_to        VARCHAR(50),
                                                  @pInvoiceGroup_from VARCHAR(50),
                                                  @pInvoiceGroup_to   VARCHAR(50),
                                                  @pInvoice_from      VARCHAR(50),
                                                  @pInvoice_to        VARCHAR(50),
                                                  @pBatch_from        VARCHAR(50),
                                                  @pBatch_to          VARCHAR(50),
                                                  @pUnion_from        VARCHAR(50),
                                                  @pUnion_to          VARCHAR(50),
                                                  @pContract_from     VARCHAR(50),
                                                  @pContract_to       VARCHAR(50),
                                                  @pWorkState_from    VARCHAR(50),
                                                  @pWorkState_to      VARCHAR(50),
                                                  @pInvoiceDate_from  VARCHAR(50),
                                                  @pInvoiceDate_to    VARCHAR(50),
                                                  @pCheckDate_from    VARCHAR(50),
                                                  @pCheckDate_to      VARCHAR(50),
                                                  @pWorkDate_from     VARCHAR(50),
                                                  @pWorkDate_to       VARCHAR(50),
                                                  @pSortBy            VARCHAR(50),
                                                  @pAggregateBy       VARCHAR(50),
                                                  @pPrintParams       VARCHAR(1),
                                                  @peor               VARCHAR(50),
                                                  @pUserId            VARCHAR(50)
AS
    SPROC:

    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      --Handling empty string and zeoroes
      IF @pOffice = ''
        SET @pOffice = NULL;

      IF @pClient_from = ''
        SET @pClient_from = NULL;

      IF @pClient_to = ''
        SET @pClient_to = NULL;

      IF @pProject_from = ''
        SET @pProject_from = NULL;

      IF @pProject_to = ''
        SET @pProject_to = NULL;

      IF @pInvoiceGroup_from = ''
        SET @pInvoiceGroup_from = NULL;

      IF @pInvoiceGroup_to = ''
        SET @pInvoiceGroup_to = NULL;

      IF @pInvoice_from = ''
        SET @pInvoice_from = NULL;

      IF @pInvoice_to = ''
        SET @pInvoice_to = NULL;

      IF @pBatch_from = ''
        SET @pBatch_from = NULL;

      IF @pBatch_to = ''
        SET @pBatch_to = NULL;

      IF @pUnion_from = ''
        SET @pUnion_from = NULL;

      IF @pUnion_to = ''
        SET @pUnion_to = NULL;

      IF @pContract_from = ''
        SET @pContract_from = NULL;

      IF @pContract_to = ''
        SET @pContract_to = NULL;

      IF @pWorkState_from = ''
        SET @pWorkState_from = NULL;

      IF @pWorkState_to = ''
        SET @pWorkState_to = NULL;

      IF @pInvoiceDate_from = ''
        SET @pInvoiceDate_from = NULL;

      IF @pInvoiceDate_to = ''
        SET @pInvoiceDate_to = NULL;

      IF @pCheckDate_from = ''
        SET @pCheckDate_from = NULL;

      IF @pCheckDate_to = ''
        SET @pCheckDate_to = NULL;

      IF @pWorkDate_from = ''
        SET @pWorkDate_from = NULL;

      IF @pWorkDate_to = ''
        SET @pWorkDate_to = NULL;

      -- Handling To params
      IF @pInvoice_to IS NULL
        SET @pInvoice_to = @pInvoice_from;

      IF @pBatch_to IS NULL
        SET @pBatch_to = @pBatch_from;

      IF @pInvoiceGroup_to IS NULL
        SET @pInvoiceGroup_to = @pInvoiceGroup_from;

      /*
      
      EXEC [CapsPay].[rp_monthly_union_720] @pOffice            = NULL,
                                                 @pClient_from       = NULL,
                                                 @pClient_to         = NULL,
                                                 @pProject_from      = NULL,
                                                 @pProject_to        = NULL,
                                                 @pInvoiceGroup_from = NULL,
                                                 @pInvoiceGroup_to   = NULL,
                                                 @pInvoice_from      = '1000610865',
                                                 @pInvoice_to        = '1000610865',
                                                 @pBatch_from        = NULL,
                                                 @pBatch_to          = NULL,
                                                 @pUnion_from        = NULL,
                                                 @pUnion_to          = NULL,
                                                 @pContract_from     = NULL,
                                                 @pContract_to       = NULL,
                                                 @pWorkState_from    = NULL,
                                                 @pWorkState_to      = NULL,
                                                 @pInvoiceDate_from  = NULL,
                                                 @pInvoiceDate_to    = NULL,
                                                 @pCheckDate_from    = NULL,
                                                 @pCheckDate_to      = NULL,
                                                 @pWorkDate_from     = NULL,
                                                 @pWorkDate_to       = NULL,
                                                 @pSortBy            = null,
                                                 @pAggregateBy       = NULL,
                                                 @pPrintParams       = 1,
                                                 @peor               = 1,
                                                 @pUserId            = 707
      
      
      
      
      
      */
      DECLARE @SWGV_username VARCHAR(100)
      DECLARE @SWGV_paramStr VARCHAR(MAX)

      SET @SWGV_username = (SELECT isnull(first_name, '') + ' '
                                   + isnull(last_name, '')
                            FROM   [CapsPay].Sys_security_user
                            WHERE  security_user_id = @pUserId)

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tEarnings') IS NOT NULL
        DROP TABLE #tEarnings

      IF OBJECT_ID('tempdb..#tEarningsAllGross') IS NOT NULL
        DROP TABLE #tEarningsAllGross

      IF OBJECT_ID('tempdb..#tDeductions') IS NOT NULL
        DROP TABLE #tDeductions

      IF OBJECT_ID('tempdb..#tFringe') IS NOT NULL
        DROP TABLE #tFringe

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult

      IF OBJECT_ID('tempdb..#tDate') IS NOT NULL
        DROP TABLE #tDate

      IF OBJECT_ID('tempdb..#tDateConcat') IS NOT NULL
        DROP TABLE #tDateConcat

      IF OBJECT_ID('tempdb..#tFilter_pr_pay_type') IS NOT NULL
        DROP TABLE #tFilter_pr_pay_type

      IF OBJECT_ID('tempdb..#tMax_ps_payment') IS NOT NULL
        DROP TABLE #tMax_ps_payment

      ----------------------------------------------------------------------------------------------------
      SET @SWGV_paramStr = ''

      IF @pOffice IS NOT NULL
        SET @SWGV_paramStr = @SWGV_paramStr + 'Office: ' + @pOffice + ';    '

      IF @pClient_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Client: ' + @pClient_from

            IF @pClient_to IS NOT NULL
               AND @pClient_to != @pClient_from
              SET @SWGV_paramStr = @SWGV_paramStr + @pClient_to + ';   '
            ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @pProject_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Project: ' + @pProject_from

            IF @pProject_to IS NOT NULL
               AND @pProject_to != @pProject_from
              SET @SWGV_paramStr = @SWGV_paramStr + @pProject_to + ';    '
            ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @pInvoiceGroup_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Invoice Group: '
                                 + @pInvoiceGroup_from

            IF @pInvoiceGroup_to IS NOT NULL
               AND @pInvoiceGroup_to != @pInvoiceGroup_from
              SET @SWGV_paramStr = @SWGV_paramStr + ' to ' + @pInvoiceGroup_to
                                   + ';    '
            ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @pInvoice_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Invoice Number: '
                                 + @pInvoice_from

            IF @pInvoice_to IS NOT NULL
               AND @pInvoice_to != @pInvoice_from
              SET @SWGV_paramStr = @SWGV_paramStr + ' to ' + @pInvoice_to + ';    '
            ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @pBatch_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Batch: ' + @pBatch_from

            IF @pBatch_to IS NOT NULL
               AND @pBatch_to != @pBatch_from
              SET @SWGV_paramStr = @SWGV_paramStr + ' to ' + @pBatch_to + ';    '
            ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @pUnion_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Union: ' + @pUnion_from

            IF @pUnion_to IS NOT NULL
               AND @pUnion_to != @pUnion_from
              SET @SWGV_paramStr = @SWGV_paramStr + ' to ' + @pUnion_to + ';    '
            ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @pContract_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Contract: '
                                 + @pContract_from

            IF @pContract_to IS NOT NULL
               AND @pContract_to != @pContract_from
              SET @SWGV_paramStr = @SWGV_paramStr + ' to ' + @pContract_to + ';    '
            ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @pWorkState_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'WorkState: '
                                 + @pWorkState_from

            IF @pWorkState_to IS NOT NULL
               AND @pWorkState_to != @pWorkState_from
              SET @SWGV_paramStr = @SWGV_paramStr + ' to ' + @pWorkState_to
                                   + ';    '
            ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @pInvoiceDate_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Invoice Date: '
                                 + @pInvoiceDate_from

            IF @pInvoiceDate_to IS NOT NULL
               AND @pInvoiceDate_to != @pInvoiceDate_from
              SET @SWGV_paramStr = @SWGV_paramStr + ' to ' + @pInvoiceDate_to
                                   + ';    '
            ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @pCheckDate_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Check Date: '
                                 + @pCheckDate_from

            IF @pCheckDate_to IS NOT NULL
               AND @pCheckDate_to != @pCheckDate_from
              SET @SWGV_paramStr = @SWGV_paramStr + ' to ' + @pCheckDate_to
                                   + ';    '
            ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @pWorkDate_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Work Date: '
                                 + @pWorkDate_from

            IF @pWorkDate_to IS NOT NULL
               AND @pWorkDate_to != @pWorkDate_from
              SET @SWGV_paramStr = @SWGV_paramStr + ' to ' + @pWorkDate_to + ';    '
            ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @pSortBy IS NOT NULL
        SET @SWGV_paramStr = @SWGV_paramStr + 'Sort By: ' + @pSortBy + ';    '

      IF @pAggregateBy IS NOT NULL
        SET @SWGV_paramStr = @SWGV_paramStr + 'Aggregate By: '
                             + @pAggregateBy + ';    '

      CREATE TABLE #tWorking
        (
           aggregate1              VARCHAR(100),
           aggregate2              VARCHAR(100),
           aggregate3              VARCHAR(100),
           aggregate4              VARCHAR(100),
           inv_trans               VARCHAR(100),
           sort1                   VARCHAR(100),
           record_type             VARCHAR(10),
           job_number              VARCHAR(50),
           company                 VARCHAR(100),
           job_name                VARCHAR(50),
           job_production          VARCHAR(30),
           idunionlocal            BIGINT,
           union_number            VARCHAR(100),
           union_name              VARCHAR(50),
           signatory_number        VARCHAR(10),
           signatory_name          VARCHAR(40),
           office                  VARCHAR(10),
           idcontract              BIGINT,
           contract_number         VARCHAR(128),
           contract_type           VARCHAR(20),
           check_date              DATE,
           po_number               VARCHAR(20),
           employee_number         VARCHAR(100),
           ssn                     VARCHAR(11),
           employee_name           VARCHAR(50),
           fed_id                  VARCHAR(11),
           employee_company        VARCHAR(40),
           performance_type        VARCHAR(20),
           performance_description VARCHAR(50),
           units                   DECIMAL(16, 4),
           days                    DECIMAL(16, 2),
           paid                    DECIMAL(16, 2),
           deduction_code1_label   VARCHAR(50),
           deduction_code2_label   VARCHAR(50),
           deduction_code3_label   VARCHAR(50),
           deduction_code1_amount  DECIMAL(16, 2),
           deduction_code2_amount  DECIMAL(16, 2),
           deduction_code3_amount  DECIMAL(16, 2),
           fee_description         VARCHAR(50),
           rate_type               VARCHAR(20),
           wages                   DECIMAL(16, 4),
           fee_units               DECIMAL(16, 4),
           fee_days                DECIMAL(16, 4),
           rate                    DECIMAL(18, 6),
           amount                  DECIMAL(16, 2),
           datestr                 VARCHAR(500),
           work_start_date         DATETIME,
           work_end_date           DATETIME,
           eor_employer_number     VARCHAR(50),
           eor_corp_name           VARCHAR(50),
           user_name               VARCHAR(100)
        )

      CREATE TABLE #tResult
        (
           caggregate          VARCHAR(100),
           cinvtrans           VARCHAR(100),
           crectype            VARCHAR(10),
           cjobno              VARCHAR(50),
           ccompany            VARCHAR(100),
           cjobname            VARCHAR(50),
           cjobprod            VARCHAR(30),
           cunionno            VARCHAR(100),
           cunionname          VARCHAR(50),
           csigno              VARCHAR(10),
           csigname            VARCHAR(40),
           coffice             VARCHAR(10),
           ccontno             VARCHAR(128),
           cconttype           VARCHAR(20),
           dcheck              DATE,
           cpono               VARCHAR(20),
           cempno              VARCHAR(100),
           cssn                VARCHAR(11),
           cempname            VARCHAR(50),
           cfedid              VARCHAR(11),
           cempyco             VARCHAR(40),
           cperftype           VARCHAR(20),
           cperfdesc           VARCHAR(50),
           nunits              DECIMAL(16, 4),
           ndays               DECIMAL(16, 2),
           npaid               DECIMAL(16, 2),
           cdedcode1           VARCHAR(50),
           cdedcode2           VARCHAR(50),
           cf001col            VARCHAR(50),
           ndedcode1           DECIMAL(16, 2),
           ndedcode2           DECIMAL(16, 2),
           nf001amt            DECIMAL(16, 2),
           cfeedesc            VARCHAR(50),
           cratetype           VARCHAR(20),
           nwages              DECIMAL(16, 4),
           nfeeunits           DECIMAL(16, 4),
           nfeedays            DECIMAL(16, 4),
           nrate               DECIMAL(18, 6),
           namount             DECIMAL(16, 2),
           cdatestr            VARCHAR(500),
           dworkstart          DATETIME,
           dworkend            DATETIME,
           sort1               VARCHAR(100),
           eor_employer_number VARCHAR(50),
           eor_corp_name       VARCHAR(50),
           user_name           VARCHAR(100),
           parameters          VARCHAR(500)
        )

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF @peor IS NULL
        BEGIN
            SELECT caggregate,
                   cinvtrans,
                   crectype,
                   cjobno,
                   ccompany,
                   cjobname,
                   cjobprod,
                   cunionno,
                   cunionname,
                   csigno,
                   csigname,
                   coffice,
                   ccontno,
                   cconttype,
                   dcheck,
                   cpono,
                   cempno,
                   cssn,
                   cempname,
                   cfedid,
                   cempyco,
                   cperftype,
                   cperfdesc,
                   nunits,
                   ndays,
                   npaid,
                   cdedcode1,
                   cdedcode2,
                   cf001col,
                   ndedcode1,
                   ndedcode2,
                   nf001amt,
                   cfeedesc,
                   cratetype,
                   nwages,
                   nfeeunits,
                   nfeedays,
                   nrate,
                   namount,
                   cdatestr,
                   dworkstart,
                   dworkend,
                   eor_employer_number,
                   eor_corp_name,
                   user_name,
                   parameters
            FROM   #tResult

            RETURN
        END

      CREATE TABLE #tEarnings
        (
           aggregate1          VARCHAR(100),
           aggregate2          VARCHAR(100),
           aggregate3          VARCHAR(100),
           aggregate4          VARCHAR(100),
           inv_trans           VARCHAR(100),
           sort1               VARCHAR(100),
           idpay_card_gross    BIGINT,
           idpay_card          BIGINT,
           idbatch             BIGINT,
           idinvoice           BIGINT,
           idinvoice_group     BIGINT,
           idproject_employee  BIGINT,
           invoice_number      VARCHAR(50),
           po_number           VARCHAR(20),
           job_number          BIGINT,
           client_name         VARCHAR(100),
           fed_id              VARCHAR(11),
           employee_company    VARCHAR(40),
           project_name        VARCHAR(50),
           job_type            VARCHAR(50),
           idunionlocal        BIGINT,
           union_id            VARCHAR(50),
           union_description   VARCHAR(50),
           signatory_number    VARCHAR(10),
           signatory_name      VARCHAR(50),
           office_name         VARCHAR(50),
           idcontract          BIGINT,
           contract            VARCHAR(128),
           contract_type       VARCHAR(50),
           work_start_date     DATE,
           work_end_date       DATE,
           check_date          DATE,
           project_number      BIGINT,
           employee_number     VARCHAR(50),
           social_security     VARCHAR(50),
           employee_name       VARCHAR(50),
           occ_code            VARCHAR(50),
           occ_description     VARCHAR(50),
           pay_units           DECIMAL(18, 2),
           pay_rate            DECIMAL(18, 2),
           pay_amount          DECIMAL(18, 2),
           eor_employer_number VARCHAR(50),
           eor_corp_name       VARCHAR(50)
        )

      CREATE TABLE #tEarningsAllGross
        (
           aggregate1           VARCHAR(100),
           aggregate2           VARCHAR(100),
           aggregate3           VARCHAR(100),
           aggregate4           VARCHAR(100),
           idproject_employee   BIGINT,
           idscheduleoccupation VARCHAR(100),
           pay_amount           DECIMAL(18, 2)
        )

      CREATE TABLE #tDeductions
        (
           aggregate1           VARCHAR(100),
           aggregate2           VARCHAR(100),
           aggregate3           VARCHAR(100),
           aggregate4           VARCHAR(100),
           idtimecard_deduction BIGINT,
           idtimecard_header    BIGINT,
           idpay_sheet          BIGINT,
           idpay_card           BIGINT,
           idbatch              BIGINT,
           idinvoice            BIGINT,
           idinvoice_group      BIGINT,
           idproject_employee   BIGINT,
           occ_description      VARCHAR(100),
           check_date           DATE,
           dues                 DECIMAL(18, 2),
           [401k]               DECIMAL(18, 2),
           iap                  DECIMAL(18, 2)
        )

      CREATE TABLE #tFringe
        (
           aggregate1             VARCHAR(100),
           aggregate2             VARCHAR(100),
           aggregate3             VARCHAR(100),
           aggregate4             VARCHAR(100),
           inv_trans              VARCHAR(100),
           idtc_fringe            BIGINT,
           idfr_fringe_line       BIGINT,
           idtimecard_header      BIGINT,
           idpay_card             BIGINT,
           idbatch                BIGINT,
           idinvoice              BIGINT,
           idinvoice_group        BIGINT,
           idproject_employee     BIGINT,
           invoice_number         VARCHAR(50),
           job_number             VARCHAR(20),
           idunionlocal           BIGINT,
           union_id               VARCHAR(50),
           union_description      VARCHAR(50),
           idcontract             BIGINT,
           contract               VARCHAR(128),
           contract_type          VARCHAR(50),
           eor_employer_number    VARCHAR(50),
           eor_corp_name          VARCHAR(50),
           fringe_description     VARCHAR(50),
           fringe_quantity        DECIMAL(18, 2),
           fringe_rate            DECIMAL(18, 6),
           fringe_multiplier_code VARCHAR(50),
           rate_type              VARCHAR(50),
           fringe_amount          DECIMAL(18, 2)
        )

      CREATE TABLE #tDate
        (
           aggregate1         VARCHAR(100),
           aggregate2         VARCHAR(100),
           aggregate3         VARCHAR(100),
           aggregate4         VARCHAR(100),
           idproject_employee BIGINT,
           occ_description    VARCHAR(100),
           dworkstart         DATE,
           dworkend           DATE,
           dyear              INT,
           dmonth             INT,
           dday               INT,
           range_date         TINYINT
        )

      CREATE TABLE #tDateInter
        (
           aggregate1         VARCHAR(100),
           aggregate2         VARCHAR(100),
           aggregate3         VARCHAR(100),
           aggregate4         VARCHAR(100),
           idproject_employee BIGINT,
           occ_description    VARCHAR(100),
           dworkstart         DATE,
           dworkend           DATE,
           dyear              INT,
           dmonth             INT,
           dday               INT,
           range_date         TINYINT
        )

      CREATE TABLE #tDateConcatInter
        (
           aggregate1         VARCHAR(100),
           aggregate2         VARCHAR(100),
           aggregate3         VARCHAR(100),
           aggregate4         VARCHAR(100),
           idproject_employee BIGINT,
           occ_description    VARCHAR(100),
           dyear              INT,
           dmonth             INT,
           ddays              VARCHAR(500)
        );

      CREATE TABLE #tDateConcat
        (
           aggregate1         VARCHAR(100),
           aggregate2         VARCHAR(100),
           aggregate3         VARCHAR(100),
           aggregate4         VARCHAR(100),
           idproject_employee BIGINT,
           occ_description    VARCHAR(100),
           cdatestr           VARCHAR(500)
        )

      CREATE TABLE #tMax_ps_payment
        (
           idps_payment BIGINT
        )

      CREATE TABLE #tFilter_pr_pay_type
        (
           idpay_type BIGINT
        )

      -- We only want to get pay types where is_pension = 1
      INSERT INTO #tFilter_pr_pay_type
                  (idpay_type)
      SELECT     DISTINCT
                 pay_type_id
      FROM       [CapsPay].Pr_pay_type_fee_class
      INNER JOIN [CapsPay].Cf_fee_class ON Cf_fee_class.fee_class_id = Pr_pay_type_fee_class.fee_class_id
                                           AND Cf_fee_class.is_pension = 1

      --INSERT INTO #tMax_ps_payment(idps_payment)
      --SELECT
      --MAX(ps_payment.idps_payment) AS idps_payment
      --FROM ps_payment
      --INNER JOIN ps_pay_sheet
      --ON ps_pay_sheet.idpay_sheet = ps_payment.idPay_sheet
      --AND ps_pay_sheet.deleted = 0
      --AND ps_payment.Deleted = 0
      --GROUP BY
      --ps_pay_sheet.idpay_sheet
      /*
      INSERT INTO tEarnings
      (
      	aggregate1,
      	aggregate2,
      	aggregate3,
      	aggregate4,
      	inv_trans,
      	sort1,
      	idpay_card_gross,
      	idpay_card,
      	idbatch,
      	idinvoice,
      	idinvoice_group,
      	idproject_employee,
      	invoice_number,
      	po_number,
      	job_number,
      	client_name,
      	fed_id,
      	employee_company,	
      	project_name,
      	job_type,
      	idunionlocal,
      	union_id,
      	union_description,
      	office_name,
      	idcontract,
      	contract,
      	contract_type,
      	work_start_date,
      	work_end_date,
      	check_date,
      	project_number,
      	employee_number,
      	social_security,
      	employee_name,
      	occ_code,
      	occ_description,
      	pay_units,
      	pay_rate,
      	pay_amount,
      	eor_employer_number,	
      	eor_corp_name
      )
      SELECT
      	(CASE WHEN pAggregateBy = 'Invoice' THEN IFNULL(pr_invoice.invoice_num,'')
      		WHEN pAggregateBy = 'Job' THEN IFNULL(cl_project.job_number,'')
      		ELSE IFNULL(pr_invoice.invoice_num,'') END) AS aggregate1,
      	IFNULL(ax_union_local.union_id,'') AS aggregate2,
      	IFNULL(hg_contract.contract_type,'') AS aggregate3,
      	IFNULL(hg_contract.contract_name,'') AS aggregate4,	
      	(CASE WHEN pAggregateBy = 'Invoice' THEN IFNULL(pa_batch.idbatch,'')
      		WHEN pAggregateBy = 'Job' THEN ''
      		ELSE IFNULL(pa_batch.idbatch,'') END) AS inv_trans,
      	(CASE WHEN pSortBy = 'SSN' THEN eo_eor_employee.ssn
      		WHEN pSortBy = 'Employee Name' THEN CONCAT(eo_eor_employee.last_name, ', ', eo_eor_employee.first_name, ' ', eo_eor_employee.middle_initial)
      		WHEN pSortBy = 'Invoice Number' THEN pr_invoice.invoice_num
      		ELSE eo_eor_employee.ssn END) AS sort1,	
      	pc_pay_card_gross.idPay_card_gross,
      	pc_pay_card.idPay_Card,
      	pa_batch.idBatch AS idbatch,
      	pr_invoice.idinvoice AS idinvoice,
      	pr_invoice_group.idinvoice_group,
      	pc_pay_card.idproject_employee AS idproject_employee,
      	pr_invoice.invoice_num AS invoice_number,
      	'po_number' AS po_number,
      	cl_project.idproject AS job_number,
      	cl_client.client_name AS client_name,
      	eo_eor_loan_out_corp.fed_id AS fed_id,
      	eo_eor_loan_out_corp.corp_name AS employee_company,
      	cl_project.proj_name AS project_name,
      	cl_project.contract_type AS job_type,
      	pc_pay_card_gross.idunionlocal AS idunionlocal,
      	ax_union_local.union_id AS union_id,
      	ax_union_local.description AS union_description,
      	ax_office.process_center_name AS office_name,
      	pc_pay_card_gross.idcontract AS idcontract,
      	hg_contract.contract_name AS contract,
      	hg_contract.contract_type AS contract_type,
      	pc_pay_card_gross.work_start_date AS work_start_date,
      	pc_pay_card_gross.work_end_date AS work_start_date,	
      	pr_invoice_group.pay_date AS check_date,
      	cl_project.idProject AS projct_number,
      	em_employee.am_employee_num AS employee_number,
      	(CASE WHEN LENGTH(eo_eor_employee.ssn)=9
      		THEN CONCAT(LEFT(eo_eor_employee.ssn,3),'-',SUBSTRING(eo_eor_employee.ssn,4,2),'-',RIGHT(eo_eor_employee.ssn,4))
      		ELSE eo_eor_employee.ssn END) AS social_security,
      	CONCAT(eo_eor_employee.last_name, ', ', eo_eor_employee.first_name, ' ', eo_eor_employee.middle_initial) AS employee_name,
      	pc_pay_card_gross.occ_code occ_code,
      	pc_pay_card_gross.occ_description occ_description,
      	pc_pay_card_gross.pay_units AS pay_units,
      	pc_pay_card_gross.pay_units AS pay_rate,
      	pc_pay_card_gross.pay_amount AS pay_amount,
      	NULL AS eor_employer_number,
      	aa_eor.corp_name AS eor_corp_name
      FROM pc_pay_card_gross
      INNER JOIN pc_pay_card
      	ON pc_pay_card.idpay_card = pc_pay_card_gross.idpay_card
      	AND pc_pay_card.deleted = 0
      	AND pc_pay_card_gross.deleted = 0
      INNER JOIN pa_batch
      	ON pa_batch.idbatch = pc_pay_card.idbatch
      	AND pa_batch.deleted = 0
      INNER JOIN pr_invoice
      	ON pr_invoice.idinvoice = pa_batch.idinvoice
      	AND pr_invoice.deleted = 0
      INNER JOIN pr_invoice_group
      	ON pr_invoice_group.idinvoice_group = pr_invoice.idinvoice_group
      	AND pr_invoice_group.deleted = 0
      INNER JOIN pr_pay_type
      	ON pr_pay_type.idpay_type = pc_pay_card_gross.idpay_type
      	AND pr_pay_type.deleted = 0
      INNER JOIN tFilter_pr_pay_type
      	ON tFilter_pr_pay_type.idpay_type = pr_pay_type.idpay_type
      INNER JOIN aa_eor
      	ON aa_eor.ideor = pr_invoice_group.ideor
      	AND aa_eor.deleted = 0	
      LEFT JOIN ax_office
      	ON ax_office.idoffice = pr_invoice_group.idoffice
      	AND ax_office.deleted = 0
      LEFT JOIN cl_client
      	ON cl_client.idclient = pr_invoice_group.idclient
      	AND cl_client.deleted = 0
      LEFT JOIN cl_project
      	ON cl_project.idproject = pr_invoice_group.idproject
      	AND cl_project.deleted = 0
      LEFT JOIN ax_union_local
      	ON ax_union_local.idunionlocal = pc_pay_card_gross.idunionlocal
      	AND ax_union_local.deleted = 0
      LEFT JOIN hg_contract
      	ON hg_contract.idcontract = pc_pay_card_gross.idcontract
      	AND hg_contract.deleted = 0
      LEFT JOIN em_project_employee
      	ON em_project_employee.idproject_employee = pc_pay_card.idproject_employee
      	AND em_project_employee.deleted = 0
      LEFT JOIN em_employee
      	ON em_employee.idemployee = em_project_employee.idemployee
      	AND em_employee.deleted = 0
      LEFT JOIN eo_eor_employee
      	ON eo_eor_employee.ideor_employee = em_employee.ideor_employee
      	AND eo_eor_employee.Deleted = 0
      LEFT JOIN eo_eor_loan_out_corp
      	ON eo_eor_loan_out_corp.ideor_loan_out_corp = eo_eor_employee.ideor_loan_out_corp
      	AND eo_eor_loan_out_corp.deleted = 0
      WHERE
      	(IFNULL(pOffice,'') = '' OR pOffice = ax_office.process_center_name)
        	AND (IFNULL(pClient_from,'') = '' OR pClient_from <= cl_client.am_customer_num)
      	AND (IFNULL(pClient_to,'') = '' OR pClient_to >= cl_client.am_customer_num)
      	AND (IFNULL(pProject_from,'') = '' OR pProject_from <= cl_project.Proj_Name)
      	AND (IFNULL(pProject_to,'') = '' OR pProject_to >= cl_project.Proj_Name)
      	AND (IFNULL(pInvoiceGroup_from,'') = '' OR pInvoiceGroup_from <= pr_invoice.idinvoice_group)
      	AND (IFNULL(pInvoiceGroup_to,'') = '' OR pInvoiceGroup_to >= pr_invoice.idinvoice_group)		
       	AND (IFNULL(pInvoice_from,'') = '' OR pInvoice_from <= pr_invoice.invoice_num)
       	AND (IFNULL(pInvoice_to,'') = '' OR pInvoice_to >= pr_invoice.invoice_num)
       	AND (IFNULL(pBatch_from,'') = '' OR pBatch_from <= pa_batch.idBatch)
       	AND (IFNULL(pBatch_to,'') = '' OR pBatch_to >= pa_batch.idBatch)
        	AND (IFNULL(pUnion_from,'') = '' OR pUnion_from <= ax_union_local.union_id)
      	AND (IFNULL(pUnion_to,'') = '' OR pUnion_to >= ax_union_local.union_id)
        	AND (IFNULL(pContract_from,'') = '' OR pContract_from <= pc_pay_card_gross.idcontract)
      	AND (IFNULL(pContract_to,'') = '' OR pContract_to >= pc_pay_card_gross.idcontract)
      	AND (IFNULL(pWorkState_from,'') = '' OR pWorkState_from <= pc_pay_card_gross.work_state)
      	AND (IFNULL(pWorkState_to,'') = '' OR pWorkState_to >= pc_pay_card_gross.work_state)
      	AND (IFNULL(pInvoiceDate_from,'') = '' OR pInvoiceDate_from <= pr_invoice_group.pay_date)
      	AND (IFNULL(pInvoiceDate_to,'') = '' OR pInvoiceDate_to >= pr_invoice_group.pay_date)
      -- 	AND (IFNULL(pCheckDate_from,'') = '' OR pCheckDate_from <= ps_pay_sheet.pay_date)
      -- 	AND (IFNULL(pCheckDate_to,'') = '' OR pCheckDate_to >= ps_pay_sheet.pay_date)	
      	AND (IFNULL(pWorkDate_from,'') = '' OR pWorkDate_from <= pc_pay_card_gross.work_start_date)
      	AND (IFNULL(pWorkDate_to,'') = '' OR pWorkDate_to >= pc_pay_card_gross.work_start_date)	
       	AND (IFNULL(peor,'') = '' OR peor = aa_eor.ideor)
      ;
      */
      IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
        DROP TABLE #stt_earnings

      CREATE TABLE #stt_earnings
        (
           idpay_card_gross             BIGINT,
           idpay_card                   BIGINT,
           is_negative_adjustment       SMALLINT,
           idbatch                      BIGINT,
           idinvoice                    BIGINT,
           batch_type                   VARCHAR(15),
           invoice_num                  VARCHAR(10),
           invoice_date                 DATE,
           idinvoice_group              BIGINT,
           idtimecard_header            BIGINT,
           idtimecard_day               BIGINT,
           idpay_sheet                  BIGINT,
           pay_sheet_pay_date           DATE,
           tk1_val                      VARCHAR(20),
           tk2_val                      VARCHAR(20),
           tk3_val                      VARCHAR(20),
           tk4_val                      VARCHAR(20),
           tk5_val                      VARCHAR(20),
           tk6_val                      VARCHAR(20),
           tk7_val                      VARCHAR(20),
           tk8_val                      VARCHAR(20),
           tk9_val                      VARCHAR(20),
           tk10_val                     VARCHAR(20),
           pay_multiplier               INT,
           calc_rate                    DECIMAL(20, 6),
           hourly_scale_rate            DECIMAL(20, 6),
           pay_units                    DECIMAL(18, 2),
           pay_amount                   DECIMAL(18, 2),
           regular_hours                DECIMAL(16, 2),
           regular_earnings             DECIMAL(16, 2),
           overtime_hours               DECIMAL(16, 2),
           overtime_earnings            DECIMAL(16, 2),
           vacation_hours               DECIMAL(16, 2),
           vacation_earnings            DECIMAL(16, 2),
           holiday_hours                DECIMAL(16, 2),
           holiday_earnings             DECIMAL(16, 2),
           pension_hours                DECIMAL(9, 2),
           invoice_group_pay_date       DATE,
           work_start_date              DATE,
           work_end_date                DATE,
           work_state                   VARCHAR(20),
           idscheduleoccupation         BIGINT,
           occ_code                     VARCHAR(20),
           occ_description              VARCHAR(128),
           idpay_type                   BIGINT,
           pay_type                     VARCHAR(20),
           pay_type_description         VARCHAR(40),
           pay_type_scale               DECIMAL(16, 4),
           pay_type_is_taxable          SMALLINT,
           pay_type_is_fringeable       SMALLINT,
           pay_type_is_regular_pay      SMALLINT,
           pay_type_is_overtime_pay     SMALLINT,
           pay_type_is_vacation         SMALLINT,
           pay_type_is_holiday          SMALLINT,
           pay_type_is_expense          SMALLINT,
           pay_type_is_session          SMALLINT,
           idunionlocal                 BIGINT,
           union_id                     VARCHAR(20),
           union_description            VARCHAR(255),
           idcontract                   BIGINT,
           contract_name                VARCHAR(200),
           contract_description         VARCHAR(255),
           contract_type                VARCHAR(20),
           idproject_employee           BIGINT,
           ideor_employee               BIGINT,
           eor_employee_last_name       VARCHAR(45),
           eor_employee_first_name      VARCHAR(45),
           eor_employee_middle_initial  VARCHAR(2),
           eor_employee_ssn             VARCHAR(10),
           eor_loan_out_corp_name       VARCHAR(45),
           eor_loan_out_corp_fed_id     VARCHAR(11),
           am_employee_num              VARCHAR(15),
           pay_card_is_corp             SMALLINT,
           ideor                        BIGINT,
           eor_corp_code                VARCHAR(8),
           eor_corp_name                VARCHAR(45),
           idoffice                     BIGINT,
           idoffice_invoice             BIGINT,
           office_process_center_name   VARCHAR(45),
           office_addr_line_1           VARCHAR(45),
           office_addr_line_2           VARCHAR(45),
           office_addr_city             VARCHAR(45),
           office_addr_state            VARCHAR(15),
           office_addr_zip              VARCHAR(10),
           office_addr_country          VARCHAR(25),
           office_phone                 VARCHAR(20),
           idclient                     BIGINT,
           client_name                  VARCHAR(200),
           idcost_group                 BIGINT,
           idproject                    BIGINT,
           proj_name                    VARCHAR(100),
           job_number                   VARCHAR(20),
           idclient_prod_job_num        BIGINT,
           client_prod_job_num          VARCHAR(15),
           client_prod_job_description  VARCHAR(60),
           idsignatory                  BIGINT,
           signatory_number             VARCHAR(10),
           signatory_name               VARCHAR(50),
           is_fringeable                SMALLINT,
           is_checks_printed            SMALLINT,
           is_sent_to_accounting        SMALLINT,
           invoice_group_finalized_date DATETIME
        )

      --Create INDEX ix_stt_earnings_idPay_card ON #stt_earnings(idPay_card);
      --Create INDEX ix_stt_earnings_idpay_sheet  ON #stt_earnings(idpay_sheet);
      --Create INDEX ix_stt_earnings_idx1  ON #stt_earnings(ideor, idcost_group);
      EXECUTE CapsPay.rp_stt_earnings_v2
        @peor,
        @pInvoiceGroup_from,
        @pInvoiceGroup_to,
        NULL,
        NULL,
        @pInvoice_from,
        @pInvoice_to,
        @pBatch_from,
        @pBatch_to,
        NULL,
        NULL,
        @pOffice,
        @pOffice,
        @pClient_from,
        @pProject_from,
        NULL,
        NULL,
        @pUnion_from,
        @pUnion_to,
        NULL,
        NULL,
        @pContract_from,
        @pContract_to,
        @pInvoiceDate_from,
        @pInvoiceDate_to,
        @pCheckDate_from,
        @pCheckDate_to,
        @pWorkDate_from,
        @pWorkDate_to,
        @pWorkState_from,
        @pWorkState_to

      -- CALL rp_stt_earnings(peor,pInvoiceGroup_from,pInvoiceGroup_to,NULL,NULL,pInvoice_from,pInvoice_to,pBatch_from,pBatch_to,NULL,NULL,pOffice,pOffice,NULL,NULL,pClient_from,pClient_to,NULL,NULL,pProject_from,pProject_to,NULL,NULL,pUnion_from,pUnion_to,NULL,NULL,pContract_from,pContract_to)
      -- ;
      INSERT INTO #tEarnings
                  (aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   inv_trans,
                   sort1,
                   idpay_card_gross,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   idinvoice_group,
                   idproject_employee,
                   invoice_number,
                   po_number,
                   job_number,
                   client_name,
                   fed_id,
                   employee_company,
                   project_name,
                   job_type,
                   idunionlocal,
                   union_id,
                   union_description,
                   signatory_number,
                   signatory_name,
                   office_name,
                   idcontract,
                   contract,
                   contract_type,
                   work_start_date,
                   work_end_date,
                   check_date,
                   project_number,
                   employee_number,
                   social_security,
                   employee_name,
                   occ_code,
                   occ_description,
                   pay_units,
                   pay_rate,
                   pay_amount,
                   eor_employer_number,
                   eor_corp_name)
      SELECT     (CASE
                    WHEN @pAggregateBy = 'Invoice' THEN
                      isnull(e.invoice_num, '')
                    WHEN @pAggregateBy = 'Job' THEN
                      isnull(e.job_number, '')
                    ELSE
                      isnull(e.invoice_num, '')
                  END) AS aggregate1,
                 isnull(CONVERT(VARCHAR, e.union_id), '') AS aggregate2,
                 isnull(e.contract_type, '') AS aggregate3,
                 isnull(e.contract_name, '') AS aggregate4,
                 (CASE
                    WHEN @pAggregateBy = 'Invoice' THEN
                      isnull(CONVERT(VARCHAR, e.idbatch), '')
                    WHEN @pAggregateBy = 'Job' THEN
                      ''
                    ELSE
                      isnull(CONVERT(VARCHAR, e.idbatch), '')
                  END) AS inv_trans,
                 (CASE
                    WHEN @pSortBy = 'SSN' THEN
                      e.eor_employee_ssn
                    WHEN @pSortBy = 'Employee Name' THEN
                      e.eor_employee_last_name + ', '
                      + e.eor_employee_first_name + ' '
                      + e.eor_employee_middle_initial
                    WHEN @pSortBy = 'Invoice Number' THEN
                      e.invoice_num
                    ELSE
                      e.eor_employee_ssn
                  END) AS sort1,
                 e.idpay_card_gross,
                 e.idpay_card,
                 e.idbatch,
                 e.idinvoice,
                 e.idinvoice_group,
                 e.idproject_employee,
                 e.invoice_num AS invoice_number,
                 e.client_prod_job_num AS po_number,
                 e.idproject AS job_number,
                 e.client_name AS client_name,
                 e.eor_loan_out_corp_fed_id AS fed_id,
                 e.eor_loan_out_corp_name AS employee_company,
                 e.proj_name AS project_name,
                 e.contract_type AS job_type,
                 e.idunionlocal AS idunionlocal,
                 e.union_id AS union_id,
                 e.union_description,
                 e.signatory_number,
                 e.signatory_name,
                 e.office_process_center_name AS office_name,
                 e.idcontract AS idcontract,
                 e.contract_name AS contract,
                 e.contract_type AS contract_type,
                 e.work_start_date AS work_start_date,
                 e.work_end_date AS work_start_date,
                 Ps_pay_sheet.pay_date AS check_date,
                 e.idproject AS projct_number,
                 e.am_employee_num AS employee_number,
                 (CASE
                    WHEN LEN(e.eor_employee_ssn) = 9 THEN
                      LEFT(e.eor_employee_ssn, 3) + '-'
                      + SUBSTRING(e.eor_employee_ssn, 4, 2) + '-'
                      + RIGHT(e.eor_employee_ssn, 4)
                    ELSE
                      e.eor_employee_ssn
                  END) AS social_security,
                 e.eor_employee_last_name + ', '
                 + e.eor_employee_first_name + ' '
                 + e.eor_employee_middle_initial AS employee_name,
                 e.occ_code,
                 e.occ_description,
                 e.pay_units AS pay_units,
                 e.pay_units AS pay_rate,
                 e.pay_amount AS pay_amount,
                 NULL AS eor_employer_number,
                 e.eor_corp_name AS eor_corp_name
      FROM       #stt_earnings e
      INNER JOIN #tFilter_pr_pay_type ON #tfilter_pr_pay_type.idpay_type = e.idpay_type
      LEFT JOIN  [CapsPay].Ps_pay_sheet ON Ps_pay_sheet.pay_sheet_id = e.idpay_sheet
                                           AND Ps_pay_sheet.is_deleted = 0
      WHERE      (isnull(e.pay_type_is_vacation, 0) = 0
                  AND isnull(e.pay_type_is_holiday, 0) = 0)
                 AND (isnull(@pWorkState_from, '') = ''
                       OR @pWorkState_from <= e.work_state)
                 AND (isnull(@pWorkState_to, '') = ''
                       OR @pWorkState_to >= e.work_state)
                 AND (isnull(@pInvoiceDate_from, '') = ''
                       OR @pInvoiceDate_from <= e.invoice_group_pay_date)
                 AND (isnull(@pInvoiceDate_to, '') = ''
                       OR @pInvoiceDate_to >= e.invoice_group_pay_date)
                 AND (isnull(@pCheckDate_from, '') = ''
                       OR @pCheckDate_from <= Ps_pay_sheet.pay_date)
                 AND (isnull(@pCheckDate_to, '') = ''
                       OR @pCheckDate_to >= Ps_pay_sheet.pay_date)
                 AND (isnull(@pWorkDate_from, '') = ''
                       OR @pWorkDate_from <= e.work_start_date)
                 AND (isnull(@pWorkDate_to, '') = ''
                       OR @pWorkDate_to >= e.work_start_date)

      TRUNCATE TABLE #stt_earnings;

      -- To Pickup all GROSS
      EXECUTE [CapsPay].rp_stt_earnings_v2
        @peor,
        @pInvoiceGroup_from,
        @pInvoiceGroup_to,
        NULL,
        NULL,
        @pInvoice_from,
        @pInvoice_to,
        @pBatch_from,
        @pBatch_to,
        NULL,
        NULL,
        @pOffice,
        @pOffice,
        @pClient_from,
        @pProject_from,
        NULL,-- union local
        NULL,
        NULL,-- union id
        NULL,
        NULL,-- contract id
        NULL,
        NULL,-- contract name
        NULL,
        NULL,-- invoice_date
        NULL,
        NULL,-- check date
        NULL,
        NULL,-- work start date
        NULL,
        NULL,-- work state
        NULL

      --select idpay_card_gross,
      --        idpay_card,
      --        is_negative_adjustment,
      --        idbatch,
      --        idinvoice,
      --        Batch_Type,
      --        invoice_num,
      --        invoice_date,
      --        idinvoice_group,
      --        idtimecard_header,
      --        idtimecard_day,
      --        idpay_sheet,
      --        pay_sheet_pay_date,
      --        tk1_val,
      --        tk2_val,
      --        tk3_val,
      --        tk4_val,
      --        tk5_val,
      --        tk6_val,
      --        tk7_val,
      --        tk8_val,
      --        tk9_val,
      --        tk10_val,
      --        pay_multiplier,
      --        calc_rate,
      --        hourly_scale_rate,
      --        pay_units,
      --        pay_amount,
      --        regular_hours,
      --        regular_earnings,
      --        overtime_hours,
      --        overtime_earnings,
      --        vacation_hours,
      --        vacation_earnings,
      --        holiday_hours,
      --        holiday_earnings,
      --        pension_hours,
      --        invoice_group_pay_date,
      --        work_start_date,
      --        work_end_date,
      --        work_state,
      --        idscheduleoccupation,
      --        occ_code,
      --        occ_description,
      --        idpay_type,
      --        pay_type,
      --        pay_type_description,
      --        pay_type_scale,
      --        pay_type_is_taxable,
      --        pay_type_is_fringeable,
      --        pay_type_is_regular_pay,
      --        pay_type_is_overtime_pay,
      --        pay_type_is_vacation,
      --        pay_type_is_holiday,
      --        pay_type_is_expense,
      --        pay_type_is_session,
      --        idunionlocal,
      --        union_id,
      --        union_description,
      --        idcontract,
      --        contract_name,
      --        contract_description,
      --        contract_type,
      --        idproject_employee,
      --        ideor_employee,
      --        eor_employee_last_name,
      --        eor_employee_first_name,
      --        eor_employee_middle_initial,
      --        eor_employee_ssn,
      --        eor_loan_out_corp_name,
      --        eor_loan_out_corp_fed_id,
      --        am_employee_num,
      --        pay_card_is_corp,
      --        ideor,
      --        eor_corp_code,
      --        eor_corp_name,
      --        idoffice,
      --        idoffice_invoice,
      --        office_process_center_name,
      --        office_addr_line_1,
      --        office_addr_line_2,
      --        office_addr_city,
      --        office_addr_state,
      --        office_addr_zip,
      --        office_addr_country,
      --        office_phone,
      --        idclient,
      --        client_name,
      --        idcost_group,
      --        idproject,
      --        proj_name,
      --        job_number,
      --        idclient_prod_job_num,
      --        client_prod_job_num,
      --        client_prod_job_description,
      --        idsignatory,
      --        signatory_number,
      --        signatory_name,
      --        is_fringeable,
      --        is_checks_printed,
      --        is_sent_to_accounting,
      --        FORMAT(invoice_group_finalized_date, 'yyyy-MM-dd HH:mm:ss') from #stt_earnings;
      -- CALL rp_stt_earnings(peor,pInvoiceGroup_from,pInvoiceGroup_to,NULL,NULL,pInvoice_from,pInvoice_to,pBatch_from,pBatch_to,NULL,NULL,pOffice,pOffice,NULL,NULL,pClient_from,pClient_to,NULL,NULL,pProject_from,pProject_to,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL)
      -- ;
      INSERT INTO #tEarningsAllGross
                  (aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   idproject_employee,
                   idscheduleoccupation,
                   pay_amount)
      SELECT    (CASE
                   WHEN @pAggregateBy = 'Invoice' THEN
                     isnull(e.invoice_num, '')
                   WHEN @pAggregateBy = 'Job' THEN
                     isnull(e.job_number, '')
                   ELSE
                     isnull(e.invoice_num, '')
                 END) AS aggregate1,
                isnull(e.union_id, '') AS aggregate2,
                isnull(e.contract_type, '') AS aggregate3,
                isnull(e.contract_name, '') AS aggregate4,
                e.idproject_employee,
                e.occ_description,
                e.pay_amount AS pay_amount
      FROM      #stt_earnings e
      LEFT JOIN [CapsPay].Ps_pay_sheet ON Ps_pay_sheet.pay_sheet_id = e.idpay_sheet
                                          AND Ps_pay_sheet.is_deleted = 0
      WHERE
        -- (ISNULL(e.pay_type_is_vacation,0) = 0 AND ISNULL(e.pay_type_is_holiday,0) = 0)
        (isnull(@pWorkState_from, '') = ''
          OR @pWorkState_from <= e.work_state)
        AND (isnull(@pWorkState_to, '') = ''
              OR @pWorkState_to >= e.work_state)
        AND (isnull(@pInvoiceDate_from, '') = ''
              OR @pInvoiceDate_from <= e.invoice_group_pay_date)
        AND (isnull(@pInvoiceDate_to, '') = ''
              OR @pInvoiceDate_to >= e.invoice_group_pay_date)
        AND (isnull(@pCheckDate_from, '') = ''
              OR @pCheckDate_from <= Ps_pay_sheet.pay_date)
        AND (isnull(@pCheckDate_to, '') = ''
              OR @pCheckDate_to >= Ps_pay_sheet.pay_date)
        AND (isnull(@pWorkDate_from, '') = ''
              OR @pWorkDate_from <= e.work_start_date)
        AND (isnull(@pWorkDate_to, '') = ''
              OR @pWorkDate_to >= e.work_start_date)

      IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
        DROP TABLE #stt_earnings

      /*
      INSERT INTO tDeductions
      (
      	aggregate1,
      	aggregate2,
      	aggregate3,
      	aggregate4,
      	idtimecard_deduction,
      	idTimecard_header,
      	idpay_sheet,
      	idpay_card,
      	idbatch,
      	idinvoice,
      	idinvoice_group,
      	idproject_employee,
      	check_date,
      	dues,
      	401k,
      	iap
      )
      SELECT
      	(CASE WHEN pAggregateBy = 'Invoice' THEN IFNULL(pr_invoice.invoice_num,'')
      		WHEN pAggregateBy = 'Job' THEN IFNULL(cl_project.job_number,'')
      		ELSE IFNULL(pr_invoice.invoice_num,'') END) AS aggregate1,
      	IFNULL(tc_timecard_header.union_id,'') AS aggregate2,
      	IFNULL(hg_contract.contract_type,'') AS aggregate3,
      	IFNULL(hg_contract.contract_name,'') AS aggregate4,	
      	tc_timecard_deduction.idtimecard_deduction,
      	tc_timecard_header.idTimecard_header,
      	ps_pay_sheet.idpay_sheet,
      	pc_pay_card.idPay_Card,
      	pa_batch.idBatch,
      	pr_invoice.idInvoice,
      	pr_invoice_group.idinvoice_group AS idinvoice_group,
      	ps_pay_sheet.idproject_employee AS idproject_employee,
      	ps_pay_sheet.pay_date AS check_date,
      	(CASE WHEN pr_deduction_type.deduction_type LIKE '%DUES%' THEN tc_timecard_deduction.amount ELSE 0 END)  AS dues,
      	(CASE WHEN pr_deduction_type.deduction_type LIKE '%401K%' THEN tc_timecard_deduction.amount ELSE 0 END) AS 401k,
      	(CASE WHEN pr_deduction_type.deduction_type LIKE '%IAP%' THEN tc_timecard_deduction.amount ELSE 0 END) AS iap	
      FROM tc_timecard_deduction
      INNER JOIN tc_timecard_header
      	ON tc_timecard_header.idtimecard_header = tc_timecard_deduction.idtimecard_header
      	AND tc_timecard_header.deleted = 0
      	AND tc_timecard_deduction.deleted = 0
      INNER JOIN ps_pay_sheet
      	ON ps_pay_sheet.idpay_sheet = tc_timecard_header.idpay_sheet
      	AND ps_pay_sheet.Deleted = 0
      INNER JOIN pc_pay_card
      	ON pc_pay_card.idTimecard_header = tc_timecard_header.idTimecard_header
      	AND pc_pay_card.Deleted = 0
      INNER JOIN pa_batch
      	ON pa_batch.idBatch = pc_pay_card.idBatch
      	AND pa_batch.Deleted = 0
      INNER JOIN pr_invoice
      	ON pr_invoice.idInvoice = pa_batch.idInvoice
      	AND pr_invoice.Deleted = 0
      INNER JOIN pr_invoice_group
      	ON pr_invoice_group.idinvoice_group = ps_pay_sheet.idinvoice_group
      	AND pr_invoice_group.deleted = 0
      LEFT JOIN cl_project
      	ON cl_project.idproject = pr_invoice_group.idproject
      	AND cl_project.deleted = 0
      LEFT JOIN pr_deduction_type
      	ON pr_deduction_type.iddeduction_type = tc_timecard_deduction.iddeduction_type
      	AND pr_deduction_type.deleted = 0	
      -- LEFT JOIN ax_union_local
      -- 	ON ax_union_local.idunionlocal = pc_pay_card_gross.idunionlocal
      -- 	AND ax_union_local.deleted = 0
      LEFT JOIN hg_contract
      	ON hg_contract.idcontract = tc_timecard_header.idcontract
      	AND hg_contract.deleted = 0
      ;
      */
      IF OBJECT_ID('tempdb..#stt_deductions') IS NOT NULL
        DROP TABLE #stt_deductions

      CREATE TABLE #stt_deductions
        (
           idtimecard_deduction        BIGINT,
           idtimecard_header           BIGINT,
           idpay_sheet                 BIGINT,
           idinvoice_group             BIGINT,
           idpay_card                  BIGINT,
           idbatch                     BIGINT,
           idinvoice                   BIGINT,
           batch_type                  VARCHAR(15),
           invoice_num                 VARCHAR(10),
           iddeduction_type            BIGINT,
           is_dga_ee_pension           SMALLINT,
           deduction_date              DATE,
           pay_sheet_pay_date          DATE,
           deduction_type              VARCHAR(50),
           deduction_description       VARCHAR(50),
           deduction_short_description VARCHAR(50),
           deduction_class             VARCHAR(50),
           deduction_amount            DECIMAL(18, 2),
           deduction_calculated_on     DECIMAL(18, 2),
           idunionlocal                BIGINT,
           union_id                    VARCHAR(20),
           union_description           VARCHAR(255),
           idcontract                  BIGINT,
           contract_name               VARCHAR(128),
           contract_description        VARCHAR(255),
           contract_type               VARCHAR(20),
           occ_code                    VARCHAR(20),
           occ_description             VARCHAR(128),
           idproject_employee          BIGINT,
           ideor_employee              BIGINT,
           eor_employee_last_name      VARCHAR(45),
           eor_employee_first_name     VARCHAR(45),
           eor_employee_middle_initial VARCHAR(2),
           eor_employee_ssn            VARCHAR(10),
           am_employee_num             VARCHAR(15),
           ideor                       BIGINT,
           eor_corp_code               VARCHAR(8),
           eor_corp_name               VARCHAR(45),
           idoffice                    BIGINT,
           process_center_name         VARCHAR(45),
           idclient                    BIGINT,
           client_name                 VARCHAR(100),
           idproject                   BIGINT,
           proj_name                   VARCHAR(45),
           job_number                  VARCHAR(20),
           is_checks_printed           SMALLINT,
           is_sent_to_accounting       SMALLINT
        )

      EXECUTE [CapsPay].rp_stt_deductions_v2
        @peor,
        @pInvoiceGroup_from,
        @pInvoiceGroup_to,
        NULL,
        NULL,
        @pInvoice_from,
        @pInvoice_to,
        @pBatch_from,
        @pBatch_to,
        NULL,
        NULL,
        @pOffice,
        @pOffice,
        @pClient_from,
        @pProject_from,
        NULL,
        NULL,
        @pUnion_from,
        @pUnion_to,
        NULL,
        NULL,
        @pContract_from,
        @pContract_to,
        @pInvoiceDate_from,
        @pInvoiceDate_to,
        @pCheckDate_from,
        @pCheckDate_to

      -- CALL rp_stt_deductions(peor,pInvoiceGroup_from,pInvoiceGroup_to,NULL,NULL,pInvoice_from,pInvoice_to,pBatch_from,pBatch_to,NULL,NULL,pOffice,pOffice,NULL,NULL,pClient_from,pClient_to,NULL,NULL,pProject_from,pProject_to,NULL,NULL,pUnion_from,pUnion_to,NULL,NULL,pContract_from,pContract_to)
      -- ;
      INSERT INTO #tDeductions
                  (aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   idtimecard_deduction,
                   idtimecard_header,
                   idpay_sheet,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   idinvoice_group,
                   idproject_employee,
                   occ_description,
                   check_date,
                   dues,
                   [401k],
                   iap)
      SELECT(CASE
               WHEN @pAggregateBy = 'Invoice' THEN
                 isnull(invoice_num, '')
               WHEN @pAggregateBy = 'Job' THEN
                 isnull(job_number, '')
               ELSE
                 isnull(invoice_num, '')
             END) AS aggregate1,
            isnull(CONVERT(VARCHAR, union_id), '') AS aggregate2,
            isnull(contract_type, '') AS aggregate3,
            isnull(contract_name, '') AS aggregate4,
            idtimecard_deduction,
            idtimecard_header,
            idpay_sheet,
            idpay_card,
            idbatch,
            idinvoice,
            idinvoice_group AS idinvoice_group,
            idproject_employee AS idproject_employee,
            occ_description,
            pay_sheet_pay_date AS check_date,
            (CASE
               WHEN deduction_type LIKE '%DUES%' THEN
                 deduction_amount
               ELSE
                 0
             END) AS dues,
            (CASE
               WHEN deduction_type LIKE '%401K%' THEN
                 deduction_amount
               ELSE
                 0
             END) AS [401k],
            (CASE
               WHEN deduction_type LIKE '%IAP%' THEN
                 deduction_amount
               ELSE
                 0
             END) AS iap
      FROM   #stt_deductions

      IF OBJECT_ID('tempdb..#stt_deductions') IS NOT NULL
        DROP TABLE #stt_deductions

      INSERT INTO #tDate
                  (aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   idproject_employee,
                   occ_description,
                   dworkstart,
                   dworkend,
                   dyear,
                   dmonth,
                   dday,
                   range_date)
      SELECT DISTINCT
             aggregate1,
             aggregate2,
             aggregate3,
             aggregate4,
             idproject_employee,
             occ_description AS occ_description,
             work_start_date AS dworkstart,
             work_end_date AS dworkend,
             YEAR(work_start_date) AS dyear,
             MONTH(work_start_date) AS dmonth,
             DATEPART(DAY, work_start_date) AS dday,
             iif(work_start_date = work_end_date, 0, 1) AS range_date
      FROM   #tEarnings;

      INSERT INTO #tDateInter
                  (aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   idproject_employee,
                   occ_description,
                   dworkstart,
                   dworkend,
                   dyear,
                   dmonth,
                   dday,
                   range_date)
      SELECT DISTINCT
             aggregate1,
             aggregate2,
             aggregate3,
             aggregate4,
             idproject_employee,
             MAX(occ_description) AS occ_description,
             work_start_date AS dworkstart,
             MAX(work_end_date) AS dworkend,
             YEAR(work_start_date) AS dyear,
             MONTH(work_start_date) AS dmonth,
             DATEPART(DAY, work_start_date) AS dday,
             iif(work_start_date = work_end_date, 0, 1) AS range_date
      FROM   #tEarnings
      GROUP  BY
        aggregate1,
        aggregate2,
        aggregate3,
        aggregate4,
        idproject_employee,
        work_start_date,
        iif(work_start_date = work_end_date, 0, 1);

      INSERT INTO #tDateConcatInter
                  (aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   idproject_employee,
                   occ_description,
                   dyear,
                   dmonth,
                   ddays)
      SELECT aggregate1,
             aggregate2,
             aggregate3,
             aggregate4,
             idproject_employee,
             MAX(occ_description) AS occ_description,
             dyear,
             dmonth,
             CASE
               WHEN range_date = 0 THEN
                 concat(dmonth, '/', STUFF((SELECT concat(',', td1.dday)
                                            FROM   #tDateInter td1
                                            WHERE  td1.aggregate1 = #tdateinter.aggregate1
                                                   AND td1.aggregate2 = #tdateinter.aggregate2
                                                   AND td1.aggregate3 = #tdateinter.aggregate3
                                                   AND td1.aggregate4 = #tdateinter.aggregate4
                                                   AND td1.idproject_employee = #tdateinter.idproject_employee
                                                   AND td1.dyear = #tdateinter.dyear
                                                   AND td1.dmonth = #tdateinter.dmonth
                                                   AND td1.range_date = #tdateinter.range_date
                                            ORDER  BY
                                             td1.dday
                                            FOR XML PATH ('')), 1, 1, '')
                 /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT dday ORDER BY dday SEPARATOR ',')*/, '/', dyear)
               ELSE
                 concat(format(MAX(dworkstart), 'M/d/yyyy'), ' - ', format(MAX(dworkend), 'M/d/yyyy'))
             END AS ddays
      FROM   #tDateInter
      GROUP  BY
        aggregate1,
        aggregate2,
        aggregate3,
        aggregate4,
        idproject_employee,
        dyear,
        dmonth,
        range_date;

      INSERT INTO #tDateConcat
                  (aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   idproject_employee,
                   occ_description,
                   cdatestr)
      SELECT aggregate1,
             aggregate2,
             aggregate3,
             aggregate4,
             idproject_employee,
             MAX(occ_description) AS occ_description,
             STUFF((SELECT concat(',', td.ddays)
                    FROM   #tDateConcatInter td
                    WHERE  td.aggregate1 = tDate2.aggregate1
                           AND td.aggregate2 = tDate2.aggregate2
                           AND td.aggregate3 = tDate2.aggregate3
                           AND td.aggregate4 = tDate2.aggregate4
                           AND td.idproject_employee = tDate2.idproject_employee
                    ORDER  BY
                     td.dyear,
                     td.dmonth,
                     td.ddays
                    FOR XML PATH ('')), 1, 1, '')
      /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(ddays ORDER BY dyear, dmonth, ddays SEPARATOR ', ')*/
      FROM   #tDateConcatInter tDate2
      GROUP  BY
        aggregate1,
        aggregate2,
        aggregate3,
        aggregate4,
        idproject_employee;

      INSERT INTO #tWorking
                  (aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   inv_trans,
                   sort1,
                   record_type,
                   job_number,
                   company,
                   job_name,
                   job_production,
                   union_number,
                   union_name,
                   signatory_number,
                   signatory_name,
                   office,
                   contract_number,
                   contract_type,
                   check_date,
                   po_number,
                   employee_number,
                   ssn,
                   employee_name,
                   fed_id,
                   employee_company,
                   performance_type,
                   performance_description,
                   units,
                   days,
                   paid,
                   deduction_code1_label,
                   deduction_code2_label,
                   deduction_code3_label,
                   deduction_code1_amount,
                   deduction_code2_amount,
                   deduction_code3_amount,
                   fee_description,
                   rate_type,
                   wages,
                   fee_units,
                   fee_days,
                   rate,
                   amount,
                   datestr,
                   work_start_date,
                   work_end_date,
                   eor_employer_number,
                   eor_corp_name,
                   user_name)
      SELECT     e.aggregate1,
                 e.aggregate2,
                 e.aggregate3,
                 e.aggregate4,
                 e.inv_trans,
                 e.sort1,
                 '01-empdtl' AS record_type,
                 e.job_number AS job_number,
                 e.client_name AS company,
                 e.project_name AS job_name,
                 e.contract_type AS job_production,
                 e.union_id AS union_number,
                 e.union_description AS union_name,
                 e.signatory_number AS signatory_number,
                 e.signatory_name AS signatory_name,
                 e.office_name AS office,
                 e.contract AS contract_number,
                 e.contract_type AS contract_type,
                 e.check_date AS check_date,
                 e.po_number AS po_number,
                 e.employee_number AS employee_number,
                 e.social_security AS ssn,
                 e.employee_name,
                 e.fed_id AS fed_id,
                 e.employee_company AS employee_company,
                 e.occ_code AS performance_type,
                 e.occ_description AS performance_description,
                 e.pay_units AS units,
                 dt.days AS days,
                 eg.pay_amount AS paid,
                 'DUES' AS deduction_code1_label,
                 '401K' AS deduction_code2_label,
                 'IAP' AS deduction_code3_label,
                 d.dues AS deduction_code1_amount,
                 d.[401k] AS deduction_code2_amount,
                 d.iap AS deduction_code3_amount,
                 NULL AS fee_description,
                 NULL AS rate_type,
                 NULL AS wages,
                 NULL AS fee_units,
                 NULL AS fee_days,
                 NULL AS rate,
                 NULL AS amount,
                 #tdateconcat.cdatestr AS datestr,
                 e.work_start_date AS work_start_date,
                 e.work_end_date AS work_end_date,
                 e.eor_employer_number,
                 e.eor_corp_name,
                 @SWGV_username
      FROM       (SELECT aggregate1,
                         aggregate2,
                         aggregate3,
                         aggregate4,
                         idproject_employee,
                         inv_trans,
                         sort1,
                         MAX(invoice_number) AS invoice_number,
                         job_number,
                         client_name,
                         po_number,
                         project_name,
                         job_type,
                         union_id,
                         union_description,
                         office_name,
                         contract,
                         contract_type,
                         MAX(check_date) AS check_date,
                         project_number,
                         employee_number,
                         social_security,
                         employee_name,
                         fed_id,
                         employee_company,
                         occ_code,
                         occ_description,
                         SUM(pay_units) AS pay_units,
                         SUM(pay_amount) AS pay_amount,
                         eor_employer_number,
                         eor_corp_name,
                         signatory_number AS signatory_number,
                         signatory_name AS signatory_name,
                         MIN(work_start_date) AS work_start_date,
                         MAX(work_end_date) AS work_end_date
                  FROM   #tEarnings
                  GROUP  BY
                   aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   idproject_employee,
                   inv_trans,
                   sort1,
                   -- invoice_number,
                   job_number,
                   client_name,
                   po_number,
                   project_name,
                   job_type,
                   union_id,
                   union_description,
                   signatory_number,
                   signatory_name,
                   office_name,
                   contract,
                   contract_type,
                   -- check_date,
                   project_number,
                   employee_number,
                   social_security,
                   employee_name,
                   fed_id,
                   employee_company,
                   occ_code,
                   occ_description,
                   eor_employer_number,
                   eor_corp_name) e
      INNER JOIN(SELECT aggregate1,
                        aggregate2,
                        aggregate3,
                        aggregate4,
                        idproject_employee,
                        idscheduleoccupation,
                        SUM(pay_amount) AS pay_amount
                 FROM   #tEarningsAllGross
                 GROUP  BY
                  aggregate1,
                  aggregate2,
                  aggregate3,
                  aggregate4,
                  idproject_employee,
                  idscheduleoccupation) eg ON eg.aggregate1 = e.aggregate1
                                              AND eg.aggregate2 = e.aggregate2
                                              AND eg.aggregate3 = e.aggregate3
                                              AND eg.aggregate4 = e.aggregate4
                                              AND eg.idproject_employee = e.idproject_employee
                                              AND eg.idscheduleoccupation = e.occ_description
      LEFT JOIN  (SELECT aggregate1,
                         aggregate2,
                         aggregate3,
                         aggregate4,
                         idproject_employee,
                         occ_description,
                         check_date,
                         MIN(dues) AS dues,
                         MAX([401k]) AS [401k],
                         MAX(iap) AS iap
                  FROM   #tDeductions
                  GROUP  BY
                   aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   idproject_employee,
                   check_date,
                   occ_description) d ON d.aggregate1 = e.aggregate1
                                         AND d.aggregate2 = e.aggregate2
                                         AND d.aggregate3 = e.aggregate3
                                         AND d.aggregate4 = e.aggregate4
                                         AND d.idproject_employee = e.idproject_employee
                                         AND d.check_date = e.check_date
                                         AND d.occ_description = e.occ_description
      LEFT JOIN  (SELECT aggregate1,
                         aggregate2,
                         aggregate3,
                         aggregate4,
                         idproject_employee,
                         occ_description,
                         SUM(DATEDIFF(day, dworkstart, dworkend) + 1) AS days
                  FROM   #tDate
                  GROUP  BY
                   aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   idproject_employee,
                   occ_description) dt ON dt.aggregate1 = e.aggregate1
                                          AND dt.aggregate2 = e.aggregate2
                                          AND dt.aggregate3 = e.aggregate3
                                          AND dt.aggregate4 = e.aggregate4
                                          AND dt.idproject_employee = e.idproject_employee
                                          AND dt.occ_description = e.occ_description
      INNER JOIN #tDateConcat ON #tdateconcat.aggregate1 = e.aggregate1
                                 AND #tdateconcat.aggregate2 = e.aggregate2
                                 AND #tdateconcat.aggregate3 = e.aggregate3
                                 AND #tdateconcat.aggregate4 = e.aggregate4
                                 AND #tdateconcat.idproject_employee = e.idproject_employee

  /*
  INSERT INTO tFringe
  (
  	aggregate1,
  	aggregate2,
  	aggregate3,
  	aggregate4,
  	inv_trans,
  	idtc_fringe,
  	idfr_fringe_line,
  	idtimecard_header,
  	idpay_card,
  	idbatch,
  	idinvoice,
  	idinvoice_group,
  	idproject_employee,
  	invoice_number,
  	job_number,
  	idunionlocal,
  	union_id,
  	union_description,
  	idcontract,
  	contract,
  	contract_type,
  	eor_corp_name,
  	fringe_description,
  	fringe_quantity,
  	fringe_rate,
  	fringe_multiplier_code,
  	rate_type,
  	fringe_amount
  )
  SELECT
  	(CASE WHEN pAggregateBy = 'Invoice' THEN IFNULL(pr_invoice.invoice_num,'')
  		WHEN pAggregateBy = 'Job' THEN IFNULL(cl_project.job_number,'')
  		ELSE IFNULL(pr_invoice.invoice_num,'') END) AS aggregate1,		
  	IFNULL(tc_timecard_header.union_id,'') AS aggregate2,
  	IFNULL(hg_contract.contract_type,'') AS aggregate3,
  	IFNULL(hg_contract.contract_name,'') AS aggregate4,				
  	(CASE WHEN pAggregateBy = 'Invoice' THEN IFNULL(pa_batch.idbatch,'')
  		WHEN pAggregateBy = 'Job' THEN ''
  		ELSE IFNULL(pa_batch.idbatch,'') END) AS inv_trans,	
  	tc_fringe.idtc_fringe,
  	fr_fringe_line.idfr_fringe_line,
  	tc_timecard_header.idTimecard_header,
  	pc_pay_card.idPay_Card,
  	pa_batch.idBatch,
  	pr_invoice.idInvoice,
  	pr_invoice_group.idInvoice_group,
  	em_project_employee.idProject_employee,
  	pr_invoice.invoice_num AS invoice_number,
  	cl_project.job_number,			
  	NULL AS idunionlocal,
  	tc_timecard_header.union_id AS union_id,
  	NULL AS union_description,
  	tc_timecard_header.idContract,
  	hg_contract.contract_name AS contract,
  	hg_contract.contract_type,
  	aa_eor.corp_name AS eor_corp_name,
  	fr_fringe_type.description AS fringe_description,
  	tc_fringe.fringe_quantity,
  	tc_fringe.fringe_rate,
  	tc_fringe.multiplier_code AS fringe_multiplier_code,
  	(CASE
  		WHEN tc_fringe.multiplier_code IN ('HG', 'HWG') THEN 'Per Unit'
  		WHEN tc_fringe.multiplier_code IN ('DAY', 'WEEK') THEN 'Per Day'
  		WHEN tc_fringe.multiplier_code IN ('GROSS', 'GGROSS', 'WGGROSS', 'NGHG', 'NGHWG', 'SHG', 'SCHWG', 'STNGHG', 'STSCHG', 'STSCHWG') THEN 'Percent'
  		ELSE 'Amount' END) AS rate_type,
  	tc_fringe.fringe_amount AS fringe_amount
  FROM tc_fringe	
  INNER JOIN tc_timecard_header
  	ON tc_timecard_header.idTimecard_header = tc_fringe.idTimecard_header
  	AND tc_timecard_header.Deleted = 0
  	AND tc_fringe.Deleted = 0
  INNER JOIN pc_pay_card
  	ON pc_pay_card.idTimecard_header = tc_timecard_header.idTimecard_header
  	AND pc_pay_card.Deleted = 0
  INNER JOIN pa_batch
  	ON pa_batch.idBatch = pc_pay_card.idBatch
  	AND pa_batch.Deleted = 0
  INNER JOIN pr_invoice
  	ON pr_invoice.idInvoice = pa_batch.idInvoice
  	AND pr_invoice.Deleted = 0
  INNER JOIN pr_invoice_group
  	ON pr_invoice_group.idinvoice_group = pr_invoice.idinvoice_group
  	AND pr_invoice_group.deleted = 0
  INNER JOIN fr_fringe_line
  	ON fr_fringe_line.idFr_fringe_line = tc_fringe.idFr_fringe_line
  	AND fr_fringe_line.Deleted = 0
  INNER JOIN fr_fringe_type
  	ON fr_fringe_type.idFr_Fringe_type = fr_fringe_line.idFr_Fringe_type
  	AND fr_fringe_type.Deleted = 0		
  	AND fr_fringe_type.is_holiday = 0 
  	AND fr_fringe_type.is_vacation = 0
  LEFT JOIN em_project_employee
  	ON em_project_employee.idproject_employee = pc_pay_card.idproject_employee
  	AND em_project_employee.deleted = 0
  LEFT JOIN em_employee
  	ON em_employee.idemployee = em_project_employee.idemployee
  	AND em_employee.deleted = 0
  LEFT JOIN eo_eor_employee
  	ON eo_eor_employee.ideor_employee = em_employee.ideor_employee
  	AND eo_eor_employee.Deleted = 0
  LEFT JOIN cl_project
  	ON cl_project.idProject = pr_invoice_group.idProject
  	AND cl_project.Deleted = 0
  LEFT JOIN hg_contract
  	ON hg_contract.idcontract = tc_timecard_header.idcontract
  	AND hg_contract.deleted = 0
  INNER JOIN aa_eor
  	ON aa_eor.ideor = pr_invoice_group.ideor
  	AND aa_eor.deleted = 0	
  WHERE EXISTS
  	(SELECT 1 FROM tEarnings
  		WHERE tEarnings.idpay_card = pc_pay_card.idPay_card)
  ;
  */
      -- select * from tFringe
      -- order by idtc_fringe, idfr_fringe_line
      -- ;
      IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
        DROP TABLE #stt_fringes;

      CREATE TABLE #stt_fringes
        (
           idtc_fringe                 BIGINT,
           idfr_fringe_line            BIGINT,
           idfr_fringe_type            BIGINT,
           idtimecard_header           BIGINT,
           idtimecard_day              BIGINT,
           idpay_sheet                 BIGINT,
           idinvoice_group             BIGINT,
           idpay_card                  BIGINT,
           idbatch                     BIGINT,
           idinvoice                   BIGINT,
           batch_type                  VARCHAR(15),
           invoice_num                 VARCHAR(10),
           invoice_date                DATE,
           tk1_val                     VARCHAR(20),
           tk2_val                     VARCHAR(20),
           tk3_val                     VARCHAR(20),
           tk4_val                     VARCHAR(20),
           tk5_val                     VARCHAR(20),
           tk6_val                     VARCHAR(20),
           tk7_val                     VARCHAR(20),
           tk8_val                     VARCHAR(20),
           tk9_val                     VARCHAR(20),
           tk10_val                    VARCHAR(20),
           tk1_val_fringe              VARCHAR(20),
           idscheduleoccupation        BIGINT,
           occ_code                    VARCHAR(20),
           occ_description             VARCHAR(128),
           fringe_type                 VARCHAR(50),
           fringe_sub_type             VARCHAR(50),
           fringe_type_is_vacation     SMALLINT,
           fringe_type_is_holiday      SMALLINT,
           fringe_type_is_pension      SMALLINT,
           fringe_type_is_welfare      SMALLINT,
           fringe_type_is_annuity      SMALLINT,
           fringe_type_is_401k         SMALLINT,
           fringe_type_description     VARCHAR(200),
           fringe_quantity             DECIMAL(13, 4),
           fringe_rate                 DECIMAL(13, 6),
           fringe_multiplier_code      VARCHAR(20),
           fringe_amount               DECIMAL(13, 2),
           idunionlocal                BIGINT,
           union_id                    VARCHAR(20),
           union_description           VARCHAR(255),
           idcontract                  BIGINT,
           contract_name               VARCHAR(128),
           contract_description        VARCHAR(255),
           contract_type               VARCHAR(20),
           idproject_employee          BIGINT,
           ideor_employee              BIGINT,
           pay_card_is_corp            SMALLINT,
           eor_employee_last_name      VARCHAR(45),
           eor_employee_first_name     VARCHAR(45),
           eor_employee_middle_initial VARCHAR(2),
           eor_employee_ssn            VARCHAR(10),
           eor_loan_out_corp_name      VARCHAR(45),
           eor_loan_out_corp_fed_id    VARCHAR(11),
           am_employee_num             VARCHAR(15),
           ideor                       BIGINT,
           eor_corp_code               VARCHAR(8),
           eor_corp_name               VARCHAR(45),
           idoffice                    BIGINT,
           process_center_name         VARCHAR(45),
           office_process_center_name  VARCHAR(45),
           office_addr_line_1          VARCHAR(45),
           office_addr_line_2          VARCHAR(45),
           office_addr_city            VARCHAR(45),
           office_addr_state           VARCHAR(15),
           office_addr_zip             VARCHAR(10),
           office_addr_country         VARCHAR(25),
           office_phone                VARCHAR(20),
           idclient                    BIGINT,
           client_name                 VARCHAR(100),
           idproject                   BIGINT,
           proj_name                   VARCHAR(45),
           job_number                  VARCHAR(20),
           idclient_prod_job_num       BIGINT,
           is_checks_printed           SMALLINT,
           is_sent_to_accounting       SMALLINT,
           fringe_line_pay_to_employee SMALLINT,
           idfr_fringe_rule            BIGINT,
           pay_type_code               VARCHAR(15),
           effective_date              DATE,
           rate_group                  VARCHAR(25),
           idcost_group                BIGINT,
           idcat_type2                 BIGINT
        )

      EXECUTE [CapsPay].rp_stt_fringes_v2
        @peor,
        @pInvoiceGroup_from,
        @pInvoiceGroup_to,
        NULL,
        NULL,
        @pInvoice_from,
        @pInvoice_to,
        @pBatch_from,
        @pBatch_to,
        NULL,
        NULL,
        @pOffice,
        @pOffice,
        @pClient_from,
        @pProject_from,
        NULL,
        NULL,
        @pUnion_from,
        @pUnion_to,
        NULL,
        NULL,
        @pContract_from,
        @pContract_to,
        @pInvoiceDate_from,
        @pInvoiceDate_to,
        @pCheckDate_from,
        @pCheckDate_to

      -- CALL rp_stt_fringes(peor,pInvoiceGroup_from,pInvoiceGroup_to,NULL,NULL,pInvoice_from,pInvoice_to,pBatch_from,pBatch_to,NULL,NULL,pOffice,pOffice,NULL,NULL,pClient_from,pClient_to,NULL,NULL,pProject_from,pProject_to,NULL,NULL,pUnion_from,pUnion_to,NULL,NULL,pContract_from,pContract_to)
      -- ;
      INSERT INTO #tFringe
                  (aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   inv_trans,
                   idtc_fringe,
                   idfr_fringe_line,
                   idtimecard_header,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   idinvoice_group,
                   idproject_employee,
                   invoice_number,
                   job_number,
                   idunionlocal,
                   union_id,
                   union_description,
                   idcontract,
                   contract,
                   contract_type,
                   eor_corp_name,
                   fringe_description,
                   fringe_quantity,
                   fringe_rate,
                   fringe_multiplier_code,
                   rate_type,
                   fringe_amount)
      SELECT (CASE
                WHEN @pAggregateBy = 'Invoice' THEN
                  isnull(f.invoice_num, '')
                WHEN @pAggregateBy = 'Job' THEN
                  isnull(f.job_number, '')
                ELSE
                  isnull(f.invoice_num, '')
              END) AS aggregate1,
             isnull(CONVERT(VARCHAR, f.union_id), '') AS aggregate2,
             isnull(f.contract_type, '') AS aggregate3,
             isnull(f.contract_name, '') AS aggregate4,
             (CASE
                WHEN @pAggregateBy = 'Invoice' THEN
                  isnull(CONVERT(VARCHAR, f.idbatch), '')
                WHEN @pAggregateBy = 'Job' THEN
                  ''
                ELSE
                  isnull(CONVERT(VARCHAR, f.idbatch), '')
              END) AS inv_trans,
             f.idtc_fringe,
             f.idfr_fringe_line,
             f.idtimecard_header,
             f.idpay_card,
             f.idbatch,
             f.idinvoice,
             f.idinvoice_group,
             f.idproject_employee,
             f.invoice_num AS invoice_number,
             f.job_number,
             NULL AS idunionlocal,
             f.union_id AS union_id,
             NULL AS union_description,
             f.idcontract,
             f.contract_name AS contract,
             f.contract_type,
             f.eor_corp_name AS eor_corp_name,
             f.fringe_type_description AS fringe_description,
             f.fringe_quantity,
             f.fringe_rate,
             f.fringe_multiplier_code AS fringe_multiplier_code,
             (CASE
                WHEN f.fringe_multiplier_code IN('HG', 'HWG') THEN
                  'Per Unit'
                WHEN f.fringe_multiplier_code IN('DAY', 'WEEK') THEN
                  'Per Day'
                WHEN f.fringe_multiplier_code IN('GROSS', 'GROSSPEN', 'GGROSS', 'WGGROSS',
                                                 'NGHG', 'NGHWG', 'SHG', 'SCHG',
                                                 'SCHWG', 'STNGHG', 'STNGHWG', 'STSCHG',
                                                 'STSCHWG', '1XSC', '1XNGHWG') THEN
                  'Percent'
                ELSE
                  'Amount'
              END) AS rate_type,
             f.fringe_amount AS fringe_amount
      FROM   #stt_fringes f
      WHERE  EXISTS(SELECT 1
                    FROM   #tEarnings
                    WHERE  #tearnings.idpay_card = f.idpay_card)

      IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
        DROP TABLE #stt_fringes

      INSERT INTO #tWorking
                  (aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   inv_trans,
                   record_type,
                   union_number,
                   contract_number,
                   contract_type,
                   fee_description,
                   rate_type,
                   wages,
                   fee_units,
                   fee_days,
                   rate,
                   amount,
                   sort1,
                   eor_employer_number,
                   eor_corp_name,
                   user_name)
      SELECT aggregate1,
             aggregate2,
             aggregate3,
             aggregate4,
             inv_trans,
             '02-feedtot' AS record_type,
             union_id,
             contract,
             contract_type,
             fringe_description,
             rate_type,
             SUM(fringe_quantity) AS wages,
             SUM(fringe_quantity) AS fee_units,
             SUM(fringe_quantity) AS fee_days,
             fringe_rate,
             SUM(fringe_amount) AS amount,
             NULL AS sort1,
             eor_employer_number,
             eor_corp_name,
             @SWGV_username AS user_name
      FROM   #tFringe
      WHERE  fringe_description != "vacation pay"
      GROUP  BY
        aggregate1,
        aggregate2,
        aggregate3,
        aggregate4,
        inv_trans,
        union_id,
        contract,
        contract_type,
        fringe_description,
        rate_type,
        fringe_rate,
        eor_employer_number,
        eor_corp_name

      INSERT INTO #tResult
                  (caggregate,
                   cinvtrans,
                   crectype,
                   cjobno,
                   ccompany,
                   cjobname,
                   cjobprod,
                   cunionno,
                   cunionname,
                   csigno,
                   csigname,
                   coffice,
                   ccontno,
                   cconttype,
                   dcheck,
                   cpono,
                   cempno,
                   cssn,
                   cempname,
                   cfedid,
                   cempyco,
                   cperftype,
                   cperfdesc,
                   nunits,
                   ndays,
                   npaid,
                   cdedcode1,
                   cdedcode2,
                   cf001col,
                   ndedcode1,
                   ndedcode2,
                   nf001amt,
                   cfeedesc,
                   cratetype,
                   nwages,
                   nfeeunits,
                   nfeedays,
                   nrate,
                   namount,
                   cdatestr,
                   dworkstart,
                   dworkend,
                   sort1,
                   eor_employer_number,
                   eor_corp_name,
                   user_name,
                   parameters)
      SELECT aggregate1,
             inv_trans,
             record_type,
             job_number,
             company,
             job_name,
             job_production,
             union_number,
             union_name,
             signatory_number,
             signatory_name,
             office,
             contract_number,
             contract_type,
             check_date,
             po_number,
             employee_number,
             ssn,
             employee_name,
             fed_id,
             employee_company,
             performance_type,
             performance_description,
             units,
             days,
             paid,
             deduction_code1_label,
             deduction_code2_label,
             deduction_code3_label,
             deduction_code1_amount,
             deduction_code2_amount,
             deduction_code3_amount,
             fee_description,
             rate_type,
             wages,
             fee_units,
             fee_days,
             rate,
             amount,
             datestr,
             work_start_date,
             work_end_date,
             sort1,
             eor_employer_number,
             eor_corp_name,
             user_name,
             @SWGV_paramStr
      FROM   #tWorking

      SELECT caggregate,
             cinvtrans,
             crectype,
             cjobno,
             ccompany,
             cjobname,
             cjobprod,
             cunionno,
             cunionname,
             csigno,
             csigname,
             coffice,
             ccontno,
             cconttype,
             format(dcheck, 'M/d/yy') AS dcheck,
             cpono,
             cempno,
             cssn,
             cempname,
             cfedid,
             cempyco,
             cperftype,
             cperfdesc,
             nunits,
             ndays,
             npaid,
             cdedcode1,
             cdedcode2,
             cf001col,
             ndedcode1,
             ndedcode2,
             nf001amt,
             cfeedesc,
             cratetype,
             nwages,
             nfeeunits,
             nfeedays,
             nrate,
             namount,
             cdatestr,
             dworkstart,
             dworkend,
             eor_employer_number,
             eor_corp_name,
             user_name,
             parameters
      FROM   #tResult
      ORDER  BY
        caggregate,
        cunionno,
        cconttype,
        ccontno,
        crectype,
        sort1,
        cfeedesc,
        cperftype,
        cssn

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      IF OBJECT_ID('tempdb..#tEarnings') IS NOT NULL
        DROP TABLE #tEarnings

      IF OBJECT_ID('tempdb..#tEarningsAllGross') IS NOT NULL
        DROP TABLE #tEarningsAllGross

      IF OBJECT_ID('tempdb..#tDeductions') IS NOT NULL
        DROP TABLE #tDeductions

      IF OBJECT_ID('tempdb..#tFringe') IS NOT NULL
        DROP TABLE #tFringe

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult

      IF OBJECT_ID('tempdb..#tDate') IS NOT NULL
        DROP TABLE #tDate

      IF OBJECT_ID('tempdb..#tDateConcat') IS NOT NULL
        DROP TABLE #tDateConcat

      IF OBJECT_ID('tempdb..#tFilter_pr_pay_type') IS NOT NULL
        DROP TABLE #tFilter_pr_pay_type

      IF OBJECT_ID('tempdb..#tMax_ps_payment') IS NOT NULL
        DROP TABLE #tMax_ps_payment
  ----------------------------------------------------------------------------------------------------
  END

GO

GRANT EXECUTE ON [CapsPay].[rp_monthly_union_720] TO [db_executor]

GO 
