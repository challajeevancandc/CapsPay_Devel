
UPDATE CapsPay.Pr_Tax_Type 
SET Is_Exclude_Billing=0,
Is_Exclude_Eor=0,
Updated_On=GETDATE(),
Updated_By=10347,
Mastertax_Code= CASE WHEN Tax_Type_Id=5356 THEN 'WYCSDOH' ELSE 'WYOHCWT' END
WHERE Tax_Type_Id IN (5356,5906)
