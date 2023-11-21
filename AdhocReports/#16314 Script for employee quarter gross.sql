DROP TABLE IF EXISTS #grosslist;
SELECT Eor_Employee_Id,
       G_Gross,
       Net_Amount
INTO #grosslist
FROM
(
    SELECT ps.Eor_Employee_Id,
           tcg.G_Gross,
           ps.Net_Amount
    FROM CapsPay.Ps_Pay_Sheet ps
        JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Gross tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
    WHERE ps.Is_Deleted = 0
          AND ig.Eor_Id = 1
          AND ps.Pay_Date
          BETWEEN '2022-10-01' AND '2023-12-31'
          AND pb.Batch_Type NOT IN ( 'Adjustment', 'PensionOnly', 'Reissue-Checks', 'Accr-Payout' )
          AND ig.Is_Sent_To_Accounting = 1
    UNION
    SELECT tch.Eor_Employee_Id,
           tce.Expense_Amount,
           0 AS Net_Amount
    FROM CapsPay.Ps_Pay_Sheet ps
        JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
        JOIN CapsPay.Tc_Expense tce
            ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tce.Is_Deleted = 0
    WHERE ps.Is_Deleted = 0
          AND ig.Eor_Id = 1
          AND ps.Pay_Date
          BETWEEN '2022-10-01' AND '2023-12-31'
          AND ig.Is_Sent_To_Accounting = 1
    UNION
    SELECT tch.Eor_Employee_Id,
           tco.Other_Pay_Total_Gross,
           0 AS Net_Amount
    FROM CapsPay.Ps_Pay_Sheet ps
        JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
        JOIN CapsPay.Tc_Other_Pay tco
            ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tco.Is_Deleted = 0
    WHERE ps.Is_Deleted = 0
          AND ig.Eor_Id = 1
          AND ps.Pay_Date
          BETWEEN '2022-10-01' AND '2023-12-31'
          AND ig.Is_Sent_To_Accounting = 1
) a;


SELECT AVG(Net_Amount) AS 'Average salary for Q4'
FROM #grosslist;


SELECT COUNT(DISTINCT Eor_Employee_Id) AS 'Count of employees under $5000 for Q4'
FROM #grosslist
WHERE G_Gross <= 5000;


SELECT COUNT(DISTINCT Eor_Employee_Id) AS 'Count of employees lessthan $12500 for Q4'
FROM #grosslist
WHERE  G_Gross <= 12500;


SELECT COUNT(DISTINCT Eor_Employee_Id) AS 'Count of employees greater than $12500 for Q4'
FROM #grosslist
WHERE G_Gross < 12500;