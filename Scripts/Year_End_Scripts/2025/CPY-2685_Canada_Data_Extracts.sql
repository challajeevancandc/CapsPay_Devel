SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @P_Year INT = 2025,
        @P_format VARCHAR(10) = 'T4A',
        @P_Eor_Id INT = 1,
        @Us_To_CA_exchange_rate DECIMAL(8, 4) = 1.3978,
        @P_Raw_Data BIT = 1;

IF (@P_Year IS NULL OR @P_format IS NULL)
    RETURN;

IF NOT (
           @P_format = 'T4'
           OR @P_format = 'T4A'
           OR @P_format = 'RL-1'
       )
    RETURN;

DROP TABLE IF EXISTS #tmp_details;
SELECT emp.Eor_Employee_Id,
       emp.Employee_Type_Id,
       pt.Tax_Type_Id,
       tax.Amount_Calculated_On * @Us_To_CA_exchange_rate AS Amount_Calculated_On,
       tax.Amount * @Us_To_CA_exchange_rate AS Amount
INTO #tmp_details
FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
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
      AND ig.Is_Sent_To_Accounting = 1;

DROP TABLE IF EXISTS #taxes_by_type;
SELECT Eor_Employee_Id,
       t.Tax_Type_Id,
       SUM(Amount_Calculated_On) AS Amount_Calculated_On,
       SUM(Amount) AS Amount
INTO #taxes_by_type
FROM #tmp_details t
WHERE EXISTS
(
    SELECT 1
    FROM CapsPay.Pr_Tax_Type pt
    WHERE pt.Tax_Type_Id = t.Tax_Type_Id
          AND
          (
              pt.Country = 'CA'
              OR pt.Tax_Type_Id = 9074
          )
)
GROUP BY Eor_Employee_Id,
         Tax_Type_Id;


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
       SUM(   CASE
                  WHEN pt.State = 'QC'
                       AND @P_format != 'RL-1' THEN
                      0.00
                  ELSE
                      t.Amount
              END
          ) AS incomeTax,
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
INSERT INTO #CAFIT
(
    Eor_Employee_Id,
    grossTaxableForCAFIT,
    incomeTax
)
SELECT t.Eor_Employee_Id,
       SUM(t.Amount_Calculated_On) AS grossTaxableForCAFIT,
       SUM(t.Amount) AS incomeTax
FROM #taxes_by_type t
    JOIN CapsPay.Pr_Tax_Type pt
        ON pt.Tax_Type_Id = t.Tax_Type_Id
WHERE pt.Tax_Type = '80-000-0000-FIT-000'
GROUP BY t.Eor_Employee_Id;


UPDATE t
SET t.incomeTax = t.incomeTax + f.incomeTax
FROM #taxes_province t
    JOIN #CAFIT f
        ON f.Eor_Employee_Id = t.Eor_Employee_Id
WHERE t.rownum = 1
      AND @P_format = 'T4'
      AND @P_Raw_Data = 0;

UPDATE t
SET --t.grossTaxableForCAFIT = f.grossTaxableForCAFIT,
    t.incomeTax = f.incomeTax
FROM #taxes_province t
    JOIN #CAFIT f
        ON f.Eor_Employee_Id = t.Eor_Employee_Id
WHERE t.State = 'QC'
      AND @P_format = 'T4'
      AND @P_Raw_Data = 0;

DROP TABLE IF EXISTS #tmp;
SELECT DISTINCT
       emp.Eor_Id,
       emp.Eor_Employee_Master_Id,
       t.Eor_Employee_Id,
       emp.Eor_Loan_Out_Corp_Id,
       t.Employee_Type_Id
INTO #tmp
FROM #tmp_details t
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = t.Eor_Employee_Id
WHERE EXISTS
(
    SELECT 1
    FROM CapsPay.Pr_Tax_Type pt
    WHERE pt.Tax_Type_Id = t.Tax_Type_Id
          AND
          (
              pt.Country = 'CA'
              OR pt.Tax_Type_Id = 9074
          )
);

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
              @P_format IN ( 'RL-1' )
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
--WHERE (
--          (@P_format in ('RL-1','T4')
--          AND t.State = 'QC')
--          OR (@P_format NOT IN ('RL-1','T4') AND t.State!='QC')
--      )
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
    SELECT c.SSN,
           c.recipientLastName,
           c.recipientFirstName,
           c.recipientInitial,
           c.addrLine1,
           c.addrLine2,
           c.city,
           c.countryIndicator,
           c.stateOrProvince,
           c.zip,
           c.foreignProvince,
           c.foreignPostalCode,
           c.foreignCountryName,
           c.payerName,
           c.payerAddrLine1,
           c.payerAddrLine2,
           c.payerCity,
           c.payerState,
           c.payerZip,
           c.employeeStatusCode,
           c.employerContactName,
           c.contactAreaCode,
           c.contactTelephoneNumber,
           c.Eor_Employee_Id,
           t.State,
           t.grossTaxableForCAFIT,
           t.incomeTax
    FROM #commonfields c
        JOIN
        (
            SELECT Eor_Employee_Id,
                   pan,
                   State,
                   grossTaxableForCAFIT,
                   incomeTax
            FROM #taxes
            UNION ALL
            SELECT Eor_Employee_Id,
                   NULL AS pan,
                   'FIT' AS State,
                   grossTaxableForCAFIT,
                   incomeTax
            FROM #CAFIT
        ) AS t
            ON t.Eor_Employee_Id = c.Eor_Employee_Id
        LEFT JOIN CapsPay.Sys_Iso_Country iso
            ON c.foreignCountryName = iso.Iso
        LEFT JOIN #CAFIT p
            ON p.Eor_Employee_Id = c.Eor_Employee_Id
    ORDER BY c.Eor_Employee_Id,
             CASE
                 WHEN t.State = 'fit' THEN
                     'A'
                 ELSE
                     t.State
             END;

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
                     RIGHT(REPLICATE('0', 13) + CAST(CAST(t.grossTaxableForCAFIT * 100 AS INT) AS VARCHAR(13)), 13),
                     RIGHT(REPLICATE('0', 13) + CAST(CAST(t.incomeTax * 100 AS INT) AS VARCHAR(13)), 13),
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
                     RIGHT(REPLICATE('0', 15) + CAST(CAST(t.incomeTax * 100 AS INT) AS VARCHAR(15)), 15),
                     REPLICATE(0, 15),
                     RIGHT(REPLICATE('0', 15) + CAST(CAST(t.grossTaxableForCAFIT * 100 AS INT) AS VARCHAR(15)), 15),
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
                     RIGHT(REPLICATE('0', 12) + CAST(CAST(t.grossTaxableForCAFIT * 100 AS INT) AS VARCHAR(12)), 12),
                     REPLICATE(0, 12),
                     REPLICATE(0, 12),
                     REPLICATE(0, 12),
                     RIGHT(REPLICATE('0', 12) + CAST(CAST(t.incomeTax * 100 AS INT) AS VARCHAR(12)), 12),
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