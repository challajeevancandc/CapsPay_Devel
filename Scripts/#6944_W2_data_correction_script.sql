declare @P_SSN VARCHAR(10) = null, @P_Check_number INT = null, @P_Start_Date DATE ='2019-01-01', @P_End_Date DATE = '2019-12-31', @P_Batch_Id BIGINT = null, @P_Invoice_Group_Id BIGINT = null, @P_Fix_Bad_Checks BIT = 0, @P_Fix_Non_Tax_States BIT = 0, @P_Show_List BIT = 0, @P_User_Id INT = 707, @P_Adjust_Checks_New BIT = 1, @P_Add_Missing_Tax_Records BIT = 0, @P_Eor INT = NULL;
SET Nocount ON;
SET TRANSACTION Isolation Level READ Uncommitted;

IF OBJECT_ID('tempdb..#check_list') IS NOT NULL
       DROP TABLE #check_list;

IF OBJECT_ID('tempdb..#tc_gross') IS NOT NULL
       DROP TABLE #tc_gross;

IF OBJECT_ID('tempdb..#tc_nontaxable_gross') IS NOT NULL
       DROP TABLE #tc_nontaxable_gross;

IF OBJECT_ID('tempdb..#full_list') IS NOT NULL
       DROP TABLE #full_list;

IF OBJECT_ID('tempdb..#sequences') IS NOT NULL
       DROP TABLE #sequences;

IF OBJECT_ID('tempdb..#sequences1') IS NOT NULL
       DROP TABLE #sequences1;

IF OBJECT_ID('tempdb..#nontax_state_gross') IS NOT NULL
	   DROP TABLE #nontax_state_gross

IF OBJECT_ID('tempdb..#state_tax') IS NOT NULL
       DROP TABLE #state_tax;

IF OBJECT_ID('tempdb..#create_new_list') IS NOT NULL
	   DROP TABLE #create_new_list

IF OBJECT_ID('tempdb..#t_ps_eor_tax') IS NOT NULL
	   DROP TABLE #t_ps_eor_tax

IF OBJECT_ID('tempdb..#t_missing_ps_eor_tax') IS NOT NULL
		DROP TABLE #t_missing_ps_eor_tax
IF OBJECT_ID('tempdb..#t_geocodes') IS NOT NULL
	   DROP TABLE #t_geocodes

IF OBJECT_ID('tempdb..#nontax_state_gross_list') IS NOT NULL
	   DROP TABLE #nontax_state_gross_list

IF OBJECT_ID('tempdb..#missing_tax_list') IS NOT NULL
       DROP TABLE #missing_tax_list;

IF OBJECT_ID('tempdb..#pretax_deductions') IS NOT NULL
       DROP TABLE #pretax_deductions;


SELECT DISTINCT t.geocode, tt.tax_type_id, tt.State, t.Country, tt.tax_type
INTO #t_geocodes
FROM capspay.ps_eor_tax t (NOLOCK)
JOIN capspay.pr_tax_type tt (NOLOCK)
on t.tax_type_id = tt.tax_type_id
and t.is_deleted = 0
and tt.is_deleted = 0
AND tt.tax_type LIKE '%-SIT-0%'
AND tt.Is_Employer = 0
AND tt.Is_State = 1;

	   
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
	coalesce(chk.check_number, ps.check_number) as check_number, 
	tch.timecard_header_id, 
	tch.location_id, 
	CONVERT(CHAR(15), sloc.Loc_State) as work_location, 
	sloc.state as work_state, 
	sloc.Country as work_country, 
	space(15) as tax_state,
	addr.State as resident_state, 
	addr.Country as resident_country, 
	SPACE(15) as missing_state,
	CONVERT(BIGINT, 0) AS work_state_count,
	CONVERT(BIGINT, 0) AS work_location_count,
	CONVERT(BIGINT, 0) AS copy_ps_eor_tax_id,
	CONVERT(CHAR(2), SPACE(2)) AS copy_ps_eor_tax_state,
	CONVERT(DECIMAL(18, 2), 0.00) AS federal_tax_wage,
	CONVERT(DECIMAL(18, 2), 0.00) AS total_state_tax_wage,
	CONVERT(DECIMAL(18, 2), 0.00) AS resident_state_tax_wage,
	CONVERT(DECIMAL(18, 2), 0.00) AS nonresident_state_tax_wage,
	CONVERT(DECIMAL(18, 2), 0.00) AS nontax_state_tax_wage,
	CONVERT(DECIMAL(18, 2), 0.00) AS total_tc_earnings,
	CONVERT(DECIMAL(18, 2), 0.00) AS resident_state_tc_earnings,
	CONVERT(DECIMAL(18, 2), 0.00) AS nonresident_state_tc_earnings,
	CONVERT(DECIMAL(18, 2), 0.00) AS nontax_state_tc_earnings,
	CONVERT(DECIMAL(18, 2), 0.00) AS foreign_tc_earnings,
	CONVERT(DECIMAL(18, 2), 0.00) AS pretax_deductions,
	CONVERT(DECIMAL(18, 2), 0.00) AS fed_state_wage_diff,
	CONVERT(DECIMAL(18, 2), 0.00) AS resident_wage_adjustment,
	CONVERT(BIT, 0) AS is_fixed,
	CONVERT(DECIMAL(18, 2), 0.00) AS amount_calculated_on,
	CONVERT(DECIMAL(18, 2), 0.00) AS timecard_gross,
	CONVERT(VARCHAR(50), SPACE(50)) AS tax_type,
	CONVERT(INT, 0) AS tax_type_id,
	CONVERT(VARCHAR(40), SPACE(40)) AS geocode
