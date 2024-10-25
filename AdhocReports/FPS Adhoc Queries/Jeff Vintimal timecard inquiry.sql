DROP TABLE IF EXISTS #tmp
SELECT pinp.Payroll_Input,pinp.Payroll_Input_Type,pinp.Payroll_Input_Source,pinp.Created_On,pinp.Created_by,pinp.Exception
INTO #tmp
FROM CapsPay.Payroll_Input pinp WITH (NOLOCK)
WHERE (pinp.Payroll_Input LIKE '%1709092%' OR pinp.Payroll_Input LIKE '%1703962%')
AND pinp.Payroll_Input_Source='CapsPayOne'


-----------------------------------------------------------------------------------------------
SELECT t.*,RIGHT(SSN,4) AS last4SSN,lastName,firstName,eorEmployeeId,timecardHeaderId,batchId
FROM #tmp t
CROSS APPLY OPENJSON(t.Payroll_Input)
WITH (tcPayrollInput NVARCHAR(MAX) '$.tcPayrollInput' AS JSON,
batchId BIGINT '$.batchId')
CROSS APPLY OPENJSON(tcPayrollInput)
WITH (timecards NVARCHAR(MAX) '$.timecards' AS JSON)
CROSS APPLY OPENJSON(timecards)
WITH (employee NVARCHAR(MAX) '$.employee' AS JSON,
timecardHeaderId BIGINT '$.timecardHeaderId')
CROSS APPLY OPENJSON(employee)
WITH (SSN VARCHAR(20) '$.ssn',
				lastName VARCHAR(100) '$.lastName',
				firstName VARCHAR(100) '$.firstName',
				eorEmployeeId INT '$.eorEmployeeId')
WHERE  t.Payroll_Input_Type IN ('SaveTimecard','updateTimecard')
AND (lastName LIKE '%jeff%' OR firstName LIKE '%jeff%' OR eorEmployeeId=1979873)
ORDER BY t.Created_On

-------------------------------------------------------------------------------------------
SELECT t.*,RIGHT(SSN,4) AS last4SSN,lastName,firstName,eorEmployeeId,timecardHeaderId,timeCardTrackingId,batchId
FROM #tmp t
CROSS APPLY OPENJSON(t.Payroll_Input)
WITH (
SSN VARCHAR(20) '$.ssn',
				lastName VARCHAR(100) '$.lastName',
				firstName VARCHAR(100) '$.firstName',
				eorEmployeeId INT '$.eorEmployeeId',
				timecardHeaderId BIGINT '$.timecardHeaderId',
				timeCardTrackingId VARCHAR(100) '$.timeCardTrackingId',
				batchId BIGINT '$.batchId'
)
WHERE  (lastName LIKE '%jeff%' OR firstName LIKE '%jeff%' OR eorEmployeeId=1979873)
ORDER BY t.Created_On

----------------------------------------------------------------------------------------------
--11162277
SELECT t.*,REPLACE(REPLACE(timecardHeaderIds,'[',''),']','') AS timecardHeaderId,sourceBatchId,targetBatchId
FROM #tmp t
CROSS APPLY OPENJSON(t.Payroll_Input)
WITH (timecardHeaderIds NVARCHAR(MAX) '$.timecardHeaderIds' AS JSON,
sourceBatchId BIGINT '$.sourceBatchId',
targetBatchId BIGINT '$.targetBatchId')
WHERE  t.Payroll_Input_Type='MoveTimecard'
ORDER BY t.Created_On

SELECT 'timecards not moved from unclaimed batch' description,tch.Timecard_Header_Id,tch.Eor_Employee_Id
FROM CapsPay.Tc_Timecard_Header tch
WHERE tch.Is_Deleted=0
AND tch.Timecard_Header_Id NOT IN (SELECT CONVERT(BIGINT,REPLACE(REPLACE(timecardHeaderIds,'[',''),']',''))
FROM #tmp t
CROSS APPLY OPENJSON(t.Payroll_Input)
WITH (timecardHeaderIds NVARCHAR(MAX) '$.timecardHeaderIds' AS JSON,
sourceBatchId BIGINT '$.sourceBatchId',
targetBatchId BIGINT '$.targetBatchId')

WHERE  t.Payroll_Input_Type='MoveTimecard')
AND tch.Batch_Id=1703962