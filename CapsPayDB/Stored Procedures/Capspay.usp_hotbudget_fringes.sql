SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE Capspay.usp_hotbudget_fringes ( @P_Office_Id        INT,
                                           @P_Client_Id        VARCHAR(MAX),
                                           @P_Project_Id       VARCHAR(MAX),
                                           @P_Invoice_Group_Id_From INT,
                                           @P_Invoice_Group_Id_To   INT,
                                           @P_Invoice_Number_From   BIGINT,
                                           @P_Invoice_Number_To     BIGINT,
                                           @P_Client_Prod_Job_Num_Id VARCHAR(MAX),
                                           @P_Batch_Id_From         INT,
                                           @P_Batch_Id_To           INT,
                                           @P_Work_State_From       VARCHAR(20),
                                           @P_Resident_State        VARCHAR(20),
                                           @P_Invoice_Date_From     DATE,
                                           @P_Invoice_Date_To       DATE,
                                           @P_Work_Date_From        DATE,
                                           @P_Work_Date_To          DATE,
                                           @P_Aggregate_By          VARCHAR(50),
                                           @P_Print_Params          VARCHAR(1),
                                           @P_Eor_Id                TINYINT,
                                           @P_User_Id               INT,
                                           @P_Report_Id             TINYINT,
										   @P_Is_Gtn_Process          BIT,
										   @P_Is_Gtn				 BIT)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;


      IF NOT EXISTS (
          SELECT  1
     	  FROM CapsPay.Pa_Batch pb
     	  INNER JOIN CapsPay.Pr_Invoice inv ON pb.Invoice_Id = inv.Invoice_Id AND inv.Is_Deleted = 0
     	  INNER JOIN CapsPay.Pr_Invoice_Group ig ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND ig.Is_Deleted = 0
     	  WHERE pb.Is_Deleted = 0
     	  AND ig.Is_Sent_To_Accounting = 1
     	  AND (@P_Batch_Id_From IS NULL OR pb.Batch_Id = @P_Batch_Id_From)
     	  AND (@P_Invoice_Number_From IS NULL OR inv.Invoice_Num = @P_Invoice_Number_From)
     	  AND (@P_Invoice_Group_Id_From IS NULL OR ig.Invoice_Group_Id = @P_Invoice_Group_Id_From)
     	  )
      BEGIN
     	RETURN
      END

	Declare @V_Office_Id			 INT,
            @V_Client_Id			 VARCHAR(Max),
            @V_Project_Id			 VARCHAR(Max),
            @V_Invoice_Group_Id_From INT,
            @V_Invoice_Group_Id_To   INT,
            @V_Invoice_Number_From   BIGINT,
            @V_Invoice_Number_To     BIGINT,
            @V_Client_Prod_Job_Num_Id VARCHAR(MAX),
            @V_Batch_Id_From         INT,
            @V_Batch_Id_To           INT,
            @V_Work_State_From       VARCHAR(20),
            @V_Resident_State        VARCHAR(20),
            @V_Invoice_Date_From     DATE,
            @V_Invoice_Date_To       DATE,
            @V_Work_Date_From        DATE,
            @V_Work_Date_To          DATE,
            @V_Aggregate_By          VARCHAR(50),
            @V_Print_Params          VARCHAR(1),
            @V_Eor_Id                TINYINT,
            @V_User_Id               INT,
            @V_Report_Id             TINYINT,
			@V_Is_Gtn_Process          BIT

			  DECLARE @Show_Proj_Name BIT = IIF(
                                  (
                                      @P_Batch_Id_From IS NOT NULL
                                      OR @P_Invoice_Number_From IS NOT NULL
                                      OR @P_Invoice_Group_Id_From IS NOT NULL
                                      OR @P_Project_Id IS NOT NULL
                                  ),
                                  1,
                                  0);

	SET @V_Office_Id			 =	@P_Office_Id			 
	SET @V_Client_Id			 =	@P_Client_Id			 
	SET @V_Project_Id			 =	@P_Project_Id			 
	SET @V_Invoice_Group_Id_From =	@P_Invoice_Group_Id_From 
	SET @V_Invoice_Group_Id_To   =	@P_Invoice_Group_Id_To   
	SET @V_Invoice_Number_From   =	@P_Invoice_Number_From   
	SET @V_Invoice_Number_To     =	@P_Invoice_Number_To     
	SET @V_Client_Prod_Job_Num_Id=	@P_Client_Prod_Job_Num_Id
	SET @V_Batch_Id_From         =	@P_Batch_Id_From         
	SET @V_Batch_Id_To           =	@P_Batch_Id_To           
	SET @V_Work_State_From       =	@P_Work_State_From       
	SET @V_Resident_State        =	@P_Resident_State        
	SET @V_Invoice_Date_From     =	@P_Invoice_Date_From     
	SET @V_Invoice_Date_To       =	@P_Invoice_Date_To       
	SET @V_Work_Date_From        =	@P_Work_Date_From        
	SET @V_Work_Date_To          =	@P_Work_Date_To          
	SET @V_Aggregate_By          =	@P_Aggregate_By          
	SET @V_Print_Params          =	@P_Print_Params          
	SET @V_Eor_Id                =	@P_Eor_Id                
	SET @V_User_Id               =	@P_User_Id               
	SET @V_Report_Id             =	@P_Report_Id             
	SET @V_Is_Gtn_Process        =	@P_Is_Gtn_Process       


	DECLARE @Sql NVARCHAR(Max);


	  
	  IF @P_Is_Gtn_Process IS NULL
		SET @P_Is_Gtn_Process = 0 

      IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
        DROP TABLE #stt_earnings

      IF OBJECT_ID('tempdb..#stt_billings') IS NOT NULL
        DROP TABLE #stt_billings

      IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
        DROP TABLE #stt_fringes

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tWorkingClone') IS NOT NULL
        DROP TABLE #tworkingclone

      IF OBJECT_ID('tempdb..#tWorkingEarnings') IS NOT NULL
        DROP TABLE #tworkingearnings

      IF OBJECT_ID('tempdb..#tWorkingEarningsClone') IS NOT NULL
        DROP TABLE #tworkingearningsclone

      IF OBJECT_ID('tempdb..#tmpIDs') IS NOT NULL
        DROP TABLE #tmpids

      IF OBJECT_ID('tempdb..#stt_batch_billings') IS NOT NULL
        DROP TABLE #stt_batch_billings

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tmp_client_prod_job_num_id') IS NOT NULL
        DROP TABLE #tmp_client_prod_job_num_id
		
      IF OBJECT_ID('tempdb..#t') IS NOT NULL
		DROP TABLE #t

      CREATE TABLE #tmp_client_prod_job_num_id
        (
           client_prod_job_num_id VARCHAR(15)
        )

      SET @Sql='INSERT INTO #tmp_Client_Prod_Job_Num_Id Select '
               + REPLACE(@V_Client_Prod_Job_Num_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql  @Sql

      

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
           idbatch_group             VARCHAR(4096),
           invoice_number            VARCHAR(255),
           idclient                  BIGINT,
           client_name               VARCHAR(100),
           tk1_name                  VARCHAR(20),
           tk2_name                  VARCHAR(20),
           tk3_name                  VARCHAR(20),
           tk4_name                  VARCHAR(20),
           tk5_name                  VARCHAR(20),
           tk6_name                  VARCHAR(20),
           tk7_name                  VARCHAR(20),
           tk8_name                  VARCHAR(20),
           tk9_name                  VARCHAR(20),
           tk10_name                 VARCHAR(20),
           project_name              VARCHAR(4000),
           idproject                 VARCHAR(255),
           job_number                VARCHAR(50),
           invoice_date              DATE,
           work_date                 DATE,
           work_state                VARCHAR(20),
           min_aggregateby_work_date DATE,
           max_aggregateby_work_date DATE,
           work_date_first           DATE,
           work_date_last            DATE,
           cost_code                 VARCHAR(500),
           tk1_val                   VARCHAR(20),
           tk2_val                   VARCHAR(20),
           tk3_val                   VARCHAR(20),
           tk4_val                   VARCHAR(20),
           tk5_val                   VARCHAR(20),
           tk6_val                   VARCHAR(20),
           tk7_val                   VARCHAR(20),
           tk8_val                   VARCHAR(20),
           tk9_val                   VARCHAR(20),
           tk10_val                  VARCHAR(20),
           idscheduleoccupation      VARCHAR(20),
           occupation                VARCHAR(250),
           idunionlocal              BIGINT,
           union_name                VARCHAR(50),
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
           is_holiday_accrued        SMALLINT DEFAULT 0,
           other2                    DECIMAL(18, 2) DEFAULT 0,
           handling_fee              DECIMAL(18, 2) DEFAULT 0,
           ccattype                  VARCHAR(10),
           ccatdesc                  VARCHAR(60),
           cpono                     VARCHAR(20),
           ccustprdno                VARCHAR(20),
           cprddesc                  VARCHAR(60),
           ccostdesc                 VARCHAR(250),
           cempyco                   VARCHAR(60),
           cfedid                    VARCHAR(11),
           process_center_name       VARCHAR(50),
           pc_addr_line_1            VARCHAR(50),
           pc_addr_line_2            VARCHAR(50),
           pc_addr_city              VARCHAR(50),
           pc_addr_state             VARCHAR(50),
           pc_addr_zip               VARCHAR(50),
           pc_country                VARCHAR(50),
           pc_phone                  VARCHAR(50)
        )

    
      CREATE TABLE #tresult
        (
		   idtimecard_header         BIGINT,
           caggregate            VARCHAR(100),
           batch_number          VARCHAR(4096),
           invoice_number        VARCHAR(255),
           client_name           VARCHAR(100),
           tk1_name              VARCHAR(20),
           tk2_name              VARCHAR(20),
           tk3_name              VARCHAR(20),
           tk4_name              VARCHAR(20),
           tk5_name              VARCHAR(20),
           tk6_name              VARCHAR(20),
           tk7_name              VARCHAR(20),
           tk8_name              VARCHAR(20),
           tk9_name              VARCHAR(20),
           tk10_name             VARCHAR(20),
           project_name          VARCHAR(4000),
           job_number            VARCHAR(255),
           invoice_date          DATE,
		   min_invoice_work_date DATE,
           max_invoice_work_date DATE,
           work_date_first       DATE,
           work_date_last        DATE,
           cost_code             VARCHAR(500),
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
           occupation            VARCHAR(250),
           union_name            VARCHAR(100),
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
           ccatdesc              VARCHAR(60),
           cpono                 VARCHAR(20),
           ccustprdno            VARCHAR(20),
           cprddesc              VARCHAR(60),
           ccostdesc             VARCHAR(250),
           cempyco               VARCHAR(60),
           cfedid                VARCHAR(11),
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
           pc_phone              VARCHAR(50)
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
           effective_date              DATETIME,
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

      CREATE TABLE #tmpids
        (
           idpay_card        BIGINT,
           idtimecard_header BIGINT
        )


      CREATE TABLE #stt_earnings
        (  idtable INT IDENTITY PRIMARY KEY,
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
           pay_amount                   DECIMAL(20, 6),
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



       EXECUTE [CapsPay].[rp_stt_earnings_new_v2]
        @V_Eor_Id,
        @V_Invoice_Group_Id_From,
        @V_Invoice_Group_Id_To,
        NULL, --@P_Invoice_Id_From
        NULL, --@P_Invoice_Id_To
        @V_Invoice_Number_From,
        @V_Invoice_Number_To,
        @V_Batch_Id_From,
        @V_Batch_Id_To,
        NULL, --@V_Office_Id
        NULL, --@V_Office_Id
        @V_Office_Id, --@P_Process_Center_Name_From
        @V_Office_Id, --@P_Process_Center_Name_To
        @V_Client_Id,
        @V_Project_Id,
        @V_Invoice_Date_From,
        @V_Invoice_Date_To,
	   NULL, --@P_Check_Date_From
	   NULL, --@P_Check_Date_To
        @V_Work_Date_From,
        @V_Work_Date_To,
        @V_Work_State_From,
        @V_Work_State_From

 
      EXEC [CapsPay].[rp_stt_billings_new_v2]
        @V_Eor_Id,
        @V_Invoice_Group_Id_From,
        @V_Invoice_Group_Id_To,
        NULL, --@P_Invoice_Id_From
        NULL, --@P_Invoice_Id_To
        @V_Invoice_Number_From,
        @V_Invoice_Number_To,
        @V_Batch_Id_From,
        @V_Batch_Id_To,
        NULL, --@V_Office_Id_From
        NULL, --@V_Office_Id_To
        @V_Office_Id, --@P_Process_Center_Name_From
        @V_Office_Id, --@P_Process_Center_Name_To
        @V_Client_Id,
        @V_Project_Id,
        @V_Invoice_Date_From,
        @V_Invoice_Date_To,
        NULL, --@P_Check_Date_From
        NULL  --@P_Check_Date_To


      EXEC [CapsPay].[rp_stt_fringes_new_v2]
        @V_Eor_Id,
        @V_Invoice_Group_Id_From,
        @V_Invoice_Group_Id_To,
        NULL, --@P_Invoice_Id_From
        NULL, --@P_Invoice_Id_To
        @V_Invoice_Number_From,
        @V_Invoice_Number_To,
        @V_Batch_Id_From,
        @V_Batch_Id_To,
        NULL, --@V_Office_Id_From
        NULL, --@V_Office_Id_To
        @V_Office_Id, --@P_Process_Center_Name_From
        @V_Office_Id, --@P_Process_Center_Name_To
        @V_Client_Id,
        @V_Project_Id,
        @V_Invoice_Date_From,
        @V_Invoice_Date_To,
        NULL, --@P_Check_Date_From
        NULL  --@P_Check_Date_To


 
      EXECUTE [CapsPay].[rp_stt_batch_billings_new]
        @V_Eor_Id,
        @V_Invoice_Group_Id_From,
        @V_Invoice_Group_Id_To,
        NULL, --@P_Invoice_Id_From
        NULL, --@P_Invoice_Id_To
        @V_Invoice_Number_From,
        @V_Invoice_Number_To,
        @V_Batch_Id_From,
        @V_Batch_Id_To,
        NULL, --@V_Office_Id_From
        NULL, --@V_Office_Id_To
        @V_Office_Id, --@P_Process_Center_Name_From
        @V_Office_Id, --@P_Process_Center_Name_To
        @V_Client_Id,
        @V_Project_Id,
        @V_Invoice_Date_From,
        @V_Invoice_Date_To,
		@V_Is_Gtn_Process

	

      --	ids for CC subquery
      IF OBJECT_ID('tempdb..#stt_earnings2') IS NOT NULL
        DROP TABLE #stt_earnings2

      SELECT DISTINCT
             ideor,
             idcost_group,
             COALESCE(tk1_val, '') AS tk1_val
      INTO   #stt_earnings2
      FROM   #stt_earnings

      IF OBJECT_ID('tempdb..#stt_billings2') IS NOT NULL
        DROP TABLE #stt_billings2

      SELECT     DISTINCT
                 b.ideor,
                 cl.cost_group_id AS idcost_group,
                 COALESCE(tk1_val, '') AS tk1_val
      INTO       #stt_billings2
      FROM       #stt_billings b
      INNER JOIN Capspay.Cl_Client cl ON b.idclient = cl.client_id

      IF OBJECT_ID('tempdb..#stt_fringes2') IS NOT NULL
        DROP TABLE #stt_fringes2

      SELECT     DISTINCT
                 b.ideor,
                 b.idcost_group,
                 COALESCE(tk1_val, '') AS tk1_val
      INTO       #stt_fringes2
      FROM       #stt_fringes b
      INNER JOIN Capspay.Cl_Client cl ON b.idclient = cl.client_id

      IF OBJECT_ID('tempdb..#stt_batch_billings2') IS NOT NULL
        DROP TABLE #stt_batch_billings2

      SELECT     DISTINCT
                 b.ideor,
                 COALESCE(p.cost_group_id, cl.cost_group_id) idcost_group,
                 COALESCE(b.tk1_val, '') AS tk1_val
      INTO       #stt_batch_billings2
      FROM       #stt_batch_billings b
      INNER JOIN Capspay.Cl_Project p ON b.idproject = p.project_id
      INNER JOIN Capspay.Cl_Client cl ON p.client_id = cl.client_id

	IF OBJECT_ID('tempdb..#t') IS NOT NULL
	DROP TABLE #t

	;with cte as (
	select * from #stt_earnings2
	union 
	select * from #stt_billings2
	union 
	select * from #stt_fringes2
	union 
	select * from #stt_batch_billings2)
				SELECT     Cc_Cost_Code.eor_id,
                           Cc_Cost_Code.cost_code_id,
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
                           Cc_Cost_Group.cost_group_id,
                           Cc_Cost_Group.cost_group,
                           Cc_Cost_Group.description AS cost_group_description,
                           Cc_Cat_Type.cat_type_id,
                           Cc_Cat_Type.cat_type,
                           Cc_Cat_Type.description AS cat_type_description into #t
                FROM      cte as stt
                INNER JOIN Capspay.Cc_Cost_Group ON stt.idcost_group = Cc_Cost_Group.cost_group_id
                                                    AND stt.ideor = Cc_Cost_Group.eor_id
                INNER JOIN Capspay.Cc_Cost_Group_Detail ON Cc_Cost_Group_Detail.cost_group_id = Cc_Cost_Group.cost_group_id
                                                           AND Cc_Cost_Group_Detail.is_deleted = 0
                                                           AND Cc_Cost_Group.is_deleted = 0
                INNER JOIN Capspay.Cc_Cost_Code ON Cc_Cost_Code.cost_code_id = Cc_Cost_Group_Detail.cost_code_id
                                                   AND Cc_Cost_Code.eor_id = Cc_Cost_Group.eor_id
                                                   AND Cc_Cost_Code.is_deleted = 0
                                                   AND isnull((Cc_Cost_Code.tk1_val), '') = stt.tk1_val
                                                   AND Cc_Cost_Code.acct_type = Cc_Cost_Group.acct_type
                INNER JOIN Capspay.Cc_Cat_Type ON Cc_Cat_Type.cat_type_id = Cc_Cost_Group_Detail.cat_type_id
                                                  AND Cc_Cat_Type.eor_id = Cc_Cost_Group.eor_id
                                                  AND Cc_Cat_Type.is_deleted = 0
                WHERE      (isnull((@V_Eor_Id), '') = ''
                             OR @V_Eor_Id = Cc_Cost_Group.eor_id) and Cc_Cost_Group.cost_group_id in (select distinct idcost_group from #stt_earnings)
							 
	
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
                   job_number,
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
                   pc_phone)
      SELECT    'Earnings' AS record_type,
                (CASE
                   WHEN @V_Aggregate_By = 'Invoice' THEN
                     CONVERT(VARCHAR, e.invoice_num)
                   WHEN @V_Aggregate_By = 'Job' THEN
                     e.proj_name
                   WHEN @V_Aggregate_By = 'Employee' THEN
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
                e.job_number,
                e.invoice_date,
                e.work_start_date AS work_date,
                e.work_state AS work_state,
                NULL AS min_aggregateby_work_date,
                NULL AS max_aggregateby_work_date,
                NULL AS work_date_first,
                NULL AS work_date_last,
                concat((CASE
                          WHEN isnull(e.tk1_val, '') = '' THEN
                            ''
                          ELSE
                            e.tk1_val
                        END), (CASE
                                 WHEN isnull(e.tk2_val, '') = '' THEN
                                   ''
                                 ELSE
                                   concat('|', e.tk2_val)
                               END), (CASE
                                        WHEN isnull((e.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('|', e.tk3_val)
                                      END), (CASE
                                               WHEN isnull(e.tk4_val, '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('|', e.tk4_val)
                                             END), (CASE
                                                      WHEN isnull(e.tk5_val, '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('|', e.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull(e.tk6_val, '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('|', e.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull(e.tk7_val, '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('|', e.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull(e.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('|', e.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull(e.tk9_val, '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('|', e.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull(e.tk10_val, '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('|', e.tk10_val)
                                                                                       END)) AS cost_code,
                isnull(e.tk1_val, '') AS tk1_val,
                isnull(e.tk2_val, '') AS tk2_val,
                isnull(e.tk3_val, '') AS tk3_val,
                isnull(e.tk4_val, '') AS tk4_val,
                isnull(e.tk5_val, '') AS tk5_val,
                isnull(e.tk6_val, '') AS tk6_val,
                isnull(e.tk7_val, '') AS tk7_val,
                isnull(e.tk8_val, '') AS tk8_val,
                isnull(e.tk9_val, '') AS tk9_val,
                isnull(e.tk10_val, '') AS tk10_val,
                e.idscheduleoccupation,
				
               cc.cost_group_detail_description AS occupation,
                e.idunionlocal,
                e.union_id AS union_name,
                e.pay_card_is_corp AS is_corp,
                e.ideor_employee AS ideor_employee,
                concat(e.eor_employee_last_name, ', ', e.eor_employee_first_name, '') AS employee_name,
                (CASE
                   WHEN LEN(e.eor_employee_ssn) = 9 THEN
                     concat('xxx-xx-', RIGHT(e.eor_employee_ssn, 4))
                   ELSE
                     e.eor_employee_ssn
                 END) AS social_security,
                (CASE
                   WHEN 1 NOT IN(e.pay_type_is_session, e.pay_type_is_overtime_pay, e.pay_type_is_expense)
                        AND isnull(e.pay_type_is_vacation, 0) <> 1
                        AND isnull(e.pay_type_is_holiday, 0) <> 1 THEN
                     (CASE
                        WHEN e.pay_type = '940' THEN
                          e.pension_hours
                        ELSE
                          e.pay_units
                      END)
                   ELSE
                     0
                 END) AS regular_unit,
                (CASE
                   WHEN 1 NOT IN(e.pay_type_is_session, e.pay_type_is_overtime_pay, e.pay_type_is_expense)
                        AND isnull(e.pay_type_is_vacation, 0) <> 1
                        AND isnull(e.pay_type_is_holiday, 0) <> 1 THEN
                     e.pay_amount
                   ELSE
                     0
                 END) AS regular_amount,
                (CASE
                   WHEN e.pay_type_is_session = 0
                        AND e.pay_type_is_overtime_pay = 1
                        AND isnull(e.pay_type_is_vacation, 0) <> 1
                        AND isnull(e.pay_type_is_holiday, 0) <> 1 THEN
                     e.pay_units
                   ELSE
                     0
                 END) AS overtime_unit,
                (CASE
                   WHEN e.pay_type_is_session = 0
                        AND e.pay_type_is_overtime_pay = 1
                        AND isnull(e.pay_type_is_vacation, 0) <> 1
                        AND isnull(e.pay_type_is_holiday, 0) <> 1 THEN
                     e.pay_amount
                   ELSE
                     0
                 END) AS overtime_amount,
                (CASE
                   WHEN e.pay_type_is_session = 1
                        AND e.pay_type_is_expense = 0 THEN
                     e.pay_units
                   ELSE
                     0
                 END) AS other_unit,
                (CASE
                   WHEN e.pay_type_is_session = 1
                        AND e.pay_type_is_expense = 0 THEN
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
				
                isnull((cc.cat_type), '') AS ccattype,
				 cc.cat_type_description AS ccatdesc,
                e.job_number AS cpono,
                isnull((Cl_Client_Prod_Job_Num.prod_job_num), '') AS ccustprdno,
                isnull((Cl_Client_Prod_Job_Num.description), '') AS cprddesc,
                cc.cost_group_detail_description AS ccostdesc,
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
      FROM      #stt_earnings e
      LEFT JOIN Capspay.Ps_Pay_Sheet ON Ps_Pay_Sheet.pay_sheet_id = e.idpay_sheet
                                        AND Ps_Pay_Sheet.is_deleted = 0
      LEFT JOIN Capspay.Eo_Eor_Employee_Address ON Eo_Eor_Employee_Address.eor_employee_address_id = Ps_Pay_Sheet.eor_employee_address_res_id
                                                   AND Eo_Eor_Employee_Address.is_deleted = 0
      LEFT JOIN Capspay.Cl_Client ON Cl_Client.client_id = e.idclient
                                     AND Cl_Client.is_deleted = 0
      LEFT JOIN Capspay.Cl_Project ON Cl_Project.project_id = e.idproject
                                      AND Cl_Project.is_deleted = 0
	left join #t cc ON cc.eor_id = e.ideor
    AND cc.cost_group_id = COALESCE(Cl_Project.cost_group_id,Cl_Client.cost_group_id)
    AND isnull((cc.tk1_val), '') = isnull((e.tk1_val), '')
	LEFT JOIN Capspay.Cl_Client_Prod_Job_Num ON Cl_Client_Prod_Job_Num.client_prod_job_num_id = e.idclient_prod_job_num
                                                  AND Cl_Client_Prod_Job_Num.is_deleted = 0
      LEFT JOIN Capspay.Su_Tracking_Key_Set ON Su_Tracking_Key_Set.tracking_key_set_id = COALESCE(Cl_Project.tracking_key_set_id, Cl_Client.tracking_key_set_id)
                                               AND Su_Tracking_Key_Set.is_deleted = 0
      WHERE     (@V_Resident_State IS NULL
                  OR @V_Resident_State = Eo_Eor_Employee_Address.state)
                AND (@V_Client_Prod_Job_Num_Id IS NULL
                      OR (Cl_Client_Prod_Job_Num.Prod_Job_Num IN (SELECT * FROM   #tmp_client_prod_job_num_id)))
 


	  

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
                   job_number,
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
                   pc_phone)
      SELECT     'Billing' AS record_type,
                 (CASE
                    WHEN @V_Aggregate_By = 'Invoice' THEN
                      CONVERT(VARCHAR, b.invoice_num)
                    WHEN @V_Aggregate_By = 'Job' THEN
                      b.proj_name
                    WHEN @V_Aggregate_By = 'Employee' THEN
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
                 b.job_number,
                 b.invoice_date,
                 b.work_date AS work_date,
                 b.work_state AS work_state,
                 NULL AS min_aggregateby_work_date,
                 NULL AS max_aggregateby_work_date,
                 NULL AS work_date_first,
                 NULL AS work_date_last,
                 concat((CASE
                           WHEN isnull((b.tk1_val), '') = '' THEN
                             ''
                           ELSE
                             b.tk1_val
                         END), (CASE
                                  WHEN isnull((b.tk2_val), '') = '' THEN
                                    ''
                                  ELSE
                                    concat('|', b.tk2_val)
                                END), (CASE
                                         WHEN isnull((b.tk3_val), '') = '' THEN
                                           ''
                                         ELSE
                                           concat('|', b.tk3_val)
                                       END), (CASE
                                                WHEN isnull((b.tk4_val), '') = '' THEN
                                                  ''
                                                ELSE
                                                  concat('|', b.tk4_val)
                                              END), (CASE
                                                       WHEN isnull((b.tk5_val), '') = '' THEN
                                                         ''
                                                       ELSE
                                                         concat('|', b.tk5_val)
                                                     END), (CASE
                                                              WHEN isnull((b.tk6_val), '') = '' THEN
                                                                ''
                                                              ELSE
                                                                concat('|', b.tk6_val)
                                                            END), (CASE
                                                                     WHEN isnull((b.tk7_val), '') = '' THEN
                                                                       ''
                                                                     ELSE
                                                                       concat('|', b.tk7_val)
                                                                   END), (CASE
                                                                            WHEN isnull((b.tk8_val), '') = '' THEN
                                                                              ''
                                                                            ELSE
                                                                              concat('|', b.tk8_val)
                                                                          END), (CASE
                                                                                   WHEN isnull((b.tk9_val), '') = '' THEN
                                                                                     ''
                                                                                   ELSE
                                                                                     concat('|', b.tk9_val)
                                                                                 END), (CASE
                                                                                          WHEN isnull((b.tk10_val), '') = '' THEN
                                                                                            ''
                                                                                          ELSE
                                                                                            concat('|', b.tk10_val)
                                                                                        END)) AS cost_code,
                 isnull((b.tk1_val), '') AS tk1_val,
                 isnull((b.tk2_val), '') AS tk2_val,
                 isnull((b.tk3_val), '') AS tk3_val,
                 isnull((b.tk4_val), '') AS tk4_val,
                 isnull((b.tk5_val), '') AS tk5_val,
                 isnull((b.tk6_val), '') AS tk6_val,
                 isnull((b.tk7_val), '') AS tk7_val,
                 isnull((b.tk8_val), '') AS tk8_val,
                 isnull((b.tk9_val), '') AS tk9_val,
                 isnull((b.tk10_val), '') AS tk10_val,
                 --	b.occ_description AS occupation,
                 Hg_Schedule_Occupation.schedule_occupation_id,
                 --	hg_schedule_occupation.description AS occupation,
				 cc.cost_group_detail_description AS occupation,
                 --	b.union_description AS union_name,
                 Ax_Union_Local.union_local_id,
                 --	ax_union_local.description AS union_name,
                 Ax_Union_Local.union_id AS union_name,
                 b.pay_card_is_corp AS is_corp,
                 b.ideor_employee AS ideor_employee,
                 concat(b.eor_employee_last_name, ', ', b.eor_employee_first_name, '') AS employee_name,
                (CASE
                    WHEN LEN(b.eor_employee_ssn) = 9 THEN
                      concat('xxx-xx-', RIGHT(b.eor_employee_ssn, 4))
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
                 --	(CASE WHEN b.line_type NOT IN ('T','W','F') THEN b.amount ELSE 0 END) AS other2,
                 (CASE
                    WHEN b.line_type NOT IN('T', 'W', 'F') THEN
                      b.amount
                    ELSE
                      0
                  END) + (CASE
                            WHEN Cc_Overhead_Type.overhead_type = 'other' THEN
                              b.fee_amount
                            ELSE
                              0
                          END) AS other2,
                 --	b.fee_amount AS handling_fee,
                 (CASE
                    WHEN Cc_Overhead_Type.overhead_type = 'other' THEN
                      0
                    ELSE
                      b.fee_amount
                  END) AS handling_fee,
				  
                isnull((cc.cat_type), '') AS ccattype,
				
                cc.cat_type_description AS ccatdesc,
                 -- 	ISNULL(cc_cat_type.cat_type,'') AS ccattype,	
                 -- 	cc_cat_type.description AS ccatdesc,
                 b.job_number AS cpono,
                 isnull((Cl_Client_Prod_Job_Num.prod_job_num), '') AS ccustprdno,
                 isnull((Cl_Client_Prod_Job_Num.description), '') AS cprddesc,
                 --	cc.cost_code_description AS ccostdesc,
				 
                 cc.cost_group_detail_description AS ccostdesc,
                 -- 	cc_cost_group_detail.description AS ccostdesc,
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
      FROM       #stt_billings b
      INNER JOIN Capspay.Tc_Timecard_Header ON Tc_Timecard_Header.timecard_header_id = b.idtimecard_header
                                               AND Tc_Timecard_Header.is_deleted = 0
      LEFT JOIN  (SELECT idtimecard_header,
                         work_date,
                         MAX(idpay_card_gross) AS idpay_card_gross
                  FROM   #tworkingearnings
                  GROUP  BY
                   idtimecard_header,
                   work_date) tWorkingEarnings_filter ON tWorkingEarnings_filter.idtimecard_header = b.idtimecard_header
                                                         AND tWorkingEarnings_filter.work_date = b.work_date
      LEFT JOIN  #tworkingearningsclone ON #tworkingearningsclone.idpay_card_gross = tWorkingEarnings_filter.idpay_card_gross
      LEFT JOIN  Capspay.Ps_Pay_Sheet ON Ps_Pay_Sheet.pay_sheet_id = b.idpay_sheet
                                         AND Ps_Pay_Sheet.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address ON Eo_Eor_Employee_Address.eor_employee_address_id = Ps_Pay_Sheet.eor_employee_address_res_id
                                                    AND Eo_Eor_Employee_Address.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client ON Cl_Client.client_id = b.idclient
                                      AND Cl_Client.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Project ON Cl_Project.project_id = b.idproject
                                       AND Cl_Project.is_deleted = 0
	left join #t cc ON cc.eor_id = b.ideor
       AND cc.cost_group_id = COALESCE(Cl_Project.cost_group_id ,Cl_Client.cost_group_id)
       AND isnull((cc.tk1_val), '') = isnull((b.tk1_val), '')
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num ON Cl_Client_Prod_Job_Num.client_prod_job_num_id = b.idclient_prod_job_num
                                                   AND Cl_Client_Prod_Job_Num.is_deleted = 0
      LEFT JOIN  Capspay.Su_Tracking_Key_Set ON Su_Tracking_Key_Set.tracking_key_set_id = COALESCE(Cl_Project.tracking_key_set_id, Cl_Client.tracking_key_set_id)
                                                AND Su_Tracking_Key_Set.is_deleted = 0
      LEFT JOIN  Capspay.Ax_Union_Local ON Ax_Union_Local.union_local_id = Tc_Timecard_Header.union_local_id
                                           AND Ax_Union_Local.is_deleted = 0
      LEFT JOIN  Capspay.Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = #tworkingearningsclone.idscheduleoccupation
                                                   AND Hg_Schedule_Occupation.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type ON Cf_Fee_Type.fee_type_id = b.idfee_type
                                        AND Cf_Fee_Type.is_deleted = 0
      LEFT JOIN  Capspay.Cc_Overhead_Type ON Cc_Overhead_Type.overhead_type_id = Cf_Fee_Type.overhead_type_id
                                             AND Cc_Overhead_Type.is_deleted = 0
      WHERE      (@V_Work_State_From IS NULL
                   OR @V_Work_State_From = b.work_state)
                 AND (@V_Resident_State IS NULL
                       OR @V_Resident_State = Eo_Eor_Employee_Address.state)
                AND (@V_Client_Prod_Job_Num_Id IS NULL
                      OR (Cl_Client_Prod_Job_Num.Prod_Job_Num IN (SELECT *
                                                                  FROM   #tmp_client_prod_job_num_id)))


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
                   job_number,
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
                   pc_phone)
      SELECT    'Fringe' AS record_type,
                (CASE
                   WHEN @V_Aggregate_By = 'Invoice' THEN
                     CONVERT(VARCHAR, f.invoice_num)
                   WHEN @V_Aggregate_By = 'Job' THEN
                     f.proj_name
                   WHEN @V_Aggregate_By = 'Employee' THEN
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
                f.job_number,
                f.invoice_date,
                #tworkingearningsclone.work_date AS work_date,
                #tworkingearningsclone.work_state AS work_state,
                NULL AS min_aggregateby_work_date,
                NULL AS max_aggregateby_work_date,
                NULL AS work_date_first,
                NULL AS work_date_last,
                concat((CASE
                          WHEN isnull((f.tk1_val), '') = '' THEN
                            ''
                          ELSE
                            f.tk1_val
                        END), (CASE
                                 WHEN isnull((f.tk2_val), '') = '' THEN
                                   ''
                                 ELSE
                                   concat('|', f.tk2_val)
                               END), (CASE
                                        WHEN isnull((f.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('|', f.tk3_val)
                                      END), (CASE
                                               WHEN isnull((f.tk4_val), '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('|', f.tk4_val)
                                             END), (CASE
                                                      WHEN isnull((f.tk5_val), '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('|', f.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull((f.tk6_val), '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('|', f.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull((f.tk7_val), '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('|', f.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull((f.tk8_val), '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('|', f.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull((f.tk9_val), '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('|', f.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull((f.tk10_val), '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('|', f.tk10_val)
                                                                                       END)) AS cost_code,
                isnull((f.tk1_val), '') AS tk1_val,
                isnull((f.tk2_val), '') AS tk2_val,
                isnull((f.tk3_val), '') AS tk3_val,
                isnull((f.tk4_val), '') AS tk4_val,
                isnull((f.tk5_val), '') AS tk5_val,
                isnull((f.tk6_val), '') AS tk6_val,
                isnull((f.tk7_val), '') AS tk7_val,
                isnull((f.tk8_val), '') AS tk8_val,
                isnull((f.tk9_val), '') AS tk9_val,
                isnull((f.tk10_val), '') AS tk10_val,
                Hg_Schedule_Occupation.schedule_occupation_id,
                cc.cost_group_detail_description AS occupation,
                Ax_Union_Local.union_local_id,
                Ax_Union_Local.union_id AS union_name,
                f.pay_card_is_corp AS is_corp,
                f.ideor_employee AS ideor_employee,
                concat(f.eor_employee_last_name, ', ', f.eor_employee_first_name, '') AS employee_name,
                (CASE
                   WHEN LEN(f.eor_employee_ssn) = 9 THEN
                     concat('xxx-xx-', RIGHT(f.eor_employee_ssn, 4))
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
                (CASE
                   WHEN f.fringe_type_is_vacation = 1
                        AND f.fringe_line_pay_to_employee = 1 THEN
                     f.fringe_amount
                   ELSE
                     0
                 END) AS vacation_paid,
                NULL AS holiday,
                (CASE
                   WHEN f.fringe_type_is_holiday = 1
                        AND fringe_line_pay_to_employee = 1 THEN
                     f.fringe_amount
                   ELSE
                     0
                 END) AS holiday_paid,
                NULL AS other2,
                NULL AS handling_fee,
                isnull((cc.cat_type), '') AS ccattype,
                cc.cat_type_description AS ccatdesc,
                f.job_number AS cpono,
                isnull((Cl_Client_Prod_Job_Num.prod_job_num), '') AS ccustprdno,
                isnull((Cl_Client_Prod_Job_Num.description), '') AS cprddesc,
                cc.cost_group_detail_description AS ccostdesc,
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
      LEFT JOIN Capspay.Ps_Pay_Sheet ON Ps_Pay_Sheet.pay_sheet_id = f.idpay_sheet
                                        AND Ps_Pay_Sheet.is_deleted = 0
      LEFT JOIN Capspay.Eo_Eor_Employee_Address ON Eo_Eor_Employee_Address.eor_employee_address_id = Ps_Pay_Sheet.eor_employee_address_res_id
                                                   AND Eo_Eor_Employee_Address.is_deleted = 0
      LEFT JOIN Capspay.Cl_Client ON Cl_Client.client_id = f.idclient
                                     AND Cl_Client.is_deleted = 0
      LEFT JOIN Capspay.Cl_Project ON Cl_Project.project_id = f.idproject
                                      AND Cl_Project.is_deleted = 0
	  Left join #t cc ON cc.eor_id = f.ideor
                              AND cc.cost_group_id = COALESCE(Cl_Project.cost_group_id ,Cl_Client.cost_group_id)
                              AND isnull((cc.tk1_val), '') = isnull((f.tk1_val), '')
      LEFT JOIN Capspay.Cl_Client_Prod_Job_Num ON Cl_Client_Prod_Job_Num.client_prod_job_num_id = f.idclient_prod_job_num
                                                  AND Cl_Client_Prod_Job_Num.is_deleted = 0
      LEFT JOIN Capspay.Su_Tracking_Key_Set ON Su_Tracking_Key_Set.tracking_key_set_id = COALESCE(Cl_Project.tracking_key_set_id, Cl_Client.tracking_key_set_id)
                                               AND Su_Tracking_Key_Set.is_deleted = 0
      LEFT JOIN Capspay.Ax_Union_Local ON Ax_Union_Local.union_local_id = Tc_Timecard_Header.union_local_id
                                          AND Ax_Union_Local.is_deleted = 0
      LEFT JOIN Capspay.Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = #tworkingearningsclone.idscheduleoccupation
                                                  AND Hg_Schedule_Occupation.is_deleted = 0
      WHERE     f.fringe_line_pay_to_employee = 0
                AND (@V_Work_State_From IS NULL
                      OR @V_Work_State_From = #tworkingearningsclone.work_state)
                AND (@V_Resident_State IS NULL
                      OR @V_Resident_State = Eo_Eor_Employee_Address.state)
                AND (@V_Client_Prod_Job_Num_Id IS NULL
                      OR (Cl_Client_Prod_Job_Num.Prod_Job_Num IN (SELECT *
                                                                  FROM   #tmp_client_prod_job_num_id)))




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
                   job_number,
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
                   pc_phone)
      SELECT    'Batch_Billing' AS record_type, --new1
                (CASE
                   WHEN @V_Aggregate_By = 'Invoice' THEN
                     CONVERT(VARCHAR, b.invoice_num)
                   WHEN @V_Aggregate_By = 'Job' THEN
                     b.proj_name
                   WHEN @V_Aggregate_By = 'Employee' THEN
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
                b.job_number,
                b.invoice_date,
                b.work_date AS work_date,
                NULL AS work_state,
                NULL AS min_aggregateby_work_date,
                NULL AS max_aggregateby_work_date,
                NULL AS work_date_first,
                NULL AS work_date_last,
                concat((CASE
                          WHEN isnull((b.tk1_val), '') = '' THEN
                            ''
                          ELSE
                            b.tk1_val
                        END), (CASE
                                 WHEN isnull((b.tk2_val), '') = '' THEN
                                   ''
                                 ELSE
                                   concat('|', b.tk2_val)
                               END), (CASE
                                        WHEN isnull((b.tk3_val), '') = '' THEN
                                          ''
                                        ELSE
                                          concat('|', b.tk3_val)
                                      END), (CASE
                                               WHEN isnull((b.tk4_val), '') = '' THEN
                                                 ''
                                               ELSE
                                                 concat('|', b.tk4_val)
                                             END), (CASE
                                                      WHEN isnull((b.tk5_val), '') = '' THEN
                                                        ''
                                                      ELSE
                                                        concat('|', b.tk5_val)
                                                    END), (CASE
                                                             WHEN isnull((b.tk6_val), '') = '' THEN
                                                               ''
                                                             ELSE
                                                               concat('|', b.tk6_val)
                                                           END), (CASE
                                                                    WHEN isnull((b.tk7_val), '') = '' THEN
                                                                      ''
                                                                    ELSE
                                                                      concat('|', b.tk7_val)
                                                                  END), (CASE
                                                                           WHEN isnull((b.tk8_val), '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             concat('|', b.tk8_val)
                                                                         END), (CASE
                                                                                  WHEN isnull((b.tk9_val), '') = '' THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    concat('|', b.tk9_val)
                                                                                END), (CASE
                                                                                         WHEN isnull((b.tk10_val), '') = '' THEN
                                                                                           ''
                                                                                         ELSE
                                                                                           concat('|', b.tk10_val)
                                                                                       END)) AS cost_code,
                isnull((b.tk1_val), '') AS tk1_val,
                isnull((b.tk2_val), '') AS tk2_val,
                isnull((b.tk3_val), '') AS tk3_val,
                isnull((b.tk4_val), '') AS tk4_val,
                isnull((b.tk5_val), '') AS tk5_val,
                isnull((b.tk6_val), '') AS tk6_val,
                isnull((b.tk7_val), '') AS tk7_val,
                isnull((b.tk8_val), '') AS tk8_val,
                isnull((b.tk9_val), '') AS tk9_val,
                isnull((b.tk10_val), '') AS tk10_val,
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
                (CASE
                   WHEN Cc_Overhead_Type.overhead_type IN('PEN', 'PW') THEN
                     0
                   ELSE
                     b.amount
                 END) AS handling_fee,
                isnull((cc.cat_type), '') AS ccattype,
                cc.cat_type_description AS ccatdesc,
                b.job_number AS cpono,
                isnull((Cl_Client_Prod_Job_Num.prod_job_num), '') AS ccustprdno,
                isnull((Cl_Client_Prod_Job_Num.description), '') AS cprddesc,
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
      FROM      #stt_batch_billings b
      LEFT JOIN Capspay.Cl_Client ON Cl_Client.client_id = b.idclient
                                     AND Cl_Client.is_deleted = 0
      LEFT JOIN Capspay.Cl_Project ON Cl_Project.project_id = b.idproject
                                      AND Cl_Project.is_deleted = 0
      LEFT JOIN(SELECT     Cc_Cost_Code.eor_id,
                           Cc_Cost_Code.cost_code_id,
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
                           Cc_Cost_Group.cost_group_id,
                           Cc_Cost_Group.cost_group,
                           Cc_Cost_Group.description AS cost_group_description,
                           Cc_Cat_Type.cat_type_id,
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
                                                   AND isnull((Cc_Cost_Code.tk1_val), '') = #stt_Batch_Billings2.tk1_val
                                                   AND Cc_Cost_Code.is_deleted = 0
                                                   AND Cc_Cost_Code.acct_type = Cc_Cost_Group.acct_type
                INNER JOIN Capspay.Cc_Cat_Type ON Cc_Cat_Type.cat_type_id = Cc_Cost_Group_Detail.cat_type_id
                                                  AND Cc_Cat_Type.eor_id = Cc_Cost_Group.eor_id
                                                  AND Cc_Cat_Type.is_deleted = 0
                WHERE      (isnull((@V_Eor_Id), '') = ''
                             OR @V_Eor_Id = Cc_Cost_Group.eor_id)) cc ON cc.eor_id = b.ideor
                                                                         AND cc.cost_group_id = COALESCE(Cl_Project.cost_group_id ,Cl_Client.cost_group_id)
                                                                         AND isnull((cc.tk1_val), '') = isnull((b.tk1_val), '')
      LEFT JOIN Capspay.Cl_Client_Prod_Job_Num ON Cl_Client_Prod_Job_Num.client_prod_job_num_id = b.idclient_prod_job_num
                                                  AND Cl_Client_Prod_Job_Num.is_deleted = 0
      LEFT JOIN Capspay.Su_Tracking_Key_Set ON Su_Tracking_Key_Set.tracking_key_set_id = COALESCE(Cl_Project.tracking_key_set_id, Cl_Client.tracking_key_set_id)
                                               AND Su_Tracking_Key_Set.is_deleted = 0
      LEFT JOIN Capspay.Cf_Fee_Type ON Cf_Fee_Type.fee_type_id = b.idfee_type
                                       AND Cf_Fee_Type.is_deleted = 0
      LEFT JOIN Capspay.Cc_Overhead_Type ON Cc_Overhead_Type.overhead_type_id = Cf_Fee_Type.overhead_type_id
                                            AND Cc_Overhead_Type.is_deleted = 0
      WHERE                     (@V_Client_Prod_Job_Num_Id IS NULL
                      OR (Cl_Client_Prod_Job_Num.Prod_Job_Num IN (SELECT *
                                                                  FROM   #tmp_client_prod_job_num_id)))


	


      -- Ticket -- 2154 - Use Production Company for Client Name if it's available
      UPDATE #tworking
      SET    client_name = Cl_Client_Billing_Contact.production_company
      FROM   #tworking
             INNER JOIN CapsPay.Cl_Client_Billing_Contact ON Cl_Client_Billing_Contact.client_id = #tworking.idclient
                                                     AND Cl_Client_Billing_Contact.addr_type = 'P'
                                                     AND Cl_Client_Billing_Contact.is_deleted = 0
      WHERE  isnull((Cl_Client_Billing_Contact.production_company), '') != ''

      UPDATE #tworking
      SET    work_date_first = i.work_date_first,
             work_date_last = i.work_date_last
      FROM   #tworking w
             INNER JOIN(SELECT twe.ideor_employee,
                               twe.aggregateby,-- ccustprdno, ccattype, cost_code,
                               MIN(CASE
                                     WHEN twe.is_negative_adjustment = 1 THEN
                                       NULL
                                     ELSE
                                       ste.work_start_date
                                   END) AS work_date_first,
                               MAX(CASE
                                     WHEN twe.is_negative_adjustment = 1 THEN
                                       NULL
                                     ELSE
                                       ste.work_end_date
                                   END) AS work_date_last
                        FROM   #tworkingearnings twe
						JOIN #stt_earnings ste ON ste.idpay_card_gross = twe.idpay_card_gross AND ste.idpay_card = twe.idpay_card
                        GROUP  BY
                         twe.ideor_employee,
                         twe.aggregateby -- , ccustprdno, ccattype, cost_code
                       ) i ON i.ideor_employee = w.ideor_employee
                              AND i.aggregateby = w.aggregateby

      UPDATE #tworking
      SET    min_aggregateby_work_date = i.min_aggregateby_work_date,
             max_aggregateby_work_date = i.max_aggregateby_work_date
      FROM   #tworking w
             INNER JOIN(SELECT twe.aggregateby,
                               MIN(CASE
                                     WHEN twe.is_negative_adjustment = 1 THEN
                                       NULL
                                     ELSE
                                       ste.work_start_date
                                   END) AS min_aggregateby_work_date,
                               MAX(CASE
                                     WHEN twe.is_negative_adjustment = 1 THEN
                                       NULL
                                     ELSE
                                       ste.work_end_date
                                   END) AS max_aggregateby_work_date
                        FROM   #tworkingearnings twe
						JOIN #stt_earnings ste ON ste.idpay_card_gross = twe.idpay_card_gross AND ste.idpay_card = twe.idpay_card
                        GROUP  BY
                         twe.aggregateby) i ON i.aggregateby = w.aggregateby

      SELECT *
      INTO   #tworkingclone
      FROM   #tworking

	  DROP TABLE IF EXISTS #tmpbatch_distinct;

      SELECT DISTINCT
             aggregateby,
             idbatch AS idbatch_group
      INTO #tmpbatch_distinct
      FROM #tworkingclone;

       DROP TABLE IF EXISTS #tmpbatch;

       SELECT aggregateby,
              -- MAX(idbatch) /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT idbatch)*/ AS idbatch_group
              STRING_AGG(idbatch_group, ',') AS idbatch_group
       INTO #tmpbatch
       FROM #tmpbatch_distinct
       GROUP BY aggregateby;


       UPDATE #tworking
       SET idbatch_group = i.idbatch_group
       FROM #tworking w
       INNER JOIN #tmpbatch i
           ON i.aggregateby = w.aggregateby;

      --
      --	for features, indicator for Hol Accrual	
      --
      INSERT #tmpids
      SELECT DISTINCT
             idpay_card,
             idtimecard_header
      FROM   #tworking

      UPDATE #tworking
      SET    is_holiday_accrued = 1
      FROM   #tworking w,
             (SELECT     i.idpay_card,
                         SUM(isnull(tcf.fringe_amount, 0)) AS holiday_accrued_amount
              FROM       #tmpids i
              INNER JOIN CapsPay.Tc_Fringe tcf ON i.idtimecard_header = tcf.timecard_header_id
                                          AND tcf.is_deleted = 0
              INNER JOIN CapsPay.Fr_Fringe_Line frLine ON tcf.fr_fringe_line_id = frLine.fr_fringe_line_id AND frLine.Is_Info_Only=0
              INNER JOIN CapsPay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
              WHERE      frType.is_holiday = 1
                         AND frLine.is_pay_to_employee = 0
              GROUP      BY
               i.idpay_card) hol
      WHERE  hol.holiday_accrued_amount != 0
	  
	   
	  DECLARE @projects_count INT;
	  
	  SELECT @projects_count=COUNT(DISTINCT batch.Project_Id)
      FROM       #tworking
      INNER JOIN Capspay.Pa_Batch batch ON #tworking.idbatch = batch.batch_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
	  WHERE @Show_Proj_Name=0

	  DROP TABLE IF EXISTS #projnames_distinct
		SELECT DISTINCT
			  (CASE
                   WHEN @V_Aggregate_By = 'Invoice' THEN
                     CONVERT(VARCHAR, i.invoice_number)
                   WHEN @V_Aggregate_By = 'Job' THEN
                     i.project_name
                   WHEN @V_Aggregate_By = 'Employee' THEN
                     CONVERT(VARCHAR, i.ideor_employee)
                   ELSE
                     CONVERT(VARCHAR, i.invoice_number)
                 END) AS aggregate_by_value,
			   i.idclient,
			   p.Proj_Name
		INTO #projnames_distinct
		FROM #tworking i
			JOIN CapsPay.Pr_Invoice inv
				ON i.idinvoice = inv.Invoice_Id
	  JOIN CapsPay.Pa_Batch b
				ON i.idbatch = b.Batch_Id
			JOIN CapsPay.Cl_Project p
				ON p.Project_Id = b.Project_Id
		WHERE (
				  @projects_count = 1
				  OR @Show_Proj_Name = 1
			  );


	  DROP TABLE IF EXISTS #projnames
		
	  SELECT 
	  i.aggregate_by_value,
	  i.idclient,
	  STRING_AGG( i.Proj_Name,',') AS Proj_Name
	  INTO #projnames
	  FROM #projnames_distinct i
	  GROUP BY
	  i.aggregate_by_value,
	  i.idclient

	  UPDATE wt
	  SET wt.project_name = ISNULL(proj.Proj_Name,'')
	  FROM #tworking  wt
      JOIN #projnames proj
            ON proj.aggregate_by_value = wt.aggregateby
               AND  proj.idclient      = wt.idclient;

	

      INSERT #tresult
                   (idtimecard_header,
				    caggregate,
                    batch_number,
                    work_date_first,
                    tk1_val,
                    employee_name,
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
                    is_holiday_accrued,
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
                    ccostdesc
                    )
            SELECT idtimecard_header,
			       aggregateby,
                   idbatch_group AS batch_number,
                   work_date_first,
                   tk1_val,
                   employee_name,
                   SUM(isnull(regular_unit, 0)) AS regular_units,
                   SUM(isnull(regular_amount, 0)) AS regular_amount,
                   SUM(isnull(overtime_unit, 0)) AS overtime_unit,
                   SUM(isnull(overtime_amount, 0)) AS overtime_amount,
                   SUM(isnull(other_unit, 0)) AS other_unit,
                   SUM(isnull(other_amount, 0)) AS other_amount,
                   SUM(isnull(reimbursable_unit, 0)) AS reimbursable_unit,
                   SUM(isnull(reimbursable_amount, 0)) AS reimbursable_amount,
                   SUM(isnull(fica, 0)) AS fica,
                   SUM(isnull(medicare, 0)) AS medicare,
                   SUM(isnull(fui, 0)) AS fui,
                   SUM(isnull(sui, 0)) AS sui,
                   SUM(isnull(wc, 0)) AS wc,
                   SUM(isnull(other_tax, 0)) AS other,
                   SUM(isnull(phw, 0)) AS phw,
                   SUM(isnull(vacation, 0)) AS vacation,
                   SUM(isnull(vacation_paid, 0)) AS vacation_paid,
                   SUM(isnull(holiday, 0)) AS holiday,
                   SUM(isnull(holiday_paid, 0)) AS holiday_paid,
                   MAX(isnull(is_holiday_accrued, 0)) AS is_holiday_accrued,
                   SUM(isnull(other2, 0)) AS other2,
                   SUM(isnull(handling_fee, 0)) AS handling_fee,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)) AS TotalWagesDollars,
                   SUM(isnull(regular_unit, 0)
                       + isnull(overtime_unit, 0)
                       + isnull(other_unit, 0)) AS TotalWagesHours2,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS TotalWagesDollars2,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS FringeTotal,
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(other2, 0) + isnull(handling_fee, 0)) AS FringeTotal2,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(reimbursable_amount, 0)
                       + isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS LineTotal,
				   IIF(@V_Report_Id = 3 , SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)),                    SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0))) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   ccostdesc
            FROM   #tworking
            GROUP  BY
			  idtimecard_header,
              aggregateby,
              idbatch_group,
              work_date_first,
              tk1_val,
              employee_name,
              ccostdesc
              
                  SELECT *
                  FROM   #tresult
                  ORDER  BY
				    idtimecard_header,
                    caggregate,
                    batch_number,
                    ccustprdno,
                    ccattype,
                    cost_code,
                    employee_name
              
      IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
        DROP TABLE #stt_earnings

      IF OBJECT_ID('tempdb..#stt_billings') IS NOT NULL
        DROP TABLE #stt_billings

      IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
        DROP TABLE #stt_fringes

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tWorkingClone') IS NOT NULL
        DROP TABLE #tworkingclone

      IF OBJECT_ID('tempdb..#tWorkingEarnings') IS NOT NULL
        DROP TABLE #tworkingearnings

      IF OBJECT_ID('tempdb..#tWorkingEarningsClone') IS NOT NULL
        DROP TABLE #tworkingearningsclone

      IF OBJECT_ID('tempdb..#tmpIDs') IS NOT NULL
        DROP TABLE #tmpids

      IF OBJECT_ID('tempdb..#stt_batch_billings') IS NOT NULL
        DROP TABLE #stt_batch_billings

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

	  IF OBJECT_ID('tempdb..#t') IS NOT NULL
        DROP TABLE #t
  END

GO
