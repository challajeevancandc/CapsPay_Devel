SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[rp_stt_cost_code_export_ftv_cpas] @IdInvoice_Group_From VARCHAR(50),
                                                          @IdInvoice_Group_To   VARCHAR(50),
                                                          @IdInvoice_From       VARCHAR(50),
                                                          @IdInvoice_To         VARCHAR(50),
                                                          @Invoice_Number_From  VARCHAR(50),
                                                          @Invoice_Number_To    VARCHAR(50),
                                                          @IdBatch_From         VARCHAR(50),
                                                          @IdBatch_To           VARCHAR(50),
                                                          @prptfmt              VARCHAR(50),
                                                          @PuseRid              BIGINT,
                                                          @peOr                 BIGINT
AS
    SPROC:

  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAYROLL
      --
      -- Description: Returns cost codes
      --
      -- Params:     
      --
      -- Test:        CALL rp_stt_cost_code_export (NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL)	
      --				exec rp_stt_cost_code_export NULL, NULL, NULL, NULL, '1000242943', '1000242943', NULL, NULL, NULL, NULL, '1';	
      --
      --
      /*
      EXEC [dbo].[rp_stt_cost_code_export] 
          NULL, -- idinvoice_group_from
      	NULL, -- idinvoice_group_to
       	NULL, -- idinvoice_from 
       	NULL, -- idinvoice_to
      	'1000246722', -- invoice_number_from
      	'1000246722', -- invoice_number_to 
       	NULL, -- idbatch_from
       	NULL, -- idbatch_to
      	NULL, -- pRptFmt 
      	NULL, -- pUserId
      	1 -- peor
      
      select * from #tWorking;
      
      */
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

      --IF EXISTS(SELECT * FROM dbo.sysobjects WHERE id = object_id(N'#tWorking') AND OBJECTPROPERTY(id,N'ISUSERTABLE') = 1)
      --   DROP TABLE   #tWorking
      --  IF EXISTS(SELECT * FROM dbo.sysobjects WHERE id = object_id(N'tWorkingEarningsClone') AND OBJECTPROPERTY(id,N'ISUSERTABLE') = 1)
      --     DROP TABLE   tWorkingEarningsClone
      --  IF EXISTS(SELECT * FROM dbo.sysobjects WHERE id = object_id(N'tWorkingClone') AND OBJECTPROPERTY(id,N'ISUSERTABLE') = 1)
      --     DROP TABLE   tWorkingClone
      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF @peOr IS NULL
        RETURN

      -- select pay_amount from pc_pay_card_gross where idpay_card_gross='64960499'
      -- -----------------------------------------------------------------------------
      -- -----------------------------------------------------------------------------------------------------
      -- To "pushback" and "reprocess" invoices that may have incorrect cost code for billings and fringes
      -- -----------------------------------------------------------------------------------------------------
      -- Will only work for one invoice.  So I'm using the invoice_number_from parameter.
      SET @Rows = 0
      SET @msg =''

      EXECUTE usp_remap_tk1_val_fringe
        @Invoice_Number_From,
        1,
        @Rows,
        @msg

      -- select @rows, @msg
      -- ;
      -- -----------------------------------------------------------------------------------------------------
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

      EXECUTE rp_stt_earnings_ftv_cpas
        @peOr,
        @IdInvoice_Group_From,
        @IdInvoice_Group_To,
        @IdInvoice_From,
        @IdInvoice_To,
        @Invoice_Number_From,
        @Invoice_Number_To,
        @IdBatch_From,
        @IdBatch_To,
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
        NULL,
        NULL,
        NULL,
        NULL,
        NULL,
        NULL

      EXECUTE rp_stt_billings_ftv_cpas
        @peOr,
        @IdInvoice_Group_From,
        @IdInvoice_Group_To,
        @IdInvoice_From,
        @IdInvoice_To,
        @Invoice_Number_From,
        @Invoice_Number_To,
        @IdBatch_From,
        @IdBatch_To,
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
        NULL,
        NULL

      EXECUTE rp_stt_fringes_v2
        @peOr,
        @IdInvoice_Group_From,
        @IdInvoice_Group_To,
        @IdInvoice_From,
        @IdInvoice_To,
        @Invoice_Number_From,
        @Invoice_Number_To,
        @IdBatch_From,
        @IdBatch_To,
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
        NULL,
        NULL

      EXECUTE rp_stt_batch_billings
        @peOr,
        @IdInvoice_Group_From,
        @IdInvoice_Group_To,
        @IdInvoice_From,
        @IdInvoice_To,
        @Invoice_Number_From,
        @Invoice_Number_To,
        @IdBatch_From,
        @IdBatch_To,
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

      INSERT INTO #tmax_ps_payment
                  (idpay_sheet,
                   idps_payment,
                   total_paid)
      SELECT     Ps_payment.idpay_sheet,
                 MAX(CASE
                       WHEN Ps_payment.payment_number = 1 THEN
                         Ps_payment.idps_payment
                       ELSE
                         NULL
                     END) AS idps_payment,
                 SUM(Ps_payment.amount) AS total_paid
      FROM       Ps_payment
      INNER JOIN #stt_earnings ON #stt_earnings.idpay_sheet = Ps_payment.idpay_sheet
                                  AND Ps_payment.deleted = 0
      GROUP      BY
        Ps_payment.idpay_sheet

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
                   WHEN isnull((Cl_client_billing_contact.production_company), '') = '' THEN
                     e.client_name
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
                e.proj_name AS project_name,
                e.idproject,
                e.invoice_date,
                e.work_start_date AS work_date,
                e.work_start_date AS original_work_date,
                -- 	cc.idcost_code AS idcost_code,
                -- 	cc.idcost_group AS idcost_group,
                -- 	cc.idcat_type AS idcat_type,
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
                --	cc.cost_group_detail_description AS occupation,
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
                --	IFNULL(cc.cat_type,'') AS cattype,	
                -- 	cc.cat_type_description AS catdesc,
                NULL AS cattype,
                NULL AS catdesc,
                e.job_number AS po_number,
                isnull((Cl_client_prod_job_num.prod_job_num), '') AS custprdno,
                isnull((Cl_client_prod_job_num.description), '') AS prddesc,
                --	cc.cost_code_description AS costdesc,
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
                LEFT(RTRIM(Eo_eor_employee_address.address_1), 50) AS employee_address1,
                LEFT(RTRIM(Eo_eor_employee_address.address_2), 50) AS employee_address2,
                LEFT(RTRIM(Eo_eor_employee_address.city), 50) AS employee_city,
                LEFT(RTRIM(Eo_eor_employee_address.state), 2) AS employee_state,
                LEFT(RTRIM(Eo_eor_employee_address.zip), 10) AS employee_zip,
                /*	(CASE WHEN DATEPART(dw, e.work_start_date) IN(0,1,2,3,4) THEN DATEADD(DAY,(5 - DATEPART(dw, e.work_start_date)),e.work_start_date)
                   WHEN DATEPART(dw, e.work_start_date) = 6 THEN DATEADD(DAY,6,e.work_start_date)
                   ELSE e.work_start_date 
                   END) AS week_ending_date,*/
                --DATEADD(dd, 7 - (DATEPART(dw, e.work_start_date)), e.work_start_date) AS week_ending_date,
                iif(DATEPART(Dw, e.work_start_date) = 7, e.work_start_date, DATEADD(Dd, 7 - (DATEPART(Dw, e.work_start_date)), e.work_start_date)) AS week_ending_date,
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
      LEFT JOIN Ps_pay_sheet ON Ps_pay_sheet.idpay_sheet = e.idpay_sheet
                                AND Ps_pay_sheet.deleted = 0
      LEFT JOIN Eo_eor_employee_address ON Eo_eor_employee_address.ideor_employee_address = Ps_pay_sheet.ideor_employee_address_res
      LEFT JOIN Cl_client ON Cl_client.idclient = e.idclient
      LEFT JOIN Cl_project ON Cl_project.idproject = e.idproject
      LEFT JOIN Cl_client_prod_job_num ON Cl_client_prod_job_num.idclient_prod_job_num = Cl_project.idclient_prod_job_num
                                          AND Cl_client_prod_job_num.idclient = Cl_client.idclient
      LEFT JOIN Su_tracking_key_set ON Su_tracking_key_set.idtracking_key_set = COALESCE(Cl_project.idtracking_key_set, Cl_client.idtracking_key_set)
      LEFT JOIN Cl_client_billing_contact ON Cl_client_billing_contact.idclient = e.idclient
                                             AND Cl_client_billing_contact.addr_type = 'P'
                                             AND Cl_client_billing_contact.deleted = 0
      WHERE     (isnull(CONVERT(VARCHAR, @peOr), '') = ''
                  OR @peOr = e.ideor)
                AND isnull(e.pay_amount, 0) <> 0 -- and e.idpay_card_gross='64960499'

      -- select * from #stt_earnings
      --  SELECT TOP 0 * INTO #tWorkingEarningsClone FROM #tWorking
      -- SET IDENTITY_INSERT #tWorkingEarningsClone ON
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

      -- SET IDENTITY_INSERT #tWorkingEarningsClone OFF
      -- SELECT * FROM #stt_billings;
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
                --	b.client_name,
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
                -- 	cc.idcost_code AS idcost_code,
                -- 	cc.idcost_group AS idcost_group,
                -- 	cc.idcat_type AS idcat_type,
                NULL AS idcost_code,
                COALESCE(Cl_project.idcost_group, Cl_client.idcost_group) AS idcost_group,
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
                isnull((COALESCE(b.tk1_val_fringe, b.tk1_val)), '') AS tk1_val_fringe,-- per Peter Brennan use COALESCE(b.tk1_val_fringe,b.tk1_val)
                NULL AS idScheduleOccupation,
                --	cc.cost_group_detail_description AS occupation,
                NULL AS occupation,
                -- 	ax_union_local.idUnionLocal,
                -- 	ax_union_local.description AS union_name,	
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
                --	b.er_suta AS sui,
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
                -- 	IFNULL(cc.cat_type,'') AS cattype,	
                -- 	cc.cat_type_description AS catdesc,
                NULL AS cattype,
                NULL AS catdesc,
                b.job_number AS po_number,
                isnull((Cl_client_prod_job_num.prod_job_num), '') AS custprdno,
                isnull((Cl_client_prod_job_num.description), '') AS prddesc,
                --	cc.cost_code_description AS costdesc,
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
                LEFT(RTRIM(Eo_eor_employee_address.address_1), 50) AS employee_address1,
                LEFT(RTRIM(Eo_eor_employee_address.address_2), 50) AS employee_address2,
                LEFT(RTRIM(Eo_eor_employee_address.city), 50) AS employee_city,
                LEFT(RTRIM(Eo_eor_employee_address.state), 2) AS employee_state,
                LEFT(RTRIM(Eo_eor_employee_address.zip), 10) AS employee_zip,
                --(CASE
                --   WHEN DATEPART(dw, b.work_date) IN(0, 1, 2, 3, 4) THEN
                --     DATEADD(DAY, (5 - DATEPART(dw, b.work_date)), b.work_date)
                --   WHEN DATEPART(dw, b.work_date) = 6 THEN
                --     DATEADD(DAY, 6, b.work_date)
                --   ELSE
                --     b.work_date
                -- END) AS week_ending_date,
                iif(DATEPART(Dw, b.work_date) = 7, b.work_date, DATEADD(Dd, 7 - (DATEPART(Dw, b.work_date)), b.work_date)) AS week_ending_date,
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
                Cc_overhead_type.idoverhead_type,
                Cc_overhead_type.overhead_type,
                --	cc_overhead_type.description AS overhead_type_description	 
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
      LEFT JOIN Cc_overhead_type ON Cc_overhead_type.idoverhead_type = b.idoverhead_type
      LEFT JOIN Tc_timecard_header ON Tc_timecard_header.idtimecard_header = b.idtimecard_header
                                      AND Tc_timecard_header.deleted = 0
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
      LEFT JOIN Ps_pay_sheet ON Ps_pay_sheet.idpay_sheet = b.idpay_sheet
                                AND Ps_pay_sheet.deleted = 0
      LEFT JOIN Eo_eor_employee_address ON Eo_eor_employee_address.ideor_employee_address = Ps_pay_sheet.ideor_employee_address_res
      LEFT JOIN Cl_client ON Cl_client.idclient = b.idclient
      LEFT JOIN Cl_project ON Cl_project.idproject = b.idproject
      LEFT JOIN Cl_client_prod_job_num ON Cl_client_prod_job_num.idclient_prod_job_num = Cl_project.idclient_prod_job_num
                                          AND Cl_client_prod_job_num.idclient = Cl_client.idclient
      LEFT JOIN Su_tracking_key_set ON Su_tracking_key_set.idtracking_key_set = COALESCE(Cl_project.idtracking_key_set, Cl_client.idtracking_key_set)
      -- LEFT JOIN ax_union_local
      -- 	ON ax_union_local.idunionlocal = b.idunionlocal
      LEFT JOIN Cl_client_billing_contact ON Cl_client_billing_contact.idclient = b.idclient
                                             AND Cl_client_billing_contact.addr_type = 'P'
                                             AND Cl_client_billing_contact.deleted = 0
      WHERE     (isnull(CONVERT(VARCHAR, @peOr), '') = ''
                  OR @peOr = b.ideor)
                AND isnull(b.amount, 0) <> 0

      -- SELECT * FROM #stt_billings ORDER BY idtimecard_billing;
      -- SELECT * FROM #tWorking  ORDER BY idtimecard_billing;
      -- 2015-05-12
      /*this code is not part of MY SQL, hence commented
         UPDATE #tworking
         SET    #tworking.tk1_val_fringe = #stt_billings.tk1_val_fringe
         FROM   #tworking
                JOIN #stt_billings ON #tworking.idtimecard_billing = #stt_billings.idtimecard_billing
                                      AND #tworking.tk1_val_fringe IS NULL;*/
      INSERT INTO #tworking
                  (ideor,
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
                   overhead_type_description)
      SELECT    f.ideor,
                'Fringe' AS record_type,
                NULL AS idpay_card_gross,
                --	tWorkingEarningsClone.idpay_card_gross AS idpay_card_gross_related,
                COALESCE(#tmax_pay_card_gross_fringes_std_earn.idpay_card_gross, #tmax_pay_card_gross_fringes.idpay_card_gross, #tmax_pay_card_gross_fringes_on_tk1_std_earn.idpay_card_gross,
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
                -- 	cc.idcost_code as idcost_code,
                -- 	cc.idcost_group as idcost_group,
                -- 	cc.idcat_type as idcat_type,
                NULL AS idcost_code,
                COALESCE(Cl_project.idcost_group, Cl_client.idcost_group) AS idcost_group,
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
                isnull((COALESCE(f.tk1_val_fringe, f.tk1_val)), '') AS tk1_val_fringe,-- per Peter Brennan use COALESCE(b.tk1_val_fringe,b.tk1_val)
                NULL AS idScheduleOccupation,
                --	cc.cost_group_detail_description AS occupation,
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
                -- 	IFNULL(cc.cat_type,'') AS cattype,	
                -- 	cc.cat_type_description AS catdesc,
                NULL AS cattype,
                NULL AS catdesc,
                f.job_number AS po_number,
                isnull((Cl_client_prod_job_num.prod_job_num), '') AS custprdno,
                isnull((Cl_client_prod_job_num.description), '') AS prddesc,
                --	cc.cost_code_description AS costdesc,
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
                LEFT(RTRIM(Eo_eor_employee_address.address_1), 50) AS employee_address1,
                LEFT(RTRIM(Eo_eor_employee_address.address_2), 50) AS employee_address2,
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
      LEFT JOIN Tc_timecard_header ON Tc_timecard_header.idtimecard_header = f.idtimecard_header
                                      AND Tc_timecard_header.deleted = 0
      LEFT JOIN Tc_timecard_day ON Tc_timecard_day.idtimecard_header = f.idtimecard_header
                                   AND Tc_timecard_day.idtimecard_day = f.idtimecard_day
                                   AND Tc_timecard_day.deleted = 0
      LEFT JOIN #tmax_pay_card_gross_fringes ON #tmax_pay_card_gross_fringes.idtimecard_header = Tc_timecard_day.idtimecard_header
                                                AND #tmax_pay_card_gross_fringes.idtimecard_day = Tc_timecard_day.idtimecard_day
                                                AND #tmax_pay_card_gross_fringes.work_start_date = Tc_timecard_day.g_date
                                                AND #tmax_pay_card_gross_fringes.tk1_val = f.tk1_val
      LEFT JOIN #tmax_pay_card_gross_fringes_std_earn ON #tmax_pay_card_gross_fringes_std_earn.idtimecard_header = Tc_timecard_day.idtimecard_header
                                                         AND #tmax_pay_card_gross_fringes_std_earn.idtimecard_day = Tc_timecard_day.idtimecard_day
                                                         AND #tmax_pay_card_gross_fringes_std_earn.work_start_date = Tc_timecard_day.g_date
                                                         AND #tmax_pay_card_gross_fringes_std_earn.tk1_val = f.tk1_val
      LEFT JOIN #tmax_pay_card_gross_fringes_on_tk1 ON #tmax_pay_card_gross_fringes_on_tk1.idtimecard_header = Tc_timecard_header.idtimecard_header
                                                       AND #tmax_pay_card_gross_fringes_on_tk1.tk1_val = f.tk1_val
      LEFT JOIN #tmax_pay_card_gross_fringes_on_tk1_std_earn ON #tmax_pay_card_gross_fringes_on_tk1_std_earn.idtimecard_header = Tc_timecard_header.idtimecard_header
                                                                AND #tmax_pay_card_gross_fringes_on_tk1_std_earn.tk1_val = f.tk1_val
      -- LEFT JOIN tWorkingEarningsClone
      -- 	ON tWorkingEarningsClone.idpay_card_gross = tMax_pay_card_gross_fringes.idpay_card_gross
      LEFT JOIN Ps_pay_sheet ON Ps_pay_sheet.idpay_sheet = f.idpay_sheet
                                AND Ps_pay_sheet.deleted = 0
      LEFT JOIN Eo_eor_employee_address ON Eo_eor_employee_address.ideor_employee_address = Ps_pay_sheet.ideor_employee_address_res
      LEFT JOIN Cl_client ON Cl_client.idclient = f.idclient
      LEFT JOIN Cl_project ON Cl_project.idproject = f.idproject
      LEFT JOIN Cl_client_prod_job_num ON Cl_client_prod_job_num.idclient_prod_job_num = Cl_project.idclient_prod_job_num
                                          AND Cl_client_prod_job_num.idclient = Cl_client.idclient
      LEFT JOIN Su_tracking_key_set ON Su_tracking_key_set.idtracking_key_set = COALESCE(Cl_project.idtracking_key_set, Cl_client.idtracking_key_set)
      -- LEFT JOIN ax_union_local
      -- 	ON ax_union_local.idunionlocal = f.idunionlocal
      -- LEFT JOIN hg_schedule_occupation
      -- 	ON hg_schedule_occupation.idscheduleoccupation = tWorkingEarningsClone.idscheduleoccupation
      LEFT JOIN Cl_client_billing_contact ON Cl_client_billing_contact.idclient = f.idclient
                                             AND Cl_client_billing_contact.addr_type = 'P'
                                             AND Cl_client_billing_contact.deleted = 0
      WHERE     f.fringe_line_pay_to_employee = 0
                AND (isnull(CONVERT(VARCHAR, @peOr), '') = ''
                      OR @peOr = f.ideor)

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
                --	b.client_name AS client_name,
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
                -- 	cc.idcost_code AS idcost_code,
                -- 	cc.idcost_group AS idcost_group,
                -- 	cc.idcat_type AS idcat_type,
                NULL AS idcost_code,
                COALESCE(Cl_project.idcost_group, Cl_client.idcost_group) AS idcost_group,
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
                --	NULL AS tk1_val_Fringe,
                isnull((b.tk1_val), '') AS tk1_val_fringe,
                NULL AS idScheduleOccupation,
                --	cc.cost_group_detail_description AS occupation,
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
                /*	Manus - treat PEN/PW Fee as PHW */
                (CASE
                   WHEN Cc_overhead_type.overhead_type IN('PEN', 'PW') THEN
                     b.amount
                   ELSE
                     0
                 END) AS phw,
                --	NULL AS phw,
                NULL AS vacation,
                NULL AS vacation_paid,
                NULL AS holiday,
                NULL AS holiday_paid,
                NULL AS other2,
                /*	Manus - treat PEN/PW Fee as PHW */
                (CASE
                   WHEN Cc_overhead_type.overhead_type IN('PEN', 'PW') THEN
                     0
                   ELSE
                     b.amount
                 END) AS handling_fee,
                --	b.amount AS handling_fee,
                -- 	IFNULL(cc.cat_type,'') AS cattype,	
                -- 	cc.cat_type_description AS catdesc,
                NULL AS cattype,
                NULL AS catdesc,
                b.job_number AS po_number,
                isnull(CONVERT(VARCHAR, Cl_client_prod_job_num.prod_job_num), '') AS custprdno,
                isnull(CONVERT(VARCHAR, Cl_client_prod_job_num.description), '') AS prddesc,
                --	cc.cost_group_detail_description AS costdesc,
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
                --(CASE
                --   WHEN DATEPART(dw, b.work_date) - 2 IN(0, 1, 2, 3, 4) THEN
                --     DATEADD(DAY, (7 - DATEPART(dw, b.work_date)), b.work_date)
                --   WHEN DATEPART(dw, b.work_date) - 2 = 6 THEN
                --     DATEADD(DAY, 6, b.work_date)
                --   ELSE
                --     b.work_date
                -- END) AS week_ending_date,
                iif(DATEPART(Dw, b.work_date) = 7, b.work_date, DATEADD(Dd, 7 - (DATEPART(Dw, b.work_date)), b.work_date)) AS week_ending_date,
                NULL AS tax_rebate,
                NULL AS fringe_code,
                NULL AS is_standard_earnings_flag,
                Cc_overhead_type.idoverhead_type,
                Cc_overhead_type.overhead_type,
                Cc_overhead_type.description AS overhead_type_description
      FROM      #stt_batch_billings b
      LEFT JOIN Cc_overhead_type ON Cc_overhead_type.idoverhead_type = b.idoverhead_type
      LEFT JOIN Cl_client ON Cl_client.idclient = b.idclient
      LEFT JOIN Cl_project ON Cl_project.idproject = b.idproject
      LEFT JOIN Cl_client_prod_job_num ON Cl_client_prod_job_num.idclient_prod_job_num = b.idclient_prod_job_num
      LEFT JOIN Su_tracking_key_set ON Su_tracking_key_set.idtracking_key_set = COALESCE(Cl_project.idtracking_key_set, Cl_client.idtracking_key_set)
      LEFT JOIN Cf_fee_type ON Cf_fee_type.idfee_type = b.idfee_type
                               AND Cf_fee_type.deleted = 0
      LEFT JOIN Cl_client_billing_contact ON Cl_client_billing_contact.idclient = b.idclient
                                             AND Cl_client_billing_contact.addr_type = 'P'
                                             AND Cl_client_billing_contact.deleted = 0
      WHERE     (isnull(CONVERT(VARCHAR, @peOr), '') = ''
                  OR @peOr = b.ideor)

      UPDATE #tworking
      SET    idcost_code = Cc_cost_code.idcost_code,
             idcost_group = Cc_cost_group.idcost_group,
             idcat_type = Cc_cat_type.idcat_type,
             occupation = Cc_cost_group_detail.description,
             cattype = isnull(CONVERT(VARCHAR, Cc_cat_type.cat_type), ''),
             catdesc = Cc_cat_type.description,
             costdesc = Cc_cost_code.description
      FROM   #tworking
             INNER JOIN Cc_cost_code ON Cc_cost_code.ideor = #tworking.ideor
                                        AND Cc_cost_code.tk1_val = #tworking.tk1_val
                                        AND Cc_cost_code.deleted = 0
             INNER JOIN Cc_cost_group ON Cc_cost_group.ideor = #tworking.ideor
                                         AND Cc_cost_group.idcost_group = #tworking.idcost_group
                                         AND Cc_cost_group.acct_type = Cc_cost_code.acct_type
                                         AND Cc_cost_group.deleted = 0
             INNER JOIN Cc_cat_type ON Cc_cat_type.ideor = #tworking.ideor
                                       AND Cc_cat_type.deleted = 0
             INNER JOIN Cc_cost_group_detail ON Cc_cost_group_detail.idcost_group = Cc_cost_group.idcost_group
                                                AND Cc_cost_group_detail.idcost_code = Cc_cost_code.idcost_code
                                                AND Cc_cost_group_detail.idcat_type = Cc_cat_type.idcat_type
                                                AND Cc_cost_group_detail.deleted = 0

      --SELECT cattype FROM #tWorking WHERE employee_name LIKE '%FISHER, LORI%';
      --------------------------------------------------------------------------------------------------------------------------------------------------------	
      -----remove
      --------------------------------------------------------------------------------------------------------------------------------------------------------
      --      UPDATE #tWorking
      --SET    idcost_code = cc_cost_code.idcost_code,
      --       idCost_group = cc_cost_group.idCost_group,
      --       idcat_type = cc_cat_type.idcat_type,
      --       occupation = cc_cost_group_detail.description,
      --       cattype = isnull(CONVERT(VARCHAR, cc_cat_type.cat_type), ''),
      --       catdesc = cc_cat_type.description,
      --       costdesc = cc_cost_code.description
      --SELECT isnull(CONVERT(VARCHAR, cc_cat_type.cat_type), '') AS cattype  FROM   #tWorking
      --       INNER JOIN cc_cost_code ON cc_cost_code.ideor = #tWorking.ideor
      --                                  AND cc_cost_code.tk1_val = #tWorking.tk1_val
      --                                  AND cc_cost_code.Deleted = 0
      --       INNER JOIN cc_cost_group ON cc_cost_group.ideor = #tWorking.ideor
      --                                   AND cc_cost_group.idCost_group = #tWorking.idcost_group
      --                                   AND cc_cost_group.acct_type = cc_cost_code.acct_type
      --                                   AND cc_cost_group.Deleted = 0
      --       INNER JOIN cc_cat_type ON cc_cat_type.ideor = #tWorking.ideor
      --                                 AND cc_cat_type.Deleted = 0
      --       INNER JOIN cc_cost_group_detail ON cc_cost_group_detail.idcost_group = cc_cost_group.idCost_group
      --                                          AND cc_cost_group_detail.idcost_code = cc_cost_code.idcost_code
      --                                          AND cc_cost_group_detail.idcat_type = cc_cat_type.idcat_type
      --                                          AND cc_cost_group_detail.Deleted = 0
      -- WHERE employee_name LIKE '%FISHER, LORI%';
      --------------------------------------------------------------------------------------------------------------------------------------------------------
      --------------------------------------------------------------------------------------------------------------------------------------------------------
      UPDATE #tworking
      SET    check_date = Ps_pay_sheet.pay_date,
             check_number = Ps_payment.check_number,
             check_week_ending_date = /*(CASE
                                                                                                                                                                                             WHEN DATEPART(dw, ps_pay_sheet.pay_date) - 2 IN(0, 1, 2, 3, 4) THEN
                                                                                                                                                                                               DATEADD(DAY, (7 - DATEPART(dw, ps_pay_sheet.pay_date)), ps_pay_sheet.pay_date)
                                                                                                                                                                                             WHEN DATEPART(dw, ps_pay_sheet.pay_date) - 2 = 6 THEN
                                                                                                                                                                                               DATEADD(DAY, 6, ps_pay_sheet.pay_date)
                                                                                                                                                                                             ELSE
                                                                                                                                                                                               ps_pay_sheet.pay_date
                                                                                                                                                                                           END),*/
             iif(DATEPART(Dw, Ps_pay_sheet.pay_date) = 7, Ps_pay_sheet.pay_date, DATEADD(Dd, 7 - (DATEPART(Dw, Ps_pay_sheet.pay_date)), Ps_pay_sheet.pay_date)),
             amount_paid = #tmax_ps_payment.total_paid
      FROM   #tworking
             INNER JOIN #tmax_ps_payment ON #tmax_ps_payment.idpay_sheet = #tworking.idpay_sheet
             INNER JOIN Ps_payment ON Ps_payment.idps_payment = #tmax_ps_payment.idps_payment
                                      AND Ps_payment.deleted = 0
             INNER JOIN Ps_pay_sheet ON Ps_pay_sheet.idpay_sheet = #tmax_ps_payment.idpay_sheet
                                        AND Ps_pay_sheet.deleted = 0

      UPDATE #tworking
      SET    check_date = Ps_pay_sheet.pay_date,
             check_number = Ps_payment.check_number,
             check_week_ending_date = iif(DATEPART(Dw, Ps_pay_sheet.pay_date) = 7, Ps_pay_sheet.pay_date, DATEADD(Dd, 7 - (DATEPART(Dw, Ps_pay_sheet.pay_date)), Ps_pay_sheet.pay_date)),
             --(DATEPART(dw, ps_pay_sheet.pay_date))-2,
             amount_paid = #tmax_ps_payment.total_paid
      FROM   #tworking
             INNER JOIN Pr_invoice_group ON Pr_invoice_group.idinvoice_group = #tworking.idinvoice_group
                                            AND Pr_invoice_group.deleted = 0
             INNER JOIN Ps_pay_sheet ON Ps_pay_sheet.idinvoice_group = Pr_invoice_group.idinvoice_group
                                        AND Ps_pay_sheet.deleted = 0
             INNER JOIN #tmax_ps_payment ON #tmax_ps_payment.idpay_sheet = Ps_pay_sheet.idpay_sheet
             INNER JOIN Ps_payment ON Ps_payment.idps_payment = #tmax_ps_payment.idps_payment
                                      AND Ps_payment.deleted = 0
      WHERE  #tworking.record_type = 'BatchBilling'

      --
      UPDATE #tworking
      SET    work_date = Pc_pay_card_gross.work_start_date
      FROM   #tworking
             JOIN Pc_pay_card_gross ON #tworking.idpay_card_gross_related = Pc_pay_card_gross.idpay_card_gross
                                       AND #tworking.work_date IS NULL
                                       AND #tworking.idpay_card_gross_related IS NOT NULL

      --  select work_date from #tWorking
      UPDATE #tworking
      SET    original_work_date = Pc_pay_card_gross.work_start_date
      FROM   #tworking
             JOIN Pc_pay_card_gross ON #tworking.idpay_card_gross_related = Pc_pay_card_gross.idpay_card_gross
                                       AND #tworking.original_work_date IS NULL
                                       AND #tworking.idpay_card_gross_related IS NOT NULL

      --  select original_work_date from #tWorking
      UPDATE #tworking
      SET    week_ending_date = /*DATEADD(dd, 7 - (DATEPART(dw, work_date)), work_date)*/
             iif(DATEPART(Dw, work_date) = 7, work_date, DATEADD(Dd, 7 - (DATEPART(Dw, work_date)), work_date))
      WHERE  week_ending_date IS NULL
             AND work_date IS NOT NULL
  END 
GO
