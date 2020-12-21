select occ.Project_Employee_Id, occ.Occupation_Id, tcg_number_of_times_used, tch_number_of_times_used
into #unused_occ_list
from
(
select occ.Project_Employee_Id, occ.Occupation_Id
from capspay.Cl_Project proj (nolock)
join capspay.cl_client cli (nolock)
on proj.Client_Id = cli.Client_Id
and proj.is_deleted = 0
and cli.is_deleted = 0
AND cli.Am_Customer_Num in ('WOOS01', 'BISC02')
join capspay.Em_Project_Employee pe (nolock)
on pe.Project_Id = proj.Project_Id
and pe.is_deleted = 0
join capspay.em_employee emp (nolock)
on cli.Client_Id = emp.Client_Id
and emp.is_deleted = 0
join capspay.Em_Occupation occ (nolock)
on pe.Project_Employee_Id = occ.Project_Employee_Id
and occ.is_deleted = 0
group by occ.Project_Employee_Id, occ.Occupation_Id
) occ
left join
(
select tcg.Occupation_Id, count(*) as tcg_number_of_times_used
from capspay.pa_batch ba (nolock)
join capspay.tc_timecard_header tch  (nolock)
on ba.batch_id = tch.Batch_Id
and ba.is_deleted = 0
and tch.is_deleted = 0
join capspay.tc_timecard_gross tcg  (nolock)
on tch.Timecard_Header_Id = tcg.timecard_header_id
and tch.is_deleted = 0
and tcg.is_deleted = 0
join capspay.Cl_Project proj (nolock)
on ba.Project_Id = proj.Project_Id
and proj.is_deleted = 0
join capspay.cl_client cli (nolock)
on proj.Client_Id = cli.Client_Id
and proj.is_deleted = 0
and cli.is_deleted = 0
AND cli.Am_Customer_Num in ('WOOS01', 'BISC02')
group by tcg.Occupation_Id
) tcg_used_occ
on occ.Occupation_Id = tcg_used_occ.Occupation_Id
left join
(
select tch.Occupation_Id, count(*) as tch_number_of_times_used
from capspay.pa_batch ba (nolock)
join capspay.tc_timecard_header tch  (nolock)
on ba.batch_id = tch.Batch_Id
and ba.is_deleted = 0
and tch.is_deleted = 0
join capspay.Cl_Project proj (nolock)
on ba.Project_Id = proj.Project_Id
and proj.is_deleted = 0
join capspay.cl_client cli (nolock)
on proj.Client_Id = cli.Client_Id
and proj.is_deleted = 0
and cli.is_deleted = 0
AND cli.Am_Customer_Num in ('WOOS01', 'BISC02')
group by tch.Occupation_Id
) tch_used_occ
on occ.Occupation_Id = tch_used_occ.Occupation_Id
where tcg_number_of_times_used is null
and tch_number_of_times_used is null

UPDATE occ
SET occ.is_deleted = 1,
Updated_By = 707,
Updated_On = '2020-12-14 23:59:59'
FROM capspay.Em_Occupation occ
JOIN #unused_occ_list list
on occ.Occupation_Id = list.Occupation_Id


