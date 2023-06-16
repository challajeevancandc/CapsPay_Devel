UPDATE CapsPay.Pr_Tax_Type
SET Is_Employer = 1,
    Updated_By = 10347,
    Updated_On = GETDATE()
WHERE Tax_Type = '42-000-1213652-ER_POP-011'
      AND Is_Deleted = 0;