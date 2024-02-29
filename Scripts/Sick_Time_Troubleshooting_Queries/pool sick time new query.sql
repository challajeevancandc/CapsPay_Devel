SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @holdReleaseOn DATE = '01/01/2024';
DECLARE @enddate DATE = '02/05/2024';
DECLARE @sicktimeruleid INT = 1;
DECLARE @eoremployeeid INT;
DECLARE @clientsicktimepoolid INT = 5;

DROP TABLE IF EXISTS #Sick_Time_Accrual_Rule_H;
SELECT *
INTO #Sick_Time_Accrual_Rule_H
FROM HIST.Pool_Sick_Time_Accrual_Rule
WHERE Sick_Time_Rule_Id = @sicktimeruleid
      AND Client_Sick_Time_Pool_Id = @clientsicktimepoolid
      AND Valid_To = '2024-01-05 19:52:11.1171888';

DROP TABLE IF EXISTS #Sick_Time_Accrual_Rule_C;
SELECT *
INTO #Sick_Time_Accrual_Rule_C
FROM CapsPay.Pool_Sick_Time_Accrual_Rule
WHERE Sick_Time_Rule_Id = @sicktimeruleid
      AND Is_Deleted = 0
      AND Client_Sick_Time_Pool_Id = @clientsicktimepoolid;

DROP TABLE IF EXISTS #test_sick_data;
SELECT DISTINCT
       sp.*
INTO #test_sick_data
FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
WHERE sp.is_deleted = 0
      AND sp.rule_id = @sicktimeruleid
      AND NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Pool_Employee_Sick_Time_Accrual pesr
    WHERE sp.Eor_Employee_Id = pesr.Eor_Employee_Id
          AND sp.Client_Sick_Time_Pool_Id = pesr.Client_Sick_Time_Pool_Id
          AND sp.rule_id = pesr.Sick_Time_Rule_Id
          AND pesr.Is_Deleted = 0
          AND pesr.Is_Apply_Sick_Time = 1
);

DROP TABLE IF EXISTS #tempsickhourdetails_H;

SELECT ps.Eor_Employee_Id,
       t.Client_Sick_Time_Pool_Id,
       psr.Sick_Time_Rule_Id,
       tcg.Timecard_Gross_Id,
       ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY t.Client_Sick_Time_Pool_Id,
                                                           ps.Eor_Employee_Id,
                                                           psr.Sick_Time_Rule_Id
                                              ORDER BY tcg.Work_End_Date
                                             ),
                 tcg.Work_Start_Date
             ) AS Previous_Work_End_Date,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       ps.Pay_Date,
       DATEDIFF(
                   DAY,
                   ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY t.Client_Sick_Time_Pool_Id,
                                                                       ps.Eor_Employee_Id,
                                                                       psr.Sick_Time_Rule_Id
                                                          ORDER BY tcg.Work_End_Date
                                                         ),
                             tcg.Work_Start_Date
                         ),
                   tcg.Work_Start_Date
               ) AS Days_Gap,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalWorkedHours,
       CONVERT(
                  DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          IIF((tcg.Sick_Time_Hours * psr.Accrual_Rate) = 0,
                              0,
                              IIF(psr.Accrual_Min_Hours > 0,
                                  (tcg.Sick_Time_Hours * psr.Accrual_Rate) / psr.Accrual_Min_Hours,
                                  0))
                      ELSE
                          0
                  END
              ) AS totalAccruedHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND ISNULL(pt.Is_Sick_Pay, 0) = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalSickTakenHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalPrevWorkedHours,
       CONVERT(
                  DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          IIF((tcg.Sick_Time_Hours * psr.Accrual_Rate) = 0,
                              0,
                              IIF(psr.Accrual_Min_Hours > 0,
                                  (tcg.Sick_Time_Hours * psr.Accrual_Rate) / psr.Accrual_Min_Hours,
                                  0))
                      ELSE
                          0
                  END
              ) AS totalPrevAccruedHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND ISNULL(pt.Is_Sick_Pay, 0) = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalPrevSickTakenHours,
       CONVERT(DECIMAL(18, 6), 0) AS PYC,
       CONVERT(DECIMAL(18, 6), 0) AS modifiedAccruedHours,
       tcg.G_Hours AS workedhours,
       0 AS rehire,
       CONVERT(DATE, NULL) AS rehireDate,
       CONVERT(BIT, 0) AS isDeleted,
       IIF(YEAR(tcg.Work_Start_Date) < YEAR(GETDATE()), 0, 1) AS isCurrentYear,
       psr.Front_Load_All_Employees
INTO #tempsickhourdetails_H
FROM #test_sick_data t
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Eor_Employee_Id = t.Eor_Employee_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
           AND t.Work_State = tcg.Work_State
    JOIN CapsPay.Pr_Pay_Type pt
        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
           AND pt.Is_Deleted = 0
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = ig.Client_Id
           AND cl.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND cl.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
    JOIN #Sick_Time_Accrual_Rule_H psr
        ON psr.Sick_Time_Rule_Id = t.rule_id
           AND psr.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND psr.Is_Deleted = 0
           AND psr.Is_Active = 1
           AND psr.Effective_Date <= tcg.Work_Start_Date
WHERE /*tch.Is_Sick_Time_Processed=1
      AND*/
    ig.Is_Sent_To_Accounting = 1
    AND
    (
        pt.Is_Sicktime_Accrual = 1
        OR pt.Is_Sick_Pay = 1
    )
    AND
    (
        @holdReleaseOn IS NULL
        OR ig.Hold_Release_On < @holdReleaseOn
    );


UPDATE t
SET t.rehireDate = Work_Start_Date,
    t.rehire = 1
FROM #tempsickhourdetails_H t
    JOIN #Sick_Time_Accrual_Rule_H sr
        ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND sr.Is_Carry_On_Rehire = 1
           AND sr.Rehired_Days > 0
           AND Days_Gap > sr.Rehired_Days;

DROP TABLE IF EXISTS #rehiredate_H;
SELECT t.Client_Sick_Time_Pool_Id,
       t.Eor_Employee_Id,
       t.Sick_Time_Rule_Id,
       MAX(t.rehireDate) AS rehireDate
INTO #rehiredate_H
FROM #tempsickhourdetails_H t
WHERE t.rehire = 1
GROUP BY t.Client_Sick_Time_Pool_Id,
         t.Eor_Employee_Id,
         t.Sick_Time_Rule_Id;

UPDATE t
SET t.isDeleted = 1
FROM #tempsickhourdetails_H t
    JOIN #rehiredate_H r
        ON r.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND t.Work_End_Date < r.rehireDate;

DROP TABLE IF EXISTS #rehiredList2_H;
SELECT t.Client_Sick_Time_Pool_Id,
       t.Eor_Employee_Id,
       t.Sick_Time_Rule_Id,
       MAX(t.Work_End_Date) AS lastWorkedDate