select pe_list.Project_Employee_Id, tcg_number_of_times_used, tch_number_of_times_used
into #unused_pe_list
from
(
select occ.Project_Employee_Id
from capspay.Cl_Project proj (nolock)
join capspay.cl_client cli (nolock)
on proj.Client_Id = cli.Client_Id
and proj.is_deleted = 0
and cli.is_deleted = 0
AND cli.Am_Customer_Num in ('WOOS01', 'BISC02')
join capspay.Em_Project_Employee pe (nolock)
on pe.Project_Id = proj.Project_Id
and pe.is_deleted = 0
join capspay.em_employee emp (nolock)
on cli.Client_Id = emp.Client_Id
and emp.is_deleted = 0
join capspay.Em_Occupation occ (nolock)
on pe.Project_Employee_Id = occ.Project_Employee_Id
and occ.is_deleted = 0
group by occ.Project_Employee_Id
) pe_list
left join
(
select tcg.project_employee_id, count(*) as tcg_number_of_times_used
from capspay.pa_batch ba (nolock)
join capspay.tc_timecard_header tch  (nolock)
on ba.batch_id = tch.Batch_Id
and ba.is_deleted = 0
and tch.is_deleted = 0
join capspay.tc_timecard_gross tcg  (nolock)
on tch.Timecard_Header_Id = tcg.timecard_header_id
and tch.is_deleted = 0
and tcg.is_deleted = 0
join capspay.Cl_Project proj (nolock)
on ba.Project_Id = proj.Project_Id
and proj.is_deleted = 0
join capspay.cl_client cli (nolock)
on proj.Client_Id = cli.Client_Id
and proj.is_deleted = 0
and cli.is_deleted = 0
AND cli.Am_Customer_Num in ('WOOS01', 'BISC02')
group by tcg.Project_Employee_Id
) tcg_used_pe
on pe_list.Project_Employee_Id= tcg_used_pe.Project_Employee_Id
left join
(
select tch.Project_Employee_Id, count(*) as tch_number_of_times_used
from capspay.pa_batch ba (nolock)
join capspay.tc_timecard_header tch  (nolock)
on ba.batch_id = tch.Batch_Id
and ba.is_deleted = 0
and tch.is_deleted = 0
join capspay.Cl_Project proj (nolock)
on ba.Project_Id = proj.Project_Id
and proj.is_deleted = 0
join capspay.cl_client cli (nolock)
on proj.Client_Id = cli.Client_Id
and proj.is_deleted = 0
and cli.is_deleted = 0
AND cli.Am_Customer_Num in ('WOOS01', 'BISC02')
group by tch.Project_Employee_Id
) tch_used_pe
on pe_list.Project_Employee_Id = tch_used_pe.Project_Employee_Id
where tcg_number_of_times_used is null
and tch_number_of_times_used is null

UPDATE pe
SET pe.is_deleted = 1,
Updated_By = 707,
Updated_On = '2020-12-14 23:59:59'
FROM capspay.Em_Project_Employee pe
JOIN #unused_pe_list list
on pe.project_employee_Id = list.Project_Employee_Id;

IF OBJECT_ID('tempdb..#ce_dupes') IS NOT NULL
    DROP TABLE #ce_dupes;

IF OBJECT_ID('tempdb..#ce_dupes_list') IS NOT NULL
	DROP TABLE #ce_dupes_list;

IF OBJECT_ID('tempdb..#pe_dupes') IS NOT NULL
    DROP TABLE #pe_dupes;


IF OBJECT_ID('tempdb..#pe_dupes_list') IS NOT NULL
	DROP TABLE #pe_dupes_list;

IF OBJECT_ID('tempdb..#group_rank') IS NOT NULL
    DROP TABLE #group_rank

IF OBJECT_ID('tempdb..#pe_dupes_counter') IS NOT NULL
    DROP TABLE #pe_dupes_counter

IF OBJECT_ID('tempdb..#occ_list') IS NOT NULL
    DROP TABLE #occ_list;

IF OBJECT_ID('tempdb..#occ_merge') IS NOT NULL
	DROP TABLE #occ_merge;


-- step  #1:  fix client employee.is_corp_ind and eo_eor_employee.employee_type mismatch
-- step  #2:  get duplicate employee_id:client_id pairs
-- step  #3:  merge duplicate employee_id:client_id pairs to last employee_id:client_id pair
-- step  #4:  update project_employee with new employee_id
-- step  #5:  get duplicate employee_id, project_id, contract_id, union_id, schedule_id
-- step  #6:  merge to last project employee: duplicate employee_id, project_id, contract_id, union_id, schedule_id
-- step  #7:  update timecard_header, timecard_gross
-- step  #8:  get duplicate occupations
-- step  #9:  merge duplicate occuptions to the last duplicate occupation.
-- step #10:  update timecard_header, timecard_gross

