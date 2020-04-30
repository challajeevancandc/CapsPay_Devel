SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE #rp_equifax_msfff_uc_221 (

										   @P_Invoice_Group_From BIGINT,
                                           @P_Invoice_Group_To   BIGINT,
                                           @P_Invoice_Date_From  DATE='2020-04-19',
                                           @P_Invoice_Date_To    DATE='2020-04-25',
                                           @P_Rpt_Fmt            VARCHAR(50)='TXT',
                                           @P_User_Id            BIGINT=707,
                                           @P_Eor_Id             BIGINT=3
)
AS
BEGIN
/*
 EXEC #rp_equifax_msfff_uc_221 NULL, NULL,'2020-04-19','2020-04-25','TXT',707,1
*/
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


		select space(15) as rectype, ig.eor_id, eor.Corp_Code, 
		space(64) as cocode, space(5) as empl_id, space(11) as fein, 
		space(15) as suiacctnum, space(2) as wageperiodindicator, ps.pay_date, 
		ig.invoice_group_id, tch.batch_id, tch.Timecard_Header_Id, ps.ssn, 
		space(2) as payfreq, coalesce(pl.state, sloc.Loc_State) as work_state, 
		coalesce(pl.country, sloc.country) as work_country, tcg.Work_Start_Date, tcg.Work_End_Date, 
		ps.Eor_Employee_Id, space(4) as inhousenum, 
		tcg.g_gross, 
        tcg.g_hours
		g_hours,
		CONVERT(SMALLINT, pt.Is_Regular_Pay) AS Is_Regular_Pay, 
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
			CASE WHEN ps.Pay_Frequency = '' THEN NULL ELSE ps.pay_frequency END, 
			CASE WHEN tch.Pay_Freq = '' THEN NULL ELSE tch.pay_freq END, 
			CASE WHEN ee.Pay_Frequency = '' THEN NULL ELSE ee.pay_frequency END,
			'W'
		) AS pay_frequency,
		tch.rate_units,
		'tc_timecard_gross' AS source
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
		join capspay.tc_timecard_gross tcg (nolock)
		on tch.timecard_header_id = tcg.Timecard_Header_Id
		and tcg.is_deleted = 0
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
		ps.Eor_Employee_Id, space(4) as inhousenum, 
		tce.Expense_Amount, tce.Expense_Quantity, 
		convert(smallint, pt.Is_Regular_Pay) as is_regular_pay, 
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
		'tc_expense' AS source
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
		join capspay.tc_expense tce (nolock)
		on tch.timecard_header_id = tce.Timecard_Header_Id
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
		ps.Eor_Employee_Id, 
		space(4) as inhousenum, 
		tco.Other_Pay_Total_Gross, tco.Other_Pay_Quantity, 
		convert(smallint, pt.Is_Regular_Pay) as is_regular_pay, 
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
		'tc_other_pay' AS source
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
		join capspay.tc_other_pay tco (nolock)
		on tch.timecard_header_id = tco.Timecard_Header_Id
		and tco.is_deleted = 0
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
		where Is_Regular_Pay = 1;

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
		where Is_Misc = 1;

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
		ALTER TABLE #t_agg DROP COLUMN source, pay_frequency, rate_units;

		insert into #t_agg
		(
		rectype, eor_id, Corp_Code, cocode, empl_id, fein, suiacctnum, wageperiodindicator, pay_date, 
		invoice_group_id, batch_id, Timecard_Header_Id, ssn, payfreq, work_state, work_country, 
		Work_Start_Date, Work_End_Date, g_gross, G_Hours, Is_Regular_Pay, Is_Overtime_Pay, Is_Vacation, Is_Holiday, Eor_Employee_Id, 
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
		misc_gross
	    )
		select
		rectype, eor_id, Corp_Code, cocode, empl_id, fein, suiacctnum, wageperiodindicator, pay_date, 
		MAX(invoice_group_id), MAX(batch_id), MAX(Timecard_Header_Id), ssn, payfreq, work_state, work_country, 
		MIN(Work_Start_Date), MAX(Work_End_Date), SUM(g_gross), SUM(G_Hours), MAX(Is_Regular_Pay), MAX(Is_Overtime_Pay), MAX(Is_Vacation), MAX(Is_Holiday), Eor_Employee_Id, 
		inhousenum, MAX(is_sick), MAX(is_bonus), MAX(is_severence), MAX(is_pension), MAX(is_wage_in_lieu_of_notice), MAX(is_workers_comp), MAX(is_commission), 
		MAX(is_tips), MAX(is_misc), MAX(pay_type), wage_start_date, wage_end_date, pay_period_start_date, pay_period_end_date, 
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
		SUM(misc_gross)
		from #t_details d
		where d.payfreq = '08'
		group by 
		rectype, eor_id, Corp_Code, cocode, empl_id, fein, suiacctnum, wageperiodindicator, pay_date, 
		-- invoice_group_id, batch_id, Timecard_Header_Id, 
		ssn, payfreq, work_state, work_country, 
		Eor_Employee_Id, 
		inhousenum, 
		wage_start_date, wage_end_date, pay_period_start_date, pay_period_end_date, 
		work_start_index, work_end_index, pay_date_index;

		insert into #t_agg
		(
		rectype, eor_id, Corp_Code, cocode, empl_id, fein, suiacctnum, wageperiodindicator, pay_date, 
		invoice_group_id, batch_id, Timecard_Header_Id, ssn, payfreq, work_state, work_country, 
		Work_Start_Date, Work_End_Date, g_gross, G_Hours, Is_Regular_Pay, Is_Overtime_Pay, Is_Vacation, Is_Holiday, Eor_Employee_Id, 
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
		misc_gross

	    )
		select
		rectype, eor_id, Corp_Code, cocode, empl_id, fein, suiacctnum, wageperiodindicator,MAX(pay_date), 
		MAX(invoice_group_id), MAX(batch_id), MAX(Timecard_Header_Id), ssn, payfreq, work_state, work_country, 
		MIN(Work_Start_Date), MAX(Work_End_Date), SUM(g_gross), SUM(G_Hours), MAX(Is_Regular_Pay), MAX(Is_Overtime_Pay), MAX(Is_Vacation), MAX(Is_Holiday), Eor_Employee_Id, 
		inhousenum, MAX(is_sick), MAX(is_bonus), MAX(is_severence), MAX(is_pension), MAX(is_wage_in_lieu_of_notice), MAX(is_workers_comp), MAX(is_commission), 
		MAX(is_tips), MAX(is_misc), MAX(pay_type), wage_start_date, wage_end_date, pay_period_start_date, pay_period_end_date, 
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
		SUM(misc_gross)
		from #t_details d
		where d.payfreq != '08'
		group by 
		rectype, eor_id, Corp_Code, cocode, empl_id, fein, suiacctnum, wageperiodindicator, -- pay_date, 
		-- invoice_group_id, batch_id, Timecard_Header_Id, 
		ssn, payfreq, work_state, work_country, 
		Eor_Employee_Id, 
		inhousenum, 
		wage_start_date, wage_end_date, pay_period_start_date, pay_period_end_date;
		-- work_start_index, work_end_index, pay_date_index;

		select 
		concat('000HEADER',
		space(97),
		'02.00' , 
		CASE WHEN @p_eor_id = 3 then '17697' else '17679'  end, 
		'EMPLOYER' , 
		space(12),
		'I') as data_out, 1 as rec_num, '000000000' as ssn, @P_Invoice_Date_From as pay_date, @P_Invoice_Date_From as work_start_date
		union all
		select '999FOOTER' as data_out, 3 as rec_num, '999999999' as ssn, @P_Invoice_Date_From as pay_date, @P_Invoice_Date_From as work_start_date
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
		substring(concat(work_state, space(20)), 1, 20),
		substring(CONCAT(work_country, SPACE(2)), 1, 2),
		space(11),
		format(pay_period_end_date, 'yyyyMMdd'),
		format(pay_period_start_date, 'yyyyMMdd'),
		format(pay_date, 'yyyyMMdd'),
		space(11),
		substring(CONCAT(inhousenum, SPACE(4)), 1, 4),
		substring(CONCAT(payfreq, SPACE(2)), 1, 2),
		case when payfreq != '08' then format(wage_end_date, 'yyyyMMdd') else SPACE(8) END,
		case when payfreq != '08' then format(wage_start_date, 'yyyyMMdd') else SPACE(8) END,
		case when payfreq = '08' then format(work_start_date, 'yyyyMMdd') else SPACE(8) END,
		substring(CONCAT(work_state, SPACE(2)), 1, 2),
		space(32),
		case when Is_Regular_Pay = 1 then 'R' ELSE ' ' END,
		case when Is_Regular_Pay = 1 then format(regular_gross, '0#######.00') else  SPACE(11) end,
		case when Is_Regular_Pay = 1 then format(regular_Hours, '0####.00') else SPACE(8) end,
		case when Is_Overtime_Pay = 1 then 'O' ELSE ' ' END,
		case when Is_Overtime_Pay = 1 then format(overtime_gross, '0#######.00') else  SPACE(11) end,
		case when Is_Overtime_Pay = 1 then format(overtime_Hours, '0####.00') else SPACE(8) end,
		case when Is_Vacation = 1 then 'V' ELSE ' ' END,
		case when Is_Vacation = 1 then format(vacation_gross, '0#######.00') else SPACE(11) end,
		case when Is_Vacation = 1 then format(vacation_Hours, '0####.00') else SPACE(8) end,
		case when Is_Sick = 1 then 'S' ELSE ' ' END,
		case when Is_Sick = 1 then format(sick_gross, '0#######.00') else  SPACE(11) end,
		case when Is_Sick = 1 then format(sick_Hours, '0####.00') else SPACE(8) end,
		case when Is_Holiday = 1 then 'H' ELSE ' ' END,
		case when Is_Holiday = 1 then format(holiday_gross, '0#######.00') else  SPACE(11) end,
		case when Is_Holiday = 1 then format(holiday_Hours, '0####.00') else SPACE(8) end,
		case when Is_Bonus = 1 then 'B' ELSE ' ' END,
		case when Is_Bonus = 1 then format(bonus_gross, '0#######.00') else  SPACE(11) end,
		case when is_Bonus = 1 then format(bonus_Hours, '0####.00') else SPACE(8) end,
		case when is_severence = 1 then 'E' ELSE ' ' END,
		case when is_severence = 1 then format(severance_gross, '0#######.00') else  SPACE(11) end,
		case when is_severence = 1 then format(severance_Hours, '0####.00') else SPACE(8) end,
		case when is_pension = 1 then 'P' ELSE ' ' END,
		case when is_pension = 1 then format(pension_gross, '0#######.00') else  SPACE(11) end,
		case when is_pension = 1 then format(pension_Hours, '0####.00') else SPACE(8) end,
		case when is_wage_in_lieu_of_notice = 1 then 'W' ELSE ' ' END,
		case when is_wage_in_lieu_of_notice = 1 then format(wage_in_lieu_of_notice_gross, '0#######.00') else  SPACE(11) end,
		case when is_wage_in_lieu_of_notice = 1 then format(wage_in_lieu_of_notice_Hours, '0####.00') else SPACE(8) end,
		case when is_workers_comp = 1 then 'K' ELSE ' ' END,
		case when is_workers_comp = 1 then format(workers_comp_gross, '0#######.00') else  SPACE(11) end,
		case when is_workers_comp = 1 then format(workers_comp_Hours, '0####.00') else SPACE(8) end,
		case when is_commission = 1 then 'C' ELSE ' ' END,
		case when is_commission = 1 then format(commission_gross, '0#######.00') else  SPACE(11) end,
		case when is_commission = 1 then format(commission_Hours, '0####.00') else SPACE(8) end,
		case when is_tips = 1 then 'T' ELSE ' ' END,
		case when is_tips = 1 then format(tips_gross, '0#######.00') else  SPACE(11) end,
		case when is_tips = 1 then format(tips_Hours, '0####.00') else SPACE(8) end,
		case when is_misc = 1 then 'M' ELSE ' ' END,
		case when is_misc = 1 then format(misc_gross, '0#######.00') else  SPACE(11) end,
		case when is_misc = 1 then format(misc_Hours, '0####.00') else SPACE(8) end
		) as data_out, 2 as recnum, ssn, pay_date, Work_Start_Date
		from #t_agg
		ORDER BY rec_num, ssn, pay_date, work_start_date;



		IF OBJECT_ID('tempdb..#t_agg') IS NOT NULL
			DROP TABLE #t_agg

		IF OBJECT_ID('tempdb..#t_details') IS NOT NULL
			DROP TABLE #t_details

		IF OBJECT_ID('tempdb..#t_adj') IS NOT NULL
			DROP TABLE #t_adj
END


