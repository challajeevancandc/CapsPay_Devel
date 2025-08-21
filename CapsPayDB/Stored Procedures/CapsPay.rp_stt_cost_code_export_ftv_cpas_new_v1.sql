SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_stt_cost_code_export_ftv_cpas_new_v1]   
																@P_Invoice_Number_From  BIGINT,
																@P_Invoice_Number_To    BIGINT,
																@P_Eor_Id                 BIGINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

	  BEGIN TRY

      DECLARE @Rows VARCHAR(8000)
      DECLARE @msg VARCHAR(8000)

      IF EXISTS(SELECT *
                FROM   Dbo.Sysobjects
                WHERE  id = OBJECT_ID(N'#tMax_ps_payment')
                       AND objectproperty(id, N'ISUSERTABLE') = 1)
        DROP TABLE #tmax_ps_payment

      IF EXISTS(SELECT *
                FROM   Dbo.Sysobjects
                WHERE  id = OBJECT_ID(N'#tMax_pay_card_gross_billings')
                       AND objectproperty(id, N'ISUSERTABLE') = 1)
        DROP TABLE #tmax_pay_card_gross_billings

      IF EXISTS(SELECT *
                FROM   Dbo.Sysobjects
                WHERE  id = OBJECT_ID(N'#tMax_pay_card_gross_billings_std_earn')
                       AND objectproperty(id, N'ISUSERTABLE') = 1)
        DROP TABLE #tmax_pay_card_gross_billings_std_earn

      IF EXISTS(SELECT *
                FROM   Dbo.Sysobjects
                WHERE  id = OBJECT_ID(N'#tMax_pay_card_gross_billings_on_tk1')
                       AND objectproperty(id, N'ISUSERTABLE') = 1)
        DROP TABLE #tmax_pay_card_gross_billings_on_tk1

      IF EXISTS(SELECT *
                FROM   Dbo.Sysobjects
                WHERE  id = OBJECT_ID(N'#tMax_pay_card_gross_billings_on_tk1_std_earn')
                       AND objectproperty(id, N'ISUSERTABLE') = 1)
        DROP TABLE #tmax_pay_card_gross_billings_on_tk1_std_earn

      IF EXISTS(SELECT *
                FROM   Dbo.Sysobjects
                WHERE  id = OBJECT_ID(N'#tMax_pay_card_gross_fringes')
                       AND objectproperty(id, N'ISUSERTABLE') = 1)
        DROP TABLE #tmax_pay_card_gross_fringes

      IF EXISTS(SELECT *
                FROM   Dbo.Sysobjects
                WHERE  id = OBJECT_ID(N'#tMax_pay_card_gross_fringes_std_earn')
                       AND objectproperty(id, N'ISUSERTABLE') = 1)
        DROP TABLE #tmax_pay_card_gross_fringes_std_earn

      IF EXISTS(SELECT *
                FROM   Dbo.Sysobjects
                WHERE  id = OBJECT_ID(N'#tMax_pay_card_gross_fringes_on_tk1')
                       AND objectproperty(id, N'ISUSERTABLE') = 1)
        DROP TABLE #tmax_pay_card_gross_fringes_on_tk1

      IF EXISTS(SELECT *
                FROM   Dbo.Sysobjects
                WHERE  id = OBJECT_ID(N'#tMax_pay_card_gross_fringes_on_tk1_std_earn')
                       AND objectproperty(id, N'ISUSERTABLE') = 1)
        DROP TABLE #tmax_pay_card_gross_fringes_on_tk1_std_earn

      IF EXISTS(SELECT *
                FROM   Dbo.Sysobjects
                WHERE  id = OBJECT_ID(N'#tWorkingEarningsClone')
                       AND objectproperty(id, N'ISUSERTABLE') = 1)
        DROP TABLE #tworkingearningsclone

      IF EXISTS(SELECT *
                FROM   Dbo.Sysobjects
                WHERE  id = OBJECT_ID(N'#stt_earnings')
                       AND objectproperty(id, N'ISUSERTABLE') = 1)
        DROP TABLE #stt_earnings

      IF EXISTS(SELECT *
                FROM   Dbo.Sysobjects
                WHERE  id = OBJECT_ID(N'#stt_billings')
                       AND objectproperty(id, N'ISUSERTABLE') = 1)
        DROP TABLE #stt_billings

      IF EXISTS(SELECT *
                FROM   Dbo.Sysobjects
                WHERE  id = OBJECT_ID(N'#stt_batch_billings')
                       AND objectproperty(id, N'ISUSERTABLE') = 1)
        DROP TABLE #stt_batch_billings

      IF EXISTS(SELECT *
                FROM   Dbo.Sysobjects
                WHERE  id = OBJECT_ID(N'#stt_fringes')
                       AND objectproperty(id, N'ISUSERTABLE') = 1)
        DROP TABLE #stt_fringes


      IF @P_Eor_Id IS NULL
        RETURN

      SET @Rows = 0
      SET @msg =''

      CREATE TABLE #tmax_ps_payment
        (
           idpay_sheet  BIGINT,
           idps_payment BIGINT,
           total_paid   DECIMAL(18, 2)
        )

      CREATE INDEX Idx_tmax_ps_payment_idpay_sheet
        ON #tmax_ps_payment(idpay_sheet)

      CREATE TABLE #tmax_pay_card_gross_billings
        (
           billing_id        BIGINT PRIMARY KEY IDENTITY(1, 1),
           idpay_card_gross  BIGINT,
           idtimecard_header BIGINT,
           work_start_date   DATE,
           tk1_val           VARCHAR(20)
        )

      CREATE TABLE #tmax_pay_card_gross_billings_std_earn
        (
           billing_id        BIGINT PRIMARY KEY IDENTITY(1, 1),
           idpay_card_gross  BIGINT,
           idtimecard_header BIGINT,
           work_start_date   DATE,
           tk1_val           VARCHAR(20),
        )

      CREATE TABLE #tmax_pay_card_gross_billings_on_tk1
        (
           billing_id        BIGINT PRIMARY KEY IDENTITY(1, 1),
           idpay_card_gross  BIGINT,
           idtimecard_header BIGINT,
           tk1_val           VARCHAR(20)
        )

      CREATE TABLE #tmax_pay_card_gross_billings_on_tk1_std_earn
        (
           billing_id        BIGINT PRIMARY KEY IDENTITY(1, 1),
           idpay_card_gross  BIGINT,
           idtimecard_header BIGINT,
           tk1_val           VARCHAR(20)
        )

      CREATE TABLE #tmax_pay_card_gross_fringes
        (
           fringe_id         BIGINT PRIMARY KEY IDENTITY(1, 1),
           idpay_card_gross  BIGINT,
           idtimecard_header BIGINT,
           idtimecard_day    BIGINT,
           work_start_date   DATE,
           tk1_val           VARCHAR(20),
        )

      CREATE TABLE #tmax_pay_card_gross_fringes_std_earn
        (
           fringe_id         BIGINT PRIMARY KEY IDENTITY(1, 1),
           idpay_card_gross  BIGINT,
           idtimecard_header BIGINT,
           idtimecard_day    BIGINT,
           work_start_date   DATE,
           tk1_val           VARCHAR(20)
        )

      CREATE TABLE #tmax_pay_card_gross_fringes_on_tk1
        (
           fringe_id         BIGINT PRIMARY KEY IDENTITY(1, 1),
           idpay_card_gross  BIGINT,
           idtimecard_header BIGINT,
           tk1_val           VARCHAR(20)
        )

      CREATE TABLE #tmax_pay_card_gross_fringes_on_tk1_std_earn
        (
           fringe_id         BIGINT PRIMARY KEY IDENTITY(1, 1),
           idpay_card_gross  BIGINT,
           idtimecard_header BIGINT,
           tk1_val           VARCHAR(20)
        )

      CREATE TABLE #stt_earnings
        (
           idpay_card_gross             BIGINT,
           idpay_card                   BIGINT,
           is_negative_adjustment       SMALLINT,
           idbatch                      BIGINT,
           idinvoice                    BIGINT,
           batch_type                   VARCHAR(15),
           invoice_num                  BIGINT,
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
           pay_amount                   DECIMAL(20,6),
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
           eor_loan_out_corp_name       VARCHAR(50),
           eor_loan_out_corp_fed_id     VARCHAR(11),
           am_employee_num              VARCHAR(15),
           pay_card_is_corp             SMALLINT,
           ideor                        BIGINT,
           eor_corp_code                VARCHAR(8),
           eor_corp_name                VARCHAR(50),
           idoffice                     BIGINT,
           idoffice_invoice             BIGINT,
           office_process_center_name   VARCHAR(45),
           office_addr_line_1           VARCHAR(50),
           office_addr_line_2           VARCHAR(50),
           office_addr_city             VARCHAR(50),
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

      CREATE INDEX Ix_stt_earnings_idpay_card
        ON #stt_earnings(idpay_card)

      CREATE INDEX Ix_stt_earnings_idpay_sheet
        ON #stt_earnings(idpay_sheet)

      CREATE INDEX Ix_stt_earnings_idx1
        ON #stt_earnings(ideor, idcost_group)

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
           invoice_num                 BIGINT,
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
           eor_loan_out_corp_name      VARCHAR(50),
           eor_loan_out_corp_fed_id    VARCHAR(11),
           am_employee_num             VARCHAR(15),
           ideor                       BIGINT,
           eor_corp_code               VARCHAR(8),
           eor_corp_name               VARCHAR(50),
           idoffice                    BIGINT,
           process_center_name         VARCHAR(45),
           office_process_center_name  VARCHAR(45),
           office_addr_line_1          VARCHAR(50),
           office_addr_line_2          VARCHAR(50),
           office_addr_city            VARCHAR(50),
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

      CREATE INDEX Ix_stt_billings_idpay_sheet
        ON #stt_billings(idpay_sheet)

      CREATE INDEX Ix_stt_billings_idtimecard_header
        ON #stt_billings(idtimecard_header)

      CREATE NONCLUSTERED INDEX Ix_stt_billings_idfee_type
        ON #stt_billings (idfee_type)
        Include (Idbatch, Tk1_val_fringe)

      CREATE NONCLUSTERED INDEX Ix_stt_billings_idtax_type
        ON #stt_billings (idtax_type)
        Include (Idbatch, Tk1_val_fringe)

      CREATE NONCLUSTERED INDEX Ix_stt_billings_idwc_code
        ON #stt_billings (idwc_code)
        Include (Idbatch, Tk1_val_fringe)

      CREATE TABLE #stt_batch_billings
        (
           idbatch_billing            BIGINT,
           idinvoice_group            BIGINT,
           idbatch                    BIGINT,
           idinvoice                  BIGINT,
           invoice_num                BIGINT,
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
           eor_corp_name              VARCHAR(50),
           idoffice                   BIGINT,
           process_center_name        VARCHAR(45),
           office_process_center_name VARCHAR(45),
           office_addr_line_1         VARCHAR(50),
           office_addr_line_2         VARCHAR(50),
           office_addr_city           VARCHAR(50),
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
           invoice_num                 BIGINT,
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
           eor_loan_out_corp_name      VARCHAR(50),
           eor_loan_out_corp_fed_id    VARCHAR(11),
           am_employee_num             VARCHAR(15),
           ideor                       BIGINT,
           eor_corp_code               VARCHAR(8),
           eor_corp_name               VARCHAR(50),
           idoffice                    BIGINT,
           process_center_name         VARCHAR(45),
           office_process_center_name  VARCHAR(45),
           office_addr_line_1          VARCHAR(50),
           office_addr_line_2          VARCHAR(50),
           office_addr_city            VARCHAR(50),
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

      CREATE INDEX Ix_stt_fringes_idpay_sheet
        ON #stt_fringes(idpay_sheet)

      CREATE INDEX Ix_stt_fringes_idtimecard_header
        ON #stt_fringes(idtimecard_header)

      CREATE INDEX Ix_stt_fringes_idtc_fringe
        ON #stt_fringes(idtc_fringe)

      CREATE INDEX Ix_stt_fringes_idfr_fringe_line
        ON #stt_fringes(idfr_fringe_line)

      CREATE INDEX Ix_stt_fringes_tk1_val
        ON #stt_fringes(tk1_val)

      CREATE INDEX Ix_stt_fringes_tk1_val_fringe
        ON #stt_fringes(tk1_val_fringe)

      CREATE INDEX Ix_stt_fringes_idpay_card
        ON #stt_fringes(idpay_card)

      CREATE TABLE #tworkingearningsclone
        (
           recid                     BIGINT IDENTITY NOT NULL,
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
           invoice_number            BIGINT,
           idclient                  BIGINT,
           client_name               VARCHAR(100),
           client_cost_code_label    VARCHAR(50),
           project_name              VARCHAR(45),
           idproject                 VARCHAR(255),
           invoice_date              DATE,
           work_date                 DATE,
           original_work_date        DATE,
		   work_state				 VARCHAR(20),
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
           idscheduleoccupation      VARCHAR(20),
           occupation                VARCHAR(50),
           idunionlocal              BIGINT,
           union_name                VARCHAR(50),
           is_corp                   TINYINT,
           employee_first_name       VARCHAR(45),
           employee_last_name        VARCHAR(45),
           employee_middle_initial   VARCHAR(2),
           employee_name             VARCHAR(100),
           social_security           VARCHAR(15),
           formatted_social_security VARCHAR(15),
           masked_social_security    VARCHAR(15),
           idpay_type                BIGINT,
           pay_type                  VARCHAR(20),
           is_regular_pay            TINYINT,
           is_ot_pay                 TINYINT,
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
           is_standard_earnings_flag TINYINT,
           idoverhead_type           BIGINT,
           overhead_type             VARCHAR(10),
           overhead_type_description VARCHAR(50),
           PRIMARY KEY (recid)
        )

---------#stt_earnings insert -----------------------------------------------------------------------

	        CREATE TABLE #stt_earnings_clone1
        (
           idpay_card_gross             BIGINT,
           idpay_card                   BIGINT,
           is_negative_adjustment       SMALLINT,
           idbatch                      BIGINT,
           idinvoice                    BIGINT,
           batch_type                   VARCHAR(15),
           invoice_num                  BIGINT,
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
           pay_amount                   DECIMAL(20,6),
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
           eor_loan_out_corp_name       VARCHAR(50),
           eor_loan_out_corp_fed_id     VARCHAR(11),
           am_employee_num              VARCHAR(15),
           pay_card_is_corp             SMALLINT,
           ideor                        BIGINT,
           eor_corp_code                VARCHAR(8),
           eor_corp_name                VARCHAR(50),
           idoffice                     BIGINT,
           idoffice_invoice             BIGINT,
           office_process_center_name   VARCHAR(45),
           office_addr_line_1           VARCHAR(50),
           office_addr_line_2           VARCHAR(50),
           office_addr_city             VARCHAR(50),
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
           invoice_group_finalized_date DATETIME,
		   idtimecard_gross BIGINT
        )

          IF OBJECT_ID('tempdb..#stt_earnings_clone') IS NOT NULL
            DROP TABLE #stt_earnings_clone;

			
		  SET @P_Invoice_Number_From      = ISNULL(@P_Invoice_Number_From,-1)    
		  SET @P_Invoice_Number_To        = ISNULL(@P_Invoice_Number_To,@P_Invoice_Number_From)    
	 
         
		  DROP TABLE IF EXISTS #tmp_earningkeys    
		  CREATE TABLE #tmp_earningkeys    
		  (    
		  Tcearningkey_Id BIGINT,    
		  Line_Type VARCHAR(10)    
		  )   
  
		  DECLARE @sqltext NVARCHAR(MAX)    
		  DECLARE @where NVARCHAR(MAX)    
  
  
		  --1.crew card gross details  
		  DECLARE @sqlcrew NVARCHAR(MAX)  
		  SET @sqlcrew = ''  
	    
		  SET @sqlcrew = '  
		  SELECT tcg.Timecard_Gross_Id, ''C'' AS line_type  
		  FROM [CapsPay].Pr_Invoice_Group ig    
		  INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0    
		  INNER JOIN [CapsPay].Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id AND inv.is_deleted = 0  
		  INNER JOIN [CapsPay].Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0   
		  INNER JOIN [CapsPay].Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND  pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
		  INNER JOIN [Capspay].Tc_Timecard_Day tcd ON Tcd.timecard_header_id = tch.timecard_header_id AND Tcd.is_deleted = 0  
		  INNER JOIN Capspay.vw_Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = tch.timecard_header_id AND Tcg.timecard_day_id = Tcd.timecard_day_id AND Tcg.is_deleted = 0  
		  INNER JOIN [CapsPay].Pr_Pay_Type pt ON Tcg.pay_type_id = pt.pay_type_id  
		  INNER JOIN [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id  
		  LEFT JOIN  [CapsPay].Ax_Office ofc ON ofc.office_id = COALESCE(ig.invoice_office_id, pb.invoice_office_id)'  
	    
	    
		  --2.Hour card gross details  
		  DECLARE @sqlhr NVARCHAR(MAX)  
		  SET @sqlhr = ''  
	    
		  SET @sqlhr = '  
		  SELECT tcg.Timecard_Gross_Id, ''H'' AS line_type  
		  FROM [CapsPay].Pr_Invoice_Group ig    
		  INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0    
		  INNER JOIN [CapsPay].Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id AND inv.is_deleted = 0  
		  INNER JOIN [CapsPay].Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0   
		  INNER JOIN [CapsPay].Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND  pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
		  INNER JOIN Capspay.vw_Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = tch.timecard_header_id AND  Tcg.is_deleted = 0 AND Tcg.timecard_day_id IS NULL  
		  INNER JOIN [CapsPay].Pr_Pay_Type pt ON Tcg.pay_type_id = pt.pay_type_id  
		  INNER JOIN [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id  
		  LEFT JOIN  [CapsPay].Ax_Office ofc ON ofc.office_id = COALESCE(ig.invoice_office_id, pb.invoice_office_id)'  
	    
	    
		  --3.Tc_Expense details  
		  DECLARE @sqlexp NVARCHAR(MAX)  
		  SET @sqlexp = ''  
	    
		  SET @sqlexp = '  
		  SELECT tce.Timecard_Expense_Id, ''E'' AS line_type  
		  FROM [CapsPay].Pr_Invoice_Group ig    
		  INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0    
		  INNER JOIN [CapsPay].Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id AND inv.is_deleted = 0  
		  INNER JOIN [CapsPay].Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0   
		  INNER JOIN [CapsPay].Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND  pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
		  INNER JOIN [Capspay].Tc_Expense tce ON Tce.timecard_header_id = Tch.timecard_header_id AND Tce.is_deleted = 0  
		  INNER JOIN [CapsPay].Pr_Pay_Type pt ON Tce.pay_type_id = pt.pay_type_id  
		  INNER JOIN [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id  
		  LEFT JOIN  [CapsPay].Ax_Office ofc ON ofc.office_id = COALESCE(ig.invoice_office_id, pb.invoice_office_id)  
		  LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = isnull(Tce.location_id, Tch.location_id) AND Loc.is_deleted = 0'  
	    
	    
		  --4.Tc_Other_Pay details  
		  DECLARE @sqlother NVARCHAR(MAX)  
		  SET @sqlother = ''  
	    
		  SET @sqlother = '  
		  SELECT tco.Timecard_Other_Pay_Id, ''O'' AS line_type  
		  FROM [CapsPay].Pr_Invoice_Group ig    
		  INNER JOIN [CapsPay].Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0    
		  INNER JOIN [CapsPay].Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id AND inv.is_deleted = 0  
		  INNER JOIN [CapsPay].Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0   
		  INNER JOIN [CapsPay].Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND  pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
		  INNER JOIN [Capspay].Tc_Other_Pay tco ON tco.timecard_header_id = Tch.timecard_header_id AND tco.is_deleted = 0  
		  INNER JOIN [CapsPay].Pr_Pay_Type pt ON tco.pay_type_id = pt.pay_type_id  
		  INNER JOIN [CapsPay].Aa_Eor eor ON ig.eor_id = eor.eor_id  
		  LEFT JOIN  [CapsPay].Ax_Office ofc ON ofc.office_id = COALESCE(ig.invoice_office_id, pb.invoice_office_id)  
		  LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = Tch.location_id AND Loc.is_deleted = 0'  
  	    
		  --6.where clause  
		  SET @where = ''  
  
		  SET @where = '  
		  WHERE  ig.Is_Deleted=0    
		  AND (eor.eor_id = '+CONVERT(VARCHAR,@P_Eor_Id)+')       
		  AND ('+CONVERT(VARCHAR,@P_Invoice_Number_From)+' = -1  
				OR (inv.invoice_num >= '+CONVERT(VARCHAR,@P_Invoice_Number_From)+'  
					AND inv.invoice_num <= '+CONVERT(VARCHAR,@P_Invoice_Number_To)+'))'  
  
  
		  --7. insert into #tmp_earningkeys          
		  SET @sqltext = ''  
	    
		  SET @sqltext = 'INSERT INTO #tmp_earningkeys'  
		  +@sqlcrew +@where +  
		  'UNION ALL'  
		  +@sqlhr  +@where + 
		  'UNION ALL'  
		  +@sqlexp  +@where +
		  'UNION ALL'  
		  +@sqlother  +@where  
  
  
		  EXEC sp_executesql @sqltext   

		  CREATE INDEX Tcearningkeyid_Idx  
		  ON #tmp_earningkeys(Tcearningkey_Id)

          INSERT INTO #stt_earnings_clone1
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
                       invoice_group_finalized_date,
                       idtimecard_gross)


          SELECT     tcgross.Timecard_Gross_id as idpay_card_gross,
                     tched.Timecard_Header_Id AS idpay_card,
                     tcadj.is_negative_adjustment,
                     batch.Batch_Id as idbatch,
                     pri.Invoice_Id as idinvoice,
                     batch.batch_type,
                     pri.invoice_num,
                     prgroup.pay_date AS invoice_date,
                     pri.Invoice_Group_Id as idinvoice_group,
                     tched.Timecard_Header_Id AS idtimecard_header,
                     tcGross.Timecard_Day_Id AS idtimecard_day,
                     tcHed.Pay_Sheet_Id as idpay_sheet,
                     paysht.pay_date AS pay_sheet_pay_date,
                     tcGross.tk1_val,
                     tcGross.tk2_val,
                     tcGross.tk3_val,
                     tcGross.tk4_val,
                     tcGross.tk5_val,
                     tcGross.tk6_val,
                     tcGross.tk7_val,
                     tcGross.tk8_val,
                     tcGross.tk9_val,
                     tcGross.tk10_val,
                     tcGross.G_Mult AS multiplier,
                     tcGross.G_Calc_Pay_Rate AS calc_rate,
                     tcGross.hourly_scale_rate,
                     tcGross.G_Hours AS pay_units,
                     TcGross.G_Gross as pay_amount,
                     (CASE
                        WHEN payType.is_regular_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          tcGross.G_Hours
                        ELSE
                          0
                      END) AS regular_hours,
                     (CASE
                        WHEN payType.is_regular_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          tcGross.G_Gross
                        ELSE
                          0
                      END) AS regular_earnings,
                     (CASE
                        WHEN payType.is_overtime_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          G_Hours
                        ELSE
                          0
                      END) AS overtime_hours,
                     (CASE
                        WHEN payType.is_overtime_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          tcGross.G_Gross
                        ELSE
                          0
                      END) AS overtime_earnings,
                     (CASE
                        WHEN payType.is_vacation = 1 THEN
                          tcGross.G_Hours
                        ELSE
                          0
                      END) AS vacation_hours,
                     (CASE
                        WHEN payType.is_vacation = 1 THEN
                          tcGross.G_Gross
                        ELSE
                          0
                      END) AS vacation_earnings,
                     (CASE
                        WHEN payType.is_holiday = 1 THEN
                          tcGross.G_Hours
                        ELSE
                          0
                      END) AS holiday_hours,
                     (CASE
                        WHEN payType.is_holiday = 1 THEN
                          tcGross.G_Gross
                        ELSE
                          0
                      END) AS holiday_earnings,
                     tcGross.G_Pension_Hours,
                     prgroup.pay_date AS invoice_group_pay_date,
                     tcGross.work_start_date,
                     tcGross.work_end_date,
                     tcGross.work_state,
                     tcGross.Schedule_Occupation_Id AS idscheduleoccupation,
                     hgo.occ_code,
                     hgo.description AS occ_description,
                     tcGross.Pay_Type_Id AS idpay_type,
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
                     0 AS pay_type_is_session,
                     tcHed.Union_Local_Id,
                     unloc.union_id,
                     unloc.description AS union_description,
                     tcHed.Contract_Id AS idcontract,
                     Hg.contract_name,
                     Hg.description AS contract_description,
                     htype.contract_type,
                     tched.Project_Employee_Id AS idproject_employee,
                     tched.Eor_Employee_Id as ideor_employee,
                     eomast.last_name AS eor_employee_last_name,
                     eomast.first_name AS eor_employee_first_name,
                     eomast.middle_initial AS eor_employee_middle_initial,
                     eomast.ssn AS eor_employee_ssn,
                     loan.corp_name AS eor_loan_out_corp_name,
                     loan.fed_id AS eor_loan_out_corp_fed_id,
                     em.am_employee_num AS am_employee_num,
                     Case when eor.Employee_Type_Id <> 2 then 0 else 1 end AS pay_card_is_corp,
                     prgroup.Eor_Id AS ideor,
                     Aeor.corp_code AS eor_corp_code,
                     Aeor.corp_name AS eor_corp_name,
                     prgroup.Office_Id AS idoffice,
                     prgroup.Invoice_Office_Id ASidoffice_invoice,
                     axo.process_center_name AS office_process_center_name,
                     axo.addr_line_1 AS office_addr_line_1,
                     axo.addr_line_2 AS office_addr_line_2,
                     axo.addr_city AS office_addr_city,
                     axo.addr_state AS office_addr_state,
                     axo.addr_zip AS office_addr_zip,
                     axo.addr_country AS office_addr_country,
                     axo.phone AS office_phone,
                     prgroup.Client_Id AS idclient,
                     clc.client_name,
                     ISNULL(proj.Cost_Group_Id, clc.Cost_Group_Id) AS idcost_group,
                     prgroup.Project_Id,
                     proj.proj_name,
                     proj.job_number,
                     clProd.Client_Prod_Job_Num_Id AS idclient_prod_job_num,
                     clProd.prod_job_num AS client_prod_job_num,
                     clProd.description AS client_prod_job_description,
                     sig.Signatory_Id AS idsignatory,
                     sig.signatory_number,
                     sig.signatory_name,
                     payType.is_fringeable,
                     prgroup.is_checks_printed,
                     prgroup.is_sent_to_accounting,
                     prgroup.finalized_date,
                     tcGross.Timecard_Gross_Id as idtimecard_gross
          FROM       #tmp_earningkeys ekey  
			INNER JOIN Capspay.vw_Tc_Timecard_Gross tcGross ON ekey.Tcearningkey_Id = tcGross.Timecard_Gross_Id AND tcGross.Is_Deleted = 0  
			INNER JOIN [CapsPay].Tc_Timecard_Header tched ON tcGross.timecard_header_id = tched.timecard_header_id AND tched.is_deleted = 0  
            INNER JOIN [CapsPay].Pa_Batch batch ON tched.batch_id = batch.batch_id
          INNER JOIN CapsPay.Cl_Project proj ON batch.Project_id = proj.Project_Id
											and batch.is_Deleted = 0
          INNER JOIN CapsPay.Cl_Client clc ON proj.Client_Id = clc.Client_Id
          INNER JOIN CapsPay.Pr_Invoice pri		on batch.Invoice_Id = pri.Invoice_Id
                                   AND pri.Is_Deleted = 0
          INNER JOIN CapsPay.Pr_Invoice_Group prgroup	on pri.Invoice_Group_Id = prgroup.Invoice_Group_Id
                                         AND prgroup.Is_Deleted = 0        
		LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadj	on tched.Timecard_Header_Id = tcadj.Timecard_Header_Id
																and tcadj.Is_Deleted = 0
          INNER JOIN CapsPay.Ps_Pay_Sheet paysht	on tched.Pay_Sheet_Id = paysht.Pay_Sheet_Id
                                     AND paysht.Is_Deleted = 0
          INNER JOIN CapsPay.Pr_Pay_Type payType	on tcGross.Pay_Type_Id = payType.Pay_Type_Id
          INNER JOIN CapsPay.Aa_Eor aeor		on prgroup.Eor_Id = aeor.Eor_Id
          LEFT JOIN  CapsPay.Ax_Union_Local unloc	on tcHed.Union_Local_Id = unloc.Union_Local_Id
          LEFT JOIN  CapsPay.Hg_Contract hg ON Hg.Contract_Id = tched.Contract_Id
		  INNER JOIN CapsPay.Hg_Contract_Type htype		on hg.Contract_Type_Id = htype.Contract_Type_Id
          LEFT JOIN  CapsPay.Ax_Office axo ON Axo.Office_Id = ISNULL(prgroup.Invoice_Office_Id, batch.Invoice_Office_Id)
          LEFT JOIN  CapsPay.Hg_Schedule_Occupation hgo ON hgo.Schedule_Occupation_Id = tcGross.Schedule_Occupation_Id
          LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num clProd ON clProd.Client_Prod_Job_Num_Id = --IIF(isnull(tcGross.Client_Prod_Job_Num_Id, 0) <> 0, tcGross.Client_Prod_Job_Num_Id,
                                                                                              --IIF(isnull(batch.Client_Prod_Job_Num_Id, 0) <> 0,	batch.Client_Prod_Job_Num_Id,
                                                                                              --IIF(isnull(proj.Client_Prod_Job_Num_Id, 0) <> 0, proj.Client_Prod_Job_Num_Id, NULL)))
																							  COALESCE(tcGross.Client_Prod_Job_Num_Id,batch.Client_Prod_Job_Num_Id,proj.Client_Prod_Job_Num_Id)
																								
          LEFT JOIN  CapsPay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                     AND sig.Eor_Id = prgroup.Eor_Id
                                     AND sig.Is_Deleted = 0
          LEFT JOIN  CapsPay.Eo_Eor_Employee eor on paysht.Eor_Employee_Id = eor.Eor_Employee_Id
		  INNER JOIN CapsPay.Eo_Eor_Employee_Master eomast	on eor.Eor_Employee_Master_Id = eomast.Eor_Employee_Master_Id
          LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp loan ON eor.Eor_Loan_Out_Corp_Id = loan.Eor_Loan_Out_Corp_Id
          LEFT JOIN  CapsPay.Em_Project_Employee emproj ON tched.Project_Employee_Id = emproj.Project_Employee_Id
          LEFT JOIN  CapsPay.Em_Employee em ON emproj.Employee_Id = em.Employee_Id
           WHERE ekey.Line_Type = 'C'

--Expense--

          INSERT INTO #stt_earnings_clone1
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
                       invoice_group_finalized_date,
                       idtimecard_gross)

  
          SELECT     NULL as idpay_card_gross,
                     tched.Timecard_Header_Id AS idpay_card,
                     tcadj.is_negative_adjustment,
                     batch.Batch_Id as idbatch,
                     pri.Invoice_Id as idinvoice,
                     batch.batch_type,
                     pri.invoice_num,
                     prgroup.pay_date AS invoice_date,
                     pri.Invoice_Group_Id as idinvoice_group,
                     tched.Timecard_Header_Id AS idtimecard_header,
                     NULL AS idtimecard_day,
                     tcHed.Pay_Sheet_Id as idpay_sheet,
                     paysht.pay_date AS pay_sheet_pay_date,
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
                     100 AS multiplier,
                     expense.expense_rate AS calc_rate,
                     0 AS hourly_scale_rate,
                     expense.expense_quantity AS pay_units,
                     expense.expense_amount as pay_amount,
                     (CASE
                        WHEN payType.is_regular_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          expense.expense_quantity
                        ELSE
                          0
                      END) AS regular_hours,
                     (CASE
                        WHEN payType.is_regular_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          expense.expense_amount
                        ELSE
                          0
                      END) AS regular_earnings,
                     (CASE
                        WHEN payType.is_overtime_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          expense.expense_quantity
                        ELSE
                          0
                      END) AS overtime_hours,
                     (CASE
                        WHEN payType.is_overtime_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          expense.expense_amount
                        ELSE
                          0
                      END) AS overtime_earnings,
                     (CASE
                        WHEN payType.is_vacation = 1 THEN
                          expense.expense_quantity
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
                          expense.expense_quantity
                        ELSE
                          0
                      END) AS holiday_hours,
                     (CASE
                        WHEN payType.is_holiday = 1 THEN
                          expense.expense_amount
                        ELSE
                          0
                      END) AS holiday_earnings,
                     iif(expense.is_fringeable = 1, iif(expense.expense_quantity = 0, 1.0, expense.expense_quantity), 0) AS Pension_Hours,
                     prgroup.pay_date AS invoice_group_pay_date,
                     expense.expense_date AS work_start_date,
                     expense.expense_date AS work_end_date,
                     loc.loc_state AS work_state,
                     occ.Schedule_Occupation_Id AS idscheduleoccupation,
                     hgo.occ_code,
                     hgo.description AS occ_description,
                     expense.Pay_Type_Id AS idpay_type,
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
                     expense.Is_session AS pay_type_is_session,
                     tcHed.Union_Local_Id,
                     unloc.union_id,
                     unloc.description AS union_description,
                     tcHed.Contract_Id AS idcontract,
                     Hg.contract_name,
                     Hg.description AS contract_description,
                     htype.contract_type,
                     tched.Project_Employee_Id AS idproject_employee,
                     tched.Eor_Employee_Id as ideor_employee,
                     eomast.last_name AS eor_employee_last_name,
                     eomast.first_name AS eor_employee_first_name,
                     eomast.middle_initial AS eor_employee_middle_initial,
                     eomast.ssn AS eor_employee_ssn,
                     loan.corp_name AS eor_loan_out_corp_name,
                     loan.fed_id AS eor_loan_out_corp_fed_id,
                     em.am_employee_num AS am_employee_num,
                     Case when eor.Employee_Type_Id <> 2 then 0 else 1 end AS pay_card_is_corp,
                     prgroup.Eor_Id AS ideor,
                     Aeor.corp_code AS eor_corp_code,
                     Aeor.corp_name AS eor_corp_name,
                     prgroup.Office_Id AS idoffice,
                     prgroup.Invoice_Office_Id ASidoffice_invoice,
                     axo.process_center_name AS office_process_center_name,
                     axo.addr_line_1 AS office_addr_line_1,
                     axo.addr_line_2 AS office_addr_line_2,
                     axo.addr_city AS office_addr_city,
                     axo.addr_state AS office_addr_state,
                     axo.addr_zip AS office_addr_zip,
                     axo.addr_country AS office_addr_country,
                     axo.phone AS office_phone,
                     prgroup.Client_Id AS idclient,
                     clc.client_name,
                     ISNULL(proj.Cost_Group_Id, clc.Cost_Group_Id) AS idcost_group,
                     prgroup.Project_Id,
                     proj.proj_name,
                     proj.job_number,
                     clProd.Client_Prod_Job_Num_Id AS idclient_prod_job_num,
                     clProd.prod_job_num AS client_prod_job_num,
                     clProd.description AS client_prod_job_description,
                     sig.Signatory_Id AS idsignatory,
                     sig.signatory_number,
                     sig.signatory_name,
                     payType.is_fringeable,
                     prgroup.is_checks_printed,
                     prgroup.is_sent_to_accounting,
                     prgroup.finalized_date,
                     null as idtimecard_gross
          FROM    #tmp_earningkeys ekey    
			INNER JOIN [Capspay].vw_tc_expense expense ON ekey.Tcearningkey_Id = expense.Timecard_Expense_Id AND expense.Is_Deleted = 0  
			INNER JOIN [CapsPay].Tc_Timecard_Header tched ON expense.timecard_header_id = tched.timecard_header_id AND tched.is_deleted = 0  
            INNER JOIN [CapsPay].Pa_Batch batch ON tched.batch_id = batch.batch_id
                                                AND batch.is_deleted = 0   
          INNER JOIN CapsPay.Cl_Project proj ON batch.Project_id = proj.Project_Id
											and batch.is_Deleted = 0
          INNER JOIN CapsPay.Cl_Client clc ON proj.Client_Id = clc.Client_Id
          INNER JOIN CapsPay.Pr_Invoice pri		on batch.Invoice_Id = pri.Invoice_Id
                                   AND pri.Is_Deleted = 0
          INNER JOIN CapsPay.Pr_Invoice_Group prgroup	on pri.Invoice_Group_Id = prgroup.Invoice_Group_Id
                                         AND prgroup.Is_Deleted = 0         
		LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadj	on tched.Timecard_Header_Id = tcadj.Timecard_Header_Id
																and tcadj.Is_Deleted = 0
          INNER JOIN CapsPay.Ps_Pay_Sheet paysht	on tched.Pay_Sheet_Id = paysht.Pay_Sheet_Id
                                     AND paysht.Is_Deleted = 0         
		INNER JOIN CapsPay.Su_Location loc	on expense.Location_Id = loc.Location_id
          INNER JOIN CapsPay.Pr_Pay_Type payType	on expense.Pay_Type_Id = payType.Pay_Type_Id
          INNER JOIN CapsPay.Aa_Eor aeor		on prgroup.Eor_Id = aeor.Eor_Id
          LEFT JOIN  CapsPay.Ax_Union_Local unloc	on tcHed.Union_Local_Id = unloc.Union_Local_Id
          LEFT JOIN  CapsPay.Hg_Contract hg ON Hg.Contract_Id = tched.Contract_Id
		  INNER JOIN CapsPay.Hg_Contract_Type htype		on hg.Contract_Type_Id = htype.Contract_Type_Id
          LEFT JOIN  CapsPay.Ax_Office axo ON Axo.Office_Id = ISNULL(prgroup.Invoice_Office_Id, batch.Invoice_Office_Id)
          LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num clProd ON clProd.Client_Prod_Job_Num_Id = --IIF(isnull(expense.Client_Prod_Job_Num_Id, 0) <> 0, expense.Client_Prod_Job_Num_Id,
                                                                                              --IIF(isnull(batch.Client_Prod_Job_Num_Id, 0) <> 0, batch.Client_Prod_Job_Num_Id,
                                                                                              --IIF(isnull(proj.Client_Prod_Job_Num_Id, 0) <> 0, proj.Client_Prod_Job_Num_Id, NULL)))
																							 COALESCE(expense.Client_Prod_Job_Num_Id,batch.Client_Prod_Job_Num_Id,proj.Client_Prod_Job_Num_Id)

          LEFT JOIN  CapsPay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                     AND sig.Eor_Id = prgroup.Eor_Id
                                     AND sig.Is_Deleted = 0
          LEFT JOIN  CapsPay.Eo_Eor_Employee eor on paysht.Eor_Employee_Id = eor.Eor_Employee_Id
		  INNER JOIN CapsPay.Eo_Eor_Employee_Master eomast	on eor.Eor_Employee_Master_Id = eomast.Eor_Employee_Master_Id
          LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp loan ON eor.Eor_Loan_Out_Corp_Id = loan.Eor_Loan_Out_Corp_Id
          LEFT JOIN  CapsPay.Em_Project_Employee emproj ON tched.Project_Employee_Id = emproj.Project_Employee_Id
          LEFT JOIN  CapsPay.Em_Employee em ON emproj.Employee_Id = em.Employee_Id
		  LEFT JOIN CapsPay.Em_Occupation occ	on tcHed.Occupation_Id = occ.Occupation_Id
		  LEFT JOIN  CapsPay.Hg_Schedule_Occupation hgo ON hgo.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
          WHERE ekey.Line_Type = 'E'


--Other Pay--
         INSERT INTO #stt_earnings_clone1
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
                       invoice_group_finalized_date,
                       idtimecard_gross)
          SELECT     NULL as idpay_card_gross,
                     tched.Timecard_Header_Id AS idpay_card,
                     tcadj.is_negative_adjustment,
                     batch.Batch_Id as idbatch,
                     pri.Invoice_Id as idinvoice,
                     batch.batch_type,
                     pri.invoice_num,
                     prgroup.pay_date AS invoice_date,
                     pri.Invoice_Group_Id as idinvoice_group,
                     tched.Timecard_Header_Id AS idtimecard_header,
                     NULL AS idtimecard_day,
                     tcHed.Pay_Sheet_Id as idpay_sheet,
                     paysht.pay_date AS pay_sheet_pay_date,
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
                     100 AS multiplier,
                     other.other_pay_rate AS calc_rate,
                     0 AS hourly_scale_rate,
                     other.Other_Pay_Quantity AS pay_units,
                     other.Other_Pay_Total_Gross as pay_amount,
                     (CASE
                        WHEN payType.is_regular_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          other.Other_Pay_Quantity
                        ELSE
                          0
                      END) AS regular_hours,
                     (CASE
                        WHEN payType.is_regular_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          other.Other_Pay_Total_Gross
                        ELSE
                          0
                      END) AS regular_earnings,
                     (CASE
                        WHEN payType.is_overtime_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          other.Other_Pay_Quantity
                        ELSE
                          0
                      END) AS overtime_hours,
                     (CASE
                        WHEN payType.is_overtime_pay = 1
                             AND isnull(payType.is_vacation, 0) <> 1
                             AND isnull(payType.is_holiday, 0) <> 1 THEN
                          other.Other_Pay_Total_Gross
                        ELSE
                          0
                      END) AS overtime_earnings,
                     (CASE
                        WHEN payType.is_vacation = 1 THEN
                          other.Other_Pay_Quantity
                        ELSE
                          0
                      END) AS vacation_hours,
                     (CASE
                        WHEN payType.is_vacation = 1 THEN
                          other.Other_Pay_Total_Gross
                        ELSE
                          0
                      END) AS vacation_earnings,
                     (CASE
                        WHEN payType.is_holiday = 1 THEN
                          other.Other_Pay_Quantity
                        ELSE
                          0
                      END) AS holiday_hours,
                     (CASE
                        WHEN payType.is_holiday = 1 THEN
                          other.Other_Pay_Total_Gross
                        ELSE
                          0
                      END) AS holiday_earnings,
                     iif(other.is_fringeable = 1, iif(other.other_pay_quantity = 0, 1.0, other.other_pay_quantity), 0) AS Pension_Hours,
                     prgroup.pay_date AS invoice_group_pay_date,
                     other.Other_Pay_Date AS work_start_date,
                     other.Other_Pay_Date AS work_end_date,
                     loc.loc_state AS work_state,
                     occ.Schedule_Occupation_Id AS idscheduleoccupation,
                     hgo.occ_code,
                     hgo.description AS occ_description,
                     other.Pay_Type_Id AS idpay_type,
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
                     other.Is_session AS pay_type_is_session,
                     tcHed.Union_Local_Id,
                     unloc.union_id,
                     unloc.description AS union_description,
                     tcHed.Contract_Id AS idcontract,
                     Hg.contract_name,
                     Hg.description AS contract_description,
                     htype.contract_type,
                     tched.Project_Employee_Id AS idproject_employee,
                     tched.Eor_Employee_Id as ideor_employee,
                     eomast.last_name AS eor_employee_last_name,
                     eomast.first_name AS eor_employee_first_name,
                     eomast.middle_initial AS eor_employee_middle_initial,
                     eomast.ssn AS eor_employee_ssn,
                     loan.corp_name AS eor_loan_out_corp_name,
                     loan.fed_id AS eor_loan_out_corp_fed_id,
                     em.am_employee_num AS am_employee_num,
                     Case when eor.Employee_Type_Id <> 2 then 0 else 1 end AS pay_card_is_corp,
                     prgroup.Eor_Id AS ideor,
                     Aeor.corp_code AS eor_corp_code,
                     Aeor.corp_name AS eor_corp_name,
                     prgroup.Office_Id AS idoffice,
                     prgroup.Invoice_Office_Id ASidoffice_invoice,
                     axo.process_center_name AS office_process_center_name,
                     axo.addr_line_1 AS office_addr_line_1,
                     axo.addr_line_2 AS office_addr_line_2,
                     axo.addr_city AS office_addr_city,
                     axo.addr_state AS office_addr_state,
                     axo.addr_zip AS office_addr_zip,
                     axo.addr_country AS office_addr_country,
                     axo.phone AS office_phone,
                     prgroup.Client_Id AS idclient,
                     clc.client_name,
                     ISNULL (proj.Cost_Group_Id, clc.Cost_Group_Id) AS idcost_group,
                     prgroup.Project_Id,
                     proj.proj_name,
                     proj.job_number,
                     clProd.Client_Prod_Job_Num_Id AS idclient_prod_job_num,
                     clProd.prod_job_num AS client_prod_job_num,
                     clProd.description AS client_prod_job_description,
                     sig.Signatory_Id AS idsignatory,
                     sig.signatory_number,
                     sig.signatory_name,
                     payType.is_fringeable,
                     prgroup.is_checks_printed,
                     prgroup.is_sent_to_accounting,
                     prgroup.finalized_date,
                     null as idtimecard_gross
          FROM       #tmp_earningkeys ekey   
			INNER JOIN [Capspay].vw_Tc_Other_Pay other ON ekey.Tcearningkey_Id = other.Timecard_Other_Pay_Id AND other.Is_Deleted = 0  
			INNER JOIN [CapsPay].Tc_Timecard_Header tched ON other.timecard_header_id = tched.timecard_header_id AND tched.is_deleted = 0  
            INNER JOIN [CapsPay].Pa_Batch batch ON tched.batch_id = batch.batch_id
                                                AND batch.is_deleted = 0
          INNER JOIN CapsPay.Cl_Project proj ON batch.Project_id = proj.Project_Id
											and batch.is_Deleted = 0
          INNER JOIN CapsPay.Cl_Client clc ON proj.Client_Id = clc.Client_Id
          INNER JOIN CapsPay.Pr_Invoice pri		on batch.Invoice_Id = pri.Invoice_Id
                                   AND pri.Is_Deleted = 0
          INNER JOIN CapsPay.Pr_Invoice_Group prgroup	on pri.Invoice_Group_Id = prgroup.Invoice_Group_Id
                                         AND prgroup.Is_Deleted = 0
		  LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadj	on tched.Timecard_Header_Id = tcadj.Timecard_Header_Id
																and tcadj.Is_Deleted = 0
          INNER JOIN CapsPay.Ps_Pay_Sheet paysht	on tched.Pay_Sheet_Id = paysht.Pay_Sheet_Id
                                     AND paysht.Is_Deleted = 0
		  INNER JOIN CapsPay.Su_Location loc	on tched.Location_Id = loc.Location_id
          INNER JOIN CapsPay.Pr_Pay_Type payType	on other.Pay_Type_Id = payType.Pay_Type_Id
          INNER JOIN CapsPay.Aa_Eor aeor		on prgroup.Eor_Id = aeor.Eor_Id
          LEFT JOIN  CapsPay.Ax_Union_Local unloc	on tcHed.Union_Local_Id = unloc.Union_Local_Id
          LEFT JOIN  CapsPay.Hg_Contract hg ON Hg.Contract_Id = tched.Contract_Id
		  INNER JOIN CapsPay.Hg_Contract_Type htype		on hg.Contract_Type_Id = htype.Contract_Type_Id
          LEFT JOIN  CapsPay.Ax_Office axo ON Axo.Office_Id = ISNULL(prgroup.Invoice_Office_Id, batch.Invoice_Office_Id)
          LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num clProd ON clProd.Client_Prod_Job_Num_Id = --iif(isnull(tched.Client_Prod_Job_Num_Id, 0) <> 0, tched.Client_Prod_Job_Num_Id,
                                                                                              --iif(isnull(batch.Client_Prod_Job_Num_Id, 0) <> 0, batch.Client_Prod_Job_Num_Id,
                                                                                              --iif(isnull(proj.Client_Prod_Job_Num_Id, 0) <> 0, proj.Client_Prod_Job_Num_Id, NULL)))
																							  COALESCE(tched.Client_Prod_Job_Num_Id,batch.Client_Prod_Job_Num_Id,proj.Client_Prod_Job_Num_Id) 
          LEFT JOIN  CapsPay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                     AND sig.Eor_Id = prgroup.Eor_Id
                                     AND sig.Is_Deleted = 0
          LEFT JOIN  CapsPay.Eo_Eor_Employee eor on paysht.Eor_Employee_Id = eor.Eor_Employee_Id
		  INNER JOIN CapsPay.Eo_Eor_Employee_Master eomast	on eor.Eor_Employee_Master_Id = eomast.Eor_Employee_Master_Id
          LEFT JOIN  CapsPay.Eo_Eor_Loan_Out_Corp loan ON eor.Eor_Loan_Out_Corp_Id = loan.Eor_Loan_Out_Corp_Id
          LEFT JOIN  CapsPay.Em_Project_Employee emproj ON tched.Project_Employee_Id = emproj.Project_Employee_Id
          LEFT JOIN  CapsPay.Em_Employee em ON emproj.Employee_Id = em.Employee_Id
		  LEFT JOIN CapsPay.Em_Occupation occ	on tcHed.Occupation_Id = occ.Occupation_Id
		  LEFT JOIN  CapsPay.Hg_Schedule_Occupation hgo ON occ.Schedule_Occupation_Id = hgo.Schedule_Occupation_Id
          WHERE ekey.Line_Type = 'O'

          IF OBJECT_ID('tempdb..#stt_earnings_clone') IS NOT NULL
            DROP TABLE #stt_earnings_clone

          SELECT    idpay_card_gross,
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
                    isnull(tcga.tk1_val, e.tk1_val) AS tk1_val,
                    isnull(tcga.tk2_val, e.tk2_val) AS tk2_val,
                    isnull(tcga.tk3_val, e.tk3_val) AS tk3_val,
                    isnull(tcga.tk4_val, e.tk4_val) AS tk4_val,
                    isnull(tcga.tk5_val, e.tk5_val) AS tk5_val,
                    isnull(tcga.tk6_val, e.tk6_val) AS tk6_val,
                    isnull(tcga.tk7_val, e.tk7_val) AS tk7_val,
                    isnull(tcga.tk8_val, e.tk8_val) AS tk8_val,
                    isnull(tcga.tk9_val, e.tk9_val) AS tk9_val,
                    isnull(tcga.tk10_val, e.tk10_val) AS tk10_val,
                    pay_multiplier,
                    calc_rate,
                    hourly_scale_rate,
					COALESCE(tcga.split_hours, e.pay_units, 0) AS pay_units,
                    COALESCE(tcga.split_gross, e.pay_amount, 0) AS pay_amount,
                    CASE
                      WHEN pay_type_is_regular_pay = 1 THEN
                        COALESCE(tcga.split_hours, e.pay_units, 0)
                      ELSE
                        0
                    END AS regular_hours,
                    CASE
                      WHEN pay_type_is_regular_pay = 1 THEN
                        COALESCE(tcga.split_gross, e.pay_amount, 0)
                      ELSE
                        0
                    END AS regular_earnings,
                    CASE
                      WHEN pay_type_is_overtime_pay = 1 THEN
                        COALESCE(tcga.split_hours, e.pay_units, 0)
                      ELSE
                        0
                    END AS overtime_hours,
                    CASE
                      WHEN pay_type_is_overtime_pay = 1 THEN
                        COALESCE(tcga.split_gross, e.pay_amount, 0)
                      ELSE
                        0
                    END AS overtime_earnings,
                    CASE
                      WHEN pay_type_is_vacation = 1 THEN
                        COALESCE(tcga.split_hours, e.pay_units, 0)
                      ELSE
                        0
                    END AS vacation_hours,
                    CASE
                      WHEN pay_type_is_vacation = 1 THEN
                        COALESCE(tcga.split_gross, e.pay_amount, 0)
                      ELSE
                        0
                    END AS vacation_earnings,
                    CASE
                      WHEN pay_type_is_holiday = 1 THEN
                        COALESCE(tcga.split_hours, e.pay_units, 0)
                      ELSE
                        0
                    END AS holiday_hours,
                    CASE
                      WHEN pay_type_is_holiday = 1 THEN
                        COALESCE(tcga.split_gross, e.pay_amount, 0)
                      ELSE
                        0
                    END AS holiday_earnings,
                    COALESCE(tcga.split_hours, e.pay_units, 0) AS pension_hours,
                    invoice_group_pay_date,
                    work_start_date,
                    work_end_date,
                    work_state,
                    idscheduleoccupation,
                    occ_code,
                    occ_description,
                    e.idpay_type,
                    e.pay_type,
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
                    e.is_fringeable,
                    is_checks_printed,
                    is_sent_to_accounting,
                    invoice_group_finalized_date,
                    idtimecard_gross
          INTO      #stt_earnings_clone
          FROM      #stt_earnings_clone1 e
          JOIN      CapsPay.Pr_Pay_Type payType ON e.idpay_type = payType.Pay_Type_Id
                                           AND payType.Is_Deleted = 0
          LEFT JOIN CapsPay.tc_timecard_gross_Alloc tcga ON tcga.Timecard_Gross_Id = e.idtimecard_gross
                                                        AND tcga.Is_Deleted = 0;

          --TRUNCATE TABLE #stt_earnings;

          ALTER TABLE #stt_earnings_clone1
            DROP COLUMN idtimecard_gross;

          ALTER TABLE #stt_earnings_clone
            DROP COLUMN idtimecard_gross;

          INSERT INTO #stt_earnings
          SELECT *
          FROM   #stt_earnings_clone;

          IF OBJECT_ID('tempdb..#stt_earnings_clone') IS NOT NULL
            DROP TABLE #stt_earnings_clone;

          IF OBJECT_ID('tempdb..#stt_earnings_clone1') IS NOT NULL
            DROP TABLE #stt_earnings_clone1;
   
----------------------------------------------------------------------------------
---------------------#stt_billings insert -----------------------------------------
	  
	  SET @P_Invoice_Number_From		= ISNULL(@P_Invoice_Number_From,-1)  
   SET @P_Invoice_Number_To			= ISNULL(@P_Invoice_Number_To,@P_Invoice_Number_From)  
   
          DECLARE @Sql NVARCHAR(MAX);
		  DECLARE @Report_name VARCHAR(20);
		   
		  IF OBJECT_ID('tempdb..#tmp_cost_code') IS NOT NULL
	      SET @Report_name = (SELECT * FROM #tmp_cost_code);
         		
		   DROP TABLE IF EXISTS #tmp_billingkeys  
		   CREATE TABLE #tmp_billingkeys  
		   (  
		   Tcbillingkey_Id BIGINT,  
		   Line_Type VARCHAR(10)  
		   )  
  
    
		   --DECLARE @sqltext NVARCHAR(MAX)  
		   --DECLARE @where NVARCHAR(MAX)  
  
		   --1.taxes
		   DECLARE @sqltax NVARCHAR(MAX)
		   SET @sqltax = '' 
     
		   SET @sqltax='  
		   SELECT distinct btax.timecard_billing_tax_id, ''T'' as Line_Type  
		   FROM CapsPay.Pr_Invoice_Group ig  
		   INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0  
		   INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0  
		   INNER JOIN Capspay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0  
		   LEFT JOIN  Capspay.Ax_Office ofc ON ig.Invoice_Office_Id = ofc.office_id  
		   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
		   INNER JOIN Capspay.Tc_Timecard_Billing_Tax btax ON tch.timecard_header_id = btax.timecard_header_id AND btax.is_deleted = 0'  


		   --2.Fees  
		   DECLARE @sqlfee NVARCHAR(MAX)
		   SET @sqlfee = '' 
     
		   SET @sqlfee='  
		   SELECT distinct bfee.timecard_billing_fee_id, ''F'' as Line_Type  
		   FROM CapsPay.Pr_Invoice_Group ig  
		   INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0  
		   INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0  
		   INNER JOIN Capspay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0  
		   LEFT JOIN  Capspay.Ax_Office ofc ON ig.Invoice_Office_Id = ofc.office_id  
		   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
		   INNER JOIN Capspay.Tc_Timecard_Billing_Fee bfee ON tch.timecard_header_id = bfee.timecard_header_id AND bfee.is_deleted = 0' 


		   --3.workers comp  
		   DECLARE @sqlwc NVARCHAR(MAX)
		   SET @sqlwc = ''  
  
		   SET @sqlwc='   
		   SELECT distinct bwc.timecard_billing_workers_comp_id, ''W'' as Line_Type  
		   FROM CapsPay.Pr_Invoice_Group ig  
		   INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0  
		   INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0  
		   INNER JOIN Capspay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0  
		   LEFT JOIN  Capspay.Ax_Office ofc ON ig.Invoice_Office_Id = ofc.office_id  
		   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
		   INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp bwc ON tch.timecard_header_id = bwc.timecard_header_id AND bwc.is_deleted = 0'  
  

		   --4.Deductions  
		   DECLARE @sqlded NVARCHAR(MAX)
		   SET @sqlded = '' 
  
		   SET @sqlded=' 
		   SELECT distinct bded.Timecard_Billing_Deduction_Id, ''D'' as Line_Type  
		   FROM CapsPay.Pr_Invoice_Group ig  
		   INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0  
		   INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0  
		   INNER JOIN Capspay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0  
		   LEFT JOIN  Capspay.Ax_Office ofc ON ig.Invoice_Office_Id = ofc.office_id  
		   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND  pb.batch_id = tch.batch_id AND tch.Is_Deleted=0  
		   INNER JOIN Capspay.Tc_Timecard_Billing_Deduction bded ON tch.timecard_header_id = bded.timecard_header_id AND bded.is_deleted = 0'  
		   
   --6.where clause
		   SET @where = ''

		   SET @where=  
		   '  
		   WHERE ig.Is_deleted = 0
					 AND ('+CONVERT(VARCHAR,@P_Invoice_Number_From)+'  =-1  
						   OR (inv.invoice_num >= '+CONVERT(VARCHAR,@P_Invoice_Number_From)+'  
							   AND inv.invoice_num <= '+CONVERT(VARCHAR,@P_Invoice_Number_To)+'))'
							   
	--7. insert into #tmp_earningkeys          
		  SET @sqltext = ''  
	    
		  SET @sqltext = 'INSERT INTO #tmp_billingkeys'  
		  +@sqltax +@where +  
		  'UNION ALL'  
		  +@sqlfee  +@where + 
		  'UNION ALL'  
		  +@sqlwc  +@where +
		  'UNION ALL'  
		  +@sqlded  +@where  
  
  
		  EXEC sp_executesql @sqltext 
                                          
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
	   SELECT    tax.Timecard_Billing_Tax_Id AS idtimecard_billing,
                 tcHed.Timecard_Header_Id AS idtimecard_header,
                 paysht.Pay_Sheet_Id AS idpay_sheet,
                 paysht.pay_date AS pay_sheet_pay_date,
                 prgroup.Invoice_Group_Id AS idinvoice_group,
                 tcHed.Timecard_Header_Id as idpay_card,
                 batch.Batch_Id as idbatch,
                 pri.Invoice_Id AS idinvoice,
                 pri.invoice_num,
                 prgroup.pay_date AS invoice_date,
                 LTRIM(RTRIM(tax.tk1_val)) AS TK1_val,
                 LTRIM(RTRIM(tax.tk2_val)) AS tk2_val,
                 LTRIM(RTRIM(tax.tk3_val)) AS tk3_val,
                 LTRIM(RTRIM(tax.tk4_val)) AS tk4_val,
                 LTRIM(RTRIM(tax.tk5_val)) AS tk5_val,
                 LTRIM(RTRIM(tax.tk6_val)) AS tk6_val,
                 LTRIM(RTRIM(tax.tk7_val)) AS tk7_val,
                 LTRIM(RTRIM(tax.tk8_val)) AS tk8_val,
                 LTRIM(RTRIM(tax.tk9_val)) AS tk9_val,
                 LTRIM(RTRIM(tax.tk10_val)) AS tk10_val,
				LTRIM(RTRIM(tax.tk1_val_fringe)) AS tk1_val_fringe,
                 occ.occ_code,
                 occ.description AS occ_description,
                 NULL AS idfee_type,
                 NULL AS fee_type,
                 NULL AS fee_description,
                 NULL AS idoverhead_type,
                 CASE
                   WHEN taxType.mastertax_code LIKE '%WA II%' THEN
                     NULL
                   ELSE
                     tax.Tax_Type_Id
                 END AS idTax_type,
                 taxType.Tax_Type,
                 CASE
                   WHEN taxType.mastertax_code LIKE '%WA II%' THEN
                     'WC'
                   ELSE
                     taxType.overhead_type
                 END AS tax_type_overhead_type,
                 taxType.mastertax_code AS tax_type_mastertax_code,
                 taxType.description AS tax_type_description,
                 taxType.state AS tax_type_state,
                 taxType.is_employer AS tax_type_is_employer,
                 taxType.is_fed AS tax_type_is_fed,
                 taxType.is_state AS tax_type_is_state,
                 taxType.is_local AS tax_type_is_local,
                 NULL AS idwc_code,
                 NULL AS iddeduction_type,
                 NULL AS deduction_type,
                 NULL AS deduction_type_description,
                 ISNULL(tax.work_date, batch.work_start_date) AS work_date,
                 tax.work_state AS work_state,
                 CASE	
					WHEN taxType.Mastertax_Code like '%WA II%' THEN
						'W'
					ELSE	
						'T' 
					END
				 AS line_type,
                 tax.description AS billing_description,
                 tax.amount AS amount,
                 0 AS fee_amount,
                 CASE	
					WHEN tax.Tax_Type_Id IS NOT NULL
						and isnull(taxType.Mastertax_Code,'') NOT LIKE '%WA II%' THEN
							isnull(tax.amount,0)
						ELSE	
							0
				 END as tax_amount,
                 0 AS wc_amount,
                 0 AS deduction_amount,
                 (CASE
                    WHEN tax.Tax_Type_Id IS NOT NULL
                         AND taxType.is_employer = 1
                         AND taxType.tax_type LIKE '%FICA%' THEN
                      isnull(tax.amount, 0)
                    ELSE
                      0
                  END) AS er_fica,
                 (CASE
                    WHEN tax.Tax_Type_Id IS NOT NULL
                         AND taxType.is_employer = 1
                         AND taxType.tax_type LIKE '%MEDI%' THEN
                      isnull(tax.amount, 0)
                    ELSE
                      0
                  END) AS er_medicare,
                 (CASE
                    WHEN tax.Tax_Type_Id IS NOT NULL
                         AND isnull(taxType.is_employer, 0) <> 1
                         AND taxType.tax_type LIKE '%FICA%' THEN
                      isnull(tax.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN tax.Tax_Type_Id IS NOT NULL
                         AND isnull(taxType.is_employer, 0) <> 1
                         AND taxType.tax_type LIKE '%MEDI%' THEN
                      isnull(tax.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica1,
                 (CASE
                    WHEN tax.Tax_Type_Id IS NOT NULL
                         AND taxType.is_employer = 1
                         AND taxType.tax_type LIKE '%FUTA%' THEN
                      isnull(tax.amount, 0)
                    ELSE
                      0
                  END) AS er_futa,
                 (CASE
                    WHEN tax.Tax_Type_Id IS NOT NULL
                         AND taxType.is_employer = 1
                         AND taxType.tax_type LIKE '%SUTA%' THEN
                      isnull(tax.amount, 0)
                    ELSE
                      0
                  END) AS er_suta,
                 (CASE
                    WHEN tax.Tax_Type_Id IS NOT NULL
                         AND isnull(taxType.is_employer, 0) <> 1
                         AND taxType.tax_type LIKE '%FUTA%' THEN
                      isnull(tax.amount, 0)
                    ELSE
                      0
                  END) AS ee_futa,
                 (CASE
                    WHEN tax.Tax_Type_Id IS NOT NULL
                         AND isnull(taxType.is_employer, 0) <> 1
                         AND taxType.tax_type LIKE '%SUTA%' THEN
                      isnull(tax.amount, 0)
                    ELSE
                      0
                  END) AS ee_suta,
                 unloc.Union_Local_Id AS idUnionLocal,
                 unloc.union_id,
                 unloc.description AS union_description,
                 hgc.Contract_Id AS idcontract,
                 hgc.contract_name,
                 hgc.description AS contract_description,
                 htype.contract_type,
                 paysht.Project_Employee_Id AS idproject_employee,
                 paysht.Eor_Employee_Id AS ideor_employee,
                 Case when eor.Employee_Type_Id <> 2 then 0 else 1 end AS pay_card_is_corp,
                 eomast.last_name AS eor_employee_last_name,
                 eomast.first_name AS eor_employee_first_name,
                 eomast.middle_initial AS eor_employee_middle_initial,
                 eomast.ssn AS eor_employee_ssn,
                 corp.corp_name AS eor_loan_out_corp_name,
                 corp.fed_id AS eor_loan_out_corp_fed_id,
                 em.am_employee_num AS am_employee_num,
                 prgroup.Eor_Id AS ideor,
                 Aeor.corp_code AS eor_corp_code,
                 Aeor.corp_name AS eor_corp_name,
                 prgroup.Office_Id,
                 axo.process_center_name,
                 axo.process_center_name AS office_process_center_name,
                 axo.addr_line_1 AS office_addr_line_1,
                 axo.addr_line_2 AS office_addr_line_2,
                 axo.addr_city AS office_addr_city,
                 axo.addr_state AS office_addr_state,
                 axo.addr_zip AS office_addr_zip,
                 axo.addr_country AS office_addr_country,
                 axo.phone AS office_phone,
                 prgroup.Client_Id AS idclient,
                 Clc.client_name,
                 prgroup.Project_Id,
                 proj.proj_name,
                 proj.job_number,
                 tax.Client_Prod_Job_Num_Id as idclient_prod_job_num,
                 prgroup.is_checks_printed,
                 prgroup.is_sent_to_accounting 
      FROM       #tmp_billingkeys bkey 
	  INNER JOIN  CapsPay.Tc_Timecard_Billing_Tax tax ON bkey.Tcbillingkey_Id = tax.Timecard_Billing_Tax_Id AND tax.is_deleted = 0 
	  INNER JOIN CapsPay.Tc_Timecard_Header tcHed ON tcHed.timecard_header_id = tax.timecard_header_id AND tcHed.is_deleted = 0  
	  INNER JOIN CapsPay.Ps_Pay_Sheet ps ON tcHed.pay_sheet_id = ps.pay_sheet_id AND ps.is_deleted = 0  
	  INNER JOIN CapsPay.Pa_Batch batch ON batch.batch_id = tcHed.batch_id AND batch.is_deleted = 0 
      INNER JOIN CapsPay.Cl_Project proj	 on batch.Project_Id = proj.Project_Id		
											and batch.Is_Deleted = 0
											and proj.Is_Deleted = 0
      INNER JOIN CapsPay.Cl_Client clc		on proj.Client_Id = clc.Client_Id
											and clc.Is_Deleted = 0
      INNER JOIN CapsPay.Pr_Invoice pri		on batch.Invoice_Id = pri.Invoice_Id
											and pri.Is_Deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group prgroup	on pri.Invoice_Group_Id = prgroup.Invoice_Group_Id
													and prgroup.is_Deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet paysht		on tched.Pay_Sheet_Id = paysht.Pay_Sheet_Id
													and paysht.Is_Deleted = 0
      INNER JOIN CapsPay.Aa_Eor aeor ON prgroup.Eor_Id = aeor.Eor_Id
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation occ	on tax.Schedule_Occupation_id = occ.Schedule_Occupation_id
      LEFT JOIN  CapsPay.Hg_schedule hg ON Hg.Schedule_Id = occ.Schedule_Id
      LEFT JOIN  CapsPay.Hg_union_contract cont ON cont.Union_Contract_Id = hg.Union_Contract_Id
      LEFT JOIN  CapsPay.Ax_Union_Local unloc ON unloc.Union_Local_Id = cont.Union_Local_Id
      LEFT JOIN  CapsPay.Pr_Tax_Type taxType ON taxType.Tax_Type_Id = tax.Tax_Type_Id
      LEFT JOIN  CapsPay.Hg_contract hgc ON hgc.Contract_Id = cont.Contract_Id
      LEFT JOIN  CapsPay.Ax_Office axo ON prgroup.Office_Id = axo.Office_Id
      LEFT JOIN  CapsPay.Eo_Eor_Employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
	  INNER JOIN CapsPay.Eo_Eor_Employee_Master eomast	on eor.Eor_Employee_Master_Id = eomast.Eor_Employee_Master_Id
      LEFT JOIN  CapsPay.Eo_eor_loan_out_corp corp ON Paysht.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id
      LEFT JOIN  CapsPay.Em_Project_Employee emproj ON paysht.Project_Employee_Id = emproj.Project_Employee_Id
	  LEFT JOIN  CapsPay.Hg_Contract_Type htype			on hgc.Contract_Type_Id = htype.Contract_Type_Id
      LEFT JOIN  CapsPay.Em_Employee em ON em.Employee_Id = emproj.Employee_Id
      WHERE bkey.Line_Type = 'T'
--
--FEES
--
   UNION ALL
    
      SELECT     fee.Timecard_Billing_Fee_Id AS idtimecard_billing,
                 tcHed.Timecard_Header_Id AS idtimecard_header,
                 paysht.Pay_Sheet_Id AS idpay_sheet,
                 paysht.pay_date AS pay_sheet_pay_date,
                 prgroup.Invoice_Group_Id AS idinvoice_group,
                 tcHed.Timecard_Header_Id as idpay_card,
                 batch.Batch_Id as idbatch,
                 pri.Invoice_Id AS idinvoice,
                 pri.invoice_num,
                 prgroup.pay_date AS invoice_date,
                 LTRIM(RTRIM(fee.tk1_val)) AS TK1_val,
                 LTRIM(RTRIM(fee.tk2_val)) AS tk2_val,
                 LTRIM(RTRIM(fee.tk3_val)) AS tk3_val,
                 LTRIM(RTRIM(fee.tk4_val)) AS tk4_val,
                 LTRIM(RTRIM(fee.tk5_val)) AS tk5_val,
                 LTRIM(RTRIM(fee.tk6_val)) AS tk6_val,
                 LTRIM(RTRIM(fee.tk7_val)) AS tk7_val,
                 LTRIM(RTRIM(fee.tk8_val)) AS tk8_val,
                 LTRIM(RTRIM(fee.tk9_val)) AS tk9_val,
                 LTRIM(RTRIM(fee.tk10_val)) AS tk10_val,
				 LTRIM(RTRIM(fee.tk1_val_fringe)) AS tk1_val_fringe,
                 occ.occ_code,
                 occ.description AS occ_description,
                 fee.Fee_Type_Id AS idfee_type,
                 feeType.Fee_Type AS fee_type,
                 feeType.Description AS fee_description,
                 feeType.overhead_type_id AS idoverhead_type,
                 0 AS idTax_type,
                 NULL as Tax_Type,
                 NULL AS tax_type_overhead_type,
                 NULL AS tax_type_mastertax_code,
                 NULL AS tax_type_description,
                 NULL AS tax_type_state,
                 0 AS tax_type_is_employer,
                 0 AS tax_type_is_fed,
                 0 AS tax_type_is_state,
                 0 AS tax_type_is_local,
                 NULL AS idwc_code,
                 NULL AS iddeduction_type,
                 NULL AS deduction_type,
                 NULL AS deduction_type_description,
                 ISNULL(fee.work_date, batch.work_start_date) AS work_date,
                 fee.work_state AS work_state,
                 'F' AS line_type,
                 fee.description AS billing_description,
                 fee.amount AS amount,
                 CASE
					WHEN fee.Fee_Type_Id IS NOT NULL THEN
						isnull(fee.Amount,0)
					ELSE
						0
					END AS fee_amount,
                 0 AS tax_amount,
                 0 AS wc_amount,
                 0 AS deduction_amount,
                 0 AS er_fica,
                 0 AS er_medicare,
                 0 AS ee_fica,
                 0 AS ee_fica1,
                 0 AS er_futa,
                 0 AS er_suta,
                 0 AS ee_futa,
                 0 AS ee_suta,
                 unloc.Union_Local_Id AS idUnionLocal,
                 unloc.union_id,
                 unloc.description AS union_description,
                 hgc.Contract_Id AS idcontract,
                 hgc.contract_name,
                 hgc.description AS contract_description,
                 htype.contract_type,
                 paysht.Project_Employee_Id AS idproject_employee,
                 paysht.Eor_Employee_Id AS ideor_employee,
                 Case when eor.Employee_Type_Id <> 2 then 0 else 1 end AS pay_card_is_corp,
                 eomast.last_name AS eor_employee_last_name,
                 eomast.first_name AS eor_employee_first_name,
                 eomast.middle_initial AS eor_employee_middle_initial,
                 eomast.ssn AS eor_employee_ssn,
                 corp.corp_name AS eor_loan_out_corp_name,
                 corp.fed_id AS eor_loan_out_corp_fed_id,
                 em.am_employee_num AS am_employee_num,
                 prgroup.Eor_Id AS ideor,
                 Aeor.corp_code AS eor_corp_code,
                 Aeor.corp_name AS eor_corp_name,
                 prgroup.Office_Id,
                 axo.process_center_name,
                 axo.process_center_name AS office_process_center_name,
                 axo.addr_line_1 AS office_addr_line_1,
                 axo.addr_line_2 AS office_addr_line_2,
                 axo.addr_city AS office_addr_city,
                 axo.addr_state AS office_addr_state,
                 axo.addr_zip AS office_addr_zip,
                 axo.addr_country AS office_addr_country,
                 axo.phone AS office_phone,
                 prgroup.Client_Id AS idclient,
                 Clc.client_name,
                 prgroup.Project_Id,
                 proj.proj_name,
                 proj.job_number,
                 fee.Client_Prod_Job_Num_Id as idclient_prod_job_num,
                 prgroup.is_checks_printed,
                 prgroup.is_sent_to_accounting 
      FROM       #tmp_billingkeys bkey 
	  INNER JOIN  CapsPay.Tc_Timecard_Billing_Fee fee ON bkey.Tcbillingkey_Id = fee.Timecard_Billing_Fee_Id AND fee.is_deleted = 0 
	  INNER JOIN CapsPay.Tc_Timecard_Header tcHed ON tcHed.timecard_header_id = fee.timecard_header_id AND tcHed.is_deleted = 0  
	  INNER JOIN CapsPay.Ps_Pay_Sheet paysht ON tcHed.pay_sheet_id = paysht.pay_sheet_id AND paysht.is_deleted = 0  
	  INNER JOIN CapsPay.Pa_Batch batch ON batch.batch_id = tcHed.batch_id AND batch.is_deleted = 0
      INNER JOIN CapsPay.Cl_Project proj	 on batch.Project_Id = proj.Project_Id		
											and batch.Is_Deleted = 0
											and proj.Is_Deleted = 0
      INNER JOIN CapsPay.Cl_Client clc		on proj.Client_Id = clc.Client_Id
											and clc.Is_Deleted = 0
      INNER JOIN CapsPay.Pr_Invoice pri		on batch.Invoice_Id = pri.Invoice_Id
											and pri.Is_Deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group prgroup	on pri.Invoice_Group_Id = prgroup.Invoice_Group_Id
													and prgroup.is_Deleted = 0
      INNER JOIN CapsPay.Aa_Eor aeor ON prgroup.Eor_Id = aeor.Eor_Id
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation occ	on fee.Schedule_Occupation_id = occ.Schedule_Occupation_id
      LEFT JOIN  CapsPay.Hg_schedule hg ON Hg.Schedule_Id = occ.Schedule_Id
      LEFT JOIN  CapsPay.Hg_union_contract cont ON cont.Union_Contract_Id = hg.Union_Contract_Id
      LEFT JOIN  CapsPay.Ax_Union_Local unloc ON unloc.Union_Local_Id = cont.Union_Local_Id
      LEFT JOIN  CapsPay.Cf_Fee_Type feeType	on fee.Fee_Type_Id = feeType.Fee_Type_Id
      LEFT JOIN  CapsPay.Hg_contract hgc ON hgc.Contract_Id = cont.Contract_Id
      LEFT JOIN  CapsPay.Ax_Office axo ON prgroup.Office_Id = axo.Office_Id
      LEFT JOIN  CapsPay.Eo_Eor_Employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
	  INNER JOIN CapsPay.Eo_Eor_Employee_Master eomast	on eor.Eor_Employee_Master_Id = eomast.Eor_Employee_Master_Id
      LEFT JOIN  CapsPay.Eo_eor_loan_out_corp corp ON Paysht.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id
      LEFT JOIN  CapsPay.Em_Project_Employee emproj ON paysht.Project_Employee_Id = emproj.Project_Employee_Id
	  LEFT JOIN  CapsPay.Hg_Contract_Type htype			on hgc.Contract_Type_Id = htype.Contract_Type_Id
      LEFT JOIN  CapsPay.Em_Employee em ON em.Employee_Id = emproj.Employee_Id
      WHERE bkey.Line_Type = 'F' 
----
----Workers Comp
----
  UNION ALL
      
      SELECT     comp.Timecard_Billing_Workers_Comp_Id AS idtimecard_billing,
                 tcHed.Timecard_Header_Id AS idtimecard_header,
                 paysht.Pay_Sheet_Id AS idpay_sheet,
                 paysht.pay_date AS pay_sheet_pay_date,
                 prgroup.Invoice_Group_Id AS idinvoice_group,
                 tcHed.Timecard_Header_Id as idpay_card,
                 batch.Batch_Id as idbatch,
                 pri.Invoice_Id AS idinvoice,
                 pri.invoice_num,
                 prgroup.pay_date AS invoice_date,
                 LTRIM(RTRIM(comp.tk1_val)) AS TK1_val,
                 LTRIM(RTRIM(comp.tk2_val)) AS tk2_val,
                 LTRIM(RTRIM(comp.tk3_val)) AS tk3_val,
                 LTRIM(RTRIM(comp.tk4_val)) AS tk4_val,
                 LTRIM(RTRIM(comp.tk5_val)) AS tk5_val,
                 LTRIM(RTRIM(comp.tk6_val)) AS tk6_val,
                 LTRIM(RTRIM(comp.tk7_val)) AS tk7_val,
                 LTRIM(RTRIM(comp.tk8_val)) AS tk8_val,
                 LTRIM(RTRIM(comp.tk9_val)) AS tk9_val,
                 LTRIM(RTRIM(comp.tk10_val)) AS tk10_val,
				 LTRIM(RTRIM(comp.tk1_val_fringe)) AS tk1_val_fringe,
                 occ.occ_code,
                 occ.description AS occ_description,
                 NULL AS idfee_type,
                 NULL AS fee_type,
                 NULL AS fee_description,
                 NULL AS idoverhead_type,
                 NULL AS idTax_type,
                 NULL as Tax_Type,
                 NULL AS tax_type_overhead_type,
                 NULL AS tax_type_mastertax_code,
                 NULL AS tax_type_description,
                 NULL AS tax_type_state,
                 0 AS tax_type_is_employer,
                 0 AS tax_type_is_fed,
                 0 AS tax_type_is_state,
                 0 AS tax_type_is_local,
                 comp.Wc_Code_Id AS idwc_code,
                 NULL AS iddeduction_type,
                 NULL AS deduction_type,
                 NULL AS deduction_type_description,
                 ISNULL(comp.work_date, batch.work_start_date) AS work_date,
                 comp.work_state AS work_state,
                 'W' AS line_type,
                 comp.description AS billing_description,
                 comp.amount AS amount,
                 0 AS fee_amount,
                 0 AS tax_amount,
                 comp.amount AS wc_amount,
                 0 AS deduction_amount,
                 0 AS er_fica,
                 0 AS er_medicare,
                 0 AS ee_fica,
                 0 AS ee_fica1,
                 0 AS er_futa,
                 0 AS er_suta,
                 0 AS ee_futa,
                 0 AS ee_suta,
                 unloc.Union_Local_Id AS idUnionLocal,
                 unloc.union_id,
                 unloc.description AS union_description,
                 hgc.Contract_Id AS idcontract,
                 hgc.contract_name,
                 hgc.description AS contract_description,
                 htype.contract_type,
                 paysht.Project_Employee_Id AS idproject_employee,
                 paysht.Eor_Employee_Id AS ideor_employee,
                 Case when eor.Employee_Type_Id <> 2 then 0 else 1 end AS pay_card_is_corp,
                 eomast.last_name AS eor_employee_last_name,
                 eomast.first_name AS eor_employee_first_name,
                 eomast.middle_initial AS eor_employee_middle_initial,
                 eomast.ssn AS eor_employee_ssn,
                 corp.corp_name AS eor_loan_out_corp_name,
                 corp.fed_id AS eor_loan_out_corp_fed_id,
                 em.am_employee_num AS am_employee_num,
                 prgroup.Eor_Id AS ideor,
                 Aeor.corp_code AS eor_corp_code,
                 Aeor.corp_name AS eor_corp_name,
                 prgroup.Office_Id,
                 axo.process_center_name,
                 axo.process_center_name AS office_process_center_name,
                 axo.addr_line_1 AS office_addr_line_1,
                 axo.addr_line_2 AS office_addr_line_2,
                 axo.addr_city AS office_addr_city,
                 axo.addr_state AS office_addr_state,
                 axo.addr_zip AS office_addr_zip,
                 axo.addr_country AS office_addr_country,
                 axo.phone AS office_phone,
                 prgroup.Client_Id AS idclient,
                 clc.client_name,
                 prgroup.Project_Id,
                 proj.proj_name,
                 proj.job_number,
                 comp.Client_Prod_Job_Num_Id as idclient_prod_job_num,
                 prgroup.is_checks_printed,
                 prgroup.is_sent_to_accounting 
      FROM       #tmp_billingkeys bkey 
	  INNER JOIN  CapsPay.Tc_Timecard_Billing_Workers_Comp comp ON bkey.Tcbillingkey_Id = comp.Timecard_Billing_Workers_Comp_Id AND comp.is_deleted = 0 
	  INNER JOIN CapsPay.Tc_Timecard_Header tcHed ON tcHed.timecard_header_id = comp.timecard_header_id AND tcHed.is_deleted = 0  
	  INNER JOIN CapsPay.Ps_Pay_Sheet paysht ON tcHed.pay_sheet_id = paysht.pay_sheet_id AND paysht.is_deleted = 0  
	  INNER JOIN CapsPay.Pa_Batch batch ON batch.batch_id = tcHed.batch_id AND batch.is_deleted = 0 
      INNER JOIN CapsPay.Cl_Project proj	 on batch.Project_Id = proj.Project_Id		
											and batch.Is_Deleted = 0
											and proj.Is_Deleted = 0
      INNER JOIN CapsPay.Cl_Client clc		on proj.Client_Id = clc.Client_Id
											and clc.Is_Deleted = 0
      INNER JOIN CapsPay.Pr_Invoice pri		on batch.Invoice_Id = pri.Invoice_Id
											and pri.Is_Deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group prgroup	on pri.Invoice_Group_Id = prgroup.Invoice_Group_Id
													and prgroup.is_Deleted = 0
      INNER JOIN CapsPay.Aa_Eor aeor ON prgroup.Eor_Id = aeor.Eor_Id
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation occ	on comp.Schedule_Occupation_id = occ.Schedule_Occupation_id
      LEFT JOIN  CapsPay.Hg_schedule hg ON Hg.Schedule_Id = occ.Schedule_Id
      LEFT JOIN  CapsPay.Hg_union_contract cont ON cont.Union_Contract_Id = hg.Union_Contract_Id
      LEFT JOIN  CapsPay.Ax_Union_Local unloc ON unloc.Union_Local_Id = cont.Union_Local_Id
      LEFT JOIN  CapsPay.Hg_contract hgc ON hgc.Contract_Id = cont.Contract_Id
      LEFT JOIN  CapsPay.Ax_Office axo ON prgroup.Office_Id = axo.Office_Id
      LEFT JOIN  CapsPay.Eo_Eor_Employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
	  INNER JOIN CapsPay.Eo_Eor_Employee_Master eomast	on eor.Eor_Employee_Master_Id = eomast.Eor_Employee_Master_Id
      LEFT JOIN  CapsPay.Eo_eor_loan_out_corp corp ON Paysht.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id
      LEFT JOIN  CapsPay.Em_Project_Employee emproj ON paysht.Project_Employee_Id = emproj.Project_Employee_Id
	  LEFT JOIN  CapsPay.Hg_Contract_Type htype			on hgc.Contract_Type_Id = htype.Contract_Type_Id
      LEFT JOIN  CapsPay.Em_Employee em ON em.Employee_Id = emproj.Employee_Id
      WHERE bkey.Line_Type = 'W'  
----
----Billing Deductions
	 UNION ALL
     
      SELECT     ded.Timecard_Billing_Deduction_Id AS idtimecard_billing,
                 tcHed.Timecard_Header_Id AS idtimecard_header,
                 paysht.Pay_Sheet_Id AS idpay_sheet,
                 paysht.pay_date AS pay_sheet_pay_date,
                 prgroup.Invoice_Group_Id AS idinvoice_group,
                 tcHed.Timecard_Header_Id as idpay_card,
                 batch.Batch_Id as idbatch,
                 pri.Invoice_Id AS idinvoice,
                 pri.invoice_num,
                 prgroup.pay_date AS invoice_date,
                 LTRIM(RTRIM(ded.tk1_val)) AS TK1_val,
                 LTRIM(RTRIM(ded.tk2_val)) AS tk2_val,
                 LTRIM(RTRIM(ded.tk3_val)) AS tk3_val,
                 LTRIM(RTRIM(ded.tk4_val)) AS tk4_val,
                 LTRIM(RTRIM(ded.tk5_val)) AS tk5_val,
                 LTRIM(RTRIM(ded.tk6_val)) AS tk6_val,
                 LTRIM(RTRIM(ded.tk7_val)) AS tk7_val,
                 LTRIM(RTRIM(ded.tk8_val)) AS tk8_val,
                 LTRIM(RTRIM(ded.tk9_val)) AS tk9_val,
                 LTRIM(RTRIM(ded.tk10_val)) AS tk10_val,
				 LTRIM(RTRIM(ded.tk1_val_fringe)) AS tk1_val_fringe,
                 occ.occ_code,
                 occ.description AS occ_description,
                 NULL AS idfee_type,
                 '' AS fee_type,
                 '' AS fee_description,
                 NULL AS idoverhead_type,
                 null AS idTax_type,
                 NULL as Tax_Type,
                 NULL AS tax_type_overhead_type,
                 NULL AS tax_type_mastertax_code,
                 NULL AS tax_type_description,
                 NULL AS tax_type_state,
                 0 AS tax_type_is_employer,
                 0 AS tax_type_is_fed,
                 0 AS tax_type_is_state,
                 0 AS tax_type_is_local,
                 NULL AS idwc_code,
                 ded.Deduction_Type_Id AS iddeduction_type,
                 dedType.Deduction_Type AS deduction_type,
                 dedType.Description AS deduction_type_description,
                 ISNULL(ded.work_date, batch.work_start_date) AS work_date,
                 ded.work_state AS work_state,
                 'D' AS line_type,
                 ded.description AS billing_description,
                 ded.amount AS amount,
                 0 AS fee_amount,
                 0 AS tax_amount,
                 0 AS wc_amount,
                 ISNULL(ded.amount,0) AS deduction_amount,
                 0 AS er_fica,
                 0 AS er_medicare,
                 0 AS ee_fica,
                 0 AS ee_fica1,
                 0 AS er_futa,
                 0 AS er_suta,
                 0 AS ee_futa,
                 0 AS ee_suta,
                 unloc.Union_Local_Id AS idUnionLocal,
                 unloc.union_id,
                 unloc.description AS union_description,
                 hgc.Contract_Id AS idcontract,
                 hgc.contract_name,
                 hgc.description AS contract_description,
                 htype.contract_type,
                 paysht.Project_Employee_Id AS idproject_employee,
                 paysht.Eor_Employee_Id AS ideor_employee,
                 Case when eor.Employee_Type_Id <> 2 then 0 else 1 end AS pay_card_is_corp,
                 eomast.last_name AS eor_employee_last_name,
                 eomast.first_name AS eor_employee_first_name,
                 eomast.middle_initial AS eor_employee_middle_initial,
                 eomast.ssn AS eor_employee_ssn,
                 corp.corp_name AS eor_loan_out_corp_name,
                 corp.fed_id AS eor_loan_out_corp_fed_id,
                 em.am_employee_num AS am_employee_num,
                 prgroup.Eor_Id AS ideor,
                 Aeor.corp_code AS eor_corp_code,
                 Aeor.corp_name AS eor_corp_name,
                 prgroup.Office_Id,
                 axo.process_center_name,
                 axo.process_center_name AS office_process_center_name,
                 axo.addr_line_1 AS office_addr_line_1,
                 axo.addr_line_2 AS office_addr_line_2,
                 axo.addr_city AS office_addr_city,
                 axo.addr_state AS office_addr_state,
                 axo.addr_zip AS office_addr_zip,
                 axo.addr_country AS office_addr_country,
                 axo.phone AS office_phone,
                 prgroup.Client_Id AS idclient,
                 clc.client_name,
                 prgroup.Project_Id,
                 proj.proj_name,
                 proj.job_number,
                 ded.Client_Prod_Job_Num_Id as idclient_prod_job_num,
                 prgroup.is_checks_printed,
                 prgroup.is_sent_to_accounting 
      FROM       #tmp_billingkeys bkey 
	  INNER JOIN  CapsPay.Tc_Timecard_Billing_Deduction ded ON bkey.Tcbillingkey_Id = ded.Timecard_Billing_Deduction_Id AND ded.is_deleted = 0 
	  INNER JOIN CapsPay.Tc_Timecard_Header tcHed ON tcHed.timecard_header_id = ded.timecard_header_id AND tcHed.is_deleted = 0  
	  INNER JOIN CapsPay.Ps_Pay_Sheet paysht ON tcHed.pay_sheet_id = paysht.pay_sheet_id AND paysht.is_deleted = 0  
	  INNER JOIN CapsPay.Pa_Batch batch ON batch.batch_id = tcHed.batch_id AND batch.is_deleted = 0	  
      INNER JOIN CapsPay.Cl_Project proj	 on batch.Project_Id = proj.Project_Id		
											and batch.Is_Deleted = 0
											and proj.Is_Deleted = 0
      INNER JOIN CapsPay.Cl_Client clc		on proj.Client_Id = clc.Client_Id
											and clc.Is_Deleted = 0
      INNER JOIN CapsPay.Pr_Invoice pri		on batch.Invoice_Id = pri.Invoice_Id
											and pri.Is_Deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group prgroup	on pri.Invoice_Group_Id = prgroup.Invoice_Group_Id
													and prgroup.is_Deleted = 0
	  INNER JOIN CapsPay.Pr_Deduction_Type dedType		on ded.Deduction_Type_Id = dedType.Deduction_type_Id
      INNER JOIN CapsPay.Aa_Eor aeor ON prgroup.Eor_Id = aeor.Eor_Id
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation occ	on ded.Schedule_Occupation_id = occ.Schedule_Occupation_id
      LEFT JOIN  CapsPay.Hg_schedule hg ON Hg.Schedule_Id = occ.Schedule_Id
      LEFT JOIN  CapsPay.Hg_union_contract cont ON cont.Union_Contract_Id = hg.Union_Contract_Id
      LEFT JOIN  CapsPay.Ax_Union_Local unloc ON unloc.Union_Local_Id = cont.Union_Local_Id
      LEFT JOIN  CapsPay.Hg_contract hgc ON hgc.Contract_Id = cont.Contract_Id
      LEFT JOIN  CapsPay.Ax_Office axo ON prgroup.Office_Id = axo.Office_Id
      LEFT JOIN  CapsPay.Eo_Eor_Employee eor ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
	  INNER JOIN CapsPay.Eo_Eor_Employee_Master eomast	on eor.Eor_Employee_Master_Id = eomast.Eor_Employee_Master_Id
      LEFT JOIN  CapsPay.Eo_eor_loan_out_corp corp ON Paysht.Eor_Loan_Out_Corp_Id = corp.Eor_Loan_Out_Corp_Id
      LEFT JOIN  CapsPay.Em_Project_Employee emproj ON paysht.Project_Employee_Id = emproj.Project_Employee_Id
	  LEFT JOIN  CapsPay.Hg_Contract_Type htype			on hgc.Contract_Type_Id = htype.Contract_Type_Id
      LEFT JOIN  CapsPay.Em_Employee em ON em.Employee_Id = emproj.Employee_Id
      WHERE bkey.Line_Type = 'D'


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
             JOIN #tmpbillingfeescostcodes ON #stt_billings.idbatch = #tmpbillingfeescostcodes.idbatch
                                              AND #stt_billings.idfee_type = #tmpbillingfeescostcodes.idfee_type
      WHERE  isnull(#stt_billings.tk1_val_fringe, '') = ''
             AND #stt_billings.idfee_type IS NOT NULL

      IF OBJECT_ID('tempdb..#tmpBillingFeesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingfeescostcodes

      
      IF OBJECT_ID('tempdb..#tmpBillingTaxesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingtaxescostcodes

      SELECT DISTINCT
             idtax_type,
             idbatch,
             tk1_val_fringe
      INTO   #tmpbillingtaxescostcodes
      FROM   #stt_billings
      WHERE  isnull(tk1_val_fringe, '') != ''

      UPDATE #stt_billings
      SET    tk1_val_fringe = #tmpbillingtaxescostcodes.tk1_val_fringe
      FROM   #stt_billings
             JOIN #tmpbillingtaxescostcodes ON #stt_billings.idbatch = #tmpbillingtaxescostcodes.idbatch
                                               AND #stt_billings.idtax_type = #tmpbillingtaxescostcodes.idtax_type
      WHERE  isnull(#stt_billings.tk1_val_fringe, '') = ''
             AND #stt_billings.idtax_type IS NOT NULL

      IF OBJECT_ID('tempdb..#tmpBillingTaxesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingtaxescostcodes

      
      IF OBJECT_ID('tempdb..#tmpBillingWCCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingwccostcodes

      SELECT DISTINCT
             idwc_code,
             idbatch,
             tk1_val_fringe
      INTO   #tmpbillingwccostcodes
      FROM   #stt_billings
      WHERE  isnull(tk1_val_fringe, '') != ''

      UPDATE #stt_billings
      SET    tk1_val_fringe = #tmpbillingwccostcodes.tk1_val_fringe
      FROM   #stt_billings
             JOIN #tmpbillingwccostcodes ON #stt_billings.idbatch = #tmpbillingwccostcodes.idbatch
                                            AND #stt_billings.idwc_code = #tmpbillingwccostcodes.idwc_code
      WHERE  isnull(#stt_billings.tk1_val_fringe, '') = ''
             AND #stt_billings.idwc_code IS NOT NULL

      IF OBJECT_ID('tempdb..#tmpBillingWCCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingwccostcodes

	CREATE TABLE #tmpPCCostCodes 
	 (ideor VARCHAR(50),
	 idcost_group BIGINT,
	 idtimecard_header BIGINT,
	 tk1_val VARCHAR(20),
	 idcat_type BIGINT)    
	CREATE INDEX ix_tmpPCCostCodes ON #tmpPCCostCodes(idTimecard_header)


	CREATE TABLE #tmpNullFringeCostCodes
	(idTimecard_header BIGINT, 
	 idtc_fringe BIGINT,
	 tk1_val_pcg VARCHAR(20),
	 tk1_val_cgo VARCHAR(20),
	 tk1_val_tcf VARCHAR(20),
	 tk1_val_fringe_tcf VARCHAR(20),
	 overhead_type VARCHAR(10))
	CREATE INDEX IX_#tmpNullFringeCostCodes ON #tmpNullFringeCostCodes(idTimecard_header, idtc_fringe)

	
	CREATE TABLE #tmpFringeCostCodes
	(idfr_fringe_type BIGINT, 
	 idBatch BIGINT,
	 tk1_val_fringe VARCHAR(20))
	CREATE INDEX IX_tmpFringeCostCodes ON #tmpFringeCostCodes(idfr_fringe_type, idBatch)

	CREATE TABLE #tmpFringes
	(fringe_code VARCHAR(50), 
	 fringe_description VARCHAR(255),
	 idfr_fringe_line BIGINT,
	 idfr_fringe_rule BIGINT,
	 idfr_fringe_type BIGINT,
	 pay_type_code VARCHAR(15),
	 effective_date DATETIME,
	 expiry_date DATE,
	 amount DECIMAL(9,6))
	CREATE INDEX IX_tmpFringes ON #tmpFringes(idfr_fringe_line, idfr_fringe_rule, idfr_fringe_type)

	CREATE TABLE #tmpMultiFringeCodes
	(pay_type_code VARCHAR(15), 
	idfr_fringe_rule BIGINT,
	cnt INT)
	CREATE INDEX IX_tmpMultiFringeCodes ON #tmpMultiFringeCodes(idfr_fringe_rule)

	CREATE TABLE #tmpRateGroup
	(fringe_code VARCHAR(50), 
		 fringe_description VARCHAR(255),
		 idfr_fringe_line BIGINT,
		 idfr_fringe_rule BIGINT,
		 idfr_fringe_type BIGINT,
		 pay_type_code VARCHAR(15),
		 effective_date DATETIME,
		 expiry_date DATE,
		 amount DECIMAL(9,6))
	CREATE INDEX IX_tmpRateGroup ON #tmpRateGroup(idfr_fringe_line, idfr_fringe_rule, idfr_fringe_type)

	CREATE TABLE #tmpRateGroupByPayCard
	(idpay_card BIGINT, rate_group VARCHAR(25))

	CREATE INDEX IX_tmpRateGroupByPayCard ON #tmpRateGroupByPayCard(idpay_card, rate_group)
-----------------------------------------------------------------------------------------------------------------
---------------------------#stt_fringes insert ---------------------------------------------------------------

    SET @P_Invoice_Number_From      = ISNULL(@P_Invoice_Number_From,-1)
			SET @P_Invoice_Number_To        = ISNULL(@P_Invoice_Number_To,@P_Invoice_Number_From)
			
			DROP TABLE IF EXISTS #tmp_fringe_id
			CREATE TABLE #tmp_fringe_id
			(
			fringe_id BIGINT
			)		

			SET @sqltext = ''
			SET @where = ''

			SET @sqltext='
			INSERT INTO #tmp_fringe_id (fringe_id)
			SELECT distinct tcf.Tc_Fringe_Id
			FROM CapsPay.Pr_Invoice_Group ig
			INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
			INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0
			INNER JOIN Capspay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0
			INNER JOIN  Capspay.Ax_Office ofc ON ig.Invoice_Office_Id = ofc.office_id
			INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND pb.batch_id = tch.batch_id AND tch.Is_Deleted=0
			INNER JOIN Capspay.Tc_Fringe tcf ON tch.timecard_header_id = tcf.timecard_header_id AND tcf.is_deleted = 0'

			SET @where=
			'
			WHERE (ig.eor_id = '+CONVERT(VARCHAR,@P_Eor_Id)+')     
             AND ('+CONVERT(VARCHAR,@P_Invoice_Number_From)+'  =-1
                   OR (inv.invoice_num >= '+CONVERT(VARCHAR,@P_Invoice_Number_From)+'
                       AND inv.invoice_num <= '+CONVERT(VARCHAR,@P_Invoice_Number_To)+'))'


			SET @sqltext = @sqltext + @where
			
			EXEC SP_EXECUTESQL @sqltext

			CREATE INDEX Tfringe_idx
			ON #tmp_fringe_id (fringe_id)
	 

INSERT INTO #stt_fringes
(
	idtc_fringe,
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
	fringe_line_pay_to_employee,
	idfr_fringe_rule,
	pay_type_code, 
	effective_date,
	idcost_group
)
      	        

SELECT
	fringe.Tc_Fringe_Id AS idtc_fringe,
	frl.Fr_Fringe_Line_Id AS idFr_fringe_line,
	ftype.Fr_Fringe_Type_Id AS idFr_Fringe_type,
	tched.Timecard_Header_Id AS idtimecard_header,
	fringe.Timecard_Day_Id AS idTimecard_day,
--	tc_timecard_day.idTimecard_day,
	paysht.Pay_Sheet_Id AS idpay_sheet,
	prgroup.Invoice_Group_Id AS idinvoice_group,
	tched.Timecard_Header_Id AS idPay_Card,
	pb.Batch_Id AS idBatch,
	inv.Invoice_ID AS idInvoice,
	pb.batch_type,
	inv.invoice_num,
	prgroup.pay_date AS invoice_date,
	fringe.tk1_val,
	fringe.tk2_val,
	fringe.tk3_val,
	fringe.tk4_val,
	fringe.tk5_val,			
	fringe.tk6_val,
	fringe.tk7_val,
	fringe.tk8_val,
	fringe.tk9_val,
	fringe.tk10_val,		
	fringe.tk1_val_fringe,	
	hso.Schedule_Occupation_Id AS idScheduleOccupation,
	hso.occ_code,
	hso.description AS occ_description,
	ftype.fringe_type,
	ftype.fringe_sub_type,
	ISNULL(ftype.is_vacation,0) AS fringe_type_is_vacation,
	ISNULL(ftype.is_holiday,0) AS fringe_type_is_holiday,	
	ISNULL(ftype.is_pension,0) AS fringe_type_is_pension,
	ISNULL(ftype.is_welfare,0) AS fringe_type_is_welfare,
	ISNULL(ftype.is_annuity,0) AS fringe_type_is_annuity,
	ISNULL(ftype.is_401k,0) AS fringe_type_is_401k,	
	ftype.description AS fringe_type_description,
	fringe.fringe_quantity,
	fringe.fringe_rate,
	fringe.multiplier_code AS fringe_multiplier_code,
	fringe.fringe_amount AS fringe_amount,
	alocal.Union_Local_Id AS idUnionLocal,
	alocal.union_id,
	alocal.description AS union_description,
	hgc.Contract_Id AS contract,
	hgc.contract_name,
	hgc.description AS contract_description,
	conttype.contract_type,
	paysht.Project_Employee_Id AS idproject_employee,
	paysht.Eor_Employee_Id AS  ideor_employee,
	CASE when eor.Employee_Type_Id = 2 then 1 ELSE 0 END AS pay_card_is_corp,
	mast.last_name AS eor_employee_last_name,
	mast.first_name AS eor_employee_first_name,
	mast.middle_initial AS eor_employee_middle_initial,
	mast.ssn AS eor_employee_ssn,
	loan.corp_name AS eor_loan_out_corp_name,
	loan.fed_id AS eor_loan_out_corp_fed_id,
	em.am_employee_num AS am_employee_num,		
	prgroup.Eor_Id AS ideor,
	aa_eor.corp_code AS eor_corp_code,
	aa_eor.corp_name AS eor_corp_name,
	prgroup.Office_ID AS idOffice,
	ax.Process_Center_Name,
	ax.Process_Center_Name AS office_process_center_name,
	ax.addr_line_1 AS office_addr_line_1,
	ax.addr_line_2 AS office_addr_line_2,
	ax.addr_city AS office_addr_city,
	ax.addr_state AS office_addr_state,
	ax.addr_zip AS office_addr_zip,
	ax.addr_country AS office_addr_country,
	ax.phone AS office_phone,	
	prgroup.Client_Id AS idClient,	
	cl.Client_Name,
	prgroup.Project_Id as idProject,
	proj.Proj_Name,
	proj.job_number,
	fringe.Client_Prod_Job_Num_Id as idclient_prod_job_num,
	prgroup.is_checks_printed,
	prgroup.is_sent_to_accounting,
	frl.Is_Pay_To_Employee AS fringe_line_pay_to_employee,
	frl.Fr_Fringe_Rule_Id AS idfr_fringe_rule,
	frl.pay_type_code,
	fringe.fringe_effective_date,
	ISNULL(proj.Cost_Group_Id, cl.Cost_Group_Id) idcost_group
FROM #tmp_fringe_id tf
	INNER JOIN Capspay.Tc_Fringe tcf ON tf.fringe_id = tcf.Tc_Fringe_Id
	INNER JOIN Capspay.Tc_Timecard_Header tched ON tched.timecard_header_id = tcf.timecard_header_id AND tched.is_deleted = 0 
	INNER JOIN Capspay.Ps_Pay_Sheet paysht ON tched.pay_sheet_id = paysht.pay_sheet_id AND paysht.is_deleted = 0
	INNER JOIN Capspay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id AND frl.Is_Info_Only=0
	INNER JOIN Capspay.Fr_Fringe_Type ftype ON ftype.fr_fringe_type_id = frl.fr_fringe_type_id AND ftype.is_deleted = 0
	INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tched.batch_id AND pb.is_deleted = 0
       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                  AND proj.is_deleted = 0
       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                               AND cl.is_deleted = 0
	INNER JOIN CapsPay.Pr_Invoice inv
		ON pb.Invoice_Id = inv.Invoice_Id
			AND inv.Is_Deleted = 0
	INNER JOIN CapsPay.Pr_Invoice_Group prgroup
		ON inv.Invoice_Group_Id = prgroup.Invoice_Group_Id
			AND prgroup.Is_Deleted = 0
	INNER JOIN CapsPay.Tc_Fringe fringe
		ON tched.Timecard_Header_Id = fringe.Timecard_Header_Id
			AND fringe.Is_Deleted = 0		
	INNER JOIN CapsPay.Aa_Eor
		ON prgroup.Eor_Id = Aa_Eor.Eor_Id
	LEFT JOIN CapsPay.Hg_Schedule_Occupation hso
		ON hso.Schedule_Occupation_Id = fringe.Schedule_Occupation_Id
	LEFT JOIN CapsPay.Hg_Schedule hg
		ON hg.Schedule_Id = hso.Schedule_Id
	LEFT JOIN CapsPay.Hg_Union_Contract hgcont
		ON hgcont.Union_Contract_Id = hg.Union_Contract_Id
	LEFT JOIN CapsPay.Ax_Union_Local alocal
		ON alocal.Union_Local_Id = hgcont.Union_Local_Id
	LEFT JOIN CapsPay.Hg_Contract hgc
		ON hgc.Contract_Id = hgcont.Contract_Id
	LEFT JOIN CapsPay.Ax_Office ax
		ON prgroup.Office_Id = ax.Office_Id
	LEFT JOIN CapsPay.Eo_Eor_Employee eor 
		ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
	INNER JOIN CapsPay.Eo_Eor_Employee_Master mast
		on eor.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
	LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan
		ON paysht.Eor_Loan_Out_Corp_Id = loan.Eor_Loan_Out_Corp_Id
	LEFT JOIN CapsPay.Em_Project_Employee projemp
		ON paysht.Project_Employee_Id = projemp.Project_Employee_Id
	LEFT JOIN CapsPay.Em_Employee em
		ON em.Employee_Id = projemp.Employee_Id
	LEFT JOIN CapsPay.Hg_Contract_Type conttype
		on hgc.Contract_Type_Id = conttype.Contract_Type_Id



	INSERT INTO #tmpPCCostCodes(ideor,idcost_group,idtimecard_header,tk1_val)
	SELECT DISTINCT f.ideor, f.idcost_group, gross.Timecard_Header_Id AS idtimecard_header, gross.tk1_val 
	FROM CapsPay.tc_timecard_gross gross JOIN #stt_fringes f ON gross.Timecard_Header_Id = f.idtimecard_header;
	
	INSERT INTO #tmpPCCostCodes(ideor,idcost_group,idtimecard_header,tk1_val)
	SELECT DISTINCT f.ideor, f.idcost_group, expense.Timecard_Header_Id AS idtimecard_header, expense.tk1_val 
	FROM CapsPay.tc_expense expense JOIN #stt_fringes f ON expense.Timecard_Header_Id = f.idtimecard_header;

	INSERT INTO #tmpPCCostCodes(ideor,idcost_group,idtimecard_header,tk1_val)
	SELECT DISTINCT f.ideor, f.idcost_group, other.Timecard_Header_Id AS idtimecard_header, other.tk1_val 
	FROM CapsPay.Tc_Other_Pay other JOIN #stt_fringes f ON other.Timecard_Header_Id = f.idtimecard_header;


	UPDATE #tmpPCCostCodes SET idcat_type = CapsPay.fn_get_idcat_type(tk1_val, ideor, idcost_group);

	
	UPDATE #stt_fringes
	SET tk1_val = (Select Min(#tmpPCCostCodes.tk1_val) From #tmpPCCostCodes
	               Where #stt_fringes.idtimecard_header = #tmpPCCostCodes.idtimecard_header)
	From #stt_fringes 
	WHERE #stt_fringes.tk1_val_fringe IS NULL;


	INSERT INTO #tmpNullFringeCostCodes
	SELECT 	DISTINCT zz.idTimecard_header, zz.idtc_fringe,
		gross.tk1_val AS tk1_val_pcg,
		COALESCE(cgo.tk1_val,'') AS tk1_val_cgo, 
		tcb.tk1_val AS tk1_val_tcf, 
		tcb.tk1_val_fringe AS tk1_val_fringe_tcf, 
		coh.overhead_type
	FROM #stt_fringes zz
	INNER JOIN CapsPay.Tc_Fringe tcb 
	    ON tcb.Tc_Fringe_Id = zz.idtc_fringe 
	    AND tcb.Is_Deleted = 0
	JOIN CapsPay.fr_fringe_line fl ON fl.fr_Fringe_Line_Id  = zz.idfr_fringe_line AND fl.Is_Info_Only=0
		--AND fl.Is_Deleted = 0
		/*removed is_deleted=0, because used fringe lines deleted */
	JOIN CapsPay.tc_timecard_gross gross ON zz.idTimecard_header = gross.Timecard_Header_Id
		AND gross.Is_Deleted = 0
	JOIN CapsPay.cc_overhead_type coh ON coh.Eor_Id = zz.ideor
		AND coh.overhead_type = fl.overhead_type
		AND coh.Is_Deleted = 0
	JOIN CapsPay.cc_cost_group_overhead cgo 
		   ON cgo.Eor_Id = zz.ideor 
		   AND cgo.Cost_Group_Id = zz.idcost_group
		   AND coh.Overhead_Type_Id = cgo.Overhead_Type_Id
		   AND cgo.Is_Deleted = 0
	JOIN CapsPay.cc_cost_code cc ON zz.ideor = cc.Eor_Id AND cc.Is_Deleted = 0 
		   AND cc.tk1_val = ISNULL(zz.tk1_val,'')
	JOIN CapsPay.cc_cost_group_detail cgd ON cgd.Cost_Group_Id = cgo.Cost_Group_Id AND cgd.Is_Deleted = 0
		   AND cgo.Cat_Type_Id = cgd.Cat_Type_Id AND cgo.Is_Deleted = 0
		   AND cc.Cost_Code_Id = cgd.Cost_Code_Id 
	WHERE tcb.Is_Deleted = 0;
	
	INSERT INTO #tmpNullFringeCostCodes
	SELECT 	DISTINCT zz.idTimecard_header, zz.idtc_fringe,
		expense.tk1_val AS tk1_val_pcg,
		ISNULL(cgo.tk1_val,'') AS tk1_val_cgo, 
		tcb.tk1_val AS tk1_val_tcf, 
		tcb.tk1_val_fringe AS tk1_val_fringe_tcf, 
		coh.overhead_type
	FROM #stt_fringes zz
	INNER JOIN CapsPay.Tc_Fringe tcb 
	    ON tcb.Tc_Fringe_Id = zz.idtc_fringe 
	    AND tcb.Is_Deleted = 0
	JOIN CapsPay.fr_fringe_line fl ON fl.fr_Fringe_Line_Id  = zz.idfr_fringe_line  AND fl.Is_Info_Only=0
		--AND fl.Is_Deleted = 0
		/*removed is_deleted=0, because used fringe lines deleted */
	JOIN CapsPay.tc_expense expense ON zz.idTimecard_header = expense.Timecard_Header_Id
		AND expense.Is_Deleted = 0
	JOIN CapsPay.cc_overhead_type coh ON coh.Eor_Id = zz.ideor
		AND coh.overhead_type = fl.overhead_type
		AND coh.Is_Deleted = 0
	JOIN CapsPay.cc_cost_group_overhead cgo 
		   ON cgo.Eor_Id = zz.ideor 
		   AND cgo.Cost_Group_Id = zz.idcost_group
		   AND coh.Overhead_Type_Id = cgo.Overhead_Type_Id
		   AND cgo.Is_Deleted = 0
	JOIN CapsPay.cc_cost_code cc ON zz.ideor = cc.Eor_Id AND cc.Is_Deleted = 0 
		   AND cc.tk1_val = ISNULL(zz.tk1_val,'')
	JOIN CapsPay.cc_cost_group_detail cgd ON cgd.Cost_Group_Id = cgo.Cost_Group_Id AND cgd.Is_Deleted = 0
		   AND cgo.Cat_Type_Id = cgd.Cat_Type_Id AND cgo.Is_Deleted = 0
		   AND cc.Cost_Code_Id = cgd.Cost_Code_Id 
	WHERE tcb.Is_Deleted = 0;

		INSERT INTO #tmpNullFringeCostCodes
	SELECT 	DISTINCT zz.idTimecard_header, zz.idtc_fringe,
		other.tk1_val AS tk1_val_pcg,
		ISNULL(cgo.tk1_val,'') AS tk1_val_cgo, 
		tcb.tk1_val AS tk1_val_tcf, 
		tcb.tk1_val_fringe AS tk1_val_fringe_tcf, 
		coh.overhead_type
	FROM #stt_fringes zz
	INNER JOIN CapsPay.Tc_Fringe tcb 
	    ON tcb.Tc_Fringe_Id = zz.idtc_fringe 
	    AND tcb.Is_Deleted = 0
	JOIN CapsPay.fr_fringe_line fl ON fl.fr_Fringe_Line_Id  = zz.idfr_fringe_line AND fl.Is_Info_Only=0
		--AND fl.Is_Deleted = 0
		/*removed is_deleted=0, because used fringe lines deleted */
	JOIN CapsPay.Tc_Other_Pay other ON zz.idTimecard_header = other.Timecard_Header_Id
		AND other.Is_Deleted = 0
	JOIN CapsPay.cc_overhead_type coh ON coh.Eor_Id = zz.ideor
		AND coh.overhead_type = fl.overhead_type
		AND coh.Is_Deleted = 0
	JOIN CapsPay.cc_cost_group_overhead cgo 
		   ON cgo.Eor_Id = zz.ideor 
		   AND cgo.Cost_Group_Id = zz.idcost_group
		   AND coh.Overhead_Type_Id = cgo.Overhead_Type_Id
		   AND cgo.Is_Deleted = 0
	JOIN CapsPay.cc_cost_code cc ON zz.ideor = cc.Eor_Id AND cc.Is_Deleted = 0 
		   AND cc.tk1_val = ISNULL(zz.tk1_val,'')
	JOIN CapsPay.cc_cost_group_detail cgd ON cgd.Cost_Group_Id = cgo.Cost_Group_Id AND cgd.Is_Deleted = 0
		   AND cgo.Cat_Type_Id = cgd.Cat_Type_Id AND cgo.Is_Deleted = 0
		   AND cc.Cost_Code_Id = cgd.Cost_Code_Id 
	WHERE tcb.Is_Deleted = 0;

	UPDATE #stt_fringes	
	SET tk1_val_fringe = #tmpNullFringeCostCodes.tk1_val_cgo
	From #stt_fringes JOIN #tmpNullFringeCostCodes ON #stt_fringes.idtc_fringe = #tmpNullFringeCostCodes.idtc_fringe
	WHERE #stt_fringes.tk1_val_fringe IS NULL;

	ALTER TABLE #stt_fringes DROP COLUMN  idcat_type2;

	INSERT INTO #tmpFringeCostCodes
	SELECT DISTINCT idfr_fringe_type, idBatch, tk1_val_fringe
		FROM  #stt_fringes
	WHERE tk1_val_fringe IS NOT NULL;

	UPDATE #stt_fringes
	SET tk1_val_fringe = #tmpFringeCostCodes.tk1_val_fringe
	FROM #stt_fringes JOIN #tmpFringeCostCodes
	ON #stt_fringes.idBatch = #tmpFringeCostCodes.idBatch 
	AND #stt_fringes.idfr_fringe_type = #tmpFringeCostCodes.idfr_fringe_type
	WHERE ISNULL(#stt_fringes.tk1_val_fringe, '') = '';


INSERT INTO #tmpFringes
SELECT DISTINCT fr.fringe_code, 
	fr.fringe_description, 
	fl.Fr_Fringe_Line_Id AS idfr_fringe_line, 
	f.idfr_fringe_rule, 
	fl.Fr_Fringe_Type_Id AS idfr_fringe_type, 
	fl.pay_type_code, 
	f.effective_date, 
	fd.expiry_date, 
	fd.amount
 FROM #stt_fringes f
 JOIN CapsPay.fr_fringe_line fl 
	ON f.idfr_fringe_line = fl.Fr_Fringe_Line_Id
 JOIN CapsPay.fr_fringe_line_detail fd ON fl.Fr_Fringe_Line_Id  = fd.Fr_Fringe_Line_Id
	--AND fl.Is_Deleted = 0
	/*removed is_deleted=0, because used fringe lines deleted */
	AND fd.Is_Deleted = 0
	AND f.effective_date = fd.effective_date
 JOIN CapsPay.fr_fringe_rule fr ON fl.Fr_Fringe_Rule_Id = fr.Fr_Fringe_Rule_Id
	AND fr.Is_Deleted = 0
AND fl.Is_Deleted = 0 AND fd.Is_Deleted = 0 -- WHERE fr.idfr_fringe_rule = 339 -- 622


INSERT INTO #tmpMultiFringeCodes
SELECT pay_type_code, idfr_fringe_rule, COUNT(*) AS cnt
FROM #tmpFringes
GROUP BY pay_type_code, idfr_fringe_rule
HAVING COUNT(*) > 1;

INSERT INTO #tmpRateGroup
SELECT #tmpFringes.*
FROM #tmpFringes JOIN #tmpMultiFringeCodes ON #tmpFringes.pay_type_code = #tmpMultiFringeCodes.pay_type_code
	AND #tmpFringes.idfr_fringe_rule = #tmpMultiFringeCodes.idfr_fringe_rule;

UPDATE #stt_fringes
SET rate_group = f.fringe_rate
FROM #stt_fringes f
JOIN #tmpRateGroup rg ON f.idfr_fringe_rule = rg.idfr_fringe_rule
AND f.idfr_fringe_line = rg.idfr_fringe_line
AND f.effective_date = rg.effective_date

INSERT INTO #tmpRateGroupByPayCard
SELECT DISTINCT idpay_card, rate_group
FROM #stt_fringes 
WHERE rate_group IS NOT NULL;

UPDATE #stt_fringes
SET rate_group = pc.rate_group
FROM #stt_fringes f
	JOIN #tmpRateGroupByPayCard pc ON f.idpay_card = pc.idpay_card
WHERE f.rate_group IS NULL;

UPDATE #stt_fringes
SET rate_group = fringe_rate
WHERE rate_group IS NULL;
----------------------------------------------------------------------------------
-----------------------#stt_batch_billings insert -------------------------------

 INSERT INTO #stt_batch_billings
                  (idbatch_billing,
                   idinvoice_group,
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
                   idfee_type,
                   fee_type,
                   fee_description,
                   idoverhead_type,
                   work_date,
                   billing_description,
                   amount,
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

      EXECUTE CapsPay.rp_stt_batch_billings_new_v1
        @P_Eor_Id,
        @P_Invoice_Number_From,
        @P_Invoice_Number_To

      INSERT INTO #tmax_ps_payment
                  (idpay_sheet,
                   idps_payment,
                   total_paid)
      SELECT     Ps_payment.Pay_Sheet_Id as idpay_sheet,
                 MAX(CASE
                       WHEN Ps_payment.payment_number = 1 THEN
                         Ps_payment.Ps_Payment_Id
                       ELSE
                         NULL
                     END) AS idps_payment,
                 SUM(Ps_payment.amount) AS total_paid
      FROM       CapsPay.Ps_payment
      INNER JOIN #stt_earnings ON #stt_earnings.idpay_sheet = Ps_payment.Pay_Sheet_Id
                                  AND Ps_payment.Is_Deleted = 0
      GROUP      BY
        Ps_payment.Pay_Sheet_Id

      INSERT INTO #tmax_pay_card_gross_billings
                  (idpay_card_gross,
                   idtimecard_header,
                   work_start_date,
                   tk1_val)
      SELECT MAX(idpay_card_gross) AS idpay_card_gross,
             idtimecard_header,
             work_start_date,
             tk1_val
      FROM   #stt_earnings
      GROUP  BY
        idtimecard_header,
        work_start_date,
        tk1_val

      INSERT INTO #tmax_pay_card_gross_billings_std_earn
                  (idpay_card_gross,
                   idtimecard_header,
                   work_start_date,
                   tk1_val)
      SELECT MAX(idpay_card_gross) AS idpay_card_gross,
             idtimecard_header,
             work_start_date,
             tk1_val
      FROM   #stt_earnings
      WHERE  pay_type_is_regular_pay = 1
              OR pay_type_is_overtime_pay = 1
      GROUP  BY
        idtimecard_header,
        work_start_date,
        tk1_val

      INSERT INTO #tmax_pay_card_gross_billings_on_tk1
                  (idpay_card_gross,
                   idtimecard_header,
                   tk1_val)
      SELECT MAX(idpay_card_gross) AS idpay_card_gross,
             idtimecard_header,
             tk1_val
      FROM   #stt_earnings
      GROUP  BY
        idtimecard_header,
        tk1_val

      INSERT INTO #tmax_pay_card_gross_billings_on_tk1_std_earn
                  (idpay_card_gross,
                   idtimecard_header,
                   tk1_val)
      SELECT MAX(idpay_card_gross) AS idpay_card_gross,
             idtimecard_header,
             tk1_val
      FROM   #stt_earnings
      WHERE  pay_type_is_regular_pay = 1
              OR pay_type_is_overtime_pay = 1
      GROUP  BY
        idtimecard_header,
        tk1_val

      INSERT INTO #tmax_pay_card_gross_fringes
                  (idpay_card_gross,
                   idtimecard_header,
                   idtimecard_day,
                   work_start_date,
                   tk1_val)
      SELECT MAX(idpay_card_gross) AS idpay_card_gross,
             idtimecard_header,
             idtimecard_day,
             work_start_date,
             tk1_val
      FROM   #stt_earnings
      GROUP  BY
        idtimecard_header,
        idtimecard_day,
        work_start_date,
        tk1_val

      INSERT INTO #tmax_pay_card_gross_fringes_std_earn
                  (idpay_card_gross,
                   idtimecard_header,
                   idtimecard_day,
                   work_start_date,
                   tk1_val)
      SELECT MAX(idpay_card_gross) AS idpay_card_gross,
             idtimecard_header,
             idtimecard_day,
             work_start_date,
             tk1_val
      FROM   #stt_earnings
      WHERE  pay_type_is_regular_pay = 1
              OR pay_type_is_overtime_pay = 1
      GROUP  BY
        idtimecard_header,
        idtimecard_day,
        work_start_date,
        tk1_val

      INSERT INTO #tmax_pay_card_gross_fringes_on_tk1
                  (idpay_card_gross,
                   idtimecard_header,
                   tk1_val)
      SELECT MAX(idpay_card_gross) AS idpay_card_gross,
             idtimecard_header,
             tk1_val
      FROM   #stt_earnings
      GROUP  BY
        idtimecard_header,
        tk1_val

      INSERT INTO #tmax_pay_card_gross_fringes_on_tk1_std_earn
                  (idpay_card_gross,
                   idtimecard_header,
                   tk1_val)
      SELECT MAX(idpay_card_gross) AS idpay_card_gross,
             idtimecard_header,
             tk1_val
      FROM   #stt_earnings
      WHERE  pay_type_is_regular_pay = 1
              OR pay_type_is_overtime_pay = 1
      GROUP  BY
        idtimecard_header,
        tk1_val

      INSERT INTO #tworking
                  (ideor,
                   record_type,
                   idpay_card_gross,
                   idpay_card_gross_related,
                   idpay_card,
                   idinvoice,
                   idtimecard_billing,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idtc_fringe,
                   idinvoice_group,
                   idbatch,
                   idbatch_billing,
                   ideor_employee,
                   invoice_number,
                   idclient,
                   client_name,
                   client_cost_code_label,
                   project_name,
                   idproject,
                   invoice_date,
                   work_date,
                   original_work_date,
				   work_state,
                   idcost_code,
                   idcost_group,
                   idcat_type,
                   idfee_type,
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
                   employee_first_name,
                   employee_last_name,
                   employee_middle_initial,
                   employee_name,
                   social_security,
                   formatted_social_security,
                   masked_social_security,
                   idpay_type,
                   pay_type,
                   is_regular_pay,
                   is_ot_pay,
                   rate,
                   regular_unit,
                   regular_amount,
                   overtime_unit,
                   overtime_amount,
                   other_unit,
                   other_amount,
                   reimbursable_unit,
                   reimbursable_amount,
                   earnings_units,
                   earnings_amount,
                   billing_amount,
                   fringe_amount,
                   transaction_amount,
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
                   cattype,
                   catdesc,
                   po_number,
                   custprdno,
                   prddesc,
                   costdesc,
                   empyco,
                   fedid,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone,
                   amount_paid,
                   check_number,
                   check_date,
                   check_week_ending_date,
                   employee_address1,
                   employee_address2,
                   employee_city,
                   employee_state,
                   employee_zip,
                   week_ending_date,
                   tax_rebate,
                   fringe_code,
                   is_standard_earnings_flag,
                   idoverhead_type,
                   overhead_type,
                   overhead_type_description)
      SELECT    e.ideor,
                'Earnings' AS record_type,
                e.idpay_card_gross,
                e.idpay_card_gross AS idpay_card_gross_related,
                e.idpay_card,
                e.idinvoice,
                NULL AS idtimecard_billing,
                e.idtimecard_header AS idtimecard_header,
                e.idtimecard_day AS idtimecard_day,
                e.idpay_sheet AS idpay_sheet,
                NULL AS idtc_fringe,
                e.idinvoice_group,
                e.idbatch,
                NULL AS idbatch_billing,
                e.ideor_employee,
                e.invoice_num AS invoice_number,
                e.idclient,
                --	e.client_name,
                (CASE
                   WHEN isnull((CapsPay.Cl_client_billing_contact.production_company), '') = '' THEN
                     e.client_name
                   ELSE
                     CapsPay.Cl_client_billing_contact.production_company
                 END) AS client_name,
                (CASE
                   WHEN CapsPay.Su_tracking_key_set.tk1_name IS NULL
                         OR CapsPay.Su_tracking_key_set.tk1_name = '' THEN
                     'Acct Code'
                   ELSE
                     CapsPay.Su_tracking_key_set.tk1_name
                 END) AS client_cost_code_label,
                e.proj_name AS project_name,
                e.idproject,
                e.invoice_date,
                e.work_start_date AS work_date,
                e.work_start_date AS original_work_date,
				e.work_state,
                NULL AS idcost_code,
                e.idcost_group AS idcost_group,
                NULL AS idcat_type,
                NULL AS idfee_type,
                LEFT(RTRIM((CASE
                              WHEN isnull((e.tk1_val), '') = '' THEN
                                ''
                              ELSE
                                e.tk1_val
                            END) + (CASE
                                      WHEN isnull((e.tk2_val), '') = '' THEN
                                        ''
                                      ELSE
                                        '|' + e.tk2_val
                                    END) + (CASE
                                              WHEN isnull((e.tk3_val), '') = '' THEN
                                                ''
                                              ELSE
                                                '|' + e.tk3_val
                                            END) + (CASE
                                                      WHEN isnull((e.tk4_val), '') = '' THEN
                                                        ''
                                                      ELSE
                                                        '|' + e.tk4_val
                                                    END) + (CASE
                                                              WHEN isnull((e.tk5_val), '') = '' THEN
                                                                ''
                                                              ELSE
                                                                '|' + e.tk5_val
                                                            END) + (CASE
                                                                      WHEN isnull((e.tk6_val), '') = '' THEN
                                                                        ''
                                                                      ELSE
                                                                        '|' + e.tk6_val
                                                                    END) + (CASE
                                                                              WHEN isnull((e.tk7_val), '') = '' THEN
                                                                                ''
                                                                              ELSE
                                                                                '|' + e.tk7_val
                                                                            END) + (CASE
                                                                                      WHEN isnull((e.tk8_val), '') = '' THEN
                                                                                        ''
                                                                                      ELSE
                                                                                        '|' + e.tk8_val
                                                                                    END) + (CASE
                                                                                              WHEN isnull((e.tk9_val), '') = '' THEN
                                                                                                ''
                                                                                              ELSE
                                                                                                '|' + e.tk9_val
                                                                                            END) + (CASE
                                                                                                      WHEN isnull((e.tk10_val), '') = '' THEN
                                                                                                        ''
                                                                                                      ELSE
                                                                                                        '|' + e.tk10_val
                                                                                                    END)), 100) AS cost_code,
                isnull((e.tk1_val), '') AS tk1_val,
                isnull((e.tk2_val), '') AS tk2_val,
                isnull((e.tk3_val), '') AS tk3_val,
                isnull((e.tk4_val), '') AS tk4_val,
                isnull((e.tk5_val), '') AS tk5_val,
                isnull((e.tk6_val), '') AS tk6_val,
                isnull((e.tk7_val), '') AS tk7_val,
                isnull((e.tk8_val), '') AS tk8_val,
                isnull((e.tk9_val), '') AS tk9_val,
                isnull((e.tk10_val), '') AS tk10_val,
                NULL AS tk1_val_fringe,
                e.idscheduleoccupation,
                NULL AS occupation,
                e.idunionlocal,
                LEFT(RTRIM(e.union_description), 50) AS union_name,
                e.pay_card_is_corp AS is_corp,
                e.eor_employee_first_name AS employee_first_name,
                e.eor_employee_last_name AS employee_last_name,
                e.eor_employee_middle_initial AS employee_middle_initial,
                concat(e.eor_employee_last_name, ', ', e.eor_employee_first_name, (CASE
                                                                                     WHEN isnull((e.eor_employee_middle_initial), '') = '' THEN
                                                                                       ''
                                                                                     ELSE
                                                                                       concat(' ', e.eor_employee_middle_initial)
                                                                                   END)) AS employee_name,
                e.eor_employee_ssn AS social_security,
                (CASE
                   WHEN LEN(e.eor_employee_ssn) = 9 THEN
                     concat(LEFT(e.eor_employee_ssn, 3), '-', SUBSTRING(e.eor_employee_ssn, 4, 2), '-', RIGHT(e.eor_employee_ssn, 4))
                   ELSE
                     e.eor_employee_ssn
                 END) AS formatted_social_security,
                (CASE
                   WHEN LEN(e.eor_employee_ssn) = 9 THEN
                     concat('xxx-xx-', RIGHT(e.eor_employee_ssn, 4))
                   ELSE
                     e.eor_employee_ssn
                 END) AS masked_social_security,
                e.idpay_type AS idpay_type,
                e.pay_type AS pay_type,
                e.pay_type_is_regular_pay AS is_regular_pay,
                e.pay_type_is_overtime_pay AS is_ot_pay,
                e.calc_rate AS rate,
                (CASE
                   WHEN isnull(e.pay_type_is_regular_pay, 0) = 1
                        AND isnull(e.pay_type_is_vacation, 0) <> 1
                        AND isnull(e.pay_type_is_holiday, 0) <> 1 THEN
                     e.pay_units
                   ELSE
                     0
                 END) AS regular_unit,
                (CASE
                   WHEN isnull(e.pay_type_is_regular_pay, 0) = 1
                        AND isnull(e.pay_type_is_vacation, 0) <> 1
                        AND isnull(e.pay_type_is_holiday, 0) <> 1 THEN
                     e.pay_amount
                   ELSE
                     0
                 END) AS regular_amount,
                (CASE
                   WHEN isnull(e.pay_type_is_overtime_pay, 0) = 1
                        AND isnull(e.pay_type_is_vacation, 0) <> 1
                        AND isnull(e.pay_type_is_holiday, 0) <> 1 THEN
                     e.pay_units
                   ELSE
                     0
                 END) AS overtime_unit,
                (CASE
                   WHEN isnull(e.pay_type_is_overtime_pay, 0) = 1
                        AND isnull(e.pay_type_is_vacation, 0) <> 1
                        AND isnull(e.pay_type_is_holiday, 0) <> 1 THEN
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
                   WHEN isnull(e.pay_type_is_expense, 0) = 1
                        AND isnull(e.pay_type_is_regular_pay, 0) = 0
                        AND isnull(e.pay_type_is_overtime_pay, 0) = 0 THEN
                     e.pay_units
                   ELSE
                     0
                 END) AS reimbursable_unit,
                (CASE
                   WHEN isnull(e.pay_type_is_expense, 0) = 1
                        AND isnull(e.pay_type_is_regular_pay, 0) = 0
                        AND isnull(e.pay_type_is_overtime_pay, 0) = 0 THEN
                     e.pay_amount
                   ELSE
                     0
                 END) AS reimbursable_amount,
                (CASE
                   WHEN (isnull(e.pay_type_is_regular_pay, 0) = 1
                          OR isnull(e.pay_type_is_overtime_pay, 0) = 1
                          OR isnull(e.pay_type_is_expense, 0) = 1)
                        AND (isnull(e.pay_type_is_vacation, 0) <> 1
                             AND isnull(e.pay_type_is_holiday, 0) <> 1) THEN
                     e.pay_units
                   ELSE
                     0
                 END) AS earnings_units,
                (CASE
                   WHEN (isnull(e.pay_type_is_regular_pay, 0) = 1
                          OR isnull(e.pay_type_is_overtime_pay, 0) = 1
                          OR isnull(e.pay_type_is_expense, 0) = 1)
                        AND (isnull(e.pay_type_is_vacation, 0) <> 1
                             AND isnull(e.pay_type_is_holiday, 0) <> 1) THEN
                     e.pay_amount
                   ELSE
                     0
                 END) AS earnings_amount,
                NULL AS billing_amount,
                NULL AS fringe_amount,
                e.pay_amount AS transaction_amount,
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
                NULL AS cattype,
                NULL AS catdesc,
                e.job_number AS po_number,
                isnull((Cl_client_prod_job_num.prod_job_num), '') AS custprdno,
                isnull((Cl_client_prod_job_num.description), '') AS prddesc,
                NULL AS costdesc,
                LEFT(RTRIM(e.eor_loan_out_corp_name), 40) AS empyco,
                LEFT(RTRIM(e.eor_loan_out_corp_fed_id), 11) AS fedid,
                LEFT(RTRIM(e.office_process_center_name), 50) AS process_center_name,
                LEFT(RTRIM(e.office_addr_line_1), 50) AS pc_addr_line_1,
                LEFT(RTRIM(e.office_addr_line_2), 50) AS pc_addr_line_2,
                LEFT(RTRIM(e.office_addr_city), 50) AS pc_addr_city,
                LEFT(RTRIM(e.office_addr_state), 50) AS pc_addr_state,
                LEFT(RTRIM(e.office_addr_zip), 50) AS pc_addr_zip,
                LEFT(RTRIM(e.office_addr_country), 50) AS pc_country,
                LEFT(RTRIM(e.office_phone), 50) AS pc_phone,
                NULL AS amount_paid,
                NULL AS check_number,
                NULL AS check_date,
                NULL AS check_week_ending_date,
                LEFT(RTRIM(Eo_eor_employee_address.Addr_Line_1), 50) AS employee_address1,
                LEFT(RTRIM(Eo_eor_employee_address.Addr_Line_2), 50) AS employee_address2,
                LEFT(RTRIM(Eo_eor_employee_address.city), 50) AS employee_city,
                LEFT(RTRIM(Eo_eor_employee_address.state), 2) AS employee_state,
                LEFT(RTRIM(Eo_eor_employee_address.zip), 10) AS employee_zip,
                IIF(DATEPART(Dw, e.work_start_date) = 7, e.work_start_date, DATEADD(Dd, 7 - (DATEPART(Dw, e.work_start_date)), e.work_start_date)) AS week_ending_date,
                NULL AS tax_rebate,
                NULL AS fringe_code,
                (CASE
                   WHEN e.pay_type_is_regular_pay = 1
                         OR e.pay_type_is_overtime_pay = 1 THEN
                     1
                   ELSE
                     0
                 END) AS is_standard_earnings_flag,
                '' AS idoverhead_type,
                '' AS overhead_type,
                '' AS overhead_type_description
      FROM      #stt_earnings e
      LEFT JOIN CapsPay.Ps_Pay_Sheet ON Ps_pay_sheet.Pay_Sheet_Id = e.idpay_sheet
                                AND Ps_pay_sheet.Is_Deleted = 0
      LEFT JOIN CapsPay.Eo_eor_employee_address ON Eo_eor_employee_address.Eor_Employee_Address_Id = Ps_pay_sheet.Eor_Employee_Address_Res_Id
      LEFT JOIN CapsPay.Cl_client ON Cl_client.Client_Id = e.idclient
      LEFT JOIN CapsPay.Cl_project ON Cl_project.Project_Id = e.idproject
      LEFT JOIN CapsPay.Cl_client_prod_job_num ON Cl_client_prod_job_num.Client_Prod_Job_Num_Id = Cl_project.Client_Prod_Job_Num_Id
                                          AND Cl_client_prod_job_num.Client_Id = Cl_client.Client_Id
      LEFT JOIN CapsPay.Su_tracking_key_set ON Su_tracking_key_set.Tracking_Key_Set_Id = COALESCE(Cl_project.Tracking_Key_Set_Id, Cl_client.Tracking_Key_Set_Id)
      LEFT JOIN CapsPay.Cl_client_billing_contact ON Cl_client_billing_contact.Client_Id = e.idclient
                                             AND Cl_client_billing_contact.addr_type = 'P'
                                             AND Cl_client_billing_contact.Is_Deleted = 0
      WHERE     (isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
                  OR @P_Eor_Id = e.ideor)
                AND isnull(e.pay_amount, 0) <> 0 

      INSERT INTO #tworkingearningsclone
                  (ideor,
                   record_type,
                   idpay_card_gross,
                   idpay_card_gross_related,
                   idpay_card,
                   idinvoice,
                   idtimecard_billing,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idtc_fringe,
                   idinvoice_group,
                   idbatch,
                   idbatch_billing,
                   ideor_employee,
                   invoice_number,
                   idclient,
                   client_name,
                   client_cost_code_label,
                   project_name,
                   idproject,
                   invoice_date,
                   work_date,
                   original_work_date,
				   work_state,
                   idcost_code,
                   idcost_group,
                   idcat_type,
                   idfee_type,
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
                   employee_first_name,
                   employee_last_name,
                   employee_middle_initial,
                   employee_name,
                   social_security,
                   formatted_social_security,
                   masked_social_security,
                   idpay_type,
                   pay_type,
                   is_regular_pay,
                   is_ot_pay,
                   rate,
                   regular_unit,
                   regular_amount,
                   overtime_unit,
                   overtime_amount,
                   other_unit,
                   other_amount,
                   reimbursable_unit,
                   reimbursable_amount,
                   earnings_units,
                   earnings_amount,
                   billing_amount,
                   fringe_amount,
                   transaction_amount,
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
                   cattype,
                   catdesc,
                   po_number,
                   custprdno,
                   prddesc,
                   costdesc,
                   empyco,
                   fedid,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone,
                   amount_paid,
                   check_number,
                   check_date,
                   check_week_ending_date,
                   employee_address1,
                   employee_address2,
                   employee_city,
                   employee_state,
                   employee_zip,
                   week_ending_date,
                   tax_rebate,
                   fringe_code,
                   is_standard_earnings_flag,
                   idoverhead_type,
                   overhead_type,
                   overhead_type_description)
      SELECT ideor,
             record_type,
             idpay_card_gross,
             idpay_card_gross_related,
             idpay_card,
             idinvoice,
             idtimecard_billing,
             idtimecard_header,
             idtimecard_day,
             idpay_sheet,
             idtc_fringe,
             idinvoice_group,
             idbatch,
             idbatch_billing,
             ideor_employee,
             invoice_number,
             idclient,
             client_name,
             client_cost_code_label,
             project_name,
             idproject,
             invoice_date,
             work_date,
             original_work_date,
			 work_state,
             idcost_code,
             idcost_group,
             idcat_type,
             idfee_type,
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
             employee_first_name,
             employee_last_name,
             employee_middle_initial,
             employee_name,
             social_security,
             formatted_social_security,
             masked_social_security,
             idpay_type,
             pay_type,
             is_regular_pay,
             is_ot_pay,
             rate,
             regular_unit,
             regular_amount,
             overtime_unit,
             overtime_amount,
             other_unit,
             other_amount,
             reimbursable_unit,
             reimbursable_amount,
             earnings_units,
             earnings_amount,
             billing_amount,
             fringe_amount,
             transaction_amount,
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
             cattype,
             catdesc,
             po_number,
             custprdno,
             prddesc,
             costdesc,
             empyco,
             fedid,
             process_center_name,
             pc_addr_line_1,
             pc_addr_line_2,
             pc_addr_city,
             pc_addr_state,
             pc_addr_zip,
             pc_country,
             pc_phone,
             amount_paid,
             check_number,
             check_date,
             check_week_ending_date,
             employee_address1,
             employee_address2,
             employee_city,
             employee_state,
             employee_zip,
             week_ending_date,
             tax_rebate,
             fringe_code,
             is_standard_earnings_flag,
             idoverhead_type,
             overhead_type,
             overhead_type_description
      FROM   #tworking
      WHERE  record_type = 'Earnings';


      INSERT INTO #tworking
                  (ideor,
                   record_type,
                   idpay_card_gross,
                   idpay_card_gross_related,
                   idpay_card,
                   idinvoice,
                   idtimecard_billing,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idtc_fringe,
                   idinvoice_group,
                   idbatch,
                   idbatch_billing,
                   ideor_employee,
                   invoice_number,
                   idclient,
                   client_name,
                   client_cost_code_label,
                   project_name,
                   idproject,
                   invoice_date,
                   work_date,
                   original_work_date,
				   work_state,
                   idcost_code,
                   idcost_group,
                   idcat_type,
                   idfee_type,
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
                   employee_first_name,
                   employee_last_name,
                   employee_middle_initial,
                   employee_name,
                   social_security,
                   formatted_social_security,
                   masked_social_security,
                   idpay_type,
                   pay_type,
                   is_regular_pay,
                   is_ot_pay,
                   rate,
                   regular_unit,
                   regular_amount,
                   overtime_unit,
                   overtime_amount,
                   other_unit,
                   other_amount,
                   reimbursable_unit,
                   reimbursable_amount,
                   earnings_units,
                   earnings_amount,
                   billing_amount,
                   fringe_amount,
                   transaction_amount,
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
                   cattype,
                   catdesc,
                   po_number,
                   custprdno,
                   prddesc,
                   costdesc,
                   empyco,
                   fedid,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone,
                   amount_paid,
                   check_number,
                   check_date,
                   check_week_ending_date,
                   employee_address1,
                   employee_address2,
                   employee_city,
                   employee_state,
                   employee_zip,
                   week_ending_date,
                   tax_rebate,
                   fringe_code,
                   is_standard_earnings_flag,
                   idoverhead_type,
                   overhead_type,
                   overhead_type_description)
      SELECT    b.ideor,
                'Billing' AS record_type,
                NULL AS idpay_card_gross,
                COALESCE(#tmax_pay_card_gross_billings_std_earn.idpay_card_gross, #tmax_pay_card_gross_billings.idpay_card_gross, #tmax_pay_card_gross_billings_on_tk1_std_earn.idpay_card_gross,
                #tmax_pay_card_gross_billings_on_tk1.idpay_card_gross) AS idpay_card_gross_related,
                b.idpay_card AS idpay_card,
                b.idinvoice,
                b.idtimecard_billing,
                b.idtimecard_header,
                NULL AS idtimecard_day,
                b.idpay_sheet,
                NULL AS idtc_fringe,
                b.idinvoice_group,
                b.idbatch,
                NULL AS idbatch_billing,
                b.ideor_employee,
                b.invoice_num AS invoice_number,
                b.idclient,
                (CASE
                   WHEN isnull((Cl_client_billing_contact.production_company), '') = '' THEN
                     b.client_name
                   ELSE
                     Cl_client_billing_contact.production_company
                 END) AS client_name,
                (CASE
                   WHEN Su_tracking_key_set.tk1_name IS NULL
                         OR Su_tracking_key_set.tk1_name = '' THEN
                     'Acct Code'
                   ELSE
                     Su_tracking_key_set.tk1_name
                 END) AS client_cost_code_label,
                b.proj_name AS project_name,
                b.idproject,
                b.invoice_date,
                b.work_date AS work_date,
                b.work_date AS original_work_date,
				b.work_state,
                NULL AS idcost_code,
                ISNULL(Cl_project.Cost_Group_Id, Cl_client.Cost_Group_Id) AS idcost_group,
                NULL AS idcat_type,
                b.idfee_type AS idfee_type,
                LEFT(RTRIM((CASE
                              WHEN isnull((b.tk1_val), '') = '' THEN
                                ''
                              ELSE
                                b.tk1_val
                            END) + (CASE
                                      WHEN isnull((b.tk2_val), '') = '' THEN
                                        ''
                                      ELSE
                                        '|' + b.tk2_val
                                    END) + (CASE
                                              WHEN isnull((b.tk3_val), '') = '' THEN
                                                ''
                                              ELSE
                                                '|' + b.tk3_val
                                            END) + (CASE
                                                      WHEN isnull((b.tk4_val), '') = '' THEN
                                                        ''
                                                      ELSE
                                                        '|' + b.tk4_val
                                                    END) + (CASE
                                                              WHEN isnull((b.tk5_val), '') = '' THEN
                                                                ''
                                                              ELSE
                                                                '|' + b.tk5_val
                                                            END) + (CASE
                                                                      WHEN isnull((b.tk6_val), '') = '' THEN
                                                                        ''
                                                                      ELSE
                                                                        '|' + b.tk6_val
                                                                    END) + (CASE
                                                                              WHEN isnull((b.tk7_val), '') = '' THEN
                                                                                ''
                                                                              ELSE
                                                                                '|' + b.tk7_val
                                                                            END) + (CASE
                                                                                      WHEN isnull((b.tk8_val), '') = '' THEN
                                                                                        ''
                                                                                      ELSE
                                                                                        '|' + b.tk8_val
                                                                                    END) + (CASE
                                                                                              WHEN isnull((b.tk9_val), '') = '' THEN
                                                                                                ''
                                                                                              ELSE
                                                                                                '|' + b.tk9_val
                                                                                            END) + (CASE
                                                                                                      WHEN isnull((b.tk10_val), '') = '' THEN
                                                                                                        ''
                                                                                                      ELSE
                                                                                                        '|' + b.tk10_val
                                                                                                    END)), 100) AS cost_code,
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
                isnull((ISNULL(b.tk1_val_fringe, b.tk1_val)), '') AS tk1_val_fringe,
                NULL AS idScheduleOccupation,
                NULL AS occupation,
                b.idunionlocal,
                LEFT(RTRIM(b.union_description), 50) AS union_name,
                b.pay_card_is_corp AS is_corp,
                LEFT(RTRIM(b.eor_employee_first_name), 45) AS employee_first_name,
                LEFT(RTRIM(b.eor_employee_last_name), 45) AS employee_last_name,
                b.eor_employee_middle_initial AS employee_middle_initial,
                LEFT(RTRIM(concat(b.eor_employee_last_name, ', ', b.eor_employee_first_name, (CASE
                                                                                                WHEN isnull((b.eor_employee_middle_initial), '') = '' THEN
                                                                                                  ''
                                                                                                ELSE
                                                                                                  concat(' ', b.eor_employee_middle_initial)
                                                                                              END))), 100) AS employee_name,
                b.eor_employee_ssn AS social_security,
                (CASE
                   WHEN LEN(b.eor_employee_ssn) = 9 THEN
                     concat(LEFT(b.eor_employee_ssn, 3), '-', SUBSTRING(b.eor_employee_ssn, 4, 2), '-', RIGHT(b.eor_employee_ssn, 4))
                   ELSE
                     b.eor_employee_ssn
                 END) AS formatted_social_security,
                (CASE
                   WHEN LEN(b.eor_employee_ssn) = 9 THEN
                     'xxx-xx-' + RIGHT(b.eor_employee_ssn, 4)
                   ELSE
                     b.eor_employee_ssn
                 END) AS masked_social_security,
                NULL AS idpay_type,
                NULL AS pay_type,
                NULL AS is_regular_pay,
                NULL AS is_ot_pay,
                NULL AS rate,
                NULL AS regular_unit,
                NULL AS regular_amount,
                NULL AS overtime_unit,
                NULL AS overtime_amount,
                NULL AS other_unit,
                NULL AS other_unit,
                NULL AS reimbursable_unit,
                NULL AS reimbursable_amount,
                NULL AS earnings_units,
                NULL AS earnings_amount,
                b.amount AS billing_amount,
                NULL AS fringe_amount,
                b.amount AS transaction_amount,
                b.er_fica AS fica,
                b.er_medicare AS medicare,
                b.er_futa AS fui,
                (CASE
                   WHEN b.tax_type_mastertax_code IN('NYMETRO', 'NJERCATASTROPHIC', 'PRSUTA') THEN
                     b.amount
                   ELSE
                     b.er_suta
                 END) AS sui,
                b.wc_amount AS wc,
                ((CASE
                    WHEN tax_type_is_employer = 1 THEN
                      b.tax_amount
                    ELSE
                      0
                  END) - (CASE
                            WHEN b.tax_type_mastertax_code IN('NYMETRO', 'NJERCATASTROPHIC', 'PRSUTA') THEN
                              b.amount
                            ELSE
                              b.er_suta
                          END) - b.er_fica - b.er_medicare - b.er_futa) AS other_tax,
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
                NULL AS cattype,
                NULL AS catdesc,
                b.job_number AS po_number,
                isnull((Cl_client_prod_job_num.prod_job_num), '') AS custprdno,
                isnull((Cl_client_prod_job_num.description), '') AS prddesc,
                NULL AS costdesc,
                LEFT(RTRIM(b.eor_loan_out_corp_name), 40) AS empyco,
                LEFT(RTRIM(b.eor_loan_out_corp_fed_id), 11) AS fedid,
                LEFT(RTRIM(b.office_process_center_name), 50) AS process_center_name,
                LEFT(RTRIM(b.office_addr_line_1), 50) AS pc_addr_line_1,
                LEFT(RTRIM(b.office_addr_line_2), 50) AS pc_addr_line_2,
                LEFT(RTRIM(b.office_addr_city), 50) AS pc_addr_city,
                LEFT(RTRIM(b.office_addr_state), 50) AS pc_addr_state,
                LEFT(RTRIM(b.office_addr_zip), 50) AS pc_addr_zip,
                LEFT(RTRIM(b.office_addr_country), 50) AS pc_country,
                LEFT(RTRIM(b.office_phone), 50) AS pc_phone,
                NULL AS amount_paid,
                NULL AS check_number,
                NULL AS check_date,
                NULL AS check_week_ending_date,
                LEFT(RTRIM(Eo_eor_employee_address.Addr_Line_1), 50) AS employee_address1,
                LEFT(RTRIM(Eo_eor_employee_address.Addr_Line_2), 50) AS employee_address2,
                LEFT(RTRIM(Eo_eor_employee_address.city), 50) AS employee_city,
                LEFT(RTRIM(Eo_eor_employee_address.state), 2) AS employee_state,
                LEFT(RTRIM(Eo_eor_employee_address.zip), 10) AS employee_zip,
                IIF(DATEPART(Dw, b.work_date) = 7, b.work_date, DATEADD(Dd, 7 - (DATEPART(Dw, b.work_date)), b.work_date)) AS week_ending_date,
                NULL AS tax_rebate,
                (CASE
                   WHEN b.fee_type IS NOT NULL THEN
                     b.fee_type
                   WHEN b.tax_type_overhead_type IS NOT NULL THEN
                     b.tax_type_overhead_type
                   WHEN b.idwc_code IS NOT NULL THEN
                     'WC'
                   WHEN b.iddeduction_type IS NOT NULL THEN
                     'DEDUCTION'
                   ELSE
                     NULL
                 END) AS fringe_code,
                NULL AS is_standard_earnings_flag,
                Cc_overhead_type.Overhead_Type_Id AS idoverhead_type,
                Cc_overhead_type.overhead_type,
                (CASE
                   WHEN b.idfee_type IS NOT NULL THEN
                     Cc_overhead_type.description
                   WHEN b.idtax_type IS NOT NULL THEN
                     b.tax_type_overhead_type
                   WHEN b.idwc_code IS NOT NULL THEN
                     'WC'
                   WHEN b.iddeduction_type IS NOT NULL THEN
                     b.deduction_type_description
                   ELSE
                     ''
                 END) AS overhead_type_description
      FROM      #stt_billings b
      LEFT JOIN CapsPay.Cc_overhead_type ON Cc_overhead_type.Overhead_Type_Id = b.idoverhead_type
      LEFT JOIN CapsPay.Tc_timecard_header ON Tc_timecard_header.Timecard_Header_Id = b.idtimecard_header
                                      AND Tc_timecard_header.Is_Deleted = 0
      LEFT JOIN #tmax_pay_card_gross_billings ON #tmax_pay_card_gross_billings.idtimecard_header = b.idtimecard_header
                                                 AND #tmax_pay_card_gross_billings.work_start_date = b.work_date
                                                 AND #tmax_pay_card_gross_billings.tk1_val = b.tk1_val
      LEFT JOIN #tmax_pay_card_gross_billings_std_earn ON #tmax_pay_card_gross_billings_std_earn.idtimecard_header = b.idtimecard_header
                                                          AND #tmax_pay_card_gross_billings_std_earn.work_start_date = b.work_date
                                                          AND #tmax_pay_card_gross_billings_std_earn.tk1_val = b.tk1_val
      LEFT JOIN #tmax_pay_card_gross_billings_on_tk1 ON #tmax_pay_card_gross_billings_on_tk1.idtimecard_header = b.idtimecard_header
                                                        AND #tmax_pay_card_gross_billings_on_tk1.tk1_val = b.tk1_val
      LEFT JOIN #tmax_pay_card_gross_billings_on_tk1_std_earn ON #tmax_pay_card_gross_billings_on_tk1_std_earn.idtimecard_header = b.idtimecard_header
                                                                 AND #tmax_pay_card_gross_billings_on_tk1_std_earn.tk1_val = b.tk1_val
      LEFT JOIN CapsPay.Ps_pay_sheet ON Ps_pay_sheet.Pay_Sheet_Id = b.idpay_sheet
                                AND Ps_pay_sheet.Is_Deleted = 0
      LEFT JOIN CapsPay.Eo_eor_employee_address ON Eo_eor_employee_address.Eor_Employee_address_Id = Ps_pay_sheet.Eor_Employee_address_Res_Id
      LEFT JOIN CapsPay.Cl_client ON Cl_client.Client_Id = b.idclient
      LEFT JOIN CapsPay.Cl_project ON Cl_project.Project_Id = b.idproject
      LEFT JOIN CapsPay.Cl_client_prod_job_num ON Cl_client_prod_job_num.Client_Prod_Job_Num_Id = Cl_project.Client_Prod_Job_Num_Id
                                          AND Cl_client_prod_job_num.Client_Id = Cl_client.Client_Id
      LEFT JOIN CapsPay.Su_tracking_key_set ON Su_tracking_key_set.Tracking_Key_Set_Id = COALESCE(Cl_project.Tracking_Key_Set_Id, Cl_client.Tracking_Key_Set_Id)
      LEFT JOIN CapsPay.Cl_client_billing_contact ON Cl_client_billing_contact.Client_Id = b.idclient
                                             AND Cl_client_billing_contact.addr_type = 'P'
                                             AND Cl_client_billing_contact.Is_Deleted = 0
      WHERE     (isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
                  OR @P_Eor_Id = b.ideor)
                AND isnull(b.amount, 0) <> 0

	IF OBJECT_ID('tempdb..#client_fringe_mapping') IS NOT NULL
	DROP TABLE #client_fringe_mapping;

	SELECT DISTINCT f.idtimecard_header,f.idtimecard_day,work_start_date,frm.tk1_val,#tmax_pay_card_gross_fringes_std_earn.idpay_card_gross
	INTO #client_fringe_mapping
	FROM      #stt_fringes f
	INNER JOIN CapsPay.Fr_Fringe_Mapping frm ON f.idclient=frm.Client_Id AND frm.Is_Deleted=0
	AND frm.Fr_Fringe_Rule_Id=f.idfr_fringe_rule AND frm.Fr_Fringe_Type_Id=f.idfr_fringe_type AND frm.Tk1_Val=f.tk1_val AND frm.Is_Deleted=0
	INNER JOIN #tmax_pay_card_gross_fringes_std_earn ON #tmax_pay_card_gross_fringes_std_earn.idtimecard_header = f.idtimecard_header
                                                    AND #tmax_pay_card_gross_fringes_std_earn.idtimecard_day = f.idtimecard_day
                                                    AND #tmax_pay_card_gross_fringes_std_earn.tk1_val != f.tk1_val
													AND #tmax_pay_card_gross_fringes_std_earn.tk1_val BETWEEN frm.Tk1_From AND frm.Tk1_To


      INSERT INTO #tworking
                  (ideor,
                   record_type,
                   idpay_card_gross,
                   idpay_card_gross_related,
                   idpay_card,
                   idinvoice,
                   idtimecard_billing,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idtc_fringe,
                   idinvoice_group,
                   idbatch,
                   idbatch_billing,
                   ideor_employee,
                   invoice_number,
                   idclient,
                   client_name,
                   client_cost_code_label,
                   project_name,
                   idproject,
                   invoice_date,
                   work_date,
                   original_work_date,
				   work_state,
                   idcost_code,
                   idcost_group,
                   idcat_type,
                   idfee_type,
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
                   employee_first_name,
                   employee_last_name,
                   employee_middle_initial,
                   employee_name,
                   social_security,
                   formatted_social_security,
                   masked_social_security,
                   idpay_type,
                   pay_type,
                   is_regular_pay,
                   is_ot_pay,
                   rate,
                   regular_unit,
                   regular_amount,
                   overtime_unit,
                   overtime_amount,
                   other_unit,
                   other_amount,
                   reimbursable_unit,
                   reimbursable_amount,
                   earnings_units,
                   earnings_amount,
                   billing_amount,
                   fringe_amount,
                   transaction_amount,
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
                   cattype,
                   catdesc,
                   po_number,
                   custprdno,
                   prddesc,
                   costdesc,
                   empyco,
                   fedid,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone,
                   amount_paid,
                   check_number,
                   check_date,
                   check_week_ending_date,
                   employee_address1,
                   employee_address2,
                   employee_city,
                   employee_state,
                   employee_zip,
                   week_ending_date,
                   tax_rebate,
                   fringe_code,
                   is_standard_earnings_flag,
                   idoverhead_type,
                   overhead_type,
                   overhead_type_description)
      SELECT    f.ideor,
                'Fringe' AS record_type,
                NULL AS idpay_card_gross,
                COALESCE(#tmax_pay_card_gross_fringes_std_earn.idpay_card_gross, clfm.idpay_card_gross, #tmax_pay_card_gross_fringes.idpay_card_gross, #tmax_pay_card_gross_fringes_on_tk1_std_earn.idpay_card_gross,
                #tmax_pay_card_gross_fringes_on_tk1.idpay_card_gross) AS idpay_card_gross_related,
                f.idpay_card AS idpay_card,
                f.idinvoice,
                NULL AS idtimecard_billing,
                f.idtimecard_header,
                f.idtimecard_day,
                f.idpay_sheet,
                f.idtc_fringe,
                f.idinvoice_group,
                f.idbatch,
                NULL AS idbatch_billilng,
                f.ideor_employee,
                f.invoice_num AS invoice_number,
                f.idclient,
                --	f.client_name,
                (CASE
                   WHEN isnull((Cl_client_billing_contact.production_company), '') = '' THEN
                     f.client_name
                   ELSE
                     Cl_client_billing_contact.production_company
                 END) AS client_name,
                (CASE
                   WHEN Su_tracking_key_set.tk1_name IS NULL
                         OR Su_tracking_key_set.tk1_name = '' THEN
                     'Acct Code'
                   ELSE
                     Su_tracking_key_set.tk1_name
                 END) AS client_cost_code_label,
                f.proj_name AS project_name,
                f.idproject,
                f.invoice_date,
                NULL AS work_date,
                NULL AS original_work_date,
				NULL AS work_state,
                NULL AS idcost_code,
                ISNULL(Cl_project.Cost_Group_Id, Cl_client.Cost_Group_Id) AS idcost_group,
                NULL AS idcat_type,
                NULL AS idfee_type,
                LEFT(RTRIM((CASE
                              WHEN isnull((f.tk1_val), '') = '' THEN
                                ''
                              ELSE
                                f.tk1_val
                            END) + (CASE
                                      WHEN isnull((f.tk2_val), '') = '' THEN
                                        ''
                                      ELSE
                                        '|' + f.tk2_val
                                    END) + (CASE
                                              WHEN isnull(f.tk3_val, '') = '' THEN
                                                ''
                                              ELSE
                                                '|' + f.tk3_val
                                            END) + (CASE
                                                      WHEN isnull((f.tk4_val), '') = '' THEN
                                                        ''
                                                      ELSE
                                                        '|' + f.tk4_val
                                                    END) + (CASE
                                                              WHEN isnull((f.tk5_val), '') = '' THEN
                                                                ''
                                                              ELSE
                                                                '|' + f.tk5_val
                                                            END) + (CASE
                                                                      WHEN isnull((f.tk6_val), '') = '' THEN
                                                                        ''
                                                                      ELSE
                                                                        '|' + f.tk6_val
                                                                    END) + (CASE
                                                                              WHEN isnull((f.tk7_val), '') = '' THEN
                                                                                ''
                                                                              ELSE
                                                                                '|' + f.tk7_val
                                                                            END) + (CASE
                                                                                      WHEN isnull((f.tk8_val), '') = '' THEN
                                                                                        ''
                                                                                      ELSE
                                                                                        '|' + f.tk8_val
                                                                                    END) + (CASE
                                                                                              WHEN isnull((f.tk9_val), '') = '' THEN
                                                                                                ''
                                                                                              ELSE
                                                                                                '|' + f.tk9_val
                                                                                            END) + (CASE
                                                                                                      WHEN isnull((f.tk10_val), '') = '' THEN
                                                                                                        ''
                                                                                                      ELSE
                                                                                                        '|' + f.tk10_val
                                                                                                    END)), 100) AS cost_code,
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
                isnull((ISNULL(f.tk1_val_fringe, f.tk1_val)), '') AS tk1_val_fringe,
                NULL AS idScheduleOccupation,
                NULL AS occupation,
                f.idunionlocal,
                LEFT(RTRIM(f.union_description), 50) AS union_name,
                f.pay_card_is_corp AS is_corp,
                LEFT(RTRIM(f.eor_employee_first_name), 45) AS employee_first_name,
                LEFT(RTRIM(f.eor_employee_last_name), 45) AS employee_last_name,
                f.eor_employee_middle_initial AS employee_middle_initial,
                LEFT(RTRIM(f.eor_employee_last_name) + ', '
                     + RTRIM(f.eor_employee_first_name) + (CASE
                                                             WHEN isnull((f.eor_employee_middle_initial), '') = '' THEN
                                                               ''
                                                             ELSE
                                                               ' ' + f.eor_employee_middle_initial
                                                           END), 100) AS employee_name,
                f.eor_employee_ssn AS social_security,
                (CASE
                   WHEN LEN(f.eor_employee_ssn) = 9 THEN
                     concat(LEFT(f.eor_employee_ssn, 3), '-', SUBSTRING(f.eor_employee_ssn, 4, 2), '-', RIGHT(f.eor_employee_ssn, 4))
                   ELSE
                     f.eor_employee_ssn
                 END) AS formatted_social_security,
                (CASE
                   WHEN LEN(f.eor_employee_ssn) = 9 THEN
                     'xxx-xx-' + RIGHT(f.eor_employee_ssn, 4)
                   ELSE
                     f.eor_employee_ssn
                 END) AS masked_social_security,
                NULL AS idpay_type,
                NULL AS pay_type,
                NULL AS is_regular_pay,
                NULL AS is_ot_pay,
                NULL AS rate,
                NULL AS regular_unit,
                NULL AS regular_amount,
                NULL AS overtime_unit,
                NULL AS overtime_amount,
                NULL AS other_unit,
                NULL AS other_unit,
                NULL AS reimbursable_unit,
                NULL AS reimbursable_amount,
                NULL AS earnings_units,
                NULL AS earnings_amount,
                NULL AS billing_amount,
                f.fringe_amount AS fringe_amount,
                f.fringe_amount AS transaction_amount,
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
                   WHEN f.fringe_type_is_vacation = 1 THEN
                     f.fringe_amount
                   ELSE
                     0
                 END) AS vacation_paid,
                NULL AS holiday,
                (CASE
                   WHEN f.fringe_type_is_holiday = 1 THEN
                     f.fringe_amount
                   ELSE
                     0
                 END) AS holiday_paid,
                NULL AS other2,
                NULL AS handling_fee,
                NULL AS cattype,
                NULL AS catdesc,
                f.job_number AS po_number,
                isnull((Cl_client_prod_job_num.prod_job_num), '') AS custprdno,
                isnull((Cl_client_prod_job_num.description), '') AS prddesc,
                NULL AS costdesc,
                LEFT(RTRIM(f.eor_loan_out_corp_name), 40) AS empyco,
                LEFT(RTRIM(f.eor_loan_out_corp_fed_id), 11) AS fedid,
                LEFT(RTRIM(f.office_process_center_name), 50) AS process_center_name,
                LEFT(RTRIM(f.office_addr_line_1), 50) AS pc_addr_line_1,
                LEFT(RTRIM(f.office_addr_line_2), 50) AS pc_addr_line_2,
                LEFT(RTRIM(f.office_addr_city), 50) AS pc_addr_city,
                LEFT(RTRIM(f.office_addr_state), 50) AS pc_addr_state,
                LEFT(RTRIM(f.office_addr_zip), 50) AS pc_addr_zip,
                LEFT(RTRIM(f.office_addr_country), 50) AS pc_country,
                LEFT(RTRIM(f.office_phone), 50) AS pc_phone,
                NULL AS amount_paid,
                NULL AS check_number,
                NULL AS check_date,
                NULL AS check_week_ending_date,
                LEFT(RTRIM(Eo_eor_employee_address.Addr_Line_1), 50) AS employee_address1,
                LEFT(RTRIM(Eo_eor_employee_address.Addr_Line_2), 50) AS employee_address2,
                LEFT(RTRIM(Eo_eor_employee_address.city), 50) AS employee_city,
                LEFT(RTRIM(Eo_eor_employee_address.state), 2) AS employee_state,
                LEFT(RTRIM(Eo_eor_employee_address.zip), 10) AS employee_zip,
                NULL AS week_ending_date,
                NULL AS tax_rebate,
                f.fringe_sub_type AS fringe_code,
                NULL AS is_standard_earnings_flag,
                '' AS idoverhead_type,
                '' AS overhead_type,
                '' AS overhead_type_description
      FROM      #stt_fringes f
      LEFT JOIN CapsPay.Tc_timecard_header ON Tc_timecard_header.Timecard_Header_Id = f.idtimecard_header
                                      AND Tc_timecard_header.Is_Deleted = 0
      LEFT JOIN CapsPay.Tc_timecard_day ON Tc_timecard_day.Timecard_Header_Id = f.idtimecard_header
                                   AND Tc_timecard_day.Timecard_Day_Id = f.idtimecard_day
                                   AND Tc_timecard_day.Is_Deleted = 0
      LEFT JOIN #tmax_pay_card_gross_fringes ON #tmax_pay_card_gross_fringes.idtimecard_header = Tc_timecard_day.Timecard_Header_Id
                                                AND #tmax_pay_card_gross_fringes.idtimecard_day = Tc_timecard_day.Timecard_Day_Id
                                                AND #tmax_pay_card_gross_fringes.work_start_date = Tc_timecard_day.g_date
                                                AND #tmax_pay_card_gross_fringes.tk1_val = f.tk1_val
      LEFT JOIN #tmax_pay_card_gross_fringes_std_earn ON #tmax_pay_card_gross_fringes_std_earn.idtimecard_header = Tc_timecard_day.Timecard_Header_Id
                                                         AND #tmax_pay_card_gross_fringes_std_earn.idtimecard_day = Tc_timecard_day.Timecard_Day_Id
                                                         AND #tmax_pay_card_gross_fringes_std_earn.work_start_date = Tc_timecard_day.g_date
                                                         AND #tmax_pay_card_gross_fringes_std_earn.tk1_val = f.tk1_val
      LEFT JOIN #client_fringe_mapping clfm ON clfm.idtimecard_header = Tc_timecard_day.Timecard_Header_Id
                                                         AND clfm.idtimecard_day = Tc_timecard_day.Timecard_Day_Id
                                                         AND clfm.work_start_date = Tc_timecard_day.g_date
                                                         AND clfm.tk1_val = f.tk1_val
      LEFT JOIN #tmax_pay_card_gross_fringes_on_tk1 ON #tmax_pay_card_gross_fringes_on_tk1.idtimecard_header = Tc_timecard_header.Timecard_Header_Id
                                                       AND #tmax_pay_card_gross_fringes_on_tk1.tk1_val = f.tk1_val
      LEFT JOIN #tmax_pay_card_gross_fringes_on_tk1_std_earn ON #tmax_pay_card_gross_fringes_on_tk1_std_earn.idtimecard_header = Tc_timecard_header.Timecard_Header_Id
                                                                AND #tmax_pay_card_gross_fringes_on_tk1_std_earn.tk1_val = f.tk1_val
      LEFT JOIN CapsPay.Ps_pay_sheet ON Ps_pay_sheet.Pay_Sheet_Id = f.idpay_sheet
                                AND Ps_pay_sheet.Is_Deleted = 0
      LEFT JOIN CapsPay.Eo_eor_employee_address ON Eo_eor_employee_address.Eor_Employee_address_Id = Ps_pay_sheet.Eor_Employee_Address_Res_Id
      LEFT JOIN CapsPay.Cl_client ON Cl_client.Client_Id = f.idclient
      LEFT JOIN CapsPay.Cl_project ON Cl_project.Project_Id = f.idproject
      LEFT JOIN CapsPay.Cl_client_prod_job_num ON Cl_client_prod_job_num.Client_Prod_Job_Num_Id = Cl_project.Client_Prod_Job_Num_Id
                                          AND Cl_client_prod_job_num.Client_Id = Cl_client.Client_Id
      LEFT JOIN CapsPay.Su_tracking_key_set ON Su_tracking_key_set.Tracking_Key_Set_Id = COALESCE(Cl_project.Tracking_Key_Set_Id, Cl_client.Tracking_Key_Set_Id)
      LEFT JOIN CapsPay.Cl_client_billing_contact ON Cl_client_billing_contact.Client_Id = f.idclient
                                             AND Cl_client_billing_contact.addr_type = 'P'
                                             AND Cl_client_billing_contact.Is_Deleted = 0
      WHERE     f.fringe_line_pay_to_employee = 0
                AND (isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
                      OR @P_Eor_Id = f.ideor)

      UPDATE #tworking
      SET    idpay_type = #tworkingearningsclone.idpay_type,
             pay_type = #tworkingearningsclone.pay_type,
             is_regular_pay = #tworkingearningsclone.is_regular_pay,
             is_ot_pay = #tworkingearningsclone.is_ot_pay,
             rate = #tworkingearningsclone.rate,
             is_standard_earnings_flag = #tworkingearningsclone.is_standard_earnings_flag,
             idscheduleoccupation = #tworkingearningsclone.idscheduleoccupation,
             work_date = #tworkingearningsclone.work_date,
             week_ending_date = #tworkingearningsclone.week_ending_date
      FROM   #tworking
             INNER JOIN #tworkingearningsclone ON #tworkingearningsclone.idpay_card_gross = #tworking.idpay_card_gross_related
      WHERE  #tworking.record_type IN('Billing', 'Fringe')
	  

      INSERT INTO #tworking
                  (ideor,
                   record_type,
                   idpay_card_gross,
                   idpay_card_gross_related,
                   idpay_card,
                   idinvoice,
                   idtimecard_billing,
                   idtimecard_header,
                   idtimecard_day,
                   idpay_sheet,
                   idtc_fringe,
                   idinvoice_group,
                   idbatch,
                   idbatch_billing,
                   ideor_employee,
                   invoice_number,
                   idclient,
                   client_name,
                   client_cost_code_label,
                   project_name,
                   idproject,
                   invoice_date,
                   work_date,
                   original_work_date,
				   work_state,
                   idcost_code,
                   idcost_group,
                   idcat_type,
                   idfee_type,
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
                   employee_first_name,
                   employee_last_name,
                   employee_middle_initial,
                   employee_name,
                   social_security,
                   formatted_social_security,
                   masked_social_security,
                   idpay_type,
                   pay_type,
                   is_regular_pay,
                   is_ot_pay,
                   rate,
                   regular_unit,
                   regular_amount,
                   overtime_unit,
                   overtime_amount,
                   other_unit,
                   other_amount,
                   reimbursable_unit,
                   reimbursable_amount,
                   earnings_units,
                   earnings_amount,
                   billing_amount,
                   fringe_amount,
                   transaction_amount,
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
                   cattype,
                   catdesc,
                   po_number,
                   custprdno,
                   prddesc,
                   costdesc,
                   empyco,
                   fedid,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone,
                   amount_paid,
                   check_number,
                   check_date,
                   check_week_ending_date,
                   employee_address1,
                   employee_address2,
                   employee_city,
                   employee_state,
                   employee_zip,
                   week_ending_date,
                   tax_rebate,
                   fringe_code,
                   is_standard_earnings_flag,
                   idoverhead_type,
                   overhead_type,
                   overhead_type_description)
      SELECT    b.ideor,
                'BatchBilling' AS record_type,
                NULL AS idpay_card_gross,
                NULL AS idpay_card_gross_related,
                NULL AS idpay_card,
                b.idinvoice AS idinvoice,
                NULL AS idtimecard_billing,
                NULL AS idtimecard_header,
                NULL AS idtimecard_day,
                NULL AS idpay_sheet,
                NULL AS idtc_fringe,
                b.idinvoice_group AS idinvoice_group,
                b.idbatch AS idbatch,
                b.idbatch_billing AS idbatch_billing,
                NULL AS ideor_employee,
                b.invoice_num AS invoice_number,
                b.idclient,
                (CASE
                   WHEN isnull((Cl_client_billing_contact.production_company), '') = '' THEN
                     b.client_name
                   ELSE
                     Cl_client_billing_contact.production_company
                 END) AS client_name,
                (CASE
                   WHEN Su_tracking_key_set.tk1_name IS NULL
                         OR Su_tracking_key_set.tk1_name = '' THEN
                     'Acct Code'
                   ELSE
                     Su_tracking_key_set.tk1_name
                 END) AS client_cost_code_label,
                b.proj_name AS project_name,
                b.idproject AS idproject,
                b.invoice_date AS invoice_date,
                b.work_date AS work_date,
                b.work_date AS original_work_date,
				NULL as work_state,
                NULL AS idcost_code,
                ISNULL(Cl_project.Cost_Group_Id, Cl_client.Cost_Group_Id) AS idcost_group,
                NULL AS idcat_type,
                NULL AS idfee_type,
                (CASE
                   WHEN isnull((b.tk1_val), '') = '' THEN
                     ''
                   ELSE
                     b.tk1_val
                 END) + (CASE
                           WHEN isnull((b.tk2_val), '') = '' THEN
                             ''
                           ELSE
                             '|' + b.tk2_val
                         END) + (CASE
                                   WHEN isnull((b.tk3_val), '') = '' THEN
                                     ''
                                   ELSE
                                     '|' + b.tk3_val
                                 END) + (CASE
                                           WHEN isnull((b.tk4_val), '') = '' THEN
                                             ''
                                           ELSE
                                             '|' + b.tk4_val
                                         END) + (CASE
                                                   WHEN isnull((b.tk5_val), '') = '' THEN
                                                     ''
                                                   ELSE
                                                     '|' + b.tk5_val
                                                 END) + (CASE
                                                           WHEN isnull((b.tk6_val), '') = '' THEN
                                                             ''
                                                           ELSE
                                                             '|' + b.tk6_val
                                                         END) + (CASE
                                                                   WHEN isnull((b.tk7_val), '') = '' THEN
                                                                     ''
                                                                   ELSE
                                                                     '|' + b.tk7_val
                                                                 END) + (CASE
                                                                           WHEN isnull((b.tk8_val), '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             '|' + b.tk8_val
                                                                         END) + (CASE
                                                                                   WHEN isnull((b.tk9_val), '') = '' THEN
                                                                                     ''
                                                                                   ELSE
                                                                                     '|' + b.tk9_val
                                                                                 END) + (CASE
                                                                                           WHEN isnull((b.tk10_val), '') = '' THEN
                                                                                             ''
                                                                                           ELSE
                                                                                             '|' + b.tk10_val
                                                                                         END) AS cost_code,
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
                isnull((b.tk1_val), '') AS tk1_val_fringe,
                NULL AS idScheduleOccupation,
                NULL AS occupation,
                NULL AS idunionlocal,
                NULL AS union_name,
                NULL AS is_corp,
                NULL AS employee_first_name,
                NULL AS employee_last_name,
                NULL AS employee_middle_initial,
                b.fee_description AS employee_name,
                NULL AS social_security,
                NULL AS formatted_social_security,
                NULL AS masked_social_security,
                NULL AS idpay_type,
                NULL AS pay_type,
                NULL AS is_regular_pay,
                NULL AS is_ot_pay,
                NULL AS rate,
                NULL AS regular_unit,
                NULL AS regular_amount,
                NULL AS overtime_unit,
                NULL AS overtime_amount,
                NULL AS other_unit,
                NULL AS other_unit,
                NULL AS reimbursable_unit,
                NULL AS reimbursable_amount,
                NULL AS earnings_units,
                NULL AS earnings_amount,
                b.amount AS billing_amount,
                NULL AS fringe_amount,
                b.amount AS transaction_amount,
                NULL AS fica,
                NULL AS medicare,
                NULL AS fui,
                NULL AS sui,
                NULL AS wc,
                NULL AS other_tax,
                (CASE
                   WHEN Cc_overhead_type.overhead_type IN('PEN', 'PW') THEN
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
                   WHEN Cc_overhead_type.overhead_type IN('PEN', 'PW') THEN
                     0
                   ELSE
                     b.amount
                 END) AS handling_fee,
                NULL AS cattype,
                NULL AS catdesc,
                b.job_number AS po_number,
                isnull(CONVERT(VARCHAR, Cl_client_prod_job_num.prod_job_num), '') AS custprdno,
                isnull(CONVERT(VARCHAR, Cl_client_prod_job_num.description), '') AS prddesc,
                NULL AS costdesc,
                NULL AS empyco,
                NULL AS fedid,
                b.office_process_center_name AS process_center_name,
                b.office_addr_line_1 AS pc_addr_line_1,
                b.office_addr_line_2 AS pc_addr_line_2,
                b.office_addr_city AS pc_addr_city,
                b.office_addr_state AS pc_addr_state,
                b.office_addr_zip AS pc_addr_zip,
                b.office_addr_country AS pc_country,
                b.office_phone AS pc_phone,
                NULL AS amount_paid,
                NULL AS check_number,
                NULL AS check_date,
                NULL AS check_week_ending_date,
                NULL AS employee_address1,
                NULL AS employee_address2,
                NULL AS employee_city,
                NULL AS employee_state,
                NULL AS employee_zip,
                iif(DATEPART(Dw, b.work_date) = 7, b.work_date, DATEADD(Dd, 7 - (DATEPART(Dw, b.work_date)), b.work_date)) AS week_ending_date,
                NULL AS tax_rebate,
                NULL AS fringe_code,
                NULL AS is_standard_earnings_flag,
                Cc_overhead_type.Overhead_Type_Id AS idoverhead_type,
                Cc_overhead_type.overhead_type,
                Cc_overhead_type.description AS overhead_type_description
      FROM      #stt_batch_billings b
      LEFT JOIN CapsPay.Cc_overhead_type ON Cc_overhead_type.Overhead_Type_Id = b.idoverhead_type
      LEFT JOIN CapsPay.Cl_client ON Cl_client.Client_Id = b.idclient
      LEFT JOIN CapsPay.Cl_project ON Cl_project.Project_Id = b.idproject
      LEFT JOIN CapsPay.Cl_client_prod_job_num ON Cl_client_prod_job_num.Client_Prod_Job_Num_Id = b.idclient_prod_job_num
      LEFT JOIN CapsPay.Su_tracking_key_set ON Su_tracking_key_set.Tracking_Key_Set_Id = ISNULL(Cl_project.Tracking_Key_Set_Id, Cl_client.Tracking_Key_Set_Id)
      LEFT JOIN CapsPay.Cf_fee_type ON Cf_fee_type.Fee_Type_Id = b.idfee_Type
                               AND Cf_fee_type.Is_Deleted = 0
      LEFT JOIN CapsPay.Cl_client_billing_contact ON Cl_client_billing_contact.Client_Id = b.idclient
                                             AND Cl_client_billing_contact.addr_type = 'P'
                                             AND Cl_client_billing_contact.Is_Deleted = 0
      WHERE     (isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
                  OR @P_Eor_Id = b.ideor)
	

      UPDATE #tworking
      SET    idcost_code = Cc_cost_code.Cost_Code_Id,
             idcost_group = Cc_cost_group.Cost_Group_Id,
             idcat_type = Cc_cat_type.Cat_Type_Id,
             occupation = Cc_cost_group_detail.description,
             cattype = isnull(CONVERT(VARCHAR, Cc_cat_type.cat_type), ''),
             catdesc = Cc_cat_type.description,
             costdesc = Cc_cost_code.description
      FROM   #tworking
             INNER JOIN CapsPay.Cc_cost_code ON Cc_cost_code.Eor_Id = #tworking.ideor
                                        AND Cc_cost_code.tk1_val = #tworking.tk1_val
                                        AND Cc_cost_code.Is_Deleted = 0
             INNER JOIN CapsPay.Cc_cost_group ON Cc_cost_group.Eor_Id = #tworking.ideor
                                         AND Cc_cost_group.Cost_Group_id = #tworking.idcost_group
                                         AND Cc_cost_group.acct_type = Cc_cost_code.acct_type
                                         AND Cc_cost_group.Is_Deleted = 0
             INNER JOIN CapsPay.Cc_cat_type ON Cc_cat_type.Eor_Id = #tworking.ideor
                                       AND Cc_cat_type.Is_Deleted = 0
             INNER JOIN CapsPay.Cc_cost_group_detail ON Cc_cost_group_detail.Cost_Group_Id = Cc_cost_group.Cost_Group_Id
                                                AND Cc_cost_group_detail.Cost_Code_Id = Cc_cost_code.Cost_Code_Id
                                                AND Cc_cost_group_detail.Cat_Type_Id = Cc_cat_type.Cat_Type_Id
                                                AND Cc_cost_group_detail.Is_Deleted = 0


     
      UPDATE #tworking
      SET    check_date = Ps_pay_sheet.pay_date,
             check_number = Ps_payment.check_number,
             check_week_ending_date = IIF(DATEPART(Dw, Ps_pay_sheet.pay_date) = 7, Ps_pay_sheet.pay_date, DATEADD(Dd, 7 - (DATEPART(Dw, Ps_pay_sheet.pay_date)), Ps_pay_sheet.pay_date)),
             amount_paid = #tmax_ps_payment.total_paid
      FROM   #tworking
             INNER JOIN #tmax_ps_payment ON #tmax_ps_payment.idpay_sheet = #tworking.idpay_sheet
             INNER JOIN CapsPay.Ps_payment ON Ps_payment.Ps_Payment_Id = #tmax_ps_payment.idps_payment
                                      AND Ps_payment.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_pay_sheet ON Ps_pay_sheet.Pay_Sheet_Id = #tmax_ps_payment.idpay_sheet
                                        AND Ps_pay_sheet.Is_Deleted = 0


      UPDATE #tworking
      SET    check_date = Ps_pay_sheet.pay_date,
             check_number = Ps_payment.check_number,
             check_week_ending_date = iif(DATEPART(Dw, Ps_pay_sheet.pay_date) = 7, Ps_pay_sheet.pay_date, DATEADD(Dd, 7 - (DATEPART(Dw, Ps_pay_sheet.pay_date)), Ps_pay_sheet.pay_date)),
             amount_paid = #tmax_ps_payment.total_paid
      FROM   #tworking
             INNER JOIN CapsPay.Pr_invoice_group ON Pr_invoice_group.Invoice_Group_Id = #tworking.idinvoice_group
                                            AND Pr_invoice_group.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_pay_sheet ON Ps_pay_sheet.Invoice_Group_Id = Pr_invoice_group.Invoice_Group_Id
                                        AND Ps_pay_sheet.Is_Deleted = 0
             INNER JOIN #tmax_ps_payment ON #tmax_ps_payment.idpay_sheet = Ps_pay_sheet.Pay_Sheet_Id
             INNER JOIN CapsPay.Ps_payment ON Ps_payment.Ps_Payment_Id = #tmax_ps_payment.idps_payment
                                      AND Ps_payment.Is_Deleted = 0
      WHERE  #tworking.record_type = 'BatchBilling'

      --
      UPDATE #tworking
      SET    work_date = Tc_Timecard_Gross.work_start_date
      FROM   #tworking
             JOIN CapsPay.tc_timecard_gross ON #tworking.idpay_card_gross_related = Tc_Timecard_Gross.Timecard_Gross_Id
                                       AND #tworking.work_date IS NULL
                                       AND #tworking.idpay_card_gross_related IS NOT NULL


      UPDATE #tworking
      SET    original_work_date = Tc_Timecard_Gross.work_start_date
      FROM   #tworking
             JOIN CapsPay.tc_timecard_gross ON #tworking.idpay_card_gross_related = Tc_Timecard_Gross.Timecard_Gross_Id
                                       AND #tworking.original_work_date IS NULL
                                       AND #tworking.idpay_card_gross_related IS NOT NULL



      UPDATE #tworking
      SET    week_ending_date = 
             iif(DATEPART(Dw, work_date) = 7, work_date, DATEADD(Dd, 7 - (DATEPART(Dw, work_date)), work_date))
      WHERE  week_ending_date IS NULL
             AND work_date IS NOT NULL

	  END TRY

      BEGIN CATCH
           SELECT ERROR_NUMBER() AS Errornumber,
                 ERROR_SEVERITY() AS Errorseverity,
                 ERROR_STATE() AS Errorstate,
                 ERROR_PROCEDURE() AS Errorprocedure,
                 ERROR_LINE() AS Errorline,
                 ERROR_MESSAGE() AS Errormessage;
      END CATCH	 

  END 





