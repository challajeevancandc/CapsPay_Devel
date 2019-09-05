declare @P_Check_number INT = null, @P_Start_Date DATE = '2018-01-01', @P_End_Date DATE = '2018-12-31', @P_Batch_Id BIGINT = null, @P_Invoice_Group_Id BIGINT = null, @P_Fix_Bad_Checks BIT = 1, @P_Show_List BIT = 1, @P_User_Id INT = 707;

SET Nocount ON;
SET TRANSACTION Isolation Level READ Uncommitted;


IF OBJECT_ID('tempdb..#check_list') IS NOT NULL
       DROP TABLE #check_list;

IF OBJECT_ID('tempdb..#tc_gross') IS NOT NULL
       DROP TABLE #tc_gross;

IF OBJECT_ID('tempdb..#nontax_state_gross') IS NOT NULL
	   DROP TABLE #nontax_state_gross

IF OBJECT_ID('tempdb..#state_tax') IS NOT NULL
       DROP TABLE #state_tax;

IF OBJECT_ID('tempdb..#create_new_list') IS NOT NULL
	   DROP TABLE #create_new_list

IF OBJECT_ID('tempdb..#t_ps_eor_tax') IS NOT NULL
	   DROP TABLE #t_ps_eor_tax

IF OBJECT_ID('tempdb..#t_geocodes') IS NOT NULL
	   DROP TABLE #t_geocodes

IF OBJECT_ID('tempdb..#nontax_state_gross_list') IS NOT NULL
	   DROP TABLE #nontax_state_gross_list

	   
select distinct eor.corp_code, 
	ig.invoice_group_id, 
	tch.batch_id, 
	ps.pay_sheet_id, 
	ig.pay_date, 
	ps.last_name,
	ps.first_name,
	ps.ssn,
	ps.eor_employee_id,
	et.employee_type,
	coalesce(ps.check_number, chk.check_number) as check_number, 
	tch.timecard_header_id, tch.location_id, sloc.Loc_State as work_location, addr.State as resident_state, 
	CONVERT(BIGINT, 0) AS work_state_count,
	CONVERT(BIGINT, 0) AS work_location_count,
	CONVERT(BIGINT, 0) AS copy_ps_eor_tax_id,
	CONVERT(CHAR(2), SPACE(2)) AS copy_ps_eor_tax_state,
	CONVERT(DECIMAL(18, 2), 0.00) AS federal_tax_wage,
	CONVERT(DECIMAL(18, 2), 0.00) AS total_state_tax_wage,
	CONVERT(DECIMAL(18, 2), 0.00) AS resident_state_tax_wage,
	CONVERT(DECIMAL(18, 2), 0.00) AS nontax_state_tax_wage,
	CONVERT(DECIMAL(18, 2), 0.00) AS total_tc_earnings,
	CONVERT(DECIMAL(18, 2), 0.00) AS resident_state_tc_earnings,
	CONVERT(DECIMAL(18, 2), 0.00) AS nontax_state_tc_earnings,
	CONVERT(DECIMAL(18, 2), 0.00) AS pretax_deductions,
	CONVERT(DECIMAL(18, 2), 0.00) AS fed_state_wage_diff,
	CONVERT(DECIMAL(18, 2), 0.00) AS resident_wage_adjustment
into #check_list
from capspay.pr_invoice_group ig 
join capspay.ps_pay_sheet ps
on ig.invoice_group_id = ps.Invoice_Group_Id
and ig.is_deleted  = 0
and ps.is_deleted = 0
and ig.Is_Sent_To_Accounting = 1
and (@P_Start_Date IS NULL OR (ig.pay_date BETWEEN @P_Start_Date AND @P_End_Date))
and (@P_Invoice_Group_Id IS NULL OR (ig.Invoice_Group_Id = @P_Invoice_Group_Id))
JOIN capspay.Aa_Employee_Type et
ON ps.Employee_Type_Id = et.Employee_Type_Id
and et.is_deleted = 0
join capspay.aa_eor eor
on ig.Eor_Id = eor.Eor_Id
and eor.is_deleted = 0
join capspay.tc_timecard_header tch
on ps.pay_sheet_id = tch.pay_sheet_id
and tch.is_deleted = 0
and (@P_Batch_Id IS NULL OR (tch.Batch_Id = @P_Batch_Id))
join capspay.ps_payment chk
on chk.pay_sheet_id = ps.pay_sheet_id
and chk.is_deleted = 0
AND (@P_Check_Number IS NULL OR @P_Check_number = COALESCE(ps.check_number, chk.check_number))
join capspay.su_location sloc
on tch.Location_Id = sloc.Location_Id
and sloc.is_deleted = 0
left join capspay.Eo_Eor_Employee_Address addr
on ps.Eor_Employee_Address_Res_Id = addr.Eor_Employee_Address_Id



