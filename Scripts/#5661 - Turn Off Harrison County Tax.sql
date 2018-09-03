UPDATE pt SET pt.Is_Exclude_Eor=1, pt.Is_Exclude_Billing=1,pt.Updated_On=GETDATE(),pt.Updated_By=10347
FROM CapsPay.Pr_Tax_Type pt
WHERE Description='Harrison County Tax'