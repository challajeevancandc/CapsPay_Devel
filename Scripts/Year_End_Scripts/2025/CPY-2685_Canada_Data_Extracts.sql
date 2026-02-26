SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @P_Year INT = 2025,
        @P_format VARCHAR(10) = 'T4',
        @P_Eor_Id INT = 1,
        @Us_To_CA_exchange_rate DECIMAL(8, 4) = 1.3978,
        @P_Raw_Data BIT = 0;

IF (@P_Year IS NULL OR @P_format IS NULL)
    RETURN;

IF NOT (
           @P_format = 'T4'
           OR @P_format = 'T4A'
           OR @P_format = 'RL-1'
       )
    RETURN;

DROP TABLE IF EXISTS #timecards;
CREATE TABLE #timecards
(
    Timecard_Header_Id BIGINT
);

INSERT INTO #timecards
(
    Timecard_Header_Id
)
SELECT DISTINCT
       tch.Timecard_Header_Id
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
WHERE ps.Pay_Year = @P_Year
      AND ig.Eor_Id = @P_Eor_Id
      AND
      (
          (
              @P_format = 'T4A'
              AND emp.Employee_Type_Id = 2
          )
          OR
          (
              @P_format != 'T4A'
              AND emp.Employee_Type_Id != 2
          )
      )
      AND ig.Is_Sent_To_Accounting = 1
      AND (projloc.Country = 'CA')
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
);

INSERT INTO #timecards
(
    Timecard_Header_Id
)
SELECT DISTINCT
       tch.Timecard_Header_Id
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
WHERE ps.Pay_Year = @P_Year
      AND ig.Eor_Id = @P_Eor_Id
      AND
      (
          (
              @P_format = 'T4A'
              AND emp.Employee_Type_Id = 2
          )
          OR
          (
              @P_format != 'T4A'
              AND emp.Employee_Type_Id != 2
          )
      )
      AND ig.Is_Sent_To_Accounting = 1
      AND (projloc.Country = 'CA')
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
);

DROP TABLE IF EXISTS #tax_timecards;
SELECT emp.Eor_Employee_Id,
       emp.Employee_Type_Id,
       tax.Timecard_Header_Id,
       pt.Tax_Type_Id,
       tax.Amount_Calculated_On * @Us_To_CA_exchange_rate AS Amount_Calculated_On,
       tax.Amount * @Us_To_CA_exchange_rate AS Amount
INTO #tax_timecards
FROM #timecards t
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = t.Timecard_Header_Id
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
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = ig.Client_Id
           AND cl.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
           AND emp.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
           AND empm.Is_Deleted = 0
    JOIN CapsPay.Aa_Employee_Type emptype
        ON emptype.Employee_Type_Id = ps.Employee_Type_Id
           AND emptype.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice inv
        ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
           AND inv.Is_Deleted = 0
WHERE ps.Pay_Year = @P_Year
      AND ig.Eor_Id = @P_Eor_Id
      AND
      (
          (
              @P_format = 'T4A'
              AND emp.Employee_Type_Id = 2
          )
          OR
          (
              @P_format != 'T4A'
              AND emp.Employee_Type_Id != 2
          )
      )
      AND ig.Is_Sent_To_Accounting = 1
      AND
      (
          pt.Country = 'CA'
          OR pt.Tax_Type_Id = 9074
      );



DROP TABLE IF EXISTS #tch;
SELECT DISTINCT
       t.Timecard_Header_Id,
       ps.Eor_Employee_Id,
       ps.Employee_Type_Id
INTO #tch
FROM #timecards t
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = t.Timecard_Header_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
           AND ps.Is_Deleted = 0;

DROP TABLE IF EXISTS #gross_details;
CREATE TABLE #gross_details
(
    Timecard_Header_Id BIGINT,
    Eor_Employee_Id INT,
    Work_State VARCHAR(50),
    G_Gross DECIMAL(20, 6)
);