SELECT timecard_header_id, work_state, loc_code, SUM(g_gross) g_gross
INTO #tc_gross
FROM
(
select tch.Timecard_Header_Id, COALESCE(sloc.loc_state, tcg.work_state) as work_State, COALESCE(sloc.loc_code, tcg.work_state) as loc_code, SUM(tcg.g_gross) g_gross
from #check_list tch
join capspay.tc_timecard_gross tcg
on tch.timecard_header_id = tcg.timecard_header_id
and tcg.is_deleted = 0
join capspay.su_location sloc
on sloc.Location_Id = coalesce(tcg.Location_Id, tch.location_id)
and sloc.is_deleted = 0
JOIN capspay.pr_pay_type pt 
on tcg.pay_type_id = pt.pay_type_id
and pt.is_deleted = 0
and pt.Is_Taxable=1
group by tch.Timecard_Header_Id, COALESCE(sloc.loc_state, tcg.work_state), COALESCE(sloc.loc_code, tcg.work_state)
union all
select tch.Timecard_Header_Id, COALESCE(tco.Work_State, sloc.loc_state) work_state, COALESCE(sloc.loc_code, tco.work_state) as loc_code, SUM(tco.Other_Pay_Total_Gross) g_gross
from #check_list tch
join capspay.Tc_Other_Pay tco
on tch.timecard_header_id = tco.timecard_header_id
and tco.is_deleted = 0
join capspay.Su_Location sloc
on sloc.Location_Id = tch.location_id
and sloc.is_deleted = 0
JOIN capspay.pr_pay_type pt 
on tco.pay_type_id = pt.pay_type_id
and pt.is_deleted = 0
and pt.Is_Taxable=1
group by tch.Timecard_Header_Id, COALESCE(tco.Work_State, sloc.loc_state), COALESCE(sloc.loc_code, tco.work_state)
union all
select tch.Timecard_Header_Id, COALESCE(sloc.loc_state, tce.Work_State) work_state, COALESCE(sloc.loc_code, tce.Work_State) loc_code, SUM(tce.Expense_Amount) g_gross
from #check_list tch
join capspay.Tc_Expense tce
on tch.timecard_header_id = tce.timecard_header_id
and tce.is_deleted = 0
join capspay.Su_Location sloc
on sloc.Location_Id = coalesce(tce.Location_Id, tch.location_id)
and sloc.is_deleted = 0
JOIN capspay.pr_pay_type pt 
on tce.pay_type_id = pt.pay_type_id
and pt.is_deleted = 0
and pt.Is_Taxable=1
group by tch.Timecard_Header_Id, COALESCE(sloc.loc_state, tce.Work_State), COALESCE(sloc.loc_code, tce.Work_State)
) agg
GROUP BY timecard_header_id, work_state, loc_code


SELECT tax.Timecard_Header_Id, MAX(tax.Ps_Eor_Tax_Id) ps_eor_tax_id, tax.State, SUM(tax.amount) amount, SUM(tax.amount_calculated_on) amount_calculated_on
INTO #state_tax
FROM #check_list tcg
JOIN capspay.ps_eor_tax tax
on tcg.Timecard_Header_Id = tax.Timecard_Header_Id
and tax.is_deleted = 0
join capspay.pr_tax_type tt
on tax.tax_type_id =  tt.tax_type_id
and tt.is_deleted = 0
and tt.tax_type like '%_SIT_%'
and tt.is_state = 1
and tt.Is_Employer = 0
GROUP BY tax.Timecard_Header_Id, tax.State;

