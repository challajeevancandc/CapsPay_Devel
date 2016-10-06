SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_generic_union] @P_Office              TINYINT,
                                              @P_Client_Id           VARCHAR(MAX),
                                              @P_Project_Id          VARCHAR(MAX),
                                              @P_Invoice_Group_From  BIGINT,
                                              @P_Invoice_Group_To    BIGINT,
                                              @P_Invoice_From        BIGINT,
                                              @P_Invoice_To          BIGINT,
                                              @P_Batch_From          BIGINT,
                                              @P_Batch_To            BIGINT,
                                              @P_Union_Local_Id_From VARCHAR(MAX),
                                              @P_Union_Local_Id_To   VARCHAR(MAX),
                                              @P_Contract_Id_From    VARCHAR(MAX),
                                              @P_Contract_Id_To      VARCHAR(MAX),
                                              @P_Work_State_From     VARCHAR(MAX),
                                              @P_Work_State_To       VARCHAR(MAX),
                                              @P_Rate_Group_From     VARCHAR(MAX),
                                              @P_Rate_Group_To       VARCHAR(MAX),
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
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      --  -----------------------------------
      --  check for valid parameters/set defaults
      --  -----------------------------------
      DECLARE @SWGV_emptyString VARCHAR(8000)
      DECLARE @SWGV_idbenefit_group VARCHAR(8000)

      SET @SWGV_emptyString = SPACE(20)

      IF @P_Aggregate_By IS NULL
        SET @P_Aggregate_By = 'Invoice'

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmpTx

      IF OBJECT_ID('tempdb..#tmpTx2') IS NOT NULL
        DROP TABLE #tmpTx2

      IF OBJECT_ID('tempdb..#tmpTCUnits') IS NOT NULL
        DROP TABLE #tmpTCUnits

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
           idInvoice            BIGINT,
           ideor_employee       BIGINT,
           ssn                  VARCHAR(20),
           ideor_loan_out_corp  BIGINT,
           idPay_sheet          BIGINT NOT NULL DEFAULT '0',
           idClient             BIGINT NOT NULL DEFAULT '0',
           idTimecard_header    BIGINT NOT NULL DEFAULT '0',
           idUnionLocal         BIGINT DEFAULT NULL,
           idContract           BIGINT DEFAULT NULL,
           idTimecard_day       BIGINT NOT NULL DEFAULT '0',
           is_date_range        TINYINT,
           payroll_end_date     VARCHAR(10) DEFAULT NULL,
           idScheduleOccupation BIGINT DEFAULT NULL
        );

      CREATE INDEX ix_aggregate_by
        ON #generic_keys_union_ded(aggregate_by);

      CREATE INDEX ix_ssn
        ON #generic_keys_union_ded(ssn);

      CREATE INDEX ix_idInvoice
        ON #generic_keys_union_ded(idInvoice);

      CREATE INDEX ix_ideor_employee
        ON #generic_keys_union_ded(ideor_employee);

      CREATE INDEX ix_idTimecard_header
        ON #generic_keys_union_ded(idTimecard_header);

      CREATE INDEX ix_idClient
        ON #generic_keys_union_ded(idClient);

      CREATE TABLE #generic_keys_ded
        (
           aggregate_by         VARCHAR(50),
           idInvoice            BIGINT,
           ideor_employee       BIGINT,
           ssn                  VARCHAR(20),
           ideor_loan_out_corp  BIGINT,
           idPay_sheet          BIGINT NOT NULL DEFAULT 0,
           idClient             BIGINT NOT NULL DEFAULT 0,
           idTimecard_header    BIGINT NOT NULL DEFAULT 0,
           idUnionLocal         BIGINT DEFAULT NULL,
           idContract           BIGINT DEFAULT NULL,
           idTimecard_day       BIGINT NOT NULL DEFAULT 0,
           is_date_range        TINYINT,
           payroll_end_date     VARCHAR(10) DEFAULT NULL,
           idScheduleOccupation BIGINT DEFAULT NULL
        );

      CREATE INDEX ix_aggregate_by
        ON #generic_keys_ded(aggregate_by);

      CREATE INDEX ix_ssn
        ON #generic_keys_ded(ssn);

      CREATE INDEX ix_idInvoice
        ON #generic_keys_ded(idInvoice);

      CREATE INDEX ix_ideor_employee
        ON #generic_keys_ded(ideor_employee);

      CREATE INDEX ix_idTimecard_header
        ON #generic_keys_ded(idTimecard_header);

      CREATE INDEX ix_idClient
        ON #generic_keys_ded(idClient);


      CREATE TABLE #generic_union_agg
        (
           idProject             BIGINT,
           aggregate_by          VARCHAR(50),
           idInvoice             BIGINT,
           ideor_employee        BIGINT,
           ssn                   VARCHAR(20),
           ideor_loan_out_corp   BIGINT,
           idPay_sheet           BIGINT NOT NULL DEFAULT '0',
           idTimecard_header     BIGINT NOT NULL DEFAULT '0',
           is_negative           INT NOT NULL DEFAULT '0',
           idUnionLocal          BIGINT DEFAULT NULL,
           idContract            BIGINT DEFAULT NULL,
           idScheduleOccupation  BIGINT DEFAULT NULL,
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

      CREATE INDEX ix_aggregate_by
        ON #generic_union_agg(aggregate_by);

      CREATE INDEX ix_ssn
        ON #generic_union_agg(ssn);

      CREATE INDEX ix_idInvoice
        ON #generic_union_agg(idInvoice);

      CREATE INDEX ix_ideor_employee
        ON #generic_union_agg(ideor_employee);

      CREATE INDEX ix_idTimecard_header
        ON #generic_union_agg(idTimecard_header);

      CREATE INDEX ix_idUnionLocal
        ON #generic_union_agg(idUnionLocal);

      CREATE INDEX ix_idContract
        ON #generic_union_agg(idContract);

      CREATE INDEX ix_idScheduleOccupation
        ON #generic_union_agg(idScheduleOccupation)

      CREATE TABLE #tmpTx
        (
           idtable                BIGINT IDENTITY PRIMARY KEY,
           aggregate_by           VARCHAR(50),
           idInvoice              BIGINT,
           ideor_employee         BIGINT,
           ssn                    VARCHAR(20),
           ideor_loan_out_corp    BIGINT,
           idPay_sheet            BIGINT NOT NULL,
           idTimecard_header      BIGINT NOT NULL DEFAULT '0',
           idTimecard_day         BIGINT NOT NULL DEFAULT '0',
           rowNumber              INT,
           TxType                 VARCHAR(1) NOT NULL DEFAULT '',
           idContract             BIGINT DEFAULT NULL,
           idScheduleOccupation   BIGINT DEFAULT NULL,
           fringe_sub_type        VARCHAR(50) DEFAULT NULL,
           fringe_effective_date  DATE,
           is_negative            INT NOT NULL DEFAULT '0',
           payroll_end_date       VARCHAR(10) DEFAULT NULL,
           idUnionLocal           BIGINT NOT NULL DEFAULT '0',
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
           is_401K                TINYINT NOT NULL DEFAULT '0',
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

      CREATE INDEX ix_aggregate_by
        ON #tmpTx(aggregate_by);

      CREATE INDEX ix_ssn
        ON #tmpTx(ssn);

      CREATE INDEX ix_idInvoice
        ON #tmpTx(idInvoice);

      CREATE INDEX ix_ideor_employee
        ON #tmpTx(ideor_employee);

      CREATE INDEX ix_idTimecard_header
        ON #tmpTx(idTimecard_header);

      CREATE INDEX ix_idTimecard_day
        ON #tmpTx(idTimecard_day);

      CREATE INDEX ix_idUnionLocal
        ON #tmpTx(idUnionLocal);

      CREATE INDEX ix_idContract
        ON #tmpTx(idContract);

      CREATE INDEX ix_idScheduleOccupation
        ON #tmpTx(idScheduleOccupation);

      CREATE INDEX ix_occ_description
        ON #tmpTx(occ_description);

      CREATE TABLE #generic_dates
        (
           aggregate_by          VARCHAR(50),
           ssn                   VARCHAR(20),
           ideor_loan_out_corp   BIGINT,
           -- 	idTimecard_header BIGINT NOT NULL DEFAULT '0',
           idUnionLocal          BIGINT DEFAULT NULL,
           idContract            BIGINT DEFAULT NULL,
           idScheduleOccupation  BIGINT DEFAULT NULL,
           fringe_effective_date DATE,
           work_date             DATE,
           work_dates_string     VARCHAR(4000)
        );

      CREATE INDEX ix_aggregate_by
        ON #generic_dates(aggregate_by);

      CREATE INDEX ix_ssn
        ON #generic_dates(ssn);

      --	INDEX ix_idTimecard_header (idTimecard_header),
      CREATE INDEX ix_idUnionLocal
        ON #generic_dates(idUnionLocal);

      CREATE INDEX ix_idContract
        ON #generic_dates(idContract);

      CREATE INDEX ix_idScheduleOccupation
        ON #generic_dates(idScheduleOccupation);

      CREATE TABLE #tmpTCUnits
        (
           aggregate_by          VARCHAR(50),
           ssn                   VARCHAR(20),
           ideor_loan_out_corp   BIGINT,
           --	idTimecard_header BIGINT,
           is_negative           INT NOT NULL DEFAULT '0',
           idUnionLocal          BIGINT,
           idContract            BIGINT,
           idScheduleOccupation  BIGINT,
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

      CREATE INDEX ix_aggregate_by
        ON #tmpTCUnits(aggregate_by);

      CREATE INDEX ix_ssn
        ON #tmpTCUnits(ssn);

      CREATE INDEX ix_idUnionLocal
        ON #tmpTCUnits(idUnionLocal);

      CREATE INDEX ix_idContract
        ON #tmpTCUnits(idContract);

      CREATE INDEX ix_idScheduleOccupation
        ON #tmpTCUnits(idScheduleOccupation);

      --	---------------------------
      -- 	Keys
      --	---------------------------
      -- CREATE TABLE if not exists 
	PRINT '200'
      INSERT INTO #generic_union_keys (
           aggregate_by,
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
           scale_gross
		)
      SELECT     MAX(CASE @P_Aggregate_By
                       WHEN 'Invoice' THEN
                         convert(varchar(50), isnull( inv.invoice_num, 0))
                       WHEN 'Project' THEN
                         isnull(proj.Proj_Name, '')
                       WHEN 'Rate Group' THEN
                          isnull(unContBenefit.rate_group, '')
                       WHEN 'Venue' THEN
                         isnull(CAST(cli.Client_Id AS VARCHAR), '')
                       ELSE
                         CONVERT(VARCHAR(50), isnull(inv.invoice_num, ''))
                     END) AS aggregate_by,
                 MAX(inv.Invoice_id) idInvoice,
                 MAX(tcHeader.eor_employee_id) ideor_employee,
                 MAX(isnull(em.SSN, '')) AS ssn,
                 MAX(isnull(sheet.eor_loan_out_corp_id, 0)) AS ideor_loan_out_corp,
                 MAX(office.Process_Center_Name),
                 MAX(sheet.Pay_sheet_id),
                 MAX(sheet.payee),
                 MAX(tcHeader.Timecard_header_id),
                 isnull(pcGross.Timecard_day_id, 0) AS idTimecard_day,
                 MAX(isnull(CONVERT(SMALLINT, payType.is_fringeable), 0)) AS is_fringeable_day,
				 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 NULL AS fringe_effective_date,
                 MAX(cli.Client_id),
                 MAX(batch.Project_id),
                 MAX(pcGross.project_employee_id),
                 MAX(iif(COALESCE(pcGross.work_end_date, pcGross.work_start_date) > tcHeader.Start_of_Week, COALESCE(pcGross.work_end_date, pcGross.work_start_date), tcHeader.Start_of_Week)) AS
                 payroll_end_date
                 ,
                 MAX(pcGross.Schedule_Occupation_id),
                 MAX(pcGross.Contract_id),
				 MAX(ct.contract_type) as contract_type,
                 MAX(cont.contract_name),
                 -- MAX(pcGross.Union_Local_id),
				 unLocal.Union_Local_id,
                 MIN(isnull(unContBenefit.rate_group, '')) AS rate_group,
				 -- SPACE(20) AS rate_group,
                 -- MAX(unLocal.union_id),
				 unLocal.union_id,
                 MAX(unLocal.description) AS union_name,
                 MAX(unLocal.parent_union),
				 MAX(CONVERT(SMALLINT, unLocal.is_non_union)),
                 MAX(COALESCE(hgScheduleOcc.occ_code, '')) AS occ_code,
                 MAX(COALESCE(hgScheduleOcc.description, '')) AS occ_description,
                 MAX(iif(isnull(benefit_hourly_scale_rate, 0) != 0, benefit_hourly_scale_rate, iif(isnull(hourly_scale_rate, 0) != 0, hourly_scale_rate, 0))) AS scale_rate,
                 MIN(pcGross.work_start_date) AS work_start_date,
                 MAX(pcGross.work_end_date) AS work_end_date,
                 iif(DATEDIFF(DAY, MIN(pcGross.work_start_date), MAX(pcGross.work_end_date)) <> 0, 1, 0) AS is_date_range,
                 NULL AS work_dates,
                 iif(MAX(tt.timecard_type) = 'HRC'
                     AND MAX(pcGross.work_end_date) != MIN(pcGross.work_start_date), DATEDIFF(DAY, MIN(pcGross.work_start_date), MAX(pcGross.work_end_date))
                                                                                     + 1, COUNT(DISTINCT iif(isnull(pcGross.actual_work_hours, 0) != 0, pcGross.work_start_date, NULL))) AS work_days,
                 SUM(isnull(pcGross.actual_work_hours, 0)) AS actual_work_hours,
                 SUM(iif(tcHeader.rate_units = 'H', isnull(pcGross.g_hours, 0), 0)) AS pay_units,
                 iif(payType.description = 'DGA VACATION', 1, 0) AS is_dga_vacation,
                 iif(MAX(tt.timecard_type) = 'HRC'
                     AND MAX(pcGross.work_end_date) != MIN(pcGross.work_start_date), DATEDIFF(DAY, MIN(pcGross.work_start_date), MAX(pcGross.work_end_date))
                                                                                     + 1, COUNT(DISTINCT iif(isnull(payType.is_fringeable, 0) = 1, pcGross.work_start_date, NULL))) AS pension_days,
                 SUM(isnull(ROUND(pcGross.g_pension_hours, 1), 0)) AS Pension_Hours,
                 SUM(iif(isnull(payType.is_fringeable, 0) = 1, isnull(pcGross.g_gross, 0), 0)) AS pension_gross,
                 SUM(isnull(pcGross.g_gross, 0)) AS total_gross,
                 ROUND(SUM(iif(isnull(payType.is_fringeable, 0) = 1, (iif(isnull(benefit_hourly_scale_rate, 0) != 0, benefit_hourly_scale_rate,
                                                                      iif(isnull(hourly_scale_rate, 0) != 0, hourly_scale_rate, 0))
                                                                      *
                                                                                isnull(pcGross.g_pension_hours, 0)), 0)), 2, 1) AS scale_gross
      FROM       capspay.pr_invoice_group inv_grp
      INNER JOIN capspay.pr_invoice inv ON inv_grp.Invoice_group_id = inv.Invoice_group_id
                                   AND inv.Is_Deleted = 0
                                   AND inv_grp.Is_Deleted = 0
      INNER JOIN capspay.pa_batch batch ON inv.Invoice_id = batch.Invoice_id
                                   AND batch.Is_Deleted = 0
      INNER JOIN capspay.cl_client cli ON inv_grp.Client_id = cli.Client_id
      INNER JOIN capspay.cl_project proj ON inv_grp.Project_id = proj.Project_id
      INNER JOIN capspay.tc_timecard_header tcHeader ON batch.batch_id = tcHeader.batch_id
                                                AND tcHeader.Is_Deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN capspay.tc_timecard_gross pcGross ON tcHeader.timecard_header_id = pcGross.timecard_header_id
                                              AND pcGross.Is_Deleted = 0
      INNER JOIN capspay.pr_pay_type payType ON pcGross.Pay_type_id = payType.Pay_type_id
                                        AND payType.is_fringeable = 1
      INNER JOIN capspay.ps_pay_sheet sheet ON tcHeader.Pay_sheet_id = sheet.Pay_sheet_id
                                       AND sheet.Is_Deleted = 0
      INNER JOIN capspay.eo_eor_employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
	  INNER JOIN capspay.eo_eor_employee_master em on eor_emp.eor_employee_master_id = em.eor_employee_master_id
      INNER JOIN capspay.hg_schedule_occupation hgScheduleOcc ON pcGross.Schedule_Occupation_id = hgScheduleOcc.Schedule_Occupation_id
      INNER JOIN capspay.hg_schedule hgSchedule ON hgScheduleOcc.Schedule_id = hgSchedule.Schedule_id
      INNER JOIN capspay.hg_union_contract unCont ON hgSchedule.Union_Contract_id = unCont.Union_Contract_id

      LEFT JOIN  capspay.hg_union_contract_benefit_group unContBenefit ON unCont.Union_Contract_Id = unContBenefit.Union_Contract_id
                                                                  AND unContBenefit.Is_Deleted = 0
      INNER JOIN capspay.ax_union_local unLocal ON unCont.Union_Local_Id = unLocal.Union_Local_id
      INNER JOIN capspay.hg_contract cont ON unCont.Contract_id = cont.Contract_id
	  INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      INNER JOIN capspay.ax_office office ON inv_grp.Office_id = office.Office_Id
	 -- LEFT JOIN [CapsPay].fn_get_union_rate_group_info(pcGross.[Schedule_Occupation_Id], pcGross.[Contract_Id], pcGross.[Union_Local_Id], pcGross.[Work_Start_Date]) urgi
	 -- ON urgi.Schedule_Occupation_id = pcGross.Schedule_Occupation_Id 
		--AND urgi.Contract_Id = pcgross.Contract_id 
		--AND rgi.Union_Local_Id = pcGross.Union_Local_id 
		--AND urgi.work_start_date = pcGross.work_start_date
	 --   and urgi.row_id = 1
      WHERE      inv_grp.EOR_id = @P_Eor_Id
                 AND (@P_Invoice_Group_From IS NULL
                       OR (inv_grp.Invoice_group_Id >= @P_Invoice_Group_From
                           AND inv_grp.Invoice_group_Id <= @P_Invoice_Group_to))
                 AND (@P_Invoice_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_From
                           AND inv.invoice_num <= @P_Invoice_To))
                 AND (@P_Batch_To IS NULL
                       OR (batch.Batch_Id >= @P_Batch_To
                           AND batch.Batch_Id <= @P_Batch_To))
                 AND (@P_Office IS NULL
                       OR (office.Office_id = @P_Office))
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
                       OR (unLocal.Union_Local_Id IN (SELECT union_local_id
                                           FROM   #tmp_union_local_id)))
                 AND (@P_Work_State_From IS NULL
                       OR (pcGross.work_state >=@P_Work_State_From
                           AND pcGross.work_state <=@P_Work_State_To))
                 AND (@P_Rate_Group_From IS NULL
                       OR (unContBenefit.rate_group IN (select rate_group_id FROM #tmp_rate_group_id)))
                 AND (@P_Contract_Id_From IS NULL
                       OR (cont.contract_id IN (SELECT contract_id
                                           FROM   #tmp_contract_id)))
                 AND ((@P_Show_Adjustment = 0
                       AND batch.Batch_Type != 'Adjustment') -- exclude adjustments 
                       OR (@P_Show_Adjustment = 2
                           AND batch.Batch_Type = 'Adjustment') -- adjustments only
                       OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                     )
                 AND (inv_grp.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_From IS NOT NULL
                            AND @P_Invoice_Group_From = @P_Invoice_Group_to)
                            OR (@P_Invoice_From IS NOT NULL
                                AND @P_Invoice_From = @P_Invoice_To)
                            OR (@P_Batch_To IS NOT NULL
                                AND @P_Batch_To = @P_Batch_To)))
      GROUP      BY
        tcHeader.Timecard_header_id,
        isnull(pcGross.Timecard_day_id, 0),
		isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0),
		unLocal.Union_Id,
        unLocal.Union_Local_Id,
        unCont.Contract_Id,
        pcGross.Schedule_Occupation_Id,
        iif(payType.description = 'DGA VACATION', 1, 0)
      UNION ALL
      SELECT     MAX(CASE @P_Aggregate_By
                       WHEN 'Invoice' THEN
                         convert(varchar(20), isnull(inv.invoice_num, ''))
                       WHEN 'Project' THEN
                         isnull(proj.Proj_Name, '')
                       WHEN 'Rate Group' THEN
                         isnull(unContBenefit.rate_group, '')
				--		 SPACE(20)
                       WHEN 'Venue' THEN
                         isnull(CAST(cli.Client_Id AS VARCHAR), '')
                       ELSE
                         convert(varchar(20), isnull(inv.invoice_num, ''))
                     END) AS aggregate_by,
                 MAX(inv.Invoice_Id) idInvoice,
                 MAX(eor_emp.eor_employee_Id) ideor_employee,
                 MAX(isnull(em.SSN, '')) AS ssn,
                 MAX(isnull(sheet.eor_loan_out_corp_id, 0)) AS ideor_loan_out_corp,
                 MAX(office.Process_Center_Name),
                 MAX(sheet.Pay_sheet_id),
                 MAX(sheet.payee),
                 MAX(tcHeader.Timecard_header_Id),
                 isnull(pcGross.Timecard_day_Id, 0) AS idTimecard_day,
                 MAX(isnull(CONVERT(SMALLINT, payType.is_fringeable), 0)) AS is_fringeable_day,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 NULL AS fringe_effective_date,
                 MAX(cli.Client_Id),
                 MAX(batch.Project_Id),
                 MAX(pcGross.project_employee_id),
                 MAX(iif(COALESCE(pcGross.work_end_date, pcGross.work_start_date) > tcHeader.Start_of_Week, COALESCE(pcGross.work_end_date, pcGross.work_start_date), tcHeader.Start_of_Week)) AS
                 payroll_end_date
                 ,
                 MAX(pcGross.Schedule_Occupation_Id),
                 MAX(pcGross.Contract_Id),
                 MAX(ct.contract_type),
                 MAX(cont.contract_name),
                 -- MAX(pcGross.Union_Local_Id),
				 unLocal.Union_Local_Id,
                 MIN(isnull(unContBenefit.rate_group, '')) AS rate_group,
				 -- SPACE(20) AS rate_group,
                 -- MAX(unLocal.union_id),
				 unLocal.union_id,
                 MAX(unLocal.description) AS union_name,
                 MAX(unLocal.parent_union),
				 MAX(CONVERT(SMALLINT, unLocal.is_non_union)),
                 MAX(COALESCE(hgScheduleOcc.occ_code, '')) AS occ_code,
                 MAX(COALESCE(hgScheduleOcc.description, '')) AS occ_description,
                 MAX(iif(isnull(benefit_hourly_scale_rate, 0) != 0, benefit_hourly_scale_rate, iif(isnull(hourly_scale_rate, 0) != 0, hourly_scale_rate, 0))) AS scale_rate,
                 MIN(pcGross.work_start_date) AS work_start_date,
                 MAX(pcGross.work_end_date) AS work_end_date,
                 iif(DATEDIFF(DAY, MIN(pcGross.work_start_date), MAX(pcGross.work_end_date)) <> 0, 1, 0) AS is_date_range,
                 NULL AS work_dates,
                 iif(MAX(tt.timecard_type) = 'HRC'
                     AND MAX(pcGross.work_end_date) != MIN(pcGross.work_start_date), DATEDIFF(DAY, MIN(pcGross.work_start_date), MAX(pcGross.work_end_date))
                                                                                     + 1, COUNT(DISTINCT iif(isnull(pcGross.actual_work_hours, 0) != 0, pcGross.work_start_date, NULL))) AS work_days,
                 SUM(isnull(pcGross.actual_work_hours, 0)) AS actual_work_hours,
                 SUM(iif(tcHeader.rate_units = 'H', isnull(pcGross.g_hours, 0), 0)) AS pay_units,
                 iif(payType.description = 'DGA VACATION', 1, 0) AS is_dga_vacation,
                 iif(MAX(tt.timecard_type) = 'HRC'
                     AND MAX(pcGross.work_end_date) != MIN(pcGross.work_start_date), DATEDIFF(DAY, MIN(pcGross.work_start_date), MAX(pcGross.work_end_date))
                                                                                     + 1, COUNT(DISTINCT iif(isnull(payType.is_fringeable, 0) = 1, pcGross.work_start_date, NULL))) AS pension_days,
                 SUM(isnull(ROUND(pcGross.g_pension_hours, 1), 0)) AS Pension_Hours,
                 SUM(iif(isnull(payType.is_fringeable, 0) = 1, isnull(pcGross.g_gross, 0), 0)) AS pension_gross,
                 SUM(isnull(pcGross.g_gross, 0)) AS total_gross,                 
                 ROUND(SUM(iif(isnull(payType.is_fringeable, 0) = 1, (iif(isnull(benefit_hourly_scale_rate, 0) != 0, benefit_hourly_scale_rate,
                                                                      iif(isnull(hourly_scale_rate, 0) != 0, hourly_scale_rate, 0))
                                                                      *
                                                                                isnull(pcGross.g_pension_hours, 0)), 0)), 2, 1) AS scale_gross
      FROM       CapsPay.pr_invoice_group inv_grp
      INNER JOIN CapsPay.pr_invoice inv ON inv_grp.Invoice_group_id = inv.Invoice_group_id
                                   AND inv.Is_Deleted = 0
                                   AND inv_grp.Is_Deleted = 0
      INNER JOIN CapsPay.pa_batch batch ON inv.Invoice_Id = batch.Invoice_Id
                                   AND batch.Is_Deleted = 0
      INNER JOIN CapsPay.cl_client cli ON inv_grp.Client_Id = cli.Client_Id
      INNER JOIN CapsPay.cl_project proj ON inv_grp.Project_Id = proj.Project_Id
      INNER JOIN CapsPay.tc_timecard_header tcHeader ON tcHeader.batch_Id = batch.batch_Id
                                                AND tcHeader.Is_Deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN capspay.tc_timecard_gross pcGross ON tcHeader.timecard_header_id = pcGross.timecard_header_id
                                              AND pcGross.Is_Deleted = 0
	  INNER JOIN (SELECT DISTINCT
                       Timecard_header_Id
                FROM   CapsPay.tc_timecard_deduction
                WHERE  Is_deleted = 0
                       AND deduction_type_id IN (535,644,755,1166,1167,1201,1213,1229,1235,1277)) AS tcd ON tcd.timecard_header_Id = tcHeader.Timecard_header_Id

      INNER JOIN CapsPay.pr_pay_type payType ON pcGross.Pay_type_Id = payType.Pay_type_id
                                        AND payType.is_fringeable = 0
      INNER JOIN CapsPay.ps_pay_sheet sheet ON tcHeader.Pay_sheet_Id = sheet.Pay_sheet_Id
                                       AND sheet.Is_Deleted = 0
      INNER JOIN CapsPay.eo_eor_employee eor_emp ON sheet.eor_employee_Id = eor_emp.eor_employee_Id
	  INNER JOIN capspay.eo_eor_employee_master em on eor_emp.eor_employee_master_id = em.eor_employee_master_id
      INNER JOIN CapsPay.hg_schedule_occupation hgScheduleOcc ON pcGross.Schedule_Occupation_Id = hgScheduleOcc.Schedule_Occupation_Id
      INNER JOIN CapsPay.hg_schedule hgSchedule ON hgScheduleOcc.Schedule_Id = hgSchedule.Schedule_Id
      INNER JOIN CapsPay.hg_union_contract unCont ON hgSchedule.Union_Contract_Id = unCont.Union_Contract_Id
      LEFT JOIN  CapsPay.hg_union_contract_benefit_group unContBenefit ON unCont.Union_Contract_Id = unContBenefit.Union_Contract_Id
                                                                  AND unContBenefit.Is_Deleted = 0
      INNER JOIN CapsPay.ax_union_local unLocal ON unCont.Union_Local_Id = unLocal.Union_Local_Id
      INNER JOIN CapsPay.hg_contract cont ON unCont.Contract_Id = cont.Contract_Id
      INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      INNER JOIN CapsPay.ax_office office ON inv_grp.Office_Id = office.Office_Id
      WHERE      inv_grp.EOR_Id = @P_Eor_Id
                 AND (@P_Invoice_Group_From IS NULL
                       OR (inv_grp.Invoice_group_Id >= @P_Invoice_Group_From
                           AND inv_grp.Invoice_group_Id <= @P_Invoice_Group_to))
                 AND (@P_Invoice_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_From
                           AND inv.invoice_num <= @P_Invoice_To))
                 AND (@P_Batch_To IS NULL
                       OR (batch.Batch_Id >= @P_Batch_To
                           AND batch.Batch_Id <= @P_Batch_To))
                 AND (@P_Office IS NULL
                       OR (office.Office_id = @P_Office))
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
                       OR (unLocal.union_local_id  IN (SELECT union_local_id
                                           FROM   #tmp_union_local_id)))
                 AND (@P_Work_State_From IS NULL
                       OR (pcGross.work_state >=@P_Work_State_From
                           AND pcGross.work_state <=@P_Work_State_To))
                 AND (@P_Rate_Group_From IS NULL
                       OR (unContBenefit.rate_group >= @P_Rate_Group_From
                           AND unContBenefit.rate_group <= @P_Rate_Group_To))
                 AND (@P_Contract_Id_From IS NULL
                       OR (cont.contract_id  IN (SELECT contract_id
                                           FROM   #tmp_contract_id)))
                 AND ((@P_Show_Adjustment = 0
                       AND batch.Batch_Type != 'Adjustment') -- exclude adjustments 
                       OR (@P_Show_Adjustment = 2
                           AND batch.Batch_Type = 'Adjustment') -- adjustments only
                       OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                     )
                 AND (inv_grp.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_From IS NOT NULL
                            AND @P_Invoice_Group_From = @P_Invoice_Group_to)
                            OR (@P_Invoice_From IS NOT NULL
                                AND @P_Invoice_From = @P_Invoice_To)
                            OR (@P_Batch_To IS NOT NULL
                                AND @P_Batch_To = @P_Batch_To)))
      GROUP      BY
        tcHeader.Timecard_header_Id,
        isnull(pcGross.Timecard_day_Id, 0),
        isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0),
        unLocal.Union_Local_Id,
		unLocal.Union_Id,
        unCont.Contract_Id,
        pcGross.Schedule_Occupation_Id,
        iif(payType.description = 'DGA VACATION', 1, 0);
PRINT '210'	
-- begin patch 2016-08-30: doubling when multiple rate groups span work dates 
      IF OBJECT_ID('tempdb..#generic_union_keys_patch') IS NOT NULL
        DROP TABLE #generic_union_keys_patch
	    CREATE TABLE #generic_union_keys_patch 
		  (
			ideor_employee BIGINT,
			idtimecard_header BIGINT, 
			idtimecard_day BIGINT, 
			idscheduleoccupation BIGINT, 
			idClient BIGINT,
			benefit_group VARCHAR(50), 
			benefit_grp_id VARCHAR(20), 
			rate_group VARCHAR(20), 
			benefit_union_code VARCHAR(50), 
			parent_union VARCHAR(50),
			is_negative SMALLINT,
			idUnionLocal BIGINT,
			idContract BIGINT,
			is_DGA_Vacation SMALLINT
		   );

    	 CREATE INDEX idx_generic_union_keys_patch ON #generic_union_keys_patch (idtimecard_header, idtimecard_day, idscheduleoccupation);

PRINT '220'
	  INSERT INTO #generic_union_keys_patch 
		(ideor_employee, 
		 idtimecard_header, 
		 idtimecard_day, 
		 is_negative, 
		 idUnionLocal, 
		 idContract, 
		 idScheduleOccupation,
		 idClient,
		 rate_group,
		 is_DGA_Vacation
		 )
      SELECT  MAX(tcHeader.eor_employee_id) ideor_employee,
                 MAX(tcHeader.Timecard_header_id),
                 isnull(pcGross.Timecard_day_id, 0) AS idTimecard_day,
				 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
				 MAX(pcGross.Union_Local_Id),
				 MAX(pcGross.Contract_Id),
				 pcGross.Schedule_Occupation_Id,
                 MAX(cli.Client_Id),
                 MAX(isnull(unContBenefit.rate_group, '')) AS rate_group,
                 iif(payType.description = 'DGA VACATION', 1, 0) AS is_dga_vacation
      FROM       capspay.pr_invoice_group inv_grp
      INNER JOIN capspay.pr_invoice inv ON inv_grp.Invoice_group_id = inv.Invoice_group_id
                                   AND inv.Is_Deleted = 0
                                   AND inv_grp.Is_Deleted = 0
      INNER JOIN capspay.pa_batch batch ON inv.Invoice_id = batch.Invoice_id
                                   AND batch.Is_Deleted = 0
      INNER JOIN capspay.cl_client cli ON inv_grp.Client_id = cli.Client_id
      INNER JOIN capspay.cl_project proj ON inv_grp.Project_id = proj.Project_id
      INNER JOIN capspay.tc_timecard_header tcHeader ON batch.batch_id = tcHeader.batch_id
                                                AND tcHeader.Is_Deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN capspay.tc_timecard_gross pcGross ON tcHeader.timecard_header_id = pcGross.timecard_header_id
                                              AND pcGross.Is_Deleted = 0
      INNER JOIN capspay.pr_pay_type payType ON pcGross.Pay_type_id = payType.Pay_type_id
                                        AND payType.is_fringeable = 1
      INNER JOIN capspay.ps_pay_sheet sheet ON tcHeader.Pay_sheet_id = sheet.Pay_sheet_id
                                       AND sheet.Is_Deleted = 0
      INNER JOIN capspay.eo_eor_employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
	  INNER JOIN capspay.eo_eor_employee_master em on eor_emp.eor_employee_master_id = em.eor_employee_master_id
      INNER JOIN capspay.hg_schedule_occupation hgScheduleOcc ON pcGross.Schedule_Occupation_id = hgScheduleOcc.Schedule_Occupation_id
      INNER JOIN capspay.hg_schedule hgSchedule ON hgScheduleOcc.Schedule_id = hgSchedule.Schedule_id
      INNER JOIN capspay.hg_union_contract unCont ON hgSchedule.Union_Contract_id = unCont.Union_Contract_id

      LEFT JOIN  capspay.hg_union_contract_benefit_group unContBenefit ON unCont.Union_Contract_Id = unContBenefit.Union_Contract_id
                                                                  AND unContBenefit.Is_Deleted = 0
      INNER JOIN capspay.ax_union_local unLocal ON unCont.Union_Local_Id = unLocal.Union_Local_id
      INNER JOIN capspay.hg_contract cont ON unCont.Contract_id = cont.Contract_id
	  INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      INNER JOIN capspay.ax_office office ON inv_grp.Office_id = office.Office_Id
      WHERE      inv_grp.EOR_id = @P_Eor_Id
                 AND (@P_Invoice_Group_From IS NULL
                       OR (inv_grp.Invoice_group_Id >= @P_Invoice_Group_From
                           AND inv_grp.Invoice_group_Id <= @P_Invoice_Group_to))
                 AND (@P_Invoice_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_From
                           AND inv.invoice_num <= @P_Invoice_To))
                 AND (@P_Batch_To IS NULL
                       OR (batch.Batch_Id >= @P_Batch_To
                           AND batch.Batch_Id <= @P_Batch_To))
                 AND (@P_Office IS NULL
                       OR (office.Office_id = @P_Office))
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
                       OR (unLocal.Union_Local_Id  IN (SELECT union_local_id
                                           FROM   #tmp_union_local_id)))
                 AND (@P_Work_State_From IS NULL
                       OR (pcGross.work_state >=@P_Work_State_From
                           AND pcGross.work_state <=@P_Work_State_To))
                 AND (@P_Rate_Group_From IS NULL
                       OR (unContBenefit.rate_group  IN (SELECT rate_group_id
                                           FROM   #tmp_rate_group_id)))
                 AND (@P_Contract_Id_From IS NULL
                       OR (cont.contract_id  IN (SELECT contract_id
                                           FROM   #tmp_contract_id)))
                 AND ((@P_Show_Adjustment = 0
                       AND batch.Batch_Type != 'Adjustment') -- exclude adjustments 
                       OR (@P_Show_Adjustment = 2
                           AND batch.Batch_Type = 'Adjustment') -- adjustments only
                       OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                     )
                 AND (inv_grp.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_From IS NOT NULL
                            AND @P_Invoice_Group_From = @P_Invoice_Group_to)
                            OR (@P_Invoice_From IS NOT NULL
                                AND @P_Invoice_From = @P_Invoice_To)
                            OR (@P_Batch_To IS NOT NULL
                                AND @P_Batch_To = @P_Batch_To)))
      GROUP      BY
        tcHeader.Timecard_header_id,
        isnull(pcGross.Timecard_day_id, 0),
		isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0),
        unLocal.Union_Local_Id,
        unCont.Contract_Id,
        pcGross.Schedule_Occupation_Id,
        iif(payType.description = 'DGA VACATION', 1, 0)
      UNION ALL
      SELECT     MAX(eor_emp.eor_employee_Id) ideor_employee,
                 MAX(tcHeader.Timecard_header_Id),
                 isnull(pcGross.Timecard_day_Id, 0) AS idTimecard_day,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 MAX(pcGross.Union_Local_Id),
                 MAX(pcGross.Contract_Id),
                 MAX(pcGross.Schedule_Occupation_Id),
                 MAX(cli.Client_Id),
                 MAX(isnull(unContBenefit.rate_group, '')) AS rate_group,
                 iif(payType.description = 'DGA VACATION', 1, 0) AS is_dga_vacation
      FROM       CapsPay.pr_invoice_group inv_grp
      INNER JOIN CapsPay.pr_invoice inv ON inv_grp.Invoice_group_id = inv.Invoice_group_id
                                   AND inv.Is_Deleted = 0
                                   AND inv_grp.Is_Deleted = 0
      INNER JOIN CapsPay.pa_batch batch ON inv.Invoice_Id = batch.Invoice_Id
                                   AND batch.Is_Deleted = 0
      INNER JOIN CapsPay.cl_client cli ON inv_grp.Client_Id = cli.Client_Id
      INNER JOIN CapsPay.cl_project proj ON inv_grp.Project_Id = proj.Project_Id
      INNER JOIN CapsPay.tc_timecard_header tcHeader ON tcHeader.batch_Id = batch.batch_Id
                                                AND tcHeader.Is_Deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN capspay.tc_timecard_gross pcGross ON tcHeader.timecard_header_id = pcGross.timecard_header_id
                                              AND pcGross.Is_Deleted = 0
	  INNER JOIN (SELECT DISTINCT
                       Timecard_header_Id
                FROM   CapsPay.tc_timecard_deduction
                WHERE  Is_deleted = 0
                       AND deduction_type_id IN (535,644,755,1166,1167,1201,1213,1229,1235,1277)) AS tcd ON tcd.timecard_header_Id = tcHeader.Timecard_header_Id

      INNER JOIN CapsPay.pr_pay_type payType ON pcGross.Pay_type_Id = payType.Pay_type_id
                                        AND payType.is_fringeable = 0
      INNER JOIN CapsPay.ps_pay_sheet sheet ON tcHeader.Pay_sheet_Id = sheet.Pay_sheet_Id
                                       AND sheet.Is_Deleted = 0
      INNER JOIN CapsPay.eo_eor_employee eor_emp ON sheet.eor_employee_Id = eor_emp.eor_employee_Id
	  INNER JOIN capspay.eo_eor_employee_master em on eor_emp.eor_employee_master_id = em.eor_employee_master_id
      INNER JOIN CapsPay.hg_schedule_occupation hgScheduleOcc ON pcGross.Schedule_Occupation_Id = hgScheduleOcc.Schedule_Occupation_Id
      INNER JOIN CapsPay.hg_schedule hgSchedule ON hgScheduleOcc.Schedule_Id = hgSchedule.Schedule_Id
      INNER JOIN CapsPay.hg_union_contract unCont ON hgSchedule.Union_Contract_Id = unCont.Union_Contract_Id
      LEFT JOIN  CapsPay.hg_union_contract_benefit_group unContBenefit ON unCont.Union_Contract_Id = unContBenefit.Union_Contract_Id
                                                                  AND unContBenefit.Is_Deleted = 0
      INNER JOIN CapsPay.ax_union_local unLocal ON unCont.Union_Local_Id = unLocal.Union_Local_Id
      INNER JOIN CapsPay.hg_contract cont ON unCont.Contract_Id = cont.Contract_Id
      INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      INNER JOIN CapsPay.ax_office office ON inv_grp.Office_Id = office.Office_Id
      WHERE      inv_grp.EOR_Id = @P_Eor_Id
                 AND (@P_Invoice_Group_From IS NULL
                       OR (inv_grp.Invoice_group_Id >= @P_Invoice_Group_From
                           AND inv_grp.Invoice_group_Id <= @P_Invoice_Group_to))
                 AND (@P_Invoice_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_From
                           AND inv.invoice_num <= @P_Invoice_To))
                 AND (@P_Batch_To IS NULL
                       OR (batch.Batch_Id >= @P_Batch_To
                           AND batch.Batch_Id <= @P_Batch_To))
                 AND (@P_Office IS NULL
                       OR (office.Office_id = @P_Office))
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
                       OR (pcGross.work_state >=@P_Work_State_From
                           AND pcGross.work_state <=@P_Work_State_To))
                 AND (@P_Rate_Group_From IS NULL
                       OR (unContBenefit.rate_group >= @P_Rate_Group_From
                           AND unContBenefit.rate_group <= @P_Rate_Group_To))
                 AND (@P_Contract_Id_From IS NULL
                       OR (cont.contract_id IN (SELECT contract_id
                                           FROM   #tmp_contract_id)))
                 AND ((@P_Show_Adjustment = 0
                       AND batch.Batch_Type != 'Adjustment') -- exclude adjustments 
                       OR (@P_Show_Adjustment = 2
                           AND batch.Batch_Type = 'Adjustment') -- adjustments only
                       OR (isnull(@P_Show_Adjustment, 1) = 1)-- include (default)
                     )
                 AND (inv_grp.is_sent_to_accounting = 1
                       OR ((@P_Invoice_Group_From IS NOT NULL
                            AND @P_Invoice_Group_From = @P_Invoice_Group_to)
                            OR (@P_Invoice_From IS NOT NULL
                                AND @P_Invoice_From = @P_Invoice_To)
                            OR (@P_Batch_To IS NOT NULL
                                AND @P_Batch_To = @P_Batch_To)))
      GROUP      BY
        tcHeader.Timecard_header_Id,
        isnull(pcGross.Timecard_day_Id, 0),
        isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0),
        unLocal.Union_Local_Id,
        unCont.Contract_Id,
        pcGross.Schedule_Occupation_Id,
        iif(payType.description = 'DGA VACATION', 1, 0);
-- end patch 2016-08-30: doubling when multiple rate groups span work dates 















      --
      -- 	header keys
      --
      INSERT #generic_keys
      SELECT aggregate_by,
             idInvoice,
             ideor_employee,
             SSN,
             ideor_loan_out_corp,
             idPay_sheet,
             idClient,
             idTimecard_header,
             isnull(MAX(idTimecard_day), 0) AS idTimecard_day,
             MAX(CONVERT(SMALLINT, is_date_range)) AS is_date_range,
             MAX(payroll_end_date) AS payroll_end_date,
             MAX(idUnionLocal) AS idUnionLocal,
             MAX(idContract) AS idContract,
             MAX(idScheduleOccupation) AS idScheduleOccupation
      FROM   #generic_union_keys
      GROUP  BY
        aggregate_by,
        idInvoice,
        ideor_employee,
        SSN,
        ideor_loan_out_corp,
        idPay_sheet,
        idClient,
        idTimecard_header

      --ORDER BY NULL;
      --
      -- 	header keys (union deductions)
      --
	  
      INSERT #generic_keys_union_ded
      SELECT aggregate_by,
             idInvoice,
             ideor_employee,
             SSN,
             ideor_loan_out_corp,
             idPay_sheet,
             idClient,
             idTimecard_header,
             idUnionLocal,
             idContract,
             isnull(MAX(idTimecard_day), 0) AS idTimecard_day,
             MAX(CONVERT(SMALLINT, is_date_range)) AS is_date_range,
             MAX(payroll_end_date) AS payroll_end_date,
             MAX(idScheduleOccupation) AS idScheduleOccupation
      FROM   #generic_union_keys
      GROUP  BY
        aggregate_by,
        idInvoice,
        ideor_employee,
        SSN,
        ideor_loan_out_corp,
        idPay_sheet,
        idClient,
        idTimecard_header,
        idUnionLocal,
        idContract

      --ORDER BY NULL;
      --
      -- 	header keys (non-union deductions)
      --
	  
      INSERT #generic_keys_ded
      SELECT aggregate_by,
             idInvoice,
             ideor_employee,
             SSN,
             ideor_loan_out_corp,
             idPay_sheet,
             idClient,
             idTimecard_header,
             idUnionLocal,
             idContract,
             isnull(MAX(idTimecard_day), 0) AS idTimecard_day,
             MAX(is_date_range) AS is_date_range,
             MAX(payroll_end_date) AS payroll_end_date,
             MAX(idScheduleOccupation) AS idScheduleOccupation
      FROM   #generic_keys
      GROUP  BY
        aggregate_by,
        idInvoice,
        ideor_employee,
        SSN,
        ideor_loan_out_corp,
        idPay_sheet,
        idClient,
        idTimecard_header,
        idUnionLocal,
        idContract

      --ORDER BY NULL;
      --
      --	---------------------------
      -- 	transaction details
      --	---------------------------
      --
      --	fringe detail
      --
	  
      INSERT INTO #tmpTx
                  (aggregate_by,
                   idInvoice,
                   ideor_employee,
                   ssn,
                   ideor_loan_out_corp,
                   idPay_sheet,
                   idTimecard_header,
                   idTimecard_day,
                   TxType,
                   idContract,
                   idScheduleOccupation,
                   fringe_sub_type,
                   fringe_effective_date,
                   is_negative,
                   payroll_end_date,
                   idUnionLocal,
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
                   is_401K,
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
                 MAX(generic_keys.idInvoice),
                 MAX(generic_keys.ideor_employee),
                 MAX(generic_keys.ssn),
                 MAX(generic_keys.ideor_loan_out_corp),
                 MAX(tcHeader.Pay_sheet_Id),
                 tcHeader.Timecard_header_Id,
                 billing.Timecard_day_Id,
                 'F' AS TxType,-- Fringe or Union Deduction
                 unCont.Contract_Id,
                 MAX(COALESCE(billing.Schedule_Occupation_Id, tcDay.Schedule_Occupation_Id)) AS idScheduleOccupation,
                 MAX(frType.fringe_sub_type),
                 MAX([CapsPay].[fn_get_fringe_effective_date](billing.fr_fringe_line_id, tcDay.g_date)) as fringe_effective_date,
				 -- MAX(billing.fringe_effective_date),
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 MAX(CapsPay.fn_greatestdate(tcDay.g_date, CapsPay.fn_greatestdate(tcHeader.Start_of_Week, CapsPay.fn_greatestdate(tcHeader.Start_of_Week, generic_keys.payroll_end_date)))) AS payroll_end_date,
                 unLocal.Union_Local_Id,
                 MAX(unLocal.union_id),
                 MAX(unLocal.description) AS union_name,
                 MAX(unLocal.parent_union),
				 MAX(CONVERT(SMALLINT, unLocal.is_non_union)),
                 -- MAX(unContBenefit.rate_group),
				 SPACE(20) AS rate_group,
                 -- MAX(unContBenefit.union_code) AS benefit_union_code,
				 SPACE(20) AS benefit_union_code,
                 MAX(iif(frType.is_401K = 1, '401K', frType.fringe_type)) AS fringe_type,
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
      INNER JOIN CapsPay.tc_timecard_header tcHeader ON generic_keys.idTimecard_header = tcHeader.Timecard_header_Id
                                                AND tcHeader.Is_Deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN CapsPay.tc_fringe billing ON tcHeader.Timecard_header_Id = billing.Timecard_header_Id
                                      AND billing.Is_Deleted = 0
      INNER JOIN CapsPay.tc_timecard_day tcDay ON billing.Timecard_header_Id = tcDay.Timecard_header_Id
                                          AND billing.Timecard_day_Id = tcDay.Timecard_day_Id
                                          AND tcDay.Is_Deleted = 0
      INNER JOIN CapsPay.ps_pay_sheet sheet ON tcHeader.Pay_sheet_Id = sheet.Pay_sheet_Id
                                       AND sheet.Is_Deleted = 0
      INNER JOIN CapsPay.fr_fringe_line frLine ON billing.Fr_fringe_line_Id = frLine.Fr_fringe_line_Id
      INNER JOIN CapsPay.fr_fringe_type frType ON frLine.Fr_Fringe_type_Id = frType.Fr_Fringe_type_Id
      INNER JOIN CapsPay.hg_schedule_occupation hgScheduleOcc ON COALESCE(billing.Schedule_Occupation_Id, tcDay.Schedule_Occupation_Id, generic_keys.idScheduleOccupation) = hgScheduleOcc.Schedule_Occupation_Id
      INNER JOIN CapsPay.hg_schedule hgSchedule ON hgScheduleOcc.Schedule_Id = hgSchedule.Schedule_Id
      INNER JOIN CapsPay.hg_union_contract unCont ON hgSchedule.Union_Contract_Id = unCont.Union_Contract_Id
      INNER JOIN CapsPay.ax_union_local unLocal ON unCont.Union_Local_Id = unLocal.Union_Local_Id
      INNER JOIN CapsPay.hg_contract cont ON unCont.Contract_Id = cont.Contract_Id
      INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      LEFT JOIN  CapsPay.cl_client_benefit_grp cbg ON generic_keys.idClient = cbg.Client_Id
                                              AND cbg.benefit_group_Id = @SWGV_idbenefit_group
                                              AND cbg.Is_Deleted = 0
      --LEFT JOIN  CapsPay.hg_union_contract_benefit_group unContBenefit ON unCont.Union_Contract_Id = unContBenefit.Union_Contract_Id
      --                                                            AND unContBenefit.Is_Deleted = 0
      --LEFT JOIN  CapsPay.cc_benefit_group BenefitGroup ON unContBenefit.benefit_group_Id = BenefitGroup.benefit_group_id
      --                                            AND BenefitGroup.Is_Deleted = 0
      LEFT JOIN  CapsPay.su_lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                 AND lu.value = billing.calc_by
      LEFT JOIN  CapsPay.su_lookup mlu ON mlu.lookup_name = 'FRINGE_MULTIPLIER_CODE'
                                  AND mlu.value = billing.multiplier_code
      WHERE      frLine.is_pay_to_employee = 0
                 AND (is_holiday = 0
                      AND is_vacation = 0)
      GROUP      BY
        tcHeader.Timecard_header_Id,
        billing.Timecard_day_Id,
        isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0),
        unLocal.Union_Local_Id,
        unCont.Contract_Id,
        COALESCE(billing.Schedule_Occupation_Id, tcDay.Schedule_Occupation_Id),
        frType.fringe_sub_type,
        billing.fringe_effective_date,
        iif((frLine.is_incl_vacation = 1
             AND is_incl_holiday = 0
             AND is_incl_gross = 0), 1, 0) -- is_dga_vacation
      --ORDER BY NULL;
      --
      --	Union Deductions
      --	
      INSERT INTO #tmpTx
                  (aggregate_by,
                   idInvoice,
                   ideor_employee,
                   ssn,
                   ideor_loan_out_corp,
                   idPay_sheet,
                   idTimecard_header,
                   idTimecard_day,
                   TxType,
                   idContract,
                   idScheduleOccupation,
                   fringe_sub_type,
                   is_negative,
                   payroll_end_date,
                   idUnionLocal,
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
                   is_401K,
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
                 MAX(generic_keys_union_ded.idInvoice),
                 MAX(generic_keys_union_ded.ideor_employee),
                 MAX(generic_keys_union_ded.ssn),
                 MAX(generic_keys_union_ded.ideor_loan_out_corp),
                 MAX(tcHeader.Pay_sheet_Id),
                 tcHeader.Timecard_header_Id,
                 MAX(generic_keys_union_ded.idTimecard_day),
                 'D' AS TxType,-- Fringe or Union Deduction
                 cont.Contract_Id,
                 generic_keys_union_ded.idScheduleOccupation,
                 ded_type.deduction_type AS fringe_sub_type,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 MAX(iif(tcHeader.Start_of_Week > generic_keys_union_ded.payroll_end_date, tcHeader.Start_of_Week, generic_keys_union_ded.payroll_end_date)) AS payroll_end_date,
                 unLocal.Union_Local_Id,
                 MAX(unLocal.union_id),
                 MAX(unLocal.description) AS union_name,
                 MAX(unLocal.parent_union),
                 MAX(CONVERT(SMALLINT, unLocal.is_non_union)),
                 -- MAX(unContBenefit.rate_group),
				 SPACE(20) AS rate_group,
                 -- MAX(unContBenefit.union_code) AS benefit_union_code,
				 SPACE(20) AS benefit_union_code,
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
                 -- MAX(BenefitGroup.benefit_group),
				 SPACE(20) AS benefit_group,
                 MAX(cbg.benefit_grp_id)
      FROM       #generic_keys_union_ded generic_keys_union_ded
      INNER JOIN CapsPay.tc_timecard_header tcHeader ON generic_keys_union_ded.idTimecard_header = tcHeader.Timecard_header_id
                                                AND tcHeader.Is_Deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN CapsPay.ps_pay_sheet sheet ON tcHeader.Pay_sheet_id = sheet.Pay_sheet_Id
                                       AND sheet.Is_Deleted = 0
      INNER JOIN CapsPay.tc_timecard_deduction deduction ON tcHeader.Timecard_header_id = deduction.Timecard_header_Id
                                                    AND deduction.is_not_taken = 0
                                                    AND deduction.Is_Deleted = 0
      INNER JOIN CapsPay.pr_deduction_type ded_type ON deduction.Deduction_type_id = ded_type.Deduction_type_Id
      INNER JOIN CapsPay.pr_deduction_class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
      INNER JOIN CapsPay.hg_union_contract_deduction unContDed ON deduction.union_contract_deduction_id = unContDed.union_contract_deduction_id
      INNER JOIN CapsPay.hg_union_contract unCont ON unContDed.Union_Contract_id = unCont.Union_Contract_Id
                                             AND generic_keys_union_ded.idContract = unCont.Contract_Id
                                             AND generic_keys_union_ded.idUnionLocal = unCont.Union_Local_id
      INNER JOIN CapsPay.hg_schedule_occupation hgScheduleOcc ON generic_keys_union_ded.idScheduleOccupation = hgScheduleOcc.Schedule_Occupation_Id
      INNER JOIN CapsPay.ax_union_local unLocal ON unCont.Union_Local_id = unLocal.Union_Local_id
      INNER JOIN CapsPay.hg_contract cont ON unCont.Contract_id = cont.Contract_id
      INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      LEFT JOIN  CapsPay.cl_client_benefit_grp cbg ON generic_keys_union_ded.idClient = cbg.Client_id
                                              AND cbg.benefit_group_id = @SWGV_idbenefit_group
                                              AND cbg.Is_Deleted = 0
      --LEFT JOIN  CapsPay.hg_union_contract_benefit_group unContBenefit ON unCont.Union_Contract_id = unContBenefit.Union_Contract_id
      --                                                            AND unContBenefit.Is_Deleted = 0
      --LEFT JOIN  CapsPay.cc_benefit_group BenefitGroup ON unContBenefit.benefit_group_id = BenefitGroup.benefit_group_id
      --                                            AND BenefitGroup.Is_Deleted = 0
      LEFT JOIN  CapsPay.su_lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                 AND lu.value = unContDed.calc_by
      GROUP      BY
        tcHeader.Timecard_header_id,
        isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) ,
        unLocal.Union_Local_Id,
        cont.Contract_id,
        generic_keys_union_ded.idScheduleOccupation,
        ded_type.deduction_type

      --ORDER BY NULL;
      --
      --	non-Union Deductions
      --	
      INSERT INTO #tmpTx
                  (aggregate_by,
                   idInvoice,
                   ideor_employee,
                   ssn,
                   ideor_loan_out_corp,
                   idPay_sheet,
                   idTimecard_header,
                   idTimecard_day,
                   TxType,
                   idContract,
                   idScheduleOccupation,
                   fringe_sub_type,
                   is_negative,
                   payroll_end_date,
                   idUnionLocal,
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
                   is_401K,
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
                 MAX(generic_keys_ded.idInvoice),
                 MAX(generic_keys_ded.ideor_employee),
                 MAX(generic_keys_ded.ssn),
                 MAX(generic_keys_ded.ideor_loan_out_corp),
                 MAX(tcHeader.Pay_sheet_Id),
                 tcHeader.Timecard_header_id,
                 MAX(generic_keys_ded.idTimecard_day),
                 'D' AS TxType,-- Fringe or Union Deduction
                 cont.Contract_Id,
                 generic_keys_ded.idScheduleOccupation,
                 ded_type.deduction_type AS fringe_sub_type,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 MAX(iif(tcHeader.Start_of_Week > generic_keys_ded.payroll_end_date, tcHeader.Start_of_Week, generic_keys_ded.payroll_end_date)) AS payroll_end_date,
                 unLocal.Union_Local_Id,
                 MAX(unLocal.union_id),
                 MAX(unLocal.description) AS union_name,
                 MAX(unLocal.parent_union),
                 MAX(CONVERT(SMALLINT, unLocal.is_non_union)),
                 -- MAX(unContBenefit.rate_group),
				 SPACE(20) AS rate_group,
                 -- MAX(unContBenefit.union_code) AS benefit_union_code,
				 SPACE(20) AS benefit_union_code,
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
                 -- MAX(BenefitGroup.benefit_group),
				 space(20) as benefit_group,
                 MAX(cbg.benefit_grp_id)
      FROM       #generic_keys_ded generic_keys_ded
      INNER JOIN CapsPay.tc_timecard_header tcHeader ON generic_keys_ded.idTimecard_header = tcHeader.Timecard_Header_id
                                                AND tcHeader.Is_Deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN CapsPay.ps_pay_sheet sheet ON tcHeader.Pay_sheet_id = sheet.Pay_sheet_id
                                       AND sheet.Is_Deleted = 0
      INNER JOIN CapsPay.tc_timecard_deduction deduction ON tcHeader.Timecard_Header_id = deduction.Timecard_header_id
                                                    AND deduction.is_not_taken = 0
                                                    AND deduction.union_contract_deduction_id IS NULL
                                                    AND deduction.Is_Deleted = 0
      INNER JOIN CapsPay.pr_deduction_type ded_type ON deduction.Deduction_type_id = ded_type.Deduction_type_id
      LEFT JOIN  CapsPay.eo_eor_employee_deduction emp_ded ON deduction.eor_employee_deduction_id = emp_ded.eor_employee_deduction_id
      INNER JOIN CapsPay.pr_deduction_class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
      LEFT JOIN  CapsPay.hg_union_contract_deduction unContDed ON deduction.union_contract_deduction_id = unContDed.union_contract_deduction_id
      LEFT JOIN  CapsPay.hg_union_contract unCont ON emp_ded.Union_Contract_id = unCont.Union_Contract_id
                                             AND generic_keys_ded.idContract = unCont.Contract_id
                                             AND generic_keys_ded.idUnionLocal = unCont.Union_Local_id
      INNER JOIN CapsPay.hg_schedule_occupation hgScheduleOcc ON generic_keys_ded.idScheduleOccupation = hgScheduleOcc.Schedule_Occupation_id
      INNER JOIN CapsPay.ax_union_local unLocal ON COALESCE(unCont.Union_Local_Id, emp_ded.Union_Local_id, generic_keys_ded.idUnionLocal) = unLocal.Union_Local_id
      LEFT JOIN  CapsPay.hg_contract cont ON COALESCE(unCont.Contract_id, generic_keys_ded.idContract, tcHeader.Contract_id) = cont.Contract_id
      INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      LEFT JOIN  CapsPay.cl_client_benefit_grp cbg ON generic_keys_ded.idClient = cbg.Client_Id
                                              AND cbg.benefit_group_id = @SWGV_idbenefit_group
                                              AND cbg.Is_Deleted = 0
      --LEFT JOIN  CapsPay.hg_union_contract_benefit_group unContBenefit ON unCont.Union_Contract_id = unContBenefit.Union_Contract_id
      --                                                            AND unContBenefit.Is_Deleted = 0
      --LEFT JOIN  CapsPay.cc_benefit_group BenefitGroup ON unContBenefit.benefit_group_id = BenefitGroup.benefit_group_id
      --                                            AND BenefitGroup.Is_Deleted = 0
      LEFT JOIN  CapsPay.su_lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                 AND lu.value = COALESCE(unContDed.calc_by, emp_ded.calc_by)
      GROUP      BY
        tcHeader.Timecard_Header_id,
        isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0),
        unLocal.Union_Local_id,
        cont.Contract_id,
        generic_keys_ded.idScheduleOccupation,
        ded_type.deduction_type

      --ORDER BY NULL;
      --	----------------------------------
      --	tidy up Tx rows: set the effective date break 
      --	----------------------------------
      --
      --  work-around for issue with referencing temp table more than once in same query: clone the table
      SELECT *
      INTO   #tmpTx2
      FROM   #tmpTx;

      --
      --	update effective date on transaction rows to max effective date for each day
      --
      UPDATE #tmpTx
      SET    fringe_effective_date = max_effective.max_fringe_effective_date
      FROM   #tmpTx t1
             INNER JOIN (SELECT idTimecard_header,
                                idTimecard_day,
                                isnull(MAX(fringe_effective_date), CONVERT(DATE, GETDATE())) AS max_fringe_effective_date
                         FROM   #tmpTx2
                         GROUP  BY
                          idTimecard_header,
                          idTimecard_day) max_effective ON t1.idTimecard_header = max_effective.idTimecard_header
                                                           AND t1.idTimecard_day = max_effective.idTimecard_day;

      --
      --	update effective date on Gross rows (keys), to max effective date for each day 
      --
      UPDATE #generic_union_keys
      SET    fringe_effective_date = max_effective.max_fringe_effective_date
      FROM   #generic_union_keys t1
             INNER JOIN (SELECT idTimecard_header,
                                idTimecard_day,
                                isnull(MAX(fringe_effective_date), CONVERT(DATE, GETDATE())) AS max_fringe_effective_date
                         FROM   #tmpTx tmpTx
                         GROUP  BY
                          idTimecard_header,
                          idTimecard_day) max_effective ON t1.idTimecard_header = max_effective.idTimecard_header
                                                           AND t1.idTimecard_day = max_effective.idTimecard_day
      WHERE  t1.fringe_effective_date IS NULL;

      --
      --	update effective date on any remaining Gross rows (keys), to max effective date for each day (rows with no fringe or idTimecard_day)
      --
      UPDATE #generic_union_keys
      SET    fringe_effective_date = COALESCE(max_effective.max_fringe_effective_date, CONVERT(DATE, GETDATE()))
      FROM   #generic_union_keys t1
             LEFT JOIN (SELECT idTimecard_header,
                               isnull(MAX(fringe_effective_date), CONVERT(DATE, GETDATE())) AS max_fringe_effective_date
                        FROM   #tmpTx tmpTx
                        GROUP  BY
                         idTimecard_header) max_effective ON t1.idTimecard_header = max_effective.idTimecard_header
      WHERE  t1.fringe_effective_date IS NULL;

      IF OBJECT_ID('tempdb..#tmpTx2') IS NOT NULL
        DROP TABLE #tmpTx2;

      -- leave sproc;				
      -- SELECT * FROM tmpTx WHERE idTimecard_header IN (1167293, 1167294) ORDER BY idTimecard_header, idTimecard_day;				
      -- SELECT * FROM generic_union_keys WHERE idTimecard_header IN (1167293, 1167294) ORDER BY idTimecard_header, idTimecard_day;				
      --	-------------------------------
      --	aggregate gross
      --	-------------------------------
      SELECT DISTINCT
             generic_union_keys.idProject,
             generic_union_keys.aggregate_by,
             generic_union_keys.idInvoice,
             generic_union_keys.ideor_employee,
             generic_union_keys.ssn,
             generic_union_keys.ideor_loan_out_corp,
             generic_union_keys.idPay_sheet,
             generic_union_keys.idTimecard_header,
             generic_union_keys.idUnionLocal,
             generic_union_keys.idContract,
             generic_union_keys.idScheduleOccupation,
             STUFF((SELECT DISTINCT
                           concat(',', igeneric_union_keys.work_start_date)
                    FROM   #generic_union_keys igeneric_union_keys
                    WHERE  igeneric_union_keys.idProject = generic_union_keys.idProject
                           AND igeneric_union_keys.aggregate_by = generic_union_keys.aggregate_by
                           AND igeneric_union_keys.idInvoice = generic_union_keys.idInvoice
                           AND igeneric_union_keys.ideor_employee = generic_union_keys.ideor_employee
                           AND igeneric_union_keys.ssn = generic_union_keys.ssn
                           AND igeneric_union_keys.ideor_loan_out_corp = generic_union_keys.ideor_loan_out_corp
                           AND igeneric_union_keys.idPay_sheet = generic_union_keys.idPay_sheet
                           AND igeneric_union_keys.idTimecard_header = generic_union_keys.idTimecard_header
                           AND igeneric_union_keys.idUnionLocal = generic_union_keys.idUnionLocal
                           AND igeneric_union_keys.idContract = generic_union_keys.idContract
                           AND igeneric_union_keys.idScheduleOccupation = generic_union_keys.idScheduleOccupation
                    --ORDER BY igeneric_union_keys.work_start_date
                    FOR XML PATH('')), 1, 1, '') AS work_dates
      INTO   #generic_union_keys_stuff
      FROM   #generic_union_keys generic_union_keys

      CREATE INDEX ix_idProject
        ON #generic_union_keys_stuff(idProject);

      CREATE INDEX ix_aggregate_by
        ON #generic_union_keys_stuff(aggregate_by);

      CREATE INDEX ix_idInvoice
        ON #generic_union_keys_stuff(idInvoice);

      CREATE INDEX ix_ideor_employee
        ON #generic_union_keys_stuff(ideor_employee);

      CREATE INDEX ix_ssn
        ON #generic_union_keys_stuff(ssn);

      CREATE INDEX ix_ideor_loan_out_corp
        ON #generic_union_keys_stuff(ideor_loan_out_corp);

      CREATE INDEX ix_idPay_sheet
        ON #generic_union_keys_stuff(idPay_sheet);

      CREATE INDEX ix_idTimecard_header
        ON #generic_union_keys_stuff(idTimecard_header);

      CREATE INDEX ix_idUnionLocal
        ON #generic_union_keys_stuff(idUnionLocal);

      CREATE INDEX ix_idContract
        ON #generic_union_keys_stuff(idContract);

      CREATE INDEX ix_idScheduleOccupation
        ON #generic_union_keys_stuff(idScheduleOccupation);

      --	-------------------------------
      --	aggregate gross
      --	-------------------------------
      INSERT #generic_union_agg
      SELECT MAX(generic_union_keys.idProject),
             generic_union_keys.aggregate_by,
             MIN(generic_union_keys.idInvoice),
             MIN(generic_union_keys.ideor_employee),
             generic_union_keys.ssn,
             generic_union_keys.ideor_loan_out_corp,
             MIN(generic_union_keys.idPay_sheet),
             MIN(generic_union_keys.idTimecard_header),
             generic_union_keys.is_negative,
             generic_union_keys.idUnionLocal,
             generic_union_keys.idContract,
             generic_union_keys.idScheduleOccupation,
             generic_union_keys.is_dga_vacation,
             generic_union_keys.fringe_effective_date,-- coalesce(tmpTx.fringe_effective_date, generic_union_keys.fringe_effective_date, date(now())),
             MAX(generic_union_keys.union_id) AS union_id,
             MAX(generic_union_keys.union_name) AS union_name,
             MAX(generic_union_keys.contract_type) AS contract_type,
             MAX(generic_union_keys.contract_name) AS contract_name,
             MAX(generic_union_keys.rate_group) AS rate_group,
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
        generic_union_keys.idUnionLocal,
        generic_union_keys.idContract,
        generic_union_keys.idScheduleOccupation,
        generic_union_keys.is_dga_vacation,
        generic_union_keys.fringe_effective_date

      UPDATE #generic_union_agg
      SET    work_dates = igeneric_union_keys.work_dates
      FROM   #generic_union_agg generic_union_keys
             JOIN #generic_union_keys_stuff igeneric_union_keys ON igeneric_union_keys.idProject = generic_union_keys.idProject
                                                                   AND igeneric_union_keys.aggregate_by = generic_union_keys.aggregate_by
                                                                   AND igeneric_union_keys.idInvoice = generic_union_keys.idInvoice
                                                                   AND igeneric_union_keys.ideor_employee = generic_union_keys.ideor_employee
                                                                   AND igeneric_union_keys.ssn = generic_union_keys.ssn
                                                                   AND igeneric_union_keys.ideor_loan_out_corp = generic_union_keys.ideor_loan_out_corp
                                                                   AND igeneric_union_keys.idPay_sheet = generic_union_keys.idPay_sheet
                                                                   AND igeneric_union_keys.idTimecard_header = generic_union_keys.idTimecard_header
                                                                   AND igeneric_union_keys.idUnionLocal = generic_union_keys.idUnionLocal
                                                                   AND igeneric_union_keys.idContract = generic_union_keys.idContract
                                                                   AND igeneric_union_keys.idScheduleOccupation = generic_union_keys.idScheduleOccupation

      --	-------------------------------
      --	create work dates string
      --	-------------------------------
      INSERT #generic_dates
      SELECT DISTINCT
             aggregate_by,
             ssn,
             ideor_loan_out_corp,
             idUnionLocal,
             idContract,
             idScheduleOccupation,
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
             agg.idUnionLocal,
             agg.idContract,
             agg.idScheduleOccupation,
             agg.fringe_effective_date,
             wd.work_date,
             NULL
      FROM   #generic_union_agg agg,
             (SELECT     k.aggregate_by,
                         k.ssn,
                         k.ideor_loan_out_corp,
                         DATEADD(DAY, (a.a + (10 * b.a)), Start_of_Week) AS work_date
              FROM       #generic_keys k
              INNER JOIN Capspay.tc_timecard_header th ON k.idTimecard_header = th.Timecard_header_id
                                                  AND th.Is_Deleted = 0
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
             idUnionLocal,
             idContract,
             idScheduleOccupation,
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
             idUnionLocal,
             idContract,
             idScheduleOccupation,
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
                                                AND t1.idUnionLocal = t2.idUnionLocal
                                                AND t1.idContract = t2.idContract
                                                AND t1.idscheduleoccupation = t2.idscheduleoccupation
                                                AND t1.fringe_effective_date = t2.fringe_effective_date
                                                AND t1.dm = t2.dm
                                                AND t1.dy = t2.dy
                                         GROUP  BY
                                          dt
                                         ORDER  BY
                                          CONVERT(INT, dt)
                                         FOR XML Path('')), 1, 1, '')) AS returnval
      INTO   #generic_dates_stuff2
      FROM   #generic_dates_stuff AS t2

      SELECT DISTINCT
             aggregate_by,
             ssn,
             ideor_loan_out_corp,
             idUnionLocal,
             idContract,
             idScheduleOccupation,
             fringe_effective_date,
             dense_rank()
               OVER(
                 ORDER BY dy) AS rk,
             concat(STUFF((SELECT concat(',', t1.returnval)
                           FROM   #generic_dates_stuff2 t1
                           WHERE  t1.aggregate_by = t2.aggregate_by
                                  AND t1.ssn = t2.ssn
                                  AND t1.ideor_loan_out_corp = t2.ideor_loan_out_corp
                                  AND t1.idUnionLocal = t2.idUnionLocal
                                  AND t1.idContract = t2.idContract
                                  AND t1.idscheduleoccupation = t2.idscheduleoccupation
                                  AND t1.fringe_effective_date = t2.fringe_effective_date
                                  AND t1.dy = t2.dy
                           ORDER  BY
                            rk
                           FOR XML PATH('')), 1, 1, ''), '/', dy) AS returnval
      INTO   #generic_dates_stuff3
      FROM   #generic_dates_stuff2 t2

      SELECT DISTINCT
             aggregate_by,
             ssn,
             ideor_loan_out_corp,
             idUnionLocal,
             idContract,
             idScheduleOccupation,
             fringe_effective_date,
             STUFF((SELECT concat(',', t1.returnval)
                    FROM   #generic_dates_stuff3 t1
                    WHERE  t1.aggregate_by = t2.aggregate_by
                           AND t1.ssn = t2.ssn
                           AND t1.ideor_loan_out_corp = t2.ideor_loan_out_corp
                           AND t1.idUnionLocal = t2.idUnionLocal
                           AND t1.idContract = t2.idContract
                           AND t1.idscheduleoccupation = t2.idscheduleoccupation
                           AND t1.fringe_effective_date = t2.fringe_effective_date
                    ORDER  BY
                     rk
                    FOR XML PATH('')), 1, 1, '') AS returnval
      INTO   #generic_dates_stuff4
      FROM   #generic_dates_stuff3 t2

      UPDATE #generic_dates
      SET    work_dates_string = REPLACE(iif(LEFT(returnval, 1) = '', STUFF(returnval, 1, 1, ''), returnval), '/ ', '/')
      FROM   #generic_dates gd
             JOIN #generic_dates_stuff4 gds2 ON gd.aggregate_by = gds2.aggregate_by
                                                AND gd.ssn = gds2.ssn
                                                AND gd.ideor_loan_out_corp = gds2.ideor_loan_out_corp
                                                AND gd.idUnionLocal = gds2.idUnionLocal
                                                AND gd.idContract = gds2.idContract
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
                                             AND agg.idUnionLocal = wd.idUnionLocal
                                             AND agg.idContract = wd.idContract
                                             AND agg.idScheduleOccupation = wd.idScheduleOccupation
                                             AND agg.fringe_effective_date = wd.fringe_effective_date

      --	and pension days
      UPDATE #generic_union_agg
      SET    pension_days = wd.pension_days
      FROM   #generic_union_agg agg
             INNER JOIN (SELECT aggregate_by,
                                ssn,
                                ideor_loan_out_corp,
                                idUnionLocal,
                                idContract,
                                idScheduleOccupation,
                                fringe_effective_date,
                                COUNT(DISTINCT(work_date)) AS pension_days
                         FROM   #generic_dates generic_dates
                         GROUP  BY
                          aggregate_by,
                          ssn,
                          ideor_loan_out_corp,
                          idUnionLocal,
                          idContract,
                          idScheduleOccupation,
                          fringe_effective_date) wd ON agg.aggregate_by = wd.aggregate_by
                                                       AND agg.ssn = wd.ssn
                                                       AND agg.ideor_loan_out_corp = wd.ideor_loan_out_corp
                                                       AND agg.idUnionLocal = wd.idUnionLocal
                                                       AND agg.idContract = wd.idContract
                                                       AND agg.idScheduleOccupation = wd.idScheduleOccupation
                                                       AND agg.fringe_effective_date = wd.fringe_effective_date

      SELECT *
      INTO   #generic_union_agg2
      FROM   #generic_union_agg;

      UPDATE #generic_union_agg
      SET    is_second_occ = '1'
      FROM   #generic_union_agg g1
      WHERE  (SELECT COUNT(*)
              FROM   #generic_union_agg2 g2
              WHERE  g2.idProject = g1.idProject
                     AND g2.aggregate_by = g1.aggregate_by
                     AND g2.idInvoice = g1.idInvoice
                     AND g2.ideor_employee = g1.ideor_employee
                     AND g2.idPay_sheet = g1.idPay_sheet
                     AND g2.idTimecard_header = g1.idTimecard_header
                     AND g2.idScheduleOccupation != g1.idScheduleOccupation) >= 1;

      --	--------------------------
      --	combined keys and detail
      --	--------------------------
      INSERT #generic_union_data
             (idProject,
              aggregate_by,
              idInvoice,
              ideor_employee,
              ssn,
              ideor_loan_out_corp,
              idPay_sheet,
              idTimecard_header,
              is_negative,
              idUnionLocal,
              idContract,
              idScheduleOccupation,
              is_dga_vacation,
              fringe_effective_date,
              rowNumber,
              union_id,
              union_name,
              contract_type,
              contract_name,
              rate_group,
              benefit_union_code,
              parent_union,
              non_union,
              txType,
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
      SELECT    generic_union_agg.idProject,
                generic_union_agg.aggregate_by,
                generic_union_agg.idInvoice,
                generic_union_agg.ideor_employee,
                generic_union_agg.ssn,
                generic_union_agg.ideor_loan_out_corp,
                generic_union_agg.idPay_sheet,
                generic_union_agg.idTimecard_header,
                generic_union_agg.is_negative,
                generic_union_agg.idUnionLocal,
                generic_union_agg.idContract,
                generic_union_agg.idScheduleOccupation,
                generic_union_agg.is_dga_vacation,
                generic_union_agg.fringe_effective_date,
                isnull(tmpTx.rowNumber, 1) AS rowNumber,
                COALESCE(tmpTx.union_id, generic_union_agg.union_id) AS union_id,
                COALESCE(tmpTx.union_name, generic_union_agg.union_name) AS union_name,
                COALESCE(tmpTx.contract_type, generic_union_agg.contract_type) AS contract_type,
                COALESCE(tmpTx.contract_name, generic_union_agg.contract_name) AS contract_name,
                COALESCE(tmpTx.rate_group, generic_union_agg.rate_group) AS rate_group,
                tmpTx.benefit_union_code,
                tmpTx.parent_union,
                tmpTx.non_union,
                tmpTx.TxType,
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
                     AND tmpTx.TxType = 'F', tmpTx.fringe_quantity, NULL)) AS pension_gross,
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
                is_401K,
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
                        MAX(tmpTx.idInvoice) idInvoice,
                        MAX(tmpTx.ideor_employee) ideor_employee,
                        tmpTx.ssn,
                        tmpTx.ideor_loan_out_corp,
                        MAX(tmpTx.idPay_sheet) idPay_sheet,
                        MAX(tmpTx.idTimecard_header) idTimecard_header,
                        MAX(tmpTx.idTimecard_day) idTimecard_day,
                        tmpTx.idUnionLocal,
                        tmpTx.idContract,
                        tmpTx.idScheduleOccupation,
                        tmpTx.is_negative,
                        MAX(tmpTx.rowNumber) rowNumber,
                        MAX(tmpTx.union_id) union_id,
                        MAX(tmpTx.union_name) union_name,
                        MAX(tmpTx.contract_type) contract_type,
                        MAX(tmpTx.contract_name) contract_name,
                        tmpTx.is_dga_vacation,-- IF(is_dga_vacation = 1, CONCAT(tmpTx.contract_name,' (Vacation)'),tmpTx.contract_name) AS contract_name,
                        tmpTx.fringe_effective_date,
                        MAX(tmpTx.rate_group) rate_group,
                        MAX(tmpTx.benefit_union_code) benefit_union_code,
                        MAX(tmpTx.parent_union) parent_union,
                        MAX(tmpTx.non_union) non_union,
                        MAX(tmpTx.TxType) TxType,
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
                        MAX(tmpTx.is_401K) is_401K,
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
                 FROM   #tmpTx tmpTx
                 GROUP  BY
                  tmpTx.aggregate_by,
                  tmpTx.ssn,
                  tmpTx.ideor_loan_out_corp,
                  tmpTx.is_negative,
                  tmpTx.idUnionLocal,
                  tmpTx.idContract,
                  tmpTx.idScheduleOccupation,
                  tmpTx.is_dga_vacation,
                  tmpTx.fringe_effective_date,
                  tmpTx.fringe_sub_type,
                  tmpTx.fringe_rate,
                  tmpTx.calc_by) tmpTx ON generic_union_agg.aggregate_by = tmpTx.aggregate_by
                                          AND generic_union_agg.ssn = tmpTx.ssn
                                          AND generic_union_agg.ideor_loan_out_corp = tmpTx.ideor_loan_out_corp
                                          AND generic_union_agg.is_negative = tmpTx.is_negative
                                          AND generic_union_agg.idUnionLocal = tmpTx.idUnionLocal
                                          AND generic_union_agg.idContract = tmpTx.idContract
                                          AND generic_union_agg.idScheduleOccupation = tmpTx.idScheduleOccupation
                                          AND generic_union_agg.is_dga_vacation = tmpTx.is_dga_vacation
                                          AND generic_union_agg.fringe_effective_date = tmpTx.fringe_effective_date
      ORDER     BY
        generic_union_agg.aggregate_by,
        generic_union_agg.ssn,
        generic_union_agg.ideor_loan_out_corp,
        generic_union_agg.is_negative,
        generic_union_agg.idUnionLocal,
        generic_union_agg.idContract,
        generic_union_agg.idScheduleOccupation,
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
      SET    rowNumber = (SELECT COUNT(*)
                          FROM   #generic_union_data2 t2
                          WHERE  t2.aggregate_by = t1.aggregate_by
                                 AND t2.ssn = t1.ssn
                                 AND t2.ideor_loan_out_corp = t1.ideor_loan_out_corp
                                 --			WHERE t2.idTimecard_header = t1.idTimecard_header
                                 AND t2.is_negative = t1.is_negative
                                 AND t2.idUnionLocal = t1.idUnionLocal
                                 AND t2.idContract = t1.idContract
                                 AND t2.idScheduleOccupation = t1.idScheduleOccupation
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
             LEFT JOIN #generic_union_agg agg ON d.idProject = agg.idProject
                                                 AND d.idInvoice = agg.idInvoice
                                                 AND d.ideor_employee = agg.ideor_employee
                                                 AND d.ideor_loan_out_corp = agg.ideor_loan_out_corp
                                                 AND d.idPay_sheet = agg.idPay_sheet
                                                 AND agg.idTimecard_header = d.idTimecard_header
                                                 AND agg.is_negative = d.is_negative
                                                 AND agg.idUnionLocal = d.idUnionLocal
                                                 AND agg.idContract = d.idContract
                                                 AND agg.idScheduleOccupation = d.idScheduleOccupation
                                                 AND agg.union_id = d.union_id
             INNER JOIN (SELECT aggregate_by,
                                ssn,
                                ideor_loan_out_corp,
                                is_negative,
                                idUnionLocal,
                                idContract,
                                idScheduleOccupation,
                                is_dga_vacation,
                                fringe_effective_date
                         FROM   #generic_union_data2
                         GROUP  BY
                          aggregate_by,
                          ssn,
                          ideor_loan_out_corp,
                          is_negative,
                          idUnionLocal,
                          idContract,
                          idScheduleOccupation,
                          is_dga_vacation,
                          fringe_effective_date
                         HAVING
                          SUM(isnull(fringe_amount, 0)) = 0) f ON d.aggregate_by = f.aggregate_by
                                                                  AND d.ssn = f.ssn
                                                                  AND d.ideor_loan_out_corp = f.ideor_loan_out_corp
                                                                  AND d.is_negative = f.is_negative
                                                                  AND d.idUnionLocal = f.idUnionLocal
                                                                  AND d.idContract = f.idContract
                                                                  AND d.idScheduleOccupation = f.idScheduleOccupation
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
      INSERT #tmpTCUnits
      SELECT aggregate_by,
             ssn,
             ideor_loan_out_corp,
             -- idTimecard_header,
             is_negative,
             idUnionLocal,
             idContract,
             idScheduleOccupation,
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
        idUnionLocal,
        idContract,
        idScheduleOccupation,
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
             INNER JOIN #tmpTCUnits tmpTCUnits ON generic_union_data.aggregate_by = tmpTCUnits.aggregate_by
                                                  AND generic_union_data.ssn = tmpTCUnits.ssn
                                                  AND generic_union_data.ideor_loan_out_corp = tmpTCUnits.ideor_loan_out_corp
                                                  -- 		ON generic_union_data.idTimecard_header = tmpTCUnits.idTimecard_header
                                                  AND generic_union_data.is_negative = tmpTCUnits.is_negative
                                                  AND generic_union_data.idUnionLocal = tmpTCUnits.idUnionLocal
                                                  AND generic_union_data.idContract = tmpTCUnits.idContract
                                                  AND generic_union_data.idScheduleOccupation = tmpTCUnits.idScheduleOccupation
                                                  AND generic_union_data.is_dga_vacation = tmpTCUnits.is_dga_vacation
                                                  AND generic_union_data.fringe_effective_date = tmpTCUnits.fringe_effective_date
             LEFT JOIN #generic_union_agg agg ON generic_union_data.idProject = agg.idProject
                                                 AND generic_union_data.idInvoice = agg.idInvoice
                                                 AND generic_union_data.ideor_employee = agg.ideor_employee
                                                 AND generic_union_data.ideor_loan_out_corp = agg.ideor_loan_out_corp
                                                 AND generic_union_data.idPay_sheet = agg.idPay_sheet
                                                 AND agg.idTimecard_header = generic_union_data.idTimecard_header
                                                 AND agg.is_negative = generic_union_data.is_negative
                                                 AND agg.idUnionLocal = generic_union_data.idUnionLocal
                                                 AND agg.idContract = generic_union_data.idContract
                                                 AND agg.idScheduleOccupation = generic_union_data.idScheduleOccupation
                                                 AND agg.union_id = generic_union_data.union_id

      --
      --	round IAP hours to nearest 10th, and set pen and emp hours equal
      --
      UPDATE #generic_union_data
      SET    pension_hours = 0.00 + ROUND(pension_hours, 1),
             emp_hours = 0.00 + ROUND(emp_hours, 1)
      WHERE  is_iap = 1;


	  UPDATE #generic_union_keys_patch
	  SET benefit_group = ISNULL(p.benefit_group, BenefitGroup.benefit_group),
		  benefit_grp_id = ISNULL(p.benefit_grp_id, cbg.benefit_grp_id),
		  rate_group = ISNULL(p.rate_group, unContBenefit.rate_group)
	  FROM #generic_union_keys_patch p
      INNER JOIN capspay.hg_schedule_occupation hgScheduleOcc ON p.idScheduleOccupation = hgScheduleOcc.Schedule_Occupation_id
      INNER JOIN capspay.hg_schedule hgSchedule ON hgScheduleOcc.Schedule_id = hgSchedule.Schedule_id
      INNER JOIN capspay.hg_union_contract unCont ON hgSchedule.Union_Contract_id = unCont.Union_Contract_id
      INNER JOIN  capspay.hg_union_contract_benefit_group unContBenefit ON unCont.Union_Contract_Id = unContBenefit.Union_Contract_id
                                                                  AND unContBenefit.Is_Deleted = 0
      INNER JOIN capspay.ax_union_local unLocal ON unCont.Union_Local_Id = unLocal.Union_Local_id
      INNER JOIN capspay.hg_contract cont ON unCont.Contract_id = cont.Contract_id
	  INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      INNER JOIN  CapsPay.cc_benefit_group BenefitGroup ON unContBenefit.benefit_group_Id = BenefitGroup.benefit_group_id
                                                  AND BenefitGroup.Is_Deleted = 0
      INNER JOIN  CapsPay.cl_client_benefit_grp cbg ON p.idClient = cbg.Client_Id
                                              AND cbg.benefit_group_Id = BenefitGroup.benefit_group_id
                                              AND cbg.Is_Deleted = 0
	  WHERE ISNULL(p.benefit_group, '') = '' or ISNULL(p.benefit_grp_id, '') = '' or ISNULL(p.rate_group, '') = '';


	 UPDATE #generic_union_data
	 SET rate_group = p.rate_group, 
		benefit_group = p.benefit_group
	 FROM #generic_union_data gd
	 JOIN #generic_union_keys_patch p
	 ON gd.idtimecard_header = p.idtimecard_header
--		AND gd.idtimecard_day = p.idtimecard_day
		AND gd.idscheduleoccupation = p.idscheduleoccupation;


	DECLARE @P_Schedule_Occupation_Id BIGINT, @P_Contract_Id BIGINT, @P_Union_Local_Id BIGINT, @P_Work_Date DATE;
	CREATE TABLE #t_occs (Schedule_Occupation_Id BIGINT,
	Contract_Id BIGINT,
	Union_Local_Id BIGINT,
	Work_Date DATE,
	Benefit_group VARCHAR(10), 
	effective_date DATE,
	union_code VARCHAR(20),
	Rate_group VARCHAR(20),
	Production_code VARCHAR(20),
	row_id INT);

	DECLARE C1 CURSOR
	FOR SELECT DISTINCT
		idscheduleoccupation, 
		idcontract, 
		idunionlocal,
		work_start_date
	FROM #generic_union_data;
	OPEN C1;
	FETCH NEXT FROM C1 INTO @P_Schedule_Occupation_Id, @P_Contract_Id, @P_Union_Local_Id, @P_Work_Date;
	WHILE @@FETCH_STATUS = 0
	BEGIN
		INSERT INTO #t_occs SELECT * FROM [CapsPay].fn_get_union_rate_group_info (@P_Schedule_Occupation_Id, @P_Contract_Id, @P_Union_Local_Id,	@P_Work_Date)
		FETCH NEXT FROM C1 INTO @P_Schedule_Occupation_Id, @P_Contract_Id, @P_Union_Local_Id, @P_Work_Date;
	END;
	CLOSE C1;
	DEALLOCATE C1;

	 UPDATE #generic_union_data
	 SET rate_group = t.rate_group, 
		benefit_group = t.benefit_group
	 FROM #generic_union_data gd
	 JOIN #t_occs t
	 ON gd.idscheduleoccupation = t.schedule_occupation_id
		and gd.idcontract = t.contract_id
		and gd.idunionlocal = t.union_local_id
		and gd.work_start_date = t.work_date;

      IF OBJECT_ID('tempdb..#t_occs') IS NOT NULL
        DROP TABLE #t_occs

      IF OBJECT_ID('tempdb..#tmpTx2') IS NOT NULL
        DROP TABLE #tmpTx2

      IF OBJECT_ID('tempdb..#tmpTCUnits') IS NOT NULL
        DROP TABLE #tmpTCUnits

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
