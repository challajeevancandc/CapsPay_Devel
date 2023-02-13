SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [CapsPay].[rp_equifax_msfff_uc_221] (

										   @P_Invoice_Group_From BIGINT,
                                           @P_Invoice_Group_To   BIGINT,
                                           @P_Invoice_Date_From  DATE,
                                           @P_Invoice_Date_To    DATE,
                                           @P_Rpt_Fmt            VARCHAR(50),
                                           @P_User_Id            BIGINT,
                                           @P_Eor_Id             BIGINT
)
AS
		BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		IF OBJECT_ID('tempdb..#t_agg') IS NOT NULL
		DROP TABLE #t_agg;

		IF OBJECT_ID('tempdb..#t_details') IS NOT NULL
		DROP TABLE #t_details

		IF OBJECT_ID('tempdb..#t_adj') IS NOT NULL
		DROP TABLE #t_adj

		IF @P_Invoice_Date_To IS NULL AND @P_Invoice_Date_From IS NOT NULL
			SET @P_Invoice_Date_To = @P_Invoice_Date_From;

		IF @P_Invoice_Group_To IS NULL AND @P_Invoice_Group_From IS NOT NULL
			SET @P_Invoice_Group_To = @P_Invoice_Group_From;

		--	
		select space(15) as rectype, ig.eor_id, eor.Corp_Code, 
		space(64) as cocode, space(5) as empl_id, space(11) as fein, 
		space(15) as suiacctnum, space(2) as wageperiodindicator, ps.pay_date, 
		ig.invoice_group_id, tch.batch_id, tch.Timecard_Header_Id, ps.ssn, 
		space(2) as payfreq, coalesce(pl.state, sloc.Loc_State) as work_state, 
		coalesce(pl.country, sloc.country) as work_country, tcg.Work_Start_Date, tcg.Work_End_Date, 
		sloc.loc_name,
		ps.Eor_Employee_Id, space(4) as inhousenum, 
		tcg.g_gross, 
        tcg.g_hours
		g_hours,
		CONVERT(SMALLINT, pt.Is_Regular_Pay) AS Is_Regular_Pay, 
		CONVERT(SMALLINT, isnull(pt.Is_Other_Pay, 0)) AS Is_Other_Pay, 
		convert(decimal(20, 2), 0) as regular_hours,
		convert(decimal(20, 2), 0) as regular_gross,
		CONVERT(SMALLINT, pt.Is_Overtime_Pay) as Is_overtime_pay, 
		convert(decimal(20, 2), 0) as overtime_hours,
		convert(decimal(20, 2), 0) as overtime_gross,
		CONVERT(SMALLINT, pt.Is_Vacation) as is_vacation, 
		convert(decimal(20, 2), 0) as vacation_hours,
		convert(decimal(20, 2), 0) as vacation_gross,
		CONVERT(SMALLINT, pt.Is_Holiday) as is_holiday, 
		convert(decimal(20, 2), 0) as holiday_hours,
		convert(decimal(20, 2), 0) as holiday_gross,
		CONVERT(SMALLINT, 0) as is_sick, 
		convert(decimal(20, 2), 0) as sick_hours,
		convert(decimal(20, 2), 0) as sick_gross,
		CONVERT(SMALLINT, 0) as is_bonus, 
		convert(decimal(20, 2), 0) as bonus_hours,
		convert(decimal(20, 2), 0) as bonus_gross,
		CONVERT(SMALLINT, 0) as is_severence, 
		convert(decimal(20, 2), 0) as severance_hours,
		convert(decimal(20, 2), 0) as severance_gross,
		CONVERT(SMALLINT, 0) as is_pension, 
		convert(decimal(20, 2), 0) as pension_hours,
		convert(decimal(20, 2), 0) as pension_gross,
		CONVERT(SMALLINT, 0) as is_wage_in_lieu_of_notice, 
		convert(decimal(20, 2), 0) as wage_in_lieu_of_notice_hours,
		convert(decimal(20, 2), 0) as wage_in_lieu_of_notice_gross,
		CONVERT(SMALLINT, 0) as is_workers_comp, 
		convert(decimal(20, 2), 0) as workers_comp_hours,
		convert(decimal(20, 2), 0) as workers_comp_gross,
		CONVERT(SMALLINT, 0) as is_commission, 
		convert(decimal(20, 2), 0) as commission_hours,
		convert(decimal(20, 2), 0) as commission_gross,
		CONVERT(SMALLINT, 0) as is_tips, 
		convert(decimal(20, 2), 0) as tips_hours,
		convert(decimal(20, 2), 0) as tips_gross,
		convert(smallint, tcg.Is_Misc) as is_misc, 
		convert(decimal(20, 2), 0) as misc_hours,
		convert(decimal(20, 2), 0) as misc_gross,
		pt.pay_type, CONVERT(date, null) as wage_start_date, CONVERT(date, null) as wage_end_date, CONVERT(date, null) as pay_period_start_date, CONVERT(date, null) as pay_period_end_date, 
		CONVERT(INT, 0) AS work_start_index, CONVERT(INT, 0) AS work_end_index, CONVERT(INT, 0) AS pay_date_index,
		pt.Description as pay_type_description,
		COALESCE(
			CASE WHEN RTRIM(ISNULL(ps.Pay_Frequency, '')) = '' THEN NULL ELSE ps.pay_frequency END, 
			CASE WHEN RTRIM(ISNULL(tch.Pay_Freq, '')) = '' THEN NULL ELSE tch.pay_freq END, 
			CASE WHEN RTRIM(ISNULL(ee.Pay_Frequency, '')) = '' THEN NULL ELSE ee.pay_frequency END,
			'W'
		) AS pay_frequency,
		tch.rate_units,
		'tc_timecard_gross' AS source,
		convert(bigint, 0) as ee_tc_row_count,
		convert(bigint, 0) as ee_tc_rows_needed,
		space(1) as update_flag,
		space(1) as recompute_flag,
		space(1) as new_row_flag,
		convert(bigint, 0) as ee_row_index,
		convert(bigint, 0) as parent_t_agg_id,
		convert(bigint, 0) as days_worked,
		convert(bigint, 0) as weeks_worked,
		convert(decimal(18,2), 0) as state_minimum_wage,
		convert(decimal(18,2), 0) as federal_minimum_wage,
		convert(DATE, NULL) as state_minimum_wage_effective,
		convert(DATE, NULL) as federal_minimum_wage_effective,
		convert(decimal(18,2), 0) as minimum_wage,
		COALESCE(pl.location_id, sloc.location_id) AS location_id,
		convert(bigint, 0) as details_id
		into #t_details
		from capspay.pr_invoice_group ig (nolock)
		join capspay.Ps_Pay_Sheet ps (nolock)
		on ig.Invoice_Group_Id = ps.Invoice_Group_Id
		and ig.is_deleted = 0
		and ps.is_deleted = 0
		and ig.Is_Sent_To_Accounting = 1
		and (@P_Invoice_Date_From is null or ig.pay_date  BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
		and (@P_Invoice_Group_From is null or ig.Invoice_Group_Id  BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
		and (@P_eor_id is null or ig.eor_Id = @P_Eor_Id)
		join capspay.tc_timecard_header tch (nolock)
		on ps.pay_sheet_id = tch.pay_sheet_id
		and tch.is_deleted = 0
		join capspay.eo_eor_employee ee  (nolock)
		on tch.Eor_Employee_Id = ee.Eor_Employee_Id
		and ee.is_deleted = 0
		join capspay.aa_employee_type et
		on ee.employee_type_id = et.employee_type_id
		and et.is_deleted = 0
		and et.employee_type != 'CORP'
		join CapsPay.vw_tc_timecard_gross tcg (nolock)
		on tch.timecard_header_id = tcg.Timecard_Header_Id
		and tcg.is_deleted = 0
		and tcg.Is_Taxable = 1
		join capspay.pr_pay_type pt (nolock)
		on tcg.pay_type_id = pt.pay_type_id
		and pt.is_deleted = 0
		join capspay.aa_eor eor (nolock)
		on eor.eor_id = ig.eor_id
		left join CapsPay.Tc_timecard_Header_adjustment tcha (nolock)
			ON tch.Timecard_Header_Id = tcha.Timecard_Header_Id
									AND tcha.is_deleted = 0
									AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
		left join capspay.Cl_Project_Location pl (nolock)
		on tcg.Project_Location_Id = pl.Project_Location_Id
		left join capspay.Su_Location sloc (nolock)
		on tcg.Location_Id = sloc.Location_Id
		union all
		select space(15) as rectype, ig.eor_id, eor.Corp_Code, space(64) as cocode, space(5) as empl_id, space(9) as fein, space(15) as suiacctnum,  space(2) as wageperiodindicator,  ps.pay_date, ig.invoice_group_id, tch.batch_id, tch.Timecard_Header_Id, ps.ssn, space(2) as payfreq, coalesce(pl.state, sloc.Loc_State) as work_state, coalesce(pl.country, sloc.country) as work_country, tce.Expense_Date as work_start_date, tce.Expense_Date as work_end_date, 
		sloc.loc_name,
		ps.Eor_Employee_Id, space(4) as inhousenum, 
		tce.Expense_Amount, tce.Expense_Quantity, 
		convert(smallint, pt.Is_Regular_Pay) as is_regular_pay, 
		CONVERT(SMALLINT, isnull(pt.Is_Other_Pay, 0)) AS Is_Other_Pay, 
		convert(decimal(20, 2), 0) as regular_hours,
		convert(decimal(20, 2), 0) as regular_gross,
		convert(smallint, pt.Is_Overtime_Pay) as is_overtime_pay, 
		convert(decimal(20, 2), 0) as overtime_hours,
		convert(decimal(20, 2), 0) as overtime_gross,
		convert(smallint, pt.Is_Vacation) as is_vacation, 
		convert(decimal(20, 2), 0) as vacation_hours,
		convert(decimal(20, 2), 0) as vacation_gross,
		convert(smallint, pt.Is_Holiday) as is_holiday, 
		convert(decimal(20, 2), 0) as holiday_hours,
		convert(decimal(20, 2), 0) as holiday_gross,
		convert(smallint, 0) as is_sick, 
		convert(decimal(20, 2), 0) as sick_hours,
		convert(decimal(20, 2), 0) as sick_gross,
		convert(smallint, 0) as is_bonus, 
		convert(decimal(20, 2), 0) as bonus_hours,
		convert(decimal(20, 2), 0) as bonus_gross,
		convert(smallint, 0) as is_severence, 
		convert(decimal(20, 2), 0) as severance_hours,
		convert(decimal(20, 2), 0) as severance_gross,
		convert(smallint, 0) as is_pension, 
		convert(decimal(20, 2), 0) as pension_hours,
		convert(decimal(20, 2), 0) as pension_gross,
		convert(smallint, 0) as is_wage_in_lieu_of_notice, 
		convert(decimal(20, 2), 0) as wage_in_lieu_of_notice_hours,
		convert(decimal(20, 2), 0) as wage_in_lieu_of_notice_gross,
		convert(smallint, 0) as is_workers_comp, 
		convert(decimal(20, 2), 0) as workers_comp_hours,
		convert(decimal(20, 2), 0) as workers_comp_gross,
		convert(smallint, 0) as is_commission, 
		convert(decimal(20, 2), 0) as commission_hours,
		convert(decimal(20, 2), 0) as commission_gross,
		convert(smallint, 0) as is_tips, 
		convert(decimal(20, 2), 0) as tips_hours,
		convert(decimal(20, 2), 0) as tips_gross,
		ISNULL(tce.Is_Misc, 0) AS Is_Misc,  
		convert(decimal(20, 2), 0) as misc_hours,
		convert(decimal(20, 2), 0) as misc_gross,
		pt.pay_type, 
		CONVERT(date, null) as wage_start_date, CONVERT(date, null) as wage_end_date, CONVERT(date, null) as pay_period_start_date, CONVERT(date, null) as pay_period_end_date, CONVERT(INT, 0) AS work_start_index, CONVERT(INT, 0) AS work_end_index, CONVERT(INT, 0) AS pay_date_index,
		pt.Description as pay_type_description,
		COALESCE(
			CASE WHEN ps.Pay_Frequency = '' THEN NULL ELSE ps.pay_frequency END, 
			CASE WHEN tch.Pay_Freq = '' THEN NULL ELSE tch.pay_freq END, 
			CASE WHEN ee.Pay_Frequency = '' THEN NULL ELSE ee.pay_frequency END,
			'W'
		) AS pay_frequency,
		tch.rate_units,
		'tc_expense' AS source,
		convert(bigint, 0) as ee_tc_row_count,
		convert(bigint, 0) as ee_tc_rows_needed,
		space(1) as update_flag,
		space(1) as recompute_flag,
		space(1) as new_row_flag,
		convert(bigint, 0) as ee_row_index,
		convert(bigint, 0) as parent_t_agg_id,
		convert(bigint, 0) as days_worked,
		convert(bigint, 0) as weeks_worked,
		convert(decimal(18,2), 0) as state_minimum_wage,
		convert(decimal(18,2), 0) as federal_minimum_wage,
		convert(DATE, NULL) as state_minimum_wage_effective,
		convert(DATE, NULL) as federal_minimum_wage_effective,
		convert(decimal(18,2), 0) as minimum_wage,
		COALESCE(pl.location_id, sloc.location_id) AS location_id,
		convert(bigint, 0) as details_id
		from capspay.pr_invoice_group ig (nolock)
		join capspay.Ps_Pay_Sheet ps (nolock)
		on ig.Invoice_Group_Id = ps.Invoice_Group_Id
		and ig.is_deleted = 0
		and ps.is_deleted = 0
		and ig.Is_Sent_To_Accounting = 1
		and (@P_Invoice_Date_From is null or ig.pay_date  BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
		and (@P_Invoice_Group_From is null or ig.Invoice_Group_Id  BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
		and (@P_eor_id is null or ig.eor_Id = @P_Eor_Id)
		join capspay.tc_timecard_header tch (nolock)
		on ps.pay_sheet_id = tch.pay_sheet_id
		and tch.is_deleted = 0
		join capspay.eo_eor_employee ee  (nolock)
		on tch.Eor_Employee_Id = ee.Eor_Employee_Id
		and ee.is_deleted = 0
		join capspay.aa_employee_type et
		on ee.employee_type_id = et.employee_type_id
		and et.is_deleted = 0
		and et.employee_type != 'CORP'
		join CapsPay.vw_tc_expense tce (nolock)
		on tch.timecard_header_id = tce.Timecard_Header_Id
		and tce.Is_Taxable = 1
		and tce.is_deleted = 0
		join capspay.pr_pay_type pt (nolock)
		on tce.pay_type_id = pt.pay_type_id
		and pt.is_deleted = 0
		join capspay.aa_eor eor (nolock)
		on eor.eor_id = ig.eor_id
		left join CapsPay.Tc_timecard_Header_adjustment tcha (nolock)
			ON tch.Timecard_Header_Id = tcha.Timecard_Header_Id
									AND tcha.is_deleted = 0
									AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
		left join capspay.Cl_Project_Location pl (nolock)
		on tce.Project_Location_Id = pl.Project_Location_Id
		left join capspay.Su_Location sloc (nolock)
		on tce.Location_Id = sloc.Location_Id
		union all
		select distinct space(15) as rectype, ig.eor_id, eor.Corp_Code, space(64) as cocode, space(5) as empl_id, space(9) as fein, space(15) as suiacctnum, space(2) as wageperiodindicator, ps.pay_date, ig.invoice_group_id, tch.batch_id, tch.Timecard_Header_Id, ps.ssn, space(2) as payfreq, coalesce(pl.state, sloc.Loc_State) as work_state, coalesce(pl.country, sloc.country) as work_country, tco.Other_Pay_Date as work_start_date, tco.Other_Pay_Date as work_end_date, 
		sloc.loc_name,
		ps.Eor_Employee_Id, 
		space(4) as inhousenum, 
		tco.Other_Pay_Total_Gross, tco.Other_Pay_Quantity, 
		convert(smallint, pt.Is_Regular_Pay) as is_regular_pay, 
		CONVERT(SMALLINT, isnull(pt.Is_Other_Pay, 0)) AS Is_Other_Pay, 
		convert(decimal(20, 2), 0) as regular_hours,
		convert(decimal(20, 2), 0) as regular_gross,
		convert(smallint, pt.Is_Overtime_Pay) as is_overtime_pay, 
		convert(decimal(20, 2), 0) as overtime_hours,
		convert(decimal(20, 2), 0) as overtime_gross,
		convert(smallint, pt.Is_Vacation) as is_vacation, 
		convert(decimal(20, 2), 0) as vacation_hours,
		convert(decimal(20, 2), 0) as vacation_gross,
		convert(smallint, pt.Is_Holiday) is_holiday, 
		convert(decimal(20, 2), 0) as holiday_hours,
		convert(decimal(20, 2), 0) as holiday_gross,
		convert(smallint, 0) as is_sick, 
		convert(decimal(20, 2), 0) as sick_hours,
		convert(decimal(20, 2), 0) as sick_gross,
		convert(smallint, 0) as is_bonus, 
		convert(decimal(20, 2), 0) as bonus_hours,
		convert(decimal(20, 2), 0) as bonus_gross,
		convert(smallint, 0) as is_severence, 
		convert(decimal(20, 2), 0) as severance_hours,
		convert(decimal(20, 2), 0) as severance_gross,
		convert(smallint, 0) as is_pension, 
		convert(decimal(20, 2), 0) as pension_hours,
		convert(decimal(20, 2), 0) as pension_gross,
		convert(smallint, 0) as is_wage_in_lieu_of_notice, 
		convert(decimal(20, 2), 0) as wage_in_lieu_of_notice_hours,
		convert(decimal(20, 2), 0) as wage_in_lieu_of_notice_gross,
		convert(smallint, 0) as is_workers_comp, 
		convert(decimal(20, 2), 0) as workers_comp_hours,
		convert(decimal(20, 2), 0) as workers_comp_gross,
		convert(smallint, 0) as is_commission, 
		convert(decimal(20, 2), 0) as commission_hours,
		convert(decimal(20, 2), 0) as commission_gross,
		convert(smallint, 0) as is_tips, 
		convert(decimal(20, 2), 0) as tips_hours,
		convert(decimal(20, 2), 0) as tips_gross,
		ISNULL(tco.Is_Misc, 0) AS Is_Misc, 
		convert(decimal(20, 2), 0) as misc_hours,
		convert(decimal(20, 2), 0) as misc_gross,
		pt.pay_type, 
		CONVERT(date, null) as wage_start_date, CONVERT(date, null) as wage_end_date, CONVERT(date, null) as pay_period_start_date, CONVERT(date, null) as pay_period_end_date, CONVERT(INT, 0) AS work_start_index, CONVERT(INT, 0) AS work_end_index, CONVERT(INT, 0) AS pay_date_index,
		pt.Description as pay_type_description,
		COALESCE(
			CASE WHEN ps.Pay_Frequency = '' THEN NULL ELSE ps.pay_frequency END, 
			CASE WHEN tch.Pay_Freq = '' THEN NULL ELSE tch.pay_freq END, 
			CASE WHEN ee.Pay_Frequency = '' THEN NULL ELSE ee.pay_frequency END,
			'W'
		) AS pay_frequency,
		tch.rate_units,
		'tc_other_pay' AS source,
		convert(bigint, 0) as ee_tc_row_count,
		convert(bigint, 0) as ee_tc_rows_needed,
		space(1) as update_flag,
		space(1) as recompute_flag,
		space(1) as new_row_flag,
		convert(bigint, 0) as ee_row_index,
		convert(bigint, 0) as parent_t_agg_id,
		convert(bigint, 0) as days_worked,
		convert(bigint, 0) as weeks_worked,
		convert(decimal(18,2), 0) as state_minimum_wage,
		convert(decimal(18,2), 0) as federal_minimum_wage,
		convert(DATE, NULL) as state_minimum_wage_effective,
		convert(DATE, NULL) as federal_minimum_wage_effective,
		convert(decimal(18,2), 0) as minimum_wage,
		COALESCE(pl.location_id, sloc.location_id) AS location_id,
		convert(bigint, 0) as details_id
		from capspay.pr_invoice_group ig (nolock)
		join capspay.Ps_Pay_Sheet ps (nolock)
		on ig.Invoice_Group_Id = ps.Invoice_Group_Id
		and ig.is_deleted = 0
		and ps.is_deleted = 0
		and ig.Is_Sent_To_Accounting = 1
		and (@P_Invoice_Date_From is null or ig.pay_date  BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
		and (@P_Invoice_Group_From is null or ig.Invoice_Group_Id  BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
		and (@P_eor_id is null or ig.eor_Id = @P_Eor_Id)
		join capspay.tc_timecard_header tch (nolock)
		on ps.pay_sheet_id = tch.pay_sheet_id
		and tch.is_deleted = 0
		join capspay.eo_eor_employee ee  (nolock)
		on tch.Eor_Employee_Id = ee.Eor_Employee_Id
		and ee.is_deleted = 0
		join capspay.aa_employee_type et
		on ee.employee_type_id = et.employee_type_id
		and et.is_deleted = 0
		and et.employee_type != 'CORP'
		join CapsPay.vw_Tc_Other_Pay tco (nolock)
		on tch.timecard_header_id = tco.Timecard_Header_Id
		and tco.is_deleted = 0
		and tco.Is_Taxable = 1
		join capspay.pr_pay_type pt (nolock)
		on tco.pay_type_id = pt.pay_type_id
		and pt.is_deleted = 0
		join capspay.aa_eor eor (nolock)
		on eor.eor_id = ig.eor_id
		left join CapsPay.Tc_timecard_Header_adjustment tcha (nolock)
			ON tch.Timecard_Header_Id = tcha.Timecard_Header_Id
									AND tcha.is_deleted = 0
									AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
		left join capspay.Cl_Project_Location pl (nolock)
		on tch.Project_Location_Id = pl.Project_Location_Id
		left join capspay.Su_Location sloc (nolock)
		on tch.Location_Id = sloc.Location_Id

		UPDATE #t_details
		SET ee_tc_rows_needed = 
		CASE 
			WHEN pay_frequency = 'D' THEN 1
			WHEN pay_frequency = 'W' THEN 1
			WHEN pay_frequency = 'SM' THEN 2
			WHEN pay_frequency = 'M' THEN 4
			WHEN pay_frequency = 'SQ' THEN 6
			WHEN pay_frequency = 'Q' THEN 13
			WHEN pay_frequency = 'SA' THEN 26
			WHEN pay_frequency = 'A' THEN 52
			ELSE 1
		END;
		ALTER TABLE #t_details DROP COLUMN details_id;
		ALTER TABLE #t_details ADD details_id BIGINT IDENTITY(1,1);

		UPDATE d
		SET state_minimum_wage = minwage.min_wage,
			state_minimum_wage_effective = minwage.Effective_Date
		FROM #t_details d
		JOIN
		(
			select details.details_id, mwage.*
			from #t_details d
			JOIN
			(
				SELECT d.details_id, d.work_state, mwage.Location_Id, MAX(effective_date) effective_date
				from #t_details d
				join [CapsPay].[Hg_State_Min_Wage] mwage
				on d.work_state = mwage.state_code
				and mwage.is_deleted = 0
				and d.Work_Start_Date >= Effective_Date
				and d.location_id = mwage.Location_Id
				group by d.details_id, mwage.location_id, d.work_state
			) details
			ON d.details_id = details.details_id
			join [CapsPay].[Hg_State_Min_Wage] mwage
			on details.work_state = mwage.state_code
			and mwage.is_deleted = 0
			and details.effective_date = mwage.Effective_Date
			and details.location_id = mwage.Location_Id
			) minwage
			on d.details_id = minwage.details_id;



		UPDATE d
		SET state_minimum_wage = minwage.min_wage,
			state_minimum_wage_effective = minwage.Effective_Date
		FROM #t_details d
		JOIN
		(
			select details.details_id, mwage.*
			from #t_details d
			JOIN
			(
				SELECT d.details_id, d.work_state, mwage.Location_Id, MAX(effective_date) effective_date
				from #t_details d
				join [CapsPay].[Hg_State_Min_Wage] mwage
				on d.work_state = mwage.state_code
				and mwage.is_deleted = 0
				and d.Work_Start_Date >= Effective_Date
				and d.state_minimum_wage_effective IS NULL
				and mwage.Location_Id IS NULL
				group by d.details_id, mwage.location_id, d.work_state
			) details
			ON d.details_id = details.details_id
			join [CapsPay].[Hg_State_Min_Wage] mwage
			on details.work_state = mwage.state_code
			and mwage.is_deleted = 0
			AND mwage.Location_Id IS NULL
			and details.effective_date = mwage.Effective_Date
			) minwage
			on d.details_id = minwage.details_id;


		UPDATE d
		SET federal_minimum_wage = minwage.min_wage,
			federal_minimum_wage_effective = minwage.Effective_Date
		FROM #t_details d
		JOIN
		(
			select details.details_id, mwage.*
			from #t_details d
			JOIN
			(
				SELECT d.details_id, MAX(effective_date) effective_date
				from #t_details d
				join [CapsPay].[Hg_State_Min_Wage] mwage
				on mwage.state_code = 'FED'
				and mwage.is_deleted = 0
				and d.Work_Start_Date >= Effective_Date
				group by d.details_id
			) details
			ON d.details_id = details.details_id
			join [CapsPay].[Hg_State_Min_Wage] mwage
			on mwage.state_code = 'FED'
			and mwage.is_deleted = 0
			and details.effective_date = mwage.Effective_Date
			) minwage
		on d.details_id = minwage.details_id;

		UPDATE #t_details
		SET minimum_wage = CASE WHEN (ISNULL(state_minimum_wage, 0) > ISNULL(federal_minimum_wage, 0)) THEN ISNULL(state_minimum_wage, 0) ELSE ISNULL(federal_minimum_wage, 0) END;


		update #t_details
		SET g_hours =  (DATEDIFF(d, work_start_date, work_end_date) + 1) * 8
		where Work_Start_Date != work_end_date
		and g_hours = 1
		and Is_Regular_Pay = 1
		and source = 'tc_timecard_gross';

		update #t_details
		set g_hours = 8
		where pay_frequency = 'W'
		and rate_units = 'D'
		and Work_Start_Date = Work_End_Date
		and g_hours = 1
		and Is_Regular_Pay = 1
		and pay_type_description not like '%meal%'
		and pay_type_description not like '%travel%';

		update #t_details
		set g_hours = 40
		where pay_frequency = 'W'
		and rate_units = 'D'
		and Work_Start_Date = Work_End_Date
		and g_hours = 1
		and Is_Regular_Pay = 1
		and pay_type_description not like '%meal%'
		and pay_type_description not like '%travel%';

		update #t_details
		set g_hours = 173.33
		where pay_frequency = 'M'
		and rate_units = 'D'
		and Work_Start_Date = Work_End_Date
		and g_hours = 1
		and Is_Regular_Pay = 1
		and pay_type_description not like '%meal%'
		and pay_type_description not like '%travel%';


		update #t_details
		set g_hours = 86.67
		where pay_frequency = 'SM'
		and rate_units = 'D'
		and Work_Start_Date = Work_End_Date
		and g_hours = 1
		and Is_Regular_Pay = 1
		and pay_type_description not like '%meal%'
		and pay_type_description not like '%travel%';

		update #t_details
		set g_hours = 520
		where pay_frequency = 'Q'
		and rate_units = 'D'
		and Work_Start_Date = Work_End_Date
		and g_hours = 1
		and Is_Regular_Pay = 1
		and pay_type_description not like '%meal%'
		and pay_type_description not like '%travel%';


		update #t_details
		set g_hours = 520
		where pay_frequency = 'Q'
		and rate_units = 'D'
		and Work_Start_Date = Work_End_Date
		and g_hours = 1
		and Is_Regular_Pay = 1
		and pay_type_description not like '%meal%'
		and pay_type_description not like '%travel%';

		update #t_details
		set g_hours = 1040
		where pay_frequency = 'SA'
		and rate_units = 'D'
		and g_hours = 1
		and Is_Regular_Pay = 1
		and pay_type_description not like '%meal%'
		and pay_type_description not like '%travel%';

		update #t_details
		set g_hours = 2080
		where pay_frequency = 'A'
		and rate_units = 'D'
		and g_hours = 1
		and Is_Regular_Pay = 1
		and pay_type_description not like '%meal%'
		and pay_type_description not like '%travel%';

		update #t_details
		set regular_gross = G_Gross,
		regular_hours = G_Hours
		where Is_Regular_Pay = 1 and Is_Other_Pay = 0

		update #t_details
		set overtime_gross = G_Gross,
		overtime_hours = G_Hours
		where Is_Overtime_Pay = 1;

		update #t_details
		set vacation_gross = G_Gross,
		vacation_hours = G_Hours
		where Is_Vacation = 1;

		update #t_details
		set holiday_gross = G_Gross,
		holiday_hours = G_Hours
		where Is_Holiday = 1;

		update #t_details
		set Misc_gross = G_Gross,
		misc_hours = G_Hours
		where Is_Misc = 1 or Is_Other_Pay = 1;

		update #t_details
		set tips_gross = G_Gross,
		tips_hours = G_Hours,
		regular_gross = 0,
		regular_hours = 0,
		overtime_gross = 0,
		overtime_hours = 0
		where pay_type_description like '%tips%';

		update #t_details 
		SET work_start_index = DATEPART(dw, work_start_date),
		work_end_index = DATEPART(dw, work_end_date),
		pay_date_index = DATEPART(dw, pay_date);

		update #t_details
		set rectype = '221EMPLDAILYPAY';

		update #t_details
		set pay_period_start_date = dateadd(day, -(Pay_date_index - 1), Pay_Date),
		pay_period_end_date = dateadd(day, (7 - Pay_date_index), Pay_date),
		wage_start_date = dateadd(day, -(work_start_index - 1), Work_Start_Date),
		wage_end_date = dateadd(day, (7 - work_end_index), Work_End_Date);

		update #t_details
		set pay_period_start_date = wage_start_date,
		pay_period_end_date = wage_end_date;

		update d 
		set d.payfreq = '01'
		from #t_details d
		--join capspay.Eo_Eor_Employee ee
		--on d.Eor_Employee_Id = ee.Eor_Employee_Id
		where pay_frequency = 'A';

		update d 
		set d.payfreq = '02'
		from #t_details d
		--join capspay.Eo_Eor_Employee ee
		--on d.Eor_Employee_Id = ee.Eor_Employee_Id
		where pay_frequency = 'SA'


		update d 
		set d.payfreq = '09'
		from #t_details d
		--join capspay.Eo_Eor_Employee ee
		--on d.Eor_Employee_Id = ee.Eor_Employee_Id
		where pay_frequency = 'Q'

		update d 
		set d.payfreq = '04'
		from #t_details d
		--join capspay.Eo_Eor_Employee ee
		--on d.Eor_Employee_Id = ee.Eor_Employee_Id
		where pay_frequency = 'M'

		update d 
		set d.payfreq = '05'
		from #t_details d
		--join capspay.Eo_Eor_Employee ee
		--on d.Eor_Employee_Id = ee.Eor_Employee_Id
		where pay_frequency = 'SM'

		update d 
		set d.payfreq = '06'
		from #t_details d
		--join capspay.Eo_Eor_Employee ee
		--on d.Eor_Employee_Id = ee.Eor_Employee_Id
		where pay_frequency = 'BW'

		update d 
		set d.payfreq = '07'
		from #t_details d
		--join capspay.Eo_Eor_Employee ee
		--on d.Eor_Employee_Id = ee.Eor_Employee_Id
		where pay_frequency = 'W'

		update d 
		set d.payfreq = '08'
		from #t_details d
		--join capspay.Eo_Eor_Employee ee
		--on d.Eor_Employee_Id = ee.Eor_Employee_Id
		where pay_frequency = 'D'

		UPDATE d
		set d.suiacctnum = sui.State_Unemployment_Number
		from #t_details d
		join [CapsPay].[Aa_Eor_State] sui
		on d.work_state = sui.State
		and d.Eor_Id = sui.Eor_Id;

		UPDATE d
		set d.fein = REPLACE(eor.Fed_Id, '-', '')
		from #t_details d
		join [CapsPay].[Aa_eor] eor
		on d.Eor_Id = eor.eor_id;

		UPDATE d
		set d.inhousenum = 'C948'
		from #t_details d;

		UPDATE d
		set d.empl_id = '17679'
		from #t_details d
		where d.eor_id = 1;

		UPDATE d
		set d.empl_id = '17697'
		from #t_details d
		where d.eor_id = 3;

		UPDATE #t_details
		SET is_misc = 1,
		misc_gross = g_gross,
		misc_hours = g_hours
		WHERE Is_Regular_Pay = 0 and Is_Overtime_Pay = 0 and is_sick  = 0 and Is_Vacation = 0 and Is_Holiday = 0 and is_bonus = 0 and is_severence = 0 and is_pension = 0 and is_workers_comp = 0 and is_commission = 0 and is_wage_in_lieu_of_notice = 0 and is_tips = 0;

		UPDATE #t_details
		SET regular_hours = 8
		WHERE regular_hours = 1
		AND (regular_gross / 8) >= minimum_wage;

		SELECT distinct batch_id
		INTO #t_adj
		FROM capspay.Pr_Invoice_Group ig (nolock)
		join capspay.pr_invoice inv (nolock)
		on ig.Invoice_Group_Id = inv.Invoice_Group_Id
		and ig.is_deleted = 0
		and ig.Is_Sent_To_Accounting = 1
		and (@P_Invoice_Date_From is null or ig.pay_date  BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
		and (@P_Invoice_Group_From is null or ig.Invoice_Group_Id  BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
		and (@P_eor_id is null or ig.eor_Id = @P_Eor_Id)
		join capspay.pa_batch ba (nolock)
		on inv.invoice_id = ba.invoice_id
		and ba.is_deleted = 0
		and ba.batch_type IN ('Reissue-Checks');

		DELETE FROM #t_details WHERE batch_id in (SELECT batch_id FROM #t_adj);

		SELECT * INTO #t_agg FROM #t_details WHERE 1 = 2;
		
		ALTER TABLE #t_agg DROP COLUMN source, rate_units, details_id;

		insert into #t_agg
		(
		rectype, eor_id, Corp_Code, cocode, empl_id, fein, suiacctnum, wageperiodindicator, pay_date, 
		invoice_group_id, batch_id, Timecard_Header_Id, ssn, payfreq, work_state, work_country, Loc_Name,
		Work_Start_Date, Work_End_Date, g_gross, G_Hours, Is_Regular_Pay, Is_Other_Pay, Is_Overtime_Pay, Is_Vacation, Is_Holiday, Eor_Employee_Id, 
		inhousenum, is_sick, is_bonus, is_severence, is_pension, is_wage_in_lieu_of_notice, is_workers_comp, is_commission, 
		is_tips, is_misc, pay_type, wage_start_date, wage_end_date, pay_period_start_date, pay_period_end_date, 
		-- work_start_index, work_end_index, pay_date_index,
		regular_hours,
		regular_gross,
		overtime_hours,
		overtime_gross,
		vacation_hours,
		vacation_gross,
		holiday_hours,
		holiday_gross,
		sick_hours,
		sick_gross,
		bonus_hours,
		bonus_gross,
		severance_hours,
		severance_gross,
		pension_hours,
		pension_gross,
		wage_in_lieu_of_notice_hours,
		wage_in_lieu_of_notice_gross,
		workers_comp_hours,
		workers_comp_gross,
		commission_hours,
		commission_gross,
		tips_hours,
		tips_gross,
   	    misc_hours,
		misc_gross,
		pay_frequency
	    )
		select
		rectype, eor_id, Corp_Code, cocode, empl_id, fein, suiacctnum, wageperiodindicator, pay_date, 
		MAX(invoice_group_id), MAX(batch_id), MAX(Timecard_Header_Id), ssn, payfreq, work_state, work_country,  Loc_Name,
		MIN(Work_Start_Date), MAX(Work_End_Date), SUM(g_gross), SUM(G_Hours), (Is_Regular_Pay), (Is_Other_Pay), (Is_Overtime_Pay), (Is_Vacation), (Is_Holiday), Eor_Employee_Id, 
		inhousenum, (is_sick), (is_bonus), (is_severence), (is_pension), (is_wage_in_lieu_of_notice), (is_workers_comp), (is_commission), 
		(is_tips), (is_misc), MAX(pay_type), wage_start_date, wage_end_date, pay_period_start_date, pay_period_end_date, 
		-- work_start_index, work_end_index, pay_date_index,
		SUM(regular_hours),
		SUM(regular_gross),
		SUM(overtime_hours),
		SUM(overtime_gross),
		SUM(vacation_hours),
		SUM(vacation_gross),
		SUM(holiday_hours),
		SUM(holiday_gross),
		SUM(sick_hours),
		SUM(sick_gross),
		SUM(bonus_hours),
		SUM(bonus_gross),
		SUM(severance_hours),
		SUM(severance_gross),
		SUM(pension_hours),
		SUM(pension_gross),
		SUM(wage_in_lieu_of_notice_hours),
		SUM(wage_in_lieu_of_notice_gross),
		SUM(workers_comp_hours),
		SUM(workers_comp_gross),
		SUM(commission_hours),
		SUM(commission_gross),
		SUM(tips_hours),
		SUM(tips_gross),
   	    SUM(misc_hours),
		SUM(misc_gross),
		pay_frequency
		from #t_details d
		where d.payfreq = '08'
		group by 
		rectype, eor_id, Corp_Code, cocode, empl_id, fein, suiacctnum, wageperiodindicator, pay_date, 
		-- invoice_group_id, batch_id, Timecard_Header_Id, 
		ssn, payfreq, work_state, work_country, 
		Eor_Employee_Id, 
		inhousenum, 
		wage_start_date, wage_end_date, pay_period_start_date, pay_period_end_date, 
		work_start_index, work_end_index, pay_date_index, pay_frequency,
		(Is_Regular_Pay), (Is_Other_Pay), (Is_Overtime_Pay), (Is_Vacation), (Is_Holiday), 
		(is_sick), (is_bonus), (is_severence), (is_pension), (is_wage_in_lieu_of_notice), (is_workers_comp), (is_commission), 
		(is_tips), (is_misc),  Loc_Name

		insert into #t_agg
		(
		rectype, eor_id, Corp_Code, cocode, empl_id, fein, suiacctnum, wageperiodindicator, pay_date, 
		invoice_group_id, batch_id, Timecard_Header_Id, ssn, payfreq, work_state, work_country,  Loc_Name,
		Work_Start_Date, Work_End_Date, g_gross, G_Hours, Is_Regular_Pay, Is_Other_Pay, Is_Overtime_Pay, Is_Vacation, Is_Holiday, Eor_Employee_Id, 
		inhousenum, is_sick, is_bonus, is_severence, is_pension, is_wage_in_lieu_of_notice, is_workers_comp, is_commission, 
		is_tips, is_misc, pay_type, wage_start_date, wage_end_date, pay_period_start_date, pay_period_end_date, 
		-- work_start_index, work_end_index, pay_date_index,
		regular_hours,
		regular_gross,
		overtime_hours,
		overtime_gross,
		vacation_hours,
		vacation_gross,
		holiday_hours,
		holiday_gross,
		sick_hours,
		sick_gross,
		bonus_hours,
		bonus_gross,
		severance_hours,
		severance_gross,
		pension_hours,
		pension_gross,
		wage_in_lieu_of_notice_hours,
		wage_in_lieu_of_notice_gross,
		workers_comp_hours,
		workers_comp_gross,
		commission_hours,
		commission_gross,
		tips_hours,
		tips_gross,
   	    misc_hours,
		misc_gross,
		pay_frequency
	    )
		select
		rectype, eor_id, Corp_Code, cocode, empl_id, fein, suiacctnum, wageperiodindicator,MAX(pay_date), 
		MAX(invoice_group_id), MAX(batch_id), MAX(Timecard_Header_Id), ssn, payfreq, work_state, work_country,  Loc_Name,
		MIN(Work_Start_Date), MAX(Work_End_Date), SUM(g_gross), SUM(G_Hours), (Is_Regular_Pay), (Is_Other_Pay), (Is_Overtime_Pay), (Is_Vacation), (Is_Holiday), Eor_Employee_Id, 
		inhousenum, (is_sick), (is_bonus), (is_severence), (is_pension), (is_wage_in_lieu_of_notice), (is_workers_comp), (is_commission), 
		(is_tips), (is_misc), MAX(pay_type), wage_start_date, wage_end_date, pay_period_start_date, pay_period_end_date, 
		SUM(regular_hours),
		SUM(regular_gross),
		SUM(overtime_hours),
		SUM(overtime_gross),
		SUM(vacation_hours),
		SUM(vacation_gross),
		SUM(holiday_hours),
		SUM(holiday_gross),
		SUM(sick_hours),
		SUM(sick_gross),
		SUM(bonus_hours),
		SUM(bonus_gross),
		SUM(severance_hours),
		SUM(severance_gross),
		SUM(pension_hours),
		SUM(pension_gross),
		SUM(wage_in_lieu_of_notice_hours),
		SUM(wage_in_lieu_of_notice_gross),
		SUM(workers_comp_hours),
		SUM(workers_comp_gross),
		SUM(commission_hours),
		SUM(commission_gross),
		SUM(tips_hours),
		SUM(tips_gross),
   	    SUM(misc_hours),
		SUM(misc_gross),
		pay_frequency
		from #t_details d
		where d.payfreq != '08'
		group by 
		rectype, eor_id, Corp_Code, cocode, empl_id, fein, suiacctnum, wageperiodindicator, -- pay_date, 
		ssn, payfreq, work_state, work_country, 
		Eor_Employee_Id, 
		inhousenum, 
		wage_start_date, wage_end_date, pay_period_start_date, pay_period_end_date, pay_frequency, 
		(Is_Regular_Pay), (Is_Other_Pay), (Is_Overtime_Pay), (Is_Vacation), (Is_Holiday), 
		(is_sick), (is_bonus), (is_severence), (is_pension), (is_wage_in_lieu_of_notice), (is_workers_comp), (is_commission), 
		(is_tips), (is_misc),  Loc_Name;


		UPDATE #t_agg 
		SET pay_frequency = 'W'
		WHERE ISNULL(pay_frequency, '') = '';

		UPDATE #t_agg
		SET ee_tc_rows_needed = 
		CASE 
			WHEN pay_frequency = 'D' THEN 1
			WHEN pay_frequency = 'W' THEN 1
			WHEN pay_frequency = 'SM' THEN 2
			WHEN pay_frequency = 'M' THEN 4
			WHEN pay_frequency = 'SQ' THEN 6
			WHEN pay_frequency = 'Q' THEN 13
			WHEN pay_frequency = 'SA' THEN 26
			WHEN pay_frequency = 'A' THEN 52
			ELSE 1
		END;
						
		UPDATE a
		SET a.ee_tc_row_count = s.rec_count
		FROM #t_agg a
		JOIN (SELECT COUNT(*) AS rec_count, ssn, pay_frequency FROM #t_agg GROUP BY ssn, pay_frequency) s
		on a.ssn = s.ssn and a.pay_frequency = s.pay_frequency;

		UPDATE a
		SET update_flag = CASE WHEN (ee_tc_row_count < ee_tc_rows_needed) AND ee_tc_row_count = 1 THEN 'Y' ELSE 'N' END,
		recompute_flag = CASE WHEN (ee_tc_row_count < ee_tc_rows_needed) AND ee_tc_row_count = 1 THEN 'Y' ELSE 'N' END,
		new_row_flag = 'N',
		ee_row_index = 1,
		days_worked = DATEDIFF(day, work_start_date, work_end_date) + 1,
		weeks_worked = DATEDIFF(week, work_start_date, work_end_date) + 1
		FROM #t_agg a;

		ALTER TABLE #t_agg ADD t_agg_id BIGINT IDENTITY(1,1);
		UPDATE #t_agg SET parent_t_agg_id = t_agg_id;


		DECLARE @t_agg_id BIGINT, @ee_tc_row_count BIGINT, @ee_tc_rows_needed BIGINT, @i BIGINT;
		DECLARE C1 CURSOR FOR SELECT t_agg_id, ee_tc_row_count, weeks_worked FROM #t_agg WHERE update_flag = 'Y' ORDER BY t_agg_id;
		OPEN C1;
		FETCH NEXT FROM C1 INTO @t_agg_id, @ee_tc_row_count, @ee_tc_rows_needed;
		WHILE @@FETCH_STATUS = 0
		BEGIN
			SET @i = 2;
		    WHILE @i <= @ee_tc_rows_needed
			BEGIN
				INSERT INTO #t_agg
						   ([rectype]
						   ,[eor_id]
						   ,[Corp_Code]
						   ,[cocode]
						   ,[empl_id]
						   ,[fein]
						   ,[suiacctnum]
						   ,[wageperiodindicator]
						   ,[pay_date]
						   ,[invoice_group_id]
						   ,[batch_id]
						   ,[Timecard_Header_Id]
						   ,[ssn]
						   ,[payfreq]
						   ,[work_state]
						   ,[loc_name]
						   ,[work_country]
						   ,[Work_Start_Date]
						   ,[Work_End_Date]
						   ,[Eor_Employee_Id]
						   ,[inhousenum]
						   ,[g_gross]
						   ,[g_hours]
						   ,[Is_Regular_Pay]
						   ,[Is_Other_Pay]
						   ,[regular_hours]
						   ,[regular_gross]
						   ,[Is_overtime_pay]
						   ,[overtime_hours]
						   ,[overtime_gross]
						   ,[is_vacation]
						   ,[vacation_hours]
						   ,[vacation_gross]
						   ,[is_holiday]
						   ,[holiday_hours]
						   ,[holiday_gross]
						   ,[is_sick]
						   ,[sick_hours]
						   ,[sick_gross]
						   ,[is_bonus]
						   ,[bonus_hours]
						   ,[bonus_gross]
						   ,[is_severence]
						   ,[severance_hours]
						   ,[severance_gross]
						   ,[is_pension]
						   ,[pension_hours]
						   ,[pension_gross]
						   ,[is_wage_in_lieu_of_notice]
						   ,[wage_in_lieu_of_notice_hours]
						   ,[wage_in_lieu_of_notice_gross]
						   ,[is_workers_comp]
						   ,[workers_comp_hours]
						   ,[workers_comp_gross]
						   ,[is_commission]
						   ,[commission_hours]
						   ,[commission_gross]
						   ,[is_tips]
						   ,[tips_hours]
						   ,[tips_gross]
						   ,[is_misc]
						   ,[misc_hours]
						   ,[misc_gross]
						   ,[pay_type]
						   ,[wage_start_date]
						   ,[wage_end_date]
						   ,[pay_period_start_date]
						   ,[pay_period_end_date]
						   ,[work_start_index]
						   ,[work_end_index]
						   ,[pay_date_index]
						   ,[pay_type_description]
						   ,[pay_frequency]
						   ,[ee_tc_row_count]
						   ,[ee_tc_rows_needed]
						   ,[update_flag]
						   ,[recompute_flag]
						   ,[new_row_flag]
						   ,[ee_row_index]
						   ,[parent_t_agg_id]
						   ,[days_worked]
						   ,[weeks_worked])
				SELECT
							[rectype]
						   ,[eor_id]
						   ,[Corp_Code]
						   ,[cocode]
						   ,[empl_id]
						   ,[fein]
						   ,[suiacctnum]
						   ,[wageperiodindicator]
						   ,[pay_date]
						   ,[invoice_group_id]
						   ,[batch_id]
						   ,[Timecard_Header_Id]
						   ,[ssn]
						   ,[payfreq]
						   ,[work_state]
						   ,[Loc_Name]
						   ,[work_country]
						   ,[Work_Start_Date]
						   ,[Work_End_Date]
						   ,[Eor_Employee_Id]
						   ,[inhousenum]
						   ,[g_gross]
						   ,[g_hours]
						   ,[Is_Regular_Pay]
						   ,[Is_Other_Pay]
						   ,[regular_hours]
						   ,[regular_gross]
						   ,[Is_overtime_pay]
						   ,[overtime_hours]
						   ,[overtime_gross]
						   ,[is_vacation]
						   ,[vacation_hours]
						   ,[vacation_gross]
						   ,[is_holiday]
						   ,[holiday_hours]
						   ,[holiday_gross]
						   ,[is_sick]
						   ,[sick_hours]
						   ,[sick_gross]
						   ,[is_bonus]
						   ,[bonus_hours]
						   ,[bonus_gross]
						   ,[is_severence]
						   ,[severance_hours]
						   ,[severance_gross]
						   ,[is_pension]
						   ,[pension_hours]
						   ,[pension_gross]
						   ,[is_wage_in_lieu_of_notice]
						   ,[wage_in_lieu_of_notice_hours]
						   ,[wage_in_lieu_of_notice_gross]
						   ,[is_workers_comp]
						   ,[workers_comp_hours]
						   ,[workers_comp_gross]
						   ,[is_commission]
						   ,[commission_hours]
						   ,[commission_gross]
						   ,[is_tips]
						   ,[tips_hours]
						   ,[tips_gross]
						   ,[is_misc]
						   ,[misc_hours]
						   ,[misc_gross]
						   ,[pay_type]
						   ,[wage_start_date]
						   ,[wage_end_date]
						   ,[pay_period_start_date]
						   ,[pay_period_end_date]
						   ,[work_start_index]
						   ,[work_end_index]
						   ,[pay_date_index]
						   ,[pay_type_description]
						   ,[pay_frequency]
						   ,[ee_tc_row_count]
						   ,[ee_tc_rows_needed]
						   ,[update_flag]
						   ,[recompute_flag]
						   ,'Y'
						   ,@i
						   ,[parent_t_agg_id]
						   ,[days_worked]
						   ,[weeks_worked]
						   FROM #t_agg
						   WHERE t_agg_id =  @t_agg_id;
				SET @i = @i + 1
			END
			FETCH NEXT FROM C1 INTO @t_agg_id, @ee_tc_row_count, @ee_tc_rows_needed;
		END;
		CLOSE C1;
		DEALLOCATE C1;

		UPDATE #t_agg 
		SET wage_start_date = DATEADD(week, ee_row_index - 1, wage_start_date),
		pay_period_start_date = DATEADD(week, ee_row_index - 1, pay_period_start_date)
		WHERE update_flag = 'Y'
		AND recompute_flag = 'Y'
		AND ee_row_index != 1;

		UPDATE #t_agg 
		SET wage_end_date = DATEADD(d, 6, wage_start_date),
		pay_period_end_date = DATEADD(d, 6, pay_period_start_date)
		WHERE update_flag = 'Y'
		AND recompute_flag = 'Y';

		UPDATE #t_agg 
		SET regular_hours = regular_hours / weeks_worked,
		regular_gross = regular_gross / weeks_worked,
		overtime_hours = overtime_hours / weeks_worked,
		overtime_gross = overtime_gross / weeks_worked,
		vacation_hours = vacation_hours / weeks_worked,
		vacation_gross = vacation_gross / weeks_worked,
		holiday_hours = holiday_hours / weeks_worked,
		holiday_gross = holiday_gross / weeks_worked,
		sick_hours = sick_hours / weeks_worked,
		sick_gross = sick_gross / weeks_worked,
		bonus_hours = bonus_hours / weeks_worked,
		bonus_gross = bonus_gross / weeks_worked,
		severance_hours = severance_hours / weeks_worked,
		severance_gross = severance_gross / weeks_worked,
		pension_hours = pension_hours / weeks_worked,
		pension_gross = pension_gross / weeks_worked,
		wage_in_lieu_of_notice_hours = wage_in_lieu_of_notice_hours / weeks_worked,
		wage_in_lieu_of_notice_gross = wage_in_lieu_of_notice_gross / weeks_worked,
		workers_comp_hours = workers_comp_hours / weeks_worked,
		workers_comp_gross = workers_comp_gross / weeks_worked,
		commission_hours = commission_hours / weeks_worked,
		commission_gross = commission_gross / weeks_worked,
		tips_hours = tips_hours / weeks_worked,
		tips_gross = tips_gross / weeks_worked,
		misc_hours = misc_hours / weeks_worked,
		misc_gross = misc_gross / weeks_worked
		WHERE update_flag = 'Y'
		AND recompute_flag = 'Y';

		/* output results */
		select 
		concat('000HEADER',
		space(97),
		'02.00' , 
		CASE WHEN @p_eor_id = 3 then '17697' else '17679'  end, 
		'EMPLOYER' , 
		space(12),
		'I') as data_out , 1 as rec_num, '000000000' as ssn, @P_Invoice_Date_From as pay_date, @P_Invoice_Date_From as work_start_date
		union all
		select '999FOOTER' as data_out , 3 as rec_num, '999999999' as ssn, @P_Invoice_Date_From as pay_date, @P_Invoice_Date_From as work_start_date
		union all
		select
		concat(
		substring(CONCAT(rectype, SPACE(15)), 1, 15),
		substring(CONCAT(empl_id, SPACE(5)), 1, 5),
		space(11),
		substring(CONCAT(ssn, SPACE(9)), 1, 9),
		space(2),
		substring(CONCAT(cocode, SPACE(64)), 1, 64),
		space(12),
		substring(CONCAT(payfreq, SPACE(2)), 1, 2),
		substring(CONCAT(fein, SPACE(9)), 1, 9),
		space(6),
		substring(CONCAT(suiacctnum, SPACE(15)), 1, 15),
		substring(CONCAT(work_state, SPACE(2)), 1, 2),
		substring(concat(loc_name, space(20)), 1, 20),
		substring(CONCAT(work_country, SPACE(2)), 1, 2),
		space(11),
		format(pay_period_end_date, 'yyyyMMdd'),
		format(pay_period_start_date, 'yyyyMMdd'),
		format(pay_date, 'yyyyMMdd'),
		space(11),
		substring(CONCAT(inhousenum, SPACE(4)), 1, 4),
		-- substring(CONCAT(payfreq, SPACE(2)), 1, 2),
		case when payfreq = '08' then '08' else '07' end,
		case when payfreq != '08' then format(wage_end_date, 'yyyyMMdd') else SPACE(8) END,
		case when payfreq != '08' then format(wage_start_date, 'yyyyMMdd') else SPACE(8) END,
		case when payfreq = '08' then format(work_start_date, 'yyyyMMdd') else SPACE(8) END,
		substring(CONCAT(work_state, SPACE(2)), 1, 2),
		space(32),
		case when Is_Regular_Pay = 1 and is_other_pay = 0 then 'R' ELSE ' ' END,
		case when Is_Regular_Pay = 1 and is_other_pay = 0 then case when regular_gross < 0 then format(regular_gross, '0######.00') else format(regular_gross, '0#######.00')  end else  SPACE(11) end,
		case when Is_Regular_Pay = 1 and is_other_pay = 0 then case when regular_Hours < 0 then format(regular_Hours, '0###.00') else format(regular_Hours, '0####.00') end else SPACE(8) end,
		case when Is_Overtime_Pay = 1 then 'O' ELSE ' ' END,
		case when Is_Overtime_Pay = 1 then case when overtime_gross < 0 then format(overtime_gross, '0######.00') else format(overtime_gross, '0#######.00')  end else  SPACE(11) end,
		case when Is_Overtime_Pay = 1 then case when overtime_Hours < 0 then format(overtime_Hours, '0###.00') else format(overtime_Hours, '0####.00') end else SPACE(8) end,
		case when Is_Vacation = 1 then 'V' ELSE ' ' END,
		case when Is_Vacation = 1 then case when vacation_gross < 0 then format(vacation_gross, '0######.00') else format(vacation_gross, '0#######.00')  end else SPACE(11) end,
		case when Is_Vacation = 1 then case when vacation_Hours < 0 then format(vacation_Hours, '0###.00') else format(vacation_Hours, '0####.00')  end else SPACE(8) end,
		case when Is_Sick = 1 then 'S' ELSE ' ' END,
		case when Is_Sick = 1 then case when sick_gross < 0 then format(sick_gross, '0######.00') else format(sick_gross, '0#######.00')  end else  SPACE(11) end,
		case when Is_Sick = 1 then case when sick_Hours < 0 then format(sick_Hours, '0###.00') else format(sick_Hours, '0####.00') end else SPACE(8) end,
		case when Is_Holiday = 1 then 'H' ELSE ' ' END,
		case when Is_Holiday = 1 then case when holiday_gross < 0 then format(holiday_gross, '0######.00') else format(holiday_gross, '0#######.00') end else  SPACE(11) end,
		case when Is_Holiday = 1 then case when holiday_Hours < 0 then format(holiday_Hours, '0###.00') else format(holiday_Hours, '0####.00') end else SPACE(8) end,
		case when Is_Bonus = 1 then 'B' ELSE ' ' END,
		case when Is_Bonus = 1 then case when bonus_gross < 0 then format(bonus_gross, '0######.00') else format(bonus_gross, '0#######.00') end else  SPACE(11) end,
		case when is_Bonus = 1 then case when bonus_Hours < 0 then format(bonus_Hours, '0###.00') else format(bonus_Hours, '0####.00') end else SPACE(8) end,
		case when is_severence = 1 then 'E' ELSE ' ' END,
		case when is_severence = 1 then case when severance_gross < 0 then format(severance_gross, '0######.00') else format(severance_gross, '0#######.00') end  else  SPACE(11) end,
		case when is_severence = 1 then case when severance_Hours < 0 then format(severance_Hours, '0###.00') else format(severance_Hours, '0####.00') end else SPACE(8) end,
		case when is_pension = 1 then 'P' ELSE ' ' END,
		case when is_pension = 1 then case when pension_gross < 0 then format(pension_gross, '0######.00') else format(pension_gross, '0#######.00') end else  SPACE(11) end,
		case when is_pension = 1 then case when pension_Hours < 0 then format(pension_Hours, '0###.00') else format(pension_Hours, '0####.00') end else SPACE(8) end,
		case when is_wage_in_lieu_of_notice = 1 then 'W' ELSE ' ' END,
		case when is_wage_in_lieu_of_notice = 1 then case when wage_in_lieu_of_notice_gross < 0 then format(wage_in_lieu_of_notice_gross, '0######.00') else format(wage_in_lieu_of_notice_gross, '0#######.00') end else  SPACE(11) end,
		case when is_wage_in_lieu_of_notice = 1 then case when wage_in_lieu_of_notice_Hours < 0 then format(wage_in_lieu_of_notice_Hours, '0###.00') else format(wage_in_lieu_of_notice_Hours, '0####.00') end else SPACE(8) end,
		case when is_workers_comp = 1 then 'K' ELSE ' ' END,
		case when is_workers_comp = 1 then case when workers_comp_gross < 0 then format(workers_comp_gross, '0######.00') else format(workers_comp_gross, '0#######.00') end else  SPACE(11) end,
		case when is_workers_comp = 1 then case when workers_comp_Hours < 0 then format(workers_comp_Hours, '0###.00') else format(workers_comp_Hours, '0####.00') end else SPACE(8) end,
		case when is_commission = 1 then 'C' ELSE ' ' END,
		case when is_commission = 1 then case when commission_gross < 0 then format(commission_gross, '0#######.00') else format(commission_gross, '0#######.00') end else  SPACE(11) end,
		case when is_commission = 1 then case when commission_hours < 0 then format(commission_Hours, '0###.00') else format(commission_Hours, '0####.00') end else SPACE(8) end,
		case when is_tips = 1 then 'T' ELSE ' ' END,
		case when is_tips = 1 then case when tips_gross < 0 then format(tips_gross, '0######.00') else format(tips_gross, '0#######.00') end else  SPACE(11) end,
		case when is_tips = 1 then case when tips_hours < 0 then format(tips_Hours, '0###.00') else format(tips_Hours, '0####.00') end else SPACE(8) end,
		case when is_misc = 1 or is_other_pay = 1 then 'M' ELSE ' ' END,
		case when is_misc = 1 or is_other_pay = 1 then case when misc_gross < 0 then format(misc_gross, '0######.00') else format(misc_gross, '0#######.00') end else  SPACE(11) end,
		case when is_misc = 1 or is_other_pay = 1 then case when misc_hours < 0 then format(misc_Hours, '0###.00') else format(misc_Hours, '0####.00') end else SPACE(8) end
		) as data_out , 2 as recnum, ssn, pay_date, Work_Start_Date
		from #t_agg
		ORDER BY rec_num, ssn, pay_date, work_start_date;


		IF OBJECT_ID('tempdb..#t_agg') IS NOT NULL
			DROP TABLE #t_agg

		IF OBJECT_ID('tempdb..#t_details') IS NOT NULL
			DROP TABLE #t_details

		IF OBJECT_ID('tempdb..#t_adj') IS NOT NULL
			DROP TABLE #t_adj

END