SELECT Timecard_Header_Id, work_state, CONVERT(varchar(40), SPACE(40)) AS geocode, SUM(tcg.g_gross) nontax_gross
INTO #nontax_state_gross_list
FROM #tc_gross tcg
where tcg.work_state IN ('AK', 'FL', 'NV', 'NH','SD', 'TN', 'TX', 'WA', 'WY') 
GROUP BY Timecard_Header_Id, work_state


SELECT Timecard_Header_Id, SUM(tcg.g_gross) nontax_gross
INTO #nontax_state_gross
FROM #tc_gross tcg
where tcg.work_state IN ('AK', 'FL', 'NV', 'NH','SD', 'TN', 'TX', 'WA', 'WY') 
GROUP BY Timecard_Header_Id

UPDATE #check_list 
SET total_state_tax_wage = sta.amount_calculated_on
FROM #check_list c
JOIN
(select c.Timecard_Header_Id, sum(s.amount_calculated_on) amount_calculated_on
FROM #check_list c
JOIN #state_tax s
on c.Timecard_Header_Id = s.Timecard_Header_Id
GROUP BY c.Timecard_Header_Id
) sta
on c.timecard_header_id = sta.timecard_header_id

UPDATE #check_list 
SET federal_tax_wage = sta.amount_calculated_on
FROM #check_list c
JOIN
(SELECT tax.Timecard_Header_Id, SUM(tax.amount) amount, SUM(tax.amount_calculated_on) amount_calculated_on
FROM #check_list tcg
JOIN capspay.ps_eor_tax tax
on tcg.Timecard_Header_Id = tax.Timecard_Header_Id
and tax.is_deleted = 0
join capspay.pr_tax_type tt
on tax.tax_type_id =  tt.tax_type_id
and tt.is_deleted = 0
and tt.tax_type like '%_FIT_%'
and tt.is_fed = 1
and tt.Is_Employer = 0
GROUP BY tax.Timecard_Header_Id
) sta
on c.timecard_header_id = sta.timecard_header_id


UPDATE #check_list 
SET resident_state_tax_wage = sta.amount_calculated_on
FROM #check_list c
JOIN
(select c.Timecard_Header_Id, sum(s.amount_calculated_on) amount_calculated_on
FROM #check_list c
JOIN #state_tax s
on c.Timecard_Header_Id = s.Timecard_Header_Id
AND c.resident_state = s.State
GROUP BY c.Timecard_Header_Id
) sta
on c.timecard_header_id = sta.timecard_header_id


UPDATE #check_list 
SET nontax_state_tax_wage = sta.nontax_gross
FROM #check_list c
JOIN
(select c.Timecard_Header_Id, sum(s.amount_calculated_on) nontax_gross
FROM #check_list c
JOIN #state_tax s
on c.Timecard_Header_Id = s.Timecard_Header_Id
WHERE s.State IN ('AK', 'FL', 'NV', 'NH','SD', 'TN', 'TX', 'WA', 'WY') 
GROUP BY c.Timecard_Header_Id
) sta
on c.timecard_header_id = sta.timecard_header_id

UPDATE #check_list 
SET resident_state_tax_wage = sta.amount_calculated_on
FROM #check_list c
JOIN
(select c.Timecard_Header_Id, sum(s.amount_calculated_on) amount_calculated_on
FROM #check_list c
JOIN #state_tax s
on c.Timecard_Header_Id = s.Timecard_Header_Id
AND c.resident_state = s.State
GROUP BY c.Timecard_Header_Id
) sta
on c.timecard_header_id = sta.timecard_header_id

UPDATE #check_list 
SET resident_state_tax_wage = sta.amount_calculated_on, copy_ps_eor_tax_id = ps_eor_tax_id, copy_ps_eor_tax_state = state
FROM #check_list c
JOIN
(select c.Timecard_Header_Id, sum(s.amount_calculated_on) amount_calculated_on, MAX(ps_eor_tax_id) as ps_eor_tax_id, MAX(state) as state
FROM #check_list c
JOIN #state_tax s
on c.Timecard_Header_Id = s.Timecard_Header_Id
AND c.resident_state = s.State
GROUP BY c.Timecard_Header_Id
) sta
on c.timecard_header_id = sta.timecard_header_id

