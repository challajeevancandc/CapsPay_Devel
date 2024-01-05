UPDATE cl
SET cl.Is_Use_Nondiscretionary_Paycodes = 0
FROM CapsPay.Cl_Client cl
WHERE cl.Is_Deleted = 0
      AND cl.Is_Use_Nondiscretionary_Paycodes IS NULL;
