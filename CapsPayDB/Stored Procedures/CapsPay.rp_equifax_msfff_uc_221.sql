SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [CapsPay].[rp_equifax_msfff_uc_221] (@P_Invoice_Group_From BIGINT,
                                           @P_Invoice_Group_To   BIGINT,
                                           @P_Invoice_Date_From  DATE='2020-02-03',
                                           @P_Invoice_Date_To    DATE='2020-02-03',
                                           @P_Rpt_Fmt            VARCHAR(50)='TXT',
                                           @P_User_Id            BIGINT=707,
                                           @P_Eor_Id             BIGINT=1
)
AS
BEGIN
/*
 EXEC [CapsPay].[rp_equifax_msfff_uc_221] NULL, NULL,'2020-02-03','2020-02-03','TXT',707,1
*/
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		IF OBJECT_ID('tempdb..#t_details') IS NOT NULL
		DROP TABLE #t_details

		IF OBJECT_ID('tempdb..#t_adj') IS NOT NULL
		DROP TABLE #t_adj

		IF @P_Invoice_Date_To IS NULL AND @P_Invoice_Date_From IS NOT NULL
			SET @P_Invoice_Date_To = @P_Invoice_Date_From;

		IF @P_Invoice_Group_To IS NULL AND @P_Invoice_Group_From IS NOT NULL
			SET @P_Invoice_Group_To = @P_Invoice_Group_From;


		select distinct space(15) as rectype, ig.eor_id, eor.Corp_Code, space(64) as cocode, space(5) as empl_id, space(11) as fein, space(15) as suiacctnum, space(2) as wageperiodindicator, ps.pay_date, ig.invoice_group_id, tch.batch_id, tch.Timecard_Header_Id, ps.ssn, space(2) as payfreq, coalesce(pl.state, sloc.Loc_State) as work_state, coalesce(pl.country, sloc.country) as work_country, tcg.Work_Start_Date, tcg.Work_End_Date, tcg.g_gross, tcg.G_Hours, pt.Is_Regular_Pay, pt.Is_Overtime_Pay, pt.Is_Vacation, pt.Is_Holiday, ps.Eor_Employee_Id, space(4) as inhousenum, 0 as is_sick, 0 as is_bonus, 0 as is_severence, 0 as is_pension, 0 as is_wage_in_lieu_of_notice, 0 as is_workers_comp, 0 as is_commission, 0 as is_tips, 0 as is_misc, pt.pay_type, CONVERT(date, null) as wage_start_date, CONVERT(date, null) as wage_end_date, CONVERT(date, null) as pay_period_start_date, CONVERT(date, null) as pay_period_end_date, CONVERT(INT, 0) AS work_start_index, CONVERT(INT, 0) AS work_end_index, CONVERT(INT, 0) AS pay_date_index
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
		join capspay.tc_timecard_gross tcg (nolock)
		on tch.timecard_header_id = tcg.Timecard_Header_Id
		and tcg.is_deleted = 0
		join capspay.pr_pay_type pt (nolock)
		on tcg.pay_type_id = pt.pay_type_id
		and pt.is_deleted = 0
		join capspay.aa_eor eor (nolock)
		on eor.eor_id = ig.eor_id
		left join capspay.Cl_Project_Location pl (nolock)
		on tcg.Project_Location_Id = pl.Project_Location_Id
		left join capspay.Su_Location sloc (nolock)
		on tcg.Location_Id = sloc.Location_Id
		union all
		select distinct space(15) as rectype, ig.eor_id, eor.Corp_Code, space(64) as cocode, space(5) as empl_id, space(9) as fein, space(15) as suiacctnum,  space(2) as wageperiodindicator,  ps.pay_date, ig.invoice_group_id, tch.batch_id, tch.Timecard_Header_Id, ps.ssn, space(2) as payfreq, coalesce(pl.state, sloc.Loc_State) as work_state, coalesce(pl.country, sloc.country) as work_country, tce.Expense_Date as work_start_date, tce.Expense_Date as work_end_date, tce.Expense_Amount, tce.Expense_Quantity, pt.Is_Regular_Pay, pt.Is_Overtime_Pay, pt.Is_Vacation, pt.Is_Holiday, ps.Eor_Employee_Id, space(4) as inhousenum, 0 as is_sick, 0 as is_bonus, 0 as is_severence, 0 as is_pension, 0 as is_wage_in_lieu_of_notice, 0 as is_workers_comp, 0 as is_commission, 0 as is_tips, 0 as is_misc, pt.pay_type, CONVERT(date, null) as wage_start_date, CONVERT(date, null) as wage_end_date, CONVERT(date, null) as pay_period_start_date, CONVERT(date, null) as pay_period_end_date, CONVERT(INT, 0) AS work_start_index, CONVERT(INT, 0) AS work_end_index, CONVERT(INT, 0) AS pay_date_index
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
		join capspay.tc_expense tce (nolock)
		on tch.timecard_header_id = tce.Timecard_Header_Id
		and tce.is_deleted = 0
		join capspay.pr_pay_type pt (nolock)
		on tce.pay_type_id = pt.pay_type_id
		and pt.is_deleted = 0
		join capspay.aa_eor eor (nolock)
		on eor.eor_id = ig.eor_id
		left join capspay.Cl_Project_Location pl (nolock)
		on tce.Project_Location_Id = pl.Project_Location_Id
		left join capspay.Su_Location sloc (nolock)
		on tce.Location_Id = sloc.Location_Id
		union all
		select distinct space(15) as rectype, ig.eor_id, eor.Corp_Code, space(64) as cocode, space(5) as empl_id, space(9) as fein, space(15) as suiacctnum, space(2) as wageperiodindicator, ps.pay_date, ig.invoice_group_id, tch.batch_id, tch.Timecard_Header_Id, ps.ssn, space(2) as payfreq, coalesce(pl.state, sloc.Loc_State) as work_state, coalesce(pl.country, sloc.country) as work_country, tco.Other_Pay_Date as work_start_date, tco.Other_Pay_Date as work_end_date, tco.Other_Pay_Total_Gross, tco.Other_Pay_Quantity, pt.Is_Regular_Pay, pt.Is_Overtime_Pay, pt.Is_Vacation, pt.Is_Holiday, ps.Eor_Employee_Id, space(4) as inhousenum, 0 as is_sick, 0 as is_bonus, 0 as is_severence, 0 as is_pension, 0 as is_wage_in_lieu_of_notice, 0 as is_workers_comp, 0 as is_commission, 0 as is_tips, 0 as is_misc, pt.pay_type, CONVERT(date, null) as wage_start_date, CONVERT(date, null) as wage_end_date, CONVERT(date, null) as pay_period_start_date, CONVERT(date, null) as pay_period_end_date, CONVERT(INT, 0) AS work_start_index, CONVERT(INT, 0) AS work_end_index, CONVERT(INT, 0) AS pay_date_index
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
		join capspay.tc_other_pay tco (nolock)
		on tch.timecard_header_id = tco.Timecard_Header_Id
		and tco.is_deleted = 0
		join capspay.pr_pay_type pt (nolock)
		on tco.pay_type_id = pt.pay_type_id
		and pt.is_deleted = 0
		join capspay.aa_eor eor (nolock)
		on eor.eor_id = ig.eor_id
		left join capspay.Cl_Project_Location pl (nolock)
		on tch.Project_Location_Id = pl.Project_Location_Id
		left join capspay.Su_Location sloc (nolock)
		on tch.Location_Id = sloc.Location_Id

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


		update d 
		set d.payfreq = '01'
		from #t_details d
		join capspay.Eo_Eor_Employee ee
		on d.Eor_Employee_Id = ee.Eor_Employee_Id
		where ee.pay_frequency = 'A';

		update d 
		set d.payfreq = '02'
		from #t_details d
		join capspay.Eo_Eor_Employee ee
		on d.Eor_Employee_Id = ee.Eor_Employee_Id
		where ee.pay_frequency = 'SA'

		update d 
		set d.payfreq = '04'
		from #t_details d
		join capspay.Eo_Eor_Employee ee
		on d.Eor_Employee_Id = ee.Eor_Employee_Id
		where ee.pay_frequency = 'M'

		update d 
		set d.payfreq = '05'
		from #t_details d
		join capspay.Eo_Eor_Employee ee
		on d.Eor_Employee_Id = ee.Eor_Employee_Id
		where ee.pay_frequency = 'SM'

		update d 
		set d.payfreq = '06'
		from #t_details d
		join capspay.Eo_Eor_Employee ee
		on d.Eor_Employee_Id = ee.Eor_Employee_Id
		where ee.pay_frequency = 'BW'

		update d 
		set d.payfreq = '07'
		from #t_details d
		join capspay.Eo_Eor_Employee ee
		on d.Eor_Employee_Id = ee.Eor_Employee_Id
		where ee.pay_frequency = 'W'

		update d 
		set d.payfreq = '08'
		from #t_details d
		join capspay.Eo_Eor_Employee ee
		on d.Eor_Employee_Id = ee.Eor_Employee_Id
		where ee.pay_frequency = 'D'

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
		set d.empl_id = '17679'
		from #t_details d
		where d.eor_id = 1;

		UPDATE d
		set d.empl_id = '17697'
		from #t_details d
		where d.eor_id = 3;

		UPDATE #t_details
		SET is_misc = 1
		WHERE Is_Regular_Pay = 0 and Is_Overtime_Pay = 0 and is_sick  = 0 and Is_Vacation = 0 and Is_Holiday = 0 and is_bonus = 0 and is_severence = 0 and is_pension = 0 and is_workers_comp = 0 and is_commission = 0 and is_wage_in_lieu_of_notice = 0;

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
		and ba.batch_type IN ('Adjustment', 'Reissue-Checks');

		DELETE FROM #t_details WHERE batch_id in (SELECT batch_id FROM #t_adj);

		select 
		concat('000HEADER',
		space(97),
		'02.00' , 
		CASE WHEN @p_eor_id = 3 then '17697' else '17679'  end, 
		'EMPLOYER' , 
		space(12),
		'I') as data_out, 1 as rec_num
		union all
		select '999FOOTER' as data_out, 3 as rec_num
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
		case when Is_Regular_Pay = 1 then format(g_gross, '0#######.00') else  SPACE(11) end,
		case when Is_Regular_Pay = 1 then format(G_Hours, '0####.00') else SPACE(8) end,
		case when Is_Overtime_Pay = 1 then 'O' ELSE ' ' END,
		case when Is_Overtime_Pay = 1 then format(g_gross, '0#######.00') else  SPACE(11) end,
		case when Is_Overtime_Pay = 1 then format(G_Hours, '0####.00') else SPACE(8) end,
		case when Is_Vacation = 1 then 'V' ELSE ' ' END,
		case when Is_Vacation = 1 then format(g_gross, '0#######.00') else SPACE(11) end,
		case when Is_Vacation = 1 then format(G_Hours, '0####.00') else SPACE(8) end,
		case when Is_Sick = 1 then 'S' ELSE ' ' END,
		case when Is_Sick = 1 then format(g_gross, '0#######.00') else  SPACE(11) end,
		case when Is_Sick = 1 then format(G_Hours, '0####.00') else SPACE(8) end,
		case when Is_Holiday = 1 then 'H' ELSE ' ' END,
		case when Is_Holiday = 1 then format(g_gross, '0#######.00') else  SPACE(11) end,
		case when Is_Holiday = 1 then format(G_Hours, '0####.00') else SPACE(8) end,
		case when Is_Bonus = 1 then 'B' ELSE ' ' END,
		case when Is_Bonus = 1 then format(g_gross, '0#######.00') else  SPACE(11) end,
		case when is_Bonus = 1 then format(G_Hours, '0####.00') else SPACE(8) end,
		case when is_severence = 1 then 'E' ELSE ' ' END,
		case when is_severence = 1 then format(g_gross, '0#######.00') else  SPACE(11) end,
		case when is_severence = 1 then format(G_Hours, '0####.00') else SPACE(8) end,
		case when is_pension = 1 then 'P' ELSE ' ' END,
		case when is_pension = 1 then format(g_gross, '0#######.00') else  SPACE(11) end,
		case when is_pension = 1 then format(G_Hours, '0####.00') else SPACE(8) end,
		case when is_wage_in_lieu_of_notice = 1 then 'W' ELSE ' ' END,
		case when is_wage_in_lieu_of_notice = 1 then format(g_gross, '0#######.00') else  SPACE(11) end,
		case when is_wage_in_lieu_of_notice = 1 then format(G_Hours, '0####.00') else SPACE(8) end,
		case when is_workers_comp = 1 then 'K' ELSE ' ' END,
		case when is_workers_comp = 1 then format(g_gross, '0#######.00') else  SPACE(11) end,
		case when is_workers_comp = 1 then format(G_Hours, '0####.00') else SPACE(8) end,
		case when is_commission = 1 then 'C' ELSE ' ' END,
		case when is_commission = 1 then format(g_gross, '0#######.00') else  SPACE(11) end,
		case when is_commission = 1 then format(G_Hours, '0####.00') else SPACE(8) end,
		case when is_tips = 1 then 'T' ELSE ' ' END,
		case when is_tips = 1 then format(g_gross, '0#######.00') else  SPACE(11) end,
		case when is_tips = 1 then format(G_Hours, '0####.00') else SPACE(8) end,
		case when is_misc = 1 then 'M' ELSE ' ' END,
		case when is_misc = 1 then format(g_gross, '0#######.00') else  SPACE(11) end,
		case when is_misc = 1 then format(G_Hours, '0####.00') else SPACE(8) end
		)as data_out, 2 as recnum
		from #t_details
		ORDER BY rec_num;

		IF OBJECT_ID('tempdb..#t_details') IS NOT NULL
		DROP TABLE #t_details

		IF OBJECT_ID('tempdb..#t_adj') IS NOT NULL
		DROP TABLE #t_adj
END