UPDATE #check_list 
SET resident_state_tc_earnings = sta.g_gross
FROM #check_list c
JOIN
(select c.Timecard_Header_Id, sum(g.g_gross) g_gross
FROM #check_list c
JOIN #tc_gross g
on c.Timecard_Header_Id = g.Timecard_Header_Id
and c.resident_state = g.work_State
GROUP BY c.Timecard_Header_Id
) sta
on c.timecard_header_id = sta.timecard_header_id

UPDATE #check_list 
SET total_tc_earnings = sta.g_gross
FROM #check_list c
JOIN
(select c.Timecard_Header_Id, sum(g.g_gross) g_gross
FROM #check_list c
JOIN #tc_gross g
on c.Timecard_Header_Id = g.Timecard_Header_Id
GROUP BY c.Timecard_Header_Id
) sta
on c.timecard_header_id = sta.timecard_header_id

UPDATE #check_list 
SET nontax_state_tc_earnings = sta.g_gross
FROM #check_list c
JOIN
(select c.Timecard_Header_Id, sum(g.g_gross) g_gross
FROM #check_list c
JOIN #tc_gross g
on c.Timecard_Header_Id = g.Timecard_Header_Id
and g.work_state IN ('AK', 'FL', 'NV', 'NH','SD', 'TN', 'TX', 'WA', 'WY') 
GROUP BY c.Timecard_Header_Id
) sta
on c.timecard_header_id = sta.timecard_header_id

UPDATE #check_list 
SET work_state_count = sta.cnt
FROM #check_list c
JOIN
(
	SELECT timecard_header_id, count(*) as cnt
	from
	(
		select distinct c.Timecard_Header_Id, g.work_State
		FROM #check_list c
		JOIN #tc_gross g
		on c.Timecard_Header_Id = g.Timecard_Header_Id
		GROUP BY g.work_State, c.Timecard_Header_Id
	) agg
	group by timecard_header_id
) sta
on c.timecard_header_id = sta.timecard_header_id;

UPDATE #check_list 
SET work_location_count = sta.cnt
FROM #check_list c
JOIN
(
	SELECT timecard_header_id, count(*) as cnt
	from
	(
		select distinct c.Timecard_Header_Id, g.loc_code
		FROM #check_list c
		JOIN #tc_gross g
		on c.Timecard_Header_Id = g.Timecard_Header_Id
		GROUP BY g.loc_code, c.Timecard_Header_Id
	) agg
	group by timecard_header_id
) sta
on c.timecard_header_id = sta.timecard_header_id



UPDATE #check_list 
SET pretax_deductions = sta.pretax_deduction_amount
FROM #check_list c
JOIN
(
select tch.Timecard_Header_Id, sum(ded.amount) pretax_deduction_amount
from #check_list tch
join capspay.tc_timecard_deduction ded (nolock)
on ded.Timecard_Header_Id = tch.Timecard_Header_Id
and ded.is_deleted = 0
join capspay.pr_deduction_type dt (nolock)
on ded.deduction_type_id = dt.deduction_type_id
and dt.is_deleted = 0
join capspay.pr_deduction_class dc (nolock)
on dt.deduction_class_id = dc.deduction_class_id
and dc.is_deleted = 0
and ISNULL(dc.symmetry_tax_id, 0) > 0
group by tch.Timecard_Header_Id
) sta
on c.Timecard_Header_Id = sta.Timecard_Header_Id

update #check_list set fed_state_wage_diff = (federal_tax_wage - total_state_tax_wage)

/*
update #check_list 
set resident_wage_adjustment =  federal_tax_wage - total_state_tax_wage
from #check_list
where federal_tax_wage > 0 and (federal_tax_wage < total_state_tax_wage)

update #check_list 
set resident_wage_adjustment =  federal_tax_wage - total_state_tax_wage
from #check_list
where federal_tax_wage < 0 and (total_state_tax_wage < federal_tax_wage)
*/
update #check_list 
set resident_wage_adjustment =  federal_tax_wage - total_state_tax_wage - nontax_state_tc_earnings
from #check_list
where federal_tax_wage > 0 and (federal_tax_wage < total_state_tax_wage)

