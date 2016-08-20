ALTER table dbo.tc_timecard_header Add Batch_Id bigint
GO
Alter table dbo.tc_timecard_header Add Project_Employee_Id Int
GO
--------eor_employee_id not required, join project employee id to get eor employee id

--bringing back eor_employee_id, needed for the performance
Alter table dbo.tc_timecard_header Add Eor_Employee_Id Int
GO


Alter table dbo.tc_timecard_header Add Timecard_Header_Adjusted_From_Id bigint
GO
--Moving Adjustment timecard fields to seperate table
--Alter table dbo.tc_timecard_header Add Is_Negative_Adjustment Bit
--GO
--Alter table dbo.tc_timecard_header Add Is_Adjust_Billing Bit
--GO
--Alter table dbo.tc_timecard_header Add Is_Adjust_EOR Bit
--GO
--Alter table dbo.tc_timecard_header Add Is_Void_Check Bit
--GO
--Alter table dbo.tc_timecard_header Add Is_Net_Returned Bit
--GO
--Alter table dbo.tc_timecard_header Add Is_Adjust_Orig_Geocode Bit
--GO
--Alter table dbo.tc_timecard_header Add Is_Adjust_Orig_Fed_State_W4 Bit
--GO
--Alter table dbo.tc_timecard_header Add Is_Adjust_Pending_EOR_Tax Bit
--GO
--Alter table dbo.tc_timecard_header Add Is_Check_Reissue Bit
--GO
--Alter table dbo.tc_timecard_header Add Is_Force_Mtf_Refund Bit
--GO
Alter table dbo.tc_timecard_header Add Is_Reduce_Fwt_To_Avoid_Recoup BIT DEFAULT 1
GO
Alter table dbo.tc_timecard_header Add Is_Reduce_Swt_To_Avoid_Recoup BIT DEFAULT 1
--GO
--Alter table dbo.tc_timecard_header Add Adjustment_Type varchar(15)
--GO
--Alter table dbo.tc_timecard_header Add Void_Type varchar(10)
--GO
Alter table dbo.tc_timecard_header Add Resident_Geocode varchar(40)
GO
Alter table dbo.tc_timecard_header Add Work_Period_D INT DEFAULT 0
GO
Alter table dbo.tc_timecard_header Add Work_Period_W int DEFAULT 0
GO
Alter table dbo.tc_timecard_header Add Work_Period_Bw int DEFAULT 0
GO
Alter table dbo.tc_timecard_header Add Work_Period_Sm int DEFAULT 0
GO
Alter table dbo.tc_timecard_header Add Work_Period_M int DEFAULT 0
GO
Alter table dbo.tc_timecard_header Add Work_Period_Q int DEFAULT 0
GO
Alter table dbo.tc_timecard_header Add Work_Period_Sa int DEFAULT 0
GO
Alter table dbo.tc_timecard_header Add Work_Period_A int DEFAULT 0
GO
Alter table dbo.tc_timecard_header Add Check_Memo varchar(45)
GO
--Alter table dbo.tc_timecard_header Add Is_Corp bit
--GO
--Alter table dbo.tc_timecard_header Add Employee_type_Id bigint
--GO
Alter table dbo.tc_timecard_header Add Is_Flagged bit
GO
Alter table dbo.tc_timecard_header Add Is_Cfwt_Exempt BIT DEFAULT 0
GO
Alter table dbo.tc_timecard_header Add Is_Sick_Time_Accrual BIT DEFAULT 1
GO



Update dbo.tc_timecard_header 
Set Batch_id = pc.idbatch,
    Project_employee_id = pc.idProject_employee,
	eor_employee_id=pc.ideor_employee,
	Timecard_header_adjusted_from_id=pc_adjust.idTimecard_header,
	--is_negative_adjustment =pc.is_negative_adjustment,
	--is_adjust_billing =pc.is_adjust_billing,
	--is_adjust_EOR =pc.is_adjust_EOR,
	--is_void_check =pc.is_void_check,
	--is_net_returned =pc.is_net_returned,
	--is_adjust_orig_geocode =pc.is_adjust_orig_geocode,
	--is_adjust_orig_fed_state_w4 =pc.is_adjust_orig_fed_state_w4,
	--is_adjust_pending_EOR_tax =pc.is_adjust_pending_EOR_tax,
	--is_check_reissue =pc.is_check_reissue,
	--is_force_mtf_refund =pc.is_force_mtf_refund,
	is_reduce_fwt_to_avoid_recoup =pc.is_reduce_fwt_to_avoid_recoup,
	is_reduce_swt_to_avoid_recoup =pc.is_reduce_swt_to_avoid_recoup,
	--adjustment_type =pc.adjustment_type,
	--void_type =pc.void_type,
	resident_geocode =pc.resident_geocode,
	work_period_d =pc.work_period_d,
	work_period_w =pc.work_period_w,
	work_period_bw =pc.work_period_bw,
	work_period_sm =pc.work_period_sm,
	work_period_m =pc.work_period_m,
	work_period_q =pc.work_period_q,
	work_period_sa =pc.work_period_sa,
	work_period_a =pc.work_period_a,
	check_memo =pc.check_memo,
	--is_corp =pc.is_corp,
	--employee_type_id =pc.idemployee_type,
	is_flagged =pc.flagged,
	is_cfwt_exempt =pc.is_cfwt_exempt,
	is_sick_time_accrual =pc.is_sick_time_accrual
