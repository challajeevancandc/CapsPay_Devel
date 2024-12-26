SELECT DISTINCT
       ps.Ssn,
       ps.First_Name,
       ps.Last_Name,
       ps.Check_Number,
       psemptype.Employee_Type employeeTypeonPaySheet,
       emptype.Employee_Type AS employeeTypeonEor
FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
           AND emp.Is_Deleted = 0
    JOIN CapsPay.Aa_Employee_Type psemptype
        ON psemptype.Employee_Type_Id = ps.Employee_Type_Id
    JOIN CapsPay.Aa_Employee_Type emptype
        ON emptype.Employee_Type_Id = emp.Employee_Type_Id
WHERE ps.Employee_Type_Id != emp.Employee_Type_Id
      AND YEAR(ps.Pay_Date) = 2024;