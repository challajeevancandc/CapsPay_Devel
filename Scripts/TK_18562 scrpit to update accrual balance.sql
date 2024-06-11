UPDATE
    vacemp
SET
    vacemp.Vacation_Accrued = 225.54 + Paysheet_Accrued
FROM
    CapsPay.Vacation_Accrual_Employee vacemp
WHERE
    Eor_Employee_Id = 1959526;


UPDATE
    vacemp
SET
    vacemp.Vacation_Accrued = 182.76896
FROM
    CapsPay.Vacation_Accrual_Employee vacemp
WHERE
    Eor_Employee_Id = 1959520;


UPDATE
    vacemp
SET
    vacemp.Vacation_Accrued = 33.492689375,
    vacemp.Paysheet_Hours = 2.932689375
FROM
    CapsPay.Vacation_Accrual_Employee vacemp
WHERE
    Eor_Employee_Id = 1959530;

