SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[rp_cost_code_export_mediaweb] (

														@P_Invoice_Number_From BIGINT=1001063464,
                                                        @P_Invoice_Number_To   BIGINT=1001063464,
                                                        @P_Rpt_Format          VARCHAR(50)='TXT',
                                                        @P_User_Id             INT=707,
                                                        @P_Eor_Id              TINYINT=1
														)
AS
BEGIN
  /*
  EXEC [CapsPay].[rp_cost_code_export_mediaweb] 1001063464, 1001063464, 'TXT', 707, 1
  
  EXEC [CapsPay].[rp_cost_code_export_mediaweb] 1001015289, 1001015289, 'TXT', 707, 1

  select ig.eor_id, ig.pay_date, ig.invoice_group_id, inv.invoice_num, proj.project_id, proj.job_number, cli.[External_Client_Id], cli.client_id, ba.batch_id, cli.client_name, cli.am_customer_num, cli.is_active,
  ig.check_count, ig.invoice_amount
  from capspay.pr_invoice_group ig 
  join capspay.pr_invoice inv
  on ig.invoice_group_id = inv.invoice_group_id
  and ig.is_deleted = 0
  and inv.is_deleted = 0
  AND ig.pay_date >= '2021-06-30'
  -- and inv.invoice_num = 1001063464
  join capspay.pa_batch ba
  on inv.invoice_id = ba.invoice_id
  and ba.is_deleted = 0
  join capspay.cl_project proj
  on ba.project_id = proj.project_id
  join capspay.cl_client cli
  on proj.client_id = cli.client_id
  and cli.am_customer_num = 'RSAU01'

  */
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Field_Delimiter VARCHAR(2)
      DECLARE @Username VARCHAR(100)
      DECLARE @Earnings_Record_Count INT; -- VARBINARY(8000)
      DECLARE @Invoicedate DATE; -- VARBINARY(8000)
	  DECLARE @Invoice_Total DECIMAL(18, 2);

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tResultClone') IS NOT NULL
        DROP TABLE #tresultclone

      IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tresultfinal

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
        DROP TABLE #stt_earnings

      IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
        DROP TABLE #stt_fringes

      IF OBJECT_ID('tempdb..#stt_billings') IS NOT NULL
        DROP TABLE #stt_billings

      IF OBJECT_ID('tempdb..#stt_batch_billings') IS NOT NULL
        DROP TABLE #stt_batch_billings

      CREATE TABLE #tresult
        (
           record_type                  VARCHAR(50),
           invoice_number               VARCHAR(255),
           invoice_date                 DATE,
           work_date                    DATE,
           original_work_date           DATE,
           pono                         VARCHAR(20),
           cattype                      VARCHAR(10),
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
           tk1_val_fringe               VARCHAR(20),
           fringe_code                  VARCHAR(100),
           social_security              VARCHAR(15),
           formatted_social_security    VARCHAR(15),
           masked_social_security       VARCHAR(15),
           ideor_employee               BIGINT,
           employee_name                VARCHAR(100),
           idpay_type                   BIGINT,
           earnings_units               DECIMAL(18, 2) DEFAULT 0,
           rate                         DECIMAL(20, 6),
           transaction_amount           DECIMAL(18, 2),
           overtime_amount              DECIMAL(18, 2) DEFAULT 0,
           earnings_amount              DECIMAL(18, 2) DEFAULT 0,
           vacation                     DECIMAL(18, 2) DEFAULT 0,
           holiday                      DECIMAL(18, 2) DEFAULT 0,
           check_number                 INT,
           check_date                   DATE,
           check_week_ending_date       DATE,
           employee_address1            VARCHAR(50),
           employee_address2            VARCHAR(50),
           employee_city                VARCHAR(50),
           employee_state               VARCHAR(2),
           employee_zip                 VARCHAR(10),
           fica                         DECIMAL(18, 2) DEFAULT 0,
           medicare                     DECIMAL(18, 2) DEFAULT 0,
           fui                          DECIMAL(18, 2) DEFAULT 0,
           sui                          DECIMAL(18, 2) DEFAULT 0,
           wc                           DECIMAL(18, 2) DEFAULT 0,
           handling_fee                 DECIMAL(18, 2) DEFAULT 0,
           phw                          DECIMAL(18, 2) DEFAULT 0,
           week_ending_date             DATE,
           original_week_ending_date    DATE,
           fringe_section_category      VARCHAR(50),
           costdesc                     VARCHAR(50),
           idcost_group                 BIGINT,
           idcat_type                   BIGINT,
           idfee_type                   BIGINT,
           cc_overhead_type_description VARCHAR(60),
           deduction_aggregate          VARCHAR(100),
           deduction_aggregate_name     VARCHAR(100),
		   misc_taxable                 DECIMAL(18, 2) DEFAULT 0,
		   misc_nontaxable              DECIMAL(18, 2) DEFAULT 0,
		   work_state                   VARCHAR(500), 
           is_regular_pay            SMALLINT,
           is_ot_pay                 SMALLINT,
           regular_unit              DECIMAL(18, 2) DEFAULT 0,
           regular_amount            DECIMAL(18, 2) DEFAULT 0,
           overtime_unit             DECIMAL(18, 2) DEFAULT 0,
           other_unit                DECIMAL(18, 2) DEFAULT 0,
           other_amount              DECIMAL(18, 2) DEFAULT 0,
           reimbursable_unit         DECIMAL(18, 2) DEFAULT 0,
           reimbursable_amount       DECIMAL(18, 2) DEFAULT 0,
		   total_hours        DECIMAL(18, 4) DEFAULT 0,
		   days_worked       DECIMAL(18, 4) DEFAULT 0,
           billing_amount       DECIMAL(18, 4) DEFAULT 0,
           fringe_amount       DECIMAL(18, 4) DEFAULT 0,
		   external_client_id        VARCHAR(40),
		   job_number                VARCHAR(20),
		   corp_code                 VARCHAR(8),
		   product_line_description  VARCHAR(40)
        )

      CREATE TABLE #texport
        (
           rec_id       BIGINT IDENTITY NOT NULL PRIMARY KEY,
           record_order INT,
           data_record  VARCHAR(1000)
        )

	   CREATE INDEX IX_#texport_record_order ON #texport(record_order) INCLUDE(rec_id,data_record)

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF @P_Eor_Id IS NULL
        BEGIN
            SELECT data_record
            FROM   #texport
            ORDER  BY
              record_order,
              rec_id

            RETURN
        END

      IF @P_Rpt_Format = 'CSV'
        SET @Field_Delimiter = ',';
      ELSE
        SET @Field_Delimiter = ''; -- CAST('' AS VARBINARY(8000))

      -- SET @username = CAST((SELECT	ISNULL(CONVERT(VARCHAR,first_Name),'')+' '+ISNULL(CONVERT(VARCHAR,last_name),'')
      -- FROM sys_security_user WHERE deleted = 0 AND idSecurity_user = @P_User_Id)  VARBINARY(8000))
      SELECT @Username = isnull(CONVERT(VARCHAR, first_name), '')
                         + ' ' + isnull(CONVERT(VARCHAR, last_name), '')
      FROM   CapsPay.Sys_Security_User
      WHERE  is_deleted = 0
             AND Security_User_Id = @P_User_Id;

      -- ----------------------------------------------------------------------------
      CREATE TABLE #tworking
        (
           recid                     BIGINT IDENTITY PRIMARY KEY,
           ideor                     BIGINT,
           record_type               VARCHAR(50),
           idpay_card_gross          BIGINT,
           idpay_card_gross_related  BIGINT,
           idpay_card                BIGINT,
           idinvoice                 BIGINT,
           idtimecard_billing        BIGINT,
           idtimecard_header         BIGINT,
           idtimecard_day            BIGINT,
           idpay_sheet               BIGINT,
           idtc_fringe               BIGINT,
           idinvoice_group           BIGINT,
           idbatch                   BIGINT,
           idbatch_billing           BIGINT,
           ideor_employee            BIGINT,
           invoice_number            VARCHAR(255),
           idclient                  BIGINT,
           client_name               VARCHAR(100),
           client_cost_code_label    VARCHAR(50),
           project_name              VARCHAR(100),
           idproject                 VARCHAR(255),
           invoice_date              DATE,
           work_date                 DATE,
           original_work_date        DATE,
           idcost_code               BIGINT,
           idcost_group              BIGINT,
           idcat_type                BIGINT,
           idfee_type                BIGINT,
           cost_code                 VARCHAR(100),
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
           tk1_val_fringe            VARCHAR(20),
           idscheduleoccupation      VARCHAR(15),
           occupation                VARCHAR(50),
           idunionlocal              BIGINT,
           union_name                VARCHAR(50),
           is_corp                   SMALLINT,
           employee_first_name       VARCHAR(45),
           employee_last_name        VARCHAR(45),
           employee_middle_initial   VARCHAR(2),
           employee_name             VARCHAR(100),
           social_security           VARCHAR(15),
           formatted_social_security VARCHAR(15),
           masked_social_security    VARCHAR(15),
           idpay_type                BIGINT,
           pay_type                  VARCHAR(20),
           is_regular_pay            SMALLINT,
           is_ot_pay                 SMALLINT,
           rate                      DECIMAL(20, 6),
           regular_unit              DECIMAL(18, 2) DEFAULT 0,
           regular_amount            DECIMAL(18, 2) DEFAULT 0,
           overtime_unit             DECIMAL(18, 2) DEFAULT 0,
           overtime_amount           DECIMAL(18, 2) DEFAULT 0,
           other_unit                DECIMAL(18, 2) DEFAULT 0,
           other_amount              DECIMAL(18, 2) DEFAULT 0,
           reimbursable_unit         DECIMAL(18, 2) DEFAULT 0,
           reimbursable_amount       DECIMAL(18, 2) DEFAULT 0,
           earnings_units            DECIMAL(18, 2) DEFAULT 0,
           earnings_amount           DECIMAL(18, 2) DEFAULT 0,
           billing_amount            DECIMAL(18, 2) DEFAULT 0,
           fringe_amount             DECIMAL(18, 2) DEFAULT 0,
           transaction_amount        DECIMAL(18, 2) DEFAULT 0,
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
           cattype                   VARCHAR(10),
           catdesc                   VARCHAR(40),
           po_number                 VARCHAR(20),
           custprdno                 VARCHAR(20),
           prddesc                   VARCHAR(40),
           costdesc                  VARCHAR(40),
           empyco                    VARCHAR(40),
           fedid                     VARCHAR(11),
           process_center_name       VARCHAR(50),
           pc_addr_line_1            VARCHAR(50),
           pc_addr_line_2            VARCHAR(50),
           pc_addr_city              VARCHAR(50),
           pc_addr_state             VARCHAR(50),
           pc_addr_zip               VARCHAR(50),
           pc_country                VARCHAR(50),
           pc_phone                  VARCHAR(50),
           amount_paid               DECIMAL(18, 2),
           check_number              INT,
           check_date                DATE,
           check_week_ending_date    DATE,
           employee_address1         VARCHAR(50),
           employee_address2         VARCHAR(50),
           employee_city             VARCHAR(50),
           employee_state            VARCHAR(2),
           employee_zip              VARCHAR(10),
           week_ending_date          DATE,
           tax_rebate                DECIMAL(18, 2),
           fringe_code               VARCHAR(100),
           is_standard_earnings_flag SMALLINT,
           idoverhead_type           BIGINT,
           overhead_type             VARCHAR(10),
           overhead_type_description VARCHAR(60),
		   misc_taxable				 DECIMAL(18, 2) DEFAULT 0,
		   misc_nontaxable			 DECIMAL(18, 2) DEFAULT 0,
		   work_state                VARCHAR(500),
		   external_client_id        VARCHAR(40),
		   job_number                VARCHAR(20),
		   corp_code                 VARCHAR(8),
		   product_line_description  VARCHAR(40)
           -- PRIMARY KEY(recid)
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
        );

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
        );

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
        );

      EXECUTE CapsPay.rp_stt_cost_code_export
        NULL,
        NULL,
        NULL,
        NULL,
        @P_Invoice_Number_From,
        @P_Invoice_Number_To,
        NULL,
        NULL,
        NULL,
        NULL,
        @P_Eor_Id



