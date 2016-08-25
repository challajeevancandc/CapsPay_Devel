SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_generic_union] @P_Office              VARCHAR(50),
                                              @P_Client_Id_From      VARCHAR(50),
                                              @P_Client_Id_To        VARCHAR(50),
                                              @P_Project_Id_From     VARCHAR(50),
                                              @P_Project_Id_To       VARCHAR(50),
                                              @P_Invoice_Group_From  BIGINT,
                                              @P_Invoice_Group_To    BIGINT,
                                              @P_Invoice_From        BIGINT,
                                              @P_Invoice_To          BIGINT,
                                              @P_Batch_From          BIGINT,
                                              @P_Batch_To            BIGINT,
                                              @P_Union_Local_Id_From BIGINT,
                                              @P_Union_Local_Id_To   BIGINT,
                                              @P_Contract_Id_From    BIGINT,
                                              @P_Contract_Id_To      BIGINT,
                                              @P_Work_State_From     VARCHAR(20),
                                              @P_Work_State_To       VARCHAR(20),
                                              @P_Rate_Group_From     VARCHAR(20),
                                              @P_Rate_Group_To       VARCHAR(20),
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
                                              @P_Eor_Id              BIGINT,
                                              @P_User_Id             BIGINT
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


	  -- ALTER TABLE #generic_keys ADD fringe_effective_date DATE;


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

      IF OBJECT_ID('tempdb..#contract_benefit_schedule') IS NOT NULL
		DROP TABLE #contract_benefit_schedule;
		SELECT t1.*, t3.last_row, iif(1 = row_number, CONVERT(DATETIME, '1799-01-01'), max_effective_date) as start_date,
		iif(last_row = 1 OR row_number = last_row, CONVERT(DATETIME, '2999-12-31 23:59:59'), max_effective_date) as end_date,
		CONVERT(BIGINT, 0) AS Union_contract_benefit_group_id
		into #contract_benefit_schedule
		from
		(
		select row_number() over (partition by bg.union_contract_id order by min(bg.effective_date)) as row_number, 
			-- bg.union_contract_benefit_group_id,
			bg.union_contract_id, 
			uc.contract_id,
			rate_group, 
			min(effective_date) as min_effective_date, 
			max(effective_date) max_effective_date
		from capspay.hg_union_contract_benefit_group bg
		join Capspay.hg_union_contract uc on bg.Union_contract_id = uc.Union_contract_id
			and bg.Is_Deleted = 0
			and uc.Is_Deleted = 0
		group  by bg.union_contract_id, rate_group, uc.contract_id -- , bg.union_contract_benefit_group_id
		) t1
		join
		(
		select count(*) as last_row, union_contract_id, contract_id
		FROM
		(
		select row_number() over (partition by bg.union_contract_id order by min(bg.effective_date)) as row_number, 
			-- bg.union_contract_benefit_group_id,
			bg.union_contract_id,
			uc.contract_id, 
			rate_group, 
			min(effective_date) as min_effective_date, 
			max(effective_date) max_effective_date
		from capspay.hg_union_contract_benefit_group bg
		join Capspay.hg_union_contract uc on bg.Union_contract_id = uc.Union_contract_id
			and bg.Is_Deleted = 0
			and uc.Is_Deleted = 0
		group  by bg.union_contract_id, rate_group, uc.contract_id -- , bg.union_contract_benefit_group_id
		) t2
		group by union_contract_id, contract_id -- , Union_Contract_Benefit_Group_Id
		) t3
--		on t1.union_contract_benefit_group_id = t3.Union_Contract_Benefit_Group_Id
		on t1.union_contract_id = t3.union_contract_id
		and t1.contract_id = t3.contract_id;
		CREATE INDEX idx_contract_benefit_schedule ON #contract_benefit_schedule (union_contract_id, start_date, end_date);

		declare @row_number bigint, @union_contract_id bigint, @rate_group varchar(100), @start_date datetime, @end_date datetime, @last_row BIGINT, @union_contract_benefit_group_id BIGINT;
		declare @o_row_number bigint, @o_union_contract_id bigint, @o_rate_group varchar(100), @o_start_date datetime, @o_end_date datetime, @o_last_row BIGINT, @o_union_contract_benefit_group_id BIGINT;
		declare @current_row bigint;
		declare c1 cursor for select row_number, union_contract_id, rate_group, start_date, end_date, last_row -- , union_contract_benefit_group_id
		from #contract_benefit_schedule
		order by union_contract_id, row_number;
		OPEN C1;
		fetch next from c1 into @row_number, @union_contract_id, @rate_group, @start_date, @end_date, @last_row -- , @union_contract_benefit_group_id
		set @current_row = 0;
		WHILE @@FETCH_STATUS = 0
		BEGIN
			set @current_row = @current_row + 1;
			set @o_row_number = @row_number;
			set @o_union_contract_id = @union_contract_id;
			set @o_rate_group = @rate_group;
			set @o_start_date = @start_date;
			set @o_end_date = @end_date;
			set @o_last_row = @last_row;
			set @o_union_contract_benefit_group_id = @union_contract_benefit_group_id;
			if @current_row != 1
			begin
			     UPDATE #contract_benefit_schedule SET end_date = DATEADD(SECOND, -1, @o_start_date) WHERE -- union_contract_benefit_group_id = @o_union_contract_benefit_group_id
					row_number != last_row and
				  union_contract_id = @o_union_contract_id AND row_number = (@o_row_number - 1) AND row_number != last_row;
			end;
			fetch next from c1 into @row_number, @union_contract_id, @rate_group, @start_date, @end_date, @last_row -- , @union_contract_benefit_group_id
		END
		CLOSE C1
		DEALLOCATE C1;

		UPDATE #contract_benefit_schedule 
		SET #contract_benefit_schedule.union_contract_benefit_group_id =  hg_union_contract_benefit_group.union_contract_benefit_group_id
		FROM #contract_benefit_schedule
		JOIN CapsPay.Hg_Union_Contract_Benefit_Group on #contract_benefit_schedule.Union_Contract_Id = Hg_Union_Contract_Benefit_Group.Union_Contract_Id
			AND #contract_benefit_schedule.Rate_Group = Hg_Union_Contract_Benefit_Group.Rate_Group;
		

   --	---------------------------
      -- 	Keys
      --	---------------------------
      INSERT #generic_union_keys 
		(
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
           scale_gross,
           union_contract_id,
		   union_contract_benefit_group_id
		   )
      SELECT     MAX(CASE @P_Aggregate_By
                       WHEN 'Invoice' THEN
                         isnull(inv.invoice_num, '')
                       WHEN 'Project' THEN
                         isnull(proj.proj_name, '')
                       WHEN 'Rate Group' THEN
                         isnull(SPACE(20), '')
                       --WHEN 'Rate Group' THEN
                       --  isnull(unContBenefit.rate_group, '')
                       WHEN 'Venue' THEN
                         isnull(CAST(cli.client_id AS VARCHAR), '')
                       ELSE
                         isnull(inv.invoice_num, '')
                     END) AS aggregate_by,
                 MAX(inv.invoice_id) idInvoice,
                 MAX(eor_emp.eor_employee_id) ideor_employee,
                 MAX(isnull(empm.ssn, '')) AS ssn,
                 MAX(isnull(sheet.eor_loan_out_corp_id, 0)) AS ideor_loan_out_corp,
                 MAX(office.process_center_name) AS process_center_name,
