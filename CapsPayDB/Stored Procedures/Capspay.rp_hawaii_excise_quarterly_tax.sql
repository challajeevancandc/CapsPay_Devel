SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE PROC [CapsPay].[rp_hawaii_excise_quarterly_tax]
AS
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

/*
exec [CapsPay].[rp_hawaii_excise_quarterly_tax]
*/

DECLARE @start_date DATE , @end_date DATE
--, @cut_off DATE

DECLARE @TempTable TABLE
(
    [Date] DATETIME
);

INSERT INTO @TempTable
(
    [Date]
)
VALUES
(GETDATE());

--This is incorrect, it gets the current quarter date range but the report runs for the previous quarter
--SET @start_date = (SELECT DATEFROMPARTS(DATEPART(YEAR, [Date]), (CONVERT(VARCHAR(3), DATENAME(QUARTER, [Date])) * 3) - 2, 1) FROM @TempTable) 
--SET @end_date   = (SELECT EOMONTH(DATEFROMPARTS(DATEPART(YEAR, [Date]), CONVERT(VARCHAR(3), DATENAME(QUARTER, [Date])) * 3, 1)) FROM @TempTable)
--SET @cut_off = '2024-08-21'

-- This gets the correct date range for previous quarter
SET @start_date = (SELECT DATEADD(QUARTER, DATEDIFF(QUARTER, 0, [Date]) - 1, 0) FROM @TempTable)
SET @end_date = (SELECT DATEADD(dd, -1, DATEADD(qq, DATEDIFF(qq, 0, [Date]), 0)) FROM @TempTable)

--SELECT @start_date,@end_date


--DROP TABLE IF EXISTS #Post_cutoff
;WITH Post_cutoff AS
(
SELECT DISTINCT 
	   --eem.last_name , 
       --eem.first_name ,
       --eem.ssn ,
	   tax.Timecard_Billing_Tax_Id,
	   E.Corp_Code,     
	   cl.Am_Customer_Num,
       tch.batch_id,
	   inv.Invoice_Num,
       ig.Pay_Date , 
	   County = CASE WHEN tt.Description LIKE '%hawaii%' THEN 'HAWAII'
					WHEN tt.Description LIKE '%oahu%' THEN 'OAHU'
					WHEN tt.Description LIKE '%maui%'  THEN 'MAUI'
					WHEN tt.Description LIKE '%kauai%' THEN 'KAUAI'
					END,
       tt.tax_type_id,
       tt.tax_type,
       tax.description,
       isnull(tax.amount, 0)  AS Tax ,
       isnull(tax.amount_billed_on, 0) AS Subject_Amount,
	   isnull(tax.Tax_Rate, 0) as Tax_rate,
	   ee.Employee_Type_Id       
FROM capspay.tc_timecard_billing_tax tax(NOLOCK)
     JOIN capspay.pr_tax_type tt(NOLOCK) ON tax.tax_type_id = tt.tax_type_id
                                            AND tax.is_deleted = 0
											AND tt.Is_Deleted = 0
	 JOIN [CapsPay].[Pr_Tax_Non_Symmetry] nst (nolock) ON tt.tax_type_id = nst.tax_type_id
													AND tt.state = 'HI' 
													--AND tt.is_deleted = 0
													AND nst.Is_Deleted = 0
     JOIN capspay.tc_timecard_header tch(NOLOCK) ON tax.timecard_header_id = tch.timecard_header_id
                                                    AND tch.is_deleted = 0
													--AND tch.batch_id IN (1698548,1698548)
	 JOIN CapsPay.Pa_Batch ba (nolock) ON ba.Batch_Id = tch.Batch_Id
											AND ba.Is_Deleted = 0
	  JOIN capspay.pr_invoice inv (nolock)	ON inv.invoice_id = ba.invoice_id
												AND inv.Is_Deleted = 0
	  JOIN capspay.pr_invoice_group ig (nolock) ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
														AND ig.is_deleted = 0
														--and inv.Invoice_Group_Id is not null
     JOIN capspay.eo_eor_employee ee(NOLOCK) ON tch.eor_employee_id = ee.eor_employee_id
                                                AND ee.is_deleted = 0
     JOIN capspay.eo_eor_employee_master eem(NOLOCK) ON ee.eor_employee_master_id = eem.eor_employee_master_id
                                                        AND eem.is_deleted = 0
	 JOIN CapsPay.Aa_Eor e ON e.Eor_Id = ee.Eor_Id
							AND E.Is_Deleted = 0 
	 JOIN CapsPay.Cl_Project proj ON proj.Project_Id = ba.Project_Id AND proj.Is_Deleted=0
	 JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
WHERE nst.Is_Eor_Tax = 0
AND ig.is_sent_to_accounting = 1
AND ig.pay_date between @start_date and @end_date
AND tt.Tax_Type_Id IN  (13236,13237,13238,13239)
)

