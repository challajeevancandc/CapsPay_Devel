UPDATE par SET par.Source_Sql=REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(par.Source_Sql,', 1 AS sortOrder',''),', 2 AS sortOrder',''),', 3 AS sortOrder',''),', 4 AS sortOrder',''),'ORDER BY sortOrder','ORDER BY 2')
FROM CapsPay.Rp_Report_Param par
WHERE Source_Sql LIKE '%Sent To Accounting%'
AND Source_Sql LIKE '%sortorder%'



UPDATE par SET par.Source_Sql=N'SELECT CONCAT(CAST(Batch_id AS CHAR), '' - '', Pay_Date, '' - '', Batch_Status) AS sourceDisplayValue, Batch_id AS sourceReportValue  FROM CapsPay.pa_batch ORDER BY pay_date DESC'
FROM CapsPay.Rp_Param par
WHERE par.Param_Name='pBatch'



