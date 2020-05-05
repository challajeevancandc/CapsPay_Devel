UPDATE tch SET tch.Eor_Employee_Id=ps.Eor_Employee_Id
FROM CapsPay.Tc_Timecard_Header tch
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted=0
WHERE tch.Is_Deleted=0 AND tch.Eor_Employee_Id IS NULL