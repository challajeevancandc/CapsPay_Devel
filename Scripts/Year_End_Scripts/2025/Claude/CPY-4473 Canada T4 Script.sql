SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @P_Year INT = 2025,
        @P_Eor_Id INT = 3,
        @Us_To_CA_exchange_rate DECIMAL(8, 4) = 1.3978,
        @P_Raw_Data BIT = 1;

IF (@P_Year IS NULL)
    RETURN;

DROP TABLE IF EXISTS #paysheet_T4;
CREATE TABLE #paysheet_T4
(
    Pay_Sheet_Id BIGINT
);

INSERT INTO #paysheet_T4
(
    Pay_Sheet_Id
)
SELECT DISTINCT
       A.Pay_Sheet_Id
FROM
(
    SELECT tch.Pay_Sheet_Id
    FROM CapsPay.Ps_Pay_Sheet ps
        JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
               AND emp.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Gross tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        JOIN CapsPay.Cl_Project_Location projloc
            ON projloc.Project_Location_Id = tcg.Project_Location_Id
               AND projloc.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee_Master empm
            ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
               AND empm.Is_Deleted = 0
    WHERE ps.Pay_Year = @P_Year
          AND ps.Is_Deleted = 0
          AND ig.Eor_Id = @P_Eor_Id
          AND (emp.Employee_Type_Id != 2)
          AND ig.Is_Sent_To_Accounting = 1
          AND (projloc.Country = 'CA')
          AND empm.Last_Name != 'Test'
          AND NOT EXISTS
    (
        SELECT 1
        FROM CapsPay.Tc_Timecard_Header tcho
            JOIN CapsPay.Ps_Pay_Sheet pso
                ON pso.Pay_Sheet_Id = tcho.Pay_Sheet_Id
                   AND pso.Is_Deleted = 0
        WHERE tcho.Is_Deleted = 0
              AND tcho.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
              AND pso.Pay_Year < @P_Year
    )
    UNION ALL
    SELECT tch.Pay_Sheet_Id
    FROM CapsPay.Ps_Pay_Sheet ps
        JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
               AND emp.Is_Deleted = 0
        JOIN CapsPay.Tc_Expense tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        JOIN CapsPay.Cl_Project_Location projloc
            ON projloc.Project_Location_Id = tcg.Project_Location_Id
               AND projloc.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee_Master empm
            ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
               AND empm.Is_Deleted = 0
    WHERE ps.Pay_Year = @P_Year
          AND ps.Is_Deleted = 0
          AND ig.Eor_Id = @P_Eor_Id
          AND (emp.Employee_Type_Id != 2)
          AND ig.Is_Sent_To_Accounting = 1
          AND (projloc.Country = 'CA')
          AND empm.Last_Name != 'Test'
          AND NOT EXISTS
    (
        SELECT 1
        FROM CapsPay.Tc_Timecard_Header tcho
            JOIN CapsPay.Ps_Pay_Sheet pso
                ON pso.Pay_Sheet_Id = tcho.Pay_Sheet_Id
                   AND pso.Is_Deleted = 0
        WHERE tcho.Is_Deleted = 0
              AND tcho.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
              AND pso.Pay_Year < @P_Year
    )
    -- Manual deduction exception: include pay sheets for 16 employees whose
    -- tax deductions (Deduction_Class_Id=13) were entered without income.
    -- Known data error — deductions must still appear on T4 Box 22.
    -- Employee list: specs/canada-year-end/manual_deductions.txt
    UNION ALL
    SELECT ps.Pay_Sheet_Id
    FROM CapsPay.Ps_Pay_Sheet ps
        JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Deduction tcd
            ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcd.Is_Deleted = 0
        JOIN CapsPay.Pr_Deduction_Type dedtype
            ON dedtype.Deduction_Type_Id = tcd.Deduction_Type_Id
               AND dedtype.Is_Deleted = 0
        JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee emp
            ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
               AND emp.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee_Master empm
            ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
               AND empm.Is_Deleted = 0
    WHERE ps.Pay_Year = @P_Year
          AND ig.Eor_Id = @P_Eor_Id
          AND (emp.Employee_Type_Id != 2)
          AND ig.Is_Sent_To_Accounting = 1
          AND empm.Last_Name != 'Test'
          AND ps.Is_Deleted = 0
          AND dedtype.Deduction_Class_Id = 13
          AND emp.Eor_Employee_Id IN (
              1319696,1493276,1563856,1617242,1633789,1738492,1740881,1751225,
              1806272,1832839,1858994,1942241,1961842,1990540,1992583,1997611
          )
          AND NOT EXISTS
    (
        SELECT 1
        FROM CapsPay.Tc_Timecard_Header tcho
            JOIN CapsPay.Ps_Pay_Sheet pso
                ON pso.Pay_Sheet_Id = tcho.Pay_Sheet_Id
                   AND pso.Is_Deleted = 0
        WHERE tcho.Is_Deleted = 0
              AND tcho.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
              AND pso.Pay_Year < @P_Year
    )
) AS A;