INTO #rehiredList2_H
FROM #tempsickhourdetails_H t
    JOIN #Sick_Time_Accrual_Rule_H sr
        ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
WHERE t.isDeleted = 0
      AND sr.Is_Carry_On_Rehire = 1
      AND sr.Rehired_Days > 0
GROUP BY t.Client_Sick_Time_Pool_Id,
         t.Eor_Employee_Id,
         t.Sick_Time_Rule_Id
HAVING DATEDIFF(DAY, MAX(t.Work_End_Date), CONVERT(DATE, CONCAT('01/01/', YEAR(GETDATE())))) > MAX(sr.Rehired_Days);

UPDATE t
SET t.rehireDate = lastWorkedDate,
    t.rehire = 1
FROM #tempsickhourdetails_H t
    JOIN #rehiredList2_H r
        ON r.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND NOT EXISTS
                   (
                       SELECT 1
                       FROM #rehiredate_H rd
                       WHERE rd.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
                             AND rd.Eor_Employee_Id = t.Eor_Employee_Id
                             AND rd.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
                   );

DROP TABLE IF EXISTS #rehiredate2_H;
SELECT t.Client_Sick_Time_Pool_Id,
       t.Eor_Employee_Id,
       t.Sick_Time_Rule_Id,
       MAX(t.rehireDate) AS rehireDate
INTO #rehiredate2_H
FROM #tempsickhourdetails_H t
WHERE t.rehire = 1
      AND t.isDeleted = 0
GROUP BY t.Client_Sick_Time_Pool_Id,
         t.Eor_Employee_Id,
         t.Sick_Time_Rule_Id;

UPDATE t
SET t.isDeleted = 1
FROM #tempsickhourdetails_H t
    JOIN #rehiredate2_H r
        ON r.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND t.Work_End_Date <= r.rehireDate
           AND t.isDeleted = 0
           AND NOT EXISTS
                   (
                       SELECT 1
                       FROM #rehiredate_H rd
                       WHERE rd.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
                             AND rd.Eor_Employee_Id = t.Eor_Employee_Id
                             AND rd.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
                   );

DROP TABLE IF EXISTS #tempsickhours_H;
SELECT t.Eor_Employee_Id,
       t.Client_Sick_Time_Pool_Id,
       t.Sick_Time_Rule_Id,
       YEAR(t.Work_Start_Date) AS paidYear,
       CONVERT(DECIMAL(18, 6), SUM(t.totalWorkedHours)) AS totalWorkedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalAccruedHours)) AS totalAccruedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalSickTakenHours)) AS totalSickTakenHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalPrevAccruedHours)) AS totalPrevAccruedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalPrevSickTakenHours)) AS totalPrevSickTakenHours,
       CONVERT(DECIMAL(18, 6), 0) AS PYC,
       SUM(t.workedhours) AS workedhours,
       ISNULL(t.isCurrentYear, 0) AS isCurrentYear,
       CONVERT(DECIMAL(18, 6), 0) AS Front_Load_All_Employees
INTO #tempsickhours_H
FROM #tempsickhourdetails_H t
WHERE t.isDeleted = 0
GROUP BY t.Eor_Employee_Id,
         t.Client_Sick_Time_Pool_Id,
         t.Sick_Time_Rule_Id,
         ISNULL(t.isCurrentYear, 0),
         YEAR(t.Work_Start_Date);

DROP TABLE IF EXISTS #tempsickhours_Rehire;
SELECT t.Eor_Employee_Id,
       t.Client_Sick_Time_Pool_Id,
       t.Sick_Time_Rule_Id,
       YEAR(t.Work_Start_Date) AS paidYear,
       0 AS totalWorkedHours,
       0 AS totalAccruedHours,
       0 AS totalSickTakenHours,
       0 AS totalPrevAccruedHours,
       0 AS totalPrevSickTakenHours,
       0 AS PYC,
       0 AS workedhours,
       ISNULL(t.isCurrentYear, 0) AS isCurrentYear,
       CONVERT(DECIMAL(18, 6), 0) AS Front_Load_All_Employees
INTO #tempsickhours_Rehire
FROM #tempsickhourdetails_H t
WHERE NOT EXISTS
(
    SELECT 1
    FROM #tempsickhours_H th
    WHERE t.Eor_Employee_Id = th.Eor_Employee_Id
          AND t.Client_Sick_Time_Pool_Id = th.Client_Sick_Time_Pool_Id
          AND t.Sick_Time_Rule_Id = th.Sick_Time_Rule_Id
)
GROUP BY t.Eor_Employee_Id,
         t.Client_Sick_Time_Pool_Id,
         t.Sick_Time_Rule_Id,
         ISNULL(t.isCurrentYear, 0),
         YEAR(t.Work_Start_Date);

DROP TABLE IF EXISTS #Front_Load_All_Employees_H;
SELECT t.Eor_Employee_Id,
       t.Client_Sick_Time_Pool_Id,
       t.Sick_Time_Rule_Id,
       MAX(t.Front_Load_All_Employees) AS Front_Load_All_Employees
INTO #Front_Load_All_Employees_H
FROM #tempsickhourdetails_H t
WHERE t.isDeleted = 0
      AND t.isCurrentYear = 0
      AND ISNULL(t.Front_Load_All_Employees, 0) > 0
GROUP BY t.Eor_Employee_Id,
         t.Client_Sick_Time_Pool_Id,
         t.Sick_Time_Rule_Id;

UPDATE t
SET t.totalPrevAccruedHours = f.Front_Load_All_Employees
FROM #tempsickhours_H t
    JOIN #Front_Load_All_Employees_H f
        ON f.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND f.Eor_Employee_Id = t.Eor_Employee_Id
           AND f.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id;
/*
UPDATE t 
SET t.totalPrevAccruedHours=0
FROM #tempsickhours_H t 
JOIN CapsPay.Pool_Sick_Time_Accrual_Rule f
ON f.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
AND f.Eor_Employee_Id = t.Eor_Employee_Id
AND f.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id AND f.Is_Apply_Sick_Time=0
*/
/*
UPDATE t 
SET t.totalPrevAccruedHours=0
FROM #tempsickhours_H t 
JOIN #Sick_Time_Accrual_Rule_H f
ON f.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
AND f.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id AND f.is_active=0
*/

DROP TABLE IF EXISTS #paidYears_H;
CREATE TABLE #paidYears_H
(
    Id INT IDENTITY(1, 1),
    paidyear INT
);

INSERT INTO #paidYears_H
(
    paidyear
)
SELECT DISTINCT
       paidYear
FROM #tempsickhours_H
ORDER BY paidYear;