--				null as process_center_name,
                 MAX(sheet.pay_sheet_id) as pay_sheet_id,
                 MAX(sheet.payee) as payee,
                 MAX(tcHeader.timecard_header_id) as timecard_header_id,
                 isnull(pcGross.timecard_day_id, 0) AS idTimecard_day,
                 MAX(isnull(CONVERT(SMALLINT, payType.is_fringeable), 0)) AS is_fringeable_day,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 null AS fringe_effective_date,
                 MAX(cli.client_id) as client_id,
                 MAX(proj.project_id) as project_id,
                 MAX(pcGross.project_employee_id) as project_employee_id,
                 MAX(iif(COALESCE(pcGross.work_end_date, pcGross.work_start_date) > tcHeader.start_of_week, COALESCE(pcGross.work_end_date, pcGross.work_start_date), tcHeader.start_of_week)) AS
                 payroll_end_date,
                 MAX(pcGross.schedule_occupation_id) as schedule_occupation_id,
                 MAX(pcGross.contract_id) as contract_id,
                 MAX(ct.contract_type) as contract_type,
				 -- null as contract_type,
                 MAX(cont.contract_name) as contract_name,
				 -- null as contract_name,
                 MAX(pcGross.union_local_id) as union_local_id,
                 --isnull(unContBenefit.rate_group, '') AS rate_group,
				 space(20) as rate_group,
                 MAX(unLocal.union_id) as union_id,
				 -- null as union_id,
                 MAX(unLocal.description) AS union_name,
				 -- null as union_name,
                 MAX(unLocal.parent_union) as parent_union,
				 -- null as parent_union,
                 MAX(CONVERT(SMALLINT, unLocal.is_non_union)) as is_non_union,
				  -- null as is_non_union,
                 -- MAX(COALESCE(hgScheduleOcc.occ_code, pcGross.occ_code)) AS occ_code,
                 MAX(COALESCE(hgScheduleOcc.occ_code, '')) AS occ_code,
                 -- MAX(COALESCE(hgScheduleOcc.description, pcGross.occ_description)) AS occ_description,
                 MAX(COALESCE(hgScheduleOcc.description, '')) AS occ_description,
                 /*	IF(ISNULL(pcGross.hourly_pay_rate,0) !=0, pcGross.hourly_pay_rate,
                 			IF(ISNULL(tcHeader.hourly_pay_rate,0) !=0, tcHeader.hourly_pay_rate,
                 				IF(ISNULL(hourly_scale_rate,0) !=0, hourly_scale_rate, ISNULL(benefit_hourly_scale_rate,0)))) AS scale_rate,
                 */
                 MAX(iif(isnull(benefit_hourly_scale_rate, 0) != 0, benefit_hourly_scale_rate, iif(isnull(hourly_scale_rate, 0) != 0, hourly_scale_rate, 0))) AS scale_rate,
                 MIN(pcGross.work_start_date) AS work_start_date,
                 MAX(pcGross.work_end_date) AS work_end_date,
                 iif(DATEDIFF(Day, MIN(pcGross.work_start_date), MAX(pcGross.work_end_date)) <> 0, 1, 0) AS is_date_range,
                 NULL AS work_dates,-- fn_paysheet_schedule_days_worked(sheet.idPay_sheet,	ISNULL(pcGross.idScheduleOccupation,0)) AS work_dates,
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
                                                                                isnull(pcGross.g_pension_hours, 0)), 0)), 2, 1) AS scale_gross,
				--																,
				--unContBenefit.union_contract_id,
				unCont.union_contract_id as union_contract_id,
				--unContBenefit.union_contract_benefit_group_id
				null as union_contract_benefit_group_id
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
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Gross pcGross ON tcHeader.timecard_header_id = pcGross.timecard_header_id
                                                      AND pcGross.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type payType ON pcGross.pay_type_id = payType.pay_type_id
                                                AND payType.is_fringeable = 1
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                    AND eor_emp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master empm ON eor_emp.eor_employee_master_id = empm.eor_employee_master_id
                                                        AND empm.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule_Occupation hgScheduleOcc ON pcGross.schedule_occupation_id = hgScheduleOcc.schedule_occupation_id
      INNER JOIN Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      INNER JOIN Capspay.Hg_Union_Contract unCont ON hgSchedule.union_contract_id = unCont.union_contract_id
      --LEFT JOIN  Capspay.Hg_Union_Contract_Benefit_Group unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
      --                                                                    AND unContBenefit.is_deleted = 0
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
                 AND (@P_Batch_From IS NULL
                       OR (batch.batch_id >= @P_Batch_From
                           AND batch.batch_id <= @P_Batch_To))
                 AND (@P_Office IS NULL
                       OR (office.process_center_name = @P_Office))
                 AND (@P_Client_Id_From IS NULL
                       OR (cli.am_customer_num >= @P_Client_Id_From
                           AND cli.am_customer_num <= @P_Client_Id_To))
                 AND (@P_Project_Id_From IS NULL
                       OR (proj.proj_name >= @P_Project_Id_From
                           AND proj.proj_name <= @P_Project_Id_To))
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
                       OR (unLocal.union_id >= @P_Union_Local_Id_From
                           AND unLocal.union_id <= @P_Union_Local_Id_To))
                 AND (@P_Work_State_From IS NULL
                       OR (pcGross.work_state >= @P_Work_State_From
                           AND pcGross.work_state <= @P_Work_State_To))
                 --AND (@P_Rate_Group_From IS NULL
                 --      OR (unContBenefit.rate_group >= @P_Rate_Group_From
                 --          AND unContBenefit.rate_group <= @P_Rate_Group_To))
                 AND (@P_Contract_Id_From IS NULL
                       OR (cont.contract_name >= @P_Contract_Id_From
                           AND cont.contract_name <= @P_Contract_Id_To))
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
                            OR (@P_Batch_From IS NOT NULL
                                AND @P_Batch_From = @P_Batch_To)))
      GROUP      BY
        tcHeader.timecard_header_id,
        isnull(pcGross.timecard_day_id, 0),
        isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0),
        unLocal.union_local_id,
        unCont.contract_id,
        pcGross.schedule_occupation_id,
        iif(payType.description = 'DGA VACATION', 1, 0),
		--, unContBenefit.rate_group,
		--unContBenefit.union_contract_id,
		unCont.union_contract_id 
		--unContBenefit.union_contract_benefit_group_id
      UNION ALL
      SELECT     MAX(CASE @P_Aggregate_By
                       WHEN 'Invoice' THEN
                         isnull(inv.invoice_num, '')
                       WHEN 'Project' THEN
                         isnull(proj.proj_name, '')
                       WHEN 'Rate Group' THEN
                         isnull(SPACE(20), '')
                       --WHEN 'Rate Group' THEN
                       --  isnull(unContBenefit.rate_group, '')
                       WHEN 'Venue' THEN
                         isnull(CAST(cli.client_id AS VARCHAR), '')
                       ELSE
                         isnull(inv.invoice_num, '')
                     END) AS aggregate_by,
                 MAX(inv.invoice_id) idInvoice,
                 MAX(eor_emp.eor_employee_id) ideor_employee,
                 MAX(isnull(empm.ssn, '')) AS ssn,
                 MAX(isnull(sheet.eor_loan_out_corp_id, 0)) AS ideor_loan_out_corp,
                 MAX(office.process_center_name) AS process_center_name,
