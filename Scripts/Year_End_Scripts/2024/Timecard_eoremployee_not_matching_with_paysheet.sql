SELECT DISTINCT
       ps.Ssn,
       ps.First_Name,
       ps.Last_Name,
       ps.Check_Number
FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
WHERE ISNULL(ps.Eor_Employee_Id, 0) != ISNULL(tch.Eor_Employee_Id, 0)
      AND YEAR(ps.Pay_Date) = 2024;