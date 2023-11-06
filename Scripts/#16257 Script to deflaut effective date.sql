UPDATE CapsPay.Cl_Client_Fee
SET Effective_Date = '2023-01-01'
WHERE Is_Deleted = 0
      AND Effective_Date IS NULL;