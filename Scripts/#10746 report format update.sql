UPDATE CapsPay.Rp_Report
SET    Report_Formats = 'XLSX,abc',
	   Updated_On = GETDATE(),
	   Updated_By = 10347
WHERE  Report_Code IN ('TJ_COST_CODE_EXPORT_TELEMAX2','TJ_COST_CODE_EXPORT_TELEMAX3','TJ_COST_CODE_EXPORT_TELEMAX4') 

UPDATE CapsPay.Rp_Report
SET    Report_Formats = 'XLSX,abd',
	   Updated_On = GETDATE(),
	   Updated_By = 10347
WHERE  Report_Code IN ('TJ_COST_CODE_EXPORT_BEYOND') 
