UPDATE
    CapsPay.Cl_Project
SET
    Is_Tax_Incentive_Project = 0
WHERE
    Is_Deleted = 0
    AND Is_Tax_Incentive_Project IS NULL;