UPDATE csr
SET csr.Is_Deleted = 1
FROM CapsPay.Client_Sick_Time_Accrual_Rule csr
WHERE csr.Is_Deleted = 0 AND csr.Client_Id=16133
      AND csr.Sick_Time_Rule_Id != 47;



