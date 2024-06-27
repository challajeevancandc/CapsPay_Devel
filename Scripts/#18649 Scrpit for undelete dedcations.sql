


UPDATE a
SET a.Is_Deleted = 0,
    a.Updated_On = GETDATE(),
    a.Updated_By = 50498
FROM CapsPay.Eo_Eor_Employee_Deduction a
WHERE a.Eor_Employee_Deduction_Id IN ( 14060, 14061, 14062, 14063, 14064, 14065, 14066, 14067, 14068, 14069, 14070,
                                       14071, 17511, 17512, 17513, 17514, 17515, 19138, 19139, 38632
                                     )
  AND a.Is_Deleted = 1


UPDATE a
SET a.Is_Deleted = 0,
    a.Updated_On = GETDATE(),
    a.Updated_By = 50498
--SELECT *
FROM CapsPay.Eo_Eor_Employee_Deduction a
WHERE a.Eor_Employee_Deduction_Id IN ( 7901, 8099, 8297, 8495, 8693, 8891, 9089, 9287, 9485, 9683, 14759, 14761, 16044,
                                       16868, 16869, 16870, 16871, 26426, 26427, 28823, 31584, 38383, 72471, 87326,
                                       92421
                                     )
      AND a.Is_Deleted = 1


UPDATE a
SET a.Is_Deleted = 0,
    a.Updated_On = GETDATE(),
    a.Updated_By = 50498
--SELECT *
FROM CapsPay.Eo_Eor_Employee_Deduction a
WHERE a.Eor_Employee_Deduction_Id IN ( 32936, 32976, 33016, 33056, 33096, 33136, 33176, 33216, 33256, 33296, 33336,
                                       33376, 33416, 33456, 33496, 33536, 33576, 33616, 33656, 33696, 33736, 38443
                                     )
      AND a.Is_Deleted = 1


	  UPDATE a
SET a.Is_Deleted = 0,
    a.Updated_On = GETDATE(),
    a.Updated_By = 50498
--SELECT * 
FROM CapsPay.Eo_Eor_Employee_Deduction a
WHERE Eor_Employee_Deduction_Id = 83255
AND a.Is_Deleted = 1