DECLARE @i INT = 1;
WHILE (@i <= (SELECT COUNT(*)FROM #paidYears_H))
BEGIN

    UPDATE t
    SET t.PYC = tp.PYC
    FROM #tempsickhours_H t
        JOIN #paidYears_H p
            ON p.paidyear = t.paidYear
        JOIN #tempsickhours_H tp
            ON tp.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
               AND tp.Eor_Employee_Id = t.Eor_Employee_Id
               AND tp.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
               AND tp.paidYear < t.paidYear
    WHERE p.Id = @i
          AND tp.paidYear = p.paidyear - 1;

    UPDATE t
    SET t.PYC = 0
    FROM #tempsickhours_H t
    WHERE t.PYC IS NULL;

    UPDATE t
    SET t.totalPrevAccruedHours = IIF(t.Front_Load_All_Employees > 0,
                                      t.Front_Load_All_Employees,
                                      IIF(
                                          sr.Max_Accrual_Per_Year <= t.PYC
                                          AND sr.Max_Accrual_Per_Year > 0,
                                          0,
                                          IIF(
                                              sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC)
                                              AND sr.Max_Accrual_Per_Year > 0,
                                              (sr.Max_Accrual_Per_Year - t.PYC),
                                              t.totalPrevAccruedHours)))
    FROM #tempsickhours_H t
        JOIN #paidYears_H p
            ON p.paidyear = t.paidYear
        JOIN #Sick_Time_Accrual_Rule_H sr
            ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
               AND sr.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @i;

    UPDATE t
    SET t.PYC = IIF(sr.Balance_Carry_Over_Cap > 0,
                    IIF(
                        sr.Balance_Carry_Over_Cap > (t.PYC
                                                     + IIF(
                                                           sr.Max_Accrual_Per_Year <= t.PYC
                                                           AND sr.Max_Accrual_Per_Year > 0,
                                                           0,
                                                           IIF(
                                                               sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours
                                                               AND sr.Max_Accrual_Per_Year > 0,
                                                               sr.Max_Accrual_Per_Year,
                                                               IIF(
                                                                   sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours
                                                                                               + t.PYC
                                                                                              )
                                                                   AND sr.Max_Accrual_Per_Year > 0,
                                                                   sr.Max_Accrual_Per_Year - t.PYC,
                                                                   t.totalPrevAccruedHours)))
                                                     - t.totalPrevSickTakenHours
                                                    ),
                        (t.PYC
                         + CONVERT(
                                      DECIMAL(18, 6),
                                      IIF(
                                          sr.Max_Accrual_Per_Year <= t.PYC
                                          AND sr.Max_Accrual_Per_Year > 0,
                                          0,
                                          IIF(
                                              sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours
                                              AND sr.Max_Accrual_Per_Year > 0,
                                              sr.Max_Accrual_Per_Year,
                                              IIF(
                                                  sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC)
                                                  AND sr.Max_Accrual_Per_Year > 0,
                                                  sr.Max_Accrual_Per_Year - t.PYC,
                                                  t.totalPrevAccruedHours))) - t.totalPrevSickTakenHours
                                  )
                        ),
                        sr.Balance_Carry_Over_Cap),
                    (t.PYC
                     + CONVERT(
                                  DECIMAL(18, 6),
                                  IIF(
                                      sr.Max_Accrual_Per_Year <= t.PYC
                                      AND sr.Max_Accrual_Per_Year > 0,
                                      0,
                                      IIF(
                                          sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours
                                          AND sr.Max_Accrual_Per_Year > 0,
                                          sr.Max_Accrual_Per_Year,
                                          IIF(
                                              sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC)
                                              AND sr.Max_Accrual_Per_Year > 0,
                                              sr.Max_Accrual_Per_Year - t.PYC,
                                              t.totalPrevAccruedHours))) - t.totalPrevSickTakenHours
                              )
                    )),
        t.totalPrevAccruedHours = IIF(t.Front_Load_All_Employees > 0,
                                      t.Front_Load_All_Employees,
                                      IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                          0,
                                          IIF(
                                              sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours
                                              AND sr.Max_Accrual_Per_Year > 0,
                                              sr.Max_Accrual_Per_Year,
                                              IIF(
                                                  sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC)
                                                  AND sr.Max_Accrual_Per_Year > 0,
                                                  sr.Max_Accrual_Per_Year - t.PYC,
                                                  t.totalPrevAccruedHours))))
    FROM #tempsickhours_H t
        JOIN #paidYears_H p
            ON p.paidyear = t.paidYear
        JOIN #Sick_Time_Accrual_Rule_H sr
            ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
               AND sr.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @i;

    UPDATE t
    SET t.totalPrevAccruedHours = IIF(t.Front_Load_All_Employees > 0,
                                      t.Front_Load_All_Employees,
                                      IIF(
                                          sr.Max_Accrual_Per_Year <= t.PYC
                                          AND sr.Max_Accrual_Per_Year > 0,
                                          0,
                                          IIF(
                                              sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC)
                                              AND sr.Max_Accrual_Per_Year > 0,
                                              (sr.Max_Accrual_Per_Year - t.PYC),
                                              t.totalPrevAccruedHours)))
    FROM #tempsickhours_H t
        JOIN #paidYears_H p
            ON p.paidyear = t.paidYear
        JOIN #Sick_Time_Accrual_Rule_H sr
            ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
               AND sr.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @i;

    UPDATE t
    SET t.PYC = 0
    FROM #tempsickhours_H t
        JOIN #Sick_Time_Accrual_Rule_H sr
            ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
               AND sr.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
        JOIN #paidYears_H p
            ON p.paidyear = t.paidYear
        JOIN #tempsickhours_H cy
            ON cy.Eor_Employee_Id = t.Eor_Employee_Id
               AND cy.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
               AND cy.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
               AND cy.isCurrentYear = 1
    WHERE t.PYC != 0
          AND sr.Front_Load_All_Employees != 0
          AND cy.totalWorkedHours != 0
          AND p.Id = @i;

    SET @i = @i + 1;
END;

UPDATE t
SET t.totalAccruedHours = IIF(
                              sr.Max_Accrual_Per_Year <= t.PYC
                              AND sr.Max_Accrual_Per_Year > 0,
                              0,
                              IIF(
                                  sr.Max_Accrual_Per_Year <= t.totalAccruedHours
                                  AND sr.Max_Accrual_Per_Year > 0,
                                  sr.Max_Accrual_Per_Year,
                                  IIF(
                                      sr.Max_Accrual_Per_Year <= (t.totalAccruedHours + t.PYC)
                                      AND sr.Max_Accrual_Per_Year > 0,
                                      sr.Max_Accrual_Per_Year - t.PYC,
                                      t.totalAccruedHours)))
FROM #tempsickhours_H t
    JOIN #Sick_Time_Accrual_Rule_H sr
        ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND t.Client_Sick_Time_Pool_Id = sr.Client_Sick_Time_Pool_Id
           AND sr.Is_Deleted = 0
           AND sr.Is_Active = 1
    JOIN #paidYears_H p
        ON p.paidyear = t.paidYear
