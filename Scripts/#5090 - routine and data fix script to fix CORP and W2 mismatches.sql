/* part #1:  routine to generate the SQL update scripts

IF OBJECT_ID('tempdb..#t_list') IS NOT NULL
   DROP TABLE #t_list

select checks.*, adj.*
INTO #t_list
FROM
(
select distinct cli.client_id, ba.project_id, eor.Mastertax_Code, ps.eor_employee_id as ps_eor_employee_id, tch.eor_employee_id as tch_eor_employee_id, 
tch.Project_Employee_Id, tch.Occupation_Id,
year(ig.pay_date) as tax_year, ig.pay_date, ig.Invoice_Group_Id, cli.client_name, proj.proj_name, inv.Invoice_Num, ba.batch_id, 
ba.Is_Etc_Batch, ba.batch_type, ps.Check_Number, et1.Employee_Type as timecard_employee_type, et2.Employee_Type as check_employee_type, 
eem.Last_Name, eem.First_Name, ps.Payee, ps.ssn, tch.timecard_header_id
from capspay.pr_invoice_group ig (NOLOCK)
join capspay.pr_invoice inv (NOLOCK)
on ig.invoice_group_id = inv.invoice_group_id
and ig.is_deleted = 0
and inv.is_deleted = 0
and ig.Is_Sent_To_Accounting = 1
-- and ig.pay_date >= '2014-01-01'
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.Invoice_Group_Id
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
and tch.is_deleted = 0
join capspay.pa_batch ba (NOLOCK)
on ba.Invoice_Id = inv.invoice_id
and ba.is_deleted = 0
join capspay.cl_project proj (NOLOCK)
on ba.project_id = proj.project_id
and proj.is_deleted = 0
join capspay.cl_client cli (NOLOCK)
on proj.client_id = cli.client_id
and cli.is_deleted = 0
join capspay.aa_eor eor (NOLOCK)
on ig.eor_id = eor.eor_id
and eor.is_deleted = 0
join capspay.Eo_Eor_Employee ee (NOLOCK)
on ee.Eor_Employee_Id = tch.Eor_Employee_Id
and ee.is_deleted = 0
join capspay.Eo_Eor_Employee ee2 (NOLOCK)
on ee2.Eor_Employee_Id = ps.Eor_Employee_Id
and ee2.is_deleted = 0
join capspay.Eo_Eor_Employee_master eem (NOLOCK)
on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
and ee.is_deleted = 0
join capspay.Aa_Employee_Type et1 (nolock)
on et1.Employee_Type_Id = ee.Employee_Type_Id
and et1.is_deleted = 0
join capspay.Aa_Employee_Type et2 (nolock)
on et2.Employee_Type_Id = ps.Employee_Type_Id
and et2.is_deleted = 0
where ((ps.Eor_Employee_Id != tch.Eor_Employee_Id))
and ps.Pay_Date between '2018-01-01' and '2018-12-31'
and ba.batch_type != 'Adjustment'
) checks
LEFT JOIN 
(
SELECT et.Employee_Type as adjustment_check_employee_type, tch.eor_employee_id as tc_eor_employee_id, COALESCE(chk.check_number, ps.check_number) as adjustment_check_number, timecard_header_id as adjustment_timecard_header_id, tch.batch_id as adjustment_batch, Timecard_Header_Adjusted_From_Id
FROM capspay.tc_timecard_header tch (nolock)
join capspay.pa_batch ba (nolock)
on tch.batch_id = ba.batch_id
and tch.is_deleted = 0
and ba.is_deleted = 0
join capspay.ps_pay_sheet ps (nolock)
on tch.pay_sheet_id = ps.pay_sheet_id 
and ps.is_deleted = 0
join capspay.pr_invoice_group ig (nolock)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ig.is_sent_to_accounting = 1
join capspay.ps_payment chk (nolock)
on chk.Pay_Sheet_Id = ps.pay_sheet_id
and chk.Check_Number is not null
and chk.is_deleted = 0
join capspay.Aa_Employee_Type et (nolock)
on ps.Employee_Type_Id = et.Employee_Type_Id
and et.is_deleted = 0
) adj 
on adj.timecard_header_adjusted_from_id = checks.timecard_header_id
order by 1, 2, coalesce(timecard_header_adjusted_from_id, timecard_header_id, adjustment_timecard_header_id)

      IF OBJECT_ID('tempdb..#t_new_list') IS NOT NULL
        DROP TABLE #t_new_list

select distinct client_id, project_id, batch_id, timecard_header_id, ps_eor_employee_id, #t_list.occupation_id, occ.Schedule_Occupation_Id
into #t_new_list
from #t_list 
join capspay.Em_Occupation occ 
on occ.Occupation_Id = #t_list.occupation_id
where adjustment_batch is null

