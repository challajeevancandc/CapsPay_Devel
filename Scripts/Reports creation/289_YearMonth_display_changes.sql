UPDATE  CapsPay.Rp_Param
SET     Source_Sql = 'SELECT DISTINCT
        IIF(LEN(pay_year_month) < 2, CONCAT(pay_year, '' - 0'', pay_year_month), CONCAT(SUBSTRING(CONVERT(VARCHAR(20), pay_year_month),
                                                              1, 4),
                                                              CASE
                                                              WHEN LEN(pay_year_month) >= 5
                                                              THEN CONCAT('' - '',
                                                              SUBSTRING(CONVERT(VARCHAR(20), pay_year_month),
                                                              5, 4))
                                                              ELSE '' ''
                                                              END)) AS sourceDisplayValue,
        CAST(pay_year_month AS CHAR) AS sourceReportValue,
        pay_year_month
FROM    CapsPay.Ps_Pay_Sheet
WHERE   is_deleted = 0
ORDER BY pay_year_month DESC; 
'
WHERE   Param_Id = 84;