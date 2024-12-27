SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [Capspay].[rp_nfl_equifax_employee_rpt]
As
Begin
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

-- EMPLOYEE INFORMATION

--exec Capspay.rp_nfl_equifax_employee_rpt

--Droping Temp Tables 
IF OBJECT_ID('tempdb..#projinfo') IS NOT NULL
DROP TABLE #projinfo
IF OBJECT_ID('tempdb..#empinfo') IS NOT NULL
DROP TABLE #empinfo
IF OBJECT_ID('tempdb..#calcrate') IS NOT NULL
DROP TABLE #calcrate
IF OBJECT_ID('tempdb..#enddate') IS NOT NULL
DROP TABLE #enddate
IF OBJECT_ID('tempdb..#titleinfo') IS NOT NULL
DROP TABLE #titleinfo
IF OBJECT_ID('tempdb..#finalemployee') IS NOT NULL
DROP TABLE #finalemployee
IF OBJECT_ID('tempdb..#tt') IS NOT NULL
DROP TABLE #tt
IF OBJECT_ID('tempdb..#Jt') IS NOT NULL
DROP TABLE #jt

SELECT
	ssn
	,Eor_Employee_Id
	,stat
	,CASE
		WHEN zz.Eor_Hire_Date IS NULL THEN zz.created_on
		ELSE zz.Eor_Hire_Date
		END AS hire_date
	,CASE
		WHEN zz.stat = 'I' THEN zz.Updated_On
		ELSE zz.term_date
		END AS term_date
	,first_name
	,last_name
	,middle_initial
	,pay_frequency
	,Addr_Line_1
	,Addr_Line_2
	,city
	,state
	,zip
	,country
	,email
	,birth_date
	,gender
INTO #empinfo
FROM
(
	SELECT DISTINCT
	ps_ps.Eor_Employee_Id
	,mast.SSN
	,CASE
		WHEN eo_emp.status = 'A' THEN 'A'
		WHEN eo_emp.status = 'T' THEN 'G'
		WHEN eo_emp.status IN ('I','N','X') THEN 'I'
		ELSE 'I'
		END AS stat
	,eo_emp.Eor_Hire_Date
	,eo_emp.Created_On
	,ISNULL(eo_emp.term_date,'') AS term_date
	,eo_emp.Updated_On
	,mast.first_name
	,replace(mast.last_name,',',' ') as last_name
	,mast.middle_initial
	,CASE
		WHEN eo_emp.pay_frequency = 'W' THEN 'WY'
		WHEN eo_emp.pay_frequency = 'M' THEN 'MY'
		WHEN eo_emp.pay_frequency = 'BW' THEN 'BW'
		WHEN eo_emp.pay_frequency = 'SM' THEN 'SM'
		ELSE 'WY'
		END AS pay_frequency
	,ISNULL(mast.email,'') AS email
	,ISNULL(mast.birth_date,'') AS birth_date
	,mast.gender
	,eo_add.Addr_Line_1
	,eo_add.Addr_Line_2
	,eo_add.City
	,eo_add.State
	,eo_add.Zip
	,eo_add.Country
FROM
	CapsPay.Pr_Invoice_Group pr_ig
INNER JOIN
	CapsPay.Ps_Pay_Sheet ps_ps ON pr_ig.Invoice_Group_Id = ps_ps.Invoice_Group_Id
		AND ps_ps.Is_Deleted = 0
		AND pr_ig.Is_Deleted = 0
		AND pr_ig.is_error = 0
		AND pr_ig.is_sent_to_accounting = 1
INNER JOIN
	CapsPay.Cl_Client cl_c ON pr_ig.Client_Id = cl_c.Client_Id
		AND cl_c.Is_Deleted = 0
INNER JOIN
	CapsPay.eo_eor_employee eo_emp ON ps_ps.Eor_Employee_Id = eo_emp.Eor_Employee_Id
INNER JOIN
	CapsPay.Eo_Eor_employee_master mast		ON eo_emp.eor_employee_master_id = mast.eor_employee_master_id
INNER JOIN
	CapsPay.Eo_Eor_Employee_Address eo_add ON ps_ps.Eor_Employee_Id = eo_add.Eor_Employee_Id
		AND eo_add.Is_Latest = 1
		AND eo_add.Addr_Type = 'p'
WHERE
	(cl_c.Client_Parent_Id = 17203 or cl_c.am_customer_num = 'TTC513')
) zz
ORDER BY
	last_name
	,first_name
	;


	
