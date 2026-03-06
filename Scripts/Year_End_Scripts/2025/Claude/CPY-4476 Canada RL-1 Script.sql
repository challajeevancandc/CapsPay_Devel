SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @P_Year INT = 2025,
        @P_Eor_Id INT = 3,
        @Us_To_CA_exchange_rate DECIMAL(8, 4) = 1.3978,
        @P_Raw_Data BIT = 1,
        @P_Starting_Slip_Number BIGINT = 32495001;

IF (@P_Year IS NULL)
    RETURN;

	DECLARE @ban varchar(16)= CASE WHEN @P_Eor_Id = 3 THEN '1233568941RS0001' ELSE '1233568909RS0001' END;

DROP TABLE IF EXISTS #paysheets_RL_1;
CREATE TABLE #paysheets_RL_1
(
    Pay_Sheet_Id BIGINT
);

INSERT INTO #paysheets_RL_1
(
    Pay_Sheet_Id
)
SELECT DISTINCT
       a.Pay_Sheet_Id
FROM
(
    SELECT 
           tch.Pay_Sheet_Id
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
        JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
        AND empm.Is_Deleted=0
    WHERE ps.Pay_Year = @P_Year
    AND ps.Is_Deleted=0
          AND ig.Eor_Id = @P_Eor_Id
          AND tcg.Work_State = 'QC'
          AND (emp.Employee_Type_Id != 2)
          AND ig.Is_Sent_To_Accounting = 1
          AND (projloc.Country = 'CA')
          AND empm.Last_Name!='Test'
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
    SELECT 
           tch.Pay_Sheet_Id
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
        JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
        AND empm.Is_Deleted=0
    WHERE ps.Pay_Year = @P_Year
    AND ps.Is_Deleted=0
          AND ig.Eor_Id = @P_Eor_Id
          AND tcg.Work_State = 'QC'
          AND (emp.Employee_Type_Id != 2)
          AND ig.Is_Sent_To_Accounting = 1
          AND (projloc.Country = 'CA')
          AND empm.Last_Name!='Test'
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
) AS a;

DROP TABLE IF EXISTS #tax_timecards_RL_1;
SELECT emp.Eor_Employee_Id,
       tax.Timecard_Header_Id,
       tax.Amount_Calculated_On * @Us_To_CA_exchange_rate AS Amount_Calculated_On,
       tax.Amount * @Us_To_CA_exchange_rate AS Amount
INTO #tax_timecards_RL_1
FROM #paysheets_RL_1 t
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
    JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
    AND empm.Is_Deleted=0
WHERE ps.Pay_Year = @P_Year
      AND ig.Eor_Id = @P_Eor_Id
      AND (emp.Employee_Type_Id != 2)
      AND ig.Is_Sent_To_Accounting = 1
      AND (pt.Tax_Type_Id = 13330)
      AND pt.Country='CA'
      AND empm.Last_Name!='Test'


DROP TABLE IF EXISTS #ps_RL_1;
SELECT DISTINCT
       t.Pay_Sheet_Id,
       ps.Eor_Employee_Id
INTO #ps_RL_1
FROM #paysheets_RL_1 t
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = t.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
           AND ps.Is_Deleted = 0;

DROP TABLE IF EXISTS #gross_details_RL_1;
CREATE TABLE #gross_details_RL_1
(
    Pay_Sheet_Id BIGINT,
    Eor_Employee_Id INT,
    Work_State VARCHAR(50),
    G_Gross DECIMAL(20, 6)
);

DROP TABLE IF EXISTS #gross_ps_RL_1;
CREATE TABLE #gross_ps_RL_1
(
    Pay_Sheet_Id BIGINT,
    Eor_Employee_Id INT,
    Work_State VARCHAR(50),
    G_Gross DECIMAL(20, 6)
);

INSERT INTO #gross_details_RL_1
(
    Pay_Sheet_Id,
    Eor_Employee_Id,
    Work_State,
    G_Gross
)
SELECT t.Pay_Sheet_Id,
       t.Eor_Employee_Id,
       tcg.Work_State,
       tcg.G_Gross
