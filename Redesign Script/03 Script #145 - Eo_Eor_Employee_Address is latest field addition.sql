ALTER TABLE dbo.Eo_Eor_Employee_Address ADD Is_Latest BIT DEFAULT 1
GO
SELECT ideor_employee, MAX(effective_date) AS effective_date
INTO #tmp
FROM dbo.Eo_Eor_Employee_Address
WHERE Deleted=0
GROUP BY ideor_employee
GO
UPDATE dbo.Eo_Eor_Employee_Address
SET is_latest =1
FROM dbo.Eo_Eor_Employee_Address addr JOIN #tmp t ON t.ideor_employee = addr.ideor_employee AND t.effective_date = addr.Effective_Date
GO
--Permanent Address Latest
SELECT ideor_employee, MAX(effective_date) AS effective_date
INTO #tmp_permanent
FROM dbo.Eo_Eor_Employee_Address
WHERE Deleted=0 AND address_type='P'
GROUP BY ideor_employee
GO
UPDATE dbo.Eo_Eor_Employee_Address
SET is_latest =1
FROM dbo.Eo_Eor_Employee_Address addr JOIN #tmp_permanent t ON t.ideor_employee = addr.ideor_employee AND t.effective_date = addr.Effective_Date AND addr.address_type='P'
GO
UPDATE dbo.Eo_Eor_Employee_Address
SET is_latest =0
WHERE is_latest IS NULL
GO