DROP TABLE IF EXISTS #gross_tch;
CREATE TABLE #gross_tch
(
    Timecard_Header_Id BIGINT,
    Eor_Employee_Id INT,
    Work_State VARCHAR(50),
    G_Gross DECIMAL(20, 6),
    Timecard_Gross DECIMAL(20, 6),
    proration DECIMAL(20, 6),
    Timecard_fit DECIMAL(20, 6),
    prorated_fit DECIMAL(20, 6),
    rownum INT
);

INSERT INTO #gross_details
(
    Timecard_Header_Id,
    Eor_Employee_Id,
    Work_State,
    G_Gross
)
SELECT t.Timecard_Header_Id,
       t.Eor_Employee_Id,
       tcg.Work_State,
       tcg.G_Gross
FROM #tch t
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = t.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
WHERE projloc.Country = 'CA'
      AND tcg.Is_Taxable = 1
      AND tcg.Work_State = projloc.State;

INSERT INTO #gross_details
(
    Timecard_Header_Id,
    Eor_Employee_Id,
    Work_State,
    G_Gross
)
SELECT t.Timecard_Header_Id,
       t.Eor_Employee_Id,
       tcg.Work_State,
       tcg.Expense_Amount
FROM #tch t
    JOIN CapsPay.Tc_Expense tcg
        ON tcg.Timecard_Header_Id = t.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
WHERE projloc.Country = 'CA'
      AND tcg.Is_Taxable = 1
      AND tcg.Work_State = projloc.State;

INSERT INTO #gross_details
(
    Timecard_Header_Id,
    Eor_Employee_Id,
    Work_State,
    G_Gross
)
SELECT t.Timecard_Header_Id,
       t.Eor_Employee_Id,
       tcg.Work_State,
       tcg.Other_Pay_Total_Gross
FROM #tch t
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = t.Timecard_Header_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Other_Pay tcg
        ON tcg.Timecard_Header_Id = t.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tch.Project_Location_Id
           AND projloc.Is_Deleted = 0
WHERE projloc.Country = 'CA'
      AND tcg.Is_Taxable = 1
      AND tcg.Work_State = projloc.State;


INSERT INTO #gross_tch
(
    Timecard_Header_Id,
    Eor_Employee_Id,
    Work_State,
    G_Gross
)
SELECT Timecard_Header_Id,
       Eor_Employee_Id,
       Work_State,
       SUM(G_Gross) * @Us_To_CA_exchange_rate AS G_Gross
FROM #gross_details
GROUP BY Timecard_Header_Id,
         Eor_Employee_Id,
         Work_State;

UPDATE g
SET g.rownum = a.rownum
FROM #gross_tch g
    JOIN
    (
        SELECT gt.Timecard_Header_Id,
               gt.Work_State,
               ROW_NUMBER() OVER (PARTITION BY Timecard_Header_Id ORDER BY Work_State) AS rownum
        FROM #gross_tch gt
    ) AS a
        ON a.Timecard_Header_Id = g.Timecard_Header_Id
           AND a.Work_State = g.Work_State;

DROP TABLE IF EXISTS #timecard_gross;
CREATE TABLE #timecard_gross
(
    Timecard_Header_Id BIGINT,
    G_Gross DECIMAL(20, 6)
);

INSERT INTO #timecard_gross
(
    Timecard_Header_Id,
    G_Gross
)
SELECT gt.Timecard_Header_Id,
       SUM(gt.G_Gross) AS G_Gross
FROM #gross_tch gt
GROUP BY gt.Timecard_Header_Id;

UPDATE g
SET g.Timecard_Gross = tg.G_Gross
FROM #gross_tch g
    JOIN #timecard_gross tg
        ON tg.Timecard_Header_Id = g.Timecard_Header_Id;

UPDATE g
SET g.proration = IIF(ISNULL(Timecard_Gross, 0.00) = 0.00,
                      0.00,
                      CONVERT(DECIMAL(20, 2), g.G_Gross) / CONVERT(DECIMAL(20, 2), Timecard_Gross))
FROM #gross_tch g;

DROP TABLE IF EXISTS #fit_tch;
CREATE TABLE #fit_tch
(
    Timecard_Header_Id BIGINT,
    fit DECIMAL(20, 6)
);