WHERE sr.Max_Accrual_Per_Year > 0
      AND
      (
          sr.Max_Accrual_Per_Year <= (t.totalAccruedHours + t.PYC)
          OR sr.Max_Accrual_Per_Year <= t.totalAccruedHours
          OR sr.Max_Accrual_Per_Year <= t.PYC
      )
      AND p.paidyear = YEAR(GETDATE());

UPDATE t
SET t.totalAccruedHours = sr.Front_Load_All_Employees,
    t.PYC = 0
FROM #tempsickhours_H t
    JOIN #Sick_Time_Accrual_Rule_H sr
        ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND sr.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND sr.Is_Deleted = 0
           AND sr.Is_Active = 1
    JOIN #paidYears_H p
        ON p.paidyear = t.paidYear
WHERE sr.Front_Load_All_Employees != 0
      AND t.totalWorkedHours != 0
      AND p.paidyear = YEAR(GETDATE());



DROP TABLE IF EXISTS #maxpaidyear_H;
SELECT Client_Sick_Time_Pool_Id,
       Eor_Employee_Id,
       Sick_Time_Rule_Id,
       MAX(paidYear) AS paidYear
INTO #maxpaidyear_H
FROM #tempsickhours_H
GROUP BY Client_Sick_Time_Pool_Id,
         Eor_Employee_Id,
         Sick_Time_Rule_Id;



DROP TABLE IF EXISTS #tempsickhourdetails_C;
SELECT ps.Eor_Employee_Id,
       t.Client_Sick_Time_Pool_Id,
       psr.Sick_Time_Rule_Id,
       tcg.Timecard_Gross_Id,
       ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY t.Client_Sick_Time_Pool_Id,
                                                           ps.Eor_Employee_Id,
                                                           psr.Sick_Time_Rule_Id
                                              ORDER BY tcg.Work_End_Date
                                             ),
                 tcg.Work_Start_Date
             ) AS Previous_Work_End_Date,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       ps.Pay_Date,
       DATEDIFF(
                   DAY,
                   ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY t.Client_Sick_Time_Pool_Id,
                                                                       ps.Eor_Employee_Id,
                                                                       psr.Sick_Time_Rule_Id
                                                          ORDER BY tcg.Work_End_Date
                                                         ),
                             tcg.Work_Start_Date
                         ),
                   tcg.Work_Start_Date
               ) AS Days_Gap,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalWorkedHours,
       CONVERT(
                  DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          IIF((tcg.Sick_Time_Hours * psr.Accrual_Rate) = 0,
                              0,
                              IIF(psr.Accrual_Min_Hours > 0,
                                  (tcg.Sick_Time_Hours * psr.Accrual_Rate) / psr.Accrual_Min_Hours,
                                  0))
                      ELSE
                          0
                  END
              ) AS totalAccruedHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND ISNULL(pt.Is_Sick_Pay, 0) = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalSickTakenHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalPrevWorkedHours,
       CONVERT(
                  DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND pt.Is_Sicktime_Accrual = 1 THEN
                          IIF((tcg.Sick_Time_Hours * psr.Accrual_Rate) = 0,
                              0,
                              IIF(psr.Accrual_Min_Hours > 0,
                                  (tcg.Sick_Time_Hours * psr.Accrual_Rate) / psr.Accrual_Min_Hours,
                                  0))
                      ELSE
                          0
                  END
              ) AS totalPrevAccruedHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND ISNULL(pt.Is_Sick_Pay, 0) = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalPrevSickTakenHours,
       CONVERT(DECIMAL(18, 6), 0) AS PYC,
       CONVERT(DECIMAL(18, 6), 0) AS modifiedAccruedHours,
       tcg.G_Hours AS workedhours,
       0 AS rehire,
       CONVERT(DATE, NULL) AS rehireDate,
       CONVERT(BIT, 0) AS isDeleted,
       IIF(YEAR(tcg.Work_Start_Date) < YEAR(GETDATE()), 0, 1) AS isCurrentYear,
       psr.Front_Load_All_Employees
INTO #tempsickhourdetails_C
FROM #test_sick_data t
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Eor_Employee_Id = t.Eor_Employee_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
           AND t.Work_State = tcg.Work_State
    JOIN CapsPay.Pr_Pay_Type pt
        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
           AND pt.Is_Deleted = 0
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = ig.Client_Id
           AND cl.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND cl.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
    JOIN #Sick_Time_Accrual_Rule_C psr
        ON psr.Sick_Time_Rule_Id = t.rule_id
           AND psr.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND psr.Is_Deleted = 0
           AND psr.Is_Active = 1
           AND psr.Effective_Date <= tcg.Work_Start_Date
WHERE /*tch.Is_Sick_Time_Processed=1
      AND*/
    ig.Is_Sent_To_Accounting = 1
    AND
    (
        pt.Is_Sicktime_Accrual = 1
        OR pt.Is_Sick_Pay = 1
    )
    AND
    (
        @holdReleaseOn IS NULL
        OR ig.Hold_Release_On >= @holdReleaseOn
    )
    AND ig.Hold_Release_On <= @enddate;



UPDATE t
SET t.rehireDate = Work_Start_Date,
    t.rehire = 1
FROM #tempsickhourdetails_C t
    JOIN #Sick_Time_Accrual_Rule_C sr
        ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND sr.Is_Carry_On_Rehire = 1
           AND sr.Rehired_Days > 0
           AND Days_Gap > sr.Rehired_Days;

DROP TABLE IF EXISTS #rehiredate_C;
SELECT t.Client_Sick_Time_Pool_Id,
       t.Eor_Employee_Id,
       t.Sick_Time_Rule_Id,
       MAX(t.rehireDate) AS rehireDate
INTO #rehiredate_C
FROM #tempsickhourdetails_C t
WHERE t.rehire = 1
GROUP BY t.Client_Sick_Time_Pool_Id,
         t.Eor_Employee_Id,
         t.Sick_Time_Rule_Id;

UPDATE t
SET t.isDeleted = 1
FROM #tempsickhourdetails_C t
    JOIN #rehiredate_C r
        ON r.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND t.Work_End_Date < r.rehireDate;

DROP TABLE IF EXISTS #rehiredList2_C;
SELECT t.Client_Sick_Time_Pool_Id,
       t.Eor_Employee_Id,
       t.Sick_Time_Rule_Id,
       MAX(t.Work_End_Date) AS lastWorkedDate
INTO #rehiredList2_C
FROM #tempsickhourdetails_C t
    JOIN #Sick_Time_Accrual_Rule_C sr
        ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
WHERE t.isDeleted = 0
      AND sr.Is_Carry_On_Rehire = 1
      AND sr.Rehired_Days > 0
