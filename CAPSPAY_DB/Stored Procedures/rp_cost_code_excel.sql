SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

ALTER PROCEDURE [CapsPay].[rp_cost_code_excel] @pOffice            VARCHAR(50),
                                            @pClient_from       VARCHAR(MAX),
                                            @pProject_from      VARCHAR(MAX),
                                            @pInvoiceGroup_from VARCHAR(50),
                                            @pInvoiceGroup_To   VARCHAR(50),
                                            @pInvoice_from      VARCHAR(50),
                                            @pInvoice_to        VARCHAR(50),
                                            @pCPJob_from        VARCHAR(MAX),
                                            @pCPJob_to          VARCHAR(MAX),
                                            @pBatch_from        VARCHAR(50),
                                            @pBatch_to          VARCHAR(50),
                                            @pWorkState         VARCHAR(MAX),
                                            @pResState          VARCHAR(MAX),
                                            @pInvoiceDate_from  VARCHAR(50),
                                            @pInvoiceDate_to    VARCHAR(50),
                                            @pWorkDate_from     VARCHAR(50),
                                            @pWorkDate_to       VARCHAR(50),
                                            @pAggregateBy       VARCHAR(50),
                                            @pPrintParams       VARCHAR(1),
                                            @pRadioButton       VARCHAR(1),-- suppress subtotals    
                                            @pEor               VARCHAR(50),
                                            @pUserId            VARCHAR(50)
