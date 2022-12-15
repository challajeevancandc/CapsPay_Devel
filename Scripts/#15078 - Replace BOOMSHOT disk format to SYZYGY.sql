UPDATE rpt SET rpt.Report_Name='Cost Code Export (SYZYGY)',rpt.Report_Code='TJ_COST_CODE_EXPORT_SYZYGY',
rpt.Sproc='rp_cost_code_export_SYZYGY'
FROM CapsPay.Rp_Report rpt
WHERE Report_Name='Cost Code Export (BOOMSHOT)'