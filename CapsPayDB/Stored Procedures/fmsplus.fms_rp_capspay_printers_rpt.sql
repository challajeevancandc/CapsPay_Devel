SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create Procedure [fmsplus].[fms_rp_capspay_printers_rpt]
As
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
select
	Printer_Id
	,printer_name
	,case when Is_Report_Printer = 1 then 'Yes' else 'No' end as report_printer
	,case when Is_Check_Printer = 1 then 'Yes' else 'No' end as check_printer
	,updated_on
from
	capspay.sys_printer
where
	Is_Deleted = 0
End
