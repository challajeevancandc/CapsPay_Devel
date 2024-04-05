SELECT DISTINCT
       cl.Client_Id,
       cl.Client_Name,
	   emp.Eor_Id,
       sptest.Eor_Employee_Id,
       RIGHT(empm.SSN, 4) AS last4ssn,
       empm.SSN,
       empm.Last_Name,
       empm.First_Name
FROM CapsPay.Sick_Time_Accrual_Processed_Data sptest
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = sptest.Eor_Employee_Id
           AND emp.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
           AND empm.Is_Deleted = 0
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = sptest.Client_Id
           AND cl.Is_Deleted = 0
WHERE sptest.rule_id = 5
      AND sptest.is_deleted = 0
      AND EXISTS
(
    SELECT 1
    FROM CapsPay.Sick_Time_Accrual_Processed_History_Data sph
        JOIN CapsPay.Sick_Time_Accrual_Processed_History_Data sp
            ON sph.Client_Id = sph.Client_Id
               AND sp.Eor_Employee_Id = sph.Eor_Employee_Id
               AND sph.rule_id = sp.rule_id
    WHERE (sp.Processeed_History_Id) < sph.Processeed_History_Id
          AND sp.Last_Paid_Date < sph.Last_Paid_Date
          AND (sph.Total_Sick_Time_Availble - sp.Total_Sick_Time_Availble) < 0
          AND sph.Eor_Employee_Id = sptest.Eor_Employee_Id
          AND sph.Client_Id = sptest.Client_Id
          AND sph.rule_id = sptest.rule_id
    --AND sp.Last_Run_Date<'2024-04-05'
    GROUP BY sph.Processeed_History_Id
)
      AND sptest.Last_Paid_Date >= '01-01-2024'
      AND cl.Client_Sick_Time_Pool_Id IS NULL;


