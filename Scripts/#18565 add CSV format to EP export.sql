DECLARE @Report_Id BigInt;
--
-- TICKET #18565 add CSV format for EP export
--
--select * from CapsPay.rp_report where Sproc like '%_EP%'
select * from CapsPay.rp_report where Report_Formats like '%XLS%'

IF EXISTS(SELECT 1 FROM CapsPay.rp_report WHERE report_code = 'TJ_COST_CODE_EXPORT_EP' AND Is_Deleted = 0)
BEGIN
	update CapsPay.rp_report set Report_Formats = 'DND,CSV'
	where Report_Id = 976
END;
