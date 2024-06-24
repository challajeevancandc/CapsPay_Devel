SET Ansi_nulls ON

Go

SET Quoted_identifier ON

Go

CREATE PROCEDURE [CapsPay].[rp_cost_code1] @P_Office                 VARCHAR(Max),
                                           @P_Client_Id              VARCHAR(Max),
                                           @P_Project_Id             VARCHAR(Max),
                                           @P_Invoice_Group_From     BIGINT,
                                           @P_Invoice_Group_To       BIGINT,
                                           @P_Invoice_From           BIGINT,
                                           @P_Invoice_To             BIGINT,
                                           @P_Client_Prod_Job_Num_Id VARCHAR(Max),
                                           @P_Batch_Id_From          BIGINT,
                                           @P_Batch_Id_To            BIGINT,
                                           @P_Work_State             VARCHAR(50),
                                           @P_Res_State              VARCHAR(50),
                                           @P_Invoice_Date_From      DATE,
                                           @P_Invoice_Date_To        DATE,
                                           @P_Work_Date_From         DATE,
                                           @P_Work_Date_To           DATE,
                                           @P_Aggregate_By           VARCHAR(50),
                                           @P_Print_Params           VARCHAR(1),
                                           @P_Eor_Id                 TINYINT,
                                           @P_User_Id                INT,
                                           @P_Report_Type            TINYINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Param_Str VARCHAR(500)
      DECLARE @V_User_Name VARCHAR(50)
      DECLARE @V_Logo_Path VARCHAR(200)
      DECLARE @V_Eor_Name VARCHAR(50)
      DECLARE @Sql NVARCHAR(Max)
	 DECLARE @V_Work_State VARCHAR(MAX)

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

      IF OBJECT_ID('tempdb..#cost_code_list') IS NOT NULL
        DROP TABLE #cost_code_list

      IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
        DROP TABLE #stt_earnings

      IF OBJECT_ID('tempdb..#stt_earnings2') IS NOT NULL
        DROP TABLE #stt_earnings2

      IF OBJECT_ID('tempdb..#stt_billings') IS NOT NULL
        DROP TABLE #stt_billings

      IF OBJECT_ID('tempdb..#stt_billings2') IS NOT NULL
        DROP TABLE #stt_billings2

      IF OBJECT_ID('tempdb..#stt_batch_billings') IS NOT NULL
        DROP TABLE #stt_batch_billings

      IF OBJECT_ID('tempdb..#stt_batch_billings2') IS NOT NULL
        DROP TABLE #stt_batch_billings2

      IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
        DROP TABLE #stt_fringes

      IF OBJECT_ID('tempdb..#stt_fringes2') IS NOT NULL
        DROP TABLE #stt_fringes2

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_client_prod_job_num_id') IS NOT NULL
        DROP TABLE #tmp_client_prod_job_num_id

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      --SELECT *
      --INTO   #tmp_gross_lines
      --FROM   Capspay.Vw_Gross_Lines
      --WHERE  1 = 2
	  CREATE TABLE #tmp_gross_lines
        (
           client_id                   INT,
           am_customer_num             VARCHAR(15),
           project_id                  INT,
           proj_name                   VARCHAR(45),
           invoice_group_id            BIGINT,
           invoiced_date               DATE,
           ssn                         VARCHAR(10),
           invoice_id                  BIGINT,
           invoice_num                 BIGINT,
           batch_id                    BIGINT,
           timecard_header_id          BIGINT,
           timecard_day_id             BIGINT,
           timecard_gross_id           BIGINT,
           timecard_expense_id         BIGINT,
           timecard_other_pay_id       BIGINT,
           project_employee_id         INT,
           eor_employee_id             INT,
           contract_id                 INT,
           union_local_id              INT,
           union_id                    VARCHAR(20),
           hire_location_id            SMALLINT,
           voucher_number              VARCHAR(15),
           location_id                 SMALLINT,
           project_location_id         INT,
           client_prod_job_num_id      INT,
           occupation_id               INT,
           schedule_occupation_id      INT,
           occ_code                    VARCHAR(20),
           occ_desc                    VARCHAR(255),
           pay_rate                    DECIMAL(20, 6) DEFAULT 0,
           hourly_pay_rate             DECIMAL(20, 6) DEFAULT 0,
           hourly_ot_rate              DECIMAL(20, 6) DEFAULT 0,
           work_start_date             DATE,
           work_end_date               DATE,
           rate_units                  VARCHAR(3),
           work_state                  VARCHAR(20),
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
           pay_type_code               VARCHAR(50),
           pay_type                    VARCHAR(20),
           calc_rate                   DECIMAL(16, 6) DEFAULT 0,
           multiplier                  DECIMAL(16, 6) DEFAULT 0,
           pay_units                   DECIMAL(9, 2) DEFAULT 0,
           pay_amount                  DECIMAL(20, 6) DEFAULT 0,
           actual_work_hours           DECIMAL(9, 2) DEFAULT 0,
           pension_hours               DECIMAL(9, 2) DEFAULT 0,
           hourly_scale_rate           DECIMAL(20, 6) DEFAULT 0,
           benefit_hourly_scale_rate   DECIMAL(20, 6) DEFAULT 0,
           sort_order                  INT,
           pay_type_id                 INT,
           is_multiple                 BIT,
           is_usage                    BIT,
           is_other_pay                BIT,
           scale                       DECIMAL(16, 4) DEFAULT 0,
           is_vacation                 BIT,
           is_holiday                  BIT,
           is_misc                     BIT,
           is_expense                  BIT,
           is_taxable                  BIT,
           is_compable                 BIT,
           is_fringeable               BIT,
           is_commissionable           BIT,
           is_feesable                 BIT,
           rev_mask                    VARCHAR(30),
           exp_mask                    VARCHAR(30),
           job_gl                      VARCHAR(15),
           proj_gl                     VARCHAR(15),
           work_div                    VARCHAR(15),
           work_dept                   VARCHAR(15),
           rev_mask_corp               VARCHAR(30),
           exp_mask_corp               VARCHAR(30),
           is_supplemental_pay         BIT,
           geocode                     VARCHAR(40),
           pay_sheet_id                BIGINT,
           check_date                  DATE,
           is_override_pay_amount      BIT,
           is_deleted                  SMALLINT,
           update_count                INT,
           updated_on                  DATE,
           updated_by                  INT,
           is_hide_rate                BIT,
           is_override_sick_time_hours BIT,
           sick_time_hours             DECIMAL(8, 2) DEFAULT 0
        )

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

      SET @P_Client_Prod_Job_Num_Id=''''
                                    + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ''',''')
                                    + ''''

      CREATE TABLE #tmp_client_prod_job_num_id
        (
           client_prod_job_num_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_prod_job_num_id Select '
               + REPLACE(@P_Client_Prod_Job_Num_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

	   IF @V_Work_State IS NOT NULL SET @P_Work_State = '''' + REPLACE(@P_Work_State, ',', ''',''') + ''''


      CREATE TABLE #tmp_work_state_id
        (
           work_state_id INT
        )

      SET @Sql='INSERT INTO #tmp_work_state_id Select '
               + REPLACE(@V_Work_State, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      IF @P_Report_Type IS NULL
        SET @P_Report_Type = '0';

      SET @V_Param_Str =''

      IF @P_Office IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Office: ', @P_Office, ';    ')

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                      concat(';', icl.am_customer_num)
                                                                               FROM   Capspay.Cl_Client icl
                                                                               JOIN   #tmp_client_id ON #tmp_Client_Id.client_id = icl.client_id
                                                                               ORDER  BY
                                                                                concat(';', icl.am_customer_num)
                                                                               FOR Xml Path ('')), 1, 1, '') AS Client_name), ';    ')
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @V_Param_Str =concat(@V_Param_Str, 'Project: ', (SELECT DISTINCT
                                                                        STUFF((SELECT DISTINCT
                                                                                      concat(';', icl.proj_name)
                                                                               FROM   Capspay.Cl_Project icl
                                                                               JOIN   #tmp_project_id ON #tmp_Project_Id.project_id = icl.project_id
                                                                               ORDER  BY
                                                                                concat(';', icl.proj_name)
                                                                               FOR Xml Path ('')), 1, 1, '') AS Proj_Name), ';    ')
        END

      IF @P_Invoice_Group_From IS NOT NULL
        BEGIN
            SET @V_Param_Str =concat(@V_Param_Str, 'Invoice Group: ', @P_Invoice_Group_From)

            IF @P_Invoice_Group_To IS NOT NULL
               AND @P_Invoice_Group_To != @P_Invoice_Group_From
              SET @V_Param_Str =concat(@V_Param_Str, ' to ', @P_Invoice_Group_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Number: ', @P_Invoice_From)

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Invoice_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Client_Prod_Job_Num_Id IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Client Production Job: ', @P_Client_Prod_Job_Num_Id)
        END

      IF @P_Batch_Id_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Batch: ', @P_Batch_Id_From)

            IF @P_Batch_Id_To IS NOT NULL
               AND @P_Batch_Id_To != @P_Batch_Id_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', @P_Batch_Id_To, ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Work_State IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Work State: ', @P_Work_State, ';    ')

      IF @P_Res_State IS NOT NULL
        SET @V_Param_Str =concat(@V_Param_Str, 'Resident State: ', @P_Res_State, ';    ')

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Invoice Date: ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_Str = concat(@V_Param_Str, 'Work Date: ', format(CONVERT(DATE, @P_Work_Date_From), 'MM/dd/yyyy'))

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @V_Param_Str = concat(@V_Param_Str, ' to ', format(CONVERT(DATE, @P_Work_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_Str = concat(@V_Param_Str, ';    ')
        END

      IF @P_Aggregate_By IS NOT NULL
        SET @V_Param_Str = concat(@V_Param_Str, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      SET @V_User_Name =(SELECT concat(isnull(first_name, ''), ' ', isnull(last_name, ''))
                         FROM   Capspay.Sys_Security_User
                         WHERE  is_deleted = 0
                                AND security_user_id = @P_User_Id)
      SET @V_Logo_Path =(SELECT logo_path
                         FROM   Capspay.Aa_Eor
                         WHERE  is_deleted = 0
                                AND eor_id = @P_Eor_Id)
      SET @V_Eor_Name =(SELECT isnull(corp_name, '')
                        FROM   Capspay.Aa_Eor
                        WHERE  is_deleted = 0
                               AND eor_id = @P_Eor_Id)

      CREATE TABLE #tworking
        (
           record_type               VARCHAR(50),
           aggregateby               VARCHAR(100),
           pay_card_gross_id         BIGINT,
           pay_card_id               BIGINT,
           is_negative_adjustment    SMALLINT,
           invoice_id                BIGINT,
           timecard_billing_id       BIGINT,
           timecard_header_id        BIGINT,
           timecard_day_id           BIGINT,
           pay_sheet_id              BIGINT,
           tc_fringe_id              BIGINT,
           invoice_group_id          BIGINT,
           batch_id                  VARCHAR(255),
           batch_id_group            VARCHAR(255),
           invoice_number            VARCHAR(255),
           client_id                 BIGINT,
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
           project_name              VARCHAR(45),
           project_id                VARCHAR(255),
           job_number                VARCHAR(20),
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
           schedule_occupation_id    VARCHAR(20),
           occupation                VARCHAR(250),
           union_local_id            BIGINT,
           union_name                VARCHAR(50),
           is_corp                   SMALLINT,
           eor_employee_id           BIGINT,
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
           ccatdesc                  VARCHAR(40),
           cpono                     VARCHAR(20),
           ccustprdno                VARCHAR(20),
           cprddesc                  VARCHAR(40),
           ccostdesc                 VARCHAR(250),
           cempyco                   VARCHAR(100),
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

      CREATE INDEX Tworking_idx1
        ON #tworking(eor_employee_id, aggregateby)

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
           idcat_type2                 BIGINT,
           work_state                  VARCHAR(20),
           work_date                   DATE
        )

      CREATE INDEX Ix_stt_fringes_pay_sheet_id
        ON #stt_fringes(idpay_sheet)

      CREATE INDEX Ix_stt_fringes_timecard_header_id
        ON #stt_fringes(idtimecard_header)

      CREATE INDEX Ix_stt_fringes_tc_fringe_id
        ON #stt_fringes(idtc_fringe)

      CREATE INDEX Ix_stt_fringes_fr_fringe_line_id
        ON #stt_fringes(idfr_fringe_line)

      CREATE INDEX Ix_stt_fringes_tk1_val
        ON #stt_fringes(tk1_val)

      CREATE INDEX Ix_stt_fringes_tk1_val_fringe
        ON #stt_fringes(tk1_val_fringe)

      CREATE INDEX Ix_stt_fringes_pay_card_id
        ON #stt_fringes(idpay_card)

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
           pay_card_id        BIGINT,
           timecard_header_id BIGINT
        )

      CREATE INDEX Tmpids_idx1
        ON #tmpids(pay_card_id)

      CREATE INDEX Tmpids_idx2
        ON #tmpids(timecard_header_id)

      CREATE TABLE #stt_earnings
        (
           pay_card_gross_id            BIGINT,
           pay_card_id                  BIGINT,
           is_negative_adjustment       SMALLINT,
           batch_id                     BIGINT,
           invoice_id                   BIGINT,
           batch_type                   VARCHAR(15),
           invoice_num                  VARCHAR(10),
           invoice_date                 DATE,
           invoice_group_id             BIGINT,
           timecard_header_id           BIGINT,
           timecard_day_id              BIGINT,
           pay_sheet_id                 BIGINT,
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
           schedule_occupation_id       BIGINT,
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
           pay_type_is_other_pay        SMALLINT,
           union_local_id               BIGINT,
           union_id                     VARCHAR(20),
           union_description            VARCHAR(255),
           contract_id                  BIGINT,
           contract_name                VARCHAR(128),
           contract_description         VARCHAR(255),
           contract_type                VARCHAR(20),
           project_employee_id          BIGINT,
           eor_employee_id              BIGINT,
           eor_employee_last_name       VARCHAR(45),
           eor_employee_first_name      VARCHAR(45),
           eor_employee_middle_initial  VARCHAR(2),
           eor_employee_ssn             VARCHAR(10),
           eor_loan_out_corp_name       VARCHAR(45),
           eor_loan_out_corp_fed_id     VARCHAR(11),
           am_employee_num              VARCHAR(15),
           pay_card_is_corp             SMALLINT,
           eor_id                       BIGINT,
           eor_corp_code                VARCHAR(8),
           eor_corp_name                VARCHAR(45),
           office_id                    BIGINT,
           invoice_office_id            BIGINT,
           office_process_center_name   VARCHAR(45),
           office_addr_line_1           VARCHAR(45),
           office_addr_line_2           VARCHAR(45),
           office_addr_city             VARCHAR(45),
           office_addr_state            VARCHAR(15),
           office_addr_zip              VARCHAR(10),
           office_addr_country          VARCHAR(25),
           office_phone                 VARCHAR(20),
           client_id                    BIGINT,
           client_name                  VARCHAR(100),
           cost_group_id                BIGINT,
           project_id                   BIGINT,
           proj_name                    VARCHAR(45),
           job_number                   VARCHAR(20),
           client_prod_job_num_id       BIGINT,
           client_prod_job_num          VARCHAR(15),
           client_prod_job_description  VARCHAR(60),
           signatory_id                 BIGINT,
           signatory_number             VARCHAR(10),
           signatory_name               VARCHAR(50),
           is_fringeable                SMALLINT,
           is_checks_printed            SMALLINT,
           is_sent_to_accounting        SMALLINT,
           invoice_group_finalized_date DATETIME
        )

      CREATE INDEX Ix_stt_earnings_pay_card_id
        ON #stt_earnings (pay_card_id)

      CREATE INDEX Ix_stt_earnings_pay_sheet_id
        ON #stt_earnings(pay_sheet_id)

      CREATE INDEX Ix_stt_earnings_idx1
        ON #stt_earnings(eor_id, cost_group_id)

      EXECUTE Capspay.rp_stt_earnings_ftv
        @P_Eor_Id,
        @P_Invoice_Group_From,
        @P_Invoice_Group_To,
        @P_Invoice_From,
        @P_Invoice_To,
        @P_Batch_Id_From,
        @P_Batch_Id_To,
        @P_Office,
        @P_Client_Id,
        @P_Project_Id,
        NULL,--@P_Union_Local_Id_From
        NULL,--@P_Union_Local_Id_To
        NULL,--@P_Contract_Id_From
        NULL,--@P_Contract_Id_To
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        NULL,--@P_Check_Date_From
        NULL,--@P_Check_Date_To
        @P_Work_Date_From,
        @P_Work_Date_To,
        @P_Work_State,
        @P_Work_State,
		0

      EXECUTE Capspay.rp_stt_billings_v2
        @P_Eor_Id,
        @P_Invoice_Group_From,
        @P_Invoice_Group_To,
        NULL,
        NULL,
        @P_Invoice_From,
        @P_Invoice_To,
        @P_Batch_Id_From,
        @P_Batch_Id_To,
        @P_Office,
        @P_Office,
        NULL,--@P_Process_Center_Name_From
        NULL,--@P_Process_Center_Name_To
        @P_Client_Id,
        @P_Project_Id,
        NULL,--@P_Union_Local_Id_From,
        NULL,--@P_Union_Local_Id_To,
        NULL,--@P_Union_Id_From,
        NULL,--@P_Union_Id_To,
        NULL,--@P_Contract_Id_From,
        NULL,--@P_Contract_Id_To,
        NULL,--@P_Contract_Name_From,
        NULL,--@P_Contract_Name_To,
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        NULL,--@P_Check_Date_From
        NULL--@P_Check_Date_To
      EXECUTE Capspay.rp_stt_fringes_v2
        @P_Eor_Id,
        @P_Invoice_Group_From,
        @P_Invoice_Group_To,
        NULL,--@P_Invoice_Id_From           BIGINT,
        NULL,--@P_Invoice_Id_To             BIGINT,
        @P_Invoice_From,
        @P_Invoice_From,
        @P_Batch_Id_From,
        @P_Batch_Id_To,
        @P_Office,
        @P_Office,
        NULL,--@P_Process_Center_Name_From VARCHAR(50),
        NULL,--@P_Process_Center_Name_To   VARCHAR(50),
        @P_Client_Id,
        @P_Project_Id,
        NULL,--@P_Union_Local_From        VARCHAR(50),
        NULL,--@P_Union_Local_To          VARCHAR(50),
        NULL,--@P_Union_Id_From            BIGINT,
        NULL,--@P_Union_Id_To              BIGINT,
        NULL,--@P_Contract_Id_From          BIGINT,
        NULL,--@P_Contract_Id_To           BIGINT,
        NULL,--@P_Contract_Name_From       VARCHAR(50),
        NULL,--@P_Contract_Name_To         VARCHAR(50),
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        NULL,--@P_Check_Date_From           DATE,
        NULL--@P_Check_Date_To             DATE
      EXECUTE Capspay.rp_stt_batch_billings_v2
        @P_Eor_Id,
        @P_Invoice_Group_From,
        @P_Invoice_Group_To,
        NULL,--@P_Invoice_Id_From,
        NULL,--@P_Invoice_Id_To,
        @P_Invoice_From,
        @P_Invoice_To,
        @P_Batch_Id_From,
        @P_Batch_Id_To,
        @P_Office,
        @P_Office,
        NULL,--@P_Process_Center_Name_From,
        NULL,--@P_Process_Center_Name_To,
        @P_Client_Id,
        @P_Client_Id,
        NULL,--@P_Client_Name_From,
        NULL,--@P_Client_Name_To,
        @P_Project_Id,
        @P_Project_Id,
        NULL,--@P_Proj_Name_From,
        NULL,--@P_Proj_Name_To,
        @P_Invoice_Date_From,
        @P_Invoice_Date_From

      --	ids for CC subquery
      IF OBJECT_ID('tempdb..#stt_earnings2') IS NOT NULL
        DROP TABLE #stt_earnings2

      SELECT DISTINCT
             eor_id,
             cost_group_id,
             COALESCE(tk1_val, '') AS tk1_val
      INTO   #stt_earnings2
      FROM   #stt_earnings

      IF OBJECT_ID('tempdb..#stt_billings2') IS NOT NULL
        DROP TABLE #stt_billings2

      SELECT     DISTINCT
                 b.ideor,
				 ISNULL(proj.Cost_Group_Id,cl.cost_group_id) AS cost_group_id,
                 COALESCE(tk1_val, '') AS tk1_val
      INTO       #stt_billings2
      FROM       #stt_billings b
	  INNER JOIN CapsPay.Cl_Project proj ON b.idproject=proj.Project_Id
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
                 cost_group_id,
                 COALESCE(tk1_val, '') AS tk1_val
      INTO       #stt_batch_billings2
      FROM       #stt_batch_billings b
      INNER JOIN Capspay.Cl_Client cl ON b.idclient = cl.client_id

      INSERT INTO #tworking
                  (record_type,
                   aggregateby,
                   pay_card_gross_id,
                   pay_card_id,
                   is_negative_adjustment,
                   invoice_id,
                   timecard_billing_id,
                   timecard_header_id,
                   timecard_day_id,
                   pay_sheet_id,
                   tc_fringe_id,
                   invoice_group_id,
                   batch_id,
                   invoice_number,
                   client_id,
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
                   project_id,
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
                   schedule_occupation_id,
                   occupation,
                   union_local_id,
                   union_name,
                   is_corp,
                   eor_employee_id,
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
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     CONVERT(VARCHAR, e.invoice_num)
                   WHEN @P_Aggregate_By = 'Job' THEN
                     e.proj_name
                   WHEN @P_Aggregate_By = 'Employee' THEN
                     CONVERT(VARCHAR, e.eor_employee_id)
                   ELSE
                     CONVERT(VARCHAR, e.invoice_num)
                 END) AS aggregateby,
                e.pay_card_gross_id,
                e.pay_card_id,
                e.is_negative_adjustment,
                e.invoice_id,
                NULL AS timecard_billing_id,
                e.timecard_header_id AS timecard_header_id,
                e.timecard_day_id AS timecard_day_id,
                e.pay_sheet_id AS pay_sheet_id,
                NULL AS tc_fringe_id,
                e.invoice_group_id,
                e.batch_id,
                e.invoice_num AS invoice_number,
                e.client_id,
                e.client_name,
                (CASE
                   WHEN tk_set.tk1_name IS NULL
                         OR tk_set.tk1_name = '' THEN
                     ''
                   ELSE
                     tk_set.tk1_name
                 END) AS TK1_name,
                (CASE
                   WHEN tk_set.tk2_name IS NULL
                         OR tk_set.tk2_name = '' THEN
                     ''
                   ELSE
                     tk_set.tk2_name
                 END) AS TK2_name,
                (CASE
                   WHEN tk_set.tk3_name IS NULL
                         OR tk_set.tk3_name = '' THEN
                     ''
                   ELSE
                     tk_set.tk3_name
                 END) AS TK3_name,
                (CASE
                   WHEN tk_set.tk4_name IS NULL
                         OR tk_set.tk4_name = '' THEN
                     ''
                   ELSE
                     tk_set.tk4_name
                 END) AS TK4_name,
                (CASE
                   WHEN tk_set.tk5_name IS NULL
                         OR tk_set.tk5_name = '' THEN
                     ''
                   ELSE
                     tk_set.tk5_name
                 END) AS TK5_name,
                (CASE
                   WHEN tk_set.tk6_name IS NULL
                         OR tk_set.tk6_name = '' THEN
                     ''
                   ELSE
                     tk_set.tk6_name
                 END) AS TK6_name,
                (CASE
                   WHEN tk_set.tk7_name IS NULL
                         OR tk_set.tk7_name = '' THEN
                     ''
                   ELSE
                     tk_set.tk7_name
                 END) AS TK7_name,
                (CASE
                   WHEN tk_set.tk8_name IS NULL
                         OR tk_set.tk8_name = '' THEN
                     ''
                   ELSE
                     tk_set.tk8_name
                 END) AS TK8_name,
                (CASE
                   WHEN tk_set.tk9_name IS NULL
                         OR tk_set.tk9_name = '' THEN
                     ''
                   ELSE
                     tk_set.tk9_name
                 END) AS TK9_name,
                (CASE
                   WHEN tk_set.tk10_name IS NULL
                         OR tk_set.tk10_name = '' THEN
                     ''
                   ELSE
                     tk_set.tk10_name
                 END) AS TK10_name,
                e.proj_name AS project_name,
                e.project_id,
                e.job_number,
                e.invoice_date,
                e.work_start_date AS work_date,
                e.work_state AS work_state,
                NULL AS min_aggregateby_work_date,
                NULL AS max_aggregateby_work_date,
                NULL AS work_date_first,
                NULL AS work_date_last,
                (CASE
                   WHEN isnull(e.tk1_val, '') = '' THEN
                     ''
                   ELSE
                     e.tk1_val
                 END) + (CASE
                           WHEN isnull(e.tk2_val, '') = '' THEN
                             ''
                           ELSE
                             '|' + e.tk2_val
                         END) + (CASE
                                   WHEN isnull((e.tk3_val), '') = '' THEN
                                     ''
                                   ELSE
                                     '|' + e.tk3_val
                                 END) + (CASE
                                           WHEN isnull(e.tk4_val, '') = '' THEN
                                             ''
                                           ELSE
                                             '|' + e.tk4_val
                                         END) + (CASE
                                                   WHEN isnull(e.tk5_val, '') = '' THEN
                                                     ''
                                                   ELSE
                                                     '|' + e.tk5_val
                                                 END) + (CASE
                                                           WHEN isnull(e.tk6_val, '') = '' THEN
                                                             ''
                                                           ELSE
                                                             '|' + e.tk6_val
                                                         END) + (CASE
                                                                   WHEN isnull(e.tk7_val, '') = '' THEN
                                                                     ''
                                                                   ELSE
                                                                     '|' + e.tk7_val
                                                                 END) + (CASE
                                                                           WHEN isnull(e.tk8_val, '') = '' THEN
                                                                             ''
                                                                           ELSE
                                                                             '|' + e.tk8_val
                                                                         END) + (CASE
                                                                                   WHEN isnull(e.tk9_val, '') = '' THEN
                                                                                     ''
                                                                                   ELSE
                                                                                     '|' + e.tk9_val
                                                                                 END) + (CASE
                                                                                           WHEN isnull(e.tk10_val, '') = '' THEN
                                                                                             ''
                                                                                           ELSE
                                                                                             '|' + e.tk10_val
                                                                                         END) AS cost_code,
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
                e.schedule_occupation_id,
                ISNULL(cc.cost_group_detail_description, '') AS occupation,
                e.union_local_id,
                e.union_id AS union_name,
                e.pay_card_is_corp AS is_corp,
                e.eor_employee_id AS eor_employee_Id,
                concat(isnull(e.eor_employee_last_name, ''), ', ', isnull(e.eor_employee_first_name, ''), ' ', isnull(e.eor_employee_middle_initial, '')) AS employee_name,
                (CASE
                   WHEN LEN(e.eor_employee_ssn) = 9 THEN
                     concat('xxx-xx-', RIGHT(e.eor_employee_ssn, 4))
                   ELSE
                     e.eor_employee_ssn
                 END) AS social_security,
                (CASE
                   WHEN 1 NOT IN(e.pay_type_is_other_pay, e.pay_type_is_overtime_pay, e.pay_type_is_expense)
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
                   WHEN 1 NOT IN(e.pay_type_is_other_pay, e.pay_type_is_overtime_pay, e.pay_type_is_expense)
                        AND isnull(e.pay_type_is_vacation, 0) <> 1
                        AND isnull(e.pay_type_is_holiday, 0) <> 1 THEN
                     e.pay_amount
                   ELSE
                     0
                 END) AS regular_amount,
                (CASE
                   WHEN e.pay_type_is_other_pay = 0
                        AND e.pay_type_is_overtime_pay = 1
                        AND isnull(e.pay_type_is_vacation, 0) <> 1
                        AND isnull(e.pay_type_is_holiday, 0) <> 1 THEN
                     e.pay_units
                   ELSE
                     0
                 END) AS overtime_unit,
                (CASE
                   WHEN e.pay_type_is_other_pay = 0
                        AND e.pay_type_is_overtime_pay = 1
                        AND isnull(e.pay_type_is_vacation, 0) <> 1
                        AND isnull(e.pay_type_is_holiday, 0) <> 1 THEN
                     e.pay_amount
                   ELSE
                     0
                 END) AS overtime_amount,
                (CASE
                   WHEN e.pay_type_is_other_pay = 1
                        AND e.pay_type_is_expense = 0 THEN
                     e.pay_units
                   ELSE
                     0
                 END) AS other_unit,
                (CASE
                   WHEN e.pay_type_is_other_pay = 1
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
                isnull((cpjn.prod_job_num), '') AS ccustprdno,
                isnull((cpjn.description), '') AS cprddesc,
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
      LEFT JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = e.pay_sheet_id
                                           AND ps.is_deleted = 0
      LEFT JOIN Capspay.Eo_Eor_Employee_Address addr ON addr.eor_employee_address_id = ps.eor_employee_address_res_id
                                                        AND addr.is_deleted = 0
      LEFT JOIN Capspay.Cl_Client cl ON cl.client_id = e.client_id
                                        AND cl.is_deleted = 0
      LEFT JOIN Capspay.Cl_Project proj ON proj.project_id = e.project_id
                                           AND proj.is_deleted = 0
      LEFT JOIN(SELECT     ccd.eor_id,
                           ccd.cost_code_id,
                           ccd.tk1_val,
                           ccd.tk2_val,
                           ccd.tk3_val,
                           ccd.tk4_val,
                           ccd.tk5_val,
                           ccd.tk6_val,
                           ccd.tk7_val,
                           ccd.tk8_val,
                           ccd.tk9_val,
                           ccd.tk10_val,
                           ccd.acct_type AS cost_code_acct_type,
                           ccd.description AS cost_code_description,
                           cc_group_details.description AS cost_group_detail_description,
                           cc_group.cost_group_id,
                           cc_group.cost_group,
                           cc_group.description AS cost_group_description,
                           cc_type.cat_type_id,
                           cc_type.cat_type,
                           cc_type.description AS cat_type_description
                FROM       #stt_earnings2
                INNER JOIN Capspay.Cc_Cost_Group cc_group ON #stt_Earnings2.cost_group_id = cc_group.cost_group_id
                                                             AND #stt_Earnings2.eor_id = cc_group.eor_id
                INNER JOIN Capspay.Cc_Cost_Group_Detail cc_group_details ON cc_group_details.cost_group_id = cc_group.cost_group_id
                                                                            AND cc_group_details.is_deleted = 0
                                                                            AND cc_group.is_deleted = 0
                INNER JOIN Capspay.Cc_Cost_Code ccd ON ccd.cost_code_id = cc_group_details.cost_code_id
                                                       AND ccd.eor_id = cc_group.eor_id
                                                       AND ccd.is_deleted = 0
                                                       AND isnull((ccd.tk1_val), '') = #stt_Earnings2.tk1_val
                                                       AND ccd.acct_type = cc_group.acct_type
                INNER JOIN Capspay.Cc_Cat_Type cc_type ON cc_type.cat_type_id = cc_group_details.cat_type_id
                                                          AND cc_type.eor_id = cc_group.eor_id
                                                          AND cc_type.is_deleted = 0
                WHERE      (isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
                             OR @P_Eor_Id = cc_group.eor_id)) cc ON cc.eor_id = e.eor_id
                                                                    AND cc.cost_group_id = COALESCE(proj.cost_group_id, cl.cost_group_id)
                                                                    AND isnull((cc.tk1_val), '') = isnull((e.tk1_val), '')
      LEFT JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = e.client_prod_job_num_id
                                                       AND cpjn.is_deleted = 0
      LEFT JOIN Capspay.Su_Tracking_Key_Set tk_set ON tk_set.tracking_key_set_id = COALESCE(proj.tracking_key_set_id, cl.tracking_key_set_id)
                                                      AND tk_set.is_deleted = 0
      WHERE     (@P_Res_State IS NULL
                  OR @P_Res_State = addr.state)
                AND (@P_Client_Prod_Job_Num_Id IS NULL
                      OR (cpjn.prod_job_num IN (SELECT client_prod_job_num_id
                                                FROM   #tmp_client_prod_job_num_id)))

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
                   pay_card_gross_id,
                   pay_card_id,
                   invoice_id,
                   timecard_billing_id,
                   timecard_header_id,
                   timecard_day_id,
                   pay_sheet_id,
                   tc_fringe_id,
                   invoice_group_id,
                   batch_id,
                   invoice_number,
                   client_id,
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
                   project_id,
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
                   schedule_occupation_id,
                   occupation,
                   union_local_id,
                   union_name,
                   is_corp,
                   eor_employee_id,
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
                    WHEN @P_Aggregate_By = 'Invoice' THEN
                      CONVERT(VARCHAR, b.invoice_num)
                    WHEN @P_Aggregate_By = 'Job' THEN
                      b.proj_name
                    WHEN @P_Aggregate_By = 'Employee' THEN
                      CONVERT(VARCHAR, b.ideor_employee)
                    ELSE
                      CONVERT(VARCHAR, b.invoice_num)
                  END) AS aggregateby,
                 NULL AS pay_card_gross_id,
                 b.idpay_card AS pay_card_id,
                 b.idinvoice,
                 b.idtimecard_billing,
                 b.idtimecard_header,
                 NULL AS timecard_day_id,
                 b.idpay_sheet,
                 NULL AS tc_fringe_id,
                 b.idinvoice_group,
                 b.idbatch,
                 b.invoice_num AS invoice_number,
                 b.idclient,
                 b.client_name,
                 (CASE
                    WHEN tk_set.tk1_name IS NULL
                          OR tk_set.tk1_name = '' THEN
                      ''
                    ELSE
                      tk_set.tk1_name
                  END) AS TK1_name,
                 (CASE
                    WHEN tk_set.tk2_name IS NULL
                          OR tk_set.tk2_name = '' THEN
                      ''
                    ELSE
                      tk_set.tk2_name
                  END) AS TK2_name,
                 (CASE
                    WHEN tk_set.tk3_name IS NULL
                          OR tk_set.tk3_name = '' THEN
                      ''
                    ELSE
                      tk_set.tk3_name
                  END) AS TK3_name,
                 (CASE
                    WHEN tk_set.tk4_name IS NULL
                          OR tk_set.tk4_name = '' THEN
                      ''
                    ELSE
                      tk_set.tk4_name
                  END) AS TK4_name,
                 (CASE
                    WHEN tk_set.tk5_name IS NULL
                          OR tk_set.tk5_name = '' THEN
                      ''
                    ELSE
                      tk_set.tk5_name
                  END) AS TK5_name,
                 (CASE
                    WHEN tk_set.tk6_name IS NULL
                          OR tk_set.tk6_name = '' THEN
                      ''
                    ELSE
                      tk_set.tk6_name
                  END) AS TK6_name,
                 (CASE
                    WHEN tk_set.tk7_name IS NULL
                          OR tk_set.tk7_name = '' THEN
                      ''
                    ELSE
                      tk_set.tk7_name
                  END) AS TK7_name,
                 (CASE
                    WHEN tk_set.tk8_name IS NULL
                          OR tk_set.tk8_name = '' THEN
                      ''
                    ELSE
                      tk_set.tk8_name
                  END) AS TK8_name,
                 (CASE
                    WHEN tk_set.tk9_name IS NULL
                          OR tk_set.tk9_name = '' THEN
                      ''
                    ELSE
                      tk_set.tk9_name
                  END) AS TK9_name,
                 (CASE
                    WHEN tk_set.tk10_name IS NULL
                          OR tk_set.tk10_name = '' THEN
                      ''
                    ELSE
                      tk_set.tk10_name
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
                 sched_occ.schedule_occupation_id,
                 ISNULL(cc.cost_group_detail_description, '') AS occupation,
                 un.union_local_id,
                 un.union_id AS union_name,
                 b.pay_card_is_corp AS is_corp,
                 b.ideor_employee AS eor_employee_Id,
                 isnull(b.eor_employee_last_name, '') + ', '
                 + isnull(b.eor_employee_first_name, '') + ' '
                 + isnull(b.eor_employee_middle_initial, '') AS employee_name,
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
                  END) + (CASE
                            WHEN oht.overhead_type = 'other' THEN
                              b.fee_amount
                            ELSE
                              0
                          END) AS other2,
                 (CASE
                    WHEN oht.overhead_type = 'other' THEN
                      0
                    ELSE
                      b.fee_amount
                  END) AS handling_fee,
                 isnull((cc.cat_type), '') AS ccattype,
                 cc.cat_type_description AS ccatdesc,
                 b.job_number AS cpono,
                 isnull((cpjn.prod_job_num), '') AS ccustprdno,
                 isnull((cpjn.description), '') AS cprddesc,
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
      FROM       #stt_billings b
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = b.idtimecard_header
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Vw_Timecard_Billing tcb ON b.idtimecard_billing = tcb.timecard_billing_id
                                                    AND tcb.is_deleted = 0
                                                    AND tcb.line_type = b.line_type
      LEFT JOIN  Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = b.idpay_sheet
                                            AND ps.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address addr ON addr.eor_employee_address_id = ps.eor_employee_address_res_id
                                                         AND addr.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client cl ON cl.client_id = b.idclient
                                         AND cl.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Project proj ON proj.project_id = b.idproject
                                            AND proj.is_deleted = 0
      LEFT JOIN  (SELECT     ccd.eor_id,
                             ccd.cost_code_id,
                             ccd.tk1_val,
                             ccd.tk2_val,
                             ccd.tk3_val,
                             ccd.tk4_val,
                             ccd.tk5_val,
                             ccd.tk6_val,
                             ccd.tk7_val,
                             ccd.tk8_val,
                             ccd.tk9_val,
                             ccd.tk10_val,
                             ccd.acct_type AS cost_code_acct_type,
                             ccd.description AS cost_code_description,
                             cc_group_details.description AS cost_group_detail_description,
                             cc_group.cost_group_id,
                             cc_group.cost_group,
                             cc_group.description AS cost_group_description,
                             cc_type.cat_type_id,
                             cc_type.cat_type,
                             cc_type.description AS cat_type_description
                  FROM       #stt_billings2
                  INNER JOIN Capspay.Cc_Cost_Group cc_group ON #stt_Billings2.cost_group_id = cc_group.cost_group_id
                                                               AND #stt_Billings2.ideor = cc_group.eor_id
                  INNER JOIN Capspay.Cc_Cost_Group_Detail cc_group_details ON cc_group_details.cost_group_id = cc_group.cost_group_id
                                                                              AND cc_group_details.is_deleted = 0
                                                                              AND cc_group.is_deleted = 0
                  INNER JOIN Capspay.Cc_Cost_Code ccd ON ccd.cost_code_id = cc_group_details.cost_code_id
                                                         AND ccd.eor_id = cc_group.eor_id
                                                         AND isnull((ccd.tk1_val), '') = #stt_Billings2.tk1_val
                                                         AND ccd.is_deleted = 0
                                                         AND ccd.acct_type = cc_group.acct_type
                  INNER JOIN Capspay.Cc_Cat_Type cc_type ON cc_type.cat_type_id = cc_group_details.cat_type_id
                                                            AND cc_type.eor_id = cc_group.eor_id
                                                            AND cc_type.is_deleted = 0
                  WHERE      (isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
                               OR @P_Eor_Id = cc_group.eor_id)) cc ON cc.eor_id = b.ideor
                                                                      AND cc.cost_group_id = COALESCE(proj.cost_group_id,cl.cost_group_id)
                                                                      AND isnull((cc.tk1_val), '') = isnull((b.tk1_val), '')
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = b.idclient_prod_job_num
                                                        AND cpjn.is_deleted = 0
      LEFT JOIN  Capspay.Su_Tracking_Key_Set tk_set ON tk_set.tracking_key_set_id = COALESCE(proj.tracking_key_set_id, cl.tracking_key_set_id)
                                                       AND tk_set.is_deleted = 0
      LEFT JOIN  Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                              AND un.is_deleted = 0
      LEFT JOIN  Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcb.schedule_occupation_id
                                                             AND sched_occ.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type fee_type ON fee_type.fee_type_id = b.idfee_type
                                                 AND fee_type.is_deleted = 0
      LEFT JOIN  Capspay.Cc_Overhead_Type oht ON oht.overhead_type_id = fee_type.overhead_type_id
                                                 AND oht.is_deleted = 0
      WHERE      (@P_Work_State IS NULL
                   OR b.work_state IN (SELECT work_state_id FROM #tmp_work_state_id))
                 AND (@P_Res_State IS NULL
                       OR @P_Res_State = addr.state)
                 AND (@P_Client_Prod_Job_Num_Id IS NULL
                       OR (cpjn.prod_job_num IN (SELECT client_prod_job_num_id
                                                 FROM   #tmp_client_prod_job_num_id)))

      UPDATE #stt_fringes
      SET    #stt_fringes.work_date = tcg.work_start_date,
             #stt_fringes.work_state = tcg.work_state
      FROM   #stt_fringes
             JOIN CapsPay.tc_timecard_gross tcg ON #stt_Fringes.idtimecard_header = tcg.timecard_header_id
                                                   AND tcg.is_deleted = 0;

      INSERT INTO #tworking
                  (record_type,
                   aggregateby,
                   pay_card_gross_id,
                   pay_card_id,
                   invoice_id,
                   timecard_billing_id,
                   timecard_header_id,
                   timecard_day_id,
                   pay_sheet_id,
                   tc_fringe_id,
                   invoice_group_id,
                   batch_id,
                   invoice_number,
                   client_id,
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
                   project_id,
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
                   schedule_occupation_id,
                   occupation,
                   union_local_id,
                   union_name,
                   is_corp,
                   eor_employee_id,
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
      SELECT     'Fringe' AS record_type,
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
                 NULL AS pay_card_gross_id,
                 f.idpay_card AS pay_card_id,
                 f.idinvoice,
                 NULL AS timecard_billing_id,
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
                    WHEN tk_set.tk1_name IS NULL
                          OR tk_set.tk1_name = '' THEN
                      ''
                    ELSE
                      tk_set.tk1_name
                  END) AS TK1_name,
                 (CASE
                    WHEN tk_set.tk2_name IS NULL
                          OR tk_set.tk2_name = '' THEN
                      ''
                    ELSE
                      tk_set.tk2_name
                  END) AS TK2_name,
                 (CASE
                    WHEN tk_set.tk3_name IS NULL
                          OR tk_set.tk3_name = '' THEN
                      ''
                    ELSE
                      tk_set.tk3_name
                  END) AS TK3_name,
                 (CASE
                    WHEN tk_set.tk4_name IS NULL
                          OR tk_set.tk4_name = '' THEN
                      ''
                    ELSE
                      tk_set.tk4_name
                  END) AS TK4_name,
                 (CASE
                    WHEN tk_set.tk5_name IS NULL
                          OR tk_set.tk5_name = '' THEN
                      ''
                    ELSE
                      tk_set.tk5_name
                  END) AS TK5_name,
                 (CASE
                    WHEN tk_set.tk6_name IS NULL
                          OR tk_set.tk6_name = '' THEN
                      ''
                    ELSE
                      tk_set.tk6_name
                  END) AS TK6_name,
                 (CASE
                    WHEN tk_set.tk7_name IS NULL
                          OR tk_set.tk7_name = '' THEN
                      ''
                    ELSE
                      tk_set.tk7_name
                  END) AS TK7_name,
                 (CASE
                    WHEN tk_set.tk8_name IS NULL
                          OR tk_set.tk8_name = '' THEN
                      ''
                    ELSE
                      tk_set.tk8_name
                  END) AS TK8_name,
                 (CASE
                    WHEN tk_set.tk9_name IS NULL
                          OR tk_set.tk9_name = '' THEN
                      ''
                    ELSE
                      tk_set.tk9_name
                  END) AS TK9_name,
                 (CASE
                    WHEN tk_set.tk10_name IS NULL
                          OR tk_set.tk10_name = '' THEN
                      ''
                    ELSE
                      tk_set.tk10_name
                  END) AS TK10_name,
                 f.proj_name AS project_name,
                 f.idproject,
                 f.job_number,
                 f.invoice_date,
                 f.work_date AS work_date,
                 f.work_state AS work_state,
                 NULL AS min_aggregateby_work_date,
                 NULL AS max_aggregateby_work_date,
                 NULL AS work_date_first,
                 NULL AS work_date_last,
                 (CASE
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
                                    WHEN isnull((f.tk3_val), '') = '' THEN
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
                                                                                          END) AS cost_code,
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
                 sched_occ.schedule_occupation_id,
                 cc.cost_group_detail_description AS occupation,
                 un.union_local_id,
                 un.union_id AS union_name,
                 f.pay_card_is_corp AS is_corp,
                 f.ideor_employee AS eor_employee_Id,
                 isnull(f.eor_employee_last_name, '') + ', '
                 + isnull(f.eor_employee_first_name, '') + ' '
                 + isnull(f.eor_employee_middle_initial, '') AS employee_name,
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
                 isnull((cpjn.prod_job_num), '') AS ccustprdno,
                 isnull((cpjn.description), '') AS cprddesc,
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
      FROM       #stt_fringes f
      LEFT JOIN  Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = f.idtimecard_header
                                                   AND tch.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = f.idtimecard_header
                                                AND tcd.timecard_day_id = f.idtimecard_day
                                                AND tcd.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe tcb ON f.idtc_fringe = tcb.tc_fringe_id
                                          AND tcb.is_deleted = 0
      LEFT JOIN  Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = f.idpay_sheet
                                            AND ps.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address addr ON addr.eor_employee_address_id = ps.eor_employee_address_res_id
                                                         AND addr.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Client cl ON cl.client_id = f.idclient
                                         AND cl.is_deleted = 0
      LEFT JOIN  Capspay.Cl_Project proj ON proj.project_id = f.idproject
                                            AND proj.is_deleted = 0
      LEFT JOIN  (SELECT     ccd.eor_id,
                             ccd.cost_code_id,
                             ccd.tk1_val,
                             ccd.tk2_val,
                             ccd.tk3_val,
                             ccd.tk4_val,
                             ccd.tk5_val,
                             ccd.tk6_val,
                             ccd.tk7_val,
                             ccd.tk8_val,
                             ccd.tk9_val,
                             ccd.tk10_val,
                             ccd.acct_type AS cost_code_acct_type,
                             ccd.description AS cost_code_description,
                             cc_group_details.description AS cost_group_detail_description,
                             cc_group.cost_group_id,
                             cc_group.cost_group,
                             cc_group.description AS cost_group_description,
                             cc_type.cat_type_id,
                             cc_type.cat_type,
                             cc_type.description AS cat_type_description
                  FROM       #stt_fringes2
                  INNER JOIN Capspay.Cc_Cost_Group cc_group ON #stt_Fringes2.idcost_group = cc_group.cost_group_id
                                                               AND #stt_Fringes2.ideor = cc_group.eor_id
                  INNER JOIN Capspay.Cc_Cost_Group_Detail cc_group_details ON cc_group_details.cost_group_id = cc_group.cost_group_id
                                                                              AND cc_group_details.is_deleted = 0
                                                                              AND cc_group.is_deleted = 0
                  INNER JOIN Capspay.Cc_Cost_Code ccd ON ccd.cost_code_id = cc_group_details.cost_code_id
                                                         AND ccd.eor_id = cc_group.eor_id
                                                         AND isnull((ccd.tk1_val), '') = #stt_Fringes2.tk1_val
                                                         AND ccd.is_deleted = 0
                                                         AND ccd.acct_type = cc_group.acct_type
                  INNER JOIN Capspay.Cc_Cat_Type cc_type ON cc_type.cat_type_id = cc_group_details.cat_type_id
                                                            AND cc_type.eor_id = cc_group.eor_id
                                                            AND cc_type.is_deleted = 0
                  WHERE      (isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
                               OR @P_Eor_Id = cc_group.eor_id)) cc ON cc.eor_id = f.ideor
                                                                      AND cc.cost_group_id = COALESCE(proj.cost_group_id,cl.cost_group_id)
                                                                      AND isnull((cc.tk1_val), '') = isnull((f.tk1_val), '')
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = f.idclient_prod_job_num
                                                        AND cpjn.is_deleted = 0
      LEFT JOIN  Capspay.Su_Tracking_Key_Set tk_set ON tk_set.tracking_key_set_id = COALESCE(proj.tracking_key_set_id, cl.tracking_key_set_id)
                                                       AND tk_set.is_deleted = 0
      LEFT JOIN  Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                              AND un.is_deleted = 0
      LEFT JOIN  Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcb.schedule_occupation_id
                                                             AND sched_occ.is_deleted = 0
      WHERE      f.fringe_line_pay_to_employee = 0
                 AND (@P_Work_State IS NULL
                       OR f.work_state IN (SELECT work_state_id FROM #tmp_work_state_id))
                 AND (@P_Res_State IS NULL
                       OR @P_Res_State = addr.state)
                 AND (@P_Client_Prod_Job_Num_Id IS NULL
                       OR (cpjn.prod_job_num IN (SELECT client_prod_job_num_id
                                                 FROM   #tmp_client_prod_job_num_id)))

      INSERT INTO #tworking
                  (record_type,
                   aggregateby,
                   pay_card_gross_id,
                   pay_card_id,
                   invoice_id,
                   timecard_billing_id,
                   timecard_header_id,
                   timecard_day_id,
                   pay_sheet_id,
                   tc_fringe_id,
                   invoice_group_id,
                   batch_id,
                   invoice_number,
                   client_id,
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
                   project_id,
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
                   schedule_occupation_id,
                   occupation,
                   union_local_id,
                   union_name,
                   is_corp,
                   eor_employee_id,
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
                NULL AS pay_card_gross_id,
                NULL AS pay_card_id,
                b.idinvoice,
                NULL AS timecard_billing_id,
                NULL AS timecard_header_id,
                NULL AS timecard_day_id,
                NULL AS pay_sheet_id,
                NULL AS tc_fringe_id,
                b.idinvoice_group,
                b.idbatch,
                b.invoice_num AS invoice_number,
                b.idclient,
                b.client_name,
                (CASE
                   WHEN tk_set.tk1_name IS NULL
                         OR tk_set.tk1_name = '' THEN
                     ''
                   ELSE
                     tk_set.tk1_name
                 END) AS TK1_name,
                (CASE
                   WHEN tk_set.tk2_name IS NULL
                         OR tk_set.tk2_name = '' THEN
                     ''
                   ELSE
                     tk_set.tk2_name
                 END) AS TK2_name,
                (CASE
                   WHEN tk_set.tk3_name IS NULL
                         OR tk_set.tk3_name = '' THEN
                     ''
                   ELSE
                     tk_set.tk3_name
                 END) AS TK3_name,
                (CASE
                   WHEN tk_set.tk4_name IS NULL
                         OR tk_set.tk4_name = '' THEN
                     ''
                   ELSE
                     tk_set.tk4_name
                 END) AS TK4_name,
                (CASE
                   WHEN tk_set.tk5_name IS NULL
                         OR tk_set.tk5_name = '' THEN
                     ''
                   ELSE
                     tk_set.tk5_name
                 END) AS TK5_name,
                (CASE
                   WHEN tk_set.tk6_name IS NULL
                         OR tk_set.tk6_name = '' THEN
                     ''
                   ELSE
                     tk_set.tk6_name
                 END) AS TK6_name,
                (CASE
                   WHEN tk_set.tk7_name IS NULL
                         OR tk_set.tk7_name = '' THEN
                     ''
                   ELSE
                     tk_set.tk7_name
                 END) AS TK7_name,
                (CASE
                   WHEN tk_set.tk8_name IS NULL
                         OR tk_set.tk8_name = '' THEN
                     ''
                   ELSE
                     tk_set.tk8_name
                 END) AS TK8_name,
                (CASE
                   WHEN tk_set.tk9_name IS NULL
                         OR tk_set.tk9_name = '' THEN
                     ''
                   ELSE
                     tk_set.tk9_name
                 END) AS TK9_name,
                (CASE
                   WHEN tk_set.tk10_name IS NULL
                         OR tk_set.tk10_name = '' THEN
                     ''
                   ELSE
                     tk_set.tk10_name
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
                NULL AS schedule_occupation_id,
                cc.cost_group_detail_description AS occupation,
                NULL AS union_local_id,
                NULL AS union_name,
                NULL AS is_corp,
                NULL AS eor_employee_Id,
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
                   WHEN oht.overhead_type IN('PEN', 'PW') THEN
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
                   WHEN oht.overhead_type IN('PEN', 'PW') THEN
                     0
                   ELSE
                     b.amount
                 END) AS handling_fee,
                isnull((cc.cat_type), '') AS ccattype,
                cc.cat_type_description AS ccatdesc,
                b.job_number AS cpono,
                isnull((cpjn.prod_job_num), '') AS ccustprdno,
                isnull((cpjn.description), '') AS cprddesc,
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
      LEFT JOIN Capspay.Cl_Client cl ON cl.client_id = b.idclient
                                        AND cl.is_deleted = 0
      LEFT JOIN Capspay.Cl_Project proj ON proj.project_id = b.idproject
                                           AND proj.is_deleted = 0
      LEFT JOIN(SELECT     ccd.eor_id,
                           ccd.cost_code_id,
                           ccd.tk1_val,
                           ccd.tk2_val,
                           ccd.tk3_val,
                           ccd.tk4_val,
                           ccd.tk5_val,
                           ccd.tk6_val,
                           ccd.tk7_val,
                           ccd.tk8_val,
                           ccd.tk9_val,
                           ccd.tk10_val,
                           ccd.acct_type AS cost_code_acct_type,
                           ccd.description AS cost_code_description,
                           cc_group_details.description AS cost_group_detail_description,
                           cc_group.cost_group_id,
                           cc_group.cost_group,
                           cc_group.description AS cost_group_description,
                           cc_type.cat_type_id,
                           cc_type.cat_type,
                           cc_type.description AS cat_type_description
                FROM       #stt_batch_billings2
                INNER JOIN Capspay.Cc_Cost_Group cc_group ON #stt_Batch_Billings2.cost_group_id = cc_group.cost_group_id
                                                             AND #stt_Batch_Billings2.ideor = cc_group.eor_id
                INNER JOIN Capspay.Cc_Cost_Group_Detail cc_group_details ON cc_group_details.cost_group_id = cc_group.cost_group_id
                                                                            AND cc_group_details.is_deleted = 0
                                                                            AND cc_group.is_deleted = 0
                INNER JOIN Capspay.Cc_Cost_Code ccd ON ccd.cost_code_id = cc_group_details.cost_code_id
                                                       AND ccd.eor_id = cc_group.eor_id
                                                       AND isnull((ccd.tk1_val), '') = #stt_Batch_Billings2.tk1_val
                                                       AND ccd.is_deleted = 0
                                                       AND ccd.acct_type = cc_group.acct_type
                INNER JOIN Capspay.Cc_Cat_Type cc_type ON cc_type.cat_type_id = cc_group_details.cat_type_id
                                                          AND cc_type.eor_id = cc_group.eor_id
                                                          AND cc_type.is_deleted = 0
                WHERE      (isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
                             OR @P_Eor_Id = cc_group.eor_id)) cc ON cc.eor_id = b.ideor
                                                                    AND cc.cost_group_id = COALESCE(proj.cost_group_id, cl.cost_group_id)
                                                                    AND isnull((cc.tk1_val), '') = isnull((b.tk1_val), '')
      LEFT JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = b.idclient_prod_job_num
                                                       AND cpjn.is_deleted = 0
      LEFT JOIN Capspay.Su_Tracking_Key_Set tk_set ON tk_set.tracking_key_set_id = COALESCE(proj.tracking_key_set_id, cl.tracking_key_set_id)
                                                      AND tk_set.is_deleted = 0
      LEFT JOIN Capspay.Cf_Fee_Type fee_type ON fee_type.fee_type_id = b.idfee_type
                                                AND fee_type.is_deleted = 0
      LEFT JOIN Capspay.Cc_Overhead_Type oht ON oht.overhead_type_id = fee_type.overhead_type_id
                                                AND oht.is_deleted = 0
      WHERE     (@P_Client_Prod_Job_Num_Id IS NULL
                  OR (cpjn.prod_job_num IN (SELECT client_prod_job_num_id
                                            FROM   #tmp_client_prod_job_num_id)))

      -- Ticket -- 2154 - Use Production Company for Client Name if it's available
      UPDATE #tworking
      SET    client_name = cl_billing_contact.production_company
      FROM   #tworking
             INNER JOIN Capspay.Cl_Client_Billing_Contact cl_billing_contact ON cl_billing_contact.client_id = #tworking.client_id
                                                                                AND cl_billing_contact.addr_type = 'P'
                                                                                AND cl_billing_contact.is_deleted = 0
      WHERE  isnull((cl_billing_contact.production_company), '') != ''

      UPDATE #tworking
      SET    work_date_first = i.work_date_first,
             work_date_last = i.work_date_last
      FROM   #tworking w
             INNER JOIN(SELECT twe.eor_employee_id,
                               twe.aggregateby,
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
						JOIN #stt_earnings ste ON ste.pay_card_gross_id = twe.pay_card_gross_id AND ste.pay_card_id = twe.pay_card_id
                        GROUP  BY
                         twe.eor_employee_id,
                         twe.aggregateby) i ON i.eor_employee_id = w.eor_employee_id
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
						JOIN #stt_earnings ste ON ste.pay_card_gross_id = twe.pay_card_gross_id AND ste.pay_card_id = twe.pay_card_id
                        GROUP  BY
                         twe.aggregateby) i ON i.aggregateby = w.aggregateby

	   SELECT DISTINCT aggregateby,invoice_id,
			 STUFF((SELECT DISTINCT
						  concat(',', batch_id)
				    FROM   #tworking i
				    WHERE  i.aggregateby = o.aggregateby
				    AND i.invoice_id=o.invoice_id
				    FOR Xml Path ('')), 1, 1, '') AS batch_id_group
				    INTO #tmp_concat_batches
	   FROM   #tworking o

      UPDATE #tworking
      SET    batch_id_group = i.batch_id_group
      FROM   #tworking w
             INNER JOIN #tmp_concat_batches i ON i.aggregateby = w.aggregateby
				    AND w.invoice_id=i.invoice_id

      --	for features, indicator for Hol Accrual	
      INSERT #tmpids
      SELECT DISTINCT
             pay_card_id,
             timecard_header_id
      FROM   #tworking

      UPDATE #tworking
      SET    is_holiday_accrued = 1
      FROM   #tworking w,
             (SELECT     i.pay_card_id,
                         SUM(isnull(tcf.fringe_amount, 0)) AS holiday_accrued_amount
              FROM       #tmpids i
              INNER JOIN Capspay.Tc_Fringe tcf ON i.timecard_header_id = tcf.timecard_header_id
                                                  AND tcf.is_deleted = 0
              INNER JOIN Capspay.Fr_Fringe_Line frLine ON tcf.fr_fringe_line_id = frLine.fr_fringe_line_id AND frLine.Is_Info_Only=0
              INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
              WHERE      frType.is_holiday = 1
                         AND frLine.is_pay_to_employee = 0
              GROUP      BY
               i.pay_card_id) hol
      WHERE  hol.holiday_accrued_amount != 0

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
                    fringetotal,
                    linetotal,
                    eff_rate_numerator,
                    eff_rate_denominator,
                    logo_path,
                    eor_name,
                    user_name,
                    parameters)
            SELECT aggregateby,
                   tk1_val AS cost_code,
                   tk1_name,
                   '' AS TK2_name,
                   '' AS TK3_name,
                   '' AS TK4_name,
                   '' AS TK5_name,
                   '' AS TK6_name,
                   '' AS TK7_name,
                   '' AS TK8_name,
                   '' AS TK9_name,
                   '' AS TK10_name,
                   tk1_val,
                   '' AS tk2_val,
                   '' AS tk3_val,
                   '' AS tk4_val,
                   '' AS tk5_val,
                   '' AS tk6_val,
                   '' AS tk7_val,
                   '' AS tk8_val,
                   '' AS tk9_val,
                   '' AS tk10_val,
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
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS FringeTotal,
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
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   @V_Logo_Path AS logo_path,
                   @V_Eor_Name AS eor_name,
                   @V_User_Name,
                   @V_Param_Str AS parameters
            FROM   #tworking
            WHERE  isnull((tk1_val), '') <> ''
            GROUP  BY
              aggregateby,
              tk1_name,
              tk1_val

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
                    --TotalWagesHours2,
                    --TotalWagesDollars2,
                    fringetotal,
                    --FringeTotal2,
                    linetotal,
                    eff_rate_numerator,
                    eff_rate_denominator,
                    logo_path,
                    eor_name,
                    user_name,
                    parameters)
            SELECT aggregateby,
                   (CASE
                      WHEN isnull((tk1_val), '') = '' THEN
                        ''
                      ELSE
                        tk1_val
                    END) + (CASE
                              WHEN isnull((tk2_val), '') = '' THEN
                                ''
                              ELSE
                                '|' + tk2_val
                            END) AS cost_code,
                   tk1_name,
                   tk2_name,
                   '' AS TK3_name,
                   '' AS TK4_name,
                   '' AS TK5_name,
                   '' AS TK6_name,
                   '' AS TK7_name,
                   '' AS TK8_name,
                   '' AS TK9_name,
                   '' AS TK10_name,
                   tk1_val,
                   tk2_val,
                   '' AS tk3_val,
                   '' AS tk4_val,
                   '' AS tk5_val,
                   '' AS tk6_val,
                   '' AS tk7_val,
                   '' AS tk8_val,
                   '' AS tk9_val,
                   '' AS tk10_val,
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
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS FringeTotal,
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
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   @V_Logo_Path AS logo_path,
                   @V_Eor_Name AS eor_name,
                   @V_User_Name,
                   @V_Param_Str AS parameters
            FROM   #tworking
            WHERE  isnull((tk1_val), '') <> ''
                   AND isnull((tk2_val), '') <> ''
            GROUP  BY
              aggregateby,
              tk1_name,
              tk2_name,
              tk1_val,
              tk2_val,
              concat((CASE
                        WHEN isnull(tk1_val, '') = '' THEN
                          ''
                        ELSE
                          tk1_val
                      END), (CASE
                               WHEN isnull(tk2_val, '') = '' THEN
                                 ''
                               ELSE
                                 concat('|', tk2_val)
                             END))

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
                    --TotalWagesHours2,
                    --TotalWagesDollars2,
                    fringetotal,
                    --FringeTotal2,
                    linetotal,
                    eff_rate_numerator,
                    eff_rate_denominator,
                    logo_path,
                    eor_name,
                    user_name,
                    parameters)
            SELECT aggregateby,
                   (CASE
                      WHEN isnull(tk1_val, '') = '' THEN
                        ''
                      ELSE
                        tk1_val
                    END) + (CASE
                              WHEN isnull(tk2_val, '') = '' THEN
                                ''
                              ELSE
                                '|' + tk2_val
                            END) + (CASE
                                      WHEN isnull(tk3_val, '') = '' THEN
                                        ''
                                      ELSE
                                        '|' + tk3_val
                                    END) AS cost_code,
                   tk1_name,
                   tk2_name,
                   tk3_name,
                   '' AS TK4_name,
                   '' AS TK5_name,
                   '' AS TK6_name,
                   '' AS TK7_name,
                   '' AS TK8_name,
                   '' AS TK9_name,
                   '' AS TK10_name,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   '' AS tk4_val,
                   '' AS tk5_val,
                   '' AS tk6_val,
                   '' AS tk7_val,
                   '' AS tk8_val,
                   '' AS tk9_val,
                   '' AS tk10_val,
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
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0) + isnull(other2, 0)
                       + isnull(handling_fee, 0)) AS FringeTotal,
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
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   @V_Logo_Path AS logo_path,
                   @V_Eor_Name AS eor_name,
                   @V_User_Name,
                   @V_Param_Str AS parameters
            FROM   #tworking
            WHERE  isnull((tk1_val), '') <> ''
                   AND isnull((tk2_val), '') <> ''
                   AND isnull((tk3_val), '') <> ''
            GROUP  BY
              aggregateby,
              tk1_name,
              tk2_name,
              tk3_name,
              tk1_val,
              tk2_val,
              tk3_val,
              concat((CASE
                        WHEN isnull(tk1_val, '') = '' THEN
                          ''
                        ELSE
                          tk1_val
                      END), (CASE
                               WHEN isnull(tk2_val, '') = '' THEN
                                 ''
                               ELSE
                                 concat('|', tk2_val)
                             END), (CASE
                                      WHEN isnull(tk3_val, '') = '' THEN
                                        ''
                                      ELSE
                                        concat('|', tk3_val)
                                    END))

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
                    logo_path,
                    eor_name,
                    user_name,
                    parameters)
            SELECT aggregateby,
                   (CASE
                      WHEN isnull((tk1_val), '') = '' THEN
                        ''
                      ELSE
                        tk1_val
                    END) + (CASE
                              WHEN isnull((tk2_val), '') = '' THEN
                                ''
                              ELSE
                                '|' + tk2_val
                            END) + (CASE
                                      WHEN isnull((tk3_val), '') = '' THEN
                                        ''
                                      ELSE
                                        '|' + tk3_val
                                    END) + (CASE
                                              WHEN isnull((tk4_val), '') = '' THEN
                                                ''
                                              ELSE
                                                '|' + tk4_val
                                            END) AS cost_code,
                   tk1_name,
                   tk2_name,
                   tk3_name,
                   tk4_name,
                   '' AS TK5_name,
                   '' AS TK6_name,
                   '' AS TK7_name,
                   '' AS TK8_name,
                   '' AS TK9_name,
                   '' AS TK10_name,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   '' AS tk5_val,
                   '' AS tk6_val,
                   '' AS tk7_val,
                   '' AS tk8_val,
                   '' AS tk9_val,
                   '' AS tk10_val,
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
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   @V_Logo_Path AS logo_path,
                   @V_Eor_Name AS eor_name,
                   @V_User_Name,
                   @V_Param_Str AS parameters
            FROM   #tworking
            WHERE  isnull((tk1_val), '') <> ''
                   AND isnull((tk2_val), '') <> ''
                   AND isnull((tk3_val), '') <> ''
                   AND isnull((tk4_val), '') <> ''
            GROUP  BY
              aggregateby,
              tk1_name,
              tk2_name,
              tk3_name,
              tk4_name,
              tk1_val,
              tk2_val,
              tk3_val,
              tk4_val,
              concat((CASE
                        WHEN isnull(tk1_val, '') = '' THEN
                          ''
                        ELSE
                          tk1_val
                      END), (CASE
                               WHEN isnull(tk2_val, '') = '' THEN
                                 ''
                               ELSE
                                 concat('|', tk2_val)
                             END), (CASE
                                      WHEN isnull(tk3_val, '') = '' THEN
                                        ''
                                      ELSE
                                        concat('|', tk3_val)
                                    END), (CASE
                                             WHEN isnull(tk4_val, '') = '' THEN
                                               ''
                                             ELSE
                                               concat('|', tk4_val)
                                           END))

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
                    logo_path,
                    eor_name,
                    user_name,
                    parameters)
            SELECT aggregateby,
                   (CASE
                      WHEN isnull((tk1_val), '') = '' THEN
                        ''
                      ELSE
                        tk1_val
                    END) + (CASE
                              WHEN isnull((tk2_val), '') = '' THEN
                                ''
                              ELSE
                                '|' + tk2_val
                            END) + (CASE
                                      WHEN isnull((tk3_val), '') = '' THEN
                                        ''
                                      ELSE
                                        '|' + tk3_val
                                    END) + (CASE
                                              WHEN isnull((tk4_val), '') = '' THEN
                                                ''
                                              ELSE
                                                '|' + tk4_val
                                            END) + (CASE
                                                      WHEN isnull((tk5_val), '') = '' THEN
                                                        ''
                                                      ELSE
                                                        '|' + tk5_val
                                                    END) AS cost_code,
                   tk1_name,
                   tk2_name,
                   tk3_name,
                   tk4_name,
                   tk5_name,
                   '' AS TK6_name,
                   '' AS TK7_name,
                   '' AS TK8_name,
                   '' AS TK9_name,
                   '' AS TK10_name,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   '' AS tk6_val,
                   '' AS tk7_val,
                   '' AS tk8_val,
                   '' AS tk9_val,
                   '' AS tk10_val,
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
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   @V_Logo_Path AS logo_path,
                   @V_Eor_Name AS eor_name,
                   @V_User_Name,
                   @V_Param_Str AS parameters
            FROM   #tworking
            WHERE  isnull((tk1_val), '') <> ''
                   AND isnull((tk2_val), '') <> ''
                   AND isnull((tk3_val), '') <> ''
                   AND isnull((tk4_val), '') <> ''
                   AND isnull((tk5_val), '') <> ''
            GROUP  BY
              aggregateby,
              tk1_name,
              tk2_name,
              tk3_name,
              tk4_name,
              tk5_name,
              tk1_val,
              tk2_val,
              tk3_val,
              tk4_val,
              tk5_val,
              (CASE
                 WHEN isnull((tk1_val), '') = '' THEN
                   ''
                 ELSE
                   tk1_val
               END) + concat((CASE
                                WHEN isnull(tk1_val, '') = '' THEN
                                  ''
                                ELSE
                                  tk1_val
                              END), (CASE
                                       WHEN isnull(tk2_val, '') = '' THEN
                                         ''
                                       ELSE
                                         concat('|', tk2_val)
                                     END), (CASE
                                              WHEN isnull(tk3_val, '') = '' THEN
                                                ''
                                              ELSE
                                                concat('|', tk3_val)
                                            END), (CASE
                                                     WHEN isnull(tk4_val, '') = '' THEN
                                                       ''
                                                     ELSE
                                                       concat('|', tk4_val)
                                                   END), (CASE
                                                            WHEN isnull(tk5_val, '') = '' THEN
                                                              ''
                                                            ELSE
                                                              concat('|', tk5_val)
                                                          END))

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
                    logo_path,
                    eor_name,
                    user_name,
                    parameters)
            SELECT aggregateby,
                   (CASE
                      WHEN isnull((tk1_val), '') = '' THEN
                        ''
                      ELSE
                        tk1_val
                    END) + (CASE
                              WHEN isnull((tk2_val), '') = '' THEN
                                ''
                              ELSE
                                '|' + tk2_val
                            END) + (CASE
                                      WHEN isnull((tk3_val), '') = '' THEN
                                        ''
                                      ELSE
                                        '|' + tk3_val
                                    END) + (CASE
                                              WHEN isnull((tk4_val), '') = '' THEN
                                                ''
                                              ELSE
                                                '|' + tk4_val
                                            END) + (CASE
                                                      WHEN isnull((tk5_val), '') = '' THEN
                                                        ''
                                                      ELSE
                                                        '|' + tk5_val
                                                    END) + (CASE
                                                              WHEN isnull((tk6_val), '') = '' THEN
                                                                ''
                                                              ELSE
                                                                '|' + tk6_val
                                                            END) AS cost_code,
                   tk1_name,
                   tk2_name,
                   tk3_name,
                   tk4_name,
                   tk5_name,
                   tk6_name,
                   '' AS TK7_name,
                   '' AS TK8_name,
                   '' AS TK9_name,
                   '' AS TK10_name,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   tk6_val,
                   '' AS tk7_val,
                   '' AS tk8_val,
                   '' AS tk9_val,
                   '' AS tk10_val,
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
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   @V_Logo_Path AS logo_path,
                   @V_Eor_Name AS eor_name,
                   @V_User_Name,
                   @V_Param_Str AS parameters
            FROM   #tworking
            WHERE  isnull((tk1_val), '') <> ''
                   AND isnull((tk2_val), '') <> ''
                   AND isnull((tk3_val), '') <> ''
                   AND isnull((tk4_val), '') <> ''
                   AND isnull((tk5_val), '') <> ''
                   AND isnull((tk6_val), '') <> ''
            GROUP  BY
              aggregateby,
              tk1_name,
              tk2_name,
              tk3_name,
              tk4_name,
              tk5_name,
              tk6_name,
              tk1_val,
              tk2_val,
              tk3_val,
              tk4_val,
              tk5_val,
              tk6_val,
              (CASE
                 WHEN isnull((tk1_val), '') = '' THEN
                   ''
                 ELSE
                   tk1_val
               END) + concat((CASE
                                WHEN isnull(tk1_val, '') = '' THEN
                                  ''
                                ELSE
                                  tk1_val
                              END), (CASE
                                       WHEN isnull(tk2_val, '') = '' THEN
                                         ''
                                       ELSE
                                         concat('|', tk2_val)
                                     END), (CASE
                                              WHEN isnull(tk3_val, '') = '' THEN
                                                ''
                                              ELSE
                                                concat('|', tk3_val)
                                            END), (CASE
                                                     WHEN isnull(tk4_val, '') = '' THEN
                                                       ''
                                                     ELSE
                                                       concat('|', tk4_val)
                                                   END), (CASE
                                                            WHEN isnull(tk5_val, '') = '' THEN
                                                              ''
                                                            ELSE
                                                              concat('|', tk5_val)
                                                          END), (CASE
                                                                   WHEN isnull(tk6_val, '') = '' THEN
                                                                     ''
                                                                   ELSE
                                                                     concat('|', tk6_val)
                                                                 END))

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
                    logo_path,
                    eor_name,
                    user_name,
                    parameters)
            SELECT aggregateby,
                   (CASE
                      WHEN isnull((tk1_val), '') = '' THEN
                        ''
                      ELSE
                        tk1_val
                    END) + (CASE
                              WHEN isnull((tk2_val), '') = '' THEN
                                ''
                              ELSE
                                '|' + tk2_val
                            END) + (CASE
                                      WHEN isnull((tk3_val), '') = '' THEN
                                        ''
                                      ELSE
                                        '|' + tk3_val
                                    END) + (CASE
                                              WHEN isnull((tk4_val), '') = '' THEN
                                                ''
                                              ELSE
                                                '|' + tk4_val
                                            END) + (CASE
                                                      WHEN isnull((tk5_val), '') = '' THEN
                                                        ''
                                                      ELSE
                                                        '|' + tk5_val
                                                    END) + (CASE
                                                              WHEN isnull((tk6_val), '') = '' THEN
                                                                ''
                                                              ELSE
                                                                '|' + tk6_val
                                                            END) + (CASE
                                                                      WHEN isnull((tk7_val), '') = '' THEN
                                                                        ''
                                                                      ELSE
                                                                        '|' + tk7_val
                                                                    END) AS cost_code,
                   tk1_name,
                   tk2_name,
                   tk3_name,
                   tk4_name,
                   tk5_name,
                   tk6_name,
                   tk7_name,
                   '' AS TK8_name,
                   '' AS TK9_name,
                   '' AS TK10_name,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   tk6_val,
                   tk7_val,
                   '' AS tk8_val,
                   '' AS tk9_val,
                   '' AS tk10_val,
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
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   @V_Logo_Path AS logo_path,
                   @V_Eor_Name AS eor_name,
                   @V_User_Name,
                   @V_Param_Str AS parameters
            FROM   #tworking
            WHERE  isnull((tk1_val), '') <> ''
                   AND isnull((tk2_val), '') <> ''
                   AND isnull((tk3_val), '') <> ''
                   AND isnull((tk4_val), '') <> ''
                   AND isnull((tk5_val), '') <> ''
                   AND isnull((tk6_val), '') <> ''
                   AND isnull((tk7_val), '') <> ''
            GROUP  BY
              aggregateby,
              tk1_name,
              tk2_name,
              tk3_name,
              tk4_name,
              tk5_name,
              tk6_name,
              tk7_name,
              tk1_val,
              tk2_val,
              tk3_val,
              tk4_val,
              tk5_val,
              tk6_val,
              tk7_val,
              (CASE
                 WHEN isnull((tk1_val), '') = '' THEN
                   ''
                 ELSE
                   tk1_val
               END) + concat((CASE
                                WHEN isnull(tk1_val, '') = '' THEN
                                  ''
                                ELSE
                                  tk1_val
                              END), (CASE
                                       WHEN isnull(tk2_val, '') = '' THEN
                                         ''
                                       ELSE
                                         concat('|', tk2_val)
                                     END), (CASE
                                              WHEN isnull(tk3_val, '') = '' THEN
                                                ''
                                              ELSE
                                                concat('|', tk3_val)
                                            END), (CASE
                                                     WHEN isnull(tk4_val, '') = '' THEN
                                                       ''
                                                     ELSE
                                                       concat('|', tk4_val)
                                                   END), (CASE
                                                            WHEN isnull(tk5_val, '') = '' THEN
                                                              ''
                                                            ELSE
                                                              concat('|', tk5_val)
                                                          END), (CASE
                                                                   WHEN isnull(tk6_val, '') = '' THEN
                                                                     ''
                                                                   ELSE
                                                                     concat('|', tk6_val)
                                                                 END), (CASE
                                                                          WHEN isnull(tk7_val, '') = '' THEN
                                                                            ''
                                                                          ELSE
                                                                            concat('|', tk7_val)
                                                                        END))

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
                    logo_path,
                    eor_name,
                    user_name,
                    parameters)
            SELECT aggregateby,
                   (CASE
                      WHEN isnull((tk1_val), '') = '' THEN
                        ''
                      ELSE
                        tk1_val
                    END) + (CASE
                              WHEN isnull((tk2_val), '') = '' THEN
                                ''
                              ELSE
                                '|' + tk2_val
                            END) + (CASE
                                      WHEN isnull((tk3_val), '') = '' THEN
                                        ''
                                      ELSE
                                        '|' + tk3_val
                                    END) + (CASE
                                              WHEN isnull((tk4_val), '') = '' THEN
                                                ''
                                              ELSE
                                                '|' + tk4_val
                                            END) + (CASE
                                                      WHEN isnull((tk5_val), '') = '' THEN
                                                        ''
                                                      ELSE
                                                        '|' + tk5_val
                                                    END) + (CASE
                                                              WHEN isnull((tk6_val), '') = '' THEN
                                                                ''
                                                              ELSE
                                                                '|' + tk6_val
                                                            END) + (CASE
                                                                      WHEN isnull((tk7_val), '') = '' THEN
                                                                        ''
                                                                      ELSE
                                                                        '|' + tk7_val
                                                                    END) + (CASE
                                                                              WHEN isnull((tk8_val), '') = '' THEN
                                                                                ''
                                                                              ELSE
                                                                                '|' + tk8_val
                                                                            END) AS cost_code,
                   tk1_name,
                   tk2_name,
                   tk3_name,
                   tk4_name,
                   tk5_name,
                   tk6_name,
                   tk7_name,
                   tk8_name,
                   '' AS TK9_name,
                   '' AS TK10_name,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   tk6_val,
                   tk7_val,
                   tk8_val,
                   '' AS tk9_val,
                   '' AS tk10_val,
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
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   @V_Logo_Path AS logo_path,
                   @V_Eor_Name AS eor_name,
                   @V_User_Name,
                   @V_Param_Str AS parameters
            FROM   #tworking
            WHERE  isnull((tk1_val), '') <> ''
                   AND isnull((tk2_val), '') <> ''
                   AND isnull((tk3_val), '') <> ''
                   AND isnull((tk4_val), '') <> ''
                   AND isnull((tk5_val), '') <> ''
                   AND isnull((tk6_val), '') <> ''
                   AND isnull((tk7_val), '') <> ''
                   AND isnull((tk8_val), '') <> ''
            GROUP  BY
              aggregateby,
              tk1_name,
              tk2_name,
              tk3_name,
              tk4_name,
              tk5_name,
              tk6_name,
              tk7_name,
              tk8_name,
              tk1_val,
              tk2_val,
              tk3_val,
              tk4_val,
              tk5_val,
              tk6_val,
              tk7_val,
              tk8_val,
              concat((CASE
                        WHEN isnull(tk1_val, '') = '' THEN
                          ''
                        ELSE
                          tk1_val
                      END), (CASE
                               WHEN isnull(tk2_val, '') = '' THEN
                                 ''
                               ELSE
                                 concat('|', tk2_val)
                             END), (CASE
                                      WHEN isnull(tk3_val, '') = '' THEN
                                        ''
                                      ELSE
                                        concat('|', tk3_val)
                                    END), (CASE
                                             WHEN isnull(tk4_val, '') = '' THEN
                                               ''
                                             ELSE
                                               concat('|', tk4_val)
                                           END), (CASE
                                                    WHEN isnull(tk5_val, '') = '' THEN
                                                      ''
                                                    ELSE
                                                      concat('|', tk5_val)
                                                  END), (CASE
                                                           WHEN isnull(tk6_val, '') = '' THEN
                                                             ''
                                                           ELSE
                                                             concat('|', tk6_val)
                                                         END), (CASE
                                                                  WHEN isnull(tk7_val, '') = '' THEN
                                                                    ''
                                                                  ELSE
                                                                    concat('|', tk7_val)
                                                                END), (CASE
                                                                         WHEN isnull(tk8_val, '') = '' THEN
                                                                           ''
                                                                         ELSE
                                                                           concat('|', tk8_val)
                                                                       END))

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
                    logo_path,
                    eor_name,
                    user_name,
                    parameters)
            SELECT aggregateby,
                   (CASE
                      WHEN isnull((tk1_val), '') = '' THEN
                        ''
                      ELSE
                        tk1_val
                    END) + (CASE
                              WHEN isnull((tk2_val), '') = '' THEN
                                ''
                              ELSE
                                '|' + tk2_val
                            END) + (CASE
                                      WHEN isnull((tk3_val), '') = '' THEN
                                        ''
                                      ELSE
                                        '|' + tk3_val
                                    END) + (CASE
                                              WHEN isnull((tk4_val), '') = '' THEN
                                                ''
                                              ELSE
                                                '|' + tk4_val
                                            END) + (CASE
                                                      WHEN isnull((tk5_val), '') = '' THEN
                                                        ''
                                                      ELSE
                                                        '|' + tk5_val
                                                    END) + (CASE
                                                              WHEN isnull((tk6_val), '') = '' THEN
                                                                ''
                                                              ELSE
                                                                '|' + tk6_val
                                                            END) + (CASE
                                                                      WHEN isnull((tk7_val), '') = '' THEN
                                                                        ''
                                                                      ELSE
                                                                        '|' + tk7_val
                                                                    END) + (CASE
                                                                              WHEN isnull((tk8_val), '') = '' THEN
                                                                                ''
                                                                              ELSE
                                                                                '|' + tk8_val
                                                                            END) + (CASE
                                                                                      WHEN isnull((tk9_val), '') = '' THEN
                                                                                        ''
                                                                                      ELSE
                                                                                        '|' + tk9_val
                                                                                    END) AS cost_code,
                   tk1_name,
                   tk2_name,
                   tk3_name,
                   tk4_name,
                   tk5_name,
                   tk6_name,
                   tk7_name,
                   tk8_name,
                   tk9_name,
                   '' AS TK10_name,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   tk6_val,
                   tk7_val,
                   tk8_val,
                   tk9_val,
                   '' AS tk10_val,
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
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   @V_Logo_Path AS logo_path,
                   @V_Eor_Name AS eor_name,
                   @V_User_Name,
                   @V_Param_Str AS parameters
            FROM   #tworking
            WHERE  isnull((tk1_val), '') <> ''
                   AND isnull((tk2_val), '') <> ''
                   AND isnull((tk3_val), '') <> ''
                   AND isnull((tk4_val), '') <> ''
                   AND isnull((tk5_val), '') <> ''
                   AND isnull((tk6_val), '') <> ''
                   AND isnull((tk7_val), '') <> ''
                   AND isnull((tk8_val), '') <> ''
                   AND isnull((tk9_val), '') <> ''
            GROUP  BY
              aggregateby,
              tk1_name,
              tk2_name,
              tk3_name,
              tk4_name,
              tk5_name,
              tk6_name,
              tk7_name,
              tk8_name,
              tk9_name,
              tk1_val,
              tk2_val,
              tk3_val,
              tk4_val,
              tk5_val,
              tk6_val,
              tk7_val,
              tk8_val,
              tk9_val,
              (CASE
                 WHEN isnull((tk1_val), '') = '' THEN
                   ''
                 ELSE
                   tk1_val
               END) + concat((CASE
                                WHEN isnull(tk1_val, '') = '' THEN
                                  ''
                                ELSE
                                  tk1_val
                              END), (CASE
                                       WHEN isnull(tk2_val, '') = '' THEN
                                         ''
                                       ELSE
                                         concat('|', tk2_val)
                                     END), (CASE
                                              WHEN isnull(tk3_val, '') = '' THEN
                                                ''
                                              ELSE
                                                concat('|', tk3_val)
                                            END), (CASE
                                                     WHEN isnull(tk4_val, '') = '' THEN
                                                       ''
                                                     ELSE
                                                       concat('|', tk4_val)
                                                   END), (CASE
                                                            WHEN isnull(tk5_val, '') = '' THEN
                                                              ''
                                                            ELSE
                                                              concat('|', tk5_val)
                                                          END), (CASE
                                                                   WHEN isnull(tk6_val, '') = '' THEN
                                                                     ''
                                                                   ELSE
                                                                     concat('|', tk6_val)
                                                                 END), (CASE
                                                                          WHEN isnull(tk7_val, '') = '' THEN
                                                                            ''
                                                                          ELSE
                                                                            concat('|', tk7_val)
                                                                        END), (CASE
                                                                                 WHEN isnull(tk8_val, '') = '' THEN
                                                                                   ''
                                                                                 ELSE
                                                                                   concat('|', tk8_val)
                                                                               END), (CASE
                                                                                        WHEN isnull(tk9_val, '') = '' THEN
                                                                                          ''
                                                                                        ELSE
                                                                                          concat('|', tk9_val)
                                                                                      END))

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
                    logo_path,
                    eor_name,
                    user_name,
                    parameters)
            SELECT aggregateby,
                   (CASE
                      WHEN isnull((tk1_val), '') = '' THEN
                        ''
                      ELSE
                        tk1_val
                    END) + (CASE
                              WHEN isnull((tk2_val), '') = '' THEN
                                ''
                              ELSE
                                '|' + tk2_val
                            END) + (CASE
                                      WHEN isnull((tk3_val), '') = '' THEN
                                        ''
                                      ELSE
                                        '|' + tk3_val
                                    END) + (CASE
                                              WHEN isnull((tk4_val), '') = '' THEN
                                                ''
                                              ELSE
                                                '|' + tk4_val
                                            END) + (CASE
                                                      WHEN isnull((tk5_val), '') = '' THEN
                                                        ''
                                                      ELSE
                                                        '|' + tk5_val
                                                    END) + (CASE
                                                              WHEN isnull((tk6_val), '') = '' THEN
                                                                ''
                                                              ELSE
                                                                '|' + tk6_val
                                                            END) + (CASE
                                                                      WHEN isnull((tk7_val), '') = '' THEN
                                                                        ''
                                                                      ELSE
                                                                        '|' + tk7_val
                                                                    END) + (CASE
                                                                              WHEN isnull((tk8_val), '') = '' THEN
                                                                                ''
                                                                              ELSE
                                                                                '|' + tk8_val
                                                                            END) + (CASE
                                                                                      WHEN isnull((tk9_val), '') = '' THEN
                                                                                        ''
                                                                                      ELSE
                                                                                        '|' + tk9_val
                                                                                    END) + (CASE
                                                                                              WHEN isnull((tk10_val), '') = '' THEN
                                                                                                ''
                                                                                              ELSE
                                                                                                '|' + tk10_val
                                                                                            END) AS cost_code,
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
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   @V_Logo_Path AS logo_path,
                   @V_Eor_Name AS eor_name,
                   @V_User_Name,
                   @V_Param_Str AS parameters
            FROM   #tworking
            WHERE  isnull((tk1_val), '') <> ''
                   AND isnull((tk2_val), '') <> ''
                   AND isnull((tk3_val), '') <> ''
                   AND isnull((tk4_val), '') <> ''
                   AND isnull((tk5_val), '') <> ''
                   AND isnull((tk6_val), '') <> ''
                   AND isnull((tk7_val), '') <> ''
                   AND isnull((tk8_val), '') <> ''
                   AND isnull((tk9_val), '') <> ''
                   AND isnull((tk10_val), '') <> ''
            GROUP  BY
              aggregateby,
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
              (CASE
                 WHEN isnull((tk1_val), '') = '' THEN
                   ''
                 ELSE
                   tk1_val
               END) + concat((CASE
                                WHEN isnull(tk1_val, '') = '' THEN
                                  ''
                                ELSE
                                  tk1_val
                              END), (CASE
                                       WHEN isnull(tk2_val, '') = '' THEN
                                         ''
                                       ELSE
                                         concat('|', tk2_val)
                                     END), (CASE
                                              WHEN isnull(tk3_val, '') = '' THEN
                                                ''
                                              ELSE
                                                concat('|', tk3_val)
                                            END), (CASE
                                                     WHEN isnull(tk4_val, '') = '' THEN
                                                       ''
                                                     ELSE
                                                       concat('|', tk4_val)
                                                   END), (CASE
                                                            WHEN isnull(tk5_val, '') = '' THEN
                                                              ''
                                                            ELSE
                                                              concat('|', tk5_val)
                                                          END), (CASE
                                                                   WHEN isnull(tk6_val, '') = '' THEN
                                                                     ''
                                                                   ELSE
                                                                     concat('|', tk6_val)
                                                                 END), (CASE
                                                                          WHEN isnull(tk7_val, '') = '' THEN
                                                                            ''
                                                                          ELSE
                                                                            concat('|', tk7_val)
                                                                        END), (CASE
                                                                                 WHEN isnull(tk8_val, '') = '' THEN
                                                                                   ''
                                                                                 ELSE
                                                                                   concat('|', tk8_val)
                                                                               END), (CASE
                                                                                        WHEN isnull(tk9_val, '') = '' THEN
                                                                                          ''
                                                                                        ELSE
                                                                                          concat('|', tk9_val)
                                                                                      END), (CASE
                                                                                               WHEN isnull(tk10_val, '') = '' THEN
                                                                                                 ''
                                                                                               ELSE
                                                                                                 concat('|', tk10_val)
                                                                                             END))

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
              ccustprdno,
              ccattype,
              cost_code,
              employee_name

            SELECT *
            FROM   #tresult
        END
      ELSE
        BEGIN
            INSERT #tresult
                   (caggregate,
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
                    occupation,
                    union_name,
                    is_corp,
                    eor_employee_id,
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
                   --	batch_id,
                   batch_id_group AS batch_number,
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
                   --		project_id AS job_number,
                   MAX(job_number) AS job_number,
                   invoice_date,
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
                   occupation,
                   union_name,
                   MAX(is_corp) AS is_corp,
                   eor_employee_id,
                   employee_name,
                   social_security,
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
                   SUM(isnull(fica, 0) + isnull(medicare, 0)
                       + isnull(fui, 0) + isnull(sui, 0) + isnull(wc, 0)
                       + isnull(other_tax, 0) + isnull(phw, 0)
                       + isnull(handling_fee, 0)) AS eff_rate_numerator,
                   SUM(isnull(regular_amount, 0)
                       + isnull(overtime_amount, 0)
                       + isnull(other_amount, 0)
                       + isnull(vacation_paid, 0)
                       + isnull(vacation, 0) + isnull(holiday_paid, 0)
                       + isnull(holiday, 0)) AS eff_rate_denominator,
                   NULL AS lbilldedu,
                   ccattype,
                   ccatdesc,
                   cpono,
                   ccustprdno,
                   cprddesc,
                   ccostdesc,
                   cempyco,
                   cfedid,
                   @V_Logo_Path AS logo_path,
                   @V_Eor_Name AS eor_name,
                   @V_User_Name,
                   process_center_name,
                   pc_addr_line_1,
                   pc_addr_line_2,
                   pc_addr_city,
                   pc_addr_state,
                   pc_addr_zip,
                   pc_country,
                   pc_phone,
                   @V_Param_Str AS parameters
            FROM   #tworking
            GROUP  BY
              aggregateby,
              batch_id_group,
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
              project_id,
              invoice_date,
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
              occupation,
              union_name,
              eor_employee_id,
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

            IF @P_Report_Type = 2 -- called from another SP, only want tResult, not the resultset (SELECT)
              RETURN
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
                  cost_code,
                  employee_name
        END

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

      IF OBJECT_ID('tempdb..#cost_code_list') IS NOT NULL
        DROP TABLE #cost_code_list

      IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
        DROP TABLE #stt_earnings

      IF OBJECT_ID('tempdb..#stt_earnings2') IS NOT NULL
        DROP TABLE #stt_earnings2

      IF OBJECT_ID('tempdb..#stt_billings') IS NOT NULL
        DROP TABLE #stt_billings

      IF OBJECT_ID('tempdb..#stt_billings2') IS NOT NULL
        DROP TABLE #stt_billings2

      IF OBJECT_ID('tempdb..#stt_batch_billings') IS NOT NULL
        DROP TABLE #stt_batch_billings

      IF OBJECT_ID('tempdb..#stt_batch_billings2') IS NOT NULL
        DROP TABLE #stt_batch_billings2

      IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
        DROP TABLE #stt_fringes

      IF OBJECT_ID('tempdb..#stt_fringes2') IS NOT NULL
        DROP TABLE #stt_fringes2
  END 
