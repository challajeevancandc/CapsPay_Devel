  UPDATE ps
   SET ps.ssn='534864996'
   FROM capspay.ps_pay_sheet ps
WHERE ps.Pay_Sheet_Id=10223001
AND ps.Is_Deleted=0