-- PAYRATE INFORMATION

SELECT
	zz.Eor_Employee_Id
	,CASE
		WHEN DATEDIFF(dy,tcgross.work_start_date,tcgross.work_end_date) = 0
		THEN tcgross.G_Calc_Pay_Rate
		WHEN DATEDIFF(dy,tcgross.work_start_date,tcgross.work_end_date) <> 0
		THEN (tcgross.G_Calc_Pay_Rate / DATEDIFF(dy,tcgross.work_start_date,tcgross.work_end_date) + 1)
		ELSE 0
		END AS payrate
  	,CASE 
		WHEN tched.rate_units = 'H' THEN 'HY' 
		WHEN tched.rate_units = 'D' THEN 'DY'
		WHEN tched.rate_units = 'W' THEN 'WY'
		ELSE ''
		END AS paytype
	,tcgross.union_id
INTO #calcrate
FROM
(
SELECT
	ps_ps.Eor_Employee_Id
	,MAX(tcgross.Timecard_Gross_Id) AS Timecard_gross_id
FROM
	CapsPay.Pr_Invoice_Group pr_ig
INNER JOIN
	CapsPay.Ps_Pay_Sheet ps_ps ON pr_ig.Invoice_Group_Id = ps_ps.Invoice_Group_Id
		AND ps_ps.Is_Deleted = 0
		AND pr_ig.Is_Deleted = 0
		AND pr_ig.is_error = 0
		AND pr_ig.is_sent_to_accounting = 1
INNER JOIN
	CapsPay.Tc_Timecard_Header tched	ON ps_ps.Pay_Sheet_id = tched.Pay_Sheet_Id
										and tched.Is_Deleted = 0
INNER JOIN
	CapsPay.vw_tc_timecard_gross tcgross	ON tched.Timecard_Header_Id = tcgross.Timecard_Header_Id
										and tcgross.is_deleted = 0
INNER JOIN
	CapsPay.Cl_Client cl_c				ON pr_ig.Client_Id = cl_c.Client_Id
INNER JOIN	
	CapsPay.Pr_Pay_Type pr_pt			on tcgross.Pay_Type_id = pr_pt.Pay_Type_Id

WHERE
	(cl_c.Client_Id = 17203 or cl_c.am_customer_num = 'TTC513')
 	AND pr_pt.is_regular_pay = 1
GROUP BY
	ps_ps.Eor_Employee_Id
) zz
INNER JOIN
	CapsPay.vw_tc_timecard_gross tcgross ON zz.Timecard_gross_id = tcgross.Timecard_Gross_Id
		AND tcgross.Is_Deleted = 0
INNER JOIN
	CapsPay.Tc_Timecard_header tched	ON tcgross.Timecard_Header_Id = tched.Timecard_Header_Id
										and tched.is_deleted = 0
UNION ALL
SELECT
	zz.Eor_Employee_Id
	--,paydate
	,CASE
		WHEN DATEDIFF(dy,pc_pcg.work_start_date,pc_pcg.work_end_date) = 0
		THEN pc_pcg.G_Calc_Pay_Rate
		WHEN DATEDIFF(dy,pc_pcg.work_start_date,pc_pcg.work_end_date) <> 0
		THEN (pc_pcg.G_Calc_Pay_Rate / DATEDIFF(dy,pc_pcg.work_start_date,pc_pcg.work_end_date) + 1)
		ELSE 0
		END AS payrate
  	,CASE 
		WHEN tched.rate_units = 'H' THEN 'HY' 
		WHEN tched.rate_units = 'D' THEN 'DY'
		WHEN tched.rate_units = 'W' THEN 'WY'
		ELSE ''
		END AS paytype
	,pc_pcg.union_id