GROUP BY t.Client_Sick_Time_Pool_Id,
         t.Eor_Employee_Id,
         t.Sick_Time_Rule_Id
HAVING DATEDIFF(DAY, MAX(t.Work_End_Date), CONVERT(DATE, CONCAT('01/01/', YEAR(GETDATE())))) > MAX(sr.Rehired_Days);

UPDATE t
SET t.rehireDate = lastWorkedDate,
    t.rehire = 1
FROM #tempsickhourdetails_C t
    JOIN #rehiredList2_C r
        ON r.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND NOT EXISTS
                   (
                       SELECT 1
                       FROM #rehiredate_C rd
                       WHERE rd.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
                             AND rd.Eor_Employee_Id = t.Eor_Employee_Id
                             AND rd.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
                   );

DROP TABLE IF EXISTS #rehiredate2_C;
SELECT t.Client_Sick_Time_Pool_Id,
       t.Eor_Employee_Id,
       t.Sick_Time_Rule_Id,
       MAX(t.rehireDate) AS rehireDate
INTO #rehiredate2_C
FROM #tempsickhourdetails_C t
WHERE t.rehire = 1
      AND t.isDeleted = 0
GROUP BY t.Client_Sick_Time_Pool_Id,
         t.Eor_Employee_Id,
         t.Sick_Time_Rule_Id;

UPDATE t
SET t.isDeleted = 1
FROM #tempsickhourdetails_C t
    JOIN #rehiredate2_C r
        ON r.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND t.Work_End_Date <= r.rehireDate
           AND t.isDeleted = 0
           AND NOT EXISTS
                   (
                       SELECT 1
                       FROM #rehiredate_C rd
                       WHERE rd.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
                             AND rd.Eor_Employee_Id = t.Eor_Employee_Id
                             AND rd.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
                   );

DROP TABLE IF EXISTS #tempsickhours_C;
SELECT t.Eor_Employee_Id,
       t.Client_Sick_Time_Pool_Id,
       t.Sick_Time_Rule_Id,
       YEAR(t.Work_Start_Date) AS paidYear,
       CONVERT(DECIMAL(18, 6), SUM(t.totalWorkedHours)) AS totalWorkedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalAccruedHours)) AS totalAccruedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalSickTakenHours)) AS totalSickTakenHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalPrevAccruedHours)) AS totalPrevAccruedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalPrevSickTakenHours)) AS totalPrevSickTakenHours,
       CONVERT(DECIMAL(18, 6), 0) AS PYC,
       SUM(t.workedhours) AS workedhours,
       ISNULL(t.isCurrentYear, 0) AS isCurrentYear,
       CONVERT(DECIMAL(18, 6), 0) AS Front_Load_All_Employees
INTO #tempsickhours_C
FROM #tempsickhourdetails_C t
WHERE t.isDeleted = 0
GROUP BY t.Eor_Employee_Id,
         t.Client_Sick_Time_Pool_Id,
         t.Sick_Time_Rule_Id,
         ISNULL(t.isCurrentYear, 0),
         YEAR(t.Work_Start_Date);

DROP TABLE IF EXISTS #Front_Load_All_Employees_C;
SELECT t.Eor_Employee_Id,
       t.Client_Sick_Time_Pool_Id,
       t.Sick_Time_Rule_Id,
       MAX(t.Front_Load_All_Employees) AS Front_Load_All_Employees
INTO #Front_Load_All_Employees_C
FROM #tempsickhourdetails_C t
WHERE t.isDeleted = 0
      AND t.isCurrentYear = 0
      AND ISNULL(t.Front_Load_All_Employees, 0) > 0
GROUP BY t.Eor_Employee_Id,
         t.Client_Sick_Time_Pool_Id,
         t.Sick_Time_Rule_Id;

UPDATE t
SET t.totalPrevAccruedHours = f.Front_Load_All_Employees
FROM #tempsickhours_C t
    JOIN #Front_Load_All_Employees_C f
        ON f.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND f.Eor_Employee_Id = t.Eor_Employee_Id
           AND f.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id;

UPDATE t
SET t.totalPrevAccruedHours = 0
FROM #tempsickhours_C t
    JOIN CapsPay.Pool_Employee_Sick_Time_Accrual f
        ON f.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND f.Eor_Employee_Id = t.Eor_Employee_Id
           AND f.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND f.Is_Apply_Sick_Time = 0;

UPDATE t
SET t.totalPrevAccruedHours = 0
FROM #tempsickhours_C t
    JOIN #Sick_Time_Accrual_Rule_C f
        ON f.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND f.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND f.Is_Active = 0;

DROP TABLE IF EXISTS #paidYears_C;
CREATE TABLE #paidYears_C
(
    Id INT IDENTITY(1, 1),
    paidyear INT
);

INSERT INTO #paidYears_C
(
    paidyear
)
SELECT DISTINCT
       paidYear
FROM #tempsickhours_C
ORDER BY paidYear;