FROM #ps_RL_1 t
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = t.Pay_Sheet_Id
AND tch.Is_Deleted=0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
WHERE projloc.Country = 'CA'
      AND tcg.Is_Taxable = 1
      AND projloc.State = 'QC';

INSERT INTO #gross_details_RL_1
(
    Pay_Sheet_Id,
    Eor_Employee_Id,
    Work_State,
    G_Gross
)
SELECT t.Pay_Sheet_Id,
       t.Eor_Employee_Id,
       tcg.Work_State,
       tcg.Expense_Amount
FROM #ps_RL_1 t
JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = t.Pay_Sheet_Id
AND tch.Is_Deleted=0
    JOIN CapsPay.Tc_Expense tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
WHERE projloc.Country = 'CA'
      AND tcg.Is_Taxable = 1
      AND projloc.State = 'QC';

--INSERT INTO #gross_details_RL_1
--(
--    Pay_Sheet_Id,
--    Eor_Employee_Id,
--    Work_State,
--    G_Gross
--)
--SELECT t.Pay_Sheet_Id,
--       t.Eor_Employee_Id,
--       tcg.Work_State,
--       tcg.Other_Pay_Total_Gross
--FROM #ps_RL_1 t
--    JOIN CapsPay.Tc_Timecard_Header tch
--        ON tch.Pay_Sheet_Id = t.Pay_Sheet_Id
--           AND tch.Is_Deleted = 0
--    JOIN CapsPay.Tc_Other_Pay tcg
--        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
--           AND tcg.Is_Deleted = 0
--    JOIN CapsPay.Cl_Project_Location projloc
--        ON projloc.Project_Location_Id = tch.Project_Location_Id
--           AND projloc.Is_Deleted = 0
--WHERE projloc.Country = 'CA'
--      AND tcg.Is_Taxable = 1
--      AND projloc.State = 'QC';


INSERT INTO #gross_ps_RL_1
(
    Pay_Sheet_Id,
    Eor_Employee_Id,
    Work_State,
    G_Gross
)
SELECT Pay_Sheet_Id,
       Eor_Employee_Id,
       Work_State,
       SUM(G_Gross * @Us_To_CA_exchange_rate)  AS G_Gross
FROM #gross_details_RL_1
GROUP BY Pay_Sheet_Id,
         Eor_Employee_Id,
         Work_State;



DROP TABLE IF EXISTS #taxes_by_type_RL_1;

CREATE TABLE #taxes_by_type_RL_1
(
    Eor_Employee_Id INT,
    Amount_Calculated_On DECIMAL(20, 2),
    Amount DECIMAL(20, 2)
);

INSERT INTO #taxes_by_type_RL_1
(
    Eor_Employee_Id,
    Amount_Calculated_On,
    Amount
)
SELECT a.Eor_Employee_Id,
       SUM(a.Amount_Calculated_On) AS Amount_Calculated_On,
       SUM(a.Amount) AS Amount
FROM
(
    SELECT Eor_Employee_Id,
           0 AS Amount_Calculated_On,
           t.Amount
    FROM #tax_timecards_RL_1 t
    UNION ALL
    SELECT gt.Eor_Employee_Id,
           gt.G_Gross,
           0 AS prorated_fit
    FROM #gross_ps_RL_1 gt
) AS a
GROUP BY a.Eor_Employee_Id

DROP TABLE IF EXISTS #taxes_province_RL_1;

SELECT t.Eor_Employee_Id,
       CASE
           WHEN @P_Eor_Id = 1 THEN
               '808872808RP0002'
           ELSE
               '808871404RP0002'
       END AS pan,
       'QC' AS State,
       SUM(t.Amount_Calculated_On) AS grossTaxableForCAFIT,
       SUM(t.Amount) AS incomeTax
INTO #taxes_province_RL_1
FROM #taxes_by_type_RL_1 t
GROUP BY t.Eor_Employee_Id