-- select top 5 * from capspay.cl_project_location where is_deleted = 0

UPDATE w
set w.work_state = ploc.State
FROM #tworking w
join capspay.tc_timecard_header tch
on w.idtimecard_header = tch.Timecard_Header_Id
join capspay.Cl_Project_Location ploc 
on tch.Project_Location_Id = ploc.Project_Location_Id
where w.work_state IS NULL;

UPDATE w
set w.external_client_id = cli.external_client_id
FROM #tworking w
join capspay.pa_batch ba
on w.idbatch = ba.batch_id
join capspay.Cl_Project proj 
on ba.Project_Id = proj.Project_Id
join capspay.cl_client cli
on proj.client_id = cli.client_id
where LEN(ISNULL(w.external_client_id, ''))=0

UPDATE w
set w.product_line_description = pl.Description
FROM #tworking w
join capspay.pa_batch ba
on w.idbatch = ba.batch_id
join capspay.Cl_Project proj 
on ba.Project_Id = proj.Project_Id
join capspay.cl_client cli
on proj.client_id = cli.client_id
join capspay.Ax_Product_Line pl
on cli.Product_Line_Id = pl.Product_Line_Id
where LEN(ISNULL(w.product_line_description, ''))=0


UPDATE w
set w.corp_code = eor.Corp_Code
FROM #tworking w
join capspay.aa_eor eor
on w.idEor = eor.Eor_Id
where LEN(ISNULL(w.corp_code, ''))=0