into #check_list
from capspay.pr_invoice_group ig 
join capspay.ps_pay_sheet ps
on ig.invoice_group_id = ps.Invoice_Group_Id
and ig.is_deleted  = 0
and ps.is_deleted = 0
and ig.Is_Sent_To_Accounting = 1
and (@P_Eor IS NULL OR (ig.eor_id = @P_Eor))
and (@P_Start_Date IS NULL OR (ig.pay_date BETWEEN @P_Start_Date AND @P_End_Date))
and (@P_Invoice_Group_Id IS NULL OR (ig.Invoice_Group_Id = @P_Invoice_Group_Id))
and (@P_SSN IS NULL OR ps.ssn = @P_SSN)
JOIN capspay.Aa_Employee_Type et
ON ps.Employee_Type_Id = et.Employee_Type_Id
and et.is_deleted = 0
join capspay.aa_eor eor
on ig.Eor_Id = eor.Eor_Id
and eor.is_deleted = 0
join capspay.tc_timecard_header tch
on ps.pay_sheet_id = tch.pay_sheet_id
and tch.is_deleted = 0
join capspay.pa_batch ba
on tch.batch_id = ba.batch_id
and ba.is_deleted = 0
and ba.batch_type != 'Adjustment'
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
-- select * from #check_list


-- SELECT * FROM #tc_gross
SELECT pay_date, timecard_header_id, work_state, country, SUM(ISNULL(case when is_taxable =  1 then g_gross else 0 end, 0)) as g_gross, SUM(ISNULL(case when is_taxable =  1 then 0 else g_gross end, 0)) as g_gross_nontaxable
INTO #tc_gross
FROM
(
select tch.Pay_Date, tch.Timecard_Header_Id, COALESCE(tcg.work_state, sloc.loc_state) as work_State,  SUM(tcg.g_gross) g_gross, sloc.Country, COALESCE(tcg.Is_Taxable, pt.Is_Taxable, 1) as is_taxable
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
-- and pt.Is_Taxable=1
-- and tcg.Is_Taxable = 1
group by tch.pay_date, tch.Timecard_Header_Id, COALESCE(tcg.work_state, sloc.loc_state), sloc.Country, COALESCE(tcg.Is_Taxable, pt.Is_Taxable, 1) 
union all
select tch.pay_date, tch.Timecard_Header_Id, COALESCE(tco.Work_State, sloc.loc_state) work_state, SUM(tco.Other_Pay_Total_Gross) g_gross, sloc.Country, COALESCE(tco.Is_Taxable, pt.Is_Taxable, 1) as is_taxable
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
-- and pt.Is_Taxable=1
-- and tco.Is_Taxable = 1
group by tch.pay_date, tch.Timecard_Header_Id, COALESCE(tco.Work_State, sloc.loc_state), sloc.Country, COALESCE(tco.Is_Taxable, pt.Is_Taxable, 1) 
union all
select tch.pay_date, tch.Timecard_Header_Id, COALESCE( tce.Work_State, sloc.loc_state) work_state,  SUM(tce.Expense_Amount) g_gross, sloc.Country, COALESCE(tce.Is_Taxable, pt.Is_Taxable, 1) as is_taxable
from #check_list tch
join capspay.Tc_Expense tce
on tch.timecard_header_id = tce.timecard_header_id
and tce.is_deleted = 0
join capspay.Su_Location sloc
on sloc.Location_Id = coalesce(tce.Location_Id, tce.location_id)
and sloc.is_deleted = 0
JOIN capspay.pr_pay_type pt 
on tce.pay_type_id = pt.pay_type_id
and pt.is_deleted = 0
-- and pt.Is_Taxable=1
-- and tce.Is_Taxable = 1
group by tch.pay_date, tch.Timecard_Header_Id, COALESCE(tce.Work_State, sloc.loc_state), sloc.Country, COALESCE(tce.Is_Taxable, pt.Is_Taxable, 1) 
) agg
GROUP BY timecard_header_id, work_state, country, pay_date;

SELECT tcg.pay_date, tax.Timecard_Header_Id, MAX(tax.Ps_Eor_Tax_Id) ps_eor_tax_id, tax.Country, tax.State, SUM(ISNULL(tax.amount, 0)) amount, SUM(ISNULL(tax.amount_calculated_on, 0)) amount_calculated_on, SUM(ISNULL(tax.taxable_amount, 0)) taxable_amount
INTO #state_tax
FROM #check_list tcg
JOIN capspay.ps_eor_tax tax
on tcg.Timecard_Header_Id = tax.Timecard_Header_Id
and tax.is_deleted = 0
join capspay.pr_tax_type tt
on tax.tax_type_id =  tt.tax_type_id
and tt.is_deleted = 0
and tt.tax_type like '%-SIT-0%'
and tt.is_state = 1
and tt.Is_Employer = 0
GROUP BY tax.Timecard_Header_Id, tax.State, tax.Country, tcg.pay_date;