DROP TABLE IF EXISTS #tmp_RL_1;
SELECT DISTINCT
       emp.Eor_Id,
       emp.Eor_Employee_Master_Id,
       t.Eor_Employee_Id
INTO #tmp_RL_1
FROM #gross_ps_RL_1 t
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = t.Eor_Employee_Id
        AND emp.Is_Deleted=0

DROP TABLE IF EXISTS #taxes_RL_1;
CREATE TABLE [#taxes_RL_1]
(
    [row_Num] BIGINT,
    [slipNumber] AS (row_Num * 10 + (row_Num % 7)),
    [Eor_Employee_Id] INT NOT NULL,
    [pan] VARCHAR(200),
    [State] VARCHAR(2),
    [grossTaxableForCAFIT] DECIMAL(36, 2),
    [incomeTax] DECIMAL(36, 2)
);

INSERT INTO #taxes_RL_1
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
FROM #taxes_province_RL_1 t
GROUP BY Eor_Employee_Id,
         pan,
         State;

-- When running for EOR 3, offset starting slip by EOR 1's employee count
IF @P_Eor_Id = 3
BEGIN
    DECLARE @eor1_count INT;
    SELECT @eor1_count = COUNT(DISTINCT ps.Eor_Employee_Id)
    FROM CapsPay.Ps_Pay_Sheet ps
        JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id AND ig.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id AND emp.Is_Deleted = 0
        JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id AND tcg.Is_Deleted = 0
        JOIN CapsPay.Cl_Project_Location projloc ON projloc.Project_Location_Id = tcg.Project_Location_Id AND projloc.Is_Deleted = 0
        JOIN CapsPay.Eo_Eor_Employee_Master empm ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id AND empm.Is_Deleted = 0
    WHERE ps.Pay_Year = @P_Year AND ps.Is_Deleted = 0
          AND ig.Eor_Id = 1 AND tcg.Work_State = 'QC'
          AND emp.Employee_Type_Id != 2 AND ig.Is_Sent_To_Accounting = 1
          AND projloc.Country = 'CA' AND empm.Last_Name != 'Test'
          AND NOT EXISTS (
              SELECT 1 FROM CapsPay.Tc_Timecard_Header tcho
                  JOIN CapsPay.Ps_Pay_Sheet pso ON pso.Pay_Sheet_Id = tcho.Pay_Sheet_Id AND pso.Is_Deleted = 0
              WHERE tcho.Is_Deleted = 0 AND tcho.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id AND pso.Pay_Year < @P_Year
          );
    SET @P_Starting_Slip_Number = @P_Starting_Slip_Number + @eor1_count;
END

;WITH numbered AS (
    SELECT row_Num, ROW_NUMBER() OVER (ORDER BY Eor_Employee_Id) AS rn
    FROM #taxes_RL_1
)
UPDATE numbered SET row_Num = @P_Starting_Slip_Number + rn - 1;

DROP TABLE IF EXISTS #taxes_RL_1_total;
CREATE TABLE [#taxes_RL_1_total]
(
    [pan] VARCHAR(200),
    [grossTaxableForCAFIT] DECIMAL(36, 2),
    [incomeTax] DECIMAL(36, 2)
);
INSERT INTO #taxes_RL_1_total
(
    pan,
    grossTaxableForCAFIT,
    incomeTax
)
SELECT t.pan,
       SUM(grossTaxableForCAFIT) AS grossTaxableForCAFIT,
       SUM(incomeTax) AS incomeTax
FROM #taxes_RL_1 t
GROUP BY t.pan;


DROP TABLE IF EXISTS #latestPermanentAddressId_RL_1;
SELECT addr.Eor_Employee_Id,
       addr.Eor_Employee_Address_Id,
       ROW_NUMBER() OVER (ORDER BY addr.Eor_Employee_Address_Id DESC) AS rownum
INTO #latestPermanentAddressId_RL_1
FROM
(SELECT DISTINCT Eor_Employee_Id FROM #tmp_RL_1) AS t
    JOIN CapsPay.Eo_Eor_Employee_Address addr
        ON addr.Eor_Employee_Id = t.Eor_Employee_Id
WHERE addr.Is_Deleted = 0
      AND addr.Is_Latest = 1
      AND addr.Addr_Type = 'P';

DROP TABLE IF EXISTS #address_RL_1;
SELECT DISTINCT
       addr.Eor_Employee_Id,
       addr.Addr_Line_1,
       addr.Addr_Line_2,
       addr.City,
       addr.State,
       addr.Country,
       addr.Zip
INTO #address_RL_1
FROM CapsPay.Eo_Eor_Employee_Address addr
    JOIN #latestPermanentAddressId_RL_1 lpa
        ON lpa.Eor_Employee_Address_Id = addr.Eor_Employee_Address_Id
           AND addr.Is_Deleted = 0;

DROP TABLE IF EXISTS #commonfields_RL_1;

SELECT DISTINCT
       empm.SSN,
       UPPER(TRIM(COALESCE(empm.Last_Name, ''))) AS recipientLastName,
       UPPER(TRIM(COALESCE(empm.First_Name, ''))) AS recipientFirstName,
       UPPER(TRIM(COALESCE(empm.Middle_Initial, ''))) AS recipientInitial,
       UPPER(TRIM(COALESCE(addr.Addr_Line_1, ''))) AS addrLine1,
       UPPER(TRIM(COALESCE(addr.Addr_Line_2, ''))) AS addrLine2,
       UPPER(TRIM(COALESCE(addr.City, ''))) AS city,
       IIF(ISNULL(addr.Country,'') = 'US', 1, IIF(ISNULL(addr.Country,'') = 'CA', 2, 3)) AS countryIndicator,
       UPPER(TRIM(IIF(
                      IIF(ISNULL(addr.Country,'') = 'US', 1, IIF(ISNULL(addr.Country,'') = 'CA', 2, 3)) = 3,
                      '',
                      COALESCE(addr.State, ''))
                 )
            ) AS stateOrProvince,
       UPPER(TRIM(IIF(
                      IIF(ISNULL(addr.Country,'') = 'US', 1, IIF(ISNULL(addr.Country,'') = 'CA', 2, 3)) = 3,
                      '',
                      COALESCE(addr.Zip, ''))
                 )
            ) AS zip,
       UPPER(TRIM(IIF(
                      IIF(ISNULL(addr.Country,'') = 'US', 1, IIF(ISNULL(addr.Country,'') = 'CA', 2, 3)) = 3,
                      COALESCE(addr.State, ''),
                      '')
                 )
            ) AS foreignProvince,
       UPPER(TRIM(IIF(
                      IIF(ISNULL(addr.Country,'') = 'US', 1, IIF(ISNULL(addr.Country,'') = 'CA', 2, 3)) = 3,
                      COALESCE(addr.Zip, ''),
                      '')
                 )
            ) AS foreignPostalCode,
       UPPER(TRIM(IIF(
                      IIF(ISNULL(addr.Country,'') = 'US', 1, IIF(ISNULL(addr.Country,'') = 'CA', 2, 3)) IN ( 1,
                                                                                                                                 3
                                                                                                                               ),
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
INTO #commonfields_RL_1
FROM #tmp_RL_1 t
    LEFT JOIN #address_RL_1 addr
        ON addr.Eor_Employee_Id = t.Eor_Employee_Id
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

	SELECT CONCAT(
                 'CastCrew_',
                 IIF(DB_NAME(DB_ID()) LIKE '%PROD', 'P', 'T'),
                 'CAPS_',
                 'RL-1',
                 '_Data_file',
                 IIF(@P_Eor_Id = 1, 1, 2),
                 '_',
                 FORMAT(GETDATE(), 'MMddyyyyHHmm'),
                 '.xlsx'
             ) AS filename;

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
           'RL-1' AS formatType,
		   t.slipNumber AS taxSlipnumber,
           t.pan AS pan,
           t.State AS province,
           t.grossTaxableForCAFIT AS Wages,
           t.incomeTax incomeTax
    FROM #commonfields_RL_1 c
        JOIN #taxes_RL_1 t
            ON t.Eor_Employee_Id = c.Eor_Employee_Id
        LEFT JOIN CapsPay.Sys_Iso_Country iso
            ON c.foreignCountryName = iso.Iso
            WHERE NOT(t.grossTaxableForCAFIT=0 AND t.incomeTax=0)
    RETURN;
END;

SELECT CONCAT(
                 'CastCrew_',
                 IIF(DB_NAME(DB_ID()) LIKE '%PROD', 'P', 'T'),
                 'CAPS_',
                 'RL-1',
                 '_Data_file',
                 IIF(@P_Eor_Id = 1, 1, 2),
                 '_',
                 FORMAT(GETDATE(), 'MMddyyyyHHmm'),
                 '.dat'
             ) AS filename;

DECLARE @tbl_results table
(
id bigint ,
dt varchar(MAX)
)

INSERT INTO @tbl_results
SELECT t.row_Num,CONCAT(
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
                 CONCAT(LEFT('RL-1', 5), IIF(LEN('RL-1') < 5, SPACE(5 - LEN('RL-1')), '')),
                 RIGHT(REPLICATE('0', 10) + CAST(CAST(ROUND(t.grossTaxableForCAFIT * 100,0) AS INT) AS VARCHAR(10)), 10),
                 REPLICATE(0, 10),
                 REPLICATE(0, 10),
                 REPLICATE(0, 10),
                 RIGHT(REPLICATE('0', 10) + CAST(CAST(ROUND(t.incomeTax * 100,0) AS INT) AS VARCHAR(10)), 10),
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
				 t.slipNumber,
                 CONCAT(LEFT(@ban, 16), IIF(LEN(@ban) < 16, SPACE(16 - LEN(@ban)), '')),
                 SPACE(40),
                 SPACE(40),
                 SPACE(40),
                 SPACE(2),
                 REPLICATE(0, 9),
                 SPACE(8),
                 t.slipNumber,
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
FROM #commonfields_RL_1 c
    JOIN #taxes_RL_1 t
        ON t.Eor_Employee_Id = c.Eor_Employee_Id
        WHERE NOT(t.grossTaxableForCAFIT=0 AND t.incomeTax=0)
ORDER BY t.row_Num

INSERT INTO @tbl_results
SELECT 999999999,CONCAT(
                 3,
                 CONCAT(LEFT('RL-1', 5), IIF(LEN('RL-1') < 5, SPACE(5 - LEN('RL-1')), '')),
                 RIGHT(REPLICATE('0', 12) + CAST(CAST(ROUND(t.grossTaxableForCAFIT * 100,0) AS BIGINT) AS VARCHAR(12)), 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 REPLICATE(0, 12),
                 RIGHT(REPLICATE('0', 12) + CAST(CAST(ROUND(t.incomeTax * 100,0) AS BIGINT) AS VARCHAR(12)), 12),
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
FROM #taxes_RL_1_total t;

SELECT
       tr.dt
FROM @tbl_results AS tr
ORDER BY id

SELECT MAX(row_Num) + 1 AS next_starting_slip_number FROM #taxes_RL_1;

DROP TABLE IF EXISTS #address_RL_1
DROP TABLE IF EXISTS #commonfields_RL_1
DROP TABLE IF EXISTS #gross_details_RL_1
DROP TABLE IF EXISTS #gross_ps_RL_1
DROP TABLE IF EXISTS #latestPermanentAddressId_RL_1
DROP TABLE IF EXISTS #taxes_province_RL_1
DROP TABLE IF EXISTS #taxes_by_type_RL_1
DROP TABLE IF EXISTS #taxes_RL_1
DROP TABLE IF EXISTS #taxes_RL_1_total
DROP TABLE IF EXISTS #tax_timecards_RL_1
DROP TABLE IF EXISTS #ps_RL_1
DROP TABLE IF EXISTS #paysheets_RL_1
DROP TABLE IF EXISTS #tmp_RL_1