update #check_list 
set resident_wage_adjustment =  federal_tax_wage - total_state_tax_wage - nontax_state_tc_earnings
from #check_list
where federal_tax_wage < 0 and (total_state_tax_wage < federal_tax_wage)



IF @P_Fix_Bad_Checks = 1
BEGIN
	INSERT INTO [CapsPay].[Ps_Eor_Tax]
           ([Timecard_Header_Id]
           ,[Tax_Type_Id]
           ,[State_W4_Effective_Date]
           ,[Is_Employee_Tax]
           ,[Is_Supplemental_Pay]
           ,[Is_Pending]
           ,[Country]
           ,[State]
           ,[Amount]
           ,[Amount_Calculated_On]
           ,[Taxable_Amount]
           ,[Tax_Rate]
           ,[Geocode]
           ,[Pay_Year_Month]
           ,[Orig_Pay_Year_Month]
           ,[Tax_Type]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Created_On]
           ,[Updated_On]
           ,[Updated_By]
           ,[Timecard_Header_Void_Id])
	SELECT
			list.[Timecard_Header_Id]
           ,[Tax_Type_Id]
           ,[State_W4_Effective_Date]
           ,[Is_Employee_Tax]
           ,[Is_Supplemental_Pay]
           ,[Is_Pending]
           ,[Country]
           ,[State]
           ,0 AS AMOUNT
           ,list.resident_wage_adjustment AS Amount_Calculated_On
           ,list.resident_wage_adjustment AS Taxable_Amount
           ,-([Tax_Rate]) AS tax_rate
           ,[Geocode]
           ,[Pay_Year_Month]
           ,[Orig_Pay_Year_Month]
           ,[Tax_Type]
           ,[Is_Deleted]
           ,0 AS Update_Count
           ,GETDATE() AS Created_On
           ,GETDATE() AS Updated_on
           ,@P_User_Id
           ,[Timecard_Header_Void_Id]
	FROM CapsPay.ps_eor_tax adj
	JOIN
	(
		select * from #check_list where resident_wage_adjustment != 0 AND ISNULL(copy_ps_eor_tax_id, 0) != 0 
	) list
	on adj.Ps_Eor_Tax_Id = list.copy_ps_eor_tax_id

	INSERT INTO [CapsPay].[Ps_Eor_Tax]
           ([Timecard_Header_Id]
           ,[Tax_Type_Id]
           ,[State_W4_Effective_Date]
           ,[Is_Employee_Tax]
           ,[Is_Supplemental_Pay]
           ,[Is_Pending]
           ,[Country]
           ,[State]
           ,[Amount]
           ,[Amount_Calculated_On]
           ,[Taxable_Amount]
           ,[Tax_Rate]
           ,[Geocode]
           ,[Pay_Year_Month]
           ,[Orig_Pay_Year_Month]
           ,[Tax_Type]
           ,[Is_Deleted]
           ,[Update_Count]
           ,[Created_On]
           ,[Updated_On]
           ,[Updated_By]
           ,[Timecard_Header_Void_Id])
	SELECT
			list.[Timecard_Header_Id]
           ,list.[Tax_Type_Id]
           ,[State_W4_Effective_Date]
           ,[Is_Employee_Tax]
           ,[Is_Supplemental_Pay]
           ,[Is_Pending]
           ,[Country]
           ,list.work_State
           ,0 AS AMOUNT
           ,list.nontax_gross AS Amount_Calculated_On
           ,list.nontax_gross AS Taxable_Amount
           ,-([Tax_Rate]) AS tax_rate
           ,[Geocode]
           ,[Pay_Year_Month]
           ,[Orig_Pay_Year_Month]
           ,list.[Tax_Type]
           ,[Is_Deleted]
           ,0 AS Update_Count
           ,GETDATE() AS Created_On
           ,GETDATE() AS Updated_on
           ,@P_User_Id
           ,[Timecard_Header_Void_Id]
	FROM CapsPay.ps_eor_tax adj
	JOIN
	(
		select l1.Pay_Date, l1.Batch_Id, l1.check_number, l1.copy_ps_eor_tax_id, l2.work_State as copy_ps_eor_tax_state, l1.Corp_Code, l1.Employee_Type, l1.Eor_Employee_Id, l1.Invoice_Group_Id,
		l2.nontax_gross, l2.Timecard_Header_Id, l2.work_State, tt.tax_type, tt.tax_type_id
		from #check_list l1 join #nontax_state_gross_list l2 on l1.Timecard_Header_Id = l2.Timecard_Header_Id 
		join capspay.pr_tax_type tt on l2.work_State = tt.State
		and tt.is_deleted = 0
		and tt.Is_Employer = 0
		and tt.Is_State = 1
		and tt.Tax_Type like '%_SIT_%'
		where l1.resident_wage_adjustment != 0 AND ISNULL(l1.copy_ps_eor_tax_id, 0) != 0
		and ssn = '435492159'
	) list
	on adj.Ps_Eor_Tax_Id = list.copy_ps_eor_tax_id;


	IF @P_Show_List = 1
	BEGIN
		select * from #check_list where resident_wage_adjustment != 0 AND ISNULL(copy_ps_eor_tax_id, 0) != 0
	END
	PRINT CONCAT(CONVERT(VARCHAR(MAX), @@ROWCOUNT) , '- new rows were inserted to fix bad wages for EE working in non-taxing states')
