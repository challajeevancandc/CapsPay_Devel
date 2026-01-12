UPDATE pt SET pt.Is_State=1,pt.Is_Local=0,pt.Updated_On=GETDATE(),pt.Updated_By=10347
FROM CapsPay.Pr_Tax_Type pt
WHERE Tax_Type LIKE '%FLI%'
AND Is_Deleted=0 AND Is_Employer=0
AND Is_Local=1