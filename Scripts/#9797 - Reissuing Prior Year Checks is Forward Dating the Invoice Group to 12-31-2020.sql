/*
select distinct ig.invoice_group_id,ig.pay_date as invoice_date,ps.pay_date as check_date,tch.batch_id
FROM CapsPay.Tc_Timecard_Header tch
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
WHERE tch.Is_Deleted=0 AND tcha.Adjustment_Type='REISSUE_CHECK_PRIOR'
AND ps.Pay_Date<ig.Pay_Date and year(ig.pay_date)=year(getdate())

*/
update ig set ig.pay_date=ps.pay_date,ig.updated_on=getdate(),ig.Updated_By=10347
FROM CapsPay.Tc_Timecard_Header tch
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
WHERE tch.Is_Deleted=0 AND tcha.Adjustment_Type='REISSUE_CHECK_PRIOR'
AND ps.Pay_Date<ig.Pay_Date and year(ig.pay_date)=year(getdate())