DECLARE @j INT = 1;
WHILE (@j <= (SELECT COUNT(*)FROM #paidYears_C))
BEGIN

    UPDATE t
    SET t.PYC = tp.PYC
    FROM #tempsickhours_C t
        JOIN #paidYears_C p
            ON p.paidyear = t.paidYear
        JOIN #tempsickhours_C tp
            ON tp.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
               AND tp.Eor_Employee_Id = t.Eor_Employee_Id
               AND tp.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
               AND tp.paidYear < t.paidYear
    WHERE p.Id = @j
          AND tp.paidYear = p.paidyear - 1;

    UPDATE t
    SET t.PYC = 0
    FROM #tempsickhours_C t
    WHERE t.PYC IS NULL;

    UPDATE t
    SET t.totalPrevAccruedHours = IIF(t.Front_Load_All_Employees > 0,
                                      t.Front_Load_All_Employees,
                                      IIF(
                                          sr.Max_Accrual_Per_Year <= t.PYC
                                          AND sr.Max_Accrual_Per_Year > 0,
                                          0,
                                          IIF(
                                              sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC)
                                              AND sr.Max_Accrual_Per_Year > 0,
                                              (sr.Max_Accrual_Per_Year - t.PYC),
                                              t.totalPrevAccruedHours)))
    FROM #tempsickhours_C t
        JOIN #paidYears_C p
            ON p.paidyear = t.paidYear
        JOIN #Sick_Time_Accrual_Rule_C sr
            ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
               AND sr.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @j;

    UPDATE t
    SET t.PYC = IIF(sr.Balance_Carry_Over_Cap > 0,
                    IIF(
                        sr.Balance_Carry_Over_Cap > (t.PYC
                                                     + IIF(
                                                           sr.Max_Accrual_Per_Year <= t.PYC
                                                           AND sr.Max_Accrual_Per_Year > 0,
                                                           0,
                                                           IIF(
                                                               sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours
                                                               AND sr.Max_Accrual_Per_Year > 0,
                                                               sr.Max_Accrual_Per_Year,
                                                               IIF(
                                                                   sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours
                                                                                               + t.PYC
                                                                                              )
                                                                   AND sr.Max_Accrual_Per_Year > 0,
                                                                   sr.Max_Accrual_Per_Year - t.PYC,
                                                                   t.totalPrevAccruedHours)))
                                                     - t.totalPrevSickTakenHours
                                                    ),
                        (t.PYC
                         + CONVERT(
                                      DECIMAL(18, 6),
                                      IIF(
                                          sr.Max_Accrual_Per_Year <= t.PYC
                                          AND sr.Max_Accrual_Per_Year > 0,
                                          0,
                                          IIF(
                                              sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours
                                              AND sr.Max_Accrual_Per_Year > 0,
                                              sr.Max_Accrual_Per_Year,
                                              IIF(
                                                  sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC)
                                                  AND sr.Max_Accrual_Per_Year > 0,
                                                  sr.Max_Accrual_Per_Year - t.PYC,
                                                  t.totalPrevAccruedHours))) - t.totalPrevSickTakenHours
                                  )
                        ),
                        sr.Balance_Carry_Over_Cap),
                    (t.PYC
                     + CONVERT(
                                  DECIMAL(18, 6),
                                  IIF(
                                      sr.Max_Accrual_Per_Year <= t.PYC
                                      AND sr.Max_Accrual_Per_Year > 0,
                                      0,
                                      IIF(
                                          sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours
                                          AND sr.Max_Accrual_Per_Year > 0,
                                          sr.Max_Accrual_Per_Year,
                                          IIF(
                                              sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC)
                                              AND sr.Max_Accrual_Per_Year > 0,
                                              sr.Max_Accrual_Per_Year - t.PYC,
                                              t.totalPrevAccruedHours))) - t.totalPrevSickTakenHours
                              )
                    )),
        t.totalPrevAccruedHours = IIF(t.Front_Load_All_Employees > 0,
                                      t.Front_Load_All_Employees,
                                      IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                          0,
                                          IIF(
                                              sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours
                                              AND sr.Max_Accrual_Per_Year > 0,
                                              sr.Max_Accrual_Per_Year,
                                              IIF(
                                                  sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC)
                                                  AND sr.Max_Accrual_Per_Year > 0,
                                                  sr.Max_Accrual_Per_Year - t.PYC,
                                                  t.totalPrevAccruedHours))))
    FROM #tempsickhours_C t
        JOIN #paidYears_C p
            ON p.paidyear = t.paidYear
        JOIN #Sick_Time_Accrual_Rule_C sr
            ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
               AND sr.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @j;

    UPDATE t
    SET t.totalPrevAccruedHours = IIF(t.Front_Load_All_Employees > 0,
                                      t.Front_Load_All_Employees,
                                      IIF(
                                          sr.Max_Accrual_Per_Year <= t.PYC
                                          AND sr.Max_Accrual_Per_Year > 0,
                                          0,
                                          IIF(
                                              sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC)
                                              AND sr.Max_Accrual_Per_Year > 0,
                                              (sr.Max_Accrual_Per_Year - t.PYC),
                                              t.totalPrevAccruedHours)))
    FROM #tempsickhours_C t
        JOIN #paidYears_C p
            ON p.paidyear = t.paidYear
        JOIN #Sick_Time_Accrual_Rule_C sr
            ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
               AND sr.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @j;

    UPDATE t
    SET t.PYC = 0
    FROM #tempsickhours_C t
        JOIN #Sick_Time_Accrual_Rule_C sr
            ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
               AND sr.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
        JOIN #paidYears_C p
            ON p.paidyear = t.paidYear
        JOIN #tempsickhours_C cy
            ON cy.Eor_Employee_Id = t.Eor_Employee_Id
               AND cy.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
               AND cy.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
               AND cy.isCurrentYear = 1
    WHERE t.PYC != 0
          AND sr.Front_Load_All_Employees != 0
          AND cy.totalWorkedHours != 0
          AND p.Id = @j;

    SET @j = @j + 1;
END;

UPDATE t
SET t.totalAccruedHours = IIF(
                              sr.Max_Accrual_Per_Year <= t.PYC
                              AND sr.Max_Accrual_Per_Year > 0,
                              0,
                              IIF(
                                  sr.Max_Accrual_Per_Year <= t.totalAccruedHours
                                  AND sr.Max_Accrual_Per_Year > 0,
                                  sr.Max_Accrual_Per_Year,
                                  IIF(
                                      sr.Max_Accrual_Per_Year <= (t.totalAccruedHours + t.PYC)
                                      AND sr.Max_Accrual_Per_Year > 0,
                                      sr.Max_Accrual_Per_Year - t.PYC,
                                      t.totalAccruedHours)))
FROM #tempsickhours_C t
    JOIN #Sick_Time_Accrual_Rule_C sr
        ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND t.Client_Sick_Time_Pool_Id = sr.Client_Sick_Time_Pool_Id
           AND sr.Is_Deleted = 0
           AND sr.Is_Active = 1
    JOIN #paidYears_C p
        ON p.paidyear = t.paidYear
WHERE sr.Max_Accrual_Per_Year > 0
      AND
      (
          sr.Max_Accrual_Per_Year <= (t.totalAccruedHours + t.PYC)
          OR sr.Max_Accrual_Per_Year <= t.totalAccruedHours
          OR sr.Max_Accrual_Per_Year <= t.PYC
      )
      AND p.paidyear = YEAR(GETDATE());

UPDATE t
SET t.totalAccruedHours = sr.Front_Load_All_Employees,
    t.PYC = 0
FROM #tempsickhours_C t
    JOIN #Sick_Time_Accrual_Rule_C sr
        ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND sr.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND sr.Is_Deleted = 0
           AND sr.Is_Active = 1
    JOIN #paidYears_C p
        ON p.paidyear = t.paidYear
WHERE sr.Front_Load_All_Employees != 0
      AND t.totalWorkedHours != 0
      AND p.paidyear = YEAR(GETDATE());

UPDATE c
SET c.PYC = IIF(sr.Balance_Carry_Over_Cap > 0,
                IIF(sr.Balance_Carry_Over_Cap < (c.PYC + h.PYC), sr.Balance_Carry_Over_Cap, (c.PYC + h.PYC)),
                c.PYC + h.PYC)