-- section #1
-- 34817
UPDATE emp
SET emp.Is_Corp_Ind = 1
from  capspay.cl_client cli (nolock)
join capspay.em_employee emp (nolock)
on cli.client_id = emp.client_id
and cli.Is_Active = 1
and emp.is_deleted = 0
and cli.Am_Customer_Num in ('WOOS01', 'BISC02')
join capspay.eo_eor_employee ee (nolock)
on ee.eor_employee_id = emp.eor_employee_id
and ee.is_deleted = 0
join capspay.Aa_Employee_Type et (nolock)
on et.Employee_Type_Id = ee.Employee_Type_Id
and et.is_deleted = 0
join capspay.aa_eor eor (nolock)
on ee.Eor_Id = eor.Eor_Id
and eor.is_deleted = 0
where et.Employee_Type = 'CORP' and ISNULL(emp.Is_Corp_Ind, 0) = 0;

UPDATE emp
SET emp.Is_Corp_Ind = 0
from  capspay.cl_client cli (nolock)
join capspay.em_employee emp (nolock)
on cli.client_id = emp.client_id
and cli.Is_Active = 1
and emp.is_deleted = 0
and cli.Am_Customer_Num in ('WOOS01', 'BISC02')
join capspay.eo_eor_employee ee (nolock)
on ee.eor_employee_id = emp.eor_employee_id
and ee.is_deleted = 0
join capspay.Aa_Employee_Type et (nolock)
on et.Employee_Type_Id = ee.Employee_Type_Id
and et.is_deleted = 0
join capspay.aa_eor eor (nolock)
on ee.Eor_Id = eor.Eor_Id
and eor.is_deleted = 0
where et.Employee_Type != 'CORP' and ISNULL(emp.Is_Corp_Ind, 0) = 1;

-- section #2
SELECT eor.Corp_Code, cli.am_customer_num as client_number, cli.client_id,  ee.Eor_Employee_Id, ee.Employee_Type_id, 
emp.Is_Corp_Ind, emp.last_name, emp.First_Name, emp.ssn,
CASE WHEN len(emp.ssn) >= 9 then CONCAT('xxx-xx-', substring(emp.ssn, 6, 4)) else '' end as masked_ssn,
convert(bigint, 0) as map_to_client_employee_id,
convert(bigint, 0) as ce_record_number,
convert(bigint, 0) as ce_group_number,
count(*) as ce_dupe_count
INTO #ce_dupes
from  capspay.cl_client cli (nolock)
join capspay.em_employee emp (nolock)
on cli.client_id = emp.client_id
and cli.Is_Active = 1
and emp.is_deleted = 0
and cli.Am_Customer_Num in ('WOOS01', 'BISC02')
join capspay.eo_eor_employee ee (nolock)
on ee.eor_employee_id = emp.eor_employee_id
and ee.is_deleted = 0
join capspay.Aa_Employee_Type et (nolock)
on ee.Employee_Type_Id = et.Employee_Type_Id
and et.is_deleted = 0
join capspay.aa_eor eor (nolock)
on ee.Eor_Id = eor.Eor_Id
and eor.is_deleted = 0
WHERE cli.Am_Customer_Num in ('WOOS01', 'BISC02')
group by cli.am_customer_num, ee.eor_employee_id, CASE WHEN len(emp.ssn) >= 9 then CONCAT('xxx-xx-', substring(emp.ssn, 6, 4)) else '' end,
emp.last_name, emp.ssn, emp.first_name, eor.Corp_Code, emp.Client_Id, ee.Employee_Type_id, emp.Is_Corp_Ind, cli.client_id
having count(*) > 1 
order by cli.Am_Customer_Num, emp.Last_Name, emp.First_Name

SELECT distinct eor.Corp_Code, list.client_number, cli.client_id,  ee.Eor_Employee_Id, ee.Employee_Type_id, 
emp.Employee_Id,
emp.Is_Corp_Ind, emp.last_name, emp.First_Name, emp.ssn,
map_to_client_employee_id,
ce_record_number,
ce_group_number,
ce_dupe_count
into #ce_dupes_list
from  capspay.cl_client cli (nolock)
join capspay.em_employee emp (nolock)
on cli.client_id = emp.client_id
and cli.Is_Active = 1
and emp.is_deleted = 0
join #ce_dupes list
on list.Client_Id = cli.Client_Id
and list.Eor_Employee_Id = emp.Eor_Employee_Id
join capspay.eo_eor_employee ee (nolock)
on ee.eor_employee_id = emp.eor_employee_id
and ee.is_deleted = 0
and list.Employee_Type_Id = ee.Employee_Type_Id
join capspay.Aa_Employee_Type et (nolock)
on ee.Employee_Type_Id = et.Employee_Type_Id
and et.is_deleted = 0
join capspay.aa_eor eor (nolock)
on ee.Eor_Id = eor.Eor_Id
and eor.is_deleted = 0