DROP TABLE IF EXISTS #tax_pay_sheets_T4;
CREATE TABLE #tax_pay_sheets_T4
(
    Eor_Employee_Id INT,
    Employee_Type_Id INT,
    Pay_Sheet_Id BIGINT,
    Timecard_Header_Id BIGINT,
    Is_Negative_Adjustment BIT,
    Tax_Type_Id INT,
    Amount DECIMAL(20, 6),
    Is_Manual BIT NOT NULL DEFAULT 0
);

INSERT INTO #tax_pay_sheets_T4
(
    Eor_Employee_Id,
    Employee_Type_Id,
    Pay_Sheet_Id,
    Timecard_Header_Id,
    Is_Negative_Adjustment,
    Tax_Type_Id,
    Amount,
    Is_Manual
)
SELECT emp.Eor_Employee_Id,
       emp.Employee_Type_Id,
       tch.Pay_Sheet_Id,
       tch.Timecard_Header_Id,
       ISNULL(tcha.Is_Negative_Adjustment, 0) AS Is_Negative_Adjustment,
       pt.Tax_Type_Id,
       tax.Amount * @Us_To_CA_exchange_rate AS Amount,
       0 AS Is_Manual
FROM #paysheet_T4 t
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = t.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0
    JOIN CapsPay.Ps_Eor_Tax tax
        ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tax.Is_Deleted = 0
    JOIN CapsPay.Pr_Tax_Type pt
        ON pt.Tax_Type_Id = tax.Tax_Type_Id
           AND pt.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
           AND emp.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
           AND empm.Is_Deleted = 0
    LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
        ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcha.Is_Deleted = 0
WHERE ps.Pay_Year = @P_Year
      AND ig.Eor_Id = @P_Eor_Id
      AND (emp.Employee_Type_Id != 2)
      AND ig.Is_Sent_To_Accounting = 1
      AND (pt.Country = 'CA')
      AND empm.Last_Name != 'Test';

-- Manual deduction exception: collect tax amounts from Tc_Timecard_Deduction
-- (Deduction_Class_Id=13) for the 16 employees with deductions entered without
-- income (known data error). Maps province from Deduction_Type via Pr_Tax_Type.
-- These amounts feed into T4 Box 22. Employee list: specs/canada-year-end/manual_deductions.txt
INSERT INTO #tax_pay_sheets_T4
(
    Eor_Employee_Id,
    Employee_Type_Id,
    Pay_Sheet_Id,
    Timecard_Header_Id,
    Is_Negative_Adjustment,
    Tax_Type_Id,
    Amount,
    Is_Manual
)
SELECT emp.Eor_Employee_Id,
       emp.Employee_Type_Id,
       ps.Pay_Sheet_Id,
       tch.Timecard_Header_Id,
       ISNULL(tcha.Is_Negative_Adjustment, 0) AS Is_Negative_Adjustment,
       pt.Tax_Type_Id,
       tcd.Amount * @Us_To_CA_exchange_rate AS Amount,
       1 AS Is_Manual
FROM #paysheet_T4 t
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = t.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Deduction tcd
        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcd.Is_Deleted = 0
    JOIN CapsPay.Pr_Deduction_Type dedtype
        ON dedtype.Deduction_Type_Id = tcd.Deduction_Type_Id
           AND dedtype.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0
    LEFT JOIN CapsPay.Pr_Tax_Type pt
        ON pt.State = CASE
                          WHEN dedtype.Deduction_Type = 'canada' THEN
                              ''
                          ELSE
                              REPLACE(dedtype.Deduction_Type, 'can-', '')
                      END
           AND pt.Country = 'CA'
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
           AND emp.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
           AND empm.Is_Deleted = 0
    LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
        ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcha.Is_Deleted = 0
WHERE ps.Pay_Year = @P_Year
      AND ig.Eor_Id = @P_Eor_Id
      AND (emp.Employee_Type_Id != 2)
      AND ig.Is_Sent_To_Accounting = 1
      AND (pt.Country = 'CA')
      AND empm.Last_Name != 'Test'
      AND ps.Is_Deleted = 0
      AND dedtype.Deduction_Class_Id = 13
      AND emp.Eor_Employee_Id IN (
          1319696,1493276,1563856,1617242,1633789,1738492,1740881,1751225,
          1806272,1832839,1858994,1942241,1961842,1990540,1992583,1997611
      );

DROP TABLE IF EXISTS #ps_T4;
SELECT DISTINCT
       t.Pay_Sheet_Id,
       ps.Eor_Employee_Id,
       ps.Employee_Type_Id
INTO #ps_T4
FROM #paysheet_T4 t
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = t.Pay_Sheet_Id
           AND ps.Is_Deleted = 0;

DROP TABLE IF EXISTS #gross_details_T4;
CREATE TABLE #gross_details_T4
(
    Pay_Sheet_Id BIGINT,
    Timecard_Header_Id BIGINT,
    Eor_Employee_Id INT,
    Work_State VARCHAR(50),
    G_Gross DECIMAL(20, 6),
    is_negative BIT NOT NULL
        DEFAULT ((0))
);

