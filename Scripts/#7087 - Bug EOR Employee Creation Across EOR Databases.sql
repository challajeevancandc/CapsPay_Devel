UPDATE ps SET ps.Eor_Employee_Id=1743922,ps.Eor_Employee_Address_Res_Id=2610148,ps.Eor_Employee_Address_Mail_Id=2610148,
ps.State_W4_Effective_Date=NULL,ps.Eor_Employee_W4_Fed_Id=2235459
FROM CapsPay.Ps_Pay_Sheet ps
WHERE ps.Pay_Sheet_Id=5326755

UPDATE tch SET tch.Eor_Employee_Id=1743922
FROM CapsPay.Tc_Timecard_Header tch
JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted=0
WHERE tch.Pay_Sheet_Id=5326755

UPDATE CapsPay.Em_Employee SET Eor_Employee_Id=1743922
WHERE Employee_Id=1484138

UPDATE CapsPay.Pr_Invoice_Sheet SET Eor_Employee_Id=1743922
WHERE Invoice_Sheet_Id=5368357