CREATE TABLE #full_list
(id BIGINT IDENTITY(1,1) NOT NULL,
 pay_date DATE,
 check_number BIGINT, 
 resident_state VARCHAR(15),
resident_country VARCHAR(15),
timecard_header_id BIGINT, 
work_State VARCHAR(15), 
work_country VARCHAR(25), 
g_gross DECIMAL(18, 2), 
g_gross_nontaxable DECIMAL(18, 2) DEFAULT (0),
tax_state VARCHAR(15), 
tax_country VARCHAR(25), 
amount DECIMAL(18, 2), 
amount_calculated_on DECIMAL(18, 2), 
taxable_amount DECIMAL(18, 2),
gross_wage_subject_wage_variance DECIMAL(18, 2) DEFAULT (0),
transfer_wages_to_resident_state BIT,
federal_wages DECIMAL(18, 2) DEFAULT (0),
total_state_wages DECIMAL(18, 2) DEFAULT (0),
federal_state_wage_variance DECIMAL(18, 2) DEFAULT (0),
taxing_state_gross DECIMAL(18, 2) DEFAULT (0),
courtesy_wages DECIMAL(18, 2) DEFAULT (0),
pretax_deduction DECIMAL(18, 2) DEFAULT (0),
pretax_deduction_nontax_state DECIMAL(18, 2) DEFAULT (0),
pretax_deduction_rate DECIMAL(16, 6) DEFAULT (0),
pretax_deduction_share DECIMAL(18, 2) DEFAULT (0),
pretax_deduction_rounding DECIMAL(18, 2) DEFAULT (0),
subject_wages DECIMAL(18, 2) DEFAULT (0),
subject_wage_correction_amount DECIMAL(18, 2) DEFAULT (0),
taxable_wage_correction_amount DECIMAL(18, 2) DEFAULT (0),
taxing_state_count INT DEFAULT (0),
nontaxing_state_count INT DEFAULT (0),
foreign_location_count INT DEFAULT (0),
state_count INT DEFAULT (0),
is_nontaxing_state BIT DEFAULT(0),
is_missing_resident_state BIT DEFAULT(1),
resident_state_index BIGINT,
nonresident_state_index BIGINT,
ps_eor_tax_id BIGINT,
)

INSERT into #full_list (check_number, resident_state,
resident_country,
timecard_header_id, work_State, work_country, 
g_gross, tax_state, tax_country, amount, amount_calculated_on, taxable_amount,
transfer_wages_to_resident_state,
federal_wages,
total_state_wages,
federal_state_wage_variance,
pretax_deduction,
state_count,
ps_eor_tax_id, g_gross_nontaxable, pay_date)
select convert(bigint, 0) AS check_number, CONVERT(VARCHAR(15), SPACE(15)) AS resident_state,
CONVERT(VARCHAR(15), SPACE(15)) AS resident_country,
COALESCE(tc.Timecard_Header_Id, t.timecard_header_id) as timecard_header_id, tc.work_State, tc.Country as work_country, 
tc.g_gross, t.State as tax_state, t.Country as tax_country, t.amount, t.amount_calculated_on, t.taxable_amount,
CONVERT(BIT, 0) AS transfer_wages_to_resident_state,
CONVERT(DECIMAL(18, 2), 0) AS federal_wages,
CONVERT(DECIMAL(18, 2), 0) AS total_state_wages,
CONVERT(DECIMAL(18, 2), 0) AS federal_state_wage_variance,
CONVERT(DECIMAL(18, 2), 0) AS pretax_deduction,
CONVERT(INT, 0) AS state_count,
t.ps_eor_tax_id,
tc.g_gross_nontaxable,
COALESCE(tc.pay_date, t.pay_date) as pay_date
from #tc_gross tc
full outer join #state_tax t
on tc.Timecard_Header_Id = t.Timecard_Header_Id
and tc.work_State = t.State


-- 2019-10-10
update l set check_number = c.check_number , l.resident_state = c.resident_state, l.resident_country = c.resident_country
from #full_list l join #check_list c on  l.timecard_header_id = c.Timecard_Header_Id

UPDATE #full_list SET is_nontaxing_state = 1 WHERE ISNULL(work_state, '') IN ('AK', 'FL', 'NV', 'NH','SD', 'TN', 'TX', 'WA', 'WY') ;

UPDATE l
set l.check_number = coalesce(chk.check_number, ps.check_number),
l.resident_state = addr.State, l.resident_country = addr.Country
from #full_list l
JOIN capspay.tc_timecard_header tch
on l.timecard_header_id = tch.timecard_header_id
and tch.is_deleted = 0
join capspay.ps_pay_sheet ps
on tch.pay_sheet_id = ps.pay_sheet_id
and  ps.is_deleted = 0
join capspay.ps_payment chk
on ps.pay_sheet_id = chk.pay_sheet_id
and chk.is_deleted = 0
and chk.Payment_Status != 'V'
AND ISNULL(l.Check_Number , 0) = 0
join capspay.Eo_Eor_Employee_Address addr
on ps.Eor_Employee_Address_Res_Id = addr.Eor_Employee_Address_Id
and addr.is_deleted = 0

UPDATE l
set l.check_number = coalesce(chk.check_number, ps.check_number),
l.resident_state = addr.State, l.resident_country = addr.Country
from #full_list l
JOIN capspay.tc_timecard_header tch
on l.timecard_header_id = tch.timecard_header_id
and tch.is_deleted = 0
join capspay.ps_pay_sheet ps
on tch.pay_sheet_id = ps.pay_sheet_id
and  ps.is_deleted = 0
join capspay.ps_payment chk
on ps.pay_sheet_id = chk.pay_sheet_id
and chk.is_deleted = 0
AND ISNULL(l.Check_Number , 0) = 0
join capspay.Eo_Eor_Employee_Address addr
on ps.Eor_Employee_Address_Res_Id = addr.Eor_Employee_Address_Id
and addr.is_deleted = 0