DROP TABLE IF EXISTS #gross_ps_T4;
CREATE TABLE #gross_ps_T4
(
    Pay_Sheet_Id BIGINT,
    Eor_Employee_Id INT,
    Work_State VARCHAR(50),
    G_Gross DECIMAL(20, 6),
    Pay_Sheet_Gross DECIMAL(20, 6),
    proration DECIMAL(20, 6),
    pay_sheet_fit DECIMAL(20, 6),
    prorated_fit DECIMAL(20, 6),
    is_negative BIT NOT NULL
        DEFAULT ((0)),
    rownum INT
);

INSERT INTO #gross_details_T4
(
    Pay_Sheet_Id,
    Timecard_Header_Id,
    Eor_Employee_Id,
    Work_State,
    G_Gross,
    is_negative
)
SELECT t.Pay_Sheet_Id,
       tch.Timecard_Header_Id,
       t.Eor_Employee_Id,
       tcg.Work_State,
       tcg.G_Gross,
       ISNULL(tcha.Is_Negative_Adjustment, 0) AS Is_Negative_Adjustment
FROM #ps_T4 t
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = t.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
    LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
        ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcha.Is_Deleted = 0
WHERE projloc.Country = 'CA'
      AND tcg.Is_Taxable = 1;

INSERT INTO #gross_details_T4
(
    Pay_Sheet_Id,
    Timecard_Header_Id,
    Eor_Employee_Id,
    Work_State,
    G_Gross,
    is_negative
)
SELECT t.Pay_Sheet_Id,
       tch.Timecard_Header_Id,
       t.Eor_Employee_Id,
       tcg.Work_State,
       tcg.Expense_Amount,
       ISNULL(tcha.Is_Negative_Adjustment, 0) AS Is_Negative_Adjustment
FROM #ps_T4 t
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = t.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Expense tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
    LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
        ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcha.Is_Deleted = 0
WHERE projloc.Country = 'CA'
      AND tcg.Is_Taxable = 1
      AND tcg.Work_State = projloc.State;

DROP TABLE IF EXISTS #fit_details_T4;
CREATE TABLE #fit_details_T4
(
    Pay_Sheet_Id BIGINT,
    Timecard_header_id BIGINT,
    is_negative BIT NOT NULL
        DEFAULT ((0)),
    fit DECIMAL(20, 6)
);

INSERT INTO #fit_details_T4
(
    Pay_Sheet_Id,
    Timecard_header_id,
    is_negative,
    fit
)
SELECT t.Pay_Sheet_Id,
       Timecard_Header_Id,
       t.Is_Negative_Adjustment,
       SUM(t.Amount) AS fit
FROM #tax_pay_sheets_T4 t
WHERE t.Tax_Type_Id = 13319 AND t.Is_Manual = 0
GROUP BY t.Pay_Sheet_Id,
         t.Timecard_Header_Id,
         t.Is_Negative_Adjustment;

INSERT INTO #gross_ps_T4
(
    Pay_Sheet_Id,
    Eor_Employee_Id,
    Work_State,
    G_Gross,
    is_negative,
    pay_sheet_fit
)
SELECT Pay_Sheet_Id,
       Eor_Employee_Id,
       Work_State,
       SUM(G_Gross) * @Us_To_CA_exchange_rate AS G_Gross,
       is_negative,
       0
FROM #gross_details_T4
GROUP BY Pay_Sheet_Id,
         Eor_Employee_Id,
         Work_State,
         is_negative;

UPDATE ps
SET ps.pay_sheet_fit = a.fit
FROM #gross_ps_T4 ps
    JOIN
    (
        SELECT gt.Pay_Sheet_Id,
               gt.is_negative,
               SUM(gt.fit) AS fit
        FROM #fit_details_T4 gt
        GROUP BY gt.Pay_Sheet_Id,
                 gt.is_negative
    ) AS a
        ON a.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND a.is_negative = ps.is_negative;

UPDATE g
SET g.rownum = a.rownum
FROM #gross_ps_T4 g
    JOIN
    (
        SELECT gt.Pay_Sheet_Id,
               gt.Work_State,
               gt.is_negative,
               ROW_NUMBER() OVER (PARTITION BY Pay_Sheet_Id, is_negative ORDER BY Work_State) AS rownum
        FROM #gross_ps_T4 gt
    ) AS a
        ON a.Pay_Sheet_Id = g.Pay_Sheet_Id
           AND a.Work_State = g.Work_State
           AND g.is_negative = a.is_negative;

DROP TABLE IF EXISTS #pay_sheet_gross_T4;
CREATE TABLE #pay_sheet_gross_T4
(
    Pay_Sheet_Id BIGINT,
    is_negative BIT NOT NULL
        DEFAULT ((0)),
    G_Gross DECIMAL(20, 6)
);

INSERT INTO #pay_sheet_gross_T4
(
    Pay_Sheet_Id,
    is_negative,
    G_Gross
)
SELECT gt.Pay_Sheet_Id,
       gt.is_negative,
       SUM(gt.G_Gross) AS G_Gross
FROM #gross_ps_T4 gt
GROUP BY gt.Pay_Sheet_Id,
         gt.is_negative;

UPDATE g
SET g.Pay_Sheet_Gross = tg.G_Gross
FROM #gross_ps_T4 g
    JOIN #pay_sheet_gross_T4 tg
        ON tg.Pay_Sheet_Id = g.Pay_Sheet_Id
           AND g.is_negative = tg.is_negative;

