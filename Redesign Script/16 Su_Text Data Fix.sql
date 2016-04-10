--Su_Text Data Fix
SELECT DISTINCT pc.idPay_Card,pc.idTimecard_header
INTO #su_text_paycard
FROM dbo.Su_Text txt JOIN dbo.pc_pay_card pc ON pc.idPay_Card=txt.Parent_Key AND txt.Parent_Table='PC' AND pc.Deleted=0
GO

UPDATE dbo.Su_Text
SET Parent_Key=pctxt.idTimecard_header,Parent_Table='TCH'
FROM #su_text_paycard pctxt JOIN dbo.Su_Text txt ON pctxt.idPay_Card=txt.Parent_Key AND txt.Parent_Table='PC'
GO