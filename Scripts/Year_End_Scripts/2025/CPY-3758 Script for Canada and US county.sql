/* ============================================================
   TICKET VALIDATION:
   US FIT includes CANADA timecard taxable wages
============================================================ */

DECLARE @PayYear INT = 2025;
DECLARE @CheckNumber BIGINT ; -- set value or leave NULL

SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

---------------------------------------------------------------
-- 1) US-resident pay sheets with BOTH US + CA work
---------------------------------------------------------------
DROP TABLE IF EXISTS #mixed_ps;

SELECT  DISTINCT
        ps.Pay_Sheet_Id,
        ps.Check_Number,
        pb.Batch_Id,
        ig.Pay_Date AS Invoice_Date,
        ps.Ssn,
        ps.Last_Name,
        ps.First_Name,
        CASE
            WHEN ig.Eor_Id = 1
                THEN
                'CAPS'
            ELSE
                'PAI'
        END         AS eor
INTO    #mixed_ps
FROM
        CapsPay.Ps_Pay_Sheet            ps
    JOIN
        CapsPay.Pr_Invoice_Group        ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Sent_To_Accounting = 1
    JOIN
        CapsPay.Tc_Timecard_Header      tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
    JOIN
        CapsPay.Tc_Timecard_Gross       tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
               AND tcg.Is_Taxable = 1
    JOIN
        CapsPay.Cl_Project_Location     pl
            ON pl.Project_Location_Id = tcg.Project_Location_Id
               AND pl.Is_Deleted = 0
    JOIN
        CapsPay.Eo_Eor_Employee_Address emp
            ON emp.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
               AND emp.Is_Deleted = 0
    JOIN
        CapsPay.Pa_Batch                pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
WHERE
        emp.Country = 'US'
        AND YEAR(ig.Pay_Date) = @PayYear
        AND
            (
                @CheckNumber IS NULL
                OR ps.Check_Number = @CheckNumber
            )
GROUP BY
        ps.Pay_Sheet_Id,
        ps.Check_Number,
        pb.Batch_Id,
        ig.Pay_Date,
        ps.Ssn,
        ps.Last_Name,
        ps.First_Name,
        ig.Eor_Id
HAVING
        SUM(   CASE
                   WHEN pl.Country = 'US'
                       THEN
                       1
                   ELSE
                       0
               END
           ) > 0
        AND SUM(   CASE
                       WHEN pl.Country = 'CA'
                           THEN
                           1
                       ELSE
                           0
                   END
               ) > 0;

---------------------------------------------------------------
-- 2) TIME CARD GROSS — split US vs CAN
---------------------------------------------------------------
DROP TABLE IF EXISTS #timecard_gross;

SELECT
        m.Pay_Sheet_Id,
        pl.Country     AS Work_Country,
        SUM(gross_amt) AS Timecard_Gross
INTO    #timecard_gross
FROM
        (
            /* Timecard Gross */
            SELECT
                    tch.Pay_Sheet_Id,
                    tcg.Project_Location_Id,
                    tcg.G_Gross AS gross_amt
            FROM
                    CapsPay.Tc_Timecard_Header tch
                JOIN
                    CapsPay.Tc_Timecard_Gross  tcg
                        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tcg.Is_Deleted = 0
                           AND tcg.Is_Taxable = 1
            UNION ALL

            /* Expense */
            SELECT
                    tch.Pay_Sheet_Id,
                    tch.Project_Location_Id,
                    te.Expense_Amount
            FROM
                    CapsPay.Tc_Timecard_Header tch
                JOIN
                    CapsPay.Tc_Expense         te
                        ON te.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND te.Is_Deleted = 0
                           AND te.Is_Taxable = 1
            UNION ALL

            /* Other Pay */
            SELECT
                    tch.Pay_Sheet_Id,
                    tch.Project_Location_Id,
                    topay.Other_Pay_Total_Gross
            FROM
                    CapsPay.Tc_Timecard_Header tch
                JOIN
                    CapsPay.Tc_Other_Pay       topay
                        ON topay.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND topay.Is_Deleted = 0
                           AND topay.Is_Taxable = 1
        )                           g
    JOIN
        CapsPay.Cl_Project_Location pl
            ON pl.Project_Location_Id = g.Project_Location_Id
               AND pl.Is_Deleted = 0
    JOIN
        #mixed_ps                   m
            ON m.Pay_Sheet_Id = g.Pay_Sheet_Id
