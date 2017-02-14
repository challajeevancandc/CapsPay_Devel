SET QUOTED_IDENTIFIER OFF

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_monthly_union_export_summary] @P_Office             VARCHAR(50),
                                                             @P_Client_Id          VARCHAR(MAX),
                                                             @P_Project_Id         VARCHAR(MAX),
                                                             @P_Invoice_Group_From BIGINT,
                                                             @P_Invoice_Group_To   BIGINT,
                                                             @P_Invoice_Num_From   BIGINT,
                                                             @P_Invoice_Num_To     BIGINT,
                                                             @P_Batch_Id_From      BIGINT,
                                                             @P_Batch_Id_To        BIGINT,
                                                             @P_Union_From         VARCHAR(MAX),
                                                             @P_Contract_From      VARCHAR(MAX),
                                                             @P_Work_State_From    VARCHAR(MAX),
                                                             @P_Invoice_Date_From  DATE,
                                                             @P_Invoice_Date_To    DATE,
                                                             @P_Check_Date_From    DATE,
                                                             @P_Check_Date_To      DATE,
                                                             @P_Work_Date_From     DATE,
                                                             @P_Work_Date_To       DATE,
                                                             @P_Transmission_Date  DATE,
                                                             @P_Rpt_Fmt            VARCHAR(50),
                                                             @P_User_Id            INT,
                                                             @P_Eor                TINYINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      /*
      
      
      
      
      EXEC [CapsPay].[rp_monthly_union_export_summary] @P_Office = NULL,
                                                           @P_Client_Id  = NULL,
                                                           @P_Project_Id  = NULL,
                                                           @P_Invoice_Group_From  = NULL,
                                                           @P_Invoice_Group_To  = NULL,
                                                           @P_Invoice_Num_From =  '1000612880',
                                                           @P_Invoice_Num_To  =  '1000612880',
                                                           @P_Batch_Id_From  = NULL,
                                                           @P_Batch_Id_To   = NULL,
                                                           @P_Union_From  = NULL,
                                                           @P_Union_To  = NULL,
                                                           @P_Contract_From  = NULL,
                                                           @P_Contract_To  = NULL,
                                                           @P_Work_State_From  = NULL,
                                                           @P_Invoice_Date_From  = NULL,
                                                           @P_Invoice_Date_To  = NULL,
                                                           @P_Check_Date_From   = NULL,
                                                           @P_Check_Date_To  = NULL,
                                                           @P_Work_Date_From   = NULL,
                                                           @P_Work_Date_To  = NULL,
                                                           @P_Transmission_Date  = NULL,
                                                           @P_Rpt_Fmt = 'CSV',
                                                           @P_User_Id = 707,
                                                           @P_Eor = 1
      
      
      EXEC [CapsPay].[rp_monthly_union_export_summary] @P_Office = NULL,
                                                           @P_Client_Id  = NULL,
                                                           @P_Project_Id  = NULL,
                                                           @P_Invoice_Group_From  = NULL,
                                                           @P_Invoice_Group_To  = NULL,
                                                           @P_Invoice_Num_From =   NULL,
                                                           @P_Invoice_Num_To  =  NULL,
                                                           @P_Batch_Id_From  = NULL,
                                                           @P_Batch_Id_To   = NULL,
                                                           @P_Union_From  = NULL,
                                                           @P_Union_To  = NULL,
                                                           @P_Contract_From  = NULL,
                                                           @P_Contract_To  = NULL,
                                                           @P_Work_State_From  = NULL,
                                                           @P_Invoice_Date_From  = NULL,
                                                           @P_Invoice_Date_To  = NULL,
                                                           @P_Check_Date_From   = '2016-09-05',
                                                           @P_Check_Date_To  = '2016-09-11',
                                                           @P_Work_Date_From   = NULL,
                                                           @P_Work_Date_To  = NULL,
                                                           @P_Transmission_Date  = NULL,
                                                           @P_Rpt_Fmt = 'CSV',
                                                           @P_User_Id = 707,
                                                           @P_Eor = 1
      
      
      
      
      
      
      */
      DECLARE @SWGV_username VARCHAR(8000);
      DECLARE @SWGV_field_delimiter VARCHAR(8000);
      DECLARE @SWGV_pTransmissionDate VARCHAR(8000);
      DECLARE @SWGV_paramStr VARCHAR(8000);
      DECLARE @SWGV_rownum VARCHAR(8000);
      DECLARE @Sql NVARCHAR(MAX);

      -- IF pSortBy IS NOT NULL THEN SET @paramStr = CONCAT(@paramStr, 'Sort By: ', pSortBy, ';    '); END IF;
      -- IF pAggregateBy IS NOT NULL THEN SET @paramStr = CONCAT(@paramStr, 'Aggregate By: ', pAggregateBy, ';    '); END IF;
      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #tExport

      IF OBJECT_ID('tempdb..#tEarnings') IS NOT NULL
        DROP TABLE #tEarnings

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

      IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
        DROP TABLE #stt_fringes

      IF OBJECT_ID('tempdb..#stt_deductions') IS NOT NULL
        DROP TABLE #stt_deductions

      IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
        DROP TABLE #stt_earnings

      IF OBJECT_ID('tempdb..#tEarningsSum') IS NOT NULL
        DROP TABLE #tEarningsSum

      IF OBJECT_ID('tempdb..#tEarningsPC') IS NOT NULL
        DROP TABLE #tEarningsPC

      IF OBJECT_ID('tempdb..#tIAP_TCD') IS NOT NULL
        DROP TABLE #tIAP_TCD

      IF OBJECT_ID('tempdb..#tFringeSum') IS NOT NULL
        DROP TABLE #tFringeSum

      ----------------------------------------------------------------------------------------------------
      IF @P_Work_State_From IS NOT NULL
        SET @P_Work_State_From = ''''
                                 + REPLACE(@P_Work_State_From, ',', ''',''')

      CREATE TABLE #tmp_work_state
        (
           work_state VARCHAR(10)
        )

      SET @Sql='INSERT INTO #tmp_work_state Select '
               + REPLACE(@P_Work_State_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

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

      CREATE TABLE #tmp_contract_id
        (
           contract_id INT
        )

      SET @Sql='INSERT INTO #tmp_contract_id Select '
               + REPLACE(@P_Contract_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_union_local_id
        (
           union_local_id INT
        )

      SET @Sql='INSERT INTO #tmp_union_local_id Select '
               + REPLACE(@P_Union_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      SET @SWGV_username = (SELECT ISNULL(first_name, '') + ' '
                                   + ISNULL(last_name, '')
                            FROM   [CapsPay].Sys_Security_User
                            WHERE  security_user_id = @P_User_Id)

      --  ---------------------------------
      --  check parameters/variables
      --  ---------------------------------
      IF UPPER(@P_Rpt_Fmt) = 'CSV'
        SET @SWGV_field_delimiter = '|'
      ELSE
        SET @SWGV_field_delimiter = ''

      IF @SWGV_pTransmissionDate IS NULL
        SET @SWGV_pTransmissionDate = GETDATE()

      SET @SWGV_paramStr = ''

      IF @P_Office IS NOT NULL
        SET @SWGV_paramStr = @SWGV_paramStr + 'Office: ' + @P_Office + ';    '

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Client: '
                                 + (SELECT STUFF((SELECT DISTINCT
                                                         CONCAT(';', icl.am_customer_num)
                                                  FROM   Capspay.Cl_Client icl
                                                  JOIN   #tmp_client_id ON #tmp_Client_Id.client_id = icl.client_id
                                                  ORDER  BY
                                                   CONCAT(';', am_customer_num)
                                                  FOR XML PATH ('')), 1, 1, '') AS Client_name)
                                 + ';    '
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Project: '
                                 + (SELECT STUFF((SELECT DISTINCT
                                                         CONCAT(';', icl.proj_name)
                                                  FROM   Capspay.Cl_Project icl
                                                  JOIN   #tmp_project_id ON #tmp_Project_Id.project_id = icl.project_id
                                                  ORDER  BY
                                                   CONCAT(';', proj_name)
                                                  FOR XML PATH ('')), 1, 1, '') AS Proj_Name)
                                 + ';    '
        END

      IF @P_Invoice_Group_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Invoice Group: '
                                 + CONVERT(VARCHAR(MAX), ISNULL(@P_Invoice_Group_From, ''))

            IF @P_Invoice_Group_To IS NOT NULL
               AND @P_Invoice_Group_To != @P_Invoice_Group_From
              SET @SWGV_paramStr = @SWGV_paramStr + ' to '
                                   + CONVERT(VARCHAR(MAX), ISNULL(@P_Invoice_Group_To, ''))
                                   + ';    '
            ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @P_Invoice_Num_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Invoice Number: '
                                 + CONVERT(VARCHAR(MAX), ISNULL(@P_Invoice_Num_From, ''))

            IF @P_Invoice_Num_To IS NOT NULL
               AND @P_Invoice_Num_To != @P_Invoice_Num_From
              SET @SWGV_paramStr = @SWGV_paramStr + ' to '
                                   + CONVERT(VARCHAR(MAX), ISNULL(@P_Invoice_Num_To, ''))
                                   + ';    '
            ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @P_Batch_Id_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Batch: '
                                 + CONVERT(VARCHAR(MAX), ISNULL(@P_Batch_Id_From, ''))

            IF @P_Batch_Id_To IS NOT NULL
               AND @P_Batch_Id_To != @P_Batch_Id_From
              SET @SWGV_paramStr = @SWGV_paramStr + ' to '
                                   + CONVERT(VARCHAR(MAX), ISNULL(@P_Batch_Id_To, ''))
                                   + ';    '
            ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @P_Union_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Union: '
                                 + (SELECT STUFF((SELECT DISTINCT
                                                         CONCAT(';', icl.union_id)
                                                  FROM   Capspay.Ax_Union_Local icl
                                                  JOIN   #tmp_union_local_id ON #tmp_Union_Local_Id.union_local_id = icl.union_local_id
                                                  ORDER  BY
                                                   CONCAT(';', union_id)
                                                  FOR XML PATH ('')), 1, 1, '') AS Union_Id)
                                 + ';    '
        END

      IF @P_Contract_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Contract: '
                                 + (SELECT STUFF((SELECT DISTINCT
                                                         CONCAT(';', icl.contract_name)
                                                  FROM   Capspay.Hg_Contract icl
                                                  JOIN   #tmp_contract_id ON #tmp_Contract_Id.contract_id = icl.contract_id
                                                  ORDER  BY
                                                   CONCAT(';', contract_name)
                                                  FOR XML PATH ('')), 1, 1, '') AS ContractName)
                                 + ';    '
        END

      IF @P_Work_State_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'WorkState: '
                                 + @P_Work_State_From + ';    '
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Invoice Date: '
                                 + CONVERT(VARCHAR, CONVERT(DATETIME, @P_Invoice_Date_From), 100)

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @SWGV_paramStr = @SWGV_paramStr + ' to '
                                   + CONVERT(VARCHAR, CONVERT(DATETIME, @P_Invoice_Date_To), 100)
                                   + ';    '
            ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Check Date: '
                                 + CONVERT(VARCHAR, CONVERT(DATETIME, @P_Check_Date_From), 100)

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_From != @P_Check_Date_To
              SET @SWGV_paramStr = @SWGV_paramStr + ' to '
                                   + CONVERT(VARCHAR, CONVERT(DATETIME, @P_Check_Date_To), 100)
                                   + ';    '
            ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Work Date: '
                                 + CONVERT(VARCHAR, CONVERT(DATETIME, @P_Work_Date_From), 100)

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @SWGV_paramStr = @SWGV_paramStr + ' to '
                                   + CONVERT(VARCHAR, CONVERT(DATETIME, @P_Work_Date_To), 100)
                                   + ';    '
            ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      CREATE TABLE #tExport
        (
           id           INT IDENTITY,--identity column added for sorting issue fix
           record_order INT NOT NULL,
           detail_order INT,
           data_record  VARCHAR(8000) DEFAULT '' NOT NULL
        )

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF @P_Eor IS NULL
        BEGIN
            SELECT data_record
            FROM   #tExport

            RETURN
        END

      -- ------------------------------------------------------------------------------------------------------------------
      CREATE TABLE #stt_fringes
        (
           idtc_fringe                 VARCHAR(100),
           idfr_fringe_line            VARCHAR(100),
           idfr_fringe_type            VARCHAR(100),
           idtimecard_header           VARCHAR(100),
           idtimecard_day              VARCHAR(100),
           idpay_sheet                 VARCHAR(100),
           idinvoice_group             VARCHAR(100),
           idpay_card                  VARCHAR(100),
           idbatch                     VARCHAR(100),
           idinvoice                   VARCHAR(100),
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
           idscheduleoccupation        VARCHAR(100),
           occ_code                    VARCHAR(20),
           occ_description             VARCHAR(255),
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
           idunionlocal                VARCHAR(100),--
           union_id                    VARCHAR(20),
           union_description           VARCHAR(255),
           idcontract                  VARCHAR(100),--
           contract_name               VARCHAR(128),
           contract_description        VARCHAR(255),
           contract_type               VARCHAR(20),
           idproject_employee          VARCHAR(100),--
           ideor_employee              VARCHAR(100),--
           pay_card_is_corp            SMALLINT,
           eor_employee_last_name      VARCHAR(45),
           eor_employee_first_name     VARCHAR(45),
           eor_employee_middle_initial VARCHAR(2),
           eor_employee_ssn            VARCHAR(10),
           eor_loan_out_corp_name      VARCHAR(45),
           eor_loan_out_corp_fed_id    VARCHAR(11),
           am_employee_num             VARCHAR(15),
           ideor                       VARCHAR(100),--**
           eor_corp_code               VARCHAR(8),
           eor_corp_name               VARCHAR(45),
           idoffice                    VARCHAR(100),--**
           process_center_name         VARCHAR(45),
           office_process_center_name  VARCHAR(45),
           office_addr_line_1          VARCHAR(45),
           office_addr_line_2          VARCHAR(45),
           office_addr_city            VARCHAR(45),
           office_addr_state           VARCHAR(15),
           office_addr_zip             VARCHAR(10),
           office_addr_country         VARCHAR(25),
           office_phone                VARCHAR(20),
           idclient                    VARCHAR(100),--*
           client_name                 VARCHAR(100),
           idproject                   VARCHAR(100),--*
           proj_name                   VARCHAR(45),
           job_number                  VARCHAR(20),
           idclient_prod_job_num       VARCHAR(100),
           is_checks_printed           SMALLINT,
           is_sent_to_accounting       SMALLINT,
           fringe_line_pay_to_employee SMALLINT,
           idfr_fringe_rule            VARCHAR(100),
           pay_type_code               VARCHAR(15),
           effective_date              DATETIME,
           rate_group                  VARCHAR(25),
           idcost_group                VARCHAR(100),
           idcat_type2                 VARCHAR(100)
        )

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
           deduction_class             VARCHAR(100),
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
           occ_description             VARCHAR(255),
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
           process_center_name         VARCHAR(105),
           idclient                    BIGINT,
           client_name                 VARCHAR(200),
           idproject                   BIGINT,
           proj_name                   VARCHAR(100),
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
           pay_units                    DECIMAL(9, 2),
           pay_amount                   DECIMAL(9, 2),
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
           occ_description              VARCHAR(255),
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
           client_name                  VARCHAR(200),
           idcost_group                 BIGINT,
           idproject                    BIGINT,
           proj_name                    VARCHAR(200),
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
        ON #stt_earnings(idpay_card);

      CREATE INDEX ix_stt_earnings_idpay_sheet
        ON #stt_earnings(idpay_sheet);

      CREATE INDEX ix_stt_earnings_idx1
        ON #stt_earnings(ideor, idcost_group);

      CREATE TABLE #tWorking
        (
           aggregate1              VARCHAR(100),
           aggregate2              VARCHAR(100),
           aggregate3              VARCHAR(100),
           aggregate4              VARCHAR(100),
           idinvoice_group         BIGINT,
           inv_trans               VARCHAR(8000),
           sort1                   VARCHAR(100),
           record_type             VARCHAR(20),
           job_number              VARCHAR(50),
           company                 VARCHAR(255),
           job_name                VARCHAR(50),
           job_production          VARCHAR(30),
           idunionlocal            BIGINT,
           union_number            VARCHAR(100),
           union_name              VARCHAR(255),
           signatory_number        VARCHAR(20),
           signatory_name          VARCHAR(255),
           office                  VARCHAR(100),
           idcontract              BIGINT,
           contract_number         VARCHAR(128),
           contract_type           VARCHAR(25),
           check_date              DATE,
           po_number               VARCHAR(20),
           vendor_name             VARCHAR(300),
           employee_number         VARCHAR(100),
           ssn                     VARCHAR(11),
           employee_name           VARCHAR(200),
           fed_id                  VARCHAR(11),
           employee_company        VARCHAR(255),
           performance_type        VARCHAR(4000),
           performance_description VARCHAR(4000),
           units                   DECIMAL(16, 4),
           days                    DECIMAL(16, 2),
           paid                    DECIMAL(16, 2),
           deduction_code1_label   VARCHAR(100),
           deduction_code2_label   VARCHAR(100),
           deduction_code3_label   VARCHAR(100),
           deduction_code1_amount  DECIMAL(16, 2),
           deduction_code2_amount  DECIMAL(16, 2),
           deduction_code3_amount  DECIMAL(16, 2),
           fee_description         VARCHAR(255),
           rate_type               VARCHAR(200),
           wages                   DECIMAL(16, 4),
           fee_units               DECIMAL(16, 4),
           fee_days                DECIMAL(16, 4),
           gross_description       VARCHAR(255),
           rate_description        VARCHAR(255),
           rate                    DECIMAL(18, 6),
           amount                  DECIMAL(16, 2),
           datestr                 VARCHAR(500),
           work_start_date         DATETIME,
           work_end_date           DATETIME,
           eor_employer_number     VARCHAR(100),
           eor_corp_name           VARCHAR(255),
           user_name               VARCHAR(255),
           rate_group              VARCHAR(100),
           fringe_effective_date   DATETIME,
           group_effective_date    DATETIME
        )

      CREATE TABLE #tResult
        (
           caggregate            VARCHAR(100),
           idinvoice_group       BIGINT,
           cinvtrans             VARCHAR(8000),
           crectype              VARCHAR(25),
           invoice_number        VARCHAR(100),
           cjobno                VARCHAR(50),
           ccompany              VARCHAR(255),
           cjobname              VARCHAR(255),
           cjobprod              VARCHAR(30),
           cunionno              VARCHAR(100),
           cunionname            VARCHAR(255),
           csigno                VARCHAR(30),
           csigname              VARCHAR(255),
           coffice               VARCHAR(100),
           ccontno               VARCHAR(128),
           cconttype             VARCHAR(100),
           dcheck                DATE,
           cpono                 VARCHAR(20),
           vendor_name           VARCHAR(300),
           cempno                VARCHAR(100),
           cssn                  VARCHAR(11),
           cempname              VARCHAR(255),
           cfedid                VARCHAR(11),
           cempyco               VARCHAR(200),
           cperftype             VARCHAR(4000),
           cperfdesc             VARCHAR(4000),
           nunits                DECIMAL(16, 4),
           ndays                 DECIMAL(16, 2),
           npaid                 DECIMAL(16, 2),
           cdedcode1             VARCHAR(60),
           cdedcode2             VARCHAR(60),
           cf001col              VARCHAR(60),
           ndedcode1             DECIMAL(16, 2),
           ndedcode2             DECIMAL(16, 2),
           nf001amt              DECIMAL(16, 2),
           cfeedesc              VARCHAR(200),
           cratetype             VARCHAR(60),
           nwages                DECIMAL(16, 4),
           nfeeunits             DECIMAL(16, 4),
           nfeedays              DECIMAL(16, 4),
           nrate                 DECIMAL(18, 6),
           cgrossdesc            VARCHAR(200),
           cratedesc             VARCHAR(200),
           namount               DECIMAL(16, 2),
           cdatestr              VARCHAR(500),
           dworkstart            DATETIME,
           dworkend              DATETIME,
           sort1                 VARCHAR(100),
           eor_employer_number   VARCHAR(100),
           eor_corp_name         VARCHAR(255),
           user_name             VARCHAR(100),
           parameters            VARCHAR(MAX),
           rate_group            VARCHAR(25),
           fringe_effective_date DATETIME,
           group_effective_date  DATETIME
        )

      CREATE TABLE #tEarnings
        (
           aggregate1              VARCHAR(100),
           aggregate2              VARCHAR(100),
           aggregate3              VARCHAR(100),
           aggregate4              VARCHAR(100),
           inv_trans               VARCHAR(100),
           sort1                   VARCHAR(100),
           idtimecard_header       BIGINT,
           idtimecard_day          BIGINT,
           idpay_card_gross        BIGINT,
           idpay_card              BIGINT,
           idbatch                 BIGINT,
           idinvoice               BIGINT,
           idinvoice_group         BIGINT,
           ideor_employee          BIGINT,
           invoice_number          VARCHAR(50),
           po_number               VARCHAR(20),
           job_number              BIGINT,
           client_name             VARCHAR(255),
           fed_id                  VARCHAR(11),
           employee_company        VARCHAR(255),
           project_name            VARCHAR(255),
           job_type                VARCHAR(100),
           idunionlocal            BIGINT,
           union_id                VARCHAR(50),
           union_description       VARCHAR(255),
           signatory_number        VARCHAR(10),
           signatory_name          VARCHAR(50),
           office_name             VARCHAR(255),
           idcontract              BIGINT,
           contract                VARCHAR(128),
           contract_type           VARCHAR(50),
           work_start_date         DATE,
           work_end_date           DATE,
           check_date              DATE,
           project_number          BIGINT,
           employee_number         VARCHAR(100),
           social_security         VARCHAR(50),
           employee_name           VARCHAR(255),
           occ_code                VARCHAR(100),
           occ_description         VARCHAR(255),
           pay_units               DECIMAL(18, 2),
           rounded_pay_units       DECIMAL(18, 2),
           pay_units_total         DECIMAL(18, 2),
           rounded_pay_units_total DECIMAL(18, 2),
           pay_rate                DECIMAL(16, 4),
           pay_amount              DECIMAL(18, 2),
           pay_amount_total        DECIMAL(18, 2),
           eor_employer_number     VARCHAR(100),
           eor_corp_name           VARCHAR(100),
           rate_group              VARCHAR(100)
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
           ideor_employee       BIGINT,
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
           idtimecard_day         BIGINT,
           idpay_card             BIGINT,
           idbatch                BIGINT,
           idinvoice              BIGINT,
           idinvoice_group        BIGINT,
           ideor_employee         BIGINT,
           vendor_name            VARCHAR(300),
           invoice_number         VARCHAR(100),
           job_number             VARCHAR(20),
           idunionlocal           BIGINT,
           union_id               VARCHAR(50),
           union_description      VARCHAR(255),
           idcontract             BIGINT,
           contract               VARCHAR(128),
           contract_type          VARCHAR(50),
           eor_employer_number    VARCHAR(100),
           eor_corp_name          VARCHAR(100),
           fringe_type            VARCHAR(100),
           fringe_type_is_401k    SMALLINT,
           fringe_sub_type        VARCHAR(100),
           fringe_description     VARCHAR(255),
           fringe_quantity        DECIMAL(18, 2),
           fringe_rate            DECIMAL(18, 6),
           fringe_multiplier_code VARCHAR(50),
           rate_type              VARCHAR(100),
           fringe_amount          DECIMAL(18, 2),
           rate_group             VARCHAR(100),
           work_start_date        DATETIME,
           pay_amount             DECIMAL(18, 2),
           fringe_effective_date  DATETIME,
           group_effective_date   DATETIME
        )

      CREATE TABLE #tDate
        (
           aggregate1     VARCHAR(100),
           aggregate2     VARCHAR(100),
           aggregate3     VARCHAR(100),
           aggregate4     VARCHAR(100),
           ideor_employee BIGINT,
           dworkstart     DATE,
           dyear          INT,
           dmonth         INT,
           dday           INT
        )

      CREATE TABLE #tDateConcat
        (
           aggregate1     VARCHAR(100),
           aggregate2     VARCHAR(100),
           aggregate3     VARCHAR(100),
           aggregate4     VARCHAR(100),
           ideor_employee BIGINT,
           cdatestr       VARCHAR(500)
        )

      CREATE TABLE #tFilter_pr_pay_type
        (
           idpay_type BIGINT,
           is_pension SMALLINT
        )

      INSERT INTO #tFilter_pr_pay_type
                  (idpay_type,
                   is_pension)
      SELECT     Pr_Pay_Type_Fee_Class.pay_type_id,
                 MAX(CONVERT(SMALLINT, ISNULL(Cf_Fee_Class.is_pension, 0))) AS is_pension
      FROM       [CapsPay].Pr_Pay_Type_Fee_Class
      INNER JOIN [CapsPay].Cf_Fee_Class ON Cf_Fee_Class.fee_class_id = Pr_Pay_Type_Fee_Class.fee_class_id
      --	AND cf_fee_class.is_pension = 1
      GROUP      BY
        Pr_Pay_Type_Fee_Class.pay_type_id

      EXECUTE [CapsPay].rp_stt_earnings_v2
        @P_Eor,
        @P_Invoice_Group_From,
        @P_Invoice_Group_To,
        NULL,--@P_Invoice_Id_From 
        NULL,--@P_Invoice_Id_To
        @P_Invoice_Num_From,
        @P_Invoice_Num_To,
        @P_Batch_Id_From,
        @P_Batch_Id_To,
        @P_Office,
        @P_Office,
        NULL,-- @P_Process_Center_Name_From
        NULL,-- @P_Process_Center_Name_To
        @P_Client_Id,
        @P_Project_Id,
        @P_Union_From,
        @P_Union_From,
        NULL,-- @P_Union_Id_From 
        NULL,-- @P_Union_Id_To
        @P_Contract_From,
        @P_Contract_From,
        NULL,-- @P_Contract_Name_From
        NULL,-- @P_Contract_Name_To
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        @P_Check_Date_From,
        @P_Check_Date_To,
        @P_Work_Date_From,
        @P_Work_Date_To,
        @P_Work_State_From,
        @P_Work_State_From

      EXECUTE [CapsPay].rp_stt_deductions_v2
        @P_Eor,
        @P_Invoice_Group_From,
        @P_Invoice_Group_To,
        NULL,-- @P_Invoice_Id_From
        NULL,--@P_Invoice_Id_To
        @P_Invoice_Num_From,
        @P_Invoice_Num_To,
        @P_Batch_Id_From,
        @P_Batch_Id_To,
        @P_Office,
        @P_Office,
        NULL,-- P_Process_Center_Name_From
        NULL,-- @P_Process_Center_Name_To
        @P_Client_Id,
        @P_Project_Id,
        @P_Union_From,
        @P_Union_From,
        NULL,-- @P_Union_Id_From
        NULL,--@P_Union_Id_To
        @P_Contract_From,
        @P_Contract_From,
        NULL,--@P_Contract_Name_From
        NULL,--@P_Contract_Name_To
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        @P_Check_Date_From,
        @P_Check_Date_To

      EXECUTE [CapsPay].rp_stt_fringes_v2
        @P_Eor,
        @P_Invoice_Group_From,
        @P_Invoice_Group_To,
        NULL,-- @P_Invoice_Id_From
        NULL,-- @P_Invoice_Id_To
        @P_Invoice_Num_From,
        @P_Invoice_Num_To,
        @P_Batch_Id_From,
        @P_Batch_Id_To,
        @P_Office,
        @P_Office,
        NULL,--@P_Process_Center_Name_From
        NULL,--@P_Process_Center_Name_To
        @P_Client_Id,
        @P_Project_Id,
        @P_Union_From,
        @P_Union_From,
        NULL,-- @P_Union_Id_From
        NULL,-- @P_Union_Id_To
        @P_Contract_From,
        @P_Contract_From,
        NULL,--@P_Contract_Name_From
        NULL,--@P_Contract_Name_To
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        @P_Check_Date_From,
        @P_Check_Date_To

      INSERT INTO #tEarnings
                  (aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   inv_trans,
                   sort1,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_card_gross,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   idinvoice_group,
                   ideor_employee,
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
                   rounded_pay_units,
                   pay_units_total,
                   rounded_pay_units_total,
                   pay_rate,
                   pay_amount,
                   pay_amount_total,
                   eor_employer_number,
                   eor_corp_name)
      SELECT     ISNULL(CONVERT(VARCHAR(100), e.invoice_num), '') AS aggregate1,
                 ISNULL(CONVERT(VARCHAR(100), e.union_id), '') AS aggregate2,
                 ISNULL(CONVERT(VARCHAR(100), e.contract_type), '') AS aggregate3,
                 ISNULL(CONVERT(VARCHAR(100), e.contract_name), '') AS aggregate4,
                 e.idbatch AS inv_trans,
                 e.eor_employee_ssn AS sort1,
                 e.idtimecard_header,
                 e.idtimecard_day,
                 e.idpay_card_gross,
                 e.idpay_card,
                 e.idbatch,
                 e.idinvoice,
                 e.idinvoice_group,
                 e.ideor_employee,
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
                 Ps_Pay_Sheet.pay_date AS check_date,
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
                 CASE
                   WHEN ISNULL(e.is_fringeable, 0) = 1 THEN
                     e.pay_units
                   ELSE
                     0
                 END AS pay_units,
                 --	(CASE WHEN IFNULL(tFilter_pr_pay_type.is_pension,0) = 1 AND IFNULL(e.is_fringeable,0) = 1 THEN e.pay_units ELSE 0 END) AS pay_units,
                 NULL AS rounded_pay_units,
                 e.pay_units AS pay_units_total,
                 NULL AS rounded_pay_units_total,
                 e.pay_units AS pay_rate,
                 CASE
                   WHEN ISNULL(e.is_fringeable, 0) = 1 THEN
                     e.pay_amount
                   ELSE
                     0
                 END AS pay_amount,
                 --	(CASE WHEN IFNULL(tFilter_pr_pay_type.is_pension,0) = 1 AND IFNULL(e.is_fringeable,0) = 1 THEN e.pay_amount ELSE 0 END) AS pay_amount,	
                 e.pay_amount AS pay_amount_total,
                 NULL AS eor_employer_number,
                 e.eor_corp_name AS eor_corp_name
      FROM       #stt_earnings e
      -- INNER JOIN tFilter_pr_pay_type
      -- 	ON tFilter_pr_pay_type.idpay_type = e.idpay_type
      INNER JOIN [CapsPay].Ps_Pay_Sheet ON Ps_Pay_Sheet.pay_sheet_id = e.idpay_sheet
                                           AND Ps_Pay_Sheet.is_deleted = 0
      --INNER JOIN [CapsPay].pc_pay_card_gross pcGross ON e.idpay_card_gross = pcGross.idpay_card_gross
      --                                        AND pcGross.Is_Deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Gross pcGross ON e.idpay_card_gross = pcGross.timecard_gross_id
                                                        AND pcGross.is_deleted = 0
      INNER JOIN [CapsPay].Hg_Schedule_Occupation hgScheduleOcc ON pcGross.schedule_occupation_id = hgScheduleOcc.schedule_occupation_id
      INNER JOIN [CapsPay].Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      INNER JOIN [CapsPay].Hg_Union_Contract unCont ON hgSchedule.union_contract_id = unCont.union_contract_id
      LEFT JOIN  [CapsPay].Hg_Union_Contract_Benefit_Group unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
                                                                            AND unContBenefit.is_deleted = 0
      INNER JOIN [CapsPay].Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id
      INNER JOIN [CapsPay].Hg_Contract cont ON unCont.contract_id = cont.contract_id
      WHERE
        -- --	(IFNULL(e.pay_type_is_vacation,0) = 0 AND IFNULL(e.pay_type_is_holiday,0) = 0)
        -- 	IFNULL(e.is_fringeable,0) = 1
        (@P_Work_State_From IS NULL
          OR e.work_state IN (SELECT work_state
                              FROM   #tmp_work_state))
        AND (@P_Invoice_Date_From IS NULL
              OR e.invoice_group_pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
        AND (@P_Check_Date_From IS NULL
              OR Ps_Pay_Sheet.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To)
        AND (@P_Work_Date_From IS NULL
              OR e.work_start_date BETWEEN @P_Work_Date_From AND @P_Work_Date_To)
        -- 	AND e.is_sent_to_accounting = 1
        AND (e.is_sent_to_accounting = 1
              OR (e.is_checks_printed = 1
                  AND (@P_Invoice_Group_From IS NOT NULL
                        OR @P_Invoice_Num_From IS NOT NULL
                        OR @P_Batch_Id_From IS NOT NULL)))

      -- Ticket --2634
      UPDATE #tEarnings
      SET    rate_group = stt_fringes.rate_group
      FROM   #tEarnings
             JOIN #stt_fringes stt_fringes ON #tearnings.idpay_card = stt_fringes.idpay_card

      --	
      --	idPay_cad keys
      --
      CREATE TABLE #tEarningsPC
        (
           idpay_card BIGINT
        )

      INSERT #tEarningsPC
      SELECT idpay_card
      FROM   #tEarnings
      GROUP  BY
        idpay_card

      --
      --	idTimecard_day IAP keys
      --
      CREATE TABLE #tIAP_TCD
        (
           idtimecard_day BIGINT
        )

      INSERT #tIAP_TCD
      SELECT idtimecard_day
      FROM   #tFringe
      WHERE  #tfringe.fringe_sub_type LIKE '%iap%'
      GROUP  BY
        idtimecard_day

      --
      --
      --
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
                   ideor_employee,
                   check_date,
                   dues,
                   [401k])
      SELECT     ISNULL(CONVERT(VARCHAR(100), d.invoice_num), '') AS aggregate1,
                 ISNULL(CONVERT(VARCHAR(100), d.union_id), '') AS aggregate2,
                 ISNULL(CONVERT(VARCHAR(100), d.contract_type), '') AS aggregate3,
                 ISNULL(CONVERT(VARCHAR(100), d.contract_name), '') AS aggregate4,
                 d.idtimecard_deduction,
                 d.idtimecard_header,
                 d.idpay_sheet,
                 d.idpay_card,
                 d.idbatch,
                 d.idinvoice,
                 d.idinvoice_group AS idinvoice_group,
                 d.ideor_employee AS ideor_employee,
                 d.pay_sheet_pay_date AS check_date,
                 --	(CASE WHEN deduction_type LIKE '--DUES--' THEN deduction_amount ELSE 0 END)  AS dues
                 (CASE
                    WHEN Pr_Deduction_Class.description = 'Union Dues' THEN
                      d.deduction_amount
                    ELSE
                      0
                  END) AS dues,
                 (CASE
                    WHEN Pr_Deduction_Class.description = '401k' THEN
                      d.deduction_amount
                    ELSE
                      0
                  END) AS [401k]
      FROM       #stt_deductions d
      INNER JOIN [CapsPay].Pr_Deduction_Type ON Pr_Deduction_Type.deduction_type_id = d.iddeduction_type
      INNER JOIN [CapsPay].Pr_Deduction_Class ON Pr_Deduction_Class.deduction_class_id = Pr_Deduction_Type.deduction_class_id
      -- *D	AND pr_deduction_class.Is_Deleted = 0
      WHERE      (d.is_sent_to_accounting = 1
                   OR (d.is_checks_printed = 1
                       AND (@P_Invoice_Group_From IS NOT NULL
                             OR @P_Invoice_Num_From IS NOT NULL
                             OR @P_Batch_Id_From IS NOT NULL)))
	 CREATE INDEX IX_#stt_fringes_2 ON #stt_fringes(idfr_fringe_line,idfr_fringe_type,is_sent_to_accounting,is_checks_printed)
      INSERT INTO #tFringe
                  (aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   inv_trans,
                   idtc_fringe,
                   idfr_fringe_line,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   idinvoice_group,
                   ideor_employee,
                   vendor_name,
                   invoice_number,
                   job_number,
                   idunionlocal,
                   union_id,
                   union_description,
                   idcontract,
                   contract,
                   contract_type,
                   eor_corp_name,
                   fringe_type,
                   fringe_type_is_401k,
                   fringe_sub_type,
                   fringe_description,
                   fringe_quantity,
                   fringe_rate,
                   fringe_multiplier_code,
                   rate_type,
                   fringe_amount,
                   rate_group,
                   fringe_effective_date)
      SELECT     ISNULL(CONVERT(VARCHAR(100), f.invoice_num), '') AS aggregate1,
                 ISNULL(CONVERT(VARCHAR(100), f.union_id), '') AS aggregate2,
                 ISNULL(CONVERT(VARCHAR(100), f.contract_type), '') AS aggregate3,
                 ISNULL(CONVERT(VARCHAR(100), f.contract_name), '') AS aggregate4,
                 f.idbatch AS inv_trans,
                 f.idtc_fringe,
                 f.idfr_fringe_line,
                 f.idtimecard_header,
                 f.idtimecard_day,
                 f.idpay_card,
                 f.idbatch,
                 f.idinvoice,
                 f.idinvoice_group,
                 f.ideor_employee,
                 fv.vendor_name,
                 f.invoice_num AS invoice_number,
                 f.job_number,
                 NULL AS idunionlocal,
                 f.union_id AS union_id,
                 NULL AS union_description,
                 f.idcontract,
                 f.contract_name AS contract,
                 f.contract_type,
                 f.eor_corp_name AS eor_corp_name,
                 f.fringe_type,
                 f.fringe_type_is_401k,
                 f.fringe_sub_type,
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
                 f.fringe_amount AS fringe_amount,
                 f.rate_group,
                 f.effective_date
      FROM       #stt_fringes f	 
	 INNER JOIN CapsPay.Fr_Fringe_Line frl ON frl.Fr_Fringe_Line_Id=f.idfr_fringe_line AND frl.Is_Deleted=0
      INNER JOIN [CapsPay].Fr_Fringe_Type ON f.idfr_fringe_type = Fr_Fringe_Type.fr_fringe_type_id
                                             AND Fr_Fringe_Type.is_deleted = 0
      INNER JOIN #tEarningsPC ON f.idpay_card = #tearningspc.idpay_card
      LEFT JOIN  (SELECT     DISTINCT
                             Fr_Fringe_Line_Detail.fr_fringe_line_id,
                             STUFF((SELECT DISTINCT
                                           CONCAT(',', ipr_vendor.vendor_name)
                                    FROM   [CapsPay].Pr_Vendor ipr_vendor
                                    WHERE  Pr_Vendor.pr_vendor_id = ipr_vendor.pr_vendor_id
                                    FOR XML PATH('')), 1, 1, '') AS vendor_name
                  --NULL/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT pr_vendor.vendor_name)*/ AS vendor_name
                  FROM       [CapsPay].Fr_Fringe_Line_Detail
                  INNER JOIN [CapsPay].Pr_Vendor ON Pr_Vendor.pr_vendor_id = Fr_Fringe_Line_Detail.pr_vendor_id
-- *D			AND pr_vendor.Is_Deleted = 0
-- *D			AND fr_fringe_line_detail.Is_Deleted = 0
--Distinct applied
                 /*GROUP  BY
                                 fr_fringe_line_detail.idfr_fringe_line*/) fv ON fv.fr_fringe_line_id = f.idfr_fringe_line
      WHERE      /* EXISTS
                                                                                   (SELECT 1 FROM tEarnings
                                                                                   	WHERE tEarnings.idpay_card = f.idPay_card) AND */
        (ISNULL(Fr_Fringe_Type.is_vacation, 0) = 0
         AND ISNULL(Fr_Fringe_Type.is_holiday, 0) = 0)
        AND (f.is_sent_to_accounting = 1
              OR (f.is_checks_printed = 1
                  AND (@P_Invoice_Group_From IS NOT NULL
                        OR @P_Invoice_Num_From IS NOT NULL
                        OR @P_Batch_Id_From IS NOT NULL)))
				    AND frl.Is_Pay_To_Employee=0

  /* WARNING: THE UPDATE STATEMENT WAS COMMENTED, BECAUSE SYNTAX ERROR OR ACCESS VIOLATION: COLUMN '' FOUND IN MORE THAN ONE TABLE.
  UPDATE TEARNINGS 
  INNER JOIN TIAP_TCD
  ON TEARNINGS.IDTIMECARD_DAY = TIAP_TCD.IDTIMECARD_DAY 
  SET ROUNDED_PAY_UNITS = ROUND(PAY_UNITS,1),
  ROUNDED_PAY_UNITS_TOTAL = ROUND(PAY_UNITS_TOTAL,1)*/
      /*	WHERE EXISTS
      	(SELECT 1 FROM tFringe
      		WHERE tFringe.idtimecard_day = tEarnings.idtimecard_day
      		AND tFringe.fringe_sub_type LIKE '%iap%')
      */
      INSERT INTO #tDate
                  (aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   ideor_employee,
                   dworkstart,
                   dyear,
                   dmonth,
                   dday)
      SELECT DISTINCT
             aggregate1,
             aggregate2,
             aggregate3,
             aggregate4,
             ideor_employee,
             work_start_date,
             YEAR(work_start_date) AS dyear,
             MONTH(work_start_date) AS dmonth,
             DATEPART(DAY, work_start_date) AS dday
      FROM   #tEarnings

      INSERT INTO #tDateConcat
                  (aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   ideor_employee,
                   cdatestr)
      SELECT aggregate1,
             aggregate2,
             aggregate3,
             aggregate4,
             ideor_employee,
             NULL/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(ddays ORDER BY dyear, dmonth, ddays SEPARATOR ', ')*/
      FROM   (SELECT aggregate1,
                     aggregate2,
                     aggregate3,
                     aggregate4,
                     ideor_employee,
                     dyear,
                     dmonth,
                     dmonth + '/' + NULL/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT dday ORDER BY dday SEPARATOR ',')*/ + '/' + dyear AS ddays
              FROM   #tDate
              GROUP  BY
               aggregate1,
               aggregate2,
               aggregate3,
               aggregate4,
               ideor_employee,
               dyear,
               dmonth) tDate2
      GROUP  BY
        aggregate1,
        aggregate2,
        aggregate3,
        aggregate4,
        ideor_employee

      --
      --	aggregation tables
      --	
      --	earnings summary
      --
      --	inv_trans,
      -- 	occ_code,
      -- 	occ_description,
      SELECT aggregate1,
             aggregate2,
             aggregate3,
             aggregate4,
             idinvoice_group,
             ideor_employee,
             --	inv_trans,
             NULL/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT inv_trans SEPARATOR ';')*/ AS inv_trans,
             sort1,
             invoice_number,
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
             project_number,
             employee_number,
             social_security,
             employee_name,
             fed_id,
             employee_company,
             NULL/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT occ_code)*/ AS occ_code,
             NULL/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT occ_description)*/ AS occ_description,
             SUM(pay_units) AS pay_units,
             SUM(pay_amount) AS pay_amount,
             SUM(pay_units_total) AS pay_units_total,
             SUM(pay_amount_total) AS pay_amount_total,
             eor_employer_number,
             eor_corp_name,
             signatory_number AS signatory_number,
             signatory_name AS signatory_name,
             MIN(work_start_date) AS work_start_date,
             MAX(work_end_date) AS work_end_date,
             check_date,
             rate_group
      INTO   #tEarningsSum
      FROM   #tEarnings
      GROUP  BY
        aggregate1,
        aggregate2,
        aggregate3,
        aggregate4,
        idinvoice_group,
        ideor_employee,
        sort1,
        invoice_number,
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
        project_number,
        employee_number,
        social_security,
        employee_name,
        fed_id,
        employee_company,
        eor_employer_number,
        eor_corp_name,
        check_date,
        rate_group,
        signatory_number,
        signatory_name

      --	
      --	fringe summary
      --
      SELECT f.idtimecard_day,
             MIN(pcg.work_start_date) AS work_start_date,
             SUM(ISNULL(pcg.g_gross, 0)) pay_amount
      INTO   #paid_amounts
      FROM   [CapsPay].Tc_Timecard_Gross pcg
      JOIN   (SELECT DISTINCT
                     idtimecard_day
              FROM   #tFringe) f ON pcg.timecard_day_id = f.idtimecard_day
                                    AND pcg.is_deleted = 0
      JOIN   [CapsPay].Pr_Pay_Type pt ON pcg.pay_type_id = pt.pay_type_id
                                         AND pt.is_deleted = 0
      WHERE  pt.is_fringeable = 1
      GROUP  BY
        f.idtimecard_day;

      UPDATE #tFringe
      SET    #tFringe.work_start_date = #paid_Amounts.work_start_date,
             #tFringe.pay_amount = #paid_Amounts.pay_amount
      FROM   #tFringe
             JOIN #paid_amounts ON #tfringe.idtimecard_day = #paid_Amounts.idtimecard_day

      UPDATE #tFringe
      SET    group_effective_date = [CapsPay].[fn_get_fringe_effective_date](idfr_fringe_line, work_start_date);

      SELECT aggregate1,
             aggregate2,
             aggregate3,
             aggregate4,
             inv_trans,
             '02-feedtot' AS record_type,
             union_id AS union_number,
             contract AS contract_number,
             contract_type,
             vendor_name AS vendor_name,
             fringe_description AS fee_description,
             rate_type,
             SUM(fringe_quantity) AS wages,
             SUM(fringe_quantity) AS fee_units,
             SUM(fringe_quantity) AS fee_days,
             fringe_rate AS rate,
             CONCAT((CASE
                       WHEN rate_type = 'Per Day' THEN
                         'Gross Days of '
                       WHEN rate_type = 'Per Paycheck' THEN
                         'Gross Paychecks of '
                       WHEN rate_type = 'Per unit' THEN
                         'Gross Hours of '
                       ELSE
                         'Gross Amount of '
                     END), CONVERT(VARCHAR, SUM(fringe_quantity))) AS gross_description,
             CONCAT(CONVERT(VARCHAR, (CASE
                                        WHEN rate_type = 'Percent' THEN
                                          fringe_rate * 100
                                        ELSE
                                          fringe_rate
                                      END)), ' ', (CASE
                                                     WHEN rate_type = 'Amount' THEN
                                                       ''
                                                     WHEN rate_type = 'Percent' THEN
                                                       'Percent'
                                                     WHEN rate_type = 'Per unit' THEN
                                                       'Per Hour'
                                                     WHEN rate_type = 'Per Day' THEN
                                                       'Per Day'
                                                     ELSE
                                                       'Per Paycheck'
                                                   END)) AS rate_description,
             SUM(fringe_amount) AS amount,
             NULL AS sort1,
             eor_employer_number,
             eor_corp_name,
             @SWGV_username AS user_name,
             rate_group,
             group_effective_date
      INTO   #tFringeSum
      FROM   #tFringe
      GROUP  BY
        aggregate1,
        aggregate2,
        aggregate3,
        aggregate4,
        inv_trans,
        union_id,
        contract,
        contract_type,
        vendor_name,
        fringe_description,
        rate_type,
        fringe_rate,
        eor_employer_number,
        eor_corp_name,
        (CASE
           WHEN rate_type = 'Per Day' THEN
             'Gross Days of '
           WHEN rate_type = 'Per Paycheck' THEN
             'Gross Paychecks of '
           WHEN rate_type = 'Per unit' THEN
             'Gross Hours of '
           ELSE
             'Gross Amount of '
         END),
        (CASE
           WHEN rate_type = 'Amount' THEN
             ''
           WHEN rate_type = 'Percent' THEN
             'Percent'
           WHEN rate_type = 'Per unit' THEN
             'Per Hour'
           WHEN rate_type = 'Per Day' THEN
             'Per Day'
           ELSE
             'Per Paycheck'
         END),
        rate_group,
        group_effective_date

      --
      --	working table
      --			
      INSERT INTO #tWorking
                  (aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   idinvoice_group,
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
                   vendor_name,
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
                 e.idinvoice_group,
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
                 d.check_date AS check_date,
                 e.po_number AS po_number,
                 f.vendor_name AS vendor_name,
                 e.employee_number AS employee_number,
                 e.social_security AS ssn,
                 e.employee_name,
                 e.fed_id AS fed_id,
                 e.employee_company AS employee_company,
                 e.occ_code AS performance_type,
                 e.occ_description AS performance_description,
                 --	e.pay_units AS units,
                 (CASE
                    WHEN f.aggregate1 IS NULL THEN
                      e.pay_units_total
                    ELSE
                      e.pay_units
                  END) AS units,
                 dt.days AS days,
                 --	e.pay_amount AS paid,
                 (CASE
                    WHEN f.aggregate1 IS NULL THEN
                      e.pay_amount_total
                    ELSE
                      e.pay_amount
                  END) AS paid,
                 'DUES' AS deduction_code1_label,
                 '401K' AS deduction_code2_label,
                 'IAP' AS deduction_code3_label,
                 d.dues AS deduction_code1_amount,
                 --	f.401k AS deduction_code2_amount,
                 (ISNULL(f.[401k], 0) + ISNULL(d.[401k], 0)) AS deduction_code2_amount,
                 f.iap AS deduction_code3_amount,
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
      FROM       #tEarningsSum e
      /*
      (SELECT
      	aggregate1,
      	aggregate2,
      	aggregate3,
      	aggregate4,	
      	idinvoice_group,
      	ideor_employee,
      --	inv_trans,
      	GROUP_CONCAT(DISTINCT inv_trans SEPARATOR ';') AS inv_trans,
      	sort1,
      	invoice_number,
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
      	project_number,
      	employee_number,
      	social_security,
      	employee_name,
      	fed_id,
      	employee_company,
      	GROUP_CONCAT(DISTINCT occ_code) AS occ_code,
      	GROUP_CONCAT(DISTINCT occ_description) AS occ_description,
      	SUM(pay_units) AS pay_units,
      	SUM(pay_amount) AS pay_amount,
      	SUM(pay_units_total) AS pay_units_total,
      	SUM(pay_amount_total) AS pay_amount_total,	
      	eor_employer_number,	
      	eor_corp_name,
      	signatory_number AS signatory_number,
      	signatory_name AS signatory_name,
      	MIN(work_start_date) AS work_start_date,
      	MAX(work_end_date) AS work_end_date,
      	check_date
      FROM tEarnings
      GROUP BY
      	aggregate1,
      	aggregate2,
      	aggregate3,
      	aggregate4,
      	idinvoice_group,
      	ideor_employee,
      --	inv_trans,
      	sort1,
      	invoice_number,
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
      	project_number,
      	employee_number,
      	social_security,
      	employee_name,
      	fed_id,
      	employee_company,
      -- 	occ_code,
      -- 	occ_description,
      	eor_employer_number,	
      	eor_corp_name,
      	check_date
      ) e
      */
      LEFT JOIN  (SELECT aggregate1,
                         aggregate2,
                         aggregate3,
                         aggregate4,
                         ideor_employee,
                         check_date,
                         SUM(dues) AS dues,
                         SUM([401k]) AS [401k]
                  FROM   #tDeductions
                  GROUP  BY
                   aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   ideor_employee,
                   check_date) d ON d.aggregate1 = e.aggregate1
                                    AND d.aggregate2 = e.aggregate2
                                    AND d.aggregate3 = e.aggregate3
                                    AND d.aggregate4 = e.aggregate4
                                    AND d.ideor_employee = e.ideor_employee
      LEFT JOIN  (SELECT aggregate1,
                         aggregate2,
                         aggregate3,
                         aggregate4,
                         ideor_employee,
                         vendor_name,
                         SUM(CASE
                               WHEN fringe_sub_type LIKE '%iap%' THEN
                                 fringe_amount
                               ELSE
                                 0
                             END) AS iap,
                         SUM(CASE
                               WHEN fringe_type_is_401k = 1 THEN
                                 fringe_amount
                               ELSE
                                 0
                             END) AS [401k]
                  FROM   #tFringe
                  -- WHERE fringe_sub_type LIKE '--iap--'
                  GROUP  BY
                   aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   vendor_name,
                   ideor_employee) f ON f.aggregate1 = e.aggregate1
                                        AND f.aggregate2 = e.aggregate2
                                        AND f.aggregate3 = e.aggregate3
                                        AND f.aggregate4 = e.aggregate4
                                        AND f.ideor_employee = e.ideor_employee
      LEFT JOIN  (SELECT aggregate1,
                         aggregate2,
                         aggregate3,
                         aggregate4,
                         ideor_employee,
                         COUNT(dworkstart) AS days
                  FROM   #tDate
                  GROUP  BY
                   aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   ideor_employee) dt ON dt.aggregate1 = e.aggregate1
                                         AND dt.aggregate2 = e.aggregate2
                                         AND dt.aggregate3 = e.aggregate3
                                         AND dt.aggregate4 = e.aggregate4
                                         AND dt.ideor_employee = e.ideor_employee
      INNER JOIN #tDateConcat ON #tdateconcat.aggregate1 = e.aggregate1
                                 AND #tdateconcat.aggregate2 = e.aggregate2
                                 AND #tdateconcat.aggregate3 = e.aggregate3
                                 AND #tdateconcat.aggregate4 = e.aggregate4
                                 AND #tdateconcat.ideor_employee = e.ideor_employee

      -- 	sort1,
      -- 	po_number,
      -- 	job_type,
      -- 	employee_number,
      -- 	social_security,
      -- 	employee_name,
      -- 	fed_id,
      -- 	employee_company,
      -- 	occ_code,
      -- 	occ_description,
      INSERT INTO #tWorking
                  (aggregate1,
                   aggregate2,
                   aggregate3,
                   aggregate4,
                   idinvoice_group,
                   inv_trans,
                   record_type,
                   job_number,
                   company,
                   job_name,
                   union_number,
                   signatory_number,
                   office,
                   check_date,
                   contract_number,
                   contract_type,
                   vendor_name,
                   fee_description,
                   rate_type,
                   wages,
                   fee_units,
                   fee_days,
                   rate,
                   gross_description,
                   rate_description,
                   amount,
                   sort1,
                   eor_employer_number,
                   eor_corp_name,
                   user_name,
                   group_effective_date)
      SELECT    f.aggregate1,
                f.aggregate2,
                f.aggregate3,
                f.aggregate4,
                e.idinvoice_group,
                f.inv_trans,
                f.record_type,
                e.job_number,
                e.client_name,
                e.project_name AS job_name,
                f.union_number,
                e.signatory_number AS signatory_number,
                e.office_name AS office,
                e.check_date AS check_date,
                f.contract_number,
                f.contract_type,
                f.vendor_name,
                f.fee_description,
                f.rate_type,
                f.wages,
                f.fee_units,
                f.fee_days,
                f.rate,
                f.gross_description,
                f.rate_description,
                f.amount,
                f.sort1,
                f.eor_employer_number,
                f.eor_corp_name,
                f.user_name,
                f.group_effective_date
      FROM
      /*(
      SELECT
      	aggregate1,
      	aggregate2,
      	aggregate3,
      	aggregate4,	
      	inv_trans,
      	'02-feedtot' AS record_type,
      	union_id AS union_number,
      	contract AS contract_number,
      	contract_type,
      	vendor_name AS vendor_name,
      	fringe_description AS fee_description,
      	rate_type,
      	SUM(fringe_quantity) AS wages,
      	SUM(fringe_quantity) AS fee_units,
      	SUM(fringe_quantity) AS fee_days,
      	fringe_rate AS rate,
      	CONCAT(
      		(CASE
      			WHEN rate_type = 'Per Day' THEN 'Gross Days of '
      			WHEN rate_type = 'Per Paycheck' THEN 'Gross Paychecks of '
      			WHEN rate_type = 'Per unit' THEN 'Gross Hours of '
      			ELSE 'Gross Amount of '
      		END),SUM(fringe_quantity)
      		) AS gross_description,
      	CONCAT(
      		(CASE WHEN rate_type = 'Percent' THEN fringe_rate*100 ELSE fringe_rate END),
      		' ',
      		(CASE
      			WHEN rate_type = 'Amount' THEN ''
      			WHEN rate_type = 'Percent' THEN 'Percent'
      			WHEN rate_type = 'Per unit' THEN 'Per Hour'
      			WHEN rate_type = 'Per Day' THEN 'Per Day'
      			ELSE 'Per Paycheck'
      		END)
      		) AS rate_description,
      	SUM(fringe_amount) AS amount,
      	NULL AS sort1,
      	eor_employer_number,	
      	eor_corp_name,
      	@username AS user_name
      FROM tFringe	
      GROUP BY 
      	aggregate1,
      	aggregate2,
      	aggregate3,
      	aggregate4,
      	inv_trans,
      	union_id,
      	contract,
      	contract_type,
      	vendor_name,
      	fringe_description,
      	rate_type,
      	fringe_rate,
      	eor_employer_number,	
      	eor_corp_name,
      	(CASE
      		WHEN rate_type = 'Per Day' THEN 'Gross Days of '
      		WHEN rate_type = 'Per Paycheck' THEN 'Gross Paychecks of '
      		WHEN rate_type = 'Per unit' THEN 'Gross Hours of '
      		ELSE 'Gross Amount of '
      	END),
      		(CASE
      			WHEN rate_type = 'Amount' THEN ''
      			WHEN rate_type = 'Percent' THEN 'Percent'
      			WHEN rate_type = 'Per unit' THEN 'Per Hour'
      			WHEN rate_type = 'Per Day' THEN 'Per Day'
      			ELSE 'Per Paycheck'
      		END)	
      )
      */
      #tFringeSum f
      LEFT JOIN(SELECT aggregate1,
                       aggregate2,
                       aggregate3,
                       aggregate4,
                       idinvoice_group,
                       inv_trans,
                       -- 	sort1,
                       invoice_number,
                       job_number,
                       client_name,
                       -- 	po_number,
                       project_name,
                       -- 	job_type,
                       union_id,
                       union_description,
                       office_name,
                       contract,
                       contract_type,
                       project_number,
                       -- 	employee_number,
                       -- 	social_security,
                       -- 	employee_name,
                       -- 	fed_id,
                       -- 	employee_company,
                       -- 	GROUP_CONCAT(DISTINCT occ_code) AS occ_code,
                       -- 	GROUP_CONCAT(DISTINCT occ_description) AS occ_description,
                       SUM(pay_units) AS pay_units,
                       SUM(pay_amount) AS pay_amount,
                       eor_employer_number,
                       eor_corp_name,
                       signatory_number AS signatory_number,
                       signatory_name AS signatory_name,
                       -- 	MIN(work_start_date) AS work_start_date,
                       -- 	MAX(work_end_date) AS work_end_date,
                       check_date
                FROM   #tEarnings
                GROUP  BY
                 aggregate1,
                 aggregate2,
                 aggregate3,
                 aggregate4,
                 idinvoice_group,
                 inv_trans,
                 invoice_number,
                 job_number,
                 client_name,
                 project_name,
                 union_id,
                 union_description,
                 office_name,
                 contract,
                 contract_type,
                 project_number,
                 eor_employer_number,
                 eor_corp_name,
                 signatory_number,
                 signatory_name,
                 check_date) e ON f.aggregate1 = e.aggregate1
                                  AND f.aggregate2 = e.aggregate2
                                  AND f.aggregate3 = e.aggregate3
                                  AND f.aggregate4 = e.aggregate4
                                  AND f.inv_trans = e.inv_trans

      -- GROUP BY 
      -- 	aggregate1,
      -- 	aggregate2,
      -- 	aggregate3,
      -- 	aggregate4,
      -- 	inv_trans,
      -- 	union_id,
      -- 	contract,
      -- 	contract_type,
      -- 	fringe_description,
      -- 	rate_type,
      -- 	fringe_rate,
      -- 	eor_employer_number,	
      -- 	eor_corp_name
      INSERT INTO #tResult
                  (caggregate,
                   idinvoice_group,
                   cinvtrans,
                   crectype,
                   invoice_number,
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
                   vendor_name,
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
                   cgrossdesc,
                   cratedesc,
                   namount,
                   cdatestr,
                   dworkstart,
                   dworkend,
                   sort1,
                   eor_employer_number,
                   eor_corp_name,
                   user_name,
                   parameters,
                   group_effective_date)
      SELECT aggregate1 AS invi_num,
             idinvoice_group,
             inv_trans,
             record_type,
             aggregate1,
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
             vendor_name,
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
             --	rate,
             (CASE
                WHEN rate_type = 'Percent' THEN
                  rate * 100
                ELSE
                  rate
              END),
             gross_description,
             rate_description,
             amount AS amount,
             datestr,
             work_start_date,
             work_end_date,
             sort1,
             eor_employer_number,
             eor_corp_name,
             user_name,
             @SWGV_paramStr,
             group_effective_date
      FROM   #tWorking
      WHERE  record_type = '02-feedtot'

      -- --------------------------------------------------------------------------------------------------------------------------
      --  ---------------------------------
      --  output table
      --  ---------------------------------
      -- filler: rate group ext   
      IF OBJECT_ID('tempdb..#tResultAgg') IS NOT NULL
        DROP TABLE #tResultAgg

      SELECT #tresult.invoice_number,
             #tresult.ccompany,
             #tresult.cinvtrans,
             #tresult.idinvoice_group,
             #tresult.cjobname,
             #tresult.coffice,
             #tresult.csigno,
             #tresult.cunionno,
             #tresult.cconttype,
             #tresult.ccontno,
             #tresult.vendor_name,
             #tresult.dcheck,
             #tresult.cfeedesc,
             #tresult.cratetype,
             SPACE(200) AS cgrossdesc,
             #tresult.cratedesc,
             #tresult.nrate,
             MAX(nfeedays) AS nfeedays,
             SUM(nfeeunits) AS nfeeunits,
             SUM(#tresult.nwages) AS nwages,
             SUM(#tresult.namount) AS namount,
             #tresult.group_effective_date
      INTO   #tResultAgg
      FROM   #tResult
      GROUP  BY
        #tresult.invoice_number,
        #tresult.ccompany,
        #tresult.cinvtrans,
        #tresult.idinvoice_group,
        #tresult.cjobname,
        #tresult.coffice,
        #tresult.csigno,
        #tresult.cunionno,
        #tresult.cconttype,
        #tresult.ccontno,
        #tresult.vendor_name,
        #tresult.dcheck,
        #tresult.cfeedesc,
        -- #tResult.cgrossdesc,
        #tresult.cratedesc,
        #tresult.cratetype,
        #tresult.nrate,
        #tresult.group_effective_date
      ORDER  BY
        #tresult.invoice_number,
        #tresult.cunionno,
        #tresult.cfeedesc

      UPDATE #tResultAgg
      SET    cgrossdesc = CASE cratetype
                            WHEN 'Per Day' THEN
                              'Gross Days of '
                              + CONVERT(VARCHAR, FORMAT(ROUND(ISNULL(nfeedays, 0), 16, 2), '################.#0', 'en-us'))
                            WHEN 'Per Unit' THEN
                              'Gross Hours of '
                              + CONVERT(VARCHAR, FORMAT(ROUND(ISNULL(nfeeunits, 0), 16, 2), '################.#0', 'en-us'))
                            ELSE
                              'Gross Amount of '
                              + CONVERT(VARCHAR, FORMAT(ROUND(ISNULL(nwages, 0), 16, 2), '################.#0', 'en-us'))
                          END

      INSERT #tExport
             (record_order,
              data_record)
      SELECT TOP(1) 1 AS record_order,
                    [CapsPay].rpad('INV#', 100, ' ')
                    + @SWGV_field_delimiter
                    + [CapsPay].rpad('COMPANY', 100, ' ')
                    + @SWGV_field_delimiter
                    + [CapsPay].rpad('BATCH#', 100, ' ')
                    + @SWGV_field_delimiter
                    + [CapsPay].rpad('INV GRP', 100, ' ')
                    + @SWGV_field_delimiter
                    +
                    --	RPAD('JOB--',10,' '),@field_delimiter,
                    [CapsPay].rpad('JOB NAME', 45, ' ')
                    + @SWGV_field_delimiter
                    + [CapsPay].rpad('OFFICE', 45, ' ')
                    + @SWGV_field_delimiter
                    + [CapsPay].rpad('SIGNATORY', 50, ' ')
                    + @SWGV_field_delimiter
                    + [CapsPay].rpad('UNION#', 20, ' ')
                    + @SWGV_field_delimiter
                    + [CapsPay].rpad('CONTRACT TYPE', 20, ' ')
                    + @SWGV_field_delimiter
                    + [CapsPay].rpad('CT#', 128, ' ')
                    + @SWGV_field_delimiter
                    + [CapsPay].rpad('VENDOR NAME', 100, ' ')
                    + @SWGV_field_delimiter
                    + [CapsPay].rpad('CK DATE', 10, ' ')
                    + @SWGV_field_delimiter
                    + [CapsPay].rpad('FEE TYPE', 50, ' ')
                    + @SWGV_field_delimiter
                    + [CapsPay].rpad('DAYS', 50, ' ')
                    + @SWGV_field_delimiter
                    + [CapsPay].rpad('RATE DESC', 50, ' ')
                    + @SWGV_field_delimiter
                    + [CapsPay].rpad('AMOUNT', 10, ' ')
                    + @SWGV_field_delimiter
                    + [CapsPay].rpad('', 1, ' ')
                    + @SWGV_field_delimiter AS data_record
      FROM   #tResultAgg #tResult

      --	'D ',@field_delimiter,
      -- filler: rate group ext
      INSERT #tExport
             (record_order,
              detail_order,
              data_record)
      SELECT 2 AS record_order,
             (@SWGV_rownum) AS detail_order,
             [CapsPay].rpad(#tResult.invoice_number, 100, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad(#tResult.ccompany, 100, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad(#tResult.cinvtrans, 100, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad(ISNULL(CONVERT(VARCHAR(100), #tResult.idinvoice_group), ''), 100, ' ')
             + @SWGV_field_delimiter
             +
             --	RPAD(IFNULL(tResult.cjobno,''),10,' '),@field_delimiter,
             [CapsPay].rpad(#tResult.cjobname, 45, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad(#tResult.coffice, 45, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad(#tResult.csigno, 50, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad(#tResult.cunionno, 20, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad(#tResult.cconttype, 20, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad(#tResult.ccontno, 128, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad(#tResult.vendor_name, 100, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad(CONVERT(VARCHAR(100), #tResult.dcheck), 10, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad(#tResult.cfeedesc, 50, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad(#tResult.cgrossdesc, 50, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad(#tResult.cratedesc, 50, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad(#tResult.namount, 10, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad('', 5, ' ')
             + @SWGV_field_delimiter
      FROM   #tResultAgg #tResult,
             (SELECT 0 AS SWA_ColAl) r
      ORDER  BY
        #tResult.invoice_number,
        #tResult.cunionno,
        #tResult.cfeedesc,
        #tResult.cconttype,
        #tResult.ccontno

      --  replace any commas with space, then replace any '|' with comma (for CSV)
      SELECT REPLACE((REPLACE(data_record, ',', ' ')), '|', ',') AS data_record
      FROM   #tExport
      ORDER  BY
        id

      --Sorting added as per the insertion into the table
      --record_order ,detail_order
      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #tExport

      IF OBJECT_ID('tempdb..#tEarnings') IS NOT NULL
        DROP TABLE #tEarnings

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

      IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
        DROP TABLE #stt_fringes

      IF OBJECT_ID('tempdb..#stt_deductions') IS NOT NULL
        DROP TABLE #stt_deductions

      IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
        DROP TABLE #stt_earnings

      IF OBJECT_ID('tempdb..#tEarningsSum') IS NOT NULL
        DROP TABLE #tEarningsSum

      IF OBJECT_ID('tempdb..#tEarningsPC') IS NOT NULL
        DROP TABLE #tEarningsPC

      IF OBJECT_ID('tempdb..#tIAP_TCD') IS NOT NULL
        DROP TABLE #tIAP_TCD

      IF OBJECT_ID('tempdb..#tFringeSum') IS NOT NULL
        DROP TABLE #tFringeSum

      IF OBJECT_ID('tempdb..#tResultAgg') IS NOT NULL
        DROP TABLE #tResultAgg

      IF OBJECT_ID('tempdb..#paid_amounts') IS NOT NULL
        DROP TABLE #paid_amounts

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id
  ----------------------------------------------------------------------------------------------------
  END

GO

GRANT EXECUTE ON [CapsPay].[rp_monthly_union_export_summary] TO [db_executor]

GO 