update l
set l.ce_record_number = n.ee_record_number
from #ce_dupes_list l
join (select d.employee_id, 
                      ROW_NUMBER()
                        OVER (
                          PARTITION BY client_number, client_id, eor_employee_id, employee_type_id
                          ORDER BY client_number, client_id, eor_employee_id, employee_type_id, employee_id desc) AS ee_record_number
					  from #ce_dupes_list d
) n
on l.employee_Id = n.employee_id;


update l
set l.map_to_client_employee_id = g.Employee_Id
from #ce_dupes_list l
join
(
select client_number, client_id, ssn, eor_employee_id, employee_type_id, employee_id, ce_record_number from #ce_dupes_list where ce_record_number = 1
) g
on l.client_number = g.client_number
and l.Ssn = g.ssn
and l.Employee_Type_Id = g.Employee_Type_Id

update #ce_dupes_list
set map_to_client_employee_id = null
where ce_record_number = 1;



UPDATE pe
SET pe.Employee_Id = l.map_to_client_employee_id,
pe.Updated_By = 707,
pe.Updated_On = '2020-12-14 23:59:59'
FROM capspay.em_project_employee pe
JOIN #ce_dupes_list l
on pe.Employee_Id = l.Employee_Id
and pe.is_deleted = 0
and l.map_to_client_employee_id is not null
WHERE l.map_to_client_employee_id IS NOT NULL  and  l.client_number in ('BISC02','WOOS01')

UPDATE emp
SET emp.is_deleted = 1,
updated_by = 701,
Updated_On = '2020-12-14 23:59:59'
FROM capspay.em_employee emp
JOIN #ce_dupes_list l
on emp.Employee_Id = l.Employee_Id
and emp.is_deleted = 0
and l.map_to_client_employee_id is not null
WHERE l.map_to_client_employee_id IS NOT NULL and emp.Employee_Id = l.Employee_Id  and  l.client_number in ('BISC02','WOOS01')


-- section #3:  run the above first

SELECT eor.Corp_Code, cli.am_customer_num as client_number, emp.Eor_Employee_Id, emp.last_name, emp.First_Name,
emp.ssn,
CASE WHEN len(emp.ssn) >= 9 then CONCAT('xxx-xx-', substring(emp.ssn, 6, 4)) else '' end as masked_ssn,
proj.proj_name, count(*) as dupes,
pe.Contract_Id, pe.Union_Contract_Id, pe.Schedule_Id -- , pe.Source
, pe.Project_Id, emp.Client_Id, convert(bigint, 0) as pe_tc_header_count, convert(bigint, 0) as pe_tc_gross_count,
convert(bigint, 0) as map_to_project_employee_id,
convert(bigint, 0) as pe_record_number,
convert(bigint, 0) as pe_group_number
INTO #pe_dupes
from  capspay.cl_client cli (nolock)
join capspay.em_employee emp (nolock)
on cli.client_id = emp.client_id
and cli.Is_Active = 1
and emp.is_deleted = 0
join capspay.cl_project proj (nolock)
on cli.client_id = proj.client_id
and cli.is_deleted = 0
and proj.is_deleted = 0
and cli.is_active = 1
and proj.is_active = 1
join capspay.Em_Project_Employee pe (nolock)
on emp.Employee_Id = pe.Employee_Id
and proj.project_id = pe.Project_Id
and emp.is_deleted = 0
and pe.is_deleted = 0
and pe.Is_Active = 1
-- and pe.Updated_On >= @P_Start_Date
left join capspay.eo_eor_employee ee (nolock)
on ee.eor_employee_id = emp.eor_employee_id
and ee.is_deleted = 0
join capspay.aa_eor eor (nolock)
on ee.Eor_Id = eor.Eor_Id
and eor.is_deleted = 0
where cli.Am_Customer_Num in ('WOOS01', 'BISC02')
group by cli.am_customer_num, proj.proj_name, emp.eor_employee_id, CASE WHEN len(emp.ssn) >= 9 then CONCAT('xxx-xx-', substring(emp.ssn, 6, 4)) else '' end,
emp.last_name, emp.ssn, emp.first_name, eor.Corp_Code, pe.Contract_Id, pe.Union_Contract_Id, pe.Schedule_Id 
, pe.Project_Id, emp.Client_Id
having count(*) > 1 
order by cli.Am_Customer_Num, proj_name, emp.Last_Name, emp.First_Name

