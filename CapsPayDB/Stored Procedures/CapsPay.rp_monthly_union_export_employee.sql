SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_monthly_union_export_employee]  @P_Office_Id       VARCHAR(50),
                                                         @P_Client_Id             VARCHAR(MAX),
                                                         @P_Project_Id            VARCHAR(MAX),
                                                         @P_Invoice_Group_From    BIGINT,
                                                         @P_Invoice_Group_To      BIGINT,
                                                         @P_Invoice_Num_From      BIGINT,
                                                         @P_Invoice_Num_to        BIGINT,
                                                         @P_Batch_Id_from         BIGINT,
                                                         @P_Batch_Id_to           BIGINT,
                                                         @P_Union_From            VARCHAR(MAX),
                                                         @P_Contract_From         VARCHAR(MAX),
                                                         @P_Work_State_From       VARCHAR(MAX),
                                                         @P_Invoice_Date_From     DATE,
                                                         @P_Invoice_Date_To       DATE,
                                                         @P_Check_Date_From       DATE,
                                                         @P_Check_Date_To         DATE,
                                                         @P_Work_Date_From        DATE,
                                                         @P_Work_Date_To          DATE,
                                                         @P_Transmission_Date     DATE,
                                                         @P_Rpt_Fmt               VARCHAR(50),
                                                         @P_User_Id               INT,
                                                         @P_Eor_Id                TINYINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
