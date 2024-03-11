SET NOCOUNT ON
SET TRAN ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @ipdt DATETIME = DATEADD(DAY, -0, getdate());
--SET @ipdt = ISNULL(@ipdt,GETDATE());
DECLARE @internal DATETIME = CONVERT( DATE,@ipdt)
DECLARE @fromdate DATETIME = CASE WHEN DATEPART(HOUR,@ipdt) < 20
                                  THEN CONVERT(DATETIME, DATEADD(HOUR, 20,
                                                              DATEADD(DAY, -1,
                                                              @internal)))
                                  ELSE CONVERT(DATETIME, DATEADD(HOUR, 20,
                                                              DATEADD(DAY, -0,
                                                              @internal)))
                             END;
DECLARE @todate DATETIME = CONVERT(DATETIME, DATEADD(HOUR, 23, @ipdt));
SELECT  ps.Pay_Date PayDate ,
        COUNT(ps.Pay_Sheet_Id) TotalChecks,
        SUM(CASE WHEN ps.File_Reference_Id IS NOT NULL THEN 1 ELSE 0 END) TotalChecks,
        SUM(CASE WHEN ps.File_Reference_Id IS NOT NULL THEN 1 ELSE 0 END) TotalChecksUploaded,
        SUM(CASE WHEN ps.File_Reference_Id IS NOT NULL THEN 0 ELSE 1 END) TotalChecksRemaining
FROM    CapsPay.Ps_Pay_Sheet ps
JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted=0
WHERE   ps.Pay_Date=CONVERT(DATE,@fromdate)
        AND ps.Is_Deleted = 0
        AND ps.Pay_Date >= DATEADD(DAY, -5, @ipdt)
        AND ig.Is_Sent_To_Accounting=1
        AND ps.Check_Number IS NOT NULL
        AND ps.Is_Do_Not_Display_Checks=0
        AND NOT EXISTS(SELECT 1
        FROM CapsPay.Tc_Timecard_Header tch
        JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id AND tcha.Is_Deleted=0
        WHERE tch.Is_Deleted=0 AND tch.Pay_Sheet_Id=ps.Pay_Sheet_Id AND ps.Net_Amount=0)
GROUP BY ps.Pay_Date