INSERT INTO #fit_tch
(
    Timecard_Header_Id,
    fit
)
SELECT t.Timecard_Header_Id,
       SUM(t.Amount) AS fit
FROM #tax_timecards t
WHERE t.Tax_Type_Id = 13319
GROUP BY t.Timecard_Header_Id;

UPDATE g
SET g.Timecard_fit = tg.fit
FROM #gross_tch g
    JOIN #fit_tch tg
        ON tg.Timecard_Header_Id = g.Timecard_Header_Id;

UPDATE g
SET g.prorated_fit = CONVERT(DECIMAL(20, 2), proration * g.Timecard_fit)
FROM #gross_tch g;

UPDATE g
SET g.prorated_fit = g.prorated_fit - a.diff
FROM #gross_tch g
    JOIN
    (
        SELECT n.Timecard_Header_Id,
               SUM(n.prorated_fit) - n.Timecard_fit AS diff
        FROM #gross_tch o
            JOIN #gross_tch n
                ON n.Timecard_Header_Id = o.Timecard_Header_Id
                   AND n.Work_State = o.Work_State
        GROUP BY n.Timecard_Header_Id,
                 n.Timecard_fit
    ) AS a
        ON a.Timecard_Header_Id = g.Timecard_Header_Id
           AND g.rownum = 1;

DROP TABLE IF EXISTS #taxes_by_type;

CREATE TABLE #taxes_by_type
(
    Eor_Employee_Id INT,
    Tax_Type_Id INT,
    Amount_Calculated_On DECIMAL(20, 2),
    Amount DECIMAL(20, 2)
);

INSERT INTO #taxes_by_type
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
           Amount_Calculated_On AS Amount_Calculated_On,
           CASE
               WHEN @P_Raw_Data = 0 THEN
                   CASE
                       WHEN t.Tax_Type_Id = 13330
                            AND @P_format != 'RL-1' THEN
                           0.00
                       ELSE
                           t.Amount
                   END
               ELSE
                   t.Amount
           END AS Amount
    FROM #tax_timecards t
    UNION ALL
    SELECT gt.Eor_Employee_Id,
           pt.Tax_Type_Id,
           CASE
               WHEN gt.prorated_fit IS NULL THEN
                   gt.Timecard_Gross
               ELSE
                   0
           END,
           ISNULL(gt.prorated_fit, 0.00) AS prorated_fit
    FROM #gross_tch gt
        JOIN CapsPay.Pr_Tax_Type pt
            ON gt.Work_State = pt.State
               AND pt.Country = 'CA'
    WHERE @P_Raw_Data = 0
          AND @P_format != 'RL-1'
) AS a
GROUP BY a.Eor_Employee_Id,
         a.Tax_Type_Id;

DROP TABLE IF EXISTS #taxes_province;

SELECT t.Eor_Employee_Id,
       CASE
           WHEN @P_format != 'T4A' THEN
               CASE
                   WHEN @P_Eor_Id = 1 THEN
                       '808872808RP0002'
                   ELSE
                       '808871404RP0002'
               END
           ELSE
               CASE
                   WHEN @P_Eor_Id = 1 THEN
                       '808872808RP0001'
                   ELSE
                       '808871404RP0001'
               END
       END AS pan,
       pt.State,
       SUM(t.Amount_Calculated_On) AS grossTaxableForCAFIT,
       SUM(t.Amount) AS incomeTax,
       ROW_NUMBER() OVER (PARTITION BY t.Eor_Employee_Id ORDER BY pt.State) AS rownum
INTO #taxes_province
FROM #taxes_by_type t
    JOIN CapsPay.Pr_Tax_Type pt
        ON pt.Tax_Type_Id = t.Tax_Type_Id
WHERE pt.Tax_Type != '80-000-0000-FIT-000'
GROUP BY t.Eor_Employee_Id,
         pt.State;


DROP TABLE IF EXISTS #CAFIT;
CREATE TABLE #CAFIT
(
    Eor_Employee_Id INT,
    [grossTaxableForCAFIT] DECIMAL(36, 2),
    [incomeTax] DECIMAL(36, 2)
);