--				 null as process_center_name,
                 MAX(sheet.pay_sheet_id),
                 MAX(sheet.payee),
                 MAX(tcHeader.timecard_header_id),
                 isnull(pcGross.timecard_day_id, 0) AS idTimecard_day,
                 MAX(isnull(CONVERT(SMALLINT, payType.is_fringeable), 0)) AS is_fringeable_day,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 null AS fringe_effective_date,
                 MAX(cli.client_id),
                 MAX(proj.project_id),
                 MAX(pcGross.project_employee_id),
                 MAX(iif(COALESCE(pcGross.work_end_date, pcGross.work_start_date) > tcHeader.start_of_week, COALESCE(pcGross.work_end_date, pcGross.work_start_date), tcHeader.start_of_week)) AS
                 payroll_end_date,
                 MAX(pcGross.schedule_occupation_id),
                 MAX(pcGross.contract_id) as contract_id,
                 MAX(ct.contract_type) as contract_type,
--				  null as contract_type,
                 MAX(cont.contract_name) as contract_name,
--					null as contract_name,
                 MAX(pcGross.union_local_id) as union_local_id,
--                 isnull(unContBenefit.rate_group, '') AS rate_group,
			       space(20) as rate_group, 
                 MAX(unLocal.union_id) as union_id,
--					null as union_id, 
                 MAX(unLocal.description) AS union_name,
--					null as union_name, 
                 MAX(unLocal.parent_union) AS parent_union,
--					null as parent_union, 
                 MAX(CONVERT(SMALLINT, unLocal.is_non_union)) AS is_non_union,
