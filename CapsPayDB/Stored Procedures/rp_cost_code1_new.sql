SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_cost_code1_new] @P_Office                 VARCHAR(Max),
                                           @P_Client_Id              VARCHAR(Max),
                                           @P_Project_Id             VARCHAR(Max),
                                           @P_Invoice_Group_id_From     BIGINT,
                                           @P_Invoice_Group_id_To       BIGINT,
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

	  DECLARE @P_Union_Local_From        VARCHAR(MAX)=null,
			  @P_Union_Local_To          VARCHAR(MAX)=NULL
             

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

      SELECT *
      INTO   #tmp_gross_lines
      FROM   Capspay.Vw_Gross_Lines
      WHERE  1 = 2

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

      IF @P_Invoice_Group_id_From IS NOT NULL
        BEGIN
            SET @V_Param_Str =concat(@V_Param_Str, 'Invoice Group: ', @P_Invoice_Group_id_From)

            IF @P_Invoice_Group_id_To IS NOT NULL
               AND @P_Invoice_Group_id_To != @P_Invoice_Group_id_From
              SET @V_Param_Str =concat(@V_Param_Str, ' to ', @P_Invoice_Group_id_To, ';    ')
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
-----------------------rp_stt_earnings_ftv start---------------------------------------------------------

	  DECLARE @P_Invoice_Id_From       BIGINT=@P_Invoice_From,
              @P_Invoice_Id_To         BIGINT=@P_Invoice_To,
              @P_Office_Id             TINYINT=@P_Office,
              @P_Union_Local_Id_From   INT=null,
              @P_Union_Local_Id_To     INT=null,
              @P_Contract_Id_From      INT=null,
              @P_Contract_Id_To        INT=null,
              @P_Check_Date_From       DATE=null,
              @P_Check_Date_To         DATE=null,
              @P_Work_Start_Date_From  DATE=null,
              @P_Work_Start_Date_To    DATE=null,
              @P_Work_State_From       VARCHAR(50)=null,
              @P_Work_State_To         VARCHAR(50)=null,
              @P_Is_Gtn_Process        BIT=0
          

          IF @P_Is_Gtn_Process IS NULL
          SET @P_Is_Gtn_Process = 0

          SELECT *,
                 CAST(0 AS BIGINT) AS timecard_gross_id
          INTO   #stt_earnings_clone1
          FROM   #stt_earnings
          WHERE  1 = 2;

          IF OBJECT_ID('tempdb..#tmp_Client_Id1') IS NOT NULL
            DROP TABLE #tmp_client_id1

          IF OBJECT_ID('tempdb..#tmp_project_Id1') IS NOT NULL
            DROP TABLE #tmp_project_id1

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

          IF @P_Is_Gtn_Process = 0
            BEGIN
                INSERT INTO #tmp_gross_lines
                SELECT *
                FROM   (
                       --Gross
                       SELECT          cl.client_id,
                                       cl.am_customer_num,
                                       proj.project_id,
                                       proj.proj_name,
                                       ig.invoice_group_id,
                                       ig.pay_date Invoiced_Date,
                                       emp_m.ssn,
                                       inv.invoice_id,
                                       inv.invoice_num,
                                       pb.batch_id,
                                       tch.timecard_header_id,
                                       tcd.timecard_day_id,
                                       tcg.timecard_gross_id,
                                       NULL AS Timecard_Expense_Id,
                                       NULL AS Timecard_Other_Pay_Id,
                                       ISNULL(tcg.project_employee_id, tch.project_employee_id) AS Project_Employee_Id,
                                       tch.eor_employee_id,
                                       cont.contract_id,
                                       un.union_local_id,
                                       un.union_id,
                                       tch.hire_location_id,
                                       ISNULL(tcg.voucher_number, tch.voucher_number) AS Voucher_Number,
                                       loc.location_id,
                                       proj_loc.project_location_id,
                                       tcg.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
                                       occ.occupation_id,
                                       sched_occ.schedule_occupation_id,
                                       --tcg.work_status,
                                       sched_occ.occ_code,
                                       sched_occ.[description] AS occ_desc,
                                       COALESCE(tcg.pay_rate, tcd.pay_rate, tch.pay_rate) AS pay_rate,
                                       COALESCE(tcg.hourly_pay_rate, tcd.hourly_pay_rate, tch.hourly_pay_rate) AS Hourly_Pay_Rate,
                                       COALESCE(tcg.hourly_ot_rate, tcd.hourly_ot_rate, tch.hourly_ot_rate) AS Hourly_Ot_Rate,
                                       --tcd.g_guarantee_hours,
                                       ISNULL(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                                       ISNULL(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
                                       --tcd.g_grid_index,
                                       tch.rate_units,
                                       --ISNULL(tcg.work_day_num, tcd.g_work_day_num) AS Work_Day_Num,
                                       tcg.work_state,
                                       COALESCE(tcg.tk1_val, tcd.tk1_val, tch_tk.tk1_val) AS tk1_val,
                                       COALESCE(tcg.tk2_val, tcd.tk2_val, tch_tk.tk2_val) AS tk2_val,
                                       COALESCE(tcg.tk3_val, tcd.tk3_val, tch_tk.tk3_val) AS tk3_val,
                                       COALESCE(tcg.tk4_val, tcd.tk4_val, tch_tk.tk4_val) AS tk4_val,
                                       COALESCE(tcg.tk5_val, tcd.tk5_val, tch_tk.tk5_val) AS tk5_val,
                                       COALESCE(tcg.tk6_val, tcd.tk6_val, tch_tk.tk6_val) AS tk6_val,
                                       COALESCE(tcg.tk7_val, tcd.tk7_val, tch_tk.tk7_val) AS tk7_val,
                                       COALESCE(tcg.tk8_val, tcd.tk8_val, tch_tk.tk8_val) AS tk8_val,
                                       COALESCE(tcg.tk9_val, tcd.tk9_val, tch_tk.tk9_val) AS tk9_val,
                                       COALESCE(tcg.tk10_val, tcd.tk10_val, tch_tk.tk10_val) AS tk10_val,
                                       tcg.pay_type_code AS Pay_Type_Code,
                                       tcg.pay_type,
                                       tcg.g_calc_pay_rate AS calc_rate,
                                       tcg.g_mult AS multiplier,
                                       tcg.g_hours AS pay_units,
                                       tcg.g_gross AS pay_amount,
                                       tcg.actual_work_hours,
                                       tcg.g_pension_hours AS pension_hours,
                                       tcg.hourly_scale_rate,
                                       tcg.benefit_hourly_scale_rate,
                                       tcg.sort_order,
                                       tcg.pay_type_id,
                                       tcg.is_multiple,
                                       tcg.is_usage,
                                       tcg.is_other_pay,
                                       tcg.scale,
                                       tcg.is_vacationable AS is_vacation,
                                       tcg.is_holidayable AS is_holiday,
                                       tcg.is_misc,
                                       tcg.is_expense,
                                       tcg.is_taxable,
                                       tcg.is_compable,
                                       tcg.is_pensionable AS is_fringeable,
                                       tcg.is_commissionable,
                                       tcg.is_feesable,
                                       tcg.rev_mask,
                                       tcg.exp_mask,
                                       --tcg.work_zone,
                                       --tcg.is_on_prod,
                                       tcg.job_gl,
                                       tcg.proj_gl,
                                       tcg.work_div,
                                       tcg.work_dept,
                                       tcg.rev_mask_corp,
                                       tcg.exp_mask_corp,
                                       tcg.is_supplemental_pay,
                                       tcg.geocode,
                                       ps.pay_sheet_id,
                                       ps.pay_date AS Check_Date,
                                       tcg.is_override_pay_amount,
                                       tcg.is_deleted,
                                       tcg.update_count,
                                       tcg.updated_on,
                                       tcg.updated_by,
                                       tcg.is_hide_rate,
                                       tcg.is_override_sick_time_hours,
                                       tcg.sick_time_hours
                       FROM            Capspay.Tc_Timecard_Header tch
                       INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                              AND pb.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                                  AND proj.is_deleted = 0
                                                                  AND (@P_Project_Id IS NULL
                                                                        OR proj.project_id IN (@P_Project_Id))
                       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                               AND cl.is_deleted = 0
                                                               AND (@P_Client_Id IS NULL
                                                                     OR cl.client_id IN (@P_Client_Id))
                       INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                      AND tcd.is_deleted = 0
                       INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                        AND tcg.is_deleted = 0
                       LEFT JOIN       Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                                 AND inv.is_deleted = 0
                       LEFT JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                      AND ig.is_deleted = 0
                       LEFT JOIN       Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                                      AND emp.is_deleted = 0
                                                                      AND emp.eor_id = cl.eor_id
                       LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                               AND emp_m.is_deleted = 0
                       INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id)
                                                                    AND occ.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                   AND sched_occ.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                    AND sched.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
                                                                               AND proj_loc.is_deleted = 0
                       INNER JOIN      Capspay.Su_Location loc ON loc.location_id = ISNULL(proj_loc.location_id, tcd.location_id)
                                                                  AND loc.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                                   AND cont.is_deleted = 0
                       INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                                    AND un.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                               AND tch_tk.is_deleted = 0
                       INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                  AND ps.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tcg.client_prod_job_num_id
                                                                              AND cpjn.is_deleted = 0
                       WHERE           tch.is_deleted = 0
                                       AND ig.eor_id = @P_Eor_Id
                                       AND (@P_Office_Id IS NULL
                                             OR ig.office_id = @P_Office_Id)
                                       AND (@P_Client_Id IS NULL
                                             OR (Cl.client_id IN (SELECT *
                                                                  FROM   #tmp_client_id1)))
                                       AND (@P_Project_Id IS NULL
                                             OR (Proj.project_id IN (SELECT *
                                                                     FROM   #tmp_project_id1)))
                                       AND (@P_Invoice_Group_Id_From IS NULL
                                             OR (ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                                       AND (@P_Invoice_Id_From IS NULL
                                             OR (inv.invoice_num BETWEEN @P_Invoice_Id_From AND @P_Invoice_Id_To))
                                       AND (@P_Batch_Id_From IS NULL
                                             OR (pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To))
                                       AND (@P_Work_State_From IS NULL
                                             OR (tcg.work_state >= @P_Work_State_From
                                                 AND tcg.work_state <= @P_Work_State_To))
                                       AND (@P_Invoice_Date_From IS NULL
                                             OR (ig.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To))
                                       AND (@P_Work_Start_Date_From IS NULL
                                             OR (ISNULL(tcg.work_start_date, tcd.g_date) BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To))
                                       AND (@P_Union_Local_Id_From IS NULL
                                             OR (un.union_local_id BETWEEN @P_Union_Local_Id_From AND @P_Union_Local_Id_To))
                                       AND (@P_Contract_Id_From IS NULL
                                             OR (cont.contract_id BETWEEN @P_Contract_Id_From AND @P_Contract_Id_To))
                       UNION ALL
                       --Hour card expenses with no timecard day
                       SELECT          cl.client_id,
                                       cl.am_customer_num,
                                       proj.project_id,
                                       proj.proj_name,
                                       ig.invoice_group_id,
                                       ig.pay_date Invoiced_Date,
                                       emp_m.ssn,
                                       inv.invoice_id,
                                       inv.invoice_num,
                                       pb.batch_id,
                                       tch.timecard_header_id,
                                       NULL AS timecard_day_id,
                                       tcg.timecard_gross_id,
                                       NULL AS Timecard_Expense_Id,
                                       NULL AS Timecard_Other_Pay_Id,
                                       ISNULL(tcg.project_employee_id, tch.project_employee_id) AS Project_Employee_Id,
                                       tch.eor_employee_id,
                                       cont.contract_id,
                                       un.union_local_id,
                                       un.union_id,
                                       tch.hire_location_id,
                                       ISNULL(tcg.voucher_number, tch.voucher_number) AS Voucher_Number,
                                       loc.location_id,
                                       proj_loc.project_location_id,
                                       tcg.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
                                       occ.occupation_id,
                                       sched_occ.schedule_occupation_id,
                                       --tcg.work_status,
                                       sched_occ.occ_code,
                                       sched_occ.[description] AS occ_desc,
                                       ISNULL(tcg.pay_rate, tch.pay_rate) AS pay_rate,
                                       ISNULL(tcg.hourly_pay_rate, tch.hourly_pay_rate) AS Hourly_Pay_Rate,
                                       ISNULL(tcg.hourly_ot_rate, tch.hourly_ot_rate) AS Hourly_Ot_Rate,
                                       --tcd.g_guarantee_hours,
                                       tcg.work_start_date AS Work_Start_Date,
                                       tcg.work_end_date AS Work_End_Date,
                                       --tcd.g_grid_index,
                                       tch.rate_units,
                                       --ISNULL(tcg.work_day_num, tcd.g_work_day_num) AS Work_Day_Num,
                                       tcg.work_state,
                                       ISNULL(tcg.tk1_val, tch_tk.tk1_val) AS tk1_val,
                                       ISNULL(tcg.tk2_val, tch_tk.tk2_val) AS tk2_val,
                                       ISNULL(tcg.tk3_val, tch_tk.tk3_val) AS tk3_val,
                                       ISNULL(tcg.tk4_val, tch_tk.tk4_val) AS tk4_val,
                                       ISNULL(tcg.tk5_val, tch_tk.tk5_val) AS tk5_val,
                                       ISNULL(tcg.tk6_val, tch_tk.tk6_val) AS tk6_val,
                                       ISNULL(tcg.tk7_val, tch_tk.tk7_val) AS tk7_val,
                                       ISNULL(tcg.tk8_val, tch_tk.tk8_val) AS tk8_val,
                                       ISNULL(tcg.tk9_val, tch_tk.tk9_val) AS tk9_val,
                                       ISNULL(tcg.tk10_val, tch_tk.tk10_val) AS tk10_val,
                                       tcg.pay_type_code AS Pay_Type_Code,
                                       tcg.pay_type,
                                       tcg.g_calc_pay_rate AS calc_rate,
                                       tcg.g_mult AS multiplier,
                                       tcg.g_hours AS pay_units,
                                       tcg.g_gross AS pay_amount,
                                       tcg.actual_work_hours,
                                       tcg.g_pension_hours AS pension_hours,
                                       tcg.hourly_scale_rate,
                                       tcg.benefit_hourly_scale_rate,
                                       tcg.sort_order,
                                       tcg.pay_type_id,
                                       tcg.is_multiple,
                                       tcg.is_usage,
                                       tcg.is_other_pay,
                                       tcg.scale,
                                       tcg.is_vacationable AS is_vacation,
                                       tcg.is_holidayable AS is_holiday,
                                       tcg.is_misc,
                                       tcg.is_expense,
                                       tcg.is_taxable,
                                       tcg.is_compable,
                                       tcg.is_pensionable AS is_fringeable,
                                       tcg.is_commissionable,
                                       tcg.is_feesable,
                                       tcg.rev_mask,
                                       tcg.exp_mask,
                                       --tcg.work_zone,
                                       --tcg.is_on_prod,
                                       tcg.job_gl,
                                       tcg.proj_gl,
                                       tcg.work_div,
                                       tcg.work_dept,
                                       tcg.rev_mask_corp,
                                       tcg.exp_mask_corp,
                                       tcg.is_supplemental_pay,
                                       tcg.geocode,
                                       ps.pay_sheet_id,
                                       ps.pay_date AS Check_Date,
                                       tcg.is_override_pay_amount,
                                       tcg.is_deleted,
                                       tcg.update_count,
                                       tcg.updated_on,
                                       tcg.updated_by,
                                       tcg.is_hide_rate,
                                       tcg.is_override_sick_time_hours,
                                       tcg.sick_time_hours
                       FROM            Capspay.Tc_Timecard_Header tch
                       INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                              AND pb.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                                  AND proj.is_deleted = 0
                                                                  AND (@P_Project_Id IS NULL
                                                                        OR proj.project_id IN (@P_Project_Id))
                       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                               AND cl.is_deleted = 0
                                                               AND (@P_Client_Id IS NULL
                                                                     OR cl.client_id IN (@P_Client_Id))
                       INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tcg.is_deleted = 0
                       LEFT JOIN       Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                                 AND inv.is_deleted = 0
                       LEFT JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                      AND ig.is_deleted = 0
                       LEFT JOIN       Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                                      AND emp.is_deleted = 0
                                                                      AND emp.eor_id = cl.eor_id
                       LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                               AND emp_m.is_deleted = 0
                       INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = ISNULL(tcg.occupation_id, tch.occupation_id)
                                                                    AND occ.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                   AND sched_occ.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                    AND sched.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = ISNULL(tcg.project_location_id, tch.project_location_id)
                                                                               AND proj_loc.is_deleted = 0
                       INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                                  AND loc.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                                   AND cont.is_deleted = 0
                       INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                                    AND un.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                               AND tch_tk.is_deleted = 0
                       INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                  AND ps.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tcg.client_prod_job_num_id
                                                                              AND cpjn.is_deleted = 0
                       WHERE           tch.is_deleted = 0
                                       AND tcg.timecard_day_id IS NULL
                                       AND ig.eor_id = @P_Eor_Id
                                       AND (@P_Office_Id IS NULL
                                             OR ig.office_id = @P_Office_Id)
                                       AND (@P_Client_Id IS NULL
                                             OR (Cl.client_id IN (SELECT *
                                                                  FROM   #tmp_client_id1)))
                                       AND (@P_Project_Id IS NULL
                                             OR (Proj.project_id IN (SELECT *
                                                                     FROM   #tmp_project_id1)))
                                       AND (@P_Invoice_Group_Id_From IS NULL
                                             OR (ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                                       AND (@P_Invoice_Id_From IS NULL
                                             OR (inv.invoice_num BETWEEN @P_Invoice_Id_From AND @P_Invoice_Id_To))
                                       AND (@P_Batch_Id_From IS NULL
                                             OR (pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To))
                                       AND (@P_Work_State_From IS NULL
                                             OR (tcg.work_state >= @P_Work_State_From
                                                 AND tcg.work_state <= @P_Work_State_To))
                                       AND (@P_Invoice_Date_From IS NULL
                                             OR (ig.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To))
                                       AND (@P_Work_Start_Date_From IS NULL
                                             OR (tcg.work_start_date BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To))
                                       AND (@P_Union_Local_Id_From IS NULL
                                             OR (un.union_local_id BETWEEN @P_Union_Local_Id_From AND @P_Union_Local_Id_To))
                                       AND (@P_Contract_Id_From IS NULL
                                             OR (cont.contract_id BETWEEN @P_Contract_Id_From AND @P_Contract_Id_To))
                       --Expenses
                       UNION ALL
                       SELECT          cl.client_id,
                                       cl.am_customer_num,
                                       proj.project_id,
                                       proj.proj_name,
                                       ig.invoice_group_id,
                                       ig.pay_date Invoiced_Date,
                                       emp_m.ssn,
                                       inv.invoice_id,
                                       inv.invoice_num,
                                       pb.batch_id,
                                       tch.timecard_header_id,
                                       NULL AS timecard_day_id,
                                       NULL AS timecard_gross_id,
                                       tce.timecard_expense_id AS Timecard_Expense_Id,
                                       NULL AS Timecard_Other_Pay_Id,
                                       tch.project_employee_id AS Project_Employee_Id,
                                       tch.eor_employee_id,
                                       cont.contract_id,
                                       un.union_local_id,
                                       un.union_id,
                                       tch.hire_location_id,
                                       tch.voucher_number AS Voucher_Number,
                                       loc.location_id,
                                       proj_loc.project_location_id,
                                       tce.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
                                       occ.occupation_id,
                                       sched_occ.schedule_occupation_id,
                                       --NULL AS work_status,
                                       sched_occ.occ_code,
                                       sched_occ.[description] AS occ_desc,
                                       tce.expense_rate AS pay_rate,
                                       tch.hourly_pay_rate AS Hourly_Pay_Rate,
                                       tch.hourly_ot_rate AS Hourly_Ot_Rate,
                                       --0 AS g_guarantee_hours,
                                       tce.expense_date AS Work_Start_Date,
                                       tce.expense_date AS Work_End_Date,
                                       --99 AS g_grid_index,
                                       tch.rate_units,
                                       --99 AS Work_Day_Num,
                                       loc.loc_state AS work_state,
                                       ISNULL(tce.tk1_val, tch_tk.tk1_val) AS tk1_val,
                                       ISNULL(tce.tk2_val, tch_tk.tk2_val) AS tk2_val,
                                       ISNULL(tce.tk3_val, tch_tk.tk3_val) AS tk3_val,
                                       ISNULL(tce.tk4_val, tch_tk.tk4_val) AS tk4_val,
                                       ISNULL(tce.tk5_val, tch_tk.tk5_val) AS tk5_val,
                                       ISNULL(tce.tk6_val, tch_tk.tk6_val) AS tk6_val,
                                       ISNULL(tce.tk7_val, tch_tk.tk7_val) AS tk7_val,
                                       ISNULL(tce.tk8_val, tch_tk.tk8_val) AS tk8_val,
                                       ISNULL(tce.tk9_val, tch_tk.tk9_val) AS tk9_val,
                                       ISNULL(tce.tk10_val, tch_tk.tk10_val) AS tk10_val,
                                       exp_def.expense_code AS Pay_Type_Code,
                                       exp_def.am_pay_code AS Pay_type,
                                       tce.expense_rate AS calc_rate,
                                       100 AS multiplier,
                                       tce.expense_quantity AS pay_units,
                                       tce.expense_amount AS pay_amount,
                                       0 AS actual_work_hours,
                                       IIF(tce.is_fringeable = 1, IIF(tce.expense_quantity = 0, 1.0, tce.expense_quantity), 0) AS pension_hours,
                                       0 AS hourly_scale_rate,
                                       0 AS benefit_hourly_scale_rate,
                                       tce.sort_order AS sort_order,
                                       tce.pay_type_id,
                                       tce.is_multiple AS is_multiple,
                                       tce.is_usage AS is_usage,
                                       0 AS is_other_pay,
                                       scale AS scale,
                                       tce.is_vacation AS is_vacation,
                                       tce.is_holiday AS is_holiday,
                                       tce.is_misc AS is_misc,
                                       tce.is_expense AS is_expense,
                                       tce.is_taxable,
                                       tce.is_compable AS is_compable,
                                       tce.is_fringeable AS is_fringeable,
                                       tce.is_commissionable AS is_commissionable,
                                       tce.is_feesable AS is_feesable,
                                       tce.rev_mask AS rev_mask,
                                       tce.exp_mask AS exp_mask,
                                       --NULL AS work_zone,
                                       --0 AS is_on_prod,
                                       NULL AS job_gl,
                                       NULL AS proj_gl,
                                       NULL AS work_div,
                                       NULL AS work_dept,
                                       rev_mask_corp AS rev_mask_corp,
                                       exp_mask_corp AS exp_mask_corp,
                                       is_supplemental_pay AS is_supplemental_pay,
                                       loc.geocode,
                                       ps.pay_sheet_id,
                                       ps.pay_date AS Check_Date,
                                       0 AS is_override_pay_amount,
                                       tce.is_deleted,
                                       tce.update_count,
                                       tce.updated_on,
                                       tce.updated_by,
                                       0 AS is_hide_rate,
                                       0 AS is_override_sick_time_hours,
                                       0 AS sick_time_hours
                       FROM            Capspay.Tc_Timecard_Header tch
                       INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                              AND pb.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                                  AND proj.is_deleted = 0
                                                                  AND (@P_Project_Id IS NULL
                                                                        OR proj.project_id IN (@P_Project_Id))
                       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                               AND cl.is_deleted = 0
                                                               AND (@P_Client_Id IS NULL
                                                                     OR cl.client_id IN (@P_Client_Id))
                       INNER JOIN      Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                                 AND tce.is_deleted = 0
                       LEFT JOIN       Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                                 AND inv.is_deleted = 0
                       LEFT JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                      AND ig.is_deleted = 0
                       LEFT JOIN       Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                                      AND emp.is_deleted = 0
                                                                      AND emp.eor_id = cl.eor_id
                       LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                               AND emp_m.is_deleted = 0
                       INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                       INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                   AND sched_occ.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                    AND sched.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = ISNULL(tce.project_location_id, tch.project_location_id)
                                                                               AND proj_loc.is_deleted = 0
                       INNER JOIN      Capspay.Su_Location loc ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                                  AND loc.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                                   AND cont.is_deleted = 0
                       INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                                    AND un.is_deleted = 0
                       INNER JOIN      Capspay.As_Expense_Definition exp_def ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                                AND exp_def.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                               AND tch_tk.is_deleted = 0
                       INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                  AND ps.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tce.client_prod_job_num_id
                                                                              AND cpjn.is_deleted = 0
                       WHERE           tch.is_deleted = 0
                                       AND ISNULL(tch.timecard_type_id, 0) != 5
                                       AND ig.eor_id = @P_Eor_Id
                                       AND (@P_Office_Id IS NULL
                                             OR ig.office_id = @P_Office_Id)
                                       AND (@P_Client_Id IS NULL
                                             OR (Cl.client_id IN (SELECT *
                                                                  FROM   #tmp_client_id1)))
                                       AND (@P_Project_Id IS NULL
                                             OR (Proj.project_id IN (SELECT *
                                                                     FROM   #tmp_project_id1)))
                                       AND (@P_Invoice_Group_Id_From IS NULL
                                             OR (ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                                       AND (@P_Invoice_Id_From IS NULL
                                             OR (inv.invoice_num BETWEEN @P_Invoice_Id_From AND @P_Invoice_Id_To))
                                       AND (@P_Batch_Id_From IS NULL
                                             OR (pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To))
                                       AND (@P_Work_State_From IS NULL
                                             OR (loc.loc_state BETWEEN @P_Work_State_From AND @P_Work_State_To))
                                       AND (@P_Invoice_Date_From IS NULL
                                             OR (ig.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To))
                                       AND (@P_Work_Start_Date_From IS NULL
                                             OR (tce.expense_date BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To))
                                       AND (@P_Union_Local_Id_From IS NULL
                                             OR (un.union_local_id BETWEEN @P_Union_Local_Id_From AND @P_Union_Local_Id_To))
                                       AND (@P_Contract_Id_From IS NULL
                                             OR (cont.contract_id BETWEEN @P_Contract_Id_From AND @P_Contract_Id_To))
                        --Other Pay
                        UNION ALL
                        SELECT          cl.client_id,
                                        cl.am_customer_num,
                                        proj.project_id,
                                        proj.proj_name,
                                        ig.invoice_group_id,
                                        ig.pay_date Invoiced_Date,
                                        emp_m.ssn,
                                        inv.invoice_id,
                                        inv.invoice_num,
                                        pb.batch_id,
                                        tch.timecard_header_id,
                                        NULL AS timecard_day_id,
                                        NULL AS timecard_gross_id,
                                        NULL AS Timecard_Expense_Id,
                                        tco.timecard_other_pay_id AS Timecard_Other_Pay_Id,
                                        tch.project_employee_id AS Project_Employee_Id,
                                        tch.eor_employee_id,
                                        cont.contract_id,
                                        un.union_local_id,
                                        un.union_id,
                                        tch.hire_location_id,
                                        tch.voucher_number AS Voucher_Number,
                                        loc.location_id,
                                        proj_loc.project_location_id,
                                        tch.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
                                        occ.occupation_id,
                                        sched_occ.schedule_occupation_id,
                                        --NULL AS work_status,
                                        sched_occ.occ_code,
                                        sched_occ.[description] AS occ_desc,
                                        tco.other_pay_rate AS pay_rate,
                                        tch.hourly_pay_rate AS Hourly_Pay_Rate,
                                        tch.hourly_ot_rate AS Hourly_Ot_Rate,
                                        --0 AS g_guarantee_hours,
                                        tco.other_pay_date AS Work_Start_Date,
                                        tco.other_pay_date AS Work_End_Date,
                                        --NULL AS g_grid_index,
                                        tch.rate_units,
                                        --NULL AS Work_Day_Num,
                                        loc.loc_state AS work_state,
                                        ISNULL(tco.tk1_val, tch_tk.tk1_val) AS tk1_val,
                                        ISNULL(tco.tk2_val, tch_tk.tk2_val) AS tk2_val,
                                        ISNULL(tco.tk3_val, tch_tk.tk3_val) AS tk3_val,
                                        ISNULL(tco.tk4_val, tch_tk.tk4_val) AS tk4_val,
                                        ISNULL(tco.tk5_val, tch_tk.tk5_val) AS tk5_val,
                                        ISNULL(tco.tk6_val, tch_tk.tk6_val) AS tk6_val,
                                        ISNULL(tco.tk7_val, tch_tk.tk7_val) AS tk7_val,
                                        ISNULL(tco.tk8_val, tch_tk.tk8_val) AS tk8_val,
                                        ISNULL(tco.tk9_val, tch_tk.tk9_val) AS tk9_val,
                                        ISNULL(tco.tk10_val, tch_tk.tk10_val) AS tk10_val,
                                        other_pay_def.other_pay_code AS Pay_Type_Code,
                                        other_pay_def.am_pay_code AS Pay_type,
                                        tco.other_pay_rate AS calc_rate,
                                        100 AS multiplier,
                                        tco.other_pay_quantity AS pay_units,
                                        tco.other_pay_total_gross AS pay_amount,
                                        0 AS actual_work_hours,
                                        IIF(tco.is_fringeable = 1, IIF(tco.other_pay_quantity = 0, 1.0, tco.other_pay_quantity), 0) AS pension_hours,
                                        0 AS hourly_scale_rate,
                                        0 AS benefit_hourly_scale_rate,
                                        sort_order AS sort_order,
                                        tco.pay_type_id,
                                        is_multiple AS is_multiple,
                                        is_usage AS is_usage,
                                        1 AS is_other_pay,
                                        scale AS scale,
                                        is_vacation is_vacation,
                                        is_holiday is_holiday,
                                        is_misc AS is_misc,
                                        is_expense AS is_expense,
                                        is_taxable AS is_taxable,
                                        is_compable AS is_compable,
                                        is_fringeable is_fringeable,
                                        is_commissionable AS is_commissionable,
                                        is_feesable AS is_feesable,
                                        rev_mask AS rev_mask,
                                        exp_mask AS exp_mask,
                                        --NULL AS work_zone,
                                        --1 AS is_on_prod,
                                        NULL AS job_gl,
                                        NULL AS proj_gl,
                                        NULL AS work_div,
                                        NULL AS work_dept,
                                        rev_mask_corp AS rev_mask_corp,
                                        exp_mask_corp AS exp_mask_corp,
                                        tco.is_supplemental_pay AS is_supplemental_pay,
                                        loc.geocode,
                                        ps.pay_sheet_id,
                                        ps.pay_date AS Check_Date,
                                        0 AS is_override_pay_amount,
                                        tco.is_deleted,
                                        tco.update_count,
                                        tco.updated_on,
                                        tco.updated_by,
                                        0 AS is_hide_rate,
                                        0 AS is_override_sick_time_hours,
                                        0 AS sick_time_hours
                        FROM            Capspay.Tc_Timecard_Header tch
                        INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                               AND pb.is_deleted = 0
                        INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                                   AND proj.is_deleted = 0
                                                                   AND (@P_Project_Id IS NULL
                                                                         OR proj.project_id IN (@P_Project_Id))
                        INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                                AND cl.is_deleted = 0
                                                                AND (@P_Client_Id IS NULL
                                                                      OR cl.client_id IN (@P_Client_Id))
                        INNER JOIN      Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                                    AND tco.is_deleted = 0
                        LEFT JOIN       Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                                  AND inv.is_deleted = 0
                        LEFT JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                       AND ig.is_deleted = 0
                        LEFT JOIN       Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                                       AND emp.is_deleted = 0
                                                                       AND emp.eor_id = cl.eor_id
                        LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                                AND emp_m.is_deleted = 0
                        INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                        INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
                        INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                     AND sched.is_deleted = 0
                        INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id
                                                                                AND proj_loc.is_deleted = 0
                        INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                                   AND loc.is_deleted = 0
                        INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                                    AND cont.is_deleted = 0
                        INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                                     AND un.is_deleted = 0
                        INNER JOIN      Capspay.As_Other_Pay_Definition other_pay_def ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                                         AND other_pay_def.is_deleted = 0
                        LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                AND tch_tk.is_deleted = 0
                        INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                   AND ps.is_deleted = 0
                        LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tch.client_prod_job_num_id
                                                                               AND cpjn.is_deleted = 0
                        WHERE           tch.is_deleted = 0
                                        AND ISNULL(tch.timecard_type_id, 0) != 5
                                        AND ig.eor_id = @P_Eor_Id
                                        AND (@P_Office_Id IS NULL
                                              OR ig.office_id = @P_Office_Id)
                                        AND (@P_Client_Id IS NULL
                                              OR (Cl.client_id IN (SELECT *
                                                                   FROM   #tmp_client_id1)))
                                        AND (@P_Project_Id IS NULL
                                              OR (Proj.project_id IN (SELECT *
                                                                      FROM   #tmp_project_id1)))
                                        AND (@P_Invoice_Group_Id_From IS NULL
                                              OR (ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                                        AND (@P_Invoice_Id_From IS NULL
                                              OR (inv.invoice_num BETWEEN @P_Invoice_Id_From AND @P_Invoice_Id_To))
                                        AND (@P_Batch_Id_From IS NULL
                                              OR (pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To))
                                        AND (@P_Work_State_From IS NULL
                                              OR (loc.loc_state BETWEEN @P_Work_State_From AND @P_Work_State_To))
                                        AND (@P_Invoice_Date_From IS NULL
                                              OR (ig.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To))
                                        AND (@P_Work_Start_Date_From IS NULL
                                              OR (tco.other_pay_date BETWEEN @P_Work_Start_Date_From AND @P_Work_Start_Date_To))
                                        AND (@P_Union_Local_Id_From IS NULL
                                              OR (un.union_local_id BETWEEN @P_Union_Local_Id_From AND @P_Union_Local_Id_To))
                                        AND (@P_Contract_Id_From IS NULL
                                              OR (cont.contract_id BETWEEN @P_Contract_Id_From AND @P_Contract_Id_To))) AS a
            END
          ELSE
            BEGIN
                INSERT INTO #tmp_gross_lines
                SELECT *
                FROM   (
                       --Gross
                       SELECT          cl.client_id,
                                       cl.am_customer_num,
                                       proj.project_id,
                                       proj.proj_name,
                                       ig.invoice_group_id,
                                       ig.pay_date Invoiced_Date,
                                       emp_m.ssn,
                                       inv.invoice_id,
                                       inv.invoice_num,
                                       pb.batch_id,
                                       tch.timecard_header_id,
                                       tcd.timecard_day_id,
                                       tcg.timecard_gross_id,
                                       NULL AS Timecard_Expense_Id,
                                       NULL AS Timecard_Other_Pay_Id,
                                       ISNULL(tcg.project_employee_id, tch.project_employee_id) AS Project_Employee_Id,
                                       tch.eor_employee_id,
                                       cont.contract_id,
                                       un.union_local_id,
                                       un.union_id,
                                       tch.hire_location_id,
                                       ISNULL(tcg.voucher_number, tch.voucher_number) AS Voucher_Number,
                                       loc.location_id,
                                       proj_loc.project_location_id,
                                       tcg.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
                                       occ.occupation_id,
                                       sched_occ.schedule_occupation_id,
                                       --tcg.work_status,
                                       sched_occ.occ_code,
                                       sched_occ.[description] AS occ_desc,
                                       COALESCE(tcg.pay_rate, tcd.pay_rate, tch.pay_rate) AS pay_rate,
                                       COALESCE(tcg.hourly_pay_rate, tcd.hourly_pay_rate, tch.hourly_pay_rate) AS Hourly_Pay_Rate,
                                       COALESCE(tcg.hourly_ot_rate, tcd.hourly_ot_rate, tch.hourly_ot_rate) AS Hourly_Ot_Rate,
                                       --tcd.g_guarantee_hours,
                                       ISNULL(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                                       ISNULL(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
                                       --tcd.g_grid_index,
                                       tch.rate_units,
                                       --ISNULL(tcg.work_day_num, tcd.g_work_day_num) AS Work_Day_Num,
                                       tcg.work_state,
                                       COALESCE(tcg.tk1_val, tcd.tk1_val, tch_tk.tk1_val) AS tk1_val,
                                       COALESCE(tcg.tk2_val, tcd.tk2_val, tch_tk.tk2_val) AS tk2_val,
                                       COALESCE(tcg.tk3_val, tcd.tk3_val, tch_tk.tk3_val) AS tk3_val,
                                       COALESCE(tcg.tk4_val, tcd.tk4_val, tch_tk.tk4_val) AS tk4_val,
                                       COALESCE(tcg.tk5_val, tcd.tk5_val, tch_tk.tk5_val) AS tk5_val,
                                       COALESCE(tcg.tk6_val, tcd.tk6_val, tch_tk.tk6_val) AS tk6_val,
                                       COALESCE(tcg.tk7_val, tcd.tk7_val, tch_tk.tk7_val) AS tk7_val,
                                       COALESCE(tcg.tk8_val, tcd.tk8_val, tch_tk.tk8_val) AS tk8_val,
                                       COALESCE(tcg.tk9_val, tcd.tk9_val, tch_tk.tk9_val) AS tk9_val,
                                       COALESCE(tcg.tk10_val, tcd.tk10_val, tch_tk.tk10_val) AS tk10_val,
                                       tcg.pay_type_code AS Pay_Type_Code,
                                       tcg.pay_type,
                                       tcg.g_calc_pay_rate AS calc_rate,
                                       tcg.g_mult AS multiplier,
                                       tcg.g_hours AS pay_units,
                                       tcg.g_gross AS pay_amount,
                                       tcg.actual_work_hours,
                                       tcg.g_pension_hours AS pension_hours,
                                       tcg.hourly_scale_rate,
                                       tcg.benefit_hourly_scale_rate,
                                       tcg.sort_order,
                                       tcg.pay_type_id,
                                       tcg.is_multiple,
                                       tcg.is_usage,
                                       tcg.is_other_pay,
                                       tcg.scale,
                                       tcg.is_vacationable AS is_vacation,
                                       tcg.is_holidayable AS is_holiday,
                                       tcg.is_misc,
                                       tcg.is_expense,
                                       tcg.is_taxable,
                                       tcg.is_compable,
                                       tcg.is_pensionable AS is_fringeable,
                                       tcg.is_commissionable,
                                       tcg.is_feesable,
                                       tcg.rev_mask,
                                       tcg.exp_mask,
                                       --tcg.work_zone,
                                       --tcg.is_on_prod,
                                       tcg.job_gl,
                                       tcg.proj_gl,
                                       tcg.work_div,
                                       tcg.work_dept,
                                       tcg.rev_mask_corp,
                                       tcg.exp_mask_corp,
                                       tcg.is_supplemental_pay,
                                       tcg.geocode,
                                       ps.pay_sheet_id,
                                       ps.pay_date AS Check_Date,
                                       tcg.is_override_pay_amount,
                                       tcg.is_deleted,
                                       tcg.update_count,
                                       tcg.updated_on,
                                       tcg.updated_by,
                                       tcg.is_hide_rate,
                                       tcg.is_override_sick_time_hours,
                                       tcg.sick_time_hours
                       FROM            Capspay.Tc_Timecard_Header tch
                       INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                              AND pb.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                                  AND proj.is_deleted = 0
                                                                  AND (@P_Project_Id IS NULL
                                                                        OR proj.project_id IN (@P_Project_Id))
                       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                               AND cl.is_deleted = 0
                                                               AND (@P_Client_Id IS NULL
                                                                     OR cl.client_id IN (@P_Client_Id))
                       INNER JOIN      Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                      AND tcd.is_deleted = 0
                       INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                        AND tcg.is_deleted = 0
                       LEFT JOIN       Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                                 AND inv.is_deleted = 0
                       LEFT JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                      AND ig.is_deleted = 0
                       LEFT JOIN       Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                                      AND emp.is_deleted = 0
                                                                      AND emp.eor_id = cl.eor_id
                       LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                               AND emp_m.is_deleted = 0
                       INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id)
                                                                    AND occ.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                   AND sched_occ.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                    AND sched.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
                                                                               AND proj_loc.is_deleted = 0
                       INNER JOIN      Capspay.Su_Location loc ON loc.location_id = ISNULL(proj_loc.location_id, tcd.location_id)
                                                                  AND loc.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                                   AND cont.is_deleted = 0
                       INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                                    AND un.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                               AND tch_tk.is_deleted = 0
                       INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                  AND ps.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tcg.client_prod_job_num_id
                                                                              AND cpjn.is_deleted = 0
                       WHERE           tch.is_deleted = 0
                                       AND ig.eor_id = @P_Eor_Id
                                       AND (@P_Invoice_Group_Id_From IS NULL
                                             OR (ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                       UNION ALL
                       --Hour card expenses with no timecard day
                       SELECT          cl.client_id,
                                       cl.am_customer_num,
                                       proj.project_id,
                                       proj.proj_name,
                                       ig.invoice_group_id,
                                       ig.pay_date Invoiced_Date,
                                       emp_m.ssn,
                                       inv.invoice_id,
                                       inv.invoice_num,
                                       pb.batch_id,
                                       tch.timecard_header_id,
                                       NULL AS timecard_day_id,
                                       tcg.timecard_gross_id,
                                       NULL AS Timecard_Expense_Id,
                                       NULL AS Timecard_Other_Pay_Id,
                                       ISNULL(tcg.project_employee_id, tch.project_employee_id) AS Project_Employee_Id,
                                       tch.eor_employee_id,
                                       cont.contract_id,
                                       un.union_local_id,
                                       un.union_id,
                                       tch.hire_location_id,
                                       ISNULL(tcg.voucher_number, tch.voucher_number) AS Voucher_Number,
                                       loc.location_id,
                                       proj_loc.project_location_id,
                                       tcg.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
                                       occ.occupation_id,
                                       sched_occ.schedule_occupation_id,
                                       --tcg.work_status,
                                       sched_occ.occ_code,
                                       sched_occ.[description] AS occ_desc,
                                       ISNULL(tcg.pay_rate, tch.pay_rate) AS pay_rate,
                                       ISNULL(tcg.hourly_pay_rate, tch.hourly_pay_rate) AS Hourly_Pay_Rate,
                                       ISNULL(tcg.hourly_ot_rate, tch.hourly_ot_rate) AS Hourly_Ot_Rate,
                                       --tcd.g_guarantee_hours,
                                       tcg.work_start_date AS Work_Start_Date,
                                       tcg.work_end_date AS Work_End_Date,
                                       --tcd.g_grid_index,
                                       tch.rate_units,
                                       --ISNULL(tcg.work_day_num, tcd.g_work_day_num) AS Work_Day_Num,
                                       tcg.work_state,
                                       ISNULL(tcg.tk1_val, tch_tk.tk1_val) AS tk1_val,
                                       ISNULL(tcg.tk2_val, tch_tk.tk2_val) AS tk2_val,
                                       ISNULL(tcg.tk3_val, tch_tk.tk3_val) AS tk3_val,
                                       ISNULL(tcg.tk4_val, tch_tk.tk4_val) AS tk4_val,
                                       ISNULL(tcg.tk5_val, tch_tk.tk5_val) AS tk5_val,
                                       ISNULL(tcg.tk6_val, tch_tk.tk6_val) AS tk6_val,
                                       ISNULL(tcg.tk7_val, tch_tk.tk7_val) AS tk7_val,
                                       ISNULL(tcg.tk8_val, tch_tk.tk8_val) AS tk8_val,
                                       ISNULL(tcg.tk9_val, tch_tk.tk9_val) AS tk9_val,
                                       ISNULL(tcg.tk10_val, tch_tk.tk10_val) AS tk10_val,
                                       tcg.pay_type_code AS Pay_Type_Code,
                                       tcg.pay_type,
                                       tcg.g_calc_pay_rate AS calc_rate,
                                       tcg.g_mult AS multiplier,
                                       tcg.g_hours AS pay_units,
                                       tcg.g_gross AS pay_amount,
                                       tcg.actual_work_hours,
                                       tcg.g_pension_hours AS pension_hours,
                                       tcg.hourly_scale_rate,
                                       tcg.benefit_hourly_scale_rate,
                                       tcg.sort_order,
                                       tcg.pay_type_id,
                                       tcg.is_multiple,
                                       tcg.is_usage,
                                       tcg.is_other_pay,
                                       tcg.scale,
                                       tcg.is_vacationable AS is_vacation,
                                       tcg.is_holidayable AS is_holiday,
                                       tcg.is_misc,
                                       tcg.is_expense,
                                       tcg.is_taxable,
                                       tcg.is_compable,
                                       tcg.is_pensionable AS is_fringeable,
                                       tcg.is_commissionable,
                                       tcg.is_feesable,
                                       tcg.rev_mask,
                                       tcg.exp_mask,
                                       --tcg.work_zone,
                                       --tcg.is_on_prod,
                                       tcg.job_gl,
                                       tcg.proj_gl,
                                       tcg.work_div,
                                       tcg.work_dept,
                                       tcg.rev_mask_corp,
                                       tcg.exp_mask_corp,
                                       tcg.is_supplemental_pay,
                                       tcg.geocode,
                                       ps.pay_sheet_id,
                                       ps.pay_date AS Check_Date,
                                       tcg.is_override_pay_amount,
                                       tcg.is_deleted,
                                       tcg.update_count,
                                       tcg.updated_on,
                                       tcg.updated_by,
                                       tcg.is_hide_rate,
                                       tcg.is_override_sick_time_hours,
                                       tcg.sick_time_hours
                       FROM            Capspay.Tc_Timecard_Header tch
                       INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                              AND pb.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                                  AND proj.is_deleted = 0
                                                                  AND (@P_Project_Id IS NULL
                                                                        OR proj.project_id IN (@P_Project_Id))
                       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                               AND cl.is_deleted = 0
                                                               AND (@P_Client_Id IS NULL
                                                                     OR cl.client_id IN (@P_Client_Id))
                       INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tcg.is_deleted = 0
                       LEFT JOIN       Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                                 AND inv.is_deleted = 0
                       LEFT JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                      AND ig.is_deleted = 0
                       LEFT JOIN       Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                                      AND emp.is_deleted = 0
                                                                      AND emp.eor_id = cl.eor_id
                       LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                               AND emp_m.is_deleted = 0
                       INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = ISNULL(tcg.occupation_id, tch.occupation_id)
                                                                    AND occ.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                   AND sched_occ.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                    AND sched.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = ISNULL(tcg.project_location_id, tch.project_location_id)
                                                                               AND proj_loc.is_deleted = 0
                       INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                                  AND loc.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                                   AND cont.is_deleted = 0
                       INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                                    AND un.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                               AND tch_tk.is_deleted = 0
                       INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                  AND ps.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tcg.client_prod_job_num_id
                                                                              AND cpjn.is_deleted = 0
                       WHERE           tch.is_deleted = 0
                                       AND tcg.timecard_day_id IS NULL
                                       AND ig.eor_id = @P_Eor_Id
                                       AND (@P_Invoice_Group_Id_From IS NULL
                                             OR (ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                       --Expenses
                       UNION ALL
                       SELECT          cl.client_id,
                                       cl.am_customer_num,
                                       proj.project_id,
                                       proj.proj_name,
                                       ig.invoice_group_id,
                                       ig.pay_date Invoiced_Date,
                                       emp_m.ssn,
                                       inv.invoice_id,
                                       inv.invoice_num,
                                       pb.batch_id,
                                       tch.timecard_header_id,
                                       NULL AS timecard_day_id,
                                       NULL AS timecard_gross_id,
                                       tce.timecard_expense_id AS Timecard_Expense_Id,
                                       NULL AS Timecard_Other_Pay_Id,
                                       tch.project_employee_id AS Project_Employee_Id,
                                       tch.eor_employee_id,
                                       cont.contract_id,
                                       un.union_local_id,
                                       un.union_id,
                                       tch.hire_location_id,
                                       tch.voucher_number AS Voucher_Number,
                                       loc.location_id,
                                       proj_loc.project_location_id,
                                       tce.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
                                       occ.occupation_id,
                                       sched_occ.schedule_occupation_id,
                                       --NULL AS work_status,
                                       sched_occ.occ_code,
                                       sched_occ.[description] AS occ_desc,
                                       tce.expense_rate AS pay_rate,
                                       tch.hourly_pay_rate AS Hourly_Pay_Rate,
                                       tch.hourly_ot_rate AS Hourly_Ot_Rate,
                                       --0 AS g_guarantee_hours,
                                       tce.expense_date AS Work_Start_Date,
                                       tce.expense_date AS Work_End_Date,
                                       --99 AS g_grid_index,
                                       tch.rate_units,
                                       --99 AS Work_Day_Num,
                                       loc.loc_state AS work_state,
                                       ISNULL(tce.tk1_val, tch_tk.tk1_val) AS tk1_val,
                                       ISNULL(tce.tk2_val, tch_tk.tk2_val) AS tk2_val,
                                       ISNULL(tce.tk3_val, tch_tk.tk3_val) AS tk3_val,
                                       ISNULL(tce.tk4_val, tch_tk.tk4_val) AS tk4_val,
                                       ISNULL(tce.tk5_val, tch_tk.tk5_val) AS tk5_val,
                                       ISNULL(tce.tk6_val, tch_tk.tk6_val) AS tk6_val,
                                       ISNULL(tce.tk7_val, tch_tk.tk7_val) AS tk7_val,
                                       ISNULL(tce.tk8_val, tch_tk.tk8_val) AS tk8_val,
                                       ISNULL(tce.tk9_val, tch_tk.tk9_val) AS tk9_val,
                                       ISNULL(tce.tk10_val, tch_tk.tk10_val) AS tk10_val,
                                       exp_def.expense_code AS Pay_Type_Code,
                                       exp_def.am_pay_code AS Pay_type,
                                       tce.expense_rate AS calc_rate,
                                       100 AS multiplier,
                                       tce.expense_quantity AS pay_units,
                                       tce.expense_amount AS pay_amount,
                                       0 AS actual_work_hours,
                                       IIF(tce.is_fringeable = 1, IIF(tce.expense_quantity = 0, 1.0, tce.expense_quantity), 0) AS pension_hours,
                                       0 AS hourly_scale_rate,
                                       0 AS benefit_hourly_scale_rate,
                                       tce.sort_order AS sort_order,
                                       tce.pay_type_id,
                                       tce.is_multiple AS is_multiple,
                                       tce.is_usage AS is_usage,
                                       0 AS is_other_pay,
                                       scale AS scale,
                                       tce.is_vacation AS is_vacation,
                                       tce.is_holiday AS is_holiday,
                                       tce.is_misc AS is_misc,
                                       tce.is_expense AS is_expense,
                                       tce.is_taxable,
                                       tce.is_compable AS is_compable,
                                       tce.is_fringeable AS is_fringeable,
                                       tce.is_commissionable AS is_commissionable,
                                       tce.is_feesable AS is_feesable,
                                       tce.rev_mask AS rev_mask,
                                       tce.exp_mask AS exp_mask,
                                       --NULL AS work_zone,
                                       --0 AS is_on_prod,
                                       NULL AS job_gl,
                                       NULL AS proj_gl,
                                       NULL AS work_div,
                                       NULL AS work_dept,
                                       rev_mask_corp AS rev_mask_corp,
                                       exp_mask_corp AS exp_mask_corp,
                                       is_supplemental_pay AS is_supplemental_pay,
                                       loc.geocode,
                                       ps.pay_sheet_id,
                                       ps.pay_date AS Check_Date,
                                       0 AS is_override_pay_amount,
                                       tce.is_deleted,
                                       tce.update_count,
                                       tce.updated_on,
                                       tce.updated_by,
                                       0 AS is_hide_rate,
                                       0 AS is_override_sick_time_hours,
                                       0 AS sick_time_hours
                       FROM            Capspay.Tc_Timecard_Header tch
                       INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                              AND pb.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                                  AND proj.is_deleted = 0
                                                                  AND (@P_Project_Id IS NULL
                                                                        OR proj.project_id IN (@P_Project_Id))
                       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                               AND cl.is_deleted = 0
                                                               AND (@P_Client_Id IS NULL
                                                                     OR cl.client_id IN (@P_Client_Id))
                       INNER JOIN      Capspay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                                 AND tce.is_deleted = 0
                       LEFT JOIN       Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                                 AND inv.is_deleted = 0
                       LEFT JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                      AND ig.is_deleted = 0
                       LEFT JOIN       Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                                      AND emp.is_deleted = 0
                                                                      AND emp.eor_id = cl.eor_id
                       LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                               AND emp_m.is_deleted = 0
                       INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                       INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                   AND sched_occ.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                    AND sched.is_deleted = 0
                       INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = ISNULL(tce.project_location_id, tch.project_location_id)
                                                                               AND proj_loc.is_deleted = 0
                       INNER JOIN      Capspay.Su_Location loc ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                                  AND loc.is_deleted = 0
                       INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                                   AND cont.is_deleted = 0
                       INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                                    AND un.is_deleted = 0
                       INNER JOIN      Capspay.As_Expense_Definition exp_def ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                                AND exp_def.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                               AND tch_tk.is_deleted = 0
                       INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                  AND ps.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tce.client_prod_job_num_id
                                                                              AND cpjn.is_deleted = 0
                       WHERE           tch.is_deleted = 0
                                       AND ISNULL(tch.timecard_type_id, 0) != 5
                                       AND ig.eor_id = @P_Eor_Id
                                       AND (@P_Invoice_Group_Id_From IS NULL
                                             OR (ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))
                        --Other Pay
                        UNION ALL
                        SELECT          cl.client_id,
                                        cl.am_customer_num,
                                        proj.project_id,
                                        proj.proj_name,
                                        ig.invoice_group_id,
                                        ig.pay_date Invoiced_Date,
                                        emp_m.ssn,
                                        inv.invoice_id,
                                        inv.invoice_num,
                                        pb.batch_id,
                                        tch.timecard_header_id,
                                        NULL AS timecard_day_id,
                                        NULL AS timecard_gross_id,
                                        NULL AS Timecard_Expense_Id,
                                        tco.timecard_other_pay_id AS Timecard_Other_Pay_Id,
                                        tch.project_employee_id AS Project_Employee_Id,
                                        tch.eor_employee_id,
                                        cont.contract_id,
                                        un.union_local_id,
                                        un.union_id,
                                        tch.hire_location_id,
                                        tch.voucher_number AS Voucher_Number,
                                        loc.location_id,
                                        proj_loc.project_location_id,
                                        tch.client_prod_job_num_id AS Client_Prod_Job_Num_Id,
                                        occ.occupation_id,
                                        sched_occ.schedule_occupation_id,
                                        --NULL AS work_status,
                                        sched_occ.occ_code,
                                        sched_occ.[description] AS occ_desc,
                                        tco.other_pay_rate AS pay_rate,
                                        tch.hourly_pay_rate AS Hourly_Pay_Rate,
                                        tch.hourly_ot_rate AS Hourly_Ot_Rate,
                                        --0 AS g_guarantee_hours,
                                        tco.other_pay_date AS Work_Start_Date,
                                        tco.other_pay_date AS Work_End_Date,
                                        --NULL AS g_grid_index,
                                        tch.rate_units,
                                        --NULL AS Work_Day_Num,
                                        loc.loc_state AS work_state,
                                        ISNULL(tco.tk1_val, tch_tk.tk1_val) AS tk1_val,
                                        ISNULL(tco.tk2_val, tch_tk.tk2_val) AS tk2_val,
                                        ISNULL(tco.tk3_val, tch_tk.tk3_val) AS tk3_val,
                                        ISNULL(tco.tk4_val, tch_tk.tk4_val) AS tk4_val,
                                        ISNULL(tco.tk5_val, tch_tk.tk5_val) AS tk5_val,
                                        ISNULL(tco.tk6_val, tch_tk.tk6_val) AS tk6_val,
                                        ISNULL(tco.tk7_val, tch_tk.tk7_val) AS tk7_val,
                                        ISNULL(tco.tk8_val, tch_tk.tk8_val) AS tk8_val,
                                        ISNULL(tco.tk9_val, tch_tk.tk9_val) AS tk9_val,
                                        ISNULL(tco.tk10_val, tch_tk.tk10_val) AS tk10_val,
                                        other_pay_def.other_pay_code AS Pay_Type_Code,
                                        other_pay_def.am_pay_code AS Pay_type,
                                        tco.other_pay_rate AS calc_rate,
                                        100 AS multiplier,
                                        tco.other_pay_quantity AS pay_units,
                                        tco.other_pay_total_gross AS pay_amount,
                                        0 AS actual_work_hours,
                                        IIF(tco.is_fringeable = 1, IIF(tco.other_pay_quantity = 0, 1.0, tco.other_pay_quantity), 0) AS pension_hours,
                                        0 AS hourly_scale_rate,
                                        0 AS benefit_hourly_scale_rate,
                                        sort_order AS sort_order,
                                        tco.pay_type_id,
                                        is_multiple AS is_multiple,
                                        is_usage AS is_usage,
                                        1 AS is_other_pay,
                                        scale AS scale,
                                        is_vacation is_vacation,
                                        is_holiday is_holiday,
                                        is_misc AS is_misc,
                                        is_expense AS is_expense,
                                        is_taxable AS is_taxable,
                                        is_compable AS is_compable,
                                        is_fringeable is_fringeable,
                                        is_commissionable AS is_commissionable,
                                        is_feesable AS is_feesable,
                                        rev_mask AS rev_mask,
                                        exp_mask AS exp_mask,
                                        --NULL AS work_zone,
                                        --1 AS is_on_prod,
                                        NULL AS job_gl,
                                        NULL AS proj_gl,
                                        NULL AS work_div,
                                        NULL AS work_dept,
                                        rev_mask_corp AS rev_mask_corp,
                                        exp_mask_corp AS exp_mask_corp,
                                        tco.is_supplemental_pay AS is_supplemental_pay,
                                        loc.geocode,
                                        ps.pay_sheet_id,
                                        ps.pay_date AS Check_Date,
                                        0 AS is_override_pay_amount,
                                        tco.is_deleted,
                                        tco.update_count,
                                        tco.updated_on,
                                        tco.updated_by,
                                        0 AS is_hide_rate,
                                        0 AS is_override_sick_time_hours,
                                        0 AS sick_time_hours
                        FROM            Capspay.Tc_Timecard_Header tch
                        INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                               AND pb.is_deleted = 0
                        INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                                   AND proj.is_deleted = 0
                                                                   AND (@P_Project_Id IS NULL
                                                                         OR proj.project_id IN (@P_Project_Id))
                        INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                                                AND cl.is_deleted = 0
                                                                AND (@P_Client_Id IS NULL
                                                                      OR cl.client_id IN (@P_Client_Id))
                        INNER JOIN      Capspay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                                    AND tco.is_deleted = 0
                        LEFT JOIN       Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                                  AND inv.is_deleted = 0
                        LEFT JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                                       AND ig.is_deleted = 0
                        LEFT JOIN       Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tch.eor_employee_id
                                                                       AND emp.is_deleted = 0
                                                                       AND emp.eor_id = cl.eor_id
                        LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                                AND emp_m.is_deleted = 0
                        INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                        INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
                        INNER JOIN      Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                                     AND sched.is_deleted = 0
                        INNER JOIN      Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id
                                                                                AND proj_loc.is_deleted = 0
                        INNER JOIN      Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                                   AND loc.is_deleted = 0
                        INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                                                    AND cont.is_deleted = 0
                        INNER JOIN      Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                                     AND un.is_deleted = 0
                        INNER JOIN      Capspay.As_Other_Pay_Definition other_pay_def ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                                         AND other_pay_def.is_deleted = 0
                        LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                                AND tch_tk.is_deleted = 0
                        INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                   AND ps.is_deleted = 0
                        LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tch.client_prod_job_num_id
                                                                               AND cpjn.is_deleted = 0
                        WHERE           tch.is_deleted = 0
                                        AND ISNULL(tch.timecard_type_id, 0) != 5
                                        AND ig.eor_id = @P_Eor_Id
                                        AND (@P_Invoice_Group_Id_From IS NULL
                                              OR (ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To))) AS a
            END

          INSERT INTO #stt_earnings_clone1
                      (pay_card_gross_id,
                       pay_card_id,
                       is_negative_adjustment,
                       batch_id,
                       invoice_id,
                       batch_type,
                       invoice_num,
                       invoice_date,
                       invoice_group_id,
                       timecard_header_id,
                       timecard_day_id,
                       pay_sheet_id,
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
                       schedule_occupation_id,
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
                       pay_type_is_other_pay,
                       union_local_id,
                       union_id,
                       union_description,
                       contract_id,
                       contract_name,
                       contract_description,
                       contract_type,
                       project_employee_id,
                       eor_employee_id,
                       eor_employee_last_name,
                       eor_employee_first_name,
                       eor_employee_middle_initial,
                       eor_employee_ssn,
                       eor_loan_out_corp_name,
                       eor_loan_out_corp_fed_id,
                       am_employee_num,
                       pay_card_is_corp,
                       eor_id,
                       eor_corp_code,
                       eor_corp_name,
                       office_id,
                       invoice_office_id,
                       office_process_center_name,
                       office_addr_line_1,
                       office_addr_line_2,
                       office_addr_city,
                       office_addr_state,
                       office_addr_zip,
                       office_addr_country,
                       office_phone,
                       client_id,
                       client_name,
                       cost_group_id,
                       project_id,
                       proj_name,
                       job_number,
                       client_prod_job_num_id,
                       client_prod_job_num,
                       client_prod_job_description,
                       signatory_id,
                       signatory_number,
                       signatory_name,
                       is_fringeable,
                       is_checks_printed,
                       is_sent_to_accounting,
                       invoice_group_finalized_date,
                       timecard_gross_id)
          SELECT     ROW_NUMBER()
                       OVER(
                         ORDER BY timecard_gross_id) rownum,
                     tch.timecard_header_id,
                     tcha.is_negative_adjustment,
                     pb.batch_id,
                     inv.invoice_id,
                     pb.batch_type,
                     inv.invoice_num,
                     ig.pay_date AS invoice_date,
                     ig.invoice_group_id,
                     tch.timecard_header_id,
                     tcg.timecard_day_id,
                     tcg.pay_sheet_id,
                     ps.pay_date AS pay_sheet_pay_date,
                     tcg.tk1_val,
                     tcg.tk2_val,
                     tcg.tk3_val,
                     tcg.tk4_val,
                     tcg.tk5_val,
                     tcg.tk6_val,
                     tcg.tk7_val,
                     tcg.tk8_val,
                     tcg.tk9_val,
                     tcg.tk10_val,
                     tcg.multiplier,
                     tcg.calc_rate,
                     tcg.hourly_scale_rate,
                     tcg.pay_units,
                     tcg.pay_amount,
                     (CASE
                        WHEN pt.is_regular_pay = 1
                             AND ISNULL(pt.is_vacation, 0) <> 1
                             AND ISNULL(pt.is_holiday, 0) <> 1 THEN
                          pay_units
                        ELSE
                          0
                      END) AS regular_hours,
                     (CASE
                        WHEN pt.is_regular_pay = 1
                             AND ISNULL(pt.is_vacation, 0) <> 1
                             AND ISNULL(pt.is_holiday, 0) <> 1 THEN
                          pay_amount
                        ELSE
                          0
                      END) AS regular_earnings,
                     (CASE
                        WHEN pt.is_overtime_pay = 1
                             AND ISNULL(pt.is_vacation, 0) <> 1
                             AND ISNULL(pt.is_holiday, 0) <> 1 THEN
                          pay_units
                        ELSE
                          0
                      END) AS overtime_hours,
                     (CASE
                        WHEN pt.is_overtime_pay = 1
                             AND ISNULL(pt.is_vacation, 0) <> 1
                             AND ISNULL(pt.is_holiday, 0) <> 1 THEN
                          pay_amount
                        ELSE
                          0
                      END) AS overtime_earnings,
                     (CASE
                        WHEN pt.is_vacation = 1 THEN
                          pay_units
                        ELSE
                          0
                      END) AS vacation_hours,
                     (CASE
                        WHEN pt.is_vacation = 1 THEN
                          pay_amount
                        ELSE
                          0
                      END) AS vacation_earnings,
                     (CASE
                        WHEN pt.is_holiday = 1 THEN
                          pay_units
                        ELSE
                          0
                      END) AS holiday_hours,
                     (CASE
                        WHEN pt.is_holiday = 1 THEN
                          pay_amount
                        ELSE
                          0
                      END) AS holiday_earnings,
                     tcg.pension_hours,
                     ig.pay_date AS invoice_group_pay_date,
                     tcg.work_start_date,
                     tcg.work_end_date,
                     tcg.work_state,
                     tcg.schedule_occupation_id,
                     sched_occ.occ_code,
                     sched_occ.description AS occ_description,
                     tcg.pay_type_id,
                     pt.pay_type,
                     pt.description AS pay_type_description,
                     pt.scale AS pay_type_scale,
                     pt.is_taxable AS pay_type_is_taxable,
                     pt.is_fringeable AS pay_type_is_fringeable,
                     pt.is_regular_pay AS pay_type_is_regular_pay,
                     pt.is_overtime_pay AS pay_type_is_overtime_pay,
                     pt.is_vacation AS pay_type_is_vacation,
                     pt.is_holiday AS pay_type_is_holiday,
                     pt.is_expense AS pay_type_is_expense,
                     pt.is_other_pay AS pay_type_is_other_pay,
                     tcg.union_local_id,
                     un.union_id,
                     un.description AS union_description,
                     tcg.contract_id,
                     cont.contract_name,
                     cont.description AS contract_description,
                     cont_type.contract_type,
                     tcg.project_employee_id,
                     tcg.eor_employee_id,
                     emp_m.last_name AS eor_employee_last_name,
                     emp_m.first_name AS eor_employee_first_name,
                     emp_m.middle_initial AS eor_employee_middle_initial,
                     emp_m.ssn AS eor_employee_ssn,
                     loan_out_corp.corp_name AS eor_loan_out_corp_name,
                     loan_out_corp.fed_id AS eor_loan_out_corp_fed_id,
                     cl_emp.am_employee_num AS am_employee_num,
                     IIF(emp.employee_type_id = 2, 1, 0) AS pay_card_is_corp,
                     ig.eor_id,
                     eor.corp_code AS eor_corp_code,
                     eor.corp_name AS eor_corp_name,
                     ig.office_id,
                     ig.invoice_office_id,
                     ofc.process_center_name AS office_process_center_name,
                     ofc.addr_line_1 AS office_addr_line_1,
                     ofc.addr_line_2 AS office_addr_line_2,
                     ofc.addr_city AS office_addr_city,
                     ofc.addr_state AS office_addr_state,
                     ofc.addr_zip AS office_addr_zip,
                     ofc.addr_country AS office_addr_country,
                     ofc.phone AS office_phone,
                     ig.client_id,
                     cl.client_name,
                     ISNULL(proj.cost_group_id, cl.cost_group_id) AS cost_group_id,
                     ig.project_id,
                     proj.proj_name,
                     proj.job_number,
                     cpjn.client_prod_job_num_id AS client_prod_job_num_id,
                     cpjn.prod_job_num AS client_prod_job_num,
                     cpjn.description AS client_prod_job_description,
                     signatory.signatory_id,
                     signatory.signatory_number,
                     signatory.signatory_name,
                     tcg.is_fringeable,
                     ig.is_checks_printed,
                     ig.is_sent_to_accounting,
                     ig.finalized_date,
                     tcg.timecard_gross_id
          FROM       Capspay.Tc_Timecard_Header tch
          INNER JOIN Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                            AND tch.is_deleted = 0
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
          INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
          INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                    AND ig.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                AND ps.is_deleted = 0
          INNER JOIN #tmp_gross_lines tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                             AND tcg.is_deleted = 0
          INNER JOIN Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
          INNER JOIN Capspay.Aa_Eor eor ON ig.eor_id = eor.eor_id
          LEFT JOIN  Capspay.Ax_Union_Local un ON un.union_local_id = tcg.union_local_id
          LEFT JOIN  Capspay.Hg_Contract cont ON cont.contract_id = tcg.contract_id
          LEFT JOIN  Capspay.Ax_Office ofc ON ofc.office_id = ISNULL(ig.invoice_office_id, pb.invoice_office_id)
          LEFT JOIN  Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcg.schedule_occupation_id
          LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = COALESCE(tcg.client_prod_job_num_id, pb.client_prod_job_num_id, proj.client_prod_job_num_id)
          LEFT JOIN  Capspay.Aa_Signatory signatory ON signatory.signatory_number = proj.signatory_number
                                                       AND signatory.eor_id = ig.eor_id
                                                       AND signatory.is_deleted = 0
          LEFT JOIN  Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tcg.eor_employee_id
          LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out_corp ON loan_out_corp.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
          LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tcg.project_employee_id
          LEFT JOIN  Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
          LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
          LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
          LEFT JOIN  Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                             AND emp_m.is_deleted = 0
          WHERE      (ig.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_Id_From IS NOT NULL
                            AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                            OR (@P_Invoice_Id_From IS NOT NULL
                                AND @P_Invoice_Id_From = @P_Invoice_Id_To)
                            OR (@P_Batch_Id_From IS NOT NULL
                                AND @P_Batch_Id_From = @P_Batch_Id_To)))

          IF OBJECT_ID('tempdb..#stt_earnings_clone') IS NOT NULL
            DROP TABLE #stt_earnings_clone

          SELECT     pay_card_gross_id,
                     pay_card_id,
                     is_negative_adjustment,
                     batch_id,
                     invoice_id,
                     batch_type,
                     invoice_num,
                     invoice_date,
                     invoice_group_id,
                     timecard_header_id,
                     timecard_day_id,
                     pay_sheet_id,
                     pay_sheet_pay_date,
                     ISNULL(tcga.tk1_val, e.tk1_val) AS tk1_val,
                     ISNULL(tcga.tk2_val, e.tk2_val) AS tk2_val,
                     ISNULL(tcga.tk3_val, e.tk3_val) AS tk3_val,
                     ISNULL(tcga.tk4_val, e.tk4_val) AS tk4_val,
                     ISNULL(tcga.tk5_val, e.tk5_val) AS tk5_val,
                     ISNULL(tcga.tk6_val, e.tk6_val) AS tk6_val,
                     ISNULL(tcga.tk7_val, e.tk7_val) AS tk7_val,
                     ISNULL(tcga.tk8_val, e.tk8_val) AS tk8_val,
                     ISNULL(tcga.tk9_val, e.tk9_val) AS tk9_val,
                     ISNULL(tcga.tk10_val, e.tk10_val) AS tk10_val,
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
                     schedule_occupation_id,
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
                     pay_type_is_other_pay,
                     union_local_id,
                     union_id,
                     union_description,
                     contract_id,
                     contract_name,
                     contract_description,
                     contract_type,
                     project_employee_id,
                     eor_employee_id,
                     eor_employee_last_name,
                     eor_employee_first_name,
                     eor_employee_middle_initial,
                     eor_employee_ssn,
                     eor_loan_out_corp_name,
                     eor_loan_out_corp_fed_id,
                     am_employee_num,
                     pay_card_is_corp,
                     eor_id,
                     eor_corp_code,
                     eor_corp_name,
                     office_id,
                     invoice_office_id,
                     office_process_center_name,
                     office_addr_line_1,
                     office_addr_line_2,
                     office_addr_city,
                     office_addr_state,
                     office_addr_zip,
                     office_addr_country,
                     office_phone,
                     client_id,
                     client_name,
                     cost_group_id,
                     project_id,
                     proj_name,
                     job_number,
                     client_prod_job_num_id,
                     client_prod_job_num,
                     client_prod_job_description,
                     signatory_id,
                     signatory_number,
                     signatory_name,
                     e.is_fringeable,
                     is_checks_printed,
                     is_sent_to_accounting,
                     invoice_group_finalized_date,
                     e.timecard_gross_id
          INTO       #stt_earnings_clone
          FROM       #stt_earnings_clone1 e
          INNER JOIN Capspay.Pr_Pay_Type payType ON e.idpay_type = payType.pay_type_id
                                                    AND payType.is_deleted = 0
          LEFT JOIN  Capspay.Tc_Timecard_Gross_Alloc tcga ON tcga.timecard_gross_id = e.timecard_gross_id
                                                             AND tcga.is_deleted = 0;

          TRUNCATE TABLE #stt_earnings;

          ALTER TABLE #stt_earnings_clone1
            DROP COLUMN timecard_gross_id;

          ALTER TABLE #stt_earnings_clone
            DROP COLUMN timecard_gross_id;

          INSERT INTO #stt_earnings
          SELECT *
          FROM   #stt_earnings_clone;

          IF OBJECT_ID('tempdb..#stt_earnings_clone') IS NOT NULL
            DROP TABLE #stt_earnings_clone;

          IF OBJECT_ID('tempdb..#stt_earnings_clone1') IS NOT NULL
            DROP TABLE #stt_earnings_clone1;

		  IF OBJECT_ID('tempdb..#tmp_Client_Id1') IS NOT NULL
            DROP TABLE #tmp_client_id1

          IF OBJECT_ID('tempdb..#tmp_project_Id1') IS NOT NULL
            DROP TABLE #tmp_project_id1

------------------------rp_stt_earnings_ftv end----------------------------------------------------------

--------------------------rp_stt_billings_v2 start----------------------------------------------

	  DECLARE @P_Invoice_Number_From      BIGINT=NULL,
			  @P_Invoice_Number_To        BIGINT=NULL,
			  @P_Office_Id_From           INT=null,
			  @P_Office_Id_To             INT=null,
			  @P_Process_Center_Name_From VARCHAR(45)=null,
			  @P_Process_Center_Name_To   VARCHAR(45)=null,
			  @P_Union_Id_From            VARCHAR(Max)=null,
			  @P_Union_Id_To              VARCHAR(Max)=null,
			  @P_Contract_Name_From       VARCHAR(128)=null,
			  @P_Contract_Name_To         VARCHAR(128)=NULL
              
	 	  IF OBJECT_ID('tempdb..#tmp_Client_Id2') IS NOT NULL
            DROP TABLE #tmp_client_id2

          IF OBJECT_ID('tempdb..#tmp_project_Id2') IS NOT NULL
            DROP TABLE #tmp_project_id2

      CREATE TABLE #tmp_client_id2
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id2 Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id2
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id2 Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql


	IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NULL
	 CREATE TABLE #tmp_union_local_id 
	 (
		union_local_id INT
	 )
      SET @Sql='INSERT INTO #tmp_union_local_id Select '
               + REPLACE(@P_Union_Local_Id_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql;


          IF OBJECT_ID('tempdb..#tmp_contract_id') IS NULL
            BEGIN
                CREATE TABLE #tmp_contract_id
                  (
                     contract_id INT
                  )

                SET @Sql='INSERT INTO #tmp_contract_id Select '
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
										AND (@P_Project_Id IS NULL OR proj.Project_Id IN (SELECT * FROM #tmp_project_id))
       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                               AND cl.is_deleted = 0
									  AND (@P_Client_Id IS NULL OR cl.Client_Id IN (SELECT * FROM #tmp_client_id))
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
                                                   FROM   #tmp_client_id2)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id2)))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id IN (SELECT union_local_id FROM #tmp_union_local_id)))
                 AND (@P_Union_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id IN (SELECT union_local_id FROM #tmp_union_local_id)))
                 AND (@P_Contract_Id_From IS NULL
                       OR (Hg_Contract.contract_id IN (SELECT * FROM #tmp_contract_id)))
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
										AND (@P_Project_Id IS NULL OR proj.Project_Id IN (SELECT * FROM #tmp_project_id))
       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                               AND cl.is_deleted = 0
									  AND (@P_Client_Id IS NULL OR cl.Client_Id IN (SELECT * FROM #tmp_client_id))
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
                                                   FROM   #tmp_client_id2)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id2)))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id in (select union_local_id FROM #tmp_union_local_id)))
                 AND (@P_Union_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id in (select union_local_id FROM #tmp_union_local_id)))
                 AND (@P_Contract_Id_From IS NULL
                       OR (Hg_Contract.contract_id IN (SELECT * FROM #tmp_contract_id)))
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
										AND (@P_Project_Id IS NULL OR proj.Project_Id IN (SELECT * FROM #tmp_project_id))
       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                               AND cl.is_deleted = 0
									  AND (@P_Client_Id IS NULL OR cl.Client_Id IN (SELECT * FROM #tmp_client_id))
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
      LEFT LOOP JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = COALESCE(bwc.client_prod_job_num_id, NULL)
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
                                                   FROM   #tmp_client_id2)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id2)))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id IN (select union_local_id FROM #tmp_union_local_id)))
                 AND (@P_Union_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id IN (select union_local_id FROM #tmp_union_local_id)))
                 AND (@P_Contract_Id_From IS NULL
                       OR (Hg_Contract.contract_id IN (SELECT * FROM #tmp_contract_id)))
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
                 COALESCE(ded.tk1_val, ded.tk1_val_fringe) AS tk1_val_fringe,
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
										AND (@P_Project_Id IS NULL OR proj.Project_Id IN (SELECT * FROM #tmp_project_id))
       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                               AND cl.is_deleted = 0
									  AND (@P_Client_Id IS NULL OR cl.Client_Id IN (SELECT * FROM #tmp_client_id))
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
                                                   FROM   #tmp_client_id2)))
                 AND (@P_Project_Id IS NULL
                       OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id2)))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id IN (SELECT union_local_id FROM #tmp_union_local_id)))
                 AND (@P_Union_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id IN (SELECT union_local_id FROM #tmp_union_local_id)))
                 AND (@P_Contract_Id_From IS NULL
                       OR (Hg_Contract.contract_id IN (SELECT * FROM #tmp_contract_id)))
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
  
	--------------------------------rp_stt_billings_v2 end----------------------------------------------------------------
    --------------------------------rp_stt_fringes_v2 start--------------------------------------------
   	-- Temp tables	
	IF OBJECT_ID('tempdb..#tmpPCCostCodes') IS NOT NULL
	   DROP TABLE #tmpPCCostCodes
	
	IF OBJECT_ID('tempdb..#tmpNullFringeCostCodes') IS NOT NULL
	   DROP TABLE #tmpNullFringeCostCodes
	
	IF OBJECT_ID('tempdb..#tmpFringeCostCodes') IS NOT NULL
	   DROP TABLE #tmpFringeCostCodes  

	IF OBJECT_ID('tempdb..#tmpFringes') IS NOT NULL
	   DROP TABLE #tmpFringes

	IF OBJECT_ID('tempdb..#tmpMultiFringeCodes') IS NOT NULL
	   DROP TABLE #tmpMultiFringeCodes

	IF OBJECT_ID('tempdb..#tmpRateGroup') IS NOT NULL
	   DROP TABLE #tmpRateGroup

	IF OBJECT_ID('tempdb..#tmpRateGroupByPayCard') IS NOT NULL
	   DROP TABLE #tmpRateGroupByPayCard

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
	

		 IF OBJECT_ID('tempdb..#tmp_union_local_id1') IS NULL 
		 BEGIN

			  CREATE TABLE #tmp_union_local_id1
				(
				   union_local_id INT
				)

			  SET @Sql='INSERT INTO #tmp_union_local_id1 Select '
					   + REPLACE(@P_Union_Local_From, ',', ' UNION ALL Select ')
		  EXEC sp_executesql
			@Sql

		end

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

	end



	  IF @P_Invoice_Group_Id_To IS NULL SET @P_Invoice_Group_Id_To = @P_Invoice_Group_Id_From;
	  IF @P_Invoice_Number_To IS NULL SET @P_Invoice_Number_To = @P_Invoice_Number_From;
	  IF @P_Batch_Id_To IS NULL SET @P_Batch_Id_To = @P_Batch_Id_From;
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
FROM CapsPay.Tc_Timecard_Header tched
	INNER JOIN CapsPay.Pa_Batch pb
		ON tched.Batch_Id = pb.Batch_Id
			AND tched.Is_Deleted = 0
			AND pb.Is_Deleted = 0
       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                  AND proj.is_deleted = 0
										AND (@P_Project_Id IS NULL OR proj.Project_Id IN (@P_Project_Id))
       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                               AND cl.is_deleted = 0
									  AND (@P_Client_Id IS NULL OR cl.Client_Id IN (@P_Client_Id))
	INNER JOIN CapsPay.Pr_Invoice inv
		ON pb.Invoice_Id = inv.Invoice_Id
			AND inv.Is_Deleted = 0
	INNER JOIN CapsPay.Pr_Invoice_Group prgroup
		ON inv.Invoice_Group_Id = prgroup.Invoice_Group_Id
			AND prgroup.Is_Deleted = 0
			AND (@P_Invoice_Date_From IS NULL OR (prgroup.pay_date >= @P_Invoice_Date_From AND prgroup.pay_date <= @P_Invoice_Date_To))
	INNER JOIN CapsPay.Ps_Pay_Sheet paysht
		ON tched.Pay_Sheet_Id = paysht.Pay_Sheet_Id
			AND paysht.Is_Deleted = 0
	INNER JOIN CapsPay.Tc_Fringe fringe
		ON tched.Timecard_Header_Id = fringe.Timecard_Header_Id
			AND fringe.Is_Deleted = 0
	INNER JOIN CapsPay.Fr_Fringe_Line frl
		ON frl.Fr_Fringe_Line_Id = Fringe.Fr_Fringe_Line_Id
	INNER JOIN CapsPay.Fr_Fringe_Type ftype
		ON ftype.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id
		AND ftype.Is_Deleted = 0		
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
WHERE (aa_eor.Eor_Id = @P_Eor_Id)
	AND (@P_Invoice_Group_Id_From IS NULL OR (prgroup.Invoice_Group_Id >= @P_Invoice_Group_Id_From AND prgroup.Invoice_Group_Id <= @P_Invoice_Group_Id_To))
 	AND (@P_Invoice_Id_From IS NULL OR (inv.Invoice_Id >= @P_Invoice_Id_From AND inv.Invoice_Id <= @P_Invoice_Id_To))
 	AND (@P_Invoice_Number_From IS NULL OR (inv.Invoice_Num >= @P_Invoice_Number_From AND inv.Invoice_Num <= @P_Invoice_Number_To))
	AND (@P_Batch_Id_From IS NULL OR (pb.Batch_Id >= @P_Batch_Id_From AND pb.Batch_Id <= @P_Batch_Id_to))
 	AND (@P_Client_Id IS NULL
                                  OR (cl.client_id IN (SELECT *
                                                       FROM   #tmp_client_id3)))
                            AND (@P_Project_Id IS NULL
                                  OR (proj.project_id IN (SELECT *
                                                          FROM   #tmp_project_id3)))
 	AND (@P_Invoice_Date_From IS NULL OR (prgroup.pay_date >= @P_Invoice_Date_From AND prgroup.pay_date <= @P_Invoice_Date_To))
  	AND (@P_Office_Id_From IS NULL OR (prgroup.Invoice_Office_Id >= @P_Office_Id_From AND prgroup.Invoice_Office_Id <= @P_Office_Id_To))
  	AND (@P_Process_Center_Name_From IS NULL OR (ax.process_center_name >= @P_Process_Center_Name_From AND ax.process_center_name <= @P_Process_Center_Name_To))
  	AND (@P_Union_Local_From IS NULL 
              OR (alocal.Union_Local_Id IN (SELECT *
                 FROM   #tmp_union_local_id1))
		)
  	AND (@P_Union_Id_From IS NULL 
        OR (alocal.Union_Local_Id IN (SELECT *
                 FROM   #tmp_union_local_id1))

		)
  	AND (@P_Contract_Id_From IS NULL 
              OR (hgc.Contract_Id IN (SELECT *
                 FROM   #tmp_contract_id))

		)
  	AND (@P_Contract_Name_From IS NULL OR (hgc.contract_name >= @P_Contract_Name_From AND hgc.contract_name <= @P_Contract_Name_To))
 	AND (@P_Check_Date_From IS NULL OR (paysht.pay_date >= @P_Check_Date_From AND paysht.pay_date <= @P_Check_Date_To))
	AND (
		prgroup.is_sent_to_accounting = 1
		OR
				(
				(@P_Invoice_Group_Id_From IS NOT NULL AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
				OR (@P_Invoice_Number_From IS NOT NULL AND @P_Invoice_Number_From = @P_Invoice_Number_To)
				OR (@P_Batch_Id_From IS NOT NULL AND @P_Batch_Id_From = @P_Batch_Id_To)
				)	
		);
		

	INSERT INTO #tmpPCCostCodes(ideor,idcost_group,idtimecard_header,tk1_val)
	SELECT DISTINCT f.ideor, f.idcost_group, gross.Timecard_Header_Id AS idtimecard_header, gross.tk1_val 
	FROM CapsPay.Tc_Timecard_Gross gross JOIN #stt_fringes f ON gross.Timecard_Header_Id = f.idtimecard_header;
	
	INSERT INTO #tmpPCCostCodes(ideor,idcost_group,idtimecard_header,tk1_val)
	SELECT DISTINCT f.ideor, f.idcost_group, expense.Timecard_Header_Id AS idtimecard_header, expense.tk1_val 
	FROM CapsPay.Tc_Expense expense JOIN #stt_fringes f ON expense.Timecard_Header_Id = f.idtimecard_header;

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
		ISNULL(cgo.tk1_val,'') AS tk1_val_cgo, 
		tcb.tk1_val AS tk1_val_tcf, 
		tcb.tk1_val_fringe AS tk1_val_fringe_tcf, 
		coh.overhead_type
	FROM #stt_fringes zz
	INNER JOIN CapsPay.Tc_Fringe tcb 
	    ON tcb.Tc_Fringe_Id = zz.idtc_fringe 
	    AND tcb.Is_Deleted = 0
	JOIN CapsPay.fr_fringe_line fl ON fl.fr_Fringe_Line_Id  = zz.idfr_fringe_line 
		--AND fl.Is_Deleted = 0
		/*removed is_deleted=0, because used fringe lines deleted */
	JOIN CapsPay.Tc_Timecard_Gross gross ON zz.idTimecard_header = gross.Timecard_Header_Id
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
	JOIN CapsPay.fr_fringe_line fl ON fl.fr_Fringe_Line_Id  = zz.idfr_fringe_line 
		--AND fl.Is_Deleted = 0
		/*removed is_deleted=0, because used fringe lines deleted */
	JOIN CapsPay.Tc_Expense expense ON zz.idTimecard_header = expense.Timecard_Header_Id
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
	JOIN CapsPay.fr_fringe_line fl ON fl.fr_Fringe_Line_Id  = zz.idfr_fringe_line 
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


	IF OBJECT_ID('tempdb..#tmpPCCostCodes') IS NOT NULL
	   DROP TABLE #tmpPCCostCodes
	
	IF OBJECT_ID('tempdb..#tmpNullFringeCostCodes') IS NOT NULL
	   DROP TABLE #tmpNullFringeCostCodes
	
	IF OBJECT_ID('tempdb..#tmpFringeCostCodes') IS NOT NULL
	   DROP TABLE #tmpFringeCostCodes  

	IF OBJECT_ID('tempdb..#tmpFringes') IS NOT NULL
	   DROP TABLE #tmpFringes

	IF OBJECT_ID('tempdb..#tmpMultiFringeCodes') IS NOT NULL
	   DROP TABLE #tmpMultiFringeCodes

	IF OBJECT_ID('tempdb..#tmpRateGroup') IS NOT NULL
	   DROP TABLE #tmpRateGroup

	IF OBJECT_ID('tempdb..#tmpRateGroupByPayCard') IS NOT NULL
	   DROP TABLE #tmpRateGroupByPayCard

	IF OBJECT_ID('tempdb..#tmp_client_id3') IS NOT NULL
	   DROP TABLE #tmp_client_id3;

	IF OBJECT_ID('tempdb..#tmp_project_id3') IS NOT NULL
	   DROP TABLE #tmp_project_id3;

	-----------------------------------rp_stt_fringes_v2 end----------------------------------------
    -----------------------------------rp_stt_batch_billings_v2 start---------------------------------------- 

	  DECLARE  @P_Client_Name_From         VARCHAR(100)=null,
			   @P_Client_Name_To           VARCHAR(100)=null,
			   @P_Proj_Name_From           VARCHAR(45)=null,
			   @P_Proj_Name_To             VARCHAR(45)=null,
			   @P_Client_Id_From            INT=null,
			   @P_Client_Id_To              INT=null,
			   @P_Project_Id_From           INT=null,
			   @P_Project_Id_To             INT=NULL
               
      INSERT INTO #stt_batch_billings
                  (idBatch_Billing,
                   idInvoice_group,
                   idBatch,
                   idInvoice,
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
      SELECT pa_batch_billing.Batch_Billing_id,
             pr_invoice_group.Invoice_group_id,
             pa_batch.Batch_Id,
             pr_invoice.Invoice_Id,
             pr_invoice.invoice_num,
             pr_invoice_group.pay_date AS invoice_date,
             pa_batch_billing.tk1_val,
             pa_batch_billing.tk2_val,
             pa_batch_billing.tk3_val,
             pa_batch_billing.tk4_val,
             pa_batch_billing.tk5_val,
             pa_batch_billing.tk6_val,
             pa_batch_billing.tk7_val,
             pa_batch_billing.tk8_val,
             pa_batch_billing.tk9_val,
             pa_batch_billing.tk10_val,
             pa_batch_billing.Fee_type_id,
             cf_fee_type.fee_type,
             cf_fee_type.description AS fee_description,
             cf_fee_type.overhead_type_id AS overhead_type_id,
             pa_batch.Work_Start_Date AS work_date,
             pa_batch_billing.description AS billing_description,
             pa_batch_billing.amount AS amount,
             pr_invoice_group.eor_id,
             aa_eor.corp_code AS eor_corp_code,
             aa_eor.corp_name AS eor_corp_name,
             pr_invoice_group.Office_Id,
             ax_office.Process_Center_Name,
             ax_office.Process_Center_Name AS office_process_center_name,
             ax_office.Addr_Line_1 AS office_addr_line_1,
             ax_office.Addr_Line_2 AS office_addr_line_2,
             ax_office.Addr_City AS office_addr_city,
             ax_office.Addr_State AS office_addr_state,
             ax_office.Addr_Zip AS office_addr_zip,
             ax_office.Addr_Country AS office_addr_country,
             ax_office.phone AS office_phone,
             pr_invoice_group.Client_id,
             cl_client.client_name,
             pr_invoice_group.Project_id,
             cl_project.proj_name,
             cl_project.job_number,
             pa_batch.client_prod_job_num_id,
             pr_invoice_group.is_checks_printed,
             pr_invoice_group.is_sent_to_accounting
      FROM   pa_batch
             INNER JOIN pa_batch_billing ON pa_batch.Batch_Id = pa_batch_billing.Batch_Id
                                            AND pa_batch.Is_Deleted = 0
                                            AND pa_batch_billing.Is_Deleted = 0
             INNER JOIN pr_invoice ON pa_batch.Invoice_Id = pr_invoice.Invoice_Id
                                      AND pr_invoice.Is_Deleted = 0
             INNER JOIN pr_invoice_group ON pr_invoice.Invoice_group_id = pr_invoice_group.Invoice_group_id
                                            AND pr_invoice_group.Is_Deleted = 0
             INNER JOIN cf_fee_type ON pa_batch_billing.Fee_type_id = cf_fee_type.Fee_type_id
             INNER JOIN aa_eor ON aa_eor.eor_id = pr_invoice_group.eor_id
             LEFT JOIN ax_office ON ax_office.Office_id = pr_invoice_group.Office_id
             INNER JOIN cl_project ON pa_batch.Project_id = cl_project.Project_id
             INNER JOIN cl_client ON cl_project.Client_id = cl_client.Client_id
      WHERE  (aa_eor.eor_id = @P_Eor_Id)
             AND (@P_Invoice_Group_Id_From IS NULL
                   OR (pr_invoice_group.Invoice_group_id >= @P_Invoice_Group_Id_From
                       AND pr_invoice_group.Invoice_group_id <= @P_Invoice_Group_Id_To))
             AND (@P_Invoice_Id_From IS NULL
                   OR (pr_invoice.Invoice_Id >= @P_Invoice_Id_From
                       AND pr_invoice.Invoice_Id <= @P_Invoice_Id_To))
             AND (@P_Invoice_number_from IS NULL
                   OR (pr_invoice.invoice_num >=@P_Invoice_Number_From
                       AND pr_invoice.invoice_num <=@P_Invoice_Number_To))
             AND (@P_Batch_Id_From IS NULL
                   OR (pa_batch.Batch_Id >= @P_Batch_Id_From
                       AND pa_batch.Batch_Id <= @P_Batch_Id_To))
             AND (@P_Client_Name_From IS NULL
                   OR (cl_client.am_customer_num >= @P_Client_Name_From
                       AND cl_client.am_customer_num <= @P_Client_Name_To))
             AND (@P_Proj_Name_From IS NULL
                   OR (cl_project.proj_name >= @P_Proj_Name_From
                       AND cl_project.proj_name <= @P_Proj_Name_To))
             AND (@P_Invoice_Date_From IS NULL
                   OR (pr_invoice_group.pay_date >= @P_Invoice_Date_From
                       AND pr_invoice_group.pay_date <= @P_Invoice_Date_To))
             AND (@P_Office_Id_From IS NULL
                   OR (pr_invoice_group.Office_Id >= @P_Office_Id_From
                       AND pr_invoice_group.Office_Id <= @P_Office_Id_To))
             AND (@P_Process_Center_Name_From IS NULL
                   OR (ax_office.Process_Center_Name >= @P_Process_Center_Name_From
                       AND ax_office.Process_Center_Name <= @P_Process_Center_Name_To))
             AND (@P_Client_Id_From IS NULL
                   OR (pr_invoice_group.Client_Id >= @P_Client_Id_From
                       AND pr_invoice_group.Client_Id <= @P_Client_Id_To))
             AND (@P_Project_Id_From IS NULL
                   OR (pr_invoice_group.Project_Id >= @P_Project_Id_From
                       AND pr_invoice_group.Project_Id <= @P_Project_Id_To))
             AND (pr_invoice_group.is_sent_to_accounting = 1
                   OR ((@P_Invoice_Group_Id_From IS NOT NULL
                        AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                        OR (@P_Invoice_number_from IS NOT NULL
                            AND @P_Invoice_Number_From =@P_Invoice_Number_To)
                        OR (@P_Batch_Id_From IS NOT NULL
                            AND @P_Batch_Id_From = @P_Batch_Id_To)))
  
   
----------------------------------------rp_stt_batch_billings_v2 end-------------------------------------------
      --	ids for CC subquery
      IF OBJECT_ID('tempdb..#stt_earnings2') IS NOT NULL
        DROP TABLE #stt_earnings2

      SELECT DISTINCT
             eor_id,
             cost_group_id,
             ISNULL(tk1_val, '') AS tk1_val
      INTO   #stt_earnings2
      FROM   #stt_earnings

      IF OBJECT_ID('tempdb..#stt_billings2') IS NOT NULL
        DROP TABLE #stt_billings2

      SELECT     DISTINCT
                 b.ideor,
                 cost_group_id,
                 ISNULL(tk1_val, '') AS tk1_val
      INTO       #stt_billings2
      FROM       #stt_billings b
      INNER JOIN Capspay.Cl_Client cl ON b.idclient = cl.client_id

      IF OBJECT_ID('tempdb..#stt_fringes2') IS NOT NULL
        DROP TABLE #stt_fringes2

      SELECT     DISTINCT
                 b.ideor,
                 b.idcost_group,
                 ISNULL(tk1_val, '') AS tk1_val
      INTO       #stt_fringes2
      FROM       #stt_fringes b
      INNER JOIN Capspay.Cl_Client cl ON b.idclient = cl.client_id

      IF OBJECT_ID('tempdb..#stt_batch_billings2') IS NOT NULL
        DROP TABLE #stt_batch_billings2

      SELECT     DISTINCT
                 b.ideor,
                 cost_group_id,
                 ISNULL(tk1_val, '') AS tk1_val
      INTO       #stt_batch_billings2
      FROM       #stt_batch_billings b
      INNER JOIN Capspay.Cl_Client cl ON b.idclient = cl.client_id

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
				SELECT     ccd.eor_id,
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
                           cc_type.description AS cat_type_description INTO #t
                FROM       cte AS stt
                INNER JOIN Capspay.Cc_Cost_Group cc_group ON stt.cost_group_id = cc_group.cost_group_id
                                                             AND stt.eor_id = cc_group.eor_id
                INNER JOIN Capspay.Cc_Cost_Group_Detail cc_group_details ON cc_group_details.cost_group_id = cc_group.cost_group_id
                                                                            AND cc_group_details.is_deleted = 0
                                                                            AND cc_group.is_deleted = 0
                INNER JOIN Capspay.Cc_Cost_Code ccd ON ccd.cost_code_id = cc_group_details.cost_code_id
                                                       AND ccd.eor_id = cc_group.eor_id
                                                       AND ccd.is_deleted = 0
                                                       AND isnull((ccd.tk1_val), '') = stt.tk1_val
                                                       AND ccd.acct_type = cc_group.acct_type
                INNER JOIN Capspay.Cc_Cat_Type cc_type ON cc_type.cat_type_id = cc_group_details.cat_type_id
                                                          AND cc_type.eor_id = cc_group.eor_id
                                                          AND cc_type.is_deleted = 0
                WHERE      (isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = ''
                             OR @P_Eor_Id = cc_group.eor_id)
				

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
      LEFT JOIN #t cc ON cc.eor_id = e.eor_id
                                                                    AND cc.cost_group_id = ISNULL(cl.cost_group_id, proj.cost_group_id)
                                                                    AND isnull((cc.tk1_val), '') = isnull((e.tk1_val), '')
      LEFT JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = e.client_prod_job_num_id
                                                       AND cpjn.is_deleted = 0
      LEFT JOIN Capspay.Su_Tracking_Key_Set tk_set ON tk_set.tracking_key_set_id = ISNULL(proj.tracking_key_set_id, cl.tracking_key_set_id)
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
      LEFT JOIN   #t cc ON cc.eor_id = b.ideor
                                                                      AND cc.cost_group_id = ISNULL(cl.cost_group_id, proj.cost_group_id)
                                                                      AND isnull((cc.tk1_val), '') = isnull((b.tk1_val), '')
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = b.idclient_prod_job_num
                                                        AND cpjn.is_deleted = 0
      LEFT JOIN  Capspay.Su_Tracking_Key_Set tk_set ON tk_set.tracking_key_set_id = ISNULL(proj.tracking_key_set_id, cl.tracking_key_set_id)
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
             JOIN Capspay.Tc_Timecard_Gross tcg ON #stt_Fringes.idtimecard_header = tcg.timecard_header_id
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
      LEFT JOIN  #t cc ON cc.eor_id = f.ideor
                                                                      AND cc.cost_group_id = ISNULL(cl.cost_group_id, proj.cost_group_id)
                                                                      AND isnull((cc.tk1_val), '') = isnull((f.tk1_val), '')
      LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = f.idclient_prod_job_num
                                                        AND cpjn.is_deleted = 0
      LEFT JOIN  Capspay.Su_Tracking_Key_Set tk_set ON tk_set.tracking_key_set_id = ISNULL(proj.tracking_key_set_id, cl.tracking_key_set_id)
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
      LEFT JOIN #t cc ON cc.eor_id = b.ideor
                                                                    AND cc.cost_group_id = ISNULL(cl.cost_group_id, proj.cost_group_id)
                                                                    AND isnull((cc.tk1_val), '') = isnull((b.tk1_val), '')
      LEFT JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = b.idclient_prod_job_num
                                                       AND cpjn.is_deleted = 0
      LEFT JOIN Capspay.Su_Tracking_Key_Set tk_set ON tk_set.tracking_key_set_id = ISNULL(proj.tracking_key_set_id, cl.tracking_key_set_id)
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
              INNER JOIN Capspay.Fr_Fringe_Line frLine ON tcf.fr_fringe_line_id = frLine.fr_fringe_line_id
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
