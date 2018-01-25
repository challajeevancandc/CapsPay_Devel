SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_generic_union] @P_Office              TINYINT,
                                              @P_Client_Id           VARCHAR(Max),
                                              @P_Project_Id          VARCHAR(Max),
                                              @P_Invoice_Group_From  BIGINT,
                                              @P_Invoice_Group_To    BIGINT,
                                              @P_Invoice_From        BIGINT,
                                              @P_Invoice_To          BIGINT,
                                              @P_Batch_From          BIGINT,
                                              @P_Batch_To            BIGINT,
                                              @P_Union_Local_Id_From VARCHAR(Max),
                                              @P_Union_Local_Id_To   VARCHAR(Max),
                                              @P_Contract_Id_From    VARCHAR(Max),
                                              @P_Contract_Id_To      VARCHAR(Max),
                                              @P_Work_State_From     VARCHAR(Max),
                                              @P_Work_State_To       VARCHAR(Max),
                                              @P_Rate_Group_From     VARCHAR(Max),
                                              @P_Rate_Group_To       VARCHAR(Max),
                                              @P_Invoice_Date_From   DATE,
                                              @P_Invoice_Date_To     DATE,
                                              @P_Check_Date_From     DATE,
                                              @P_Check_Date_To       DATE,
                                              @P_Work_Date_From      DATE,
                                              @P_Work_Date_To        DATE,
                                              @P_Sort_By             VARCHAR(50),
                                              @P_Aggregate_By        VARCHAR(50),
                                              @P_Show_Adjustment     SMALLINT,-- 0 - exclude, 1 - include (default), 2 - adjustments only
                                              @P_Print_Params        VARCHAR(1),
                                              @P_Eor_Id              TINYINT,
                                              @P_User_Id             INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      --  -----------------------------------
      --  check for valid parameters/set defaults
      --  -----------------------------------
      DECLARE @Swgv_Emptystring VARCHAR(8000)
      DECLARE @Swgv_Idbenefit_Group VARCHAR(8000)

      SET @Swgv_Emptystring = SPACE(20)

      IF @P_Aggregate_By IS NULL
        SET @P_Aggregate_By = 'Invoice'

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx

      IF OBJECT_ID('tempdb..#tmpTx2') IS NOT NULL
        DROP TABLE #tmptx2

      IF OBJECT_ID('tempdb..#tmpTCUnits') IS NOT NULL
        DROP TABLE #tmptcunits

      IF OBJECT_ID('tempdb..#generic_keys_union_ded') IS NOT NULL
        DROP TABLE #generic_keys_union_ded

      IF OBJECT_ID('tempdb..#generic_keys_ded') IS NOT NULL
        DROP TABLE #generic_keys_ded

      IF OBJECT_ID('tempdb..#generic_union_agg') IS NOT NULL
        DROP TABLE #generic_union_agg

      IF OBJECT_ID('tempdb..#generic_union_agg2') IS NOT NULL
        DROP TABLE #generic_union_agg2

      IF OBJECT_ID('tempdb..#generic_union_data2') IS NOT NULL
        DROP TABLE #generic_union_data2

      IF OBJECT_ID('tempdb..#generic_dates') IS NOT NULL
        DROP TABLE #generic_dates

      ---------------created for concatenating the dates using stuff function
      IF OBJECT_ID('tempdb..#generic_dates_stuff') IS NOT NULL
        DROP TABLE #generic_dates_stuff

      ---------------created for concatenating the dates using stuff function
      IF OBJECT_ID('tempdb..#generic_union_keys_stuff') IS NOT NULL
        DROP TABLE #generic_union_keys_stuff

      IF OBJECT_ID('tempdb..#generic_dates_stuff2') IS NOT NULL
        DROP TABLE #generic_dates_stuff2

      IF OBJECT_ID('tempdb..#generic_dates_stuff3') IS NOT NULL
        DROP TABLE #generic_dates_stuff3

      IF @P_Eor_Id IS NULL
        BEGIN
            SELECT *
            FROM   #generic_union_data;
        END

      -- DECLARE below temp TABLE IN calling stored PROCEDURE.
      --CREATE TABLE #generic_union_data
      --  (
      --     idtable                BIGINT PRIMARY KEY IDENTITY(1, 1),
      --     idProject              BIGINT,
      --     aggregate_by           VARCHAR(50),
      --     idInvoice              BIGINT,
      --     ideor_employee         BIGINT,
      --     ssn                    VARCHAR(20),
      --     ideor_loan_out_corp    BIGINT,
      --     idPay_sheet            BIGINT,
      --     idTimecard_header      BIGINT,
      --     is_negative            BIGINT,
      --     idUnionLocal           BIGINT,
      --     idContract             BIGINT,
      --     idScheduleOccupation   BIGINT,
      --     is_dga_vacation        SMALLINT,
      --     fringe_effective_date  DATE,
      --     rowNumber              SMALLINT,
      --     union_id               VARCHAR (50),
      --     union_name             VARCHAR (150),
      --     contract_type          VARCHAR(50),
      --     contract_name          VARCHAR(150),
      --     rate_group             VARCHAR(50),
      --     benefit_union_code     VARCHAR (50),
      --     parent_union           VARCHAR (50),
      --     non_union              SMALLINT,
      --     txType                 VARCHAR(10),
      --     occ_code               VARCHAR(100),
      --     occ_description        VARCHAR(150),
      --     payroll_end_date       DATE,
      --     work_dates             VARCHAR(550),
      --     work_start_date        DATE,
      --     work_end_date          DATE,
      --     work_days              DECIMAL(18, 2),
      --     actual_work_hours      DECIMAL(18, 2),
      --     pay_units              DECIMAL(18, 2),
      --     emp_days               DECIMAL(18, 2),
      --     emp_hours              DECIMAL(18, 2),
      --     emp_gross              DECIMAL(18, 2),
      --     pension_days           DECIMAL(18, 2),
      --     pension_hours          DECIMAL(18, 2),
      --     pension_gross          DECIMAL(18, 2),
      --     total_gross            DECIMAL(18, 2),
      --     scale_gross            DECIMAL(18, 2),
      --     pay_rate               DECIMAL(20, 6),
      --     scale_rate             DECIMAL(20, 6),
      --     fringe_type            VARCHAR(50),
      --     fringe_sub_type        VARCHAR(50),
      --     fringe_description     VARCHAR(150),
      --     is_holiday             SMALLINT,
      --     is_vacation            SMALLINT,
      --     is_pension             SMALLINT,
      --     is_welfare             SMALLINT,
      --     is_annuity             SMALLINT,
      --     is_iap                 SMALLINT,
      --     is_401k                SMALLINT,
      --     is_dues                SMALLINT,
      --     benefit_group          VARCHAR(50),
      --     benefit_grp_id         VARCHAR(20),
      --     fringe_rate            DECIMAL(16, 4),
      --     display_rate           DECIMAL(16, 4),
      --     display_rate_type      VARCHAR(50),
      --     calc_by                VARCHAR(50),
      --     multiplier_code        VARCHAR(50),
      --     fringe_multiplier_desc VARCHAR(150),
      --     fringe_quantity        DECIMAL(18, 2),
      --     fringe_amount          DECIMAL(18, 2),
      --  )
      --CREATE INDEX ix_aggregate_by
      --  ON #generic_union_data(aggregate_by)
      --CREATE INDEX ix_ssn
      --  ON #generic_union_data(ssn)
      --CREATE INDEX ix_idPay_sheet
      --  ON #generic_union_data(idPay_sheet)
      --CREATE INDEX ix_idTimecard_header
      --  ON #generic_union_data(idTimecard_header)
      --CREATE INDEX ix_idUnionLocal
      --  ON #generic_union_data(idUnionLocal)
      --CREATE INDEX ix_idContract
      --  ON #generic_union_data(idContract)
      --CREATE INDEX ix_idScheduleOccupation
      --  ON #generic_union_data(idScheduleOccupation)
      --CREATE INDEX ix_occ_description
      --  ON #generic_union_data(occ_description)
      --CREATE TABLE #generic_keys
      --  (
      --     aggregate_by         VARCHAR(50),
      --     idInvoice            BIGINT,
      --     ideor_employee       BIGINT,
      --     ssn                  VARCHAR(20),
      --     ideor_loan_out_corp  BIGINT,
      --     idPay_sheet          BIGINT NOT NULL DEFAULT '0',
      --     idClient             BIGINT NOT NULL DEFAULT '0',
      --     idTimecard_header    BIGINT NOT NULL DEFAULT '0',
      --     idTimecard_day       BIGINT NOT NULL DEFAULT '0',
      --     is_date_range        TINYINT,
      --     payroll_end_date     VARCHAR(10) DEFAULT NULL,
      --     idUnionLocal         BIGINT DEFAULT NULL,
      --     idContract           BIGINT DEFAULT NULL,
      --     idScheduleOccupation BIGINT DEFAULT NULL
      --  );
      --CREATE INDEX ix_aggregate_by
      --  ON #generic_keys(aggregate_by);
      --CREATE INDEX ix_ssn
      --  ON #generic_keys(ssn);
      --CREATE INDEX ix_idInvoice
      --  ON #generic_keys(idInvoice);
      --CREATE INDEX ix_ideor_employee
      --  ON #generic_keys(ideor_employee);
      --CREATE INDEX ix_idTimecard_header
      --  ON #generic_keys(idTimecard_header);
      --CREATE INDEX ix_idClient
      --  ON #generic_keys(idClient);
      CREATE TABLE #generic_keys_union_ded
        (
           aggregate_by         VARCHAR(50),
           idinvoice            BIGINT,
           ideor_employee       BIGINT,
           ssn                  VARCHAR(20),
           ideor_loan_out_corp  BIGINT,
           idpay_sheet          BIGINT NOT NULL DEFAULT '0',
           idclient             BIGINT NOT NULL DEFAULT '0',
           idtimecard_header    BIGINT NOT NULL DEFAULT '0',
           idunionlocal         BIGINT DEFAULT NULL,
           idcontract           BIGINT DEFAULT NULL,
           idtimecard_day       BIGINT NOT NULL DEFAULT '0',
           is_date_range        TINYINT,
           payroll_end_date     VARCHAR(10) DEFAULT NULL,
           idscheduleoccupation BIGINT DEFAULT NULL
        );

      CREATE INDEX Ix_aggregate_by
        ON #generic_keys_union_ded(aggregate_by);

      CREATE INDEX Ix_ssn
        ON #generic_keys_union_ded(ssn);

      CREATE INDEX Ix_idinvoice
        ON #generic_keys_union_ded(idinvoice);

      CREATE INDEX Ix_ideor_employee
        ON #generic_keys_union_ded(ideor_employee);

      CREATE INDEX Ix_idtimecard_header
        ON #generic_keys_union_ded(idtimecard_header);

      CREATE INDEX Ix_idclient
        ON #generic_keys_union_ded(idclient);

      CREATE TABLE #generic_keys_ded
        (
           aggregate_by         VARCHAR(50),
           idinvoice            BIGINT,
           ideor_employee       BIGINT,
           ssn                  VARCHAR(20),
           ideor_loan_out_corp  BIGINT,
           idpay_sheet          BIGINT NOT NULL DEFAULT 0,
           idclient             BIGINT NOT NULL DEFAULT 0,
           idtimecard_header    BIGINT NOT NULL DEFAULT 0,
           idunionlocal         BIGINT DEFAULT NULL,
           idcontract           BIGINT DEFAULT NULL,
           idtimecard_day       BIGINT NOT NULL DEFAULT 0,
           is_date_range        TINYINT,
           payroll_end_date     VARCHAR(10) DEFAULT NULL,
           idscheduleoccupation BIGINT DEFAULT NULL
        );

      CREATE INDEX Ix_aggregate_by
        ON #generic_keys_ded(aggregate_by);

      CREATE INDEX Ix_ssn
        ON #generic_keys_ded(ssn);

      CREATE INDEX Ix_idinvoice
        ON #generic_keys_ded(idinvoice);

      CREATE INDEX Ix_ideor_employee
        ON #generic_keys_ded(ideor_employee);

      CREATE INDEX Ix_idtimecard_header
        ON #generic_keys_ded(idtimecard_header);

      CREATE INDEX Ix_idclient
        ON #generic_keys_ded(idclient);

      CREATE TABLE #generic_union_agg
        (
           idproject             BIGINT,
           aggregate_by          VARCHAR(50),
           idinvoice             BIGINT,
           ideor_employee        BIGINT,
           ssn                   VARCHAR(20),
           ideor_loan_out_corp   BIGINT,
           idpay_sheet           BIGINT NOT NULL DEFAULT '0',
           idtimecard_header     BIGINT NOT NULL DEFAULT '0',
           is_negative           INT NOT NULL DEFAULT '0',
           idunionlocal          BIGINT DEFAULT NULL,
           idcontract            BIGINT DEFAULT NULL,
           idscheduleoccupation  BIGINT DEFAULT NULL,
           is_dga_vacation       TINYINT,
           fringe_effective_date DATE,
           union_id              VARCHAR(20) NOT NULL DEFAULT '',
           union_name            VARCHAR(255) NOT NULL,
           contract_type         VARCHAR(20) NOT NULL,
           contract_name         VARCHAR(128) NOT NULL,
           rate_group            VARCHAR(20) NOT NULL DEFAULT '',
           occ_code              VARCHAR(20) NOT NULL DEFAULT '',
           occ_description       VARCHAR(255) NOT NULL DEFAULT '',
           payroll_end_date      VARCHAR(10) DEFAULT NULL,
           work_dates            VARCHAR(4000),
           work_start_date       DATE,
           work_end_date         DATE,
           work_days             INT DEFAULT NULL,
           actual_work_hours     DECIMAL(18, 2),
           pay_units             DECIMAL(18, 2),
           pension_days          INT DEFAULT NULL,
           pension_hours         DECIMAL(18, 2) DEFAULT NULL,
           pension_gross         DECIMAL(18, 2) DEFAULT NULL,
           total_gross           DECIMAL(18, 2) DEFAULT NULL,
           scale_gross           DECIMAL(18, 2) DEFAULT NULL,
           scale_rate            DECIMAL(18, 6) NOT NULL DEFAULT '0.000000',
           is_second_occ         TINYINT NOT NULL DEFAULT '0'
        ); -- If there is a second occupation in same time card
      CREATE INDEX Ix_aggregate_by
        ON #generic_union_agg(aggregate_by);

      CREATE INDEX Ix_ssn
        ON #generic_union_agg(ssn);

      CREATE INDEX Ix_idinvoice
        ON #generic_union_agg(idinvoice);

      CREATE INDEX Ix_ideor_employee
        ON #generic_union_agg(ideor_employee);

      CREATE INDEX Ix_idtimecard_header
        ON #generic_union_agg(idtimecard_header);

      CREATE INDEX Ix_idunionlocal
        ON #generic_union_agg(idunionlocal);

      CREATE INDEX Ix_idcontract
        ON #generic_union_agg(idcontract);

      CREATE INDEX Ix_idscheduleoccupation
        ON #generic_union_agg(idscheduleoccupation)

      CREATE TABLE #tmptx
        (
           idtable                BIGINT IDENTITY PRIMARY KEY,
           aggregate_by           VARCHAR(50),
           idinvoice              BIGINT,
           ideor_employee         BIGINT,
           ssn                    VARCHAR(20),
           ideor_loan_out_corp    BIGINT,
           idpay_sheet            BIGINT NOT NULL,
           idtimecard_header      BIGINT NOT NULL DEFAULT '0',
           idtimecard_day         BIGINT NOT NULL DEFAULT '0',
           rownumber              INT,
           txtype                 VARCHAR(1) NOT NULL DEFAULT '',
           idcontract             BIGINT DEFAULT NULL,
           idscheduleoccupation   BIGINT DEFAULT NULL,
           fringe_sub_type        VARCHAR(50) DEFAULT NULL,
           fringe_effective_date  DATE,
           is_negative            INT NOT NULL DEFAULT '0',
           payroll_end_date       VARCHAR(10) DEFAULT NULL,
           idunionlocal           BIGINT NOT NULL DEFAULT '0',
           union_id               VARCHAR(20) NOT NULL DEFAULT '',
           union_name             VARCHAR(255) NOT NULL,
           parent_union           VARCHAR(20) NOT NULL DEFAULT '',
           non_union              TINYINT NOT NULL DEFAULT '0',
           rate_group             VARCHAR(20) DEFAULT NULL,
           benefit_union_code     VARCHAR(20) DEFAULT NULL,
           fringe_type            VARCHAR(50) NOT NULL DEFAULT '',
           fringe_description     VARCHAR(200) NOT NULL DEFAULT '',
           is_holiday             TINYINT NOT NULL DEFAULT '0',
           is_vacation            TINYINT NOT NULL DEFAULT '0',
           is_pension             TINYINT NOT NULL DEFAULT '0',
           is_welfare             TINYINT NOT NULL DEFAULT '0',
           is_annuity             TINYINT NOT NULL DEFAULT '0',
           is_iap                 TINYINT NOT NULL DEFAULT '0',
           is_401k                TINYINT NOT NULL DEFAULT '0',
           is_dues                TINYINT NOT NULL DEFAULT '0',
           is_dga_vacation        TINYINT NOT NULL DEFAULT 0,
           contract_type          VARCHAR(20) NOT NULL,
           contract_name          VARCHAR(128) NOT NULL,
           occ_code               VARCHAR(20) NOT NULL DEFAULT '',
           occ_description        VARCHAR(255) NOT NULL DEFAULT '',
           fringe_rate            DECIMAL(13, 6) NULL DEFAULT '0.000000',
           display_rate           DECIMAL(16, 6) NULL DEFAULT '0.000000',
           display_rate_type      VARCHAR(255) DEFAULT NULL,
           calc_by                VARCHAR(5) DEFAULT NULL,
           multiplier_code        VARCHAR(20) NULL DEFAULT '',
           fringe_multiplier_desc VARCHAR(255) NULL DEFAULT '',
           pay_rate               DECIMAL(20, 6) NULL DEFAULT '0.000000',
           fringe_quantity        DECIMAL(35, 4) DEFAULT NULL,
           fringe_amount          DECIMAL(35, 2) DEFAULT NULL,
           benefit_group          VARCHAR(10),
           benefit_grp_id         VARCHAR(10)
        );

      CREATE INDEX Ix_aggregate_by
        ON #tmptx(aggregate_by);

      CREATE INDEX Ix_ssn
        ON #tmptx(ssn);

      CREATE INDEX Ix_idinvoice
        ON #tmptx(idinvoice);

      CREATE INDEX Ix_ideor_employee
        ON #tmptx(ideor_employee);

      CREATE INDEX Ix_idtimecard_header
        ON #tmptx(idtimecard_header);

      CREATE INDEX Ix_idtimecard_day
        ON #tmptx(idtimecard_day);

      CREATE INDEX Ix_idunionlocal
        ON #tmptx(idunionlocal);

      CREATE INDEX Ix_idcontract
        ON #tmptx(idcontract);

      CREATE INDEX Ix_idscheduleoccupation
        ON #tmptx(idscheduleoccupation);

      CREATE INDEX Ix_occ_description
        ON #tmptx(occ_description);

      CREATE TABLE #generic_dates
        (
           aggregate_by          VARCHAR(50),
           ssn                   VARCHAR(20),
           ideor_loan_out_corp   BIGINT,
           -- 	idTimecard_header BIGINT NOT NULL DEFAULT '0',
           idunionlocal          BIGINT DEFAULT NULL,
           idcontract            BIGINT DEFAULT NULL,
           idscheduleoccupation  BIGINT DEFAULT NULL,
           fringe_effective_date DATE,
           work_date             DATE,
           work_dates_string     VARCHAR(4000)
        );

      CREATE INDEX Ix_aggregate_by
        ON #generic_dates(aggregate_by);

      CREATE INDEX Ix_ssn
        ON #generic_dates(ssn);

      --	INDEX ix_idTimecard_header (idTimecard_header),
      CREATE INDEX Ix_idunionlocal
        ON #generic_dates(idunionlocal);

      CREATE INDEX Ix_idcontract
        ON #generic_dates(idcontract);

      CREATE INDEX Ix_idscheduleoccupation
        ON #generic_dates(idscheduleoccupation);

      CREATE TABLE #tmptcunits
        (
           aggregate_by          VARCHAR(50),
           ssn                   VARCHAR(20),
           ideor_loan_out_corp   BIGINT,
           --	idTimecard_header BIGINT,
           is_negative           INT NOT NULL DEFAULT '0',
           idunionlocal          BIGINT,
           idcontract            BIGINT,
           idscheduleoccupation  BIGINT,
           is_dga_vacation       TINYINT,
           fringe_effective_date DATE,
           max_emp_days          DECIMAL(18, 2),
           max_emp_hours         DECIMAL(18, 2),
           max_emp_gross         DECIMAL(18, 2),
           max_pension_days      DECIMAL(18, 2),
           max_pension_hours     DECIMAL(18, 2),
           max_pension_gross     DECIMAL(18, 2),
        --	INDEX ix_idTimecard_header (idTimecard_header),
        );

      CREATE INDEX Ix_aggregate_by
        ON #tmptcunits(aggregate_by);

      CREATE INDEX Ix_ssn
        ON #tmptcunits(ssn);

      CREATE INDEX Ix_idunionlocal
        ON #tmptcunits(idunionlocal);

      CREATE INDEX Ix_idcontract
        ON #tmptcunits(idcontract);

      CREATE INDEX Ix_idscheduleoccupation
        ON #tmptcunits(idscheduleoccupation);

      --	---------------------------
      -- 	Keys
      --	---------------------------
      -- CREATE TABLE if not exists 
      INSERT INTO #generic_union_keys
                  (aggregate_by,
                   idinvoice,
                   ideor_employee,
                   ssn,
                   ideor_loan_out_corp,
                   process_center_name,
                   idpay_sheet,
                   payee,
                   idtimecard_header,
                   idtimecard_day,
                   is_fringeable_day,
                   is_negative,
                   fringe_effective_date,
                   idclient,
                   idproject,
                   idproject_employee,
                   payroll_end_date,
                   idscheduleoccupation,
                   idcontract,
                   contract_type,
                   contract_name,
                   idunionlocal,
                   rate_group,
                   union_id,
                   union_name,
                   parent_union,
                   non_union,
                   occ_code,
                   occ_description,
                   scale_rate,
                   work_start_date,
                   work_end_date,
                   is_date_range,
                   work_dates,
                   work_days,
                   actual_work_hours,
                   pay_units,
                   is_dga_vacation,
                   pension_days,
                   pension_hours,
                   pension_gross,
                   total_gross,
                   scale_gross)
