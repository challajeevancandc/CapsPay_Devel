USE Caps_Pay_Payroll_Prod;
GO

/* ============================================================
   TICKET VALIDATION:
   US FIT includes CANADA timecard taxable wages
============================================================ */

DECLARE @PayYear INT = 2025;
DECLARE @CheckNumber BIGINT; -- set value or leave NULL

SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

---------------------------------------------------------------
-- 1) US-resident pay sheets with BOTH US + CA work
---------------------------------------------------------------
DROP TABLE IF EXISTS #mixed_ps_details;

CREATE TABLE #mixed_ps_details
    (
        [Pay_Sheet_Id]    BIGINT        NOT NULL,
        [Check_Number]    BIGINT,
        [Batch_Id]        BIGINT        NOT NULL,
        [Invoice_Date]    DATE,
        [Ssn]             VARCHAR(10),
        [Last_Name]       VARCHAR(50),
        [First_Name]      VARCHAR(50),
        [eor]             VARCHAR(10),
        isUsLocexists     INT           NOT NULL
            DEFAULT ((0)),
        isCanadaLocexists INT           NOT NULL
            DEFAULT ((0)),
        gross             DECIMAL(20, 6)
    );

INSERT INTO #mixed_ps_details
    (
        Pay_Sheet_Id,
        Check_Number,
        Batch_Id,
        Invoice_Date,
        Ssn,
        Last_Name,
        First_Name,
        eor,
        isUsLocexists,
        isCanadaLocexists,
        gross
    )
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
                    END         AS eor,
                    CASE
                        WHEN pl.Country = 'US'
                            THEN
                            1
                        ELSE
                            0
                    END         AS isUsLocexists,
                    CASE
                        WHEN pl.Country = 'CA'
                            THEN
                            1
                        ELSE
                            0
                    END         AS isCanadaLocexists,
                    tcg.G_Gross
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
                        );


INSERT INTO #mixed_ps_details
    (
        Pay_Sheet_Id,
        Check_Number,
        Batch_Id,
        Invoice_Date,
        Ssn,
        Last_Name,
        First_Name,
        eor,
        isUsLocexists,
        isCanadaLocexists,
        gross
    )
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
                    END         AS eor,
                    CASE
                        WHEN pl.Country = 'US'
                            THEN
                            1
                        ELSE
                            0
                    END         AS isUsLocexists,
                    CASE
                        WHEN pl.Country = 'CA'
                            THEN
                            1
                        ELSE
                            0
                    END         AS isCanadaLocexists,
                    tcg.Expense_Amount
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
                    CapsPay.Tc_Expense              tcg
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
                        );


INSERT INTO #mixed_ps_details
    (
        Pay_Sheet_Id,
        Check_Number,
        Batch_Id,
        Invoice_Date,
        Ssn,
        Last_Name,
        First_Name,
        eor,
        isUsLocexists,
        isCanadaLocexists,
        gross
    )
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
                    END         AS eor,
                    CASE
                        WHEN pl.Country = 'US'
                            THEN
                            1
                        ELSE
                            0
                    END         AS isUsLocexists,
                    CASE
                        WHEN pl.Country = 'CA'
                            THEN
                            1
                        ELSE
                            0
                    END         AS isCanadaLocexists,
                    tcg.Other_Pay_Total_Gross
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
                    CapsPay.Tc_Other_Pay            tcg
                        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tcg.Is_Deleted = 0
                           AND tcg.Is_Taxable = 1
                JOIN
                    CapsPay.Cl_Project_Location     pl
                        ON pl.Project_Location_Id = tch.Project_Location_Id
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
                        );

DROP TABLE IF EXISTS #mixed_ps;
SELECT  DISTINCT
        ups.Pay_Sheet_Id
INTO    #mixed_ps
FROM
        #mixed_ps_details ups
    JOIN
        #mixed_ps_details cps
            ON ups.Pay_Sheet_Id = cps.Pay_Sheet_Id
WHERE
        cps.isCanadaLocexists = 1
        AND ups.isUsLocexists = 1;






---------------------------------------------------------------
-- 2) TIME CARD GROSS — split US vs CAN
---------------------------------------------------------------
DROP TABLE IF EXISTS #timecard_gross;

SELECT
        mps.Pay_Sheet_Id,
        SUM(   CASE
                   WHEN mpsd.isUsLocexists = 1
                       THEN
                       mpsd.gross
               END
           )            AS US_Timecard_Gross,
        SUM(   CASE
                   WHEN mpsd.isCanadaLocexists = 1
                       THEN
                       mpsd.gross
               END
           )            AS CAN_Timecard_Gross,
        SUM(mpsd.gross) AS Total_Timecard_Gross
INTO    #timecard_gross
FROM
        #mixed_ps         mps
    JOIN
        #mixed_ps_details mpsd
            ON mpsd.Pay_Sheet_Id = mps.Pay_Sheet_Id
GROUP BY
        mps.Pay_Sheet_Id;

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
SELECT  DISTINCT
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
        #mixed_ps_details m
    JOIN
        #timecard_gross   tg
            ON tg.Pay_Sheet_Id = m.Pay_Sheet_Id
    JOIN
        #fit              us
            ON us.Pay_Sheet_Id = m.Pay_Sheet_Id
               AND us.FitCountry = 'US'
    LEFT JOIN
        #fit              ca
            ON ca.Pay_Sheet_Id = m.Pay_Sheet_Id
               AND ca.FitCountry = 'CA'
ORDER BY
        m.Batch_Id,
        m.Check_Number;