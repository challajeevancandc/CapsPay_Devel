SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_union_report_dga_new](@P_Office_Id             VARCHAR(50),
                                                @P_Client_Id             VARCHAR(MAX),
                                                @P_Project_Id            VARCHAR(MAX),
                                                @P_Invoice_Group_Id_From INT,
                                                @P_Invoice_Group_Id_To   INT,
                                                @P_Invoice_Id_From       BIGINT,
                                                @P_Invoice_Id_To         BIGINT,
                                                @P_Batch_Id_From         VARCHAR(50),
                                                @P_Batch_Id_To           VARCHAR(50),
                                                @P_Union_Id              VARCHAR(MAX),
                                                @P_Contract_Id           VARCHAR(MAX),
                                                @P_Invoice_Date_From     DATE,
                                                @P_Invoice_Date_To       DATE,
                                                @P_Check_Date_From       DATE,
                                                @P_Check_Date_To         DATE,
                                                @P_Liquidated_damages    VARCHAR(50),
                                                @P_Deposit_Check_Number  VARCHAR(50),
                                                @P_Prepared_By           VARCHAR(50),
                                                @P_Sort_By               VARCHAR(50),
                                                @P_Aggregate_By          VARCHAR(50),
                                                @P_Print_Params          VARCHAR(1),
                                                @P_Eor_Id                TINYINT,
                                                @P_User_Id               INT)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @vMinWorkStartDate DATE;
      DECLARE @vMaxWorkEndDate DATE;
      DECLARE @SWGV_paramStr VARCHAR(8000) -- VARBINARY(8000)
      DECLARE @SWGV_username VARCHAR(8000) -- VARBINARY(8000)
      DECLARE @SWGV_reportTitle VARCHAR(8000) -- VARBINARY(8000)
      DECLARE @SWGV_DGAname VARCHAR(8000) -- VARBINARY(8000)
      DECLARE @SWGV_DGAaddress VARCHAR(8000) -- VARBINARY(8000)
      DECLARE @Sql NVARCHAR(MAX);

      --Handling empty string and zeoroes
      IF @P_Office_Id = ''
        SET @P_Office_Id = NULL;

      IF @P_Client_Id = ''
        SET @P_Client_Id = NULL;

      IF @P_Project_Id = ''
        SET @P_Project_Id = NULL;

      IF @P_Invoice_Group_Id_From = ''
        SET @P_Invoice_Group_Id_From = NULL;

      IF @P_Invoice_Group_Id_To = ''
        SET @P_Invoice_Group_Id_To = NULL;

      IF @P_Invoice_Id_From = ''
        SET @P_Invoice_Id_From = NULL;

      IF @P_Invoice_Id_To = ''
        SET @P_Invoice_Id_To = NULL;

      IF @P_Batch_Id_From = ''
        SET @P_Batch_Id_From = NULL;

      IF @P_Batch_Id_To = ''
        SET @P_Batch_Id_To = NULL;

      IF @P_Union_Id = ''
        SET @P_Union_Id = NULL;

      IF @P_Contract_Id = ''
        SET @P_Contract_Id = NULL;

      IF @P_Invoice_Date_From = ''
        SET @P_Invoice_Date_From = NULL;

      IF @P_Invoice_Date_To = ''
        SET @P_Invoice_Date_To = NULL;

      IF @P_Check_Date_From = ''
        SET @P_Check_Date_From = NULL;

      IF @P_Check_Date_To = ''
        SET @P_Check_Date_To = NULL;

      IF @P_Liquidated_damages = ''
        SET @P_Liquidated_damages = NULL;

      IF @P_Deposit_Check_Number = ''
        SET @P_Deposit_Check_Number = NULL;

      --Handling empty to parameter
      IF @P_Invoice_Group_Id_To IS NULL
        SET @P_Invoice_Group_Id_To=@P_Invoice_Group_Id_From

      IF @P_Invoice_Id_To IS NULL
        SET @P_Invoice_Id_To=@P_Invoice_Id_From

      IF @P_Batch_Id_To IS NULL
        SET @P_Batch_Id_To=@P_Batch_Id_From

      SET @SWGV_username = (SELECT CONCAT(ISNULL(first_name, ''), ' ', ISNULL(last_name, ''))
                            FROM   [CapsPay].Sys_Security_User
                            WHERE  security_user_id = @P_User_Id);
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

      CREATE TABLE #tmp_union_local_id
        (
           union_local_id INT
        )

      SET @Sql='INSERT INTO #tmp_union_local_id Select '
               + REPLACE(@P_Union_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_contract_id
        (
           contract_id INT
        )

      SET @Sql='INSERT INTO #tmp_contract_id Select '
               + REPLACE(@P_Contract_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      ----------------------------------------------------------------------------------------------------
      SET @SWGV_paramStr = '';

      IF @P_Office_Id IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Office: ', @P_Office_Id, ';    ');
        END;

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Client: ', @P_Client_Id);
        END;

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Project: ', @P_Project_Id);
        END;

      IF @P_Invoice_Group_Id_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Invoice Group: ', @P_Invoice_Group_Id_From);

            IF @P_Invoice_Group_Id_To IS NOT NULL
               AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
              BEGIN
                  SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ' to ', @P_Invoice_Group_Id_To, ';    ');
              END
            ELSE
              BEGIN
                  SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ';    ');
              END;
        END

      IF @P_Invoice_Id_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Invoice Number: ', @P_Invoice_Id_From);

            IF @P_Invoice_Id_To IS NOT NULL
               AND @P_Invoice_Id_To != @P_Invoice_Id_From
              BEGIN
                  SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ' to ', @P_Invoice_Id_To, ';    ');
              END
            ELSE
              BEGIN
                  SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ';    ');
              END;
        END;

      IF @P_Batch_Id_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Batch: ', @P_Batch_Id_From);

            IF @P_Batch_Id_To IS NOT NULL
               AND @P_Batch_Id_To != @P_Batch_Id_From
              BEGIN
                  SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ' to ', @P_Batch_Id_To, ';    ');
              END
            ELSE
              BEGIN
                  SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ';    ');
              END;
        END;

      IF @P_Union_Id IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Union: ', @P_Union_Id);
        END;

      IF @P_Contract_Id IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Contract: ', @P_Contract_Id);
        END;

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Invoice Date: ', CONVERT(VARCHAR(50), @P_Invoice_Date_From, 101));

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              BEGIN
                  SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ' to ', CONVERT(VARCHAR(50), @P_Invoice_Date_To, 101), ';    ');
              END
            ELSE
              BEGIN
                  SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ';    ');
              END;
        END;

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Check Date: ', CONVERT(VARCHAR(50), @P_Check_Date_From, 101));

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              BEGIN
                  SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ' to ', CONVERT(VARCHAR(50), @P_Check_Date_To, 101), ';    ');
              END
            ELSE
              BEGIN
                  SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ';    ');
              END;
        END;

      IF @P_Sort_By IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Sort By: ', @P_Sort_By, ';    ');
        END;

      IF @P_Aggregate_By IS NOT NULL
        BEGIN
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Aggregate By: ', @P_Aggregate_By, ';    ');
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
        ON #stt_earnings(idpay_card);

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
           f001col                 VARCHAR(50),
           f005col                 VARCHAR(50),
           f010col                 VARCHAR(50),
           f015col                 VARCHAR(50),
           employer_pension_amount DECIMAL(16, 2),
           f005amt                 DECIMAL(16, 2),
           f005rate                DECIMAL(16, 4),
           employer_health_amount  DECIMAL(16, 2),
           f015amt                 DECIMAL(16, 2),
           eor_employer_number     VARCHAR(50),
           eor_corp_name           VARCHAR(50),
           user_name               VARCHAR(50),
           ciaf_ded_amount         DECIMAL(16, 2)
        );

      CREATE TABLE #tResult
        (
           ntraining           DECIMAL(16, 2),
           nadmin              DECIMAL(16, 2),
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
           cf001col            VARCHAR(50),
           cf005col            VARCHAR(50),
           cf010col            VARCHAR(50),
           cf015col            VARCHAR(50),
           nf001amt            DECIMAL(16, 2),
           nf005amt            DECIMAL(16, 2),
           nf005rate           DECIMAL(16, 4),
           nf010amt            DECIMAL(16, 2),
           nf015amt            DECIMAL(16, 2),
           eor_employer_number VARCHAR(50),
           eor_corp_name       VARCHAR(50),
           user_name           VARCHAR(50),
           parameters          VARCHAR(8000),
           liquidateddamages   VARCHAR(50),
           depositchecknumber  VARCHAR(50),
           reporttitle         VARCHAR(150),
           dganame             VARCHAR(150),
           dgaaddress          VARCHAR(150),
           preparedby          VARCHAR(50),
           ciaf_ded_amount     DECIMAL(16, 2)
        );

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF @P_Eor_Id IS NULL
        BEGIN
            SELECT ntraining,
                   nadmin,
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
                   cf001col,
                   cf005col,
                   cf010col,
                   cf015col,
                   nf001amt,
                   nf005amt,
                   nf005rate,
                   nf010amt,
                   nf015amt,
                   eor_employer_number,
                   eor_corp_name,
                   user_name,
                   parameters,
                   liquidateddamages,
                   depositchecknumber,
                   reporttitle,
                   dganame,
                   dgaaddress,
                   preparedby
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
           training_amount         DECIMAL(16, 2),
           ciaf_ded_amount         DECIMAL(16, 2)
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

---------------------rp_stt_earnings_v2 start-----------------------------------------------------
      
