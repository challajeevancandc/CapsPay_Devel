SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[rp_cost_code_fringe] @P_Office_Id             VARCHAR(MAX),
                                                 @P_Client_Id             VARCHAR(MAX),
                                                 @P_Project_Id            VARCHAR(MAX),
                                                 @P_Invoice_Group_Id_From INT,
                                                 @P_Invoice_Group_Id_To   INT,
                                                 @P_Invoice_Id_From       INT,
                                                 @P_Invoice_Id_To         INT,
                                                 @P_Batch_Id_From         INT,
                                                 @P_Batch_Id_To           INT,
                                                 @P_Work_State            VARCHAR(50),
                                                 @P_Res_State             VARCHAR(50),
                                                 @P_Invoice_Date_From     DATE,
                                                 @P_Invoice_Date_To       DATE,
                                                 @P_Work_Start_Date_From  DATE,
                                                 @P_Work_Start_Date_To    DATE,
                                                 @P_Aggregate_By          VARCHAR(50),
                                                 @P_Print_Params          VARCHAR(1),
                                                 @P_Eor                   VARCHAR(50),
                                                 @P_User_Id               VARCHAR(50),
                                                 @P_Report_Type           VARCHAR(1),
												 @P_Is_Gtn_Process          TINYINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @Paramstr VARCHAR(500)
      DECLARE @Username VARCHAR(50)
      DECLARE @Logopath VARCHAR(200)
      DECLARE @Eor_Name VARCHAR(50)
      DECLARE @Sql NVARCHAR(MAX)

	  IF @P_Is_Gtn_Process IS NULL
		SET @P_Is_Gtn_Process = 0 
      IF COALESCE(@P_Eor, '') = ''
        SET @P_Eor = '57'

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tWorkingClone') IS NOT NULL
        DROP TABLE #tworkingclone

      IF OBJECT_ID('tempdb..#tWorkingEarnings') IS NOT NULL
        DROP TABLE #tworkingearnings

      IF OBJECT_ID('tempdb..#tWorkingEarningsClone') IS NOT NULL
        DROP TABLE #tworkingearningsclone

      IF OBJECT_ID('tempdb..#tFringeValueLookup') IS NOT NULL
        DROP TABLE #tfringevaluelookup

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
        DROP TABLE #stt_earnings

      IF OBJECT_ID('tempdb..#stt_billings') IS NOT NULL
        DROP TABLE #stt_billings

      IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
        DROP TABLE #stt_fringes

      IF OBJECT_ID('tempdb..#stt_batch_billings') IS NOT NULL
        DROP TABLE #stt_batch_billings

      IF OBJECT_ID('tempdb..#tmp_office_id') IS NOT NULL
        DROP TABLE #tmp_office_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      ---
      ---Client, Project and Office Temp Tables
      ---
      CREATE TABLE #tmp_office_id
        (
           office_id INT
        )

      IF @P_Office_Id IS NOT NULL
        BEGIN
            SET @Sql='INSERT INTO #tmp_office_id Select '
                     + REPLACE(@P_Office_Id, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @Sql='INSERT INTO #tmp_project_id Select '
                     + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @Sql='INSERT INTO #tmp_client_id Select '
                     + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END

      SET @Paramstr = ''

      IF @P_Office_Id IS NOT NULL
        SET @Paramstr = CONCAT(@Paramstr, 'Office: ', (SELECT (SELECT     CONVERT(VARCHAR(MAX), axo.process_center_name)
                                                                          + ', '
                                                               FROM       Capspay.Ax_Office axo
                                                               INNER JOIN #tmp_office_id ON axo.office_id = #tmp_Office_Id.office_id
                                                               FOR XML PATH('')) AS office_name))

      IF @P_Client_Id IS NOT NULL
        SET @Paramstr = CONCAT(@Paramstr, 'Client #: ', (SELECT     CONVERT(VARCHAR(MAX), clc.am_customer_num)
                                                                    + ', '
                                                         FROM       Capspay.Cl_Client clc
                                                         INNER JOIN #tmp_client_id ON clc.client_id = #tmp_Client_Id.client_id
                                                         FOR XML PATH('')))

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @Paramstr = CONCAT(@Paramstr, 'Project Name: ', (SELECT (SELECT     CONVERT(VARCHAR(MAX), clp.Proj_Name) + ', '
                                                                  FROM       Capspay.Cl_Project clp
                                                                  INNER JOIN #tmp_project_id ON clp.project_id = #tmp_Project_Id.project_id
                                                                  FOR XML PATH('')) AS proj_name))
        END

      IF @P_Invoice_Group_Id_From IS NOT NULL
        BEGIN
            SET @Paramstr = CONCAT(@Paramstr, 'Invoice Group: ', @P_Invoice_Group_Id_From)

            IF @P_Invoice_Group_Id_To IS NOT NULL
               AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
              SET @Paramstr = CONCAT(@Paramstr, ' to ', @P_Invoice_Group_Id_To, ';    ')
            ELSE
              SET @Paramstr = CONCAT(@Paramstr, ';    ')
        END

      IF @P_Invoice_Id_From IS NOT NULL
        BEGIN
            SET @Paramstr = CONCAT(@Paramstr, 'Invoice Number: ', @P_Invoice_Id_From)

            IF @P_Invoice_Id_To IS NOT NULL
               AND @P_Invoice_Id_To != @P_Invoice_Id_From
              SET @Paramstr = CONCAT(@Paramstr, ' to ', @P_Invoice_Id_To, ';    ')
            ELSE
              SET @Paramstr = CONCAT(@Paramstr, ';    ')
        END

      IF @P_Batch_Id_From IS NOT NULL
        BEGIN
            SET @Paramstr = CONCAT(@Paramstr, 'Batch: ', @P_Batch_Id_From)

            IF @P_Batch_Id_To IS NOT NULL
               AND @P_Batch_Id_To != @P_Batch_Id_From
              SET @Paramstr = CONCAT(@Paramstr, ' to ', @P_Batch_Id_To, ';    ')
            ELSE
              SET @Paramstr = CONCAT(@Paramstr, ';    ')
        END

      IF @P_Work_State IS NOT NULL
        SET @Paramstr = CONCAT(@Paramstr, 'Work State: ', @P_Work_State, ';    ')

      IF @P_Res_State IS NOT NULL
        SET @Paramstr = CONCAT(@Paramstr, 'Resident State: ', @P_Res_State, ';    ')

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @Paramstr = CONCAT(@Paramstr, 'Invoice Date: ', FORMAT(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @Paramstr = CONCAT(@Paramstr, ' to ', FORMAT(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Paramstr = CONCAT(@Paramstr, ';    ')
        END

      IF @P_Work_Start_Date_From IS NOT NULL
        BEGIN
            SET @Paramstr = CONCAT(@Paramstr, 'Work Date: ', FORMAT(CONVERT(DATE, @P_Work_Start_Date_From), 'MM/dd/yyyy'))

            IF @P_Work_Start_Date_To IS NOT NULL
               AND @P_Work_Start_Date_To != @P_Work_Start_Date_From
              SET @Paramstr = CONCAT(@Paramstr, ' to ', FORMAT(CONVERT(DATE, @P_Work_Start_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @Paramstr = CONCAT(@Paramstr, ';    ')
        END

      IF @P_Aggregate_By IS NOT NULL
        SET @Paramstr = CONCAT(@Paramstr, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      SET @Username = (SELECT CONCAT(COALESCE(first_name, ''), ' ', COALESCE(last_name, ''))
                       FROM   Capspay.Sys_Security_User
                       WHERE  is_deleted = 0
                              AND security_user_id = @P_User_Id)
      SET @Logopath = (SELECT COALESCE(logo_path, '')
                       FROM   Capspay.Aa_Eor
                       WHERE  is_deleted = 0
                              AND eor_id = @P_Eor)
      SET @Eor_Name = (SELECT COALESCE(corp_name, '')
                       FROM   Capspay.Aa_Eor
                       WHERE  is_deleted = 0
                              AND eor_id = @P_Eor)

      CREATE TABLE #tworking
        (
           record_type               VARCHAR(50),
           aggregateby               VARCHAR(100),
           idpay_card_gross          BIGINT,
           idpay_card                BIGINT,
           is_negative_adjustment    SMALLINT,
           idinvoice                 BIGINT,
           idtimecard_billing        BIGINT,
           idtimecard_header         BIGINT,
           idtimecard_day            BIGINT,
           idpay_sheet               BIGINT,
           idtc_fringe               BIGINT,
           idinvoice_group           BIGINT,
           idbatch                   VARCHAR(255),
           idbatch_group             VARCHAR(255),
           invoice_number            VARCHAR(255),
           idclient                  BIGINT,
           client_name               VARCHAR(100),
           tk1_name                  VARCHAR(15),
           tk2_name                  VARCHAR(15),
           tk3_name                  VARCHAR(15),
           tk4_name                  VARCHAR(15),
           tk5_name                  VARCHAR(15),
           tk6_name                  VARCHAR(15),
           tk7_name                  VARCHAR(15),
           tk8_name                  VARCHAR(15),
           tk9_name                  VARCHAR(15),
           tk10_name                 VARCHAR(15),
           project_name              VARCHAR(50),
           idproject                 VARCHAR(255),
           invoice_date              DATE,
           work_date                 DATE,
           work_state                VARCHAR(255),
           min_aggregateby_work_date DATE,
           max_aggregateby_work_date DATE,
           work_date_first           DATE,
           work_date_last            DATE,
           cost_code                 VARCHAR(100),
           tk1_val                   VARCHAR(20),
           tk2_val                   VARCHAR(15),
           tk3_val                   VARCHAR(15),
           tk4_val                   VARCHAR(15),
           tk5_val                   VARCHAR(15),
           tk6_val                   VARCHAR(15),
           tk7_val                   VARCHAR(15),
           tk8_val                   VARCHAR(15),
           tk9_val                   VARCHAR(15),
           tk10_val                  VARCHAR(15),
           tk1_val_fringe            VARCHAR(20),
           idscheduleoccupation      VARCHAR(15),
           occupation                VARCHAR(250),
           idunionlocal              BIGINT,
           union_name                VARCHAR(100),
           is_corp                   SMALLINT,
           ideor_employee            BIGINT,
           employee_name             VARCHAR(100),
           social_security           VARCHAR(15),
           regular_unit              DECIMAL(18, 2) DEFAULT 0,
           regular_amount            DECIMAL(18, 2) DEFAULT 0,
           overtime_unit             DECIMAL(18, 2) DEFAULT 0,
           overtime_amount           DECIMAL(18, 2) DEFAULT 0,
           other_unit                DECIMAL(18, 2) DEFAULT 0,
           other_amount              DECIMAL(18, 2) DEFAULT 0,
           reimbursable_unit         DECIMAL(18, 2) DEFAULT 0,
           reimbursable_amount       DECIMAL(18, 2) DEFAULT 0,
           fica                      DECIMAL(18, 2) DEFAULT 0,
           medicare                  DECIMAL(18, 2) DEFAULT 0,
           fui                       DECIMAL(18, 2) DEFAULT 0,
           sui                       DECIMAL(18, 2) DEFAULT 0,
           wc                        DECIMAL(18, 2) DEFAULT 0,
           other_tax                 DECIMAL(18, 2) DEFAULT 0,
           phw                       DECIMAL(18, 2) DEFAULT 0,
           vacation                  DECIMAL(18, 2) DEFAULT 0,
           vacation_paid             DECIMAL(18, 2) DEFAULT 0,
           holiday                   DECIMAL(18, 2) DEFAULT 0,
           holiday_paid              DECIMAL(18, 2) DEFAULT 0,
           other2                    DECIMAL(18, 2) DEFAULT 0,
           handling_fee              DECIMAL(18, 2) DEFAULT 0,
           ccattype                  VARCHAR(50),
           ccatdesc                  VARCHAR(50),
           cpono                     VARCHAR(20),
           ccustprdno                VARCHAR(20),
           cprddesc                  VARCHAR(50),
           ccostdesc                 VARCHAR(250),
           cempyco                   VARCHAR(75),
           cfedid                    VARCHAR(20),
           process_center_name       VARCHAR(50),
           pc_addr_line_1            VARCHAR(50),
           pc_addr_line_2            VARCHAR(50),
           pc_addr_city              VARCHAR(50),
           pc_addr_state             VARCHAR(50),
           pc_addr_zip               VARCHAR(50),
           pc_country                VARCHAR(50),
           pc_phone                  VARCHAR(50),
		   is_tax_relief             BIT NULL
        )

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
           project_name          VARCHAR(50),
           job_number            VARCHAR(255),
           invoice_date          DATE,
           --	work_date DATE,
           min_invoice_work_date DATE,
           max_invoice_work_date DATE,
           work_date_first       DATE,
           work_date_last        DATE,
           cost_code             VARCHAR(100),
           tk1_val               VARCHAR(20),
           tk2_val               VARCHAR(15),
           tk3_val               VARCHAR(15),
           tk4_val               VARCHAR(15),
           tk5_val               VARCHAR(15),
           tk6_val               VARCHAR(15),
           tk7_val               VARCHAR(15),
           tk8_val               VARCHAR(15),
           tk9_val               VARCHAR(15),
           tk10_val              VARCHAR(15),
           tk1_val_fringe        VARCHAR(20),
           occupation            VARCHAR(250),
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
           ccattype              VARCHAR(50),
           ccatdesc              VARCHAR(50),
           cpono                 VARCHAR(20),
           ccustprdno            VARCHAR(50),
           cprddesc              VARCHAR(50),
           ccostdesc             VARCHAR(250),
           cempyco               VARCHAR(50),
           cfedid                VARCHAR(20),
           logo_path             VARCHAR(200),
           eor_name              VARCHAR(50),
           user_name             VARCHAR(50),
           process_center_name   VARCHAR(50),
           pc_addr_line_1        VARCHAR(50),
           pc_addr_line_2        VARCHAR(50),
           pc_addr_city          VARCHAR(50),
           pc_addr_state         VARCHAR(50),
           pc_addr_zip           VARCHAR(50),
           pc_country            VARCHAR(50),
           pc_phone              VARCHAR(50),
		   is_tax_relief         BIT NULL,
           parameters            VARCHAR(500)
        )

      CREATE TABLE #tfringevaluelookup
        (
           idtimecard_header BIGINT,
           tk1_val_fringe    VARCHAR(20)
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
           pay_units                    DECIMAL(20, 2),
           pay_amount                   DECIMAL(20, 2),
           regular_hours                DECIMAL(16, 2),
           regular_earnings             DECIMAL(16, 2),
           overtime_hours               DECIMAL(16, 2),
           overtime_earnings            DECIMAL(16, 2),
           vacation_hours               DECIMAL(16, 2),
           vacation_earnings            DECIMAL(16, 2),
           holiday_hours                DECIMAL(16, 2),
           holiday_earnings             DECIMAL(16, 2),
           pension_hours                DECIMAL(20, 2),
           invoice_group_pay_date       DATE,
           work_start_date              DATE,
           work_end_date                DATE,
           work_state                   VARCHAR(20),
           idscheduleoccupation         BIGINT,
           occ_code                     VARCHAR(40),
           occ_description              VARCHAR(200),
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
           invoice_group_finalized_date DATE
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
           occ_code                    VARCHAR(20),
           occ_description             VARCHAR(128),
           idfee_type                  BIGINT,
           fee_type                    VARCHAR(50),
           fee_description             VARCHAR(40),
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
           deduction_type              VARCHAR(20),
           deduction_type_description  VARCHAR(50),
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
           effective_date              DATE,
           rate_group                  VARCHAR(25),
           idcost_group                BIGINT,
           idcat_type2                 BIGINT
        )

      CREATE TABLE #stt_batch_billings
        (
           idbatch_billing            BIGINT,
           idinvoice_group            BIGINT,
           idbatch                    BIGINT,
           idinvoice                  BIGINT,
           invoice_num                VARCHAR(10),
           invoice_date               DATE,
           tk1_val                    VARCHAR(20),
           tk2_val                    VARCHAR(20),
           tk3_val                    VARCHAR(20),
           tk4_val                    VARCHAR(20),
           tk5_val                    VARCHAR(20),
           tk6_val                    VARCHAR(20),
           tk7_val                    VARCHAR(20),
           tk8_val                    VARCHAR(20),
           tk9_val                    VARCHAR(20),
           tk10_val                   VARCHAR(20),
           idfee_type                 BIGINT,
           fee_type                   VARCHAR(50),
           fee_description            VARCHAR(40),
           idoverhead_type            BIGINT,
           work_date                  DATE,
           billing_description        VARCHAR(50),
           amount                     DECIMAL(18, 2),
           ideor                      BIGINT,
           eor_corp_code              VARCHAR(8),
           eor_corp_name              VARCHAR(45),
           idoffice                   BIGINT,
           process_center_name        VARCHAR(45),
           office_process_center_name VARCHAR(45),
           office_addr_line_1         VARCHAR(45),
           office_addr_line_2         VARCHAR(45),
           office_addr_city           VARCHAR(45),
           office_addr_state          VARCHAR(15),
           office_addr_zip            VARCHAR(10),
           office_addr_country        VARCHAR(25),
           office_phone               VARCHAR(20),
           idclient                   BIGINT,
           client_name                VARCHAR(100),
           idproject                  BIGINT,
           proj_name                  VARCHAR(45),
           job_number                 VARCHAR(20),
           idclient_prod_job_num      BIGINT,
           is_checks_printed          SMALLINT,
           is_sent_to_accounting      SMALLINT
        )

      -- CALL rp_stt_earnings(peor, pInvoiceGroup_from, pInvoiceGroup_to, NULL, NULL, pInvoice_from, pInvoice_to, pBatch_from , pBatch_to, NULL, NULL, pOffice, pOffice, NULL, NULL, pClient_from, pClient_to, NULL, NULL, pProject_from, pProject_to, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL)
      -- ;
      EXECUTE Capspay.rp_stt_earnings_v2
        @P_Eor,
        @P_Invoice_Group_Id_From,
        @P_Invoice_Group_Id_To,
        NULL,--@P_Invoice_Id_From
        NULL,--@P_Invoice_Id_To
        @P_Invoice_Id_From,
        @P_Invoice_Id_To,
        @P_Batch_Id_From,
        @P_Batch_Id_To,
        @P_Office_Id,
        @P_Office_Id,
        NULL,--@P_Process_Center_Name_From
        NULL,--@P_Process_Center_Name_To
        @P_Client_Id,
        @P_Project_Id,
        NULL,--@P_Union_Local_Id_From
        NULL,--@P_Union_Local_Id_To
        NULL,--@P_Union_Id_From
        NULL,--@P_Union_Id_To
        NULL,--@P_Contract_Id_From
        NULL,--@P_Contract_Id_To
        NULL,--@P_Contract_Name_From
        NULL,--@P_Contract_Name_To
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        NULL,--@P_Check_Date_From
        NULL,--@P_Check_Date_To
        @P_Work_Start_Date_From,
        @P_Work_Start_Date_To,
        @P_Work_State,
        @P_Res_State,
		@P_Is_Gtn_Process

      EXECUTE Capspay.rp_stt_billings_v2
        @P_Eor,
        @P_Invoice_Group_Id_From,
        @P_Invoice_Group_Id_To,
        NULL,--@P_Invoice_Id_From
        NULL,--@P_Invoice_Id_To
        @P_Invoice_Id_From,
        @P_Invoice_Id_To,
        @P_Batch_Id_From,
        @P_Batch_Id_To,
        @P_Office_Id,--@P_Office_Id_From
        @P_Office_Id,--@P_Office_Id_To
        NULL,--@P_Process_Center_Name_From
        NULL,--@P_Process_Center_Name_To
        @P_Client_Id,
        @P_Project_Id,
        NULL,--@P_Union_Local_Id_From
        NULL,--@P_Union_Local_Id_To
        NULL,--@P_Union_Id_From
        NULL,--@P_Union_Id_To
        NULL,--@P_Contract_Id_From
        NULL,--@P_Contract_Id_To
        NULL,--@P_Contract_Name_From
        NULL,--@P_Contract_Name_To
        @P_Invoice_Date_From,--@P_Invoice_Date_From
        @P_Invoice_Date_To,--@P_Invoice_Date_To
        NULL,--@P_Check_Date_From
        NULL--@P_Check_Date_To
      EXECUTE Capspay.rp_stt_fringes_v2
        @P_Eor,
        @P_Invoice_Group_Id_From,
        @P_Invoice_Group_Id_To,
        NULL,--@P_Invoice_Id_From
        NULL,--@P_Invoice_Id_To
        @P_Invoice_Id_From,
        @P_Invoice_Id_To,
        @P_Batch_Id_From,
        @P_Batch_Id_To,
        @P_Office_Id,--@P_Office_Id_From
        @P_Office_Id,--@P_Office_Id_To
        NULL,--@P_Process_Center_Name_From
        NULL,--@P_Process_Center_Name_To
        @P_Client_Id,
        @P_Project_Id,
        NULL,--@P_Union_Local_From
        NULL,--@P_Union_Local_To
        NULL,--@P_Union_Id_From
        NULL,--@P_Union_Id_To
        NULL,--@P_Contract_Id_From
        NULL,--@P_Contract_Id_To
        NULL,--@P_Contract_Name_From
        NULL,--@P_Contract_Name_To
        @P_Invoice_Date_From,--@P_Invoice_Date_From
        @P_Invoice_Date_To,--@P_Invoice_Date_To
        NULL,--@P_Check_Date_From
        NULL--@P_Check_Date_To
      EXECUTE Capspay.rp_stt_batch_billings
        @P_Eor,
        @P_Invoice_Group_Id_From,
        @P_Invoice_Group_Id_To,
        NULL,--@P_Invoice_Id_From
        NULL,--@P_Invoice_Id_To
        @P_Invoice_Id_From,
        @P_Invoice_Id_To,
        @P_Batch_Id_From,
        @P_Batch_Id_To,
        @P_Office_Id,
        @P_Office_Id,
        NULL,--@P_Process_Center_Name_From,
        NULL,--@P_Process_Center_Name_From,
        @P_Client_Id,
        @P_Project_Id,
        @P_Invoice_Date_From,
        @P_Invoice_Date_To

      IF OBJECT_ID('tempdb..#stt_earnings2') IS NOT NULL
        DROP TABLE #stt_earnings2

      CREATE TABLE #stt_earnings2
        (
           ideor        BIGINT,
           idcost_group BIGINT,
           tk1_val      VARCHAR(50)
        )

      INSERT #stt_earnings2
      SELECT DISTINCT
             #stt_Earnings.ideor,
             #stt_Earnings.idcost_group,
             COALESCE(tk1_val, '') AS tk1_val
      FROM   #stt_earnings

      IF OBJECT_ID('tempdb..#stt_billings2') IS NOT NULL
        DROP TABLE #stt_billings2

      CREATE TABLE #stt_billings2
        (
           ideor        BIGINT,
           idcost_group BIGINT,
           tk1_val      VARCHAR(50)
        )

      INSERT #stt_billings2
      SELECT     DISTINCT
                 b.ideor,
                 ISNULL(proj.cost_group_id, cl.cost_group_id) AS idcost_group,
                 COALESCE(tk1_val, '') AS tk1_val
      FROM       #stt_billings b
      INNER JOIN Capspay.Cl_Client cl ON b.idclient = cl.client_id
	  INNER JOIN Capspay.Cl_Project proj ON proj.client_id = cl.client_id

      IF OBJECT_ID('tempdb..#stt_fringes2') IS NOT NULL
        DROP TABLE #stt_fringes2

      CREATE TABLE #stt_fringes2
        (
           ideor        BIGINT,
           idcost_group BIGINT,
           tk1_val      VARCHAR(50)
        )

      INSERT #stt_fringes2
      SELECT     DISTINCT
                 b.ideor,
                 ISNULL(proj.cost_group_id, cl.cost_group_id) AS idcost_group,
                 COALESCE(tk1_val, '') AS tk1_val
      FROM       #stt_fringes b
      INNER JOIN Capspay.Cl_Client cl ON b.idclient = cl.client_id
	  INNER JOIN Capspay.Cl_Project proj ON proj.client_id = cl.client_id

      IF OBJECT_ID('tempdb..#stt_batch_billings2') IS NOT NULL
        DROP TABLE #stt_batch_billings2

      CREATE TABLE #stt_batch_billings2
        (
           ideor        BIGINT,
           idcost_group BIGINT,
           tk1_val      VARCHAR(50)
        )

      INSERT #stt_batch_billings2
      SELECT     DISTINCT
                 b.ideor,
                 ISNULL(proj.cost_group_id, cl.cost_group_id) AS idcost_group,
                 COALESCE(tk1_val, '') AS tk1_val
      FROM       #stt_batch_billings b
      INNER JOIN Capspay.Cl_Client cl ON b.idclient = cl.client_id
	  INNER JOIN Capspay.Cl_Project proj ON proj.client_id = cl.client_id
      -- call rp_stt_cost_codes(peor)
      -- ;
      INSERT INTO #tworking
                  (record_type,
                   aggregateby,
                   idpay_card_gross,
                   idpay_card,
                   is_negative_adjustment,
                   idinvoice,
                   idtimecard_billing,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idtc_fringe,
                   idinvoice_group,
                   idbatch,
                   invoice_number,
                   idclient,
                   client_name,
                   tk1_name,
                   tk2_name,
                   tk3_name,
                   tk4_name,
                   tk5_name,
                   tk6_name,
                   tk7_name,
                   tk8_name,
                   tk9_name,
                   tk10_name,
                   project_name,
                   idproject,
                   invoice_date,
                   work_date,
                   work_state,
                   min_aggregateby_work_date,
                   max_aggregateby_work_date,
                   work_date_first,
                   work_date_last,
                   cost_code,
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
                   occupation,
                   union_name,
                   is_corp,
                   ideor_employee,
                   employee_name,
                   social_security,
                   regular_unit,
                   regular_amount,
                   overtime_unit,
                   overtime_amount,
                   other_unit,
                   other_amount,
                   reimbursable_unit,
                   reimbursable_amount,
                   fica,
                   medicare,
                   fui,
                   sui,
                   wc,
                   other_tax,
                   phw,
                   vacation,
                   vacation_paid,
                   holiday,
                   holiday_paid,
                   other2,
                   handling_fee,
                   ccattype,
                   ccatdesc,
                   cpono,
                   ccustprdno,
                   cprddesc,
                   ccostdesc,
                   cempyco,
                   cfedid,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone,
				   is_tax_relief)
      SELECT    DISTINCT
                'Earnings' AS record_type,
                (CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     CONVERT(VARCHAR, e.invoice_num)
                   WHEN @P_Aggregate_By = 'Job' THEN
                     e.proj_name
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     CONVERT(VARCHAR, e.ideor_employee)
                   ELSE
                     CONVERT(VARCHAR, e.invoice_num)
                 END) AS aggregateby,
                e.idpay_card_gross,
                e.idpay_card,
                e.is_negative_adjustment,
                e.idinvoice,
                NULL AS idtimecard_billing,
                e.idtimecard_header AS idtimecard_header,
                e.idtimecard_day AS idtimecard_day,
                e.idpay_sheet AS idpay_sheet,
                NULL AS idtc_fringe,
                e.idinvoice_group,
                e.idbatch,
                e.invoice_num AS invoice_number,
                e.idclient,
                e.client_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk1_name IS NULL
                         OR Su_Tracking_Key_Set.tk1_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk1_name
                 END) AS TK1_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk2_name IS NULL
                         OR Su_Tracking_Key_Set.tk2_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk2_name
                 END) AS TK2_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk3_name IS NULL
                         OR Su_Tracking_Key_Set.tk3_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk3_name
                 END) AS TK3_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk4_name IS NULL
                         OR Su_Tracking_Key_Set.tk4_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk4_name
                 END) AS TK4_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk5_name IS NULL
                         OR Su_Tracking_Key_Set.tk5_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk5_name
                 END) AS TK5_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk6_name IS NULL
                         OR Su_Tracking_Key_Set.tk6_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk6_name
                 END) AS TK6_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk7_name IS NULL
                         OR Su_Tracking_Key_Set.tk7_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk7_name
                 END) AS TK7_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk8_name IS NULL
                         OR Su_Tracking_Key_Set.tk8_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk8_name
                 END) AS TK8_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk9_name IS NULL
                         OR Su_Tracking_Key_Set.tk9_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk9_name
                 END) AS TK9_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk10_name IS NULL
                         OR Su_Tracking_Key_Set.tk10_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk10_name
                 END) AS TK10_name,
                e.proj_name AS project_name,
                e.idproject,
                e.invoice_date,
                e.work_start_date AS work_date,
                e.work_state AS work_state,
                NULL AS min_aggregateby_work_date,
                NULL AS max_aggregateby_work_date,
                NULL AS work_date_first,
                NULL AS work_date_last,
                (CASE
                   WHEN COALESCE(e.tk1_val, '') = '' THEN
                     ''
                   ELSE
                     e.tk1_val
                 END) + (CASE
                           WHEN COALESCE(e.tk2_val, '') = '' THEN
                             ''
                           ELSE
                             '|' + e.tk2_val
                         END) + (CASE
                                   WHEN COALESCE(e.tk3_val, '') = '' THEN
                                     ''
                                   ELSE
                                     '|' + e.tk3_val
                                 END) + (CASE
                                           WHEN COALESCE(e.tk4_val, '') = '' THEN
                                             ''
                                           ELSE
                                             '|' + e.tk4_val
                                         END) + (CASE
                                                   WHEN COALESCE(e.tk5_val, '') = '' THEN
                                                     ''
                                                   ELSE
                                                     '|' + e.tk5_val
                                                 END) + (CASE
                                                           WHEN COALESCE(e.tk6_val, '') = '' THEN
                                                             ''
                                                           ELSE
                                                             '|' + e.tk6_val
                                                         END) + (CASE
                                                                   WHEN COALESCE(e.tk7_val, '') = '' THEN
                                                                     ''
                                                                   ELSE
                                                                     '|' + e.tk7_val
                                                                 END) + (CASE
                                                                           WHEN COALESCE(e.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             '|' + e.tk8_val
                                                                         END) + (CASE
                                                                                   WHEN COALESCE(e.tk9_val, '') = '' THEN
                                                                                     ''
                                                                                   ELSE
                                                                                     '|' + e.tk9_val
                                                                                 END) + (CASE
                                                                                           WHEN COALESCE(e.tk10_val, '') = '' THEN
                                                                                             ''
                                                                                           ELSE
                                                                                             '|' + e.tk10_val
                                                                                         END) AS cost_code,
                COALESCE(e.tk1_val, '') AS tk1_val,
                COALESCE(e.tk2_val, '') AS tk2_val,
                COALESCE(e.tk3_val, '') AS tk3_val,
                COALESCE(e.tk4_val, '') AS tk4_val,
                COALESCE(e.tk5_val, '') AS tk5_val,
                COALESCE(e.tk6_val, '') AS tk6_val,
                COALESCE(e.tk7_val, '') AS tk7_val,
                COALESCE(e.tk8_val, '') AS tk8_val,
                COALESCE(e.tk9_val, '') AS tk9_val,
                COALESCE(e.tk10_val, '') AS tk10_val,
                '' AS tk1_val_fringe,
                e.idscheduleoccupation,
                cc.cost_group_detail_description AS occupation,
                e.union_description AS union_name,
                e.pay_card_is_corp AS is_corp,
                e.ideor_employee AS ideor_employee,
                CONCAT(ISNULL(e.eor_employee_last_name, ''), ', ', ISNULL(e.eor_employee_first_name, ''), ' ', ISNULL(e.eor_employee_middle_initial, '')) AS employee_name,
                (CASE
                   WHEN LEN(e.eor_employee_ssn) = 9 THEN
                     CONCAT('xxx-xx-', RIGHT(e.eor_employee_ssn, 4))
                   ELSE
                     e.eor_employee_ssn
                 END) AS social_security,
                (CASE
                   WHEN e.pay_type_is_regular_pay = 1
                        AND COALESCE(e.pay_type_is_vacation, 0) <> 1
                        AND COALESCE(e.pay_type_is_holiday, 0) <> 1 THEN
                     e.pay_units
                   ELSE
                     0
                 END) AS regular_unit,
                (CASE
                   WHEN e.pay_type_is_regular_pay = 1
                        AND COALESCE(e.pay_type_is_vacation, 0) <> 1
                        AND COALESCE(e.pay_type_is_holiday, 0) <> 1 THEN
                     e.pay_amount
                   ELSE
                     0
                 END) AS regular_amount,
                (CASE
                   WHEN e.pay_type_is_overtime_pay = 1
                        AND COALESCE(e.pay_type_is_vacation, 0) <> 1
                        AND COALESCE(e.pay_type_is_holiday, 0) <> 1 THEN
                     e.pay_units
                   ELSE
                     0
                 END) AS overtime_unit,
                (CASE
                   WHEN e.pay_type_is_overtime_pay = 1
                        AND COALESCE(e.pay_type_is_vacation, 0) <> 1
                        AND COALESCE(e.pay_type_is_holiday, 0) <> 1 THEN
                     e.pay_amount
                   ELSE
                     0
                 END) AS overtime_amount,
                (CASE
                   WHEN 1 NOT IN(e.pay_type_is_regular_pay, e.pay_type_is_overtime_pay, e.pay_type_is_vacation, e.pay_type_is_holiday, e.pay_type_is_expense) THEN
                     e.pay_units
                   ELSE
                     0
                 END) AS other_unit,
                (CASE
                   WHEN 1 NOT IN(e.pay_type_is_regular_pay, e.pay_type_is_overtime_pay, e.pay_type_is_vacation, e.pay_type_is_holiday, e.pay_type_is_expense) THEN
                     e.pay_amount
                   ELSE
                     0
                 END) AS other_unit,
                (CASE
                   WHEN e.pay_type_is_expense = 1 THEN
                     e.pay_units
                   ELSE
                     0
                 END) AS reimbursable_unit,
                (CASE
                   WHEN e.pay_type_is_expense = 1 THEN
                     e.pay_amount
                   ELSE
                     0
                 END) AS reimbursable_amount,
                NULL AS fica,
                NULL AS medicare,
                NULL AS fui,
                NULL AS sui,
                NULL AS wc,
                NULL AS other_tax,
                NULL AS phw,
                (CASE
                   WHEN e.pay_type_is_vacation = 1 THEN
                     e.pay_amount
                   ELSE
                     0
                 END) AS vacation,
                NULL AS vacation_paid,
                (CASE
                   WHEN e.pay_type_is_holiday = 1 THEN
                     e.pay_amount
                   ELSE
                     0
                 END) AS holiday,
                NULL AS holiday_paid,
                NULL AS other2,
                NULL AS handling_fee,
                COALESCE(cc.cat_type, '') AS ccattype,
                cc.cat_type_description AS ccatdesc,
                -- 	IFNULL(cc_cat_type.cat_type,'') AS ccattype,	
                -- 	cc_cat_type.description AS ccatdesc,	
                e.job_number AS cpono,
                COALESCE(Cl_Client_Prod_Job_Num.prod_job_num, '') AS ccustprdno,
                COALESCE(Cl_Client_Prod_Job_Num.description, '') AS cprddesc,
                --	cc.cost_code_description AS ccostdesc,
                cc.cost_group_detail_description AS ccostdesc,
                -- 	cc_cost_group_detail.description AS ccostdesc,
                e.eor_loan_out_corp_name AS cempyco,
                e.eor_loan_out_corp_fed_id AS cfedid,
                e.office_process_center_name AS process_center_name,
                e.office_addr_line_1 AS pc_addr_line_1,
                e.office_addr_line_2 AS pc_addr_line_2,
                e.office_addr_city AS pc_addr_city,
                e.office_addr_state AS pc_addr_state,
                e.office_addr_zip AS pc_addr_zip,
                e.office_addr_country AS pc_country,
                e.office_phone AS pc_phone,
				0 AS is_tax_relief
      FROM      #stt_earnings e
      LEFT JOIN Capspay.Eo_Eor_Employee_Address eoa ON e.ideor_employee = eoa.eor_employee_id
                                                       AND eoa.is_latest = 1
                                                       AND eoa.addr_type = 'P'
                                                       AND eoa.is_deleted = 0
      LEFT JOIN Capspay.Cl_Client clc ON clc.client_id = e.idclient
      LEFT JOIN Capspay.Cl_Project clp ON clp.project_id = e.idproject
      LEFT JOIN(SELECT     Cc_Cost_Code.eor_id AS ideor,
                           Cc_Cost_Code.cost_code_id AS idcost_code,
                           Cc_Cost_Code.tk1_val,
                           Cc_Cost_Code.tk2_val,
                           Cc_Cost_Code.tk3_val,
                           Cc_Cost_Code.tk4_val,
                           Cc_Cost_Code.tk5_val,
                           Cc_Cost_Code.tk6_val,
                           Cc_Cost_Code.tk7_val,
                           Cc_Cost_Code.tk8_val,
                           Cc_Cost_Code.tk9_val,
                           Cc_Cost_Code.tk10_val,
                           Cc_Cost_Code.acct_type AS cost_code_acct_type,
                           Cc_Cost_Code.description AS cost_code_description,
                           Cc_Cost_Group_Detail.description AS cost_group_detail_description,
                           Cc_Cost_Group.cost_group_id AS idCost_group,
                           Cc_Cost_Group.cost_group,
                           Cc_Cost_Group.description AS cost_group_description,
                           Cc_Cat_Type.cat_type_id AS idcat_type,
                           Cc_Cat_Type.cat_type,
                           Cc_Cat_Type.description AS cat_type_description
                FROM       #stt_earnings2
                INNER JOIN Capspay.Cc_Cost_Group ON #stt_Earnings2.idcost_group = Cc_Cost_Group.cost_group_id
                                                    AND #stt_Earnings2.ideor = Cc_Cost_Group.eor_id
                INNER JOIN Capspay.Cc_Cost_Group_Detail ON Cc_Cost_Group_Detail.cost_group_id = Cc_Cost_Group.cost_group_id
                                                           AND Cc_Cost_Group_Detail.is_deleted = 0
                                                           AND Cc_Cost_Group.is_deleted = 0
                INNER JOIN Capspay.Cc_Cost_Code ON Cc_Cost_Code.cost_code_id = Cc_Cost_Group_Detail.cost_code_id
                                                   AND Cc_Cost_Code.eor_id = Cc_Cost_Group.eor_id
                                                   AND Cc_Cost_Code.is_deleted = 0
                                                   AND COALESCE(Cc_Cost_Code.tk1_val, '') = #stt_Earnings2.tk1_val
                                                   AND Cc_Cost_Code.acct_type = Cc_Cost_Group.acct_type
                INNER JOIN Capspay.Cc_Cat_Type ON Cc_Cat_Type.cat_type_id = Cc_Cost_Group_Detail.cat_type_id
                                                  AND Cc_Cat_Type.eor_id = Cc_Cost_Group.eor_id
                                                  AND Cc_Cat_Type.is_deleted = 0
                WHERE      (COALESCE(@P_Eor, '') = ''
                             OR @P_Eor = Cc_Cost_Group.eor_id)) cc ON cc.ideor = e.ideor
                                                                      AND cc.idcost_group = COALESCE(clc.cost_group_id, clp.cost_group_id)
                                                                      AND COALESCE(cc.tk1_val, '') = COALESCE(e.tk1_val, '')
      LEFT JOIN Capspay.Cl_Client_Prod_Job_Num ON Cl_Client_Prod_Job_Num.client_prod_job_num_id = clp.client_prod_job_num_id
                                                  AND Cl_Client_Prod_Job_Num.client_id = clc.client_id
                                                  AND Cl_Client_Prod_Job_Num.is_deleted = 0
      LEFT JOIN Capspay.Su_Tracking_Key_Set ON Su_Tracking_Key_Set.tracking_key_set_id = COALESCE(clp.tracking_key_set_id, clc.tracking_key_set_id)
                                               AND Su_Tracking_Key_Set.is_deleted = 0
      WHERE     (COALESCE(@P_Eor, '') = ''
                  OR @P_Eor = e.ideor)
                AND (COALESCE(@P_Invoice_Date_From, '') = ''
                      OR @P_Invoice_Date_From <= e.invoice_date)
                AND (COALESCE(@P_Invoice_Date_To, '') = ''
                      OR @P_Invoice_Date_To >= e.invoice_date)
                AND (COALESCE(@P_Work_State, '') = ''
                      OR @P_Work_State = e.work_state)
                AND (COALESCE(@P_Res_State, '') = ''
                      OR @P_Res_State = eoa.state)
                AND (COALESCE(@P_Work_Start_Date_From, '') = ''
                      OR @P_Work_Start_Date_From <= e.work_start_date)
                AND (COALESCE(@P_Work_Start_Date_To, '') = ''
                      OR @P_Work_Start_Date_To >= e.work_start_date)

      SELECT TOP 0 *
      INTO   #tworkingearnings
      FROM   #tworking

      SELECT TOP 0 *
      INTO   #tworkingearningsclone
      FROM   #tworking

      INSERT INTO #tworkingearnings
      SELECT *
      FROM   #tworking

      INSERT INTO #tworkingearningsclone
      SELECT *
      FROM   #tworking

      INSERT INTO #tworking
                  (record_type,
                   aggregateby,
                   idpay_card_gross,
                   idpay_card,
                   idinvoice,
                   idtimecard_billing,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idtc_fringe,
                   idinvoice_group,
                   idbatch,
                   invoice_number,
                   idclient,
                   client_name,
                   tk1_name,
                   tk2_name,
                   tk3_name,
                   tk4_name,
                   tk5_name,
                   tk6_name,
                   tk7_name,
                   tk8_name,
                   tk9_name,
                   tk10_name,
                   project_name,
                   idproject,
                   invoice_date,
                   work_date,
                   work_state,
                   min_aggregateby_work_date,
                   max_aggregateby_work_date,
                   work_date_first,
                   work_date_last,
                   cost_code,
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
                   occupation,
                   idunionlocal,
                   union_name,
                   is_corp,
                   ideor_employee,
                   employee_name,
                   social_security,
                   regular_unit,
                   regular_amount,
                   overtime_unit,
                   overtime_amount,
                   other_unit,
                   other_amount,
                   reimbursable_unit,
                   reimbursable_amount,
                   fica,
                   medicare,
                   fui,
                   sui,
                   wc,
                   other_tax,
                   phw,
                   vacation,
                   vacation_paid,
                   holiday,
                   holiday_paid,
                   other2,
                   handling_fee,
                   ccattype,
                   ccatdesc,
                   cpono,
                   ccustprdno,
                   cprddesc,
                   ccostdesc,
                   cempyco,
                   cfedid,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone,
				   is_tax_relief)
      SELECT    'Billing' AS record_type,
                (CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     CONVERT(VARCHAR, b.invoice_num)
                   WHEN @P_Aggregate_By = 'Job' THEN
                     b.proj_name
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     CONVERT(VARCHAR, b.ideor_employee)
                   ELSE
                     CONVERT(VARCHAR, b.invoice_num)
                 END) AS aggregateby,
                NULL AS idpay_card_gross,
                b.idpay_card AS idpay_card,
                b.idinvoice,
                b.idtimecard_billing,
                b.idtimecard_header,
                NULL AS idtimecard_day,
                b.idpay_sheet,
                NULL AS idtc_fringe,
                b.idinvoice_group,
                b.idbatch,
                b.invoice_num AS invoice_number,
                b.idclient,
                b.client_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk1_name IS NULL
                         OR Su_Tracking_Key_Set.tk1_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk1_name
                 END) AS TK1_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk2_name IS NULL
                         OR Su_Tracking_Key_Set.tk2_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk2_name
                 END) AS TK2_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk3_name IS NULL
                         OR Su_Tracking_Key_Set.tk3_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk3_name
                 END) AS TK3_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk4_name IS NULL
                         OR Su_Tracking_Key_Set.tk4_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk4_name
                 END) AS TK4_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk5_name IS NULL
                         OR Su_Tracking_Key_Set.tk5_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk5_name
                 END) AS TK5_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk6_name IS NULL
                         OR Su_Tracking_Key_Set.tk6_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk6_name
                 END) AS TK6_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk7_name IS NULL
                         OR Su_Tracking_Key_Set.tk7_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk7_name
                 END) AS TK7_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk8_name IS NULL
                         OR Su_Tracking_Key_Set.tk8_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk8_name
                 END) AS TK8_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk9_name IS NULL
                         OR Su_Tracking_Key_Set.tk9_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk9_name
                 END) AS TK9_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk10_name IS NULL
                         OR Su_Tracking_Key_Set.tk10_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk10_name
                 END) AS TK10_name,
                b.proj_name AS project_name,
                b.idproject,
                b.invoice_date,
                b.work_date AS work_date,
                b.work_state AS work_state,
                NULL AS min_aggregateby_work_date,
                NULL AS max_aggregateby_work_date,
                NULL AS work_date_first,
                NULL AS work_date_last,
                (CASE
                   WHEN COALESCE(b.tk1_val, '') = '' THEN
                     ''
                   ELSE
                     b.tk1_val
                 END) + (CASE
                           WHEN COALESCE(b.tk2_val, '') = '' THEN
                             ''
                           ELSE
                             '|' + b.tk2_val
                         END) + (CASE
                                   WHEN COALESCE(b.tk3_val, '') = '' THEN
                                     ''
                                   ELSE
                                     '|' + b.tk3_val
                                 END) + (CASE
                                           WHEN COALESCE(b.tk4_val, '') = '' THEN
                                             ''
                                           ELSE
                                             '|' + b.tk4_val
                                         END) + (CASE
                                                   WHEN COALESCE(b.tk5_val, '') = '' THEN
                                                     ''
                                                   ELSE
                                                     '|' + b.tk5_val
                                                 END) + (CASE
                                                           WHEN COALESCE(b.tk6_val, '') = '' THEN
                                                             ''
                                                           ELSE
                                                             '|' + b.tk6_val
                                                         END) + (CASE
                                                                   WHEN COALESCE(b.tk7_val, '') = '' THEN
                                                                     ''
                                                                   ELSE
                                                                     '|' + b.tk7_val
                                                                 END) + (CASE
                                                                           WHEN COALESCE(b.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             '|' + b.tk8_val
                                                                         END) + (CASE
                                                                                   WHEN COALESCE(b.tk9_val, '') = '' THEN
                                                                                     ''
                                                                                   ELSE
                                                                                     '|' + b.tk9_val
                                                                                 END) + (CASE
                                                                                           WHEN COALESCE(b.tk10_val, '') = '' THEN
                                                                                             ''
                                                                                           ELSE
                                                                                             '|' + b.tk10_val
                                                                                         END) AS cost_code,
                COALESCE(b.tk1_val, '') AS tk1_val,
                COALESCE(b.tk2_val, '') AS tk2_val,
                COALESCE(b.tk3_val, '') AS tk3_val,
                COALESCE(b.tk4_val, '') AS tk4_val,
                COALESCE(b.tk5_val, '') AS tk5_val,
                COALESCE(b.tk6_val, '') AS tk6_val,
                COALESCE(b.tk7_val, '') AS tk7_val,
                COALESCE(b.tk8_val, '') AS tk8_val,
                COALESCE(b.tk9_val, '') AS tk9_val,
                COALESCE(b.tk10_val, '') AS tk10_val,
                b.tk1_val_fringe AS tk1_val_fringe,
                Hg_Schedule_Occupation.schedule_occupation_id AS idScheduleOccupation,
                cc.cost_group_detail_description AS occupation,
                Ax_Union_Local.union_local_id AS idUnionLocal,
                Ax_Union_Local.description AS union_name,
                b.pay_card_is_corp AS is_corp,
                b.ideor_employee AS ideor_employee,
                ISNULL(b.eor_employee_last_name, '') + ', '
                + ISNULL(b.eor_employee_first_name, '') + ' '
                + ISNULL(b.eor_employee_middle_initial, '') AS employee_name,
                (CASE
                   WHEN LEN(b.eor_employee_ssn) = 9 THEN
                     'xxx-xx-' + RIGHT(b.eor_employee_ssn, 4)
                   ELSE
                     b.eor_employee_ssn
                 END) AS social_security,
                NULL AS regular_unit,
                NULL AS regular_amount,
                NULL AS overtime_unit,
                NULL AS overtime_amount,
                NULL AS other_unit,
                NULL AS other_unit,
                NULL AS reimbursable_unit,
                NULL AS reimbursable_amount,
                b.er_fica AS fica,
                b.er_medicare AS medicare,
                b.er_futa AS fui,
                b.er_suta AS sui,
                b.wc_amount AS wc,
                ((CASE
                    WHEN tax_type_is_employer = 1 THEN
                      b.tax_amount
                    ELSE
                      0
                  END) - b.er_fica - b.er_medicare - b.er_futa - b.er_suta) AS other_tax,
                NULL AS phw,
                NULL AS vacation,
                NULL AS vacation_paid,
                NULL AS holiday,
                NULL AS holiday_paid,
                (CASE
                   WHEN b.line_type NOT IN('T', 'W', 'F') THEN
                     b.amount
                   ELSE
                     0
                 END) AS other2,
                b.fee_amount AS handling_fee,
                COALESCE(cc.cat_type, '') AS ccattype,
                cc.cat_type_description AS ccatdesc,
                b.job_number AS cpono,
                COALESCE(Cl_Client_Prod_Job_Num.prod_job_num, '') AS ccustprdno,
                COALESCE(Cl_Client_Prod_Job_Num.description, '') AS cprddesc,
                cc.cost_group_detail_description AS ccostdesc,
                b.eor_loan_out_corp_name AS cempyco,
                b.eor_loan_out_corp_fed_id AS cfedid,
                b.office_process_center_name AS process_center_name,
                b.office_addr_line_1 AS pc_addr_line_1,
                b.office_addr_line_2 AS pc_addr_line_2,
                b.office_addr_city AS pc_addr_city,
                b.office_addr_state AS pc_addr_state,
                b.office_addr_zip AS pc_addr_zip,
                b.office_addr_country AS pc_country,
                b.office_phone AS pc_phone,
				btax.is_tax_relief AS is_tax_relief
      FROM      #stt_billings b
      LEFT JOIN Capspay.Tc_Timecard_Header ON Tc_Timecard_Header.timecard_header_id = b.idtimecard_header
                                              AND Tc_Timecard_Header.is_deleted = 0
      LEFT JOIN(SELECT idtimecard_header,
                       work_date,
                       MAX(idpay_card_gross) AS idpay_card_gross
                FROM   #tworkingearnings
                GROUP  BY
                 idtimecard_header,
                 work_date) tWorkingEarnings_filter ON tWorkingEarnings_filter.idtimecard_header = b.idtimecard_header
                                                       AND tWorkingEarnings_filter.work_date = b.work_date
      LEFT JOIN #tworkingearningsclone ON #tworkingearningsclone.idpay_card_gross = tWorkingEarnings_filter.idpay_card_gross
      LEFT JOIN Capspay.Eo_Eor_Employee_Address eoa ON b.ideor_employee = eoa.eor_employee_id
                                                       AND eoa.is_deleted = 0
                                                       AND eoa.addr_type = 'P'
                                                       AND eoa.is_latest = 1
      LEFT JOIN Capspay.Cl_Client clc ON clc.client_id = b.idclient
      LEFT JOIN Capspay.Cl_Project clp ON clp.project_id = b.idproject
      LEFT JOIN(SELECT     Cc_Cost_Code.eor_id AS ideor,
                           Cc_Cost_Code.cost_code_id AS idcost_code,
                           Cc_Cost_Code.tk1_val,
                           Cc_Cost_Code.tk2_val,
                           Cc_Cost_Code.tk3_val,
                           Cc_Cost_Code.tk4_val,
                           Cc_Cost_Code.tk5_val,
                           Cc_Cost_Code.tk6_val,
                           Cc_Cost_Code.tk7_val,
                           Cc_Cost_Code.tk8_val,
                           Cc_Cost_Code.tk9_val,
                           Cc_Cost_Code.tk10_val,
                           Cc_Cost_Code.acct_type AS cost_code_acct_type,
                           Cc_Cost_Code.description AS cost_code_description,
                           Cc_Cost_Group_Detail.description AS cost_group_detail_description,
                           Cc_Cost_Group.cost_group_id AS idCost_group,
                           Cc_Cost_Group.cost_group,
                           Cc_Cost_Group.description AS cost_group_description,
                           Cc_Cat_Type.cat_type_id AS idcat_type,
                           Cc_Cat_Type.cat_type,
                           Cc_Cat_Type.description AS cat_type_description
                FROM       #stt_billings2
                INNER JOIN Capspay.Cc_Cost_Group ON #stt_Billings2.idcost_group = Cc_Cost_Group.cost_group_id
                                                    AND #stt_Billings2.ideor = Cc_Cost_Group.eor_id
                INNER JOIN Capspay.Cc_Cost_Group_Detail ON Cc_Cost_Group_Detail.cost_group_id = Cc_Cost_Group.cost_group_id
                                                           AND Cc_Cost_Group_Detail.is_deleted = 0
                                                           AND Cc_Cost_Group.is_deleted = 0
                INNER JOIN Capspay.Cc_Cost_Code ON Cc_Cost_Code.cost_code_id = Cc_Cost_Group_Detail.cost_code_id
                                                   AND Cc_Cost_Code.eor_id = Cc_Cost_Group.eor_id
                                                   AND Cc_Cost_Code.is_deleted = 0
                                                   AND COALESCE(Cc_Cost_Code.tk1_val, '') = #stt_Billings2.tk1_val
                                                   AND Cc_Cost_Code.acct_type = Cc_Cost_Group.acct_type
                INNER JOIN Capspay.Cc_Cat_Type ON Cc_Cat_Type.cat_type_id = Cc_Cost_Group_Detail.cat_type_id
                                                  AND Cc_Cat_Type.eor_id = Cc_Cost_Group.eor_id
                                                  AND Cc_Cat_Type.is_deleted = 0
                WHERE      (COALESCE(@P_Eor, '') = ''
                             OR @P_Eor = Cc_Cost_Group.eor_id)) cc ON cc.ideor = b.ideor
                                                                      AND cc.idcost_group = COALESCE(clp.cost_group_id,clc.cost_group_id)
                                                                      AND COALESCE(cc.tk1_val, '') = COALESCE(b.tk1_val, '')
      LEFT JOIN Capspay.Cl_Client_Prod_Job_Num ON Cl_Client_Prod_Job_Num.client_prod_job_num_id = clp.client_prod_job_num_id
                                                  AND Cl_Client_Prod_Job_Num.client_id = clc.client_id
                                                  AND Cl_Client_Prod_Job_Num.is_deleted = 0
      LEFT JOIN Capspay.Su_Tracking_Key_Set ON Su_Tracking_Key_Set.tracking_key_set_id = COALESCE(clp.tracking_key_set_id, clc.tracking_key_set_id)
                                               AND Su_Tracking_Key_Set.is_deleted = 0
      LEFT JOIN Capspay.Ax_Union_Local ON Ax_Union_Local.union_local_id = Tc_Timecard_Header.union_local_id
      LEFT JOIN Capspay.Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = #tworkingearningsclone.idscheduleoccupation
                                                  AND Hg_Schedule_Occupation.is_deleted = 0
      LEFT JOIN Capspay.Cf_Fee_Type ON Cf_Fee_Type.fee_type_id = b.idfee_type
      LEFT JOIN Capspay.Cc_Overhead_Type ON Cc_Overhead_Type.overhead_type_id = Cf_Fee_Type.overhead_type_id
	  LEFT JOIN CapsPay.Tc_Timecard_Billing_Tax btax ON b.idtimecard_billing = btax.Timecard_Billing_Tax_Id
                                                 AND btax.is_deleted = 0
      WHERE     (COALESCE(@P_Eor, '') = ''
                  OR @P_Eor = b.ideor)
                AND (COALESCE(@P_Invoice_Date_From, '') = ''
                      OR @P_Invoice_Date_From <= b.invoice_date)
                AND (COALESCE(@P_Invoice_Date_To, '') = ''
                      OR @P_Invoice_Date_To >= b.invoice_date)
                AND (COALESCE(@P_Work_State, '') = ''
                      OR @P_Work_State = b.work_state)
                AND (COALESCE(@P_Res_State, '') = ''
                      OR @P_Res_State = eoa.state)

      INSERT INTO #tworking
                  (record_type,
                   aggregateby,
                   idpay_card_gross,
                   idpay_card,
                   idinvoice,
                   idtimecard_billing,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idtc_fringe,
                   idinvoice_group,
                   idbatch,
                   invoice_number,
                   idclient,
                   client_name,
                   tk1_name,
                   tk2_name,
                   tk3_name,
                   tk4_name,
                   tk5_name,
                   tk6_name,
                   tk7_name,
                   tk8_name,
                   tk9_name,
                   tk10_name,
                   project_name,
                   idproject,
                   invoice_date,
                   work_date,
                   work_state,
                   min_aggregateby_work_date,
                   max_aggregateby_work_date,
                   work_date_first,
                   work_date_last,
                   cost_code,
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
                   occupation,
                   idunionlocal,
                   union_name,
                   is_corp,
                   ideor_employee,
                   employee_name,
                   social_security,
                   regular_unit,
                   regular_amount,
                   overtime_unit,
                   overtime_amount,
                   other_unit,
                   other_amount,
                   reimbursable_unit,
                   reimbursable_amount,
                   fica,
                   medicare,
                   fui,
                   sui,
                   wc,
                   other_tax,
                   phw,
                   vacation,
                   vacation_paid,
                   holiday,
                   holiday_paid,
                   other2,
                   handling_fee,
                   ccattype,
                   ccatdesc,
                   cpono,
                   ccustprdno,
                   cprddesc,
                   ccostdesc,
                   cempyco,
                   cfedid,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone,
				   is_tax_relief)
      SELECT    'Fringe' AS record_type,
                (CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     CONVERT(VARCHAR, f.invoice_num)
                   WHEN @P_Aggregate_By = 'Job' THEN
                     f.proj_name
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     CONVERT(VARCHAR, f.ideor_employee)
                   ELSE
                     CONVERT(VARCHAR, f.invoice_num)
                 END) AS aggregateby,
                NULL AS idpay_card_gross,
                f.idpay_card AS idpay_card,
                f.idinvoice,
                NULL AS idtimecard_billing,
                f.idtimecard_header,
                f.idtimecard_day,
                f.idpay_sheet,
                f.idtc_fringe,
                f.idinvoice_group,
                f.idbatch,
                f.invoice_num AS invoice_number,
                f.idclient,
                f.client_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk1_name IS NULL
                         OR Su_Tracking_Key_Set.tk1_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk1_name
                 END) AS TK1_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk2_name IS NULL
                         OR Su_Tracking_Key_Set.tk2_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk2_name
                 END) AS TK2_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk3_name IS NULL
                         OR Su_Tracking_Key_Set.tk3_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk3_name
                 END) AS TK3_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk4_name IS NULL
                         OR Su_Tracking_Key_Set.tk4_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk4_name
                 END) AS TK4_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk5_name IS NULL
                         OR Su_Tracking_Key_Set.tk5_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk5_name
                 END) AS TK5_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk6_name IS NULL
                         OR Su_Tracking_Key_Set.tk6_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk6_name
                 END) AS TK6_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk7_name IS NULL
                         OR Su_Tracking_Key_Set.tk7_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk7_name
                 END) AS TK7_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk8_name IS NULL
                         OR Su_Tracking_Key_Set.tk8_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk8_name
                 END) AS TK8_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk9_name IS NULL
                         OR Su_Tracking_Key_Set.tk9_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk9_name
                 END) AS TK9_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk10_name IS NULL
                         OR Su_Tracking_Key_Set.tk10_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk10_name
                 END) AS TK10_name,
                f.proj_name AS project_name,
                f.idproject,
                f.invoice_date,
                #tworkingearningsclone.work_date AS work_date,
                #tworkingearningsclone.work_state AS work_state,
                NULL AS min_aggregateby_work_date,
                NULL AS max_aggregateby_work_date,
                NULL AS work_date_first,
                NULL AS work_date_last,
                (CASE
                   WHEN COALESCE(f.tk1_val, '') = '' THEN
                     ''
                   ELSE
                     f.tk1_val
                 END) + (CASE
                           WHEN COALESCE(f.tk2_val, '') = '' THEN
                             ''
                           ELSE
                             '|' + f.tk2_val
                         END) + (CASE
                                   WHEN COALESCE(f.tk3_val, '') = '' THEN
                                     ''
                                   ELSE
                                     '|' + f.tk3_val
                                 END) + (CASE
                                           WHEN COALESCE(f.tk4_val, '') = '' THEN
                                             ''
                                           ELSE
                                             '|' + f.tk4_val
                                         END) + (CASE
                                                   WHEN COALESCE(f.tk5_val, '') = '' THEN
                                                     ''
                                                   ELSE
                                                     '|' + f.tk5_val
                                                 END) + (CASE
                                                           WHEN COALESCE(f.tk6_val, '') = '' THEN
                                                             ''
                                                           ELSE
                                                             '|' + f.tk6_val
                                                         END) + (CASE
                                                                   WHEN COALESCE(f.tk7_val, '') = '' THEN
                                                                     ''
                                                                   ELSE
                                                                     '|' + f.tk7_val
                                                                 END) + (CASE
                                                                           WHEN COALESCE(f.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             '|' + f.tk8_val
                                                                         END) + (CASE
                                                                                   WHEN COALESCE(f.tk9_val, '') = '' THEN
                                                                                     ''
                                                                                   ELSE
                                                                                     '|' + f.tk9_val
                                                                                 END) + (CASE
                                                                                           WHEN COALESCE(f.tk10_val, '') = '' THEN
                                                                                             ''
                                                                                           ELSE
                                                                                             '|' + f.tk10_val
                                                                                         END) AS cost_code,
                COALESCE(f.tk1_val, '') AS tk1_val,
                COALESCE(f.tk2_val, '') AS tk2_val,
                COALESCE(f.tk3_val, '') AS tk3_val,
                COALESCE(f.tk4_val, '') AS tk4_val,
                COALESCE(f.tk5_val, '') AS tk5_val,
                COALESCE(f.tk6_val, '') AS tk6_val,
                COALESCE(f.tk7_val, '') AS tk7_val,
                COALESCE(f.tk8_val, '') AS tk8_val,
                COALESCE(f.tk9_val, '') AS tk9_val,
                COALESCE(f.tk10_val, '') AS tk10_val,
                f.tk1_val_fringe AS tk1_val_fringe,
                -- 	f.occ_description AS occupation,
                -- 	f.union_description AS union_name,
                Hg_Schedule_Occupation.schedule_occupation_id AS idScheduleOccupation,
                cc.cost_group_detail_description AS occupation,
                Ax_Union_Local.union_local_id AS idUnionLocal,
                Ax_Union_Local.description AS union_name,
                f.pay_card_is_corp AS is_corp,
                f.ideor_employee AS ideor_employee,
                CONCAT(ISNULL(f.eor_employee_last_name, ''), ', ', ISNULL(f.eor_employee_first_name, ''), ' ', ISNULL(f.eor_employee_middle_initial, '')) AS employee_name,
                (CASE
                   WHEN LEN(f.eor_employee_ssn) = 9 THEN
                     'xxx-xx-' + RIGHT(f.eor_employee_ssn, 4)
                   ELSE
                     f.eor_employee_ssn
                 END) AS social_security,
                NULL AS regular_unit,
                NULL AS regular_amount,
                NULL AS overtime_unit,
                NULL AS overtime_amount,
                NULL AS other_unit,
                NULL AS other_unit,
                NULL AS reimbursable_unit,
                NULL AS reimbursable_amount,
                NULL AS fica,
                NULL AS medicare,
                NULL AS fui,
                NULL AS sui,
                NULL AS wc,
                NULL AS other_tax,
                (CASE
                   WHEN f.fringe_type_is_vacation = 0
                        AND f.fringe_type_is_holiday = 0 THEN
                     f.fringe_amount
                   ELSE
                     0
                 END) AS phw,
                NULL AS vacation,
                NULL AS vacation_paid,
                NULL AS holiday,
                NULL AS holiday_paid,
                NULL AS other2,
                NULL AS handling_fee,
                COALESCE(cc.cat_type, '') AS ccattype,
                cc.cat_type_description AS ccatdesc,
                -- 	IFNULL(cc_cat_type.cat_type,'') AS ccattype,	
                -- 	cc_cat_type.description AS ccatdesc,
                f.job_number AS cpono,
                COALESCE(Cl_Client_Prod_Job_Num.prod_job_num, '') AS ccustprdno,
                COALESCE(Cl_Client_Prod_Job_Num.description, '') AS cprddesc,
                --	cc.cost_code_description AS ccostdesc,
                cc.cost_group_detail_description AS ccostdesc,
                --	cc_cost_group_detail.description AS ccostdesc,
                f.eor_loan_out_corp_name AS cempyco,
                f.eor_loan_out_corp_fed_id AS cfedid,
                f.office_process_center_name AS process_center_name,
                f.office_addr_line_1 AS pc_addr_line_1,
                f.office_addr_line_2 AS pc_addr_line_2,
                f.office_addr_city AS pc_addr_city,
                f.office_addr_state AS pc_addr_state,
                f.office_addr_zip AS pc_addr_zip,
                f.office_addr_country AS pc_country,
                f.office_phone AS pc_phone,
				0 AS is_tax_relief
      FROM      #stt_fringes f
      LEFT JOIN Capspay.Tc_Timecard_Header ON Tc_Timecard_Header.timecard_header_id = f.idtimecard_header
                                              AND Tc_Timecard_Header.is_deleted = 0
      LEFT JOIN Capspay.Tc_Timecard_Day ON Tc_Timecard_Day.timecard_header_id = f.idtimecard_header
                                           AND Tc_Timecard_Day.timecard_day_id = f.idtimecard_day
                                           AND Tc_Timecard_Day.is_deleted = 0
      LEFT JOIN(SELECT idtimecard_header,
                       idtimecard_day,
                       work_date,
                       MAX(idpay_card_gross) AS idpay_card_gross
                FROM   #tworkingearnings
                GROUP  BY
                 idtimecard_header,
                 idtimecard_day,
                 work_date) tWorkingEarnings_filter ON tWorkingEarnings_filter.idtimecard_header = Tc_Timecard_Day.timecard_header_id
                                                       AND tWorkingEarnings_filter.idtimecard_day = Tc_Timecard_Day.timecard_day_id
                                                       AND tWorkingEarnings_filter.work_date = Tc_Timecard_Day.g_date
      LEFT JOIN #tworkingearningsclone ON #tworkingearningsclone.idpay_card_gross = tWorkingEarnings_filter.idpay_card_gross
      LEFT JOIN Capspay.Eo_Eor_Employee_Address eoa ON f.ideor_employee = eoa.eor_employee_id
                                                       AND eoa.is_deleted = 0
                                                       AND eoa.addr_type = 'P'
                                                       AND eoa.is_latest = 1
      LEFT JOIN Capspay.Cl_Client clc ON clc.client_id = f.idclient
      LEFT JOIN Capspay.Cl_Project clp ON clp.project_id = f.idproject
      LEFT JOIN(SELECT     Cc_Cost_Code.eor_id AS ideor,
                           Cc_Cost_Code.cost_code_id AS idcost_code,
                           Cc_Cost_Code.tk1_val,
                           Cc_Cost_Code.tk2_val,
                           Cc_Cost_Code.tk3_val,
                           Cc_Cost_Code.tk4_val,
                           Cc_Cost_Code.tk5_val,
                           Cc_Cost_Code.tk6_val,
                           Cc_Cost_Code.tk7_val,
                           Cc_Cost_Code.tk8_val,
                           Cc_Cost_Code.tk9_val,
                           Cc_Cost_Code.tk10_val,
                           Cc_Cost_Code.acct_type AS cost_code_acct_type,
                           Cc_Cost_Code.description AS cost_code_description,
                           Cc_Cost_Group_Detail.description AS cost_group_detail_description,
                           Cc_Cost_Group.cost_group_id AS idCost_group,
                           Cc_Cost_Group.cost_group,
                           Cc_Cost_Group.description AS cost_group_description,
                           Cc_Cat_Type.cat_type_id AS idcat_type,
                           Cc_Cat_Type.cat_type,
                           Cc_Cat_Type.description AS cat_type_description
                FROM       #stt_fringes2
                INNER JOIN Capspay.Cc_Cost_Group ON #stt_Fringes2.idcost_group = Cc_Cost_Group.cost_group_id
                                                    AND #stt_Fringes2.ideor = Cc_Cost_Group.eor_id
                INNER JOIN Capspay.Cc_Cost_Group_Detail ON Cc_Cost_Group_Detail.cost_group_id = Cc_Cost_Group.cost_group_id
                                                           AND Cc_Cost_Group_Detail.is_deleted = 0
                                                           AND Cc_Cost_Group.is_deleted = 0
                INNER JOIN Capspay.Cc_Cost_Code ON Cc_Cost_Code.cost_code_id = Cc_Cost_Group_Detail.cost_code_id
                                                   AND Cc_Cost_Code.eor_id = Cc_Cost_Group.eor_id
                                                   AND COALESCE(Cc_Cost_Code.tk1_val, '') = #stt_Fringes2.tk1_val
                                                   AND Cc_Cost_Code.is_deleted = 0
                                                   AND Cc_Cost_Code.acct_type = Cc_Cost_Group.acct_type
                INNER JOIN Capspay.Cc_Cat_Type ON Cc_Cat_Type.cat_type_id = Cc_Cost_Group_Detail.cat_type_id
                                                  AND Cc_Cat_Type.eor_id = Cc_Cost_Group.eor_id
                                                  AND Cc_Cat_Type.is_deleted = 0
                WHERE      (COALESCE(@P_Eor, '') = ''
                             OR @P_Eor = Cc_Cost_Group.eor_id)) cc ON cc.ideor = f.ideor
                                                                      AND cc.idcost_group = COALESCE(clp.cost_group_id,clc.cost_group_id)
                                                                      AND COALESCE(cc.tk1_val, '') = COALESCE(f.tk1_val, '')
      LEFT JOIN Capspay.Cl_Client_Prod_Job_Num ON Cl_Client_Prod_Job_Num.client_prod_job_num_id = clp.client_prod_job_num_id
                                                  AND Cl_Client_Prod_Job_Num.client_id = clc.client_id
                                                  AND Cl_Client_Prod_Job_Num.is_deleted = 0
      LEFT JOIN Capspay.Su_Tracking_Key_Set ON Su_Tracking_Key_Set.tracking_key_set_id = COALESCE(clp.tracking_key_set_id, clc.tracking_key_set_id)
                                               AND Su_Tracking_Key_Set.is_deleted = 0
      LEFT JOIN Capspay.Ax_Union_Local ON Ax_Union_Local.union_local_id = Tc_Timecard_Header.union_local_id
      LEFT JOIN Capspay.Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = #tworkingearningsclone.idscheduleoccupation
      WHERE     f.fringe_line_pay_to_employee = 0
                AND (COALESCE(@P_Eor, '') = ''
                      OR @P_Eor = f.ideor)
                AND (COALESCE(@P_Invoice_Date_From, '') = ''
                      OR @P_Invoice_Date_From <= f.invoice_date)
                AND (COALESCE(@P_Invoice_Date_To, '') = ''
                      OR @P_Invoice_Date_To >= f.invoice_date)
                AND (COALESCE(@P_Work_State, '') = ''
                      OR @P_Work_State = #tworkingearningsclone.work_state)
                AND (COALESCE(@P_Res_State, '') = ''
                      OR @P_Res_State = eoa.state)

      INSERT INTO #tworking
                  (record_type,
                   aggregateby,
                   idpay_card_gross,
                   idpay_card,
                   idinvoice,
                   idtimecard_billing,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idtc_fringe,
                   idinvoice_group,
                   idbatch,
                   invoice_number,
                   idclient,
                   client_name,
                   tk1_name,
                   tk2_name,
                   tk3_name,
                   tk4_name,
                   tk5_name,
                   tk6_name,
                   tk7_name,
                   tk8_name,
                   tk9_name,
                   tk10_name,
                   project_name,
                   idproject,
                   invoice_date,
                   work_date,
                   work_state,
                   min_aggregateby_work_date,
                   max_aggregateby_work_date,
                   work_date_first,
                   work_date_last,
                   cost_code,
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
                   occupation,
                   idunionlocal,
                   union_name,
                   is_corp,
                   ideor_employee,
                   employee_name,
                   social_security,
                   regular_unit,
                   regular_amount,
                   overtime_unit,
                   overtime_amount,
                   other_unit,
                   other_amount,
                   reimbursable_unit,
                   reimbursable_amount,
                   fica,
                   medicare,
                   fui,
                   sui,
                   wc,
                   other_tax,
                   phw,
                   vacation,
                   vacation_paid,
                   holiday,
                   holiday_paid,
                   other2,
                   handling_fee,
                   ccattype,
                   ccatdesc,
                   cpono,
                   ccustprdno,
                   cprddesc,
                   ccostdesc,
                   cempyco,
                   cfedid,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone,
				   is_tax_relief)
      SELECT    'Billing' AS record_type,
                (CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     CONVERT(VARCHAR, b.invoice_num)
                   WHEN @P_Aggregate_By = 'Job' THEN
                     b.proj_name
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     NULL
                   ELSE
                     CONVERT(VARCHAR, b.invoice_num)
                 END) AS aggregateby,
                NULL AS idpay_card_gross,
                NULL AS idpay_card,
                b.idinvoice,
                NULL AS idtimecard_billing,
                NULL AS idtimecard_header,
                NULL AS idtimecard_day,
                NULL AS idpay_sheet,
                NULL AS idtc_fringe,
                b.idinvoice_group,
                b.idbatch,
                b.invoice_num AS invoice_number,
                b.idclient,
                b.client_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk1_name IS NULL
                         OR Su_Tracking_Key_Set.tk1_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk1_name
                 END) AS TK1_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk2_name IS NULL
                         OR Su_Tracking_Key_Set.tk2_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk2_name
                 END) AS TK2_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk3_name IS NULL
                         OR Su_Tracking_Key_Set.tk3_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk3_name
                 END) AS TK3_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk4_name IS NULL
                         OR Su_Tracking_Key_Set.tk4_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk4_name
                 END) AS TK4_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk5_name IS NULL
                         OR Su_Tracking_Key_Set.tk5_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk5_name
                 END) AS TK5_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk6_name IS NULL
                         OR Su_Tracking_Key_Set.tk6_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk6_name
                 END) AS TK6_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk7_name IS NULL
                         OR Su_Tracking_Key_Set.tk7_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk7_name
                 END) AS TK7_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk8_name IS NULL
                         OR Su_Tracking_Key_Set.tk8_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk8_name
                 END) AS TK8_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk9_name IS NULL
                         OR Su_Tracking_Key_Set.tk9_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk9_name
                 END) AS TK9_name,
                (CASE
                   WHEN Su_Tracking_Key_Set.tk10_name IS NULL
                         OR Su_Tracking_Key_Set.tk10_name = '' THEN
                     ''
                   ELSE
                     Su_Tracking_Key_Set.tk10_name
                 END) AS TK10_name,
                b.proj_name AS project_name,
                b.idproject,
                b.invoice_date,
                b.work_date AS work_date,
                NULL AS work_state,
                NULL AS min_aggregateby_work_date,
                NULL AS max_aggregateby_work_date,
                NULL AS work_date_first,
                NULL AS work_date_last,
                (CASE
                   WHEN COALESCE(b.tk1_val, '') = '' THEN
                     ''
                   ELSE
                     b.tk1_val
                 END) + (CASE
                           WHEN COALESCE(b.tk2_val, '') = '' THEN
                             ''
                           ELSE
                             '|' + b.tk2_val
                         END) + (CASE
                                   WHEN COALESCE(b.tk3_val, '') = '' THEN
                                     ''
                                   ELSE
                                     '|' + b.tk3_val
                                 END) + (CASE
                                           WHEN COALESCE(b.tk4_val, '') = '' THEN
                                             ''
                                           ELSE
                                             '|' + b.tk4_val
                                         END) + (CASE
                                                   WHEN COALESCE(b.tk5_val, '') = '' THEN
                                                     ''
                                                   ELSE
                                                     '|' + b.tk5_val
                                                 END) + (CASE
                                                           WHEN COALESCE(b.tk6_val, '') = '' THEN
                                                             ''
                                                           ELSE
                                                             '|' + b.tk6_val
                                                         END) + (CASE
                                                                   WHEN COALESCE(b.tk7_val, '') = '' THEN
                                                                     ''
                                                                   ELSE
                                                                     '|' + b.tk7_val
                                                                 END) + (CASE
                                                                           WHEN COALESCE(b.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             '|' + b.tk8_val
                                                                         END) + (CASE
                                                                                   WHEN COALESCE(b.tk9_val, '') = '' THEN
                                                                                     ''
                                                                                   ELSE
                                                                                     '|' + b.tk9_val
                                                                                 END) + (CASE
                                                                                           WHEN COALESCE(b.tk10_val, '') = '' THEN
                                                                                             ''
                                                                                           ELSE
                                                                                             '|' + b.tk10_val
                                                                                         END) AS cost_code,
                COALESCE(b.tk1_val, '') AS tk1_val,
                COALESCE(b.tk2_val, '') AS tk2_val,
                COALESCE(b.tk3_val, '') AS tk3_val,
                COALESCE(b.tk4_val, '') AS tk4_val,
                COALESCE(b.tk5_val, '') AS tk5_val,
                COALESCE(b.tk6_val, '') AS tk6_val,
                COALESCE(b.tk7_val, '') AS tk7_val,
                COALESCE(b.tk8_val, '') AS tk8_val,
                COALESCE(b.tk9_val, '') AS tk9_val,
                COALESCE(b.tk10_val, '') AS tk10_val,
                COALESCE(b.tk1_val, '') AS tk1_val_fringe,
                NULL AS idScheduleOccupation,
                cc.cost_group_detail_description AS occupation,
                NULL AS idUnionLocal,
                NULL AS union_name,
                NULL AS is_corp,
                NULL AS ideor_employee,
                b.fee_description AS employee_name,
                NULL AS social_security,
                NULL AS regular_unit,
                NULL AS regular_amount,
                NULL AS overtime_unit,
                NULL AS overtime_amount,
                NULL AS other_unit,
                NULL AS other_unit,
                NULL AS reimbursable_unit,
                NULL AS reimbursable_amount,
                NULL AS fica,
                NULL AS medicare,
                NULL AS fui,
                NULL AS sui,
                NULL AS wc,
                NULL AS other_tax,
                /*	Manus - treat PEN/PW Fee as PHW */
                --	NULL AS phw,
                (CASE
                   WHEN Cc_Overhead_Type.overhead_type IN('PEN', 'PW') THEN
                     b.amount
                   ELSE
                     0
                 END) AS phw,
                NULL AS vacation,
                NULL AS vacation_paid,
                NULL AS holiday,
                NULL AS holiday_paid,
                NULL AS other2,
                /*	Manus - treat PEN/PW Fee as PHW */
                --	b.fee_amount AS handling_fee,
                (CASE
                   WHEN Cc_Overhead_Type.overhead_type IN('PEN', 'PW') THEN
                     0
                   ELSE
                     b.amount
                 END) AS handling_fee,
                COALESCE(cc.cat_type, '') AS ccattype,
                cc.cat_type_description AS ccatdesc,
                b.job_number AS cpono,
                COALESCE(Cl_Client_Prod_Job_Num.prod_job_num, '') AS ccustprdno,
                COALESCE(Cl_Client_Prod_Job_Num.description, '') AS cprddesc,
                cc.cost_group_detail_description AS ccostdesc,
                NULL AS cempyco,
                NULL AS cfedid,
                b.office_process_center_name AS process_center_name,
                b.office_addr_line_1 AS pc_addr_line_1,
                b.office_addr_line_2 AS pc_addr_line_2,
                b.office_addr_city AS pc_addr_city,
                b.office_addr_state AS pc_addr_state,
                b.office_addr_zip AS pc_addr_zip,
                b.office_addr_country AS pc_country,
                b.office_phone AS pc_phone,
				0 AS is_tax_relief
      FROM      #stt_batch_billings b
      LEFT JOIN Capspay.Cl_Client clc ON clc.client_id = b.idclient
      LEFT JOIN Capspay.Cl_Project clp ON clp.project_id = b.idproject
      LEFT JOIN(SELECT     Cc_Cost_Code.eor_id AS ideor,
                           Cc_Cost_Code.cost_code_id AS idcost_code,
                           Cc_Cost_Code.tk1_val,
                           Cc_Cost_Code.tk2_val,
                           Cc_Cost_Code.tk3_val,
                           Cc_Cost_Code.tk4_val,
                           Cc_Cost_Code.tk5_val,
                           Cc_Cost_Code.tk6_val,
                           Cc_Cost_Code.tk7_val,
                           Cc_Cost_Code.tk8_val,
                           Cc_Cost_Code.tk9_val,
                           Cc_Cost_Code.tk10_val,
                           Cc_Cost_Code.acct_type AS cost_code_acct_type,
                           Cc_Cost_Code.description AS cost_code_description,
                           Cc_Cost_Group_Detail.description AS cost_group_detail_description,
                           Cc_Cost_Group.cost_group_id AS idCost_group,
                           Cc_Cost_Group.cost_group,
                           Cc_Cost_Group.description AS cost_group_description,
                           Cc_Cat_Type.cat_type_id AS idcat_type,
                           Cc_Cat_Type.cat_type,
                           Cc_Cat_Type.description AS cat_type_description
                FROM       #stt_batch_billings2
                INNER JOIN Capspay.Cc_Cost_Group ON #stt_Batch_Billings2.idcost_group = Cc_Cost_Group.cost_group_id
                                                    AND #stt_Batch_Billings2.ideor = Cc_Cost_Group.eor_id
                INNER JOIN Capspay.Cc_Cost_Group_Detail ON Cc_Cost_Group_Detail.cost_group_id = Cc_Cost_Group.cost_group_id
                                                           AND Cc_Cost_Group_Detail.is_deleted = 0
                                                           AND Cc_Cost_Group.is_deleted = 0
                INNER JOIN Capspay.Cc_Cost_Code ON Cc_Cost_Code.cost_code_id = Cc_Cost_Group_Detail.cost_code_id
                                                   AND Cc_Cost_Code.eor_id = Cc_Cost_Group.eor_id
                                                   AND COALESCE(Cc_Cost_Code.tk1_val, '') = #stt_Batch_Billings2.tk1_val
                                                   AND Cc_Cost_Code.is_deleted = 0
                                                   AND Cc_Cost_Code.acct_type = Cc_Cost_Group.acct_type
                INNER JOIN Capspay.Cc_Cat_Type ON Cc_Cat_Type.cat_type_id = Cc_Cost_Group_Detail.cat_type_id
                                                  AND Cc_Cat_Type.eor_id = Cc_Cost_Group.eor_id
                                                  AND Cc_Cat_Type.is_deleted = 0
                WHERE      (COALESCE(@P_Eor, '') = ''
                             OR @P_Eor = Cc_Cost_Group.eor_id)) cc ON cc.ideor = b.ideor
                                                                      AND cc.idcost_group = COALESCE(clp.cost_group_id,clc.cost_group_id)
                                                                      AND COALESCE(cc.tk1_val, '') = COALESCE(b.tk1_val, '')
      LEFT JOIN Capspay.Cl_Client_Prod_Job_Num ON Cl_Client_Prod_Job_Num.client_prod_job_num_id = b.idclient_prod_job_num
                                                  AND Cl_Client_Prod_Job_Num.is_deleted = 0
      LEFT JOIN Capspay.Su_Tracking_Key_Set ON Su_Tracking_Key_Set.tracking_key_set_id = COALESCE(clp.tracking_key_set_id, clc.tracking_key_set_id)
      LEFT JOIN Capspay.Cf_Fee_Type ON Cf_Fee_Type.fee_type_id = b.idfee_type
      LEFT JOIN Capspay.Cc_Overhead_Type ON Cc_Overhead_Type.overhead_type_id = Cf_Fee_Type.overhead_type_id
      WHERE     (COALESCE(@P_Eor, '') = ''
                  OR @P_Eor = b.ideor)
                AND (COALESCE(@P_Invoice_Date_From, '') = ''
                      OR @P_Invoice_Date_From <= b.invoice_date)
                AND (COALESCE(@P_Invoice_Date_To, '') = ''
                      OR @P_Invoice_Date_To >= b.invoice_date)

      INSERT INTO #tfringevaluelookup
                  (idtimecard_header,
                   tk1_val_fringe)
      SELECT idtimecard_header,
             MAX(tk1_val_fringe) AS tk1_val_fringe
      FROM   #tworking
      GROUP  BY
        idtimecard_header

      UPDATE #tworking
      SET    tk1_val_fringe = #tfringevaluelookup.tk1_val_fringe
      FROM   #tworking
             INNER JOIN #tfringevaluelookup ON #tfringevaluelookup.idtimecard_header = #tworking.idtimecard_header
      WHERE  #tworking.record_type = 'Earnings'

      UPDATE #tworking
      SET    client_name = Cl_Client_Billing_Contact.production_company
      FROM   #tworking
             INNER JOIN Capspay.Cl_Client_Billing_Contact ON Cl_Client_Billing_Contact.client_id = #tworking.idclient
                                                             AND Cl_Client_Billing_Contact.addr_type = 'P'
                                                             AND Cl_Client_Billing_Contact.is_deleted = 0
      WHERE  COALESCE(Cl_Client_Billing_Contact.production_company, '') != ''

      UPDATE #tworking
      SET    work_date_first = i.work_date_first,
             work_date_last = i.work_date_last
      FROM   #tworking w
             INNER JOIN(SELECT ideor_employee,
                               aggregateby,
                               MIN(CASE
                                     WHEN is_negative_adjustment = 1 THEN
                                       NULL
                                     ELSE
                                       work_date
                                   END) AS work_date_first,
                               MAX(CASE
                                     WHEN is_negative_adjustment = 1 THEN
                                       NULL
                                     ELSE
                                       work_date
                                   END) AS work_date_last
                        FROM   #tworkingearnings
                        GROUP  BY
                         ideor_employee,
                         aggregateby -- , ccustprdno, ccattype, cost_code
                       ) i ON i.ideor_employee = w.ideor_employee
                              AND i.aggregateby = w.aggregateby

      UPDATE #tworking
      SET    min_aggregateby_work_date = i.min_aggregateby_work_date,
             max_aggregateby_work_date = i.max_aggregateby_work_date
      FROM   #tworking w
             INNER JOIN(SELECT aggregateby,
                               MIN(CASE
                                     WHEN is_negative_adjustment = 1 THEN
                                       NULL
                                     ELSE
                                       work_date
                                   END) AS min_aggregateby_work_date,
                               MAX(CASE
                                     WHEN is_negative_adjustment = 1 THEN
                                       NULL
                                     ELSE
                                       work_date
                                   END) AS max_aggregateby_work_date
                        FROM   #tworkingearnings
                        GROUP  BY
                         aggregateby) i ON i.aggregateby = w.aggregateby

      SELECT TOP 0 *
      INTO   #tworkingclone
      FROM   #tworking

      INSERT INTO #tworkingclone
      SELECT *
      FROM   #tworking

      UPDATE #tworking
      SET    idbatch_group = i.idbatch_group
      FROM   #tworking w
             INNER JOIN(SELECT aggregateby,
                               NULL AS idbatch_group
                        FROM   #tworkingclone
                        GROUP  BY
                         aggregateby) i ON i.aggregateby = w.aggregateby

      IF @P_Report_Type = 1
        BEGIN
            INSERT #tresult
                   (caggregate,
                    cost_code,
                    tk1_name,
                    tk2_name,
                    tk3_name,
                    tk4_name,
                    tk5_name,
                    tk6_name,
                    tk7_name,
                    tk8_name,
                    tk9_name,
                    tk10_name,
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
                    regular_unit,
                    regular_amount,
                    overtime_unit,
                    overtime_amount,
                    other_unit,
                    other_amount,
                    reimbursable_unit,
                    reimbursable_amount,
                    fica,
                    medicare,
                    fui,
                    sui,
                    wc,
                    other,
                    phw,
                    vacation,
                    vacation_paid,
                    holiday,
                    holiday_paid,
                    other2,
                    handling_fee,
                    totalwageshours,
                    totalwagesdollars,
                    fringetotal,
                    linetotal,
                    eff_rate_numerator,
                    eff_rate_denominator,
                    logo_path,
                    eor_name,
                    user_name,
					is_tax_relief,
                    parameters)
            SELECT aggregateby,
                   '' AS cost_code,
                   '' AS TK1_name,
                   '' AS TK2_name,
                   '' AS TK3_name,
                   '' AS TK4_name,
                   '' AS TK5_name,
                   '' AS TK6_name,
                   '' AS TK7_name,
                   '' AS TK8_name,
                   '' AS TK9_name,
                   '' AS TK10_name,
                   '' AS tk1_val,
                   '' AS tk2_val,
                   '' AS tk3_val,
                   '' AS tk4_val,
                   '' AS tk5_val,
                   '' AS tk6_val,
                   '' AS tk7_val,
                   '' AS tk8_val,
                   '' AS tk9_val,
                   '' AS tk10_val,
                   tk1_val_fringe AS tk1_val_fringe,
                   SUM(COALESCE(regular_unit, 0)) AS regular_units,
                   SUM(COALESCE(regular_amount, 0)) AS regular_amount,
                   SUM(COALESCE(overtime_unit, 0)) AS overtime_unit,
                   SUM(COALESCE(overtime_amount, 0)) AS overtime_amount,
                   SUM(COALESCE(other_unit, 0)) AS other_unit,
                   SUM(COALESCE(other_amount, 0)) AS other_amount,
                   SUM(COALESCE(reimbursable_unit, 0)) AS reimbursable_unit,
                   SUM(COALESCE(reimbursable_amount, 0)) AS reimbursable_amount,
                   SUM(COALESCE(fica, 0)) AS fica,
                   SUM(COALESCE(medicare, 0)) AS medicare,
                   SUM(COALESCE(fui, 0)) AS fui,
                   SUM(COALESCE(sui, 0)) AS sui,
                   SUM(COALESCE(wc, 0)) AS wc,
                   SUM(COALESCE(other_tax, 0)) AS other,
                   SUM(COALESCE(phw, 0)) AS phw,
                   SUM(COALESCE(vacation, 0)) AS vacation,
                   SUM(COALESCE(vacation_paid, 0)) AS vacation_paid,
                   SUM(COALESCE(holiday, 0)) AS holiday,
                   SUM(COALESCE(holiday_paid, 0)) AS holiday_paid,
                   SUM(COALESCE(other2, 0)) AS other2,
                   SUM(COALESCE(handling_fee, 0)) AS handling_fee,
                   SUM(COALESCE(regular_unit, 0)
                       + COALESCE(overtime_unit, 0)
                       + COALESCE(other_unit, 0)) AS TotalWagesHours,
                   SUM(COALESCE(regular_amount, 0)
                       + COALESCE(overtime_amount, 0)
                       + COALESCE(other_amount, 0)) AS TotalWagesDollars,
                   SUM(COALESCE(fica, 0) + COALESCE(medicare, 0)
                       + COALESCE(fui, 0) + COALESCE(sui, 0)
                       + COALESCE(wc, 0) + COALESCE(other_tax, 0)
                       + COALESCE(phw, 0) + COALESCE(vacation_paid, 0)
                       + COALESCE(vacation, 0)
                       + COALESCE(holiday_paid, 0)
                       + COALESCE(holiday, 0) + COALESCE(other2, 0)
                       + COALESCE(handling_fee, 0)) AS FringeTotal,
                   SUM(COALESCE(fica, 0) + COALESCE(medicare, 0)
                       + COALESCE(fui, 0) + COALESCE(sui, 0)
                       + COALESCE(wc, 0) + COALESCE(other_tax, 0)
                       + COALESCE(phw, 0) + COALESCE(vacation_paid, 0)
                       + COALESCE(vacation, 0)
                       + COALESCE(holiday_paid, 0)
                       + COALESCE(holiday, 0) + COALESCE(other2, 0)
                       + COALESCE(handling_fee, 0)) AS LineTotal,
                   SUM(COALESCE(fica, 0) + COALESCE(medicare, 0)
                       + COALESCE(fui, 0) + COALESCE(sui, 0)
                       + COALESCE(wc, 0) + COALESCE(other_tax, 0)
                       + COALESCE(phw, 0) + COALESCE(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(COALESCE(regular_amount, 0)
                       + COALESCE(overtime_amount, 0)
                       + COALESCE(other_amount, 0)
                       + COALESCE(vacation_paid, 0)
                       + COALESCE(vacation, 0)
                       + COALESCE(holiday_paid, 0)
                       + COALESCE(holiday, 0)) AS eff_rate_denominator,
                   @Logopath AS logo_path,
                   @Eor_Name AS eor_name,
                   @Username,
				   is_tax_relief,
                   @Paramstr AS parameters
            FROM   #tworking
            WHERE  COALESCE(tk1_val, '') <> ''
            GROUP  BY
              aggregateby,
              tk1_val_fringe,
			  is_tax_relief

            DELETE FROM #tresult
            WHERE  linetotal = 0
        END
      ELSE
        BEGIN
            INSERT #tresult
                   (caggregate,
                    batch_number,
                    invoice_number,
                    client_name,
                    project_name,
                    job_number,
                    invoice_date,
                    min_invoice_work_date,
                    max_invoice_work_date,
                    work_date_first,
                    work_date_last,
                    tk1_val_fringe,
                    occupation,
                    union_name,
                    is_corp,
                    ideor_employee,
                    employee_name,
                    social_security,
                    regular_unit,
                    regular_amount,
                    overtime_unit,
                    overtime_amount,
                    other_unit,
                    other_amount,
                    reimbursable_unit,
                    reimbursable_amount,
                    fica,
                    medicare,
                    fui,
                    sui,
                    wc,
                    other,
                    phw,
                    vacation,
                    vacation_paid,
                    holiday,
                    holiday_paid,
                    other2,
                    handling_fee,
                    totalwageshours,
                    totalwagesdollars,
                    totalwageshours2,
                    totalwagesdollars2,
                    fringetotal,
                    fringetotal2,
                    linetotal,
                    eff_rate_numerator,
                    eff_rate_denominator,
                    lbilldedu,
                    ccattype,
                    ccatdesc,
                    cpono,
                    ccustprdno,
                    cprddesc,
                    ccostdesc,
                    cempyco,
                    cfedid,
                    logo_path,
                    eor_name,
                    user_name,
                    process_center_name,
                    pc_addr_line_1,
                    pc_addr_line_2,
                    pc_addr_city,
                    pc_addr_state,
                    pc_addr_zip,
                    pc_country,
                    pc_phone,
					is_tax_relief,
                    parameters)
            SELECT aggregateby,
                   CASE
                     WHEN @P_Aggregate_By = 'Invoice' THEN
                       MAX(idbatch)
                     ELSE
                       ''
                   END AS batch_number,
                   CASE
                     WHEN @P_Aggregate_By = 'Invoice' THEN
                       invoice_number
                     ELSE
                       ''
                   END,
                   client_name,
                   project_name,
                   idproject AS job_number,
                   MAX(invoice_date) AS invoice_date,
                   min_aggregateby_work_date,
                   max_aggregateby_work_date,
                   work_date_first,
                   work_date_last,
                   tk1_val_fringe,
                   occupation,
                   union_name,
                   MAX(is_corp) AS is_corp,
                   ideor_employee,
                   employee_name,
                   social_security,
                   SUM(COALESCE(regular_unit, 0)) AS regular_units,
                   SUM(COALESCE(regular_amount, 0)) AS regular_amount,
                   SUM(COALESCE(overtime_unit, 0)) AS overtime_unit,
                   SUM(COALESCE(overtime_amount, 0)) AS overtime_amount,
                   SUM(COALESCE(other_unit, 0)) AS other_unit,
                   SUM(COALESCE(other_amount, 0)) AS other_amount,
                   SUM(COALESCE(reimbursable_unit, 0)) AS reimbursable_unit,
                   SUM(COALESCE(reimbursable_amount, 0)) AS reimbursable_amount,
                   SUM(COALESCE(fica, 0)) AS fica,
                   SUM(COALESCE(medicare, 0)) AS medicare,
                   SUM(COALESCE(fui, 0)) AS fui,
                   SUM(COALESCE(sui, 0)) AS sui,
                   SUM(COALESCE(wc, 0)) AS wc,
                   SUM(COALESCE(other_tax, 0)) AS other,
                   SUM(COALESCE(phw, 0)) AS phw,
                   SUM(COALESCE(vacation, 0)) AS vacation,
                   SUM(COALESCE(vacation_paid, 0)) AS vacation_paid,
                   SUM(COALESCE(holiday, 0)) AS holiday,
                   SUM(COALESCE(holiday_paid, 0)) AS holiday_paid,
                   SUM(COALESCE(other2, 0)) AS other2,
                   SUM(COALESCE(handling_fee, 0)) AS handling_fee,
                   SUM(COALESCE(regular_unit, 0)
                       + COALESCE(overtime_unit, 0)
                       + COALESCE(other_unit, 0)) AS TotalWagesHours,
                   SUM(COALESCE(regular_amount, 0)
                       + COALESCE(overtime_amount, 0)
                       + COALESCE(other_amount, 0)) AS TotalWagesDollars,
                   SUM(COALESCE(regular_unit, 0)
                       + COALESCE(overtime_unit, 0)
                       + COALESCE(other_unit, 0)) AS TotalWagesHours2,
                   SUM(COALESCE(regular_amount, 0)
                       + COALESCE(overtime_amount, 0)
                       + COALESCE(other_amount, 0)
                       + COALESCE(vacation_paid, 0)
                       + COALESCE(vacation, 0)
                       + COALESCE(holiday_paid, 0)
                       + COALESCE(holiday, 0)) AS TotalWagesDollars2,
                   SUM(COALESCE(fica, 0) + COALESCE(medicare, 0)
                       + COALESCE(fui, 0) + COALESCE(sui, 0)
                       + COALESCE(wc, 0) + COALESCE(other_tax, 0)
                       + COALESCE(phw, 0) + COALESCE(vacation_paid, 0)
                       + COALESCE(vacation, 0)
                       + COALESCE(holiday_paid, 0)
                       + COALESCE(holiday, 0) + COALESCE(other2, 0)) AS FringeTotal,
                   SUM(COALESCE(fica, 0) + COALESCE(medicare, 0)
                       + COALESCE(fui, 0) + COALESCE(sui, 0)
                       + COALESCE(wc, 0) + COALESCE(other_tax, 0)
                       + COALESCE(phw, 0) + COALESCE(other2, 0)) AS FringeTotal2,
                   SUM(COALESCE(fica, 0) + COALESCE(medicare, 0)
                       + COALESCE(fui, 0) + COALESCE(sui, 0)
                       + COALESCE(wc, 0) + COALESCE(other_tax, 0)
                       + COALESCE(phw, 0) + COALESCE(vacation_paid, 0)
                       + COALESCE(vacation, 0)
                       + COALESCE(holiday_paid, 0)
                       + COALESCE(holiday, 0) + COALESCE(other2, 0)
                       + COALESCE(handling_fee, 0)) AS LineTotal,
                   SUM(COALESCE(fica, 0) + COALESCE(medicare, 0)
                       + COALESCE(fui, 0) + COALESCE(sui, 0)
                       + COALESCE(wc, 0) + COALESCE(other_tax, 0)
                       + COALESCE(phw, 0) + COALESCE(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(COALESCE(regular_amount, 0)
                       + COALESCE(overtime_amount, 0)
                       + COALESCE(other_amount, 0)
                       + COALESCE(vacation_paid, 0)
                       + COALESCE(vacation, 0)
                       + COALESCE(holiday_paid, 0)
                       + COALESCE(holiday, 0)) AS eff_rate_denominator,
                   NULL AS lbilldedu,
                   ccattype,
                   ccatdesc,
                   cpono,
                   ccustprdno,
                   cprddesc,
                   ccostdesc,
                   cempyco,
                   cfedid,
                   @Logopath AS logo_path,
                   @Eor_Name AS eor_name,
                   @Username,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone,
				   is_tax_relief,
                   @Paramstr AS parameters
            FROM   #tworking
            GROUP  BY
              aggregateby,
              CASE
                WHEN @P_Aggregate_By = 'Invoice' THEN
                  invoice_number
                ELSE
                  ''
              END,
              client_name,
              project_name,
              idproject,
              CASE
                WHEN @P_Aggregate_By = 'Invoice' THEN
                  invoice_date
                ELSE
                  ''
              END,
              min_aggregateby_work_date,
              max_aggregateby_work_date,
              work_date_first,
              work_date_last,
              tk1_val_fringe,
              occupation,
              union_name,
              ideor_employee,
              employee_name,
              social_security,
              ccattype,
              ccatdesc,
              cpono,
              ccustprdno,
              cprddesc,
              ccostdesc,
              cempyco,
              cfedid,
              process_center_name,
              pc_addr_line_1,
              pc_addr_line_2,
              pc_addr_city,
              pc_addr_state,
              pc_addr_zip,
              pc_country,
              pc_phone,
			  is_tax_relief

            DELETE FROM #tresult
            WHERE  linetotal = 0

            IF @P_Report_Type = 2
              RETURN
        END

      SELECT caggregate,
             batch_number,
             invoice_number,
             client_name,
             tk1_name,
             tk2_name,
             tk3_name,
             tk4_name,
             tk5_name,
             tk6_name,
             tk7_name,
             tk8_name,
             tk9_name,
             tk10_name,
             project_name,
             job_number,
             invoice_date,
             min_invoice_work_date,
             max_invoice_work_date,
             work_date_first,
             work_date_last,
             cost_code,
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
             occupation,
             union_name,
             is_corp,
             employee_name,
             social_security,
             regular_unit,
             regular_amount,
             overtime_unit,
             overtime_amount,
             other_unit,
             other_amount,
             reimbursable_unit,
             reimbursable_amount,
             fica,
             medicare,
             fui,
             sui,
             wc,
             other,
             phw,
             vacation,
             vacation_paid,
             holiday,
             holiday_paid,
             other2,
             handling_fee,
             totalwageshours,
             totalwagesdollars,
             totalwageshours2,
             totalwagesdollars2,
             fringetotal,
             fringetotal2,
             linetotal,
             eff_rate_numerator,
             eff_rate_denominator,
             lbilldedu,
             ccattype,
             ccatdesc,
             cpono,
             ccustprdno,
             cprddesc,
             ccostdesc,
             cempyco,
             cfedid,
             logo_path,
             eor_name,
             user_name,
             process_center_name,
             pc_addr_line_1,
             pc_addr_line_2,
             pc_addr_city,
             pc_addr_state,
             pc_addr_zip,
             pc_country,
             pc_phone,
             parameters
      FROM   #tresult
      ORDER  BY
        caggregate,
        batch_number,
        ccustprdno,
        ccattype,
        tk1_val_fringe,
        employee_name

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tWorkingClone') IS NOT NULL
        DROP TABLE #tworkingclone

      IF OBJECT_ID('tempdb..#tWorkingEarnings') IS NOT NULL
        DROP TABLE #tworkingearnings

      IF OBJECT_ID('tempdb..#tWorkingEarningsClone') IS NOT NULL
        DROP TABLE #tworkingearningsclone

      IF OBJECT_ID('tempdb..#tFringeValueLookup') IS NOT NULL
        DROP TABLE #tfringevaluelookup

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
        DROP TABLE #stt_earnings

      IF OBJECT_ID('tempdb..#stt_billings') IS NOT NULL
        DROP TABLE #stt_billings

      IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
        DROP TABLE #stt_fringes

      IF OBJECT_ID('tempdb..#stt_batch_billings') IS NOT NULL
        DROP TABLE #stt_batch_billings

      IF OBJECT_ID('tempdb..#tmp_office_id') IS NOT NULL
        DROP TABLE #tmp_office_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id
  END 

  GO