IF OBJECT_ID('tempdb..#pe_dupes_list') IS NOT NULL
    DROP TABLE #pe_dupes_list

select distinct pe.Employee_Id, pe.project_employee_id, d.*, 
CONVERT(bigint, 0) AS map_to_occupation_id, 
CONVERT(bigint, 0) AS duplicate_occupation_id
into #pe_dupes_list
from #pe_dupes d (nolock)
join capspay.Em_Project_Employee pe (nolock)
on pe.Project_id = d.Project_Id
and pe.Contract_Id = d.Contract_Id
and pe.Union_Contract_Id = d.union_contract_id
and pe.Schedule_Id = d.schedule_id
and pe.Is_Deleted = 0
-- and pe.Updated_On >= @P_Start_Date
join capspay.Em_Employee emp (nolock)
on pe.Employee_Id = emp.Employee_Id
and emp.ssn = d.Ssn
join capspay.Eo_Eor_Employee ee (nolock)
on d.Eor_Employee_Id = ee.Eor_Employee_Id
and d.Eor_Employee_Id = emp.Eor_Employee_Id
and ee.is_deleted = 0
order by d.Last_Name, d.First_Name, d.Ssn, d.Proj_Name;


ALTER TABLE #pe_dupes_list add pe_dupes_list_id bigint identity(1, 1) not null;

DECLARE @P_Project_Employee_Id BIGINT, @P_Project_Id BIGINT, @P_client_id BIGINT, @P_employee_id BIGINT, @P_tc_header_count BIGINT, @P_tc_gross_count BIGINT;

UPDATE l
SET l.pe_tc_header_count = agg.tch_count
FROM #pe_dupes_list l
JOIN
(
select count(*) as tch_count, l.Project_Employee_Id
FROM #pe_dupes_list l
join capspay.pa_batch ba (nolock)
on l.Project_Id = ba.Project_Id
and ba.is_deleted = 0
join capspay.tc_timecard_header tch (nolock)
on ba.Batch_Id = tch.Batch_Id
and tch.is_deleted = 0
and l.Eor_Employee_Id = tch.Eor_Employee_Id
and l.Project_Employee_Id = tch.Project_Employee_Id
group by l.Project_Employee_Id
) agg
on l.Project_Employee_Id = agg.Project_Employee_Id

UPDATE l
SET l.pe_tc_gross_count = agg.tcg_count
FROM #pe_dupes_list l
JOIN
(
select count(*) as tcg_count, l.Project_Employee_Id
FROM #pe_dupes_list l
join capspay.pa_batch ba (nolock)
on l.Project_Id = ba.Project_Id
and ba.is_deleted = 0
join capspay.tc_timecard_header tch (nolock)
on ba.Batch_Id = tch.Batch_Id
and tch.is_deleted = 0
and l.Eor_Employee_Id = tch.Eor_Employee_Id
and l.Project_Employee_Id = tch.Project_Employee_Id
join capspay.tc_timecard_gross tcg (nolock)
on tch.Timecard_Header_Id = tcg.Timecard_Header_Id
and tcg.is_deleted = 0
group by l.Project_Employee_Id
) agg
on l.Project_Employee_Id = agg.Project_Employee_Id

