SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
DROP TABLE IF EXISTS #invkeys;
SELECT  DISTINCT
        inv.Invoice_Num,
        inv.Invoice_Group_Id,
        tch.Batch_Id,
        tch.Timecard_Header_Id,
        ps.Pay_Sheet_Id,
        ps.Net_Amount,
		ig.Pay_Date,
		ig.Hold_Release_On
INTO    #invkeys
FROM CapsPay.Pr_Invoice_Group ig
        JOIN CapsPay.Pr_Invoice         inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0
    JOIN
        CapsPay.Ps_Pay_Sheet       ps
            ON ps.Invoice_Group_Id = inv.Invoice_Group_Id
               AND ps.Is_Deleted = 0
    JOIN
        CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0 --AND inv.Invoice_Num=1001312552
WHERE ig.Hold_Release_On>='01/01/2024';
WITH gross
AS (   SELECT
               tch.Invoice_Num,
               tcg.G_Gross,
               'Gross' AS cat
       FROM
               #invkeys                  tch
           JOIN
               CapsPay.Tc_Timecard_Gross tcg
                   ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                      AND tcg.Is_Deleted = 0
       UNION ALL
       SELECT
               tch.Invoice_Num,
               tcg.Expense_Amount,
               'Gross' AS cat
       FROM
               #invkeys           tch
           JOIN
               CapsPay.Tc_Expense tcg
                   ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                      AND tcg.Is_Deleted = 0
       UNION ALL
       SELECT
               tch.Invoice_Num,
               tcg.Other_Pay_Total_Gross,
               'Gross' AS cat
       FROM
               #invkeys             tch
           JOIN
               CapsPay.Tc_Other_Pay tcg
                   ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                      AND tcg.Is_Deleted = 0),
     deduction
AS (   SELECT
               tch.Invoice_Num,
               SUM(tax.Amount) AS deduction,
               'ded'           AS cat
       FROM
               #invkeys           tch
           JOIN
               CapsPay.Ps_Eor_Tax tax
                   ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
                      AND tax.Is_Deleted = 0
       WHERE
               tax.Is_Employee_Tax = 1
       GROUP BY
               tch.Invoice_Num
       UNION ALL
       SELECT
               tch.Invoice_Num,
               SUM(tax.Amount) AS deduction,
               'ded'           AS cat
       FROM
               #invkeys                      tch
           JOIN
               CapsPay.Tc_Timecard_Deduction tax
                   ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
                      AND tax.Is_Deleted = 0
       GROUP BY
               tch.Invoice_Num
       UNION ALL
       SELECT
               ps.Invoice_Num,
               SUM(tax.Amount) AS deduction,
               'ded'           AS cat
       FROM
               (
                   SELECT DISTINCT
                       Invoice_Num,
                       Pay_Sheet_Id
                   FROM
                       #invkeys
               )                    ps
           JOIN
               CapsPay.Ps_Deduction tax
                   ON ps.Pay_Sheet_Id = tax.Pay_Sheet_Id
                      AND tax.Is_Deleted = 0
       GROUP BY
               ps.Invoice_Num),
     grosssum
AS (   SELECT
           gross.Invoice_Num,
           SUM(gross.G_Gross) AS gross
       FROM
           gross
       GROUP BY
           gross.Invoice_Num),
     dedsum
AS (   SELECT
           deduction.Invoice_Num,
           SUM(deduction.deduction) AS deduction
       FROM
           deduction
       GROUP BY
           deduction.Invoice_Num),
     paysheet
AS (   SELECT
           inv.Invoice_Num,
           CONVERT(DECIMAL(36, 2), SUM(inv.Net_Amount)) AS paysheetNet_amount
       FROM
           (
               SELECT DISTINCT
                      Invoice_Num,
                      Pay_Sheet_Id,
                      Net_Amount
               FROM
                      #invkeys
           ) inv
       GROUP BY
           inv.Invoice_Num),
     payment
AS (   SELECT
               inv.Invoice_Num,
               SUM(pp.Amount) paymentnet_amount
       FROM
               (
                   SELECT DISTINCT
                          Invoice_Num,
                          Pay_Sheet_Id,
                          Net_Amount
                   FROM
                          #invkeys
               )                  inv
           JOIN
               CapsPay.Ps_Payment pp
                   ON pp.Pay_Sheet_Id = inv.Pay_Sheet_Id
                      AND pp.Is_Deleted = 0
       GROUP BY
               inv.Invoice_Num)
SELECT inv.Invoice_Group_Id,
        g.Invoice_Num, inv.Hold_Release_On,inv.Pay_Date,
        g.gross                                         AS gross,
        d.deduction,
        g.gross - d.deduction                           AS net,
        ps.paysheetNet_amount,
        pp.paymentnet_amount,
        (g.gross - d.deduction) - ps.paysheetNet_amount AS paysheetnetdiff,
        ps.paysheetNet_amount - pp.paymentnet_amount    AS paymentnetdiff
FROM
        grosssum g
    JOIN
        dedsum   d
            ON d.Invoice_Num = g.Invoice_Num
    JOIN
        paysheet ps
            ON ps.Invoice_Num = g.Invoice_Num
    JOIN
        payment  pp
            ON pp.Invoice_Num = ps.Invoice_Num
	JOIN (SELECT DISTINCT Invoice_Num,Invoice_Group_Id,Hold_Release_On,Pay_Date
	FROM #invkeys) inv ON inv.Invoice_Num = g.Invoice_Num
WHERE
        (
            NOT ((g.gross - d.deduction) = ps.paysheetNet_amount)
            OR NOT (ps.paysheetNet_amount = pp.paymentnet_amount)
        )
		AND g.gross - d.deduction>0
		ORDER BY inv.Hold_Release_On DESC,paysheetnetdiff