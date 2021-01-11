UPDATE CapsPay.Pr_Tax_Type
SET    Symmetry_Id = -1,
       Is_Symmetry = 0,
       Is_Exclude_Billing = 1,
       Is_Exclude_Eor = 1
WHERE  Tax_Type = '53-000-1512650-ER_POP-010';