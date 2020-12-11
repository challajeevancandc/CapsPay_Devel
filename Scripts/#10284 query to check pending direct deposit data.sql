DECLARE @Hour INT = DATEPART(HOUR,GETDATE());
DECLARE @Minutes INT = DATEPART(MINUTE,GETDATE());
DECLARE @PendingDDs TABLE(Check_Number BIGINT,Pay_Date DATE);
DECLARE @subject VARCHAR(100) = concat('Pending DD Info ', CONVERT(varchar(50), getdate()));
IF (@Hour IN (10,16,18,19,20) AND @Minutes >= 30)
BEGIN
INSERT INTO @PendingDDs
        ( Check_Number, Pay_Date )
		
SELECT pp.Check_Number,
       ig.Pay_Date
FROM CapsPay.Pr_Invoice_Group ig
    INNER JOIN CapsPay.Ps_Pay_Sheet ps
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ps.Is_Deleted = 0
    INNER JOIN CapsPay.Ps_Payment pp
        ON pp.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND pp.Is_Deleted = 0
    LEFT JOIN CapsPay.Ps_Payment ppv
        ON ppv.Ps_Payment_Void_From_Id = pp.Ps_Payment_Id
           AND ppv.Is_Deleted = 0
    LEFT JOIN CapsPay.Ps_Pay_Sheet psv
        ON psv.Pay_Sheet_Id = ppv.Pay_Sheet_Id
           AND psv.Is_Deleted = 0
           AND psv.Pay_Date = ps.Pay_Date
    LEFT JOIN CapsPay.Pr_Invoice_Group igv
        ON psv.Invoice_Group_Id = igv.Invoice_Group_Id
           AND igv.Is_Deleted = 0
           AND igv.Is_Sent_To_Accounting = 1
WHERE ig.Is_Sent_To_Accounting = 1
      AND ig.Is_Deleted = 0
      AND igv.Invoice_Group_Id IS NULL
      AND ISNULL(pp.Amount, 0) != 0
      AND pp.Is_Sent_To_Bank = 0
      AND pp.Cleared_Datetime IS NULL
      AND pp.Check_Number IS NOT NULL
      AND pp.Payment_Type = 'D'
      AND ps.Pay_Date >= CONVERT(DATE, GETDATE() - 14)
GROUP BY pp.Check_Number,
         ig.Pay_Date
HAVING SUM(pp.Amount) > 0;

IF EXISTS( SELECT 1 FROM @PendingDDs)
BEGIN

EXEC msdb.dbo.sp_send_dbmail 
@profile_name = 'DBMail',
@recipients = 'sasealu@capspayroll.com,ktonduru@capspayroll.com',
@subject = @subject,
@body = '',
@body_format = 'HTML' ;

END;
END;
