UPDATE par SET par.Source_Sql=REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(par.Source_Sql,', 1 AS sortOrder',''),', 2 AS sortOrder',''),', 3 AS sortOrder',''),', 4 AS sortOrder',''),'ORDER BY sortOrder','ORDER BY 2')
FROM CapsPay.Rp_Report_Param par
WHERE Source_Sql LIKE '%Sent To Accounting%'
AND Source_Sql LIKE '%sortorder%'

-------------------------------------------------------------------------------------------------------------------

UPDATE par SET par.Source_Sql=N'SELECT CONCAT(CAST(Batch_id AS CHAR), '' - '', Pay_Date, '' - '', Batch_Status) AS sourceDisplayValue, Batch_id AS sourceReportValue  FROM CapsPay.pa_batch ORDER BY pay_date DESC'
FROM CapsPay.Rp_Param par
WHERE par.Param_Name='pBatch'


-------------------------------------------------------------------------------------------------------------------
UPDATE ps SET ps.Pay_Year_Month=CONCAT(CONVERT(VARCHAR(4),YEAR(Pay_Date)),CONVERT(varchar(2),FORMAT(MONTH(pay_date),'00')))
FROM CapsPay.Ps_Pay_Sheet ps
WHERE Pay_Year_Month=2025
-------------------------------------------------------------------------------------------------------------------
UPDATE par SET par.Source_Sql='SELECT DISTINCT
        IIF(LEN(pay_year_month) < 2, CONCAT(pay_year, '' - 0'', pay_year_month), CONCAT(SUBSTRING(CONVERT(VARCHAR(20), pay_year_month),
                                                              1, 4),
                                                              CASE
                                                              WHEN LEN(pay_year_month) >= 5
                                                              THEN CONCAT('' - '',
                                                              SUBSTRING(CONVERT(VARCHAR(20), pay_year_month),
                                                              5, 4))
                                                              ELSE '' ''
                                                              END)) AS sourceDisplayValue,
        CAST(pay_year_month AS CHAR) AS sourceReportValue
FROM    CapsPay.Ps_Pay_Sheet
WHERE   is_deleted = 0
ORDER BY 2 DESC;'
FROM CapsPay.Rp_Param par
WHERE par.Param_Id='pYearMonth'
-------------------------------------------------------------------------------------------------------------------


UPDATE CapsPay.Rp_Param SET Source_Table='Ax_Sales_Person' WHERE Param_Name='pSalesperson'

-------------------------------------------------------------------------------------------------------------------

