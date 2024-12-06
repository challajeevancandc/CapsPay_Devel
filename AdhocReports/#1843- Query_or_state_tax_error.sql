SET NOCOUNT ON;

SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;



DROP TABLE IF EXISTS #stategross;
SELECT a.Check_Number,
       a.work_state,
       SUM(a.G_Gross) AS gross
INTO #stategross
FROM
(
    SELECT ps.Check_Number,
           ISNULL(   IIF(
                         (
                             tcg.Work_State = ' '
                             AND ISNULL(projloc.Country, '') != 'US'
                         )
                         OR
                         (
                             tcg.Work_State IN ( 'AK', 'FL', 'NV', 'NH', 'SD', 'TN', 'TX', 'WA', 'WY' )
                             AND ISNULL(projloc.Country, '') != 'US'
                         ),
                         NULL,
                         tcg.Work_State),
                     addr.State
                 ) AS work_state,
           tcg.G_Gross
    --INTO #stategross
    FROM CapsPay.Ps_Pay_Sheet ps
        JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Gross tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        JOIN CapsPay.Cl_Project_Location projloc
            ON projloc.Project_Location_Id = tcg.Project_Location_Id
               AND projloc.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee_Address addr
            ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
    WHERE ps.Is_Deleted = 0
          AND ig.Is_Sent_To_Accounting = 1
          AND YEAR(ig.Pay_Date) = 2024
          AND tcg.Is_Taxable = 1
    UNION ALL
    SELECT ps.Check_Number,
           ISNULL(   IIF(
                         (
                             tcg.Work_State = ' '
                             AND ISNULL(projloc.Country, '') != 'US'
                         )
                         OR
                         (
                             tcg.Work_State IN ( 'AK', 'FL', 'NV', 'NH', 'SD', 'TN', 'TX', 'WA', 'WY' )
                             AND ISNULL(projloc.Country, '') != 'US'
                         ),
                         NULL,
                         tcg.Work_State),
                     addr.State
                 ) AS work_state,
           tcg.Expense_Amount
    --INTO #stategross
    FROM CapsPay.Ps_Pay_Sheet ps
        JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Tc_Expense tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        JOIN CapsPay.Cl_Project_Location projloc
            ON projloc.Project_Location_Id = tcg.Project_Location_Id
               AND projloc.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee_Address addr
            ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
    WHERE ps.Is_Deleted = 0
          AND ig.Is_Sent_To_Accounting = 1
          AND YEAR(ig.Pay_Date) = 2024
          AND tcg.Is_Taxable = 1
    UNION ALL
    SELECT ps.Check_Number,
           ISNULL(
                     IIF((tcg.Work_State = ' ')
                         OR (tcg.Work_State IN ( 'AK', 'FL', 'NV', 'NH', 'SD', 'TN', 'TX', 'WA', 'WY' )),
                         NULL,
                         tcg.Work_State),
                     addr.State
                 ) AS work_state,
           tcg.Other_Pay_Total_Gross
    --INTO #stategross
    FROM CapsPay.Ps_Pay_Sheet ps
        JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Tc_Other_Pay tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee_Address addr
            ON addr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
    WHERE ps.Is_Deleted = 0
          AND ig.Is_Sent_To_Accounting = 1
          AND YEAR(ig.Pay_Date) = 2024
          AND tcg.Is_Taxable = 1
) AS a
GROUP BY a.Check_Number,
         a.work_state;

DROP TABLE IF EXISTS #dedamount;
SELECT stg.Check_Number,
       SUM(tcd.Amount) AS dedamount
INTO #dedamount
FROM #stategross stg
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Check_Number = stg.Check_Number
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Deduction tcd
        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcd.Is_Deleted = 0
    JOIN CapsPay.Pr_Deduction_Type dedtype
        ON dedtype.Deduction_Type_Id = tcd.Deduction_Type_Id
           AND dedtype.Is_Deleted = 0
    JOIN CapsPay.Pr_Deduction_Class ded_class
        ON ded_class.Deduction_Class_Id = dedtype.Deduction_Class_Id
           AND ded_class.Is_Deleted = 0
WHERE ISNULL(ded_class.Symmetry_Tax_Id, 0) > 0
GROUP BY stg.Check_Number;

DROP TABLE IF EXISTS #taxgross;
SELECT ps.Check_Number,
       tcg.State,
       SUM(tcg.Amount_Calculated_On) AS gross
INTO #taxgross
FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Ps_Eor_Tax tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
WHERE ps.Is_Deleted = 0
      AND ig.Is_Sent_To_Accounting = 1
      AND YEAR(ig.Pay_Date) = 2024
      AND tcg.Tax_Type LIKE '%-sit-%'
GROUP BY ps.Check_Number,
         tcg.State;



SELECT COUNT(DISTINCT stg.Check_Number) --,stg.Work_State,stg.gross,tg.gross
FROM #stategross stg
    JOIN #taxgross tg
        ON tg.Check_Number = stg.Check_Number
           AND tg.State = stg.work_state
WHERE stg.gross != tg.gross;


SELECT stg.Check_Number,
       stg.work_state,
       stg.gross,
       ded.dedamount,
       (stg.gross - ISNULL(ded.dedamount, 0)) AS grossexclpretax,
       tg.gross AS tax_calculated_on,
       (stg.gross - ISNULL(ded.dedamount, 0)) - tg.gross AS difference
FROM #stategross stg
    JOIN #taxgross tg
        ON tg.Check_Number = stg.Check_Number
           AND tg.State = stg.work_state
    LEFT JOIN #dedamount ded
        ON ded.Check_Number = stg.Check_Number
WHERE (stg.gross - ISNULL(ded.dedamount, 0)) != tg.gross;


--500894842



--SELECT pay.*
--FROM CapsPay.Ps_Pay_Sheet ps 
--JOIN CapsPay.Ps_Payment pay
--ON pay.Pay_Sheet_Id = ps.Pay_Sheet_Id
--AND pay.Is_Deleted=0
--WHERE ps.Check_Number=606627121

