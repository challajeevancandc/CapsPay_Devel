SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE Capspay.[rp_cost_code_fringe] @P_Office_Id           VARCHAR(MAX),
                                            @P_Client_Id			VARCHAR(MAX),
                                            @P_Project_Id			VARCHAR(MAX),
                                            @P_Invoice_Group_Id_From INT,
                                            @P_Invoice_Group_Id_To   INT,
                                            @P_Invoice_Id_From      INT,
                                            @P_Invoice_Id_To        INT,
                                            @P_Batch_Id_From        INT,
                                            @P_Batch_Id_To          INT,
                                            @P_Work_State			VARCHAR(50),
                                            @P_Res_State			VARCHAR(50),
                                            @P_Invoice_Date_From	DATE,
                                            @P_Invoice_Date_To		DATE,
                                            @P_Work_Start_Date_From DATE,
                                            @P_Work_Start_Date_To   DATE,
                                            @P_Aggregate_By			VARCHAR(50),
                                            @P_Print_Params			VARCHAR(1),
                                            @P_Eor					VARCHAR(50),
                                            @P_User_Id				VARCHAR(50),
                                            @P_Report_Type			VARCHAR(1)
AS
    SPROC:

  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

 
 DECLARE @ParamStr VARCHAR(500)
      DECLARE @Username VARCHAR(50)
      DECLARE @LogoPath VARCHAR(200)
      DECLARE @Eor_Name VARCHAR(50)
	  DECLARE @Sql NVARCHAR(MAX)

      IF COALESCE(@P_Eor, '') = ''
        SET @P_Eor = '57'

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking

      IF OBJECT_ID('tempdb..#tWorkingClone') IS NOT NULL
        DROP TABLE #tWorkingClone

      IF OBJECT_ID('tempdb..#tWorkingEarnings') IS NOT NULL
        DROP TABLE #tWorkingEarnings

      IF OBJECT_ID('tempdb..#tWorkingEarningsClone') IS NOT NULL
        DROP TABLE #tWorkingEarningsClone

      IF OBJECT_ID('tempdb..#tFringeValueLookup') IS NOT NULL
        DROP TABLE #tFringeValueLookup

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult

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

      SET @ParamStr = ''

      IF @P_Office_Id IS NOT NULL        
            SET @ParamStr = concat(@ParamStr, 'Office: ', (select (SELECT     CONVERT(VARCHAR(Max), axo.process_center_name) + ', '
                                     FROM      CapsPay.Ax_Office axo
									 INNER JOIN #tmp_office_id	on axo.Office_Id = #tmp_office_Id.office_id
                                     FOR Xml Path('')) as office_name))

	  IF @P_Client_Id IS NOT NULL
		SET @ParamStr = concat(@ParamStr, 'Client #: ', (SELECT     CONVERT(VARCHAR(Max), clc.am_customer_num) + ', '
                                     FROM      CapsPay.cl_client clc
									 INNER JOIN #tmp_Client_id	on clc.Client_Id = #tmp_Client_id.Client_Id
                                     FOR Xml Path('')))


      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Job #: ', (select (SELECT     CONVERT(VARCHAR(Max), clp.Job_Number) + ', '
                                     FROM      CapsPay.cl_Project clp
									 INNER JOIN #tmp_project_id	on clp.Project_Id = #tmp_project_id.project_id
                                     FOR Xml Path('')) as proj_name))
        END

      IF @P_Invoice_Group_Id_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice Group: ', @P_Invoice_Group_Id_From)

            IF @P_Invoice_Group_Id_To IS NOT NULL
               AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_Invoice_Group_Id_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_Invoice_Id_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice Number: ', @P_Invoice_Id_From)

            IF @P_Invoice_Id_To IS NOT NULL
               AND @P_Invoice_Id_To != @P_Invoice_Id_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_Invoice_Id_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_Batch_Id_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Batch: ', @P_Batch_Id_From)

            IF @P_Batch_Id_To IS NOT NULL
               AND @P_Batch_Id_To != @P_Batch_Id_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_Batch_Id_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_Work_State IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Work State: ', @P_Work_State, ';    ')

      IF @P_Res_State IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Resident State: ', @P_Res_State, ';    ')

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice Date: ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @ParamStr = concat(@ParamStr, ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_Work_Start_Date_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Work Date: ', format(CONVERT(DATE, @P_Work_Start_Date_From), 'MM/dd/yyyy'))

            IF @P_Work_Start_Date_To IS NOT NULL
               AND @P_Work_Start_Date_To != @P_Work_Start_Date_From
              SET @ParamStr = concat(@ParamStr, ' to ', format(CONVERT(DATE, @P_Work_Start_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_Aggregate_By IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      SET @Username = (SELECT concat(COALESCE(first_Name, ''), ' ', COALESCE(last_name, ''))
                            FROM   CapsPay.Sys_Security_User
                            WHERE  Is_Deleted = 0
                                   AND Security_User_Id = @P_User_Id)
      SET @LogoPath = (SELECT COALESCE(logo_path, '')
                            FROM   CapsPay.Aa_Eor
                            WHERE  Is_Deleted = 0
                                   AND Eor_id = @P_Eor)
      SET @Eor_Name = (SELECT COALESCE(corp_name, '')
                            FROM   CapsPay.Aa_Eor
                            WHERE  Is_Deleted = 0
                                   AND Eor_id = @P_Eor)

      CREATE TABLE #tWorking
        (
           record_type               VARCHAR(50),
           aggregateby               VARCHAR(100),
           idpay_card_gross          BIGINT,
           idpay_card                BIGINT,
           is_negative_adjustment    SMALLINT,
           idInvoice                 BIGINT,
           idtimecard_billing        BIGINT,
           idtimecard_header         BIGINT,
           idtimecard_day            BIGINT,
           idpay_sheet               BIGINT,
           idtc_fringe               BIGINT,
           idinvoice_group           BIGINT,
           idBatch                   VARCHAR(255),
           idbatch_group             VARCHAR(255),
           invoice_number            VARCHAR(255),
           idClient                  BIGINT,
           client_name               VARCHAR(100),
           TK1_name                  VARCHAR(15),
           TK2_name                  VARCHAR(15),
           TK3_name                  VARCHAR(15),
           TK4_name                  VARCHAR(15),
           TK5_name                  VARCHAR(15),
           TK6_name                  VARCHAR(15),
           TK7_name                  VARCHAR(15),
           TK8_name                  VARCHAR(15),
           TK9_name                  VARCHAR(15),
           TK10_name                 VARCHAR(15),
           project_name              VARCHAR(50),
           idProject                 VARCHAR(255),
           invoice_date              DATE,
           work_date                 DATE,
           work_state                VARCHAR(255),
           min_aggregateby_work_date DATE,
           max_aggregateby_work_date DATE,
           work_date_first           DATE,
           work_date_last            DATE,
           cost_code                 VARCHAR(100),
           tk1_val                   VARCHAR(15),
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
           occupation                VARCHAR(128),
           idunionlocal              BIGINT,
           union_name                VARCHAR(100),
           is_corp                   SMALLINT,
           idEor_employee            BIGINT,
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
           ccostdesc                 VARCHAR(50),
           cempyco                   VARCHAR(75),
           cfedid                    VARCHAR(20),
           process_center_name       VARCHAR(50),
           pc_addr_line_1            VARCHAR(50),
           pc_addr_line_2            VARCHAR(50),
           pc_addr_city              VARCHAR(50),
           pc_addr_state             VARCHAR(50),
           pc_addr_zip               VARCHAR(50),
           pc_country                VARCHAR(50),
           pc_phone                  VARCHAR(50)
        )

      CREATE TABLE #tResult
        (
           caggregate            VARCHAR(100),
           batch_number          VARCHAR(255),
           invoice_number        VARCHAR(255),
           client_name           VARCHAR(100),
           TK1_name              VARCHAR(15),
           TK2_name              VARCHAR(15),
           TK3_name              VARCHAR(15),
           TK4_name              VARCHAR(15),
           TK5_name              VARCHAR(15),
           TK6_name              VARCHAR(15),
           TK7_name              VARCHAR(15),
           TK8_name              VARCHAR(15),
           TK9_name              VARCHAR(15),
           TK10_name             VARCHAR(15),
           project_name          VARCHAR(50),
           job_number            VARCHAR(255),
           invoice_date          DATE,
           --	work_date DATE,
           min_invoice_work_date DATE,
           max_invoice_work_date DATE,
           work_date_first       DATE,
           work_date_last        DATE,
           cost_code             VARCHAR(100),
           tk1_val               VARCHAR(15),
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
           other2                DECIMAL(18, 2) DEFAULT 0,
           handling_fee          DECIMAL(18, 2) DEFAULT 0,
           TotalWagesHours       DECIMAL(18, 2) DEFAULT 0,
           TotalWagesDollars     DECIMAL(18, 2) DEFAULT 0,
           TotalWagesHours2      DECIMAL(18, 2) DEFAULT 0,
           TotalWagesDollars2    DECIMAL(18, 2) DEFAULT 0,
           FringeTotal           DECIMAL(18, 2) DEFAULT 0,
           FringeTotal2          DECIMAL(18, 2) DEFAULT 0,
           LineTotal             DECIMAL(18, 2) DEFAULT 0,
           eff_rate_numerator    FLOAT DEFAULT 0,
           eff_rate_denominator  FLOAT DEFAULT 0,
           lbilldedu             SMALLINT,
           ccattype              VARCHAR(50),
           ccatdesc              VARCHAR(50),
           cpono                 VARCHAR(20),
           ccustprdno            VARCHAR(50),
           cprddesc              VARCHAR(50),
           ccostdesc             VARCHAR(50),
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
           parameters            VARCHAR(500)
        )

      CREATE TABLE #tFringeValueLookup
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
      EXECUTE CapsPay.rp_stt_earnings_v2
        @P_Eor,
        @P_Invoice_Group_Id_From,
        @P_Invoice_Group_Id_To,
        @P_Invoice_Id_From,
        @P_Invoice_Id_To,
		NULL,
		NULL,
        @P_Batch_Id_From,
        @P_Batch_Id_To,
        NULL,
        NULL,
        NULL,
        NULL,
        @P_Client_Id,
        @P_Project_Id,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
		NULL,
		NULL,
        @P_Work_Start_Date_From,
        @P_Work_Start_Date_To,
        @P_Work_State,
        NULL

      -- CALL rp_stt_billings(peor, pInvoiceGroup_from, pInvoiceGroup_to, NULL, NULL, pInvoice_from, pInvoice_to, pBatch_from , pBatch_to, NULL, NULL, pOffice, pOffice, NULL, NULL, pClient_from, pClient_to, NULL, NULL, pProject_from, pProject_to, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL)
      -- ;
      EXECUTE CapsPay.rp_stt_billings_v2
        @P_Eor,
        @P_Invoice_Group_Id_From,
        @P_Invoice_Group_Id_To,
        @P_Invoice_Id_From,
        @P_Invoice_Id_To,
        NULL,
        NULL,
        @P_Batch_Id_From,
        @P_Batch_Id_To,
        NULL,
        NULL,
        NULL,
        NULL,
        @P_Client_Id,
        @P_Project_Id,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
		NULL,
        NULL,
        NULL,
        NULL,
        NULL,
		NULL,
		NULL

      -- CALL rp_stt_fringes(peor, pInvoiceGroup_from, pInvoiceGroup_to, NULL, NULL, pInvoice_from, pInvoice_to, pBatch_from , pBatch_to, NULL, NULL, pOffice, pOffice, NULL, NULL, pClient_from, pClient_to, NULL, NULL, pProject_from, pProject_to, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL)
      -- ;
      EXECUTE CapsPay.rp_stt_fringes_v2
        @P_Eor,
        @P_Invoice_Group_Id_From,
        @P_Invoice_Group_Id_To,
        @P_Invoice_Id_From,
        @P_Invoice_Id_To,
        NULL,
        NULL,
        @P_Batch_Id_From,
        @P_Batch_Id_To,
        NULL,
        NULL,
        NULL,
        NULL,
        @P_Client_Id,
        @P_Project_Id,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
		NULL,
        NULL,
        NULL,
        NULL,
        NULL,
		NULL,
		NULL

      EXECUTE CapsPay.rp_stt_batch_billings
        @P_Eor,
        @P_Invoice_Group_Id_From,
        @P_Invoice_Group_Id_To,
        @P_Invoice_Id_From,
        @P_Invoice_Id_To,
		NULL,
        NULL,
        @P_Batch_Id_From,
        @P_Batch_Id_To,
        @P_Office_Id,
        NULL,
        NULL,
        NULL,
        @P_Client_Id,
        @P_Project_Id,
        NULL,
        NULL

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
             #stt_earnings.ideor,
             #stt_earnings.idcost_group,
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
      SELECT DISTINCT
             b.ideor,
             cl.Cost_Group_Id AS idcost_group,
             COALESCE(tk1_val, '') AS tk1_val
      FROM   #stt_billings b
             INNER JOIN CapsPay.Cl_Client cl ON b.idclient = cl.Client_Id

      IF OBJECT_ID('tempdb..#stt_fringes2') IS NOT NULL
        DROP TABLE #stt_fringes2

      CREATE TABLE #stt_fringes2
        (
           ideor        BIGINT,
           idcost_group BIGINT,
           tk1_val      VARCHAR(50)
        )

      INSERT #stt_fringes2
      SELECT DISTINCT
             b.ideor,
             cl.Cost_Group_Id AS idcost_group,
             COALESCE(tk1_val, '') AS tk1_val
      FROM   #stt_fringes b
             INNER JOIN CapsPay.Cl_Client cl ON b.idclient = cl.Client_Id

      IF OBJECT_ID('tempdb..#stt_batch_billings2') IS NOT NULL
        DROP TABLE #stt_batch_billings2

      CREATE TABLE #stt_batch_billings2
        (
           ideor        BIGINT,
           idcost_group BIGINT,
           tk1_val      VARCHAR(50)
        )

      INSERT #stt_batch_billings2
      SELECT DISTINCT
             b.ideor,
             cl.Cost_Group_Id AS idcost_group,
             COALESCE(tk1_val, '') AS tk1_val
      FROM   #stt_batch_billings b
             INNER JOIN CapsPay.Cl_Client cl ON b.idclient = cl.Client_Id

      -- call rp_stt_cost_codes(peor)
      -- ;
      INSERT INTO #tWorking
                  (record_type,
                   aggregateby,
                   idpay_card_gross,
                   idpay_card,
                   is_negative_adjustment,
                   idInvoice,
                   idtimecard_billing,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idtc_fringe,
                   idinvoice_group,
                   idBatch,
                   invoice_number,
                   idClient,
                   client_name,
                   TK1_name,
                   TK2_name,
                   TK3_name,
                   TK4_name,
                   TK5_name,
                   TK6_name,
                   TK7_name,
                   TK8_name,
                   TK9_name,
                   TK10_name,
                   project_name,
                   idProject,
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
                   idEor_employee,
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
                   pc_phone)
      SELECT 'Earnings' AS record_type,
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
                WHEN su_tracking_key_set.TK1_name IS NULL
                      OR su_tracking_key_set.TK1_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK1_name
              END) AS TK1_name,
             (CASE
                WHEN su_tracking_key_set.TK2_name IS NULL
                      OR su_tracking_key_set.TK2_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK2_name
              END) AS TK2_name,
             (CASE
                WHEN su_tracking_key_set.TK3_name IS NULL
                      OR su_tracking_key_set.TK3_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK3_name
              END) AS TK3_name,
             (CASE
                WHEN su_tracking_key_set.TK4_name IS NULL
                      OR su_tracking_key_set.TK4_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK4_name
              END) AS TK4_name,
             (CASE
                WHEN su_tracking_key_set.TK5_name IS NULL
                      OR su_tracking_key_set.TK5_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK5_name
              END) AS TK5_name,
             (CASE
                WHEN su_tracking_key_set.TK6_name IS NULL
                      OR su_tracking_key_set.TK6_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK6_name
              END) AS TK6_name,
             (CASE
                WHEN su_tracking_key_set.TK7_name IS NULL
                      OR su_tracking_key_set.TK7_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK7_name
              END) AS TK7_name,
             (CASE
                WHEN su_tracking_key_set.TK8_name IS NULL
                      OR su_tracking_key_set.TK8_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK8_name
              END) AS TK8_name,
             (CASE
                WHEN su_tracking_key_set.TK9_name IS NULL
                      OR su_tracking_key_set.TK9_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK9_name
              END) AS TK9_name,
             (CASE
                WHEN su_tracking_key_set.TK10_name IS NULL
                      OR su_tracking_key_set.TK10_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK10_name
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
             concat(e.eor_employee_last_name, ', ', e.eor_employee_first_name, ' ', e.eor_employee_middle_initial) AS employee_name,
             (CASE
                WHEN LEN(e.eor_employee_ssn) = 9 THEN
                  concat('xxx-xx-', RIGHT(e.eor_employee_ssn, 4))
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
             COALESCE(cl_client_prod_job_num.prod_job_num, '') AS ccustprdno,
             COALESCE(cl_client_prod_job_num.description, '') AS cprddesc,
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
             e.office_phone AS pc_phone
      FROM   #stt_earnings e
             LEFT JOIN CapsPay.Eo_Eor_Employee_Address eoa				ON e.ideor_employee = eoa.Eor_Employee_Id	
																		AND eoa.Is_Latest = 1
																		AND eoa.Is_Deleted = 0
																		AND eoa.Addr_Type = 'P'
             LEFT JOIN CapsPay.Cl_Client clc							ON clc.Client_Id = e.idclient
             LEFT JOIN CapsPay.Cl_Project clp							ON clp.Project_Id = e.idproject
             LEFT JOIN(SELECT cc_cost_code.Eor_Id AS ideor,
                              cc_cost_code.Cost_Code_Id AS idcost_code,
                              cc_cost_code.tk1_val,
                              cc_cost_code.tk2_val,
                              cc_cost_code.tk3_val,
                              cc_cost_code.tk4_val,
                              cc_cost_code.tk5_val,
                              cc_cost_code.tk6_val,
                              cc_cost_code.tk7_val,
                              cc_cost_code.tk8_val,
                              cc_cost_code.tk9_val,
                              cc_cost_code.tk10_val,
                              cc_cost_code.acct_type AS cost_code_acct_type,
                              cc_cost_code.description AS cost_code_description,
                              cc_cost_group_detail.description AS cost_group_detail_description,
                              cc_cost_group.Cost_Group_Id AS idCost_group,
                              cc_cost_group.cost_group,
                              cc_cost_group.description AS cost_group_description,
                              cc_cat_type.Cat_Type_Id as idcat_type,
                              cc_cat_type.cat_type,
                              cc_cat_type.description AS cat_type_description
                       FROM   #stt_earnings2
                              INNER JOIN CapsPay.Cc_Cost_Group ON #stt_earnings2.idcost_group = cc_cost_group.Cost_Group_Id
                                                          AND #stt_earnings2.idEor = cc_cost_group.Eor_Id
                              INNER JOIN CapsPay.cc_cost_group_detail ON cc_cost_group_detail.Cost_Group_Id = cc_cost_group.Cost_Group_Id
                                                                 AND cc_cost_group_detail.Is_Deleted = 0
                                                                 AND cc_cost_group.Is_Deleted = 0
                              INNER JOIN CapsPay.cc_cost_code ON cc_cost_code.Cost_Code_Id = cc_cost_group_detail.Cost_Code_Id
                                                         AND cc_cost_code.Eor_Id = cc_cost_group.Eor_Id
                                                         AND cc_cost_code.Is_Deleted = 0
                                                         AND COALESCE(cc_cost_code.tk1_val, '') = #stt_earnings2.tk1_val
                                                         AND cc_cost_code.acct_type = cc_cost_group.acct_type
                              INNER JOIN CapsPay.cc_cat_type ON cc_cat_type.Cat_Type_Id = cc_cost_group_detail.Cat_Type_Id
                                                        AND cc_cat_type.Eor_Id = cc_cost_group.Eor_Id
                                                        AND cc_cat_type.Is_Deleted = 0
                       WHERE  (COALESCE(@P_Eor, '') = ''
                                OR @P_Eor = cc_cost_group.Eor_Id)) cc ON cc.ideor = e.ideor
                                                                       AND cc.idcost_group = COALESCE(clc.Cost_Group_Id, clp.Cost_Group_Id)
                                                                       AND COALESCE(cc.tk1_val, '') = COALESCE(e.tk1_val, '')
             LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num					ON cl_client_prod_job_num.Client_Prod_Job_Num_Id = clp.Client_Prod_Job_Num_Id
                                                 AND cl_client_prod_job_num.Client_Id = clc.Client_Id
                                                 AND cl_client_prod_job_num.Is_Deleted = 0
             LEFT JOIN CapsPay.Su_Tracking_Key_Set ON su_tracking_key_set.Tracking_Key_Set_Id = COALESCE(clp.Tracking_Key_Set_Id, clc.Tracking_Key_Set_Id)
                                              AND su_tracking_key_set.Is_Deleted = 0
      WHERE  (COALESCE(@P_Eor, '') = ''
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
      INTO   #tWorkingEarnings
      FROM   #tWorking

      SELECT TOP 0 *
      INTO   #tWorkingEarningsClone
      FROM   #tWorking

      INSERT INTO #tWorkingEarnings
      SELECT *
      FROM   #tWorking

      INSERT INTO #tWorkingEarningsClone
      SELECT *
      FROM   #tWorking

      INSERT INTO #tWorking
                  (record_type,
                   aggregateby,
                   idpay_card_gross,
                   idpay_card,
                   idInvoice,
                   idtimecard_billing,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idtc_fringe,
                   idinvoice_group,
                   idBatch,
                   invoice_number,
                   idClient,
                   client_name,
                   TK1_name,
                   TK2_name,
                   TK3_name,
                   TK4_name,
                   TK5_name,
                   TK6_name,
                   TK7_name,
                   TK8_name,
                   TK9_name,
                   TK10_name,
                   project_name,
                   idProject,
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
                   idEor_employee,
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
                   pc_phone)
      SELECT 'Billing' AS record_type,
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
                WHEN su_tracking_key_set.TK1_name IS NULL
                      OR su_tracking_key_set.TK1_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK1_name
              END) AS TK1_name,
             (CASE
                WHEN su_tracking_key_set.TK2_name IS NULL
                      OR su_tracking_key_set.TK2_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK2_name
              END) AS TK2_name,
             (CASE
                WHEN su_tracking_key_set.TK3_name IS NULL
                      OR su_tracking_key_set.TK3_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK3_name
              END) AS TK3_name,
             (CASE
                WHEN su_tracking_key_set.TK4_name IS NULL
                      OR su_tracking_key_set.TK4_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK4_name
              END) AS TK4_name,
             (CASE
                WHEN su_tracking_key_set.TK5_name IS NULL
                      OR su_tracking_key_set.TK5_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK5_name
              END) AS TK5_name,
             (CASE
                WHEN su_tracking_key_set.TK6_name IS NULL
                      OR su_tracking_key_set.TK6_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK6_name
              END) AS TK6_name,
             (CASE
                WHEN su_tracking_key_set.TK7_name IS NULL
                      OR su_tracking_key_set.TK7_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK7_name
              END) AS TK7_name,
             (CASE
                WHEN su_tracking_key_set.TK8_name IS NULL
                      OR su_tracking_key_set.TK8_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK8_name
              END) AS TK8_name,
             (CASE
                WHEN su_tracking_key_set.TK9_name IS NULL
                      OR su_tracking_key_set.TK9_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK9_name
              END) AS TK9_name,
             (CASE
                WHEN su_tracking_key_set.TK10_name IS NULL
                      OR su_tracking_key_set.TK10_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK10_name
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
             hg_schedule_occupation.Schedule_Occupation_id AS idScheduleOccupation,             
             cc.cost_group_detail_description AS occupation,
             ax_union_local.Union_Local_Id AS idUnionLocal,
             ax_union_local.description AS union_name,
             b.pay_card_is_corp AS is_corp,
             b.ideor_employee AS ideor_employee,
             b.eor_employee_last_name + ', '
             + b.eor_employee_first_name + ' '
             + b.eor_employee_middle_initial AS employee_name,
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
             COALESCE(cl_client_prod_job_num.prod_job_num, '') AS ccustprdno,
             COALESCE(cl_client_prod_job_num.description, '') AS cprddesc,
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
             b.office_phone AS pc_phone
      FROM   #stt_billings b
             LEFT JOIN CapsPay.Tc_Timecard_Header ON tc_timecard_header.Timecard_Header_Id = b.idtimecard_header
                                             AND tc_timecard_header.Is_Deleted = 0
             LEFT JOIN(SELECT idtimecard_header,
                              work_date,
                              MAX(idpay_card_gross) AS idpay_card_gross
                       FROM   #tWorkingEarnings
                       GROUP  BY
                        idtimecard_header,
                        work_date) tWorkingEarnings_filter ON tWorkingEarnings_filter.idtimecard_header = b.idtimecard_header
                                                              AND tWorkingEarnings_filter.work_date = b.work_date
             LEFT JOIN #tWorkingEarningsClone ON #tWorkingEarningsClone.idpay_card_gross = tWorkingEarnings_filter.idpay_card_gross
             LEFT JOIN CapsPay.Eo_Eor_Employee_Address eoa	ON b.ideor_employee = eoa.Eor_Employee_Id
															AND eoa.Is_Deleted = 0
															AND eoa.Is_Latest = 1
															AND eoa.Addr_Type = 'P'
             LEFT JOIN CapsPay.Cl_Client clc				ON clc.Client_Id = b.idclient
             LEFT JOIN CapsPay.Cl_Project clp				ON clp.Project_Id = b.idproject
             LEFT JOIN(SELECT cc_cost_code.Eor_Id AS ideor,
                              cc_cost_code.Cost_Code_Id AS idcost_code,
                              cc_cost_code.tk1_val,
                              cc_cost_code.tk2_val,
                              cc_cost_code.tk3_val,
                              cc_cost_code.tk4_val,
                              cc_cost_code.tk5_val,
                              cc_cost_code.tk6_val,
                              cc_cost_code.tk7_val,
                              cc_cost_code.tk8_val,
                              cc_cost_code.tk9_val,
                              cc_cost_code.tk10_val,
                              cc_cost_code.acct_type AS cost_code_acct_type,
                              cc_cost_code.description AS cost_code_description,
                              cc_cost_group_detail.description AS cost_group_detail_description,
                              cc_cost_group.Cost_Group_Id AS idCost_group,
                              cc_cost_group.cost_group,
                              cc_cost_group.description AS cost_group_description,
                              cc_cat_type.Cat_Type_Id as idcat_type,
                              cc_cat_type.cat_type,
                              cc_cat_type.description AS cat_type_description
                       FROM   #stt_billings2
                              INNER JOIN CapsPay.Cc_Cost_Group ON #stt_billings2.idcost_group = cc_cost_group.Cost_Group_Id
                                                          AND #stt_billings2.idEor = cc_cost_group.Eor_Id
                              INNER JOIN CapsPay.Cc_Cost_Group_Detail ON cc_cost_group_detail.Cost_Group_Id = cc_cost_group.Cost_Group_Id
                                                                 AND cc_cost_group_detail.Is_Deleted = 0
                                                                 AND cc_cost_group.Is_Deleted = 0
                              INNER JOIN CapsPay.Cc_Cost_Code ON cc_cost_code.Cost_Code_Id = cc_cost_group_detail.Cost_Code_Id
                                                         AND cc_cost_code.Eor_Id = cc_cost_group.Eor_Id
                                                         AND cc_cost_code.Is_Deleted = 0
                                                         AND COALESCE(cc_cost_code.tk1_val, '') = #stt_billings2.tk1_val
                                                         AND cc_cost_code.acct_type = cc_cost_group.acct_type
                              INNER JOIN CapsPay.Cc_Cat_Type ON cc_cat_type.Cat_Type_Id = cc_cost_group_detail.Cat_Type_Id
                                                        AND cc_cat_type.Eor_Id = cc_cost_group.Eor_Id
                                                        AND cc_cat_type.Is_Deleted = 0
                       WHERE  (COALESCE(@P_Eor, '') = ''
                                OR @P_Eor = cc_cost_group.Eor_Id)) cc ON cc.ideor = b.ideor
                                                                       AND cc.idcost_group = COALESCE(clc.Cost_Group_Id, clp.Cost_Group_Id)
                                                                       AND COALESCE(cc.tk1_val, '') = COALESCE(b.tk1_val, '')
             LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num ON cl_client_prod_job_num.Client_Prod_Job_Num_Id= clp.Client_Prod_Job_Num_Id
                                                 AND cl_client_prod_job_num.Client_Id = clc.Client_Id
                                                 AND cl_client_prod_job_num.Is_Deleted = 0
             LEFT JOIN CapsPay.Su_Tracking_Key_Set ON su_tracking_key_set.Tracking_Key_Set_Id = COALESCE(clp.Tracking_Key_Set_Id, clc.Tracking_Key_Set_Id)
                                              AND su_tracking_key_set.Is_Deleted = 0
             LEFT JOIN CapsPay.Ax_Union_Local ON ax_union_local.Union_Local_Id = tc_timecard_header.Union_Local_Id
             LEFT JOIN CapsPay.Hg_Schedule_Occupation ON hg_schedule_occupation.Schedule_Occupation_Id = #tWorkingEarningsClone.idscheduleoccupation
                                                 AND hg_schedule_occupation.Is_Deleted = 0
             LEFT JOIN CapsPay.Cf_Fee_Type ON cf_fee_type.Fee_Type_Id = b.idfee_type
             LEFT JOIN CapsPay.Cc_Overhead_Type ON cc_overhead_type.Overhead_Type_Id = cf_fee_type.Overhead_Type_Id
      WHERE  (COALESCE(@P_Eor, '') = ''
               OR @P_Eor = b.ideor)
             AND (COALESCE(@P_Invoice_Date_From, '') = ''
                   OR @P_Invoice_Date_From <= b.invoice_date)
             AND (COALESCE(@P_Invoice_Date_To, '') = ''
                   OR @P_Invoice_Date_To >= b.invoice_date)
             AND (COALESCE(@P_Work_State, '') = ''
                   OR @P_Work_State = b.work_state)
             AND (COALESCE(@P_Res_State, '') = ''
                   OR @P_Res_State = eoa.state)


      INSERT INTO #tWorking
                  (record_type,
                   aggregateby,
                   idpay_card_gross,
                   idpay_card,
                   idInvoice,
                   idtimecard_billing,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idtc_fringe,
                   idinvoice_group,
                   idBatch,
                   invoice_number,
                   idClient,
                   client_name,
                   TK1_name,
                   TK2_name,
                   TK3_name,
                   TK4_name,
                   TK5_name,
                   TK6_name,
                   TK7_name,
                   TK8_name,
                   TK9_name,
                   TK10_name,
                   project_name,
                   idProject,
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
                   idEor_employee,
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
                   pc_phone)
      SELECT 'Fringe' AS record_type,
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
                WHEN su_tracking_key_set.TK1_name IS NULL
                      OR su_tracking_key_set.TK1_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK1_name
              END) AS TK1_name,
             (CASE
                WHEN su_tracking_key_set.TK2_name IS NULL
                      OR su_tracking_key_set.TK2_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK2_name
              END) AS TK2_name,
             (CASE
                WHEN su_tracking_key_set.TK3_name IS NULL
                      OR su_tracking_key_set.TK3_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK3_name
              END) AS TK3_name,
             (CASE
                WHEN su_tracking_key_set.TK4_name IS NULL
                      OR su_tracking_key_set.TK4_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK4_name
              END) AS TK4_name,
             (CASE
                WHEN su_tracking_key_set.TK5_name IS NULL
                      OR su_tracking_key_set.TK5_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK5_name
              END) AS TK5_name,
             (CASE
                WHEN su_tracking_key_set.TK6_name IS NULL
                      OR su_tracking_key_set.TK6_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK6_name
              END) AS TK6_name,
             (CASE
                WHEN su_tracking_key_set.TK7_name IS NULL
                      OR su_tracking_key_set.TK7_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK7_name
              END) AS TK7_name,
             (CASE
                WHEN su_tracking_key_set.TK8_name IS NULL
                      OR su_tracking_key_set.TK8_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK8_name
              END) AS TK8_name,
             (CASE
                WHEN su_tracking_key_set.TK9_name IS NULL
                      OR su_tracking_key_set.TK9_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK9_name
              END) AS TK9_name,
             (CASE
                WHEN su_tracking_key_set.TK10_name IS NULL
                      OR su_tracking_key_set.TK10_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK10_name
              END) AS TK10_name,
             f.proj_name AS project_name,
             f.idproject,
             f.invoice_date,
             #tWorkingEarningsClone.work_date AS work_date,
             #tWorkingEarningsClone.work_state AS work_state,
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
             hg_schedule_occupation.Schedule_Occupation_Id AS idScheduleOccupation,
             cc.cost_group_detail_description AS occupation,
             ax_union_local.Union_Local_Id AS idUnionLocal,
             ax_union_local.description AS union_name,
             f.pay_card_is_corp AS is_corp,
             f.ideor_employee AS ideor_employee,
             concat(f.eor_employee_last_name, ', ', f.eor_employee_first_name, ' ', f.eor_employee_middle_initial) AS employee_name,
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
             COALESCE(cl_client_prod_job_num.prod_job_num, '') AS ccustprdno,
             COALESCE(cl_client_prod_job_num.description, '') AS cprddesc,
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
             f.office_phone AS pc_phone
      FROM   #stt_fringes f
             LEFT JOIN CapsPay.Tc_Timecard_Header ON tc_timecard_header.Timecard_Header_Id = f.idtimecard_header
                                             AND tc_timecard_header.Is_Deleted = 0
             LEFT JOIN CapsPay.Tc_Timecard_Day ON tc_timecard_day.Timecard_Header_Id = f.idtimecard_header
                                          AND tc_timecard_day.Timecard_Day_Id = f.idtimecard_day
                                          AND tc_timecard_day.Is_Deleted = 0
             LEFT JOIN(SELECT idtimecard_header,
                              idtimecard_day,
                              work_date,
                              MAX(idpay_card_gross) AS idpay_card_gross
                       FROM   #tWorkingEarnings
                       GROUP  BY
                        idtimecard_header,
                        idtimecard_day,
                        work_date) tWorkingEarnings_filter ON tWorkingEarnings_filter.idtimecard_header = tc_timecard_day.Timecard_Header_Id
                                                              AND tWorkingEarnings_filter.idtimecard_day = tc_timecard_day.Timecard_Day_Id
                                                              AND tWorkingEarnings_filter.work_date = tc_timecard_day.g_date
             LEFT JOIN #tWorkingEarningsClone ON #tWorkingEarningsClone.idpay_card_gross = tWorkingEarnings_filter.idpay_card_gross
             LEFT JOIN CapsPay.Eo_Eor_Employee_Address eoa	ON f.ideor_employee = eoa.Eor_Employee_Id
															AND eoa.Is_Deleted = 0
															AND eoa.Is_Latest = 1
															AND eoa.Addr_Type = 'P'
             LEFT JOIN CapsPay.Cl_Client clc				ON clc.Client_Id = f.idclient
             LEFT JOIN CapsPay.Cl_Project clp				ON clp.Project_Id = f.idproject	
             LEFT JOIN(SELECT cc_cost_code.Eor_Id AS ideor,
                              cc_cost_code.Cost_Code_Id AS idcost_code,
                              cc_cost_code.tk1_val,
                              cc_cost_code.tk2_val,
                              cc_cost_code.tk3_val,
                              cc_cost_code.tk4_val,
                              cc_cost_code.tk5_val,
                              cc_cost_code.tk6_val,
                              cc_cost_code.tk7_val,
                              cc_cost_code.tk8_val,
                              cc_cost_code.tk9_val,
                              cc_cost_code.tk10_val,
                              cc_cost_code.acct_type AS cost_code_acct_type,
                              cc_cost_code.description AS cost_code_description,
                              cc_cost_group_detail.description AS cost_group_detail_description,
                              cc_cost_group.Cost_Group_Id AS idCost_group,
                              cc_cost_group.cost_group,
                              cc_cost_group.description AS cost_group_description,
                              cc_cat_type.Cat_Type_Id as idcat_type,
                              cc_cat_type.cat_type,
                              cc_cat_type.description AS cat_type_description
                       FROM   #stt_fringes2
                              INNER JOIN CapsPay.cc_cost_group ON #stt_fringes2.idcost_group = cc_cost_group.Cost_Group_Id
                                                          AND #stt_fringes2.idEor = cc_cost_group.Eor_Id
                              INNER JOIN CapsPay.cc_cost_group_detail ON cc_cost_group_detail.Cost_Group_Id = cc_cost_group.Cost_Group_Id
                                                                 AND cc_cost_group_detail.Is_Deleted = 0
                                                                 AND cc_cost_group.Is_Deleted = 0
                              INNER JOIN CapsPay.cc_cost_code ON cc_cost_code.Cost_Code_Id = cc_cost_group_detail.Cost_Code_Id
                                                         AND cc_cost_code.Eor_Id = cc_cost_group.Eor_Id
                                                         AND COALESCE(cc_cost_code.tk1_val, '') = #stt_fringes2.tk1_val
                                                         AND cc_cost_code.Is_Deleted = 0
                                                         AND cc_cost_code.acct_type = cc_cost_group.acct_type
                              INNER JOIN CapsPay.cc_cat_type ON cc_cat_type.Cat_Type_Id = cc_cost_group_detail.Cat_Type_Id
                                                        AND cc_cat_type.Eor_Id = cc_cost_group.Eor_Id
                                                        AND cc_cat_type.Is_Deleted = 0
                       WHERE  (COALESCE(@P_Eor, '') = ''
                                OR @P_Eor = cc_cost_group.Eor_Id)) cc ON cc.ideor = f.ideor
                                                                       AND cc.idcost_group = COALESCE(clc.Cost_Group_Id, clp.Cost_Group_Id)
                                                                       AND COALESCE(cc.tk1_val, '') = COALESCE(f.tk1_val, '')
             LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num ON cl_client_prod_job_num.Client_Prod_Job_Num_Id = clp.Client_Prod_Job_Num_Id
                                                 AND cl_client_prod_job_num.Client_Id = clc.Client_Id
                                                 AND cl_client_prod_job_num.Is_Deleted = 0
             LEFT JOIN CapsPay.Su_Tracking_Key_Set ON su_tracking_key_set.Tracking_Key_Set_Id = COALESCE(clp.Tracking_Key_Set_Id, clc.Tracking_Key_Set_Id)
                                              AND su_tracking_key_set.Is_Deleted = 0
             LEFT JOIN CapsPay.Ax_Union_Local	ON ax_union_local.Union_Local_Id = tc_timecard_header.Union_Local_Id
             LEFT JOIN CapsPay.Hg_Schedule_Occupation ON hg_schedule_occupation.Schedule_Occupation_Id = #tWorkingEarningsClone.idscheduleoccupation
      WHERE  f.fringe_line_pay_to_employee = 0
             AND (COALESCE(@P_Eor, '') = ''
                   OR @P_Eor = f.ideor)
             AND (COALESCE(@P_Invoice_Date_From, '') = ''
                   OR @P_Invoice_Date_From <= f.invoice_date)
             AND (COALESCE(@P_Invoice_Date_To, '') = ''
                   OR @P_Invoice_Date_To >= f.invoice_date)
             AND (COALESCE(@P_Work_State, '') = ''
                   OR @P_Work_State = #tWorkingEarningsClone.work_state)
             AND (COALESCE(@P_Res_State, '') = ''
                   OR @P_Res_State = eoa.state)


      INSERT INTO #tWorking
                  (record_type,
                   aggregateby,
                   idpay_card_gross,
                   idpay_card,
                   idInvoice,
                   idtimecard_billing,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idtc_fringe,
                   idinvoice_group,
                   idBatch,
                   invoice_number,
                   idClient,
                   client_name,
                   TK1_name,
                   TK2_name,
                   TK3_name,
                   TK4_name,
                   TK5_name,
                   TK6_name,
                   TK7_name,
                   TK8_name,
                   TK9_name,
                   TK10_name,
                   project_name,
                   idProject,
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
                   idEor_employee,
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
                   pc_phone)
      SELECT 'Billing' AS record_type,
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
                WHEN su_tracking_key_set.TK1_name IS NULL
                      OR su_tracking_key_set.TK1_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK1_name
              END) AS TK1_name,
             (CASE
                WHEN su_tracking_key_set.TK2_name IS NULL
                      OR su_tracking_key_set.TK2_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK2_name
              END) AS TK2_name,
             (CASE
                WHEN su_tracking_key_set.TK3_name IS NULL
                      OR su_tracking_key_set.TK3_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK3_name
              END) AS TK3_name,
             (CASE
                WHEN su_tracking_key_set.TK4_name IS NULL
                      OR su_tracking_key_set.TK4_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK4_name
              END) AS TK4_name,
             (CASE
                WHEN su_tracking_key_set.TK5_name IS NULL
                      OR su_tracking_key_set.TK5_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK5_name
              END) AS TK5_name,
             (CASE
                WHEN su_tracking_key_set.TK6_name IS NULL
                      OR su_tracking_key_set.TK6_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK6_name
              END) AS TK6_name,
             (CASE
                WHEN su_tracking_key_set.TK7_name IS NULL
                      OR su_tracking_key_set.TK7_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK7_name
              END) AS TK7_name,
             (CASE
                WHEN su_tracking_key_set.TK8_name IS NULL
                      OR su_tracking_key_set.TK8_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK8_name
              END) AS TK8_name,
             (CASE
                WHEN su_tracking_key_set.TK9_name IS NULL
                      OR su_tracking_key_set.TK9_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK9_name
              END) AS TK9_name,
             (CASE
                WHEN su_tracking_key_set.TK10_name IS NULL
                      OR su_tracking_key_set.TK10_name = '' THEN
                  ''
                ELSE
                  su_tracking_key_set.TK10_name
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
                WHEN cc_overhead_type.overhead_type IN('PEN', 'PW') THEN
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
                WHEN cc_overhead_type.overhead_type IN('PEN', 'PW') THEN
                  0
                ELSE
                  b.amount
              END) AS handling_fee,
             COALESCE(cc.cat_type, '') AS ccattype,
             cc.cat_type_description AS ccatdesc,
             b.job_number AS cpono,
             COALESCE(cl_client_prod_job_num.prod_job_num, '') AS ccustprdno,
             COALESCE(cl_client_prod_job_num.description, '') AS cprddesc,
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
             b.office_phone AS pc_phone
      FROM   #stt_batch_billings b
             LEFT JOIN CapsPay.Cl_Client clc ON clc.Client_Id = b.idclient                                    
             LEFT JOIN CapsPay.Cl_Project clp ON clp.Project_Id = b.idproject
             LEFT JOIN(SELECT cc_cost_code.Eor_Id AS ideor,
                              cc_cost_code.Cost_Code_Id AS idcost_code,
                              cc_cost_code.tk1_val,
                              cc_cost_code.tk2_val,
                              cc_cost_code.tk3_val,
                              cc_cost_code.tk4_val,
                              cc_cost_code.tk5_val,
                              cc_cost_code.tk6_val,
                              cc_cost_code.tk7_val,
                              cc_cost_code.tk8_val,
                              cc_cost_code.tk9_val,
                              cc_cost_code.tk10_val,
                              cc_cost_code.acct_type AS cost_code_acct_type,
                              cc_cost_code.description AS cost_code_description,
                              cc_cost_group_detail.description AS cost_group_detail_description,
                              cc_cost_group.Cost_Group_Id AS idCost_group,
                              cc_cost_group.cost_group,
                              cc_cost_group.description AS cost_group_description,
                              cc_cat_type.Cat_Type_Id as idcat_type,
                              cc_cat_type.cat_type,
                              cc_cat_type.description AS cat_type_description
                       FROM   #stt_batch_billings2
                              INNER JOIN CapsPay.cc_cost_group ON #stt_batch_billings2.idcost_group = cc_cost_group.Cost_Group_Id
                                                          AND #stt_batch_billings2.idEor = cc_cost_group.Eor_Id
                              INNER JOIN CapsPay.cc_cost_group_detail ON cc_cost_group_detail.Cost_Group_Id = cc_cost_group.Cost_Group_Id
                                                                 AND cc_cost_group_detail.Is_Deleted = 0
                                                                 AND cc_cost_group.Is_Deleted = 0
                              INNER JOIN CapsPay.cc_cost_code ON cc_cost_code.Cost_Code_Id = cc_cost_group_detail.Cost_Code_Id
                                                         AND cc_cost_code.Eor_Id = cc_cost_group.Eor_Id
                                                         AND COALESCE(cc_cost_code.tk1_val, '') = #stt_batch_billings2.tk1_val
                                                         AND cc_cost_code.Is_Deleted = 0
                                                         AND cc_cost_code.acct_type = cc_cost_group.acct_type
                              INNER JOIN CapsPay.cc_cat_type ON cc_cat_type.Cat_Type_Id = cc_cost_group_detail.Cat_Type_Id 
                                                        AND cc_cat_type.Eor_Id = cc_cost_group.Eor_Id
                                                        AND cc_cat_type.Is_Deleted = 0
                       WHERE  (COALESCE(@P_Eor, '') = ''
                                OR @P_Eor = cc_cost_group.Eor_Id)) cc ON cc.ideor = b.ideor
                                                                       AND cc.idcost_group = COALESCE(clc.Cost_Group_Id, clp.Cost_Group_Id)
                                                                       AND COALESCE(cc.tk1_val, '') = COALESCE(b.tk1_val, '')	
             LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num ON cl_client_prod_job_num.Client_Prod_Job_Num_Id = b.idclient_prod_job_num
                                                 AND cl_client_prod_job_num.Is_Deleted = 0
             LEFT JOIN CapsPay.Su_Tracking_Key_Set ON su_tracking_key_set.Tracking_Key_Set_Id = COALESCE(clp.Tracking_Key_Set_Id, clc.Tracking_Key_Set_Id)
             LEFT JOIN CapsPay.Cf_Fee_Type ON cf_fee_type.Fee_Type_Id = b.idfee_type
             LEFT JOIN CapsPay.Cc_Overhead_Type ON cc_overhead_type.Overhead_Type_Id = cf_fee_type.Overhead_Type_Id
      WHERE  (COALESCE(@P_Eor, '') = ''
               OR @P_Eor = b.ideor)
             AND (COALESCE(@P_Invoice_Date_From, '') = ''
                   OR @P_Invoice_Date_From <= b.invoice_date)
             AND (COALESCE(@P_Invoice_Date_To, '') = ''
                   OR @P_Invoice_Date_To >= b.invoice_date)

      INSERT INTO #tFringeValueLookup
                  (idtimecard_header,
                   tk1_val_fringe)
      SELECT idtimecard_header,
             MAX(tk1_val_fringe) AS tk1_val_fringe
      FROM   #tWorking
      GROUP  BY
        idtimecard_header

      UPDATE #tWorking
      SET    tk1_val_fringe = #tFringeValueLookup.tk1_val_fringe
      FROM   #tWorking
             INNER JOIN #tFringeValueLookup ON #tFringeValueLookup.idtimecard_header = #tWorking.idtimecard_header
      WHERE  #tWorking.record_type = 'Earnings'


      UPDATE #tWorking
      SET    client_name = cl_client_billing_contact.production_company
      FROM   #tWorking
             INNER JOIN CapsPay.Cl_Client_Billing_Contact ON cl_client_billing_contact.Client_Id = #tWorking.idClient
                                                     AND cl_client_billing_contact.addr_type = 'P'
                                                     AND cl_client_billing_contact.Is_Deleted = 0
      WHERE  COALESCE(cl_client_billing_contact.production_company, '') != ''

      UPDATE #tWorking
      SET    work_date_first = i.work_date_first,
             work_date_last = i.work_date_last
      FROM   #tWorking w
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
                        FROM   #tWorkingEarnings
                        GROUP  BY
                         ideor_employee,
                         aggregateby -- , ccustprdno, ccattype, cost_code
                       ) i ON i.ideor_employee = w.idEor_employee
                              AND i.aggregateby = w.aggregateby

      UPDATE #tWorking
      SET    min_aggregateby_work_date = i.min_aggregateby_work_date,
             max_aggregateby_work_date = i.max_aggregateby_work_date
      FROM   #tWorking w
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
                        FROM   #tWorkingEarnings
                        GROUP  BY
                         aggregateby) i ON i.aggregateby = w.aggregateby

      SELECT TOP 0 *
      INTO   #tWorkingClone
      FROM   #tWorking

      INSERT INTO #tWorkingClone
      SELECT *
      FROM   #tWorking

      UPDATE #tWorking
      SET    idbatch_group = i.idbatch_group
      FROM   #tWorking w
             INNER JOIN(SELECT aggregateby,
                               NULL AS idbatch_group
                        FROM   #tWorkingClone
                        GROUP  BY
                         aggregateby) i ON i.aggregateby = w.aggregateby

      IF @P_Report_Type = 1
        BEGIN
            INSERT #tResult
                   (caggregate,
                    cost_code,
                    TK1_name,
                    TK2_name,
                    TK3_name,
                    TK4_name,
                    TK5_name,
                    TK6_name,
                    TK7_name,
                    TK8_name,
                    TK9_name,
                    TK10_name,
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
                    TotalWagesHours,
                    TotalWagesDollars,
                    FringeTotal,
                    LineTotal,
                    eff_rate_numerator,
                    eff_rate_denominator,
                    logo_path,
                    eor_name,
                    user_name,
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
                   @LogoPath AS logo_path,
                   @Eor_Name AS eor_name,
                   @Username,
                   @ParamStr AS parameters
            FROM   #tWorking
            WHERE  COALESCE(tk1_val, '') <> ''
            GROUP  BY
              aggregateby,
              tk1_val_fringe

            DELETE FROM #tResult
            WHERE  LineTotal = 0
        END
      ELSE
        BEGIN
            INSERT #tResult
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
                    TotalWagesHours,
                    TotalWagesDollars,
                    TotalWagesHours2,
                    TotalWagesDollars2,
                    FringeTotal,
                    FringeTotal2,
                    LineTotal,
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
                    parameters)
            SELECT aggregateby,
                   CASE
                     WHEN @P_Aggregate_By = 'Invoice' THEN
                       MAX(idBatch) 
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
                   idProject AS job_number,
                   MAX(invoice_date) AS invoice_date,
                   min_aggregateby_work_date,
                   max_aggregateby_work_date,
                   work_date_first,
                   work_date_last,
                   tk1_val_fringe,
                   occupation,
                   union_name,
                   MAX(is_corp) AS is_corp,
                   idEor_employee,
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
                   @LogoPath AS logo_path,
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
                   @ParamStr AS parameters
            FROM   #tWorking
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
              idProject,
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
              idEor_employee,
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
              pc_phone

            DELETE FROM #tResult
            WHERE  LineTotal = 0

            IF @P_Report_Type = 2 
              RETURN
        END

      SELECT caggregate,
             batch_number,
             invoice_number,
             client_name,
             TK1_name,
             TK2_name,
             TK3_name,
             TK4_name,
             TK5_name,
             TK6_name,
             TK7_name,
             TK8_name,
             TK9_name,
             TK10_name,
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
             TotalWagesHours,
             TotalWagesDollars,
             TotalWagesHours2,
             TotalWagesDollars2,
             FringeTotal,
             FringeTotal2,
             LineTotal,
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
      FROM   #tResult
      ORDER  BY
        caggregate,
        batch_number,
        ccustprdno,
        ccattype,
        tk1_val_fringe,
        employee_name


      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking

      IF OBJECT_ID('tempdb..#tWorkingClone') IS NOT NULL
        DROP TABLE #tWorkingClone

      IF OBJECT_ID('tempdb..#tWorkingEarnings') IS NOT NULL
        DROP TABLE #tWorkingEarnings

      IF OBJECT_ID('tempdb..#tWorkingEarningsClone') IS NOT NULL
        DROP TABLE #tWorkingEarningsClone

      IF OBJECT_ID('tempdb..#tFringeValueLookup') IS NOT NULL
        DROP TABLE #tFringeValueLookup

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult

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