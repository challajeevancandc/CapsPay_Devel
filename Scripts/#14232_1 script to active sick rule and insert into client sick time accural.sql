UPDATE sr
SET sr.Is_Active = 1
FROM CapsPay.Sick_Time_Accrual_Rule sr
WHERE sr.Is_Deleted = 0
      AND sr.Rule_Name = 'GENERAL SICK TIME'
      AND sr.Is_Active != 1;
----------------------------------------------Insert into Client_Sick_Time_Accrual_Rule--------------------------------------------------------------------------------
IF NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Sick_Time_Accrual_Rule sr
        JOIN CapsPay.Client_Sick_Time_Accrual_Rule csr
            ON csr.Sick_Time_Rule_Id = sr.Rule_Id
               AND csr.Is_Deleted = 0
    WHERE sr.Rule_Name = 'GENERAL SICK TIME'
          AND sr.Is_Active = 1
)
BEGIN
    INSERT INTO CapsPay.Client_Sick_Time_Accrual_Rule
    (
        [Sick_Time_Rule_Id],
        [Client_Id],
        [Max_Accrual_Per_Year],
        [Updated_On],
        [Updated_By],
        [Update_Count],
        [Is_Deleted],
        [Effective_Date],
        [Employee_Min_Work_Hours],
        [Employee_Min_Work_Days],
        [Employee_Min_Weekly_Work_Hours],
        [Min_Employees_Count],
        [Max_Employee_Count],
        [Accrual_Min_Hours],
        [Accrual_Rate],
        [Is_Balance_Carry_Over],
        [Is_Payout],
        [Is_Carry_On_Rehire],
        [Rehired_Days],
        [Wait_Period_Days],
        [Is_Active],
        [Is_Show_On_Check_Stub],
        [Balance_Carry_Over_Cap],
        [Available_Balance_Cap],
        [Front_Load_All_Employees],
        [Is_Force_Eligibility],
        [Is_Show_Last_Pay_Period_Balance],
        [Is_Display_YTD_Sick_Time_Used]
    )
    VALUES
    (
        (
            SELECT Rule_Id
            FROM CapsPay.Sick_Time_Accrual_Rule
            WHERE Rule_Name = 'GENERAL SICK TIME'
                  AND Is_Deleted = 0
        ), 7867, 72, GETDATE(), 10347, 1, 0, '2015-01-07', 0, 30, 0, 0, 0, 30, 1.00, 1, 0, 1, 365, 90, 1, 1, 75, 48, 0,
        0, 0, 0);
END;
ELSE
BEGIN
    SELECT 'Already Exist' AS Result;
END;
