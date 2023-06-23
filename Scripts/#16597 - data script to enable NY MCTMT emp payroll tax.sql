UPDATE CapsPay.Pr_Tax_Type
SET Symmetry_Id=-1,Is_Exclude_Billing=1,Is_Exclude_Eor=1
WHERE Tax_Type_Id=5068


/*
--this is to re-enable - do not execute
UPDATE CapsPay.Pr_Tax_Type
SET Symmetry_Id=638,Is_Exclude_Billing=0,Is_Exclude_Eor=0
WHERE Tax_Type_Id=5068
*/