

/*
SELECT *
FROM CapsPay.Client_Employee_Sick_Time_Accrual WHERE Client_Id=11712
AND Is_Deleted=0 AND Is_Apply_Sick_Time=1 
*/
UPDATE
    CapsPay.Client_Employee_Sick_Time_Accrual
SET
    Is_Apply_Sick_Time = 0,
    Updated_On = GETDATE(),
    Updated_By = 53042
WHERE
    Eor_Employee_Id IN (
                           1942555, 1626743
                       );
