UPDATE CapsPay.Pr_Deduction_Class 
SET	   Symmetry_Tax_Id=0 
WHERE  Deduction_Class_Id =5 
	   AND Description='Roth 401K';