SELECT     MAX(aggregate_by) AS aggregate_by,
                 MAX(idInvoice) idInvoice,
                 MAX(ideor_employee) ideor_employee,
                 MAX(ssn) AS ssn,
                 MAX(ideor_loan_out_corp) AS ideor_loan_out_corp,
                 MAX(process_center_name) AS process_center_name,
                 MAX(pay_sheet_id) AS pay_sheet_id,
                 MAX(payee) AS payee,
                 MAX(timecard_header_id) AS timecard_header_id,
                 idTimecard_day,
                 MAX(is_fringeable_day) AS is_fringeable_day,
                 is_negative,
                 NULL AS fringe_effective_date,
                 MAX(client_id) AS client_id,
                 MAX(project_id) AS project_id,
                 MAX(project_employee_id) AS project_employee_id,
                 MAX(payroll_end_date) AS payroll_end_date,
                 schedule_occupation_id AS schedule_occupation_id,
                 MAX(contract_id) AS contract_id,
                 MAX(contract_type) AS contract_type,
                 MAX(contract_name) AS contract_name,
                 union_local_id,
                 MIN(rate_group) AS rate_group,
                 union_id,
                 MAX(union_name) AS union_name,
                 MAX(parent_union) AS parent_union,
                 MAX(is_non_union) AS is_non_union,
                 MAX(occ_code) AS occ_code,
                 MAX(occ_description) AS occ_description,
                 MAX(scale_rate) AS scale_rate,
                 MIN(work_start_date) AS work_start_date,
                 MAX(work_end_date) AS work_end_date,
                 iif(DATEDIFF(Day, MIN(work_start_date), MAX(work_end_date)) <> 0, 1, 0) AS is_date_range,
                 NULL AS work_dates,
                 iif(MAX(timecard_type) = 'HRC'
                     AND MAX(work_end_date) != MIN(work_start_date), DATEDIFF(Day, MIN(work_start_date), MAX(work_end_date))
                                                                                     + 1, COUNT(DISTINCT iif(isnull(actual_work_hours, 0) != 0, work_start_date, NULL))) AS work_days,
                 SUM(actual_work_hours) AS actual_work_hours,
                 SUM(pay_units) AS pay_units,
                 is_dga_vacation,
                 iif(MAX(timecard_type) = 'HRC'
                     AND MAX(work_end_date) != MIN(work_start_date), DATEDIFF(Day, MIN(work_start_date), MAX(work_end_date))
                                                                                     + 1, COUNT(DISTINCT iif(isnull(is_fringeable_day, 0) = 1, work_start_date, NULL))) AS pension_days,
                 SUM(Pension_Hours) AS Pension_Hours,
                 SUM(pension_gross) AS pension_gross,
                 SUM(total_gross) AS total_gross,
                 ROUND(SUM(scale_gross), 2, 1) AS scale_gross