DECLARE  
		 @P_Invoice_Number_From      BIGINT=@P_Invoice_Id_From,
		 @P_Invoice_Number_To        BIGINT=@P_Invoice_Id_To,
		 @P_Office_Id_From           INT=@P_Office_Id,
		 @P_Office_Id_To             INT=@P_Office_Id,
		 @P_Process_Center_Name_From VARCHAR(45)=null,
		 @P_Process_Center_Name_To   VARCHAR(45)=null,
		 @P_Union_Local_Id_From      VARCHAR(MAX)=@P_Union_Id,
		 @P_Union_Local_Id_To        VARCHAR(MAX)=@P_Union_Id,
		 @P_Union_Id_From            VARCHAR(MAX)=null,
		 @P_Union_Id_To              VARCHAR(MAX)=null,
		 @P_Contract_Id_From         VARCHAR(MAX)=@P_Contract_Id,
		 @P_Contract_Id_To           VARCHAR(MAX)=@P_Contract_Id,
		 @P_Contract_Name_From       VARCHAR(MAX)=null,
		 @P_Contract_Name_To         VARCHAR(MAX)=null,
		 @P_Work_Start_Date_From     DATE=null,
		 @P_Work_Start_Date_To       DATE=null,
		 @P_Work_State_From          VARCHAR(MAX)=null,
		 @P_Work_State_To            VARCHAR(MAX)=NULL,
		 @P_Is_Gtn_Process           BIT


          IF @P_Is_Gtn_Process IS NULL
            SET @P_Is_Gtn_Process = 0


	  IF OBJECT_ID('tempdb..#tmp_client_id1') IS NOT NULL
        DROP TABLE #tmp_client_id1;

      IF OBJECT_ID('tempdb..#tmp_project_id1') IS NOT NULL
        DROP TABLE #tmp_project_id1;

          CREATE TABLE #tmp_client_id1
            (
               client_id INT
            )

          SET @Sql='INSERT INTO #tmp_client_id1 Select '
                   + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql

          CREATE TABLE #tmp_project_id1
            (
               project_id INT
            )

          SET @Sql='INSERT INTO #tmp_project_id1 Select '
                   + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql

          IF OBJECT_ID('tempdb..#tmp_work_state_id') IS NULL
            BEGIN
                IF @P_Work_State_from IS NOT NULL
                  SET @P_Work_State_from = ''''
                                           + REPLACE(@P_Work_State_from, ',', ''',''')
                                           + ''''

                CREATE TABLE #tmp_work_state_id
                  (
                     work_state_id VARCHAR(5)
                  )

                SET @Sql='INSERT INTO #tmp_work_state_id Select '
                         + REPLACE(@P_Work_State_from, ',', ' UNION ALL Select ')

                EXEC sp_executesql
                  @Sql
            END

          IF OBJECT_ID('tempdb..#tmp_union_local_id1') IS NULL
            BEGIN
                CREATE TABLE #tmp_union_local_id1
                  (
                     union_local_id INT
                  )

                SET @Sql='INSERT INTO #tmp_union_local_id1 Select '
                         + REPLACE(@P_Union_Id_From, ',', ' UNION ALL Select ')

                EXEC sp_executesql
                  @Sql
            END

          IF OBJECT_ID('tempdb..#tmp_contract_id1') IS NULL
            BEGIN
                CREATE TABLE #tmp_contract_id1
                  (
                     contract_id INT
                  )

                SET @Sql='INSERT INTO #tmp_contract_id1 Select '
                         + REPLACE(@P_Contract_Id_from, ',', ' UNION ALL Select ')

                EXEC sp_executesql
                  @Sql
            END

          IF @P_Invoice_Group_Id_To IS NULL
            SET @P_Invoice_Group_Id_To = @P_Invoice_Group_Id_From;

          IF @P_Invoice_Number_To IS NULL
            SET @P_Invoice_Number_To = @P_Invoice_Number_From;

          IF @P_Batch_Id_To IS NULL
            SET @P_Batch_Id_To = @P_Batch_Id_From;

          ----------------
          --Gross Amounts
          ----------------
          IF @P_Is_Gtn_Process = 0
            INSERT INTO #stt_earnings
                        (idpay_card_gross,
                         idpay_card,
                         is_negative_adjustment,
                         idbatch,
                         idinvoice,
                         batch_type,
                         invoice_num,
                         invoice_date,
                         idinvoice_group,
                         idtimecard_header,
                         idtimecard_day,
                         idpay_sheet,
                         pay_sheet_pay_date,
                         tk1_val,
                         tk2_val,
                         tk3_val,
                         tk4_val,
                         tk5_val,
                         tk6_val,
                         tk7_val,
                         tk8_val,
                         tk9_val,
                         tk10_val,
                         pay_multiplier,
                         calc_rate,
                         hourly_scale_rate,
                         pay_units,
                         pay_amount,
                         regular_hours,
                         regular_earnings,
                         overtime_hours,
                         overtime_earnings,
                         vacation_hours,
                         vacation_earnings,
                         holiday_hours,
                         holiday_earnings,
                         pension_hours,
                         invoice_group_pay_date,
                         work_start_date,
                         work_end_date,
                         work_state,
                         idscheduleoccupation,
                         occ_code,
                         occ_description,
                         idpay_type,
                         pay_type,
                         pay_type_description,
                         pay_type_scale,
                         pay_type_is_taxable,
                         pay_type_is_fringeable,
                         pay_type_is_regular_pay,
                         pay_type_is_overtime_pay,
                         pay_type_is_vacation,
                         pay_type_is_holiday,
                         pay_type_is_expense,
                         pay_type_is_session,
                         idunionlocal,
                         union_id,
                         union_description,
                         idcontract,
                         contract_name,
                         contract_description,
                         contract_type,
                         idproject_employee,
                         ideor_employee,
                         eor_employee_last_name,
                         eor_employee_first_name,
                         eor_employee_middle_initial,
                         eor_employee_ssn,
                         eor_loan_out_corp_name,
                         eor_loan_out_corp_fed_id,
                         am_employee_num,
                         pay_card_is_corp,
                         ideor,
                         eor_corp_code,
                         eor_corp_name,
                         idoffice,
                         idoffice_invoice,
                         office_process_center_name,
                         office_addr_line_1,
                         office_addr_line_2,
                         office_addr_city,
                         office_addr_state,
                         office_addr_zip,
                         office_addr_country,
                         office_phone,
                         idclient,
                         client_name,
                         idcost_group,
                         idproject,
                         proj_name,
                         job_number,
                         idclient_prod_job_num,
                         client_prod_job_num,
                         client_prod_job_description,
                         idsignatory,
                         signatory_number,
                         signatory_name,
                         is_fringeable,
                         is_checks_printed,
                         is_sent_to_accounting,
                         invoice_group_finalized_date)
            SELECT     gross.timecard_gross_id AS idpay_card_gross,
                       tcHed.timecard_header_id AS idpay_card,
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,
                       batch.batch_id AS idbatch,
                       inv.invoice_id AS idinvoice,
                       batch.batch_type,
                       inv.invoice_num,
                       inv_grp.pay_date AS invoice_date,
                       inv_grp.invoice_group_id AS idinvoice_group,
                       tcHed.timecard_header_id AS idtimecard_header,
                       gross.timecard_day_id AS idtimecard_day,
                       tcHed.pay_sheet_id AS idpay_sheet,
                       sheet.pay_date AS pay_sheet_pay_date,
                       gross.tk1_val,
                       gross.tk2_val,
                       gross.tk3_val,
                       gross.tk4_val,
                       gross.tk5_val,
                       gross.tk6_val,
                       gross.tk7_val,
                       gross.tk8_val,
                       gross.tk9_val,
                       gross.tk10_val,
                       gross.g_mult AS multiplier,
                       gross.g_calc_pay_rate AS calc_rate,
                       gross.hourly_scale_rate,
                       gross.g_hours AS pay_units,
                       gross.g_gross AS pay_amount,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS regular_hours,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS regular_earnings,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS overtime_hours,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS overtime_earnings,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS vacation_hours,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS vacation_earnings,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS holiday_hours,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS holiday_earnings,
                       (CASE
                          WHEN payType.is_fringeable = 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS pension_hours,
                       inv_grp.pay_date AS invoice_group_pay_date,
                       gross.work_start_date,
                       gross.work_end_date,
                       gross.work_state,
                       em_occ.schedule_occupation_id AS idschedule_occupation,
                       occ.occ_code,
                       occ.description AS occ_description,
                       gross.pay_type_id AS idpay_type,
                       payType.pay_type,
                       payType.description AS pay_type_description,
                       payType.scale AS pay_type_scale,
                       payType.is_taxable AS pay_type_is_taxable,
                       payType.is_fringeable AS pay_type_is_fringeable,
                       payType.is_regular_pay AS pay_type_is_regular_pay,
                       payType.is_overtime_pay AS pay_type_is_overtime_pay,
                       payType.is_vacation AS pay_type_is_vacation,
                       payType.is_holiday AS pay_type_is_holiday,
                       payType.is_expense AS pay_type_is_expense,
                       payType.is_other_pay AS pay_type_is_session,
                       tcHed.union_local_id AS idUnionlocal,
                       unLoc.union_id,
                       unLoc.description AS union_description,
                       tcHed.contract_id AS idContract,
                       cont.contract_name,
                       cont.description AS contract_description,
                       contType.contract_type,
                       gross.project_employee_id AS idProject_employee,
                       tcHed.eor_employee_id AS ideor_employee,
                       mast.last_name AS eor_employee_last_name,
                       mast.first_name AS eor_employee_first_name,
                       mast.middle_initial AS eor_employee_middle_initial,
                       mast.ssn AS eor_employee_ssn,
                       loan.corp_name AS eor_loan_out_corp_name,
                       loan.fed_id AS eor_loan_out_corp_fed_id,
                       mast.ssn AS am_employee_num,
                       (CASE
                          WHEN eor_emp.employee_type_id = 2 THEN
                            1
                          ELSE
                            0
                        END) AS pay_card_is_corp,
                       inv_grp.eor_id AS ideor,
                       eor.corp_code AS eor_corp_code,
                       eor.corp_name AS eor_corp_name,
                       inv_grp.office_id AS idOffice,
                       inv_grp.invoice_office_id idOffice_Invoice,
                       office.process_center_name AS office_process_center_name,
                       office.addr_line_1 AS office_addr_line_1,
                       office.addr_line_2 AS office_addr_line_2,
                       office.addr_city AS office_addr_city,
                       office.addr_state AS office_addr_state,
                       office.addr_zip AS office_addr_zip,
                       office.addr_country AS office_addr_country,
                       office.phone AS office_phone,
                       inv_grp.client_id AS idClient,
                       cli.client_name,
                       ISNULL(proj.cost_group_id, cli.cost_group_id) AS idcost_group,
                       inv_grp.project_id AS idProject,
                       proj.proj_name,
                       proj.job_number,
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,
                       cliProd.prod_job_num AS client_prod_job_num,
                       cliProd.description AS client_prod_job_description,
                       sig.signatory_id AS idsignatory,
                       sig.signatory_number,
                       sig.signatory_name,
                       payType.is_fringeable,
                       inv_grp.is_checks_printed,
                       inv_grp.is_sent_to_accounting,
                       inv_grp.finalized_date
            FROM       Capspay.Tc_Timecard_Header tcHed
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id
                                                 AND tcHed.is_deleted = 0
                                                 AND batch.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                           AND inv_grp.is_deleted = 0
                                                           AND (@P_Invoice_Date_From IS NULL
                                                                 OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                                                     AND inv_grp.pay_date <= @P_Invoice_Date_To))
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                     AND sheet.is_deleted = 0
            INNER JOIN Capspay.Tc_Timecard_Gross gross ON tcHed.timecard_header_id = gross.timecard_header_id
                                                          AND gross.is_deleted = 0
            INNER JOIN Capspay.Pr_Pay_Type payType ON gross.pay_type_id = payType.pay_type_id
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id
            LEFT JOIN  Capspay.Hg_Contract cont ON ISNULL(gross.contract_id, tcHed.contract_id) = cont.contract_id
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
            LEFT JOIN  Capspay.Em_Occupation em_occ ON ISNULL(gross.occupation_id, tcHed.occupation_id) = em_occ.occupation_id
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON
						COALESCE(gross.client_prod_job_num_id, batch.client_prod_job_num_id, Proj.client_prod_job_num_id)= cliprod.client_prod_job_num_id
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                                   AND inv_grp.eor_id = sig.eor_id
                                                   AND sig.is_deleted = 0
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id
            WHERE      tched.is_deleted = 0
                       AND (Eor.eor_id = @P_Eor_Id)
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                                 AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                       AND (@P_Invoice_Id_From IS NULL
                             OR (Inv.invoice_id >= @P_Invoice_Id_From
                                 AND Inv.invoice_id <= @P_Invoice_Id_To))
                       AND (@P_Invoice_Number_From IS NULL
                             OR (Inv.invoice_num >= @P_Invoice_Number_From
                                 AND Inv.invoice_num <= @P_Invoice_Number_To))
                       AND (@P_Batch_Id_From IS NULL
                             OR (batch.batch_id >= @P_Batch_Id_From
                                 AND batch.batch_id <= @P_Batch_Id_To))
                       AND (@P_Invoice_Date_From IS NULL
                             OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                 AND inv_grp.pay_date <= @P_Invoice_Date_To))
                       AND (@P_Office_Id_From IS NULL
                             OR (inv_grp.invoice_office_id >= @P_Office_Id_From
                                 AND inv_grp.invoice_office_id <= @P_Office_Id_To))
                       AND (@P_Process_Center_Name_From IS NULL
                             OR (office.process_center_name >= @P_Process_Center_Name_From
                                 AND office.process_center_name <= @P_Process_Center_Name_To))
                       AND (@P_Client_Id IS NULL
                             OR (cli.client_id IN (SELECT *
                                                   FROM   #tmp_client_id1)))
                       AND (@P_Project_Id IS NULL
                             OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id1)))
                       AND (@P_Union_Local_Id_From IS NULL
                             OR (unLoc.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id1)))
                       AND (@P_Union_Id_From IS NULL
                             OR (unLoc.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id1)))
                       AND (@P_Contract_Id_From IS NULL
                             OR (tcHed.contract_id IN (SELECT contract_id
                                                       FROM   #tmp_contract_id1)))
                       AND (@P_Contract_Name_From IS NULL
                             OR (Cont.contract_name >= @P_Contract_Name_From
                                 AND Cont.contract_name <= @P_Contract_Name_To))
                       AND (@P_Check_Date_From IS NULL
                             OR (sheet.pay_date >= @P_Check_Date_From
                                 AND sheet.pay_date <= @P_Check_Date_To))
                       AND (@P_Work_Start_Date_From IS NULL
                             OR (gross.work_start_date >= @P_Work_Start_Date_From
                                 AND gross.work_start_date <= @P_Work_Start_Date_To))
                       AND (@P_Work_State_From IS NULL
                             OR (gross.work_state IN (SELECT work_state_id
                                                      FROM   #tmp_work_state_id)))
                       AND (inv_grp.is_sent_to_accounting = 1
                             OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                  AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                  OR (@P_Invoice_Number_From IS NOT NULL
                                      AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                  OR (@P_Batch_Id_From IS NOT NULL
                                      AND @P_Batch_Id_From = @P_Batch_Id_To)))
            UNION ALL
            SELECT     expense.timecard_expense_id AS idpay_card_gross,
                       tcHed.timecard_header_id AS idpay_card,
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,
                       batch.batch_id AS idbatch,
                       inv.invoice_id AS idinvoice,
                       batch.batch_type,
                       inv.invoice_num,
                       inv_grp.pay_date AS invoice_date,
                       inv_grp.invoice_group_id AS idinvoice_group,
                       tcHed.timecard_header_id AS idtimecard_header,
                       '' AS idtimecard_day,
                       tcHed.pay_sheet_id AS idpay_sheet,
                       sheet.pay_date AS pay_sheet_pay_date,
                       expense.tk1_val,
                       expense.tk2_val,
                       expense.tk3_val,
                       expense.tk4_val,
                       expense.tk5_val,
                       expense.tk6_val,
                       expense.tk7_val,
                       expense.tk8_val,
                       expense.tk9_val,
                       expense.tk10_val,
                       '100' AS multiplier,
                       expense.expense_rate AS calc_rate,
                       expense.expense_rate AS Hourly_Scale_Rate,
                       1.00 AS pay_units,
                       Expense.expense_amount AS pay_amount,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS regular_hours,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS regular_earnings,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS overtime_hours,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS overtime_earnings,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            1
                          ELSE
                            0
                        END) AS vacation_hours,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS vacation_earnings,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            1
                          ELSE
                            0
                        END) AS holiday_hours,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS holiday_earnings,
                       (CASE
                          WHEN payType.is_fringeable = 1 THEN
                            1
                          ELSE
                            0
                        END) AS pension_hours,
                       inv_grp.pay_date AS invoice_group_pay_date,
                       expense.expense_date AS Work_Start_Date,
                       expense.expense_date AS Work_End_Date,
                       Loc.loc_state AS Work_State,
                       em_occ.schedule_occupation_id AS idschedule_occupation,
                       occ.occ_code,
                       occ.description AS occ_description,
                       expense.pay_type_id AS idpay_type,
                       payType.pay_type,
                       payType.description AS pay_type_description,
                       payType.scale AS pay_type_scale,
                       payType.is_taxable AS pay_type_is_taxable,
                       payType.is_fringeable AS pay_type_is_fringeable,
                       payType.is_regular_pay AS pay_type_is_regular_pay,
                       payType.is_overtime_pay AS pay_type_is_overtime_pay,
                       payType.is_vacation AS pay_type_is_vacation,
                       payType.is_holiday AS pay_type_is_holiday,
                       payType.is_expense AS pay_type_is_expense,
                       payType.is_other_pay AS pay_type_is_session,
                       tcHed.union_local_id AS idUnionlocal,
                       unLoc.union_id,
                       unLoc.description AS union_description,
                       tcHed.contract_id AS idContract,
                       cont.contract_name,
                       cont.description AS contract_description,
                       contType.contract_type,
                       tcHed.project_employee_id AS idProject_employee,
                       tcHed.eor_employee_id AS ideor_employee,
                       mast.last_name AS eor_employee_last_name,
                       mast.first_name AS eor_employee_first_name,
                       mast.middle_initial AS eor_employee_middle_initial,
                       mast.ssn AS eor_employee_ssn,
                       loan.corp_name AS eor_loan_out_corp_name,
                       loan.fed_id AS eor_loan_out_corp_fed_id,
                       mast.ssn AS am_employee_num,
                       (CASE
                          WHEN eor_emp.employee_type_id = 2 THEN
                            1
                          ELSE
                            0
                        END) AS pay_card_is_corp,
                       inv_grp.eor_id AS ideor,
                       eor.corp_code AS eor_corp_code,
                       eor.corp_name AS eor_corp_name,
                       inv_grp.office_id AS idOffice,
                       inv_grp.invoice_office_id idOffice_Invoice,
                       office.process_center_name AS office_process_center_name,
                       office.addr_line_1 AS office_addr_line_1,
                       office.addr_line_2 AS office_addr_line_2,
                       office.addr_city AS office_addr_city,
                       office.addr_state AS office_addr_state,
                       office.addr_zip AS office_addr_zip,
                       office.addr_country AS office_addr_country,
                       office.phone AS office_phone,
                       inv_grp.client_id AS idClient,
                       cli.client_name,
                       ISNULL(proj.cost_group_id, cli.cost_group_id) AS idcost_group,
                       inv_grp.project_id AS idProject,
                       proj.proj_name,
                       proj.job_number,
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,
                       cliProd.prod_job_num AS client_prod_job_num,
                       cliProd.description AS client_prod_job_description,
                       sig.signatory_id AS idsignatory,
                       sig.signatory_number,
                       sig.signatory_name,
                       payType.is_fringeable,
                       inv_grp.is_checks_printed,
                       inv_grp.is_sent_to_accounting,
                       inv_grp.finalized_date
            FROM       Capspay.Tc_Timecard_Header tcHed
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id
                                                 AND tcHed.is_deleted = 0
                                                 AND batch.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                           AND inv_grp.is_deleted = 0
                                                           AND (@P_Invoice_Date_From IS NULL
                                                                 OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                                                     AND inv_grp.pay_date <= @P_Invoice_Date_To))
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                     AND sheet.is_deleted = 0
            INNER JOIN Capspay.Tc_Expense expense ON tcHed.timecard_header_id = expense.timecard_header_id
                                                     AND expense.is_deleted = 0
            INNER JOIN Capspay.Pr_Pay_Type payType ON expense.pay_type_id = payType.pay_type_id
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id
            LEFT JOIN  Capspay.Hg_Contract cont ON tcHed.contract_id = cont.contract_id
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
            LEFT JOIN  Capspay.Em_Occupation em_occ ON tcHed.occupation_id = em_occ.occupation_id
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON COALESCE(expense.client_prod_job_num_id, batch.client_prod_job_num_id,Proj.client_prod_job_num_id)= cliprod.client_prod_job_num_id
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                                   AND inv_grp.eor_id = sig.eor_id
                                                   AND sig.is_deleted = 0
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id
            LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = ISNULL(expense.location_id, tcHed.location_id)
                                                  AND Loc.is_deleted = 0
            WHERE      tched.is_deleted = 0
                       AND (Eor.eor_id = @P_Eor_Id)
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                                 AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                       AND (@P_Invoice_Id_From IS NULL
                             OR (Inv.invoice_id >= @P_Invoice_Id_From
                                 AND Inv.invoice_id <= @P_Invoice_Id_To))
                       AND (@P_Invoice_Number_From IS NULL
                             OR (Inv.invoice_num >= @P_Invoice_Number_From
                                 AND Inv.invoice_num <= @P_Invoice_Number_To))
                       AND (@P_Batch_Id_From IS NULL
                             OR (batch.batch_id >= @P_Batch_Id_From
                                 AND batch.batch_id <= @P_Batch_Id_To))
                       AND (@P_Invoice_Date_From IS NULL
                             OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                 AND inv_grp.pay_date <= @P_Invoice_Date_To))
                       AND (@P_Office_Id_From IS NULL
                             OR (inv_grp.invoice_office_id >= @P_Office_Id_From
                                 AND inv_grp.invoice_office_id <= @P_Office_Id_To))
                       AND (@P_Process_Center_Name_From IS NULL
                             OR (office.process_center_name >= @P_Process_Center_Name_From
                                 AND office.process_center_name <= @P_Process_Center_Name_To))
                       AND (@P_Client_Id IS NULL
                             OR (cli.client_id IN (SELECT *
                                                   FROM   #tmp_client_id1)))
                       AND (@P_Project_Id IS NULL
                             OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id1)))
                       AND (@P_Union_Local_Id_From IS NULL
                             OR (tched.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id1)))
                       AND (@P_Union_Id_From IS NULL
                             OR (unLoc.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id1)))
                       AND (@P_Contract_Id_From IS NULL
                             OR (tcHed.contract_id IN (SELECT contract_id
                                                       FROM   #tmp_contract_id1)))
                       AND (@P_Contract_Name_From IS NULL
                             OR (Cont.contract_name >= @P_Contract_Name_From
                                 AND Cont.contract_name <= @P_Contract_Name_To))
                       AND (@P_Check_Date_From IS NULL
                             OR (sheet.pay_date >= @P_Check_Date_From
                                 AND sheet.pay_date <= @P_Check_Date_To))
                       AND (@P_Work_Start_Date_From IS NULL
                             OR (expense.expense_date >= @P_Work_Start_Date_From
                                 AND expense.expense_date <= @P_Work_Start_Date_To))
                       AND (@P_Work_State_From IS NULL
                             OR (loc.loc_state IN (SELECT work_state_id
                                                   FROM   #tmp_work_state_id)))
                       AND (inv_grp.is_sent_to_accounting = 1
                             OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                  AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                  OR (@P_Invoice_Number_From IS NOT NULL
                                      AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                  OR (@P_Batch_Id_From IS NOT NULL
                                      AND @P_Batch_Id_From = @P_Batch_Id_To)))
            UNION ALL
            SELECT     other.timecard_other_pay_id AS idpay_card_gross,
                       tcHed.timecard_header_id AS idpay_card,
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,
                       batch.batch_id AS idbatch,
                       inv.invoice_id AS idinvoice,
                       batch.batch_type,
                       inv.invoice_num,
                       inv_grp.pay_date AS invoice_date,
                       inv_grp.invoice_group_id AS idinvoice_group,
                       tcHed.timecard_header_id AS idtimecard_header,
                       '' AS idtimecard_day,
                       tcHed.pay_sheet_id AS idpay_sheet,
                       sheet.pay_date AS pay_sheet_pay_date,
                       other.tk1_val,
                       other.tk2_val,
                       other.tk3_val,
                       other.tk4_val,
                       other.tk5_val,
                       other.tk6_val,
                       other.tk7_val,
                       other.tk8_val,
                       other.tk9_val,
                       other.tk10_val,
                       '100' AS multiplier,
                       other.other_pay_rate AS calc_rate,
                       other.other_pay_rate AS Hourly_Scale_Rate,
                       1.00 AS pay_units,
                       other.other_pay_total_gross AS pay_amount,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS regular_hours,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS regular_earnings,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS overtime_hours,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS overtime_earnings,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            1
                          ELSE
                            0
                        END) AS vacation_hours,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS vacation_earnings,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            1
                          ELSE
                            0
                        END) AS holiday_hours,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS holiday_earnings,
                       (CASE
                          WHEN payType.is_fringeable = 1 THEN
                            1
                          ELSE
                            0
                        END) AS pension_hours,
                       inv_grp.pay_date AS invoice_group_pay_date,
                       other.other_pay_date AS Work_Start_Date,
                       other.other_pay_date AS Work_End_Date,
                       Loc.loc_state AS Work_State,
                       em_occ.schedule_occupation_id AS idschedule_occupation,
                       occ.occ_code,
                       occ.description AS occ_description,
                       other.pay_type_id AS idpay_type,
                       payType.pay_type,
                       payType.description AS pay_type_description,
                       payType.scale AS pay_type_scale,
                       payType.is_taxable AS pay_type_is_taxable,
                       payType.is_fringeable AS pay_type_is_fringeable,
                       payType.is_regular_pay AS pay_type_is_regular_pay,
                       payType.is_overtime_pay AS pay_type_is_overtime_pay,
                       payType.is_vacation AS pay_type_is_vacation,
                       payType.is_holiday AS pay_type_is_holiday,
                       payType.is_expense AS pay_type_is_expense,
                       payType.is_other_pay AS pay_type_is_session,
                       tcHed.union_local_id AS idUnionlocal,
                       unLoc.union_id,
                       unLoc.description AS union_description,
                       tcHed.contract_id AS idContract,
                       cont.contract_name,
                       cont.description AS contract_description,
                       contType.contract_type,
                       tcHed.project_employee_id AS idProject_employee,
                       tcHed.eor_employee_id AS ideor_employee,
                       mast.last_name AS eor_employee_last_name,
                       mast.first_name AS eor_employee_first_name,
                       mast.middle_initial AS eor_employee_middle_initial,
                       mast.ssn AS eor_employee_ssn,
                       loan.corp_name AS eor_loan_out_corp_name,
                       loan.fed_id AS eor_loan_out_corp_fed_id,
                       mast.ssn AS am_employee_num,
                       (CASE
                          WHEN eor_emp.employee_type_id = 2 THEN
                            1
                          ELSE
                            0
                        END) AS pay_card_is_corp,
                       inv_grp.eor_id AS ideor,
                       eor.corp_code AS eor_corp_code,
                       eor.corp_name AS eor_corp_name,
                       inv_grp.office_id AS idOffice,
                       inv_grp.invoice_office_id idOffice_Invoice,
                       office.process_center_name AS office_process_center_name,
                       office.addr_line_1 AS office_addr_line_1,
                       office.addr_line_2 AS office_addr_line_2,
                       office.addr_city AS office_addr_city,
                       office.addr_state AS office_addr_state,
                       office.addr_zip AS office_addr_zip,
                       office.addr_country AS office_addr_country,
                       office.phone AS office_phone,
                       inv_grp.client_id AS idClient,
                       cli.client_name,
                       ISNULL(proj.cost_group_id, cli.cost_group_id) AS idcost_group,
                       inv_grp.project_id AS idProject,
                       proj.proj_name,
                       proj.job_number,
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,
                       cliProd.prod_job_num AS client_prod_job_num,
                       cliProd.description AS client_prod_job_description,
                       sig.signatory_id AS idsignatory,
                       sig.signatory_number,
                       sig.signatory_name,
                       payType.is_fringeable,
                       inv_grp.is_checks_printed,
                       inv_grp.is_sent_to_accounting,
                       inv_grp.finalized_date
            FROM       Capspay.Tc_Timecard_Header tcHed
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id
                                                 AND tcHed.is_deleted = 0
                                                 AND batch.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                           AND inv_grp.is_deleted = 0
                                                           AND (@P_Invoice_Date_From IS NULL
                                                                 OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                                                     AND inv_grp.pay_date <= @P_Invoice_Date_To))
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                     AND sheet.is_deleted = 0
            INNER JOIN Capspay.Tc_Other_Pay other ON tcHed.timecard_header_id = other.timecard_header_id
                                                     AND other.is_deleted = 0
            INNER JOIN Capspay.Pr_Pay_Type payType ON other.pay_type_id = payType.pay_type_id
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id
            LEFT JOIN  Capspay.Hg_Contract cont ON tcHed.contract_id = cont.contract_id
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
            LEFT JOIN  Capspay.Em_Occupation em_occ ON tcHed.occupation_id = em_occ.occupation_id
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON
			COALESCE(tched.client_prod_job_num_id, batch.client_prod_job_num_id, Proj.client_prod_job_num_id)= cliprod.client_prod_job_num_id
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                                   AND inv_grp.eor_id = sig.eor_id
                                                   AND sig.is_deleted = 0
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id
            LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = tcHed.location_id
                                                  AND Loc.is_deleted = 0
            WHERE      tched.is_deleted = 0
                       AND (Eor.eor_id = @P_Eor_Id)
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                                 AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                       AND (@P_Invoice_Id_From IS NULL
                             OR (Inv.invoice_id >= @P_Invoice_Id_From
                                 AND Inv.invoice_id <= @P_Invoice_Id_To))
                       AND (@P_Invoice_Number_From IS NULL
                             OR (Inv.invoice_num >= @P_Invoice_Number_From
                                 AND Inv.invoice_num <= @P_Invoice_Number_To))
                       AND (@P_Batch_Id_From IS NULL
                             OR (batch.batch_id >= @P_Batch_Id_From
                                 AND batch.batch_id <= @P_Batch_Id_To))
                       AND (@P_Invoice_Date_From IS NULL
                             OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                 AND inv_grp.pay_date <= @P_Invoice_Date_To))
                       AND (@P_Office_Id_From IS NULL
                             OR (inv_grp.invoice_office_id >= @P_Office_Id_From
                                 AND inv_grp.invoice_office_id <= @P_Office_Id_To))
                       AND (@P_Process_Center_Name_From IS NULL
                             OR (office.process_center_name >= @P_Process_Center_Name_From
                                 AND office.process_center_name <= @P_Process_Center_Name_To))
                       AND (@P_Client_Id IS NULL
                             OR (cli.client_id IN (SELECT *
                                                   FROM   #tmp_client_id1)))
                       AND (@P_Project_Id IS NULL
                             OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id1)))
                       AND (@P_Union_Local_Id_From IS NULL
                             OR (tched.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id1)))
                       AND (@P_Union_Id_From IS NULL
                             OR (unLoc.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id1)))
                       AND (@P_Contract_Id_From IS NULL
                             OR (tcHed.contract_id IN (SELECT contract_id
                                                       FROM   #tmp_contract_id1)))
                       AND (@P_Contract_Name_From IS NULL
                             OR (Cont.contract_name >= @P_Contract_Name_From
                                 AND Cont.contract_name <= @P_Contract_Name_To))
                       AND (@P_Check_Date_From IS NULL
                             OR (sheet.pay_date >= @P_Check_Date_From
                                 AND sheet.pay_date <= @P_Check_Date_To))
                       AND (@P_Work_Start_Date_From IS NULL
                             OR (other.Other_Pay_Date >= @P_Work_Start_Date_From
                                 AND other.Other_Pay_Date <= @P_Work_Start_Date_To))
                       AND (@P_Work_State_From IS NULL
                             OR (loc.loc_state IN (SELECT work_state_id
                                                   FROM   #tmp_work_state_id)))
                       AND (inv_grp.is_sent_to_accounting = 1
                             OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                  AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                  OR (@P_Invoice_Number_From IS NOT NULL
                                      AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                  OR (@P_Batch_Id_From IS NOT NULL
                                      AND @P_Batch_Id_From = @P_Batch_Id_To)))
          ELSE
            INSERT INTO #stt_earnings
                        (idpay_card_gross,
                         idpay_card,
                         is_negative_adjustment,
                         idbatch,
                         idinvoice,
                         batch_type,
                         invoice_num,
                         invoice_date,
                         idinvoice_group,
                         idtimecard_header,
                         idtimecard_day,
                         idpay_sheet,
                         pay_sheet_pay_date,
                         tk1_val,
                         tk2_val,
                         tk3_val,
                         tk4_val,
                         tk5_val,
                         tk6_val,
                         tk7_val,
                         tk8_val,
                         tk9_val,
                         tk10_val,
                         pay_multiplier,
                         calc_rate,
                         hourly_scale_rate,
                         pay_units,
                         pay_amount,
                         regular_hours,
                         regular_earnings,
                         overtime_hours,
                         overtime_earnings,
                         vacation_hours,
                         vacation_earnings,
                         holiday_hours,
                         holiday_earnings,
                         pension_hours,
                         invoice_group_pay_date,
                         work_start_date,
                         work_end_date,
                         work_state,
                         idscheduleoccupation,
                         occ_code,
                         occ_description,
                         idpay_type,
                         pay_type,
                         pay_type_description,
                         pay_type_scale,
                         pay_type_is_taxable,
                         pay_type_is_fringeable,
                         pay_type_is_regular_pay,
                         pay_type_is_overtime_pay,
                         pay_type_is_vacation,
                         pay_type_is_holiday,
                         pay_type_is_expense,
                         pay_type_is_session,
                         idunionlocal,
                         union_id,
                         union_description,
                         idcontract,
                         contract_name,
                         contract_description,
                         contract_type,
                         idproject_employee,
                         ideor_employee,
                         eor_employee_last_name,
                         eor_employee_first_name,
                         eor_employee_middle_initial,
                         eor_employee_ssn,
                         eor_loan_out_corp_name,
                         eor_loan_out_corp_fed_id,
                         am_employee_num,
                         pay_card_is_corp,
                         ideor,
                         eor_corp_code,
                         eor_corp_name,
                         idoffice,
                         idoffice_invoice,
                         office_process_center_name,
                         office_addr_line_1,
                         office_addr_line_2,
                         office_addr_city,
                         office_addr_state,
                         office_addr_zip,
                         office_addr_country,
                         office_phone,
                         idclient,
                         client_name,
                         idcost_group,
                         idproject,
                         proj_name,
                         job_number,
                         idclient_prod_job_num,
                         client_prod_job_num,
                         client_prod_job_description,
                         idsignatory,
                         signatory_number,
                         signatory_name,
                         is_fringeable,
                         is_checks_printed,
                         is_sent_to_accounting,
                         invoice_group_finalized_date)
            SELECT     gross.timecard_gross_id AS idpay_card_gross,
                       tcHed.timecard_header_id AS idpay_card,
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,
                       batch.batch_id AS idbatch,
                       inv.invoice_id AS idinvoice,
                       batch.batch_type,
                       inv.invoice_num,
                       inv_grp.pay_date AS invoice_date,
                       inv_grp.invoice_group_id AS idinvoice_group,
                       tcHed.timecard_header_id AS idtimecard_header,
                       gross.timecard_day_id AS idtimecard_day,
                       tcHed.pay_sheet_id AS idpay_sheet,
                       sheet.pay_date AS pay_sheet_pay_date,
                       gross.tk1_val,
                       gross.tk2_val,
                       gross.tk3_val,
                       gross.tk4_val,
                       gross.tk5_val,
                       gross.tk6_val,
                       gross.tk7_val,
                       gross.tk8_val,
                       gross.tk9_val,
                       gross.tk10_val,
                       gross.g_mult AS multiplier,
                       gross.g_calc_pay_rate AS calc_rate,
                       gross.hourly_scale_rate,
                       gross.g_hours AS pay_units,
                       gross.g_gross AS pay_amount,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS regular_hours,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS regular_earnings,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS overtime_hours,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS overtime_earnings,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS vacation_hours,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS vacation_earnings,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS holiday_hours,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS holiday_earnings,
                       (CASE
                          WHEN payType.is_fringeable = 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS pension_hours,
                       inv_grp.pay_date AS invoice_group_pay_date,
                       gross.work_start_date,
                       gross.work_end_date,
                       gross.work_state,
                       em_occ.schedule_occupation_id AS idschedule_occupation,
                       occ.occ_code,
                       occ.description AS occ_description,
                       gross.pay_type_id AS idpay_type,
                       payType.pay_type,
                       payType.description AS pay_type_description,
                       payType.scale AS pay_type_scale,
                       payType.is_taxable AS pay_type_is_taxable,
                       payType.is_fringeable AS pay_type_is_fringeable,
                       payType.is_regular_pay AS pay_type_is_regular_pay,
                       payType.is_overtime_pay AS pay_type_is_overtime_pay,
                       payType.is_vacation AS pay_type_is_vacation,
                       payType.is_holiday AS pay_type_is_holiday,
                       payType.is_expense AS pay_type_is_expense,
                       payType.is_other_pay AS pay_type_is_session,
                       tcHed.union_local_id AS idUnionlocal,
                       unLoc.union_id,
                       unLoc.description AS union_description,
                       tcHed.contract_id AS idContract,
                       cont.contract_name,
                       cont.description AS contract_description,
                       contType.contract_type,
                       gross.project_employee_id AS idProject_employee,
                       tcHed.eor_employee_id AS ideor_employee,
                       mast.last_name AS eor_employee_last_name,
                       mast.first_name AS eor_employee_first_name,
                       mast.middle_initial AS eor_employee_middle_initial,
                       mast.ssn AS eor_employee_ssn,
                       loan.corp_name AS eor_loan_out_corp_name,
                       loan.fed_id AS eor_loan_out_corp_fed_id,
                       mast.ssn AS am_employee_num,
                       (CASE
                          WHEN eor_emp.employee_type_id = 2 THEN
                            1
                          ELSE
                            0
                        END) AS pay_card_is_corp,
                       inv_grp.eor_id AS ideor,
                       eor.corp_code AS eor_corp_code,
                       eor.corp_name AS eor_corp_name,
                       inv_grp.office_id AS idOffice,
                       inv_grp.invoice_office_id idOffice_Invoice,
                       office.process_center_name AS office_process_center_name,
                       office.addr_line_1 AS office_addr_line_1,
                       office.addr_line_2 AS office_addr_line_2,
                       office.addr_city AS office_addr_city,
                       office.addr_state AS office_addr_state,
                       office.addr_zip AS office_addr_zip,
                       office.addr_country AS office_addr_country,
                       office.phone AS office_phone,
                       inv_grp.client_id AS idClient,
                       cli.client_name,
                       ISNULL(proj.cost_group_id, cli.cost_group_id) AS idcost_group,
                       inv_grp.project_id AS idProject,
                       proj.proj_name,
                       proj.job_number,
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,
                       cliProd.prod_job_num AS client_prod_job_num,
                       cliProd.description AS client_prod_job_description,
                       sig.signatory_id AS idsignatory,
                       sig.signatory_number,
                       sig.signatory_name,
                       payType.is_fringeable,
                       inv_grp.is_checks_printed,
                       inv_grp.is_sent_to_accounting,
                       inv_grp.finalized_date
            FROM       Capspay.Tc_Timecard_Header tcHed
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id
                                                 AND tcHed.is_deleted = 0
                                                 AND batch.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                           AND inv_grp.is_deleted = 0
                                                           AND (@P_Invoice_Date_From IS NULL
                                                                 OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                                                     AND inv_grp.pay_date <= @P_Invoice_Date_To))
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                     AND sheet.is_deleted = 0
            INNER JOIN Capspay.Tc_Timecard_Gross gross ON tcHed.timecard_header_id = gross.timecard_header_id
                                                          AND gross.is_deleted = 0
            INNER JOIN Capspay.Pr_Pay_Type payType ON gross.pay_type_id = payType.pay_type_id
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id
            LEFT JOIN  Capspay.Hg_Contract cont ON ISNULL(gross.contract_id, tcHed.contract_id) = cont.contract_id
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
            LEFT JOIN  Capspay.Em_Occupation em_occ ON ISNULL(gross.occupation_id, tcHed.occupation_id) = em_occ.occupation_id
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON

			COALESCE(gross.client_prod_job_num_id, batch.client_prod_job_num_id, Proj.client_prod_job_num_id)= cliprod.client_prod_job_num_id
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                                   AND inv_grp.eor_id = sig.eor_id
                                                   AND sig.is_deleted = 0
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id
            WHERE      tched.is_deleted = 0
                       AND Eor.eor_id = @P_Eor_Id
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR inv_grp.invoice_group_id = @P_Invoice_Group_Id_From)
                       AND (@P_Invoice_Number_From IS NULL
                             OR (inv.invoice_num >= @P_Invoice_Number_From AND inv.Invoice_Num <= @P_Invoice_Number_To))
            UNION ALL
            SELECT     expense.timecard_expense_id AS idpay_card_gross,
                       tcHed.timecard_header_id AS idpay_card,
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,
                       batch.batch_id AS idbatch,
                       inv.invoice_id AS idinvoice,
                       batch.batch_type,
                       inv.invoice_num,
                       inv_grp.pay_date AS invoice_date,
                       inv_grp.invoice_group_id AS idinvoice_group,
                       tcHed.timecard_header_id AS idtimecard_header,
                       '' AS idtimecard_day,
                       tcHed.pay_sheet_id AS idpay_sheet,
                       sheet.pay_date AS pay_sheet_pay_date,
                       expense.tk1_val,
                       expense.tk2_val,
                       expense.tk3_val,
                       expense.tk4_val,
                       expense.tk5_val,
                       expense.tk6_val,
                       expense.tk7_val,
                       expense.tk8_val,
                       expense.tk9_val,
                       expense.tk10_val,
                       '100' AS multiplier,
                       expense.expense_rate AS calc_rate,
                       expense.expense_rate AS Hourly_Scale_Rate,
                       1.00 AS pay_units,
                       Expense.expense_amount AS pay_amount,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS regular_hours,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS regular_earnings,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS overtime_hours,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS overtime_earnings,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            1
                          ELSE
                            0
                        END) AS vacation_hours,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS vacation_earnings,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            1
                          ELSE
                            0
                        END) AS holiday_hours,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS holiday_earnings,
                       (CASE
                          WHEN payType.is_fringeable = 1 THEN
                            1
                          ELSE
                            0
                        END) AS pension_hours,
                       inv_grp.pay_date AS invoice_group_pay_date,
                       expense.expense_date AS Work_Start_Date,
                       expense.expense_date AS Work_End_Date,
                       Loc.loc_state AS Work_State,
                       em_occ.schedule_occupation_id AS idschedule_occupation,
                       occ.occ_code,
                       occ.description AS occ_description,
                       expense.pay_type_id AS idpay_type,
                       payType.pay_type,
                       payType.description AS pay_type_description,
                       payType.scale AS pay_type_scale,
                       payType.is_taxable AS pay_type_is_taxable,
                       payType.is_fringeable AS pay_type_is_fringeable,
                       payType.is_regular_pay AS pay_type_is_regular_pay,
                       payType.is_overtime_pay AS pay_type_is_overtime_pay,
                       payType.is_vacation AS pay_type_is_vacation,
                       payType.is_holiday AS pay_type_is_holiday,
                       payType.is_expense AS pay_type_is_expense,
                       payType.is_other_pay AS pay_type_is_session,
                       tcHed.union_local_id AS idUnionlocal,
                       unLoc.union_id,
                       unLoc.description AS union_description,
                       tcHed.contract_id AS idContract,
                       cont.contract_name,
                       cont.description AS contract_description,
                       contType.contract_type,
                       tcHed.project_employee_id AS idProject_employee,
                       tcHed.eor_employee_id AS ideor_employee,
                       mast.last_name AS eor_employee_last_name,
                       mast.first_name AS eor_employee_first_name,
                       mast.middle_initial AS eor_employee_middle_initial,
                       mast.ssn AS eor_employee_ssn,
                       loan.corp_name AS eor_loan_out_corp_name,
                       loan.fed_id AS eor_loan_out_corp_fed_id,
                       mast.ssn AS am_employee_num,
                       (CASE
                          WHEN eor_emp.employee_type_id = 2 THEN
                            1
                          ELSE
                            0
                        END) AS pay_card_is_corp,
                       inv_grp.eor_id AS ideor,
                       eor.corp_code AS eor_corp_code,
                       eor.corp_name AS eor_corp_name,
                       inv_grp.office_id AS idOffice,
                       inv_grp.invoice_office_id idOffice_Invoice,
                       office.process_center_name AS office_process_center_name,
                       office.addr_line_1 AS office_addr_line_1,
                       office.addr_line_2 AS office_addr_line_2,
                       office.addr_city AS office_addr_city,
                       office.addr_state AS office_addr_state,
                       office.addr_zip AS office_addr_zip,
                       office.addr_country AS office_addr_country,
                       office.phone AS office_phone,
                       inv_grp.client_id AS idClient,
                       cli.client_name,
                       ISNULL(proj.cost_group_id, cli.cost_group_id) AS idcost_group,
                       inv_grp.project_id AS idProject,
                       proj.proj_name,
                       proj.job_number,
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,
                       cliProd.prod_job_num AS client_prod_job_num,
                       cliProd.description AS client_prod_job_description,
                       sig.signatory_id AS idsignatory,
                       sig.signatory_number,
                       sig.signatory_name,
                       payType.is_fringeable,
                       inv_grp.is_checks_printed,
                       inv_grp.is_sent_to_accounting,
                       inv_grp.finalized_date
            FROM       Capspay.Tc_Timecard_Header tcHed
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id
                                                 AND tcHed.is_deleted = 0
                                                 AND batch.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                           AND inv_grp.is_deleted = 0
                                                           AND (@P_Invoice_Date_From IS NULL
                                                                 OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                                                     AND inv_grp.pay_date <= @P_Invoice_Date_To))
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                     AND sheet.is_deleted = 0
            INNER JOIN Capspay.Tc_Expense expense ON tcHed.timecard_header_id = expense.timecard_header_id
                                                     AND expense.is_deleted = 0
            INNER JOIN Capspay.Pr_Pay_Type payType ON expense.pay_type_id = payType.pay_type_id
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id
            LEFT JOIN  Capspay.Hg_Contract cont ON tcHed.contract_id = cont.contract_id
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
            LEFT JOIN  Capspay.Em_Occupation em_occ ON tcHed.occupation_id = em_occ.occupation_id
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON  COALESCE(expense.client_prod_job_num_id, batch.client_prod_job_num_id, Proj.client_prod_job_num_id)= cliprod.client_prod_job_num_id
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                                   AND inv_grp.eor_id = sig.eor_id
                                                   AND sig.is_deleted = 0
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id
            LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = ISNULL(expense.location_id, tcHed.location_id)
                                                  AND Loc.is_deleted = 0
            WHERE      tched.is_deleted = 0
                       AND Eor.eor_id = @P_Eor_Id
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR inv_grp.invoice_group_id = @P_Invoice_Group_Id_From)
                       AND (@P_Invoice_Number_From IS NULL
                             OR (inv.invoice_num >= @P_Invoice_Number_From AND inv.Invoice_Num <= @P_Invoice_Number_To))
            UNION ALL
            SELECT     other.timecard_other_pay_id AS idpay_card_gross,
                       tcHed.timecard_header_id AS idpay_card,
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,
                       batch.batch_id AS idbatch,
                       inv.invoice_id AS idinvoice,
                       batch.batch_type,
                       inv.invoice_num,
                       inv_grp.pay_date AS invoice_date,
                       inv_grp.invoice_group_id AS idinvoice_group,
                       tcHed.timecard_header_id AS idtimecard_header,
                       '' AS idtimecard_day,
                       tcHed.pay_sheet_id AS idpay_sheet,
                       sheet.pay_date AS pay_sheet_pay_date,
                       other.tk1_val,
                       other.tk2_val,
                       other.tk3_val,
                       other.tk4_val,
                       other.tk5_val,
                       other.tk6_val,
                       other.tk7_val,
                       other.tk8_val,
                       other.tk9_val,
                       other.tk10_val,
                       '100' AS multiplier,
                       other.other_pay_rate AS calc_rate,
                       other.other_pay_rate AS Hourly_Scale_Rate,
                       1.00 AS pay_units,
                       other.other_pay_total_gross AS pay_amount,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS regular_hours,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS regular_earnings,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS overtime_hours,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS overtime_earnings,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            1
                          ELSE
                            0
                        END) AS vacation_hours,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS vacation_earnings,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            1
                          ELSE
                            0
                        END) AS holiday_hours,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS holiday_earnings,
                       (CASE
                          WHEN payType.is_fringeable = 1 THEN
                            1
                          ELSE
                            0
                        END) AS pension_hours,
                       inv_grp.pay_date AS invoice_group_pay_date,
                       other.other_pay_date AS Work_Start_Date,
                       other.other_pay_date AS Work_End_Date,
                       Loc.loc_state AS Work_State,
                       em_occ.schedule_occupation_id AS idschedule_occupation,
                       occ.occ_code,
                       occ.description AS occ_description,
                       other.pay_type_id AS idpay_type,
                       payType.pay_type,
                       payType.description AS pay_type_description,
                       payType.scale AS pay_type_scale,
                       payType.is_taxable AS pay_type_is_taxable,
                       payType.is_fringeable AS pay_type_is_fringeable,
                       payType.is_regular_pay AS pay_type_is_regular_pay,
                       payType.is_overtime_pay AS pay_type_is_overtime_pay,
                       payType.is_vacation AS pay_type_is_vacation,
                       payType.is_holiday AS pay_type_is_holiday,
                       payType.is_expense AS pay_type_is_expense,
                       payType.is_other_pay AS pay_type_is_session,
                       tcHed.union_local_id AS idUnionlocal,
                       unLoc.union_id,
                       unLoc.description AS union_description,
                       tcHed.contract_id AS idContract,
                       cont.contract_name,
                       cont.description AS contract_description,
                       contType.contract_type,
                       tcHed.project_employee_id AS idProject_employee,
                       tcHed.eor_employee_id AS ideor_employee,
                       mast.last_name AS eor_employee_last_name,
                       mast.first_name AS eor_employee_first_name,
                       mast.middle_initial AS eor_employee_middle_initial,
                       mast.ssn AS eor_employee_ssn,
                       loan.corp_name AS eor_loan_out_corp_name,
                       loan.fed_id AS eor_loan_out_corp_fed_id,
                       mast.ssn AS am_employee_num,
                       (CASE
                          WHEN eor_emp.employee_type_id = 2 THEN
                            1
                          ELSE
                            0
                        END) AS pay_card_is_corp,
                       inv_grp.eor_id AS ideor,
                       eor.corp_code AS eor_corp_code,
                       eor.corp_name AS eor_corp_name,
                       inv_grp.office_id AS idOffice,
                       inv_grp.invoice_office_id idOffice_Invoice,
                       office.process_center_name AS office_process_center_name,
                       office.addr_line_1 AS office_addr_line_1,
                       office.addr_line_2 AS office_addr_line_2,
                       office.addr_city AS office_addr_city,
                       office.addr_state AS office_addr_state,
                       office.addr_zip AS office_addr_zip,
                       office.addr_country AS office_addr_country,
                       office.phone AS office_phone,
                       inv_grp.client_id AS idClient,
                       cli.client_name,
                       ISNULL(proj.cost_group_id, cli.cost_group_id) AS idcost_group,
                       inv_grp.project_id AS idProject,
                       proj.proj_name,
                       proj.job_number,
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,
                       cliProd.prod_job_num AS client_prod_job_num,
                       cliProd.description AS client_prod_job_description,
                       sig.signatory_id AS idsignatory,
                       sig.signatory_number,
                       sig.signatory_name,
                       payType.is_fringeable,
                       inv_grp.is_checks_printed,
                       inv_grp.is_sent_to_accounting,
                       inv_grp.finalized_date
            FROM       Capspay.Tc_Timecard_Header tcHed
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id
                                                 AND tcHed.is_deleted = 0
                                                 AND batch.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                           AND inv_grp.is_deleted = 0
                                                           AND (@P_Invoice_Date_From IS NULL
                                                                 OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                                                     AND inv_grp.pay_date <= @P_Invoice_Date_To))
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                     AND sheet.is_deleted = 0
            INNER JOIN Capspay.Tc_Other_Pay other ON tcHed.timecard_header_id = other.timecard_header_id
                                                     AND other.is_deleted = 0
            INNER JOIN Capspay.Pr_Pay_Type payType ON other.pay_type_id = payType.pay_type_id
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id
            LEFT JOIN  Capspay.Hg_Contract cont ON tcHed.contract_id = cont.contract_id
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
            LEFT JOIN  Capspay.Em_Occupation em_occ ON tcHed.occupation_id = em_occ.occupation_id
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON
           COALESCE(tched.client_prod_job_num_id, batch.client_prod_job_num_id, Proj.client_prod_job_num_id) = cliprod.client_prod_job_num_id
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                                   AND inv_grp.eor_id = sig.eor_id
                                                   AND sig.is_deleted = 0
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id
            LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = tcHed.location_id
                                                  AND Loc.is_deleted = 0
            WHERE      tched.is_deleted = 0
                       AND Eor.eor_id = @P_Eor_Id
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR inv_grp.invoice_group_id = @P_Invoice_Group_Id_From)
                       AND (@P_Invoice_Number_From IS NULL
                             OR (inv.invoice_num >= @P_Invoice_Number_From AND inv.Invoice_Num <= @P_Invoice_Number_To))
	
	  IF OBJECT_ID('tempdb..#tmp_client_id1') IS NOT NULL
        DROP TABLE #tmp_client_id1;

      IF OBJECT_ID('tempdb..#tmp_project_id1') IS NOT NULL
        DROP TABLE #tmp_project_id1;