declare @client_id bigint, @project_id bigint, @batch_id bigint, @ps_eor_employee_id bigint, @occupation_id bigint, @schedule_occupation_id bigint, @timecard_header_id bigint;
declare @u_batch_id bigint, @u_timecard_header_id bigint, @u_ps_eor_employee_id bigint, @u_project_employee_id bigint, @u_occupation_id bigint, @u_schedule_occupation_id bigint;
declare @sql varchar(max), @u_ssn VARCHAR(20), @i int = 1;
declare c1 cursor for select client_id, project_id, batch_id, timecard_header_id, ps_eor_employee_id, occupation_id, schedule_occupation_id from #t_new_list
print 'starting....'
open c1
fetch next from c1 into @client_id, @project_id, @batch_id, @timecard_header_id, @ps_eor_employee_id, @occupation_id, @schedule_occupation_id
while @@FETCH_STATUS = 0
begin
	-- print convert(varchar, @ps_eor_employee_id);
	fetch next from c1 into @client_id, @project_id, @batch_id, @timecard_header_id, @ps_eor_employee_id, @occupation_id, @schedule_occupation_id
	select @u_batch_id = @batch_id, @u_timecard_header_id = @timecard_header_id, 
		@u_ps_eor_employee_id = @ps_eor_employee_id, 
		@u_project_employee_id = pe.project_employee_id, 
		@u_occupation_id = occ.occupation_id,
		@u_schedule_occupation_id = occ.schedule_occupation_id,
		@u_ssn = em.ssn
	from capspay.em_employee em
	join capspay.Em_Project_Employee pe
	on em.Employee_Id = pe.Employee_Id
		and em.is_deleted = 0
		and pe.is_deleted = 0
		and em.eor_employee_id = @ps_eor_employee_id
		and em.client_id = @client_id
		and pe.project_id = @project_id
	join capspay.Em_Occupation occ
		on occ.Project_Employee_Id = pe.project_employee_id
		and occ.is_deleted = 0
		and occ.schedule_occupation_id = @schedule_occupation_id
	where em.Eor_Employee_Id=@ps_eor_employee_id
	if @ps_eor_employee_id is  null 
		print CONCAT('@ps_eor_employee_id is null, tc #', @u_timecard_header_id)
	else if @u_project_employee_id is null
		print concat('@u_project_employee_id is null, tc #', @u_timecard_header_id)
	else if @u_occupation_id is null
		print concat('@u_occupation_id is null, tc #', @u_occupation_id)
	print '-- ----------------------------------------------'
	print concat('-- #', @i, ', batch_id = ', @u_batch_id, ', ssn = ', @u_ssn)
	select @sql = CONCAT('-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = ', @ps_eor_employee_id, ' join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;');
	print @sql;
	select @sql = CONCAT('UPDATE capspay.tc_timecard_header SET eor_employee_id = ', @ps_eor_employee_id, ', project_employee_id = ', @u_project_employee_id, ', occupation_id = ', @u_occupation_id, ', updated_by = 707, updated_on = ''', FORMAT(GETDATE(), 'yyyy-MM-dd HH:mm:ss'), ''' WHERE is_deleted = 0 AND timecard_header_id = ', @u_timecard_header_id, ';');
	PRINT @sql;
	select @sql = CONCAT('UPDATE capspay.tc_timecard_gross SET occupation_id=', @u_occupation_id, ', schedule_occupation_id =', @u_schedule_occupation_id, ', updated_by = 707, updated_on = ''', FORMAT(GETDATE(), 'yyyy-MM-dd HH:mm:ss'), ''' WHERE is_deleted = 0  AND timecard_header_id = ', @u_timecard_header_id, ';');
	PRINT @sql;
	print '-- ----------------------------------------------'
	set @i = @i + 1
end
close c1;
deallocate c1;
print 'all done....'


*/

/* part #2:  the update scripts generated from part #1 */

-- ----------------------------------------------
-- #1, batch_id = 716225, ssn = 379810333
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1694029 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1694029, project_employee_id = 2413823, occupation_id = 2701424, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5419217;
UPDATE capspay.tc_timecard_gross SET occupation_id=2701424, schedule_occupation_id =157887, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5419217;
-- ----------------------------------------------
-- ----------------------------------------------
-- #2, batch_id = 651846, ssn = 019727613
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1535414 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1535414, project_employee_id = 2348684, occupation_id = 2629354, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5118076;
UPDATE capspay.tc_timecard_gross SET occupation_id=2629354, schedule_occupation_id =30180, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5118076;
-- ----------------------------------------------
-- ----------------------------------------------
-- #3, batch_id = 664642, ssn = 591807003
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1687049 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1687049, project_employee_id = 2358178, occupation_id = 2640271, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5141312;
UPDATE capspay.tc_timecard_gross SET occupation_id=2640271, schedule_occupation_id =263804, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5141312;
-- ----------------------------------------------
-- ----------------------------------------------
-- #4, batch_id = 661940, ssn = 492747760
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1493014 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1493014, project_employee_id = 2349873, occupation_id = 2630670, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5120814;
UPDATE capspay.tc_timecard_gross SET occupation_id=2630670, schedule_occupation_id =228091, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5120814;
-- ----------------------------------------------
-- ----------------------------------------------
-- #5, batch_id = 691093, ssn = 552638124
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1630289 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1630289, project_employee_id = 2422935, occupation_id = 2711971, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5291224;
UPDATE capspay.tc_timecard_gross SET occupation_id=2711971, schedule_occupation_id =227839, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5291224;
-- ----------------------------------------------
-- ----------------------------------------------
-- #6, batch_id = 691093, ssn = 552638124
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1630289 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1630289, project_employee_id = 2422935, occupation_id = 2711971, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5291225;
UPDATE capspay.tc_timecard_gross SET occupation_id=2711971, schedule_occupation_id =227839, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5291225;
-- ----------------------------------------------
-- ----------------------------------------------
-- #7, batch_id = 691093, ssn = 552638124
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1630289 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1630289, project_employee_id = 2422935, occupation_id = 2711971, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5291226;
UPDATE capspay.tc_timecard_gross SET occupation_id=2711971, schedule_occupation_id =227839, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5291226;
-- ----------------------------------------------
-- ----------------------------------------------
-- #8, batch_id = 693093, ssn = 552638124
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1630289 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1630289, project_employee_id = 2422935, occupation_id = 2711971, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5310636;
UPDATE capspay.tc_timecard_gross SET occupation_id=2711971, schedule_occupation_id =227839, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5310636;
-- ----------------------------------------------
-- ----------------------------------------------
-- #9, batch_id = 693871, ssn = 552638124
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1630289 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1630289, project_employee_id = 2422935, occupation_id = 2711971, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5313322;
UPDATE capspay.tc_timecard_gross SET occupation_id=2711971, schedule_occupation_id =227839, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5313322;
-- ----------------------------------------------
-- ----------------------------------------------
-- #10, batch_id = 706889, ssn = 552638124
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1630289 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1630289, project_employee_id = 2422935, occupation_id = 2711971, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5347193;
UPDATE capspay.tc_timecard_gross SET occupation_id=2711971, schedule_occupation_id =227839, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5347193;
-- ----------------------------------------------
-- ----------------------------------------------
-- #11, batch_id = 707903, ssn = 552638124
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1630289 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1630289, project_employee_id = 2422935, occupation_id = 2711971, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5360281;
UPDATE capspay.tc_timecard_gross SET occupation_id=2711971, schedule_occupation_id =227839, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5360281;
-- ----------------------------------------------
-- ----------------------------------------------
-- #12, batch_id = 648049, ssn = 442689432
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1611756 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1611756, project_employee_id = 2299367, occupation_id = 2574422, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5067771;
UPDATE capspay.tc_timecard_gross SET occupation_id=2574422, schedule_occupation_id =227811, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5067771;
-- ----------------------------------------------
-- ----------------------------------------------
-- #13, batch_id = 662378, ssn = 442689432
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1611756 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1611756, project_employee_id = 2340789, occupation_id = 2620547, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5120593;
UPDATE capspay.tc_timecard_gross SET occupation_id=2620547, schedule_occupation_id =319975, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5120593;
-- ----------------------------------------------
-- ----------------------------------------------
-- #14, batch_id = 664604, ssn = 442689432
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1611756 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1611756, project_employee_id = 2340789, occupation_id = 2620547, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5136264;
UPDATE capspay.tc_timecard_gross SET occupation_id=2620547, schedule_occupation_id =319975, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5136264;
-- ----------------------------------------------
-- ----------------------------------------------
-- #15, batch_id = 666858, ssn = 442689432
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1611756 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1611756, project_employee_id = 2340789, occupation_id = 2620547, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5153500;
UPDATE capspay.tc_timecard_gross SET occupation_id=2620547, schedule_occupation_id =319975, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5153500;
-- ----------------------------------------------
-- ----------------------------------------------
-- #16, batch_id = 668827, ssn = 442689432
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1611756 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1611756, project_employee_id = 2340789, occupation_id = 2620547, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5168447;
UPDATE capspay.tc_timecard_gross SET occupation_id=2620547, schedule_occupation_id =319975, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5168447;
-- ----------------------------------------------
-- ----------------------------------------------
-- #17, batch_id = 670945, ssn = 442689432
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1611756 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1611756, project_employee_id = 2340789, occupation_id = 2620547, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5189212;
UPDATE capspay.tc_timecard_gross SET occupation_id=2620547, schedule_occupation_id =319975, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5189212;
-- ----------------------------------------------
-- ----------------------------------------------
-- #18, batch_id = 673240, ssn = 442689432
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1611756 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1611756, project_employee_id = 2340789, occupation_id = 2620547, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5215962;
UPDATE capspay.tc_timecard_gross SET occupation_id=2620547, schedule_occupation_id =319975, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5215962;
-- ----------------------------------------------
-- ----------------------------------------------
-- #19, batch_id = 675259, ssn = 442689432
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1611756 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1611756, project_employee_id = 2340789, occupation_id = 2620547, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5233559;
UPDATE capspay.tc_timecard_gross SET occupation_id=2620547, schedule_occupation_id =319975, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5233559;
-- ----------------------------------------------
-- ----------------------------------------------
-- #20, batch_id = 687630, ssn = 442689432
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1611756 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1611756, project_employee_id = 2340789, occupation_id = 2620547, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5263914;
UPDATE capspay.tc_timecard_gross SET occupation_id=2620547, schedule_occupation_id =319975, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5263914;
-- ----------------------------------------------
-- ----------------------------------------------
-- #21, batch_id = 638158, ssn = 006043508
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1670049 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1670049, project_employee_id = 2279895, occupation_id = 2552687, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 4987141;
UPDATE capspay.tc_timecard_gross SET occupation_id=2552687, schedule_occupation_id =227801, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 4987141;
-- ----------------------------------------------
-- ----------------------------------------------
-- #22, batch_id = 639408, ssn = 006043508
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1670049 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1670049, project_employee_id = 2279895, occupation_id = 2552687, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 4997346;
UPDATE capspay.tc_timecard_gross SET occupation_id=2552687, schedule_occupation_id =227801, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 4997346;
-- ----------------------------------------------
-- ----------------------------------------------
-- #23, batch_id = 641625, ssn = 006043508
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1670049 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1670049, project_employee_id = 2279895, occupation_id = 2552687, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5015309;
UPDATE capspay.tc_timecard_gross SET occupation_id=2552687, schedule_occupation_id =227801, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5015309;
-- ----------------------------------------------
-- ----------------------------------------------
-- #24, batch_id = 643611, ssn = 006043508
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1670049 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1670049, project_employee_id = 2279895, occupation_id = 2552687, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5033292;
UPDATE capspay.tc_timecard_gross SET occupation_id=2552687, schedule_occupation_id =227801, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5033292;
-- ----------------------------------------------
-- ----------------------------------------------
-- #25, batch_id = 645598, ssn = 006043508
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1670049 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1670049, project_employee_id = 2279895, occupation_id = 2552687, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5047322;
UPDATE capspay.tc_timecard_gross SET occupation_id=2552687, schedule_occupation_id =227801, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5047322;
-- ----------------------------------------------
-- ----------------------------------------------
-- #26, batch_id = 648071, ssn = 617185360
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1653102 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1653102, project_employee_id = 2332999, occupation_id = 2611919, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 5064183;
UPDATE capspay.tc_timecard_gross SET occupation_id=2611919, schedule_occupation_id =227796, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 5064183;
-- ----------------------------------------------
-- ----------------------------------------------
-- #27, batch_id = 637209, ssn = 397746282
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1670350 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1670350, project_employee_id = 2232977, occupation_id = 2499999, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 4970371;
UPDATE capspay.tc_timecard_gross SET occupation_id=2499999, schedule_occupation_id =227839, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 4970371;
-- ----------------------------------------------
-- ----------------------------------------------
-- #28, batch_id = 639035, ssn = 397746282
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1670350 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1670350, project_employee_id = 2232977, occupation_id = 2499999, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 4994668;
UPDATE capspay.tc_timecard_gross SET occupation_id=2499999, schedule_occupation_id =227839, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 4994668;
-- ----------------------------------------------
-- ----------------------------------------------
-- #29, batch_id = 639035, ssn = 397746282
-- SELECT eem.last_name, eem.first_name, eem.ssn, et.employee_type FROM capspay.eo_eor_employee ee JOIN capspay.Eo_Eor_Employee_master eem on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id and ee.is_deleted = 0 and eem.is_deleted = 0 AND ee.eor_employee_id = 1670350 join capspay.aa_employee_type et on ee.employee_type_id = et.employee_type_id and et.is_deleted = 0;
UPDATE capspay.tc_timecard_header SET eor_employee_id = 1670350, project_employee_id = 2232977, occupation_id = 2499999, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0 AND timecard_header_id = 4994668;
UPDATE capspay.tc_timecard_gross SET occupation_id=2499999, schedule_occupation_id =227839, updated_by = 707, updated_on = '2018-07-18 23:54:58' WHERE is_deleted = 0  AND timecard_header_id = 4994668;
-- ----------------------------------------------