FROM
(
SELECT
	ps_ps.Eor_Employee_Id
	,MAX(tcgross.Timecard_Gross_Id) AS idpay_card_gross
	,MAX(pr_ig.pay_date) AS paydate
FROM
	CapsPay.Pr_Invoice_Group pr_ig
INNER JOIN
	CapsPay.Ps_Pay_Sheet ps_ps ON pr_ig.Invoice_Group_Id = ps_ps.Invoice_Group_Id
		AND ps_ps.Is_Deleted = 0
		AND pr_ig.Is_Deleted = 0
		AND pr_ig.is_error = 0
		AND pr_ig.is_sent_to_accounting = 1
INNER JOIN
	CapsPay.Tc_Timecard_Header tched	ON ps_ps.Pay_Sheet_id = tched.Pay_Sheet_Id
										and tched.Is_Deleted = 0
INNER JOIN
	CapsPay.vw_tc_timecard_gross tcgross	ON tched.Timecard_Header_Id = tcgross.Timecard_Header_Id
										and tcgross.is_deleted = 0
INNER JOIN
	CapsPay.Cl_Client cl_c				ON pr_ig.Client_Id = cl_c.Client_Id
INNER JOIN	
	CapsPay.Pr_Pay_Type pr_pt			on tcgross.Pay_Type_id = pr_pt.Pay_Type_Id
WHERE
	(cl_c.Client_Parent_Id = 17203 or cl_c.am_customer_num = 'TTC513')
 	AND ps_ps.Eor_Employee_id NOT IN
(
SELECT
	zz.Eor_Employee_Id
FROM
(
SELECT
	ps_ps.Eor_Employee_Id
	,MAX(tcgross.Timecard_Gross_Id) AS idpay_card_gross
	,MAX(pr_ig.pay_date) AS paydate
FROM
	CapsPay.Pr_Invoice_Group pr_ig
INNER JOIN
	CapsPay.Ps_Pay_Sheet ps_ps ON pr_ig.Invoice_Group_Id = ps_ps.Invoice_Group_Id
		AND ps_ps.Is_Deleted = 0
		AND pr_ig.Is_Deleted = 0
		AND pr_ig.is_error = 0
		AND pr_ig.is_sent_to_accounting = 1
INNER JOIN
	CapsPay.Tc_Timecard_Header tched	ON ps_ps.Pay_Sheet_id = tched.Pay_Sheet_Id
										and tched.Is_Deleted = 0
INNER JOIN
	CapsPay.vw_tc_timecard_gross tcgross	ON tched.Timecard_Header_Id = tcgross.Timecard_Header_Id
										and tcgross.is_deleted = 0
INNER JOIN
	CapsPay.Cl_Client cl_c				ON pr_ig.Client_Id = cl_c.Client_Id
INNER JOIN	
	CapsPay.Pr_Pay_Type pr_pt			on tcgross.Pay_Type_id = pr_pt.Pay_Type_Id
WHERE
	(cl_c.Client_id = 17203 or cl_c.am_customer_num = 'TTC513')
 	AND pr_pt.is_regular_pay = 1
GROUP BY
	ps_ps.Eor_Employee_Id
) zz
INNER JOIN
	CapsPay.vw_tc_timecard_gross pc_pcg ON zz.idpay_card_gross = pc_pcg.Timecard_Gross_Id
		AND pc_pcg.Is_Deleted = 0

)
GROUP BY
	ps_ps.Eor_Employee_Id
) zz
INNER JOIN
	CapsPay.vw_tc_timecard_gross pc_pcg ON zz.idpay_card_gross = pc_pcg.Timecard_Gross_Id
		AND pc_pcg.Is_Deleted = 0
INNER JOIN
	CapsPay.Tc_Timecard_header tched ON pc_pcg.Timecard_Header_Id = tched.Timecard_Header_Id
									 and tched.is_deleted = 0
GROUP BY
	zz.Eor_Employee_Id
	,paydate
		,CASE
		WHEN DATEDIFF(dy,pc_pcg.work_start_date,pc_pcg.work_end_date) = 0
		THEN pc_pcg.G_Calc_Pay_Rate
		WHEN DATEDIFF(dy,pc_pcg.work_start_date,pc_pcg.work_end_date) <> 0
		THEN (pc_pcg.G_Calc_Pay_Rate / DATEDIFF(dy,pc_pcg.work_start_date,pc_pcg.work_end_date) + 1)
		ELSE 0
		END 
  	,CASE 
		WHEN tched.rate_units = 'H' THEN 'HY' 
		WHEN tched.rate_units = 'D' THEN 'DY'
		WHEN tched.rate_units = 'W' THEN 'WY'
		ELSE ''
		END 
	,union_id
	;