AS
    SPROC:

  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

  /* 
  exec  [Capspay].[rp_cost_code_excel] @pOffice            = NULL,
                                            @pClient_from = NULL,
                                            @pProject_from = NULL,
                                            @pInvoiceGroup_from = NULL,
                                            @pInvoiceGroup_To = NULL,
                                            @pInvoice_from = NULL,
                                            @pInvoice_to = NULL,
                                            @pCPJob_from = NULL,
                                            @pCPJob_to = NULL,
                                            @pBatch_from = '370725',
                                            @pBatch_to = '370725',
                                            @pWorkState = NULL,
                                            @pResState = NULL,
                                            @pInvoiceDate_from = NULL,
                                            @pInvoiceDate_to = NULL,
                                            @pWorkDate_from = NULL,
                                            @pWorkDate_to = NULL,
                                            @pAggregateBy = 'Invoice',
                                            @pPrintParams  = 1,
                                            @pRadioButton = NULL,-- suppress subtotals    
                                            @pEor = 1,
                                            @pUserId = 707
  
  
  
  
  */
      -- --------------------------------------------------------------------------------
      DECLARE @Swgv_Paramstr VARCHAR(8000)
      DECLARE @Swgv_Username VARCHAR(250)
      DECLARE @Swgv_Logopath VARCHAR(500)
      DECLARE @Swgv_Eor_Name VARCHAR(250)
	  DECLARE @Sql NVARCHAR(Max);

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_res_state_id') IS NOT NULL
        DROP TABLE #tmp_res_state_id

      IF OBJECT_ID('tempdb..#tmp_work_state_id') IS NOT NULL
        DROP TABLE #tmp_work_state_id

      IF OBJECT_ID('tempdb..#tmp_cpjn_id') IS NOT NULL
        DROP TABLE #tmp_cpjn_id


	  CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@pClient_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@pProject_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql


      CREATE TABLE #tmp_cpjn_id
        (
           client_prod_job_num_id INT
        )

      SET @Sql='INSERT INTO #tmp_cpjn_id Select '
               + REPLACE(@pCPJob_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql


      CREATE TABLE #tmp_res_state_id
        (
           client_prod_job_num_id INT
        )

      SET @Sql='INSERT INTO #tmp_res_state_id Select '
               + REPLACE(@pResState, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_work_state_id
        (
           client_prod_job_num_id INT
        )

      SET @Sql='INSERT INTO #tmp_work_state_id Select '
               + REPLACE(@pWorkState, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      IF isnull(@pEor, '') = ''
        SET @pEor = '57'

      IF isnull(@pAggregateBy, '') = ''
        SET @pAggregateBy = 'Invoice'

      IF OBJECT_ID('tempdb..#tOutput') IS NOT NULL
        DROP TABLE #toutput

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      SET @Swgv_Paramstr = ''

      IF @pOffice IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Office: ', @pOffice, ';    ')

      IF @pClient_from IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Client: ', @pClient_from)

            --IF @pClient_from IS NOT NULL
            --   AND @pClient_from != @pClient_from
            --  SET @Swgv_Paramstr = concat(@Swgv_Paramstr, @pClient_from, ';   ')
            --ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @pProject_from IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Project: ', @pProject_from)

            --IF @pProject_from IS NOT NULL
            --   AND @pProject_from != @pProject_from
            --  SET @Swgv_Paramstr = concat(@Swgv_Paramstr, @pProject_from, ';    ')
            --ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @pInvoiceGroup_from IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Invoice Group: ', @pInvoiceGroup_from)

            IF @pInvoiceGroup_To IS NOT NULL
               AND @pInvoiceGroup_To != @pInvoiceGroup_from
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @pInvoiceGroup_To, ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @pInvoice_from IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Invoice Number: ', @pInvoice_from)

            IF @pInvoice_to IS NOT NULL
               AND @pInvoice_to != @pInvoice_from
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @pInvoice_to, ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @pCPJob_from IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Client Production Job: ', @pCPJob_from)

            IF @pCPJob_to IS NOT NULL
               AND @pCPJob_to != @pCPJob_from
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @pCPJob_to, ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @pBatch_from IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Batch: ', @pBatch_from)

            IF @pBatch_to IS NOT NULL
               AND @pBatch_to != @pBatch_from
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', @pBatch_to, ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @pWorkState IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Work State: ', @pWorkState, ';    ')

      IF @pResState IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Resident State: ', @pResState, ';    ')

      IF @pInvoiceDate_from IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Invoice Date: ', format(CONVERT(DATE, @pInvoiceDate_from), 'MM/dd/yyyy'))

            IF @pInvoiceDate_to IS NOT NULL
               AND @pInvoiceDate_to != @pInvoiceDate_from
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ' to ', format(CONVERT(DATE, @pInvoiceDate_to), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @pWorkDate_from IS NOT NULL
        BEGIN
            SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Work Date: ', format(CONVERT(DATE, @pWorkDate_from), 'MM/dd/yyyy'))

            IF @pWorkDate_to IS NOT NULL
               AND @pWorkDate_to != @pWorkDate_from
              SET @Swgv_Paramstr =concat(@Swgv_Paramstr, ' to ', format(CONVERT(DATE, @pWorkDate_to), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Swgv_Paramstr = concat(@Swgv_Paramstr, ';    ')
        END

      IF @pAggregateBy IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Aggregate By: ', @pAggregateBy, ';    ')

      IF @pRadioButton IS NOT NULL
        SET @Swgv_Paramstr = concat(@Swgv_Paramstr, 'Suppress Subtotals: ', CASE
                                                                              WHEN @pRadioButton = '1' THEN
                                                                                'Yes'
                                                                              ELSE
                                                                                'No'
                                                                            END, ';    ')

      SET @Swgv_Username = (SELECT concat(isnull(first_name, ''), ' ', isnull(last_name, ''))
                            FROM   [CapsPay].Sys_Security_User
                            WHERE  Is_Deleted = 0
                                   AND security_user_id = @pUserId)
      SET @Swgv_Logopath = (SELECT logo_path
                            FROM   [CapsPay].Aa_Eor
                            WHERE  Is_Deleted = 0
                                   AND eor_id = @pEor)
      SET @Swgv_Eor_Name = (SELECT isnull(corp_name, '')
                            FROM   [CapsPay].Aa_Eor
                            WHERE  Is_Deleted = 0
                                   AND eor_id = @pEor)

      CREATE TABLE #tresult
        (
           caggregate            VARCHAR(100),
           batch_number          VARCHAR(255),
           invoice_number        VARCHAR(255),
           client_name           VARCHAR(100),
           tk1_name              VARCHAR(15),
           tk2_name              VARCHAR(15),
           tk3_name              VARCHAR(15),
           tk4_name              VARCHAR(15),
           tk5_name              VARCHAR(15),
           tk6_name              VARCHAR(15),
           tk7_name              VARCHAR(15),
           tk8_name              VARCHAR(15),
           tk9_name              VARCHAR(15),
           tk10_name             VARCHAR(15),
           project_name          VARCHAR(45),
           job_number            VARCHAR(255),
           invoice_date          DATETIME,
           --	work_date DATE,
           min_invoice_work_date DATETIME,
           max_invoice_work_date DATETIME,
           work_date_first       DATETIME,
           work_date_last        DATETIME,
           cost_code             VARCHAR(100),
           tk1_val               VARCHAR(20),
           tk2_val               VARCHAR(20),
           tk3_val               VARCHAR(20),
           tk4_val               VARCHAR(20),
           tk5_val               VARCHAR(20),
           tk6_val               VARCHAR(20),
           tk7_val               VARCHAR(20),
           tk8_val               VARCHAR(20),
           tk9_val               VARCHAR(20),
           tk10_val              VARCHAR(20),
           occupation            VARCHAR(50),
           union_name            VARCHAR(50),
           is_corp               SMALLINT,
           ideor_employee        BIGINT,
           employee_name         VARCHAR(100),
           social_security       VARCHAR(15),
           regular_unit          DECIMAL(18, 2) DEFAULT 0,
           regular_amount        DECIMAL(18, 2) DEFAULT 0,
           overtime_unit         DECIMAL(18, 2) DEFAULT 0,
           overtime_amount       DECIMAL(18, 2) DEFAULT 0,
           other_unit            DECIMAL(18, 2) DEFAULT 0,
           other_amount          DECIMAL(18, 2) DEFAULT 0,
           reimbursable_unit     DECIMAL(18, 2) DEFAULT 0,
           reimbursable_amount   DECIMAL(18, 2) DEFAULT 0,
           fica                  DECIMAL(18, 2) DEFAULT 0,
           medicare              DECIMAL(18, 2) DEFAULT 0,
           fui                   DECIMAL(18, 2) DEFAULT 0,
           sui                   DECIMAL(18, 2) DEFAULT 0,
           wc                    DECIMAL(18, 2) DEFAULT 0,
           other                 DECIMAL(18, 2) DEFAULT 0,
           phw                   DECIMAL(18, 2) DEFAULT 0,
           vacation              DECIMAL(18, 2) DEFAULT 0,
           vacation_paid         DECIMAL(18, 2) DEFAULT 0,
           holiday               DECIMAL(18, 2) DEFAULT 0,
           holiday_paid          DECIMAL(18, 2) DEFAULT 0,
           is_holiday_accrued    SMALLINT DEFAULT 0,
           other2                DECIMAL(18, 2) DEFAULT 0,
           handling_fee          DECIMAL(18, 2) DEFAULT 0,
           totalwageshours       DECIMAL(18, 2) DEFAULT 0,
           totalwagesdollars     DECIMAL(18, 2) DEFAULT 0,
           totalwageshours2      DECIMAL(18, 2) DEFAULT 0,
           totalwagesdollars2    DECIMAL(18, 2) DEFAULT 0,
           fringetotal           DECIMAL(18, 2) DEFAULT 0,
           fringetotal2          DECIMAL(18, 2) DEFAULT 0,
           linetotal             DECIMAL(18, 2) DEFAULT 0,
           eff_rate_numerator    FLOAT DEFAULT 0,
           eff_rate_denominator  FLOAT DEFAULT 0,
           lbilldedu             SMALLINT,
           ccattype              VARCHAR(10),
           ccatdesc              VARCHAR(40),
           cpono                 VARCHAR(20),
           ccustprdno            VARCHAR(20),
           cprddesc              VARCHAR(40),
           ccostdesc             VARCHAR(40),
           cempyco               VARCHAR(40),
           cfedid                VARCHAR(11),
           logo_path             VARCHAR(200),
           eor_name              VARCHAR(45),
           user_name             VARCHAR(50),
           process_center_name   VARCHAR(50),
           pc_addr_line_1        VARCHAR(50),
           pc_addr_line_2        VARCHAR(50),
           pc_addr_city          VARCHAR(50),
           pc_addr_state         VARCHAR(50),
           pc_addr_zip           VARCHAR(50),
           pc_country            VARCHAR(50),
           pc_phone              VARCHAR(50),
           parameters            VARCHAR(500)
        )

      EXEC [CapsPay].rp_cost_code_excel_data
        @pOffice,
        @pClient_from,
        @pProject_from,
        @pInvoiceGroup_from,
        @pInvoiceGroup_To,
        @pInvoice_from,
        @pInvoice_to,
        @pCPJob_from,
        @pCPJob_to,
        @pBatch_from,
        @pBatch_to,
        @pWorkState,
        @pResState,
        @pInvoiceDate_from,
        @pInvoiceDate_to,
        @pWorkDate_from,
        @pWorkDate_to,
        @pAggregateBy,
        @pPrintParams,
        @pEor,
        @pUserId,
        2 -- only want the table created (tResult), not the SELECT

      SELECT eor_name,
             client_name AS ClientName,
             CASE
               WHEN @pAggregateBy = 'Job' THEN
                 'Project'
               ELSE
                 @pAggregateBy
             END AS AggregateBy,
             project_name AS ProjectName,
             job_number AS JobNumber,
             caggregate AS AgregatedByValue,
             batch_number AS Batch,
             invoice_number AS InvoiceNumber,
             invoice_date AS InvoiceDate,
             ccattype AS CategoryType,
             ccatdesc AS Category,
             ccustprdno AS CPJN,
             cprddesc AS CPJNDesc,
             cost_code AS CostCode,
             CASE
               WHEN tk2_name + tk3_name + tk4_name + tk5_name + tk6_name
                    + tk7_name + tk8_name + tk9_name + tk10_name = '' THEN
                 tk1_name
               ELSE
                 'Cost Code'
             END AS CostCodeHdr,
             occupation AS Occupation,
             union_name AS UnionID,
             employee_name AS Employee,
             social_security AS SSN,
             cempyco AS CorpName,
             cfedid AS FEIN,
             work_date_first AS WorkDateBegin,
             work_date_last AS WorkDateEnd,
             regular_unit AS RegularUnits,
             regular_amount AS RegularAmount,
             overtime_unit AS OvertimeUnit,
             overtime_amount AS OvertimeAmount,
             other_unit AS OtherUnit,
             other_amount AS OtherAmount,
             reimbursable_unit AS ReimbursableUnit,
             reimbursable_amount AS ReimbursableAmount,
             fica AS FICA,
             medicare AS MED,
             fui AS FUI,
             sui AS SUI,
             wc AS WC,
             other AS OtherTax,
             phw AS PHW,
             vacation + vacation_paid AS VAC,
             holiday + holiday_paid AS HOL,
             other2 AS OtherFee,
             handling_fee AS HandlingFee,
             totalwageshours,
             totalwagesdollars,
             totalwageshours2,
             totalwagesdollars2,
             fringetotal,
             fringetotal2,
             linetotal,
             eff_rate_numerator,
             eff_rate_denominator,
             parameters
      INTO   #toutput
      FROM   #tresult

      SELECT *
      FROM   #toutput
      ORDER  BY
        clientname,
        agregatedbyvalue,
        batch,
        cpjn,
        cpjndesc,
        categorytype,
        costcode,
        employee

      IF OBJECT_ID('tempdb..#tOutput') IS NOT NULL
        DROP TABLE #toutput

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_res_state_id') IS NOT NULL
        DROP TABLE #tmp_res_state_id

      IF OBJECT_ID('tempdb..#tmp_work_state_id') IS NOT NULL
        DROP TABLE #tmp_work_state_id

      IF OBJECT_ID('tempdb..#tmp_cpjn_id') IS NOT NULL
        DROP TABLE #tmp_cpjn_id
  END

Go

GRANT EXECUTE ON [CapsPay].[rp_cost_code_excel] TO [db_executor]

Go 
