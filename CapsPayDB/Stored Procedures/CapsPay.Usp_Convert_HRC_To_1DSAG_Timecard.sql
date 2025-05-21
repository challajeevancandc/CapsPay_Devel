SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE CapsPay.Usp_Convert_HRC_To_1DSAG_Timecard
( 
	@Interface_Batch_Id BIGINT = NULL
) 
AS 
BEGIN 
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
	  DECLARE @location_id SMALLINT, @project_location_id INT, @payroll_source_id TINYINT;

	  SELECT @payroll_source_id = MAX(payroll_source_id) FROM Capspay.Payroll_Source WHERE payroll_source = 'FILE IMPORT' AND Is_Deleted = 0;

	  SELECT @location_id = MAX(vtc.Location_Id), @project_location_id = MAX(vtc.Project_Location_Id)
	  FROM capspay.pa_batch ba
	  join capspay.vi_interface_batch vba
	  on ba.batch_id = vba.batch_id
	  and ba.is_deleted = 0
	  and vba.is_deleted = 0
	  and isnull(ba.batch_id, 0) != 0
	  and isnull(vba.batch_id, 0) != 0
	  and vba.Interface_Batch_Id = @interface_batch_id
	  and ba.batch_status = 'Open'
	  JOIN capspay.Vi_Interface_Timecard vtc
	  on vba.Interface_Batch_Id = vtc.Interface_Batch_Id
	  and vtc.is_deleted = 0;

  	  update capspay.pa_batch
	  set batch_type = 'Extras', Location_Id = @location_id, 
		Project_Location_Id = @project_location_id, 
		Payroll_Soruce_Id = @payroll_source_id, 
		Batch_Description = REPLACE(Batch_Description, 'VENUE INTERFACE', '1DSAG INTERFACE')
	  from
	  capspay.pa_batch ba
	  join capspay.vi_interface_batch vba
	  on ba.batch_id = vba.batch_id
	  and ba.is_deleted = 0
	  and vba.is_deleted = 0
	  and isnull(ba.batch_id, 0) != 0
	  and isnull(vba.batch_id, 0) != 0
	  and vba.Interface_Batch_Id = @interface_batch_id
	  and ba.batch_status = 'Open';


		update capspay.tc_timecard_header
		SET tc_timecard_header.timecard_type_id = to_tt.Timecard_Type_Id,
		tc_timecard_header.total_gross = itc.estimated_gross,
		tc_timecard_header.Estimated_Gross = itc.Estimated_Gross,
		tc_timecard_header.Guarantee_Hours = itc.Guarantee_Hours
		from capspay.Vi_Interface_Batch ifba
		join capspay.vi_interface_timecard itc
		on ifba.Interface_Batch_Id = itc.Interface_Batch_Id
		and ifba.is_deleted = 0
		and itc.is_deleted = 0
		and ifba.interface_batch_id = @interface_batch_id
		join capspay.tc_timecard_header tch
		on itc.timecard_header_id = tch.timecard_header_id
		and itc.is_deleted = 0
		and tch.is_deleted = 0
		and ISNULL(itc.Timecard_Header_Id, 0) != 0
		and ISNULL(tch.batch_id, 0) != 0
		join capspay.pa_batch ba
		on tch.batch_id = ba.batch_id
		and ba.is_deleted = 0
	    and ba.batch_status = 'Open'
		join CapsPay.tc_timecard_gross tcg
		on tch.timecard_header_id = tcg.timecard_header_id
		and tcg.is_deleted = 0
		JOIN capspay.tc_timecard_type from_tt
		on tch.Timecard_Type_Id = from_tt.Timecard_Type_Id
		and from_tt.is_deleted = 0
		and from_tt.Timecard_Type = 'HRC'
		JOIN capspay.tc_timecard_type to_tt
		on to_tt.Timecard_Type = '1DSAG'
		and to_tt.is_deleted = 0
		left join capspay.pr_invoice inv
		on ba.invoice_id = inv.invoice_id
		and inv.is_deleted = 0
		left join capspay.pr_invoice_group ig
		on inv.invoice_group_id = ig.invoice_group_id
		and ig.is_deleted = 0
		and ISNULL(ig.Is_Sent_To_Accounting, 0) = 0
		and ISNULL(ig.Is_Finalized, 0) = 0

		update tcg
		SET tcg.[Work_Status] = itc.Work_Status,
		tcg.G_Gross = itc.Paid_Rate
		from capspay.Vi_Interface_Batch ifba
		join capspay.vi_interface_timecard itc
		on ifba.Interface_Batch_Id = itc.Interface_Batch_Id
		and ifba.is_deleted = 0
		and itc.is_deleted = 0
		and ifba.interface_batch_id = @interface_batch_id
		join capspay.tc_timecard_header tch
		on itc.timecard_header_id = tch.timecard_header_id
		and itc.is_deleted = 0
		and tch.is_deleted = 0
		and ISNULL(itc.Timecard_Header_Id, 0) != 0
		and ISNULL(tch.batch_id, 0) != 0
		join CapsPay.tc_timecard_gross tcg
		on tch.timecard_header_id = tcg.timecard_header_id
		and tcg.is_deleted = 0
		join capspay.pa_batch ba
		on tch.batch_id = ba.batch_id
		and ba.is_deleted = 0
		and ba.batch_status = 'Open'
		left join capspay.pr_invoice inv
		on ba.invoice_id = inv.invoice_id
		and inv.is_deleted = 0
		left join capspay.pr_invoice_group ig
		on inv.invoice_group_id = ig.invoice_group_id
		and ig.is_deleted = 0
		and ISNULL(ig.Is_Sent_To_Accounting, 0) = 0
		and ISNULL(ig.Is_Finalized, 0) = 0


		update capspay.tc_timecard_day 
		SET tc_timecard_day.[G_Time_M1_Out] = itc.[Meal1_Out],
		tc_timecard_day.[G_Time_M1_In] = itc.[Meal1_In] ,
		tc_timecard_day.[G_Time_M2_Out] = itc.[Meal2_Out],
		tc_timecard_day.[G_Time_M2_In] = itc.[Meal2_In] ,
		tc_timecard_day.[G_Time_Out] = itc.[Time_Out],
		tc_timecard_day.[G_Time_In] = itc.[Time_In],
		tc_timecard_day.[G_Guarantee_Hours] = itc.Guarantee_Hours,
		tc_timecard_day.[G_Bump] = CASE WHEN ISNULL(itc.bump, 0) = 0 THEN NULL ELSE itc.bump END
		from capspay.Vi_Interface_Batch ifba
		join capspay.vi_interface_timecard itc
		on ifba.Interface_Batch_Id = itc.Interface_Batch_Id
		and ifba.is_deleted = 0
		and itc.is_deleted = 0
		and ifba.interface_batch_id = @interface_batch_id
		join capspay.tc_timecard_header tch
		on itc.timecard_header_id = tch.timecard_header_id
		and itc.is_deleted = 0
		and tch.is_deleted = 0
		and ISNULL(itc.Timecard_Header_Id, 0) != 0
		and ISNULL(tch.batch_id, 0) != 0
		join CapsPay.tc_timecard_gross tcg
		on tch.timecard_header_id = tcg.timecard_header_id
		and tcg.is_deleted = 0
		join capspay.tc_timecard_day tcd
		on tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
		and tcd.is_deleted = 0
		and ISNULL(tcd.Timecard_Day_Id, 0) != 0
		join capspay.pa_batch ba
		on tch.batch_id = ba.batch_id
		and ba.is_deleted = 0
		and ba.batch_status = 'Open'
		left join capspay.pr_invoice inv
		on ba.invoice_id = inv.invoice_id
		and inv.is_deleted = 0
		left join capspay.pr_invoice_group ig
		on inv.invoice_group_id = ig.invoice_group_id
		and ig.is_deleted = 0
		and ISNULL(ig.Is_Sent_To_Accounting, 0) = 0
		and ISNULL(ig.Is_Finalized, 0) = 0;
END