UPDATE g
SET g.proration = IIF(ISNULL(Pay_Sheet_Gross, 0.00) = 0.00,
                      0.00,
                      CONVERT(DECIMAL(20, 2), g.G_Gross) / CONVERT(DECIMAL(20, 2), Pay_Sheet_Gross))
FROM #gross_ps_T4 g;


UPDATE g
SET g.prorated_fit = CONVERT(DECIMAL(20, 2), proration * g.pay_sheet_fit)
FROM #gross_ps_T4 g;

UPDATE g
SET g.prorated_fit = g.prorated_fit - a.diff
FROM #gross_ps_T4 g
    JOIN
    (
        SELECT n.Pay_Sheet_Id,
               n.is_negative,
               SUM(n.prorated_fit) - n.pay_sheet_fit AS diff
        FROM #gross_ps_T4 n
        GROUP BY n.Pay_Sheet_Id,
                 n.pay_sheet_fit,
                 n.is_negative
    ) AS a
        ON a.Pay_Sheet_Id = g.Pay_Sheet_Id
           AND a.is_negative = g.is_negative
           AND g.rownum = 1;

DROP TABLE IF EXISTS #taxes_by_type_T4;

CREATE TABLE #taxes_by_type_T4
(
    Eor_Employee_Id INT,
    Tax_Type_Id INT,
    Amount_Calculated_On DECIMAL(20, 2),
    Amount DECIMAL(20, 2)
);

INSERT INTO #taxes_by_type_T4
(
    Eor_Employee_Id,
    Tax_Type_Id,
    Amount_Calculated_On,
    Amount
)
SELECT a.Eor_Employee_Id,
       a.Tax_Type_Id,
       SUM(a.Amount_Calculated_On) AS Amount_Calculated_On,
       SUM(a.Amount) AS Amount
FROM
(
    SELECT Eor_Employee_Id,
           t.Tax_Type_Id,
           0 AS Amount_Calculated_On,
           CASE
               WHEN t.Tax_Type_Id = 13330 THEN
                   0.00
               ELSE
                   t.Amount
           END AS Amount
    FROM #tax_pay_sheets_T4 t
    WHERE t.Tax_Type_Id != 13319
    UNION ALL
    SELECT gt.Eor_Employee_Id,
           pt.Tax_Type_Id,
           gt.G_Gross,
           ISNULL(gt.prorated_fit, 0.00) AS prorated_fit
    FROM #gross_ps_T4 gt
        JOIN CapsPay.Pr_Tax_Type pt
            ON gt.Work_State = pt.State
               AND pt.Country = 'CA'
) AS a
GROUP BY a.Eor_Employee_Id,
         a.Tax_Type_Id;

-- Manual FIT bypass: distribute manual FIT to provinces by PIT proportion.
-- Manual-deduction employees' FIT cannot be prorated by gross (no Canadian gross).
-- CRA RC4120 requires all deducted tax in Box 22.
-- Distributes in CENTS (integer) to preserve exact total, then converts to dollars.
DROP TABLE IF EXISTS #manual_fit_dist_T4;
SELECT mf.Eor_Employee_Id,
       pa.Tax_Type_Id,
       CAST(ROUND(mf.total_fit_cents * pa.prov_amt
           / NULLIF(pa.emp_total, 0), 0) AS INT) AS fit_cents,
       ROW_NUMBER() OVER (PARTITION BY mf.Eor_Employee_Id
                          ORDER BY pa.State) AS rn,
       mf.total_fit_cents
INTO #manual_fit_dist_T4
FROM (
    SELECT Eor_Employee_Id,
           CAST(ROUND(SUM(Amount) * 100, 0) AS INT) AS total_fit_cents
    FROM #tax_pay_sheets_T4
    WHERE Tax_Type_Id = 13319 AND Is_Manual = 1
    GROUP BY Eor_Employee_Id
    HAVING SUM(Amount) != 0
) mf
JOIN (
    SELECT s.Eor_Employee_Id,
           s.Tax_Type_Id,
           s.State,
           s.prov_amt,
           SUM(s.prov_amt) OVER (PARTITION BY s.Eor_Employee_Id) AS emp_total
    FROM (
        SELECT t.Eor_Employee_Id,
               MIN(t.Tax_Type_Id) AS Tax_Type_Id,
               pt.State,
               SUM(t.Amount) AS prov_amt
        FROM #taxes_by_type_T4 t
        JOIN CapsPay.Pr_Tax_Type pt ON pt.Tax_Type_Id = t.Tax_Type_Id
        WHERE t.Amount != 0
          AND pt.State IN ('AB','BC','MB','NB','NL','NS','NT','NU','ON','PE','SK','YT')
        GROUP BY t.Eor_Employee_Id, pt.State
    ) s
) pa ON pa.Eor_Employee_Id = mf.Eor_Employee_Id;

-- Rounding correction in cents: first province absorbs remainder (exact)
UPDATE d
SET d.fit_cents = d.total_fit_cents - ISNULL((
    SELECT SUM(d2.fit_cents)
    FROM #manual_fit_dist_T4 d2
    WHERE d2.Eor_Employee_Id = d.Eor_Employee_Id
      AND d2.rn > 1
), 0)
FROM #manual_fit_dist_T4 d
WHERE d.rn = 1;