--------------------rp_stt_earnings_v2 end--------------------------------------------------------------------

--------------------rp_stt_deductions_v2 start------------------------------------------------------    

DECLARE
   @ideor TINYINT							=@P_Eor_Id,
   @Invoice_Number_From BIGINT				=@P_Invoice_Id_From,
   @Invoice_Number_To BIGINT				=@P_Invoice_Id_To,
   @Batch_Id_From BIGINT					=@P_Batch_Id_From,
   @Batch_Id_To BIGINT						=@P_Batch_Id_To,
   @Office_Id_From VARCHAR(50)				=@P_Office_Id,-- office id
   @Office_Id_To VARCHAR(50)				=@P_Office_Id-- office id
 
   

	  DECLARE @Sqlproj	NVARCHAR(MAX)	 
	 
	 IF OBJECT_ID('tempdb..#tmp_project_id_ded') IS NULL 
	 BEGIN
		  CREATE TABLE #tmp_project_id_ded
			(
			   project_id INT
			)
		  IF @P_Project_Id IS NOT NULL
		  BEGIN

			  SET @Sqlproj='INSERT INTO #tmp_project_id_ded Select '
					   + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

			  EXEC sp_executesql
				@Sqlproj
			END
	  END
		 IF OBJECT_ID('tempdb..#tmp_client_id_ded') IS NULL 
		 BEGIN
		  CREATE TABLE #tmp_client_id_ded
			(
			   client_id INT
			)

		  SET @Sql='INSERT INTO #tmp_client_id_ded Select '
				   + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

		  EXEC sp_executesql
			@Sql
		END
	 IF OBJECT_ID('tempdb..#tmp_union_local_id2') IS NULL 
	 BEGIN

          CREATE TABLE #tmp_union_local_id2
            (
               union_local_id INT
            )

          SET @Sql='INSERT INTO #tmp_union_local_id2 Select '
                   + REPLACE(@P_Union_Local_Id_from, ',', ' UNION ALL Select ')
	  EXEC sp_executesql
	    @Sql

	end

	 IF OBJECT_ID('tempdb..#tmp_contract_id2') IS NULL 
	 BEGIN

          CREATE TABLE #tmp_contract_id2
            (
               contract_id INT
            )

          SET @Sql='INSERT INTO #tmp_contract_id2 Select '
                   + REPLACE(@P_Contract_Id_from, ',', ' UNION ALL Select ')
	  EXEC sp_executesql
	    @Sql

	end


   INSERT INTO #stt_deductions(idtimecard_deduction,
	idTimecard_header,
	idpay_sheet,
	idinvoice_group,
	idPay_Card,
	idBatch,
	idInvoice,
	Batch_Type,
	invoice_num,
	iddeduction_type,
	is_dga_ee_pension,
	deduction_date,
	pay_sheet_pay_date,
	deduction_type,
	deduction_description,
	deduction_short_description,
	deduction_class,
	deduction_amount,
	deduction_calculated_on,
	idunionlocal,
	union_id,
	union_description,
	idcontract,
	contract_name,
	contract_description,
	contract_type,
	occ_code,
	occ_description,
	idproject_employee,
	ideor_employee,
	eor_employee_last_name,
	eor_employee_first_name,
	eor_employee_middle_initial,
	eor_employee_ssn,
	am_employee_num,
	ideor,
	eor_corp_code,
	eor_corp_name,
	idoffice,
	process_center_name,
	idclient,
	client_name,
	idproject,
	Proj_Name,
	job_number,
	is_checks_printed,
	is_sent_to_accounting)
   SELECT
   ded.Timecard_Header_Id AS idtimecard_deduction,
	tcHed.Timecard_Header_Id AS idTimecard_header,
	paysht.Pay_Sheet_Id AS idpay_sheet,
	prgroup.Invoice_Group_Id AS idInvoice_group,
	tcHed.Timecard_Header_Id as idPay_card,
	batch.Batch_Id AS idBatch,
	inv.Invoice_ID AS idInvoice,
	batch.Batch_Type,
	inv.invoice_num,
	ded.Deduction_Type_Id AS idDeduction_type,
	dedType.is_dga_ee_pension,
	ded.deduction_date,
	paysht.pay_date AS pay_sheet_pay_date,
	dedType.deduction_type,
	dedType.description AS deduction_description,
	dedType.short_description AS deduction_short_description,
	dedClass.description AS deduction_class,
	ded.amount AS deduction_amount,
	ded.Amount_Calculated_On AS deduction_calculated_on,
	NULL AS idunionlocal,
	unLoc.union_id,
	unLoc.description AS union_description,
	tcHed.Contract_ID AS idContract,
	hcont.contract_name,
	hcont.description AS contract_description,
	hType.contract_type,
	hsOcc.occ_code AS occ_code,
	hsOcc.description AS occ_description,
	paysht.Project_Employee_Id AS idproject_employee,
	paysht.Eor_Employee_Id AS  ideor_employee,
	mast.last_name AS eor_employee_last_name,
	mast.first_name AS eor_employee_first_name,
	mast.middle_initial AS eor_employee_middle_initial,
	mast.SSN AS eor_employee_ssn,
	em.am_employee_num,
	prgroup.Eor_Id AS ideor,
	aa_eor.corp_code AS eor_corp_code,
	aa_eor.corp_name AS eor_corp_name,
	prgroup.Office_Id AS idOffice,
	ax.Process_Center_Name,
	prgroup.Client_Id AS idClient,
	clc.client_name,
	prgroup.Project_Id AS idProject,
	proj.proj_name,
	proj.job_number,
	prgroup.is_checks_printed,
	prgroup.is_sent_to_accounting
   FROM CapsPay.Tc_Timecard_Deduction ded
   INNER JOIN CapsPay.Tc_Timecard_Header tcHed
   ON tcHed.Timecard_Header_Id = ded.Timecard_Header_Id
   AND tcHed.Is_Deleted = 0
   AND ded.Is_Deleted = 0
   AND ded.is_not_taken = 0
   INNER JOIN CapsPay.Ps_Pay_Sheet paysht
   ON paysht.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
   AND paysht.Is_Deleted = 0
   INNER JOIN CapsPay.Pr_Invoice_Group prgroup
   ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
   AND prgroup.Is_Deleted = 0
   INNER JOIN CapsPay.Pa_Batch batch
   ON batch.Batch_Id = tcHed.Batch_Id
   AND batch.Is_Deleted = 0
   INNER JOIN CapsPay.Pr_Invoice inv
   ON inv.Invoice_Id = batch.Invoice_Id
   AND inv.Is_Deleted = 0
   INNER JOIN CapsPay.Pr_Deduction_Type dedType
   ON dedType.Deduction_Type_Id = ded.Deduction_Type_Id
   INNER JOIN CapsPay.Pr_Deduction_Class dedClass
	ON dedType.Deduction_Class_Id = dedClass.Deduction_Class_Id
   INNER JOIN CapsPay.Aa_Eor aa_eor
   ON aa_eor.Eor_Id = prgroup.Eor_Id
   LEFT JOIN CapsPay.Em_Occupation emOcc
   ON tcHed.Occupation_Id = emOcc.Occupation_Id
   LEFT JOIN CapsPay.Hg_Schedule_Occupation hsOcc
   ON emOcc.Schedule_Occupation_Id = hsOcc.Schedule_Occupation_Id
   LEFT JOIN CapsPay.Hg_Contract hcont
   ON hcont.Contract_id = tcHed.Contract_Id
   AND hcont.Is_Deleted = 0
   INNER JOIN CapsPay.Hg_Contract_Type hType
   on hcont.Contract_Type_Id = hType.Contract_Type_Id
   LEFT JOIN CapsPay.Ax_Office ax
   ON ax.Office_Id = prgroup.Office_Id
   INNER JOIN CapsPay.Cl_Project proj
   ON proj.Project_Id = batch.Project_Id
   INNER JOIN CapsPay.Cl_Client clc
   ON clc.Client_Id = proj.Client_Id
   LEFT JOIN CapsPay.Ax_Union_Local unLoc
   ON unLoc.Union_Local_Id = tcHed.Union_Local_Id
   AND unLoc.Is_Deleted = 0
   LEFT JOIN CapsPay.Eo_Eor_Employee eor
   ON eor.Eor_Employee_Id = paysht.Eor_Employee_Id	
   INNER JOIN CapsPay.Eo_Eor_Employee_Master mast
   ON eor.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
   LEFT JOIN CapsPay.Em_Project_Employee empProj
   ON empProj.Project_Employee_Id = paysht.Project_Employee_Id
   LEFT JOIN Capspay.Em_Employee em
   ON em.Employee_Id = empProj.Employee_Id
   WHERE (aa_eor.Eor_Id = @ideor)
   AND (ISNULL(CONVERT(VARCHAR,@P_Invoice_Group_Id_From),'') = '' OR (prgroup.Invoice_Group_Id >= @P_Invoice_Group_Id_From AND prgroup.Invoice_Group_Id <= @P_Invoice_Group_Id_To))
   AND (ISNULL(CONVERT(VARCHAR,@P_Invoice_Id_From),'') = '' OR (inv.Invoice_Id >= @P_Invoice_Id_From AND inv.Invoice_Id <= @P_Invoice_Id_To))
   AND (ISNULL(CONVERT(VARCHAR,@Invoice_Number_From),'') = '' OR (inv.invoice_num >= @Invoice_Number_From AND inv.invoice_num <= @Invoice_Number_To))
   AND (ISNULL(CONVERT(VARCHAR,@Batch_Id_From),'') = '' OR (batch.Batch_Id >= @Batch_Id_From AND batch.Batch_Id <= @Batch_Id_To))
   AND (ISNULL(CONVERT(VARCHAR,CONVERT(DATE, @P_Invoice_Date_From)),'') = '' OR (prgroup.pay_date >= CONVERT(DATE, @P_Invoice_Date_From) AND prgroup.pay_date <= CONVERT(DATE, @P_Invoice_Date_To)))
   AND (ISNULL(CONVERT(VARCHAR,@Office_Id_From),'') = '' OR (prgroup.Invoice_Office_Id >= @Office_Id_From AND prgroup.Invoice_Office_Id <= @Office_Id_To))
   AND (ISNULL(CONVERT(VARCHAR,@P_Process_Center_Name_From),'') = '' OR (ax.Process_Center_Name >= @P_Process_Center_Name_From AND ax.Process_Center_Name <= @P_Process_Center_Name_To))
   AND (@P_Client_Id IS NULL
                                  OR (clc.client_id IN (SELECT client_id
                                                       FROM   #tmp_client_id_ded)))
                            AND (@P_Project_Id IS NULL
                                  OR (proj.project_id IN (SELECT project_id
                                                          FROM   #tmp_project_id_ded)))
   AND (ISNULL(CONVERT(VARCHAR,@P_Union_Local_Id_From),'') = '' 
			OR (unLoc.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id2))
														  )
   AND (ISNULL(CONVERT(VARCHAR,@P_Union_Id_From),'') = '' 
			OR (unLoc.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id2))
														  )
   AND (ISNULL(CONVERT(VARCHAR,@P_Contract_Id_From),'') = '' 
   OR 
	(hCont.Contract_id IN (SELECT contract_id
                 FROM   #tmp_contract_id2))
   )
   AND (ISNULL(CONVERT(VARCHAR,@P_Contract_Name_From),'') = '' OR (hcont.contract_name >= @P_Contract_Name_From AND hcont.contract_name <= @P_Contract_Name_To))
   AND (ISNULL(CONVERT(VARCHAR,CONVERT(DATE, @P_Check_Date_From)),'') = '' OR (paysht.pay_date >= CONVERT(DATE, @P_Check_Date_From) AND paysht.pay_date <= CONVERT(DATE, @P_Check_Date_To)))
   AND (prgroup.is_sent_to_accounting = 1
   OR
				(
				(@P_Invoice_Group_Id_From IS NOT NULL AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
   OR (@Invoice_Number_From IS NOT NULL AND @Invoice_Number_From = @Invoice_Number_To)
   OR (@Batch_Id_From IS NOT NULL AND @Batch_Id_From = @Batch_Id_To)))
   	 
	 IF OBJECT_ID('tempdb..#tmp_client_id_ded') IS NOT NULL 
		DROP TABLE #tmp_client_id_ded;
	 IF OBJECT_ID('tempdb..#tmp_project_id_ded') IS NOT NULL 
		DROP TABLE #tmp_project_id_ded;


------------------rp_stt_deductions_v2 end----------------------------------------------------------------------

------------------rp_stt_billings_v2 start-----------------------------------------------------------------------  

	  IF OBJECT_ID('tempdb..#tmp_client_id3') IS NOT NULL
        DROP TABLE #tmp_client_id3;

      IF OBJECT_ID('tempdb..#tmp_project_id3') IS NOT NULL
        DROP TABLE #tmp_project_id3;

      CREATE TABLE #tmp_client_id3
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id3 Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id3
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id3 Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql


	IF OBJECT_ID('tempdb..#tmp_union_local_id3') IS NULL
	 CREATE TABLE #tmp_union_local_id3 
	 (
		union_local_id INT
	 )
      SET @Sql='INSERT INTO #tmp_union_local_id3 Select '
               + REPLACE(@P_Union_Local_Id_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql;


          IF OBJECT_ID('tempdb..#tmp_contract_id3') IS NULL
            BEGIN
                CREATE TABLE #tmp_contract_id3
                  (
                     contract_id INT
                  )

                SET @Sql='INSERT INTO #tmp_contract_id3 Select '
                         + REPLACE(@P_Contract_Id_from, ',', ' UNION ALL Select ')

                EXEC sp_executesql
                  @Sql
            END
	  IF @P_Invoice_Group_Id_To IS NULL SET @P_Invoice_Group_Id_To = @P_Invoice_Group_Id_From;
	  IF @P_Invoice_Number_To IS NULL SET @P_Invoice_Number_To = @P_Invoice_Number_From;
	  IF @P_Batch_Id_To IS NULL SET @P_Batch_Id_To = @P_Batch_Id_From;
      /* taxes  */
      INSERT INTO #stt_billings
                  (idtimecard_billing,
                   idtimecard_header,
                   idpay_sheet,
                   pay_sheet_pay_date,
                   idinvoice_group,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   invoice_num,
                   invoice_date,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   tk6_val,
                   tk7_val,
                   tk8_val,
                   tk9_val,
                   tk10_val,
                   tk1_val_fringe,
                   occ_code,
                   occ_description,
                   idfee_type,
                   fee_type,
                   fee_description,
                   idoverhead_type,
                   idtax_type,
                   tax_type,
                   tax_type_overhead_type,
                   tax_type_mastertax_code,
                   tax_type_description,
                   tax_type_state,
                   tax_type_is_employer,
                   tax_type_is_fed,
                   tax_type_is_state,
                   tax_type_is_local,
                   idwc_code,
                   iddeduction_type,
                   deduction_type,
                   deduction_type_description,
                   work_date,
                   work_state,
                   line_type,
                   billing_description,
                   amount,
                   fee_amount,
                   tax_amount,
                   wc_amount,
                   deduction_amount,
                   er_fica,
                   er_medicare,
                   ee_fica,
                   ee_medicare,
                   er_futa,
                   er_suta,
                   ee_futa,
                   ee_suta,
                   idunionlocal,
                   union_id,
                   union_description,
                   idcontract,
                   contract_name,
                   contract_description,
                   contract_type,
                   idproject_employee,
                   ideor_employee,
                   pay_card_is_corp,
                   eor_employee_last_name,
                   eor_employee_first_name,
                   eor_employee_middle_initial,
                   eor_employee_ssn,
                   eor_loan_out_corp_name,
                   eor_loan_out_corp_fed_id,
                   am_employee_num,
                   ideor,
                   eor_corp_code,
                   eor_corp_name,
                   idoffice,
                   process_center_name,
                   office_process_center_name,
                   office_addr_line_1,
                   office_addr_line_2,
                   office_addr_city,
                   office_addr_state,
                   office_addr_zip,
                   office_addr_country,
                   office_phone,
                   idclient,
                   client_name,
                   idproject,
                   proj_name,
                   job_number,
                   idclient_prod_job_num,
                   is_checks_printed,
                   is_sent_to_accounting)
      SELECT     btax.timecard_billing_tax_id AS timecard_billing_id,
                 Tc_Timecard_Header.timecard_header_id,
                 Ps_Pay_Sheet.pay_sheet_id,
                 Ps_Pay_Sheet.pay_date AS pay_sheet_pay_date,
                 Pr_Invoice_Group.invoice_group_id,
                 Tc_Timecard_Header.timecard_header_id AS pay_card_id,
                 pb.batch_id,
                 Pr_Invoice.invoice_id,
                 Pr_Invoice.invoice_num,
                 Pr_Invoice_Group.pay_date AS invoice_date,
                 btax.tk1_val AS TK1_val,
                 btax.tk2_val AS tk2_val,
                 btax.tk3_val AS tk3_val,
                 btax.tk4_val AS tk4_val,
                 btax.tk5_val AS tk5_val,
                 btax.tk6_val AS tk6_val,
                 btax.tk7_val AS tk7_val,
                 btax.tk8_val AS tk8_val,
                 btax.tk9_val AS tk9_val,
                 btax.tk10_val AS tk10_val,
                 btax.tk1_val_fringe AS tk1_val_fringe,
                 Hg_Schedule_Occupation.occ_code,
                 Hg_Schedule_Occupation.description AS occ_description,
                 NULL AS idFeeType,
                 NULL AS fee_type,
                 NULL AS fee_description,
                 NULL AS idoverhead_type,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     NULL
                   ELSE
                     btax.tax_type_id
                 END AS idTax_type,
                 Pr_Tax_Type.tax_type,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     'WC'
                   ELSE
                     Pr_Tax_Type.overhead_type
                 END AS tax_type_overhead_type,
                 Pr_Tax_Type.mastertax_code AS tax_type_mastertax_code,
                 Pr_Tax_Type.description AS tax_type_description,
                 Pr_Tax_Type.state AS tax_type_state,
                 Pr_Tax_Type.is_employer AS tax_type_is_employer,
                 Pr_Tax_Type.is_fed AS tax_type_is_fed,
                 Pr_Tax_Type.is_state AS tax_type_is_state,
                 Pr_Tax_Type.is_local AS tax_type_is_local,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     0
                   ELSE
                     0
                 END AS idwc_code,
                 0 AS deduction_type_id,
                 NULL AS deduction_type,
                 '' AS deduction_type_description,
                 btax.work_date AS work_date,
                 btax.work_state AS work_state,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     'W'
                   ELSE
                     CASE
                       WHEN btax.timecard_billing_tax_id IS NOT NULL THEN
                         'T'
                       ELSE
                         ''
                     END
                 END AS line_type,
                 btax.description AS billing_description,
                 btax.amount AS amount,
                 0 AS fee_amount,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.mastertax_code, '') NOT LIKE '%WA II%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS tax_amount,
                 0 AS wc_amount,
                 0 AS deduction_amount,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%FICA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%MEDI%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_medicare,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%FICA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%MEDI%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%FUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_futa,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%SUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_suta,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%FUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_futa,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%SUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_suta,
                 Ax_Union_Local.union_local_id AS idUnionLocal,
                 Ax_Union_Local.union_id,
                 Ax_Union_Local.description AS union_description,
                 Hg_Contract.contract_id,
                 Hg_Contract.contract_name,
                 Hg_Contract.description AS contract_description,
                 Hg_Contract_Type.contract_type,
                 Ps_Pay_Sheet.project_employee_id AS idproject_employee,
                 Ps_Pay_Sheet.eor_employee_id AS ideor_employee,
                 CASE isnull(Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 Eo_Eor_Employee_Master.last_name AS eor_employee_last_name,
                 Eo_Eor_Employee_Master.first_name AS eor_employee_first_name,
                 Eo_Eor_Employee_Master.middle_initial AS eor_employee_middle_initial,
                 Eo_Eor_Employee_Master.ssn AS eor_employee_ssn,
                 Eo_Eor_Loan_Out_Corp.corp_name AS eor_loan_out_corp_name,
                 Eo_Eor_Loan_Out_Corp.fed_id AS eor_loan_out_corp_fed_id,
                 Em_Employee.am_employee_num AS am_employee_num,
                 Pr_Invoice_Group.eor_id,
                 Aa_Eor.corp_code AS eor_corp_code,
                 Aa_Eor.corp_name AS eor_corp_name,
                 Pr_Invoice_Group.office_id,
                 Ax_Office.process_center_name,
                 Ax_Office.process_center_name AS office_process_center_name,
                 Ax_Office.addr_line_1 AS office_addr_line_1,
                 Ax_Office.addr_line_2 AS office_addr_line_2,
                 Ax_Office.addr_city AS office_addr_city,
                 Ax_Office.addr_state AS office_addr_state,
                 Ax_Office.addr_zip AS office_addr_zip,
                 Ax_Office.addr_country AS office_addr_country,
                 Ax_Office.phone AS office_phone,
                 Pr_Invoice_Group.client_id,
                 cl.client_name,
                 Pr_Invoice_Group.project_id,
                 proj.proj_name,
                 proj.job_number,
                 cpjn.Client_Prod_Job_Num_Id AS client_prod_job_num,
                 Pr_Invoice_Group.is_checks_printed,
                 Pr_Invoice_Group.is_sent_to_accounting
      FROM       CapsPay.Pa_Batch pb
       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                  AND proj.is_deleted = 0
										AND (@P_Project_Id IS NULL OR proj.Project_Id IN (SELECT * FROM #tmp_project_id3))
       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                               AND cl.is_deleted = 0
									  AND (@P_Client_Id IS NULL OR cl.Client_Id IN (SELECT * FROM #tmp_client_id3))
      INNER JOIN CapsPay.Pr_Invoice ON pb.invoice_id = Pr_Invoice.invoice_id
                               AND Pr_Invoice.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ON Pr_Invoice.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                     AND Pr_Invoice_Group.is_deleted = 0
                 AND (@P_Invoice_Date_From IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @P_Invoice_Date_From
                           AND Pr_Invoice_Group.pay_date <= @P_Invoice_Date_To))
      INNER JOIN CapsPay.Tc_Timecard_Header ON pb.batch_id = Tc_Timecard_Header.batch_id
                                       AND Tc_Timecard_Header.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet ON Tc_Timecard_Header.pay_sheet_id = Ps_Pay_Sheet.pay_sheet_id
                                 AND Ps_Pay_Sheet.is_deleted = 0
      INNER JOIN CapsPay.Aa_Eor ON Pr_Invoice_Group.eor_id = Aa_Eor.eor_id
      INNER JOIN CapsPay.Tc_Timecard_Billing_Tax btax ON Tc_Timecard_Header.timecard_header_id = btax.timecard_header_id
                                                 AND btax.is_deleted = 0
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = btax.schedule_occupation_id
      LEFT JOIN  CapsPay.Hg_Schedule ON Hg_Schedule.schedule_id = Hg_Schedule_Occupation.schedule_id
      LEFT JOIN  CapsPay.Hg_Union_Contract ON Hg_Union_Contract.union_contract_id = Hg_Schedule.union_contract_id
      LEFT JOIN  CapsPay.Ax_Union_Local ON Ax_Union_Local.union_local_id = Hg_Union_Contract.union_local_id
      LEFT JOIN  CapsPay.Pr_Tax_Type ON Pr_Tax_Type.tax_type_id = btax.tax_type_id
      LEFT MERGE JOIN  CapsPay.Hg_Contract ON Hg_Contract.contract_id = Hg_Union_Contract.contract_id
      LEFT MERGE JOIN  CapsPay.Hg_Contract_Type ON Hg_Contract.contract_type_id = Hg_Contract_Type.contract_type_id
      LEFT JOIN  CapsPay.Ax_Office ON Pr_Invoice_Group.office_id = Ax_Office.office_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee ON Ps_Pay_Sheet.eor_employee_id = Eo_Eor_Employee.eor_employee_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
      LEFT LOOP JOIN  CapsPay.Eo_Eor_Loan_Out_Corp ON Ps_Pay_Sheet.eor_loan_out_corp_id = Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id
      LEFT LOOP JOIN  CapsPay.Em_Project_Employee ON Ps_Pay_Sheet.project_employee_id = Em_Project_Employee.project_employee_id
      LEFT LOOP JOIN  CapsPay.Em_Employee ON Em_Employee.employee_id = Em_Project_Employee.employee_id
      LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = btax.client_prod_job_num_id
      WHERE      (Aa_Eor.eor_id = @P_Eor_Id)
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (Pr_Invoice_Group.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND Pr_Invoice_Group.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (Pr_Invoice.invoice_id >= @P_Invoice_Id_From
                           AND Pr_Invoice.invoice_id <= @P_Invoice_Id_To))
                 AND (@P_Invoice_Number_From IS NULL
                       OR (Pr_Invoice.invoice_num >= @P_Invoice_Number_From
                           AND Pr_Invoice.invoice_num <= @P_Invoice_Number_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (pb.batch_id >= @P_Batch_Id_From
                           AND pb.batch_id <= @P_Batch_Id_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @P_Invoice_Date_From
                           AND Pr_Invoice_Group.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Office_Id_From IS NULL
                       OR (Pr_Invoice_Group.Invoice_Office_Id >= @P_Office_Id_From
                           AND Pr_Invoice_Group.Invoice_Office_Id <= @P_Office_Id_To))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (Ax_Office.process_center_name >= @P_Process_Center_Name_From
                           AND Ax_Office.process_center_name <= @P_Process_Center_Name_To))
                 AND (@P_Client_Id IS NULL
                       OR (cl.client_id IN (SELECT *
                                                   FROM   #tmp_client_id3)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id3)))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id IN (SELECT union_local_id FROM #tmp_union_local_id3)))
                 AND (@P_Union_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id IN (SELECT union_local_id FROM #tmp_union_local_id3)))
                 AND (@P_Contract_Id_From IS NULL
                       OR (Hg_Contract.contract_id IN (SELECT * FROM #tmp_contract_id3)))
                 AND (@P_Contract_Name_From IS NULL
                       OR (Hg_Contract.contract_name >= @P_Contract_Name_From
                           AND Hg_Contract.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (Ps_Pay_Sheet.pay_date >= @P_Check_Date_From
                           AND Ps_Pay_Sheet.pay_date <= @P_Check_Date_To))
                 AND (Pr_Invoice_Group.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Number_From IS NOT NULL
                                AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))

      /* fees  */
      INSERT INTO #stt_billings
                  (idtimecard_billing,
                   idtimecard_header,
                   idpay_sheet,
                   pay_sheet_pay_date,
                   idinvoice_group,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   invoice_num,
                   invoice_date,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   tk6_val,
                   tk7_val,
                   tk8_val,
                   tk9_val,
                   tk10_val,
                   tk1_val_fringe,
                   occ_code,
                   occ_description,
                   idfee_type,
                   fee_type,
                   fee_description,
                   idoverhead_type,
                   idtax_type,
                   tax_type,
                   tax_type_overhead_type,
                   tax_type_mastertax_code,
                   tax_type_description,
                   tax_type_state,
                   tax_type_is_employer,
                   tax_type_is_fed,
                   tax_type_is_state,
                   tax_type_is_local,
                   idwc_code,
                   iddeduction_type,
                   deduction_type,
                   deduction_type_description,
                   work_date,
                   work_state,
                   line_type,
                   billing_description,
                   amount,
                   fee_amount,
                   tax_amount,
                   wc_amount,
                   deduction_amount,
                   er_fica,
                   er_medicare,
                   ee_fica,
                   ee_medicare,
                   er_futa,
                   er_suta,
                   ee_futa,
                   ee_suta,
                   idunionlocal,
                   union_id,
                   union_description,
                   idcontract,
                   contract_name,
                   contract_description,
                   contract_type,
                   idproject_employee,
                   ideor_employee,
                   pay_card_is_corp,
                   eor_employee_last_name,
                   eor_employee_first_name,
                   eor_employee_middle_initial,
                   eor_employee_ssn,
                   eor_loan_out_corp_name,
                   eor_loan_out_corp_fed_id,
                   am_employee_num,
                   ideor,
                   eor_corp_code,
                   eor_corp_name,
                   idoffice,
                   process_center_name,
                   office_process_center_name,
                   office_addr_line_1,
                   office_addr_line_2,
                   office_addr_city,
                   office_addr_state,
                   office_addr_zip,
                   office_addr_country,
                   office_phone,
                   idclient,
                   client_name,
                   idproject,
                   proj_name,
                   job_number,
                   idclient_prod_job_num,
                   is_checks_printed,
                   is_sent_to_accounting)
      SELECT     bfee.timecard_billing_fee_id AS timecard_billing_id,
                 Tc_Timecard_Header.timecard_header_id,
                 Ps_Pay_Sheet.pay_sheet_id,
                 Ps_Pay_Sheet.pay_date AS pay_sheet_pay_date,
                 Pr_Invoice_Group.invoice_group_id,
                 Tc_Timecard_Header.timecard_header_id AS pay_card_id,
                 pb.batch_id,
                 Pr_Invoice.invoice_id,
                 Pr_Invoice.invoice_num,
                 Pr_Invoice_Group.pay_date AS invoice_date,
                 bfee.tk1_val AS TK1_val,
                 bfee.tk2_val AS tk2_val,
                 bfee.tk3_val AS tk3_val,
                 bfee.tk4_val AS tk4_val,
                 bfee.tk5_val AS tk5_val,
                 bfee.tk6_val AS tk6_val,
                 bfee.tk7_val AS tk7_val,
                 bfee.tk8_val AS tk8_val,
                 bfee.tk9_val AS tk9_val,
                 bfee.tk10_val AS tk10_val,
                 bfee.tk1_val_fringe AS tk1_val_fringe,
                 Hg_Schedule_Occupation.occ_code,
                 Hg_Schedule_Occupation.description AS occ_description,
                 bfee.fee_type_id AS idFeeType,
                 Cf_Fee_Type.fee_type,
                 Cf_Fee_Type.description AS fee_description,
                 Cf_Fee_Type.overhead_type_id AS idoverhead_type,
                 0 AS idTax_type,
                 NULL AS tax_type,
                 NULL AS tax_type_overhead_type,
                 NULL AS tax_type_mastertax_code,
                 NULL AS tax_type_description,
                 NULL AS tax_type_state,
                 0 AS tax_type_is_employer,
                 0 AS tax_type_is_fed,
                 0 AS tax_type_is_state,
                 0 AS tax_type_is_local,
                 NULL AS idwc_code,
                 NULL AS deduction_type_id,
                 NULL AS deduction_type,
                 NULL AS deduction_type_description,
                 bfee.work_date AS work_date,
                 bfee.work_state AS work_state,
                 bfee.line_type AS line_type,
                 bfee.description AS billing_description,
                 bfee.amount AS amount,
                 (CASE
                    WHEN bfee.fee_type_id IS NOT NULL THEN
                      isnull(bfee.amount, 0)
                    ELSE
                      0
                  END) AS fee_amount,
                 0 AS tax_amount,
                 0 AS wc_amount,
                 0 AS deduction_amount,
                 0 AS er_fica,
                 0 AS er_medicare,
                 0 AS ee_fica,
                 0 AS ee_fica,
                 0 AS er_futa,
                 0 er_suta,
                 0 AS ee_futa,
                 0 AS ee_suta,
                 Ax_Union_Local.union_local_id AS idUnionLocal,
                 Ax_Union_Local.union_id,
                 Ax_Union_Local.description AS union_description,
                 Hg_Contract.contract_id,
                 Hg_Contract.contract_name,
                 Hg_Contract.description AS contract_description,
                 Hg_Contract_Type.contract_type,
                 Ps_Pay_Sheet.project_employee_id AS idproject_employee,
                 Ps_Pay_Sheet.eor_employee_id AS ideor_employee,
                 CASE isnull(Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 Eo_Eor_Employee_Master.last_name AS eor_employee_last_name,
                 Eo_Eor_Employee_Master.first_name AS eor_employee_first_name,
                 Eo_Eor_Employee_Master.middle_initial AS eor_employee_middle_initial,
                 Eo_Eor_Employee_Master.ssn AS eor_employee_ssn,
                 Eo_Eor_Loan_Out_Corp.corp_name AS eor_loan_out_corp_name,
                 Eo_Eor_Loan_Out_Corp.fed_id AS eor_loan_out_corp_fed_id,
                 Em_Employee.am_employee_num AS am_employee_num,
                 Pr_Invoice_Group.eor_id,
                 Aa_Eor.corp_code AS eor_corp_code,
                 Aa_Eor.corp_name AS eor_corp_name,
                 Pr_Invoice_Group.office_id,
                 Ax_Office.process_center_name,
                 Ax_Office.process_center_name AS office_process_center_name,
                 Ax_Office.addr_line_1 AS office_addr_line_1,
                 Ax_Office.addr_line_2 AS office_addr_line_2,
                 Ax_Office.addr_city AS office_addr_city,
                 Ax_Office.addr_state AS office_addr_state,
                 Ax_Office.addr_zip AS office_addr_zip,
                 Ax_Office.addr_country AS office_addr_country,
                 Ax_Office.phone AS office_phone,
                 Pr_Invoice_Group.client_id,
                 cl.client_name,
                 Pr_Invoice_Group.project_id,
                 proj.proj_name,
                 proj.job_number,
                 cpjn.Client_Prod_Job_Num_Id AS client_prod_job_num,
                 Pr_Invoice_Group.is_checks_printed,
                 Pr_Invoice_Group.is_sent_to_accounting
      FROM       CapsPay.Pa_Batch pb
       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                  AND proj.is_deleted = 0
										AND (@P_Project_Id IS NULL OR proj.Project_Id IN (SELECT * FROM #tmp_project_id3))
       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                               AND cl.is_deleted = 0
									  AND (@P_Client_Id IS NULL OR cl.Client_Id IN (SELECT * FROM #tmp_client_id3))
      INNER JOIN CapsPay.Pr_Invoice ON pb.invoice_id = Pr_Invoice.invoice_id
                               AND Pr_Invoice.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ON Pr_Invoice.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                     AND Pr_Invoice_Group.is_deleted = 0
                 AND (@P_Invoice_Date_From IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @P_Invoice_Date_From
                           AND Pr_Invoice_Group.pay_date <= @P_Invoice_Date_To))
      INNER JOIN CapsPay.Tc_Timecard_Header ON pb.batch_id = Tc_Timecard_Header.batch_id
                                       AND Tc_Timecard_Header.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet ON Tc_Timecard_Header.pay_sheet_id = Ps_Pay_Sheet.pay_sheet_id
                                 AND Ps_Pay_Sheet.is_deleted = 0
      INNER JOIN CapsPay.Aa_Eor ON Pr_Invoice_Group.eor_id = Aa_Eor.eor_id
      INNER JOIN Capspay.Tc_Timecard_Billing_Fee bfee ON Tc_Timecard_Header.timecard_header_id = bfee.timecard_header_id
                                                         AND bfee.is_deleted = 0
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = bfee.schedule_occupation_id
      LEFT JOIN  CapsPay.Hg_Schedule ON Hg_Schedule.schedule_id = Hg_Schedule_Occupation.schedule_id
      LEFT JOIN  CapsPay.Hg_Union_Contract ON Hg_Union_Contract.union_contract_id = Hg_Schedule.union_contract_id
      LEFT JOIN  CapsPay.Ax_Union_Local ON Ax_Union_Local.union_local_id = Hg_Union_Contract.union_local_id
      LEFT JOIN  CapsPay.Cf_Fee_Type ON Cf_Fee_Type.fee_type_id = bfee.fee_type_id
      LEFT MERGE JOIN  CapsPay.Hg_Contract ON Hg_Contract.contract_id = Hg_Union_Contract.contract_id
      LEFT MERGE JOIN  CapsPay.Hg_Contract_Type ON Hg_Contract.contract_type_id = Hg_Contract_Type.contract_type_id
      LEFT JOIN  CapsPay.Ax_Office ON Pr_Invoice_Group.office_id = Ax_Office.office_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee ON Ps_Pay_Sheet.eor_employee_id = Eo_Eor_Employee.eor_employee_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
      LEFT LOOP JOIN  CapsPay.Eo_Eor_Loan_Out_Corp ON Ps_Pay_Sheet.eor_loan_out_corp_id = Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id
      LEFT LOOP JOIN  CapsPay.Em_Project_Employee ON Ps_Pay_Sheet.project_employee_id = Em_Project_Employee.project_employee_id
      LEFT LOOP JOIN  CapsPay.Em_Employee ON Em_Employee.employee_id = Em_Project_Employee.employee_id
      LEFT LOOP JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = bfee.client_prod_job_num_id
      WHERE      (Aa_Eor.eor_id = @P_Eor_Id)
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (Pr_Invoice_Group.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND Pr_Invoice_Group.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (Pr_Invoice.invoice_id >= @P_Invoice_Id_From
                           AND Pr_Invoice.invoice_id <= @P_Invoice_Id_To))
                 AND (@P_Invoice_Number_From IS NULL
                       OR (Pr_Invoice.invoice_num >= @P_Invoice_Number_From
                           AND Pr_Invoice.invoice_num <= @P_Invoice_Number_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (pb.batch_id >= @P_Batch_Id_From
                           AND pb.batch_id <= @P_Batch_Id_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @P_Invoice_Date_From
                           AND Pr_Invoice_Group.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Office_Id_From IS NULL
                       OR (Pr_Invoice_Group.Invoice_Office_Id >= @P_Office_Id_From
                           AND Pr_Invoice_Group.Invoice_Office_Id <= @P_Office_Id_To))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (Ax_Office.process_center_name >= @P_Process_Center_Name_From
                           AND Ax_Office.process_center_name <= @P_Process_Center_Name_To))
                 AND (@P_Client_Id IS NULL
                       OR (cl.client_id IN (SELECT *
                                                   FROM   #tmp_client_id3)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id3)))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id in (select union_local_id FROM #tmp_union_local_id3)))
                 AND (@P_Union_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id in (select union_local_id FROM #tmp_union_local_id3)))
                 AND (@P_Contract_Id_From IS NULL
                       OR (Hg_Contract.contract_id IN (SELECT * FROM #tmp_contract_id3)))
                 AND (@P_Contract_Name_From IS NULL
                       OR (Hg_Contract.contract_name >= @P_Contract_Name_From
                           AND Hg_Contract.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (Ps_Pay_Sheet.pay_date >= @P_Check_Date_From
                           AND Ps_Pay_Sheet.pay_date <= @P_Check_Date_To))
                 AND (Pr_Invoice_Group.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Number_From IS NOT NULL
                                AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))

      /* workers comp */
      INSERT INTO #stt_billings
                  (idtimecard_billing,
                   idtimecard_header,
                   idpay_sheet,
                   pay_sheet_pay_date,
                   idinvoice_group,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   invoice_num,
                   invoice_date,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   tk6_val,
                   tk7_val,
                   tk8_val,
                   tk9_val,
                   tk10_val,
                   tk1_val_fringe,
                   occ_code,
                   occ_description,
                   idfee_type,
                   fee_type,
                   fee_description,
                   idoverhead_type,
                   idtax_type,
                   tax_type,
                   tax_type_overhead_type,
                   tax_type_mastertax_code,
                   tax_type_description,
                   tax_type_state,
                   tax_type_is_employer,
                   tax_type_is_fed,
                   tax_type_is_state,
                   tax_type_is_local,
                   idwc_code,
                   iddeduction_type,
                   deduction_type,
                   deduction_type_description,
                   work_date,
                   work_state,
                   line_type,
                   billing_description,
                   amount,
                   fee_amount,
                   tax_amount,
                   wc_amount,
                   deduction_amount,
                   er_fica,
                   er_medicare,
                   ee_fica,
                   ee_medicare,
                   er_futa,
                   er_suta,
                   ee_futa,
                   ee_suta,
                   idunionlocal,
                   union_id,
                   union_description,
                   idcontract,
                   contract_name,
                   contract_description,
                   contract_type,
                   idproject_employee,
                   ideor_employee,
                   pay_card_is_corp,
                   eor_employee_last_name,
                   eor_employee_first_name,
                   eor_employee_middle_initial,
                   eor_employee_ssn,
                   eor_loan_out_corp_name,
                   eor_loan_out_corp_fed_id,
                   am_employee_num,
                   ideor,
                   eor_corp_code,
                   eor_corp_name,
                   idoffice,
                   process_center_name,
                   office_process_center_name,
                   office_addr_line_1,
                   office_addr_line_2,
                   office_addr_city,
                   office_addr_state,
                   office_addr_zip,
                   office_addr_country,
                   office_phone,
                   idclient,
                   client_name,
                   idproject,
                   proj_name,
                   job_number,
                   idclient_prod_job_num,
                   is_checks_printed,
                   is_sent_to_accounting)
			    
      SELECT     bwc.Timecard_Billing_Workers_Comp_Id AS timecard_billing_id,
                 Tc_Timecard_Header.timecard_header_id,
                 Ps_Pay_Sheet.pay_sheet_id,
                 Ps_Pay_Sheet.pay_date AS pay_sheet_pay_date,
                 Pr_Invoice_Group.invoice_group_id,
                 Tc_Timecard_Header.timecard_header_id AS pay_card_id,
                 pb.batch_id,
                 Pr_Invoice.invoice_id,
                 Pr_Invoice.invoice_num,
                 Pr_Invoice_Group.pay_date AS invoice_date,
                 bwc.tk1_val AS TK1_val,
                 bwc.tk2_val AS tk2_val,
                 bwc.tk3_val AS tk3_val,
                 bwc.tk4_val AS tk4_val,
                 bwc.tk5_val AS tk5_val,
                 bwc.tk6_val AS tk6_val,
                 bwc.tk7_val AS tk7_val,
                 bwc.tk8_val AS tk8_val,
                 bwc.tk9_val AS tk9_val,
                 bwc.tk10_val AS tk10_val,
                 bwc.tk1_val_fringe AS tk1_val_fringe,
                 Hg_Schedule_Occupation.occ_code,
                 Hg_Schedule_Occupation.description AS occ_description,
                 NULL AS idFeeType,			  
                 '' AS fee_type,
                 '' AS fee_description,
                 NULL AS idoverhead_type,
                 NULL AS idTax_type,
                 '' AS tax_type,
                 NULL AS tax_type_overhead_type,
                 '' AS tax_type_mastertax_code,
                 '' AS tax_type_description,
                 '' AS tax_type_state,
                 0 AS tax_type_is_employer,
                 0 AS tax_type_is_fed,
                 0 AS tax_type_is_state,
                 0 AS tax_type_is_local,
                 bwc.wc_code_id AS idwc_code,
                 NULL AS deduction_type_id,
                 '' AS deduction_type,
                 '' AS deduction_type_description,
                 ISNULL(bwc.work_date, pb.work_start_date) AS work_date,
                 ISNULL(bwc.work_state, '') AS work_state,
                 'W' AS line_type,
                 iif(LEN(RTRIM(LTRIM(isnull(bwc.description, '')))) = 0, 'WC', bwc.description) AS billing_description,
                 ISNULL(bwc.amount, 0) AS amount,
                 0.00 AS fee_amount,
                 0.00 AS tax_amount,
                 ISNULL(bwc.amount, 0) AS wc_amount,
                 0.00 AS deduction_amount,
                 0.00 AS er_fica,
                 0.00 AS er_medicare,
                 0.00 AS ee_fica,
                 0.00 AS ee_fica,
                 0.00 AS er_futa,
                 0.00 AS er_suta,
                 0.00 AS ee_futa,
                 0.00 AS ee_suta,
                 Ax_Union_Local.union_local_id AS idUnionLocal,
                 --	tc_timecard_header.union_id,
                 Ax_Union_Local.union_id,
                 Ax_Union_Local.description AS union_description,
                 Hg_Contract.contract_id,
                 Hg_Contract.contract_name,
                 Hg_Contract.description AS contract_description,
                 Hg_Contract_Type.contract_type,
                 Ps_Pay_Sheet.project_employee_id AS idproject_employee,
                 Ps_Pay_Sheet.eor_employee_id AS ideor_employee,
                 CASE isnull(Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 Eo_Eor_Employee_Master.last_name AS eor_employee_last_name,
                 Eo_Eor_Employee_Master.first_name AS eor_employee_first_name,
                 Eo_Eor_Employee_Master.middle_initial AS eor_employee_middle_initial,
                 Eo_Eor_Employee_Master.ssn AS eor_employee_ssn,
                 Eo_Eor_Loan_Out_Corp.corp_name AS eor_loan_out_corp_name,
                 Eo_Eor_Loan_Out_Corp.fed_id AS eor_loan_out_corp_fed_id,
                 Em_Employee.am_employee_num AS am_employee_num,
                 Pr_Invoice_Group.eor_id,
                 Aa_Eor.corp_code AS eor_corp_code,
                 Aa_Eor.corp_name AS eor_corp_name,
                 Pr_Invoice_Group.office_id,
                 Ax_Office.process_center_name,
                 Ax_Office.process_center_name AS office_process_center_name,
                 Ax_Office.addr_line_1 AS office_addr_line_1,
                 Ax_Office.addr_line_2 AS office_addr_line_2,
                 Ax_Office.addr_city AS office_addr_city,
                 Ax_Office.addr_state AS office_addr_state,
                 Ax_Office.addr_zip AS office_addr_zip,
                 Ax_Office.addr_country AS office_addr_country,
                 Ax_Office.phone AS office_phone,
                 Pr_Invoice_Group.client_id,
                 cl.client_name,
                 Pr_Invoice_Group.project_id,
                 proj.proj_name,
                 proj.job_number,
                 cpjn.Client_Prod_Job_Num_Id AS client_prod_job_num,
                 Pr_Invoice_Group.is_checks_printed,
                 Pr_Invoice_Group.is_sent_to_accounting
      FROM       CapsPay.Pa_Batch pb
       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                  AND proj.is_deleted = 0
										AND (@P_Project_Id IS NULL OR proj.Project_Id IN (SELECT * FROM #tmp_project_id3))
       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                               AND cl.is_deleted = 0
									  AND (@P_Client_Id IS NULL OR cl.Client_Id IN (SELECT * FROM #tmp_client_id3))
      INNER JOIN CapsPay.Pr_Invoice ON pb.invoice_id = Pr_Invoice.invoice_id
                               AND Pr_Invoice.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ON Pr_Invoice.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                     AND Pr_Invoice_Group.is_deleted = 0
                 AND (@P_Invoice_Date_From IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @P_Invoice_Date_From
                           AND Pr_Invoice_Group.pay_date <= @P_Invoice_Date_To))
      INNER JOIN CapsPay.Tc_Timecard_Header ON pb.batch_id = Tc_Timecard_Header.batch_id
                                       AND Tc_Timecard_Header.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet ON Tc_Timecard_Header.pay_sheet_id = Ps_Pay_Sheet.pay_sheet_id 
                                 AND Ps_Pay_Sheet.is_deleted = 0
      INNER JOIN CapsPay.Aa_Eor ON Pr_Invoice_Group.eor_id = Aa_Eor.eor_id
      INNER JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp bwc ON Tc_Timecard_Header.timecard_header_id = bwc.timecard_header_id
                                                         AND bwc.is_deleted = 0
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = bwc.schedule_occupation_id
      LEFT JOIN  CapsPay.Hg_Schedule ON Hg_Schedule.schedule_id = Hg_Schedule_Occupation.schedule_id
      LEFT JOIN  CapsPay.Hg_Union_Contract ON Hg_Union_Contract.union_contract_id = Hg_Schedule.union_contract_id
      LEFT JOIN  CapsPay.Ax_Union_Local ON Ax_Union_Local.union_local_id = Hg_Union_Contract.union_local_id
      LEFT MERGE JOIN  CapsPay.Hg_Contract ON Hg_Contract.contract_id = Hg_Union_Contract.contract_id
      LEFT MERGE JOIN  CapsPay.Hg_Contract_Type ON Hg_Contract.contract_type_id = Hg_Contract_Type.contract_type_id
      LEFT JOIN  CapsPay.Ax_Office ON Pr_Invoice_Group.office_id = Ax_Office.office_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee ON Ps_Pay_Sheet.eor_employee_id = Eo_Eor_Employee.eor_employee_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
      LEFT LOOP JOIN  CapsPay.Eo_Eor_Loan_Out_Corp ON Ps_Pay_Sheet.eor_loan_out_corp_id = Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id
      LEFT LOOP JOIN  CapsPay.Em_Project_Employee ON Ps_Pay_Sheet.project_employee_id = Em_Project_Employee.project_employee_id
      LEFT LOOP JOIN  CapsPay.Em_Employee ON Em_Employee.employee_id = Em_Project_Employee.employee_id
      LEFT LOOP JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = ISNULL(bwc.client_prod_job_num_id, NULL)
      WHERE      (Aa_Eor.eor_id = @P_Eor_Id)
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (Pr_Invoice_Group.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND Pr_Invoice_Group.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (Pr_Invoice.invoice_id >= @P_Invoice_Id_From
                           AND Pr_Invoice.invoice_id <= @P_Invoice_Id_To))
                 AND (@P_Invoice_Number_From IS NULL
                       OR (Pr_Invoice.invoice_num >= @P_Invoice_Number_From
                           AND Pr_Invoice.invoice_num <= @P_Invoice_Number_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (pb.batch_id >= @P_Batch_Id_From
                           AND pb.batch_id <= @P_Batch_Id_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @P_Invoice_Date_From
                           AND Pr_Invoice_Group.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Office_Id_From IS NULL
                       OR (Pr_Invoice_Group.Invoice_Office_Id >= @P_Office_Id_From
                           AND Pr_Invoice_Group.Invoice_Office_Id <= @P_Office_Id_To))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (Ax_Office.process_center_name >= @P_Process_Center_Name_From
                           AND Ax_Office.process_center_name <= @P_Process_Center_Name_To))
                 AND (@P_Client_Id IS NULL
                       OR (cl.client_id IN (SELECT *
                                                   FROM   #tmp_client_id3)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id3)))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id IN (select union_local_id FROM #tmp_union_local_id3)))
                 AND (@P_Union_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id IN (select union_local_id FROM #tmp_union_local_id3)))
                 AND (@P_Contract_Id_From IS NULL
                       OR (Hg_Contract.contract_id IN (SELECT * FROM #tmp_contract_id3)))
                 AND (@P_Contract_Name_From IS NULL
                       OR (Hg_Contract.contract_name >= @P_Contract_Name_From
                           AND Hg_Contract.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (Ps_Pay_Sheet.pay_date >= @P_Check_Date_From
                           AND Ps_Pay_Sheet.pay_date <= @P_Check_Date_To))
                 AND (Pr_Invoice_Group.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Number_From IS NOT NULL
                                AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))

      /* billing deductions */
      INSERT INTO #stt_billings
                  (idtimecard_billing,
                   idtimecard_header,
                   idpay_sheet,
                   pay_sheet_pay_date,
                   idinvoice_group,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   invoice_num,
                   invoice_date,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   tk6_val,
                   tk7_val,
                   tk8_val,
                   tk9_val,
                   tk10_val,
                   tk1_val_fringe,
                   occ_code,
                   occ_description,
                   idfee_type,
                   fee_type,
                   fee_description,
                   idoverhead_type,
                   idtax_type,
                   tax_type,
                   tax_type_overhead_type,
                   tax_type_mastertax_code,
                   tax_type_description,
                   tax_type_state,
                   tax_type_is_employer,
                   tax_type_is_fed,
                   tax_type_is_state,
                   tax_type_is_local,
                   idwc_code,
                   iddeduction_type,
                   deduction_type,
                   deduction_type_description,
                   work_date,
                   work_state,
                   line_type,
                   billing_description,
                   amount,
                   fee_amount,
                   tax_amount,
                   wc_amount,
                   deduction_amount,
                   er_fica,
                   er_medicare,
                   ee_fica,
                   ee_medicare,
                   er_futa,
                   er_suta,
                   ee_futa,
                   ee_suta,
                   idunionlocal,
                   union_id,
                   union_description,
                   idcontract,
                   contract_name,
                   contract_description,
                   contract_type,
                   idproject_employee,
                   ideor_employee,
                   pay_card_is_corp,
                   eor_employee_last_name,
                   eor_employee_first_name,
                   eor_employee_middle_initial,
                   eor_employee_ssn,
                   eor_loan_out_corp_name,
                   eor_loan_out_corp_fed_id,
                   am_employee_num,
                   ideor,
                   eor_corp_code,
                   eor_corp_name,
                   idoffice,
                   process_center_name,
                   office_process_center_name,
                   office_addr_line_1,
                   office_addr_line_2,
                   office_addr_city,
                   office_addr_state,
                   office_addr_zip,
                   office_addr_country,
                   office_phone,
                   idclient,
                   client_name,
                   idproject,
                   proj_name,
                   job_number,
                   idclient_prod_job_num,
                   is_checks_printed,
                   is_sent_to_accounting)
      SELECT     ded.timecard_billing_deduction_id AS timecard_billing_id,
                 Tc_Timecard_Header.timecard_header_id,
                 Ps_Pay_Sheet.pay_sheet_id,
                 Ps_Pay_Sheet.pay_date AS pay_sheet_pay_date,
                 Pr_Invoice_Group.invoice_group_id,
                 Tc_Timecard_Header.timecard_header_id AS pay_card_id,
                 pb.batch_id,
                 Pr_Invoice.invoice_id,
                 Pr_Invoice.invoice_num,
                 Pr_Invoice_Group.pay_date AS invoice_date,
                 ded.tk1_val AS TK1_val,
                 ded.tk2_val AS tk2_val,
                 ded.tk3_val AS tk3_val,
                 ded.tk4_val AS tk4_val,
                 ded.tk5_val AS tk5_val,
                 ded.tk6_val AS tk6_val,
                 ded.tk7_val AS tk7_val,
                 ded.tk8_val AS tk8_val,
                 ded.tk9_val AS tk9_val,
                 ded.tk10_val AS tk10_val,
                 ISNULL(ded.tk1_val, ded.tk1_val_fringe) AS tk1_val_fringe,
                 Hg_Schedule_Occupation.occ_code,
                 Hg_Schedule_Occupation.description AS occ_description,
                 NULL AS idFeeType,
                 '' AS fee_type,
                 '' AS fee_description,
                 NULL AS idoverhead_type,
                 NULL AS idTax_type,
                 '' AS tax_type,
                 NULL AS tax_type_overhead_type,
                 '' AS tax_type_mastertax_code,
                 '' AS tax_type_description,
                 '' AS tax_type_state,
                 0 AS tax_type_is_employer,
                 0 AS tax_type_is_fed,
                 0 AS tax_type_is_state,
                 0 AS tax_type_is_local,
                 NULL AS idwc_code,
                 Pr_Deduction_Type.deduction_type_id AS deduction_type_id,
                 Pr_Deduction_Type.deduction_type AS deduction_type,
                 Pr_Deduction_Type.description AS deduction_type_description,
                 ISNULL(ded.work_date, pb.work_start_date) AS work_date,
                 ISNULL(ded.work_state, '') AS work_state,
                 'D' AS line_type,
                 iif(LEN(RTRIM(LTRIM(isnull(ded.description, '')))) = 0, 'DEDUCTION', ded.description) AS billing_description,
                 ISNULL(ded.amount, 0) AS amount,
                 0.00 AS fee_amount,
                 0.00 AS tax_amount,
                 0.00 AS wc_amount,
                 ISNULL(ded.amount, 0) AS deduction_amount,
                 0.00 AS er_fica,
                 0.00 AS er_medicare,
                 0.00 AS ee_fica,
                 0.00 AS ee_fica,
                 0.00 AS er_futa,
                 0.00 AS er_suta,
                 0.00 AS ee_futa,
                 0.00 AS ee_suta,
                 Ax_Union_Local.union_local_id AS idUnionLocal,
                 Ax_Union_Local.union_id,
                 Ax_Union_Local.description AS union_description,
                 Hg_Contract.contract_id,
                 Hg_Contract.contract_name,
                 Hg_Contract.description AS contract_description,
                 Hg_Contract_Type.contract_type,
                 Ps_Pay_Sheet.project_employee_id AS idproject_employee,
                 Ps_Pay_Sheet.eor_employee_id AS ideor_employee,
                 CASE isnull(Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 Eo_Eor_Employee_Master.last_name AS eor_employee_last_name,
                 Eo_Eor_Employee_Master.first_name AS eor_employee_first_name,
                 Eo_Eor_Employee_Master.middle_initial AS eor_employee_middle_initial,
                 Eo_Eor_Employee_Master.ssn AS eor_employee_ssn,
                 Eo_Eor_Loan_Out_Corp.corp_name AS eor_loan_out_corp_name,
                 Eo_Eor_Loan_Out_Corp.fed_id AS eor_loan_out_corp_fed_id,
                 Em_Employee.am_employee_num AS am_employee_num,
                 Pr_Invoice_Group.eor_id,
                 Aa_Eor.corp_code AS eor_corp_code,
                 Aa_Eor.corp_name AS eor_corp_name,
                 Pr_Invoice_Group.office_id,
                 Ax_Office.process_center_name,
                 Ax_Office.process_center_name AS office_process_center_name,
                 Ax_Office.addr_line_1 AS office_addr_line_1,
                 Ax_Office.addr_line_2 AS office_addr_line_2,
                 Ax_Office.addr_city AS office_addr_city,
                 Ax_Office.addr_state AS office_addr_state,
                 Ax_Office.addr_zip AS office_addr_zip,
                 Ax_Office.addr_country AS office_addr_country,
                 Ax_Office.phone AS office_phone,
                 Pr_Invoice_Group.client_id,
                 cl.client_name,
                 Pr_Invoice_Group.project_id,
                 proj.proj_name,
                 proj.job_number,
                 cpjn.Client_Prod_Job_Num_Id AS client_prod_job_num,
                 Pr_Invoice_Group.is_checks_printed,
                 Pr_Invoice_Group.is_sent_to_accounting
      FROM       CapsPay.Pa_Batch pb
       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                  AND proj.is_deleted = 0
										AND (@P_Project_Id IS NULL OR proj.Project_Id IN (SELECT * FROM #tmp_project_id3))
       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                               AND cl.is_deleted = 0
									  AND (@P_Client_Id IS NULL OR cl.Client_Id IN (SELECT * FROM #tmp_client_id3))
      INNER JOIN CapsPay.Pr_Invoice ON pb.invoice_id = Pr_Invoice.invoice_id
                               AND Pr_Invoice.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ON Pr_Invoice.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                     AND Pr_Invoice_Group.is_deleted = 0
                 AND (@P_Invoice_Date_From IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @P_Invoice_Date_From
                           AND Pr_Invoice_Group.pay_date <= @P_Invoice_Date_To))
      INNER JOIN CapsPay.Tc_Timecard_Header ON pb.batch_id = Tc_Timecard_Header.batch_id
                                       AND Tc_Timecard_Header.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet ON Tc_Timecard_Header.pay_sheet_id = Ps_Pay_Sheet.pay_sheet_id 
                                 AND Ps_Pay_Sheet.is_deleted = 0
      INNER JOIN CapsPay.Aa_Eor ON Pr_Invoice_Group.eor_id = Aa_Eor.eor_id
      INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction ded ON Tc_Timecard_Header.timecard_header_id = ded.timecard_header_id
                                                      AND ded.is_deleted = 0
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = ded.schedule_occupation_id
      LEFT JOIN  CapsPay.Hg_Schedule ON Hg_Schedule.schedule_id = Hg_Schedule_Occupation.schedule_id
      LEFT JOIN  CapsPay.Hg_Union_Contract ON Hg_Union_Contract.union_contract_id = Hg_Schedule.union_contract_id
      LEFT JOIN  CapsPay.Ax_Union_Local ON Ax_Union_Local.union_local_id = Hg_Union_Contract.union_local_id
      LEFT JOIN  CapsPay.Pr_Deduction_Type ON Pr_Deduction_Type.deduction_type_id = ded.deduction_type_id
      LEFT MERGE JOIN  CapsPay.Hg_Contract ON Hg_Contract.contract_id = Hg_Union_Contract.contract_id
      LEFT MERGE JOIN  CapsPay.Hg_Contract_Type ON Hg_Contract.contract_type_id = Hg_Contract_Type.contract_type_id
      LEFT JOIN  CapsPay.Ax_Office ON Pr_Invoice_Group.office_id = Ax_Office.office_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee ON Ps_Pay_Sheet.eor_employee_id = Eo_Eor_Employee.eor_employee_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
      LEFT LOOP JOIN  CapsPay.Eo_Eor_Loan_Out_Corp ON Ps_Pay_Sheet.eor_loan_out_corp_id = Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id
      LEFT LOOP JOIN  CapsPay.Em_Project_Employee ON Ps_Pay_Sheet.project_employee_id = Em_Project_Employee.project_employee_id
      LEFT LOOP JOIN  CapsPay.Em_Employee ON Em_Employee.employee_id = Em_Project_Employee.employee_id
      LEFT LOOP JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = ISNULL(ded.client_prod_job_num_id, NULL)
      WHERE      (Aa_Eor.eor_id = @P_Eor_Id)
                 AND (@P_Invoice_Group_Id_From IS NULL
                       OR (Pr_Invoice_Group.invoice_group_id >= @P_Invoice_Group_Id_From
                           AND Pr_Invoice_Group.invoice_group_id <= @P_Invoice_Group_Id_To))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (Pr_Invoice.invoice_id >= @P_Invoice_Id_From
                           AND Pr_Invoice.invoice_id <= @P_Invoice_Id_To))
                 AND (@P_Invoice_Number_From IS NULL
                       OR (Pr_Invoice.invoice_num >= @P_Invoice_Number_From
                           AND Pr_Invoice.invoice_num <= @P_Invoice_Number_To))
                 AND (@P_Batch_Id_From IS NULL
                       OR (pb.batch_id >= @P_Batch_Id_From
                           AND pb.batch_id <= @P_Batch_Id_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @P_Invoice_Date_From
                           AND Pr_Invoice_Group.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Office_Id_From IS NULL
                       OR (Pr_Invoice_Group.Invoice_Office_Id >= @P_Office_Id_From
                           AND Pr_Invoice_Group.Invoice_Office_Id <= @P_Office_Id_To))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (Ax_Office.process_center_name >= @P_Process_Center_Name_From
                           AND Ax_Office.process_center_name <= @P_Process_Center_Name_To))
                 AND (@P_Client_Id IS NULL
                       OR (cl.client_id IN (SELECT *
                                                   FROM   #tmp_client_id3)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id3)))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id IN (SELECT union_local_id FROM #tmp_union_local_id3)))
                 AND (@P_Union_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id IN (SELECT union_local_id FROM #tmp_union_local_id3)))
                 AND (@P_Contract_Id_From IS NULL
                       OR (Hg_Contract.contract_id IN (SELECT * FROM #tmp_contract_id3)))
                 AND (@P_Contract_Name_From IS NULL
                       OR (Hg_Contract.contract_name >= @P_Contract_Name_From
                           AND Hg_Contract.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (Ps_Pay_Sheet.pay_date >= @P_Check_Date_From
                           AND Ps_Pay_Sheet.pay_date <= @P_Check_Date_To))
                 AND (Pr_Invoice_Group.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Number_From IS NOT NULL
                                AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))

      IF OBJECT_ID('tempdb..#tmpBillingFeesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingfeescostcodes

      SELECT DISTINCT
             idfee_type,
             idbatch,
             tk1_val_fringe
      INTO   #tmpbillingfeescostcodes
      FROM   #stt_billings
      WHERE  isnull(tk1_val_fringe, '') != ''

      UPDATE #stt_billings
      SET    tk1_val_fringe = #tmpbillingfeescostcodes.tk1_val_fringe
      FROM   #stt_billings
             JOIN #tmpbillingfeescostcodes ON #stt_Billings.idbatch = #tmpbillingfeescostcodes.idbatch
                                              AND #stt_Billings.idfee_type = #tmpbillingfeescostcodes.idfee_type
      WHERE  isnull(#stt_Billings.tk1_val_fringe, '') = ''
             AND #stt_Billings.idfee_type IS NOT NULL

      IF OBJECT_ID('tempdb..#tmpBillingFeesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingfeescostcodes

      /* 2.)  fix tax lines */
      IF OBJECT_ID('tempdb..#tmpBillingTaxesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingtaxescostcodes

      SELECT DISTINCT
             idtax_type,
             idbatch,
             tk1_val_fringe
      INTO   #tmpbillingtaxescostcodes
      FROM   #stt_billings
      WHERE  isnull(tk1_val_fringe, '') != ''

	   CREATE NONCLUSTERED INDEX IX_#stt_billings_idtax_type
	   ON [dbo].[#stt_billings] ([idtax_type])
	   INCLUDE ([idbatch],[tk1_val_fringe]);

      UPDATE #stt_billings
      SET    tk1_val_fringe = #tmpbillingtaxescostcodes.tk1_val_fringe
      FROM   #stt_billings
             JOIN #tmpbillingtaxescostcodes ON #stt_Billings.idbatch = #tmpbillingtaxescostcodes.idbatch
                                               AND #stt_Billings.idtax_type = #tmpbillingtaxescostcodes.idtax_type
      WHERE  isnull(#stt_Billings.tk1_val_fringe, '') = ''
             AND #stt_Billings.idtax_type IS NOT NULL

      IF OBJECT_ID('tempdb..#tmpBillingTaxesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingtaxescostcodes

      /* 3.)  fix workers compensation lines */
      IF OBJECT_ID('tempdb..#tmpBillingWCCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingwccostcodes

      SELECT DISTINCT
             idwc_code,
             idbatch,
             tk1_val_fringe
      INTO   #tmpbillingwccostcodes
      FROM   #stt_billings
      WHERE  isnull(tk1_val_fringe, '') != ''

	   CREATE NONCLUSTERED INDEX IX_#stt_billings_idwc_code
	   ON [dbo].[#stt_billings] ([idwc_code])
	   INCLUDE ([idbatch],[tk1_val_fringe]);

      UPDATE #stt_billings
      SET    tk1_val_fringe = #tmpbillingwccostcodes.tk1_val_fringe
      FROM   #stt_billings
             JOIN #tmpbillingwccostcodes ON #stt_Billings.idbatch = #tmpbillingwccostcodes.idbatch
                                            AND #stt_Billings.idwc_code = #tmpbillingwccostcodes.idwc_code
      WHERE  isnull(#stt_Billings.tk1_val_fringe, '') = ''
             AND #stt_Billings.idwc_code IS NOT NULL

	  CREATE NONCLUSTERED INDEX IX_#stt_billings_idfee_type
	   ON [dbo].[#stt_billings] ([idfee_type])
	   INCLUDE ([idbatch],[tk1_val_fringe]);



	   CREATE NONCLUSTERED INDEX IX_#stt_billings_idbatch_idfee_type
	   ON [dbo].[#stt_billings] ([idbatch],[idfee_type])
	   INCLUDE ([tk1_val_fringe]);

	   CREATE NONCLUSTERED INDEX IX_#stt_billings_idbatch_idtax_type
	   ON [dbo].[#stt_billings] ([idbatch],[idtax_type])
	   INCLUDE ([tk1_val_fringe]);



      IF OBJECT_ID('tempdb..#tmpBillingWCCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingwccostcodes

  	  IF OBJECT_ID('tempdb..#tmp_client_id3') IS NOT NULL
        DROP TABLE #tmp_client_id3;

      IF OBJECT_ID('tempdb..#tmp_project_id3') IS NOT NULL
        DROP TABLE #tmp_project_id3;

------------------rp_stt_billings_v2 end------------------------------------------------------------------------

------------------rp_stt_fringes_v3 start------------------------------------------------------------------      
DECLARE
   @idinvoice_group_from VARCHAR(50)	=@P_Invoice_Group_Id_From,
   @idinvoice_group_to VARCHAR(50)		=@P_Invoice_Group_Id_To,
   @idinvoice_from VARCHAR(50)			=NULL,
   @idinvoice_to VARCHAR(50)			=NULL,
   @idbatch_from VARCHAR(50)			=@P_Batch_Id_From,
   @idbatch_to VARCHAR(50)				=@P_Batch_Id_To,
   @idoffice_from VARCHAR(50)			=@P_Office_Id,
   @idoffice_to VARCHAR(50)			=@P_Office_Id,
   @process_center_name_from VARCHAR(50)=NULL,
   @process_center_name_to VARCHAR(50)	=NULL,
   @idclient_from VARCHAR(50)			=@P_Client_Id,
   @idclient_to VARCHAR(50)			=@P_Client_Id,
   @client_name_from VARCHAR(50)		=NULL,
   @client_name_to VARCHAR(50)			=NULL,
   @idproject_from VARCHAR(50)			=@P_Project_Id,
   @idproject_to VARCHAR(50)			=@P_Project_Id,
   @proj_name_from VARCHAR(50)			=NULL,
   @proj_name_to VARCHAR(50)			=NULL,
   @idunionlocal_from VARCHAR(50)		=@P_Union_Id,
   @idunionlocal_to VARCHAR(50)		=@P_Union_Id,
   @union_id_from VARCHAR(50)			=NULL,
   @union_id_to VARCHAR(50)			=NULL,
   @idcontract_from VARCHAR(50)		=@P_Contract_Id,
   @idcontract_to VARCHAR(50)			=@P_Contract_Id,
   @contract_name_from VARCHAR(50)		=NULL,
   @contract_name_to VARCHAR(50)		=NULL,
   @invoicedate_from VARCHAR(50)		=@P_Invoice_Date_From,
   @invoicedate_to VARCHAR(50)			=@P_Invoice_Date_To,
   @checkdate_from VARCHAR(50)			=@P_Check_Date_From,
   @checkdate_to VARCHAR(50) 			=@P_Check_Date_To;
   
   
   INSERT INTO #stt_fringes(idtc_fringe,
	idfr_fringe_line,
	idfr_fringe_type,
	idtimecard_header,
	idtimecard_day,
	idpay_sheet,
	idinvoice_group,
	idpay_card,
	idbatch,
	idinvoice,
	batch_type,
	invoice_num,
	invoice_date,
	tk1_val,
	tk2_val,
	tk3_val,
	tk4_val,
	tk5_val,
	tk6_val,
	tk7_val,
	tk8_val,
	tk9_val,
	tk10_val,
	tk1_val_fringe,
	idscheduleoccupation,
	occ_code,
	occ_description,
	fringe_type,
	fringe_sub_type,
	fringe_type_is_vacation,
	fringe_type_is_holiday,
	fringe_type_is_pension,
	fringe_type_is_welfare,
	fringe_type_is_annuity,
	fringe_type_is_401k,
	fringe_type_description,
	fringe_quantity,
	fringe_rate,
	fringe_multiplier_code,
	fringe_amount,
	idunionlocal,
	union_id,
	union_description,
	idcontract,
	contract_name,
	contract_description,
	contract_type,
	idproject_employee,
	ideor_employee,
	pay_card_is_corp,
	eor_employee_last_name,
	eor_employee_first_name,
	eor_employee_middle_initial,
	eor_employee_ssn,
	eor_loan_out_corp_name,
	eor_loan_out_corp_fed_id,
	am_employee_num,
	ideor,
	eor_corp_code,
	eor_corp_name,
	idoffice,
	process_center_name,
	office_process_center_name,
	office_addr_line_1,
	office_addr_line_2,
	office_addr_city,
	office_addr_state,
	office_addr_zip,
	office_addr_country,
	office_phone,
	idclient,
	client_name,
	idproject,
	proj_name,
	job_number,
	idclient_prod_job_num,
	is_checks_printed,
	is_sent_to_accounting,
	fringe_line_pay_to_employee)
   SELECT
    tc_fringe.tc_fringe_id,
	fr_fringe_line.Fr_fringe_line_id,
	fr_fringe_type.Fr_Fringe_type_id,
	tc_timecard_header.timecard_header_id,
	tc_timecard_day.Timecard_day_id,
	ps_pay_sheet.pay_sheet_id,
	pr_invoice_group.invoice_group_id,
	tc_timecard_header.timecard_header_id as Pay_Card_id,
	pa_batch.Batch_id,
	pr_invoice.Invoice_id,
	pa_batch.batch_type,
	pr_invoice.invoice_num,
	pr_invoice_group.pay_date AS invoice_date,
	tc_fringe.tk1_val,
	tc_fringe.tk2_val,
	tc_fringe.tk3_val,
	tc_fringe.tk4_val,
	tc_fringe.tk5_val,
	tc_fringe.tk6_val,
	tc_fringe.tk7_val,
	tc_fringe.tk8_val,
	tc_fringe.tk9_val,
	tc_fringe.tk10_val,
	tc_fringe.tk1_val_fringe,
	hg_schedule_occupation.Schedule_Occupation_id,
	hg_schedule_occupation.occ_code,
	hg_schedule_occupation.description AS occ_description,
	fr_fringe_type.fringe_type,
	fr_fringe_type.fringe_sub_type,
	ISNULL(fr_fringe_type.is_vacation,0) AS fringe_type_is_vacation,
	ISNULL(fr_fringe_type.is_holiday,0) AS fringe_type_is_holiday,
	ISNULL(fr_fringe_type.is_pension,0) AS fringe_type_is_pension,
	ISNULL(fr_fringe_type.is_welfare,0) AS fringe_type_is_welfare,
	ISNULL(fr_fringe_type.is_annuity,0) AS fringe_type_is_annuity,
	ISNULL(fr_fringe_type.is_401k,0) AS fringe_type_is_401k,
	fr_fringe_type.description AS fringe_type_description,
	tc_fringe.fringe_quantity,
	tc_fringe.fringe_rate,
	tc_fringe.multiplier_code AS fringe_multiplier_code,
	tc_fringe.fringe_amount AS fringe_amount,
	ax_union_local.Union_Local_id,
	ax_union_local.union_id,
	ax_union_local.description AS union_description,
	hg_contract.contract_id,
	hg_contract.contract_name,
	hg_contract.description AS contract_description,
	hg_contract_type.contract_type,
	NULL AS idproject_employee,
	ps_pay_sheet.eor_employee_id AS  ideor_employee,
	CASE WHEN eo_eor_employee.employee_type_id = 3 THEN 1 ELSE 0 END AS pay_card_is_corp,
	eo_eor_employee_master.last_name AS eor_employee_last_name,
	eo_eor_employee_master.first_name AS eor_employee_first_name,
	eo_eor_employee_master.middle_initial AS eor_employee_middle_initial,
	eo_eor_employee_master.ssn AS eor_employee_ssn,
	eo_eor_loan_out_corp.corp_name AS eor_loan_out_corp_name,
	eo_eor_loan_out_corp.fed_id AS eor_loan_out_corp_fed_id,
	eo_eor_employee_master.ssn AS am_employee_num,
	pr_invoice_group.eor_id,
	aa_eor.corp_code AS eor_corp_code,
	aa_eor.corp_name AS eor_corp_name,
	pr_invoice_group.Office_id,
	ax_office.Process_Center_Name,
	ax_office.Process_Center_Name AS office_process_center_name,
	ax_office.addr_line_1 AS office_addr_line_1,
	ax_office.addr_line_2 AS office_addr_line_2,
	ax_office.addr_city AS office_addr_city,
	ax_office.addr_state AS office_addr_state,
	ax_office.addr_zip AS office_addr_zip,
	ax_office.addr_country AS office_addr_country,
	ax_office.phone AS office_phone,
	pr_invoice_group.Client_id,
	cl_client.Client_Name,
	pr_invoice_group.Project_id,
	cl_project.Proj_Name,
	cl_project.job_number,
	tc_fringe.client_prod_job_num_id,
	pr_invoice_group.is_checks_printed,
	pr_invoice_group.is_sent_to_accounting,
	fr_fringe_line.is_pay_to_employee AS fringe_line_pay_to_employee
   FROM [CapsPay].tc_fringe
   INNER JOIN [CapsPay].tc_timecard_day
						ON tc_timecard_day.Timecard_day_id = tc_fringe.Timecard_day_id
						AND tc_timecard_day.Is_Deleted = 0
						AND tc_fringe.Is_Deleted = 0
   INNER JOIN [CapsPay].tc_timecard_header
						ON tc_timecard_header.timecard_header_id = tc_fringe.timecard_header_id
						AND tc_timecard_header.Is_Deleted = 0
   INNER JOIN [CapsPay].ps_pay_sheet
						ON ps_pay_sheet.pay_sheet_id = tc_timecard_header.pay_sheet_id
						AND ps_pay_sheet.Is_Deleted = 0
   INNER JOIN [CapsPay].pr_invoice_group
						ON pr_invoice_group.invoice_group_id = ps_pay_sheet.invoice_group_id
						AND pr_invoice_group.Is_Deleted = 0
   INNER JOIN [CapsPay].fr_fringe_line
						ON fr_fringe_line.Fr_fringe_line_id = tc_fringe.Fr_fringe_line_id
   INNER JOIN [CapsPay].fr_fringe_type
						ON fr_fringe_type.Fr_Fringe_type_id = fr_fringe_line.Fr_Fringe_type_id
						AND fr_fringe_type.Is_Deleted = 0
   INNER JOIN [CapsPay].aa_eor
						ON aa_eor.eor_id = pr_invoice_group.eor_id
						AND aa_eor.Is_Deleted = 0
   INNER JOIN [CapsPay].pa_batch
						ON pa_batch.Batch_id = tc_timecard_header.batch_id
						AND pa_batch.Is_Deleted = 0
   INNER JOIN [CapsPay].cl_project
						ON cl_project.project_id = pa_batch.project_id
   INNER JOIN [CapsPay].cl_client
						ON cl_client.client_id = cl_project.client_id
   INNER JOIN [CapsPay].pr_invoice
						ON pr_invoice.Invoice_Id = pa_batch.invoice_id
						AND pr_invoice.Is_Deleted = 0
   INNER JOIN [CapsPay].eo_eor_employee
						ON eo_eor_employee.eor_employee_id = ps_pay_sheet.eor_employee_id
						AND eo_eor_employee.Is_Deleted = 0
   INNER JOIN [CapsPay].eo_eor_employee_master
						ON eo_eor_employee.eor_employee_master_id = eo_eor_employee_master.Eor_Employee_Master_Id
						AND eo_eor_employee_master.Is_Deleted = 0
   JOIN capspay.aa_employee_type ON aa_employee_type.employee_type_id = eo_eor_employee.employee_type_id
   LEFT JOIN [CapsPay].hg_schedule_occupation
   ON hg_schedule_occupation.Schedule_Occupation_Id = ISNULL(tc_fringe.Schedule_Occupation_Id,tc_timecard_day.Schedule_Occupation_Id)
   AND hg_schedule_occupation.Is_Deleted = 0
   LEFT JOIN [CapsPay].hg_schedule
   ON hg_schedule.Schedule_Id = hg_schedule_occupation.Schedule_Id
   AND hg_schedule.Is_Deleted = 0
   LEFT JOIN [CapsPay].hg_union_contract
   ON hg_union_contract.Union_Contract_Id = hg_schedule.Union_Contract_Id
   LEFT JOIN [CapsPay].ax_union_local
   ON ax_union_local.Union_Local_Id = hg_union_contract.Union_local_Id
   AND ax_union_local.Is_Deleted = 0
   LEFT JOIN [CapsPay].hg_contract
   ON hg_contract.contract_id = hg_union_contract.contract_id
   AND hg_contract.Is_Deleted = 0
   LEFT JOIN [CapsPay].Hg_Contract_Type
	on hg_contract.Contract_Type_Id = hg_contract_type.Contract_type_id
   LEFT JOIN [CapsPay].ax_office
   ON ax_office.office_id = ISNULL(pr_invoice_group.Invoice_office_Id,pa_batch.Invoice_Office_Id)
   LEFT JOIN [CapsPay].eo_eor_loan_out_corp
   ON eo_eor_loan_out_corp.eor_loan_out_corp_id = ps_pay_sheet.eor_loan_out_corp_id
   AND eo_eor_loan_out_corp.Is_Deleted = 0
   WHERE (aa_eor.eor_Id = @ideor)
   AND (ISNULL(CONVERT(VARCHAR,@idinvoice_group_from),'') = '' OR (pr_invoice_group.invoice_group_id >= @idinvoice_group_from AND pr_invoice_group.invoice_group_id <= @idinvoice_group_to))
   AND (ISNULL(CONVERT(VARCHAR,@idinvoice_from),'') = '' OR (pr_invoice.Invoice_id >= @idinvoice_from AND pr_invoice.Invoice_id <= @idinvoice_to))
   AND (ISNULL(CONVERT(VARCHAR,@invoice_number_from),'') = '' OR (pr_invoice.invoice_num >= @invoice_number_from AND pr_invoice.invoice_num <= @invoice_number_to))
   AND (ISNULL(CONVERT(VARCHAR,@idbatch_from),'') = '' OR (pa_batch.Batch_id >= @idbatch_from AND pa_batch.Batch_id <= @idbatch_to))
   AND (ISNULL(CONVERT(VARCHAR,@client_name_from),'') = '' 
			OR (cl_client.client_id IN (SELECT *
                                                       FROM   #tmp_client_id)))
   AND (ISNULL(CONVERT(VARCHAR,@proj_name_from),'') = '' OR (cl_project.Proj_Name >= @proj_name_from AND cl_project.Proj_Name <= @proj_name_to))
   AND (ISNULL(CONVERT(VARCHAR,@invoicedate_from),'') = '' OR (pr_invoice_group.pay_date >= @invoicedate_from AND pr_invoice_group.pay_date <= @invoicedate_to))
   AND (ISNULL(CONVERT(VARCHAR,@checkdate_from),'') = '' OR (ps_pay_sheet.pay_date >= @checkdate_from AND ps_pay_sheet.pay_date <= @checkdate_to))
   AND (ISNULL(CONVERT(VARCHAR,@union_id_from),'') = '' OR (ax_union_local.union_local_id in (SELECT union_local_id FROM #tmp_union_local_id)))
   AND (ISNULL(CONVERT(VARCHAR,@contract_name_from),'') = '' OR (hg_contract.contract_name >= @contract_name_from AND hg_contract.contract_name <= @contract_name_to))
   AND (ISNULL(CONVERT(VARCHAR,@idoffice_from),'') = '' OR (pr_invoice_group.invoice_office_id >= @idoffice_from AND pr_invoice_group.invoice_office_id <= @idoffice_to))
   AND (ISNULL(CONVERT(VARCHAR,@process_center_name_from),'') = '' OR (ax_office.Process_Center_Name >= @process_center_name_from AND ax_office.Process_Center_Name <= @process_center_name_to))
   AND (ISNULL(CONVERT(VARCHAR,@idclient_from),'') = '' 
   OR 
   (cl_client.client_id IN (SELECT *
                                                       FROM   #tmp_client_id))
													   )
   AND (ISNULL(CONVERT(VARCHAR,@idproject_from),'') = '' 
		OR (cl_project.project_id IN (SELECT *
                                                          FROM   #tmp_project_id))
	)
   AND (ISNULL(CONVERT(VARCHAR,@idunionlocal_from),'') = '' 
			OR (ax_union_local.union_local_id IN (SELECT *
                                                          FROM   #tmp_union_local_id))
	)
   AND (ISNULL(CONVERT(VARCHAR,@idcontract_from),'') = '' OR (tc_timecard_header.contract_id in (select contract_id from #tmp_contract_id)))
   AND (pr_invoice_group.is_sent_to_accounting = 1
   OR
				(
				(@idinvoice_group_from IS NOT NULL AND @idinvoice_group_from = @idinvoice_group_to)
   OR (@invoice_number_from IS NOT NULL AND @invoice_number_from = @invoice_number_to)
   OR (@idbatch_from IS NOT NULL AND @idbatch_from = @idbatch_to)))	
		


------------------rp_stt_fringes_v3 end-----------------------------------------------------------------------------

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
      SELECT     e.invoice_num AS aggregate1,
                 e.idpay_card_gross,
                 e.idpay_card,
                 tt.timecard_type,
                 e.idbatch,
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
                 CONCAT(e.office_addr_line_1, ' ', e.office_addr_line_2, '', office_addr_city, ', ', office_addr_state, ' ', office_addr_zip) AS office_address,
                 e.eor_employee_last_name AS employee_last_name,
                 e.eor_employee_first_name AS employee_first_name,
                 (CASE
                    WHEN LEN(e.eor_employee_ssn) = 9 THEN
                      CONCAT(LEFT(e.eor_employee_ssn, 3), '-', SUBSTRING(e.eor_employee_ssn, 4, 2), '-', SUBSTRING(e.eor_employee_ssn, 6, 4))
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
      FROM       #stt_earnings e
      INNER JOIN [CapsPay].Ps_Pay_Sheet ON Ps_Pay_Sheet.pay_sheet_id = e.idpay_sheet
                                           AND Ps_Pay_Sheet.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header ON Tc_Timecard_Header.timecard_header_id = e.idtimecard_header
                                                 AND Tc_Timecard_Header.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Type tt ON Tc_Timecard_Header.timecard_type_id = tt.timecard_type_id
      LEFT JOIN  [CapsPay].Su_Lookup lu ON lu.lookup_name = 'CONTRACT-TYPE'
                                           AND lu.value = e.contract_type
      WHERE      (ISNULL(@P_Invoice_Date_From, '') = ''
                   OR (e.invoice_group_pay_date >= @P_Invoice_Date_From
                       AND e.invoice_group_pay_date <= @P_Invoice_Date_To))
                 AND (ISNULL(@P_Check_Date_From, '') = ''
                       OR (Ps_Pay_Sheet.pay_date >= @P_Check_Date_From
                           AND Ps_Pay_Sheet.pay_date <= @P_Check_Date_To))
                 AND e.is_fringeable = 1
                 AND e.pay_type_is_vacation = 0
                 AND e.is_sent_to_accounting = 1
      --AND e.ideor_employee = 807315
      ;

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys

      --CREATE TABLE #tmpKeys (INDEX (idTimecard_header))
      SELECT DISTINCT
             idtimecard_header,
             ideor_employee,
             invoice_number
      INTO   #tmpKeys
      FROM   #tEarnings

      CREATE INDEX IX_idTime_header
        ON #tmpKeys(idtimecard_header)

      SET @vMinWorkStartDate = (SELECT MIN(work_start_date)
                                FROM   #tEarnings);
      SET @vMaxWorkEndDate = (SELECT MAX(work_end_date)
                              FROM   #tEarnings);

      EXEC CapsPay.rp_stt_get_dates_list
        @vMinWorkStartDate,
        @vMaxWorkEndDate;

      INSERT INTO #tDeductions
                  (aggregate1,
                   idtimecard_deduction,
                   idtimecard_header,
                   idpay_sheet,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   idinvoice_group,
                   occ_code,
                   ideor_employee,
                   employee_pension_amount)
      SELECT     stt_deductions.invoice_num AS aggregate1,
                 MAX(stt_deductions.idtimecard_deduction) AS idtimecard_deduction,
                 MAX(stt_deductions.idtimecard_header) AS idTimecard_header,
                 MAX(stt_deductions.idpay_sheet) AS idpay_sheet,
                 MAX(stt_deductions.idpay_card) AS idPay_Card,
                 MAX(stt_deductions.idbatch) AS idBatch,
                 MAX(stt_deductions.idinvoice) AS idInvoice,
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
      FROM       #stt_deductions stt_deductions
      INNER JOIN [CapsPay].Pr_Deduction_Type ON Pr_Deduction_Type.deduction_type_id = stt_deductions.iddeduction_type
      WHERE      -- pr_deduction_type.is_union_deduction = 1 AND 
        stt_deductions.is_sent_to_accounting = 1
      GROUP      BY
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
      SELECT     tmpKeys.invoice_number,
                 MAX(tmpKeys.idtimecard_header),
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
      FROM       #tmpKeys tmpKeys
      INNER JOIN [CapsPay].Tc_Timecard_Billing_Deduction billing ON tmpKeys.idtimecard_header = billing.timecard_header_id
                                                                    AND billing.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Deduction_Type dedType ON billing.deduction_type_id = dedType.deduction_type_id
      GROUP      BY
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
                   training_amount,
                   ciaf_ded_amount)
      SELECT    stt_fringes.invoice_num AS aggregate1,
                MAX(stt_fringes.idtc_fringe) AS idtc_fringe,
                MAX(stt_fringes.idtimecard_header) AS idtimecard_header,
                MAX(stt_fringes.idbatch) AS idbatch,
                MAX(stt_fringes.idinvoice) AS idinvoice,
                MAX(stt_fringes.idinvoice_group) AS idinvoice_group,
                stt_fringes.ideor_employee,
                MAX(stt_fringes.invoice_num) AS invoice_number,
                Hg_Schedule_Occupation.occ_code,
                MAX(stt_fringes.fringe_type) AS fringe_type,
                MAX(stt_fringes.fringe_sub_type) AS fringe_sub_type,
                MAX(stt_fringes.fringe_type_description) AS fringe_type_description,
                SUM(ISNULL(stt_fringes.fringe_quantity, 0)),
                MAX(stt_fringes.fringe_rate) AS fringe_rate,
                MAX(CASE
                      WHEN fringe_type_description LIKE '%training trust%'
                            OR fringe_type_description LIKE '%admin%' THEN
                        stt_fringes.fringe_rate
                      ELSE
                        NULL
                    END) AS training_fringe_rate,
                MAX(stt_fringes.fringe_multiplier_code) AS fringe_multiplier_code,
                SUM(ISNULL(stt_fringes.fringe_amount, 0)),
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
                            OR fringe_type_description LIKE 'DIVERSITY' THEN
                        fringe_amount
                      ELSE
                        0
                    END) AS training_amount,
                SUM(CASE
                      WHEN stt_fringes.fringe_sub_type = 'CIAF' THEN
                        stt_fringes.fringe_amount
                      ELSE
                        0
                    END) AS ciaf_ded_amount
      FROM      #stt_fringes stt_fringes
      LEFT JOIN [CapsPay].Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = stt_fringes.idscheduleoccupation
      -- *D	AND hg_schedule_occupation.deleted = 0
      WHERE     stt_fringes.is_sent_to_accounting = 1
      GROUP     BY
        stt_fringes.invoice_num,
        ideor_employee,
        Hg_Schedule_Occupation.occ_code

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
      WHERE  ISNULL(timecard_type, '') <> 'HRC';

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
      WHERE  ISNULL(timecard_type, '') = 'HRC'
             AND stt_dates_list.date_value >= #tearnings.work_start_date
             AND stt_dates_list.date_value <= #tearnings.work_end_date;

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
                   f001col,
                   f005col,
                   f010col,
                   f015col,
                   employer_pension_amount,
                   f005amt,
                   f005rate,
                   employer_health_amount,
                   f015amt,
                   eor_employer_number,
                   eor_corp_name,
                   user_name,
                   ciaf_ded_amount)
      SELECT    f.training_amount AS training,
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
                ISNULL(d.employee_pension_amount, 0)
                + ISNULL(f.employee_pension_amount, 0) AS employee_pension_amount,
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
                @SWGV_username AS user_name,
                f.ciaf_ded_amount AS ciaf_ded_amount
      FROM      #tEarningsAgg e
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
                                AND dt.occ_code = e.performance_type
      --
      --	final resultset
      --
      INSERT INTO #tResult
                  (ntraining,
                   nadmin,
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
                   cf001col,
                   cf005col,
                   cf010col,
                   cf015col,
                   nf001amt,
                   nf005amt,
                   nf005rate,
                   nf010amt,
                   nf015amt,
                   eor_employer_number,
                   eor_corp_name,
                   user_name,
                   parameters,
                   liquidateddamages,
                   depositchecknumber,
                   reporttitle,
                   dganame,
                   dgaaddress,
                   preparedby,
                   ciaf_ded_amount)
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
             f001col,
             f005col,
             f010col,
             f015col,
             employer_pension_amount,
             f005amt,
             f005rate,
             employer_health_amount,
             f015amt,
             eor_employer_number,
             eor_corp_name,
             user_name,
             @SWGV_paramStr,
             @P_Liquidated_damages,
             @P_Deposit_Check_Number,
             IIF(ISNULL(is_basic_agreement, 0) = 1, 'Basic Agreement/Freelance Live & Tape Television Agreement', @SWGV_reportTitle),
             @SWGV_DGAname AS DGAname,
             @SWGV_DGAaddress AS DGAaddress,
             @P_Prepared_By,
             ciaf_ded_amount
      FROM   #tWorking;

      UPDATE #tResult
      SET    nadmin = ISNULL(nf005amt, 0) - ntraining;

      SELECT ISNULL(ntraining, 0) AS ntraining,
             ISNULL(nadmin, 0) AS nadmin,
             ISNULL(cworkcity, '') AS cworkcity,
             ISNULL(cjobno, '') AS cjobno,
             ISNULL(cinvno, '') AS cinvno,
             ISNULL(cconttype, '') AS cconttype,
             ISNULL(is_basic_agreement, 0) AS is_basic_agreement,
             ISNULL(ctrsno, '') AS ctrsno,
             ISNULL(ccompany, '') AS ccompany,
             ISNULL(cphone1, '') AS cphone1,
             ISNULL(cjobname, '') AS cjobname,
             ISNULL(cdescript, '') AS cdescript,
             ISNULL(caddress, '') AS caddress,
             ISNULL(clname, '') AS clname,
             ISNULL(cfname, '') AS cfname,
             ISNULL(cssn, '') AS cssn,
             ISNULL(cempno, '') AS cempno,
             ISNULL(dworkstart, '') AS dworkstart,
             ISNULL(dworkend, '') AS dworkend,
             ISNULL(ndays, '') AS ndays,
             ISNULL(cperftype, '') AS cperftype,
             ISNULL(cperfcode, '') AS cperfcode,
             ISNULL(npaid, 0) AS npaid,
             ISNULL(ndedtrfamt, 0) AS ndedtrfamt,
             ISNULL(cf001col, '') AS cf001col,
             ISNULL(cf005col, '') AS cf005col,
             ISNULL(cf010col, '') AS cf010col,
             ISNULL(cf015col, '') AS cf015col,
             ISNULL(nf001amt, 0) AS nf001amt,
             ISNULL(nf005amt, 0) AS nf005amt,
             ISNULL(nf005rate, 0) AS nf005rate,
             ISNULL(nf010amt, 0) AS nf010amt,
             ISNULL(nf015amt, 0) AS nf015amt,
             ISNULL(eor_employer_number, '') AS eor_employer_number,
             ISNULL(eor_corp_name, '') AS eor_corp_name,
             ISNULL(user_name, '') AS user_name,
             ISNULL(parameters, '') AS parameters,
             liquidateddamages,
             ISNULL(depositchecknumber, '') AS depositchecknumber,
             ISNULL(reporttitle, '') AS reporttitle,
             ISNULL(dganame, '') AS dganame,
             ISNULL(dgaaddress, '') AS dgaaddress,
             ISNULL(preparedby, '') AS preparedby,
             ISNULL(ciaf_ded_amount, 0) AS ciafDedAmount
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