-- JOB TITLE QUERY

SELECT
	ps_ps.Eor_Employee_id
 	,MAX(tcgross.work_end_date) AS wrkendd
into #enddate
FROM
	CapsPay.Pr_Invoice_Group pr_ig
INNER JOIN
	CapsPay.Ps_Pay_Sheet ps_ps ON pr_ig.Invoice_Group_Id = ps_ps.Invoice_Group_Id
		AND ps_ps.Is_Deleted = 0
		AND pr_ig.Is_Deleted = 0
		AND pr_ig.is_error = 0
		AND pr_ig.is_sent_to_accounting = 1
INNER JOIN
	CapsPay.Tc_Timecard_Header tched	ON ps_ps.Pay_Sheet_id = tched.Pay_Sheet_Id
										and tched.Is_Deleted = 0
INNER JOIN
	CapsPay.vw_tc_timecard_gross tcgross	ON tched.Timecard_Header_Id = tcgross.Timecard_Header_Id
										and tcgross.is_deleted = 0
INNER JOIN
	CapsPay.Cl_Client cl_c				ON pr_ig.Client_Id = cl_c.Client_Id
INNER JOIN	
	CapsPay.Pr_Pay_Type pr_pt			on tcgross.Pay_Type_id = pr_pt.Pay_Type_Id
WHERE
	(cl_c.Client_Parent_Id = 17203 or cl_c.am_customer_num = 'TTC513')
GROUP BY
	ps_ps.Eor_Employee_id
	;

SELECT DISTINCT
	ps_ps.Eor_Employee_Id
	--,jobtitle = stuff((select distinct ' || ' + convert(varchar(30), hg.description) from CapsPay.vw_tc_timecard_gross tcgross 
	--JOIN	CapsPay.Hg_Schedule_occupation hg		on tcgross.schedule_occupation_id = hg.Schedule_Occupation_Id 
	--JOIN	CapsPay.Tc_Timecard_Header tched		on tcgross.timecard_header_id = tched.timecard_header_id 
	--												and tcgross.is_deleted = 0
	--												and tched.is_deleted = 0
	--where ps_ps.Eor_Employee_id = tched.Eor_Employee_Id for XML PATH ('')), 1, 1, '')
	,null as jobtitle
	,max(tcgross.work_state) AS wrkloc
INTO #titleinfo
FROM
	CapsPay.Pr_Invoice_Group pr_ig
INNER JOIN
	CapsPay.Ps_Pay_Sheet ps_ps ON pr_ig.Invoice_Group_Id = ps_ps.Invoice_Group_Id
		AND ps_ps.Is_Deleted = 0
		AND pr_ig.Is_Deleted = 0
		AND pr_ig.is_error = 0
		AND pr_ig.is_sent_to_accounting = 1
INNER JOIN
	CapsPay.Tc_Timecard_Header tched	ON ps_ps.Pay_Sheet_id = tched.Pay_Sheet_Id
										and tched.Is_Deleted = 0
INNER JOIN
	CapsPay.vw_tc_timecard_gross tcgross	ON tched.Timecard_Header_Id = tcgross.Timecard_Header_Id
										and tcgross.is_deleted = 0
INNER JOIN
	CapsPay.Cl_Client cl_c				ON pr_ig.Client_Id = cl_c.Client_Id
INNER JOIN
	CapsPay.Hg_Schedule_Occupation hg	on tcgross.Schedule_Occupation_Id = hg.Schedule_Occupation_Id
INNER JOIN
	#enddate ON ps_ps.Eor_Employee_Id = #enddate.Eor_Employee_Id
		AND tcgross.work_end_date = #enddate.wrkendd
WHERE
	(cl_c.Client_Parent_Id = 17203 or cl_c.am_customer_num = 'TTC513')
group by
	ps_ps.Eor_Employee_Id
	;

SELECT DISTINCT
	Eor_Employee_Id
	,' ' AS billingcode
	,work_state AS wrkloc