SELECT 
       --CTE.Timecard_Billing_Tax_Id,
       CTE.Corp_Code,
	   CTE.Am_Customer_Num,
       CTE.Batch_Id,
       CTE.Invoice_Num,
       CTE.Pay_Date,
       CTE.County,
       CTE.Tax_Type_Id,
       CTE.Tax_Type,
       CTE.Description,
       SUM(CTE.Tax) AS Tax,
       SUM(CTE.Subject_Amount) AS Subject_Amount,
       MAX(CTE.Tax_Rate) as Tax_Rate
	   --cte.Employee_Type_Id
--INTO #Post_cutoff
FROM Post_cutoff CTE
GROUP BY 
	   CTE.Corp_Code,
	   CTE.Am_Customer_Num,
       CTE.Batch_Id,
       CTE.Invoice_Num,
       CTE.Pay_Date,
       CTE.County,
       CTE.Tax_Type_Id,
       CTE.Tax_Type,
       CTE.Description
       --CTE.Tax_Rate
	  -- cte.Employee_Type_Id
ORDER BY CTE.Pay_Date DESC, CTE.Corp_Code, CTE.Am_Customer_Num, CTE.Invoice_Num


END

/*
Old Code Post 8.16 Ji Seo Request 

DECLARE @start_date DATE , @end_date DATE 
DECLARE @TempTable TABLE
(
    [Date] DATETIME
);

INSERT INTO @TempTable
(
    [Date]
)
VALUES
(GETDATE());

SET @start_date = (SELECT DATEFROMPARTS(DATEPART(YEAR, [Date]), (CONVERT(VARCHAR(3), DATENAME(QUARTER, [Date])) * 3) - 2, 1) FROM @TempTable)
SET @end_date   = (SELECT EOMONTH(DATEFROMPARTS(DATEPART(YEAR, [Date]), CONVERT(VARCHAR(3), DATENAME(QUARTER, [Date])) * 3, 1)) FROM @TempTable)

--SELECT @start_date, @end_date


 DECLARE @hawaii_wages TABLE
 (
	state				VARCHAR(15),
	project_id			int	,
	batch_id			bigint	,
	Eor_Employee_Id		int	,
	timecard_header_id	bigint	,
	invoice_num			bigint	,
	corp_code			VARCHAR(5)	,
	pay_date			date	,
	county				VARCHAR(50),
	project_location_count	int	,
	employee_count		int	,
	employee_project_location_count	int	,
	employee_county_count	int	,
	g_gross	decimal					(38 ,2),    
	timecard_total	decimal			(16 ,2),    
	prorated_amount	decimal			(16 ,6),    
	timecard_handling_fee	decimal	(8  ,2),    
	handling_fee	decimal			(8  ,2),    
	hawaii_fee	decimal				(8  ,2)    
 )


DECLARE  @all_wages TABLE 
(
timecard_header_id	bigint	,  
gross	decimal	(17,2) 
)


DECLARE  @tch TABLE 
(
timecard_header_id	bigint
)

DECLARE  @location_count TABLE 
(
	invoice_num	BIGINT,
	timecard_header_id	BIGINT,
	location_count	int
)

DECLARE  @employee_count TABLE 
(
	invoice_num BIGINT , 
	Eor_Employee_Id INT , 
	employee_count INT
)
DECLARE  @employee_county_count TABLE 
(
		invoice_num	bigint	,
		eor_employee_id	int	,
		county	varchar	(50),
		county_count	int	
)

DECLARE  @hi_counties TABLE 
(
	partial_geocode	varchar	(7),
	county	varchar	(50)
)

DECLARE  @county_tax TABLE 
(
	tax_type_id	int	,
	tax_type	varchar	(50),
	description	varchar	(255),
	tax_rate	decimal	(9),
	county	varchar	(50),
	partial_geocode	varchar	(7)
)

INSERT INTO @hi_counties
(
    partial_geocode,
    county
)
select concat(c.state_id, '-', c.county_id,'-') as partial_geocode, c.name as county
from [CapsPay].[Symmetry_Locations_States] s
join [CapsPay].[Symmetry_Locations_Counties] c
on s.state_id = c.state_id
-- and s.state_abbrev='HI'

INSERT INTO @hawaii_wages
(
    state,
    project_id,
    batch_id,
    Eor_Employee_Id,
    timecard_header_id,
    invoice_num,
    corp_code,
    pay_date,
    county,
    project_location_count,
    employee_count,
    employee_project_location_count,
    employee_county_count,
    g_gross,
    timecard_total,
    prorated_amount,
    timecard_handling_fee,
    handling_fee,
    hawaii_fee
)
select state, project_id, batch_id, Eor_Employee_Id, timecard_header_id, invoice_num, corp_code, pay_date, county, 
project_location_count,
employee_count,
employee_project_location_count,
employee_county_count,
sum(g_gross) g_gross,
timecard_total,
prorated_amount,
timecard_handling_fee,
handling_fee,
hawaii_fee

from
(
select pl.state, pl.project_id, tch.batch_id, tch.Eor_Employee_Id, tcg.timecard_header_id, inv.invoice_num, eor.corp_code, ig.pay_date, cty.county, 
CONVERT(INT, 0) as project_location_count,
CONVERT(INT, 0) as employee_count,
CONVERT(INT, 0) as employee_project_location_count,
CONVERT(INT, 0) as employee_county_count,
sum(ISNULL(tcg.g_gross, 0)) g_gross,
CONVERT(decimal(16, 2), 0) as timecard_total,
CONVERT(decimal(16, 6), 0) as prorated_amount,
CONVERT(decimal(8, 2), 0) as timecard_handling_fee,
CONVERT(decimal(8, 2), 0) as handling_fee,
CONVERT(decimal(8, 2), 0) as hawaii_fee
-- into @hawaii_wages
FROM capspay.pa_batch ba (nolock)
join capspay.tc_timecard_header tch (nolock)
on tch.batch_id = ba.batch_id
and tch.is_deleted = 0
and ba.Pay_Date between @start_date and @end_date
join capspay.tc_timecard_gross tcg (nolock)
on tch.timecard_header_id =tcg.timecard_header_id
and tcg.is_deleted = 0
and tcg.is_taxable = 1
join capspay.su_location sloc (nolock)
on tcg.location_id = sloc.location_id
join capspay.cl_project_location pl (nolock)
on tcg.project_location_id = pl.project_location_id
-- and pl.state ='HI'
join @hi_counties cty
on left(pl.geocode, 7) = cty.partial_geocode
join capspay.cl_project proj (nolock)
on ba.Project_Id = proj.Project_Id
and proj.is_deleted = 0
join  capspay.cl_client cli (nolock)
on proj.client_id = cli.client_id
and cli.is_deleted = 0
left join capspay.pr_invoice inv (nolock)
on inv.invoice_id = ba.invoice_id
and inv.is_deleted = 0
and ba.invoice_id is not null
left join capspay.pr_invoice_group ig (nolock)
on inv.Invoice_Group_Id = ig.Invoice_Group_Id
and ig.is_deleted = 0
and inv.Invoice_Group_Id is not null
and inv.is_deleted = 0
and ig.pay_date between @start_date and @end_date
join capspay.aa_eor eor (nolock)
on cli.eor_id = eor.eor_id
and eor.is_deleted = 0
group by pl.state, pl.project_id, tcg.timecard_header_id, inv.invoice_num, eor.corp_code, ig.pay_date, tch.batch_id, cty.county, tch.Eor_Employee_Id
union all
select pl.state, pl.project_id, tch.batch_id, tch.Eor_Employee_Id, tce.timecard_header_id, inv.invoice_num, eor.corp_code, ig.pay_date ,cty.county, 
CONVERT(INT, 0) as project_location_count,
CONVERT(INT, 0) as employee_count,
CONVERT(INT, 0) as employee_project_location_count,
CONVERT(INT, 0) as employee_county_count,
sum(ISNULL(tce.Expense_Amount, 0)) g_gross,
CONVERT(decimal(16, 2), 0) as timecard_total,
CONVERT(decimal(8, 2), 0) as prorated_amount,
CONVERT(decimal(8, 2), 0) as timecard_handling_fee,
CONVERT(decimal(8, 2), 0) as handling_fee,
CONVERT(decimal(8, 2), 0) as hawaii_fee
FROM capspay.pr_invoice_group ig (nolock)
join capspay.pr_invoice inv (nolock)
on ig.invoice_group_id = inv.invoice_group_id
and ig.is_deleted = 0
and inv.is_deleted = 0
and ig.is_sent_to_accounting  = 1
and ig.pay_date between @start_date and @end_date
join capspay.pa_batch ba (nolock)
on inv.invoice_id = ba.invoice_id
and ba.is_deleted = 0
join capspay.tc_timecard_header tch (nolock)
on tch.batch_id = ba.batch_id
and tch.is_deleted = 0
join capspay.tc_expense tce (nolock)
on tch.timecard_header_id =tce.timecard_header_id
and tce.is_deleted = 0
and tce.is_taxable = 1
join capspay.su_location sloc (nolock)
on tce.location_id = sloc.location_id
join capspay.cl_project_location pl (nolock)
on tce.project_location_id = pl.project_location_id
-- and pl.state ='HI'
join capspay.aa_eor eor (nolock)
on ig.eor_id = eor.eor_id
and eor.is_deleted = 0
left join @hi_counties cty
on left(pl.geocode, 7) = cty.partial_geocode
group by pl.state, pl.project_id, tce.timecard_header_id, inv.invoice_num, eor.corp_code, ig.pay_date, tch.batch_id, cty.county, tch.Eor_Employee_Id
union all
select pl.state, pl.project_id, tch.batch_id, tch.Eor_Employee_Id, tco.timecard_header_id, inv.invoice_num, eor.corp_code, ig.pay_date , cty.county, 
CONVERT(INT, 0) as project_location_count,
CONVERT(INT, 0) as employee_count,
CONVERT(INT, 0) as employee_project_location_count,
CONVERT(INT, 0) as employee_county_count,
sum(ISNULL(tco.Other_Pay_Total_Gross, 0)) g_gross,
CONVERT(decimal(16, 2), 0) as timecard_total,
CONVERT(decimal(8, 2), 0) as prorated_amount,
CONVERT(decimal(8, 2), 0) as timecard_handling_fee,
CONVERT(decimal(8, 2), 0) as handling_fee,
CONVERT(decimal(8, 2), 0) as hawaii_fee
FROM capspay.pr_invoice_group ig (nolock)
join capspay.pr_invoice inv (nolock)
on ig.invoice_group_id = inv.invoice_group_id
and ig.is_deleted = 0
and inv.is_deleted = 0
and ig.is_sent_to_accounting  = 1
and ig.pay_date between @start_date and @end_date
join capspay.pa_batch ba (nolock)
on inv.invoice_id = ba.invoice_id
and ba.is_deleted = 0
join capspay.tc_timecard_header tch (nolock)
on tch.batch_id = ba.batch_id
and tch.is_deleted = 0
join capspay.tc_other_pay tco (nolock)
on tch.timecard_header_id =tco.timecard_header_id
and tco.is_deleted = 0
and tco.is_taxable = 1
join capspay.su_location sloc (nolock)
on tch.location_id = sloc.location_id
join capspay.cl_project_location pl (nolock)
on tch.project_location_id = pl.project_location_id
--- and pl.state ='HI'
join capspay.aa_eor eor (nolock)
on ig.eor_id = eor.eor_id
and eor.is_deleted = 0
left join @hi_counties cty
on left(pl.geocode, 7) = cty.partial_geocode
group by pl.state, pl.project_id, tco.timecard_header_id, inv.invoice_num, eor.corp_code, ig.pay_date, tch.batch_id, cty.county, tch.Eor_Employee_Id
) hi_wages
group by state, project_id, batch_id, Eor_Employee_Id, timecard_header_id, invoice_num, corp_code, pay_date, county, 
project_location_count,
employee_count,
employee_project_location_count,
employee_county_count,
timecard_total,
prorated_amount,
timecard_handling_fee,
handling_fee,
hawaii_fee


INSERT INTO @location_count
(
    invoice_num,
    timecard_header_id,
    location_count
)
select invoice_num, timecard_header_id, count(*) as location_count 
FROM @hawaii_wages 
GROUP by invoice_num, timecard_header_id

INSERT INTO @employee_count
(
    invoice_num,
    Eor_Employee_Id,
    employee_count
)
SELECT invoice_num, Eor_Employee_Id, count(*) as employee_count 
FROM @hawaii_wages 
GROUP by invoice_num, Eor_Employee_Id

INSERT INTO @employee_county_count
(
    invoice_num,
    eor_employee_id,
    county,
    county_count
)

SELECT invoice_num, eor_employee_id, county, count(*) as county_count 
from
(
SELECT distinct Invoice_Num, Eor_Employee_Id, county 
FROM @hawaii_wages 
) county_count
group by invoice_num, Eor_Employee_Id, county


update HW
set project_location_count =LC.location_count
from @location_count LC
INNER JOIN @hawaii_wages HW ON HW.Timecard_Header_Id = LC.Timecard_Header_Id;


update HW
set employee_count =EC.employee_count
from @employee_count EC
INNER JOIN @hawaii_wages HW ON HW.invoice_num = EC.invoice_num
and HW.Eor_Employee_Id = EC.Eor_Employee_Id;


update HW
set employee_county_count =ECC.county_count
from @employee_county_count ECC
INNER JOIN @hawaii_wages HW ON HW.invoice_num = ECC.invoice_num
and HW.Eor_Employee_Id = ECC.Eor_Employee_Id;

INSERT INTO @tch
(
    timecard_header_id
)
select distinct timecard_header_id 
FROM @hawaii_wages

INSERT INTO @all_wages
(
    timecard_header_id,
    gross
)
select timecard_header_id, sum(gross) gross
from
(
select tch.timecard_header_id, sum(g_gross) gross
from @tch tch
join capspay.tc_timecard_gross tcg (nolock)
on tch.Timecard_Header_Id = tcg.Timecard_Header_Id
and tcg.is_deleted = 0
group by tch.Timecard_Header_Id
union all
select tch.timecard_header_id, sum(tce.Expense_Amount) gross
from @tch tch
join capspay.Tc_Expense tce (nolock)
on tch.Timecard_Header_Id = tce.Timecard_Header_Id
and tce.is_deleted = 0
and tce.Is_Taxable=1
group by tch.Timecard_Header_Id
union all
select tch.timecard_header_id, sum(tco.Other_Pay_Total_Gross) gross
from @tch tch
join capspay.Tc_Other_Pay tco (nolock)
on tch.Timecard_Header_Id = tco.Timecard_Header_Id
and tco.is_deleted = 0
and tco.Is_Taxable=1
group by tch.Timecard_Header_Id
) all_wages
group by Timecard_Header_Id


UPDATE w
set w.timecard_total = a.gross
from @hawaii_wages w
join @all_wages a
on w.Timecard_Header_Id = a.Timecard_Header_Id


update @hawaii_wages
set prorated_amount = case when timecard_total = 0 then 0 else (g_gross / timecard_total) end;


update w
set w.handling_fee = agg.fee, 
w.timecard_handling_fee=agg.fee
from @hawaii_wages w
join
(
select 
w.timecard_header_id, sum(f.amount) fee
from @tch w
join capspay.tc_timecard_billing_fee f (nolock)
on w.timecard_header_id = f.timecard_header_id
and f.is_deleted = 0
and f.description not like '%postage%'
group by w.Timecard_Header_Id
) agg
on w.Timecard_Header_Id = agg.Timecard_Header_Id



update w
set handling_fee = ROUND(handling_fee * prorated_amount, 2)
from @hawaii_wages w

update w
set hawaii_fee = handling_fee
from @hawaii_wages w

update w
set hawaii_fee = 0
from @hawaii_wages w
where w.State != 'HI'

INSERT INTO @county_tax
(
    tax_type_id,
    tax_type,
    description,
    tax_rate,
    county,
    partial_geocode
)
select tt.tax_type_id, tt.tax_type, tt.description, nst.tax_rate, upper(counties.county) as county, partial_geocode
from capspay.pr_tax_type tt
join [CapsPay].[Pr_Tax_Non_Symmetry] nst
on tt.tax_type_id = nst.tax_type_id
and tt.state = 'HI' AND tt.is_deleted = 0
join (
select concat(c.state_id, '-', c.county_id,'-') as partial_geocode, --case when c.name = 'Honolulu' then 'OAHU' else UPPER(c.name) end as county
UPPER(c.name) as county
from [CapsPay].[Symmetry_Locations_States] s
join [CapsPay].[Symmetry_Locations_Counties] c
on s.state_id = c.state_id
and s.state_abbrev='HI'
) counties
on left(tt.tax_type, 7) = counties.partial_geocode



SELECT Corp_Code, batch_id, 
Invoice_Number, Pay_Date, case when ISNULL(ct.county, SPACE(50))='HONOLULU' THEN 'OAHU' ELSE ISNULL(ct.county, SPACE(50)) END as county, handling_fee,  ROUND((handling_fee * tax_rate) / 100.00, 2) AS tax, 
CT.tax_rate
FROM
(
select Corp_Code, w.batch_id, w.Invoice_Num as Invoice_Number, w.Pay_Date, ISNULL(county, SPACE(50)) AS county, SUM(handling_fee) handling_fee,
ba.batch_status, ig.Is_Sent_To_Accounting, ig.Is_Finalized, ig.Finalized_Date
from @hawaii_wages w
join capspay.pa_batch ba
on w.Batch_Id = ba.Batch_Id
and ba.is_deleted = 0
left join capspay.pr_invoice inv
on w.Invoice_Num = inv.Invoice_Num
and inv.is_deleted = 0
join capspay.pr_invoice_group ig
on inv.Invoice_Group_Id = ig.Invoice_Group_Id
and ig.is_deleted = 0
and ig.Pay_Date BETWEEN @start_date and @end_date
group by Corp_Code, w.Invoice_Num , w.Pay_Date, county, w.batch_id, ig.Is_Sent_To_Accounting, ig.Is_Finalized, ig.Finalized_Date, ba.Batch_Status
having (county like '%hawaii%' or county like '%honolulu%' or county like '%maui%' or county like 'kauai%')
) agg
JOIN @county_tax ct
on ltrim(rtrim(agg.county)) = ltrim(rtrim(ct.county))
order by Corp_Code, Pay_Date

END

GO
*/
GO


