



--SELECT RIGHT(empm.SSN,4) AS last4ssn,empm.Last_Name,empm.First_Name,emp.Eor_Employee_Id,emp.Check_Memo
--FROM CapsPay.Eo_Eor_Employee_Master empm
--JOIN CapsPay.Eo_Eor_Employee emp
--ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id
--AND emp.Is_Deleted=0
--WHERE empm.Is_Deleted=0 AND emp.Check_Memo LIKE '%cba return to%'

UPDATE emp
SET emp.Check_Memo = ''
FROM CapsPay.Eo_Eor_Employee_Master empm
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id
           AND emp.Is_Deleted = 0
WHERE empm.Is_Deleted = 0
      AND emp.Check_Memo LIKE '%cba return to%';