DROP TABLE IF EXISTS #tmp;
SELECT DISTINCT
       emp.Eor_Id,
       emp.Eor_Employee_Master_Id,
       t.Eor_Employee_Id,
       emp.Eor_Loan_Out_Corp_Id,
       emp.Employee_Type_Id
INTO #tmp
FROM #gross_tch t
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = t.Eor_Employee_Id;

DROP TABLE IF EXISTS #taxes;
CREATE TABLE [#taxes]
(
    [Eor_Employee_Id] INT NOT NULL,
    [pan] VARCHAR(200),
    [State] VARCHAR(2),
    [grossTaxableForCAFIT] DECIMAL(36, 2),
    [incomeTax] DECIMAL(36, 2)
);

INSERT INTO #taxes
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
FROM #taxes_province t
WHERE (
          (
              @P_format = 'RL-1'
              AND t.State = 'QC'
          )
          OR (@P_format != 'RL-1')
      )
GROUP BY Eor_Employee_Id,
         pan,
         State;

DROP TABLE IF EXISTS #taxes_total;
CREATE TABLE [#taxes_total]
(
    [pan] VARCHAR(200),
    [grossTaxableForCAFIT] DECIMAL(36, 2),
    [incomeTax] DECIMAL(36, 2)
);
INSERT INTO #taxes_total
(
    pan,
    grossTaxableForCAFIT,
    incomeTax
)
SELECT t.pan,
       SUM(grossTaxableForCAFIT) AS grossTaxableForCAFIT,
       SUM(incomeTax) AS incomeTax
FROM #taxes t
GROUP BY t.pan;


DROP TABLE IF EXISTS #latestPermanentAddressId;
SELECT addr.Eor_Employee_Id,
       addr.Eor_Employee_Address_Id,
       ROW_NUMBER() OVER (ORDER BY addr.Eor_Employee_Address_Id DESC) AS rownum
INTO #latestPermanentAddressId
FROM
(SELECT DISTINCT Eor_Employee_Id FROM #tmp) AS t
    JOIN CapsPay.Eo_Eor_Employee_Address addr
        ON addr.Eor_Employee_Id = t.Eor_Employee_Id
WHERE addr.Is_Deleted = 0
      AND addr.Is_Latest = 1
      AND addr.Addr_Type = 'P';

DROP TABLE IF EXISTS #address;
SELECT DISTINCT
       addr.Eor_Employee_Id,
       addr.Addr_Line_1,
       addr.Addr_Line_2,
       addr.City,
       addr.State,
       addr.Country,
       addr.Zip
INTO #address
FROM CapsPay.Eo_Eor_Employee_Address addr
    JOIN #latestPermanentAddressId lpa
        ON lpa.Eor_Employee_Address_Id = addr.Eor_Employee_Address_Id
           AND addr.Is_Deleted = 0;

DROP TABLE IF EXISTS #commonfields;

SELECT DISTINCT
       empm.SSN,
       UPPER(TRIM(COALESCE(IIF(@P_format = 'T4A', loc.Corp_Name, empm.Last_Name), ''))) AS recipientLastName,
       UPPER(TRIM(COALESCE(IIF(@P_format = 'T4A', '', empm.First_Name), ''))) AS recipientFirstName,
       UPPER(TRIM(COALESCE(IIF(@P_format = 'T4A', '', empm.Middle_Initial), ''))) AS recipientInitial,
       UPPER(TRIM(COALESCE(loc.Addr_Line_1, addr.Addr_Line_1, ''))) AS addrLine1,
       UPPER(TRIM(COALESCE(loc.Addr_Line_2, addr.Addr_Line_2, ''))) AS addrLine2,
       UPPER(TRIM(COALESCE(loc.City, addr.City, ''))) AS city,
       IIF(ISNULL(loc.Country, addr.Country) = 'US', 1, IIF(ISNULL(loc.Country, addr.Country) = 'CA', 2, 3)) AS countryIndicator,
       UPPER(TRIM(IIF(
                      IIF(ISNULL(loc.Country, addr.Country) = 'US', 1, IIF(ISNULL(loc.Country, addr.Country) = 'CA', 2, 3)) = 3,
                      '',
                      COALESCE(loc.State, addr.State, ''))
                 )
            ) AS stateOrProvince,
       UPPER(TRIM(IIF(
                      IIF(ISNULL(loc.Country, addr.Country) = 'US', 1, IIF(ISNULL(loc.Country, addr.Country) = 'CA', 2, 3)) = 3,
                      '',
                      COALESCE(loc.Zip, addr.Zip, ''))
                 )
            ) AS zip,
       UPPER(TRIM(IIF(
                      IIF(ISNULL(loc.Country, addr.Country) = 'US', 1, IIF(ISNULL(loc.Country, addr.Country) = 'CA', 2, 3)) = 3,
                      COALESCE(loc.State, addr.State, ''),
                      '')
                 )
            ) AS foreignProvince,
       UPPER(TRIM(IIF(
                      IIF(ISNULL(loc.Country, addr.Country) = 'US', 1, IIF(ISNULL(loc.Country, addr.Country) = 'CA', 2, 3)) = 3,
                      COALESCE(loc.Zip, addr.Zip, ''),
                      '')
                 )
            ) AS foreignPostalCode,
       UPPER(TRIM(IIF(
                      IIF(ISNULL(loc.Country, addr.Country) = 'US', 1, IIF(ISNULL(loc.Country, addr.Country) = 'CA', 2, 3)) IN ( 1,
                                                                                                                                 3
                                                                                                                               ),
                      COALESCE(loc.Country, addr.Country, ''),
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
INTO #commonfields
FROM #tmp t
    LEFT JOIN #address addr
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
    SELECT c.Eor_Employee_Id,
                     CONCAT(
                               LEFT(c.recipientLastName, 40),
                               IIF(LEN(c.recipientLastName) < 40, SPACE(40 - LEN(c.recipientLastName)), '')
                           ) AS recipientLastName,
                     CONCAT(
                               LEFT(c.recipientFirstName, 40),
                               IIF(LEN(c.recipientFirstName) < 40, SPACE(40 - LEN(c.recipientFirstName)), '')
                           ) AS recipientFirstName,
                     CONCAT(
                               LEFT(c.recipientInitial, 1),
                               IIF(LEN(c.recipientInitial) < 1, SPACE(1 - LEN(c.recipientInitial)), '')
                           ) AS recipientInitial,   
                     CONCAT(LEFT(c.addrLine1, 40), IIF(LEN(c.addrLine1) < 40, SPACE(40 - LEN(c.addrLine1)), '')) AS addrLine1,
                     IIF(c.addrLine2 = '',
                         SPACE(40),
                         CONCAT(LEFT(c.addrLine2, 40), IIF(LEN(c.addrLine2) < 40, SPACE(40 - LEN(c.addrLine2)), ''))) AS addrLine2,
                     CONCAT(LEFT(c.city, 40), IIF(LEN(c.city) < 40, SPACE(40 - LEN(c.city)), '')) AS city,
                     c.countryIndicator,
                     CONCAT(
                               LEFT(c.stateOrProvince, 2),
                               IIF(LEN(c.stateOrProvince) < 2, SPACE(2 - LEN(c.stateOrProvince)), '')
                           ) AS stateOrProvince,
                     CONCAT(LEFT(c.zip, 10), IIF(LEN(c.zip) < 10, SPACE(10 - LEN(c.zip)), '')) AS zip,
                     CONCAT(
                               LEFT(c.foreignProvince, 23),
                               IIF(LEN(c.foreignProvince) < 23, SPACE(23 - LEN(c.foreignProvince)), '')
                           ) AS foreignProvince,
                     CONCAT(
                               LEFT(c.foreignPostalCode, 15),
                               IIF(LEN(c.foreignPostalCode) < 15, SPACE(15 - LEN(c.foreignPostalCode)), '')
                           ) AS foreignPostalCode,
                     CONCAT(
                               LEFT(ISNULL(iso.Country_Code, c.foreignCountryName), 40),
                               IIF(LEN(ISNULL(iso.Country_Code, c.foreignCountryName)) < 40,
                                   SPACE(40 - LEN(ISNULL(iso.Country_Code, c.foreignCountryName))),
                                   '')
                           ) AS foreignCountryName,
                     CONCAT(LEFT(c.payerName, 40), IIF(LEN(c.payerName) < 40, SPACE(40 - LEN(c.payerName)), '')) AS payerName,
                     CONCAT(
                               LEFT(c.payerAddrLine1, 40),
                               IIF(LEN(c.payerAddrLine1) < 40, SPACE(40 - LEN(c.payerAddrLine1)), '')
                           ) AS payerAddrLine1,
                     CONCAT(
                               LEFT(c.payerAddrLine2, 40),
                               IIF(LEN(c.payerAddrLine2) < 40, SPACE(40 - LEN(c.payerAddrLine2)), '')
                           ) AS payerAddrLine2,
                     CONCAT(LEFT(c.payerCity, 40), IIF(LEN(c.payerCity) < 40, SPACE(40 - LEN(c.payerCity)), '')) AS payerCity,
                     CONCAT(LEFT(c.payerState, 2), IIF(LEN(c.payerState) < 2, SPACE(2 - LEN(c.payerState)), '')) AS payerState,
                     CONCAT(LEFT(c.payerZip, 10), IIF(LEN(c.payerZip) < 10, SPACE(10 - LEN(c.payerZip)), '')) AS payerZip,
                     c.employeeStatusCode,
                     CONCAT(
                               LEFT(c.employerContactName, 22),
                               IIF(LEN(c.employerContactName) < 22, SPACE(22 - LEN(c.employerContactName)), '')
                           ) AS employerContactName,
                     c.contactAreaCode,
                     CONCAT(
                               LEFT(c.contactTelephoneNumber, 8),
                               IIF(LEN(c.contactTelephoneNumber) < 8, SPACE(8 - LEN(c.contactTelephoneNumber)), '')
                           ) AS contactTelephoneNumber,
                     CONCAT(LEFT(@P_format, 5), IIF(LEN(@P_format) < 5, SPACE(5 - LEN(@P_format)), '')) AS formatType,
                     CONCAT(LEFT(t.pan, 21), IIF(LEN(t.pan) < 21, SPACE(21 - LEN(t.pan)), '')) AS pan,
                     CONCAT(LEFT(t.State, 3), IIF(LEN(t.State) < 3, SPACE(3 - LEN(t.State)), '')) AS province,
                     RIGHT(REPLICATE('0', 10) + CAST(CAST(t.grossTaxableForCAFIT * 100 AS INT) AS VARCHAR(10)), 10) AS Wages,
                     RIGHT(REPLICATE('0', 10) + CAST(CAST(t.incomeTax * 100 AS INT) AS VARCHAR(10)), 10) incomeTax
    FROM #commonfields c
        JOIN #taxes t
            ON t.Eor_Employee_Id = c.Eor_Employee_Id
        LEFT JOIN CapsPay.Sys_Iso_Country iso
            ON c.foreignCountryName = iso.Iso
    RETURN;
END;

SELECT CONCAT(
                 'CastCrew_',
                 IIF(DB_NAME(DB_ID()) LIKE '%PROD', 'P', 'T'),
                 'CAPS_',
                 @P_format,
                 '_Data_file',
                 IIF(@P_Eor_Id = 1, 1, 2),
                 '_',
                 FORMAT(GETDATE(), 'MMddyyyyHHmm'),
                 '.dat'
             ) AS filename;

IF (@P_format = 'T4')
BEGIN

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
                     CONCAT(LEFT(@P_format, 5), IIF(LEN(@P_format) < 5, SPACE(5 - LEN(@P_format)), '')),
                     CONCAT(LEFT(t.pan, 21), IIF(LEN(t.pan) < 21, SPACE(21 - LEN(t.pan)), '')),
                     CONCAT(LEFT(t.State, 3), IIF(LEN(t.State) < 3, SPACE(3 - LEN(t.State)), '')),
                     REPLICATE(0, 9),
                     'X',
                     'X',
                     SPACE(2),
                     RIGHT(REPLICATE('0', 10) + CAST(CAST(t.grossTaxableForCAFIT * 100 AS INT) AS VARCHAR(10)), 10),
                     RIGHT(REPLICATE('0', 10) + CAST(CAST(t.incomeTax * 100 AS INT) AS VARCHAR(10)), 10),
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
    FROM #commonfields c
        JOIN #taxes t
            ON t.Eor_Employee_Id = c.Eor_Employee_Id
        LEFT JOIN CapsPay.Sys_Iso_Country iso
            ON c.foreignCountryName = iso.Iso
    UNION ALL
    SELECT CONCAT(
                     3,
                     CONCAT(LEFT(@P_format, 5), IIF(LEN(@P_format) < 5, SPACE(5 - LEN(@P_format)), '')),
                     RIGHT(REPLICATE('0', 13) + CAST(CAST(t.grossTaxableForCAFIT * 100 AS BIGINT) AS VARCHAR(13)), 13),
                     RIGHT(REPLICATE('0', 13) + CAST(CAST(t.incomeTax * 100 AS BIGINT) AS VARCHAR(13)), 13),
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
    FROM #taxes_total t;
END;
ELSE IF (@P_format = 'T4A')
BEGIN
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
                               LEFT(c.foreignCountryName, 40),
                               IIF(LEN(c.foreignCountryName) < 40, SPACE(40 - LEN(c.foreignCountryName)), '')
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
                     'B',
                     SPACE(1),
                     SPACE(1),
                     SPACE(109),
                     CONCAT(LEFT(@P_format, 5), IIF(LEN(@P_format) < 5, SPACE(5 - LEN(@P_format)), '')),
                     REPLICATE(0, 11),
                     REPLICATE(0, 11),
                     REPLICATE(0, 11),
                     RIGHT(REPLICATE('0', 11) + CAST(CAST(t.incomeTax * 100 AS INT) AS VARCHAR(11)), 11),
                     REPLICATE(0, 11),
                     RIGHT(REPLICATE('0', 11) + CAST(CAST(t.grossTaxableForCAFIT * 100 AS INT) AS VARCHAR(11)), 11),
                     REPLICATE(0, 9),
                     IIF(c.payerName = 'CAPS', '808872808RP0001', '808871404RP0001'),
                     CONCAT(LEFT(t.pan, 15), IIF(LEN(t.pan) < 15, SPACE(15 - LEN(t.pan)), '')),
                     CONCAT(LEFT(c.payerName, 40), IIF(LEN(c.payerName) < 40, SPACE(40 - LEN(c.payerName)), '')),
                     REPLICATE(0, 3),
                     REPLICATE(0, 11),
                     REPLICATE(0, 3),
                     REPLICATE(0, 11),
                     REPLICATE(0, 3),
                     REPLICATE(0, 11),
                     REPLICATE(0, 3),
                     REPLICATE(0, 11),
                     REPLICATE(0, 3),
                     REPLICATE(0, 11),
                     REPLICATE(0, 3),
                     REPLICATE(0, 11),
                     REPLICATE(0, 3),
                     REPLICATE(0, 11),
                     REPLICATE(0, 3),
                     REPLICATE(0, 11),
                     REPLICATE(0, 3),
                     REPLICATE(0, 11),
                     REPLICATE(0, 3),
                     REPLICATE(0, 11),
                     REPLICATE(0, 3),
                     REPLICATE(0, 11),
                     REPLICATE(0, 3),
                     REPLICATE(0, 11),
                     SPACE(6),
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
                     1
                 )
    FROM #commonfields c
        JOIN #taxes t
            ON t.Eor_Employee_Id = c.Eor_Employee_Id
    UNION ALL
    SELECT CONCAT(
                     3,
                     CONCAT(LEFT(@P_format, 5), IIF(LEN(@P_format) < 5, SPACE(5 - LEN(@P_format)), '')),
                     REPLICATE(0, 15),
                     REPLICATE(0, 15),
                     REPLICATE(0, 15),
                     RIGHT(REPLICATE('0', 15) + CAST(CAST(t.incomeTax * 100 AS BIGINT) AS VARCHAR(15)), 15),
                     REPLICATE(0, 15),
                     RIGHT(REPLICATE('0', 15) + CAST(CAST(t.grossTaxableForCAFIT * 100 AS BIGINT) AS VARCHAR(15)), 15),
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
                     SPACE(661),
                     SPACE(350)
                 )
    FROM #taxes_total t;
END;
ELSE IF (@P_format = 'RL-1')
BEGIN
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
                               LEFT(c.foreignCountryName, 40),
                               IIF(LEN(c.foreignCountryName) < 40, SPACE(40 - LEN(c.foreignCountryName)), '')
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
                     CONCAT(LEFT(@P_format, 5), IIF(LEN(@P_format) < 5, SPACE(5 - LEN(@P_format)), '')),
                     RIGHT(REPLICATE('0', 10) + CAST(CAST(t.grossTaxableForCAFIT * 100 AS INT) AS VARCHAR(10)), 10),
                     REPLICATE(0, 10),
                     REPLICATE(0, 10),
                     REPLICATE(0, 10),
                     RIGHT(REPLICATE('0', 10) + CAST(CAST(t.incomeTax * 100 AS INT) AS VARCHAR(10)), 10),
                     REPLICATE(0, 10),
                     REPLICATE(0, 10),
                     REPLICATE(0, 10),
                     REPLICATE(0, 10),
                     REPLICATE(0, 10),
                     REPLICATE(0, 10),
                     REPLICATE(0, 10),
                     REPLICATE(0, 10),
                     REPLICATE(0, 10),
                     REPLICATE(0, 10),
                     REPLICATE(0, 10),
                     REPLICATE(0, 10),
                     REPLICATE(0, 10),
                     REPLICATE(0, 10),
                     REPLICATE(0, 10),
                     REPLICATE(0, 10),
                     REPLICATE(0, 9),
                     SPACE(9),
                     SPACE(9),
                     CONCAT(LEFT(t.pan, 16), IIF(LEN(t.pan) < 16, SPACE(16 - LEN(t.pan)), '')),
                     SPACE(40),
                     SPACE(40),
                     SPACE(40),
                     SPACE(2),
                     REPLICATE(0, 9),
                     SPACE(8),
                     SPACE(9),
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
                     REPLICATE(0, 10),
                     REPLICATE(0, 10),
                     SPACE(5),
                     REPLICATE(0, 11),
                     SPACE(5),
                     REPLICATE(0, 11),
                     SPACE(5),
                     REPLICATE(0, 11),
                     SPACE(5),
                     REPLICATE(0, 11),
                     SPACE(272)
                 )
    FROM #commonfields c
        JOIN #taxes t
            ON t.Eor_Employee_Id = c.Eor_Employee_Id
    UNION ALL
    SELECT CONCAT(
                     3,
                     CONCAT(LEFT(@P_format, 5), IIF(LEN(@P_format) < 5, SPACE(5 - LEN(@P_format)), '')),
                     RIGHT(REPLICATE('0', 12) + CAST(CAST(t.grossTaxableForCAFIT * 100 AS BIGINT) AS VARCHAR(12)), 12),
                     REPLICATE(0, 12),
                     REPLICATE(0, 12),
                     REPLICATE(0, 12),
                     RIGHT(REPLICATE('0', 12) + CAST(CAST(t.incomeTax * 100 AS BIGINT) AS VARCHAR(12)), 12),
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
                     REPLICATE(0, 12),
                     REPLICATE(0, 12),
                     REPLICATE(0, 12),
                     REPLICATE(0, 12),
                     REPLICATE(0, 16),
                     REPLICATE(0, 12),
                     REPLICATE(0, 12),
                     REPLICATE(0, 12),
                     REPLICATE(0, 12),
                     REPLICATE(0, 12),
                     REPLICATE(0, 12),
                     REPLICATE(0, 12),
                     SPACE(842)
                 )
    FROM #taxes_total t;

END;