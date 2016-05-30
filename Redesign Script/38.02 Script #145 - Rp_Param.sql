UPDATE Capspay.Rp_Param
SET    source_sql = 'SELECT DISTINCT loc_state  AS sourceDisplayValue, loc_state  AS sourceReportValue FROM CapsPay.su_location ORDER BY loc_state'
WHERE  param_id IN (20, 26, 28, 43, 78)

UPDATE Capspay.Rp_Param
SET    source_sql = N'SELECT Batch_id AS sourceReportValue, CONCAT(CAST(Batch_id AS CHAR), '' - '', Pay_Date, '' - '', Batch_Status) AS sourceDisplayValue FROM CapsPay.pa_batch ORDER BY pay_date DESC'
WHERE  param_id = 6

UPDATE Capspay.Rp_Param
SET    source_sql = 'SELECT DISTINCT CAST(YEAR(pay_date) AS CHAR) AS sourceDisplayValue, 
		CAST(YEAR(pay_date) AS CHAR) AS sourceReportValue 
		FROM CapsPay.pr_invoice_group WHERE Is_Deleted = 0 AND is_sent_to_accounting = 1 ORDER BY sourceDisplayValue DESC'
WHERE  param_id = 23

UPDATE Capspay.Rp_Param
SET    source_sql =
'SELECT * FROM (SELECT ''All'' AS sourceDisplayValue, ''All'' AS sourceReportValue UNION ALL SELECT employee_type  AS sourceDisplayValue, employee_type AS sourceReportValue FROM CapsPay.aa_employee_type WHERE IS_Deleted = 0) AS a ORDER BY CASE sourceDisplayValue WHEN ''All'' THEN 1 WHEN ''W2'' THEN 2 WHEN ''CORP'' THEN 3 ELSE 4 END, sourceDisplayValue'
WHERE  param_id = 83

UPDATE Capspay.Rp_Param
SET    source_sql = 'SELECT DISTINCT pay_year_month AS sourceDisplayValue, CAST(pay_year_month AS char) AS sourceReportValue FROM CapsPay.ps_pay_sheet ORDER BY pay_year_month DESC'
WHERE  param_id = 84

UPDATE Capspay.Rp_Param
SET    source_sql = 'SELECT DISTINCT printer_name AS sourceDisplayValue, printer_name AS sourceReportValue FROM CapsPay.sys_printer ORDER BY printer_name'
WHERE  param_id = 88