UPDATE w
set w.job_number = proj.Job_Number
FROM #tworking w
join capspay.pa_batch ba
on w.idbatch = ba.batch_id
join capspay.Cl_Project proj 
on ba.Project_Id = proj.Project_Id
where LEN(ISNULL(w.job_number, ''))=0



select * from #tworking
--ALTER TABLE #tworking ADD CONSTRAINT pk_#tworking PRIMARY KEY (recid)

      CREATE INDEX Idx_tworking_idpay_sheet
        ON #tworking (idpay_sheet)

      CREATE INDEX Idx_tworking_idpaycardgross
        ON #tworking (idpay_card_gross)

      CREATE INDEX Idx_tworking_recordtype
        ON #tworking (record_type, idpay_card_gross)

      CREATE INDEX Idx_tworking_idinvoicegroup
        ON #tworking (idinvoice_group)

      CREATE INDEX Idx_tworking_idpaycardgross_related
        ON #tworking (idpay_card_gross_related);

      CREATE NONCLUSTERED INDEX [IX_tWorking_week_ending_date_work_date]
        ON [#tWorking] ([week_ending_date], [work_date])
        Include ([recid])

      CREATE NONCLUSTERED INDEX [IX_tWorking_original_work_date_idpay_card_gross_related]
        ON [#tWorking] ([original_work_date], [idpay_card_gross_related])
        Include ([recid])

      CREATE NONCLUSTERED INDEX [IX_tWorking_work_date_idpay_card_gross_related]
        ON [#tWorking] ([work_date], [idpay_card_gross_related])
        Include ([recid])

      CREATE NONCLUSTERED INDEX [IX_tWorking_record_type]
        ON [#tWorking] ([record_type])
        Include ([recid], [idpay_card_gross_related], [work_date], [week_ending_date])

	CREATE NONCLUSTERED INDEX IX_#tworking_idpay_sheet
	ON #tworking ([idpay_sheet])
	INCLUDE ([recid])


	CREATE NONCLUSTERED INDEX IX_#tworking_record_type
	ON #tworking ([record_type])
	INCLUDE ([recid],[idinvoice_group],idpay_card_gross_related)



      INSERT INTO #tresult
                  (record_type,
                   invoice_number,
                   invoice_date,
                   work_date,
                   original_work_date,
                   pono,
                   cattype,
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
                   fringe_code,
                   social_security,
                   formatted_social_security,
                   masked_social_security,
                   ideor_employee,
                   employee_name,
                   idpay_type,
                   earnings_units,
                   rate,
                   transaction_amount,
                   overtime_amount,
                   earnings_amount,
                   vacation,
                   holiday,
                   check_number,
                   check_date,
                   check_week_ending_date,
                   employee_address1,
                   employee_address2,
                   employee_city,
                   employee_state,
                   employee_zip,
                   fica,
                   medicare,
                   fui,
                   sui,
                   wc,
                   handling_fee,
                   phw,
                   week_ending_date,
                   original_week_ending_date,
                   fringe_section_category,
                   costdesc,
                   idcost_group,
                   idcat_type,
                   idfee_type,
                   cc_overhead_type_description,
                   deduction_aggregate_name,
				   misc_taxable,
				   misc_nontaxable,
			  total_hours, 
		      days_worked, 
           regular_unit,
           regular_amount,
           overtime_unit,
           other_unit,
           other_amount,
           reimbursable_unit,
           reimbursable_amount,
           billing_amount,
           fringe_amount,
		   work_state,
		   external_client_id,
		   job_number,
		   corp_code,
		   product_line_description
)
      SELECT record_type,
             invoice_number,
             invoice_date,
             work_date,
             work_date AS original_work_date,
             po_number,
             cattype,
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
             fringe_code,
             social_security,
             formatted_social_security,
             masked_social_security,
             ideor_employee,
             employee_name,
             idpay_type,
             (CASE
                WHEN is_standard_earnings_flag = 1 THEN
                  isnull(earnings_units, 0)
                ELSE
                  0
              END) AS earnings_units,
             (CASE
                WHEN is_standard_earnings_flag = 1 THEN
                  rate
                ELSE
                  0
              END) AS rate,
             isnull(transaction_amount, 0) AS transaction_amount,
             isnull(overtime_amount, 0) AS overtime_amount,
             isnull((CASE
                       WHEN record_type = 'Earnings'
                            AND isnull(vacation, 0) = 0
                            AND isnull(holiday, 0) = 0 THEN
                         transaction_amount
                       ELSE
                         0
                     END), 0) AS earnings_amount,
             isnull(vacation, 0) AS vacation_amount,
             isnull(holiday, 0) AS holiday_amount,
             check_number,
             check_date,
             check_week_ending_date,
             employee_address1,
             employee_address2,
             employee_city,
             employee_state,
             employee_zip,
             isnull(fica, 0) AS fica,
             isnull(medicare, 0) AS medicare,
             isnull(fui, 0) AS fui,
             (isnull(sui, 0) + isnull(other_tax, 0)) AS sui,
             isnull(wc, 0) AS wc,
             isnull(handling_fee, 0) AS phw,
             isnull(phw, 0) AS phw,
             week_ending_date,
             week_ending_date AS original_week_ending_date,
             (CASE
                WHEN isnull(CONVERT(VARCHAR, record_type), '') = 'Earnings' THEN
                  ''
                WHEN fringe_code LIKE '%WC%' THEN
                  'WC'
                WHEN fringe_code LIKE 'deduction' THEN
                  'DEDUCTIONS'
                ELSE
                  'PAYROLL FRINGE'
              END) AS fringe_section_category,
             UPPER(costdesc) AS costdesc,
             idcost_group,
             idcat_type,
             idfee_type,
             overhead_type_description,
             employee_last_name,
			 misc_taxable,
			 misc_nontaxable,
			 cast(0 as decimal(18, 4)) as total_hours, 
		     cast(0 as decimal(18, 4)) as days_worked, 
           regular_unit,
           regular_amount,
           overtime_unit,
           other_unit,
           other_amount,
           reimbursable_unit,
           reimbursable_amount,
           billing_amount,
           fringe_amount,
		   work_state,
		   external_client_id,
		   job_number,
		   corp_code,
		   product_line_description
      FROM   #tworking

      SELECT *
      INTO   #tresultclone
      FROM   #tresult

      -- Assign Rate for Billing records
      UPDATE #tresult
      SET    rate = clone.rate
      FROM   #tresult
             INNER JOIN(SELECT ideor_employee,
                               work_date,
                               tk1_val,
                               MAX(rate) AS rate
                        FROM   #tresultclone
                        WHERE  record_type = 'Earnings'
                        GROUP  BY
                         ideor_employee,
                         work_date,
                         tk1_val) clone ON clone.ideor_employee = #tresult.ideor_employee
                                           AND clone.work_date = #tresult.work_date
                                           AND clone.tk1_val = #tresult.tk1_val
      WHERE  record_type = 'Billing'

      -- Override work date for Billing and Fringe
      UPDATE #tresult
      SET    work_date = clone.work_date,
             week_ending_date = (CASE
                                   WHEN DATEPART(Dw, clone.work_date) IN(0, 1, 2, 3, 4) THEN
                                     DATEADD(Day, (5 - DATEPART(Dw, clone.work_date)), clone.work_date)
                                   WHEN DATEPART(Dw, clone.work_date) = 6 THEN
                                     DATEADD(Day, 6, clone.work_date)
                                   ELSE
                                     clone.work_date
                                 END)
      FROM   #tresult
             INNER JOIN(SELECT ideor_employee,
                               MAX(work_date) AS work_date
                        FROM   #tresultclone
                        WHERE  record_type = 'Earnings'
                        GROUP  BY
                         ideor_employee) clone ON clone.ideor_employee = #tresult.ideor_employee
      WHERE  record_type IN('Billing', 'Fringe', 'BatchBilling')

      -- Override work date for Handling Fee
      UPDATE #tresult
      SET    work_date = clone.work_date,
             week_ending_date = (CASE
                                   WHEN DATEPART(Dw, clone.work_date) IN(0, 1, 2, 3, 4) THEN
                                     DATEADD(Day, (5 - DATEPART(Dw, clone.work_date)), clone.work_date)
                                   WHEN DATEPART(Dw, clone.work_date) = 6 THEN
                                     DATEADD(Day, 6, clone.work_date)
                                   ELSE
                                     clone.work_date
                                 END)
      FROM   #tresult
             INNER JOIN(SELECT ideor_employee,
                               MIN(work_date) AS work_date
                        FROM   #tresultclone
                        WHERE  record_type = 'Earnings'
                        GROUP  BY
                         ideor_employee) clone ON clone.ideor_employee = #tresult.ideor_employee
      WHERE  #tresult.fringe_code = 'POS'

      UPDATE #tresult
      SET    deduction_aggregate = CASE
                                     WHEN fringe_code = 'DEDUCTION' THEN
                                       formatted_social_security
                                     ELSE
                                       '999-99-9999'
                                   END,
             deduction_aggregate_name = CASE
                                          WHEN fringe_code = 'DEDUCTION' THEN
                                            RTRIM(LTRIM(deduction_aggregate_name))
                                            + '('
                                            + RTRIM(LTRIM(cc_overhead_type_description))
                                            + ')'
                                          ELSE
                                            fringe_section_category
                                        END;

      SELECT invoice_number,
             original_work_date,
             pono,
             cattype,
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
             social_security,
             formatted_social_security,
             masked_social_security,
             employee_name,
             SUM(earnings_units) AS earnings_units,
             rate,
             SUM(transaction_amount) AS transaction_amount,
             SUM(overtime_amount) AS overtime_amount,
             SUM(earnings_amount) AS earnings_amount,
             check_number,
             check_date,
             employee_address1,
             employee_address2,
             employee_city,
             employee_state,
             employee_zip,
             SUM(fica) AS fica,
             SUM(medicare) AS medicare,
             SUM(fui) AS fui,
             SUM(sui) AS sui,
             SUM(wc) AS wc,
             SUM(handling_fee) AS handling_fee,
             SUM(phw) AS phw,
             SUM(holiday) AS holiday,
             SUM(vacation) AS vacation,
             check_week_ending_date,
			 STRING_AGG(ISNULL(work_state, ''), ' ') AS work_state,
			 SUM(total_hours) as total_hours, 
			 SUM(overtime_unit) as overtime_hours, 
		     SUM(days_worked) as days_worked, 
			SUM(regular_amount) as regular_amount,
			SUM(regular_unit) as regular_hours,
			SUM(misc_taxable) as miscellanous_pay,  -- misc pay does not include non-tax
			SUM(misc_nontaxable) as nontaxable_amount, -- non-tax pay
		    max(external_client_id) as external_client_id,
			job_number,
			corp_code,
			product_line_description,
			record_type
      INTO   #tresultfinal
      FROM   #tresult
      GROUP  BY
        invoice_number,
        original_work_date,
        pono,
        cattype,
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
        social_security,
        formatted_social_security,
        masked_social_security,
        employee_name,
        rate,
        check_number,
        check_date,
        employee_address1,
        employee_address2,
        employee_city,
        employee_state,
        employee_zip,
        check_week_ending_date,
		job_number,
		corp_code,
		product_line_description,
		record_type;

      -- If there are no earnings records, then it is a batch fee only billing and we must create a "dummy employee" earnings record using fringe record info
      --



      SELECT @Earnings_Record_Count = COUNT(*)
      FROM   #tresult
      WHERE  record_type = 'Earnings';

	  select * from #tresultfinal
	  SELECT @Invoice_Total = SUM(transaction_amount) FROM #tresultfinal;

      IF @Earnings_Record_Count < 1
        BEGIN
            SELECT @Invoicedate = MAX(invoice_date)
            FROM   #tresult;

            -- update the BatchBilling record to create the "Dummy Employee"
            UPDATE #tresultfinal
            SET    employee_name = 'EMPLOYEE, TEST',
                   social_security = '123456789',
                   formatted_social_security = '123-45-6789',
                   cattype = 'A',
                   employee_address1 = '10600 VIRGINIA AVENUE',
                   employee_city = 'CULVER CITY',
                   employee_state = 'CA',
                   employee_zip = '90232',
                   check_date = @Invoicedate,
                   check_number = '999999',
                   tk1_val = '001',
                   fica = NULL,
                   fui = NULL,
                   sui = NULL,
                   wc = NULL,
                   handling_fee = NULL,
                   phw = NULL,
                   holiday = NULL,
                   vacation = NULL
        END
		/*
		select FORMAT(1234567891.34, '0##########.#0')
		select FORMAT(1234567891.31, '0##########.#0')
		select FORMAT(1234567891.36, '0##########.#0')
		select FORMAT(1234567891.3, '0##########.#0')
		select FORMAT(1234567891.03, '0##########.#0')
		select REPLACE(FORMAT(1234567891.03, '0##########.#0'), '.', '')
		*/
      INSERT #texport
             (record_order,
              data_record)
      SELECT TOP (1) 1 AS record_order,
			CONCAT('0000000000000', SPACE(3), 'P/R_OFFSET MPF      W/E', FORMAT(tResult.check_week_ending_date, 'MM/dd/yy'), -- '11/23/19',
			FORMAT(tResult.check_date, 'MMddyy'),
			REPLACE(FORMAT(@Invoice_Total, '0#######.#0'), '.', ''), 
			'C',
		    --SUBSTRING(CONCAT('0', FORMAT(ISNULL(tResult.invoice_number, 0), '0#########')), 4, 10),
			-- tResult.invoice_number,
			-- SUBSTRING(ISNULL(tresult.invoice_number, SPACE(10)), 4, 10),
			space(7),
			'00000',
			SPACE(4),
			LEFT(tresult.work_state, 2),
			CASE WHEN LEFT(ISNULL(tResult.product_line_description, ''), 4) = 'COMM' THEN 'C' 
				WHEN LEFT(ISNULL(tResult.product_line_description, ''), 3) = 'RES' THEN 'R' 
				ELSE ' ' 
			END, -- C=COMMERCIAL, R = RESIDUAL, BLANK
			'000000000',
			FORMAT(tResult.check_week_ending_date, 'MMddyy'),
            '0000000000',
			SPACE(165),
			SUBSTRING(CONCAT(ISNULL(tResult.corp_code, ''), SPACE(30)), 1, 3),
			'           ',
			'   ',
			tResult.invoice_number)
      FROM   #tresultfinal tResult
      WHERE  ((isnull(tresult.vacation, 0))
			+ (isnull(tresult.holiday, 0))
			+ (isnull(tresult.overtime_amount, 0))
			  + (isnull(tresult.earnings_amount, 0)
               + isnull(tResult.rate, 0)
			   + isnull(tResult.transaction_amount, 0)
               + isnull(tResult.earnings_units, 0)) <> 0)
      ORDER  BY
        tResult.invoice_number,
        tResult.social_security,
        tResult.original_work_date,
        tResult.tk1_val

      INSERT #texport
             (record_order,
              data_record)
      SELECT 2 AS record_order,
			CONCAT('00', -- location
			RIGHT(CONCAT('000000', REPLACE(tResult.job_number, '-', '')), 6), -- production/episode number
			RIGHT(CONCAT('00000',  LTRIM(RTRIM(ISNULL(tResult.tk1_val, '')))), 5),
			'   ', -- set number
			CASE WHEN record_type = 'EARNINGS' THEN
				SUBSTRING(CONCAT(ISNULL(tResult.employee_name, ''), SPACE(35)), 1, 31)
			ELSE
				SUBSTRING(CONCAT('FRINGE-', ISNULL(tResult.employee_name, ''), SPACE(35)), 1, 31)
			END,
			ISNULL(FORMAT(tResult.check_date, 'MMddyy'), SPACE(6)),
			REPLACE(FORMAT(ISNULL(tResult.transaction_amount, 0), '0#######.#0'), '.', ''),
			'D',
			--SUBSTRING(CONCAT('0', FORMAT(ISNULL(tResult.invoice_number, 0), '0#########')), 4, 10),
			-- SUBSTRING(ISNULL(tresult.invoice_number, SPACE(10)), 4, 10),
			SPACE(7),
			'00000', -- SPACE(3), 'P/R_OFFSET MPF      W/E', FORMAT(tResult.check_week_ending_date, 'MM/dd/yy'), -- '11/23/19',
			SPACE(4),
			SUBSTRING(CONCAT(ISNULL(tresult.work_state, SPACE(4)), SPACE(4)), 1,2),
			CASE WHEN LEFT(ISNULL(tResult.product_line_description, ''), 4) = 'COMM' THEN 'C' 
				WHEN LEFT(ISNULL(tResult.product_line_description, ''), 3) = 'RES' THEN 'R' 
				ELSE ' ' 
			END, -- C=COMMERCIAL, R = RESIDUAL, BLANK
			SUBSTRING(CONCAT(ISNULL(tResult.social_security, ''), SPACE(10)), 1, 9),
			ISNULL(SUBSTRING(CONCAT(FORMAT(tResult.check_week_ending_date, 'MMddyy'), SPACE(6)), 1, 6), SPACE(6)),
			REPLACE(FORMAT(ISNULL(tResult.total_hours, 0), '0#######.#0'), '.', ''), -- total hours
			REPLACE(FORMAT(ISNULL(tResult.overtime_hours, 0), '0#######.#0'), '.', ''), -- OT hours
			REPLACE(FORMAT(ISNULL(tResult.regular_hours, 0), '0#######.#0'), '.', ''), -- regular hours
			RIGHT(REPLACE(FORMAT(ISNULL(tResult.days_worked, 0), '0####.#0'), '.', ''), 3), -- days worked
			RIGHT(REPLACE(FORMAT(ISNULL(tResult.rate, 0), '0#######.#0'), '.', ''), 9), -- rate
			REPLACE(FORMAT(ISNULL(tResult.overtime_amount, 0), '0#######.#0'), '.', ''), -- OT pay
			REPLACE(FORMAT(ISNULL(tResult.regular_amount, 0), '0#######.#0'), '.', ''), -- regular pay
			REPLACE(FORMAT(ISNULL(tResult.miscellanous_pay, 0), '0#######.#0'), '.', ''), -- misc pay does not include non-tax
			REPLACE(FORMAT(ISNULL(tResult.nontaxable_amount, 0), '0#######.#0'), '.', ''), -- non-tax pay
			REPLACE(FORMAT(ISNULL(tResult.fica, 0), '0#######.#0'), '.', ''), -- ER FICA
			REPLACE(FORMAT(ISNULL(tResult.fui, 0), '0#######.#0'), '.', ''), -- ER FUI
			REPLACE(FORMAT(ISNULL(tResult.sui, 0), '0#######.#0'), '.', ''), -- ER SUI
			REPLACE(FORMAT(ISNULL(tResult.wc, 0), '0#######.#0'), '.', ''), -- ER WC
			REPLACE(FORMAT(ISNULL(tResult.handling_fee, 0), '0#######.#0'), '.', ''), -- ER HF
			REPLACE(FORMAT(ISNULL(tResult.vacation, 0), '0#######.#0'), '.', ''), -- vacation pay
			REPLACE(FORMAT(ISNULL(tResult.holiday, 0), '0#######.#0'), '.', ''), -- holiday pay
			REPLACE(FORMAT(ISNULL(tResult.phw, 0), '0#######.#0'), '.', ''), -- phw
			RIGHT(REPLACE(FORMAT(ISNULL(tResult.check_number, 0), '0#######.#0'), '.', ''),6), --
			' ',
			SPACE(6),
			SUBSTRING(CONCAT(ISNULL(tResult.corp_code, ''), SPACE(30)), 1, 3),
			'0000000000',
			SUBSTRING(CONCAT(ISNULL(tResult.tk2_val, SPACE(4)), SPACE(10)), 1, 3),
			SPACE(1),
			SUBSTRING(CONCAT(ISNULL(tResult.invoice_number, ''), SPACE(10)), 1, 10)
			)
      FROM   #tresultfinal tResult
	  WHERE isnull(tresult.transaction_amount, 0) != 0
   --   WHERE  ((isnull(tresult.vacation, 0))
			--+ (isnull(tresult.holiday, 0))
			--+ (isnull(tresult.overtime_amount, 0))
			--  + (isnull(tresult.earnings_amount, 0)
   --            + isnull(tResult.rate, 0)
   --            + isnull(tResult.earnings_units, 0)) <> 0)
      ORDER  BY
        tResult.invoice_number,
        tResult.social_security,
        tResult.original_work_date,
        tResult.tk1_val

      INSERT #texport
             (record_order,
              data_record)
      SELECT 3 AS record_order, ''



		/*
             CapsPay.rpad(isnull(CONVERT(VARCHAR, tResult.invoice_number), ''), 10, ' ')
             + @Field_Delimiter + (CASE
                                     WHEN tResult.original_work_date IS NULL THEN
                                       SPACE(8)
                                     ELSE
                                       REPLACE(CONVERT(VARCHAR, tResult.original_work_date, 101), '/', '')
                                   END) + @Field_Delimiter + CapsPay.rpad(isnull(CONVERT(VARCHAR, tResult.pono), ''), 10, ' ') + @Field_Delimiter +
             CapsPay.rpad(isnull(CONVERT(VARCHAR, tResult.cattype), ''), 10, ' ') +
             @Field_Delimiter + CapsPay.rpad(isnull(CONVERT(VARCHAR, tResult.tk1_val), ''), 6, ' ') + 
			 @Field_Delimiter + CapsPay.rpad(isnull(CONVERT(VARCHAR, tResult.formatted_social_security), ''), 11, ' ')
             +
             @Field_Delimiter + CapsPay.rpad(isnull(CONVERT(VARCHAR, tResult.employee_name), ''), 25, ' ') + @Field_Delimiter + 
			 CapsPay.rpad('0', 6, ' ') + @Field_Delimiter +
             CapsPay.rpad(isnull(CONVERT(VARCHAR, tResult.earnings_units), ''), 6, ' ') + @Field_Delimiter + 
			 CapsPay.rpad(isnull(CONVERT(VARCHAR, CONVERT(NUMERIC(9, 2), ROUND(tResult.rate, 2))), ''), 9, ' ') +
             @Field_Delimiter
             +
             CapsPay.rpad(isnull(CONVERT(VARCHAR, tResult.overtime_amount), ''), 9, ' ') + @Field_Delimiter + 
			 CapsPay.rpad(isnull(CONVERT(VARCHAR, tResult.earnings_amount), ''), 9, ' ') + @Field_Delimiter +
             CapsPay.rpad(isnull(CONVERT(VARCHAR, tResult.check_number), ''), 10, ' ') + @Field_Delimiter + (CASE
                                                                                                           WHEN tResult.check_date IS NULL THEN
                                                                                                             SPACE(10)
                                                                                                           ELSE
                                                                                                             REPLACE(CONVERT(VARCHAR(10), tResult.check_date, 101), '/', '')
                                                                                                         END) + @Field_Delimiter + CapsPay.rpad(isnull(tResult.employee_address1, ''), 50, ' ') +
             @Field_Delimiter
             +
             CapsPay.rpad(isnull(tResult.employee_address2, ''), 50, ' ') + @Field_Delimiter + CapsPay.rpad(isnull(CONVERT(VARCHAR, tResult.employee_city), ''), 50, ' ') + @Field_Delimiter + CapsPay.rpad(
             isnull(CONVERT(VARCHAR, tResult.employee_state), ''), 2, ' ') + @Field_Delimiter + CapsPay.rpad(isnull(CONVERT(VARCHAR, tResult.employee_zip), ''), 16, ' ') + @Field_Delimiter + SPACE(20) +
             @Field_Delimiter + CapsPay.rpad(CONVERT(VARCHAR, isnull(tResult.fica, 0.00)
                                                          + isnull(tResult.medicare, 0)), 10, ' ') + @Field_Delimiter + CapsPay.rpad(CONVERT(VARCHAR, isnull(tResult.fui, 0.00)), 10, ' ') +
             @Field_Delimiter
             +
             CapsPay.rpad(
             CONVERT(VARCHAR, isnull(tResult.sui, 0.00)), 10, ' ') + @Field_Delimiter + CapsPay.rpad(CONVERT(VARCHAR, isnull(tResult.wc, 0.00)), 10, ' ') + @Field_Delimiter + CapsPay.rpad(CONVERT(VARCHAR,
             isnull(tResult.handling_fee, 0.00)), 10, ' ') + @Field_Delimiter + CapsPay.rpad(CONVERT(VARCHAR, isnull(tResult.phw, 0.00)), 10, ' ') + @Field_Delimiter + CapsPay.rpad(CONVERT(VARCHAR,
                                                                                                                                                                             isnull(tResult.phw,
                                                                                                                                                                             0.00)), 10, ' ') +
             @Field_Delimiter + CapsPay.rpad(CONVERT(VARCHAR, isnull(tResult.phw, 0.00)), 10, ' ') + @Field_Delimiter + CapsPay.rpad(CONVERT(VARCHAR, isnull(tResult.holiday, 0.00)), 10, ' ') +
             @Field_Delimiter
             +
             CapsPay.rpad(CONVERT(VARCHAR, isnull(tResult.vacation, 0.00)), 10, ' ') + @Field_Delimiter +
             --	'\n\r'
             --	'\r'
             ''
      FROM   #tresultfinal tResult
      WHERE  ((isnull(tresult.vacation, 0))
			+ (isnull(tresult.holiday, 0))
			+ (isnull(tresult.overtime_amount, 0))
			  + (isnull(tresult.earnings_amount, 0)
               + isnull(tResult.rate, 0)
               + isnull(tResult.earnings_units, 0)) <> 0)
      ORDER  BY
        tResult.invoice_number,
        tResult.social_security,
        tResult.original_work_date,
        tResult.tk1_val
		*/
		/*
      INSERT #texport
             (record_order,
              data_record)
      SELECT 2 AS record_order,
             CapsPay.rpad(isnull(CONVERT(VARCHAR, #tresult.invoice_number), ''), 10, ' ')
             + @Field_Delimiter + (CASE
                                     WHEN #tresult.invoice_date IS NULL THEN
                                       SPACE(8)
                                     ELSE
                                       REPLACE(CONVERT(VARCHAR, MAX(#tresult.invoice_date), 101), '/', '')
                                   END) + @Field_Delimiter + CapsPay.rpad(isnull(CONVERT(VARCHAR, #tresult.pono), ''), 10, ' ') + @Field_Delimiter +
             CapsPay.rpad(isnull(CONVERT(VARCHAR, #tresult.cattype), ''), 10, ' ') +
             @Field_Delimiter + CapsPay.rpad(isnull(CONVERT(VARCHAR, #tresult.tk1_val_fringe), ''), 6, ' ') + @Field_Delimiter + CapsPay.rpad(LEFT(isnull(#tresult.deduction_aggregate, ''), 11), 11, ' ') +
             @Field_Delimiter
             + CapsPay.rpad(LEFT(isnull(#tresult.deduction_aggregate_name, ''), 25), 25, ' ') + @Field_Delimiter + CapsPay.rpad('0', 6, ' ') + @Field_Delimiter + CapsPay.rpad('0', 6, ' ') + @Field_Delimiter +
             CapsPay.rpad('0', 9, ' ') + @Field_Delimiter + CapsPay.rpad('0', 9, ' ') + @Field_Delimiter + CapsPay.rpad(isnull(CONVERT(VARCHAR, SUM(isnull(#tresult.transaction_amount, 0))), ''), 9, ' ') +
             @Field_Delimiter +
             '0000000000' + @Field_Delimiter + (CASE
                                                  WHEN #tresult.invoice_date IS NULL THEN
                                                    SPACE (8)
                                                  ELSE
                                                    REPLACE(CONVERT(VARCHAR, #tresult.invoice_date, 101), '/', '')
                                                END) + @Field_Delimiter + ''
      FROM   #tresult
      WHERE  #tresult.record_type IN('Billing', 'Fringe', 'BatchBilling')
      GROUP  BY
        #tresult.invoice_number,
        #tresult.pono,
        #tresult.cattype,
        #tresult.tk1_val_fringe,
        #tresult.invoice_date,
        #tresult.fringe_section_category,
        #tresult.deduction_aggregate,
        #tresult.deduction_aggregate_name
      ORDER  BY
        #tresult.invoice_number,
        #tresult.fringe_section_category,
        MAX(#tresult.fringe_code),
        #tresult.cattype,
        MAX(#tresult.tk1_val),
        #tresult.tk1_val_fringe,
        MAX(#tresult.work_date);
		*/
      SELECT data_record
      FROM   #texport
      ORDER  BY
        record_order,
        rec_id


      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tResultClone') IS NOT NULL
        DROP TABLE #tresultclone

      IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tresultfinal

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
        DROP TABLE #stt_earnings

      IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
        DROP TABLE #stt_fringes

      IF OBJECT_ID('tempdb..#stt_billings') IS NOT NULL
        DROP TABLE #stt_billings

      IF OBJECT_ID('tempdb..#stt_batch_billings') IS NOT NULL
        DROP TABLE #stt_batch_billings
  END

GO