/*
exec CapsPay.rp_monthly_union_export_employee 
N'1', -- OFFICE
N'7964,10374,11507', -- customer_id
N'23471,32834,6758', -- project_id
N'111111', -- invoice_group_id first
N'123456', -- invoice_group_id last
N'1000000000', -- invoice_num first
N'1000000099', -- invoice_num last
N'123', -- batch_id first
N'456', -- batch_id last
N'731,734,937', -- union_local_id
N'2356,2167,2009,1931', -- contract_id
N'130,76,1,2,69', -- work_state_id
N'2016-09-01', -- invoice_date first
N'2016-09-03', -- invoice_date last
N'2016-09-04', -- check_date first
N'2016-09-10', -- check_date last
N'2016-08-25', -- work_date first
N'2016-08-31', -- work_date last
N'2016-09-29', -- transmit_date
N'CSV', -- rpt_fmt
N'707', -- sys_security_user_id
N'1' -- eor_id

exec CapsPay.rp_monthly_union_export_employee 
NULL, -- OFFICE
NULL, -- customer_id
NULL, -- project_id
NULL, -- invoice_group_id first
NULL, -- invoice_group_id last
NULL, -- invoice_num first
NULL, -- invoice_num last
NULL, -- batch_id first
NULL, -- batch_id last
NULL, -- union_local_id
NULL, -- contract_id
NULL, -- work_state_id
NULL, -- invoice_date first
NULL, -- invoice_date last
N'2016-09-04', -- check_date first
N'2016-09-10', -- check_date last
NULL, -- work_date first
NULL, -- work_date last
N'2016-09-29', -- transmit_date
N'CSV', -- rpt_fmt
N'707', -- sys_security_user_id
N'1' -- eor_id

exec CapsPay.rp_monthly_union_export_employee 
NULL, -- OFFICE
NULL, -- customer_id
NULL, -- project_id
NULL, -- invoice_group_id first
NULL, -- invoice_group_id last
NULL, -- invoice_num first
NULL, -- invoice_num last
NULL, -- batch_id first
NULL, -- batch_id last
NULL, -- union_local_id
NULL, -- contract_id
NULL, -- work_state_id
NULL, -- invoice_date first
NULL, -- invoice_date last
N'2016-09-08', -- check_date first
N'2016-09-08', -- check_date last
NULL, -- work_date first
NULL, -- work_date last
N'2016-09-29', -- transmit_date
N'CSV', -- rpt_fmt
N'707', -- sys_security_user_id
N'1' -- eor_id






exec CapsPay.rp_monthly_union_export_employee N'1',N'8112,8840,8841,8842,11231',N'27035,34079,42495,12318,44875',N'111111',N'555555',N'1000000000',N'4999999999',N'121212',N'777777',N'731',N'427',N'130,76,1,2,69',N'2013-01-01',N'2017-01-01',N'2014-01-01',N'2016-09-30',N'2015-01-01',N'2016-10-31',N'2016-10-07',N'CSV',N'707',N'1'
exec CapsPay.rp_monthly_union_export_employee NULL,N'8112,8840,8841,8842,11231',N'27035,34079,42495,12318,44875',N'111111',N'555555',N'1000000000',N'4999999999',N'121212',N'777777',N'731',N'427',N'130,76,1,2,69',N'2013-01-01',N'2017-01-01',N'2014-01-01',N'2016-09-30',N'2015-01-01',N'2016-10-31',N'2016-10-07',N'CSV',N'707',N'1'


*/
    
      DECLARE @SWGV_username VARCHAR(8000)
      DECLARE @SWGV_field_delimiter VARCHAR(8000)
      DECLARE @SWGV_pTransmissionDate VARCHAR(8000)
      DECLARE @SWGV_paramStr VARCHAR(8000)
      DECLARE @SWGV_rownum VARCHAR(8000)
	  DECLARE @Sql NVARCHAR(Max);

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

      IF OBJECT_ID('tempdb..#tDate2') IS NOT NULL
        DROP TABLE #tDate2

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


      SET @SWGV_username = (SELECT isnull(CONVERT(VARCHAR, first_Name), '')
                                   + ' ' + isnull(CONVERT(VARCHAR, last_name), '')
                            FROM   CapsPay.sys_security_user
                            WHERE  Security_User_Id = @P_User_Id)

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

      IF @P_Office_Id IS NOT NULL
        SET @SWGV_paramStr = @SWGV_paramStr + 'Office: ' + @P_Office_Id + ';    '

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Client: ' + @P_Client_Id

            --IF @P_Client_Id_To IS NOT NULL
            --   AND @P_Client_Id_To != @P_Client_Id_From
            --  SET @SWGV_paramStr = @SWGV_paramStr + @P_Client_Id_To + ';   '
            --ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END
	  
      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Project: ' + @P_Project_Id

            --IF @P_Project_Id_To IS NOT NULL
            --   AND @P_Project_Id_To != @P_Project_Id_From
            --  SET @SWGV_paramStr = @SWGV_paramStr + @P_Project_Id_To + ';    '
            --ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @P_Invoice_Group_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Invoice Group: '
                                 + CONVERT(VARCHAR(MAX), @P_Invoice_Group_From)

            IF @P_Invoice_Group_To IS NOT NULL
               AND @P_Invoice_Group_To != @P_Invoice_Group_From
              SET @SWGV_paramStr = @SWGV_paramStr + ' to ' + CONVERT(VARCHAR(MAX), @P_Invoice_Group_To)
                                   + ';    '
            ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @P_Invoice_Num_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Invoice Number: '
                                 + CONVERT(VARCHAR(MAX), ISNULL(@P_Invoice_Num_From, ''))

            IF @P_Invoice_Num_to IS NOT NULL
               AND @P_Invoice_Num_to != @P_Invoice_Num_From
              SET @SWGV_paramStr = @SWGV_paramStr + ' to ' + CONVERT(VARCHAR(MAX), ISNULL(@P_Invoice_Num_to, '')) + ';    '
            ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @P_Batch_Id_from IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Batch: ' + CONVERT(VARCHAR(MAX), @P_Batch_Id_from)

            IF @P_Batch_Id_to IS NOT NULL
               AND @P_Batch_Id_to != @P_Batch_Id_from
              SET @SWGV_paramStr = @SWGV_paramStr + ' to ' + CONVERT(VARCHAR(MAX), @P_Batch_Id_to) + ';    '
            ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @P_Union_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Union: ' + CONVERT(VARCHAR(MAX), @P_Union_From)

            --IF @P_Union_To IS NOT NULL
            --   AND @P_Union_To != @P_Union_From
            --  SET @SWGV_paramStr = @SWGV_paramStr + ' to ' + CONVERT(VARCHAR(MAX), @P_Union_To) + ';    '
            --ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END
		
      IF @P_Contract_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'Contract: '
                                 + CONVERT(VARCHAR(MAX), @P_Contract_From)

            --IF @P_Contract_To IS NOT NULL
            --   AND @P_Contract_To != @P_Contract_From
            --  SET @SWGV_paramStr = @SWGV_paramStr + ' to ' + CONVERT(VARCHAR(MAX), @P_Contract_To) + ';    '
            --ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
        END

      IF @P_Work_State_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = @SWGV_paramStr + 'WorkState: '
                                 + @P_Work_State_From

            --IF @P_Work_State_To IS NOT NULL
            --   AND @P_Work_State_To != @P_Work_State_From
            --  SET @SWGV_paramStr = @SWGV_paramStr + ' to ' + @P_Work_State_To
            --                       + ';    '
            --ELSE
              SET @SWGV_paramStr = @SWGV_paramStr + ';    '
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
               AND @P_Check_Date_To != @P_Check_Date_From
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


      ----------------------------------------------------------------------------------------------------
      CREATE TABLE #tExport
        (
           record_order INT NOT NULL,
           detail_order INT,
           data_record  VARCHAR(2000) DEFAULT '' NOT NULL
        )

      IF @P_Eor_Id IS NULL
        BEGIN
            SELECT data_record
            FROM   #tExport

            RETURN
        END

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
           process_center_name         VARCHAR(200),
           office_process_center_name  VARCHAR(45),
           office_addr_line_1          VARCHAR(45),
           office_addr_line_2          VARCHAR(45),
           office_addr_city            VARCHAR(45),
           office_addr_state           VARCHAR(15),
           office_addr_zip             VARCHAR(10),
           office_addr_country         VARCHAR(25),
           office_phone                VARCHAR(20),
           idclient                    BIGINT,
           client_name                 VARCHAR(200),
           idproject                   BIGINT,
           proj_name                   VARCHAR(200),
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
           deduction_short_description VARCHAR(255),
           deduction_class             VARCHAR(50),
           deduction_amount            DECIMAL(18, 2),
           deduction_calculated_on     DECIMAL(18, 2),
           idunionlocal                BIGINT,
           union_id                    VARCHAR(20),
           union_description           VARCHAR(255),
           idcontract                  BIGINT,
           contract_name               VARCHAR(128),
           contract_description        VARCHAR(255),
           contract_type               VARCHAR(50),
           occ_code                    VARCHAR(50),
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
           eor_corp_name               VARCHAR(100),
           idoffice                    BIGINT,
           process_center_name         VARCHAR(200),
           idclient                    BIGINT,
           client_name                 VARCHAR(200),
           idproject                   BIGINT,
           Proj_Name                   VARCHAR(200),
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
           occ_description              VARCHAR(128),
           idpay_type                   BIGINT,
           pay_type                     VARCHAR(20),
           pay_type_description         VARCHAR(255),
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
           eor_corp_name                VARCHAR(100),
           idoffice                     BIGINT,
           idoffice_invoice             BIGINT,
           office_process_center_name   VARCHAR(200),
           office_addr_line_1           VARCHAR(255),
           office_addr_line_2           VARCHAR(255),
           office_addr_city             VARCHAR(255),
           office_addr_state            VARCHAR(255),
           office_addr_zip              VARCHAR(10),
           office_addr_country          VARCHAR(255),
           office_phone                 VARCHAR(20),
           idclient                     BIGINT,
           client_name                  VARCHAR(255),
           idcost_group                 BIGINT,
           idproject                    BIGINT,
           proj_name                    VARCHAR(255),
           job_number                   VARCHAR(20),
           idclient_prod_job_num        BIGINT,
           client_prod_job_num          VARCHAR(200),
           client_prod_job_description  VARCHAR(255),
           idsignatory                  BIGINT,
           signatory_number             VARCHAR(10),
           signatory_name               VARCHAR(100),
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
           aggregate1              VARCHAR(100),
           aggregate2              VARCHAR(100),
           aggregate3              VARCHAR(100),
           aggregate4              VARCHAR(100),
           idinvoice_group         BIGINT,
           inv_trans               VARCHAR(8000),
           sort1                   VARCHAR(100),
           record_type             VARCHAR(20),
           job_number              VARCHAR(50),
           company                 VARCHAR(200),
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
           check_number            INT,
           check_date              DATE,
           po_number               VARCHAR(20),
           vendor_name             VARCHAR(300),
           employee_number         VARCHAR(100),
           ssn                     VARCHAR(11),
           employee_name           VARCHAR(200),
           fed_id                  VARCHAR(11),
           employee_company        VARCHAR(200),
           performance_type        VARCHAR(4000),
           performance_description VARCHAR(4000),
           units                   DECIMAL(16, 4),
           days                    DECIMAL(16, 2),
           paid                    DECIMAL(16, 2),
           deduction_code1_label   VARCHAR(60),
           deduction_code2_label   VARCHAR(60),
           deduction_code3_label   VARCHAR(60),
           deduction_code1_amount  DECIMAL(16, 2),
           deduction_code2_amount  DECIMAL(16, 2),
           deduction_code3_amount  DECIMAL(16, 2),
           fee_description         VARCHAR(255),
           rate_type               VARCHAR(200),
           wages                   DECIMAL(16, 4),
           fee_units               DECIMAL(16, 4),
           fee_days                DECIMAL(16, 4),
           rate                    DECIMAL(18, 6),
           amount                  DECIMAL(16, 2),
           datestr                 VARCHAR(500),
           work_start_date         DATETIME,
           work_end_date           DATETIME,
           eor_employer_number     VARCHAR(100),
           eor_corp_name           VARCHAR(100),
           user_name               VARCHAR(100)
        )

      CREATE TABLE #tResult
        (
           caggregate          VARCHAR(100),
           idInvoice_group     BIGINT,
           cinvtrans           VARCHAR(8000),
           crectype            VARCHAR(25),
           invoice_number      VARCHAR(100),
           cjobno              VARCHAR(50),
           ccompany            VARCHAR(255),
           cjobname            VARCHAR(255),
           cjobprod            VARCHAR(30),
           cunionno            VARCHAR(100),
           cunionname          VARCHAR(255),
           csigno              VARCHAR(20),
           csigname            VARCHAR(255),
           coffice             VARCHAR(100),
           ccontno             VARCHAR(128),
           cconttype           VARCHAR(50),
           check_number        INT,
           dcheck              DATE,
           cpono               VARCHAR(20),
           vendor_name         VARCHAR(300),
           cempno              VARCHAR(100),
           cssn                VARCHAR(11),
           cempname            VARCHAR(255),
           cfedid              VARCHAR(11),
           cempyco             VARCHAR(200),
           cperftype           VARCHAR(4000),
           cperfdesc           VARCHAR(4000),
           nunits              DECIMAL(16, 4),
           ndays               DECIMAL(16, 2),
           npaid               DECIMAL(16, 2),
           cdedcode1           VARCHAR(60),
           cdedcode2           VARCHAR(60),
           cF001col            VARCHAR(60),
           ndedcode1           DECIMAL(16, 2),
           ndedcode2           DECIMAL(16, 2),
           nF001amt            DECIMAL(16, 2),
           cfeedesc            VARCHAR(255),
           cratetype           VARCHAR(200),
           nwages              DECIMAL(16, 4),
           nfeeunits           DECIMAL(16, 4),
           nfeedays            DECIMAL(16, 4),
           nrate               DECIMAL(18, 6),
           namount             DECIMAL(16, 2),
           cdatestr            VARCHAR(500),
           dworkstart          DATETIME,
           dworkend            DATETIME,
           sort1               VARCHAR(100),
           eor_employer_number VARCHAR(100),
           eor_corp_name       VARCHAR(100),
           user_name           VARCHAR(100),
           parameters          VARCHAR(500)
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
           po_number               VARCHAR(50),
           job_number              BIGINT,
           client_name             VARCHAR(255),
           fed_id                  VARCHAR(11),
           employee_company        VARCHAR(255),
           project_name            VARCHAR(255),
           job_type                VARCHAR(255),
           idunionlocal            BIGINT,
           union_id                VARCHAR(50),
           union_description       VARCHAR(255),
           signatory_number        VARCHAR(10),
           signatory_name          VARCHAR(255),
           office_name             VARCHAR(255),
           idcontract              BIGINT,
           contract                VARCHAR(128),
           contract_type           VARCHAR(100),
           work_start_date         DATE,
           work_end_date           DATE,
           check_number            INT,
           check_date              DATE,
           project_number          BIGINT,
           employee_number         VARCHAR(100),
           social_security         VARCHAR(50),
           employee_name           VARCHAR(100),
           occ_code                VARCHAR(50),
           occ_description         VARCHAR(128),
           pay_units               DECIMAL(18, 2),
           rounded_pay_units       DECIMAL(18, 2),
           pay_units_total         DECIMAL(18, 2),
           rounded_pay_units_total DECIMAL(18, 2),
           pay_rate                DECIMAL(16, 4),
           pay_amount              DECIMAL(18, 2),
           pay_amount_total        DECIMAL(18, 2),
           eor_employer_number     VARCHAR(100),
           eor_corp_name           VARCHAR(255)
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
           [401k]               DECIMAL(18, 2)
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
           invoice_number         VARCHAR(50),
           job_number             VARCHAR(100),
           idunionlocal           BIGINT,
           union_id               VARCHAR(100),
           union_description      VARCHAR(255),
           idcontract             BIGINT,
           contract               VARCHAR(128),
           contract_type          VARCHAR(50),
           eor_employer_number    VARCHAR(100),
           eor_corp_name          VARCHAR(100),
           fringe_type            VARCHAR(50),
           fringe_type_is_401k    SMALLINT,
           fringe_sub_type        VARCHAR(100),
           fringe_description     VARCHAR(255),
           fringe_quantity        DECIMAL(18, 2),
           fringe_rate            DECIMAL(18, 6),
           fringe_multiplier_code VARCHAR(50),
           rate_type              VARCHAR(50),
           fringe_amount          DECIMAL(18, 2)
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
      SELECT pr_pay_type_fee_class.pay_type_id,
             MAX(CONVERT(SMALLINT, ISNULL(cf_fee_class.is_pension, 0))) AS is_pension
      FROM   CapsPay.pr_pay_type_fee_class
             INNER JOIN CapsPay.cf_fee_class ON cf_fee_class.Fee_Class_Id = pr_pay_type_fee_class.Fee_Class_Id
      --	AND cf_fee_class.is_pension = 1
      GROUP  BY
        pr_pay_type_fee_class.pay_type_id

      -- CALL rp_stt_earnings( peor, pInvoiceGroup_from, pInvoiceGroup_to, NULL, NULL, pInvoice_from, pInvoice_to, pBatch_from, pBatch_to, NULL, NULL, pOffice, pOffice, NULL, NULL, pClient_from, pClient_to, NULL, NULL, pProject_from, pProject_to, NULL, NULL , pUnion_from, pUnion_to, NULL, NULL, pContract_from, pContract_to);
      -- CALL rp_stt_deductions(peor,pInvoiceGroup_from,pInvoiceGroup_to,NULL,NULL,pInvoice_from,pInvoice_to,pBatch_from,pBatch_to,NULL,NULL,pOffice,pOffice,NULL,NULL,pClient_from,pClient_to,NULL,NULL,pProject_from,pProject_to,NULL,NULL,pUnion_from,pUnion_to,NULL,NULL,pContract_from,pContract_to);
      -- CALL rp_stt_fringes(peor,pInvoiceGroup_from,pInvoiceGroup_to,NULL,NULL,pInvoice_from,pInvoice_to,pBatch_from,pBatch_to,NULL,NULL,pOffice,pOffice,NULL,NULL,pClient_from,pClient_to,NULL,NULL,pProject_from,pProject_to,NULL,NULL,pUnion_from,pUnion_to,NULL,NULL,pContract_from,pContract_to);
	  -- EXECUTE CapsPay.rp_stt_earnings_v2

      EXECUTE CapsPay.rp_stt_earnings_v2
        @P_Eor_Id,
        @P_Invoice_Group_From,
        @P_Invoice_Group_To,
        NULL,
        NULL,
        @P_Invoice_Num_From,
        @P_Invoice_Num_to,
        @P_Batch_Id_from,
        @P_Batch_Id_to,
        @P_Office_Id,
        @P_Office_Id,
		NULL,
		NULL,
        @P_Client_Id,
        @P_Project_Id,
        @P_Union_From,
        @P_Union_From,
        NULL,
        NULL,
        @P_Contract_From,
        @P_Contract_From,
		NULL,
		NULL,
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        @P_Check_Date_From,
        @P_Check_Date_To,
        @P_Work_Date_From,
        @P_Work_Date_To,
        @P_Work_State_From,
        @P_Work_State_From


      EXECUTE CapsPay.rp_stt_deductions_v2
        @P_Eor_Id,
        @P_Invoice_Group_From,
        @P_Invoice_Group_To,
        NULL,
        NULL,
        @P_Invoice_Num_From,
        @P_Invoice_Num_to,
        @P_Batch_Id_from,
        @P_Batch_Id_to,
        @P_Office_Id,
        @P_Office_Id,
        NULL,
        NULL,
        @P_Client_Id,
        @P_Project_Id,
        NULL,
        NULL,
        @P_Union_From,
        @P_Union_From,
        NULL,
        NULL,
        @P_Contract_From,
        @P_Contract_From,
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        @P_Check_Date_From,
        @P_Check_Date_To


      EXECUTE CapsPay.rp_stt_fringes_v2
        @P_Eor_Id,
        @P_Invoice_Group_From,
        @P_Invoice_Group_To,
        NULL,
        NULL,
        @P_Invoice_Num_From,
        @P_Invoice_Num_to,
        @P_Batch_Id_from,
        @P_Batch_Id_to,
        @P_Office_Id,
        @P_Office_Id,
        NULL,
        NULL,
        @P_Client_Id,
        @P_Project_Id,
        @P_Union_From,
        @P_Union_From,
        NULL,
        NULL,
        @P_Contract_From,
        @P_Contract_From,
        NULL,
        NULL,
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
                   check_number,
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
      SELECT isnull(CONVERT(VARCHAR(100), e.invoice_num), '') AS aggregate1,
             isnull(CONVERT(VARCHAR(100), e.union_id), '') AS aggregate2,
             isnull(CONVERT(VARCHAR(100), e.contract_type), '') AS aggregate3,
             isnull(CONVERT(VARCHAR(100), e.contract_name), '') AS aggregate4,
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
             ps_pay_sheet.check_number,
             ps_pay_sheet.pay_date AS check_date,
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
             isnull(e.eor_employee_last_name, '') + ', '
             + isnull(e.eor_employee_first_name, '') + ' '
             + isnull(e.eor_employee_middle_initial, '') AS employee_name,
             e.occ_code,
             e.occ_description,
             CASE
               WHEN isnull(e.is_fringeable, 0) = 1 THEN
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
               WHEN isnull(e.is_fringeable, 0) = 1 THEN
                 e.pay_amount
               ELSE
                 0
             END AS pay_amount,
             e.pay_amount AS pay_amount_total,
             NULL AS eor_employer_number,
             e.eor_corp_name AS eor_corp_name
      FROM   #stt_earnings e
             INNER JOIN CapsPay.ps_pay_sheet ON ps_pay_sheet.pay_sheet_id = e.idpay_sheet
                                        AND ps_pay_sheet.Is_deleted = 0
             --INNER JOIN CapsPay.Tc_Timecard_Gross pcGross ON e.idpay_card_gross = pcGross.Timecard_Gross_Id
             INNER JOIN CapsPay.hg_schedule_occupation hgScheduleOcc ON e.idscheduleoccupation = hgScheduleOcc.Schedule_Occupation_Id
             INNER JOIN CapsPay.hg_schedule hgSchedule ON hgScheduleOcc.Schedule_Id = hgSchedule.Schedule_Id
             INNER JOIN CapsPay.hg_union_contract unCont ON hgSchedule.Union_Contract_Id = unCont.Union_Contract_Id
             LEFT JOIN CapsPay.hg_union_contract_benefit_group unContBenefit ON unCont.Union_Contract_Id = unContBenefit.Union_Contract_Id
                                                                        AND unContBenefit.Is_deleted = 0
             INNER JOIN CapsPay.ax_union_local unLocal ON unCont.Union_local_id = unLocal.Union_Local_Id
             INNER JOIN CapsPay.hg_contract cont ON unCont.Contract_Id = cont.Contract_Id
      WHERE
        (isnull(CONVERT(VARCHAR, @P_Work_State_From), '') = ''
          OR @P_Work_State_From <= e.work_state)
        --AND (isnull(CONVERT(VARCHAR, @P_Work_State_To), '') = ''
        --      OR @P_Work_State_To >= e.work_state)
        AND (isnull(CONVERT(VARCHAR, @P_Invoice_Date_From), '') = ''
              OR @P_Invoice_Date_From <= e.invoice_group_pay_date)
        AND (isnull(CONVERT(VARCHAR, @P_Invoice_Date_To), '') = ''
              OR @P_Invoice_Date_To >= e.invoice_group_pay_date)
        AND (isnull(CONVERT(VARCHAR, @P_Check_Date_From), '') = ''
              OR @P_Check_Date_From <= ps_pay_sheet.pay_date)
        AND (isnull(CONVERT(VARCHAR, @P_Check_Date_To), '') = ''
              OR @P_Check_Date_To >= ps_pay_sheet.pay_date)
        AND (isnull(CONVERT(VARCHAR, @P_Work_Date_From), '') = ''
              OR @P_Work_Date_From <= e.work_start_date)
        AND (isnull(CONVERT(VARCHAR, @P_Work_Date_To), '') = ''
              OR @P_Work_Date_To >= e.work_start_date)
        AND e.is_sent_to_accounting = 1
        AND (e.is_sent_to_accounting = 1
              OR (e.is_checks_printed = 1
                  AND (@P_Invoice_Group_From IS NOT NULL
                        OR @P_Invoice_Num_From IS NOT NULL
                        OR @P_Batch_Id_from IS NOT NULL)))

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
      WHERE  #tFringe.fringe_sub_type LIKE '%iap%'
      GROUP  BY
        idtimecard_day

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
      SELECT isnull(CONVERT(VARCHAR(100), d.invoice_num), '') AS aggregate1,
             isnull(CONVERT(VARCHAR(100), d.union_id), '') AS aggregate2,
             isnull(CONVERT(VARCHAR(100), d.contract_type), '') AS aggregate3,
             isnull(CONVERT(VARCHAR(100), d.contract_name), '') AS aggregate4,
             d.idtimecard_deduction,
             d.idTimecard_header,
             d.idpay_sheet,
             d.idPay_Card,
             d.idBatch,
             d.idInvoice,
             d.idinvoice_group AS idinvoice_group,
             d.ideor_employee AS ideor_employee,
             d.pay_sheet_pay_date AS check_date,
             -- 	(CASE WHEN deduction_type LIKE '--DUES--' THEN deduction_amount ELSE 0 END)  AS dues
             (CASE
                WHEN pr_deduction_class.description = 'Union Dues' THEN
                  d.deduction_amount
                ELSE
                  0
              END) AS dues,
             (CASE
                WHEN pr_deduction_class.description = '401k' OR Pr_Deduction_Class.description = 'NQDC' THEN
                  d.deduction_amount
                ELSE
                  0
              END) AS [401k]
      FROM   #stt_deductions d
             INNER JOIN CapsPay.Pr_Deduction_Type ON pr_deduction_type.Deduction_type_id = d.iddeduction_type
             INNER JOIN CapsPay.Pr_Deduction_Class ON pr_deduction_class.deduction_class_id = pr_deduction_type.deduction_class_id
      -- *D	AND pr_deduction_class.Deleted = 0
      WHERE  (d.is_sent_to_accounting = 1
               OR (d.is_checks_printed = 1
                   AND (@P_Invoice_Group_From IS NOT NULL
                         OR @P_Invoice_Num_From IS NOT NULL
                         OR @P_Batch_Id_from IS NOT NULL)))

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
                   fringe_amount)
      SELECT isnull(CONVERT(VARCHAR(100), f.invoice_num), '') AS aggregate1,
             isnull(CONVERT(VARCHAR(100), f.union_id), '') AS aggregate2,
             isnull(CONVERT(VARCHAR(100), f.contract_type), '') AS aggregate3,
             isnull(CONVERT(VARCHAR(100), f.contract_name), '') AS aggregate4,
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
             f.idContract,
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
             f.fringe_amount AS fringe_amount
      FROM   #stt_fringes f
             INNER JOIN CapsPay.fr_fringe_type ON fr_fringe_type.Fr_Fringe_type_id = f.idfr_fringe_type
             -- *D	AND fr_fringe_type.Deleted = 0
             LEFT JOIN(SELECT fr_fringe_line_detail.fr_fringe_line_id as idfr_fringe_line,
                              STUFF((SELECT DISTINCT
                                            concat(',', ipr_vendor.vendor_name)
                                     FROM   CapsPay.pr_vendor ipr_vendor
                                     WHERE  ipr_vendor.pr_vendor_id = fr_fringe_line_detail.pr_vendor_id
                                     FOR XML PATH('')), 1, 1, '') AS vendor_name
                       --/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT pr_vendor.vendor_name)*/ AS vendor_name
                       FROM   CapsPay.fr_fringe_line_detail
                              INNER JOIN CapsPay.Pr_Vendor ON pr_vendor.pr_vendor_id = fr_fringe_line_detail.pr_vendor_id
                       -- *D			AND pr_vendor.Deleted = 0
                       -- *D			AND fr_fringe_line_detail.Deleted = 0
                       GROUP  BY
                        fr_fringe_line_detail.fr_fringe_line_id,
                        fr_fringe_line_detail.pr_vendor_id) fv ON fv.idfr_fringe_line = f.idfr_fringe_line
             INNER JOIN #tEarningsPC ON #tEarningsPC.idpay_card = f.idpay_card
      WHERE  /* EXISTS
                        (SELECT 1 FROM tEarnings
                        	WHERE tEarnings.idpay_card = f.idPay_card) AND */
        (isnull(fr_fringe_type.is_vacation, 0) = 0
         AND isnull(fr_fringe_type.is_holiday, 0) = 0)
        AND (f.is_sent_to_accounting = 1
              OR (f.is_checks_printed = 1
                  AND (@P_Invoice_Group_From IS NOT NULL
                        OR @P_Invoice_Num_From IS NOT NULL
                        OR @P_Batch_Id_from IS NOT NULL)))

  /* WARNING: THE UPDATE STATEMENT WAS COMMENTED, BECAUSE SYNTAX ERROR OR ACCESS VIOLATION: COLUMN '' FOUND IN MORE THAN ONE TABLE.
  UPDATE TEARNINGS
  INNER JOIN TIAP_TCD
  ON TEARNINGS.IDTIMECARD_DAY = TIAP_TCD.IDTIMECARD_DAY 
  SET ROUNDED_PAY_UNITS = ROUND(PAY_UNITS,1),
  ROUNDED_PAY_UNITS_TOTAL = ROUND(PAY_UNITS_TOTAL,1)*/
      /*WHERE EXISTS
      	(SELECT 1 FROM tFringe
      		WHERE tFringe.idtimecard_day = tEarnings.idtimecard_day
      		AND tFringe.fringe_sub_type LIKE '%iap%')*/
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

      SELECT aggregate1,
             aggregate2,
             aggregate3,
             aggregate4,
             ideor_employee,
             dyear,
             dmonth,
             concat(dmonth, '/', STUFF((SELECT concat(',', dday)
                                        FROM   #tDate i
                                        WHERE  i.aggregate1 = o.aggregate1
                                               AND i.aggregate2 = o.aggregate2
                                               AND i.aggregate3 = o.aggregate3
                                               AND i.aggregate4 = o.aggregate4
                                               AND i.ideor_employee = o.ideor_employee
                                               AND i.dyear = o.dyear
                                               AND i.dmonth = o.dmonth
                                        GROUP  BY
                                         dday
                                        ORDER  BY
                                         dday
                                        FOR XML Path('')), 1, 1, ''), '/', dyear) AS ddays
      --dmonth + '/' + NULL/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT dday ORDER BY dday SEPARATOR ',')*/ + '/' + dyear AS ddays
      INTO   #tDate2
      FROM   #tDate o
      GROUP  BY
        aggregate1,
        aggregate2,
        aggregate3,
        aggregate4,
        ideor_employee,
        dyear,
        dmonth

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
             --NULL/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(ddays ORDER BY dyear, dmonth, ddays SEPARATOR ', ')*/			
             STUFF((SELECT DISTINCT
                           concat(',', i.ddays)
                    FROM   #tDate2 i
                    WHERE  i.aggregate1 = o.aggregate1
                           AND i.aggregate2 = o.aggregate2
                           AND i.aggregate3 = o.aggregate3
                           AND i.aggregate4 = o.aggregate4
                           AND i.ideor_employee = o.ideor_employee
                    FOR XML Path('')), 1, 1, '') AS ddays
      FROM   #tDate2 o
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
             --NULL/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT inv_trans SEPARATOR ';')*/ AS inv_trans,
             STUFF((SELECT DISTINCT
                           concat(',', RTRIM(LTRIM(i.inv_trans)))
                    FROM   #tEarnings i
                    WHERE  i.aggregate1 = o.aggregate1
                           AND i.aggregate2 = o.aggregate2
                           AND i.aggregate3 = o.aggregate3
                           AND i.aggregate4 = o.aggregate4
                           AND i.invoice_number = o.invoice_number
                    FOR XML Path('')), 1, 1, '') AS inv_trans,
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
             --NULL/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT occ_code)*/ AS occ_code,
             STUFF((SELECT DISTINCT
                           concat(',', i.occ_code)
                    FROM   #tEarnings i
                    WHERE  i.aggregate1 = o.aggregate1
                           AND i.aggregate2 = o.aggregate2
                           AND i.aggregate3 = o.aggregate3
                           AND i.aggregate4 = o.aggregate4
                           AND i.idinvoice_group = o.idinvoice_group
                           AND i.ideor_employee = o.ideor_employee
                           AND i.invoice_number = o.invoice_number
                    FOR XML Path('')), 1, 1, '') AS occ_code,
             --NULL/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT occ_description)*/ AS occ_description,
             STUFF((SELECT DISTINCT
                           concat(',', i.occ_description)
                    FROM   #tEarnings i
                    WHERE  i.aggregate1 = o.aggregate1
                           AND i.aggregate2 = o.aggregate2
                           AND i.aggregate3 = o.aggregate3
                           AND i.aggregate4 = o.aggregate4
                           AND i.idinvoice_group = o.idinvoice_group
                           AND i.ideor_employee = o.ideor_employee
                           AND i.invoice_number = o.invoice_number
                    FOR XML Path('')), 1, 1, '') AS occ_description,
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
             check_number,
             check_date
      INTO   #tEarningsSum
      FROM   #tEarnings o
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
        check_number,
        check_date,
        signatory_number,
        signatory_name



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
                   check_number,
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
      SELECT e.aggregate1,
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
             e.check_number,
             e.check_date AS check_date,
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
             -- 	e.pay_amount AS paid,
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
             (isnull(f.[401k], 0) + isnull(d.[401k], 0)) AS deduction_code2_amount,
             f.iap AS deduction_code3_amount,
             NULL AS fee_description,
             NULL AS rate_type,
             NULL AS wages,
             NULL AS fee_units,
             NULL AS fee_days,
             NULL AS rate,
             NULL AS amount,
             #tDateConcat.cdatestr AS datestr,
             e.work_start_date AS work_start_date,
             e.work_end_date AS work_end_date,
             e.eor_employer_number,
             e.eor_corp_name,
             @SWGV_username
      FROM   #tEarningsSum e            
             LEFT JOIN(SELECT aggregate1,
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
             LEFT JOIN(SELECT aggregate1,
                              aggregate2,
                              aggregate3,
                              aggregate4,
                              vendor_name,
                              ideor_employee,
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
                       -- WHERE fringe_sub_type LIKE '--iap2--'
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
             LEFT JOIN(SELECT aggregate1,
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
             INNER JOIN #tDateConcat ON #tDateConcat.aggregate1 = e.aggregate1
                                        AND #tDateConcat.aggregate2 = e.aggregate2
                                        AND #tDateConcat.aggregate3 = e.aggregate3
                                        AND #tDateConcat.aggregate4 = e.aggregate4
                                        AND #tDateConcat.ideor_employee = e.ideor_employee

      INSERT INTO #tResult
                  (caggregate,
                   idInvoice_group,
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
                   check_number,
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
                   cF001col,
                   ndedcode1,
                   ndedcode2,
                   nF001amt,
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
             check_number,
             check_date,
             po_number,
             vendor_name,
             employee_number,
             ssn,
             employee_name,
             fed_id,
             employee_company,
             performance_type,
             REPLACE(performance_description, '&amp;', '&') AS performance_description,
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

      -- --------------------------------------------------------------------------------------------------------------------------
      --  ---------------------------------
      --  output table
      --  ---------------------------------
      -- filler: rate group ext   
      INSERT #tExport
             (record_order,
              data_record)
      SELECT TOP(1) 1 AS record_order,
                    CapsPay.rpad('INV#', 100, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.rpad('COMPANY', 100, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.rpad('BATCH#', 100, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.rpad('INV GRP', 100, ' ')
                    + @SWGV_field_delimiter
                    +
                    --	RPAD('JOB--',10,' '),@field_delimiter,
                    CapsPay.rpad('JOB NAME', 45, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.rpad('OFFICE', 45, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.rpad('SIGNATORY', 50, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.RPad('UNION#', 20, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.RPad('UNION NAME', 50, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.RPad('CONTRACT TYPE', 20, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.RPad('CT#', 128, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.RPad('VENDOR NAME', 100, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.RPad('CK#', 10, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.RPad('CK DATE', 10, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.RPad('SSN', 11, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.RPad('EMP NAME', 92, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.RPad('TITLE', 20, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.RPad('TITLE DESCRPTION', 50, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.RPad('WORK DATES', 100, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.RPad('UNITS', 10, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.RPad('DAYS', 10, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.RPad('WAGES', 10, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.RPad('DUES', 50, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.RPad('401K', 50, ' ')
                    + @SWGV_field_delimiter
                    + CapsPay.RPad('IAP', 50, ' ')
                    + @SWGV_field_delimiter + CapsPay.RPad('', 1, ' ')
                    + @SWGV_field_delimiter AS data_record
      FROM   #tResult

      --	'D ',@field_delimiter,
      -- filler: rate group ext
      INSERT #tExport
             (record_order,
              detail_order,
              data_record)
      SELECT 2 AS record_order,
             (@SWGV_rownum) AS detail_order,
             CapsPay.RPad(isnull(CONVERT(VARCHAR(100), #tResult.invoice_number), ''), 100, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(CONVERT(VARCHAR(255), #tResult.ccompany), ''), 100, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(CONVERT(VARCHAR(4000), #tResult.cinvtrans), ''), 100, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(CONVERT(VARCHAR, #tResult.idinvoice_group), ''), 100, ' ')
             + @SWGV_field_delimiter
             +
             --	RPAD(IFNULL(tResult.cjobno,''),10,' '),@field_delimiter,
             CapsPay.RPad(isnull(CONVERT(VARCHAR(255), #tResult.cjobname), ''), 45, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(CONVERT(VARCHAR(10), #tResult.coffice), ''), 45, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(CONVERT(VARCHAR(10), #tResult.csigno), ''), 50, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(CONVERT(VARCHAR(10), #tResult.cunionno), ''), 20, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(CONVERT(VARCHAR(255), #tResult.cunionname), ''), 50, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(CONVERT(VARCHAR(50), #tResult.cconttype), ''), 20, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(CONVERT(VARCHAR(128), #tResult.ccontno), ''), 128, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(CONVERT(VARCHAR(300), #tResult.vendor_name), ''), 100, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(CONVERT(VARCHAR, #tResult.check_number), ''), 20, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(CONVERT(VARCHAR, #tResult.dcheck), ''), 10, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(CONVERT(VARCHAR, #tResult.cssn), ''), 11, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(CONVERT(VARCHAR(255), #tResult.cempname), ''), 92, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(CONVERT(VARCHAR(4000), #tResult.cperftype), ''), 20, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(CONVERT(VARCHAR(4000), #tResult.cperfdesc), ''), 50, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(CONVERT(VARCHAR(500), #tResult.cdatestr), ''), 100, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(CONVERT(VARCHAR, CAST(#tResult.nunits AS CHAR)), ''), 10, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(CONVERT(VARCHAR, CAST(#tResult.ndays AS CHAR)), ''), 10, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(CONVERT(VARCHAR, CAST(#tResult.npaid AS CHAR)), ''), 10, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(#tResult.ndedcode1, '0'), 50, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(#tResult.ndedcode2, '0'), 50, ' ')
             + @SWGV_field_delimiter
             + CapsPay.RPad(isnull(#tResult.nF001amt, '0'), 50, ' ')
             + @SWGV_field_delimiter + CapsPay.RPad('', 5, ' ')
             + @SWGV_field_delimiter
      FROM   #tResult,
             (SELECT 0 AS SWA_ColAl) r
      ORDER  BY
        #tResult.invoice_number,
        #tResult.cunionno,
        #tResult.cssn,
        #tResult.cconttype,
        #tResult.ccontno

      --  replace any commas with space, then replace any '|' with comma (for CSV)
      SELECT REPLACE((REPLACE(data_record, ',', ' ')), '|', ',') AS data_record
      --	data_record
      FROM   #tExport
      ORDER  BY
        record_order,
        detail_order

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables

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

      IF OBJECT_ID('tempdb..#tDate2') IS NOT NULL
        DROP TABLE #tDate2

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

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

  ----------------------------------------------------------------------------------------------------
  END 
GO
GRANT EXECUTE ON  [CapsPay].[rp_monthly_union_export_employee] TO [db_executor]
GO
