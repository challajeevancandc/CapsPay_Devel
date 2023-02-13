SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create procedure fmsplus.fms_rp_bmp_ytd_sick_rpt
As
Begin
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

select
	emas.Last_Name
	,emas.First_Name
	,emas.SSN
	,isnull(corp.corp_name,'') Corp_Name
	,isnull(corp.fed_id,'') FEIN
	,sum(case when sch.Is_Exempt_Ind = 1 then tcg.g_hours*8 else tcg.g_hours end) Sick_Hours
	,sum(tcg.g_gross) Sick_Wages
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	CapsPay.vw_tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
inner join 
	capspay.pr_pay_type pty
		on tcg.pay_type_id = pty.pay_type_id
inner join
	capspay.hg_schedule_occupation occ 
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.hg_schedule sch 
		on occ.schedule_id = sch.schedule_id	
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
left join 
	capspay.eo_eor_loan_out_corp corp
		on emp.eor_loan_out_corp_id = corp.eor_loan_out_corp_id
where 
	year(igrp.pay_date) = 2019
	and 
	cli.Client_Billing_Pool_Id = 94
	and
	pty.Pay_Type = 'SICK'
group by 
	emas.Last_Name
	,emas.First_Name
	,emas.SSN
	,isnull(corp.corp_name,'') 
	,isnull(corp.fed_id,'') 
order by
	emas.Last_Name
	,emas.First_Name
	,emas.SSN
	,Corp_Name
	,FEIN	;
End;