update l
set pe_record_number = n.ee_record_number
from #pe_dupes_list l
join (select d.pe_dupes_list_id, 
                      ROW_NUMBER()
                        OVER (
                          PARTITION BY eor_employee_id, contract_id, union_contract_id, schedule_id, project_id
                          ORDER BY eor_employee_id, contract_id, union_contract_id, schedule_id, project_id, project_employee_id desc) AS ee_record_number
					  from #pe_dupes_list d
) n
on l.pe_dupes_list_id = n.pe_dupes_list_id;

IF OBJECT_ID('tempdb..#group_rank') IS NOT NULL
    DROP TABLE #group_rank

CREATE TABLE #group_rank (group_id bigint IDENTITY(1,1) NOT FOR REPLICATION NOT NULL, 
eor_employee_id bigint, contract_id int, union_contract_id int, project_id int, schedule_id int);

insert into #group_rank (eor_employee_id, contract_id, union_contract_id, project_id,schedule_id)
select eor_employee_id, contract_id, union_contract_id, project_id,schedule_id from #pe_dupes_list group by eor_employee_id, contract_id, union_contract_id, project_id,schedule_id

update l
set l.pe_group_number = r.group_id
from #pe_dupes_list l
join #group_rank r
on r.contract_id = l.Contract_Id
and r.eor_employee_id = l.eor_employee_id
and r.project_id = l.Project_Id
and r.schedule_id = l.Schedule_Id
and r.union_contract_id = l.Union_Contract_Id;


update l
set l.map_to_project_employee_id = g.Project_Employee_Id
from #pe_dupes_list l
join
(
select pe_group_number, Project_Employee_Id from #pe_dupes_list where pe_record_number = 1
) g
on l.pe_group_number = g.pe_group_number

update #pe_dupes_list
set map_to_project_employee_id = null
where Project_Employee_Id = map_to_project_employee_id;

UPDATE occ
set occ.Project_Employee_Id = l.map_to_project_employee_id,
	occ.Updated_By = 707,
	occ.Updated_On = '2020-12-14 23:59:59'
FROM #pe_dupes_list l
JOIN capspay.Em_occupation occ
on l.Project_Employee_Id = occ.Project_Employee_Id
and occ.is_deleted = 0
WHERE l.map_to_project_employee_id IS NOT NULL 
and occ.Project_Employee_Id = l.Project_Employee_Id


UPDATE tcg
SET tcg.project_employee_id = l.map_to_project_employee_id 
FROM #pe_dupes_list l
join capspay.tc_timecard_gross tcg
on l.Project_Employee_Id =tcg.Project_Employee_Id
and tcg.is_deleted = 0
WHERE map_to_project_employee_id IS NOT NULL
and l.Project_Employee_Id = tcg.Project_Employee_Id;


UPDATE tch
SET tch.project_employee_id =  l.map_to_project_employee_id
FROM #pe_dupes_list l
JOIN capspay.tc_timecard_header tch
on tch.Project_Employee_Id = l.Project_Employee_Id
and tch.is_deleted = 0
WHERE map_to_project_employee_id IS NOT NULL 
AND tch.is_deleted = 0 AND tch.project_employee_id = l.Project_Employee_Id;


UPDATE pe 
SET is_deleted = 1, 
	is_active = 0, 
	updated_by = 707, 
	updated_on = GETDATE() 
FROM #pe_dupes_list l
JOIN capspay.em_project_employee pe
ON pe.Project_Employee_Id = l.Project_Employee_Id
and pe.is_deleted = 0
WHERE map_to_project_employee_id IS NOT NULL 
AND pe.is_deleted = 0 AND pe.project_employee_id = l.Project_Employee_Id;


/* merge occupations */

-- SECTION #4

-- IF OBJECT_ID('tempdb..pe_dupes_list') IS NOT NULL
-- 	drop table tempdb..pe_dupes_list
-- IF OBJECT_ID('tempdb..#pe_dupes_list') IS NOT NULL
--	SELECT * INTO tempdb..pe_dupes_list FROM #pe_dupes_list

