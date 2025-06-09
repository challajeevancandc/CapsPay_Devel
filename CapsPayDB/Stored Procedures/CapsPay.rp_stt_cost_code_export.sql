SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;

GO
CREATE PROCEDURE [CapsPay].[rp_stt_cost_code_export]
    (
        @P_Invoice_Group_Id_From BIGINT,
        @P_Invoice_Group_Id_To   BIGINT,
        @P_Invoice_Id_From       BIGINT,
        @P_Invoice_Id_To         BIGINT,
        @P_Invoice_Number_From   BIGINT,
        @P_Invoice_Number_To     BIGINT,
        @P_Batch_Id_From         BIGINT,
        @P_Batch_Id_To           BIGINT,
        @P_Rpt_Format            VARCHAR(50),
        @P_User_Id               INT,
        @P_Eor_Id                TINYINT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        BEGIN TRY

            DECLARE @Rows VARCHAR(8000);
            DECLARE @Msg VARCHAR(8000);

            IF OBJECT_ID('tempdb..#tMax_ps_payment') IS NOT NULL
                DROP TABLE #tmax_ps_payment;

            IF OBJECT_ID('tempdb..#tMax_pay_card_gross_billings') IS NOT NULL
                DROP TABLE #tmax_pay_card_gross_billings;

            IF OBJECT_ID('tempdb..#tMax_pay_card_gross_billings_std_earn') IS NOT NULL
                DROP TABLE #tmax_pay_card_gross_billings_std_earn;

            IF OBJECT_ID('tempdb..#tMax_pay_card_gross_billings_on_tk1') IS NOT NULL
                DROP TABLE #tmax_pay_card_gross_billings_on_tk1;

            IF OBJECT_ID('tempdb..#tMax_pay_card_gross_billings_on_tk1_std_earn') IS NOT NULL
                DROP TABLE #tmax_pay_card_gross_billings_on_tk1_std_earn;

            IF OBJECT_ID('tempdb..#tMax_pay_card_gross_fringes') IS NOT NULL
                DROP TABLE #tmax_pay_card_gross_fringes;

            IF OBJECT_ID('tempdb..#tMax_pay_card_gross_fringes_std_earn') IS NOT NULL
                DROP TABLE #tmax_pay_card_gross_fringes_std_earn;

            IF OBJECT_ID('tempdb..#tMax_pay_card_gross_fringes_on_tk1') IS NOT NULL
                DROP TABLE #tmax_pay_card_gross_fringes_on_tk1;

            IF OBJECT_ID('tempdb..#tMax_pay_card_gross_fringes_on_tk1_std_earn') IS NOT NULL
                DROP TABLE #tmax_pay_card_gross_fringes_on_tk1_std_earn;

            IF OBJECT_ID('tempdb..#tWorkingEarningsClone') IS NOT NULL
                DROP TABLE #tworkingearningsclone;

            IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
                DROP TABLE #stt_earnings;

            IF OBJECT_ID('tempdb..#stt_billings') IS NOT NULL
                DROP TABLE #stt_billings;

            IF OBJECT_ID('tempdb..#stt_batch_billings') IS NOT NULL
                DROP TABLE #stt_batch_billings;

            IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
                DROP TABLE #stt_fringes;

            -- We need this here because when running report, crystal does a database verify
            -- with all NULL parameters and it takes a long time if this code isn't here
            IF @P_Eor_Id IS NULL
                RETURN;

            -- -----------------------------------------------------------------------------------------------------
            -- To "pushback" and "reprocess" invoices that may have incorrect cost code for billings and fringes
            -- -----------------------------------------------------------------------------------------------------
            SET @Rows = 0;
            SET @Msg = '';

            CREATE TABLE #tmax_ps_payment
                (
                    idpay_sheet  BIGINT,
                    idps_payment BIGINT,
                    total_paid   DECIMAL(18, 2)
                );

            CREATE INDEX Idx_tmax_ps_payment_idpay_sheet
                ON #tmax_ps_payment (idpay_sheet);

            CREATE TABLE #tmax_pay_card_gross_billings
                (
                    idpay_card_gross  BIGINT,
                    idtimecard_header BIGINT,
                    work_start_date   DATE,
                    tk1_val           VARCHAR(20)
                --PRIMARY KEY(idpay_card_gross)
                );

            CREATE TABLE #tmax_pay_card_gross_billings_std_earn
                (
                    idpay_card_gross  BIGINT,
                    idtimecard_header BIGINT,
                    work_start_date   DATE,
                    tk1_val           VARCHAR(20)
                --PRIMARY KEY(idpay_card_gross)
                );

            CREATE TABLE #tmax_pay_card_gross_billings_on_tk1
                (
                    idpay_card_gross  BIGINT,
                    idtimecard_header BIGINT,
                    tk1_val           VARCHAR(20)
                --PRIMARY KEY(idpay_card_gross)
                );

            CREATE TABLE #tmax_pay_card_gross_billings_on_tk1_std_earn
                (
                    idpay_card_gross  BIGINT,
                    idtimecard_header BIGINT,
                    tk1_val           VARCHAR(20)
                --PRIMARY KEY(idpay_card_gross)
                );

            CREATE TABLE #tmax_pay_card_gross_fringes
                (
                    idpay_card_gross  BIGINT,
                    idtimecard_header BIGINT,
                    idtimecard_day    BIGINT,
                    work_start_date   DATE,
                    tk1_val           VARCHAR(20)
                --PRIMARY KEY(idpay_card_gross)
                );

            CREATE TABLE #tmax_pay_card_gross_fringes_std_earn
                (
                    idpay_card_gross  BIGINT,
                    idtimecard_header BIGINT,
                    idtimecard_day    BIGINT,
                    work_start_date   DATE,
                    tk1_val           VARCHAR(20)
                --PRIMARY KEY(idpay_card_gross)
                );

            CREATE TABLE #tmax_pay_card_gross_fringes_on_tk1
                (
                    idpay_card_gross  BIGINT,
                    idtimecard_header BIGINT,
                    tk1_val           VARCHAR(20)
                --PRIMARY KEY(idpay_card_gross)
                );

            CREATE TABLE #tmax_pay_card_gross_fringes_on_tk1_std_earn
                (
                    idpay_card_gross  BIGINT,
                    idtimecard_header BIGINT,
                    tk1_val           VARCHAR(20)
                --PRIMARY KEY(idpay_card_gross)
                );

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
                );

            CREATE INDEX Ix_stt_earnings_idpay_card
                ON #stt_earnings (idpay_card);

            CREATE INDEX Ix_stt_earnings_idpay_sheet
                ON #stt_earnings (idpay_sheet);

            CREATE INDEX Ix_stt_earnings_idx1
                ON #stt_earnings (ideor, idcost_group);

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
                );

            CREATE INDEX Ix_stt_billings_idpay_sheet
                ON #stt_billings (idpay_sheet);

            CREATE INDEX Ix_stt_billings_idtimecard_header
                ON #stt_billings (idtimecard_header);

            CREATE NONCLUSTERED INDEX Ix_stt_billings_idfee_type
                ON #stt_billings (idfee_type)
                INCLUDE (idbatch, tk1_val_fringe);

            CREATE NONCLUSTERED INDEX Ix_stt_billings_idtax_type
                ON #stt_billings (idtax_type)
                INCLUDE (idbatch, tk1_val_fringe);

            CREATE NONCLUSTERED INDEX Ix_stt_billings_idwc_code
                ON #stt_billings (idwc_code)
                INCLUDE (idbatch, tk1_val_fringe);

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
                );

            CREATE INDEX Ix_stt_fringes_idpay_sheet
                ON #stt_fringes (idpay_sheet);

            CREATE INDEX Ix_stt_fringes_idtimecard_header
                ON #stt_fringes (idtimecard_header);

            CREATE INDEX Ix_stt_fringes_idtc_fringe
                ON #stt_fringes (idtc_fringe);

            CREATE INDEX Ix_stt_fringes_idfr_fringe_line
                ON #stt_fringes (idfr_fringe_line);

            CREATE INDEX Ix_stt_fringes_tk1_val
                ON #stt_fringes (tk1_val);

            CREATE INDEX Ix_stt_fringes_tk1_val_fringe
                ON #stt_fringes (tk1_val_fringe);

            CREATE INDEX Ix_stt_fringes_idpay_card
                ON #stt_fringes (idpay_card);

            --CREATE TABLE #tWorking
            --(
            --	recid BIGINT IDENTITY NOT NULL,
            --	ideor BIGINT,
            --	record_type VARCHAR(50),
            --	idpay_card_gross BIGINT,
            --	idpay_card_gross_related BIGINT,
            --	idpay_card BIGINT,
            --	idinvoice BIGINT,
            --	idtimecard_billing BIGINT,
            --	idtimecard_header BIGINT,
            --	idtimecard_day BIGINT,
            --	idpay_sheet BIGINT,
            --	idtc_fringe BIGINT,
            --	idinvoice_group BIGINT,
            --	idbatch BIGINT,
            --	idbatch_billing BIGINT,
            --	ideor_employee BIGINT,
            --	invoice_number VARCHAR(255),
            --	idclient BIGINT,
            --	client_name VARCHAR(100),
            --	client_cost_code_label VARCHAR(50),
            --	project_name VARCHAR(45),
            --	idproject VARCHAR(255),
            --	invoice_date DATE,
            --	work_date DATE,
            --	original_work_date DATE,
            --	idcost_code BIGINT,
            --	idcost_group BIGINT,
            --	idcat_type BIGINT,
            --	idfee_type BIGINT,
            --	cost_code VARCHAR(100),
            --	tk1_val VARCHAR(15),
            --	tk2_val VARCHAR(15),
            --	tk3_val VARCHAR(15),
            --	tk4_val VARCHAR(15),
            --	tk5_val VARCHAR(15),
            --	tk6_val VARCHAR(15),
            --	tk7_val VARCHAR(15),
            --	tk8_val VARCHAR(15),
            --	tk9_val VARCHAR(15),
            --	tk10_val VARCHAR(15),	
            --	tk1_val_fringe VARCHAR(20),
            --	idscheduleoccupation VARCHAR(15),		
            --	occupation VARCHAR(50),
            --	idunionlocal BIGINT,	
            --	union_name VARCHAR(50),
            --	is_corp TINYINT,
            --	employee_first_name VARCHAR(45),
            --	employee_last_name VARCHAR(45),
            --	employee_middle_initial VARCHAR(2),
            --	employee_name VARCHAR(100),
            --	social_security VARCHAR(15),
            --	formatted_social_security VARCHAR(15),
            --	masked_social_security VARCHAR(15),
            --	idpay_type BIGINT,
            --	pay_type VARCHAR(20),
            --	is_regular_pay TINYINT,
            --	is_ot_pay TINYINT,
            --	rate DECIMAL(20,6),
            --	regular_unit DECIMAL(18,2) DEFAULT 0,
            --	regular_amount DECIMAL(18,2) DEFAULT 0,
            --	overtime_unit DECIMAL(18,2) DEFAULT 0,
            --	overtime_amount DECIMAL(18,2) DEFAULT 0,
            --	other_unit DECIMAL(18,2) DEFAULT 0,
            --	other_amount DECIMAL(18,2) DEFAULT 0,
            --	reimbursable_unit DECIMAL(18,2) DEFAULT 0,
            --	reimbursable_amount DECIMAL(18,2) DEFAULT 0,
            --	earnings_units DECIMAL(18,2) DEFAULT 0,
            --	earnings_amount DECIMAL(18,2) DEFAULT 0,
            --	billing_amount DECIMAL(18,2) DEFAULT 0,
            --	fringe_amount DECIMAL(18,2) DEFAULT 0,
            --	transaction_amount DECIMAL(18,2) DEFAULT 0,
            --	fica DECIMAL(18,2) DEFAULT 0,
            --	medicare DECIMAL(18,2) DEFAULT 0,
            --	fui DECIMAL(18,2) DEFAULT 0,
            --	sui DECIMAL(18,2) DEFAULT 0,
            --	wc DECIMAL(18,2) DEFAULT 0,
            --	other_tax DECIMAL(18,2) DEFAULT 0,
            --	phw DECIMAL(18,2) DEFAULT 0,
            --	vacation DECIMAL(18,2) DEFAULT 0,
            --	vacation_paid DECIMAL(18,2) DEFAULT 0,
            --	holiday DECIMAL(18,2) DEFAULT 0,
            --	holiday_paid DECIMAL(18,2) DEFAULT 0,
            --	other2 DECIMAL(18,2) DEFAULT 0,
            --	handling_fee DECIMAL(18,2) DEFAULT 0,
            --	cattype VARCHAR(10),
            --	catdesc VARCHAR(40),
            --	po_number VARCHAR(20),
            --	custprdno VARCHAR(20),
            --	prddesc VARCHAR(40),
            --	costdesc VARCHAR(40),
            --	empyco VARCHAR(40),
            --	fedid VARCHAR(11),	
            --	process_center_name VARCHAR(50),
            --	pc_addr_line_1 VARCHAR(50),
            --	pc_addr_line_2 VARCHAR(50),
            --	pc_addr_city VARCHAR(50),
            --	pc_addr_state VARCHAR(50),
            --	pc_addr_zip VARCHAR(50),
            --	pc_country VARCHAR(50),
            --	pc_phone VARCHAR(50),
            --	amount_paid DECIMAL(18,2),
            --	check_number INT,
            --	check_date DATE,
            --	check_week_ending_date DATE,
            --	employee_address1 VARCHAR(50),
            --	employee_address2 VARCHAR(50),
            --	employee_city VARCHAR(50),
            --	employee_state VARCHAR(2),
            --	employee_zip VARCHAR(10),
            --	week_ending_date DATE,
            --	tax_rebate DECIMAL(18,2),
            --	fringe_code VARCHAR(100),
            --	is_standard_earnings_flag TINYINT,
            --	idoverhead_type BIGINT,
            --	overhead_type VARCHAR(10),
            --	overhead_type_description VARCHAR(40),
            --	PRIMARY KEY (recid)
            --)
            CREATE TABLE #tworkingearningsclone
                (
                    recid                     BIGINT        IDENTITY NOT NULL,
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
                    project_name              VARCHAR(45),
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
                    regular_unit              DECIMAL(18, 2)
                        DEFAULT 0,
                    regular_amount            DECIMAL(18, 2)
                        DEFAULT 0,
                    overtime_unit             DECIMAL(18, 2)
                        DEFAULT 0,
                    overtime_amount           DECIMAL(18, 2)
                        DEFAULT 0,
                    other_unit                DECIMAL(18, 2)
                        DEFAULT 0,
                    other_amount              DECIMAL(18, 2)
                        DEFAULT 0,
                    reimbursable_unit         DECIMAL(18, 2)
                        DEFAULT 0,
                    reimbursable_amount       DECIMAL(18, 2)
                        DEFAULT 0,
                    earnings_units            DECIMAL(18, 2)
                        DEFAULT 0,
                    earnings_amount           DECIMAL(18, 2)
                        DEFAULT 0,
                    billing_amount            DECIMAL(18, 2)
                        DEFAULT 0,
                    fringe_amount             DECIMAL(18, 2)
                        DEFAULT 0,
                    transaction_amount        DECIMAL(18, 2)
                        DEFAULT 0,
                    fica                      DECIMAL(18, 2)
                        DEFAULT 0,
                    medicare                  DECIMAL(18, 2)
                        DEFAULT 0,
                    fui                       DECIMAL(18, 2)
                        DEFAULT 0,
                    sui                       DECIMAL(18, 2)
                        DEFAULT 0,
                    wc                        DECIMAL(18, 2)
                        DEFAULT 0,
                    other_tax                 DECIMAL(18, 2)
                        DEFAULT 0,
                    phw                       DECIMAL(18, 2)
                        DEFAULT 0,
                    vacation                  DECIMAL(18, 2)
                        DEFAULT 0,
                    vacation_paid             DECIMAL(18, 2)
                        DEFAULT 0,
                    holiday                   DECIMAL(18, 2)
                        DEFAULT 0,
                    holiday_paid              DECIMAL(18, 2)
                        DEFAULT 0,
                    other2                    DECIMAL(18, 2)
                        DEFAULT 0,
                    handling_fee              DECIMAL(18, 2)
                        DEFAULT 0,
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
                );

            /*
      EXECUTE [CapsPay].[rp_stt_earnings]
        @P_Eor_Id,--@P_Eor_Id                   TINYINT,
        @P_Invoice_Group_Id_From,--@P_Invoice_Group_Id_From    INT,
        @P_Invoice_Group_Id_To,--@P_Invoice_Group_Id_To      INT,
        @P_Invoice_Id_From,--@P_Invoice_Id_From          INT,
        @P_Invoice_Id_To,--@P_Invoice_Id_To            INT,
        @P_Invoice_Number_From,--@P_Invoice_Number_From      BIGINT,
        @P_Invoice_Number_To,--@P_Invoice_Number_To        BIGINT,
        @P_Batch_Id_From,--@P_Batch_Id_From            INT,
        @P_Batch_Id_To,--@P_Batch_Id_To              INT,
        NULL,--@P_Office_Id_From           INT,
        NULL,--@P_Office_Id_To             INT,
        NULL,--@P_Process_Center_Name_From VARCHAR(45),
        NULL,--@P_Process_Center_Name_To   VARCHAR(45),
        NULL,--@P_Client_Id                VARCHAR(Max),
    NULL,--@P_Project_Id               VARCHAR(Max),
        NULL,--@P_Union_Local_Id_From      INT,
        NULL,--@P_Union_Local_Id_To        INT,
        NULL,--@P_Union_Id_From            VARCHAR(20),
        NULL,--@P_Union_Id_To              VARCHAR(20),
        NULL,--@P_Contract_Id_From         INT,
        NULL,--@P_Contract_Id_To           INT,
        NULL,--@P_Contract_Name_From       VARCHAR(128),
        NULL,--@P_Contract_Name_To         VARCHAR(128),
        NULL,--@P_Invoice_Date_From        DATE,
        NULL,--@P_Invoice_Date_To          DATE,
        NULL,--@P_Check_Date_From          DATE,
        NULL,--@P_Check_Date_To            DATE,
        NULL,--@P_Work_Start_Date_From     DATE,
        NULL,--@P_Work_Start_Date_To       DATE,
        NULL,--@P_Work_State_From          VARCHAR(20),
        NULL,--@P_Work_State_To            VARCHAR(20),
        1--@P_Is_Gtn_Process           BIT

      EXECUTE [CapsPay].[rp_stt_billings]
        @P_Eor_Id,--@P_Eor_Id                   TINYINT,
        @P_Invoice_Group_Id_From,--@P_Invoice_Group_Id_From    INT,
        @P_Invoice_Group_Id_To,--@P_Invoice_Group_Id_To      INT,
        @P_Invoice_Id_From,--@P_Invoice_Id_From          INT,
        @P_Invoice_Id_To,--@P_Invoice_Id_To            INT,
        @P_Invoice_Number_From,--@P_Invoice_Number_From      BIGINT,
        @P_Invoice_Number_To,--@P_Invoice_Number_To        BIGINT,
        @P_Batch_Id_From,--@P_Batch_Id_From            INT,
        @P_Batch_Id_To,--@P_Batch_Id_To              INT,
        NULL,--@P_Office_Id_From           INT,
        NULL,--@P_Office_Id_To             INT,
        NULL,--@P_Process_Center_Name_From VARCHAR(45),
        NULL,--@P_Process_Center_Name_To   VARCHAR(45),
        NULL,--@P_Client_Id           VARCHAR(max),
        NULL,--@P_Project_Id          VARCHAR(max),
        NULL,--@P_Union_Local_Id_From      INT,
        NULL,--@P_Union_Local_Id_To        INT,
        NULL,--@P_Union_Id_From            VARCHAR(20),
        NULL,--@P_Union_Id_To              VARCHAR(20),
        NULL,--@P_Contract_Id_From         INT,
        NULL,--@P_Contract_Id_To           INT,
        NULL,--@P_Contract_Name_From       VARCHAR(128),
        NULL,--@P_Contract_Name_To         VARCHAR(128),
        NULL,--@P_Invoice_Date_From        DATE,
        NULL,--@P_Invoice_Date_To          DATE,
        NULL,--@P_Check_Date_From          DATE,
        NULL,--@P_Check_Date_To            DATE
		1

      EXECUTE [CapsPay].[rp_stt_fringes]
        @P_Eor_Id,--@P_Eor_Id                   TINYINT,
        @P_Invoice_Group_Id_From,--@P_Invoice_Group_Id_From    INT,
        @P_Invoice_Group_Id_To,--@P_Invoice_Group_Id_To      INT,
        @P_Invoice_Id_From,--@P_Invoice_Id_From          INT,
        @P_Invoice_Id_To,--@P_Invoice_Id_To            INT,
        @P_Invoice_Number_From,--@P_Invoice_Number_From      BIGINT,
        @P_Invoice_Number_To,--@P_Invoice_Number_To        BIGINT,
        @P_Batch_Id_From,--@P_Batch_Id_From            INT,
        @P_Batch_Id_To,--@P_Batch_Id_To              INT,
        NULL,--@P_Office_Id_From           INT,
        NULL,--@P_Office_Id_To             INT,
        NULL,--@P_Process_Center_Name_From VARCHAR(45),
        NULL,--@P_Process_Center_Name_To   VARCHAR(45),
        NULL,--@P_Client_Id           VARCHAR(MAX),
        NULL,--@P_Project_Id          VARCHAR(MAX),
        NULL,--@P_Union_Local_Id_From      INT,
        NULL,--@P_Union_Local_Id_To        INT,
        NULL,--@P_Union_Id_From            VARCHAR(20),
        NULL,--@P_Union_Id_To              VARCHAR(20),
        NULL,--@P_Contract_Id_From         INT,
        NULL,--@P_Contract_Id_To           INT,
        NULL,--@P_Contract_Name_From       VARCHAR(128),
        NULL,--@P_Contract_Name_To         VARCHAR(128),
        NULL,--@P_Invoice_Date_From        DATE,
        NULL,--@P_Invoice_Date_To          DATE,
        NULL,--@P_Check_Date_From          DATE,
        NULL--@P_Check_Date_To            DATE

      EXECUTE [CapsPay].[rp_stt_batch_billings]
        @P_Eor_Id,--@P_Eor_Id                   TINYINT,
        @P_Invoice_Group_Id_From,--@P_Invoice_Group_Id_From    BIGINT,
        @P_Invoice_Group_Id_To,--@P_Invoice_Group_Id_To      BIGINT,
        @P_Invoice_Id_From,--@P_Invoice_Id_From          INT,
        @P_Invoice_Id_To,--@P_Invoice_Id_To            INT,
        @P_Invoice_Number_From,--@P_Invoice_Number_From      BIGINT,
        @P_Invoice_Number_To,--@P_Invoice_Number_To        BIGINT,
        @P_Batch_Id_From,--@P_Batch_Id_From            INT,
        @P_Batch_Id_To,--@P_Batch_Id_To              INT,
        NULL,--@P_Office_Id_From           INT,
        NULL,--@P_Office_Id_To             INT,
        NULL,--@P_Process_Center_Name_From VARCHAR(45),
        NULL,--@P_Process_Center_Name_To   VARCHAR(45),
        NULL,--@P_Client_Id           VARCHAR(Max),
        NULL,--@P_Project_Id          VARCHAR(Max),
        NULL,--@P_Invoice_Date_From        DATE,
        NULL--@P_Invoice_Date_To          DATE
		*/


            EXECUTE [CapsPay].[rp_stt_earnings_v3]
                @P_Eor_Id,              --@P_Eor_Id                   TINYINT,
                @P_Invoice_Number_From; --@P_Invoice_Number_From      BIGINT,



            EXECUTE [CapsPay].[rp_stt_billings_v3]
                @P_Eor_Id,              --@P_Eor_Id                   TINYINT,       
                @P_Invoice_Number_From; --@P_Invoice_Number_From      BIGINT,



            EXECUTE [CapsPay].[rp_stt_fringes_v5]
                @P_Eor_Id,              --@P_Eor_Id                   TINYINT,
                @P_Invoice_Number_From; --@P_Invoice_Number_From      BIGINT,



            EXECUTE [CapsPay].[rp_stt_batch_billings_v3]
                @P_Eor_Id,              --@P_Eor_Id                   TINYINT,     
                @P_Invoice_Number_From; --@P_Invoice_Number_From      BIGINT,


            INSERT INTO #tmax_ps_payment
                (
                    idpay_sheet,
                    idps_payment,
                    total_paid
                )
                        SELECT
                                Ps_Payment.Pay_Sheet_Id,
                                MAX(   CASE
                                           WHEN Ps_Payment.Payment_Number = 1
                                               THEN
                                               Ps_Payment.Ps_Payment_Id
                                           ELSE
                                               NULL
                                       END
                                   )                   AS idps_payment,
                                SUM(Ps_Payment.Amount) AS total_paid
                        FROM
                                CapsPay.Ps_Payment
                            INNER JOIN
                                #stt_earnings
                                    ON #stt_earnings.idpay_sheet = Ps_Payment.Pay_Sheet_Id
                                       AND Ps_Payment.Is_Deleted = 0
                        GROUP BY
                                Ps_Payment.Pay_Sheet_Id;

            INSERT INTO #tmax_pay_card_gross_billings
                (
                    idpay_card_gross,
                    idtimecard_header,
                    work_start_date,
                    tk1_val
                )
                        SELECT
                            MAX(idpay_card_gross) AS idpay_card_gross,
                            idtimecard_header,
                            work_start_date,
                            tk1_val
                        FROM
                            #stt_earnings
                        GROUP BY
                            idtimecard_header,
                            work_start_date,
                            tk1_val;

            INSERT INTO #tmax_pay_card_gross_billings_std_earn
                (
                    idpay_card_gross,
                    idtimecard_header,
                    work_start_date,
                    tk1_val
                )
                        SELECT
                            MAX(idpay_card_gross) AS idpay_card_gross,
                            idtimecard_header,
                            work_start_date,
                            tk1_val
                        FROM
                            #stt_earnings
                        WHERE
                            pay_type_is_regular_pay = 1
                            OR pay_type_is_overtime_pay = 1
                        GROUP BY
                            idtimecard_header,
                            work_start_date,
                            tk1_val;

            INSERT INTO #tmax_pay_card_gross_billings_on_tk1
                (
                    idpay_card_gross,
                    idtimecard_header,
                    tk1_val
                )
                        SELECT
                            MAX(idpay_card_gross) AS idpay_card_gross,
                            idtimecard_header,
                            tk1_val
                        FROM
                            #stt_earnings
                        GROUP BY
                            idtimecard_header,
                            tk1_val;

            INSERT INTO #tmax_pay_card_gross_billings_on_tk1_std_earn
                (
                    idpay_card_gross,
                    idtimecard_header,
                    tk1_val
                )
                        SELECT
                            MAX(idpay_card_gross) AS idpay_card_gross,
                            idtimecard_header,
                            tk1_val
                        FROM
                            #stt_earnings
                        WHERE
                            pay_type_is_regular_pay = 1
                            OR pay_type_is_overtime_pay = 1
                        GROUP BY
                            idtimecard_header,
                            tk1_val;

            INSERT INTO #tmax_pay_card_gross_fringes
                (
                    idpay_card_gross,
                    idtimecard_header,
                    idtimecard_day,
                    work_start_date,
                    tk1_val
                )
                        SELECT
                            MAX(idpay_card_gross) AS idpay_card_gross,
                            idtimecard_header,
                            idtimecard_day,
                            work_start_date,
                            tk1_val
                        FROM
                            #stt_earnings
                        GROUP BY
                            idtimecard_header,
                            idtimecard_day,
                            work_start_date,
                            tk1_val;

            INSERT INTO #tmax_pay_card_gross_fringes_std_earn
                (
                    idpay_card_gross,
                    idtimecard_header,
                    idtimecard_day,
                    work_start_date,
                    tk1_val
                )
                        SELECT
                            MAX(idpay_card_gross) AS idpay_card_gross,
                            idtimecard_header,
                            idtimecard_day,
                            work_start_date,
                            tk1_val
                        FROM
                            #stt_earnings
                        WHERE
                            pay_type_is_regular_pay = 1
                            OR pay_type_is_overtime_pay = 1
                        GROUP BY
                            idtimecard_header,
                            idtimecard_day,
                            work_start_date,
                            tk1_val;

            INSERT INTO #tmax_pay_card_gross_fringes_on_tk1
                (
                    idpay_card_gross,
                    idtimecard_header,
                    tk1_val
                )
                        SELECT
                            MAX(idpay_card_gross) AS idpay_card_gross,
                            idtimecard_header,
                            tk1_val
                        FROM
                            #stt_earnings
                        GROUP BY
                            idtimecard_header,
                            tk1_val;

            INSERT INTO #tmax_pay_card_gross_fringes_on_tk1_std_earn
                (
                    idpay_card_gross,
                    idtimecard_header,
                    tk1_val
                )
                        SELECT
                            MAX(idpay_card_gross) AS idpay_card_gross,
                            idtimecard_header,
                            tk1_val
                        FROM
                            #stt_earnings
                        WHERE
                            pay_type_is_regular_pay = 1
                            OR pay_type_is_overtime_pay = 1
                        GROUP BY
                            idtimecard_header,
                            tk1_val;

            INSERT INTO #tworking
                (
                    ideor,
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
                )
                        SELECT
                                e.ideor,
                                'Earnings'                                                                 AS record_type,
                                e.idpay_card_gross,
                                e.idpay_card_gross                                                         AS idpay_card_gross_related,
                                e.idpay_card,
                                e.idinvoice,
                                NULL                                                                       AS idtimecard_billing,
                                e.idtimecard_header                                                        AS idtimecard_header,
                                e.idtimecard_day                                                           AS idtimecard_day,
                                e.idpay_sheet                                                              AS idpay_sheet,
                                NULL                                                                       AS idtc_fringe,
                                e.idinvoice_group,
                                e.idbatch,
                                NULL                                                                       AS idbatch_billing,
                                e.ideor_employee,
                                e.invoice_num                                                              AS invoice_number,
                                e.idclient,
                                --	e.client_name,
                                (CASE
                                     WHEN ISNULL((Cl_Client_Billing_Contact.Production_Company), '') = ''
                                         THEN
                                         e.client_name
                                     ELSE
                                         Cl_Client_Billing_Contact.Production_Company
                                 END
                                )                                                                          AS client_name,
                                (CASE
                                     WHEN Su_Tracking_Key_Set.Tk1_Name IS NULL
                                          OR Su_Tracking_Key_Set.Tk1_Name = ''
                                         THEN
                                         'Acct Code'
                                     ELSE
                                         Su_Tracking_Key_Set.Tk1_Name
                                 END
                                )                                                                          AS client_cost_code_label,
                                e.proj_name                                                                AS project_name,
                                e.idproject,
                                e.invoice_date,
                                e.work_start_date                                                          AS work_date,
                                e.work_start_date                                                          AS original_work_date,
                                -- 	cc.idcost_code AS idcost_code,
                                -- 	cc.idcost_group AS idcost_group,
                                -- 	cc.idcat_type AS idcat_type,
                                NULL                                                                       AS idcost_code,
                                e.idcost_group                                                             AS idcost_group,
                                NULL                                                                       AS idcat_type,
                                NULL                                                                       AS idfee_type,
                                LEFT(RTRIM(   (CASE
                                                   WHEN ISNULL((e.tk1_val), '') = ''
                                                       THEN
                                                       ''
                                                   ELSE
                                                       e.tk1_val
                                               END
                                              ) + (CASE
                                                       WHEN ISNULL((e.tk2_val), '') = ''
                                                           THEN
                                                           ''
                                                       ELSE
                                                           '|' + e.tk2_val
                                                   END
                                                  ) + (CASE
                                                           WHEN ISNULL((e.tk3_val), '') = ''
                                                               THEN
                                                               ''
                                                           ELSE
                                                               '|' + e.tk3_val
                                                       END
                                                      ) + (CASE
                                                               WHEN ISNULL((e.tk4_val), '') = ''
                                                                   THEN
                                                                   ''
                                                               ELSE
                                                                   '|' + e.tk4_val
                                                           END
                                                          ) + (CASE
                                                                   WHEN ISNULL((e.tk5_val), '') = ''
                                                                       THEN
                                                                       ''
                                                                   ELSE
                                                                       '|' + e.tk5_val
                                                               END
                                                              ) + (CASE
                                                                       WHEN ISNULL((e.tk6_val), '') = ''
                                                                           THEN
                                                                           ''
                                                                       ELSE
                                                                           '|' + e.tk6_val
                                                                   END
                                                                  ) + (CASE
                                                                           WHEN ISNULL((e.tk7_val), '') = ''
                                                                               THEN
                                                                               ''
                                                                           ELSE
                                                                               '|' + e.tk7_val
                                                                       END
                                                                      ) + (CASE
                                                                               WHEN ISNULL((e.tk8_val), '') = ''
                                                                                   THEN
                                                                                   ''
                                                                               ELSE
                                                                                   '|' + e.tk8_val
                                                                           END
                                                                          ) + (CASE
                                                                                   WHEN ISNULL((e.tk9_val), '') = ''
                                                                                       THEN
                                                                                       ''
                                                                                   ELSE
                                                                                       '|' + e.tk9_val
                                                                               END
                                                                              ) + (CASE
                                                                                       WHEN ISNULL((e.tk10_val), '') = ''
                                                                                           THEN
                                                                                           ''
                                                                                       ELSE
                                                                                           '|' + e.tk10_val
                                                                                   END
                                                                                  )
                                          ), 100)                                                          AS cost_code,
                                ISNULL((e.tk1_val), '')                                                    AS tk1_val,
                                ISNULL((e.tk2_val), '')                                                    AS tk2_val,
                                ISNULL((e.tk3_val), '')                                                    AS tk3_val,
                                ISNULL((e.tk4_val), '')                                                    AS tk4_val,
                                ISNULL((e.tk5_val), '')                                                    AS tk5_val,
                                ISNULL((e.tk6_val), '')                                                    AS tk6_val,
                                ISNULL((e.tk7_val), '')                                                    AS tk7_val,
                                ISNULL((e.tk8_val), '')                                                    AS tk8_val,
                                ISNULL((e.tk9_val), '')                                                    AS tk9_val,
                                ISNULL((e.tk10_val), '')                                                   AS tk10_val,
                                NULL                                                                       AS tk1_val_fringe,
                                e.idscheduleoccupation,
                                --	cc.cost_group_detail_description AS occupation,
                                NULL                                                                       AS occupation,
                                e.idunionlocal,
                                LEFT(RTRIM(e.union_description), 50)                                       AS union_name,
                                e.pay_card_is_corp                                                         AS is_corp,
                                e.eor_employee_first_name                                                  AS employee_first_name,
                                e.eor_employee_last_name                                                   AS employee_last_name,
                                e.eor_employee_middle_initial                                              AS employee_middle_initial,
                                CONCAT(
                                          e.eor_employee_last_name, ', ', e.eor_employee_first_name,
                                          (CASE
                                               WHEN ISNULL((e.eor_employee_middle_initial), '') = ''
                                                   THEN
                                                   ''
                                               ELSE
                                                   CONCAT(' ', e.eor_employee_middle_initial)
                                           END
                                          )
                                      )                                                                    AS employee_name,
                                e.eor_employee_ssn                                                         AS social_security,
                                (CASE
                                     WHEN LEN(e.eor_employee_ssn) = 9
                                         THEN
                                         CONCAT(
                                                   LEFT(e.eor_employee_ssn, 3), '-', SUBSTRING(e.eor_employee_ssn, 4, 2),
                                                   '-', RIGHT(e.eor_employee_ssn, 4)
                                               )
                                     ELSE
                                         e.eor_employee_ssn
                                 END
                                )                                                                          AS formatted_social_security,
                                (CASE
                                     WHEN LEN(e.eor_employee_ssn) = 9
                                         THEN
                                         CONCAT('xxx-xx-', RIGHT(e.eor_employee_ssn, 4))
                                     ELSE
                                         e.eor_employee_ssn
                                 END
                                )                                                                          AS masked_social_security,
                                e.idpay_type                                                               AS idpay_type,
                                e.pay_type                                                                 AS pay_type,
                                e.pay_type_is_regular_pay                                                  AS is_regular_pay,
                                e.pay_type_is_overtime_pay                                                 AS is_ot_pay,
                                e.calc_rate                                                                AS rate,
                                (CASE
                                     WHEN ISNULL(e.pay_type_is_regular_pay, 0) = 1
                                          AND ISNULL(e.pay_type_is_vacation, 0) <> 1
                                          AND ISNULL(e.pay_type_is_holiday, 0) <> 1
                                         THEN
                                         e.pay_units
                                     ELSE
                                         0
                                 END
                                )                                                                          AS regular_unit,
                                (CASE
                                     WHEN ISNULL(e.pay_type_is_regular_pay, 0) = 1
                                          AND ISNULL(e.pay_type_is_vacation, 0) <> 1
                                          AND ISNULL(e.pay_type_is_holiday, 0) <> 1
                                         THEN
                                         e.pay_amount
                                     ELSE
                                         0
                                 END
                                )                                                                          AS regular_amount,
                                (CASE
                                     WHEN ISNULL(e.pay_type_is_overtime_pay, 0) = 1
                                          AND ISNULL(e.pay_type_is_vacation, 0) <> 1
                                          AND ISNULL(e.pay_type_is_holiday, 0) <> 1
                                         THEN
                                         e.pay_units
                                     ELSE
                                         0
                                 END
                                )                                                                          AS overtime_unit,
                                (CASE
                                     WHEN ISNULL(e.pay_type_is_overtime_pay, 0) = 1
                                          AND ISNULL(e.pay_type_is_vacation, 0) <> 1
                                          AND ISNULL(e.pay_type_is_holiday, 0) <> 1
                                         THEN
                                         e.pay_amount
                                     ELSE
                                         0
                                 END
                                )                                                                          AS overtime_amount,
                                (CASE
                                     WHEN 1 NOT IN (
                                                       e.pay_type_is_regular_pay, e.pay_type_is_overtime_pay,
                                                       e.pay_type_is_vacation, e.pay_type_is_holiday, e.pay_type_is_expense
                                                   )
                                         THEN
                                         e.pay_units
                                     ELSE
                                         0
                                 END
                                )                                                                          AS other_unit,
                                (CASE
                                     WHEN 1 NOT IN (
                                                       e.pay_type_is_regular_pay, e.pay_type_is_overtime_pay,
                                                       e.pay_type_is_vacation, e.pay_type_is_holiday, e.pay_type_is_expense
                                                   )
                                         THEN
                                         e.pay_amount
                                     ELSE
                                         0
                                 END
                                )                                                                          AS other_unit,
                                (CASE
                                     WHEN ISNULL(e.pay_type_is_expense, 0) = 1
                                          AND ISNULL(e.pay_type_is_regular_pay, 0) = 0
                                          AND ISNULL(e.pay_type_is_overtime_pay, 0) = 0
                                         THEN
                                         e.pay_units
                                     ELSE
                                         0
                                 END
                                )                                                                          AS reimbursable_unit,
                                (CASE
                                     WHEN ISNULL(e.pay_type_is_expense, 0) = 1
                                          AND ISNULL(e.pay_type_is_regular_pay, 0) = 0
                                          AND ISNULL(e.pay_type_is_overtime_pay, 0) = 0
                                         THEN
                                         e.pay_amount
                                     ELSE
                                         0
                                 END
                                )                                                                          AS reimbursable_amount,
                                (CASE
                                     WHEN (
                                              ISNULL(e.pay_type_is_regular_pay, 0) = 1
                                              OR ISNULL(e.pay_type_is_overtime_pay, 0) = 1
                                              OR ISNULL(e.pay_type_is_expense, 0) = 1
                                          )
                                          AND
                                              (
                                                  ISNULL(e.pay_type_is_vacation, 0) <> 1
                                                  AND ISNULL(e.pay_type_is_holiday, 0) <> 1
                                              )
                                         THEN
                                         e.pay_units
                                     ELSE
                                         0
                                 END
                                )                                                                          AS earnings_units,
                                (CASE
                                     WHEN (
                                              ISNULL(e.pay_type_is_regular_pay, 0) = 1
                                              OR ISNULL(e.pay_type_is_overtime_pay, 0) = 1
                                              OR ISNULL(e.pay_type_is_expense, 0) = 1
                                          )
                                          AND
                                              (
                                                  ISNULL(e.pay_type_is_vacation, 0) <> 1
                                                  AND ISNULL(e.pay_type_is_holiday, 0) <> 1
                                              )
                                         THEN
                                         e.pay_amount
                                     ELSE
                                         0
                                 END
                                )                                                                          AS earnings_amount,
                                NULL                                                                       AS billing_amount,
                                NULL                                                                       AS fringe_amount,
                                e.pay_amount                                                               AS transaction_amount,
                                NULL                                                                       AS fica,
                                NULL                                                                       AS medicare,
                                NULL                                                                       AS fui,
                                NULL                                                                       AS sui,
                                NULL                                                                       AS wc,
                                NULL                                                                       AS other_tax,
                                NULL                                                                       AS phw,
                                (CASE
                                     WHEN e.pay_type_is_vacation = 1
                                         THEN
                                         e.pay_amount
                                     ELSE
                                         0
                                 END
                                )                                                                          AS vacation,
                                NULL                                                                       AS vacation_paid,
                                (CASE
                                     WHEN e.pay_type_is_holiday = 1
                                         THEN
                                         e.pay_amount
                                     ELSE
                                         0
                                 END
                                )                                                                          AS holiday,
                                NULL                                                                       AS holiday_paid,
                                NULL                                                                       AS other2,
                                NULL                                                                       AS handling_fee,
                                --	IFNULL(cc.cat_type,'') AS cattype,	
                                -- 	cc.cat_type_description AS catdesc,
                                NULL                                                                       AS cattype,
                                NULL                                                                       AS catdesc,
                                e.job_number                                                               AS po_number,
                                ISNULL((Cl_Client_Prod_Job_Num.Prod_Job_Num), '')                          AS custprdno,
                                ISNULL((Cl_Client_Prod_Job_Num.Description), '')                           AS prddesc,
                                --	cc.cost_code_description AS costdesc,
                                NULL                                                                       AS costdesc,
                                LEFT(RTRIM(e.eor_loan_out_corp_name), 40)                                  AS empyco,
                                LEFT(RTRIM(e.eor_loan_out_corp_fed_id), 11)                                AS fedid,
                                LEFT(RTRIM(e.office_process_center_name), 50)                              AS process_center_name,
                                LEFT(RTRIM(e.office_addr_line_1), 50)                                      AS pc_addr_line_1,
                                LEFT(RTRIM(e.office_addr_line_2), 50)                                      AS pc_addr_line_2,
                                LEFT(RTRIM(e.office_addr_city), 50)                                        AS pc_addr_city,
                                LEFT(RTRIM(e.office_addr_state), 50)                                       AS pc_addr_state,
                                LEFT(RTRIM(e.office_addr_zip), 50)                                         AS pc_addr_zip,
                                LEFT(RTRIM(e.office_addr_country), 50)                                     AS pc_country,
                                LEFT(RTRIM(e.office_phone), 50)                                            AS pc_phone,
                                NULL                                                                       AS amount_paid,
                                NULL                                                                       AS check_number,
                                NULL                                                                       AS check_date,
                                NULL                                                                       AS check_week_ending_date,
                                LEFT(RTRIM(Eo_Eor_Employee_Address.Addr_Line_1), 50)                       AS employee_address1,
                                LEFT(RTRIM(Eo_Eor_Employee_Address.Addr_Line_2), 50)                       AS employee_address2,
                                LEFT(RTRIM(Eo_Eor_Employee_Address.City), 50)                              AS employee_city,
                                LEFT(RTRIM(Eo_Eor_Employee_Address.State), 2)                              AS employee_state,
                                LEFT(RTRIM(Eo_Eor_Employee_Address.Zip), 10)                               AS employee_zip,
                                IIF(DATEPART(Dw, e.work_start_date) = 7,
                                    e.work_start_date,
                                    DATEADD(Dd, 7 - (DATEPART(Dw, e.work_start_date)), e.work_start_date)) AS week_ending_date,
                                NULL                                                                       AS tax_rebate,
                                NULL                                                                       AS fringe_code,
                                (CASE
                                     WHEN e.pay_type_is_regular_pay = 1
                                          OR e.pay_type_is_overtime_pay = 1
                                         THEN
                                         1
                                     ELSE
                                         0
                                 END
                                )                                                                          AS is_standard_earnings_flag,
                                ''                                                                         AS idoverhead_type,
                                ''                                                                         AS overhead_type,
                                ''                                                                         AS overhead_type_description
                        FROM
                                #stt_earnings e
                            LEFT JOIN
                                CapsPay.Ps_Pay_Sheet
                                    ON Ps_Pay_Sheet.Pay_Sheet_Id = e.idpay_sheet
                                       AND Ps_Pay_Sheet.Is_Deleted = 0
                            LEFT JOIN
                                CapsPay.Eo_Eor_Employee_Address
                                    ON Eo_Eor_Employee_Address.Eor_Employee_Address_Id = Ps_Pay_Sheet.Eor_Employee_Address_Res_Id
                            LEFT JOIN
                                CapsPay.Cl_Client
                                    ON Cl_Client.Client_Id = e.idclient
                            LEFT JOIN
                                CapsPay.Cl_Project
                                    ON Cl_Project.Project_Id = e.idproject
                            LEFT JOIN
                                CapsPay.Cl_Client_Prod_Job_Num
                                    ON Cl_Client_Prod_Job_Num.Client_Prod_Job_Num_Id = Cl_Project.Client_Prod_Job_Num_Id
                                       AND Cl_Client_Prod_Job_Num.Client_Id = Cl_Client.Client_Id
                            LEFT JOIN
                                CapsPay.Su_Tracking_Key_Set
                                    ON Su_Tracking_Key_Set.Tracking_Key_Set_Id = COALESCE(
                                                                                             Cl_Project.Tracking_Key_Set_Id,
                                                                                             Cl_Client.Tracking_Key_Set_Id
                                                                                         )
                            LEFT JOIN
                                CapsPay.Cl_Client_Billing_Contact
                                    ON Cl_Client_Billing_Contact.Client_Id = e.idclient
                                       AND Cl_Client_Billing_Contact.Addr_Type = 'P'
                                       AND Cl_Client_Billing_Contact.Is_Deleted = 0
                        WHERE
                                (
                                    @P_Eor_Id IS NULL
                                    OR @P_Eor_Id = e.ideor
                                )
                                AND ISNULL(e.pay_amount, 0) <> 0;

            INSERT INTO #tworkingearningsclone
                (
                    ideor,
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
                )
                        SELECT
                            ideor,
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
                        FROM
                            #tworking
                        WHERE
                            record_type = 'Earnings';

            -- SET IDENTITY_INSERT #tWorkingEarningsClone OFF
            -- SELECT * FROM #stt_billings;
            INSERT INTO #tworking
                (
                    ideor,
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
                )
                        SELECT
                                b.ideor,
                                'Billing'                                                   AS record_type,
                                NULL                                                        AS idpay_card_gross,
                                COALESCE(
                                            #tmax_pay_card_gross_billings_std_earn.idpay_card_gross,
                                            #tmax_pay_card_gross_billings.idpay_card_gross,
                                            #tmax_pay_card_gross_billings_on_tk1_std_earn.idpay_card_gross,
                                            #tmax_pay_card_gross_billings_on_tk1.idpay_card_gross
                                        )                                                   AS idpay_card_gross_related,
                                b.idpay_card                                                AS idpay_card,
                                b.idinvoice,
                                b.idtimecard_billing,
                                b.idtimecard_header,
                                NULL                                                        AS idtimecard_day,
                                b.idpay_sheet,
                                NULL                                                        AS idtc_fringe,
                                b.idinvoice_group,
                                b.idbatch,
                                NULL                                                        AS idbatch_billing,
                                b.ideor_employee,
                                b.invoice_num                                               AS invoice_number,
                                b.idclient,
                                                                                                               --	b.client_name,
                                (CASE
                                     WHEN ISNULL((Cl_Client_Billing_Contact.Production_Company), '') = ''
                                         THEN
                                         b.client_name
                                     ELSE
                                         Cl_Client_Billing_Contact.Production_Company
                                 END
                                )                                                           AS client_name,
                                (CASE
                                     WHEN Su_Tracking_Key_Set.Tk1_Name IS NULL
                                          OR Su_Tracking_Key_Set.Tk1_Name = ''
                                         THEN
                                         'Acct Code'
                                     ELSE
                                         Su_Tracking_Key_Set.Tk1_Name
                                 END
                                )                                                           AS client_cost_code_label,
                                b.proj_name                                                 AS project_name,
                                b.idproject,
                                b.invoice_date,
                                b.work_date                                                 AS work_date,
                                b.work_date                                                 AS original_work_date,
                                                                                                               -- 	cc.idcost_code AS idcost_code,
                                                                                                               -- 	cc.idcost_group AS idcost_group,
                                                                                                               -- 	cc.idcat_type AS idcat_type,
                                NULL                                                        AS idcost_code,
                                COALESCE(Cl_Project.Cost_Group_Id, Cl_Client.Cost_Group_Id) AS idcost_group,
                                NULL                                                        AS idcat_type,
                                b.idfee_type                                                AS idfee_type,
                                LEFT(RTRIM(   (CASE
                                                   WHEN ISNULL((b.tk1_val), '') = ''
                                                       THEN
                                                       ''
                                                   ELSE
                                                       b.tk1_val
                                               END
                                              ) + (CASE
                                                       WHEN ISNULL((b.tk2_val), '') = ''
                                                           THEN
                                                           ''
                                                       ELSE
                                                           '|' + b.tk2_val
                                                   END
                                                  ) + (CASE
                                                           WHEN ISNULL((b.tk3_val), '') = ''
                                                               THEN
                                                               ''
                                                           ELSE
                                                               '|' + b.tk3_val
                                                       END
                                                      ) + (CASE
                                                               WHEN ISNULL((b.tk4_val), '') = ''
                                                                   THEN
                                                                   ''
                                                               ELSE
                                                                   '|' + b.tk4_val
                                                           END
                                                          ) + (CASE
                                                                   WHEN ISNULL((b.tk5_val), '') = ''
                                                                       THEN
                                                                       ''
                                                                   ELSE
                                                                       '|' + b.tk5_val
                                                               END
                                                              ) + (CASE
                                                                       WHEN ISNULL((b.tk6_val), '') = ''
                                                                           THEN
                                                                           ''
                                                                       ELSE
                                                                           '|' + b.tk6_val
                                                                   END
                                                                  ) + (CASE
                                                                           WHEN ISNULL((b.tk7_val), '') = ''
                                                                               THEN
                                                                               ''
                                                                           ELSE
                                                                               '|' + b.tk7_val
                                                                       END
                                                                      ) + (CASE
                                                                               WHEN ISNULL((b.tk8_val), '') = ''
                                                                                   THEN
                                                                                   ''
                                                                               ELSE
                                                                                   '|' + b.tk8_val
                                                                           END
                                                                          ) + (CASE
                                                                                   WHEN ISNULL((b.tk9_val), '') = ''
                                                                                       THEN
                                                                                       ''
                                                                                   ELSE
                                                                                       '|' + b.tk9_val
                                                                               END
                                                                              ) + (CASE
                                                                                       WHEN ISNULL((b.tk10_val), '') = ''
                                                                                           THEN
                                                                                           ''
                                                                                       ELSE
                                                                                           '|' + b.tk10_val
                                                                                   END
                                                                                  )
                                          ), 100)                                           AS cost_code,
                                ISNULL((b.tk1_val), '')                                     AS tk1_val,
                                ISNULL((b.tk2_val), '')                                     AS tk2_val,
                                ISNULL((b.tk3_val), '')                                     AS tk3_val,
                                ISNULL((b.tk4_val), '')                                     AS tk4_val,
                                ISNULL((b.tk5_val), '')                                     AS tk5_val,
                                ISNULL((b.tk6_val), '')                                     AS tk6_val,
                                ISNULL((b.tk7_val), '')                                     AS tk7_val,
                                ISNULL((b.tk8_val), '')                                     AS tk8_val,
                                ISNULL((b.tk9_val), '')                                     AS tk9_val,
                                ISNULL((b.tk10_val), '')                                    AS tk10_val,
                                ISNULL((COALESCE(b.tk1_val_fringe, b.tk1_val)), '')         AS tk1_val_fringe, -- per Peter Brennan use COALESCE(b.tk1_val_fringe,b.tk1_val)
                                NULL                                                        AS idScheduleOccupation,
                                                                                                               --	cc.cost_group_detail_description AS occupation,
                                NULL                                                        AS occupation,
                                                                                                               -- 	ax_union_local.idUnionLocal,
                                                                                                               -- 	ax_union_local.description AS union_name,	
                                b.idunionlocal,
                                LEFT(RTRIM(b.union_description), 50)                        AS union_name,
                                b.pay_card_is_corp                                          AS is_corp,
                                LEFT(RTRIM(b.eor_employee_first_name), 45)                  AS employee_first_name,
                                LEFT(RTRIM(b.eor_employee_last_name), 45)                   AS employee_last_name,
                                b.eor_employee_middle_initial                               AS employee_middle_initial,
                                LEFT(RTRIM(CONCAT(
                                                     b.eor_employee_last_name, ', ', b.eor_employee_first_name,
                                                     (CASE
                                                          WHEN ISNULL((b.eor_employee_middle_initial), '') = ''
                                                              THEN
                                                              ''
                                                          ELSE
                                                              CONCAT(' ', b.eor_employee_middle_initial)
                                                      END
                                                     )
                                                 )
                                          ), 100)                                           AS employee_name,
                                b.eor_employee_ssn                                          AS social_security,
                                (CASE
                                     WHEN LEN(b.eor_employee_ssn) = 9
                                         THEN
                                         CONCAT(
                                                   LEFT(b.eor_employee_ssn, 3), '-', SUBSTRING(b.eor_employee_ssn, 4, 2),
                                                   '-', RIGHT(b.eor_employee_ssn, 4)
                                               )
                                     ELSE
                                         b.eor_employee_ssn
                                 END
                                )                                                           AS formatted_social_security,
                                (CASE
                                     WHEN LEN(b.eor_employee_ssn) = 9
                                         THEN
                                         'xxx-xx-' + RIGHT(b.eor_employee_ssn, 4)
                                     ELSE
                                         b.eor_employee_ssn
                                 END
                                )                                                           AS masked_social_security,
                                NULL                                                        AS idpay_type,
                                NULL                                                        AS pay_type,
                                NULL                                                        AS is_regular_pay,
                                NULL                                                        AS is_ot_pay,
                                NULL                                                        AS rate,
                                NULL                                                        AS regular_unit,
                                NULL                                                        AS regular_amount,
                                NULL                                                        AS overtime_unit,
                                NULL                                                        AS overtime_amount,
                                NULL                                                        AS other_unit,
                                NULL                                                        AS other_unit,
                                NULL                                                        AS reimbursable_unit,
                                NULL                                                        AS reimbursable_amount,
                                NULL                                                        AS earnings_units,
                                NULL                                                        AS earnings_amount,
                                b.amount                                                    AS billing_amount,
                                NULL                                                        AS fringe_amount,
                                b.amount                                                    AS transaction_amount,
                                b.er_fica                                                   AS fica,
                                b.er_medicare                                               AS medicare,
                                b.er_futa                                                   AS fui,
                                                                                                               --	b.er_suta AS sui,
                                (CASE
                                     WHEN b.tax_type_mastertax_code IN (
                                                                           'NYMETRO', 'NJERCATASTROPHIC', 'PRSUTA'
                                                                       )
                                         THEN
                                         b.amount
                                     ELSE
                                         b.er_suta
                                 END
                                )                                                           AS sui,
                                b.wc_amount                                                 AS wc,
                                ((CASE
                                      WHEN tax_type_is_employer = 1
                                          THEN
                                          b.tax_amount
                                      ELSE
                                          0
                                  END
                                 ) - (CASE
                                          WHEN b.tax_type_mastertax_code IN (
                                                                                'NYMETRO', 'NJERCATASTROPHIC', 'PRSUTA'
                                                                            )
                                              THEN
                                              b.amount
                                          ELSE
                                              b.er_suta
                                      END
                                     ) - b.er_fica - b.er_medicare - b.er_futa
                                )                                                           AS other_tax,
                                NULL                                                        AS phw,
                                NULL                                                        AS vacation,
                                NULL                                                        AS vacation_paid,
                                NULL                                                        AS holiday,
                                NULL                                                        AS holiday_paid,
                                (CASE
                                     WHEN b.line_type NOT IN (
                                                                 'T', 'W', 'F'
                                                             )
                                         THEN
                                         b.amount
                                     ELSE
                                         0
                                 END
                                )                                                           AS other2,
                                b.fee_amount                                                AS handling_fee,
                                                                                                               -- 	IFNULL(cc.cat_type,'') AS cattype,	
                                                                                                               -- 	cc.cat_type_description AS catdesc,
                                NULL                                                        AS cattype,
                                NULL                                                        AS catdesc,
                                b.job_number                                                AS po_number,
                                ISNULL((Cl_Client_Prod_Job_Num.Prod_Job_Num), '')           AS custprdno,
                                ISNULL((Cl_Client_Prod_Job_Num.Description), '')            AS prddesc,
                                                                                                               --	cc.cost_code_description AS costdesc,
                                NULL                                                        AS costdesc,
                                LEFT(RTRIM(b.eor_loan_out_corp_name), 40)                   AS empyco,
                                LEFT(RTRIM(b.eor_loan_out_corp_fed_id), 11)                 AS fedid,
                                LEFT(RTRIM(b.office_process_center_name), 50)               AS process_center_name,
                                LEFT(RTRIM(b.office_addr_line_1), 50)                       AS pc_addr_line_1,
                                LEFT(RTRIM(b.office_addr_line_2), 50)                       AS pc_addr_line_2,
                                LEFT(RTRIM(b.office_addr_city), 50)                         AS pc_addr_city,
                                LEFT(RTRIM(b.office_addr_state), 50)                        AS pc_addr_state,
                                LEFT(RTRIM(b.office_addr_zip), 50)                          AS pc_addr_zip,
                                LEFT(RTRIM(b.office_addr_country), 50)                      AS pc_country,
                                LEFT(RTRIM(b.office_phone), 50)                             AS pc_phone,
                                NULL                                                        AS amount_paid,
                                NULL                                                        AS check_number,
                                NULL                                                        AS check_date,
                                NULL                                                        AS check_week_ending_date,
                                LEFT(RTRIM(Eo_Eor_Employee_Address.Addr_Line_1), 50)        AS employee_address1,
                                LEFT(RTRIM(Eo_Eor_Employee_Address.Addr_Line_2), 50)        AS employee_address2,
                                LEFT(RTRIM(Eo_Eor_Employee_Address.City), 50)               AS employee_city,
                                LEFT(RTRIM(Eo_Eor_Employee_Address.State), 2)               AS employee_state,
                                LEFT(RTRIM(Eo_Eor_Employee_Address.Zip), 10)                AS employee_zip,
                                                                                                               --(CASE
                                                                                                               --   WHEN DATEPART(dw, b.work_date) IN(0, 1, 2, 3, 4) THEN
                                                                                                               --     DATEADD(DAY, (5 - DATEPART(dw, b.work_date)), b.work_date)
                                                                                                               --   WHEN DATEPART(dw, b.work_date) = 6 THEN
                                                                                                               --     DATEADD(DAY, 6, b.work_date)
                                                                                                               --   ELSE
                                                                                                               --     b.work_date
                                                                                                               -- END) AS week_ending_date,
                                IIF(DATEPART(Dw, b.work_date) = 7,
                                b.work_date,
                                DATEADD(Dd, 7 - (DATEPART(Dw, b.work_date)), b.work_date))  AS week_ending_date,
                                NULL                                                        AS tax_rebate,
                                (CASE
                                     WHEN b.line_type = 'F'
                                         THEN
                                         b.fee_type
                                     WHEN b.line_type = 'T'
                                         THEN
                                         b.tax_type_overhead_type
                                     WHEN b.idwc_code IS NOT NULL
                                         THEN
                                         'WC'
                                     WHEN b.iddeduction_type IS NOT NULL
                                         THEN
                                         'DEDUCTION'
                                     ELSE
                                         NULL
                                 END
                                )                                                           AS fringe_code,
                                NULL                                                        AS is_standard_earnings_flag,
                                Cc_Overhead_Type.Overhead_Type_Id,
                                Cc_Overhead_Type.Overhead_Type,
                                (CASE
                                     WHEN b.idfee_type IS NOT NULL
                                         THEN
                                         Cc_Overhead_Type.Description
                                     WHEN b.idtax_type IS NOT NULL
                                         THEN
                                         b.tax_type_overhead_type
                                     WHEN b.idwc_code IS NOT NULL
                                         THEN
                                         'WC'
                                     WHEN b.iddeduction_type IS NOT NULL
                                         THEN
                                         b.deduction_type_description
                                     ELSE
                                         ''
                                 END
                                )                                                           AS overhead_type_description
                        FROM
                                #stt_billings b
                            LEFT JOIN
                                CapsPay.Cc_Overhead_Type
                                    ON Cc_Overhead_Type.Overhead_Type_Id = b.idoverhead_type
                            LEFT JOIN
                                CapsPay.Tc_Timecard_Header
                                    ON Tc_Timecard_Header.Timecard_Header_Id = b.idtimecard_header
                                       AND Tc_Timecard_Header.Is_Deleted = 0
                            LEFT JOIN
                                #tmax_pay_card_gross_billings
                                    ON #tmax_pay_card_gross_billings.idtimecard_header = b.idtimecard_header
                                       AND #tmax_pay_card_gross_billings.work_start_date = b.work_date
                                       AND #tmax_pay_card_gross_billings.tk1_val = b.tk1_val
                            LEFT JOIN
                                #tmax_pay_card_gross_billings_std_earn
                                    ON #tmax_pay_card_gross_billings_std_earn.idtimecard_header = b.idtimecard_header
                                       AND #tmax_pay_card_gross_billings_std_earn.work_start_date = b.work_date
                                       AND #tmax_pay_card_gross_billings_std_earn.tk1_val = b.tk1_val
                            LEFT JOIN
                                #tmax_pay_card_gross_billings_on_tk1
                                    ON #tmax_pay_card_gross_billings_on_tk1.idtimecard_header = b.idtimecard_header
                                       AND #tmax_pay_card_gross_billings_on_tk1.tk1_val = b.tk1_val
                            LEFT JOIN
                                #tmax_pay_card_gross_billings_on_tk1_std_earn
                                    ON #tmax_pay_card_gross_billings_on_tk1_std_earn.idtimecard_header = b.idtimecard_header
                                       AND #tmax_pay_card_gross_billings_on_tk1_std_earn.tk1_val = b.tk1_val
                            LEFT JOIN
                                CapsPay.Ps_Pay_Sheet
                                    ON Ps_Pay_Sheet.Pay_Sheet_Id = b.idpay_sheet
                                       AND Ps_Pay_Sheet.Is_Deleted = 0
                            LEFT JOIN
                                CapsPay.Eo_Eor_Employee_Address
                                    ON Eo_Eor_Employee_Address.Eor_Employee_Address_Id = Ps_Pay_Sheet.Eor_Employee_Address_Res_Id
                            LEFT JOIN
                                CapsPay.Cl_Client
                                    ON Cl_Client.Client_Id = b.idclient
                            LEFT JOIN
                                CapsPay.Cl_Project
                                    ON Cl_Project.Project_Id = b.idproject
                            LEFT JOIN
                                CapsPay.Cl_Client_Prod_Job_Num
                                    ON Cl_Client_Prod_Job_Num.Client_Prod_Job_Num_Id = Cl_Project.Client_Prod_Job_Num_Id
                                       AND Cl_Client_Prod_Job_Num.Client_Id = Cl_Client.Client_Id
                            LEFT JOIN
                                CapsPay.Su_Tracking_Key_Set
                                    ON Su_Tracking_Key_Set.Tracking_Key_Set_Id = COALESCE(
                                                                                             Cl_Project.Tracking_Key_Set_Id,
                                                                                             Cl_Client.Tracking_Key_Set_Id
                                                                                         )
                            LEFT JOIN
                                CapsPay.Cl_Client_Billing_Contact
                                    ON Cl_Client_Billing_Contact.Client_Id = b.idclient
                                       AND Cl_Client_Billing_Contact.Addr_Type = 'P'
                                       AND Cl_Client_Billing_Contact.Is_Deleted = 0
                        WHERE
                                (
                                    ISNULL(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
                                    OR @P_Eor_Id = b.ideor
                                )
                                AND ISNULL(b.amount, 0) <> 0;

            INSERT INTO #tworking
                (
                    ideor,
                    record_type,
                    -- 	aggregateby,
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
                )
                        SELECT
                                f.ideor,
                                'Fringe'                                                    AS record_type,
                                NULL                                                        AS idpay_card_gross,
                                                                                                               --	tWorkingEarningsClone.idpay_card_gross AS idpay_card_gross_related,
                                COALESCE(
                                            #tmax_pay_card_gross_fringes_std_earn.idpay_card_gross,
                                            #tmax_pay_card_gross_fringes.idpay_card_gross,
                                            #tmax_pay_card_gross_fringes_on_tk1_std_earn.idpay_card_gross,
                                            #tmax_pay_card_gross_fringes_on_tk1.idpay_card_gross
                                        )                                                   AS idpay_card_gross_related,
                                f.idpay_card                                                AS idpay_card,
                                f.idinvoice,
                                NULL                                                        AS idtimecard_billing,
                                f.idtimecard_header,
                                f.idtimecard_day,
                                f.idpay_sheet,
                                f.idtc_fringe,
                                f.idinvoice_group,
                                f.idbatch,
                                NULL                                                        AS idbatch_billilng,
                                f.ideor_employee,
                                f.invoice_num                                               AS invoice_number,
                                f.idclient,
                                                                                                               --	f.client_name,
                                (CASE
                                     WHEN ISNULL((Cl_Client_Billing_Contact.Production_Company), '') = ''
                                         THEN
                                         f.client_name
                                     ELSE
                                         Cl_Client_Billing_Contact.Production_Company
                                 END
                                )                                                           AS client_name,
                                (CASE
                                     WHEN Su_Tracking_Key_Set.Tk1_Name IS NULL
                                          OR Su_Tracking_Key_Set.Tk1_Name = ''
                                         THEN
                                         'Acct Code'
                                     ELSE
                                         Su_Tracking_Key_Set.Tk1_Name
                                 END
                                )                                                           AS client_cost_code_label,
                                f.proj_name                                                 AS project_name,
                                f.idproject,
                                f.invoice_date,
                                NULL                                                        AS work_date,
                                NULL                                                        AS original_work_date,
                                                                                                               -- 	cc.idcost_code as idcost_code,
                                                                                                               -- 	cc.idcost_group as idcost_group,
                                                                                                               -- 	cc.idcat_type as idcat_type,
                                NULL                                                        AS idcost_code,
                                COALESCE(Cl_Project.Cost_Group_Id, Cl_Client.Cost_Group_Id) AS idcost_group,
                                NULL                                                        AS idcat_type,
                                NULL                                                        AS idfee_type,
                                LEFT(RTRIM(   (CASE
                                                   WHEN ISNULL((f.tk1_val), '') = ''
                                                       THEN
                                                       ''
                                                   ELSE
                                                       f.tk1_val
                                               END
                                              ) + (CASE
                                                       WHEN ISNULL((f.tk2_val), '') = ''
                                                           THEN
                                                           ''
                                                       ELSE
                                                           '|' + f.tk2_val
                                                   END
                                                  ) + (CASE
                                                           WHEN ISNULL(f.tk3_val, '') = ''
                                                               THEN
                                                               ''
                                                           ELSE
                                                               '|' + f.tk3_val
                                                       END
                                                      ) + (CASE
                                                               WHEN ISNULL((f.tk4_val), '') = ''
                                                                   THEN
                                                                   ''
                                                               ELSE
                                                                   '|' + f.tk4_val
                                                           END
                                                          ) + (CASE
                                                                   WHEN ISNULL((f.tk5_val), '') = ''
                                                                       THEN
                                                                       ''
                                                                   ELSE
                                                                       '|' + f.tk5_val
                                                               END
                                                              ) + (CASE
                                                                       WHEN ISNULL((f.tk6_val), '') = ''
                                                                           THEN
                                                                           ''
                                                                       ELSE
                                                                           '|' + f.tk6_val
                                                                   END
                                                                  ) + (CASE
                                                                           WHEN ISNULL((f.tk7_val), '') = ''
                                                                               THEN
                                                                               ''
                                                                           ELSE
                                                                               '|' + f.tk7_val
                                                                       END
                                                                      ) + (CASE
                                                                               WHEN ISNULL((f.tk8_val), '') = ''
                                                                                   THEN
                                                                                   ''
                                                                               ELSE
                                                                                   '|' + f.tk8_val
                                                                           END
                                                                          ) + (CASE
                                                                                   WHEN ISNULL((f.tk9_val), '') = ''
                                                                                       THEN
                                                                                       ''
                                                                                   ELSE
                                                                                       '|' + f.tk9_val
                                                                               END
                                                                              ) + (CASE
                                                                                       WHEN ISNULL((f.tk10_val), '') = ''
                                                                                           THEN
                                                                                           ''
                                                                                       ELSE
                                                                                           '|' + f.tk10_val
                                                                                   END
                                                                                  )
                                          ), 100)                                           AS cost_code,
                                ISNULL((f.tk1_val), '')                                     AS tk1_val,
                                ISNULL((f.tk2_val), '')                                     AS tk2_val,
                                ISNULL((f.tk3_val), '')                                     AS tk3_val,
                                ISNULL((f.tk4_val), '')                                     AS tk4_val,
                                ISNULL((f.tk5_val), '')                                     AS tk5_val,
                                ISNULL((f.tk6_val), '')                                     AS tk6_val,
                                ISNULL((f.tk7_val), '')                                     AS tk7_val,
                                ISNULL((f.tk8_val), '')                                     AS tk8_val,
                                ISNULL((f.tk9_val), '')                                     AS tk9_val,
                                ISNULL((f.tk10_val), '')                                    AS tk10_val,
                                ISNULL((COALESCE(f.tk1_val_fringe, f.tk1_val)), '')         AS tk1_val_fringe, -- per Peter Brennan use COALESCE(b.tk1_val_fringe,b.tk1_val)
                                NULL                                                        AS idScheduleOccupation,
                                                                                                               --	cc.cost_group_detail_description AS occupation,
                                NULL                                                        AS occupation,
                                f.idunionlocal,
                                LEFT(RTRIM(f.union_description), 50)                        AS union_name,
                                f.pay_card_is_corp                                          AS is_corp,
                                LEFT(RTRIM(f.eor_employee_first_name), 45)                  AS employee_first_name,
                                LEFT(RTRIM(f.eor_employee_last_name), 45)                   AS employee_last_name,
                                f.eor_employee_middle_initial                               AS employee_middle_initial,
                                LEFT(RTRIM(f.eor_employee_last_name) + ', ' + RTRIM(f.eor_employee_first_name)
                                     + (CASE
                                            WHEN ISNULL((f.eor_employee_middle_initial), '') = ''
                                                THEN
                                                ''
                                            ELSE
                                                ' ' + f.eor_employee_middle_initial
                                        END
                                       ), 100)                                              AS employee_name,
                                f.eor_employee_ssn                                          AS social_security,
                                (CASE
                                     WHEN LEN(f.eor_employee_ssn) = 9
                                         THEN
                                         CONCAT(
                                                   LEFT(f.eor_employee_ssn, 3), '-', SUBSTRING(f.eor_employee_ssn, 4, 2),
                                                   '-', RIGHT(f.eor_employee_ssn, 4)
                                               )
                                     ELSE
                                         f.eor_employee_ssn
                                 END
                                )                                                           AS formatted_social_security,
                                (CASE
                                     WHEN LEN(f.eor_employee_ssn) = 9
                                         THEN
                                         'xxx-xx-' + RIGHT(f.eor_employee_ssn, 4)
                                     ELSE
                                         f.eor_employee_ssn
                                 END
                                )                                                           AS masked_social_security,
                                NULL                                                        AS idpay_type,
                                NULL                                                        AS pay_type,
                                NULL                                                        AS is_regular_pay,
                                NULL                                                        AS is_ot_pay,
                                NULL                                                        AS rate,
                                NULL                                                        AS regular_unit,
                                NULL                                                        AS regular_amount,
                                NULL                                                        AS overtime_unit,
                                NULL                                                        AS overtime_amount,
                                NULL                                                        AS other_unit,
                                NULL                                                        AS other_unit,
                                NULL                                                        AS reimbursable_unit,
                                NULL                                                        AS reimbursable_amount,
                                NULL                                                        AS earnings_units,
                                NULL                                                        AS earnings_amount,
                                NULL                                                        AS billing_amount,
                                f.fringe_amount                                             AS fringe_amount,
                                f.fringe_amount                                             AS transaction_amount,
                                NULL                                                        AS fica,
                                NULL                                                        AS medicare,
                                NULL                                                        AS fui,
                                NULL                                                        AS sui,
                                NULL                                                        AS wc,
                                NULL                                                        AS other_tax,
                                (CASE
                                     WHEN f.fringe_type_is_vacation = 0
                                          AND f.fringe_type_is_holiday = 0
                                         THEN
                                         f.fringe_amount
                                     ELSE
                                         0
                                 END
                                )                                                           AS phw,
                                NULL                                                        AS vacation,
                                (CASE
                                     WHEN f.fringe_type_is_vacation = 1
                                         THEN
                                         f.fringe_amount
                                     ELSE
                                         0
                                 END
                                )                                                           AS vacation_paid,
                                NULL                                                        AS holiday,
                                (CASE
                                     WHEN f.fringe_type_is_holiday = 1
                                         THEN
                                         f.fringe_amount
                                     ELSE
                                         0
                                 END
                                )                                                           AS holiday_paid,
                                NULL                                                        AS other2,
                                NULL                                                        AS handling_fee,
                                                                                                               -- 	IFNULL(cc.cat_type,'') AS cattype,	
                                                                                                               -- 	cc.cat_type_description AS catdesc,
                                NULL                                                        AS cattype,
                                NULL                                                        AS catdesc,
                                f.job_number                                                AS po_number,
                                ISNULL((Cl_Client_Prod_Job_Num.Prod_Job_Num), '')           AS custprdno,
                                ISNULL((Cl_Client_Prod_Job_Num.Description), '')            AS prddesc,
                                                                                                               --	cc.cost_code_description AS costdesc,
                                NULL                                                        AS costdesc,
                                LEFT(RTRIM(f.eor_loan_out_corp_name), 40)                   AS empyco,
                                LEFT(RTRIM(f.eor_loan_out_corp_fed_id), 11)                 AS fedid,
                                LEFT(RTRIM(f.office_process_center_name), 50)               AS process_center_name,
                                LEFT(RTRIM(f.office_addr_line_1), 50)                       AS pc_addr_line_1,
                                LEFT(RTRIM(f.office_addr_line_2), 50)                       AS pc_addr_line_2,
                                LEFT(RTRIM(f.office_addr_city), 50)                         AS pc_addr_city,
                                LEFT(RTRIM(f.office_addr_state), 50)                        AS pc_addr_state,
                                LEFT(RTRIM(f.office_addr_zip), 50)                          AS pc_addr_zip,
                                LEFT(RTRIM(f.office_addr_country), 50)                      AS pc_country,
                                LEFT(RTRIM(f.office_phone), 50)                             AS pc_phone,
                                NULL                                                        AS amount_paid,
                                NULL                                                        AS check_number,
                                NULL                                                        AS check_date,
                                NULL                                                        AS check_week_ending_date,
                                LEFT(RTRIM(Eo_Eor_Employee_Address.Addr_Line_1), 50)        AS employee_address1,
                                LEFT(RTRIM(Eo_Eor_Employee_Address.Addr_Line_2), 50)        AS employee_address2,
                                LEFT(RTRIM(Eo_Eor_Employee_Address.City), 50)               AS employee_city,
                                LEFT(RTRIM(Eo_Eor_Employee_Address.State), 2)               AS employee_state,
                                LEFT(RTRIM(Eo_Eor_Employee_Address.Zip), 10)                AS employee_zip,
                                NULL                                                        AS week_ending_date,
                                NULL                                                        AS tax_rebate,
                                f.fringe_sub_type                                           AS fringe_code,
                                NULL                                                        AS is_standard_earnings_flag,
                                ''                                                          AS idoverhead_type,
                                ''                                                          AS overhead_type,
                                ''                                                          AS overhead_type_description
                        FROM
                                #stt_fringes f
                            LEFT JOIN
                                CapsPay.Tc_Timecard_Header
                                    ON Tc_Timecard_Header.Timecard_Header_Id = f.idtimecard_header
                                       AND Tc_Timecard_Header.Is_Deleted = 0
                            LEFT JOIN
                                CapsPay.Tc_Timecard_Day
                                    ON Tc_Timecard_Day.Timecard_Header_Id = f.idtimecard_header
                                       AND Tc_Timecard_Day.Timecard_Day_Id = f.idtimecard_day
                                       AND Tc_Timecard_Day.Is_Deleted = 0
                            LEFT JOIN
                                #tmax_pay_card_gross_fringes
                                    ON #tmax_pay_card_gross_fringes.idtimecard_header = Tc_Timecard_Day.Timecard_Header_Id
                                       AND #tmax_pay_card_gross_fringes.idtimecard_day = Tc_Timecard_Day.Timecard_Day_Id
                                       AND #tmax_pay_card_gross_fringes.work_start_date = Tc_Timecard_Day.G_Date
                                       AND #tmax_pay_card_gross_fringes.tk1_val = f.tk1_val
                            LEFT JOIN
                                #tmax_pay_card_gross_fringes_std_earn
                                    ON #tmax_pay_card_gross_fringes_std_earn.idtimecard_header = Tc_Timecard_Day.Timecard_Header_Id
                                       AND #tmax_pay_card_gross_fringes_std_earn.idtimecard_day = Tc_Timecard_Day.Timecard_Day_Id
                                       AND #tmax_pay_card_gross_fringes_std_earn.work_start_date = Tc_Timecard_Day.G_Date
                                       AND #tmax_pay_card_gross_fringes_std_earn.tk1_val = f.tk1_val
                            LEFT JOIN
                                #tmax_pay_card_gross_fringes_on_tk1
                                    ON #tmax_pay_card_gross_fringes_on_tk1.idtimecard_header = Tc_Timecard_Header.Timecard_Header_Id
                                       AND #tmax_pay_card_gross_fringes_on_tk1.tk1_val = f.tk1_val
                            LEFT JOIN
                                #tmax_pay_card_gross_fringes_on_tk1_std_earn
                                    ON #tmax_pay_card_gross_fringes_on_tk1_std_earn.idtimecard_header = Tc_Timecard_Header.Timecard_Header_Id
                                       AND #tmax_pay_card_gross_fringes_on_tk1_std_earn.tk1_val = f.tk1_val
                            LEFT JOIN
                                CapsPay.Ps_Pay_Sheet
                                    ON Ps_Pay_Sheet.Pay_Sheet_Id = f.idpay_sheet
                                       AND Ps_Pay_Sheet.Is_Deleted = 0
                            LEFT JOIN
                                CapsPay.Eo_Eor_Employee_Address
                                    ON Eo_Eor_Employee_Address.Eor_Employee_Address_Id = Ps_Pay_Sheet.Eor_Employee_Address_Res_Id
                            LEFT JOIN
                                CapsPay.Cl_Client
                                    ON Cl_Client.Client_Id = f.idclient
                            LEFT JOIN
                                CapsPay.Cl_Project
                                    ON Cl_Project.Project_Id = f.idproject
                            LEFT JOIN
                                CapsPay.Cl_Client_Prod_Job_Num
                                    ON Cl_Client_Prod_Job_Num.Client_Prod_Job_Num_Id = Cl_Project.Client_Prod_Job_Num_Id
                                       AND Cl_Client_Prod_Job_Num.Client_Id = Cl_Client.Client_Id
                            LEFT JOIN
                                CapsPay.Su_Tracking_Key_Set
                                    ON Su_Tracking_Key_Set.Tracking_Key_Set_Id = COALESCE(
                                                                                             Cl_Project.Tracking_Key_Set_Id,
                                                                                             Cl_Client.Tracking_Key_Set_Id
                                                                                         )
                            LEFT JOIN
                                CapsPay.Cl_Client_Billing_Contact
                                    ON Cl_Client_Billing_Contact.Client_Id = f.idclient
                                       AND Cl_Client_Billing_Contact.Addr_Type = 'P'
                                       AND Cl_Client_Billing_Contact.Is_Deleted = 0
                        WHERE
                                f.fringe_line_pay_to_employee = 0
                                AND
                                    (
                                        ISNULL(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
                                        OR @P_Eor_Id = f.ideor
                                    );
            CREATE COLUMNSTORE INDEX IX_CS_#tworking
                ON #tworking (ideor, Tk1_Val, idcost_group, idpay_card_gross_related, record_type);
            UPDATE
                    #tworking
            SET
                    idpay_type = #tworkingearningsclone.idpay_type,
                    pay_type = #tworkingearningsclone.pay_type,
                    is_regular_pay = #tworkingearningsclone.is_regular_pay,
                    is_ot_pay = #tworkingearningsclone.is_ot_pay,
                    rate = #tworkingearningsclone.rate,
                    is_standard_earnings_flag = #tworkingearningsclone.is_standard_earnings_flag,
                    idscheduleoccupation = #tworkingearningsclone.idscheduleoccupation,
                    work_date = #tworkingearningsclone.work_date,
                    week_ending_date = #tworkingearningsclone.week_ending_date
            FROM
                    #tworking
                INNER JOIN
                    #tworkingearningsclone
                        ON #tworkingearningsclone.idpay_card_gross = #tworking.idpay_card_gross_related
            WHERE
                    #tworking.record_type IN (
                                                 'Billing', 'Fringe'
                                             );

            INSERT INTO #tworking
                (
                    ideor,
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
                )
                        SELECT
                                b.ideor,
                                'BatchBilling'                                                    AS record_type,
                                NULL                                                              AS idpay_card_gross,
                                NULL                                                              AS idpay_card_gross_related,
                                NULL                                                              AS idpay_card,
                                b.idinvoice                                                       AS idinvoice,
                                NULL                                                              AS idtimecard_billing,
                                NULL                                                              AS idtimecard_header,
                                NULL                                                              AS idtimecard_day,
                                NULL                                                              AS idpay_sheet,
                                NULL                                                              AS idtc_fringe,
                                b.idinvoice_group                                                 AS idinvoice_group,
                                b.idbatch                                                         AS idbatch,
                                b.idbatch_billing                                                 AS idbatch_billing,
                                NULL                                                              AS ideor_employee,
                                b.invoice_num                                                     AS invoice_number,
                                b.idclient,
                                --	b.client_name AS client_name,
                                (CASE
                                     WHEN ISNULL((Cl_Client_Billing_Contact.Production_Company), '') = ''
                                         THEN
                                         b.client_name
                                     ELSE
                                         Cl_Client_Billing_Contact.Production_Company
                                 END
                                )                                                                 AS client_name,
                                (CASE
                                     WHEN Su_Tracking_Key_Set.Tk1_Name IS NULL
                                          OR Su_Tracking_Key_Set.Tk1_Name = ''
                                         THEN
                                         'Acct Code'
                                     ELSE
                                         Su_Tracking_Key_Set.Tk1_Name
                                 END
                                )                                                                 AS client_cost_code_label,
                                b.proj_name                                                       AS project_name,
                                b.idproject                                                       AS idproject,
                                b.invoice_date                                                    AS invoice_date,
                                b.work_date                                                       AS work_date,
                                b.work_date                                                       AS original_work_date,
                                NULL                                                              AS idcost_code,
                                COALESCE(Cl_Project.Cost_Group_Id, Cl_Client.Cost_Group_Id)       AS idcost_group,
                                NULL                                                              AS idcat_type,
                                NULL                                                              AS idfee_type,
                                (CASE
                                     WHEN ISNULL((b.tk1_val), '') = ''
                                         THEN
                                         ''
                                     ELSE
                                         b.tk1_val
                                 END
                                ) + (CASE
                                         WHEN ISNULL((b.tk2_val), '') = ''
                                             THEN
                                             ''
                                         ELSE
                                             '|' + b.tk2_val
                                     END
                                    ) + (CASE
                                             WHEN ISNULL((b.tk3_val), '') = ''
                                                 THEN
                                                 ''
                                             ELSE
                                                 '|' + b.tk3_val
                                         END
                                        ) + (CASE
                                                 WHEN ISNULL((b.tk4_val), '') = ''
                                                     THEN
                                                     ''
                                                 ELSE
                                                     '|' + b.tk4_val
                                             END
                                            ) + (CASE
                                                     WHEN ISNULL((b.tk5_val), '') = ''
                                                         THEN
                                                         ''
                                                     ELSE
                                                         '|' + b.tk5_val
                                                 END
                                                ) + (CASE
                                                         WHEN ISNULL((b.tk6_val), '') = ''
                                                             THEN
                                                             ''
                                                         ELSE
                                                             '|' + b.tk6_val
                                                     END
                                                    ) + (CASE
                                                             WHEN ISNULL((b.tk7_val), '') = ''
                                                                 THEN
                                                                 ''
                                                             ELSE
                                                                 '|' + b.tk7_val
                                                         END
                                                        ) + (CASE
                                                                 WHEN ISNULL((b.tk8_val), '') = ''
                                                                     THEN
                                                                     ''
                                                                 ELSE
                                                                     '|' + b.tk8_val
                                                             END
                                                            ) + (CASE
                                                                     WHEN ISNULL((b.tk9_val), '') = ''
                                                                         THEN
                                                                         ''
                                                                     ELSE
                                                                         '|' + b.tk9_val
                                                                 END
                                                                ) + (CASE
                                                                         WHEN ISNULL((b.tk10_val), '') = ''
                                                                             THEN
                                                                             ''
                                                                         ELSE
                                                                             '|' + b.tk10_val
                                                                     END
                                                                    )                             AS cost_code,
                                ISNULL((b.tk1_val), '')                                           AS tk1_val,
                                ISNULL((b.tk2_val), '')                                           AS tk2_val,
                                ISNULL((b.tk3_val), '')                                           AS tk3_val,
                                ISNULL((b.tk4_val), '')                                           AS tk4_val,
                                ISNULL((b.tk5_val), '')                                           AS tk5_val,
                                ISNULL((b.tk6_val), '')                                           AS tk6_val,
                                ISNULL((b.tk7_val), '')                                           AS tk7_val,
                                ISNULL((b.tk8_val), '')                                           AS tk8_val,
                                ISNULL((b.tk9_val), '')                                           AS tk9_val,
                                ISNULL((b.tk10_val), '')                                          AS tk10_val,
                                --	NULL AS tk1_val_Fringe,
                                ISNULL((b.tk1_val), '')                                           AS tk1_val_fringe,
                                NULL                                                              AS idScheduleOccupation,
                                --	cc.cost_group_detail_description AS occupation,
                                NULL                                                              AS occupation,
                                NULL                                                              AS idunionlocal,
                                NULL                                                              AS union_name,
                                NULL                                                              AS is_corp,
                                NULL                                                              AS employee_first_name,
                                NULL                                                              AS employee_last_name,
                                NULL                                                              AS employee_middle_initial,
                                b.fee_description                                                 AS employee_name,
                                NULL                                                              AS social_security,
                                NULL                                                              AS formatted_social_security,
                                NULL                                                              AS masked_social_security,
                                NULL                                                              AS idpay_type,
                                NULL                                                              AS pay_type,
                                NULL                                                              AS is_regular_pay,
                                NULL                                                              AS is_ot_pay,
                                NULL                                                              AS rate,
                                NULL                                                              AS regular_unit,
                                NULL                                                              AS regular_amount,
                                NULL                                                              AS overtime_unit,
                                NULL                                                              AS overtime_amount,
                                NULL                                                              AS other_unit,
                                NULL                                                              AS other_unit,
                                NULL                                                              AS reimbursable_unit,
                                NULL                                                              AS reimbursable_amount,
                                NULL                                                              AS earnings_units,
                                NULL                                                              AS earnings_amount,
                                b.amount                                                          AS billing_amount,
                                NULL                                                              AS fringe_amount,
                                b.amount                                                          AS transaction_amount,
                                NULL                                                              AS fica,
                                NULL                                                              AS medicare,
                                NULL                                                              AS fui,
                                NULL                                                              AS sui,
                                NULL                                                              AS wc,
                                NULL                                                              AS other_tax,
                                /*	Manus - treat PEN/PW Fee as PHW */
                                (CASE
                                     WHEN Cc_Overhead_Type.Overhead_Type IN (
                                                                                'PEN', 'PW'
                                                                            )
                                         THEN
                                         b.amount
                                     ELSE
                                         0
                                 END
                                )                                                                 AS phw,
                                NULL                                                              AS vacation,
                                NULL                                                              AS vacation_paid,
                                NULL                                                              AS holiday,
                                NULL                                                              AS holiday_paid,
                                NULL                                                              AS other2,
                                /*	Manus - treat PEN/PW Fee as PHW */
                                (CASE
                                     WHEN Cc_Overhead_Type.Overhead_Type IN (
                                                                                'PEN', 'PW'
                                                                            )
                                         THEN
                                         0
                                     ELSE
                                         b.amount
                                 END
                                )                                                                 AS handling_fee,
                                NULL                                                              AS cattype,
                                NULL                                                              AS catdesc,
                                b.job_number                                                      AS po_number,
                                ISNULL(CONVERT(VARCHAR, Cl_Client_Prod_Job_Num.Prod_Job_Num), '') AS custprdno,
                                ISNULL(CONVERT(VARCHAR, Cl_Client_Prod_Job_Num.Description), '')  AS prddesc,
                                --	cc.cost_group_detail_description AS costdesc,
                                NULL                                                              AS costdesc,
                                NULL                                                              AS empyco,
                                NULL                                                              AS fedid,
                                b.office_process_center_name                                      AS process_center_name,
                                b.office_addr_line_1                                              AS pc_addr_line_1,
                                b.office_addr_line_2                                              AS pc_addr_line_2,
                                b.office_addr_city                                                AS pc_addr_city,
                                b.office_addr_state                                               AS pc_addr_state,
                                b.office_addr_zip                                                 AS pc_addr_zip,
                                b.office_addr_country                                             AS pc_country,
                                b.office_phone                                                    AS pc_phone,
                                NULL                                                              AS amount_paid,
                                NULL                                                              AS check_number,
                                NULL                                                              AS check_date,
                                NULL                                                              AS check_week_ending_date,
                                NULL                                                              AS employee_address1,
                                NULL                                                              AS employee_address2,
                                NULL                                                              AS employee_city,
                                NULL                                                              AS employee_state,
                                NULL                                                              AS employee_zip,
                                IIF(DATEPART(Dw, b.work_date) = 7,
                                b.work_date,
                                DATEADD(Dd, 7 - (DATEPART(Dw, b.work_date)), b.work_date))        AS week_ending_date,
                                NULL                                                              AS tax_rebate,
                                NULL                                                              AS fringe_code,
                                NULL                                                              AS is_standard_earnings_flag,
                                Cc_Overhead_Type.Overhead_Type_Id,
                                Cc_Overhead_Type.Overhead_Type,
                                Cc_Overhead_Type.Description                                      AS overhead_type_description
                        FROM
                                #stt_batch_billings b
                            LEFT JOIN
                                CapsPay.Cc_Overhead_Type
                                    ON Cc_Overhead_Type.Overhead_Type_Id = b.idoverhead_type
                            LEFT JOIN
                                CapsPay.Cl_Client
                                    ON Cl_Client.Client_Id = b.idclient
                            LEFT JOIN
                                CapsPay.Cl_Project
                                    ON Cl_Project.Project_Id = b.idproject
                            LEFT JOIN
                                CapsPay.Cl_Client_Prod_Job_Num
                                    ON Cl_Client_Prod_Job_Num.Client_Prod_Job_Num_Id = b.idclient_prod_job_num
                            LEFT JOIN
                                CapsPay.Su_Tracking_Key_Set
                                    ON Su_Tracking_Key_Set.Tracking_Key_Set_Id = COALESCE(
                                                                                             Cl_Project.Tracking_Key_Set_Id,
                                                                                             Cl_Client.Tracking_Key_Set_Id
                                                                                         )
                            LEFT JOIN
                                CapsPay.Cf_Fee_Type
                                    ON Cf_Fee_Type.Fee_Type_Id = b.idfee_type
                                       AND Cf_Fee_Type.Is_Deleted = 0
                            LEFT JOIN
                                CapsPay.Cl_Client_Billing_Contact
                                    ON Cl_Client_Billing_Contact.Client_Id = b.idclient
                                       AND Cl_Client_Billing_Contact.Addr_Type = 'P'
                                       AND Cl_Client_Billing_Contact.Is_Deleted = 0
                        WHERE
                                (
                                    ISNULL(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
                                    OR @P_Eor_Id = b.ideor
                                );

            UPDATE
                    #tworking
            SET
                    idcost_code = Cc_Cost_Code.Cost_Code_Id,
                    idcost_group = Cc_Cost_Group.Cost_Group_Id,
                    idcat_type = Cc_Cat_Type.Cat_Type_Id,
                    occupation = LEFT(Cc_Cost_Group_Detail.Description, 50),
                    cattype = LEFT(ISNULL(CONVERT(VARCHAR, Cc_Cat_Type.Cat_Type), ''), 10),
                    catdesc = LEFT(ISNULL(Cc_Cat_Type.Description, ''), 40),
                    costdesc = LEFT(ISNULL(Cc_Cost_Code.Description, ''), 40)
            FROM
                    #tworking
                INNER JOIN
                    CapsPay.Cc_Cost_Code
                        ON Cc_Cost_Code.Eor_Id = #tworking.ideor
                           AND Cc_Cost_Code.Tk1_Val = #tworking.tk1_val
                           AND Cc_Cost_Code.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Cc_Cost_Group
                        ON Cc_Cost_Group.Eor_Id = #tworking.ideor
                           AND Cc_Cost_Group.Cost_Group_Id = #tworking.idcost_group
                           AND Cc_Cost_Group.Acct_Type = Cc_Cost_Code.Acct_Type
                           AND Cc_Cost_Group.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Cc_Cat_Type
                        ON Cc_Cat_Type.Eor_Id = #tworking.ideor
                           AND Cc_Cat_Type.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Cc_Cost_Group_Detail
                        ON Cc_Cost_Group_Detail.Cost_Group_Id = Cc_Cost_Group.Cost_Group_Id
                           AND Cc_Cost_Group_Detail.Cost_Code_Id = Cc_Cost_Code.Cost_Code_Id
                           AND Cc_Cost_Group_Detail.Cat_Type_Id = Cc_Cat_Type.Cat_Type_Id
                           AND Cc_Cost_Group_Detail.Is_Deleted = 0;

            UPDATE
                    #tworking
            SET
                    check_date = Ps_Pay_Sheet.Pay_Date,
                    check_number = Ps_Payment.Check_Number,
                    check_week_ending_date = IIF(DATEPART(Dw, Ps_Pay_Sheet.Pay_Date) = 7,
                                                 Ps_Pay_Sheet.Pay_Date,
                                                 DATEADD(
                                                            Dd, 7 - (DATEPART(Dw, Ps_Pay_Sheet.Pay_Date)),
                                                            Ps_Pay_Sheet.Pay_Date
                                                        )),
                    amount_paid = #tmax_ps_payment.total_paid
            FROM
                    #tworking
                INNER JOIN
                    #tmax_ps_payment
                        ON #tmax_ps_payment.idpay_sheet = #tworking.idpay_sheet
                INNER JOIN
                    CapsPay.Ps_Payment
                        ON Ps_Payment.Ps_Payment_Id = #tmax_ps_payment.idps_payment
                           AND Ps_Payment.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Ps_Pay_Sheet
                        ON Ps_Pay_Sheet.Pay_Sheet_Id = #tmax_ps_payment.idpay_sheet
                           AND Ps_Pay_Sheet.Is_Deleted = 0;

            UPDATE
                    #tworking
            SET
                    check_date = Ps_Pay_Sheet.Pay_Date,
                    check_number = Ps_Payment.Check_Number,
                    check_week_ending_date = IIF(DATEPART(Dw, Ps_Pay_Sheet.Pay_Date) = 7,
                                                 Ps_Pay_Sheet.Pay_Date,
                                                 DATEADD(
                                                            Dd, 7 - (DATEPART(Dw, Ps_Pay_Sheet.Pay_Date)),
                                                            Ps_Pay_Sheet.Pay_Date
                                                        )),
                    amount_paid = #tmax_ps_payment.total_paid
            FROM
                    #tworking
                INNER JOIN
                    CapsPay.Pr_Invoice_Group
                        ON Pr_Invoice_Group.Invoice_Group_Id = #tworking.idinvoice_group
                           AND Pr_Invoice_Group.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Ps_Pay_Sheet
                        ON Ps_Pay_Sheet.Invoice_Group_Id = Pr_Invoice_Group.Invoice_Group_Id
                           AND Ps_Pay_Sheet.Is_Deleted = 0
                INNER JOIN
                    #tmax_ps_payment
                        ON #tmax_ps_payment.idpay_sheet = Ps_Pay_Sheet.Pay_Sheet_Id
                INNER JOIN
                    CapsPay.Ps_Payment
                        ON Ps_Payment.Ps_Payment_Id = #tmax_ps_payment.idps_payment
                           AND Ps_Payment.Is_Deleted = 0
            WHERE
                    #tworking.record_type = 'BatchBilling';

            -- 2014-07-31: backfill work_date, original_work_date, week_ending_date to fill in null values
            UPDATE
                    #tworking
            SET
                    work_date = tcg.Work_Start_Date
            FROM
                    #tworking
                JOIN
                    CapsPay.Tc_Timecard_Gross tcg
                        ON #tworking.idpay_card_gross_related = tcg.Timecard_Gross_Id
                           AND #tworking.work_date IS NULL
                           AND #tworking.idpay_card_gross_related IS NOT NULL;

            UPDATE
                    #tworking
            SET
                    original_work_date = tcg.Work_Start_Date
            FROM
                    #tworking
                JOIN
                    CapsPay.Tc_Timecard_Gross tcg
                        ON #tworking.idpay_card_gross_related = tcg.Timecard_Gross_Id
                           AND #tworking.original_work_date IS NULL
                           AND #tworking.idpay_card_gross_related IS NOT NULL;

            UPDATE
                #tworking
            SET
                week_ending_date = IIF(DATEPART(Dw, work_date) = 7,
                                       work_date,
                                       DATEADD(Dd, 7 - (DATEPART(Dw, work_date)), work_date))
            WHERE
                week_ending_date IS NULL
                AND work_date IS NOT NULL;
        END TRY
        BEGIN CATCH
            SELECT
                ERROR_NUMBER()    AS Errornumber,
                ERROR_SEVERITY()  AS Errorseverity,
                ERROR_STATE()     AS Errorstate,
                ERROR_PROCEDURE() AS Errorprocedure,
                ERROR_LINE()      AS Errorline,
                ERROR_MESSAGE()   AS Errormessage;
        END CATCH;

    END;