--				null as is_non_union,
                 MAX(COALESCE(hgScheduleOcc.occ_code, '')) AS occ_code,
                 MAX(COALESCE(hgScheduleOcc.description, '')) AS occ_description,
                 MAX(iif(isnull(benefit_hourly_scale_rate, 0) != 0, benefit_hourly_scale_rate, iif(isnull(hourly_scale_rate, 0) != 0, hourly_scale_rate, 0))) AS scale_rate,
                 MIN(pcGross.work_start_date) AS work_start_date,
                 MAX(pcGross.work_end_date) AS work_end_date,
                 iif(DATEDIFF(Day, MIN(pcGross.work_start_date), MAX(pcGross.work_end_date)) <> 0, 1, 0) AS is_date_range,
                 NULL AS work_dates,-- fn_paysheet_schedule_days_worked(sheet.idPay_sheet,	ISNULL(pcGross.idScheduleOccupation,0)) AS work_dates,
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
                                                                                isnull(pcGross.g_pension_hours, 0)), 0)), 2, 1) AS scale_gross,
--																				
--				unContBenefit.union_contract_id,
				unCont.union_contract_id as union_contract_id,
--				unContBenefit.union_contract_benefit_group_id
				null as union_contract_benefit_group_id
      FROM       [CapsPay].Pr_Invoice_Group inv_grp
      INNER JOIN [CapsPay].Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                             AND inv.is_deleted = 0
                                             AND inv_grp.is_deleted = 0
      INNER JOIN [CapsPay].Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                             AND batch.is_deleted = 0
      INNER JOIN [CapsPay].Cl_Client cli ON inv_grp.client_id = cli.client_id
      INNER JOIN [CapsPay].Cl_Project proj ON inv_grp.project_id = proj.project_id
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON batch.batch_id = tcHeader.batch_id
                                                        AND tcHeader.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Gross pcGross ON tcHeader.timecard_header_id = pcGross.timecard_header_id
                                                      AND pcGross.is_deleted = 0
      INNER JOIN (SELECT DISTINCT
                         timecard_header_id
                  FROM   [CapsPay].Tc_Timecard_Deduction
                  WHERE  is_deleted = 0
                         AND deduction_type_id IN (535, 644, 755, 1166,
                                                   1167, 1201, 1213, 1229,
                                                   1235, 1277)) AS tcd ON tcd.timecard_header_id = tcHeader.timecard_header_id
      INNER JOIN Capspay.Pr_Pay_Type payType ON pcGross.pay_type_id = payType.pay_type_id
                                                AND payType.is_fringeable = 0
      INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                               AND sheet.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee eor_emp ON sheet.eor_employee_id = eor_emp.eor_employee_id
                                                    AND eor_emp.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master empm ON eor_emp.eor_employee_master_id = eor_emp.eor_employee_master_id
                                                        AND empm.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule_Occupation hgScheduleOcc ON pcGross.schedule_occupation_id = hgScheduleOcc.schedule_occupation_id
      INNER JOIN Capspay.Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      INNER JOIN Capspay.Hg_Union_Contract unCont ON hgSchedule.union_contract_id = unCont.union_contract_id
      --LEFT JOIN  Capspay.Hg_Union_Contract_Benefit_Group unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
      --                                                                    AND unContBenefit.is_deleted = 0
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
                 AND (@P_Batch_From IS NULL
                       OR (batch.batch_id >= @P_Batch_From
                           AND batch.batch_id <= @P_Batch_To))
                 AND (@P_Office IS NULL
                       OR (office.process_center_name = @P_Office))
                 AND (@P_Client_Id_From IS NULL
                       OR (cli.am_customer_num >= @P_Client_Id_From
                           AND cli.am_customer_num <= @P_Client_Id_To))
                 AND (@P_Project_Id_From IS NULL
                       OR (proj.proj_name >= @P_Project_Id_From
                           AND proj.proj_name <= @P_Project_Id_To))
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
                       OR (unLocal.union_id >= @P_Union_Local_Id_From
                           AND unLocal.union_id <= @P_Union_Local_Id_To))
                 AND (@P_Work_State_From IS NULL
                       OR (pcGross.work_state >= @P_Work_State_From
                           AND pcGross.work_state <= @P_Work_State_To))
                 --AND (@P_Rate_Group_From IS NULL
                 --      OR (unContBenefit.rate_group >= @P_Rate_Group_From
                 --          AND unContBenefit.rate_group <= @P_Rate_Group_To))
                 AND (@P_Contract_Id_From IS NULL
                       OR (cont.contract_name >= @P_Contract_Id_From
                           AND cont.contract_name <= @P_Contract_Id_To))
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
                            OR (@P_Batch_From IS NOT NULL
                                AND @P_Batch_From = @P_Batch_To)))
      GROUP      BY
        tcHeader.timecard_header_id,
        isnull(pcGross.timecard_day_id, 0),
        isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0),
        unLocal.union_local_id,
        unCont.contract_id,
        pcGross.schedule_occupation_id,
        iif(payType.description = 'DGA VACATION', 1, 0),
		--,unContBenefit.rate_group,
		--unContBenefit.Effective_date,
		--unContBenefit.union_contract_id,
		unCont.union_contract_id
		--unContBenefit.union_contract_benefit_group_id


	  UPDATE #generic_union_keys
	  SET fringe_effective_date = cbs.start_date,
		contract_start_date = cbs.start_date,
		contract_end_date = cbs.end_date,
		#generic_union_keys.union_contract_benefit_group_id = cbs.union_contract_benefit_group_id
	  FROM #generic_union_keys
	  INNER JOIN #contract_benefit_schedule cbs on 
	  #generic_union_keys.idcontract = cbs.contract_id
	  and #generic_union_keys.work_start_date BETWEEN cbs.start_date and cbs.end_date;

	  --INNER JOIN #contract_benefit_schedule cbs ON #generic_union_keys.union_contract_benefit_group_id = cbs.union_contract_benefit_group_id; -- AND work_start_date BETWEEN cbs.start_date AND cbs.end_date;




	  -- DELETE FROM #generic_union_keys where work_start_date NOT BETWEEN contract_start_date AND contract_end_date;

	  -- delete from #generic_union_keys where fringe_effective_date IS NULL;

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
             -- isnull(MAX(idtimecard_day), 0) AS idTimecard_day,
			 isnull(idtimecard_day, 0) AS idTimecard_day,
             MAX(CONVERT(SMALLINT, is_date_range)) AS is_date_range,
             MAX(payroll_end_date) AS payroll_end_date,
             MAX(idunionlocal) AS idUnionLocal,
             MAX(idcontract) AS idContract,
             MAX(idscheduleoccupation) AS idScheduleOccupation, 
			 fringe_effective_date
      FROM   #generic_union_keys
      GROUP  BY
        aggregate_by,
        idinvoice,
        ideor_employee,
        ssn,
        ideor_loan_out_corp,
        idpay_sheet,
        idclient,
        idtimecard_header,
		idtimecard_day,
		fringe_effective_date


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
             MAX(idscheduleoccupation) AS idScheduleOccupation
      FROM   #generic_union_keys
      GROUP  BY
        aggregate_by,
        idinvoice,
        ideor_employee,
        ssn,
        ideor_loan_out_corp,
        idpay_sheet,
        idclient,
        idtimecard_header,
        idunionlocal,
        idcontract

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
             MAX(CONVERT(SMALLINT, is_date_range)) AS is_date_range,
             MAX(payroll_end_date) AS payroll_end_date,
             MAX(idscheduleoccupation) AS idScheduleOccupation
      FROM   #generic_keys
      GROUP  BY
        aggregate_by,
        idinvoice,
        ideor_employee,
        ssn,
        ideor_loan_out_corp,
        idpay_sheet,
        idclient,
        idtimecard_header,
        idunionlocal,
        idcontract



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
                 MAX(COALESCE(billing.schedule_occupation_id, tcDay.schedule_occupation_id)) AS idScheduleOccupation,
                 MAX(frType.fringe_sub_type),
                 -- MAX(billing.fringe_effective_date),
				 generic_keys.fringe_effective_date as fringe_effective_date,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 MAX(Capspay.fn_greatestdate(tcDay.g_date, Capspay.fn_greatestdate(tcHeader.start_of_week, Capspay.fn_greatestdate(tcHeader.start_of_week, generic_keys.payroll_end_date)))) AS
                 payroll_end_date,
                 unLocal.union_local_id,
                 MAX(unLocal.union_id),
                 MAX(unLocal.description) AS union_name,
                 MAX(unLocal.parent_union),
                 MAX(CONVERT(SMALLINT, unLocal.is_non_union)),
                 -- MAX(unContBenefit.rate_group),
				 space(20) as rate_group,
                 -- MAX(unContBenefit.union_code) AS benefit_union_code,
				 space(20) as union_code,
                 MAX(iif(CONVERT(SMALLINT, frType.is_401k) = 1, '401K', frType.fringe_type)) AS fringe_type,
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
                 iif((frLine.is_incl_vacation = 1
                      AND is_incl_holiday = 0
                      AND is_incl_gross = 0), 1, 0) AS is_dga_vacation,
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
				 SPACE(10) AS benefit_group,
                 -- MAX(BenefitGroup.benefit_group),
                 -- MAX(cbg.benefit_grp_id)
				 SPACE(10) as benefit_grp_id
      FROM       #generic_keys generic_keys
      INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader ON generic_keys.idtimecard_header = tcHeader.timecard_header_id
                                                          AND tcHeader.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Fringe billing ON tcHeader.timecard_header_id = billing.timecard_header_id
                                                AND billing.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Day tcDay ON billing.timecard_header_id = tcDay.timecard_header_id
                                                    AND billing.timecard_day_id = tcDay.timecard_day_id
                                                    AND tcDay.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                                 AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Fr_Fringe_Line frLine ON billing.fr_fringe_line_id = frLine.fr_fringe_line_id
      INNER JOIN [CapsPay].Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
      INNER JOIN [CapsPay].Hg_Schedule_Occupation hgScheduleOcc ON COALESCE(billing.schedule_occupation_id, tcDay.schedule_occupation_id, generic_keys.idscheduleoccupation) =
                                                                   hgScheduleOcc.schedule_occupation_id
      INNER JOIN [CapsPay].Hg_Schedule hgSchedule ON hgScheduleOcc.schedule_id = hgSchedule.schedule_id
      INNER JOIN [CapsPay].Hg_Union_Contract unCont ON hgSchedule.union_contract_id = unCont.union_contract_id
      INNER JOIN [CapsPay].Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id
      INNER JOIN [CapsPay].Hg_Contract cont ON unCont.contract_id = cont.contract_id
      INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      --LEFT JOIN  [CapsPay].Cl_Client_Benefit_Grp cbg ON generic_keys.idclient = cbg.client_id
      --                                                  AND cbg.benefit_group_id = @Swgv_Idbenefit_Group
      --                                                  AND cbg.is_deleted = 0
      --LEFT JOIN  [CapsPay].Hg_Union_Contract_Benefit_Group unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
      --                                                                      AND unContBenefit.is_deleted = 0
      --LEFT JOIN  [CapsPay].Cc_Benefit_Group BenefitGroup ON unContBenefit.benefit_group_id = BenefitGroup.benefit_group_id
      --                                                      AND BenefitGroup.is_deleted = 0
      LEFT JOIN  [CapsPay].Su_Lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                           AND lu.value = billing.calc_by
      LEFT JOIN  [CapsPay].Su_Lookup mlu ON mlu.lookup_name = 'FRINGE_MULTIPLIER_CODE'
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
        -- billing.fringe_effective_date,
	     generic_keys.fringe_effective_date,
        iif((frLine.is_incl_vacation = 1
             AND is_incl_holiday = 0
             AND is_incl_gross = 0), 1, 0) -- is_dga_vacation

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
                 generic_keys_union_ded.idscheduleoccupation,
                 ded_type.deduction_type AS fringe_sub_type,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 MAX(iif(tcHeader.start_of_week > generic_keys_union_ded.payroll_end_date, tcHeader.start_of_week, generic_keys_union_ded.payroll_end_date)) AS payroll_end_date,
                 unLocal.union_local_id,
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
				 space(10) as benefit_group,
                 -- MAX(cbg.benefit_grp_id),
				 SPACE(10) AS benefit_grp_id
      FROM       #generic_keys_union_ded generic_keys_union_ded
      INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader ON generic_keys_union_ded.idtimecard_header = tcHeader.timecard_header_id
                                                          AND tcHeader.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                                 AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Deduction deduction ON tcHeader.timecard_header_id = deduction.timecard_header_id
                                                              AND deduction.is_not_taken = 0
                                                              AND deduction.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Deduction_Type ded_type ON deduction.deduction_type_id = ded_type.deduction_type_id
      INNER JOIN [CapsPay].Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
      INNER JOIN [CapsPay].Hg_Union_Contract_Deduction unContDed ON deduction.union_contract_deduction_id = unContDed.union_contract_deduction_id
      INNER JOIN [CapsPay].Hg_Union_Contract unCont ON unContDed.union_contract_id = unCont.union_contract_id
                                                       AND generic_keys_union_ded.idcontract = unCont.contract_id
                                                       AND generic_keys_union_ded.idunionlocal = unCont.union_local_id
      INNER JOIN [CapsPay].Hg_Schedule_Occupation hgScheduleOcc ON generic_keys_union_ded.idscheduleoccupation = hgScheduleOcc.schedule_occupation_id
      INNER JOIN [CapsPay].Ax_Union_Local unLocal ON unCont.union_local_id = unLocal.union_local_id
      INNER JOIN [CapsPay].Hg_Contract cont ON unCont.contract_id = cont.contract_id
      INNER JOIN Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      --LEFT JOIN  [CapsPay].Cl_Client_Benefit_Grp cbg ON generic_keys_union_ded.idclient = cbg.client_id
      --                                                  AND cbg.benefit_group_id = @Swgv_Idbenefit_Group
      --                                                  AND cbg.is_deleted = 0
      --LEFT JOIN  [CapsPay].Hg_Union_Contract_Benefit_Group unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
      --                                                                      AND unContBenefit.is_deleted = 0
      --LEFT JOIN  [CapsPay].Cc_Benefit_Group BenefitGroup ON unContBenefit.benefit_group_id = BenefitGroup.benefit_group_id
      --                                                      AND BenefitGroup.is_deleted = 0
      LEFT JOIN  [CapsPay].Su_Lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                           AND lu.value = unContDed.calc_by
      GROUP      BY
        tcHeader.timecard_header_id,
        isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0),
        unLocal.union_local_id,
        cont.contract_id,
        generic_keys_union_ded.idscheduleoccupation,
        ded_type.deduction_type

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
                 generic_keys_ded.idscheduleoccupation,
                 ded_type.deduction_type AS fringe_sub_type,
                 isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0) AS is_negative,
                 MAX(iif(tcHeader.start_of_week > generic_keys_ded.payroll_end_date, tcHeader.start_of_week, generic_keys_ded.payroll_end_date)) AS payroll_end_date,
                 unLocal.union_local_id,
                 MAX(unLocal.union_id),
                 MAX(unLocal.description) AS union_name,
                 MAX(unLocal.parent_union),
                 MAX(CONVERT(SMALLINT, unLocal.is_non_union)),
                 -- MAX(unContBenefit.rate_group),
				 space(20) as rate_group,
                 -- MAX(unContBenefit.union_code) AS benefit_union_code,
				 space(20) as union_code,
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
				 SPACE(10) AS benefit_group,
                 -- MAX(BenefitGroup.benefit_group),
                 -- MAX(cbg.benefit_grp_id),
				 SPACE(10) AS benefit_grp_id
      FROM       #generic_keys_ded generic_keys_ded
      INNER JOIN [CapsPay].Tc_Timecard_Header tcHeader ON generic_keys_ded.idtimecard_header = tcHeader.timecard_header_id
                                                          AND tcHeader.is_deleted = 0
      LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcha ON tcHeader.timecard_header_id = tcha.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN Capspay.Tc_Timecard_Type tt ON tcHeader.timecard_type_id = tt.timecard_type_id
                                                AND tt.is_deleted = 0
      INNER JOIN [CapsPay].Ps_Pay_Sheet sheet ON tcHeader.pay_sheet_id = sheet.pay_sheet_id
                                                 AND sheet.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Deduction deduction ON tcHeader.timecard_header_id = deduction.timecard_header_id
                                                              AND deduction.is_not_taken = 0
                                                              AND deduction.union_contract_deduction_id IS NULL
                                                              AND deduction.is_deleted = 0
      INNER JOIN [CapsPay].Pr_Deduction_Type ded_type ON deduction.deduction_type_id = ded_type.deduction_type_id
      LEFT JOIN  [CapsPay].Eo_Eor_Employee_Deduction emp_ded ON deduction.eor_employee_deduction_id = emp_ded.eor_employee_deduction_id
      INNER JOIN [CapsPay].Pr_Deduction_Class ded_class ON ded_type.deduction_class_id = ded_class.deduction_class_id
      LEFT JOIN  [CapsPay].Hg_Union_Contract_Deduction unContDed ON deduction.union_contract_deduction_id = unContDed.union_contract_deduction_id
      LEFT JOIN  [CapsPay].Hg_Union_Contract unCont ON emp_ded.union_contract_id = unCont.union_contract_id
                                                       AND generic_keys_ded.idcontract = unCont.contract_id
                                                       AND generic_keys_ded.idunionlocal = unCont.union_local_id
      INNER JOIN [CapsPay].Hg_Schedule_Occupation hgScheduleOcc ON generic_keys_ded.idscheduleoccupation = hgScheduleOcc.schedule_occupation_id
      INNER JOIN [CapsPay].Ax_Union_Local unLocal ON COALESCE(unCont.union_local_id, emp_ded.union_local_id, generic_keys_ded.idunionlocal) = unLocal.union_local_id
      LEFT JOIN  [CapsPay].Hg_Contract cont ON COALESCE(unCont.contract_id, generic_keys_ded.idcontract, tcHeader.contract_id) = cont.contract_id
      LEFT JOIN  Capspay.Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
      --LEFT JOIN  [CapsPay].Cl_Client_Benefit_Grp cbg ON generic_keys_ded.idclient = cbg.client_id
      --                                                  AND cbg.benefit_group_id = @Swgv_Idbenefit_Group
      --                                                  AND cbg.is_deleted = 0
      --LEFT JOIN  [CapsPay].Hg_Union_Contract_Benefit_Group unContBenefit ON unCont.union_contract_id = unContBenefit.union_contract_id
      --                                                                      AND unContBenefit.is_deleted = 0
      --LEFT JOIN  [CapsPay].Cc_Benefit_Group BenefitGroup ON unContBenefit.benefit_group_id = BenefitGroup.benefit_group_id
      --                                                      AND BenefitGroup.is_deleted = 0
      LEFT JOIN  [CapsPay].Su_Lookup lu ON lu.lookup_name = 'RATE_TYPE'
                                           AND lu.value = COALESCE(unContDed.calc_by, emp_ded.calc_by)
      GROUP      BY
        tcHeader.timecard_header_id,
        isnull(iif(tcha.is_void_check > tcha.is_negative_adjustment, tcha.is_void_check, tcha.is_negative_adjustment), 0),
        unLocal.union_local_id,
        cont.contract_id,
        generic_keys_ded.idscheduleoccupation,
        ded_type.deduction_type

      --	----------------------------------
      --	tidy up Tx rows: set the effective date break 
      --	----------------------------------
      --

      SELECT *
      INTO   #tmptx2
      FROM   #tmptx;

	  SELECT
           aggregate_by,
           idinvoice,
           ideor_employee,
           ssn,
           ideor_loan_out_corp,
           idpay_sheet,
           idtimecard_header,
		   MAX(idtimecard_day) idtimecard_day,
		   rownumber,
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
           benefit_grp_id
	INTO #tmpTx3
	FROM #tmpTx
	GROUP BY 
           aggregate_by,
           idinvoice,
           ideor_employee,
           ssn,
           ideor_loan_out_corp,
           idpay_sheet,
           idtimecard_header,
		   rownumber,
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
           benefit_grp_id;


	  /*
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
*/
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
             generic_union_keys.fringe_effective_date,
             MAX(generic_union_keys.union_id) AS union_id,
             MAX(generic_union_keys.union_name) AS union_name,
             MAX(generic_union_keys.contract_type) AS contract_type,
             MAX(generic_union_keys.contract_name) AS contract_name,
             MAX(generic_union_keys.rate_group) AS rate_group,
             MAX(generic_union_keys.occ_code) AS occ_code,
             MAX(generic_union_keys.occ_description) AS occ_description,
             MAX(generic_union_keys.payroll_end_date) AS payroll_end_date,
             NULL AS work_dates,
             MIN(generic_union_keys.work_start_date) AS work_start_date,
             MAX(generic_union_keys.work_end_date) AS work_end_date,
             SUM(generic_union_keys.work_days) AS work_days,
             SUM(generic_union_keys.actual_work_hours) AS actual_work_hours,
             SUM(generic_union_keys.pay_units) AS pay_units,
             SUM(isnull(generic_union_keys.pension_days, 0)) AS pension_days,
             SUM(isnull(generic_union_keys.pension_hours, 0)) AS Pension_Hours,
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