INSERT INTO #taxes_by_type_T4 (Eor_Employee_Id, Tax_Type_Id, Amount_Calculated_On, Amount)
SELECT Eor_Employee_Id, Tax_Type_Id, 0,
       CONVERT(DECIMAL(20, 2), fit_cents / 100.0)
FROM #manual_fit_dist_T4;

DROP TABLE IF EXISTS #taxes_province_T4;

SELECT t.Eor_Employee_Id,
       CASE
           WHEN @P_Eor_Id = 1 THEN
               '808872808RP0002'
           ELSE
               '808871404RP0002'
       END AS pan,
       pt.State,
       SUM(t.Amount_Calculated_On) AS grossTaxableForCAFIT,
       SUM(t.Amount) AS incomeTax
INTO #taxes_province_T4
FROM #taxes_by_type_T4 t
    JOIN CapsPay.Pr_Tax_Type pt
        ON pt.Tax_Type_Id = t.Tax_Type_Id
WHERE pt.Tax_Type != '80-000-0000-FIT-000'
GROUP BY t.Eor_Employee_Id,
         pt.State;

-- #tmp_T4: all employees eligible for T4 detail records.
-- UNION includes manual-deduction-only employees (from #tax_pay_sheets_T4)
-- who have no gross income but must still get a T4 slip for their tax amounts.
DROP TABLE IF EXISTS #tmp_T4;
SELECT DISTINCT
       emp.Eor_Id,
       emp.Eor_Employee_Master_Id,
       a.Eor_Employee_Id,
       emp.Eor_Loan_Out_Corp_Id,
       emp.Employee_Type_Id
INTO #tmp_T4
FROM (
    SELECT Eor_Employee_Id FROM #gross_ps_T4
    UNION
    SELECT Eor_Employee_Id FROM #tax_pay_sheets_T4
) a
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = a.Eor_Employee_Id;

DROP TABLE IF EXISTS #taxes_T4;
CREATE TABLE [#taxes_T4]
(
    [Eor_Employee_Id] INT NOT NULL,
    [pan] VARCHAR(200),
    [State] VARCHAR(2),
    [grossTaxableForCAFIT] DECIMAL(36, 2),
    [incomeTax] DECIMAL(36, 2)
);

INSERT INTO #taxes_T4
(
    Eor_Employee_Id,
    pan,
    State,
    grossTaxableForCAFIT,
    incomeTax
)
SELECT Eor_Employee_Id,
       pan,
       State,
       SUM(grossTaxableForCAFIT) AS grossTaxableForCAFIT,
       SUM(incomeTax) AS incomeTax
FROM #taxes_province_T4 t
GROUP BY Eor_Employee_Id,
         pan,
         State;

DROP TABLE IF EXISTS #taxes_T4_total;
CREATE TABLE [#taxes_T4_total]
(
    [pan] VARCHAR(200),
    [grossTaxableForCAFIT] DECIMAL(36, 2),
    [incomeTax] DECIMAL(36, 2)
);
INSERT INTO #taxes_T4_total
(
    pan,
    grossTaxableForCAFIT,
    incomeTax
)
SELECT t.pan,
       SUM(grossTaxableForCAFIT) AS grossTaxableForCAFIT,
       SUM(incomeTax) AS incomeTax
FROM #taxes_T4 t
GROUP BY t.pan;


DROP TABLE IF EXISTS #latestPermanentAddressId_T4;
SELECT addr.Eor_Employee_Id,
       addr.Eor_Employee_Address_Id
INTO #latestPermanentAddressId_T4
FROM
(SELECT DISTINCT Eor_Employee_Id FROM #tmp_T4) AS t
    JOIN CapsPay.Eo_Eor_Employee_Address addr
        ON addr.Eor_Employee_Id = t.Eor_Employee_Id
WHERE addr.Is_Deleted = 0
      AND addr.Is_Latest = 1
      AND addr.Addr_Type = 'P';

DROP TABLE IF EXISTS #address_T4;
SELECT DISTINCT
       addr.Eor_Employee_Id,
       addr.Addr_Line_1,
       addr.Addr_Line_2,
       addr.City,
       addr.State,
       addr.Country,
       addr.Zip
INTO #address_T4
FROM CapsPay.Eo_Eor_Employee_Address addr
    JOIN #latestPermanentAddressId_T4 lpa
        ON lpa.Eor_Employee_Address_Id = addr.Eor_Employee_Address_Id
           AND addr.Is_Deleted = 0;

DROP TABLE IF EXISTS #commonfields_T4;

SELECT DISTINCT
       empm.SSN,
       UPPER(TRIM(COALESCE(empm.Last_Name, ''))) AS recipientLastName,
       UPPER(TRIM(COALESCE(empm.First_Name, ''))) AS recipientFirstName,
       UPPER(TRIM(COALESCE(empm.Middle_Initial, ''))) AS recipientInitial,
       UPPER(TRIM(COALESCE(addr.Addr_Line_1, ''))) AS addrLine1,
       UPPER(TRIM(COALESCE(addr.Addr_Line_2, ''))) AS addrLine2,
       UPPER(TRIM(COALESCE(addr.City, ''))) AS city,
       IIF(ISNULL(addr.Country, '') = 'US', 1, IIF(ISNULL(addr.Country, '') = 'CA', 2, 3)) AS countryIndicator,
       UPPER(TRIM(IIF(IIF(ISNULL(addr.Country, '') = 'US', 1, IIF(ISNULL(addr.Country, '') = 'CA', 2, 3)) = 3,
                      '',
                      COALESCE(addr.State, ''))
                 )
            ) AS stateOrProvince,
       UPPER(TRIM(IIF(IIF(ISNULL(addr.Country, '') = 'US', 1, IIF(ISNULL(addr.Country, '') = 'CA', 2, 3)) = 3,
                      '',
                      COALESCE(addr.Zip, ''))
                 )
            ) AS zip,
       UPPER(TRIM(IIF(IIF(ISNULL(addr.Country, '') = 'US', 1, IIF(ISNULL(addr.Country, '') = 'CA', 2, 3)) = 3,
                      COALESCE(addr.State, ''),
                      '')
                 )
            ) AS foreignProvince,
       UPPER(TRIM(IIF(IIF(ISNULL(addr.Country, '') = 'US', 1, IIF(ISNULL(addr.Country, '') = 'CA', 2, 3)) = 3,
                      COALESCE(addr.Zip, ''),
                      '')
                 )
            ) AS foreignPostalCode,
       UPPER(TRIM(IIF(IIF(ISNULL(addr.Country, '') = 'US', 1, IIF(ISNULL(addr.Country, '') = 'CA', 2, 3)) IN ( 1, 3 ),
                      COALESCE(addr.Country, ''),
                      '')
                 )
            ) AS foreignCountryName,
       UPPER(TRIM(eor.Corp_Name)) AS payerName,
       UPPER(TRIM(eor.Addr_Line_1)) AS payerAddrLine1,
       UPPER(TRIM(eor.Addr_Line_2)) AS payerAddrLine2,
       UPPER(TRIM(eor.City)) AS payerCity,
       UPPER(TRIM(eor.State)) AS payerState,
       UPPER(TRIM(eor.Zip)) AS payerZip,
       SPACE(1) AS employeeStatusCode,
       UPPER('Bethany Suarez') AS employerContactName,
       '818' AS contactAreaCode,
       '8486022' AS contactTelephoneNumber,
       t.Eor_Employee_Id
INTO #commonfields_T4
FROM #tmp_T4 t
    LEFT JOIN #address_T4 addr
        ON addr.Eor_Employee_Id = t.Eor_Employee_Id
    LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc
        ON loc.Eor_Loan_Out_Corp_Id = t.Eor_Loan_Out_Corp_Id
           AND loc.Is_Deleted = 0
    LEFT JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = t.Eor_Employee_Id
           AND emp.Is_Deleted = 0
    LEFT JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
           AND empm.Is_Deleted = 0
    LEFT JOIN CapsPay.Aa_Eor eor
        ON eor.Eor_Id = t.Eor_Id
           AND eor.Is_Deleted = 0;

IF (@P_Raw_Data = 1)
BEGIN
    SELECT CASE
               WHEN @P_Eor_Id = 1 THEN
                   'CAPS'
               ELSE
                   'PAI'
           END EOR,
           c.Eor_Employee_Id,
           c.recipientLastName AS recipientLastName,
           c.recipientFirstName AS recipientFirstName,
           c.recipientInitial AS recipientInitial,
           c.addrLine1 AS addrLine1,
           c.addrLine2 AS addrLine2,
           c.city AS city,
           c.countryIndicator,
           c.stateOrProvince AS stateOrProvince,
           c.zip AS zip,
           c.foreignProvince AS foreignProvince,
           c.foreignPostalCode AS foreignPostalCode,
           ISNULL(iso.Country_Code, c.foreignCountryName) AS foreignCountryName,
           c.payerName AS payerName,
           c.payerAddrLine1 AS payerAddrLine1,
           c.payerAddrLine2 AS payerAddrLine2,
           c.payerCity AS payerCity,
           c.payerState AS payerState,
           c.payerZip AS payerZip,
           c.employeeStatusCode,
           c.employerContactName AS employerContactName,
           c.contactAreaCode,
           c.contactTelephoneNumber AS contactTelephoneNumber,
           'T4' AS formatType,
           t.pan AS pan,
           t.State AS province,
           t.grossTaxableForCAFIT AS "Wages(CAD)",
           t.incomeTax "incomeTax(CAD)",
           ISNULL(fit.fit, 0.00) AS "FIT(CAD)",
           (t.incomeTax - ISNULL(fit.fit, 0.00)) AS "PIT(CAD)"
    FROM #commonfields_T4 c
        JOIN #taxes_T4 t
            ON t.Eor_Employee_Id = c.Eor_Employee_Id
        LEFT JOIN CapsPay.Sys_Iso_Country iso
            ON c.foreignCountryName = iso.Iso
        LEFT JOIN
        (
            SELECT ps.Eor_Employee_Id,
                   Work_State,
                   SUM(prorated_fit) AS fit
            FROM #gross_ps_T4 fit
                JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ps.Pay_Sheet_Id = fit.Pay_Sheet_Id
                       AND ps.Is_Deleted = 0
            GROUP BY ps.Eor_Employee_Id,
                     Work_State
        ) AS fit
            ON fit.Eor_Employee_Id = c.Eor_Employee_Id
               AND fit.Work_State = t.State
    WHERE NOT (
                  t.grossTaxableForCAFIT = 0
                  AND t.incomeTax = 0
              );
    RETURN;
END;

SELECT CONCAT(
                 'CastCrew_',
                 IIF(DB_NAME(DB_ID()) LIKE '%PROD', 'P', 'T'),
                 'CAPS_',
                 'T4',
                 '_Data_file',
                 IIF(@P_Eor_Id = 1, 1, 2),
                 '_',
                 FORMAT(GETDATE(), 'MMddyyyyHHmm'),
                 '.dat'
             ) AS filename;

SELECT CONCAT(
                 1,
                 SPACE(7),
                 SPACE(3),
                 SPACE(1),
                 REPLICATE(0, 5),
                 SPACE(4),
                 SPACE(9),
                 SPACE(7),
                 SPACE(10),
                 SPACE(8),
                 CONCAT(
                           LEFT(c.recipientLastName, 40),
                           IIF(LEN(c.recipientLastName) < 40, SPACE(40 - LEN(c.recipientLastName)), '')
                       ),
                 CONCAT(
                           LEFT(c.recipientFirstName, 40),
                           IIF(LEN(c.recipientFirstName) < 40, SPACE(40 - LEN(c.recipientFirstName)), '')
                       ),
                 CONCAT(
                           LEFT(c.recipientInitial, 1),
                           IIF(LEN(c.recipientInitial) < 1, SPACE(1 - LEN(c.recipientInitial)), '')
                       ),
                 SPACE(39),
                 CONCAT(LEFT(c.addrLine1, 40), IIF(LEN(c.addrLine1) < 40, SPACE(40 - LEN(c.addrLine1)), '')),
                 IIF(c.addrLine2 = '',
                     SPACE(40),
                     CONCAT(LEFT(c.addrLine2, 40), IIF(LEN(c.addrLine2) < 40, SPACE(40 - LEN(c.addrLine2)), ''))),
                 CONCAT(LEFT(c.city, 40), IIF(LEN(c.city) < 40, SPACE(40 - LEN(c.city)), '')),
                 c.countryIndicator,
                 CONCAT(
                           LEFT(c.stateOrProvince, 2),
                           IIF(LEN(c.stateOrProvince) < 2, SPACE(2 - LEN(c.stateOrProvince)), '')
                       ),
                 CONCAT(LEFT(c.zip, 10), IIF(LEN(c.zip) < 10, SPACE(10 - LEN(c.zip)), '')),
                 CONCAT(
                           LEFT(c.foreignProvince, 23),
                           IIF(LEN(c.foreignProvince) < 23, SPACE(23 - LEN(c.foreignProvince)), '')
                       ),
                 CONCAT(
                           LEFT(c.foreignPostalCode, 15),
                           IIF(LEN(c.foreignPostalCode) < 15, SPACE(15 - LEN(c.foreignPostalCode)), '')
                       ),
                 CONCAT(
                           LEFT(ISNULL(iso.Country_Code, c.foreignCountryName), 40),
                           IIF(LEN(ISNULL(iso.Country_Code, c.foreignCountryName)) < 40,
                               SPACE(40 - LEN(ISNULL(iso.Country_Code, c.foreignCountryName))),
                               '')
                       ),
                 CONCAT(LEFT(c.payerName, 40), IIF(LEN(c.payerName) < 40, SPACE(40 - LEN(c.payerName)), '')),
                 CONCAT(
                           LEFT(c.payerAddrLine1, 40),
                           IIF(LEN(c.payerAddrLine1) < 40, SPACE(40 - LEN(c.payerAddrLine1)), '')
                       ),
                 CONCAT(
                           LEFT(c.payerAddrLine2, 40),
                           IIF(LEN(c.payerAddrLine2) < 40, SPACE(40 - LEN(c.payerAddrLine2)), '')
                       ),
                 CONCAT(LEFT(c.payerCity, 40), IIF(LEN(c.payerCity) < 40, SPACE(40 - LEN(c.payerCity)), '')),
                 1,
                 CONCAT(LEFT(c.payerState, 2), IIF(LEN(c.payerState) < 2, SPACE(2 - LEN(c.payerState)), '')),
                 CONCAT(LEFT(c.payerZip, 10), IIF(LEN(c.payerZip) < 10, SPACE(10 - LEN(c.payerZip)), '')),
                 SPACE(23),
                 SPACE(15),
                 SPACE(40),
                 c.employeeStatusCode,
                 CONCAT(
                           LEFT(c.employerContactName, 22),
                           IIF(LEN(c.employerContactName) < 22, SPACE(22 - LEN(c.employerContactName)), '')
                       ),
                 c.contactAreaCode,
                 CONCAT(
                           LEFT(c.contactTelephoneNumber, 8),
                           IIF(LEN(c.contactTelephoneNumber) < 8, SPACE(8 - LEN(c.contactTelephoneNumber)), '')
                       ),
                 REPLICATE(0, 4),
                 SPACE(1),
                 SPACE(1),
                 SPACE(10),
                 SPACE(1),
                 SPACE(1),
                 SPACE(1),
                 SPACE(1),
                 SPACE(109),
                 CONCAT(LEFT('T4', 5), IIF(LEN('T4') < 5, SPACE(5 - LEN('T4')), '')),
                 CONCAT(LEFT(t.pan, 21), IIF(LEN(t.pan) < 21, SPACE(21 - LEN(t.pan)), '')),
                 CONCAT(LEFT(t.State, 3), IIF(LEN(t.State) < 3, SPACE(3 - LEN(t.State)), '')),
                 REPLICATE(0, 9),
                 'X',
                 'X',
                 SPACE(2),
                 RIGHT(REPLICATE('0', 10) + CAST(CAST(ROUND(t.grossTaxableForCAFIT * 100, 0) AS INT) AS VARCHAR(10)), 10),
                 RIGHT(REPLICATE('0', 10) + CAST(CAST(ROUND(t.incomeTax * 100, 0) AS INT) AS VARCHAR(10)), 10),
                 REPLICATE(0, 10),
                 REPLICATE(0, 10),
                 REPLICATE(0, 10),
                 REPLICATE(0, 10),
                 REPLICATE(0, 10),
                 REPLICATE(0, 10),
                 REPLICATE(0, 10),
                 REPLICATE(0, 10),
                 REPLICATE(0, 10),
                 SPACE(21),
                 REPLICATE(0, 2),
                 REPLICATE(0, 10),
                 REPLICATE(0, 2),
                 REPLICATE(0, 10),
                 REPLICATE(0, 2),
                 REPLICATE(0, 10),
                 REPLICATE(0, 2),
                 REPLICATE(0, 10),
                 REPLICATE(0, 2),
                 REPLICATE(0, 10),
                 REPLICATE(0, 2),
                 REPLICATE(0, 10),
                 REPLICATE(0, 2),
                 REPLICATE(0, 10),
                 REPLICATE(0, 2),
                 REPLICATE(0, 10),
                 REPLICATE(0, 2),
                 REPLICATE(0, 10),
                 REPLICATE(0, 2),
                 REPLICATE(0, 10),
                 REPLICATE(0, 2),
                 REPLICATE(0, 10),
                 REPLICATE(0, 2),
                 REPLICATE(0, 10),
                 SPACE(80),
                 SPACE(5),
                 SPACE(8),
                 SPACE(29),
                 SPACE(29),
                 SPACE(29),
                 SPACE(29),
                 SPACE(120),
                 SPACE(8),
                 SPACE(64),
                 SPACE(1),
                 SPACE(1),
                 REPLICATE(0, 10),
                 REPLICATE(0, 10),
                 1,
                 REPLICATE(0, 6),
                 REPLICATE(0, 6)
             )
FROM #commonfields_T4 c
    JOIN #taxes_T4 t
        ON t.Eor_Employee_Id = c.Eor_Employee_Id
    LEFT JOIN CapsPay.Sys_Iso_Country iso
        ON c.foreignCountryName = iso.Iso
WHERE NOT (
              t.grossTaxableForCAFIT = 0
              AND t.incomeTax = 0
          )
UNION ALL
SELECT CONCAT(
                 3,
                 CONCAT(LEFT('T4', 5), IIF(LEN('T4') < 5, SPACE(5 - LEN('T4')), '')),
                 RIGHT(REPLICATE('0', 13) + CAST(CAST(ROUND(t.grossTaxableForCAFIT * 100, 0) AS BIGINT) AS VARCHAR(13)), 13),
                 RIGHT(REPLICATE('0', 13) + CAST(CAST(ROUND(t.incomeTax * 100, 0) AS BIGINT) AS VARCHAR(13)), 13),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 13),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 CONCAT(LEFT(t.pan, 15), IIF(LEN(t.pan) < 15, SPACE(15 - LEN(t.pan)), '')),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12)
             )
FROM #taxes_T4_total t;

DROP TABLE IF EXISTS #address_T4;
DROP TABLE IF EXISTS #commonfields_T4;
DROP TABLE IF EXISTS #fit_ps_T4;
DROP TABLE IF EXISTS #gross_details_T4;
DROP TABLE IF EXISTS #gross_ps_T4;
DROP TABLE IF EXISTS #latestPermanentAddressId_T4;
DROP TABLE IF EXISTS #taxes_T4;
DROP TABLE IF EXISTS #taxes_by_type_T4;
DROP TABLE IF EXISTS #taxes_province_T4;
DROP TABLE IF EXISTS #taxes_T4_total;
DROP TABLE IF EXISTS #tax_pay_sheets_T4;
DROP TABLE IF EXISTS #manual_fit_dist_T4;
DROP TABLE IF EXISTS #ps_T4;
DROP TABLE IF EXISTS #tax_pay_sheets_T4;
DROP TABLE IF EXISTS #taxes_T4_total;
DROP TABLE IF EXISTS #tmp_T4;