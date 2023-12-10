DROP TABLE IF EXISTS #duplicateCorps
SELECT empm.SSN,empm.First_Name,empm.Last_Name,loc.Fed_Id,loc.Corp_Name,emp.Eor_Employee_Id,COUNT(locstate.Eor_Loan_Out_Corp_State_Id) AS c
INTO #duplicateCorps
FROM CapsPay.Eo_Eor_Employee_Master empm
JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id AND emp.Is_Deleted=0
JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc ON loc.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id AND loc.Is_Deleted=0
AND loc.Eor_Id = emp.Eor_Id
JOIN CapsPay.Eo_Eor_Loan_Out_Corp_State locstate ON locstate.Eor_Loan_Out_Corp_Id = loc.Eor_Loan_Out_Corp_Id AND locstate.Is_Deleted=0
WHERE empm.Is_Deleted=0
GROUP BY empm.SSN,empm.First_Name,empm.Last_Name,loc.Fed_Id,loc.Corp_Name,emp.Eor_Employee_Id,locstate.State
HAVING COUNT(locstate.Eor_Loan_Out_Corp_State_Id)>1

SELECT DISTINCT RIGHT(dupc.SSN,4) AS last4SSN,dupc.First_Name,dupc.Last_Name,dupc.Eor_Employee_Id,emp.Eor_Id,dupc.Fed_Id,dupc.Corp_Name,locstate.Eor_Loan_Out_Corp_State_Id,locstate.State,locstate.State_Registration_Id
FROM #duplicateCorps dupc
JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = dupc.Eor_Employee_Id AND emp.Is_Deleted=0
JOIN CapsPay.Eo_Eor_Loan_Out_Corp_State loc ON loc.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id AND loc.Is_Deleted=0
JOIN CapsPay.Eo_Eor_Loan_Out_Corp_State locstate ON locstate.Eor_Loan_Out_Corp_Id = loc.Eor_Loan_Out_Corp_Id AND locstate.Is_Deleted=0