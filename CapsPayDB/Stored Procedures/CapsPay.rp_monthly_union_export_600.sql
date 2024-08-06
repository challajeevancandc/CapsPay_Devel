SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[rp_monthly_union_export_600] @P_Office              TINYINT,
                                                         @P_Client_Id           VARCHAR(MAX),
                                                         @P_Project_Id          VARCHAR(MAX),
                                                         @P_Invoice_Group_From  BIGINT,
                                                         @P_Invoice_Group_To    BIGINT,
                                                         @P_Invoice_From        BIGINT,
                                                         @P_Invoice_To          BIGINT,
                                                         @P_Batch_From          BIGINT,
                                                         @P_Batch_To            BIGINT,
                                                         @P_Union_Local_Id_From VARCHAR(Max),
                                                         @P_Contract_Id_From    VARCHAR(Max),
                                                         @P_Work_State_From     VARCHAR(Max),
                                                         @P_Rate_Group_From     VARCHAR(Max),
                                                         @P_Invoice_Date_From   VARCHAR(50),
                                                         @P_Invoice_Date_To     VARCHAR(50),
                                                         @P_Check_Date_From     VARCHAR(50),
                                                         @P_Check_Date_To       VARCHAR(50),
                                                         @P_Work_Date_From      VARCHAR(50),
                                                         @P_Work_Date_To        VARCHAR(50),
                                                         @P_Sort_By             VARCHAR(50),
                                                         @P_Aggregate_By        VARCHAR(50),
                                                         @P_Show_Adjustment     SMALLINT,-- 0 - exclude, 1 - include (default), 2 - adjustments only
                                                         @P_Print_Params        BIT,
                                                         @P_Rpt_Fmt             VARCHAR(50),
                                                         @P_User_Id             INT,
                                                         @P_Eor_Id              TINYINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Param_String VARCHAR(8000)
      DECLARE @V_User_Name VARCHAR(200)
      DECLARE @V_Logo_Path VARCHAR(8000)
      DECLARE @V_Corp_Name VARCHAR(200)
      DECLARE @V_Report_Title VARCHAR(200)
      DECLARE @V_Empty_String VARCHAR(100)
      DECLARE @V_Field_Delimiter VARCHAR(8000)
      DECLARE @Sql NVARCHAR(Max)

      SET @V_Field_Delimiter = '|'

      DECLARE @V_Row_Num VARCHAR(8000)

      IF isnull(CONVERT(VARCHAR, @P_Eor_Id), '') = '57' -- running from CR, not Application (or DB verify)
        BEGIN
            SET @P_Eor_Id = '1'
            SET @P_Office = NULL
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Invoice_Group_From = NULL
            SET @P_Invoice_Group_To = NULL
            SET @P_Invoice_From = NULL
            SET @P_Invoice_To = NULL
            SET @P_Batch_From = '87420'
            SET @P_Batch_To = '87420'
            SET @P_Union_Local_Id_From = NULL
            SET @P_Contract_Id_From = NULL
            SET @P_Work_State_From = NULL
            SET @P_Rate_Group_From = NULL
            SET @P_Invoice_Date_From = NULL
            SET @P_Invoice_Date_To = NULL
            SET @P_Check_Date_From = NULL
            SET @P_Check_Date_To = NULL
            SET @P_Work_Date_From = NULL
            SET @P_Work_Date_To = NULL
            SET @P_Sort_By = 'SSN'
            SET @P_Show_Adjustment = 1
            SET @P_Aggregate_By = 'Invoice'
            SET @P_User_Id =(SELECT security_user_id
                             FROM   Capspay.Sys_Security_User
                             WHERE  user_id = 'manusd'
                                    AND is_deleted = 0)
        END

      --  -----------------------------------
      --  check for valid parameters/set defaults
      --  -----------------------------------
      IF @P_Sort_By IS NULL
        SET @P_Sort_By = 'SSN'

      IF @P_Aggregate_By IS NULL
        SET @P_Aggregate_By = 'Invoice'

      IF @P_Show_Adjustment IS NULL
        SET @P_Show_Adjustment = 0 -- include
      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @V_Param_String = ''

	   IF @P_Invoice_Group_To IS NULL SET @P_Invoice_Group_To=@P_Invoice_Group_From

	   IF @P_Invoice_To IS NULL SET @P_Invoice_To=@P_Invoice_From

	   IF @P_Batch_To IS NULL SET @P_Batch_To=@P_Batch_From

      IF @P_Office IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Office: ', @P_Office, ';    ')
        END

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Client: ', @P_Client_Id, ';    ')
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Project: ', @P_Project_Id, ';    ')
        END

      IF @P_Invoice_Group_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Invoice Group: ', @P_Invoice_Group_From)

            IF @P_Invoice_Group_To IS NOT NULL
               AND @P_Invoice_Group_To != @P_Invoice_Group_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', @P_Invoice_Group_To, ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Invoice: ', @P_Invoice_From)

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', @P_Invoice_To, ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Batch: ', @P_Batch_From)

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', @P_Batch_To, ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Union_Local_Id_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Union: ', @P_Union_Local_Id_From)
        END

      IF @P_Contract_Id_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Contract: ', @P_Contract_Id_From)
        END

      IF @P_Work_State_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Work State: ', @P_Work_State_From)
        END

      IF @P_Rate_Group_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Rate Group: ', @P_Rate_Group_From)
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Invoice Date: ', format(CAST(@P_Invoice_Date_From AS DATE), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', format(CAST(@P_Invoice_Date_To AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Check Date: ', format(CAST(@P_Check_Date_From AS DATE), 'MM/dd/yyyy'))

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', format(CAST(@P_Check_Date_To AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Work_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Work Date: ', format(CAST(@P_Work_Date_From AS DATE), 'MM/dd/yyyy'))

            IF @P_Work_Date_To IS NOT NULL
               AND @P_Work_Date_To != @P_Work_Date_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', format(CAST(@P_Work_Date_To AS DATE), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Sort_By IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Sort By: ', @P_Sort_By)
      ELSE
        SET @V_Param_String = concat(@V_Param_String, ';    ')

      IF @P_Aggregate_By IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      IF @P_Show_Adjustment IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Adjustments: ', (CASE @P_Show_Adjustment
                                                                          WHEN 0 THEN
                                                                            'Exclude'
                                                                          WHEN 1 THEN
                                                                            'Include'
                                                                          WHEN 2 THEN
                                                                            'Adjustments only'
                                                                        END), ';    ')

      --	---------------------------
      -- 	Temporary tables/globals
      --	---------------------------
      SET @V_User_Name = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  usr.security_user_id = @P_User_Id)
      SET @V_Logo_Path = (SELECT logo_path
                          FROM   Capspay.Aa_Eor
                          WHERE  eor_id = @P_Eor_Id
                                 AND is_deleted = 0)
      SET @V_Corp_Name = (SELECT corp_name
                          FROM   Capspay.Aa_Eor
                          WHERE  eor_id = @P_Eor_Id
                                 AND is_deleted = 0)
      SET @V_Report_Title = 'Monthly Union Report'
      SET @V_Empty_String = SPACE(20)

      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      --	tables created in called SP
      IF OBJECT_ID('tempdb..#generic_union_keys') IS NOT NULL
        DROP TABLE #generic_union_keys

      IF OBJECT_ID('tempdb..#generic_union_data') IS NOT NULL
        DROP TABLE #generic_union_data

      --	local tables
      IF OBJECT_ID('tempdb..#tmpAddr') IS NOT NULL
        DROP TABLE #tmpaddr

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tmpBatches') IS NOT NULL
        DROP TABLE #tmpbatches

      IF OBJECT_ID('tempdb..#t_fringe_billed') IS NOT NULL
        DROP TABLE #t_fringe_billed

      IF OBJECT_ID('tempdb..#t_fringe_data') IS NOT NULL
        DROP TABLE #t_fringe_data

      IF OBJECT_ID('tempdb..#t_fringe_billed_agg') IS NOT NULL
        DROP TABLE #t_fringe_billed_agg;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NOT NULL
        DROP TABLE #tmp_union_local_id;

      IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
        DROP TABLE #tmp_contract_id;

      IF OBJECT_ID('tempdb..#tmp_work_state_id') IS NOT NULL
        DROP TABLE #tmp_work_state_id;

      IF OBJECT_ID('tempdb..#tmp_rate_group_id') IS NOT NULL
        DROP TABLE #tmp_rate_group_id;

      IF OBJECT_ID('tempdb..#generic_keys') IS NOT NULL
        DROP TABLE #generic_keys;

      IF OBJECT_ID('tempdb..#texport') IS NOT NULL
        DROP TABLE #texport;

      IF OBJECT_ID('tempdb..#t_vacation_holiday_pay') IS NOT NULL
        DROP TABLE #t_vacation_holiday_pay;

      IF OBJECT_ID('tempdb..#t_hire_info') IS NOT NULL
        DROP TABLE #t_hire_info;

      IF OBJECT_ID('tempdb..#t_hire_dates') IS NOT NULL
        DROP TABLE #t_hire_dates;

      IF OBJECT_ID('tempdb..#t_earnings_detail') IS NOT NULL
        DROP TABLE #t_earnings_detail;

      IF OBJECT_ID('tempdb..#t_earnings_summary') IS NOT NULL
        DROP TABLE #t_earnings_summary;

      IF OBJECT_ID('tempdb..#t_hourly_pay') IS NOT NULL
        DROP TABLE #t_hourly_pay;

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
               + REPLACE(@P_Union_Local_Id_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_contract_id
        (
           contract_id INT
        )

      SET @Sql='INSERT INTO #tmp_contract_id Select '
               + REPLACE(@P_Contract_Id_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_work_state_id
        (
           work_state_id VARCHAR(20)
        )

      SET @Sql='INSERT INTO #tmp_work_state_id Select '
               + ''''
               + REPLACE(@P_Work_State_From, ',', ''' UNION ALL SELECT ''')
               + ''''

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_rate_group_id
        (
           rate_group_id CHAR(20)
        )

      SET @Sql='INSERT INTO #tmp_rate_group_id Select '
               + ''''
               + REPLACE(@P_Rate_Group_From, ',', ''' UNION ALL SELECT ''')
               + ''''

      EXEC sp_executesql
        @Sql

      ----------------------------------------------------------------------------------------------------
      --	
      --	create output table for Crystal
      --	
      CREATE TABLE #tresult
        (
           aggregate_by           VARCHAR(50),
           record_type            VARCHAR(20),
           idpay_sheet            BIGINT,
           is_negative            SMALLINT,
           invoice_number         VARCHAR(20),
           batch                  VARCHAR(1000),
           client_name            VARCHAR(200),
           project_name           VARCHAR(100),
           product_line           VARCHAR(50),
           job_number             VARCHAR(50),
           union_id               VARCHAR(50),
           union_name             VARCHAR(150),
           contract_type          VARCHAR(50),
           contract_name          VARCHAR(150),
           rate_group             VARCHAR(50),
           is_dga_vacation        SMALLINT,
           fringe_effective_date  DATETIME,
           benefit_grp_id         VARCHAR(20),
           benefit_group          VARCHAR(50),
           process_center_name    VARCHAR(50),
           payroll_end_date       DATE,
           pay_date               DATETIME,
           am_customer_num        VARCHAR(20),
           employee_number        VARCHAR(20),
           employee_name          VARCHAR(150),
           first_name             VARCHAR(50),
           last_name              VARCHAR(50),
           middle_initial         VARCHAR(50),
           ssn                    VARCHAR(11),
           address                VARCHAR(150),
           city                   VARCHAR(50),
           state                  VARCHAR(50),
           zip                    VARCHAR(10),
           corp_name              VARCHAR(150),
           fed_id                 VARCHAR(20),
           work_dates             VARCHAR(8000),
           work_start_date        DATE,
           work_end_date          DATE,
           work_days              DECIMAL(10, 2),
           occ_code               VARCHAR(50),
           occ_description        VARCHAR(150),
           fringe_sub_type        VARCHAR(70),
           fringe_type            VARCHAR(70),
           fringe_description     VARCHAR(70),
           fringe_rate            DECIMAL(16, 4),
           display_rate           DECIMAL(16, 4),
           display_rate_type      VARCHAR(50),
           fringe_amount          DECIMAL(16, 2),
           total_gross            DECIMAL(16, 2),
           scale_wages            DECIMAL(16, 2),
           emp_gross              DECIMAL(16, 2),
           emp_hours              DECIMAL(16, 2),
           emp_days               DECIMAL(16, 2),
           pension_gross          DECIMAL(16, 2),
           pension_hours          DECIMAL(16, 2),
           pension_days           DECIMAL(16, 2),
           union_dues             DECIMAL(16, 2),
           [401k]                 DECIMAL(16, 2),
           iap_amount             DECIMAL(16, 2),
           health_welfare_amount  DECIMAL(16, 2),
           pension_amount         DECIMAL(16, 2),
           annuity_amount         DECIMAL(16, 2),
           eor_corp_name          VARCHAR(150),
           report_title           VARCHAR(50),
           username               VARCHAR(50),
           parameters             VARCHAR(1500),
           idtimecard_header      BIGINT NULL,
           idscheduleoccupation   BIGINT NULL,
           hire_date              DATETIME NULL,
           resident_state         VARCHAR(10) DEFAULT(''),
           work_state             VARCHAR(10) DEFAULT(''),
           weekly_rate            DECIMAL(16, 2) DEFAULT(0.00),
           regular_hours          DECIMAL(16, 4) DEFAULT(0.00),
           overtime_hours         DECIMAL(16, 4) DEFAULT(0.00),
           doubletime_hours       DECIMAL(16, 4) DEFAULT(0.00),
           regular_wages          DECIMAL(16, 2) DEFAULT(0.00),
           overtime_wages         DECIMAL(16, 2) DEFAULT(0.00),
           doubletime_wages       DECIMAL(16, 2) DEFAULT(0.00),
           vacation_holiday_wages DECIMAL(16, 2) DEFAULT(0.00),
           travel_wages           DECIMAL(16, 2) DEFAULT(0.00),
           other_wages            DECIMAL(16, 2) DEFAULT(0.00),
           check_number           INT NULL,
           idinvoice_group        INT NULL,
           hourly_pay_rate        DECIMAL(16, 4) DEFAULT (0.00),
           idproject              BIGINT NULL
        )

      CREATE TABLE #texport
        (
           sort_id        INT IDENTITY,
           record_order   INT NOT NULL,
           detail_order   INT,
           data_record    VARCHAR(2000) DEFAULT '' NOT NULL,
           ssn            VARCHAR(11) NULL,
           union_name     VARCHAR(150),
           invoice_number VARCHAR(20)
        )

      IF @P_Eor_Id IS NULL -- Crystal Verify
        BEGIN
            SELECT aggregate_by,
                   record_type,
                   idpay_sheet,
                   invoice_number,
                   batch,
                   client_name,
                   project_name,
                   product_line,
                   job_number,
                   union_id,
                   union_name,
                   contract_type,
                   contract_name,
                   rate_group,
                   is_dga_vacation,
                   fringe_effective_date,
                   benefit_grp_id,
                   benefit_group,
                   process_center_name,
                   payroll_end_date,
                   pay_date,
                   am_customer_num,
                   employee_number,
                   employee_name,
                   first_name,
                   last_name,
                   middle_initial,
                   ssn,
                   address,
                   city,
                   state,
                   zip,
                   corp_name,
                   fed_id,
                   work_dates,
                   work_start_date,
                   work_end_date,
                   work_days,
                   occ_code,
                   occ_description,
                   fringe_sub_type,
                   fringe_type,
                   fringe_description,
                   fringe_rate,
                   display_rate,
                   display_rate_type,
                   fringe_amount,
                   total_gross,
                   scale_wages,
                   emp_gross,
                   emp_hours,
                   emp_days,
                   pension_gross,
                   pension_hours,
                   pension_days,
                   union_dues,
                   [401k],
                   iap_amount,
                   health_welfare_amount,
                   pension_amount,
                   annuity_amount,
                   eor_corp_name,
                   report_title,
                   username,
                   parameters
            FROM   #tresult

            RETURN
        END

      -- creation of temp tables
      CREATE TABLE #generic_union_keys
        (
           id                    INT IDENTITY PRIMARY KEY,
           aggregate_by          VARCHAR(50),
           idinvoice             BIGINT,
           ideor_employee        BIGINT,
           ssn                   VARCHAR(20),
           ideor_loan_out_corp   BIGINT,
           process_center_name   VARCHAR(45) NOT NULL,
           idpay_sheet           BIGINT NOT NULL DEFAULT '0',
           payee                 VARCHAR(200) DEFAULT NULL,
           idtimecard_header     BIGINT NOT NULL DEFAULT '0',
           idtimecard_day        BIGINT NOT NULL DEFAULT '0',
           is_fringeable_day     TINYINT NOT NULL DEFAULT '0',
           is_negative           TINYINT NOT NULL DEFAULT '0',
           fringe_effective_date DATE,
           idclient              BIGINT NOT NULL DEFAULT '0',
           idproject             BIGINT NOT NULL DEFAULT '0',
           idproject_employee    BIGINT NOT NULL DEFAULT '0',
           payroll_end_date      VARCHAR(10) DEFAULT NULL,
           idscheduleoccupation  BIGINT DEFAULT NULL,
           idcontract            BIGINT DEFAULT NULL,
           contract_type         VARCHAR(20) NOT NULL,
           contract_name         VARCHAR(128) NOT NULL,
           idunionlocal          BIGINT DEFAULT NULL,
           rate_group            VARCHAR(20) NOT NULL DEFAULT '',
           union_id              VARCHAR(20) NOT NULL DEFAULT '',
           union_name            VARCHAR(255) NOT NULL,
           parent_union          VARCHAR(20) NOT NULL DEFAULT '',
           non_union             TINYINT NOT NULL DEFAULT '0',
           occ_code              VARCHAR(20) NOT NULL DEFAULT '',
           occ_description       VARCHAR(255) NOT NULL DEFAULT '',
           scale_rate            DECIMAL(20, 6) NOT NULL DEFAULT '0.000000',
           work_start_date       DATE,
           work_end_date         DATE,
           is_date_range         TINYINT,
           work_dates            VARCHAR(4000),
           work_days             INT DEFAULT NULL,
           actual_work_hours     DECIMAL(18, 2),
           pay_units             DECIMAL(18, 2),
           is_dga_vacation       TINYINT,
           pension_days          INT DEFAULT NULL,
           pension_hours         DECIMAL(18, 2) DEFAULT NULL,
           pension_gross         DECIMAL(18, 2) DEFAULT NULL,
           total_gross           DECIMAL(18, 2) DEFAULT NULL,
           scale_gross           DECIMAL(18, 2) DEFAULT NULL
        );

      CREATE INDEX Ix_aggregate_by
        ON #generic_union_keys(aggregate_by);

      CREATE INDEX Ix_generic_union_keys_ssn
        ON #generic_union_keys(ssn);

      CREATE INDEX Ix_generic_union_keys_idinvoice
        ON #generic_union_keys(idinvoice);

      CREATE INDEX Ix_generic_union_keys_ideor_employee
        ON #generic_union_keys(ideor_employee);

      CREATE INDEX Ix_generic_union_keys_idtimecard_header
        ON #generic_union_keys(idtimecard_header);

      CREATE INDEX Ix_generic_union_keys_iidtimecard_day
        ON #generic_union_keys(idtimecard_day);

      CREATE INDEX Ix_generic_union_keys_idunionlocal
        ON #generic_union_keys(idunionlocal);

      CREATE INDEX Ix_generic_union_keys_idcontract
        ON #generic_union_keys(idcontract);

      CREATE INDEX Ix_igeneric_union_keys_dscheduleoccupation
        ON #generic_union_keys(idscheduleoccupation);

      CREATE INDEX Ix_generic_union_keys_idclient
        ON #generic_union_keys(idclient);

      CREATE INDEX Ix_generic_union_keys_occ_description
        ON #generic_union_keys(occ_description);

      CREATE TABLE #generic_union_data
        (
           idtable                BIGINT PRIMARY KEY IDENTITY(1, 1),
           idproject              BIGINT,
           aggregate_by           VARCHAR(50),
           idinvoice              BIGINT,
           ideor_employee         BIGINT,
           ssn                    VARCHAR(20),
           ideor_loan_out_corp    BIGINT,
           idpay_sheet            BIGINT,
           idtimecard_header      BIGINT,
           is_negative            BIGINT,
           idunionlocal           BIGINT,
           idcontract             BIGINT,
           idscheduleoccupation   BIGINT,
           is_dga_vacation        SMALLINT,
           fringe_effective_date  DATE,
           rownumber              SMALLINT,
           union_id               VARCHAR (50),
           union_name             VARCHAR (150),
           contract_type          VARCHAR(50),
           contract_name          VARCHAR(150),
           rate_group             VARCHAR(50),
           benefit_union_code     VARCHAR (50),
           parent_union           VARCHAR (50),
           non_union              SMALLINT,
           txtype                 VARCHAR(10),
           occ_code               VARCHAR(100),
           occ_description        VARCHAR(150),
           payroll_end_date       DATE,
           work_dates             VARCHAR(8000),
           work_start_date        DATE,
           work_end_date          DATE,
           work_days              DECIMAL(18, 2),
           actual_work_hours      DECIMAL(18, 2),
           pay_units              DECIMAL(18, 2),
           emp_days               DECIMAL(18, 2),
           emp_hours              DECIMAL(18, 2),
           emp_gross              DECIMAL(18, 2),
           pension_days           DECIMAL(18, 2),
           pension_hours          DECIMAL(18, 2),
           pension_gross          DECIMAL(18, 2),
           total_gross            DECIMAL(18, 2),
           scale_gross            DECIMAL(18, 2),
           pay_rate               DECIMAL(20, 6),
           scale_rate             DECIMAL(20, 6),
           fringe_type            VARCHAR(50),
           fringe_sub_type        VARCHAR(50),
           fringe_description     VARCHAR(150),
           is_holiday             SMALLINT,
           is_vacation            SMALLINT,
           is_pension             SMALLINT,
           is_welfare             SMALLINT,
           is_annuity             SMALLINT,
           is_iap                 SMALLINT,
           is_401k                SMALLINT,
           is_dues                SMALLINT,
           benefit_group          VARCHAR(50),
           benefit_grp_id         VARCHAR(20),
           fringe_rate            DECIMAL(16, 4),
           display_rate           DECIMAL(16, 4),
           display_rate_type      VARCHAR(50),
           calc_by                VARCHAR(50),
           multiplier_code        VARCHAR(50),
           fringe_multiplier_desc VARCHAR(150),
           fringe_quantity        DECIMAL(18, 2),
           fringe_amount          DECIMAL(18, 2),
        )

      CREATE INDEX Ix_generic_union_data_aggregate_by
        ON #generic_union_data(aggregate_by)

      CREATE INDEX Ix_generic_union_data_ssn
        ON #generic_union_data(ssn)

      CREATE INDEX Ix_generic_union_data_idpay_sheet
        ON #generic_union_data(idpay_sheet)

      CREATE INDEX Ix_generic_union_data_idtimecard_header
        ON #generic_union_data(idtimecard_header)

      CREATE INDEX Ix_generic_union_data_idunionlocal
        ON #generic_union_data(idunionlocal)

      CREATE INDEX Ix_generic_union_data_idcontract
        ON #generic_union_data(idcontract)

      CREATE INDEX Ix_generic_union_data_idscheduleoccupation
        ON #generic_union_data(idscheduleoccupation)

      CREATE INDEX Ix_generic_union_data_occ_description
        ON #generic_union_data(occ_description)

      CREATE TABLE #generic_keys
        (
           aggregate_by         VARCHAR(50),
           idinvoice            BIGINT,
           ideor_employee       BIGINT,
           ssn                  VARCHAR(20),
           ideor_loan_out_corp  BIGINT,
           idpay_sheet          BIGINT NOT NULL DEFAULT '0',
           idclient             BIGINT NOT NULL DEFAULT '0',
           idtimecard_header    BIGINT NOT NULL DEFAULT '0',
           idtimecard_day       BIGINT NOT NULL DEFAULT '0',
           is_date_range        TINYINT,
           payroll_end_date     VARCHAR(10) DEFAULT NULL,
           idunionlocal         BIGINT DEFAULT NULL,
           idcontract           BIGINT DEFAULT NULL,
           idscheduleoccupation BIGINT DEFAULT NULL
        );

      CREATE INDEX Ix_generic_keys_aggregate_by
        ON #generic_keys(aggregate_by);

      CREATE INDEX Ix_generic_keys_ssn
        ON #generic_keys(ssn);

      CREATE INDEX Ix_generic_keys_idinvoice
        ON #generic_keys(idinvoice);

      CREATE INDEX Ix_generic_keys_ideor_employee
        ON #generic_keys(ideor_employee);

      CREATE INDEX Ix_generic_keys_idtimecard_header
        ON #generic_keys(idtimecard_header);

      CREATE INDEX Ix_generic_keys_idclient
        ON #generic_keys(idclient);

      --	call to get generic_union_data
      EXECUTE Capspay.rp_generic_union
        @P_Office,
        @P_Client_Id,
        @P_Project_Id,
        @P_Invoice_Group_From,
        @P_Invoice_Group_To,
        @P_Invoice_From,
        @P_Invoice_To,
        @P_Batch_From,
        @P_Batch_To,
        @P_Union_Local_Id_From,
        @P_Union_Local_Id_From,
        @P_Contract_Id_From,
        @P_Contract_Id_From,
        @P_Work_State_From,
        @P_Work_State_From,
        @P_Rate_Group_From,
        @P_Rate_Group_From,
        @P_Invoice_Date_From,
        @P_Invoice_Date_To,
        @P_Check_Date_From,
        @P_Check_Date_To,
        @P_Work_Date_From,
        @P_Work_Date_To,
        @P_Sort_By,
        @P_Aggregate_By,
        @P_Show_Adjustment,
        @P_Print_Params,
        @P_Eor_Id,
        @P_User_Id

      --
      --	--------------------------
      --	process final resultset
      --	--------------------------
      --
      --	most recent permanent address
      --
      CREATE TABLE #tmpaddr
        (
           ideor_employee     BIGINT,
           max_effective_date DATETIME
        )

      --
      --	aggregated batches
      --
      SELECT     DISTINCT
                 tmpWork.aggregate_by,
                 office.process_center_name,
                 inv.invoice_num,
                 ig.pay_date,
                 STUFF((SELECT DISTINCT
                               concat(',', ipb.batch_id)
                        FROM   Capspay.Pa_Batch ipb
                        WHERE  inv.invoice_id = ipb.invoice_id
                               AND ipb.is_deleted = 0
                        FOR Xml Path('')), 1, 1, '') AS batch
      INTO       #tmpbatches
      FROM       #generic_union_data tmpWork
      INNER JOIN Capspay.Pr_Invoice inv ON tmpWork.idinvoice = inv.invoice_id
                                           AND inv.is_deleted = 0
                                           AND @P_Aggregate_By = 'Invoice'
      INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      LEFT JOIN  Capspay.Ax_Office office ON ig.office_id = office.office_id

      --
      --	employee detail (invoice,union,contract,fringe_included_pay,fringe,employee ("01-empdtl")
      --
      INSERT #tresult
             (aggregate_by,
              record_type,
              idpay_sheet,
              is_negative,
              invoice_number,
              batch,
              client_name,
              project_name,
              product_line,
              job_number,
              union_id,
              union_name,
              contract_type,
              contract_name,
              rate_group,
              is_dga_vacation,
              fringe_effective_date,
              benefit_grp_id,
              benefit_group,
              process_center_name,
              payroll_end_date,
              pay_date,
              am_customer_num,
              employee_number,
              employee_name,
              first_name,
              last_name,
              middle_initial,
              ssn,
              address,
              city,
              state,
              zip,
              corp_name,
              fed_id,
              work_dates,
              work_start_date,
              work_end_date,
              work_days,
              occ_code,
              occ_description,
              fringe_sub_type,
              fringe_type,
              fringe_description,
              fringe_rate,
              display_rate,
              display_rate_type,
              fringe_amount,
              total_gross,
              scale_wages,
              emp_gross,
              emp_hours,
              emp_days,
              pension_gross,
              pension_hours,
              pension_days,
              union_dues,
              [401k],
              iap_amount,
              health_welfare_amount,
              pension_amount,
              annuity_amount,
              eor_corp_name,
              report_title,
              username,
              parameters,
              idtimecard_header,
              idscheduleoccupation,
              idproject)
      SELECT     tmpWork.aggregate_by AS aggregate_by,
                 '01-empdtl' AS record_type,
                 tmpWork.idpay_sheet AS idPay_sheet,
                 tmpWork.is_negative,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     #tmpbatches.invoice_num
                   ELSE
                     ''
                 END AS invoice_number,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     #tmpbatches.batch
                   ELSE
                     ''
                 END AS batch,
                 cl.client_name AS client_name,
                 proj.proj_name AS proj_name,
                 MAX(cont_type.contract_type) AS product_line,
                 MAX(proj.job_number) AS job_number,
                 tmpWork.union_id,
                 MAX(tmpWork.union_name) AS union_name,
                 tmpWork.contract_type AS contract_type,
                 tmpWork.contract_name AS contract_name,
                 MAX(tmpWork.rate_group) AS rate_group,
                 tmpWork.is_dga_vacation,
                 tmpWork.fringe_effective_date,
                 MAX(tmpWork.benefit_grp_id) AS benefit_grp_id,
                 MAX(tmpWork.benefit_group) AS benefit_group,
                 #tmpbatches.process_center_name AS Process_Center_Name,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     tmpWork.payroll_end_date
                   ELSE
                     NULL
                 END AS payroll_end_date,
                 CASE
                   WHEN @P_Aggregate_By = 'Invoice' THEN
                     #tmpbatches.pay_date
                   ELSE
                     NULL
                 END AS pay_date,
                 cl.am_customer_num,
                 NULL AS am_employee_num,
                 concat(emp_m.last_name, ', ', emp_m.first_name, ' ', emp_m.middle_initial) AS employee_name,
                 emp_m.first_name AS first_name,
                 emp_m.last_name AS last_name,
                 emp_m.middle_initial AS middle_initial,
                 CASE
                   WHEN LEN(tmpWork.ssn) > 8 THEN
                     STUFF((STUFF(tmpWork.ssn, 4, 0, '-')), 7, 0, '-')
                   ELSE
                     tmpWork.ssn
                 END AS ssn,
                 concat(isnull(eor_emp_addr.addr_line_1, NULL), ' ', isnull(eor_emp_addr.addr_line_2, '')) AS address,
                 eor_emp_addr.city AS city,
                 eor_emp_addr.state AS state,
                 eor_emp_addr.zip AS zip,
                 loan_out.corp_name AS corp_name,
                 loan_out.fed_id AS fed_id,
                 tmpWork.work_dates AS work_dates,
                 tmpWork.work_start_date AS work_start_date,
                 tmpWork.work_end_date AS work_end_date,
                 tmpWork.work_days AS work_days,
                 tmpWork.occ_code AS occ_code,
                 tmpWork.occ_description AS occ_description,
                 MAX(tmpWork.fringe_sub_type) AS fringe_sub_type,
                 MAX(tmpWork.fringe_type) AS fringe_type,-- '401K' or 'UNION DUES' or ...
                 MAX(tmpWork.fringe_description) AS fringe_description,
                 MAX(tmpWork.fringe_rate) AS fringe_rate,
                 MAX(tmpWork.display_rate) AS display_rate,
                 MAX(tmpWork.display_rate_type) AS display_rate_type,
                 SUM(isnull(tmpWork.fringe_amount, 0)) AS fringe_amount,
                 SUM(CASE
                       WHEN tmpWork.rownumber = 1 THEN
                         isnull(tmpWork.total_gross, 0)
                       ELSE
                         0
                     END) AS total_gross,
                 SUM(CASE
                       WHEN tmpWork.rownumber = 1 THEN
                         isnull(tmpWork.scale_rate, 0) * isnull(tmpWork.pension_hours, 0)
                       ELSE
                         0
                     END) AS scale_wages,
                 SUM(CASE
                       WHEN tmpWork.rownumber = 1 THEN
                         isnull(tmpWork.emp_gross, 0)
                       ELSE
                         0
                     END) AS emp_gross,
                 SUM(CASE
                       WHEN tmpWork.rownumber = 1 THEN
                         isnull(tmpWork.emp_hours, 0)
                       ELSE
                         0
                     END) AS emp_hours,
                 SUM(CASE
                       WHEN tmpWork.rownumber = 1 THEN
                         isnull(tmpWork.emp_days, 0)
                       ELSE
                         0
                     END) AS emp_days,
                 SUM(CASE
                       WHEN tmpWork.rownumber = 1 THEN
                         isnull(tmpWork.pension_gross, 0)
                       ELSE
                         0
                     END) AS pension_gross,
                 SUM(CASE
                       WHEN tmpWork.rownumber = 1 THEN
                         isnull(tmpWork.pension_hours, 0)
                       ELSE
                         0
                     END) AS pension_hours,
                 SUM(CASE
                       WHEN tmpWork.rownumber = 1 THEN
                         isnull(tmpWork.pension_days, 0)
                       ELSE
                         0
                     END) AS pension_days,
                 SUM(CASE
                       WHEN tmpWork.is_dues = 1 THEN
                         isnull(tmpWork.fringe_amount, 0)
                       ELSE
                         0
                     END) AS union_dues,
                 SUM(CASE
                       WHEN tmpWork.is_401k = 1 THEN
                         isnull(tmpWork.fringe_amount, 0)
                       ELSE
                         0
                     END) AS [401k],
                 SUM(CASE
                       WHEN tmpWork.fringe_sub_type LIKE '%IAP%' THEN
                         isnull(tmpWork.fringe_amount, 0)
                       ELSE
                         0
                     END) AS iap_amount,
                 SUM(CASE
                       WHEN tmpWork.is_welfare <> 0 THEN
                         isnull(tmpWork.fringe_amount, 0)
                       ELSE
                         0
                     END) AS health_welfare_amount,
                 SUM(CASE
                       WHEN tmpWork.is_pension <> 0 THEN
                         isnull(tmpWork.fringe_amount, 0)
                       ELSE
                         0
                     END) AS pension_amount,
                 SUM(CASE
                       WHEN tmpWork.is_annuity <> 0 THEN
                         isnull(tmpWork.fringe_amount, 0)
                       ELSE
                         0
                     END) AS annuity_amount,
                 @V_Corp_Name AS eor_name,
                 @V_Report_Title AS report_title,
                 @V_User_Name AS username,
                 CASE
                   WHEN @P_Print_Params = 1 THEN
                     @V_Param_String
                   ELSE
                     ''
                 END AS paramStr,
                 tmpWork.idtimecard_header,
                 tmpWork.idscheduleoccupation,
                 proj.project_id
      FROM       #generic_union_data tmpWork
      INNER JOIN Capspay.Cl_Project proj ON tmpWork.idproject = proj.project_id
      INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
      LEFT JOIN  #tmpbatches ON tmpWork.aggregate_by = #tmpbatches.aggregate_by
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON tmpWork.ideor_employee = eor_emp.eor_employee_id
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = eor_emp.eor_employee_master_id
                                                         AND emp_m.is_deleted = 0
      LEFT JOIN  #tmpaddr ON tmpWork.ideor_employee = #tmpaddr.ideor_employee
      LEFT JOIN  Capspay.Eo_Eor_Employee_Address eor_emp_addr ON #tmpaddr.ideor_employee = eor_emp_addr.eor_employee_id
                                                                 AND #tmpaddr.max_effective_date = eor_emp_addr.effective_date
                                                                 AND eor_emp_addr.is_deleted = 0
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON tmpWork.ideor_loan_out_corp = loan_out.eor_loan_out_corp_id
      LEFT JOIN  Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = proj.contract_type_id
                                                       AND cont_type.is_deleted = 0
      GROUP      BY
        tmpWork.aggregate_by,
        tmpWork.idpay_sheet,
        tmpWork.is_negative,
        CASE
          WHEN @P_Aggregate_By = 'Invoice' THEN
            #tmpbatches.invoice_num
          ELSE
            ''
        END,
        CASE
          WHEN @P_Aggregate_By = 'Invoice' THEN
            #tmpbatches.batch
          ELSE
            ''
        END,
        cl.client_name,
        proj.proj_name,
        --cont_type.contract_type,
        --proj.job_number,
        tmpWork.union_id,
        --tmpWork.union_name,
        tmpWork.contract_type,
        tmpWork.contract_name,
        --tmpWork.rate_group,
        tmpWork.is_dga_vacation,
        tmpWork.fringe_effective_date,
        --tmpWork.benefit_grp_id,
        --tmpWork.benefit_group,
        #tmpbatches.process_center_name,
        CASE
          WHEN @P_Aggregate_By = 'Invoice' THEN
            tmpWork.payroll_end_date
          ELSE
            NULL
        END,
        CASE
          WHEN @P_Aggregate_By = 'Invoice' THEN
            #tmpbatches.pay_date
          ELSE
            NULL
        END,
        cl.am_customer_num,
        concat(emp_m.last_name, ', ', emp_m.first_name, ' ', emp_m.middle_initial),
        emp_m.first_name,
        emp_m.last_name,
        emp_m.middle_initial,
        CASE
          WHEN LEN(tmpWork.ssn) > 8 THEN
            STUFF((STUFF(tmpWork.ssn, 4, 0, '-')), 7, 0, '-')
          ELSE
            tmpWork.ssn
        END,
        concat(isnull(eor_emp_addr.addr_line_1, NULL), ' ', isnull(eor_emp_addr.addr_line_2, '')),
        eor_emp_addr.city,
        eor_emp_addr.state,
        eor_emp_addr.zip,
        loan_out.corp_name,
        loan_out.fed_id,
        tmpWork.work_dates,
        tmpWork.work_start_date,
        tmpWork.work_end_date,
        tmpWork.work_days,
        tmpWork.occ_code,
        tmpWork.occ_description,
        --tmpWork.fringe_sub_type,
        --tmpWork.fringe_type,
        --tmpWork.fringe_description,
        --tmpWork.fringe_rate,
        --tmpWork.display_rate,
        --tmpWork.display_rate_type,
        tmpWork.idtimecard_header,
        tmpWork.idscheduleoccupation,
        proj.project_id

      SELECT idscheduleoccupation,
             idtimecard_header,
             SUM(vacation_pay) AS vacation_pay,
             SUM(holiday_pay) AS holiday_pay
      INTO   #t_vacation_holiday_pay
      FROM   (SELECT T.idscheduleoccupation,
                     T.idtimecard_header,
                     isnull(CASE
                              WHEN isnull(Tcg.is_vacationable, 0) = 1 THEN
                                Tcg.g_gross
                              ELSE
                                0
                            END, 0) AS Vacation_pay,
                     isnull(CASE
                              WHEN isnull(Tcg.is_holidayable, 0) = 1 THEN
                                Tcg.g_gross
                              ELSE
                                0
                            END, 0) AS Holiday_pay
              FROM   (SELECT DISTINCT
                             idtimecard_header,
                             idscheduleoccupation,
                             idtimecard_day
                      FROM   #generic_keys) t
              JOIN   Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_day_id = isnull(T.idtimecard_day, Tcd.timecard_day_id)
                                                    AND Tcd.is_deleted = 0
              JOIN   CapsPay.vw_tc_timecard_gross tcg ON T.idtimecard_header = Tcg.timecard_header_id
                                                      AND Tcg.timecard_day_id = Tcd.timecard_day_id
                                                      AND T.idscheduleoccupation = isnull(Tcg.schedule_occupation_id, Tcd.schedule_occupation_id)
                                                      AND Tcg.is_deleted = 0
                                                      AND Tcg.is_pensionable = 1
              JOIN   Capspay.Pr_Pay_Type pt ON Tcg.pay_type_id = Pt.pay_type_id
                                               AND Pt.is_fringeable = 1
                                               AND Pt.is_deleted = 0
              UNION ALL
              SELECT T.idscheduleoccupation,
                     T.idtimecard_header,
                     isnull(CASE
                              WHEN isnull(Tcg.is_vacationable, 0) = 1 THEN
                                Tcg.g_gross
                              ELSE
                                0
                            END, 0) AS Vacation_pay,
                     isnull(CASE
                              WHEN isnull(Tcg.is_holidayable, 0) = 1 THEN
                                Tcg.g_gross
                              ELSE
                                0
                            END, 0) AS Holiday_pay
              FROM   (SELECT DISTINCT
                             idtimecard_header,
                             idscheduleoccupation
                      FROM   #generic_keys) t
              JOIN   CapsPay.vw_tc_timecard_gross tcg ON T.idtimecard_header = Tcg.timecard_header_id
                                                      AND T.idscheduleoccupation = Tcg.schedule_occupation_id
                                                      AND Tcg.is_deleted = 0
                                                      AND Tcg.is_pensionable = 1
              JOIN   Capspay.Pr_Pay_Type pt ON Tcg.pay_type_id = Pt.pay_type_id
                                               AND Pt.is_fringeable = 1
                                               AND Pt.is_deleted = 0
              WHERE  Tcg.timecard_day_id IS NULL
              UNION ALL
              SELECT T.idscheduleoccupation,
                     T.idtimecard_header,
                     isnull(CASE
                              WHEN isnull(Tcg.is_vacation, 0) = 1 THEN
                                Tcg.expense_amount
                              ELSE
                                0
                            END, 0) AS Vacation_pay,
                     isnull(CASE
                              WHEN isnull(Tcg.is_holiday, 0) = 1 THEN
                                Tcg.expense_amount
                              ELSE
                                0
                            END, 0) AS Holiday_pay
              FROM   (SELECT DISTINCT
                             idtimecard_header,
                             idscheduleoccupation
                      FROM   #generic_keys) T
              JOIN   CapsPay.vw_tc_expense Tcg ON T.idtimecard_header = Tcg.timecard_header_id
                                               AND T.idscheduleoccupation = Tcg.schedule_occupation_id
                                               AND Tcg.is_deleted = 0
                                               AND Tcg.is_fringeable = 1
              JOIN   Capspay.Pr_Pay_Type Pt ON Tcg.pay_type_id = Pt.pay_type_id
                                               AND Pt.is_fringeable = 1
                                               AND Pt.is_deleted = 0
              UNION ALL
              SELECT t.idscheduleoccupation,
                     t.idtimecard_header,
                     isnull(CASE
                              WHEN isnull(tcg.is_vacation, 0) = 1 THEN
                                tcg.other_pay_total_gross
                              ELSE
                                0
                            END, 0) AS vacation_pay,
                     isnull(CASE
                              WHEN isnull(tcg.is_holiday, 0) = 1 THEN
                                tcg.other_pay_total_gross
                              ELSE
                                0
                            END, 0) AS holiday_pay
              FROM   (SELECT DISTINCT
                             idtimecard_header,
                             idscheduleoccupation
                      FROM   #generic_keys) t
              JOIN   CapsPay.vw_Tc_Other_Pay tcg ON t.idtimecard_header = tcg.timecard_header_id
                                                 AND t.idscheduleoccupation = tcg.schedule_occupation_id
                                                 AND tcg.is_deleted = 0
                                                 AND tcg.is_fringeable = 1
              JOIN   Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
                                               AND pt.is_fringeable = 1
                                               AND pt.is_deleted = 0) AS a
      GROUP  BY
        idscheduleoccupation,
        idtimecard_header;

      SELECT t_work.*,
             ps.invoice_group_id,
             ps.check_number,
             ps.pay_date,
             a.addr_line_1,
             a.addr_line_2,
             a.city,
             a.state,
             a.zip,
             a.country,
             a.phone
      INTO   #t_hire_info
      FROM   (SELECT MIN(t.idpay_sheet) AS idpay_sheet,
                     t.idscheduleoccupation,
                     t.idtimecard_header,
                     MIN(pcg.work_start_date) AS hire_date,
                     MIN(pcg.work_state) AS work_state,
                     MIN(pcg.hourly_scale_rate) AS hourly_pay_rate
              FROM   #generic_keys t
              JOIN   CapsPay.tc_timecard_gross pcg ON t.idtimecard_header = pcg.timecard_header_id
                                                      AND t.idscheduleoccupation = pcg.schedule_occupation_id
                                                      AND pcg.is_deleted = 0
              GROUP  BY
               t.idscheduleoccupation,
               t.idtimecard_header) t_work
      JOIN   Capspay.Ps_Pay_Sheet ps ON t_work.idpay_sheet = ps.pay_sheet_id
      JOIN   Capspay.Eo_Eor_Employee_Address a ON a.eor_employee_address_id = COALESCE(ps.eor_employee_address_res_id, ps.eor_employee_address_mail_id);

      SELECT ps.eor_employee_id,
             ps.ssn,
             proj.project_id,
             MIN(pcg.work_start_date) AS hire_date
      INTO   #t_hire_dates
      FROM   CapsPay.tc_timecard_gross pcg
      JOIN   Capspay.Tc_Timecard_Header tch ON pcg.timecard_header_id = tch.timecard_header_id
                                               AND tch.is_deleted = 0
                                               AND pcg.is_deleted = 0
      JOIN   Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                        AND ps.is_deleted = 0
      JOIN   Capspay.Pr_Invoice inv ON inv.invoice_group_id = ps.invoice_group_id
                                       AND inv.is_deleted = 0
      JOIN   Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                    AND pb.is_deleted = 0
      JOIN   Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                        AND proj.is_deleted = 0
      JOIN   Capspay.Cl_Client cl ON proj.client_id = cl.client_id
      JOIN   #generic_union_keys k ON ps.eor_employee_id = k.ideor_employee
                                      AND cl.client_id = k.idclient
                                      AND proj.project_id = k.idproject
      GROUP  BY
        ps.eor_employee_id,
        proj.project_id,
        ps.ssn

      SELECT t.idpay_sheet,
             t.idscheduleoccupation,
             t.idtimecard_header,
             t.idtimecard_day,
             f.fr_fringe_line_id,
             f.multiplier_code,
             f.fringe_rate,
             f.fringe_quantity,
             f.fringe_amount
      INTO   #t_fringe_billed
      FROM   #generic_keys t
      JOIN   Capspay.Tc_Fringe f ON t.idtimecard_header = f.timecard_header_id
                                    AND t.idscheduleoccupation = f.schedule_occupation_id
                                    AND f.is_deleted = 0;

      SELECT idpay_sheet,
             idscheduleoccupation,
             idtimecard_header,
             --			idTimecard_day,
             fr_fringe_line_id AS idfr_fringe_line,
             multiplier_code,
             fringe_rate,
             SUM(fringe_quantity) fringe_quantity,
             SUM(fringe_amount) fringe_amount
      INTO   #t_fringe_billed_agg
      FROM   #t_fringe_billed
      GROUP  BY
        idpay_sheet,
        idscheduleoccupation,
        idtimecard_header,
        --			idTimecard_day,
        fr_fringe_line_id,
        multiplier_code,
        fringe_rate;

      SELECT DISTINCT
             b.fr_fringe_line_id AS idfr_fringe_line,
             b.multiplier_code,
             fr.fringe_code,
             ft.fringe_type,
             ft.fringe_sub_type,
             (CASE
                WHEN b.multiplier_code IN('HG', 'HWG') THEN
                  'Per Unit'
                WHEN b.multiplier_code IN('DAY', 'WEEK') THEN
                  'Per Day'
                WHEN b.multiplier_code IN('GROSS', 'GROSSPEN', 'GGROSS', 'WGGROSS',
                                          'NGHG', 'NGHWG', 'SHG', 'SCHG',
                                          'SCHWG', 'STNGHG', 'STNGHWG', 'STSCHG',
                                          'STSCHWG', '1XSC', '1XNGHWG') THEN
                  'Percent'
                ELSE
                  'Amount'
              END) AS rate_type
      INTO   #t_fringe_data
      FROM   #t_fringe_billed b
      JOIN   Capspay.Fr_Fringe_Line frl ON b.fr_fringe_line_id = frl.fr_fringe_line_id
                                           AND frl.is_deleted = 0 AND frl.Is_Info_Only=0
      JOIN   Capspay.Fr_Fringe_Rule fr ON frl.fr_fringe_rule_id = fr.fr_fringe_rule_id
      JOIN   Capspay.Fr_Fringe_Type ft ON ft.fr_fringe_type_id = frl.fr_fringe_type_id
                                          AND ft.is_deleted = 0;

      SELECT *
      INTO   #t_earnings_detail
      FROM   (SELECT t.idpay_sheet,
                     t.idscheduleoccupation,
                     t.idtimecard_header,
                     tcg.pay_type_id,
                     pt.description AS pay_description,
                     COALESCE(tcg.pay_type, pay_type_code) AS pay_type,
                     CASE
                       WHEN isnull(tcg.hourly_scale_rate, 0) = 0 THEN
                         tcg.hourly_pay_rate
                       ELSE
                         tcg.hourly_scale_rate
                     END AS hourly_pay_rate,
                     tcg.scale,
                     pt.is_regular_pay,
                     pt.is_overtime_pay,
                     tcg.is_pensionable,
                     CASE
                       WHEN pt.is_regular_pay = 1
                            AND isnull(tcg.scale, 0) >= 1.000
                            AND isnull(tcg.scale, 0) < 1.50 THEN
                         isnull(CASE
                                  WHEN isnull(tcg.g_pension_hours, 0) > isnull(actual_work_hours, 0) THEN
                                    isnull(tcg.g_pension_hours, 0)
                                  ELSE
                                    isnull(actual_work_hours, 0)
                                END, 0)
                       ELSE
                         0
                     END AS regular_hours,
                     CASE
                       WHEN pt.is_regular_pay = 1
                            AND isnull(tcg.scale, 0) >= 1.000
                            AND isnull(tcg.scale, 0) < 1.50 THEN
                         tcg.g_gross
                       ELSE
                         0
                     END AS regular_pay,
                     CASE
                       WHEN pt.is_overtime_pay = 1
                            AND isnull(tcg.scale, 0) >= 1.500
                            AND isnull(tcg.scale, 0) < 2.0 THEN
                         isnull(CASE
                                  WHEN isnull(tcg.g_pension_hours, 0) > isnull(actual_work_hours, 0) THEN
                                    isnull(tcg.g_pension_hours, 0)
                                  ELSE
                                    isnull(actual_work_hours, 0)
                                END, 0)
                       ELSE
                         0
                     END AS overtime_hours,
                     CASE
                       WHEN pt.is_overtime_pay = 1
                            AND isnull(tcg.scale, 0) >= 1.500
                            AND isnull(tcg.scale, 0) < 2.0 THEN
                         tcg.g_gross
                       ELSE
                         0
                     END AS overtime_pay,
                     CASE
                       WHEN pt.is_overtime_pay = 1
                            AND isnull(tcg.scale, 0) >= 2.00 THEN
                         isnull(CASE
                                  WHEN isnull(tcg.g_pension_hours, 0) > isnull(actual_work_hours, 0) THEN
                                    isnull(tcg.g_pension_hours, 0)
                                  ELSE
                                    isnull(actual_work_hours, 0)
                                END, 0)
                       ELSE
                         0
                     END AS doubletime_hours,
                     CASE
                       WHEN pt.is_overtime_pay = 1
                            AND isnull(tcg.scale, 0) >= 2.00 THEN
                         tcg.g_gross
                       ELSE
                         0
                     END AS doubletime_pay,
                     CASE
                       WHEN isnull(tcg.is_vacationable, 0) = 1 THEN
                         tcg.g_gross
                       ELSE
                         0
                     END AS vacation_pay,
                     CASE
                       WHEN isnull(tcg.is_holidayable, 0) = 1 THEN
                         tcg.g_gross
                       ELSE
                         0
                     END AS holiday_pay,
                     CASE
                       WHEN isnull(tcg.is_holidayable, 0) = 0
                            AND isnull(tcg.is_vacationable, 0) = 0
                            AND pt.is_regular_pay = 0
                            AND pt.is_overtime_pay = 0
                            AND pt.description NOT LIKE '%MILE%' THEN
                         tcg.g_gross
                       ELSE
                         0
                     END AS other_pay,
                     CASE
                       WHEN isnull(tcg.is_holidayable, 0) = 0
                            AND isnull(tcg.is_vacationable, 0) = 0
                            AND pt.is_regular_pay = 0
                            AND pt.is_overtime_pay = 0
                            AND pt.description LIKE '%MILE%' THEN
                         tcg.g_gross
                       ELSE
                         0
                     END AS travel_pay
              FROM   #generic_keys t
              JOIN   Capspay.Tc_Timecard_Day tcd ON isnull(t.idtimecard_day, tcd.timecard_day_id) = tcd.timecard_day_id
                                                    AND tcd.is_deleted = 0
              JOIN   CapsPay.vw_tc_timecard_gross tcg ON t.idtimecard_header = tcg.timecard_header_id
                                                      AND t.idscheduleoccupation = isnull(tcg.schedule_occupation_id, tcd.schedule_occupation_id)
                                                      AND tcg.is_deleted = 0
                                                      AND tcg.is_pensionable = 1
              JOIN   Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
                                               AND pt.is_fringeable = 1
                                               AND pt.is_deleted = 0
              UNION ALL
              SELECT t.idpay_sheet,
                     t.idscheduleoccupation,
                     t.idtimecard_header,
                     tcg.pay_type_id,
                     pt.description AS pay_description,
                     COALESCE(tcg.pay_type, pay_type_code) AS pay_type,
                     CASE
                       WHEN isnull(tcg.hourly_scale_rate, 0) = 0 THEN
                         tcg.hourly_pay_rate
                       ELSE
                         tcg.hourly_scale_rate
                     END AS hourly_pay_rate,
                     tcg.scale,
                     pt.is_regular_pay,
                     pt.is_overtime_pay,
                     tcg.is_pensionable,
                     CASE
                       WHEN pt.is_regular_pay = 1
                            AND isnull(tcg.scale, 0) >= 1.000
                            AND isnull(tcg.scale, 0) < 1.50 THEN
                         isnull(CASE
                                  WHEN isnull(tcg.g_pension_hours, 0) > isnull(actual_work_hours, 0) THEN
                                    isnull(tcg.g_pension_hours, 0)
                                  ELSE
                                    isnull(actual_work_hours, 0)
                                END, 0)
                       ELSE
                         0
                     END AS regular_hours,
                     CASE
                       WHEN pt.is_regular_pay = 1
                            AND isnull(tcg.scale, 0) >= 1.000
                            AND isnull(tcg.scale, 0) < 1.50 THEN
                         tcg.g_gross
                       ELSE
                         0
                     END AS regular_pay,
                     CASE
                       WHEN pt.is_overtime_pay = 1
                            AND isnull(tcg.scale, 0) >= 1.500
                            AND isnull(tcg.scale, 0) < 2.0 THEN
                         isnull(CASE
                                  WHEN isnull(tcg.g_pension_hours, 0) > isnull(actual_work_hours, 0) THEN
                                    isnull(tcg.g_pension_hours, 0)
                                  ELSE
                                    isnull(actual_work_hours, 0)
                                END, 0)
                       ELSE
                         0
                     END AS overtime_hours,
                     CASE
                       WHEN pt.is_overtime_pay = 1
                            AND isnull(tcg.scale, 0) >= 1.500
                            AND isnull(tcg.scale, 0) < 2.0 THEN
                         tcg.g_gross
                       ELSE
                         0
                     END AS overtime_pay,
                     CASE
                       WHEN pt.is_overtime_pay = 1
                            AND isnull(tcg.scale, 0) >= 2.00 THEN
                         isnull(CASE
                                  WHEN isnull(tcg.g_pension_hours, 0) > isnull(actual_work_hours, 0) THEN
                                    isnull(tcg.g_pension_hours, 0)
                                  ELSE
                                    isnull(actual_work_hours, 0)
                                END, 0)
                       ELSE
                         0
                     END AS doubletime_hours,
                     CASE
                       WHEN pt.is_overtime_pay = 1
                            AND isnull(tcg.scale, 0) >= 2.00 THEN
                         tcg.g_gross
                       ELSE
                         0
                     END AS doubletime_pay,
                     CASE
                       WHEN isnull(tcg.is_vacationable, 0) = 1 THEN
                         tcg.g_gross
                       ELSE
                         0
                     END AS vacation_pay,
                     CASE
                       WHEN isnull(tcg.is_holidayable, 0) = 1 THEN
                         tcg.g_gross
                       ELSE
                         0
                     END AS holiday_pay,
                     CASE
                       WHEN isnull(tcg.is_holidayable, 0) = 0
                            AND isnull(tcg.is_vacationable, 0) = 0
                            AND pt.is_regular_pay = 0
                            AND pt.is_overtime_pay = 0
                            AND pt.description NOT LIKE '%MILE%' THEN
                         tcg.g_gross
                       ELSE
                         0
                     END AS other_pay,
                     CASE
                       WHEN isnull(tcg.is_holidayable, 0) = 0
                            AND isnull(tcg.is_vacationable, 0) = 0
                            AND pt.is_regular_pay = 0
                            AND pt.is_overtime_pay = 0
                            AND pt.description LIKE '%MILE%' THEN
                         tcg.g_gross
                       ELSE
                         0
                     END AS travel_pay
              FROM   #generic_keys t
              JOIN   CapsPay.vw_tc_timecard_gross tcg ON t.idtimecard_header = tcg.timecard_header_id
                                                      AND t.idscheduleoccupation = tcg.schedule_occupation_id
                                                      AND tcg.is_deleted = 0
                                                      AND tcg.is_pensionable = 1
              JOIN   Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
                                               AND pt.is_fringeable = 1
                                               AND pt.is_deleted = 0
              WHERE  tcg.timecard_day_id IS NULL
              UNION ALL
              SELECT t.idpay_sheet,
                     t.idscheduleoccupation,
                     t.idtimecard_header,
                     tcg.pay_type_id,
                     pt.description AS pay_description,
                     pt.pay_type AS pay_type,
                     tch.hourly_pay_rate AS hourly_pay_rate,
                     tcg.scale,
                     pt.is_regular_pay,
                     pt.is_overtime_pay,
                     tcg.is_fringeable,
                     CASE
                       WHEN pt.is_regular_pay = 1
                            AND isnull(tcg.scale, 0) >= 1.000
                            AND isnull(tcg.scale, 0) < 1.50 THEN
                         isnull(iif(tcg.is_fringeable = 1, iif(tcg.expense_quantity = 0, 1.0, tcg.expense_quantity), 0), 0)
                       ELSE
                         0
                     END AS regular_hours,
                     CASE
                       WHEN pt.is_regular_pay = 1
                            AND isnull(tcg.scale, 0) >= 1.000
                            AND isnull(tcg.scale, 0) < 1.50 THEN
                         tcg.expense_amount
                       ELSE
                         0
                     END AS regular_pay,
                     CASE
                       WHEN pt.is_overtime_pay = 1
                            AND isnull(tcg.scale, 0) >= 1.500
                            AND isnull(tcg.scale, 0) < 2.0 THEN
                         isnull(iif(tcg.is_fringeable = 1, iif(tcg.expense_quantity = 0, 1.0, tcg.expense_quantity), 0), 0)
                       ELSE
                         0
                     END AS overtime_hours,
                     CASE
                       WHEN pt.is_overtime_pay = 1
                            AND isnull(tcg.scale, 0) >= 1.500
                            AND isnull(tcg.scale, 0) < 2.0 THEN
                         tcg.expense_amount
                       ELSE
                         0
                     END AS overtime_pay,
                     CASE
                       WHEN pt.is_overtime_pay = 1
                            AND isnull(tcg.scale, 0) >= 2.00 THEN
                         isnull(iif(tcg.is_fringeable = 1, iif(tcg.expense_quantity = 0, 1.0, tcg.expense_quantity), 0), 0)
                       ELSE
                         0
                     END AS doubletime_hours,
                     CASE
                       WHEN pt.is_overtime_pay = 1
                            AND isnull(tcg.scale, 0) >= 2.00 THEN
                         tcg.expense_amount
                       ELSE
                         0
                     END AS doubletime_pay,
                     CASE
                       WHEN isnull(tcg.is_vacation, 0) = 1 THEN
                         tcg.expense_amount
                       ELSE
                         0
                     END AS vacation_pay,
                     CASE
                       WHEN isnull(tcg.is_holiday, 0) = 1 THEN
                         tcg.expense_amount
                       ELSE
                         0
                     END AS holiday_pay,
                     CASE
                       WHEN isnull(tcg.is_holiday, 0) = 0
                            AND isnull(tcg.is_vacation, 0) = 0
                            AND pt.is_regular_pay = 0
                            AND pt.is_overtime_pay = 0
                            AND pt.description NOT LIKE '%MILE%' THEN
                         tcg.expense_amount
                       ELSE
                         0
                     END AS other_pay,
                     CASE
                       WHEN isnull(tcg.is_holiday, 0) = 0
                            AND isnull(tcg.is_vacation, 0) = 0
                            AND pt.is_regular_pay = 0
                            AND pt.is_overtime_pay = 0
                            AND pt.description LIKE '%MILE%' THEN
                         tcg.expense_amount
                       ELSE
                         0
                     END AS travel_pay
              FROM   #generic_keys t
              JOIN   Capspay.Tc_Timecard_Header tch ON t.idtimecard_header = tch.timecard_header_id
                                                       AND tch.is_deleted = 0
              JOIN   CapsPay.vw_tc_expense tcg ON t.idtimecard_header = tcg.timecard_header_id
                                               AND t.idscheduleoccupation = tcg.schedule_occupation_id
                                               AND tcg.is_deleted = 0
                                               AND tcg.is_fringeable = 1
              JOIN   Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
                                               AND pt.is_fringeable = 1
                                               AND pt.is_deleted = 0
              UNION ALL
              SELECT t.idpay_sheet,
                     t.idscheduleoccupation,
                     t.idtimecard_header,
                     tcg.pay_type_id,
                     pt.description AS pay_description,
                     pt.pay_type AS pay_type,
                     tch.hourly_pay_rate AS hourly_pay_rate,
                     tcg.scale,
                     pt.is_regular_pay,
                     pt.is_overtime_pay,
                     tcg.is_fringeable,
                     CASE
                       WHEN pt.is_regular_pay = 1
                            AND isnull(tcg.scale, 0) >= 1.000
                            AND isnull(tcg.scale, 0) < 1.50 THEN
                         iif(tcg.is_fringeable = 1, iif(tcg.other_pay_quantity = 0, 1.0, tcg.other_pay_quantity), 0)
                       ELSE
                         0
                     END AS regular_hours,
                     CASE
                       WHEN pt.is_regular_pay = 1
                            AND isnull(tcg.scale, 0) >= 1.000
                            AND isnull(tcg.scale, 0) < 1.50 THEN
                         tcg.other_pay_total_gross
                       ELSE
                         0
                     END AS regular_pay,
                     CASE
                       WHEN pt.is_overtime_pay = 1
                            AND isnull(tcg.scale, 0) >= 1.500
                            AND isnull(tcg.scale, 0) < 2.0 THEN
                         iif(tcg.is_fringeable = 1, iif(tcg.other_pay_quantity = 0, 1.0, tcg.other_pay_quantity), 0)
                       ELSE
                         0
                     END AS overtime_hours,
                     CASE
                       WHEN pt.is_overtime_pay = 1
                            AND isnull(tcg.scale, 0) >= 1.500
                            AND isnull(tcg.scale, 0) < 2.0 THEN
                         tcg.other_pay_total_gross
                       ELSE
                         0
                     END AS overtime_pay,
                     CASE
                       WHEN pt.is_overtime_pay = 1
                            AND isnull(tcg.scale, 0) >= 2.00 THEN
                         iif(tcg.is_fringeable = 1, iif(tcg.other_pay_quantity = 0, 1.0, tcg.other_pay_quantity), 0)
                       ELSE
                         0
                     END AS doubletime_hours,
                     CASE
                       WHEN pt.is_overtime_pay = 1
                            AND isnull(tcg.scale, 0) >= 2.00 THEN
                         tcg.other_pay_total_gross
                       ELSE
                         0
                     END AS doubletime_pay,
                     CASE
                       WHEN isnull(tcg.is_vacation, 0) = 1 THEN
                         tcg.other_pay_total_gross
                       ELSE
                         0
                     END AS vacation_pay,
                     CASE
                       WHEN isnull(tcg.is_holiday, 0) = 1 THEN
                         tcg.other_pay_total_gross
                       ELSE
                         0
                     END AS holiday_pay,
                     CASE
                       WHEN isnull(tcg.is_holiday, 0) = 0
                            AND isnull(tcg.is_vacation, 0) = 0
                            AND pt.is_regular_pay = 0
                            AND pt.is_overtime_pay = 0
                            AND pt.description NOT LIKE '%MILE%' THEN
                         tcg.other_pay_total_gross
                       ELSE
                         0
                     END AS other_pay,
                     CASE
                       WHEN isnull(tcg.is_holiday, 0) = 0
                            AND isnull(tcg.is_vacation, 0) = 0
                            AND pt.is_regular_pay = 0
                            AND pt.is_overtime_pay = 0
                            AND pt.description LIKE '%MILE%' THEN
                         tcg.other_pay_total_gross
                       ELSE
                         0
                     END AS travel_pay
              FROM   #generic_keys t
              JOIN   Capspay.Tc_Timecard_Header tch ON t.idtimecard_header = tch.timecard_header_id
                                                       AND tch.is_deleted = 0
              JOIN   CapsPay.vw_Tc_Other_Pay tcg ON t.idtimecard_header = tcg.timecard_header_id
                                                 AND t.idscheduleoccupation = tcg.schedule_occupation_id
                                                 AND tcg.is_deleted = 0
                                                 AND tcg.is_fringeable = 1
              JOIN   Capspay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
                                               AND pt.is_fringeable = 1
                                               AND pt.is_deleted = 0) AS a
      ORDER  BY
        pay_description;

      SELECT DISTINCT
             idscheduleoccupation,
             idpay_sheet,
             idtimecard_header,
             hourly_pay_rate
      INTO   #t_hourly_pay
      FROM   #t_earnings_detail
      WHERE  is_regular_pay = 1
             AND is_pensionable = 1;

      SELECT idscheduleoccupation,
             MIN(idtimecard_header) idTimecard_header,
             idpay_sheet,
             SUM(regular_hours) AS regular_hours,
             SUM(regular_pay) AS regular_pay,
             SUM(overtime_hours) AS overtime_hours,
             SUM(overtime_pay) AS overtime_pay,
             SUM(doubletime_hours) AS doubletime_hours,
             SUM(doubletime_pay) AS doubletime_pay,
             SUM(vacation_pay) AS vacation_pay,
             SUM(holiday_pay) AS holiday_pay,
             SUM(other_pay) AS other_pay,
             SUM(travel_pay) AS travel_pay
      INTO   #t_earnings_summary
      FROM   #t_earnings_detail
      GROUP  BY
        idpay_sheet,
        idscheduleoccupation;

      UPDATE #tresult
      SET    #tresult.regular_hours = s.regular_hours,
             #tresult.overtime_hours = s.overtime_hours,
             #tresult.doubletime_hours = s.doubletime_hours,
             #tresult.regular_wages = s.regular_pay,
             #tresult.overtime_wages = s.overtime_pay,
             #tresult.doubletime_wages = s.doubletime_pay,
             #tresult.vacation_holiday_wages = s.vacation_pay + s.holiday_pay,
             #tresult.travel_wages = s.travel_pay,
             #tresult.other_wages = s.other_pay
      FROM   #tresult
             JOIN #t_earnings_summary s ON #tresult.idpay_sheet = s.idpay_sheet
                                           AND #tresult.idscheduleoccupation = s.idscheduleoccupation;

      UPDATE #tresult
      SET    #tresult.work_state = #t_Hire_Info.work_state,
             #tresult.resident_state = #t_Hire_Info.state,
             #tresult.address = #t_Hire_Info.addr_line_1,
             #tresult.city = #t_Hire_Info.city,
             #tresult.state = #t_Hire_Info.state,
             #tresult.zip = #t_Hire_Info.zip,
             #tresult.check_number = #t_Hire_Info.check_number,
             #tresult.idinvoice_group = #t_Hire_Info.invoice_group_id,
             #tresult.hourly_pay_rate = #t_Hire_Info.hourly_pay_rate
      FROM   #tresult
             JOIN #t_hire_info ON #tresult.idtimecard_header = #t_Hire_Info.idtimecard_header
                                  AND #tresult.idscheduleoccupation = #t_Hire_Info.idscheduleoccupation;

      UPDATE #tresult
      SET    #tresult.hire_date = #t_Hire_Dates.hire_date
      FROM   #tresult
             JOIN #t_hire_dates ON REPLACE(#tresult.ssn, '-', '') = #t_Hire_Dates.ssn
                                   AND #tresult.idproject = #t_Hire_Dates.project_id;

      UPDATE #tresult
      SET    #tresult.hourly_pay_rate = #t_Hourly_Pay.hourly_pay_rate
      FROM   #tresult
             JOIN #t_hourly_pay ON #tresult.idtimecard_header = #t_Hourly_Pay.idtimecard_header
                                   AND #tresult.idscheduleoccupation = #t_Hourly_Pay.idscheduleoccupation;

      -- --------------------------------------------------------------------------------------------------------------------------
      --  ---------------------------------
      --  output table
      --  ---------------------------------
      INSERT #texport
             (record_order,
              data_record,
              ssn,
              union_name,
              invoice_number)
      SELECT TOP(1) 1 AS record_order,
                    Capspay.rpad('INV#', 100, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('COMPANY', 100, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('BATCH#', 100, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('INV GRP', 100, ' ')
                    + @V_Field_Delimiter
                    +
                    --	RPAD('JOB--',10,' '),@field_delimiter,
                    Capspay.rpad('JOB NAME', 45, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('OFFICE', 45, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('UNION#', 20, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('UNION NAME', 50, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('CONTRACT TYPE', 20, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('CT#', 128, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('CK#', 10, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('CK DATE', 10, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('SSN', 11, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('EMP NAME', 92, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('OCCUPATION CODE', 20, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('TITLE DESCRIPTION', 50, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('WORK DATES', 100, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('UNITS', 10, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('DAYS', 10, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('WAGES', 10, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('DUES', 50, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('401K', 50, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('IAP', 50, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('Hire Date', 10, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('Hire/Resident State', 50, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('Work state', 50, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('Hourly Rate', 50, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('Weekly Rate', 50, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('Regular Hours', 50, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('Time & 1/2 hrs', 50, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('Double time hours', 50, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('Straight time wages', 50, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('Time and 1/2 wages', 50, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('Double time wages', 50, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('Vacation/Holiday wages', 50, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('Travel only wages', 50, ' ')
                    + @V_Field_Delimiter
                    + Capspay.rpad('Other Wages', 50, ' ')
                    + @V_Field_Delimiter + Capspay.rpad('', 1, ' ')
                    + @V_Field_Delimiter AS data_record,
                    '',
                    '',
                    ''
      FROM   #tresult

      INSERT #texport
             (record_order,
              detail_order,
              data_record,
              ssn,
              union_name,
              invoice_number)
      SELECT 2 AS record_order,
             (@V_Row_Num) AS detail_order,
             Capspay.rpad(isnull(CONVERT(VARCHAR(100), #tresult.invoice_number), ''), 100, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(CONVERT(VARCHAR(255), #tresult.client_name), ''), 100, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(CONVERT(VARCHAR(4000), #tresult.batch), ''), 100, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(CONVERT(VARCHAR, #tresult.idinvoice_group), ''), 100, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(CONVERT(VARCHAR(255), #tresult.project_name), ''), 45, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(CONVERT(VARCHAR(10), #tresult.process_center_name), ''), 45, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(CONVERT(VARCHAR(10), #tresult.union_id), ''), 20, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(CONVERT(VARCHAR(255), #tresult.union_name), ''), 50, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(CONVERT(VARCHAR(50), #tresult.contract_type), ''), 20, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(CONVERT(VARCHAR(128), #tresult.contract_name), ''), 128, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(CONVERT(VARCHAR, #tresult.check_number), ''), 10, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(CONVERT(VARCHAR, format(#tresult.pay_date, 'MM/dd/yyyy', 'en-US')), ''), 10, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(CONVERT(VARCHAR, #tresult.ssn), ''), 11, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(CONVERT(VARCHAR(255), #tresult.employee_name), ''), 92, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(CONVERT(VARCHAR(4000), #tresult.occ_code), ''), 20, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(CONVERT(VARCHAR(4000), #tresult.occ_description), ''), 50, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(CONVERT(VARCHAR(500), #tresult.work_dates), ''), 100, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(CONVERT(VARCHAR, CAST(#tresult.emp_hours AS CHAR)), ''), 10, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(CONVERT(VARCHAR, CAST(#tresult.emp_days AS CHAR)), ''), 10, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(CONVERT(VARCHAR, CAST(#tresult.total_gross AS CHAR)), ''), 10, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(#tresult.union_dues, '0'), 50, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(#tresult.[401k], '0'), 50, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(#tresult.iap_amount, '0'), 50, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(CONVERT(VARCHAR, format(#tresult.hire_date, 'MM/dd/yyyy', 'en-US')), ''), 10, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(#tresult.resident_state, '0'), 50, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(#tresult.work_state, '0'), 50, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(#tresult.hourly_pay_rate, '0'), 50, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(#tresult.weekly_rate, '0'), 50, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(ROUND(isnull(#tresult.regular_hours, '0'), 1), 50, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(ROUND(isnull(#tresult.overtime_hours, '0'), 1), 50, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(ROUND(isnull(#tresult.doubletime_hours, '0'), 1), 50, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(#tresult.regular_wages, '0'), 50, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(#tresult.overtime_wages, '0'), 50, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(#tresult.doubletime_wages, '0'), 50, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(#tresult.vacation_holiday_wages, '0'), 50, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(#tresult.travel_wages, '0'), 50, ' ')
             + @V_Field_Delimiter
             + Capspay.rpad(isnull(#tresult.other_wages, '0'), 50, ' ')
             + @V_Field_Delimiter + Capspay.rpad('', 5, ' ')
             + @V_Field_Delimiter,
             ssn,
             union_name,
             invoice_number
      FROM   #tresult
      ORDER  BY
        iif(@P_Sort_By = 'SSN', #tresult.ssn, iif(@P_Sort_By = 'Employee Name', #tresult.employee_name, #tresult.invoice_number)),
        #tresult.union_id,
        #tresult.contract_type,
        #tresult.contract_name

      SELECT REPLACE((REPLACE(data_record, ',', ' ')), '|', ',') AS data_record
      --	data_record
      FROM   #texport
      ORDER  BY
        sort_id,
        record_order,
        detail_order,
        invoice_number,
        union_name,
        ssn

      ----------------------------------------------------------------------------------------------------
      -- Drop Temp tables
      --	tables created in called SP
      IF OBJECT_ID('tempdb..#generic_union_keys') IS NOT NULL
        DROP TABLE #generic_union_keys

      IF OBJECT_ID('tempdb..#generic_union_data') IS NOT NULL
        DROP TABLE #generic_union_data

      --	local tables
      IF OBJECT_ID('tempdb..#tmpAddr') IS NOT NULL
        DROP TABLE #tmpaddr

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tmpBatches') IS NOT NULL
        DROP TABLE #tmpbatches

      IF OBJECT_ID('tempdb..#t_fringe_billed') IS NOT NULL
        DROP TABLE #t_fringe_billed

      IF OBJECT_ID('tempdb..#t_fringe_data') IS NOT NULL
        DROP TABLE #t_fringe_data

      IF OBJECT_ID('tempdb..#t_fringe_billed_agg') IS NOT NULL
        DROP TABLE #t_fringe_billed_agg;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NOT NULL
        DROP TABLE #tmp_union_local_id;

      IF OBJECT_ID('tempdb..#tmp_contract_id') IS NOT NULL
        DROP TABLE #tmp_contract_id;

      IF OBJECT_ID('tempdb..#tmp_work_state_id') IS NOT NULL
        DROP TABLE #tmp_work_state_id;

      IF OBJECT_ID('tempdb..#tmp_rate_group_id') IS NOT NULL
        DROP TABLE #tmp_rate_group_id;

      IF OBJECT_ID('tempdb..#generic_keys') IS NOT NULL
        DROP TABLE #generic_keys;

      IF OBJECT_ID('tempdb..#texport') IS NOT NULL
        DROP TABLE #texport;

      IF OBJECT_ID('tempdb..#t_vacation_holiday_pay') IS NOT NULL
        DROP TABLE #t_vacation_holiday_pay;

      IF OBJECT_ID('tempdb..#t_hire_info') IS NOT NULL
        DROP TABLE #t_hire_info;

      IF OBJECT_ID('tempdb..#t_hire_dates') IS NOT NULL
        DROP TABLE #t_hire_dates;

      IF OBJECT_ID('tempdb..#t_earnings_detail') IS NOT NULL
        DROP TABLE #t_earnings_detail;

      IF OBJECT_ID('tempdb..#t_earnings_summary') IS NOT NULL
        DROP TABLE #t_earnings_summary;

      IF OBJECT_ID('tempdb..#t_hourly_pay') IS NOT NULL
        DROP TABLE #t_hourly_pay;
  ----------------------------------------------------------------------------------------------------
  END 
