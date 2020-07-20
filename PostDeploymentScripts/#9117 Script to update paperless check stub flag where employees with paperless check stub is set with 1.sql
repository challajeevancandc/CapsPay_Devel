UPDATE emp_pay
SET    emp_pay.Is_Paperless_Check_Stub = 1
FROM   CapsPay.Eo_Eor_Employee_Payment emp_pay
       JOIN CapsPay.Eo_Eor_Employee_Payment pay ON pay.Eor_Employee_Id = emp_pay.Eor_Employee_Id
                                                   AND pay.Is_Deleted = 0
WHERE  pay.Is_Paperless_Check_Stub = 1
       AND emp_pay.Is_Paperless_Check_Stub = 0
       AND emp_pay.Is_Deleted = 0;