From dbo.tc_timecard_header tch join dbo.pc_pay_card pc on tch.idtimecard_header = pc.idtimecard_header
Left Join dbo.pc_pay_card pc_adjust on pc_adjust.idpay_card = pc.idpay_card_adjusted_from
GO




alter table tc_timecard_header add Union_Local_Id int
GO

Update tc_timecard_header
set Union_Local_Id= p.idunionlocal
From tc_timecard_header tch join ax_union_local p on p.union_id = tch.union_id
and p.deleted=0
GO

Update tc_timecard_header
set Union_Local_Id= p.idunionlocal
From tc_timecard_header tch join pc_pay_card_gross p on p.union_id = tch.union_id
and p.deleted=0
AND tch.Union_Local_Id IS NULL
AND tch.Deleted=0
GO



UPDATE tc_timecard_header
SET Deleted=pc.Deleted
FROM tc_timecard_header tch JOIN dbo.pc_pay_card pc ON tch.idTimecard_header=pc.idTimecard_header
GO

UPDATE dbo.Tc_Timecard_Header
SET Eor_Employee_Id=ps.idEor_Employee
FROM dbo.Tc_Timecard_Header tch
JOIN dbo.Ps_Pay_Sheet ps ON ps.idPay_Sheet = tch.idPay_Sheet AND ps.Deleted=0
WHERE tch.Deleted=0
AND tch.idPay_Sheet IS NOT NULL
AND tch.Eor_Employee_Id IS NULL
GO

ALTER TABLE dbo.Tc_Expense ADD Schedule_Occupation_Id INT NULL
GO
UPDATE dbo.Tc_Expense
SET Schedule_Occupation_Id=pcg.idScheduleOccupation
FROM dbo.Tc_Expense tce
JOIN dbo.pc_pay_card_gross pcg ON pcg.idTimecard_expense=tce.idTimecard_Expense

ALTER TABLE dbo.tc_other_pay ADD Schedule_Occupation_Id INT NULL
GO
UPDATE dbo.tc_other_pay
SET Schedule_Occupation_Id=pcg.idScheduleOccupation
FROM dbo.tc_other_pay tce
JOIN dbo.pc_pay_card_gross pcg ON pcg.idTimecard_other_pay=tce.idTimecard_other_pay

ALTER TABLE dbo.Tc_Expense ADD Work_State VARCHAR(20) NULL
GO

UPDATE dbo.Tc_Expense
SET Work_State=pcg.Work_State
FROM dbo.Tc_Expense tce
JOIN dbo.pc_pay_card_gross pcg ON pcg.idTimecard_expense=tce.idTimecard_Expense

ALTER TABLE dbo.tc_other_pay ADD Work_State VARCHAR(20) NULL
GO

UPDATE dbo.tc_other_pay
SET Work_State=pcg.Work_State
FROM dbo.tc_other_pay tce
JOIN dbo.pc_pay_card_gross pcg ON pcg.idTimecard_other_pay=tce.idTimecard_other_pay
GO


DELETE FROM dbo.tc_timecard_billing
WHERE create_datetime<DATEADD(MONTH,-3,GETDATE())
AND Deleted>0
GO
DELETE FROM dbo.pc_pay_card_gross
WHERE create_datetime<DATEADD(MONTH,-3,GETDATE())
AND Deleted>0
GO
DELETE FROM dbo.tc_timecard_gross
WHERE update_datetime<DATEADD(MONTH,-3,GETDATE())
AND Deleted>0
GO
DELETE FROM dbo.tc_fringe
WHERE update_datetime<DATEADD(MONTH,-3,GETDATE())
AND Deleted>0
GO
DELETE FROM dbo.tc_expense
WHERE update_datetime<DATEADD(MONTH,-3,GETDATE())
AND Deleted>0
GO
DELETE FROM dbo.tc_other_pay
WHERE update_datetime<DATEADD(MONTH,-3,GETDATE())
AND Deleted>0
GO
DELETE FROM dbo.tc_timecard_msgs
WHERE Deleted>0
GO
DELETE FROM dbo.tc_timecard_deduction
WHERE create_datetime<DATEADD(MONTH,-3,GETDATE())
AND Deleted>0
GO

DELETE FROM dbo.ps_eor_tax
WHERE create_datetime<DATEADD(MONTH,-3,GETDATE())
AND Deleted>0
GO