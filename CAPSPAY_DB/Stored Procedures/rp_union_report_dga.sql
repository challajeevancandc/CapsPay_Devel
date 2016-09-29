GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE Procedure [CapsPay].[rp_union_report_dga](@pOffice             VARCHAR(50),
                                            @pClient_from        VARCHAR(200),
                                            @pClient_to          VARCHAR(200),
                                            @pProject_from       VARCHAR(50),
                                            @pProject_to         VARCHAR(50),
                                            @pInvoiceGroup_from  VARCHAR(50),
                                            @pInvoiceGroup_to    VARCHAR(50),
                                            @pInvoice_from       VARCHAR(50),
                                            @pInvoice_to         VARCHAR(50),
                                            @pBatch_from         VARCHAR(50),
                                            @pBatch_to           VARCHAR(50),
                                            @pUnion_from         VARCHAR(50),
                                            @pUnion_to           VARCHAR(50),
                                            @pContract_from      VARCHAR(50),
                                            @pContract_to        VARCHAR(50),
                                            @pInvoiceDate_from   VARCHAR(50),
                                            @pInvoiceDate_to     VARCHAR(50),
                                            @pCheckDate_from     VARCHAR(50),
                                            @pCheckDate_to       VARCHAR(50),
                                            @pLiquidatedDamages  VARCHAR(50),
                                            @pDepositCheckNumber VARCHAR(50),
                                            @pPreparedBy         VARCHAR(50),
                                            @pSortBy             VARCHAR(50),
                                            @pAggregateBy        VARCHAR(50),
                                            @pPrintParams        VARCHAR(1),
                                            @peor                VARCHAR(50),
                                            @pUserId             VARCHAR(50))
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAYROLL
      --
      -- Description: Returns Monthly Union Report
      --
      -- Params:     
      --
  /*
DECLARE @RC int = null
DECLARE @pOffice varchar(50) = null
DECLARE @pClient_from varchar(200) = null
DECLARE @pClient_to varchar(200) = null
DECLARE @pProject_from varchar(50) = null
DECLARE @pProject_to varchar(50) = null
DECLARE @pInvoiceGroup_from varchar(50) = 196520
DECLARE @pInvoiceGroup_to varchar(50) = 196520
DECLARE @pInvoice_from varchar(50) = null
DECLARE @pInvoice_to varchar(50) = null
DECLARE @pBatch_from varchar(50) = null
DECLARE @pBatch_to varchar(50) = null
DECLARE @pUnion_from varchar(50) = null
DECLARE @pUnion_to varchar(50) = null
DECLARE @pContract_from varchar(50) = null
DECLARE @pContract_to varchar(50) = null
DECLARE @pInvoiceDate_from varchar(50) = null
DECLARE @pInvoiceDate_to varchar(50) = null
DECLARE @pCheckDate_from varchar(50) = null
DECLARE @pCheckDate_to varchar(50) = null
DECLARE @pLiquidatedDamages varchar(50) = null
DECLARE @pDepositCheckNumber varchar(50) = null
DECLARE @pPreparedBy varchar(50) = null
DECLARE @pSortBy varchar(50) = null
DECLARE @pAggregateBy varchar(50) = 'Invoice'
DECLARE @pPrintParams varchar(1) = '1'
DECLARE @peor varchar(50) = '1'
DECLARE @pUserId varchar(50) = '707'


EXECUTE @RC = [CapsPay].[rp_union_report_dga] 
   @pOffice
  ,@pClient_from
  ,@pClient_to
  ,@pProject_from
  ,@pProject_to
  ,@pInvoiceGroup_from
  ,@pInvoiceGroup_to
  ,@pInvoice_from
  ,@pInvoice_to
  ,@pBatch_from
  ,@pBatch_to
  ,@pUnion_from
  ,@pUnion_to
  ,@pContract_from
  ,@pContract_to
  ,@pInvoiceDate_from
  ,@pInvoiceDate_to
  ,@pCheckDate_from
  ,@pCheckDate_to
  ,@pLiquidatedDamages
  ,@pDepositCheckNumber
  ,@pPreparedBy
  ,@pSortBy
  ,@pAggregateBy
  ,@pPrintParams
  ,@peor
  ,@pUserId
GO


  */
      --
      -- History:     1/19/2012 - Jack Gaw - Created SP
      --		5/8/12 - Jack Gaw - Added eor_corp_name field to display EOR on report
      --		5/22/12 - Jack Gaw - Modification to add  summary section.
      --		5/29/12	- Jack Gaw - Fix sort1 
      --		5/29/12 - Jack Gaw - Put dashes into the social security number.
      --		6/1/12 - Jack Gaw - Fix join error on cl_project
      --		5/7/13 - Jack Gaw - Issue# 1355 - Fix missing last digit in social security number
      --		5/17/13 - Jack Gaw - Add filter is_checks_printed = 1
      --		5/28/13 - Jack Gaw - Issue# 1572; Fix Contract Admin field value
      --		5/29/13 - Jack Gaw - Issue# 1572; only show employees with union DGA
      --		6/19/13 - Jack Gaw - Issue# 1572; Training Plan and Contract Admin amounts not correct; make required logic change
      --								Add code to optimize crystal database verify and running of reports
      --		8/22/13 - Jack Gaw - Modification to shard stored procedure usage to rp_#stt_earnings_v2 to include additional parameter for InvoiceDate range to increase performance
      --		10/23/2013 - Manus - #1828 remove "like '%DGA%'" - allow for any union specified
      --		11/5/2013 - Manus - #2121 DGA Gross wages ignoring Hol pay; is_sent_to_accounting filter
      --		11/26/2013 - Manus - #2121 cater for cases where client is paying the employee deduction
      --		12/02/2013 - Manus - #2121 exclude DGA Vacation pay
      --		12/05/2013 - Manus - #2121 not showing correct days when HRC (date range)
      --		3/5/2014 - Manus - #2467 EEPENF not showing up- temp fix to look for 'DGA EE PEN' in short desc; ticket pending for flag (2535)
      --		5/8/2014 - Manus - #2535 update to use new flag (is_dga_ee_pension)
      --		5/19/2014 - Manus - #2752 id and reformat report for both COMM and BASIC form differences 
      --		5/28/2014 - Manus - updates for performance issues
      --		6/24/2014 - Manus - updated to use stt_fringe_v3
      -- --------------------------------------------------------------------------------
      DECLARE @vMinWorkStartDate DATE;
      DECLARE @vMaxWorkEndDate DATE;
      DECLARE @SWGV_paramStr VARCHAR(8000) -- VARBINARY(8000)
      DECLARE @SWGV_username VARCHAR(8000) -- VARBINARY(8000)
      DECLARE @SWGV_reportTitle VARCHAR(8000) -- VARBINARY(8000)
      DECLARE @SWGV_DGAname VARCHAR(8000) -- VARBINARY(8000)
      DECLARE @SWGV_DGAaddress VARCHAR(8000) -- VARBINARY(8000)
	  DECLARE @Sql NVARCHAR(Max);

      -- Development
      IF isnull(@peor, '57') = '57'
        BEGIN -- running from CR, not Application
            SET @pOffice = NULL;
            SET @pClient_from = NULL;
            SET @pClient_to = NULL;
            SET @pProject_from = NULL;
            SET @pProject_to = NULL;
            SET @pInvoiceGroup_from = NULL;
            SET @pInvoiceGroup_to = NULL;
            SET @pInvoice_from = '1000421457';
            SET @pInvoice_to = '1000421457';
            SET @pBatch_from = NULL;
            SET @pBatch_to = NULL;
            SET @pUnion_from = NULL;
            SET @pUnion_to = NULL;
            SET @pContract_from = NULL;
            SET @pContract_to = NULL;
            SET @pInvoiceDate_from = '2014-04-06';
            SET @pInvoiceDate_to = '2014-04-12';
            SET @pCheckDate_from = NULL;
            SET @pCheckDate_to = NULL;
            SET @pAggregateBy = NULL;
            SET @pSortBy = NULL;
            SET @pPrintParams = 1;
            SET @peor = 1;
            SET @pUserId = '1779';
        END;

      -- IF ISNULL(@pInvoiceGroup_from,'') = '' Begin
      -- 	SET @pInvoiceGroup_from = '21';
      -- End;
      -- 
      -- IF ISNULL(@pInvoiceGroup_to,'') = '' Begin
      -- 	SET @pInvoiceGroup_to = '21';
      -- End;
      SET @SWGV_username = (SELECT concat(isnull(first_name, ''), ' ', isnull(last_name, ''))
                            FROM   [CapsPay].sys_security_user
                            WHERE  Security_user_Id = @pUserId);
      SET @SWGV_reportTitle = 'Commercial Agreement'; -- default to Commercial
      SET @SWGV_DGAname = 'Directors Guild of America Producer Pension and Health Plans Contributions Report';
      SET @SWGV_DGAaddress = '5055 Wilshire Boulevard, 6th Floor, Los Angeles, CA 90036';

      
	----------------------------------------------------------------------------------------------------
	-- Temp tables
	  IF OBJECT_ID('tempdb..#tEarnings') IS NOT NULL
        DROP TABLE #tEarnings

      IF OBJECT_ID('tempdb..#tBillings') IS NOT NULL
        DROP TABLE #tBillings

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

      --IF OBJECT_ID('tempdb..#tFilter_pr_pay_type') IS NOT NULL
      --  DROP TABLE #tFilter_pr_pay_type

      IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
        DROP TABLE #stt_earnings

      IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
        DROP TABLE #stt_fringes

      IF OBJECT_ID('tempdb..#stt_deductions') IS NOT NULL
        DROP TABLE #stt_deductions

      IF OBJECT_ID('tempdb..#stt_billings') IS NOT NULL
        DROP TABLE #stt_billings

      IF OBJECT_ID('tempdb..#stt_dates_list') IS NOT NULL
        DROP TABLE #stt_dates_list



      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      --	tables created in called SP
      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NOT NULL
        DROP TABLE #tmp_union_local_id

      IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
        DROP TABLE #tmp_contract_id

      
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


      CREATE TABLE #tmp_union_local_id
        (
           union_local_id INT
        )

      SET @Sql='INSERT INTO #tmp_union_local_id Select '
               + REPLACE(@pUnion_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql
	  

      CREATE TABLE #tmp_contract_id
        (
           contract_id INT
        )

      SET @Sql='INSERT INTO #tmp_contract_id Select '
               + REPLACE(@pContract_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql




	----------------------------------------------------------------------------------------------------

      SET @SWGV_paramStr = '';

      IF @pOffice IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Office: ', @pOffice, ';    ');
        END;

      IF @pClient_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Client: ', @pClient_from);

            IF @pClient_to IS NOT NULL
               AND @pClient_to != @pClient_from
              BEGIN
                  SET @SWGV_paramStr = concat(@SWGV_paramStr, @pClient_to, ';   ');
              END
            ELSE
              BEGIN
                  SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ');
              END;
        END;

      IF @pProject_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Project: ', @pProject_from);

            IF @pProject_to IS NOT NULL
               AND @pProject_to != @pProject_from
              BEGIN
                  SET @SWGV_paramStr = concat(@SWGV_paramStr, @pProject_to, ';    ');
              END
            ELSE
              BEGIN
                  SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ');
              END;
        END;

      IF @pInvoiceGroup_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Invoice Group: ', @pInvoiceGroup_from);

            IF @pInvoiceGroup_to IS NOT NULL
               AND @pInvoiceGroup_to != @pInvoiceGroup_from
              BEGIN
                  SET @SWGV_paramStr = concat(@SWGV_paramStr, ' to ', @pInvoiceGroup_to, ';    ');
              END
            ELSE
              BEGIN
                  SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ');
              END;
        END

      IF @pInvoice_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Invoice Number: ', @pInvoice_from);

            IF @pInvoice_to IS NOT NULL
               AND @pInvoice_to != @pInvoice_from
              BEGIN
                  SET @SWGV_paramStr = concat(@SWGV_paramStr, ' to ', @pInvoice_to, ';    ');
              END
            ELSE
              BEGIN
                  SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ');
              END;
        END;

      IF @pBatch_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Batch: ', @pBatch_from);

            IF @pBatch_to IS NOT NULL
               AND @pBatch_to != @pBatch_from
              BEGIN
                  SET @SWGV_paramStr = concat(@SWGV_paramStr, ' to ', @pBatch_to, ';    ');
              END
            ELSE
              BEGIN
                  SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ');
              END;
        END;

      IF @pUnion_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Union: ', @pUnion_from);

            IF @pUnion_to IS NOT NULL
               AND @pUnion_to != @pUnion_from
              BEGIN
                  SET @SWGV_paramStr = concat(@SWGV_paramStr, ' to ', @pUnion_to, ';    ');
              END
            ELSE
              BEGIN
                  SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ');
              END;
        END;

      IF @pContract_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Contract: ', @pContract_from);

            IF @pContract_to IS NOT NULL
               AND @pContract_to != @pContract_from
              BEGIN
                  SET @SWGV_paramStr = concat(@SWGV_paramStr, ' to ', @pContract_to, ';    ');
              END
            ELSE
              BEGIN
                  SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ');
              END;
        END;

      IF @pInvoiceDate_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Invoice Date: ', CONVERT(VARCHAR(50), @pInvoiceDate_from, 101));

            IF @pInvoiceDate_to IS NOT NULL
               AND @pInvoiceDate_to != @pInvoiceDate_from
              BEGIN
                  SET @SWGV_paramStr = concat(@SWGV_paramStr, ' to ', CONVERT(VARCHAR(50), @pInvoiceDate_to, 101), ';    ');
              END
            ELSE
              BEGIN
                  SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ');
              END;
        END;

      IF @pCheckDate_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Check Date: ', CONVERT(VARCHAR(50), @pCheckDate_from, 101));

            IF @pCheckDate_to IS NOT NULL
               AND @pCheckDate_to != @pCheckDate_from
              BEGIN
                  SET @SWGV_paramStr = concat(@SWGV_paramStr, ' to ', CONVERT(VARCHAR(50), @pCheckDate_to, 101), ';    ');
              END
            ELSE
              BEGIN
                  SET @SWGV_paramStr = concat(@SWGV_paramStr, ';    ');
              END;
        END;

      IF @pSortBy IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Sort By: ', @pSortBy, ';    ');
        END;

      IF @pAggregateBy IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = concat(@SWGV_paramStr, 'Aggregate By: ', @pAggregateBy, ';    ');
        END;

      CREATE TABLE #stt_dates_list
        (
           date_value DATE
        )

      CREATE TABLE #stt_billings
        (
           idtimecard_billing          BIGINT,
           idtimecard_header           BIGINT,
           idpay_sheet                 BIGINT,
           pay_sheet_pay_date          DATE,
           idinvoice_group             BIGINT,
           idpay_card                  BIGINT,
           idbatch                     BIGINT,
           idinvoice                   BIGINT,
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
           occ_code                    VARCHAR(30),
           occ_description             VARCHAR(200),
           idfee_type                  BIGINT,
           fee_type                    VARCHAR(50),
           fee_description             VARCHAR(60),
           idoverhead_type             BIGINT,
           idtax_type                  BIGINT,
           tax_type                    VARCHAR(50),
           tax_type_overhead_type      VARCHAR(10),
           tax_type_mastertax_code     VARCHAR(30),
           tax_type_description        VARCHAR(255),
           tax_type_state              VARCHAR(2),
           tax_type_is_employer        SMALLINT,
           tax_type_is_fed             SMALLINT,
           tax_type_is_state           SMALLINT,
           tax_type_is_local           SMALLINT,
           idwc_code                   BIGINT,
           iddeduction_type            BIGINT,
           deduction_type              VARCHAR(50),
           deduction_type_description  VARCHAR(100),
           work_date                   DATE,
           work_state                  VARCHAR(20),
           line_type                   CHAR(1),
           billing_description         VARCHAR(50),
           amount                      DECIMAL(18, 2),
           fee_amount                  DECIMAL(18, 2),
           tax_amount                  DECIMAL(18, 2),
           wc_amount                   DECIMAL(18, 2),
           deduction_amount            DECIMAL(18, 2),
           er_fica                     DECIMAL(18, 2),
           er_medicare                 DECIMAL(18, 2),
           ee_fica                     DECIMAL(18, 2),
           ee_medicare                 DECIMAL(18, 2),
           er_futa                     DECIMAL(18, 2),
           er_suta                     DECIMAL(18, 2),
           ee_futa                     DECIMAL(18, 2),
           ee_suta                     DECIMAL(18, 2),
           idunionlocal                BIGINT,
           union_id                    VARCHAR(20),
           union_description           VARCHAR(255),
           idcontract                  BIGINT,
           contract_name               VARCHAR(200),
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
           is_sent_to_accounting       SMALLINT
        )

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
           effective_date              DATETIME,
           rate_group                  VARCHAR(25),
           idcost_group                BIGINT,
           idcat_type2                 BIGINT
        )

      CREATE TABLE #stt_deductions
        (
           idtimecard_deduction        BIGINT,
           idTimecard_header           BIGINT,
           idpay_sheet                 BIGINT,
           idinvoice_group             BIGINT,
           idPay_Card                  BIGINT,
           idBatch                     BIGINT,
           idInvoice                   BIGINT,
           Batch_Type                  VARCHAR(15),
           invoice_num                 VARCHAR(10),
           iddeduction_type            BIGINT,
           is_dga_ee_pension           SMALLINT,
           deduction_date              DATE,
           pay_sheet_pay_date          DATE,
           deduction_type              VARCHAR(50),
           deduction_description       VARCHAR(50),
           deduction_short_description VARCHAR(50),
		   deduction_class   VARCHAR(50),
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
           Proj_Name                   VARCHAR(45),
           job_number                  VARCHAR(20),
           is_checks_printed           SMALLINT,
           is_sent_to_accounting       SMALLINT
        )

      CREATE TABLE #stt_earnings
        (
           idpay_card_gross             BIGINT,
           idpay_card                   BIGINT,
           is_negative_adjustment       SMALLINT,
           idbatch                      BIGINT,
           idinvoice                    BIGINT,
           Batch_Type                   VARCHAR(15),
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
           pay_units                    DECIMAL(9, 2),
           pay_amount                   DECIMAL(20, 2),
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
           contract_name                VARCHAR(128),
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
           client_name                  VARCHAR(100),
           idcost_group                 BIGINT,
           idproject                    BIGINT,
           proj_name                    VARCHAR(45),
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

      CREATE INDEX ix_stt_earnings_idPay_card
        ON #stt_earnings(idPay_card);

      CREATE INDEX ix_stt_earnings_idpay_sheet
        ON #stt_earnings(idpay_sheet);

      CREATE INDEX ix_stt_earnings_idx1
        ON #stt_earnings(ideor, idcost_group);

      CREATE TABLE #tWorking
        (
           training                DECIMAL(16, 2),
           admin                   DECIMAL(16, 2),
           workcity                VARCHAR(50),
           jobno                   VARCHAR(50),
           invno                   VARCHAR(10),
           conttype                VARCHAR(20),
           is_basic_agreement      TINYINT,
           trsno                   VARCHAR(10),
           company                 VARCHAR(100),
           phone1                  VARCHAR(20),
           jobname                 VARCHAR(50),
           descript                VARCHAR(40),
           address                 VARCHAR(131),
           lname                   VARCHAR(45),
           fname                   VARCHAR(45),
           ssn                     VARCHAR(11),
           empno                   VARCHAR(100),
           workstart               DATE,
           workend                 DATE,
           days                    INT,
           perftype                VARCHAR(100),
           perfcode                VARCHAR(50),
           paid                    DECIMAL(20, 2),
           employee_pension_amount DECIMAL(16, 2),
           F001col                 VARCHAR(50),
           F005col                 VARCHAR(50),
           F010col                 VARCHAR(50),
           F015col                 VARCHAR(50),
           employer_pension_amount DECIMAL(16, 2),
           F005amt                 DECIMAL(16, 2),
           F005rate                DECIMAL(16, 4),
           employer_health_amount  DECIMAL(16, 2),
           F015amt                 DECIMAL(16, 2),
           eor_employer_number     VARCHAR(50),
           eor_corp_name           VARCHAR(50),
           user_name               VARCHAR(50)
        );

      CREATE TABLE #tResult
        (
           nTraining           DECIMAL(16, 2),
           nAdmin              DECIMAL(16, 2),
           cworkcity           VARCHAR(50),
           cjobno              VARCHAR(50),
           cinvno              VARCHAR(10),
           cconttype           VARCHAR(20),
           is_basic_agreement  TINYINT,
           ctrsno              VARCHAR(10),
           ccompany            VARCHAR(100),
           cphone1             VARCHAR(20),
           cjobname            VARCHAR(50),
           cdescript           VARCHAR(40),
           caddress            VARCHAR(131),
           clname              VARCHAR(50),
           cfname              VARCHAR(50),
           cssn                VARCHAR(11),
           cempno              VARCHAR(100),
           dworkstart          DATETIME,
           dworkend            DATETIME,
           ndays               INT,
           cperftype           VARCHAR(100),
           cperfcode           VARCHAR(50),
           npaid               DECIMAL(20, 2),
           ndedtrfamt          DECIMAL(16, 2),
           cF001col            VARCHAR(50),
           cF005col            VARCHAR(50),
           cF010col            VARCHAR(50),
           cF015col            VARCHAR(50),
           nF001amt            DECIMAL(16, 2),
           nF005amt            DECIMAL(16, 2),
           nF005rate           DECIMAL(16, 4),
           nF010amt            DECIMAL(16, 2),
           nF015amt            DECIMAL(16, 2),
           eor_employer_number VARCHAR(50),
           eor_corp_name       VARCHAR(50),
           user_name           VARCHAR(50),
           parameters          VARCHAR(500),
           LiquidatedDamages   VARCHAR(50),
           DepositCheckNumber  VARCHAR(50),
           reportTitle         VARCHAR(150),
           DGAname             VARCHAR(150),
           DGAaddress          VARCHAR(150),
           PreparedBy          VARCHAR(50)
        );

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF @peor IS NULL
        BEGIN
            SELECT nTraining,
                   nAdmin,
                   cworkcity,
                   cjobno,
                   cinvno,
                   cconttype,
                   is_basic_agreement,
                   ctrsno,
                   ccompany,
                   cphone1,
                   cjobname,
                   cdescript,
                   caddress,
                   clname,
                   cfname,
                   cssn,
                   cempno,
                   dworkstart,
                   dworkend,
                   ndays,
                   cperftype,
                   cperfcode,
                   npaid,
                   ndedtrfamt,
                   cF001col,
                   cF005col,
                   cF010col,
                   cF015col,
                   nF001amt,
                   nF005amt,
                   nF005rate,
                   nF010amt,
                   nF015amt,
                   eor_employer_number,
                   eor_corp_name,
                   user_name,
                   parameters,
                   LiquidatedDamages,
                   DepositCheckNumber,
                   reportTitle,
                   DGAname,
                   DGAaddress,
                   PreparedBy
            FROM   #tResult;
        END;

      CREATE TABLE #tEarnings
        (
           aggregate1              VARCHAR(100),
           idpay_card_gross        BIGINT,
           idpay_card              BIGINT,
           timecard_type           VARCHAR(50),
           idtimecard_header       BIGINT,
           idbatch                 BIGINT,
           idinvoice               BIGINT,
           idinvoice_group         BIGINT,
           ideor_employee          BIGINT,
           job_number              VARCHAR(50),
           contract_type           VARCHAR(128),
           is_basic_agreement      TINYINT,
           invoice_number          VARCHAR(10),
           company                 VARCHAR(100),
           office_phone            VARCHAR(20),
           job_name                VARCHAR(50),
           processing_center_name  VARCHAR(45),
           office_address          VARCHAR(150),
           employee_last_name      VARCHAR(45),
           employee_first_name     VARCHAR(45),
           ssn                     VARCHAR(11),
           employee_number         VARCHAR(15),
           work_start_date         DATETIME,
           work_end_date           DATETIME,
           performance_type        VARCHAR(20),
           performance_description VARCHAR(128),
           paid                    DECIMAL(20, 2),
           employer_pension_label  VARCHAR(50),
           qual_label              VARCHAR(50),
           employer_health_label   VARCHAR(50),
           eepen_pd_label          VARCHAR(50),
           eor_employer_number     VARCHAR(50),
           eor_corp_name           VARCHAR(50)
        )

      CREATE INDEX #tEarnings_idx1
        ON #tEarnings(aggregate1, ideor_employee);

      CREATE TABLE #tDeductions
        (
           aggregate1              VARCHAR(100),
           idtimecard_deduction    BIGINT,
           idtimecard_header       BIGINT,
           idpay_sheet             BIGINT,
           idpay_card              BIGINT,
           idbatch                 BIGINT,
           idinvoice               BIGINT,
           idinvoice_group         BIGINT,
           occ_code                VARCHAR(20),
           ideor_employee          BIGINT,
           employee_pension_amount DECIMAL(18, 2)
        )

      CREATE INDEX #tDeductions_idx1
        ON #tDeductions(aggregate1, ideor_employee);

      CREATE TABLE #tBillings
        (
           aggregate1              VARCHAR(100),
           idtimecard_billing      BIGINT,
           idtimecard_header       BIGINT,
           idpay_sheet             BIGINT,
           idpay_card              BIGINT,
           idbatch                 BIGINT,
           idinvoice               BIGINT,
           idinvoice_group         BIGINT,
           ideor_employee          BIGINT,
           invoice_number          VARCHAR(10),
           employee_pension_amount DECIMAL(16, 2),
           employer_pension_amount DECIMAL(16, 2),
           qual_rate               DECIMAL(18, 4),
           employer_health_amount  DECIMAL(16, 2),
           admin_amount            DECIMAL(16, 2)
        )

      CREATE INDEX #tDeductions_idx1
        ON #tBillings (aggregate1, ideor_employee);

      CREATE TABLE #tFringe
        (
           aggregate1              VARCHAR(100),
           idtc_fringe             BIGINT,
           idtimecard_header       BIGINT,
           idbatch                 BIGINT,
           idinvoice               BIGINT,
           idinvoice_group         BIGINT,
           ideor_employee          BIGINT,
           invoice_number          VARCHAR(50),
           occ_code                VARCHAR(20),
           fringe_type             VARCHAR(50),
           fringe_sub_type         VARCHAR(50),
           fringe_description      VARCHAR(50),
           fringe_quantity         DECIMAL(18, 2),
           fringe_rate             DECIMAL(18, 6),
           training_fringe_rate    DECIMAL(18, 6),
           fringe_multiplier_code  VARCHAR(50),
           fringe_amount           DECIMAL(18, 2),
           employee_pension_amount DECIMAL(16, 2),
           employer_pension_amount DECIMAL(16, 2),
           employer_health_amount  DECIMAL(16, 2),
           training_amount         DECIMAL(16, 2)
        )

      CREATE INDEX #tFringe_idx1
        ON #tFringe (aggregate1, ideor_employee);

      CREATE TABLE #tDate
        (
           aggregate1     VARCHAR(100),
           ideor_employee BIGINT,
           occ_code       VARCHAR(20),
           dworkstart     DATE,
           dyear          INTEGER,
           dmonth         INTEGER,
           dday           INTEGER
        );

      CREATE TABLE #tDateConcat
        (
           aggregate1     VARCHAR(100),
           ideor_employee BIGINT,
           occ_code       VARCHAR(20),
           cdatestr       VARCHAR(500)
        );

      --CALL rp_stt_earnings_v2(@peor,@pInvoiceGroup_from,@pInvoiceGroup_to,NULL,NULL,@pInvoice_from,@pInvoice_to,@pBatch_from,@pBatch_to,NULL,NULL,@pOffice,@pOffice,NULL,NULL,@pClient_from,@pClient_to,NULL,NULL,pProject_from,pProject_to,NULL,NULL,pUnion_from,pUnion_to,NULL,NULL,pContract_from,pContract_to,pInvoiceDate_from,pInvoiceDate_to,pCheckDate_from,pCheckDate_to,NULL,NULL,NULL,NULL)
      EXECUTE [CapsPay].rp_stt_earnings_v2
        @peor,
        @pInvoiceGroup_from,
        @pInvoiceGroup_to,
        NULL, -- invoice id
        NULL,-- invoice id
        @pInvoice_from,
        @pInvoice_to,
        @pBatch_from,
        @pBatch_to,
        NULL, -- office id
        NULL, -- office id
        @pOffice,
        @pOffice,
        @pClient_from,
        @pProject_from,
        NULL, -- union local id
        NULL, -- union local id
        @pUnion_from, -- union id
        @pUnion_to, -- union id
        NULL, -- contract id
        NULL, -- contract id
        @pContract_from,
        @pContract_to,
        @pInvoiceDate_from,
        @pInvoiceDate_to,
        @pCheckDate_from,
        @pCheckDate_to,
        NULL, -- work start date
        NULL, -- work end date
        NULL, -- work date from
        NULL  -- work date to

      --;
      --CALL rp_stt_deductions_v2(@peor,@pInvoiceGroup_from,@pInvoiceGroup_to,NULL,NULL,@pInvoice_from,@pInvoice_to,@pBatch_from,@pBatch_to,NULL,NULL,@pOffice,@pOffice,NULL,NULL,@pClient_from,@pClient_to,NULL,NULL,pProject_from,pProject_to,NULL,NULL,pUnion_from,pUnion_to,NULL,NULL,pContract_from,pContract_to,pInvoiceDate_from,pInvoiceDate_to,pCheckDate_from,pCheckDate_to)
      EXECUTE [CapsPay].rp_stt_deductions_v2
        @peor,
        @pInvoiceGroup_from,
        @pInvoiceGroup_to,
        NULL, -- invoice id
        NULL, -- invoice id
        @pInvoice_from,
        @pInvoice_to,
        @pBatch_from,
        @pBatch_to,
        NULL, -- office id
        NULL, -- office id
        @pOffice,
        @pOffice,
        @pClient_from,
        @pProject_from,
        NULL, -- union local id
        NULL, -- union local id
        @pUnion_from,
        @pUnion_to,
        NULL, -- contract id
        NULL, -- contract id
        @pContract_from,
        @pContract_to,
        @pInvoiceDate_from,
        @pInvoiceDate_to,
        @pCheckDate_from,
        @pCheckDate_to

      --;
      ---- CALL rp_stt_billings_v2(@peor,@pInvoiceGroup_from,@pInvoiceGroup_to,NULL,NULL,@pInvoice_from,@pInvoice_to,@pBatch_from,@pBatch_to,NULL,NULL,@pOffice,@pOffice,NULL,NULL,@pClient_from,@pClient_to,NULL,NULL,@pProject_from,@pProject_to,NULL,NULL,@pUnion_from,@pUnion_to,NULL,NULL,@pContract_from,@pContract_to,@pInvoiceDate_from,@pInvoiceDate_to,@pCheckDate_from,@pCheckDate_to)
      EXECUTE [CapsPay].rp_stt_billings_v2
        @peor,
        @pInvoiceGroup_from,
        @pInvoiceGroup_to,
        NULL,  -- invoice id
        NULL,  -- invoice id
        @pInvoice_from,
        @pInvoice_to,
        @pBatch_from,
        @pBatch_to,
        NULL, -- office id
        NULL, -- office id
        @pOffice,
        @pOffice,
        @pClient_from,
        @pProject_from,
        NULL, -- union local id
        NULL, -- union local id
        @pUnion_from,
        @pUnion_to,
        NULL, -- contract id
        NULL, -- contract id
        @pContract_from,
        @pContract_to,
        @pInvoiceDate_from,
        @pInvoiceDate_to,
        @pCheckDate_from,
        @pCheckDate_to

      ---- ;
      --CALL rp_stt_fringes_v3(@peor,@pInvoiceGroup_from,@pInvoiceGroup_to,NULL,NULL,@pInvoice_from,@pInvoice_to,@pBatch_from,@pBatch_to,NULL,NULL,@pOffice,@pOffice,NULL,NULL,@pClient_from,@pClient_to,NULL,NULL,@pProject_from,@pProject_to,NULL,NULL,@pUnion_from,@pUnion_to,NULL,NULL,@pContract_from,@pContract_to,@pInvoiceDate_from,@pInvoiceDate_to,@pCheckDate_from,@pCheckDate_to)
      EXECUTE [CapsPay].rp_stt_fringes_v3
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
        NULL,
        NULL,
        @pClient_from,
        @pClient_to,
        NULL,
        NULL,
        @pProject_from,
        @pProject_to,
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
        @pCheckDate_to;

      INSERT INTO #tEarnings
                  (aggregate1,
                   idpay_card_gross,
                   idpay_card,
                   timecard_type,
                   idbatch,
                   idinvoice,
                   idinvoice_group,
                   ideor_employee,
                   job_number,
                   contract_type,
                   is_basic_agreement,
                   invoice_number,
                   company,
                   office_phone,
                   job_name,
                   processing_center_name,
                   office_address,
                   employee_last_name,
                   employee_first_name,
                   ssn,
                   employee_number,
                   work_start_date,
                   work_end_date,
                   performance_type,
                   performance_description,
                   paid,
                   employer_pension_label,
                   qual_label,
                   employer_health_label,
                   eepen_pd_label,
                   eor_employer_number,
                   eor_corp_name)
      SELECT e.invoice_num AS aggregate1,
             e.idPay_card_gross,
             e.idPay_Card,
             tt.timecard_type,
             e.idBatch,
             e.idinvoice,
             e.idinvoice_group,
             e.ideor_employee,
             e.job_number AS job_number,
             --	e.contract_name as contract_type,
             NULL AS contract_type,
             lu.value_number AS is_basic_agreement,
             e.invoice_num AS invoice_number,
             e.client_name AS company,
             e.office_phone AS office_phone,
             e.proj_name AS job_name,
             e.office_process_center_name AS office_name,
             concat(e.office_addr_line_1, ' ', e.office_addr_line_2, '', office_addr_city, ', ', office_addr_state, ' ', office_addr_zip) AS office_address,
             e.eor_employee_last_name AS employee_last_name,
             e.eor_employee_first_name AS employee_first_name,
             (CASE
                WHEN LEN(e.eor_employee_ssn) = 9 THEN
                  concat(LEFT(e.eor_employee_ssn, 3), '-', SUBSTRING(e.eor_employee_ssn, 4, 2), '-', SUBSTRING(e.eor_employee_ssn, 6, 4))
                ELSE
                  e.eor_employee_ssn
              END) AS ssn,
             e.am_employee_num AS employee_number,
             e.work_start_date AS work_start_date,
             e.work_end_date AS work_end_date,
             e.occ_code AS performance_type,
             e.occ_description AS performance_description,
             e.pay_amount AS paid,
             'ER PEN' AS employer_pension_label,
             'QUAL' AS qual_label,
             'ER HLT' AS employer_health_label,
             'EEPEN PD' AS eepen_pd_label,
             NULL AS eor_employer_number,
             e.eor_corp_name AS eor_corp_name
      FROM   #stt_earnings e
             INNER JOIN [CapsPay].ps_pay_sheet ON ps_pay_sheet.pay_sheet_id = e.idpay_sheet
                                        AND ps_pay_sheet.Is_Deleted = 0
             INNER JOIN [CapsPay].tc_timecard_header ON tc_timecard_header.Timecard_header_Id = e.idtimecard_header
                                              AND tc_timecard_header.Is_Deleted = 0
			 INNER JOIN [CapsPay].tc_timecard_type tt on tc_timecard_header.timecard_type_id = tt.timecard_type_id
             LEFT JOIN [CapsPay].su_lookup lu ON lu.lookup_name = 'CONTRACT-TYPE'
                                       AND lu.value = e.contract_type
      WHERE  (isnull(@pInvoiceDate_from, '') = ''
               OR (e.invoice_group_pay_date >= @pInvoiceDate_from
                   AND e.invoice_group_pay_date <= @pInvoiceDate_to))
             AND (isnull(@pCheckDate_from, '') = ''
                   OR (ps_pay_sheet.pay_date >= @pCheckDate_from
                       AND ps_pay_sheet.pay_date <= @pCheckDate_to))
             AND e.is_fringeable = 1
             AND e.pay_type_is_vacation = 0
             -- 	AND e.pay_type_is_holiday = 0
             AND e.is_sent_to_accounting = 1
      -- 	AND union_id like '%DGA%'
      ;

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys

      --CREATE TABLE #tmpKeys (INDEX (idTimecard_header))
      SELECT DISTINCT
             idTimecard_header,
             ideor_employee,
             invoice_number
      INTO   #tmpKeys
      FROM   #tEarnings --GROUP BY idTimecard_header;

      CREATE INDEX IX_idTime_header
        ON #tmpKeys(idTimecard_header)

      SET @vMinWorkStartDate = (SELECT MIN(work_start_date)
                                FROM   #tEarnings);
      SET @vMaxWorkEndDate = (SELECT MAX(work_end_date)
                              FROM   #tEarnings);

      --CALL rp_stt_get_dates_list (vMinWorkStartDate, vMaxWorkEndDate);
      EXEC CapsPay.rp_stt_get_dates_list
        @vMinWorkStartDate,
        @vMaxWorkEndDate;

      INSERT INTO #tDeductions
                  (aggregate1,
                   idtimecard_deduction,
                   idTimecard_header,
                   idpay_sheet,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   idinvoice_group,
                   occ_code,
                   ideor_employee,
                   employee_pension_amount)
      SELECT stt_deductions.invoice_num AS aggregate1,
             MAX(stt_deductions.idtimecard_deduction) AS idtimecard_deduction,
             MAX(stt_deductions.idTimecard_header) AS idTimecard_header,
             MAX(stt_deductions.idpay_sheet) AS idpay_sheet,
             MAX(stt_deductions.idPay_Card) AS idPay_Card,
             MAX(stt_deductions.idBatch) AS idBatch,
             MAX(stt_deductions.idInvoice) AS idInvoice,
             MAX(stt_deductions.idinvoice_group) AS idinvoice_group,
             stt_deductions.occ_code,
             stt_deductions.ideor_employee AS ideor_employee,
             SUM(CASE
                   WHEN stt_deductions.is_dga_ee_pension = 1 THEN
                     stt_deductions.deduction_amount
                   ELSE
                     0
                 END) AS employee_pension_amount
      --	(CASE WHEN stt_deductions.deduction_short_description LIKE '%DGA EE PEN%' THEN stt_deductions.deduction_amount ELSE 0 END) AS employee_pension_amount
      FROM   #stt_deductions stt_deductions
             INNER JOIN [CapsPay].pr_deduction_type ON pr_deduction_type.Deduction_type_id = stt_deductions.iddeduction_type
      WHERE  -- pr_deduction_type.is_union_deduction = 1 AND 
        stt_deductions.is_sent_to_accounting = 1
      GROUP  BY
        stt_deductions.invoice_num,
        ideor_employee,
        occ_code

      --ORDER BY NULL;
      INSERT INTO #tBillings
                  (aggregate1,
                   idtimecard_header,
                   ideor_employee,
                   employer_pension_amount,
                   qual_rate,
                   employer_health_amount,
                   admin_amount)
      SELECT tmpKeys.invoice_number,
             MAX(tmpKeys.idTimecard_header),
             tmpKeys.ideor_employee,
             SUM(CASE
                   WHEN dedType.deduction_type LIKE '%PENSION%' THEN
                     billing.amount
                   ELSE
                     0
                 END) AS employer_pension_amount,
             NULL AS qual_rate,
             SUM(CASE
                   WHEN dedType.deduction_type LIKE '%HEALTH%' THEN
                     billing.amount
                   ELSE
                     0
                 END) AS employer_health_amount,
             SUM(CASE
                   WHEN dedType.deduction_type LIKE '%CONTRACT ADMIN%' THEN
                     billing.amount
                   ELSE
                     0
                 END) AS admin_amount
      FROM   #tmpKeys tmpKeys
             INNER JOIN [CapsPay].tc_timecard_billing_deduction billing ON tmpKeys.idtimecard_header = billing.timecard_header_id
                                                       AND billing.Is_deleted = 0
             INNER JOIN [CapsPay].pr_deduction_type dedType ON billing.Deduction_type_id = dedType.deduction_type_id
      GROUP  BY
        tmpKeys.invoice_number,
        tmpKeys.ideor_employee

      --ORDER BY NULL;
      INSERT INTO #tFringe
                  (aggregate1,
                   idtc_fringe,
                   idtimecard_header,
                   idbatch,
                   idinvoice,
                   idinvoice_group,
                   ideor_employee,
                   invoice_number,
                   occ_code,
                   fringe_type,
                   fringe_sub_type,
                   fringe_description,
                   fringe_quantity,
                   fringe_rate,
                   training_fringe_rate,
                   fringe_multiplier_code,
                   fringe_amount,
                   employee_pension_amount,--	for cases where client is paying the employee deduction
                   employer_pension_amount,
                   employer_health_amount,
                   training_amount)
      SELECT stt_fringes.invoice_num AS aggregate1,
             MAX(stt_fringes.idtc_fringe) AS idtc_fringe,
             MAX(stt_fringes.idtimecard_header) AS idtimecard_header,
             MAX(stt_fringes.idbatch) AS idbatch,
             MAX(stt_fringes.idinvoice) AS idinvoice,
             MAX(stt_fringes.idinvoice_group) AS idinvoice_group,
             stt_fringes.ideor_employee,
             MAX(stt_fringes.invoice_num) AS invoice_number,
             hg_schedule_occupation.occ_code,
             MAX(stt_fringes.fringe_type) AS fringe_type,
             MAX(stt_fringes.fringe_sub_type) AS fringe_sub_type,
             MAX(stt_fringes.fringe_type_description) AS fringe_type_description,
             SUM(isnull(stt_fringes.fringe_quantity, 0)),
             MAX(stt_fringes.fringe_rate) AS fringe_rate,
             MAX(CASE
                   WHEN fringe_type_description LIKE '%training trust%'
                         OR fringe_type_description LIKE '%admin%' THEN
                     stt_fringes.fringe_rate
                   ELSE
                     NULL
                 END) AS training_fringe_rate,
             MAX(stt_fringes.fringe_multiplier_code) AS fringe_multiplier_code,
             SUM(isnull(stt_fringes.fringe_amount, 0)),
             SUM(CASE
                   WHEN fringe_type_description LIKE '%pension%'
                        AND fringe_type_description LIKE '%employee%' THEN
                     fringe_amount
                   ELSE
                     0
                 END) AS employee_pension_amount,
             SUM(CASE
                   WHEN fringe_type_description LIKE '%pension%'
                        AND NOT(fringe_type_description LIKE '%employee%') THEN
                     fringe_amount
                   ELSE
                     0
                 END) AS employer_pension_amount,
             SUM(CASE
                   WHEN fringe_type_description LIKE '%health%' THEN
                     fringe_amount
                   ELSE
                     0
                 END) AS employer_health_amount,
             SUM(CASE
                   WHEN fringe_type_description LIKE '%training trust%'
                         OR fringe_type_description LIKE '%admin%'
                         OR fringe_type_description LIKE 'DIVERSITY' THEN
                     fringe_amount
                   ELSE
                     0
                 END) AS training_amount
      FROM   #stt_fringes stt_fringes
             LEFT JOIN [CapsPay].hg_schedule_occupation ON hg_schedule_occupation.schedule_occupation_id = stt_fringes.idscheduleoccupation
      -- *D	AND hg_schedule_occupation.deleted = 0
      WHERE  stt_fringes.is_sent_to_accounting = 1
      GROUP  BY
        stt_fringes.invoice_num,
        ideor_employee,
        hg_schedule_occupation.occ_code

      --ORDER BY NULL;
      INSERT INTO #tDate
                  (aggregate1,
                   ideor_employee,
                   occ_code,
                   dworkstart,
                   dyear,
                   dmonth,
                   dday)
      SELECT DISTINCT
             aggregate1,
             ideor_employee,
             performance_type,
             work_start_date,
             YEAR(work_start_date) AS dyear,
             MONTH(work_start_date) AS dmonth,
             DAY(work_start_date) AS dday
      FROM   #tEarnings
      WHERE  isnull(timecard_type, '') <> 'HRC';

      INSERT INTO #tDate
                  (aggregate1,
                   ideor_employee,
                   occ_code,
                   dworkstart,
                   dyear,
                   dmonth,
                   dday)
      SELECT DISTINCT
             aggregate1,
             ideor_employee,
             performance_type,
             stt_dates_list.date_value,
             YEAR(stt_dates_list.date_value) AS dyear,
             MONTH(stt_dates_list.date_value) AS dmonth,
             DAY(stt_dates_list.date_value) AS dday
      FROM   #tEarnings,
             #stt_dates_list stt_dates_list
      WHERE  isnull(timecard_type, '') = 'HRC'
             AND stt_dates_list.date_value >= #tEarnings.work_start_date
             AND stt_dates_list.date_value <= #tEarnings.work_end_date;

      IF OBJECT_ID('tempdb..#tDateAgg') IS NOT NULL
        DROP TABLE #tDateAgg

      --CREATE TABLE #tDateAgg (INDEX (aggregate1, ideor_employee,	occ_code))
      SELECT aggregate1,
             ideor_employee,
             occ_code,
             COUNT(dworkstart) AS days
      INTO   #tDateAgg
      FROM   #tDate
      GROUP  BY
        aggregate1,
        ideor_employee,
        occ_code

      --ORDER BY NULL;
      CREATE INDEX IX_tDateAgg
        ON #tDateAgg(aggregate1, ideor_employee, occ_code)

      --
      --	aggregate earnings
      --
      IF OBJECT_ID('tempdb..#tEarningsAgg') IS NOT NULL
        DROP TABLE #tEarningsAgg

      --CREATE TABLE #tEarningsAgg (INDEX (aggregate1, ideor_employee, performance_type))
      SELECT aggregate1,
             -- 	idpay_card_gross,
             -- 	idpay_card,
             idbatch,
             idinvoice,
             idinvoice_group,
             ideor_employee,
             job_number,
             contract_type,
             is_basic_agreement,
             invoice_number,
             company,
             office_phone,
             job_name,
             processing_center_name,
             office_address,
             employee_last_name,
             employee_first_name,
             ssn,
             employee_number,
             MIN(work_start_date) AS work_start_date,
             MAX(work_end_date) AS work_end_date,
             performance_type,
             performance_description,
             SUM(paid) AS paid,
             employer_pension_label,
             qual_label,
             employer_health_label,
             eepen_pd_label,
             eor_employer_number,
             eor_corp_name
      INTO   #tEarningsAgg
      FROM   #tEarnings
      GROUP  BY
        aggregate1,
        -- 	idpay_card_gross,
        -- 	idpay_card,
        idbatch,
        idinvoice,
        idinvoice_group,
        ideor_employee,
        job_number,
        contract_type,
        is_basic_agreement,
        invoice_number,
        company,
        office_phone,
        job_name,
        processing_center_name,
        office_address,
        employee_last_name,
        employee_first_name,
        ssn,
        employee_number,
        performance_type,
        performance_description,
        employer_pension_label,
        qual_label,
        employer_health_label,
        eepen_pd_label,
        eor_employer_number,
        eor_corp_name

      --ORDER BY NULL;
      CREATE INDEX IX_tEarningsAgg
        ON #tEarningsAgg(aggregate1, ideor_employee, performance_type)

      INSERT INTO #tWorking
                  (training,
                   admin,
                   workcity,
                   jobno,
                   invno,
                   conttype,
                   is_basic_agreement,
                   trsno,
                   company,
                   phone1,
                   jobname,
                   descript,
                   address,
                   lname,
                   fname,
                   ssn,
                   empno,
                   workstart,
                   workend,
                   days,
                   perftype,
                   perfcode,
                   paid,
                   employee_pension_amount,
                   F001col,
                   F005col,
                   F010col,
                   F015col,
                   employer_pension_amount,
                   F005amt,
                   F005rate,
                   employer_health_amount,
                   F015amt,
                   eor_employer_number,
                   eor_corp_name,
                   user_name)
      SELECT f.training_amount AS training,
             --	(CASE WHEN f.training_fringe_rate > .0025 THEN ROUND(e.paid * .00375, 2) ELSE 0 END) AS training,
             b.admin_amount AS admin,
             --	NULL AS admin,
             'L' AS workcity,
             e.job_number AS jobno,
             e.invoice_number AS invno,
             e.contract_type AS conttype,
             e.is_basic_agreement,
             e.idbatch AS trsno,
             e.company AS company,
             e.office_phone AS phone1,
             e.job_name AS jobname,
             e.processing_center_name AS descript,
             e.office_address AS address,
             e.employee_last_name AS lname,
             e.employee_first_name AS fname,
             e.ssn AS ssn,
             e.employee_number AS empno,
             e.work_start_date AS workstart,
             e.work_end_date AS workend,
             dt.days AS days,
             e.performance_description AS perfcode,
             e.performance_type AS perftype,
             e.paid AS paid,
             isnull(d.employee_pension_amount, 0)
             + isnull(f.employee_pension_amount, 0) AS employee_pension_amount,
             NULL AS F001col,
             NULL AS F005col,
             NULL AS F010col,
             NULL AS F015col,
             f.employer_pension_amount AS employer_pension_amount,
             f.training_amount AS F005amt,
             f.training_fringe_rate AS f005rate,
             f.employer_health_amount AS employer_health_amount,
             NULL AS F015amt,
             e.eor_employer_number AS eor_employer_number,
             e.eor_corp_name AS eor_corp_name,
             @SWGV_username AS user_name
      FROM   #tEarningsAgg e
             LEFT JOIN #tDeductions d ON d.aggregate1 = e.aggregate1
                                         AND d.occ_code = e.performance_type
                                         AND d.ideor_employee = e.ideor_employee
             LEFT JOIN #tBillings b ON b.aggregate1 = e.aggregate1
                                       AND b.ideor_employee = e.ideor_employee
             LEFT JOIN #tFringe f ON f.aggregate1 = e.aggregate1
                                     AND f.ideor_employee = e.ideor_employee
                                     AND f.occ_code = e.performance_type
             LEFT JOIN #tDateAgg dt ON dt.aggregate1 = e.aggregate1
                                       AND dt.ideor_employee = e.ideor_employee
                                       AND dt.occ_code = e.performance_type;

      --
      --	final resultset
      --
      INSERT INTO #tResult
                  (nTraining,
                   nAdmin,
                   cworkcity,
                   cjobno,
                   cinvno,
                   cconttype,
                   is_basic_agreement,
                   ctrsno,
                   ccompany,
                   cphone1,
                   cjobname,
                   cdescript,
                   caddress,
                   clname,
                   cfname,
                   cssn,
                   cempno,
                   dworkstart,
                   dworkend,
                   ndays,
                   cperftype,
                   cperfcode,
                   npaid,
                   ndedtrfamt,
                   cF001col,
                   cF005col,
                   cF010col,
                   cF015col,
                   nF001amt,
                   nF005amt,
                   nF005rate,
                   nF010amt,
                   nF015amt,
                   eor_employer_number,
                   eor_corp_name,
                   user_name,
                   parameters,
                   LiquidatedDamages,
                   DepositCheckNumber,
                   reportTitle,
                   DGAname,
                   DGAaddress,
                   PreparedBy)
      SELECT training,
             admin,
             workcity,
             jobno,
             invno,
             conttype,
             is_basic_agreement,
             trsno,
             company,
             phone1,
             jobname,
             descript,
             address,
             lname,
             fname,
             ssn,
             empno,
             workstart,
             workend,
             days,
             perftype,
             perfcode,
             paid,
             employee_pension_amount AS ndedtrfamt,
             F001col,
             F005col,
             F010col,
             F015col,
             employer_pension_amount,
             F005amt,
             F005rate,
             employer_health_amount,
             F015amt,
             eor_employer_number,
             eor_corp_name,
             user_name,
             @SWGV_paramStr,
             @pLiquidatedDamages,
             @pDepositCheckNumber,
             iif(isnull(is_basic_agreement, 0) = 1, 'Basic Agreement/Freelance Live & Tape Television Agreement', @SWGV_reportTitle),
             @SWGV_DGAname AS DGAname,
             @SWGV_DGAaddress AS DGAaddress,
             @pPreparedBy
      FROM   #tWorking;

      UPDATE #tResult
      SET    nadmin = isnull(nf005amt, 0) - ntraining;

      SELECT nTraining,
             nAdmin,
             cworkcity,
             cjobno,
             cinvno,
             cconttype,
             is_basic_agreement,
             ctrsno,
             ccompany,
             cphone1,
             cjobname,
             cdescript,
             caddress,
             clname,
             cfname,
             cssn,
             cempno,
             dworkstart,
             dworkend,
             ndays,
             cperftype,
             cperfcode,
             npaid,
             ndedtrfamt,
             cF001col,
             cF005col,
             cF010col,
             cF015col,
             nF001amt,
             nF005amt,
             nF005rate,
             nF010amt,
             nF015amt,
             eor_employer_number,
             eor_corp_name,
             user_name,
             parameters,
             LiquidatedDamages,
             DepositCheckNumber,
             reportTitle,
             DGAname,
             DGAaddress,
             PreparedBy
      FROM   #tResult
      ORDER  BY
        cinvno,
        clname,
        cfname,
        cperfcode,
        dworkstart,
        dworkend;

	----------------------------------------------------------------------------------------------------
	-- Drop Temp tables
	  IF OBJECT_ID('tempdb..#tEarnings') IS NOT NULL
        DROP TABLE #tEarnings

      IF OBJECT_ID('tempdb..#tBillings') IS NOT NULL
        DROP TABLE #tBillings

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

      --IF OBJECT_ID('tempdb..#tFilter_pr_pay_type') IS NOT NULL
      --  DROP TABLE #tFilter_pr_pay_type

      IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
        DROP TABLE #stt_earnings

      IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
        DROP TABLE #stt_fringes

      IF OBJECT_ID('tempdb..#stt_deductions') IS NOT NULL
        DROP TABLE #stt_deductions

      IF OBJECT_ID('tempdb..#stt_billings') IS NOT NULL
        DROP TABLE #stt_billings

      IF OBJECT_ID('tempdb..#stt_dates_list') IS NOT NULL
        DROP TABLE #stt_dates_list

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NOT NULL
        DROP TABLE #tmp_union_local_id

      IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
        DROP TABLE #tmp_contract_id

	----------------------------------------------------------------------------------------------------
  END 

