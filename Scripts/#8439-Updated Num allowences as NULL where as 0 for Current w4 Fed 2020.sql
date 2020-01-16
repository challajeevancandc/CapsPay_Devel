UPDATE fed
SET    fed.Num_Allowances = NULL
FROM   CapsPay.Eo_Eor_Employee_W4_Fed fed
WHERE  fed.Is_Deleted = 0
       AND fed.Is_Current_W4_Federal = 1
       AND fed.Num_Allowances = 0 
