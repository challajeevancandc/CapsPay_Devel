SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
DECLARE @startDate Date=FORMAT(GETDATE() - 8, 'yyyy-MM-dd'),
@toDate Date= FORMAT(GETDATE() ,'yyyy-MM-dd')

UPDATE tch
SET    tch.Is_Sick_Time_Accrual=1
FROM   CapsPay.Tc_Timecard_Header tch
       JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                       AND ps.Is_Deleted = 0
       JOIN CapsPay.Pr_Invoice_Group invg ON invg.Invoice_Group_Id = ps.Invoice_Group_Id
                                             AND invg.Is_Deleted = 0
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
JOIN CapsPay.Cl_Project proj ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
JOIN CapsPay.Cl_Client cl ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
WHERE  ps.Pay_Date
       BETWEEN @startDate AND @toDate
       AND ps.Is_Deleted = 0
       AND invg.Is_Sent_To_Accounting = 1
       AND tch.Is_Deleted = 0
                   AND cl.Is_Sick_Time_Accrual=1
                   AND proj.Is_Sick_Time_Accrual=1
                   AND ISNULL(tch.Is_Sick_Time_Accrual,0)=0;


UPDATE tcg SET tcg.Is_Pay_Type_Sick_Time_Accrual=pt.Is_Sicktime_Accrual,
tcg.Is_Sick_Pay=pt.Is_Sick_Pay
FROM CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted=0
JOIN CapsPay.Pr_Pay_Type pt ON pt.Pay_Type_Id = tcg.Pay_Type_Id AND pt.Is_Deleted=0
WHERE ps.Pay_Date>=@startDate AND ps.Pay_Date=@toDate
AND ig.Is_Sent_To_Accounting=1 AND tch.Is_Sick_Time_Processed=0
AND (ISNULL(pt.Is_Sicktime_Accrual,0)!=ISNULL(tcg.Is_Pay_Type_Sick_Time_Accrual,0)
OR ISNULL(pt.Is_Sick_Pay,0)!=ISNULL(tcg.Is_Sick_Pay,0))
 