FROM #tempsickhours_C c
    JOIN #tempsickhours_H h
        ON h.Sick_Time_Rule_Id = c.Sick_Time_Rule_Id
           AND h.Eor_Employee_Id = c.Eor_Employee_Id
           AND h.Client_Sick_Time_Pool_Id = c.Client_Sick_Time_Pool_Id
    JOIN
    (
        SELECT Eor_Employee_Id,
               MAX(paidYear) AS paidYear,
               Sick_Time_Rule_Id,
               Client_Sick_Time_Pool_Id
        FROM #tempsickhours_H
        GROUP BY Eor_Employee_Id,
                 Sick_Time_Rule_Id,
                 Client_Sick_Time_Pool_Id
    ) maxhistory
        ON maxhistory.Client_Sick_Time_Pool_Id = h.Client_Sick_Time_Pool_Id
           AND maxhistory.Eor_Employee_Id = h.Eor_Employee_Id
           AND maxhistory.Sick_Time_Rule_Id = h.Sick_Time_Rule_Id
           AND maxhistory.paidYear = h.paidYear
    JOIN #Sick_Time_Accrual_Rule_C sr
        ON sr.Sick_Time_Rule_Id = c.Sick_Time_Rule_Id
WHERE c.isCurrentYear = 1;

UPDATE c
SET c.totalAccruedHours = IIF(sr.Max_Accrual_Per_Year > 0,
                              IIF(sr.Max_Accrual_Per_Year < (c.PYC + c.totalAccruedHours),
                                  IIF(sr.Max_Accrual_Per_Year - (c.PYC + c.totalAccruedHours) < 0,
                                      0,
                                      sr.Max_Accrual_Per_Year - (c.PYC + c.totalAccruedHours)),
                                  c.totalAccruedHours),
                              c.totalAccruedHours)
FROM #tempsickhours_C c
    JOIN #Sick_Time_Accrual_Rule_C sr
        ON sr.Sick_Time_Rule_Id = c.Sick_Time_Rule_Id
WHERE c.isCurrentYear = 1;


DROP TABLE IF EXISTS #missingcurrentemployees;
SELECT h.Eor_Employee_Id,
       h.Client_Sick_Time_Pool_Id,
       h.Sick_Time_Rule_Id,
       MAX(h.paidYear) AS paidyear
INTO #missingcurrentemployees
FROM #tempsickhours_H h
WHERE NOT EXISTS
(
    SELECT 1
    FROM #tempsickhours_C c
    WHERE h.Eor_Employee_Id = c.Eor_Employee_Id
          AND h.Client_Sick_Time_Pool_Id = c.Client_Sick_Time_Pool_Id
          AND h.Sick_Time_Rule_Id = c.Sick_Time_Rule_Id
)
GROUP BY h.Eor_Employee_Id,
         h.Client_Sick_Time_Pool_Id,
         h.Sick_Time_Rule_Id;

INSERT INTO #tempsickhours_C
(
    Eor_Employee_Id,
    Client_Sick_Time_Pool_Id,
    Sick_Time_Rule_Id,
    paidYear,
    totalWorkedHours,
    totalAccruedHours,
    totalSickTakenHours,
    totalPrevAccruedHours,
    totalPrevSickTakenHours,
    PYC,
    workedhours,
    isCurrentYear,
    Front_Load_All_Employees
)
SELECT h.Eor_Employee_Id,
       h.Client_Sick_Time_Pool_Id,
       h.Sick_Time_Rule_Id,
       h.paidYear,
       h.totalWorkedHours,
       h.totalAccruedHours,
       h.totalSickTakenHours,
       h.totalPrevAccruedHours,
       h.totalPrevSickTakenHours,
       h.PYC,
       h.workedhours,
       1 AS isCurrentYear,
       h.Front_Load_All_Employees
FROM #tempsickhours_H h
    JOIN #missingcurrentemployees m
        ON m.Client_Sick_Time_Pool_Id = h.Client_Sick_Time_Pool_Id
           AND m.Eor_Employee_Id = h.Eor_Employee_Id
           AND m.paidyear = h.paidYear
           AND m.Sick_Time_Rule_Id = h.Sick_Time_Rule_Id
WHERE NOT EXISTS
(
    SELECT 1
    FROM #tempsickhours_C c
    WHERE h.Eor_Employee_Id = c.Eor_Employee_Id
          AND h.Client_Sick_Time_Pool_Id = c.Client_Sick_Time_Pool_Id
          AND h.Sick_Time_Rule_Id = c.Sick_Time_Rule_Id
);


DROP TABLE IF EXISTS #missingrehireemployees;
SELECT h.Eor_Employee_Id,
       h.Client_Sick_Time_Pool_Id,
       h.Sick_Time_Rule_Id,
       MAX(h.paidYear) AS paidyear
INTO #missingrehireemployees
FROM #tempsickhours_Rehire h
WHERE NOT EXISTS
(
    SELECT 1
    FROM #tempsickhours_C c
    WHERE h.Eor_Employee_Id = c.Eor_Employee_Id
          AND h.Client_Sick_Time_Pool_Id = c.Client_Sick_Time_Pool_Id
          AND h.Sick_Time_Rule_Id = c.Sick_Time_Rule_Id
)
GROUP BY h.Eor_Employee_Id,
         h.Client_Sick_Time_Pool_Id,
         h.Sick_Time_Rule_Id;

INSERT INTO #tempsickhours_C
(
    Eor_Employee_Id,
    Client_Sick_Time_Pool_Id,
    Sick_Time_Rule_Id,
    paidYear,
    totalWorkedHours,
    totalAccruedHours,
    totalSickTakenHours,
    totalPrevAccruedHours,
    totalPrevSickTakenHours,
    PYC,
    workedhours,
    isCurrentYear,
    Front_Load_All_Employees
)
SELECT h.Eor_Employee_Id,
       h.Client_Sick_Time_Pool_Id,
       h.Sick_Time_Rule_Id,
       h.paidYear,
       h.totalWorkedHours,
       h.totalAccruedHours,
       h.totalSickTakenHours,
       h.totalPrevAccruedHours,
       h.totalPrevSickTakenHours,
       h.PYC,
       h.workedhours,
       1 AS isCurrentYear,
       h.Front_Load_All_Employees
FROM #tempsickhours_Rehire h
    JOIN #missingrehireemployees m
        ON m.Client_Sick_Time_Pool_Id = h.Client_Sick_Time_Pool_Id
           AND m.Eor_Employee_Id = h.Eor_Employee_Id
           AND m.paidyear = h.paidYear
           AND m.Sick_Time_Rule_Id = h.Sick_Time_Rule_Id
WHERE NOT EXISTS
(
    SELECT 1
    FROM #tempsickhours_C c
    WHERE h.Eor_Employee_Id = c.Eor_Employee_Id
          AND h.Client_Sick_Time_Pool_Id = c.Client_Sick_Time_Pool_Id
          AND h.Sick_Time_Rule_Id = c.Sick_Time_Rule_Id
);