INTO #projinfo
from
(
select
	ps_ps.Eor_Employee_id
	,max(cl_p.proj_name) proj_name
	,tcgross.work_state
FROM
	CapsPay.Pr_Invoice_Group pr_ig
INNER JOIN
	CapsPay.Ps_Pay_Sheet ps_ps ON pr_ig.Invoice_Group_Id = ps_ps.Invoice_Group_Id
		AND ps_ps.Is_Deleted = 0
		AND pr_ig.Is_Deleted = 0
		AND pr_ig.is_error = 0
		AND pr_ig.is_sent_to_accounting = 1
INNER JOIN
	CapsPay.Tc_Timecard_Header tched ON ps_ps.Pay_Sheet_id = tched.Pay_Sheet_Id
										and tched.Is_Deleted = 0
INNER JOIN
	CapsPay.vw_tc_timecard_gross tcgross ON tched.Timecard_Header_Id = tcgross.Timecard_Header_Id
										and tcgross.is_deleted = 0
INNER JOIN
	CapsPay.Cl_Client cl_c ON pr_ig.Client_Id = cl_c.Client_Id
INNER JOIN
	CapsPay.Cl_Project cl_p ON pr_ig.Project_Id = cl_p.Project_Id
INNER JOIN
	CapsPay.Eo_Eor_Employee eo_emp ON ps_ps.Eor_Employee_Id = eo_emp.Eor_Employee_Id
INNER JOIN	
	CapsPay.Eo_Eor_Employee_Master mast ON eo_emp.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
INNER JOIN
	#enddate ON ps_ps.Eor_Employee_Id = #enddate.Eor_Employee_Id
		AND tcgross.work_end_date = #enddate.wrkendd
WHERE
 	(cl_c.Client_Parent_Id = 17203 or cl_c.am_customer_num = 'TTC513')
group by
	ps_ps.Eor_Employee_Id
	,tcgross.work_state)zz
	;


	select  distinct  tched.Eor_Employee_Id, hg.description into #tt from CapsPay.vw_tc_timecard_gross tcgross 
	JOIN	CapsPay.Hg_Schedule_occupation hg		on tcgross.schedule_occupation_id = hg.Schedule_Occupation_Id 
	JOIN	CapsPay.Tc_Timecard_Header tched		on tcgross.timecard_header_id = tched.timecard_header_id 
													and tcgross.is_deleted = 0
													and tched.is_deleted = 0
   inner join #titleinfo ti on tched.Eor_Employee_Id=ti.Eor_Employee_Id
   where tched.Eor_Employee_Id is not null
	order by tched.Eor_Employee_Id,hg.description

	select  eor_employee_id, stuff((select ' || '+description from #tt tt where tt.Eor_Employee_Id=ttt.Eor_Employee_Id for xml path('')), 1,1,'') as des
	into #jt from #tt ttt 
	group by ttt.eor_employee_id,ttt.description 
	order by ttt.description asc

-- FINAL QUERY

SELECT
	#empinfo.ssn
	,replicate('0',7 - len(#empinfo.Eor_Employee_Id)) + cast(#empinfo.Eor_Employee_Id as varchar)AS ideor_employee
	,#empinfo.stat
	,#empinfo.hire_date
	,#empinfo.term_date
	,#empinfo.first_name
	,#empinfo.last_name
	,#empinfo.middle_initial
	,#calcrate.payrate
	,#calcrate.paytype
	,#empinfo.pay_frequency
	,replace(#empinfo.Addr_Line_1,',','') as address_1
	,#empinfo.Addr_Line_1 as address_2
	,#empinfo.city
	,#empinfo.state
	,left(#empinfo.zip,5) zip
	,#empinfo.country
	,#empinfo.email
	,#empinfo.birth_date
	,#empinfo.gender
	,#calcrate.union_id
	,CASE
	WHEN #titleinfo.jobtitle LIKE '%exempt%'
		AND #titleinfo.jobtitle NOT LIKE '%non exempt%'
	THEN 'S'
	ELSE 'H'
	END AS ptclass
	-- 	,titleinfo.jobtitle
	,REPLACE(#titleinfo.jobtitle, ' ', '' ) AS jobtitle
	,#titleinfo.wrkloc
	,#projinfo.billingcode
	,dense_rank() over (partition by #empinfo.ssn order by #empinfo.Eor_Employee_Id) as row
INTO #finalemployee
FROM
	#empinfo
LEFT JOIN
	#calcrate ON #empinfo.Eor_Employee_Id = #calcrate.Eor_Employee_Id
LEFT JOIN
	#titleinfo ON #empinfo.Eor_Employee_Id = #titleinfo.Eor_Employee_Id
LEFT JOIN
	#projinfo ON #empinfo.Eor_Employee_Id = #projinfo.Eor_Employee_Id
ORDER BY
	#empinfo.last_name
	,#empinfo.first_name
	;

delete from #finalemployee where row = 2	



set nocount on

-- CSV FORMATTING
SELECT distinct
	'119' AS 'COCODE'
	--,'CAPS' AS 'DataSource'
	,ssn AS 'SSN'
	,'320047964' AS 'FEIN' -- Equifax to provide code
	,ideor_employee AS 'EmployeeID'
	--,'' AS 'AssignmentId'
	--,billingcode AS 'BillingCode'
	--,'Yes' AS 'IsPrimaryAssignment' -- Should we split titles and assign accordingly?
	,stat AS 'CurrentStatus'
	,convert(varchar(10),hire_date,101) AS 'OriginalHireDate'
	,convert(varchar(10),hire_date,101) AS 'MostRecentHireDate'
	,convert(varchar(10),hire_date,101) AS 'MostRecentStartDate'
	,'' AS 'TerminationDate'
	,first_name AS 'FirstName'	
	,last_name AS 'LastName'
	,middle_initial AS 'MiddleName'
	,payrate AS 'PayRate'  --left(payrate,5) 
	,paytype AS 'PayType'
	,pay_frequency AS 'PayCycleFrequency'
	,address_1 AS 'HomeAddressLine1'
	,address_2 AS 'HomeAddressLine2'
	,city AS 'HomeAddressCity'
	,state AS 'HomeAddressState'
	,zip AS 'HomeAddressZIP'
	,country AS 'HomeAddressCountry'
	,email AS 'NotificationEmail'
	,convert(varchar(10),birth_date,101) AS 'DateOfBirth'
	,gender AS 'Gender'
	,union_id AS 'UnionAffiliation'
	,'Part Time' AS 'EmployeeClassCode'
	,'Part Time' AS 'EmployeeClassLabel'
	,'PT' AS 'ACAEmployeeDesignationCode'
	,'CG1ECH' AS 'ACAEmployeeCategoryCode' -- Equifax to provide code
	,ptclass AS 'ACAPayTypeClassificationCode'
	,#jt.des as 'JobTitle'
	--,jobtitle AS 'JobTitle'
	--,'' AS 'JobClassCode'
	--,'' AS 'JobClassLabel'
	--,wrkloc AS 'WorkLocation'
	--,'' AS 'Region'
	--,'' AS 'Division'
	--,'' AS 'Department'
	--,'' AS 'WorkAddressLine1'
	--,'' AS 'WorkAddressLine2'
	--,'' AS 'WorkAddressCity'	
	--,'' AS 'WorkAddressState'
	--,'' AS 'WorkAddressZIP'
	--,'' AS 'WorkAddressCountry'
	--,'' AS 'ACASecurityKey'
	--,'' AS 'WorkNumberUserID'
	--,'' AS 'AdjustedHireDate'
	--,'' AS 'YearsofService'
	--,'' AS 'MonthsofService'
	--,'' AS 'WorkNumberDivision'
	--,'' AS 'WorkNumberDefaultPIN'
FROM
	#finalemployee
	join #jt on #finalemployee.ideor_employee=#jt.Eor_Employee_Id


--Droping Temp Tables 
IF OBJECT_ID('tempdb..#projinfo') IS NOT NULL
DROP TABLE #projinfo
IF OBJECT_ID('tempdb..#empinfo') IS NOT NULL
DROP TABLE #empinfo
IF OBJECT_ID('tempdb..#calcrate') IS NOT NULL
DROP TABLE #calcrate
IF OBJECT_ID('tempdb..#enddate') IS NOT NULL
DROP TABLE #enddate
IF OBJECT_ID('tempdb..#titleinfo') IS NOT NULL
DROP TABLE #titleinfo
IF OBJECT_ID('tempdb..#finalemployee') IS NOT NULL
DROP TABLE #finalemployee
IF OBJECT_ID('tempdb..#tt') IS NOT NULL
DROP TABLE #tt
IF OBJECT_ID('tempdb..#Jt') IS NOT NULL
DROP TABLE #jt

End