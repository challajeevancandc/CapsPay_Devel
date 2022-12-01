UPDATE
    CapsPay.Rp_Param
SET
    Source_Sql = 'SELECT a.sourceDisplayValue,a.sourceReportValue FROM (  SELECT ''Sick Time Accrual'' AS sourceDisplayValue, ''1'' AS sourceReportValue UNION SELECT 
	''West Hollywood'' AS sourceDisplayValue,''2'' AS sourceReportValue UNION SELECT ''General Sick Time'' AS sourceDisplayValue,''3'' AS sourceReportValue  
	UNION SELECT ''SF EMERGENCY LEAVE'' AS sourceDisplayValue,
''4'' AS sourceReportValue) 
	AS a ORDER BY a.sourceReportValue'
WHERE
    Param_Name     = 'pSickAccrual'
    AND Is_Deleted = 0;