UPDATE #full_list set transfer_wages_to_resident_state = 1 where resident_country = 'US' AND  ISNULL(work_country, '') != 'US' 
UPDATE #full_list set transfer_wages_to_resident_state = 0 where transfer_wages_to_resident_state = 1 AND isnull(g_gross, 0) = 0

/* temporarily disable
UPDATE #full_list set transfer_wages_to_resident_state = 1 where resident_country = 'US' AND  ISNULL(work_country, '') = 'US'
and ISNULL(work_state, '') IN ('AK', 'FL', 'NV', 'NH','SD', 'TN', 'TX', 'WA', 'WY') 
*/


UPDATE #full_list set is_missing_resident_state = 0
FROM
#full_list 
join
(
SELECT timecard_header_id, COUNT(*) AS counted
from
(
SELECT distinct timecard_header_id, tax_state
FROM
#full_list
where resident_state = tax_State and resident_country = tax_country
) agg
group by timecard_header_id
) ts
on #full_list.timecard_header_id = ts.timecard_header_id;


UPDATE #full_list set taxing_state_count = counted
FROM
#full_list 
join
( SELECT timecard_header_id, COUNT(*) AS counted
from
(
SELECT distinct timecard_header_id, work_state
FROM
#full_list
where resident_country = 'US' AND  ISNULL(work_country, '') = 'US'
and ISNULL(work_state, '') NOT IN ('AK', 'FL', 'NV', 'NH','SD', 'TN', 'TX', 'WA', 'WY') 
) agg
group by timecard_header_id
) ts
on #full_list.timecard_header_id = ts.timecard_header_id;



-- 2019-10-10 move this down
UPDATE #full_list set taxing_state_gross = wages
FROM
#full_list 
join
( SELECT timecard_header_id, SUM(g_gross) AS wages
from
(
SELECT timecard_header_id, g_gross
FROM
#full_list
where (resident_country = 'US' AND  ISNULL(work_country, '') = 'US'
and ISNULL(work_state, '') NOT IN ('AK', 'FL', 'NV', 'NH','SD', 'TN', 'TX', 'WA', 'WY') )
OR (resident_country = 'US' AND  ISNULL(work_country, '') != 'US')
) agg
group by timecard_header_id
) ts
on #full_list.timecard_header_id = ts.timecard_header_id;


UPDATE #full_list set nontaxing_state_count = counted
FROM
#full_list 
join
( SELECT timecard_header_id, COUNT(*) AS counted
from
(
SELECT distinct timecard_header_id, work_state
FROM
#full_list
where resident_country = 'US' AND  ISNULL(work_country, '') = 'US'
and ISNULL(work_state, '') IN ('AK', 'FL', 'NV', 'NH','SD', 'TN', 'TX', 'WA', 'WY') 
) agg
group by timecard_header_id
) ts
on #full_list.timecard_header_id = ts.timecard_header_id;

UPDATE #full_list set foreign_location_count = counted
FROM
#full_list 
join
( SELECT timecard_header_id, COUNT(*) AS counted
from
(
SELECT distinct timecard_header_id, work_state
FROM
#full_list
where resident_country = 'US' AND  ISNULL(work_country, '') != 'US'
) agg
group by timecard_header_id
) ts
on #full_list.timecard_header_id = ts.timecard_header_id;

SELECT id, check_number, tax_state, tax_country, ROW_NUMBER() OVER(partition by check_number, tax_state, tax_country Order by check_number, tax_state, tax_country) as rownum 
INTO #sequences
FROM #full_list 
where tax_state = resident_state

UPDATE #full_list set resident_state_index = #sequences.rownum
FROM #full_list
join #sequences on #full_list.id = #sequences.id;

SELECT id, check_number, tax_state, tax_country, ROW_NUMBER() OVER(partition by check_number, tax_state, tax_country Order by check_number, tax_state, tax_country) as rownum 
INTO #sequences1
FROM #full_list 
where ISNULL(tax_state, '') != ISNULL(resident_state, '')

UPDATE #full_list set nonresident_state_index = #sequences1.rownum
FROM #full_list
join #sequences1 on #full_list.id = #sequences1.id;

-- resident_state_index

UPDATE #full_list set courtesy_wages = wages
FROM
#full_list 
join
( SELECT timecard_header_id, sum(g_gross) wages
from
(
SELECT timecard_header_id, work_state, work_country, ISNULL(g_gross, 0) g_gross
FROM
#full_list
where (transfer_wages_to_resident_state = 1)
) agg
group by timecard_header_id
) ts
on #full_list.timecard_header_id = ts.timecard_header_id
and resident_state_index = 1


IF OBJECT_ID('tempdb..#pretax_deductions') IS NOT NULL
       DROP TABLE #pretax_deductions;

select Timecard_Header_Id, sum(amount) as pretax_deduction_amount
into #pretax_deductions
from
(
select distinct tch.timecard_header_id, ded.timecard_deduction_id, ded.amount
from #full_list tch
join capspay.tc_timecard_deduction ded (nolock)
on ded.Timecard_Header_Id = tch.Timecard_Header_Id
and ded.is_deleted = 0
and ded.Is_Not_Taken = 0
join capspay.pr_deduction_type dt (nolock)
on ded.deduction_type_id = dt.deduction_type_id
and dt.is_deleted = 0
join capspay.pr_deduction_class dc (nolock)
on dt.deduction_class_id = dc.deduction_class_id
and dc.is_deleted = 0
and ISNULL(dc.symmetry_tax_id, 0) > 0
) ded
group by timecard_header_id;