DROP TABLE IF EXISTS #maxpaidyear_C;
SELECT Client_Sick_Time_Pool_Id,
       Eor_Employee_Id,
       Sick_Time_Rule_Id,
       MAX(paidYear) AS paidYear
INTO #maxpaidyear_C
FROM #tempsickhours_C
GROUP BY Client_Sick_Time_Pool_Id,
         Eor_Employee_Id,
         Sick_Time_Rule_Id;

SELECT DISTINCT
       sp.Eor_Employee_Id,
       mp.Sick_Time_Rule_Id,
       --cl.Client_Name,
       --cl.Am_Customer_Num,
       sru.Rule_Name,
       em.First_Name,
       em.Last_Name,
       RIGHT(em.SSN, 4) AS last4ssn,
       sru.State,
       sru.City,
       t.paidYear,
       sp.Pool_Accrual_Id,
       sp.Client_Sick_Time_Pool_Id,
       sp.Eor_Employee_Id,
       sp.rule_id,
       sp.Last_Paid_Date,
       sp.Last_Run_Date,
       t.totalWorkedHours,
       sp.Total_Worked_Hours,
       t.totalAccruedHours,
       sp.Total_Sick_Time_Availble,
       t.totalSickTakenHours,
       sp.Total_Sick_Time_Taken,
       t.PYC,
       sp.prev_year_sick_time_available,
       sr.Max_Accrual_Per_Year,
       sr.Balance_Carry_Over_Cap,
       sr.Is_Balance_Carry_Over,
       sp.Rehire_Date,
       '--"Total PYC: "' + CONVERT(VARCHAR(100), sp.prev_year_sick_time_available) + CHAR(10)
       + ' UPDATE sp SET sp.prev_year_sick_time_available=' + CONVERT(VARCHAR(100), t.PYC)
       + ', last_run_date=getdate() FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp WHERE Client_Sick_Time_Pool_Id='
       + CONVERT(VARCHAR(100), sp.Client_Sick_Time_Pool_Id) + ' AND Eor_Employee_Id='
       + CONVERT(VARCHAR(100), t.Eor_Employee_Id) + ' AND rule_id=' + CONVERT(VARCHAR(100), t.Sick_Time_Rule_Id)
       + CHAR(10) + 'GO' AS pychoursdiff,
       '--"Total Worked Hours: "' + CONVERT(VARCHAR(100), sp.Total_Worked_Hours) + CHAR(10)
       + ' UPDATE sp SET sp.Total_Worked_Hours=' + CONVERT(VARCHAR(100), t.totalWorkedHours)
       + ', last_run_date=getdate() FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp WHERE Client_Sick_Time_Pool_Id='
       + CONVERT(VARCHAR(100), sp.Client_Sick_Time_Pool_Id) + ' AND Eor_Employee_Id='
       + CONVERT(VARCHAR(100), t.Eor_Employee_Id) + ' AND rule_id=' + CONVERT(VARCHAR(100), t.Sick_Time_Rule_Id)
       + CHAR(10) + 'GO' AS workedhoursdiff,
       '--"Total Accrued Hours: "' + CONVERT(VARCHAR(100), sp.Total_Sick_Time_Availble) + CHAR(10)
       + ' UPDATE sp SET sp.Total_Sick_Time_Availble=' + CONVERT(VARCHAR(100), t.totalAccruedHours)
       + ', last_run_date=getdate() FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp WHERE Client_Sick_Time_Pool_Id='
       + CONVERT(VARCHAR(100), sp.Client_Sick_Time_Pool_Id) + ' AND Eor_Employee_Id='
       + CONVERT(VARCHAR(100), t.Eor_Employee_Id) + ' AND rule_id=' + CONVERT(VARCHAR(100), t.Sick_Time_Rule_Id)
       + CHAR(10) + 'GO' AS AccruedHoursDiff,
       '--"Total Taken Hours: "' + CONVERT(VARCHAR(100), sp.Total_Sick_Time_Taken) + CHAR(10)
       + ' UPDATE sp SET sp.Total_Sick_Time_Taken=' + CONVERT(VARCHAR(100), t.totalSickTakenHours)
       + ', last_run_date=getdate() FROM CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp WHERE Client_Sick_Time_Pool_Id='
       + CONVERT(VARCHAR(100), sp.Client_Sick_Time_Pool_Id) + ' AND Eor_Employee_Id='
       + CONVERT(VARCHAR(100), t.Eor_Employee_Id) + ' AND rule_id=' + CONVERT(VARCHAR(100), t.Sick_Time_Rule_Id)
       + CHAR(10) + 'GO' AS takenhoursdiff
FROM #tempsickhours_C t
    JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data sp
        ON sp.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND sp.Eor_Employee_Id = t.Eor_Employee_Id
           AND sp.rule_id = t.Sick_Time_Rule_Id
    JOIN #test_sick_data ts
        ON ts.Pool_Accrual_Id = sp.Pool_Accrual_Id
    JOIN #maxpaidyear_C mp
        ON mp.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND mp.Eor_Employee_Id = t.Eor_Employee_Id
           AND mp.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND mp.paidYear = t.paidYear
    JOIN #Sick_Time_Accrual_Rule_C sr
        ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND sr.Is_Deleted = 0
           AND sr.Is_Active = 1
    JOIN CapsPay.Sick_Time_Accrual_Rule sru
        ON sr.Sick_Time_Rule_Id = sru.Rule_Id
           AND sru.Is_Deleted = 0
           AND sru.Is_Active = 1
    JOIN CapsPay.Eo_Eor_Employee ee
        ON ee.Eor_Employee_Id = t.Eor_Employee_Id
           AND ee.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master em
        ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
           AND em.Is_Deleted = 0
WHERE (
          (
              sp.Total_Worked_Hours != t.totalWorkedHours
              AND
              (
                  (sp.Total_Worked_Hours - t.totalWorkedHours) > 0.1
                  OR (t.totalWorkedHours - sp.Total_Worked_Hours) > 0.1
              )
          )
          OR
          (
              sp.Total_Sick_Time_Availble != t.totalAccruedHours
              AND
              (
                  (sp.Total_Sick_Time_Availble - t.totalAccruedHours) > 0.1
                  OR (t.totalAccruedHours - sp.Total_Sick_Time_Availble) > 0.1
              )
          )
          OR
          (
              sp.Total_Sick_Time_Taken != t.totalSickTakenHours
              AND
              (
                  (sp.Total_Sick_Time_Taken - t.totalSickTakenHours) > 0.1
                  OR (t.totalSickTakenHours - sp.Total_Sick_Time_Taken) > 0.1
              )
          )
          OR
          (
              t.PYC != sp.prev_year_sick_time_available
              AND
              (
                  (sp.prev_year_sick_time_available - t.PYC) > 0.1
                  OR (t.PYC - sp.prev_year_sick_time_available) > 0.1
              )
          )
      )
      AND sp.rule_id = 1;