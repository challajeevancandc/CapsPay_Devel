ALTER TABLE dbo.Eo_Eor_Employee_W4_Fed ADD Is_Latest BIT DEFAULT 1
GO
SELECT ideor_employee, MAX(effective_date) AS effective_date
INTO #tmp
FROM dbo.Eo_Eor_Employee_W4_Fed
WHERE deleted=0
GROUP BY ideor_employee
GO
UPDATE dbo.Eo_Eor_Employee_W4_Fed
SET is_latest =1
FROM dbo.Eo_Eor_Employee_W4_Fed addr JOIN #tmp t ON t.ideor_employee = addr.ideor_employee AND t.effective_date = addr.Effective_Date
GO
UPDATE dbo.Eo_Eor_Employee_W4_Fed
SET is_latest =0
WHERE is_latest IS NULL
GO