UPDATE c
SET pretax_deduction = ded.pretax_deduction_amount
FROM #full_list c
JOIN #pretax_deductions ded
on c.timecard_header_id = ded.timecard_header_id;





UPDATE #full_list SET pretax_deduction_rate = ((g_gross + courtesy_wages) / taxing_state_gross)
where taxing_state_gross != 0
--resident_country = 'US' AND  ISNULL(work_country, '') = 'US'
--and ISNULL(work_state, '') NOT IN ('AK', 'FL', 'NV', 'NH','SD', 'TN', 'TX', 'WA', 'WY') 

UPDATE #full_list SET pretax_deduction_rate = 0 WHERE ISNULL(pretax_deduction, 0) = 0;

UPDATE #full_list SET pretax_deduction_share = CASE WHEN ISNULL(pretax_deduction, 0) = 0 THEN 0 ELSE (pretax_deduction * pretax_deduction_rate) END
where pretax_deduction != 0


UPDATE c
SET pretax_deduction_rounding = 
	CASE WHEN ISNULL(c.pretax_deduction, 0) = 0 THEN 0 ELSE CASE WHEN resident_state_index = 1 THEN c.pretax_deduction - sta.amount ELSE 0 END
	END
FROM #full_list c
JOIN
(
select Timecard_Header_Id, sum(pretax_deduction_share) amount
-- from #full_list tch
from
(select timecard_header_id, pretax_deduction_share
from #full_list tch
) ded
group by Timecard_Header_Id
) sta
on c.Timecard_Header_Id = sta.Timecard_Header_Id

UPDATE #full_list SET pretax_deduction_nontax_state = ISNULL(pretax_deduction, 0)
where resident_country = 'US' AND  
(
work_state is null and work_country is null
);

UPDATE #full_list SET pretax_deduction = 0
where resident_country = 'US' AND  
(ISNULL(work_country, '') != 'US'
OR ISNULL(work_state, '') IN ('AK', 'FL', 'NV', 'NH','SD', 'TN', 'TX', 'WA', 'WY') 
)

UPDATE #full_list 
SET subject_wages = 
    CASE WHEN is_nontaxing_state = 1 THEN 0 
	ELSE 
		CASE WHEN transfer_wages_to_resident_state = 1 THEN 0
		ELSE 
			CASE WHEN resident_state_index = 1 THEN ISNULL(courtesy_wages, 0) ELSE 0 
			END 
			+ ISNULL(g_gross, 0) - ISNULL(pretax_deduction_share, 0) - CASE WHEN resident_state_index = 1 THEN ISNULL(pretax_deduction_rounding, 0) ELSE 0 
			END
		END
	END

UPDATE c
SET c.state_count = sta.counted
FROM #full_list c
JOIN
(
select check_number, sum(counted) as counted
from
(
select distinct tch.check_number, work_state, work_country, 1 as counted
from #full_list tch
where  work_state is not null
) agg
group by check_number
) sta
on c.check_number = sta.check_number


UPDATE c
SET federal_wages = sta.amount_calculated_on
FROM #full_list c
JOIN
(SELECT check_number, SUM(amount) amount, SUM(amount_calculated_on) amount_calculated_on
from
(
select distinct tcg.check_number, tax.ps_eor_tax_id, (tax.amount) amount, (tax.amount_calculated_on) amount_calculated_on
FROM #full_list tcg
JOIN capspay.ps_eor_tax tax
on tcg.Timecard_Header_Id = tax.Timecard_Header_Id
and tax.is_deleted = 0
join capspay.pr_tax_type tt
on tax.tax_type_id =  tt.tax_type_id
and tt.is_deleted = 0
and tt.tax_type like '%_FIT_%'
and tt.is_fed = 1
and tt.Is_Employer = 0
) details
GROUP BY check_number
) sta
on c.check_number = sta.check_number

UPDATE c
SET total_state_wages = sta.amount_calculated_on
FROM #full_list c
JOIN
(SELECT check_number, SUM(amount) amount, SUM(amount_calculated_on) amount_calculated_on
from
(
SELECT distinct tcg.check_number, tax.ps_eor_tax_id, (tax.amount) amount, (tax.amount_calculated_on) amount_calculated_on
FROM #full_list tcg
JOIN capspay.ps_eor_tax tax
on tcg.Timecard_Header_Id = tax.Timecard_Header_Id
and tax.is_deleted = 0
join capspay.pr_tax_type tt
on tax.tax_type_id =  tt.tax_type_id
and tt.is_deleted = 0
and tt.tax_type like '%_SIT_%'
and tt.is_fed = 0
and tt.Is_Employer = 0
) details
GROUP BY check_number
) sta
on c.check_number = sta.check_number


UPDATE #full_list set federal_state_wage_variance = ISNULL(federal_wages, 0) - ISNULL(total_state_wages, 0);

UPDATE #full_list set gross_wage_subject_wage_variance = ISNULL(g_gross, 0) - ISNULL(amount_calculated_on, 0);

UPDATE #full_list set subject_wage_correction_amount = subject_wages - ISNULL(amount_calculated_on, 0);
UPDATE #full_list set taxable_wage_correction_amount = subject_wages - ISNULL(taxable_amount, 0);

