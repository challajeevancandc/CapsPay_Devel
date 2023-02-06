UPDATE clemp
SET clemp.Is_Corp_Ind = 1
FROM CapsPay.Em_Employee clemp
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = clemp.Eor_Employee_Id
           AND emp.Is_Deleted = 0
WHERE emp.Employee_Type_Id = 2
      AND ISNULL(clemp.Is_Corp_Ind, 0) = 0;

--------------------------------------------------------------------------------------------
UPDATE clemp
SET clemp.Is_Corp_Ind = 0
FROM CapsPay.Em_Employee clemp
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = clemp.Eor_Employee_Id
           AND emp.Is_Deleted = 0
WHERE emp.Employee_Type_Id != 2
      AND ISNULL(clemp.Is_Corp_Ind, 0) = 1;