GROUP BY
        m.Pay_Sheet_Id,
        pl.Country;

---------------------------------------------------------------
-- 3) Pivot timecard gross
---------------------------------------------------------------
DROP TABLE IF EXISTS #timecard_gross_pivot;

SELECT
     Pay_Sheet_Id,
     SUM(   CASE
                WHEN Work_Country = 'US'
                    THEN
                    Timecard_Gross
                ELSE
                    0
            END
        )                AS US_Timecard_Gross,
     SUM(   CASE
                WHEN Work_Country = 'CA'
                    THEN
                    Timecard_Gross
                ELSE
                    0
            END
        )                AS CAN_Timecard_Gross,
     SUM(Timecard_Gross) AS Total_Timecard_Gross
INTO #timecard_gross_pivot
FROM
     #timecard_gross
GROUP BY
     Pay_Sheet_Id;

---------------------------------------------------------------
-- 4) FIT TAXES — US vs CAN
---------------------------------------------------------------
DROP TABLE IF EXISTS #fit;

SELECT
        m.Pay_Sheet_Id,
        pt.Country                    AS FitCountry,
        SUM(tax.Amount_Calculated_On) AS Calc_On_Wages,
        SUM(tax.Taxable_Amount)       AS Tax_Amount
INTO    #fit
FROM
        #mixed_ps                  m
    JOIN
        CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = m.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
    JOIN
        CapsPay.Ps_Eor_Tax         tax
            ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tax.Is_Deleted = 0
    JOIN
        CapsPay.Pr_Tax_Type        pt
            ON pt.Tax_Type_Id = tax.Tax_Type_Id
               AND pt.Is_Deleted = 0
WHERE
        pt.Tax_Type LIKE '%-FIT-%'
        AND pt.Country IN (
                              'US', 'CA'
                          )
GROUP BY
        m.Pay_Sheet_Id,
        pt.Country;

---------------------------------------------------------------
-- 5) FINAL TICKET OUTPUT (EXPORT THIS)
---------------------------------------------------------------
SELECT
        m.eor                                                              AS EOR,
        m.Batch_Id                                                         AS Batch,
        m.Check_Number                                                     AS [Check #],
        m.Invoice_Date                                                     AS [Invoice Date],
        m.Ssn                                                              AS SSN,
        m.Last_Name,
        m.First_Name,
        CAST(tg.US_Timecard_Gross AS DECIMAL(18, 2))                       AS [US Timecard Gross],
        CAST(tg.CAN_Timecard_Gross AS DECIMAL(18, 2))                      AS [CAN Timecard Gross],
        CAST(tg.Total_Timecard_Gross AS DECIMAL(18, 2))                    AS [Total Timecard Gross],
        CAST(us.Calc_On_Wages AS DECIMAL(18, 2))                           AS [US FIT Taxable Wages],
        CAST(us.Tax_Amount AS DECIMAL(18, 2))                              AS [US FIT Tax Amount],
        CAST(ca.Calc_On_Wages AS DECIMAL(18, 2))                           AS [CAN FIT Taxable Wage],
        CAST(ca.Tax_Amount AS DECIMAL(18, 2))                              AS [CAN FIT Tax Amount],
        CAST(us.Calc_On_Wages - tg.Total_Timecard_Gross AS DECIMAL(18, 2)) AS [US FIT vs Gross Variance]
FROM
        #mixed_ps             m
    JOIN
        #timecard_gross_pivot tg
            ON tg.Pay_Sheet_Id = m.Pay_Sheet_Id
    JOIN
        #fit                  us
            ON us.Pay_Sheet_Id = m.Pay_Sheet_Id
               AND us.FitCountry = 'US'
    LEFT JOIN
        #fit                  ca
            ON ca.Pay_Sheet_Id = m.Pay_Sheet_Id
               AND ca.FitCountry = 'CA'
ORDER BY
        m.Batch_Id,
        m.Check_Number;