FROM (
SELECT     CASE @P_Aggregate_By
                       WHEN 'Invoice' THEN
                         CONVERT(VARCHAR(50), isnull(inv.invoice_num, 0))
                       WHEN 'Project' THEN
                         isnull(proj.proj_name, '')
                       WHEN 'Rate Group' THEN
                         isnull(unContBenefit.rate_group, '')
                       WHEN 'Venue' THEN
                         isnull(CAST(cli.client_id AS VARCHAR), '')
                       ELSE
                         CONVERT(VARCHAR(50), isnull(inv.invoice_num, ''))
                     END AS aggregate_by,
                 inv.invoice_id idInvoice,
                 tcHeader.eor_employee_id ideor_employee,
                 isnull(em.ssn, '') AS ssn,
                 isnull(sheet.eor_loan_out_corp_id, 0) AS ideor_loan_out_corp,
                 office.process_center_name,
                 sheet.pay_sheet_id,
                 sheet.payee,
                 tcHeader.timecard_header_id,
                 isnull(pcGross.timecard_day_id, 0) AS idTimecard_day,
                 isnull(CONVERT(SMALLINT, payType.is_fringeable), 0) AS is_fringeable_day,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 NULL AS fringe_effective_date,
                 cli.client_id,
                 batch.project_id,
                 pcGross.project_employee_id,
                 iif(COALESCE(pcGross.work_end_date, pcGross.work_start_date) > tcHeader.start_of_week, COALESCE(pcGross.work_end_date, pcGross.work_start_date), tcHeader.start_of_week) AS
                 payroll_end_date,
                 pcGross.schedule_occupation_id,
                 pcGross.contract_id,
                 ct.contract_type AS contract_type,
                 cont.contract_name,
                 unLocal.union_local_id,
                 isnull(unContBenefit.rate_group, '') AS rate_group,
                 unLocal.union_id,
                 unLocal.description AS union_name,
                 unLocal.parent_union,
                 CONVERT(SMALLINT, unLocal.is_non_union) AS is_non_union,
                 COALESCE(hgScheduleOcc.occ_code, '') AS occ_code,
                 COALESCE(hgScheduleOcc.description, '') AS occ_description,
                 iif(isnull(benefit_hourly_scale_rate, 0) != 0, benefit_hourly_scale_rate, iif(isnull(hourly_scale_rate, 0) != 0, hourly_scale_rate, 0)) AS scale_rate,
                 pcGross.work_start_date AS work_start_date,
                 pcGross.work_end_date AS work_end_date,
                 --iif(DATEDIFF(Day, pcGross.work_start_date, pcGross.work_end_date) <> 0, 1, 0) AS is_date_range,
                 --NULL AS work_dates,
                 --iif(tt.timecard_type = 'HRC'
                 --    AND pcGross.work_end_date != pcGross.work_start_date, DATEDIFF(Day, pcGross.work_start_date, pcGross.work_end_date)
                 --                                                                    + 1, COUNT(DISTINCT iif(isnull(pcGross.actual_work_hours, 0) != 0, pcGross.work_start_date, NULL))) AS work_days,
                 isnull(pcGross.actual_work_hours, 0) AS actual_work_hours,
                 iif(tcHeader.rate_units = 'H', isnull(pcGross.g_hours, 0), 0) AS pay_units,
                 iif(payType.description = 'DGA VACATION', 1, 0) AS is_dga_vacation,
                 --iif(tt.timecard_type = 'HRC'
                 --    AND pcGross.work_end_date != pcGross.work_start_date, DATEDIFF(Day, pcGross.work_start_date, pcGross.work_end_date)
                 --                                                                    + 1, iif(isnull(payType.is_fringeable, 0) = 1, pcGross.work_start_date, NULL)) AS pension_days,
                 isnull(ROUND(pcGross.G_Pension_Hours, 1), 0) AS Pension_Hours,
                 iif(isnull(payType.is_fringeable, 0) = 1, isnull(pcGross.g_gross, 0), 0) AS pension_gross,
                 isnull(pcGross.g_gross, 0) AS total_gross,
                 iif(isnull(payType.is_fringeable, 0) = 1, (iif(isnull(benefit_hourly_scale_rate, 0) != 0, benefit_hourly_scale_rate,
                                                                      iif(isnull(hourly_scale_rate, 0) != 0, hourly_scale_rate, 0))
                                                                      *
                                                                                isnull(pcGross.g_pension_hours, 0)), 0) AS scale_gross,tt.timecard_type
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
                                           AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON inv_grp.client_id = cli.client_id
      INNER JOIN Capspay.Cl_Project proj ON inv_grp.project_id = proj.project_id
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON batch.batch_id = tcHeader.batch_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Gross pcGross ON tcHeader.timecard_header_id = pcGross.timecard_header_id
                                                      AND pcGross.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type payType ON pcGross.pay_type_id = payType.pay_type_id
                                                AND payType.is_fringeable = 1
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      INNER JOIN Capspay.Eo_Eor_Employee_Master em ON eor_emp.eor_employee_master_id = em.eor_employee_master_id
      INNER JOIN Capspay.Hg_Schedule_Occupation hgScheduleOcc ON pcGross.schedule_occupation_id = hgScheduleOcc.schedule_occupation_id
      INNER JOIN Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      INNER JOIN Capspay.Hg_Union_Contract unCont ON hgSchedule.union_contract_id = unCont.union_contract_id
      LEFT JOIN  (SELECT union_contract_id,
                         MAX(rate_group) AS rate_group
                  FROM   Capspay.Hg_Union_Contract_Benefit_Group
                  WHERE  is_deleted = 0
			   AND (@P_Rate_Group_From IS NULL OR rate_group IN (SELECT rate_group_id
                                                        FROM   #tmp_rate_group_id))
			   GROUP BY union_contract_id) unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
      INNER JOIN Capspay.Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id
      INNER JOIN Capspay.Hg_Contract cont ON unCont.contract_id = cont.contract_id
      INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      INNER JOIN Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
      WHERE      inv_grp.eor_id = @P_Eor_Id
                 AND (@P_Invoice_Group_From IS NULL
                       OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                           AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                 AND (@P_Invoice_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_From
                           AND inv.invoice_num <= @P_Invoice_To))
                 AND (@P_Batch_To IS NULL
                       OR (batch.batch_id >= @P_Batch_To
                           AND batch.batch_id <= @P_Batch_To))
                 AND (@P_Office IS NULL
                       OR (office.office_id = @P_Office))
                 AND (@P_Client_Id IS NULL
                       OR (cli.client_id IN (SELECT client_id
                                             FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (Proj.project_id IN (SELECT project_id
                                               FROM   #tmp_project_id)))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (inv_grp.pay_date >= @P_Invoice_Date_From
                           AND inv_grp.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Work_Date_From IS NULL
                       OR (pcGross.work_start_date >= @P_Work_Date_From
                           AND pcGross.work_start_date <= @P_Work_Date_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (sheet.pay_date >= @P_Check_Date_From
                           AND sheet.pay_date <= @P_Check_Date_To))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (unLocal.union_local_id IN (SELECT union_local_id
                                                      FROM   #tmp_union_local_id)))
                 AND (@P_Work_State_From IS NULL
                       OR (pcGross.work_state IN  (SELECT work_state_id FROM #tmp_work_state_id)))
                 AND (@P_Rate_Group_From IS NULL
                       OR (unContBenefit.rate_group IN (SELECT rate_group_id
                                                        FROM   #tmp_rate_group_id)))
                 AND (@P_Contract_Id_From IS NULL
                       OR (cont.contract_id IN (SELECT contract_id
                                                FROM   #tmp_contract_id)))
                 AND ((@P_Show_Adjustment = 0
                       AND batch.batch_type != 'Adjustment') -- exclude adjustments 
                       OR (@P_Show_Adjustment = 2
                           AND batch.batch_type = 'Adjustment') -- adjustments only
                       OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                     )
                 AND (inv_grp.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_From IS NOT NULL
                            AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                            OR (@P_Invoice_From IS NOT NULL
                                AND @P_Invoice_From = @P_Invoice_To)
                            OR (@P_Batch_To IS NOT NULL
                                AND @P_Batch_To = @P_Batch_To)))
UNION ALL
SELECT     CASE @P_Aggregate_By
                       WHEN 'Invoice' THEN
                         CONVERT(VARCHAR(50), isnull(inv.invoice_num, 0))
                       WHEN 'Project' THEN
                         isnull(proj.proj_name, '')
                       WHEN 'Rate Group' THEN
                         isnull(unContBenefit.rate_group, '')
                       WHEN 'Venue' THEN
                         isnull(CAST(cli.client_id AS VARCHAR), '')
                       ELSE
                         CONVERT(VARCHAR(50), isnull(inv.invoice_num, ''))
                     END AS aggregate_by,
                 inv.invoice_id idInvoice,
                 tcHeader.eor_employee_id ideor_employee,
                 isnull(em.ssn, '') AS ssn,
                 isnull(sheet.eor_loan_out_corp_id, 0) AS ideor_loan_out_corp,
                 office.process_center_name,
                 sheet.pay_sheet_id,
                 sheet.payee,
                 tcHeader.timecard_header_id,
                 0 AS idTimecard_day,
                 isnull(CONVERT(SMALLINT, payType.is_fringeable), 0) AS is_fringeable_day,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 NULL AS fringe_effective_date,
                 cli.client_id,
                 batch.project_id,
                 tcHeader.project_employee_id,
                 iif(COALESCE(pcGross.expense_date, pcGross.expense_date) > tcHeader.start_of_week, COALESCE(pcGross.expense_date, pcGross.expense_date), tcHeader.start_of_week) AS
                 payroll_end_date,
                 pcGross.schedule_occupation_id,
                 tcHeader.contract_id,
                 ct.contract_type AS contract_type,
                 cont.contract_name,
                 unLocal.union_local_id,
                 isnull(unContBenefit.rate_group, '') AS rate_group,
                 unLocal.union_id,
                 unLocal.description AS union_name,
                 unLocal.parent_union,
                 CONVERT(SMALLINT, unLocal.is_non_union),
                 COALESCE(hgScheduleOcc.occ_code, '') AS occ_code,
                 COALESCE(hgScheduleOcc.description, '') AS occ_description,			  
                 0 AS scale_rate,
                 pcGross.expense_date AS work_start_date,
                 pcGross.expense_date AS work_end_date,
                 --IIF(DATEDIFF(Day, pcGross.expense_date, pcGross.expense_date) <> 0, 1, 0) AS is_date_range,
                 --NULL AS work_dates,
                 --iif(tt.timecard_type = 'HRC'
                 --    AND pcGross.expense_date != pcGross.expense_date, DATEDIFF(Day, pcGross.expense_date, pcGross.expense_date)
                 --                                                                    + 1, NULL) AS work_days,
                 0 AS actual_work_hours,
                 iif(tcHeader.rate_units = 'H', isnull(pcGross.Expense_Quantity, 0), 0) AS pay_units,
                 iif(payType.description = 'DGA VACATION', 1, 0) AS is_dga_vacation,
                 --iif(tt.timecard_type = 'HRC'
                 --    AND pcGross.expense_date != pcGross.expense_date, DATEDIFF(Day, pcGross.expense_date, pcGross.expense_date)
                 --                                                                    + 1, iif(isnull(payType.is_fringeable, 0) = 1, pcGross.expense_date, NULL)) AS pension_days,
                 isnull(ROUND(iif(pcGross.is_fringeable = 1, iif(pcGross.expense_quantity = 0, 1.0, pcGross.expense_quantity), 0), 1), 0) AS Pension_Hours,
                 iif(isnull(payType.is_fringeable, 0) = 1, isnull(pcGross.Expense_Amount, 0), 0) AS pension_gross,
                 isnull(pcGross.Expense_Amount, 0) AS total_gross,
                 iif(isnull(payType.is_fringeable, 0) = 1, (pcGross.Expense_Rate
                                                                      *
                                                                                isnull(isnull(ROUND(iif(pcGross.is_fringeable = 1, iif(pcGross.expense_quantity = 0, 1.0, pcGross.expense_quantity), 0), 1), 0), 0)), 0) AS scale_gross,tt.timecard_type
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
                                           AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON inv_grp.client_id = cli.client_id
      INNER JOIN Capspay.Cl_Project proj ON inv_grp.project_id = proj.project_id
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON batch.batch_id = tcHeader.batch_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Tc_Expense pcGross ON tcHeader.timecard_header_id = pcGross.timecard_header_id
                                                      AND pcGross.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type payType ON pcGross.pay_type_id = payType.pay_type_id
                                                AND payType.is_fringeable = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      INNER JOIN Capspay.Eo_Eor_Employee_Master em ON eor_emp.eor_employee_master_id = em.eor_employee_master_id
      INNER JOIN Capspay.Hg_Schedule_Occupation hgScheduleOcc ON pcGross.schedule_occupation_id = hgScheduleOcc.schedule_occupation_id
      INNER JOIN Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      INNER JOIN Capspay.Hg_Union_Contract unCont ON hgSchedule.union_contract_id = unCont.union_contract_id
      LEFT JOIN  (SELECT union_contract_id,
                         MAX(rate_group) AS rate_group
                  FROM   Capspay.Hg_Union_Contract_Benefit_Group
                  WHERE  is_deleted = 0
			   AND (@P_Rate_Group_From IS NULL OR rate_group IN (SELECT rate_group_id
                                                        FROM   #tmp_rate_group_id))
			   GROUP BY union_contract_id) unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
      INNER JOIN Capspay.Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id
      INNER JOIN Capspay.Hg_Contract cont ON unCont.contract_id = cont.contract_id
      INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      INNER JOIN Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
      WHERE      inv_grp.eor_id = @P_Eor_Id
                 AND (@P_Invoice_Group_From IS NULL
                       OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                           AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                 AND (@P_Invoice_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_From
                           AND inv.invoice_num <= @P_Invoice_To))
                 AND (@P_Batch_To IS NULL
                       OR (batch.batch_id >= @P_Batch_To
                           AND batch.batch_id <= @P_Batch_To))
                 AND (@P_Office IS NULL
                       OR (office.office_id = @P_Office))
                 AND (@P_Client_Id IS NULL
                       OR (cli.client_id IN (SELECT client_id
                                             FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (Proj.project_id IN (SELECT project_id
                                               FROM   #tmp_project_id)))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (inv_grp.pay_date >= @P_Invoice_Date_From
                           AND inv_grp.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Work_Date_From IS NULL
                       OR (pcGross.Expense_Date >= @P_Work_Date_From
                           AND pcGross.Expense_Date <= @P_Work_Date_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (sheet.pay_date >= @P_Check_Date_From
                           AND sheet.pay_date <= @P_Check_Date_To))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (unLocal.union_local_id IN (SELECT union_local_id
                                                      FROM   #tmp_union_local_id)))
                 AND (@P_Work_State_From IS NULL
                       OR (pcGross.work_state IN  (SELECT work_state_id FROM #tmp_work_state_id)))
                 AND (@P_Rate_Group_From IS NULL
                       OR (unContBenefit.rate_group IN (SELECT rate_group_id
                                                        FROM   #tmp_rate_group_id)))
                 AND (@P_Contract_Id_From IS NULL
                       OR (cont.contract_id IN (SELECT contract_id
                                                FROM   #tmp_contract_id)))
                 AND ((@P_Show_Adjustment = 0
                       AND batch.batch_type != 'Adjustment') -- exclude adjustments 
                       OR (@P_Show_Adjustment = 2
                           AND batch.batch_type = 'Adjustment') -- adjustments only
                       OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                     )
                 AND (inv_grp.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_From IS NOT NULL
                            AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                            OR (@P_Invoice_From IS NOT NULL
                                AND @P_Invoice_From = @P_Invoice_To)
                            OR (@P_Batch_To IS NOT NULL
                                AND @P_Batch_To = @P_Batch_To)))
UNION ALL
SELECT     CASE @P_Aggregate_By
                       WHEN 'Invoice' THEN
                         CONVERT(VARCHAR(50), isnull(inv.invoice_num, 0))
                       WHEN 'Project' THEN
                         isnull(proj.proj_name, '')
                       WHEN 'Rate Group' THEN
                         isnull(unContBenefit.rate_group, '')
                       WHEN 'Venue' THEN
                         isnull(CAST(cli.client_id AS VARCHAR), '')
                       ELSE
                         CONVERT(VARCHAR(50), isnull(inv.invoice_num, ''))
                     END AS aggregate_by,
                 inv.invoice_id idInvoice,
                 tcHeader.eor_employee_id ideor_employee,
                 isnull(em.ssn, '') AS ssn,
                 isnull(sheet.eor_loan_out_corp_id, 0) AS ideor_loan_out_corp,
                 office.process_center_name,
                 sheet.pay_sheet_id,
                 sheet.payee,
                 tcHeader.timecard_header_id,
                 0 AS idTimecard_day,
                 isnull(CONVERT(SMALLINT, payType.is_fringeable), 0) AS is_fringeable_day,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 NULL AS fringe_effective_date,
                 cli.client_id,
                 batch.project_id,
                 tcHeader.project_employee_id,
                 iif(COALESCE(pcGross.Other_Pay_Date, pcGross.Other_Pay_Date) > tcHeader.start_of_week, COALESCE(pcGross.Other_Pay_Date, pcGross.Other_Pay_Date), tcHeader.start_of_week) AS
                 payroll_end_date,
                 pcGross.schedule_occupation_id,
                 tcheader.contract_id,
                 ct.contract_type AS contract_type,
                 cont.contract_name,
                 unLocal.union_local_id,
                 isnull(unContBenefit.rate_group, '') AS rate_group,
                 unLocal.union_id,
                 unLocal.description AS union_name,
                 unLocal.parent_union,
                 CONVERT(SMALLINT, unLocal.is_non_union),
                 COALESCE(hgScheduleOcc.occ_code, '') AS occ_code,
                 COALESCE(hgScheduleOcc.description, '') AS occ_description,
                 0 AS scale_rate,
                 pcGross.Other_Pay_Date AS work_start_date,
                 pcGross.Other_Pay_Date AS work_end_date,
                 --IIF(DATEDIFF(Day, pcGross.Other_Pay_Date, pcGross.Other_Pay_Date) <> 0, 1, 0) AS is_date_range,
                 --NULL AS work_dates,
                 --iif(tt.timecard_type = 'HRC'
                 --    AND pcGross.Other_Pay_Date != pcGross.Other_Pay_Date, DATEDIFF(Day, pcGross.Other_Pay_Date, pcGross.Other_Pay_Date)
                 --                                                                    + 1, NULL) AS work_days,
                 0 AS actual_work_hours,
                 iif(tcHeader.rate_units = 'H', isnull(pcGross.Other_Pay_Total_Gross, 0), 0) AS pay_units,
                 iif(payType.description = 'DGA VACATION', 1, 0) AS is_dga_vacation,
                 --iif(tt.timecard_type = 'HRC'
                 --    AND pcGross.Other_Pay_Date != pcGross.Other_Pay_Date, DATEDIFF(Day, pcGross.Other_Pay_Date, pcGross.Other_Pay_Date)
                 --                                                                    + 1, iif(isnull(payType.is_fringeable, 0) = 1, pcGross.Other_Pay_Date, NULL)) AS pension_days,
                 isnull(ROUND(iif(pcGross.is_fringeable = 1, iif(pcGross.other_pay_quantity = 0, 1.0, pcGross.other_pay_quantity), 0), 1), 0) AS Pension_Hours,
                 iif(isnull(payType.is_fringeable, 0) = 1, isnull(pcGross.Other_Pay_Total_Gross, 0), 0) AS pension_gross,
                 isnull(pcGross.Other_Pay_Total_Gross, 0) AS total_gross,
                 iif(isnull(payType.is_fringeable, 0) = 1, (pcGross.Other_Pay_Rate
                                                                      *
                                                                                isnull(iif(pcGross.is_fringeable = 1, iif(pcGross.other_pay_quantity = 0, 1.0, pcGross.other_pay_quantity), 0), 0)), 0) AS scale_gross,tt.timecard_type
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
                                           AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON inv_grp.client_id = cli.client_id
      INNER JOIN Capspay.Cl_Project proj ON inv_grp.project_id = proj.project_id
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON batch.batch_id = tcHeader.batch_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Tc_Other_Pay pcGross ON tcHeader.timecard_header_id = pcGross.timecard_header_id
                                                      AND pcGross.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type payType ON pcGross.pay_type_id = payType.pay_type_id
                                                AND payType.is_fringeable = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      INNER JOIN Capspay.Eo_Eor_Employee_Master em ON eor_emp.eor_employee_master_id = em.eor_employee_master_id
      INNER JOIN Capspay.Hg_Schedule_Occupation hgScheduleOcc ON pcGross.schedule_occupation_id = hgScheduleOcc.schedule_occupation_id
      INNER JOIN Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      INNER JOIN Capspay.Hg_Union_Contract unCont ON hgSchedule.union_contract_id = unCont.union_contract_id
      LEFT JOIN  (SELECT union_contract_id,
                         MAX(rate_group) AS rate_group
                  FROM   Capspay.Hg_Union_Contract_Benefit_Group
                  WHERE  is_deleted = 0
			   AND (@P_Rate_Group_From IS NULL OR rate_group IN (SELECT rate_group_id
                                                        FROM   #tmp_rate_group_id))
			   GROUP BY union_contract_id) unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
      INNER JOIN Capspay.Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id
      INNER JOIN Capspay.Hg_Contract cont ON unCont.contract_id = cont.contract_id
      INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      INNER JOIN Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
      WHERE      inv_grp.eor_id = @P_Eor_Id
                 AND (@P_Invoice_Group_From IS NULL
                       OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                           AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                 AND (@P_Invoice_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_From
                           AND inv.invoice_num <= @P_Invoice_To))
                 AND (@P_Batch_To IS NULL
                       OR (batch.batch_id >= @P_Batch_To
                           AND batch.batch_id <= @P_Batch_To))
                 AND (@P_Office IS NULL
                       OR (office.office_id = @P_Office))
                 AND (@P_Client_Id IS NULL
                       OR (cli.client_id IN (SELECT client_id
                                             FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (Proj.project_id IN (SELECT project_id
                                               FROM   #tmp_project_id)))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (inv_grp.pay_date >= @P_Invoice_Date_From
                           AND inv_grp.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Work_Date_From IS NULL
                       OR (pcGross.Other_Pay_Date >= @P_Work_Date_From
                           AND pcGross.Other_Pay_Date <= @P_Work_Date_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (sheet.pay_date >= @P_Check_Date_From
                           AND sheet.pay_date <= @P_Check_Date_To))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (unLocal.union_local_id IN (SELECT union_local_id
                                                      FROM   #tmp_union_local_id)))
                 AND (@P_Work_State_From IS NULL
                       OR (pcGross.work_state IN  (SELECT work_state_id FROM #tmp_work_state_id)))
                 AND (@P_Rate_Group_From IS NULL
                       OR (unContBenefit.rate_group IN (SELECT rate_group_id
                                                        FROM   #tmp_rate_group_id)))
                 AND (@P_Contract_Id_From IS NULL
                       OR (cont.contract_id IN (SELECT contract_id
                                                FROM   #tmp_contract_id)))
                 AND ((@P_Show_Adjustment = 0
                       AND batch.batch_type != 'Adjustment') -- exclude adjustments 
                       OR (@P_Show_Adjustment = 2
                           AND batch.batch_type = 'Adjustment') -- adjustments only
                       OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                     )
                 AND (inv_grp.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_From IS NOT NULL
                            AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                            OR (@P_Invoice_From IS NOT NULL
                                AND @P_Invoice_From = @P_Invoice_To)
                            OR (@P_Batch_To IS NOT NULL
                                AND @P_Batch_To = @P_Batch_To)))) AS a
      GROUP      BY
        timecard_header_id,
        idTimecard_day,
        is_negative,
        union_id,
        union_local_id,
        contract_id,
        schedule_occupation_id,
        is_dga_vacation
      UNION ALL
      SELECT     MAX(CASE @P_Aggregate_By
                       WHEN 'Invoice' THEN
                         CONVERT(VARCHAR(20), isnull(inv.invoice_num, ''))
                       WHEN 'Project' THEN
                         isnull(proj.proj_name, '')
                       WHEN 'Rate Group' THEN
                         isnull(unContBenefit.rate_group, '')
                       --		 SPACE(20)
                       WHEN 'Venue' THEN
                         isnull(CAST(cli.client_id AS VARCHAR), '')
                       ELSE
                         CONVERT(VARCHAR(20), isnull(inv.invoice_num, ''))
                     END) AS aggregate_by,
                 MAX(inv.invoice_id) idInvoice,
                 MAX(eor_emp.eor_employee_id) ideor_employee,
                 MAX(isnull(em.ssn, '')) AS ssn,
                 MAX(isnull(sheet.eor_loan_out_corp_id, 0)) AS ideor_loan_out_corp,
                 MAX(office.process_center_name),
                 MAX(sheet.pay_sheet_id),
                 MAX(sheet.payee),
                 MAX(tcHeader.timecard_header_id),
                 isnull(pcGross.timecard_day_id, 0) AS idTimecard_day,
                 MAX(isnull(CONVERT(SMALLINT, payType.is_fringeable), 0)) AS is_fringeable_day,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 NULL AS fringe_effective_date,
                 MAX(cli.client_id),
                 MAX(batch.project_id),
                 MAX(pcGross.project_employee_id),
                 MAX(iif(COALESCE(pcGross.work_end_date, pcGross.work_start_date) > tcHeader.start_of_week, COALESCE(pcGross.work_end_date, pcGross.work_start_date), tcHeader.start_of_week)) AS
                 payroll_end_date,
                 pcGross.schedule_occupation_id,
                 MAX(pcGross.contract_id),
                 MAX(ct.contract_type),
                 MAX(cont.contract_name),
                 unLocal.union_local_id,
                 MIN(isnull(unContBenefit.rate_group, '')) AS rate_group,
                 unLocal.union_id,
                 MAX(unLocal.description) AS union_name,
                 MAX(unLocal.parent_union),
                 MAX(CONVERT(SMALLINT, unLocal.is_non_union)),
                 MAX(COALESCE(hgScheduleOcc.occ_code, '')) AS occ_code,
                 MAX(COALESCE(hgScheduleOcc.description, '')) AS occ_description,
                 MAX(iif(isnull(benefit_hourly_scale_rate, 0) != 0, benefit_hourly_scale_rate, iif(isnull(hourly_scale_rate, 0) != 0, hourly_scale_rate, 0))) AS scale_rate,
                 MIN(pcGross.work_start_date) AS work_start_date,
                 MAX(pcGross.work_end_date) AS work_end_date,
                 iif(DATEDIFF(Day, MIN(pcGross.work_start_date), MAX(pcGross.work_end_date)) <> 0, 1, 0) AS is_date_range,
                 NULL AS work_dates,
                 iif(MAX(tt.timecard_type) = 'HRC'
                     AND MAX(pcGross.work_end_date) != MIN(pcGross.work_start_date), DATEDIFF(Day, MIN(pcGross.work_start_date), MAX(pcGross.work_end_date))
                                                                                     + 1, COUNT(DISTINCT iif(isnull(pcGross.actual_work_hours, 0) != 0, pcGross.work_start_date, NULL))) AS work_days,
                 SUM(isnull(pcGross.actual_work_hours, 0)) AS actual_work_hours,
                 SUM(iif(tcHeader.rate_units = 'H', isnull(pcGross.g_hours, 0), 0)) AS pay_units,
                 iif(payType.description = 'DGA VACATION', 1, 0) AS is_dga_vacation,
                 iif(MAX(tt.timecard_type) = 'HRC'
                     AND MAX(pcGross.work_end_date) != MIN(pcGross.work_start_date), DATEDIFF(Day, MIN(pcGross.work_start_date), MAX(pcGross.work_end_date))
                                                                                     + 1, COUNT(DISTINCT iif(isnull(payType.is_fringeable, 0) = 1, pcGross.work_start_date, NULL))) AS pension_days,
                 SUM(isnull(ROUND(pcGross.g_pension_hours, 1), 0)) AS Pension_Hours,
                 SUM(iif(isnull(payType.is_fringeable, 0) = 1, isnull(pcGross.g_gross, 0), 0)) AS pension_gross,
                 SUM(isnull(pcGross.g_gross, 0)) AS total_gross,
                 ROUND(SUM(iif(isnull(payType.is_fringeable, 0) = 1, (iif(isnull(benefit_hourly_scale_rate, 0) != 0, benefit_hourly_scale_rate,
                                                                      iif(isnull(hourly_scale_rate, 0) != 0, hourly_scale_rate, 0))
                                                                      *
                                                                                isnull(pcGross.g_pension_hours, 0)), 0)), 2, 1) AS scale_gross
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
                                           AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON inv_grp.client_id = cli.client_id
      INNER JOIN Capspay.Cl_Project proj ON inv_grp.project_id = proj.project_id
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON tcHeader.batch_id = batch.batch_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Gross pcGross ON tcHeader.timecard_header_id = pcGross.timecard_header_id
                                                      AND pcGross.is_deleted = 0
      INNER JOIN (SELECT DISTINCT
                         timecard_header_id
                  FROM   Capspay.Tc_Timecard_Deduction
                  WHERE  is_deleted = 0
                         AND deduction_type_id IN (535, 644, 755, 1166,
                                                   1167, 1201, 1213, 1229,
                                                   1235, 1277)) AS tcd ON tcd.timecard_header_id = tcHeader.timecard_header_id
      INNER JOIN Capspay.Pr_Pay_Type payType ON pcGross.pay_type_id = payType.pay_type_id
                                                AND payType.is_fringeable = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      INNER JOIN Capspay.Eo_Eor_Employee_Master em ON eor_emp.eor_employee_master_id = em.eor_employee_master_id
      INNER JOIN Capspay.Hg_Schedule_Occupation hgScheduleOcc ON pcGross.schedule_occupation_id = hgScheduleOcc.schedule_occupation_id
      INNER JOIN Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      INNER JOIN Capspay.Hg_Union_Contract unCont ON hgSchedule.union_contract_id = unCont.union_contract_id
      LEFT JOIN  (SELECT union_contract_id,
                         MAX(rate_group) AS rate_group
                  FROM   Capspay.Hg_Union_Contract_Benefit_Group
                  WHERE  is_deleted = 0
			   AND (@P_Rate_Group_From IS NULL OR rate_group IN (SELECT rate_group_id
                                                        FROM   #tmp_rate_group_id))
			   GROUP BY union_contract_id) unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
      INNER JOIN Capspay.Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id
      INNER JOIN Capspay.Hg_Contract cont ON unCont.contract_id = cont.contract_id
      INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      INNER JOIN Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
      WHERE      inv_grp.eor_id = @P_Eor_Id
                 AND (@P_Invoice_Group_From IS NULL
                       OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                           AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                 AND (@P_Invoice_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_From
                           AND inv.invoice_num <= @P_Invoice_To))
                 AND (@P_Batch_To IS NULL
                       OR (batch.batch_id >= @P_Batch_To
                           AND batch.batch_id <= @P_Batch_To))
                 AND (@P_Office IS NULL
                       OR (office.office_id = @P_Office))
                 AND (@P_Client_Id IS NULL
                       OR (cli.client_id IN (SELECT client_id
                                             FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (Proj.project_id IN (SELECT project_id
                                               FROM   #tmp_project_id)))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (inv_grp.pay_date >= @P_Invoice_Date_From
                           AND inv_grp.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Work_Date_From IS NULL
                       OR (pcGross.work_start_date >= @P_Work_Date_From
                           AND pcGross.work_start_date <= @P_Work_Date_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (sheet.pay_date >= @P_Check_Date_From
                           AND sheet.pay_date <= @P_Check_Date_To))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (unLocal.union_local_id IN (SELECT union_local_id
                                                      FROM   #tmp_union_local_id)))
                 AND (@P_Work_State_From IS NULL
                       OR (pcGross.work_state IN  (SELECT work_state_id FROM #tmp_work_state_id)))
                 AND (@P_Rate_Group_From IS NULL
                       OR (unContBenefit.rate_group IN (SELECT rate_group_id
                                                        FROM   #tmp_rate_group_id)))
                 AND (@P_Contract_Id_From IS NULL
                       OR (cont.contract_id IN (SELECT contract_id
                                                FROM   #tmp_contract_id)))
                 AND ((@P_Show_Adjustment = 0
                       AND batch.batch_type != 'Adjustment') -- exclude adjustments 
                       OR (@P_Show_Adjustment = 2
                           AND batch.batch_type = 'Adjustment') -- adjustments only
                       OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                     )
                 AND (inv_grp.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_From IS NOT NULL
                            AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                            OR (@P_Invoice_From IS NOT NULL
                                AND @P_Invoice_From = @P_Invoice_To)
                            OR (@P_Batch_To IS NOT NULL
                                AND @P_Batch_To = @P_Batch_To)))
      GROUP      BY
        tcHeader.timecard_header_id,
        isnull(pcGross.timecard_day_id, 0),
        isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0),
        unLocal.union_local_id,
        unLocal.union_id,
        unCont.contract_id,
        pcGross.schedule_occupation_id,
        iif(payType.description = 'DGA VACATION', 1, 0);

      -- begin patch 2016-08-30: doubling when multiple rate groups span work dates 
      IF OBJECT_ID('tempdb..#generic_union_keys_patch') IS NOT NULL
        DROP TABLE #generic_union_keys_patch

      CREATE TABLE #generic_union_keys_patch
        (
           ideor_employee       BIGINT,
           idtimecard_header    BIGINT,
           idtimecard_day       BIGINT,
           idscheduleoccupation BIGINT,
           idclient             BIGINT,
           benefit_group        VARCHAR(50),
           benefit_grp_id       VARCHAR(20),
           rate_group           VARCHAR(20),
           benefit_union_code   VARCHAR(50),
           parent_union         VARCHAR(50),
           is_negative          SMALLINT,
           idunionlocal         BIGINT,
           idcontract           BIGINT,
           is_dga_vacation      SMALLINT
        );

      CREATE INDEX Idx_generic_union_keys_patch
        ON #generic_union_keys_patch (idtimecard_header, idtimecard_day, idscheduleoccupation);

      INSERT INTO #generic_union_keys_patch
                  (ideor_employee,
                   idtimecard_header,
                   idtimecard_day,
                   is_negative,
                   idunionlocal,
                   idcontract,
                   idscheduleoccupation,
                   idclient,
                   rate_group,
                   is_dga_vacation)
      SELECT     MAX(tcHeader.eor_employee_id) ideor_employee,
                 MAX(tcHeader.timecard_header_id),
                 isnull(pcGross.timecard_day_id, 0) AS idTimecard_day,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 MAX(pcGross.union_local_id),
                 MAX(pcGross.contract_id),
                 pcGross.schedule_occupation_id,
                 MAX(cli.client_id),
                 MIN(isnull(unContBenefit.rate_group, '')) AS rate_group,
                 iif(payType.description = 'DGA VACATION', 1, 0) AS is_dga_vacation
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
                                           AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON inv_grp.client_id = cli.client_id
      INNER JOIN Capspay.Cl_Project proj ON inv_grp.project_id = proj.project_id
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON batch.batch_id = tcHeader.batch_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Gross pcGross ON tcHeader.timecard_header_id = pcGross.timecard_header_id
                                                      AND pcGross.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type payType ON pcGross.pay_type_id = payType.pay_type_id
                                                AND payType.is_fringeable = 1
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      INNER JOIN Capspay.Eo_Eor_Employee_Master em ON eor_emp.eor_employee_master_id = em.eor_employee_master_id
      INNER JOIN Capspay.Hg_Schedule_Occupation hgScheduleOcc ON pcGross.schedule_occupation_id = hgScheduleOcc.schedule_occupation_id
      INNER JOIN Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      INNER JOIN Capspay.Hg_Union_Contract unCont ON hgSchedule.union_contract_id = unCont.union_contract_id
      LEFT JOIN  (SELECT union_contract_id,
                         MAX(rate_group) AS rate_group
                  FROM   Capspay.Hg_Union_Contract_Benefit_Group
                  WHERE  is_deleted = 0
			   AND (@P_Rate_Group_From IS NULL OR rate_group IN (SELECT rate_group_id
                                                        FROM   #tmp_rate_group_id))
			   GROUP BY union_contract_id) unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
      INNER JOIN Capspay.Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id
      INNER JOIN Capspay.Hg_Contract cont ON unCont.contract_id = cont.contract_id
      INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      INNER JOIN Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
      WHERE      inv_grp.eor_id = @P_Eor_Id
                 AND (@P_Invoice_Group_From IS NULL
                       OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                           AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                 AND (@P_Invoice_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_From
                           AND inv.invoice_num <= @P_Invoice_To))
                 AND (@P_Batch_To IS NULL
                       OR (batch.batch_id >= @P_Batch_To
                           AND batch.batch_id <= @P_Batch_To))
                 AND (@P_Office IS NULL
                       OR (office.office_id = @P_Office))
                 AND (@P_Client_Id IS NULL
                       OR (cli.client_id IN (SELECT client_id
                                             FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (Proj.project_id IN (SELECT project_id
                                               FROM   #tmp_project_id)))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (inv_grp.pay_date >= @P_Invoice_Date_From
                           AND inv_grp.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Work_Date_From IS NULL
                       OR (pcGross.work_start_date >= @P_Work_Date_From
                           AND pcGross.work_start_date <= @P_Work_Date_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (sheet.pay_date >= @P_Check_Date_From
                           AND sheet.pay_date <= @P_Check_Date_To))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (unLocal.union_local_id IN (SELECT union_local_id
                                                      FROM   #tmp_union_local_id)))
                 AND (@P_Work_State_From IS NULL
                       OR (pcGross.work_state IN  (SELECT work_state_id FROM #tmp_work_state_id)))
                 AND (@P_Rate_Group_From IS NULL
                       OR (unContBenefit.rate_group IN (SELECT rate_group_id
                                                        FROM   #tmp_rate_group_id)))
                 AND (@P_Contract_Id_From IS NULL
                       OR (cont.contract_id IN (SELECT contract_id
                                                FROM   #tmp_contract_id)))
                 AND ((@P_Show_Adjustment = 0
                       AND batch.batch_type != 'Adjustment') -- exclude adjustments 
                       OR (@P_Show_Adjustment = 2
                           AND batch.batch_type = 'Adjustment') -- adjustments only
                       OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                     )
                 AND (inv_grp.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_From IS NOT NULL
                            AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                            OR (@P_Invoice_From IS NOT NULL
                                AND @P_Invoice_From = @P_Invoice_To)
                            OR (@P_Batch_To IS NOT NULL
                                AND @P_Batch_To = @P_Batch_To)))
      GROUP      BY
        tcHeader.timecard_header_id,
        isnull(pcGross.timecard_day_id, 0),
        isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0),
        unLocal.union_local_id,
        unCont.contract_id,
        pcGross.schedule_occupation_id,
        iif(payType.description = 'DGA VACATION', 1, 0)
      UNION ALL
      SELECT     MAX(eor_emp.eor_employee_id) ideor_employee,
                 MAX(tcHeader.timecard_header_id),
                 isnull(pcGross.timecard_day_id, 0) AS idTimecard_day,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 MAX(pcGross.union_local_id),
                 MAX(pcGross.contract_id),
                 pcGross.schedule_occupation_id,
                 MAX(cli.client_id),
                 MIN(isnull(unContBenefit.rate_group, '')) AS rate_group,
                 iif(payType.description = 'DGA VACATION', 1, 0) AS is_dga_vacation
      FROM       Capspay.Pr_Invoice_Group inv_grp
      INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
                                           AND inv_grp.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON inv_grp.client_id = cli.client_id
      INNER JOIN Capspay.Cl_Project proj ON inv_grp.project_id = proj.project_id
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON tcHeader.batch_id = batch.batch_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Gross pcGross ON tcHeader.timecard_header_id = pcGross.timecard_header_id
                                                      AND pcGross.is_deleted = 0
      INNER JOIN (SELECT DISTINCT
                         timecard_header_id
                  FROM   Capspay.Tc_Timecard_Deduction
                  WHERE  is_deleted = 0
                         AND deduction_type_id IN (535, 644, 755, 1166,
                                                   1167, 1201, 1213, 1229,
                                                   1235, 1277)) AS tcd ON tcd.timecard_header_id = tcHeader.timecard_header_id
      INNER JOIN Capspay.Pr_Pay_Type payType ON pcGross.pay_type_id = payType.pay_type_id
                                                AND payType.is_fringeable = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
      INNER JOIN Capspay.Eo_Eor_Employee_Master em ON eor_emp.eor_employee_master_id = em.eor_employee_master_id
      INNER JOIN Capspay.Hg_Schedule_Occupation hgScheduleOcc ON pcGross.schedule_occupation_id = hgScheduleOcc.schedule_occupation_id
      INNER JOIN Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      INNER JOIN Capspay.Hg_Union_Contract unCont ON hgSchedule.union_contract_id = unCont.union_contract_id
      LEFT JOIN  (SELECT union_contract_id,
                         MAX(rate_group) AS rate_group
                  FROM   Capspay.Hg_Union_Contract_Benefit_Group
                  WHERE  is_deleted = 0
			   AND (@P_Rate_Group_From IS NULL OR rate_group IN (SELECT rate_group_id
                                                        FROM   #tmp_rate_group_id))
			   GROUP BY union_contract_id) unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
      INNER JOIN Capspay.Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id
      INNER JOIN Capspay.Hg_Contract cont ON unCont.contract_id = cont.contract_id
      INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      INNER JOIN Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
      WHERE      inv_grp.eor_id = @P_Eor_Id
                 AND (@P_Invoice_Group_From IS NULL
                       OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                           AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                 AND (@P_Invoice_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_From
                           AND inv.invoice_num <= @P_Invoice_To))
                 AND (@P_Batch_To IS NULL
                       OR (batch.batch_id >= @P_Batch_To
                           AND batch.batch_id <= @P_Batch_To))
                 AND (@P_Office IS NULL
                       OR (office.office_id = @P_Office))
                 AND (@P_Client_Id IS NULL
                       OR (cli.client_id IN (SELECT client_id
                                             FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (Proj.project_id IN (SELECT project_id
                                               FROM   #tmp_project_id)))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (inv_grp.pay_date >= @P_Invoice_Date_From
                           AND inv_grp.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Work_Date_From IS NULL
                       OR (pcGross.work_start_date >= @P_Work_Date_From
                           AND pcGross.work_start_date <= @P_Work_Date_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (sheet.pay_date >= @P_Check_Date_From
                           AND sheet.pay_date <= @P_Check_Date_To))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (unLocal.union_local_id IN (SELECT union_local_id
                                                      FROM   #tmp_union_local_id)))
                 AND (@P_Work_State_From IS NULL
                       OR (pcGross.work_state IN  (SELECT work_state_id FROM #tmp_work_state_id)))
                 AND (@P_Rate_Group_From IS NULL
                       OR (unContBenefit.rate_group IN (SELECT rate_group_id
                                                        FROM   #tmp_rate_group_id)))
                 AND (@P_Contract_Id_From IS NULL
                       OR (cont.contract_id IN (SELECT contract_id
                                                FROM   #tmp_contract_id)))
                 AND ((@P_Show_Adjustment = 0
                       AND batch.batch_type != 'Adjustment') -- exclude adjustments 
                       OR (@P_Show_Adjustment = 2
                           AND batch.batch_type = 'Adjustment') -- adjustments only
                       OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                     )
                 AND (inv_grp.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_From IS NOT NULL
                            AND @P_Invoice_Group_From = @P_Invoice_Group_To)
                            OR (@P_Invoice_From IS NOT NULL
                                AND @P_Invoice_From = @P_Invoice_To)
                            OR (@P_Batch_To IS NOT NULL
                                AND @P_Batch_To = @P_Batch_To)))
      GROUP      BY
        tcHeader.timecard_header_id,
        isnull(pcGross.timecard_day_id, 0),
        isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0),
        unLocal.union_local_id,
        unCont.contract_id,
        pcGross.schedule_occupation_id,
        iif(payType.description = 'DGA VACATION', 1, 0);

      -- end patch 2016-08-30: doubling when multiple rate groups span work dates 
      --
      -- 	header keys
      --
      INSERT #generic_keys
      SELECT aggregate_by,
             idinvoice,
             ideor_employee,
             ssn,
             ideor_loan_out_corp,
             idpay_sheet,
             idclient,
             idtimecard_header,
             isnull(MAX(idtimecard_day), 0) AS idTimecard_day,
             MAX(CONVERT(SMALLINT, is_date_range)) AS is_date_range,
             MAX(payroll_end_date) AS payroll_end_date,
             MAX(idunionlocal) AS idUnionLocal,
             MAX(idcontract) AS idContract,
             idscheduleoccupation AS idScheduleOccupation
      FROM   #generic_union_keys
      GROUP  BY
        aggregate_by,
        idinvoice,
        ideor_employee,idscheduleoccupation,
        ssn,
        ideor_loan_out_corp,
        idpay_sheet,
        idclient,
        idtimecard_header

      --ORDER BY NULL;
      --
      -- 	header keys (union deductions)
      --
      INSERT #generic_keys_union_ded
      SELECT aggregate_by,
             idinvoice,
             ideor_employee,
             ssn,
             ideor_loan_out_corp,
             idpay_sheet,
             idclient,
             idtimecard_header,
             idunionlocal,
             idcontract,
             isnull(MAX(idtimecard_day), 0) AS idTimecard_day,
             MAX(CONVERT(SMALLINT, is_date_range)) AS is_date_range,
             MAX(payroll_end_date) AS payroll_end_date,
             idscheduleoccupation AS idScheduleOccupation
      FROM   #generic_union_keys
      GROUP  BY
        aggregate_by,
        idinvoice,
        ideor_employee,
        ssn,
        ideor_loan_out_corp,idscheduleoccupation,
        idpay_sheet,
        idclient,
        idtimecard_header,
        idunionlocal,
        idcontract

      --ORDER BY NULL;
      --
      -- 	header keys (non-union deductions)
      --
      INSERT #generic_keys_ded
      SELECT aggregate_by,
             idinvoice,
             ideor_employee,
             ssn,
             ideor_loan_out_corp,
             idpay_sheet,
             idclient,
             idtimecard_header,
             idunionlocal,
             idcontract,
             isnull(MAX(idtimecard_day), 0) AS idTimecard_day,
             MAX(is_date_range) AS is_date_range,
             MAX(payroll_end_date) AS payroll_end_date,
             idscheduleoccupation AS idScheduleOccupation
      FROM   #generic_keys
      GROUP  BY
        aggregate_by,
        idinvoice,
        ideor_employee,
        ssn,
        ideor_loan_out_corp,idscheduleoccupation,
        idpay_sheet,
        idclient,
        idtimecard_header,
        idunionlocal,
        idcontract

      --ORDER BY NULL;
      --
      --	---------------------------
      -- 	transaction details
      --	---------------------------
      --
      --	fringe detail
      --
      INSERT INTO #tmptx
                  (aggregate_by,
                   idinvoice,
                   ideor_employee,
                   ssn,
                   ideor_loan_out_corp,
                   idpay_sheet,
                   idtimecard_header,
                   idtimecard_day,
                   txtype,
                   idcontract,
                   idscheduleoccupation,
                   fringe_sub_type,
                   fringe_effective_date,
                   is_negative,
                   payroll_end_date,
                   idunionlocal,
                   union_id,
                   union_name,
                   parent_union,
                   non_union,
                   rate_group,
                   benefit_union_code,
                   fringe_type,
                   fringe_description,
                   is_holiday,
                   is_vacation,
                   is_pension,
                   is_welfare,
                   is_annuity,
                   is_iap,
                   is_401k,
                   is_dues,
                   is_dga_vacation,
                   contract_type,
                   contract_name,
                   occ_code,
                   occ_description,
                   fringe_rate,
                   display_rate,
                   display_rate_type,
                   calc_by,
                   multiplier_code,
                   fringe_multiplier_desc,
                   pay_rate,
                   fringe_quantity,
                   fringe_amount,
                   benefit_group,
                   benefit_grp_id)
      SELECT     MAX(generic_keys.aggregate_by),
                 MAX(generic_keys.idinvoice),
                 MAX(generic_keys.ideor_employee),
                 MAX(generic_keys.ssn),
                 MAX(generic_keys.ideor_loan_out_corp),
                 MAX(tcHeader.pay_sheet_id),
                 tcHeader.timecard_header_id,
                 billing.timecard_day_id,
                 'F' AS TxType,-- Fringe or Union Deduction
                 unCont.contract_id,
                 COALESCE(billing.schedule_occupation_id, tcDay.schedule_occupation_id) AS idScheduleOccupation,
                 MAX(frType.fringe_sub_type),
                 MAX([CapsPay].[fn_get_fringe_effective_date](billing.fr_fringe_line_id, tcDay.g_date)) AS fringe_effective_date,
                 -- MAX(billing.fringe_effective_date),
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 MAX(Capspay.fn_greatestdate(tcDay.g_date, Capspay.fn_greatestdate(tcHeader.start_of_week, Capspay.fn_greatestdate(tcHeader.start_of_week, generic_keys.payroll_end_date)))) AS
                 payroll_end_date,
                 unLocal.union_local_id,
                 MAX(unLocal.union_id),
                 MAX(unLocal.description) AS union_name,
                 MAX(unLocal.parent_union),
                 MAX(CONVERT(SMALLINT, unLocal.is_non_union)),
                 MIN(unContBenefit.rate_group),
                 -- SPACE(20) AS benefit_union_code,
                 MIN(unContBenefit.union_code) AS benefit_union_code,
                 MAX(iif(frType.is_401k = 1, '401K', frType.fringe_type)) AS fringe_type,
                 MAX(frType.description) AS fringe_description,
                 MAX(CONVERT(SMALLINT, frType.is_holiday)),
                 MAX(CONVERT(SMALLINT, frType.is_vacation)),
                 MAX(CONVERT(SMALLINT, frType.is_pension)),
                 MAX(CONVERT(SMALLINT, frType.is_welfare)),
                 MAX(CONVERT(SMALLINT, frType.is_annuity)),
                 MAX(CASE
                       WHEN frType.fringe_sub_type LIKE '%IAP%' THEN
                         1
                       ELSE
                         0
                     END) AS is_iap,
                 MAX(CONVERT(SMALLINT, frType.is_401k)),
                 0 AS is_dues,
                 MAX(iif((frLine.is_incl_vacation = 1
                          AND is_incl_holiday = 0
                          AND is_incl_gross = 0), 1, 0)) AS is_dga_vacation,
                 MAX(ct.contract_type),
                 MAX(cont.contract_name),
                 MAX(hgScheduleOcc.occ_code) AS occ_code,
                 MAX(hgScheduleOcc.description) AS occ_description,
                 MAX(billing.fringe_rate),
                 MAX(CASE
                       WHEN billing.calc_by = '%' THEN
                         (billing.fringe_rate * 100)
                       ELSE
                         billing.fringe_rate
                     END) AS display_rate,
                 MAX(isnull(lu.description, billing.calc_by)) AS display_rate_type,
                 MAX(billing.calc_by),
                 MAX(billing.multiplier_code),
                 MAX(isnull(mlu.description, billing.multiplier_code)) AS fringe_multiplier_desc,
                 MAX(iif(tcDay.hourly_pay_rate = 0, isnull(tcDay.pay_rate, 0), tcDay.hourly_pay_rate)) AS pay_rate,
                 SUM(isnull(billing.fringe_quantity, 0)) AS fringe_quantity,
                 SUM(isnull(billing.fringe_amount, 0)) AS fringe_amount,
                 -- MAX(BenefitGroup.benefit_group),
                 SPACE(20) AS benefit_group,
                 MAX(cbg.benefit_grp_id)
      FROM       #generic_keys generic_keys
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON generic_keys.idtimecard_header = tcHeader.timecard_header_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe billing ON tcHeader.timecard_header_id = billing.timecard_header_id
                                              AND billing.Schedule_Occupation_Id=generic_keys.idscheduleoccupation
									 AND billing.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Day tcDay ON billing.timecard_header_id = tcDay.timecard_header_id
                                                  AND billing.timecard_day_id = tcDay.timecard_day_id
                                                  AND tcDay.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON billing.fr_fringe_line_id = frLine.fr_fringe_line_id
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
      INNER JOIN Capspay.Hg_Schedule_Occupation hgScheduleOcc ON COALESCE(billing.schedule_occupation_id, tcDay.schedule_occupation_id, generic_keys.idscheduleoccupation) =
                                                                 hgScheduleOcc.schedule_occupation_id
      INNER JOIN Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      INNER JOIN Capspay.Hg_Union_Contract unCont ON hgSchedule.union_contract_id = unCont.union_contract_id
      INNER JOIN Capspay.Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id
      INNER JOIN Capspay.Hg_Contract cont ON unCont.contract_id = cont.contract_id
      INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      LEFT JOIN  Capspay.Cl_Client_Benefit_Grp cbg ON generic_keys.idclient = cbg.client_id
                                                      AND cbg.benefit_group_id = @Swgv_Idbenefit_Group
                                                      AND cbg.is_deleted = 0
      LEFT JOIN  (SELECT union_contract_id,
                         MAX(rate_group) AS rate_group,
                         union_code,
                         benefit_group_id
                  FROM   Capspay.Hg_Union_Contract_Benefit_Group
                  WHERE  is_deleted = 0
			   AND (@P_Rate_Group_From IS NULL OR rate_group IN (SELECT rate_group_id
                                                        FROM   #tmp_rate_group_id))
			   GROUP BY union_contract_id,
                         union_code,
                         benefit_group_id) unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
      LEFT JOIN  Capspay.Cc_Benefit_Group BenefitGroup ON unContBenefit.benefit_group_id = BenefitGroup.benefit_group_id
                                                          AND BenefitGroup.is_deleted = 0
      LEFT JOIN  Capspay.Su_Lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                         AND lu.value = billing.calc_by
      LEFT JOIN  Capspay.Su_Lookup mlu ON mlu.lookup_name = 'FRINGE_MULTIPLIER_CODE'
                                          AND mlu.value = billing.multiplier_code
      WHERE      frLine.is_pay_to_employee = 0
                 AND (is_holiday = 0
                      AND is_vacation = 0)
      GROUP      BY
        tcHeader.timecard_header_id,
        billing.timecard_day_id,
        isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0),
        unLocal.union_local_id,
        unCont.contract_id,
        COALESCE(billing.schedule_occupation_id, tcDay.schedule_occupation_id),
        frType.fringe_sub_type,
        billing.fringe_effective_date,
        iif((frLine.is_incl_vacation = 1
             AND is_incl_holiday = 0
             AND is_incl_gross = 0), 1, 0) -- is_dga_vacation

      --ORDER BY NULL;
      --
      --	Union Deductions
      --	
      INSERT INTO #tmptx
                  (aggregate_by,
                   idinvoice,
                   ideor_employee,
                   ssn,
                   ideor_loan_out_corp,
                   idpay_sheet,
                   idtimecard_header,
                   idtimecard_day,
                   txtype,
                   idcontract,
                   idscheduleoccupation,
                   fringe_sub_type,
                   is_negative,
                   payroll_end_date,
                   idunionlocal,
                   union_id,
                   union_name,
                   parent_union,
                   non_union,
                   rate_group,
                   benefit_union_code,
                   fringe_type,
                   fringe_description,
                   is_holiday,
                   is_vacation,
                   is_pension,
                   is_welfare,
                   is_annuity,
                   is_iap,
                   is_401k,
                   is_dues,
                   contract_type,
                   contract_name,
                   occ_code,
                   occ_description,
                   fringe_rate,
                   display_rate,
                   display_rate_type,
                   calc_by,
                   multiplier_code,
                   fringe_multiplier_desc,
                   pay_rate,
                   fringe_quantity,
                   fringe_amount,
                   benefit_group,
                   benefit_grp_id)
      SELECT     MAX(generic_keys_union_ded.aggregate_by),
                 MAX(generic_keys_union_ded.idinvoice),
                 MAX(generic_keys_union_ded.ideor_employee),
                 MAX(generic_keys_union_ded.ssn),
                 MAX(generic_keys_union_ded.ideor_loan_out_corp),
                 MAX(tcHeader.pay_sheet_id),
                 tcHeader.timecard_header_id,
                 MAX(generic_keys_union_ded.idtimecard_day),
                 'D' AS TxType,-- Fringe or Union Deduction
                 cont.contract_id,
                 generic_keys_union_ded.idscheduleoccupation AS idscheduleoccupation,
                 ded_type.deduction_type AS fringe_sub_type,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 MAX(iif(tcHeader.start_of_week > generic_keys_union_ded.payroll_end_date, tcHeader.start_of_week, generic_keys_union_ded.payroll_end_date)) AS payroll_end_date,
                 unLocal.union_local_id,
                 MAX(unLocal.union_id),
                 MAX(unLocal.description) AS union_name,
                 MAX(unLocal.parent_union),
                 MAX(CONVERT(SMALLINT, unLocal.is_non_union)),
                 MIN(unContBenefit.rate_group),
                 MIN(unContBenefit.union_code) AS benefit_union_code,
                 MAX(ded_class.description) AS fringe_type,-- '401K' or 'UNION DUES' or ...
                 MAX(ded_type.description),
                 0 AS is_holiday,
                 0 AS is_vacation,
                 0 AS is_pension,
                 0 AS is_welfare,
                 0 AS is_annuity,
                 0 AS is_iap,
                 MAX(iif(UPPER(ded_class.description) = '401K', 1, 0)) AS is_401K,
                 MAX(iif(UPPER(ded_class.description) = 'UNION DUES', 1, 0)) AS is_dues,
                 MAX(ct.contract_type),
                 MAX(cont.contract_name),
                 MAX(hgScheduleOcc.occ_code),
                 MAX(hgScheduleOcc.description) AS occ_description,
                 MAX(unContDed.calc_rate) AS calc_rate,
                 MAX(iif(unContDed.calc_by = '%', (unContDed.calc_rate * 100), (unContDed.calc_rate))) AS display_rate,
                 MAX(isnull(lu.description, unContDed.calc_by)) AS display_rate_type,
                 MAX(unContDed.calc_by) AS calc_by,
                 NULL AS multiplier_code,
                 NULL AS fringe_multiplier_desc,
                 NULL AS pay_rate,
                 SUM(isnull(deduction.amount_calculated_on, 0)) AS fringe_quantity,
                 SUM(isnull(deduction.amount, 0)) AS fringe_amount,
                 MAX(BenefitGroup.benefit_group),
                 -- SPACE(20) AS benefit_group,
                 MAX(cbg.benefit_grp_id)
      FROM       (SELECT aggregate_by,idinvoice,ideor_employee,ssn,ideor_loan_out_corp,idpay_sheet,idclient,idtimecard_header,idunionlocal,idcontract,MAX(idtimecard_day) AS idtimecard_day,is_date_range,MAX(payroll_end_date) AS payroll_end_date,MAX(idscheduleoccupation) AS idscheduleoccupation FROM #generic_keys_union_ded
	 GROUP BY aggregate_by,idinvoice,ideor_employee,ssn,ideor_loan_out_corp,idpay_sheet,idclient,idtimecard_header,idunionlocal,idcontract,is_date_range
	 ) generic_keys_union_ded 
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON generic_keys_union_ded.idtimecard_header = tcHeader.timecard_header_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Deduction deduction ON tcHeader.timecard_header_id = deduction.timecard_header_id
                                                            AND deduction.is_not_taken = 0
                                                            AND deduction.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Type ded_type ON deduction.deduction_type_id = ded_type.deduction_type_id
      INNER JOIN Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
      INNER JOIN Capspay.Hg_Union_Contract_Deduction unContDed ON deduction.union_contract_deduction_id = unContDed.union_contract_deduction_id
      INNER JOIN Capspay.Hg_Union_Contract unCont ON unContDed.union_contract_id = unCont.union_contract_id
                                                     AND generic_keys_union_ded.idcontract = unCont.contract_id
                                                     AND generic_keys_union_ded.idunionlocal = unCont.union_local_id
      INNER JOIN Capspay.Hg_Schedule_Occupation hgScheduleOcc ON generic_keys_union_ded.idscheduleoccupation = hgScheduleOcc.schedule_occupation_id
      INNER JOIN Capspay.Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id
      INNER JOIN Capspay.Hg_Contract cont ON unCont.contract_id = cont.contract_id
      INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      LEFT JOIN  Capspay.Cl_Client_Benefit_Grp cbg ON generic_keys_union_ded.idclient = cbg.client_id
                                                      AND cbg.benefit_group_id = @Swgv_Idbenefit_Group
                                                      AND cbg.is_deleted = 0
      LEFT JOIN  (SELECT union_contract_id,
                         MAX(rate_group) AS rate_group,
                         union_code,
                         benefit_group_id
                  FROM   Capspay.Hg_Union_Contract_Benefit_Group
                  WHERE  is_deleted = 0
			   AND (@P_Rate_Group_From IS NULL OR rate_group IN (SELECT rate_group_id
                                                        FROM   #tmp_rate_group_id))
			   GROUP BY union_contract_id,
                         union_code,
                         benefit_group_id) unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
      LEFT JOIN  Capspay.Cc_Benefit_Group BenefitGroup ON unContBenefit.benefit_group_id = BenefitGroup.benefit_group_id
                                                          AND BenefitGroup.is_deleted = 0
      LEFT JOIN  Capspay.Su_Lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                         AND lu.value = unContDed.calc_by
      GROUP      BY
        tcHeader.timecard_header_id,
        isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0),
        unLocal.union_local_id,
        cont.contract_id,
        generic_keys_union_ded.idscheduleoccupation,
        ded_type.deduction_type

      --ORDER BY NULL;
      --
      --	non-Union Deductions
      --	
      INSERT INTO #tmptx
                  (aggregate_by,
                   idinvoice,
                   ideor_employee,
                   ssn,
                   ideor_loan_out_corp,
                   idpay_sheet,
                   idtimecard_header,
                   idtimecard_day,
                   txtype,
                   idcontract,
                   idscheduleoccupation,
                   fringe_sub_type,
                   is_negative,
                   payroll_end_date,
                   idunionlocal,
                   union_id,
                   union_name,
                   parent_union,
                   non_union,
                   rate_group,
                   benefit_union_code,
                   fringe_type,
                   fringe_description,
                   is_holiday,
                   is_vacation,
                   is_pension,
                   is_welfare,
                   is_annuity,
                   is_iap,
                   is_401k,
                   is_dues,
                   contract_type,
                   contract_name,
                   occ_code,
                   occ_description,
                   fringe_rate,
                   display_rate,
                   display_rate_type,
                   calc_by,
                   multiplier_code,
                   fringe_multiplier_desc,
                   pay_rate,
                   fringe_quantity,
                   fringe_amount,
                   benefit_group,
                   benefit_grp_id)
      SELECT     MAX(generic_keys_ded.aggregate_by),
                 MAX(generic_keys_ded.idinvoice),
                 MAX(generic_keys_ded.ideor_employee),
                 MAX(generic_keys_ded.ssn),
                 MAX(generic_keys_ded.ideor_loan_out_corp),
                 MAX(tcHeader.pay_sheet_id),
                 tcHeader.timecard_header_id,
                 MAX(generic_keys_ded.idtimecard_day),
                 'D' AS TxType,-- Fringe or Union Deduction
                 cont.contract_id,
                 generic_keys_ded.idscheduleoccupation AS idscheduleoccupation,
                 ded_type.deduction_type AS fringe_sub_type,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 MAX(iif(tcHeader.start_of_week > generic_keys_ded.payroll_end_date, tcHeader.start_of_week, generic_keys_ded.payroll_end_date)) AS payroll_end_date,
                 unLocal.union_local_id,
                 MAX(unLocal.union_id),
                 MAX(unLocal.description) AS union_name,
                 MAX(unLocal.parent_union),
                 MAX(CONVERT(SMALLINT, unLocal.is_non_union)),
                 MIN(unContBenefit.rate_group),
                 MIN(unContBenefit.union_code) AS benefit_union_code,
                 MAX(ded_class.description) AS fringe_type,-- '401K' or 'UNION DUES' or ...
                 MAX(ded_type.description),
                 0 AS is_holiday,
                 0 AS is_vacation,
                 0 AS is_pension,
                 0 AS is_welfare,
                 0 AS is_annuity,
                 0 AS is_iap,
                 MAX(iif(UPPER(ded_class.description) = '401K', 1, 0)) AS is_401K,
                 MAX(iif(UPPER(ded_class.description) = 'UNION DUES', 1, 0)) AS is_dues,
                 MAX(ct.contract_type),
                 MAX(cont.contract_name),
                 MAX(hgScheduleOcc.occ_code),
                 MAX(hgScheduleOcc.description) AS occ_description,
                 MAX(COALESCE(unContDed.calc_rate, emp_ded.calc_rate)) AS calc_rate,
                 MAX(iif(COALESCE(unContDed.calc_by, emp_ded.calc_by) = '%', (COALESCE(unContDed.calc_rate, emp_ded.calc_rate) * 100), COALESCE(unContDed.calc_rate, emp_ded.calc_rate))) AS
                 display_rate,
                 MAX(isnull(lu.description, COALESCE(unContDed.calc_by, emp_ded.calc_by))) AS display_rate_type,
                 MAX(COALESCE(unContDed.calc_by, emp_ded.calc_by)) AS calc_by,
                 NULL AS multiplier_code,
                 NULL AS fringe_multiplier_desc,
                 NULL AS pay_rate,
                 SUM(isnull(deduction.amount_calculated_on, 0)) AS fringe_quantity,
                 SUM(isnull(deduction.amount, 0)) AS fringe_amount,
                 MAX(BenefitGroup.benefit_group),
                 -- space(20) as benefit_group,
                 MAX(cbg.benefit_grp_id)
      FROM       (SELECT aggregate_by,idinvoice,ideor_employee,ssn,ideor_loan_out_corp,idpay_sheet,idclient,idtimecard_header,idunionlocal,idcontract,MAX(idtimecard_day) AS idtimecard_day,is_date_range,MAX(payroll_end_date) AS payroll_end_date,MAX(idscheduleoccupation) AS idscheduleoccupation FROM #generic_keys_union_ded
	 GROUP BY aggregate_by,idinvoice,ideor_employee,ssn,ideor_loan_out_corp,idpay_sheet,idclient,idtimecard_header,idunionlocal,idcontract,is_date_range
	 ) generic_keys_ded
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON generic_keys_ded.idtimecard_header = tcHeader.timecard_header_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Deduction deduction ON tcHeader.timecard_header_id = deduction.timecard_header_id
                                                            AND deduction.is_not_taken = 0
                                                            AND deduction.union_contract_deduction_id IS NULL
                                                            AND deduction.is_deleted = 0
      INNER JOIN Capspay.Pr_Deduction_Type ded_type ON deduction.deduction_type_id = ded_type.deduction_type_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Deduction emp_ded ON deduction.eor_employee_deduction_id = emp_ded.eor_employee_deduction_id
      INNER JOIN Capspay.Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
      LEFT JOIN  Capspay.Hg_Union_Contract_Deduction unContDed ON deduction.union_contract_deduction_id = unContDed.union_contract_deduction_id
      LEFT JOIN  Capspay.Hg_Union_Contract unCont ON emp_ded.union_contract_id = unCont.union_contract_id
                                                     AND generic_keys_ded.idcontract = unCont.contract_id
                                                     AND generic_keys_ded.idunionlocal = unCont.union_local_id
      INNER JOIN Capspay.Hg_Schedule_Occupation hgScheduleOcc ON generic_keys_ded.idscheduleoccupation = hgScheduleOcc.schedule_occupation_id
      INNER JOIN Capspay.Ax_Union_Local unLocal ON COALESCE(unCont.union_local_id, emp_ded.union_local_id, generic_keys_ded.idunionlocal) = unLocal.union_local_id
      LEFT JOIN  Capspay.Hg_Contract cont ON COALESCE(unCont.contract_id, generic_keys_ded.idcontract, tcHeader.contract_id) = cont.contract_id
      INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      LEFT JOIN  Capspay.Cl_Client_Benefit_Grp cbg ON generic_keys_ded.idclient = cbg.client_id
                                                      AND cbg.benefit_group_id = @Swgv_Idbenefit_Group
                                                      AND cbg.is_deleted = 0
      LEFT JOIN  (SELECT union_contract_id,
                         MAX(rate_group) AS rate_group,
                         union_code,
                         benefit_group_id
                  FROM   Capspay.Hg_Union_Contract_Benefit_Group
                  WHERE  is_deleted = 0
			   AND (@P_Rate_Group_From IS NULL OR rate_group IN (SELECT rate_group_id
                                                        FROM   #tmp_rate_group_id))
			   GROUP BY union_contract_id,
                         union_code,
                         benefit_group_id) unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
      LEFT JOIN  Capspay.Cc_Benefit_Group BenefitGroup ON unContBenefit.benefit_group_id = BenefitGroup.benefit_group_id
                                                          AND BenefitGroup.is_deleted = 0
      LEFT JOIN  Capspay.Su_Lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                         AND lu.value = COALESCE(unContDed.calc_by, emp_ded.calc_by)
      GROUP      BY
        tcHeader.timecard_header_id,
        isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0),
        unLocal.union_local_id,
        cont.contract_id,
        generic_keys_ded.idscheduleoccupation,
        ded_type.deduction_type

      --ORDER BY NULL;
      --	----------------------------------
      --	tidy up Tx rows: set the effective date break 
      --	----------------------------------
      --
      --  work-around for issue with referencing temp table more than once in same query: clone the table
      SELECT *
      INTO   #tmptx2
      FROM   #tmptx;

      --
      --	update effective date on transaction rows to max effective date for each day
      --
      UPDATE #tmptx
      SET    fringe_effective_date = max_effective.max_fringe_effective_date
      FROM   #tmptx t1
             INNER JOIN (SELECT idtimecard_header,
                                idtimecard_day,
                                isnull(MAX(fringe_effective_date), CONVERT(DATE, GETDATE())) AS max_fringe_effective_date
                         FROM   #tmptx2
                         GROUP  BY
                          idtimecard_header,
                          idtimecard_day) max_effective ON t1.idtimecard_header = max_effective.idtimecard_header
                                                           AND t1.idtimecard_day = max_effective.idtimecard_day;

      --
      --	update effective date on Gross rows (keys), to max effective date for each day 
      --
      UPDATE #generic_union_keys
      SET    fringe_effective_date = max_effective.max_fringe_effective_date
      FROM   #generic_union_keys t1
             INNER JOIN (SELECT idtimecard_header,
                                idtimecard_day,
                                isnull(MAX(fringe_effective_date), CONVERT(DATE, GETDATE())) AS max_fringe_effective_date
                         FROM   #tmptx tmpTx
                         GROUP  BY
                          idtimecard_header,
                          idtimecard_day) max_effective ON t1.idtimecard_header = max_effective.idtimecard_header
                                                           AND t1.idtimecard_day = max_effective.idtimecard_day
      WHERE  t1.fringe_effective_date IS NULL;

      --
      --	update effective date on any remaining Gross rows (keys), to max effective date for each day (rows with no fringe or idTimecard_day)
      --
      UPDATE #generic_union_keys
      SET    fringe_effective_date = COALESCE(max_effective.max_fringe_effective_date, CONVERT(DATE, GETDATE()))
      FROM   #generic_union_keys t1
             LEFT JOIN (SELECT idtimecard_header,
                               isnull(MAX(fringe_effective_date), CONVERT(DATE, GETDATE())) AS max_fringe_effective_date
                        FROM   #tmptx tmpTx
                        GROUP  BY
                         idtimecard_header) max_effective ON t1.idtimecard_header = max_effective.idtimecard_header
      WHERE  t1.fringe_effective_date IS NULL;

      IF OBJECT_ID('tempdb..#tmpTx2') IS NOT NULL
        DROP TABLE #tmptx2;

      -- leave sproc;				
      -- SELECT * FROM tmpTx WHERE idTimecard_header IN (1167293, 1167294) ORDER BY idTimecard_header, idTimecard_day;				
      -- SELECT * FROM generic_union_keys WHERE idTimecard_header IN (1167293, 1167294) ORDER BY idTimecard_header, idTimecard_day;				
      --	-------------------------------
      --	aggregate gross
      --	-------------------------------
      SELECT DISTINCT
             generic_union_keys.idproject,
             generic_union_keys.aggregate_by,
             generic_union_keys.idinvoice,
             generic_union_keys.ideor_employee,
             generic_union_keys.ssn,
             generic_union_keys.ideor_loan_out_corp,
             generic_union_keys.idpay_sheet,
             generic_union_keys.idtimecard_header,
             generic_union_keys.idunionlocal,
             generic_union_keys.idcontract,
             generic_union_keys.idscheduleoccupation,
             STUFF((SELECT DISTINCT
                           concat(',', igeneric_union_keys.work_start_date)
                    FROM   #generic_union_keys igeneric_union_keys
                    WHERE  igeneric_union_keys.idproject = generic_union_keys.idproject
                           AND igeneric_union_keys.aggregate_by = generic_union_keys.aggregate_by
                           AND igeneric_union_keys.idinvoice = generic_union_keys.idinvoice
                           AND igeneric_union_keys.ideor_employee = generic_union_keys.ideor_employee
                           AND igeneric_union_keys.ssn = generic_union_keys.ssn
                           AND igeneric_union_keys.ideor_loan_out_corp = generic_union_keys.ideor_loan_out_corp
                           AND igeneric_union_keys.idpay_sheet = generic_union_keys.idpay_sheet
                           AND igeneric_union_keys.idtimecard_header = generic_union_keys.idtimecard_header
                           AND igeneric_union_keys.idunionlocal = generic_union_keys.idunionlocal
                           AND igeneric_union_keys.idcontract = generic_union_keys.idcontract
                           AND igeneric_union_keys.idscheduleoccupation = generic_union_keys.idscheduleoccupation
                    --ORDER BY igeneric_union_keys.work_start_date
                    FOR Xml Path('')), 1, 1, '') AS work_dates
      INTO   #generic_union_keys_stuff
      FROM   #generic_union_keys generic_union_keys

      CREATE INDEX Ix_idproject
        ON #generic_union_keys_stuff(idproject);

      CREATE INDEX Ix_aggregate_by
        ON #generic_union_keys_stuff(aggregate_by);

      CREATE INDEX Ix_idinvoice
        ON #generic_union_keys_stuff(idinvoice);

      CREATE INDEX Ix_ideor_employee
        ON #generic_union_keys_stuff(ideor_employee);

      CREATE INDEX Ix_ssn
        ON #generic_union_keys_stuff(ssn);

      CREATE INDEX Ix_ideor_loan_out_corp
        ON #generic_union_keys_stuff(ideor_loan_out_corp);

      CREATE INDEX Ix_idpay_sheet
        ON #generic_union_keys_stuff(idpay_sheet);

      CREATE INDEX Ix_idtimecard_header
        ON #generic_union_keys_stuff(idtimecard_header);

      CREATE INDEX Ix_idunionlocal
        ON #generic_union_keys_stuff(idunionlocal);

      CREATE INDEX Ix_idcontract
        ON #generic_union_keys_stuff(idcontract);

      CREATE INDEX Ix_idscheduleoccupation
        ON #generic_union_keys_stuff(idscheduleoccupation);

      --	-------------------------------
      --	aggregate gross
      --	-------------------------------
      INSERT #generic_union_agg
      SELECT MAX(generic_union_keys.idproject),
             generic_union_keys.aggregate_by,
             MIN(generic_union_keys.idinvoice),
             MIN(generic_union_keys.ideor_employee),
             generic_union_keys.ssn,
             generic_union_keys.ideor_loan_out_corp,
             MIN(generic_union_keys.idpay_sheet),
             MIN(generic_union_keys.idtimecard_header),
             generic_union_keys.is_negative,
             generic_union_keys.idunionlocal,
             generic_union_keys.idcontract,
             generic_union_keys.idscheduleoccupation,
             generic_union_keys.is_dga_vacation,
             generic_union_keys.fringe_effective_date,-- coalesce(tmpTx.fringe_effective_date, generic_union_keys.fringe_effective_date, date(now())),
             MAX(generic_union_keys.union_id) AS union_id,
             MAX(generic_union_keys.union_name) AS union_name,
             MAX(generic_union_keys.contract_type) AS contract_type,
             MAX(generic_union_keys.contract_name) AS contract_name,
             MIN(generic_union_keys.rate_group) AS rate_group,
             MAX(generic_union_keys.occ_code) AS occ_code,
             MAX(generic_union_keys.occ_description) AS occ_description,
             MAX(generic_union_keys.payroll_end_date) AS payroll_end_date,
             -- this is an my sql field with group_concat, converted below with stuff function
             --GROUP_CONCAT(DISTINCT generic_union_keys.work_start_date ORDER BY generic_union_keys.work_start_date) AS work_dates,
             NULL AS work_dates,
             MIN(generic_union_keys.work_start_date) AS work_start_date,
             MAX(generic_union_keys.work_end_date) AS work_end_date,
             SUM(generic_union_keys.work_days) AS work_days,
             SUM(generic_union_keys.actual_work_hours) AS actual_work_hours,
             SUM(generic_union_keys.pay_units) AS pay_units,
             SUM(isnull(generic_union_keys.pension_days, 0)) AS pension_days,
             SUM(isnull(generic_union_keys.pension_hours, 0)) AS pension_hours,
             SUM(isnull(generic_union_keys.pension_gross, 0)) AS pension_gross,
             SUM(isnull(generic_union_keys.total_gross, 0)) AS total_gross,
             SUM(isnull(generic_union_keys.scale_gross, 0)) AS scale_gross,
             --	MAX(pay_rate) AS pay_rate,
             MAX(isnull(generic_union_keys.scale_rate, 0)) AS scale_rate,
             '0' AS is_second_occ
      FROM   #generic_union_keys generic_union_keys
      GROUP  BY
        generic_union_keys.aggregate_by,
        generic_union_keys.ssn,
        generic_union_keys.ideor_loan_out_corp,
        generic_union_keys.is_negative,
        generic_union_keys.idunionlocal,
        generic_union_keys.idcontract,
        generic_union_keys.idscheduleoccupation,
        generic_union_keys.is_dga_vacation,
        generic_union_keys.fringe_effective_date

      UPDATE #generic_union_agg
      SET    work_dates = igeneric_union_keys.work_dates
      FROM   #generic_union_agg generic_union_keys
             JOIN #generic_union_keys_stuff igeneric_union_keys ON igeneric_union_keys.idproject = generic_union_keys.idproject
                                                                   AND igeneric_union_keys.aggregate_by = generic_union_keys.aggregate_by
                                                                   AND igeneric_union_keys.idinvoice = generic_union_keys.idinvoice
                                                                   AND igeneric_union_keys.ideor_employee = generic_union_keys.ideor_employee
                                                                   AND igeneric_union_keys.ssn = generic_union_keys.ssn
                                                                   AND igeneric_union_keys.ideor_loan_out_corp = generic_union_keys.ideor_loan_out_corp
                                                                   AND igeneric_union_keys.idpay_sheet = generic_union_keys.idpay_sheet
                                                                   AND igeneric_union_keys.idtimecard_header = generic_union_keys.idtimecard_header
                                                                   AND igeneric_union_keys.idunionlocal = generic_union_keys.idunionlocal
                                                                   AND igeneric_union_keys.idcontract = generic_union_keys.idcontract
                                                                   AND igeneric_union_keys.idscheduleoccupation = generic_union_keys.idscheduleoccupation

      --	-------------------------------
      --	create work dates string
      --	-------------------------------
      INSERT #generic_dates
      SELECT DISTINCT
             aggregate_by,
             ssn,
             ideor_loan_out_corp,
             idunionlocal,
             idcontract,
             idscheduleoccupation,
             fringe_effective_date,
             work_start_date,
             NULL
      FROM   #generic_union_keys
      WHERE  is_fringeable_day = 1
      UNION
      SELECT DISTINCT
             agg.aggregate_by,
             wd.ssn,
             wd.ideor_loan_out_corp,
             agg.idunionlocal,
             agg.idcontract,
             agg.idscheduleoccupation,
             agg.fringe_effective_date,
             wd.work_date,
             NULL
      FROM   #generic_union_agg agg,
             (SELECT     k.aggregate_by,
                         k.ssn,
                         k.ideor_loan_out_corp,
                         DATEADD(Day, (a.a + (10 * b.a)), start_of_week) AS work_date
              FROM       #generic_keys k
              INNER JOIN Capspay.Tc_Timecard_Header th ON k.idtimecard_header = th.timecard_header_id
                                                          AND th.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Type tt ON th.timecard_type_id = tt.timecard_type_id
                                                        AND tt.is_deleted = 0
              CROSS JOIN (SELECT 0 AS a
                          UNION ALL
                          SELECT 1
                          UNION ALL
                          SELECT 2
                          UNION ALL
                          SELECT 3
                          UNION ALL
                          SELECT 4
                          UNION ALL
                          SELECT 5
                          UNION ALL
                          SELECT 6
                          UNION ALL
                          SELECT 7
                          UNION ALL
                          SELECT 8
                          UNION ALL
                          SELECT 9) AS a
              CROSS JOIN (SELECT 0 AS a
                          UNION ALL
                          SELECT 1
                          UNION ALL
                          SELECT 2
                          UNION ALL
                          SELECT 3
                          UNION ALL
                          SELECT 4
                          UNION ALL
                          SELECT 5
                          UNION ALL
                          SELECT 6
                          UNION ALL
                          SELECT 7
                          UNION ALL
                          SELECT 8
                          UNION ALL
                          SELECT 9) AS b
              WHERE      tt.timecard_type = 'HRC'
                         AND k.is_date_range = 1) wd
      WHERE  agg.aggregate_by = wd.aggregate_by
             AND agg.ssn = wd.ssn
             AND agg.ideor_loan_out_corp = wd.ideor_loan_out_corp
             -- agg.idTimecard_header = wd.idTimecard_header		
             AND wd.work_date BETWEEN agg.work_start_date AND agg.work_end_date
             AND agg.work_start_date != agg.work_end_date

      ----------------------------------------------------------------------------------------------------------------------------
      --EXEC rp_get_days_worked_from_dates_table;
      ----------------------------------------------------------------------------------------------------------------------------
      --Insert Into #generic_dates_stuff
      SELECT DISTINCT
             aggregate_by,
             ssn,
             ideor_loan_out_corp,
             idunionlocal,
             idcontract,
             idscheduleoccupation,
             fringe_effective_date,
             work_date,
             DATENAME(Day, work_date) AS dt,
             MONTH(work_date) AS dm,
             YEAR(work_date) AS dy
      INTO   #generic_dates_stuff
      FROM   #generic_dates

      SELECT DISTINCT
             aggregate_by,
             ssn,
             ideor_loan_out_corp,
             idunionlocal,
             idcontract,
             idscheduleoccupation,
             fringe_effective_date,
             dense_rank()
               OVER(
                 ORDER BY dy, dm) AS rk,
             dy,
             concat(' ', dm, '/', STUFF((SELECT concat(', ', dt)
                                         FROM   #generic_dates_stuff AS t1
                                         WHERE  t1.aggregate_by = t2.aggregate_by
                                                AND t1.ssn = t2.ssn
                                                AND t1.ideor_loan_out_corp = t2.ideor_loan_out_corp
                                                AND t1.idunionlocal = t2.idunionlocal
                                                AND t1.idcontract = t2.idcontract
                                                AND t1.idscheduleoccupation = t2.idscheduleoccupation
                                                AND t1.fringe_effective_date = t2.fringe_effective_date
                                                AND t1.dm = t2.dm
                                                AND t1.dy = t2.dy
                                         GROUP  BY
                                          dt
                                         ORDER  BY
                                          CONVERT(INT, dt)
                                         FOR Xml Path('')), 1, 1, '')) AS returnval
      INTO   #generic_dates_stuff2
      FROM   #generic_dates_stuff AS t2

      SELECT DISTINCT
             aggregate_by,
             ssn,
             ideor_loan_out_corp,
             idunionlocal,
             idcontract,
             idscheduleoccupation,
             fringe_effective_date,
             dense_rank()
               OVER(
                 ORDER BY dy) AS rk,
             concat(STUFF((SELECT concat(',', t1.returnval)
                           FROM   #generic_dates_stuff2 t1
                           WHERE  t1.aggregate_by = t2.aggregate_by
                                  AND t1.ssn = t2.ssn
                                  AND t1.ideor_loan_out_corp = t2.ideor_loan_out_corp
                                  AND t1.idunionlocal = t2.idunionlocal
                                  AND t1.idcontract = t2.idcontract
                                  AND t1.idscheduleoccupation = t2.idscheduleoccupation
                                  AND t1.fringe_effective_date = t2.fringe_effective_date
                                  AND t1.dy = t2.dy
                           ORDER  BY
                            rk
                           FOR Xml Path('')), 1, 1, ''), '/', dy) AS returnval
      INTO   #generic_dates_stuff3
      FROM   #generic_dates_stuff2 t2

      SELECT DISTINCT
             aggregate_by,
             ssn,
             ideor_loan_out_corp,
             idunionlocal,
             idcontract,
             idscheduleoccupation,
             fringe_effective_date,
             STUFF((SELECT concat(',', t1.returnval)
                    FROM   #generic_dates_stuff3 t1
                    WHERE  t1.aggregate_by = t2.aggregate_by
                           AND t1.ssn = t2.ssn
                           AND t1.ideor_loan_out_corp = t2.ideor_loan_out_corp
                           AND t1.idunionlocal = t2.idunionlocal
                           AND t1.idcontract = t2.idcontract
                           AND t1.idscheduleoccupation = t2.idscheduleoccupation
                           AND t1.fringe_effective_date = t2.fringe_effective_date
                    ORDER  BY
                     rk
                    FOR Xml Path('')), 1, 1, '') AS returnval
      INTO   #generic_dates_stuff4
      FROM   #generic_dates_stuff3 t2

      UPDATE #generic_dates
      SET    work_dates_string = REPLACE(iif(LEFT(returnval, 1) = '', STUFF(returnval, 1, 1, ''), returnval), '/ ', '/')
      FROM   #generic_dates gd
             JOIN #generic_dates_stuff4 gds2 ON gd.aggregate_by = gds2.aggregate_by
                                                AND gd.ssn = gds2.ssn
                                                AND gd.ideor_loan_out_corp = gds2.ideor_loan_out_corp
                                                AND gd.idunionlocal = gds2.idunionlocal
                                                AND gd.idcontract = gds2.idcontract
                                                AND gd.idscheduleoccupation = gds2.idscheduleoccupation
                                                AND gd.fringe_effective_date = gds2.fringe_effective_date

      ----------------------------------------------------------------------------------------------------------------------------
      ----------------------------------------------------------------------------------------------------------------------------
      --	update main table with dates string
      UPDATE #generic_union_agg
      SET    work_dates = wd.work_dates_string
      FROM   #generic_union_agg agg
             INNER JOIN #generic_dates wd ON agg.aggregate_by = wd.aggregate_by
                                             AND agg.ssn = wd.ssn
                                             AND agg.ideor_loan_out_corp = wd.ideor_loan_out_corp
                                             -- agg.idTimecard_header = wd.idTimecard_header
                                             AND agg.idunionlocal = wd.idunionlocal
                                             AND agg.idcontract = wd.idcontract
                                             AND agg.idscheduleoccupation = wd.idscheduleoccupation
                                             AND agg.fringe_effective_date = wd.fringe_effective_date

      --	and pension days
      UPDATE #generic_union_agg
      SET    pension_days = wd.pension_days
      FROM   #generic_union_agg agg
             INNER JOIN (SELECT aggregate_by,
                                ssn,
                                ideor_loan_out_corp,
                                idunionlocal,
                                idcontract,
                                idscheduleoccupation,
                                fringe_effective_date,
                                COUNT(DISTINCT(work_date)) AS pension_days
                         FROM   #generic_dates generic_dates
                         GROUP  BY
                          aggregate_by,
                          ssn,
                          ideor_loan_out_corp,
                          idunionlocal,
                          idcontract,
                          idscheduleoccupation,
                          fringe_effective_date) wd ON agg.aggregate_by = wd.aggregate_by
                                                       AND agg.ssn = wd.ssn
                                                       AND agg.ideor_loan_out_corp = wd.ideor_loan_out_corp
                                                       AND agg.idunionlocal = wd.idunionlocal
                                                       AND agg.idcontract = wd.idcontract
                                                       AND agg.idscheduleoccupation = wd.idscheduleoccupation
                                                       AND agg.fringe_effective_date = wd.fringe_effective_date

      SELECT *
      INTO   #generic_union_agg2
      FROM   #generic_union_agg;

      UPDATE #generic_union_agg
      SET    is_second_occ = '1'
      FROM   #generic_union_agg g1
      WHERE  (SELECT COUNT(*)
              FROM   #generic_union_agg2 g2
              WHERE  g2.idproject = g1.idproject
                     AND g2.aggregate_by = g1.aggregate_by
                     AND g2.idinvoice = g1.idinvoice
                     AND g2.ideor_employee = g1.ideor_employee
                     AND g2.idpay_sheet = g1.idpay_sheet
                     AND g2.idtimecard_header = g1.idtimecard_header
                     AND g2.idscheduleoccupation != g1.idscheduleoccupation) >= 1;

      --	--------------------------
      --	combined keys and detail
      --	--------------------------
      INSERT #generic_union_data
             (idproject,
              aggregate_by,
              idinvoice,
              ideor_employee,
              ssn,
              ideor_loan_out_corp,
              idpay_sheet,
              idtimecard_header,
              is_negative,
              idunionlocal,
              idcontract,
              idscheduleoccupation,
              is_dga_vacation,
              fringe_effective_date,
              rownumber,
              union_id,
              union_name,
              contract_type,
              contract_name,
              rate_group,
              benefit_union_code,
              parent_union,
              non_union,
              txtype,
              occ_code,
              occ_description,
              payroll_end_date,
              work_dates,
              work_start_date,
              work_end_date,
              work_days,
              actual_work_hours,
              pay_units,
              emp_days,
              emp_hours,
              emp_gross,
              pension_days,
              pension_hours,
              pension_gross,
              total_gross,
              scale_gross,
              pay_rate,
              scale_rate,
              fringe_type,
              fringe_sub_type,
              fringe_description,
              is_holiday,
              is_vacation,
              is_pension,
              is_welfare,
              is_annuity,
              is_iap,
              is_401k,
              is_dues,
              benefit_group,
              benefit_grp_id,
              fringe_rate,
              display_rate,
              display_rate_type,
              calc_by,
              multiplier_code,
              fringe_multiplier_desc,
              fringe_quantity,
              fringe_amount)
      SELECT    generic_union_agg.idproject,
                generic_union_agg.aggregate_by,
                generic_union_agg.idinvoice,
                generic_union_agg.ideor_employee,
                generic_union_agg.ssn,
                generic_union_agg.ideor_loan_out_corp,
                generic_union_agg.idpay_sheet,
                generic_union_agg.idtimecard_header,
                generic_union_agg.is_negative,
                generic_union_agg.idunionlocal,
                generic_union_agg.idcontract,
                generic_union_agg.idscheduleoccupation,
                generic_union_agg.is_dga_vacation,
                generic_union_agg.fringe_effective_date,
                isnull(tmpTx.rownumber, 1) AS rowNumber,
                COALESCE(tmpTx.union_id, generic_union_agg.union_id) AS union_id,
                COALESCE(tmpTx.union_name, generic_union_agg.union_name) AS union_name,
                COALESCE(tmpTx.contract_type, generic_union_agg.contract_type) AS contract_type,
                COALESCE(tmpTx.contract_name, generic_union_agg.contract_name) AS contract_name,
                COALESCE(tmpTx.rate_group, generic_union_agg.rate_group) AS rate_group,
                tmpTx.benefit_union_code,
                tmpTx.parent_union,
                tmpTx.non_union,
                tmpTx.txtype,
                COALESCE(tmpTx.occ_code, generic_union_agg.occ_code) AS occ_code,
                COALESCE(tmpTx.occ_description, generic_union_agg.occ_description) AS occ_description,
                iif(generic_union_agg.payroll_end_date > tmpTx.payroll_end_date, generic_union_agg.payroll_end_date, tmpTx.payroll_end_date) AS payroll_end_date,
                generic_union_agg.work_dates,
                generic_union_agg.work_start_date AS work_start_date,
                generic_union_agg.work_end_date AS work_end_date,
                generic_union_agg.work_days AS work_days,
                generic_union_agg.actual_work_hours AS actual_work_hours,
                generic_union_agg.pay_units AS pay_units,
                generic_union_agg.pension_days AS emp_days,
                (iif(tmpTx.display_rate_type = 'Per Hour', tmpTx.fringe_quantity, generic_union_agg.pension_hours)) AS emp_hours,
                generic_union_agg.pension_gross AS emp_gross,
                (iif(tmpTx.display_rate_type = 'Per Day', tmpTx.fringe_quantity, NULL)) AS pension_days,
                (iif(tmpTx.display_rate_type = 'Per Hour', tmpTx.fringe_quantity, NULL)) AS pension_hours,
                (iif(tmpTx.display_rate_type = '%'
                     AND tmpTx.txtype = 'F', tmpTx.fringe_quantity, NULL)) AS pension_gross,
                (isnull(generic_union_agg.total_gross, 0)) AS total_gross,
                (isnull(generic_union_agg.scale_gross, 0)) AS scale_gross,
                pay_rate,
                (isnull(generic_union_agg.scale_rate, 0)) AS scale_rate,
                fringe_type,-- '401K' or 'UNION DUES' or ...
                tmpTx.fringe_sub_type,
                fringe_description,
                is_holiday,
                is_vacation,
                is_pension,
                is_welfare,
                is_annuity,
                is_iap,
                is_401k,
                is_dues,
                benefit_group,
                benefit_grp_id,
                fringe_rate,
                display_rate,
                display_rate_type,
                calc_by,
                multiplier_code,
                fringe_multiplier_desc,
                (isnull(fringe_quantity, 0)) AS fringe_quantity,
                (isnull(fringe_amount, 0)) AS fringe_amount
      FROM      #generic_union_agg generic_union_agg
      LEFT JOIN (SELECT tmpTx.aggregate_by,
                        MAX(tmpTx.idinvoice) idInvoice,
                        MAX(tmpTx.ideor_employee) ideor_employee,
                        tmpTx.ssn,
                        tmpTx.ideor_loan_out_corp,
                        MAX(tmpTx.idpay_sheet) idPay_sheet,
                        MAX(tmpTx.idtimecard_header) idTimecard_header,
                        MAX(tmpTx.idtimecard_day) idTimecard_day,
                        tmpTx.idunionlocal,
                        tmpTx.idcontract,
                        tmpTx.idscheduleoccupation,
                        tmpTx.is_negative,
                        MAX(tmpTx.rownumber) rowNumber,
                        MAX(tmpTx.union_id) union_id,
                        MAX(tmpTx.union_name) union_name,
                        MAX(tmpTx.contract_type) contract_type,
                        MAX(tmpTx.contract_name) contract_name,
                        tmpTx.is_dga_vacation,-- IF(is_dga_vacation = 1, CONCAT(tmpTx.contract_name,' (Vacation)'),tmpTx.contract_name) AS contract_name,
                        tmpTx.fringe_effective_date,
                        MIN(tmpTx.rate_group) rate_group,
                        MIN(tmpTx.benefit_union_code) benefit_union_code,
                        MAX(tmpTx.parent_union) parent_union,
                        MAX(tmpTx.non_union) non_union,
                        MAX(tmpTx.txtype) TxType,
                        MAX(tmpTx.occ_code) occ_code,
                        MAX(tmpTx.occ_description) occ_description,
                        MAX(tmpTx.payroll_end_date) AS payroll_end_date,
                        SUM(iif(tmpTx.display_rate_type = 'Per Day', tmpTx.fringe_quantity, 0)) AS pension_days,
                        SUM(iif(tmpTx.display_rate_type = 'Per Hour', tmpTx.fringe_quantity, 0)) AS pension_hours,
                        SUM(iif(tmpTx.display_rate_type = '%', tmpTx.fringe_quantity, 0)) AS pension_gross,
                        tmpTx.fringe_sub_type,
                        MAX(tmpTx.fringe_type) fringe_type,-- '401K' or 'UNION DUES' or ...
                        MAX(tmpTx.fringe_description) fringe_description,
                        MAX(tmpTx.is_holiday) is_holiday,
                        MAX(tmpTx.is_vacation) is_vacation,
                        MAX(tmpTx.is_pension) is_pension,
                        MAX(tmpTx.is_welfare) is_welfare,
                        MAX(tmpTx.is_annuity) is_annuity,
                        MAX(tmpTx.is_iap) is_iap,
                        MAX(tmpTx.is_401k) is_401K,
                        MAX(tmpTx.is_dues) is_dues,
                        tmpTx.fringe_rate,
                        MAX(tmpTx.display_rate) display_rate,
                        MAX(tmpTx.display_rate_type) display_rate_type,
                        tmpTx.calc_by,
                        MAX(tmpTx.multiplier_code) multiplier_code,
                        MAX(tmpTx.fringe_multiplier_desc) fringe_multiplier_desc,
                        MAX(tmpTx.pay_rate) AS pay_rate,
                        SUM(isnull(tmpTx.fringe_quantity, 0)) AS fringe_quantity,
                        SUM(isnull(tmpTx.fringe_amount, 0)) AS fringe_amount,
                        MAX(tmpTx.benefit_group) benefit_group,
                        MAX(tmpTx.benefit_grp_id) benefit_grp_id
                 FROM   #tmptx tmpTx
                 GROUP  BY
                  tmpTx.aggregate_by,
                  tmpTx.ssn,
                  tmpTx.ideor_loan_out_corp,
                  tmpTx.is_negative,
                  tmpTx.idunionlocal,
                  tmpTx.idcontract,
                  tmpTx.idscheduleoccupation,
                  tmpTx.is_dga_vacation,
                  tmpTx.fringe_effective_date,
                  tmpTx.fringe_sub_type,
                  tmpTx.fringe_rate,
                  tmpTx.calc_by) tmpTx ON generic_union_agg.aggregate_by = tmpTx.aggregate_by
                                          AND generic_union_agg.ssn = tmpTx.ssn
                                          AND generic_union_agg.ideor_loan_out_corp = tmpTx.ideor_loan_out_corp
                                          AND generic_union_agg.is_negative = tmpTx.is_negative
                                          AND generic_union_agg.idunionlocal = tmpTx.idunionlocal
                                          AND generic_union_agg.idcontract = tmpTx.idcontract
                                          AND generic_union_agg.idscheduleoccupation = tmpTx.idscheduleoccupation
                                          AND generic_union_agg.is_dga_vacation = tmpTx.is_dga_vacation
                                          AND generic_union_agg.fringe_effective_date = tmpTx.fringe_effective_date
      ORDER     BY
        generic_union_agg.aggregate_by,
        generic_union_agg.ssn,
        generic_union_agg.ideor_loan_out_corp,
        generic_union_agg.is_negative,
        generic_union_agg.idunionlocal,
        generic_union_agg.idcontract,
        generic_union_agg.idscheduleoccupation,
        generic_union_agg.is_dga_vacation,
        generic_union_agg.fringe_effective_date,
        is_iap DESC; -- make IAP fringe row 1 in the sequence 

      --
      --	ceate a sequence number (row number) within each aggregation, with TC
      --
      SELECT *
      INTO   #generic_union_data2
      FROM   #generic_union_data;

      UPDATE #generic_union_data
      SET    rownumber = (SELECT COUNT(*)
                          FROM   #generic_union_data2 t2
                          WHERE  t2.aggregate_by = t1.aggregate_by
                                 AND t2.ssn = t1.ssn
                                 AND t2.ideor_loan_out_corp = t1.ideor_loan_out_corp
                                 --			WHERE t2.idTimecard_header = t1.idTimecard_header
                                 AND t2.is_negative = t1.is_negative
                                 AND t2.idunionlocal = t1.idunionlocal
                                 AND t2.idcontract = t1.idcontract
                                 AND t2.idscheduleoccupation = t1.idscheduleoccupation
                                 AND t2.is_dga_vacation = t1.is_dga_vacation
                                 AND t2.fringe_effective_date = t1.fringe_effective_date
                                 AND t2.idtable <= t1.idtable)
      FROM   #generic_union_data t1;

      --
      --	remove rows with 0 fringe and 0 deductions
      --
      --
      -- Not deleting second occupation records with 0 fringes to fix issue #2866 - Totals for second job description missing from union report Inv 430207
      --
      DELETE FROM #generic_union_data
      FROM   #generic_union_data d
             LEFT JOIN #generic_union_agg agg ON d.idproject = agg.idproject
                                                 AND d.idinvoice = agg.idinvoice
                                                 AND d.ideor_employee = agg.ideor_employee
                                                 AND d.ideor_loan_out_corp = agg.ideor_loan_out_corp
                                                 AND d.idpay_sheet = agg.idpay_sheet
                                                 AND agg.idtimecard_header = d.idtimecard_header
                                                 AND agg.is_negative = d.is_negative
                                                 AND agg.idunionlocal = d.idunionlocal
                                                 AND agg.idcontract = d.idcontract
                                                 AND agg.idscheduleoccupation = d.idscheduleoccupation
                                                 AND agg.union_id = d.union_id
             INNER JOIN (SELECT aggregate_by,
                                ssn,
                                ideor_loan_out_corp,
                                is_negative,
                                idunionlocal,
                                idcontract,
                                idscheduleoccupation,
                                is_dga_vacation,
                                fringe_effective_date
                         FROM   #generic_union_data2
                         GROUP  BY
                          aggregate_by,
                          ssn,
                          ideor_loan_out_corp,
                          is_negative,
                          idunionlocal,
                          idcontract,
                          idscheduleoccupation,
                          is_dga_vacation,
                          fringe_effective_date
                         HAVING
                          SUM(isnull(fringe_amount, 0)) = 0) f ON d.aggregate_by = f.aggregate_by
                                                                  AND d.ssn = f.ssn
                                                                  AND d.ideor_loan_out_corp = f.ideor_loan_out_corp
                                                                  AND d.is_negative = f.is_negative
                                                                  AND d.idunionlocal = f.idunionlocal
                                                                  AND d.idcontract = f.idcontract
                                                                  AND d.idscheduleoccupation = f.idscheduleoccupation
                                                                  AND d.is_dga_vacation = f.is_dga_vacation
                                                                  AND d.fringe_effective_date = f.fringe_effective_date
      WHERE  agg.is_second_occ != '1';

      --
      --	for union dues or 401K deductions with no fringes
      --	use deduction calcd on or total gross
      --
      UPDATE #generic_union_data
      SET    emp_gross = iif(isnull(pension_gross, 0) = 0, total_gross, pension_gross),
             emp_hours = iif(emp_hours = 0, iif(actual_work_hours = 0, pay_units, actual_work_hours), emp_hours)
      WHERE  emp_gross = 0;

      -- DROP TEMPORARY TABLE IF EXISTS generic_union_data2;
      --
      --	set hours, days and gross to MAX for the TC aggregation
      --
      INSERT #tmptcunits
      SELECT aggregate_by,
             ssn,
             ideor_loan_out_corp,
             -- idTimecard_header,
             is_negative,
             idunionlocal,
             idcontract,
             idscheduleoccupation,
             is_dga_vacation,
             fringe_effective_date,
             MAX(emp_days) AS max_emp_days,
             MAX(emp_hours) AS max_emp_hours,
             MAX(emp_gross) AS max_emp_gross,
             MAX(pension_days) AS max_pension_days,
             MAX(pension_hours) AS max_pension_hours,
             MAX(pension_gross) AS max_pension_gross
      FROM   #generic_union_data
      GROUP  BY
        aggregate_by,
        ssn,
        ideor_loan_out_corp,
        -- idTimecard_header,
        is_negative,
        idunionlocal,
        idcontract,
        idscheduleoccupation,
        is_dga_vacation,
        fringe_effective_date;

      --	
      UPDATE #generic_union_data
      SET    -- generic_union_data.pension_days = COALESCE(tmpTCUnits.max_pension_days, tmpTCUnits.max_emp_days),
      -- generic_union_data.pension_hours = COALESCE(tmpTCUnits.max_pension_hours, tmpTCUnits.max_emp_hours),
      -- generic_union_data.pension_gross = COALESCE(tmpTCUnits.max_pension_gross, tmpTCUnits.max_emp_gross),
      emp_days = COALESCE(tmpTCUnits.max_pension_days, tmpTCUnits.max_emp_days),
      -- If second occupation records dont change emp_hours
      emp_hours = iif(agg.is_second_occ = '1', generic_union_data.emp_hours, COALESCE(tmpTCUnits.max_pension_hours, tmpTCUnits.max_emp_hours)),
      emp_gross = COALESCE(tmpTCUnits.max_emp_gross, tmpTCUnits.max_pension_gross)
      -- 	SET generic_union_data.pension_days = GREATEST(tmpTCUnits.max_pension_days, pension_days),
      --	generic_union_data.pension_hours = GREATEST(tmpTCUnits.max_pension_hours, pension_hours);
      FROM   #generic_union_data generic_union_data
             INNER JOIN #tmptcunits tmpTCUnits ON generic_union_data.aggregate_by = tmpTCUnits.aggregate_by
                                                  AND generic_union_data.ssn = tmpTCUnits.ssn
                                                  AND generic_union_data.ideor_loan_out_corp = tmpTCUnits.ideor_loan_out_corp
                                                  -- 		ON generic_union_data.idTimecard_header = tmpTCUnits.idTimecard_header
                                                  AND generic_union_data.is_negative = tmpTCUnits.is_negative
                                                  AND generic_union_data.idunionlocal = tmpTCUnits.idunionlocal
                                                  AND generic_union_data.idcontract = tmpTCUnits.idcontract
                                                  AND generic_union_data.idscheduleoccupation = tmpTCUnits.idscheduleoccupation
                                                  AND generic_union_data.is_dga_vacation = tmpTCUnits.is_dga_vacation
                                                  AND generic_union_data.fringe_effective_date = tmpTCUnits.fringe_effective_date
             LEFT JOIN #generic_union_agg agg ON generic_union_data.idproject = agg.idproject
                                                 AND generic_union_data.idinvoice = agg.idinvoice
                                                 AND generic_union_data.ideor_employee = agg.ideor_employee
                                                 AND generic_union_data.ideor_loan_out_corp = agg.ideor_loan_out_corp
                                                 AND generic_union_data.idpay_sheet = agg.idpay_sheet
                                                 AND agg.idtimecard_header = generic_union_data.idtimecard_header
                                                 AND agg.is_negative = generic_union_data.is_negative
                                                 AND agg.idunionlocal = generic_union_data.idunionlocal
                                                 AND agg.idcontract = generic_union_data.idcontract
                                                 AND agg.idscheduleoccupation = generic_union_data.idscheduleoccupation
                                                 AND agg.union_id = generic_union_data.union_id

      --
      --	round IAP hours to nearest 10th, and set pen and emp hours equal
      --
      UPDATE #generic_union_data
      SET    pension_hours = 0.00 + ROUND(pension_hours, 1),
             emp_hours = 0.00 + ROUND(emp_hours, 1)
      WHERE  is_iap = 1;

      UPDATE #generic_union_keys_patch
      SET    benefit_group = isnull(p.benefit_group, BenefitGroup.benefit_group),
             benefit_grp_id = isnull(p.benefit_grp_id, cbg.benefit_grp_id),
             rate_group = isnull(p.rate_group, unContBenefit.rate_group)
      FROM   #generic_union_keys_patch p
             INNER JOIN Capspay.Hg_Schedule_Occupation hgScheduleOcc ON p.idscheduleoccupation = hgScheduleOcc.schedule_occupation_id
             INNER JOIN Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
             INNER JOIN Capspay.Hg_Union_Contract unCont ON hgSchedule.union_contract_id = unCont.union_contract_id
             INNER JOIN (SELECT DISTINCT
                                union_contract_id,
                                rate_group,
                                benefit_group_id
                         FROM   Capspay.Hg_Union_Contract_Benefit_Group
                         WHERE  is_deleted = 0) unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
             INNER JOIN Capspay.Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id
             INNER JOIN Capspay.Hg_Contract cont ON unCont.contract_id = cont.contract_id
             INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
             INNER JOIN Capspay.Cc_Benefit_Group BenefitGroup ON unContBenefit.benefit_group_id = BenefitGroup.benefit_group_id
                                                                 AND BenefitGroup.is_deleted = 0
             INNER JOIN Capspay.Cl_Client_Benefit_Grp cbg ON p.idclient = cbg.client_id
                                                             AND cbg.benefit_group_id = BenefitGroup.benefit_group_id
                                                             AND cbg.is_deleted = 0
      WHERE  isnull(p.benefit_group, '') = ''
              OR isnull(p.benefit_grp_id, '') = ''
              OR isnull(p.rate_group, '') = '';

      UPDATE #generic_union_data
      SET    rate_group = p.rate_group,
             benefit_group = p.benefit_group
      FROM   #generic_union_data gd
             JOIN #generic_union_keys_patch p ON gd.idtimecard_header = p.idtimecard_header
                                                 --		AND gd.idtimecard_day = p.idtimecard_day
                                                 AND gd.idscheduleoccupation = p.idscheduleoccupation;

      DECLARE
        @P_Schedule_Occupation_Id BIGINT,
        @P_Contract_Id            BIGINT,
        @P_Union_Local_Id         BIGINT,
        @P_Work_Date              DATE;

      CREATE TABLE #t_occs
        (
           schedule_occupation_id BIGINT,
           contract_id            BIGINT,
           union_local_id         BIGINT,
           work_date              DATE,
           benefit_group          VARCHAR(10),
           effective_date         DATE,
           union_code             VARCHAR(20),
           rate_group             VARCHAR(20),
           production_code        VARCHAR(20),
           row_id                 INT
        );

      DECLARE C1 CURSOR FOR
        SELECT DISTINCT
               idscheduleoccupation,
               idcontract,
               idunionlocal,
               work_start_date
        FROM   #generic_union_data;

      OPEN C1;

      FETCH Next FROM C1 INTO @P_Schedule_Occupation_Id, @P_Contract_Id, @P_Union_Local_Id, @P_Work_Date;

      WHILE @@FETCH_STATUS = 0
        BEGIN
            INSERT INTO #t_occs
            SELECT *
            FROM   [CapsPay].fn_get_union_rate_group_info (@P_Schedule_Occupation_Id, @P_Contract_Id, @P_Union_Local_Id, @P_Work_Date)

            FETCH Next FROM C1 INTO @P_Schedule_Occupation_Id, @P_Contract_Id, @P_Union_Local_Id, @P_Work_Date;
        END;

      CLOSE C1;

      DEALLOCATE C1;

      UPDATE #generic_union_data
      SET    rate_group = t.rate_group,
             benefit_group = t.benefit_group
      FROM   #generic_union_data gd
             JOIN #t_occs t ON gd.idscheduleoccupation = t.schedule_occupation_id
                               AND gd.idcontract = t.contract_id
                               AND gd.idunionlocal = t.union_local_id
                               AND gd.work_start_date = t.work_date
						 WHERE (@P_Rate_Group_From IS NULL OR t.rate_group IN (SELECT rate_group_id
                                                        FROM   #tmp_rate_group_id))

      IF OBJECT_ID('tempdb..#t_occs') IS NOT NULL
        DROP TABLE #t_occs

      IF OBJECT_ID('tempdb..#tmpTx2') IS NOT NULL
        DROP TABLE #tmptx2

      IF OBJECT_ID('tempdb..#tmpTCUnits') IS NOT NULL
        DROP TABLE #tmptcunits

      IF OBJECT_ID('tempdb..#generic_keys_union_ded') IS NOT NULL
        DROP TABLE #generic_keys_union_ded

      IF OBJECT_ID('tempdb..#generic_keys_ded') IS NOT NULL
        DROP TABLE #generic_keys_ded

      IF OBJECT_ID('tempdb..#generic_union_agg') IS NOT NULL
        DROP TABLE #generic_union_agg

      IF OBJECT_ID('tempdb..#generic_union_agg2') IS NOT NULL
        DROP TABLE #generic_union_agg2

      IF OBJECT_ID('tempdb..#generic_union_data2') IS NOT NULL
        DROP TABLE #generic_union_data2

      IF OBJECT_ID('tempdb..#generic_dates') IS NOT NULL
        DROP TABLE #generic_dates

      ---------------created for concatenating the dates using stuff function
      IF OBJECT_ID('tempdb..#generic_dates_stuff') IS NOT NULL
        DROP TABLE #generic_dates_stuff

      ---------------created for concatenating the dates using stuff function
      IF OBJECT_ID('tempdb..#generic_union_keys_stuff') IS NOT NULL
        DROP TABLE #generic_union_keys_stuff

      IF OBJECT_ID('tempdb..#generic_dates_stuff2') IS NOT NULL
        DROP TABLE #generic_dates_stuff2

      IF OBJECT_ID('tempdb..#generic_dates_stuff3') IS NOT NULL
        DROP TABLE #generic_dates_stuff3

      IF OBJECT_ID('tempdb..#generic_union_keys_patch') IS NOT NULL
        DROP TABLE #generic_union_keys_patch
  END 
GO
GRANT EXECUTE ON  [CapsPay].[rp_generic_union] TO [db_executor]
GO