END
ELSE
BEGIN
	PRINT 'not fixing the checks -- display list to fix only'
	select * from #check_list where resident_wage_adjustment != 0; -- AND ISNULL(copy_ps_eor_tax_id, 0) != 0
END;


	IF EXISTS(SELECT 1 from #check_list where resident_wage_adjustment != 0 AND ISNULL(copy_ps_eor_tax_id, 0) = 0)
	BEGIN
	   SELECT timecard_header_id, resident_state, copy_ps_eor_tax_id, resident_wage_adjustment INTO #create_new_list from #check_list where resident_wage_adjustment != 0 AND ISNULL(copy_ps_eor_tax_id, 0) = 0
	   SELECT t.*
	   INTO #t_ps_eor_tax 
	   FROM #create_new_list l 
	   JOIN capspay.ps_eor_tax t on l.timecard_header_id = t.timecard_header_id AND t.is_deleted = 0 
	   JOIN capspay.pr_tax_type tt on t.tax_type_id = tt.tax_type_id AND tt.is_deleted = 0 AND tt.tax_type LIKE '%_FIT_%'AND tt.is_fed = 1 AND tt.Is_Employer = 0
	   and l.resident_state not in ('AK', 'FL', 'NV', 'NH','SD', 'TN', 'TX', 'WA', 'WY') ;
	   IF ((@@ROWCOUNT > 0))
	   BEGIN
			PRINT 'need to create resident ps_eor_tax entries'
			UPDATE #t_ps_eor_tax 
				SET Is_Employee_Tax = 1, 
					state = tt.state, 
					tax_type_id = tt.tax_type_id, 
					tax_type = tt.tax_type, 
					Country = 'US',
					Amount = 0,
					Amount_Calculated_On = l.resident_wage_adjustment,
					Taxable_Amount = l.resident_wage_adjustment
			FROM  #t_ps_eor_tax t
			JOIN  #create_new_list l
				ON l.Timecard_Header_Id = t.Timecard_Header_Id
			JOIN CapsPay.pr_tax_type tt
			on l.resident_state = tt.State
			AND tt.is_deleted = 0
			AND tt.tax_type LIKE '%_SIT_%';

			SELECT DISTINCT t.geocode, tt.tax_type_id, tt.State
			INTO #t_geocodes
			FROM capspay.ps_eor_tax t (NOLOCK)
			JOIN capspay.pr_tax_type tt (NOLOCK)
			on t.tax_type_id = tt.tax_type_id
			and t.is_deleted = 0
			and tt.is_deleted = 0
			AND tt.tax_type LIKE '%_SIT_%'
			AND tt.Is_Employer = 0
			AND tt.Is_State = 1;

			UPDATE #t_ps_eor_tax 
			SET Geocode = #t_geocodes.Geocode
			FROM #t_ps_eor_tax
			JOIN #t_geocodes on #t_ps_eor_tax.tax_type_id = #t_geocodes.Tax_Type_Id;

		IF @P_Fix_Bad_Checks = 0
		BEGIN
			SELECT
				[Timecard_Header_Id]
			   ,[Tax_Type_Id]
			   ,[State_W4_Effective_Date]
			   ,[Is_Employee_Tax]
			   ,[Is_Supplemental_Pay]
			   ,[Is_Pending]
			   ,[Country]
			   ,[State]
			   ,0 AS AMOUNT
			   ,Amount_Calculated_On
			   ,Taxable_Amount
			   ,(0) AS tax_rate
			   ,[Geocode]
			   ,[Pay_Year_Month]
			   ,[Orig_Pay_Year_Month]
			   ,[Tax_Type]
			   ,[Is_Deleted]
			   ,0 AS Update_Count
			   ,GETDATE() AS Created_On
			   ,GETDATE() AS Updated_on
			   ,@P_User_Id
			   ,[Timecard_Header_Void_Id]
				FROM #t_ps_eor_tax
		END
		ELSE
			IF @P_Show_List = 1
			BEGIN
				SELECT
				[Timecard_Header_Id]
			   ,[Tax_Type_Id]
			   ,[State_W4_Effective_Date]
			   ,[Is_Employee_Tax]
			   ,[Is_Supplemental_Pay]
			   ,[Is_Pending]
			   ,[Country]
			   ,[State]
			   ,0 AS AMOUNT
			   ,Amount_Calculated_On
			   ,Taxable_Amount
			   ,(0) AS tax_rate
			   ,[Geocode]
			   ,[Pay_Year_Month]
			   ,[Orig_Pay_Year_Month]
			   ,[Tax_Type]
			   ,[Is_Deleted]
			   ,0 AS Update_Count
			   ,GETDATE() AS Created_On
			   ,GETDATE() AS Updated_on
			   ,@P_User_Id
			   ,[Timecard_Header_Void_Id]
				FROM #t_ps_eor_tax;
			END
		    PRINT 'inserting new resident state records';
			INSERT INTO [CapsPay].[Ps_Eor_Tax]
			   ([Timecard_Header_Id]
			   ,[Tax_Type_Id]
			   ,[State_W4_Effective_Date]
			   ,[Is_Employee_Tax]
			   ,[Is_Supplemental_Pay]
			   ,[Is_Pending]
			   ,[Country]
			   ,[State]
			   ,[Amount]
			   ,[Amount_Calculated_On]
			   ,[Taxable_Amount]
			   ,[Tax_Rate]
			   ,[Geocode]
			   ,[Pay_Year_Month]
			   ,[Orig_Pay_Year_Month]
			   ,[Tax_Type]
			   ,[Is_Deleted]
			   ,[Update_Count]
			   ,[Created_On]
			   ,[Updated_On]
			   ,[Updated_By]
			   ,[Timecard_Header_Void_Id])
			SELECT
				[Timecard_Header_Id]
			   ,[Tax_Type_Id]
			   ,[State_W4_Effective_Date]
			   ,[Is_Employee_Tax]
			   ,[Is_Supplemental_Pay]
			   ,[Is_Pending]
			   ,[Country]
			   ,[State]
			   ,0 AS AMOUNT
			   ,Amount_Calculated_On
			   ,Taxable_Amount
			   ,(0) AS tax_rate
			   ,[Geocode]
			   ,[Pay_Year_Month]
			   ,[Orig_Pay_Year_Month]
			   ,[Tax_Type]
			   ,[Is_Deleted]
			   ,0 AS Update_Count
			   ,GETDATE() AS Created_On
			   ,GETDATE() AS Updated_on
			   ,@P_User_Id
			   ,[Timecard_Header_Void_Id]
				FROM #t_ps_eor_tax
			END
	   END

