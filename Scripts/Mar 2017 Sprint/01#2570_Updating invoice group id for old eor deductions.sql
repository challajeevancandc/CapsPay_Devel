UPDATE empded
SET empded.Invoice_Group_Id=ps.Invoice_Group_Id
FROM   Capspay.Eo_Eor_Employee_Deduction empded
JOIN CapsPay.Tc_Timecard_Deduction tcded ON tcded.Eor_Employee_Deduction_Id = empded.Eor_Employee_Deduction_Id AND tcded.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcded.Timecard_Header_Id AND tch.Is_Deleted=0
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted=0
WHERE empded.Invoice_Group_Id IS NULL AND empded.Is_Deleted=0