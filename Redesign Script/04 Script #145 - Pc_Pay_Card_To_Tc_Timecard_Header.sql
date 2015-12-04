USE caps_pay_payroll_dev_redesign
GO

ALTER table dbo.tc_timecard_header Add Batch_Id bigint
GO
Alter table dbo.tc_timecard_header Add Project_Employee_Id Int
GO
Alter table dbo.tc_timecard_header Add Timecard_Header_Adjusted_From_Id bigint
GO
Alter table dbo.tc_timecard_header Add Eor_Employee_Id Int
GO
Alter table dbo.tc_timecard_header Add Is_Negative_Adjustment Bit
GO
Alter table dbo.tc_timecard_header Add Is_Adjust_Billing Bit
GO
Alter table dbo.tc_timecard_header Add Is_Adjust_EOR Bit
GO
Alter table dbo.tc_timecard_header Add Is_Void_Check Bit
GO
Alter table dbo.tc_timecard_header Add Is_Net_Returned Bit
GO
Alter table dbo.tc_timecard_header Add Is_Adjust_Orig_Geocode Bit
GO
Alter table dbo.tc_timecard_header Add Is_Adjust_Orig_Fed_State_W4 Bit
GO
Alter table dbo.tc_timecard_header Add Is_Adjust_Pending_EOR_Tax Bit
GO
Alter table dbo.tc_timecard_header Add Is_Check_Reissue Bit
GO
Alter table dbo.tc_timecard_header Add Is_Force_Mtf_Refund Bit
GO
Alter table dbo.tc_timecard_header Add Is_Reduce_Fwt_To_Avoid_Recoup Bit
GO
Alter table dbo.tc_timecard_header Add Is_Reduce_Swt_To_Avoid_Recoup Bit
GO
Alter table dbo.tc_timecard_header Add Adjustment_Type varchar(15)
GO
Alter table dbo.tc_timecard_header Add Void_Type varchar(10)
GO
Alter table dbo.tc_timecard_header Add Resident_Geocode varchar(40)
GO
Alter table dbo.tc_timecard_header Add Work_Period_D int
GO
Alter table dbo.tc_timecard_header Add Work_Period_W int
GO
Alter table dbo.tc_timecard_header Add Work_Period_Bw int
GO
Alter table dbo.tc_timecard_header Add Work_Period_Sm int
GO
Alter table dbo.tc_timecard_header Add Work_Period_M int
GO
Alter table dbo.tc_timecard_header Add Work_Period_Q int
GO
Alter table dbo.tc_timecard_header Add Work_Period_Sa int
GO
Alter table dbo.tc_timecard_header Add Work_Period_A int
GO
Alter table dbo.tc_timecard_header Add Check_Memo varchar(45)
GO
Alter table dbo.tc_timecard_header Add Is_Corp bit
GO
Alter table dbo.tc_timecard_header Add Employee_type_Id bigint
GO
Alter table dbo.tc_timecard_header Add Is_Flagged bit
GO
Alter table dbo.tc_timecard_header Add Is_Cfwt_Exempt bit
GO
Alter table dbo.tc_timecard_header Add Is_Sick_Time_Accrual bit
GO



Update dbo.tc_timecard_header 
Set Batch_id = pc.idbatch,
    Project_employee_id = pc.idProject_employee,
	Timecard_header_adjusted_from_id=pc_adjust.idTimecard_header,
	eor_employee_id=pc.ideor_employee,
	is_negative_adjustment =pc.is_negative_adjustment,
	is_adjust_billing =pc.is_adjust_billing,
	is_adjust_EOR =pc.is_adjust_EOR,
	is_void_check =pc.is_void_check,
	is_net_returned =pc.is_net_returned,
	is_adjust_orig_geocode =pc.is_adjust_orig_geocode,
	is_adjust_orig_fed_state_w4 =pc.is_adjust_orig_fed_state_w4,
	is_adjust_pending_EOR_tax =pc.is_adjust_pending_EOR_tax,
	is_check_reissue =pc.is_check_reissue,
	is_force_mtf_refund =pc.is_force_mtf_refund,
	is_reduce_fwt_to_avoid_recoup =pc.is_reduce_fwt_to_avoid_recoup,
	is_reduce_swt_to_avoid_recoup =pc.is_reduce_swt_to_avoid_recoup,
	adjustment_type =pc.adjustment_type,
	void_type =pc.void_type,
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
	is_corp =pc.is_corp,
	employee_type_id =pc.idemployee_type,
	is_flagged =pc.flagged,
	is_cfwt_exempt =pc.is_cfwt_exempt,
	is_sick_time_accrual =pc.is_sick_time_accrual
From dbo.tc_timecard_header tch join dbo.pc_pay_card pc on tch.idtimecard_header = pc.idtimecard_header
Left Join dbo.pc_pay_card pc_adjust on pc_adjust.idpay_card = pc.idpay_card_adjusted_from
GO