--DROP TABLE #full_list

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
SET nonresident_state_tax_wage = sta.nonresident_state
FROM #check_list c
JOIN
(select c.Timecard_Header_Id, sum(s.amount_calculated_on) nonresident_state
FROM #check_list c
JOIN #state_tax s
on c.Timecard_Header_Id = s.Timecard_Header_Id
WHERE s.State != c.resident_state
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
SET nonresident_state_tc_earnings = sta.g_gross
FROM #check_list c
JOIN
(select c.Timecard_Header_Id, sum(g.g_gross) g_gross
FROM #check_list c
JOIN #tc_gross g
on c.Timecard_Header_Id = g.Timecard_Header_Id
and g.work_state != c.resident_state and g.country = 'US'
GROUP BY c.Timecard_Header_Id
) sta
on c.timecard_header_id = sta.timecard_header_id


UPDATE #check_list 
SET foreign_tc_earnings = sta.g_gross
FROM #check_list c
JOIN
(select c.Timecard_Header_Id, sum(g.g_gross) g_gross
FROM #check_list c
JOIN #tc_gross g
on c.Timecard_Header_Id = g.Timecard_Header_Id
and ISNULL(g.Country, '') != 'US'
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
		select distinct c.Timecard_Header_Id, g.work_State
		FROM #check_list c
		JOIN #tc_gross g
		on c.Timecard_Header_Id = g.Timecard_Header_Id
		GROUP BY g.work_State, c.Timecard_Header_Id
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


update #check_list 
set resident_wage_adjustment =  federal_tax_wage - total_state_tax_wage - nontax_state_tc_earnings
from #check_list
where federal_tax_wage < 0 and (total_state_tax_wage < federal_tax_wage) and foreign_tc_earnings = 0

update #check_list 
set resident_wage_adjustment =  federal_tax_wage - total_state_tax_wage - nontax_state_tc_earnings
-- set resident_wage_adjustment =  federal_tax_wage - total_state_tax_wage - nontax_state_tc_earnings
where (federal_tax_wage > 0 and (federal_tax_wage < total_state_tax_wage) and foreign_tc_earnings = 0)

update #check_list 
set resident_wage_adjustment =  resident_state_tc_earnings - federal_tax_wage
where (federal_tax_wage != 0) and (resident_state_tax_wage != resident_state_tc_earnings) and foreign_tc_earnings = 0 and resident_wage_adjustment = 0
and federal_tax_wage = total_tc_earnings;



update #check_list 
set resident_wage_adjustment =  ISNULL(foreign_tc_earnings, 0)
from #check_list
where fed_state_wage_diff != 0 AND ISNULL(resident_wage_adjustment, 0)  = 0 and foreign_tc_earnings != 0

IF @P_Adjust_Checks_New = 1
BEGIN
	print ' @P_Adjust_Checks_New = 1'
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
			l.[Timecard_Header_Id]
           ,t.[Tax_Type_Id]
           ,[State_W4_Effective_Date]
           ,[Is_Employee_Tax]
           ,[Is_Supplemental_Pay]
           ,[Is_Pending]
           ,[Country]
           ,[State]
           ,0 AS AMOUNT
           ,l.subject_wage_correction_amount AS Amount_Calculated_On
           ,l.taxable_wage_correction_amount AS Taxable_Amount
           ,([Tax_Rate]) AS tax_rate
           ,t.[Geocode]
           ,[Pay_Year_Month]
           ,[Orig_Pay_Year_Month]
           ,t.[Tax_Type]
           ,[Is_Deleted]
           ,0 AS Update_Count
           ,GETDATE() AS Created_On
           ,GETDATE() AS Updated_on
           ,707 -- @P_User_Id
           ,[Timecard_Header_Void_Id]
FROM #full_list l JOIN capspay.ps_eor_tax t
on l.ps_eor_tax_id = t.Ps_Eor_Tax_Id
and t.is_deleted = 0
and l.subject_wage_correction_amount != 0
and l.tax_state is not null
and l.ps_eor_tax_id is not null


/* create new ps_eor_tax entries where a taxing/work state for nonresidents */
-- DROP TABLE #t_missing_ps_eor_tax
/* 2019-10-11 */
IF @P_Add_Missing_Tax_Records = 1
BEGIN
	SELECT
			l.[Timecard_Header_Id]
           ,t.[Tax_Type_Id]
           ,[State_W4_Effective_Date]
           ,1 AS [Is_Employee_Tax]
           ,0 AS [Is_Supplemental_Pay]
           ,0 AS [Is_Pending]
           ,l.work_country AS country
           ,l.work_state AS [state]
           ,0 AS amount
           ,l.subject_wage_correction_amount AS Amount_Calculated_On
           ,l.taxable_wage_correction_amount AS Taxable_Amount
           ,0 AS tax_rate
           ,t.[Geocode]
           ,FORMAT(l.pay_date, 'yyyyMM') AS pay_year_month
           ,[Orig_Pay_Year_Month]
           ,t.[Tax_Type]
           ,0 as [Is_Deleted]
           ,0 AS Update_Count
           ,GETDATE() AS Created_On
           ,GETDATE() AS Updated_on
           ,707 AS updated_by -- @P_User_Id
           ,[Timecard_Header_Void_Id]
INTO #t_missing_ps_eor_tax
FROM #full_list l LEFT JOIN capspay.ps_eor_tax t
on l.ps_eor_tax_id = t.Ps_Eor_Tax_Id
and t.is_deleted = 0
and l.subject_wage_correction_amount != 0
and l.tax_state is null
and l.ps_eor_tax_id is null
WHERE l.subject_wage_correction_amount != 0
AND l.work_state NOT IN ('AK', 'FL', 'NV', 'NH','SD', 'TN', 'TX', 'WA', 'WY') 
AND l.work_country = 'US'

UPDATE tax 
SET tax_type_id = tt.tax_type_id, tax_type = tt.tax_type, Geocode = LEFT(tt.Tax_Type, 11)
FROM #t_missing_ps_eor_tax tax 
JOIN capspay.pr_tax_type tt
ON tax.state = tt.state
AND tt.Is_Employer = 0
AND tt.Is_State = 1
AND tt.Tax_Type LIKE '%-SIT-0%'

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
SELECT [Timecard_Header_Id]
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
           ,[Timecard_Header_Void_Id]
		   FROM #t_missing_ps_eor_tax 
	END	   
END

IF @P_Fix_Non_Tax_States = 1
BEGIN
	print ' @P_Fix_Non_Tax_States = 1'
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
           ,adj.[Tax_Type_Id]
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
           ,adj.[Geocode]
           ,[Pay_Year_Month]
           ,[Orig_Pay_Year_Month]
           ,adj.[Tax_Type]
           ,[Is_Deleted]
           ,0 AS Update_Count
           ,GETDATE() AS Created_On
           ,GETDATE() AS Updated_on
           ,707 -- @P_User_Id
           ,[Timecard_Header_Void_Id]
	FROM CapsPay.ps_eor_tax adj
	JOIN
	(
		select * from #check_list where resident_wage_adjustment != 0 AND ISNULL(copy_ps_eor_tax_id, 0) != 0 
	) list
	on adj.Ps_Eor_Tax_Id = list.copy_ps_eor_tax_id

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
			AND tt.tax_type LIKE '%-SIT-0%';
			
			UPDATE #t_ps_eor_tax 
			SET Geocode = #t_geocodes.Geocode
			FROM #t_ps_eor_tax
			JOIN #t_geocodes on #t_ps_eor_tax.tax_type_id = #t_geocodes.Tax_Type_Id;

			IF @P_Fix_Non_Tax_States = 1 
			BEGIN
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
			END
			
	   END


    UPDATE #check_list SET is_fixed = 1; -- WHERE resident_wage_adjustment != 0 AND ISNULL(copy_ps_eor_tax_id, 0) != 0 ;

	   -- pass #2: recompute tax liability amounts versus timecard gross amounts
	   -- if timecard amounts do not match tax liability add records to tax liability to match timecard 
	   -- amounts only if the amounts involve taxes that have state income taxes

TRUNCATE TABLE #state_tax;
INSERT INTO #state_tax(Timecard_Header_Id, ps_eor_tax_id, State, amount, amount_calculated_on, taxable_amount)
SELECT tax.Timecard_Header_Id, MAX(tax.Ps_Eor_Tax_Id) ps_eor_tax_id, tax.State, SUM(ISNULL(tax.amount, 0)) amount, SUM(ISNULL(tax.amount_calculated_on, 0)) amount_calculated_on, SUM(ISNULL(tax.taxable_amount, 0)) taxable_amount
FROM #check_list tcg
JOIN capspay.ps_eor_tax tax
on tcg.Timecard_Header_Id = tax.Timecard_Header_Id
and tax.is_deleted = 0
join capspay.pr_tax_type tt
on tax.tax_type_id =  tt.tax_type_id
and tt.is_deleted = 0
and tt.tax_type like '%-SIT-0%'
and tt.is_state = 1
and tt.Is_Employer = 0
GROUP BY tax.Timecard_Header_Id, tax.State;
	INSERT INTO #check_list (invoice_group_id, pay_sheet_id, batch_id, check_number, Timecard_Header_Id, missing_state, amount_calculated_on, work_state, work_country, work_location, timecard_gross, copy_ps_eor_tax_id, Last_Name, First_Name, resident_state, resident_country, ssn, pay_date, Eor_Employee_Id, Employee_Type, Location_Id, corp_code, is_fixed, tax_state)
	SELECT ps.Invoice_Group_Id, tch.pay_sheet_id, tch.Batch_Id, ps.Check_Number, details.timecard_header_id, details.missing_state, ISNULL(amount_calculated_on, 0) AS amount_calculated_on, work_State, details.Country, '', ISNULL(g_gross, 0) timecard_gross, ps_eor_tax_id, ps.Last_Name, ps.First_Name, addr.State, addr.Country, ps.ssn, ig.pay_date, tch.Eor_Employee_Id, et.Employee_Type, 0, eor.Corp_Code, 0, tax_state
	FROM
	(
	SELECT COALESCE(t.timecard_header_id, g.Timecard_Header_Id) timecard_header_id,
	CASE WHEN t.ps_eor_tax_id is null then g.work_state else '' end as missing_state, 
	t.amount_calculated_on, g.work_state,t.state, g.Country, g.g_gross, t.ps_eor_tax_id, t.State as tax_state
	FROM 
	#state_tax t FULL OUTER JOIN #tc_gross g
	on t.State = g.work_State
	and t.Timecard_Header_Id = g.Timecard_Header_Id
	and g.work_State not in ('AK', 'FL', 'NV', 'NH','SD', 'TN', 'TX', 'WA', 'WY') 
	) details
	JOIN capspay.tc_timecard_header tch
	on details.timecard_header_id = tch.Timecard_Header_Id
	and tch.is_deleted = 0
	join capspay.ps_pay_sheet ps on tch.Pay_Sheet_Id = ps.pay_sheet_id
	and ps.is_deleted = 0
	join capspay.aa_employee_type et
	on ps.Employee_Type_Id = et.Employee_Type_Id
	and et.is_deleted = 0
	join capspay.pr_invoice_group ig 
	on ps.Invoice_Group_Id = ig.Invoice_Group_Id
	and ig.is_deleted = 0
	join capspay.aa_eor eor
	on ig.eor_id = eor.eor_id
	and eor.is_deleted = 0
	left join capspay.eo_eor_employee_address addr
	on ps.Eor_Employee_Address_Res_Id = addr.Eor_Employee_Address_Id
	and addr.is_deleted = 0
	-- WHERE (amount_calculated_on != g_gross) and amount_calculated_on is not null and g_gross is not null
	WHERE (details.missing_state != '' or work_state is null) OR (isnull(amount_calculated_on, 0) != isnull(g_gross, 0));

	UPDATE #check_list 
	SET foreign_tc_earnings = sta.g_gross
	FROM #check_list c
	JOIN
	(select c.Timecard_Header_Id, sum(g.g_gross) g_gross
	FROM #check_list c
	JOIN #tc_gross g
	on c.Timecard_Header_Id = g.Timecard_Header_Id
	and ISNULL(g.Country, '') != 'US'
	GROUP BY c.Timecard_Header_Id
	) sta
	on c.timecard_header_id = sta.timecard_header_id



	DELETE FROM #check_list where missing_state IN ('AK', 'FL', 'NV', 'NH','SD', 'TN', 'TX', 'WA', 'WY') 
	OR work_state IN ('AK', 'FL', 'NV', 'NH','SD', 'TN', 'TX', 'WA', 'WY') 

	UPDATE #check_list SET is_fixed = 1 WHERE foreign_tc_earnings != 0;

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
           ,adj.[Tax_Type_Id]
           ,[State_W4_Effective_Date]
           ,[Is_Employee_Tax]
           ,[Is_Supplemental_Pay]
           ,[Is_Pending]
           ,[Country]
           ,[State]
           ,0 AS AMOUNT
           ,isnull(list.timecard_gross, 0) - isnull(list.amount_calculated_on, 0) AS Amount_Calculated_On
           ,isnull(list.timecard_gross, 0) - isnull(list.amount_calculated_on, 0) AS Taxable_Amount
           ,-([Tax_Rate]) AS tax_rate
           ,adj.[Geocode]
           ,[Pay_Year_Month]
           ,[Orig_Pay_Year_Month]
           ,adj.[Tax_Type]
           ,[Is_Deleted]
           ,0 AS Update_Count
           ,GETDATE() AS Created_On
           ,GETDATE() AS Updated_on
           ,@P_User_Id
           ,NULL
	FROM CapsPay.ps_eor_tax adj
	JOIN
	(
		select * from #check_list where (isnull(timecard_gross, 0) - isnull(amount_calculated_on, 0)) != 0 AND ISNULL(copy_ps_eor_tax_id, 0) != 0 AND is_fixed = 0 AND employee_type != 'CORP'  and work_country = 'US'
	) list
	on adj.Ps_Eor_Tax_Id = list.copy_ps_eor_tax_id
    UPDATE #check_list SET is_fixed = 1 WHERE (isnull(timecard_gross, 0) - isnull(amount_calculated_on, 0)) != 0 AND ISNULL(copy_ps_eor_tax_id, 0) != 0 AND is_fixed = 0 AND employee_type != 'CORP' and work_country = 'US'
END


UPDATE #check_list SET geocode = gc.Geocode, tax_type_id = gc.Tax_Type_Id, tax_type = gc.Tax_Type
FROM #check_list list JOIN #t_geocodes gc on list.work_state = gc.state and list.work_country = gc.country;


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
           ,NULL as State_W4_Effective_Date
           ,1 as is_employee_tax
           ,0 as is_supplemental_pay
           ,0 as is_pending
           ,[work_Country]
           ,[work_State]
           ,0 AS AMOUNT
           ,isnull(list.timecard_gross, 0) - isnull(list.amount_calculated_on, 0) AS Amount_Calculated_On
           ,isnull(list.timecard_gross, 0) - isnull(list.amount_calculated_on, 0) AS Taxable_Amount
           ,0 AS tax_rate
           ,[Geocode]
           ,FORMAT(pay_date, 'yyyyMM') AS pay_year_month
           ,NULL
           ,[Tax_Type]
           ,0
           ,0 AS Update_Count
           ,GETDATE() AS Created_On
           ,GETDATE() AS Updated_on
           ,@P_User_Id
           ,NULL
	FROM 
	(
		select * from #check_list where (isnull(timecard_gross, 0) - isnull(amount_calculated_on, 0)) != 0 AND ISNULL(copy_ps_eor_tax_id, 0) = 0 AND is_fixed = 0 AND employee_type != 'CORP' and work_country = 'US'
	) list

    UPDATE #check_list SET is_fixed = 1 WHERE (isnull(timecard_gross, 0) - isnull(amount_calculated_on, 0)) != 0 AND ISNULL(copy_ps_eor_tax_id, 0) = 0 AND is_fixed = 0 AND employee_type != 'CORP' and work_country = 'US'
END



