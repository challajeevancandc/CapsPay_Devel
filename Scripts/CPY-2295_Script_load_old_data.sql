INSERT INTO CapsPay.Vacation_Accrual_Process_Data
    (
        Vacation_Accrual_Employee_Id,
        Pay_Sheet_Id,
        Pay_Sheet_Hours,
        Pay_Sheet_Accrued,
        Pay_Sheet_Taken,
        Calc_Rate,
        Band,
        Cap_Hours,
        Flat_Units,
        Pay_Period,
        Is_Eligible,
        Is_Deleted,
        Created_By,
        Created_On,
        Updated_By,
        Updated_On
    )
            SELECT
                    vac.Vacation_Accrual_Employee_Id,
                    vac.Last_Paysheet_Id,
                    ps.Pay_Sheet_Hours,
                    vac.Vacation_Accrued,
                    vac.Vacation_Taken,
                    NULL,
                    NULL,
                    NULL,
                    vac.Flat_Units,
                    NULL,
                    vac.Is_Eligible,
                    0,
                    53042,
                    GETDATE(),
                    53042,
                    GETDATE()
            FROM
                    CapsPay.Vacation_Accrual_Employee vac
                JOIN
                    CapsPay.Ps_Pay_Sheet              ps
                        ON ps.Eor_Employee_Id = vac.Eor_Employee_Id
                           AND ps.Pay_Sheet_Id = vac.Last_Paysheet_Id
            WHERE
                    vac.Is_Deleted = 0
                    AND ps.Is_Deleted = 0
                    AND NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        CapsPay.Vacation_Accrual_Process_Data vpd
                    WHERE
                        vpd.Vacation_Accrual_Employee_Id = vac.Vacation_Accrual_Employee_Id
                        AND vpd.Pay_Sheet_Id = vac.Last_Paysheet_Id
                        AND vpd.Is_Deleted = 0
                );


UPDATE
        ps
SET
        ps.Vacation_Accrued = vac.Vacation_Accrued,
        ps.Vacation_Taken = vac.Vacation_Taken,
        ps.Vacation_Qualified_Hours = vac.Worked_Hours,
        ps.Updated_On = GETDATE(),
        ps.Updated_By = 53042
FROM
        CapsPay.Vacation_Accrual_Employee vac
    JOIN
        CapsPay.Ps_Pay_Sheet              ps
            ON ps.Eor_Employee_Id = vac.Eor_Employee_Id
               AND ps.Pay_Sheet_Id = vac.Last_Paysheet_Id
WHERE
        vac.Is_Deleted = 0
        AND ps.Is_Deleted = 0;

