CREATE TABLE #occ_merge (duplicates bigint, Project_Employee_Id bigint,  Schedule_Occupation_Id bigint);
INSERT into #occ_merge (duplicates, Project_Employee_Id, Schedule_Occupation_Id)
select count(*) as duplicates, pe.Project_Employee_Id ,  occ.Schedule_Occupation_Id
from capspay.cl_client cli
join capspay.Em_Employee emp
on cli.Client_Id = emp.client_id
and cli.is_deleted = 0
and cli.Is_Active = 1
join  capspay.Em_Project_Employee pe
on emp.Employee_Id = pe.Employee_Id
and emp.is_deleted = 0
join capspay.Em_Occupation occ
on pe.Project_Employee_Id = occ.Project_Employee_Id
and pe.is_deleted = 0
and occ.is_deleted = 0
join capspay.Cl_Project proj
on pe.Project_Id = proj.Project_Id
and proj.is_deleted = 0
and proj.Is_Active = 1
join capspay.Eo_Eor_Employee ee 
on emp.Eor_Employee_Id = ee.Eor_Employee_Id
and ee.is_deleted = 0
where cli.Am_Customer_Num in ('WOOS01', 'BISC02')
group by pe.Project_Employee_Id ,  occ.Schedule_Occupation_Id
having count(*) > 1

select occ.Occupation_Id, CONVERT(BIGINT, 0) AS ee_occ_id, CONVERT(BIGINT, 0) AS map_to_occupation_id, o.*
into #occ_list
from #occ_merge o
join capspay.Em_Occupation occ
on o.Project_Employee_Id = occ.Project_Employee_Id
and occ.is_deleted = 0
and o.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
order by o.project_employee_id

update l
set ee_occ_id = n.ee_record_number
from #occ_list l
join (select d.Occupation_Id, 
                      ROW_NUMBER()
                        OVER (
                          PARTITION BY project_employee_id, schedule_occupation_id
                          ORDER BY project_employee_id, schedule_occupation_id, occupation_id desc) AS ee_record_number
					  from #occ_list d
) n
on l.Occupation_Id = n.occupation_id;

update l
set l.map_to_occupation_id = g.occupation_Id
from #occ_list l
join
(
select occupation_id, Project_Employee_Id, Schedule_Occupation_Id from #occ_list where ee_occ_id = 1
) g
on l.Project_Employee_Id = g.Project_Employee_Id
and l.Schedule_Occupation_Id = g.Schedule_Occupation_Id


update #occ_list
set map_to_occupation_id = null
where ee_occ_id = 1;

UPDATE tcg
SET tcg.occupation_id = occ.map_to_occupation_id 
FROM #occ_list occ
JOIN capspay.tc_timecard_gross tcg
on tcg.Occupation_Id = occ.Occupation_Id
and tcg.is_deleted = 0
WHERE occ.map_to_occupation_id IS NOT NULL 
AND tcg.is_deleted = 0 AND tcg.occupation_id = occ.occupation_Id;


UPDATE tcd
SET tcd.occupation_id = l.map_to_occupation_id
FROM #occ_list l
join capspay.tc_timecard_day tcd
on tcd.Occupation_Id = l.Occupation_Id
and tcd.is_deleted = 0
WHERE l.map_to_occupation_id IS NOT NULL 
and tcd.is_deleted = 0 AND tcd.occupation_id = l.occupation_Id;

UPDATE  tch
SET tch.occupation_id = l.map_to_occupation_id
FROM #occ_list l
JOIN capspay.tc_timecard_header tch
on tch.occupation_id = l.occupation_id
WHERE l.map_to_occupation_id IS NOT NULL 
AND tch.is_deleted = 0 AND tch.occupation_id = l.occupation_Id;

UPDATE  tce
SET tce.occupation_id = l.map_to_occupation_id
FROM #occ_list l
JOIN capspay.em_project_employee_expense tce
on tce.occupation_id = l.occupation_id
WHERE l.map_to_occupation_id IS NOT NULL 
AND tce.is_deleted = 0 AND tce.occupation_id = l.occupation_Id;

UPDATE occ 
SET occ.Is_Deleted = 1
FROM #occ_list l
JOIN capspay.Em_Occupation occ
on occ.Occupation_Id = l.Occupation_Id
and occ.is_deleted = 0
WHERE l.map_to_occupation_id IS NOT NULL
AND occ.is_deleted = 0 AND occ.occupation_id = l.occupation_Id;