-- the following are okay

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
              INNER JOIN [CapsPay].Tc_Timecard_Header th ON k.idtimecard_header = th.timecard_header_id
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
             AND wd.work_date BETWEEN agg.work_start_date AND agg.work_end_date
             AND agg.work_start_date != agg.work_end_date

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


-- okay to here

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

--    SELECT * FROM #generic_union_keys; -- okay
	-- SELECT * FROM #tmpTx order by fringe_sub_type;
	-- SELECT * FROM #tmpTx3 order by fringe_sub_type;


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
                (iif(tmpTx.display_rate_type = 'Per Hour', tmpTx.fringe_quantity, NULL)) AS Pension_Hours,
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
                        MAX(tmpTx.rate_group) rate_group,
                        MAX(tmpTx.benefit_union_code) benefit_union_code,
                        MAX(tmpTx.parent_union) parent_union,
                        MAX(CONVERT(SMALLINT, tmpTx.non_union)) non_union,
                        MAX(tmpTx.txtype) TxType,
                        MAX(tmpTx.occ_code) occ_code,
                        MAX(tmpTx.occ_description) occ_description,
                        MAX(tmpTx.payroll_end_date) AS payroll_end_date,
                        SUM(iif(tmpTx.display_rate_type = 'Per Day', tmpTx.fringe_quantity, 0)) AS pension_days,
                        SUM(iif(tmpTx.display_rate_type = 'Per Hour', tmpTx.fringe_quantity, 0)) AS Pension_Hours,
                        SUM(iif(tmpTx.display_rate_type = '%', tmpTx.fringe_quantity, 0)) AS pension_gross,
                        tmpTx.fringe_sub_type,
                        MAX(tmpTx.fringe_type) fringe_type,-- '401K' or 'UNION DUES' or ...
                        MAX(tmpTx.fringe_description) fringe_description,
                        MAX(CONVERT(SMALLINT, tmpTx.is_holiday)) is_holiday,
                        MAX(CONVERT(SMALLINT, tmpTx.is_vacation)) is_vacation,
                        MAX(CONVERT(SMALLINT, tmpTx.is_pension)) is_pension,
                        MAX(CONVERT(SMALLINT, tmpTx.is_welfare)) is_welfare,
                        MAX(CONVERT(SMALLINT, tmpTx.is_annuity)) is_annuity,
                        MAX(CONVERT(SMALLINT, tmpTx.is_iap)) is_iap,
                        MAX(CONVERT(SMALLINT, tmpTx.is_401k)) is_401K,
                        MAX(CONVERT(SMALLINT, tmpTx.is_dues)) is_dues,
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
                 FROM   #tmptx3 tmpTx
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

      UPDATE #generic_union_data
      SET    emp_gross = iif(isnull(pension_gross, 0) = 0, total_gross, pension_gross),
             emp_hours = iif(emp_hours = 0, iif(actual_work_hours = 0, pay_units, actual_work_hours), emp_hours)
      WHERE  emp_gross = 0;


      INSERT #tmptcunits
      SELECT aggregate_by,
             ssn,
             ideor_loan_out_corp,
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
             MAX(pension_hours) AS max_Pension_Hours,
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
      SET    emp_days = COALESCE(tmpTCUnits.max_pension_days, tmpTCUnits.max_emp_days),
             emp_hours = iif(agg.is_second_occ = '1', generic_union_data.emp_hours, COALESCE(tmpTCUnits.max_pension_hours, tmpTCUnits.max_emp_hours)),
             emp_gross = COALESCE(tmpTCUnits.max_emp_gross, tmpTCUnits.max_pension_gross)
      FROM   #generic_union_data generic_union_data
             INNER JOIN #tmptcunits tmpTCUnits ON generic_union_data.aggregate_by = tmpTCUnits.aggregate_by
                                                  AND generic_union_data.ssn = tmpTCUnits.ssn
                                                  AND generic_union_data.ideor_loan_out_corp = tmpTCUnits.ideor_loan_out_corp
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

      UPDATE #generic_union_data
      SET    pension_hours = 0.00 + ROUND(pension_hours, 1),
             emp_hours = 0.00 + ROUND(emp_hours, 1)
      WHERE  is_iap = 1;

	  UPDATE #generic_union_data
	  	     SET #generic_union_data.rate_group = unContBenefit.rate_group,
			 #generic_union_data.benefit_union_code = unContBenefit.union_code,
			 #generic_union_data.benefit_group = BenefitGroup.benefit_group,
			 #generic_union_data.benefit_grp_id = cbg.benefit_grp_id
	  FROM #generic_union_data
	  JOIN #generic_union_keys on #generic_union_data.idtimecard_header = #generic_union_keys.idtimecard_header
	  JOIN Capspay.hg_union_contract_benefit_group unContBenefit on  #generic_union_keys.union_contract_benefit_group_id = unContBenefit.union_contract_benefit_group_id
		and unContBenefit.is_Deleted = 0
      LEFT JOIN  [CapsPay].Cl_Client_Benefit_Grp cbg ON #generic_union_keys.idclient = cbg.client_id
                                                        AND cbg.benefit_group_id = @Swgv_Idbenefit_Group
                                                        AND cbg.is_deleted = 0
      LEFT JOIN  [CapsPay].Cc_Benefit_Group BenefitGroup ON unContBenefit.benefit_group_id = BenefitGroup.benefit_group_id
                                                            AND BenefitGroup.is_deleted = 0


      IF OBJECT_ID('tempdb..#contract_benefit_schedule') IS NOT NULL
        DROP TABLE #contract_benefit_schedule




      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx

      IF OBJECT_ID('tempdb..#tmpTx2') IS NOT NULL
        DROP TABLE #tmptx2

      IF OBJECT_ID('tempdb..#tmpTx3') IS NOT NULL
        DROP TABLE #tmptx3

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

      IF OBJECT_ID('tempdb..#generic_dates_stuff') IS NOT NULL
        DROP TABLE #generic_dates_stuff

      IF OBJECT_ID('tempdb..#generic_union_keys_stuff') IS NOT NULL
        DROP TABLE #generic_union_keys_stuff

      IF OBJECT_ID('tempdb..#generic_dates_stuff2') IS NOT NULL
        DROP TABLE #generic_dates_stuff2

      IF OBJECT_ID('tempdb..#generic_dates_stuff3') IS NOT NULL
        DROP TABLE #generic_dates_stuff3
  END

Go

GRANT EXECUTE ON [CapsPay].[rp_generic_union] TO [db_executor]

Go 
