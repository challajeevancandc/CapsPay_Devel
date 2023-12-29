UPDATE psp
SET psp.Work_State = sr.State,
    psp.City = ISNULL(sr.City, '')
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data psp
    JOIN CapsPay.Sick_Time_Accrual_Rule sr
        ON sr.Rule_Id = psp.rule_id
           AND sr.Is_Deleted = 0
WHERE psp.is_deleted = 0
      AND psp.Work_State IS NULL;


UPDATE psp
SET psp.Work_State = sr.State,
    psp.City = ISNULL(sr.City, '')
FROM CapsPay.Sick_Time_Accrual_Processed_Data psp
    JOIN CapsPay.Sick_Time_Accrual_Rule sr
        ON sr.Rule_Id = psp.rule_id
           AND sr.Is_Deleted = 0
WHERE psp.is_deleted = 0
      AND psp.Work_State IS NULL;

