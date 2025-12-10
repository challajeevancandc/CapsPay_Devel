
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


DECLARE @holdReleaseOn DATE='01/01/2025'
DECLARE @enddate DATE='11/03/2025'
DECLARE @ruleid INT
DECLARE @eoremployeeid INT--=1634193
DECLARE @clientid BIGINT
DROP TABLE IF EXISTS #timecardlist;
SELECT  DISTINCT
        tcg.Timecard_Header_Id,
        ig.Client_Id
INTO    #timecardlist
FROM
        CapsPay.Tc_Timecard_Gross  tcg
    JOIN
        CapsPay.Tc_Timecard_Header tch
            ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tch.Is_Deleted = 0
    JOIN
        CapsPay.Pa_Batch           pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
    JOIN
        CapsPay.Pr_Invoice         inv
            ON inv.Invoice_Id = pb.Invoice_Id
               AND inv.Is_Deleted = 0
    JOIN
        CapsPay.Pr_Invoice_Group   ig
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND ig.Is_Deleted = 0
WHERE
        ig.Pay_Date >= '10-17-2025'
        AND ig.Pay_Date < '10-24-2025'
        AND ig.Is_Sent_To_Accounting = 1
        AND tcg.Is_Deleted = 0
        --AND tcg.Pay_Type_Id=2492
        AND ig.Eor_Id = 3;
		-- Step 1: Build your filtered employee list
DROP TABLE IF EXISTS #emplist;

SELECT DISTINCT
    T.Client_Id,
	tch.Timecard_Header_Id,
    tch.Batch_Id,
    ee.Eor_Employee_Id,
    tcg.Work_State,
    hg.Description,
    emp.Last_Name,
    emp.First_Name,
    emp.SSN,
    tcg.Sick_Time_Hours,
    tcg.G_Hours,
tcg.Exempt_Hours
INTO #emplist
FROM
    #timecardlist T
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = T.Timecard_Header_Id
        AND tcg.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = T.Timecard_Header_Id
        AND tch.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee ee
        ON ee.Eor_Employee_Id = tch.Eor_Employee_Id
        AND ee.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master emp
        ON emp.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
        AND emp.Is_Deleted = 0
    JOIN CapsPay.Hg_Schedule_Occupation hg
        ON hg.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id
        AND hg.Is_Deleted = 0
WHERE
    hg.Description LIKE '%exempt%'
    AND hg.Description NOT LIKE '%non-exempt%'
    AND tcg.G_Hours <= 1
    AND tcg.G_Hours >= -1
	--AND ee.Eor_Employee_Id=1634193
    AND T.Client_Id != 11712;

	
		--SELECT * FROM #emplist


DROP TABLE IF EXISTS #Sick_Time_Accrual_Rule_H
SELECT *
INTO #Sick_Time_Accrual_Rule_H
FROM CapsPay.Sick_Time_Accrual_Rule
WHERE  Is_Deleted=0 AND Is_Active=1
--WHERE Rule_Id=@ruleid AND Valid_To='2024-01-01 16:14:13.2233771'

DROP TABLE IF EXISTS #Sick_Time_Accrual_Rule_C
SELECT *
INTO #Sick_Time_Accrual_Rule_C
FROM CapsPay.Sick_Time_Accrual_Rule
WHERE (@ruleid IS NULL OR  Rule_Id=@ruleid) AND Is_Deleted=0
 AND Is_Active=1


DROP TABLE IF EXISTS #test_sick_data;
SELECT DISTINCT
       sp.*
INTO #test_sick_data
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
JOIN #emplist emp 
ON emp.Client_Id = sp.Client_Id
AND emp.Eor_Employee_Id = sp.Eor_Employee_Id 
AND (@ruleid IS NULL OR sp.rule_id=@ruleid) AND (@eoremployeeid IS NULL OR sp.Eor_Employee_Id=@eoremployeeid)
AND (@clientid IS NULL OR sp.Client_Id=@clientid)
AND NOT EXISTS  (SELECT 1
FROM capspay.Client_Sick_Time_Accrual_Rule csr 
WHERE csr.Sick_Time_Rule_Id=sp.rule_id
AND csr.Client_Id=sp.client_id
AND csr.is_deleted=0 AND csr.Is_Active=1)
AND NOT EXISTS  (SELECT 1
FROM capspay.Client_Employee_Sick_Time_Accrual csr 
WHERE csr.Sick_Time_Rule_Id=sp.rule_id
AND csr.Client_Id=sp.client_id
AND csr.Eor_Employee_Id=sp.Eor_Employee_Id
AND csr.is_deleted=0 AND csr.Is_Apply_Sick_Time=1)
AND NOT  EXISTS(SELECT 1
FROM CapsPay.Migrated_Employees_Sick_Time_Eligibility_Data mg
WHERE mg.Client_Id=sp.Client_Id
and mg.Eor_Employee_Id=sp.Eor_Employee_Id
AND mg.Rule_Id=sp.rule_id)


--SELECT * FROM CapsPay.Client_Employee_Sick_Time_Accrual WHERE Client_Id=11712 AND Is_Deleted=0 AND Is_Apply_Sick_Time=1

--SELECT * FROM CapsPay.Client_Sick_Time_Accrual_Rule WHERE Client_Id=11712 AND Is_Deleted=0

--SELECT * FROM HIST.Client_Sick_Time_Accrual_Rule WHERE Client_Id=11712 AND Is_Deleted=0 AND Sick_Time_Rule_Id=47


--SELECT DISTINCT Eor_Employee_Id FROM #emplist

DROP TABLE IF EXISTS #tempsickhourdetails_H;
SELECT
        ps.Eor_Employee_Id,
        t.Client_Id,
        sr.Rule_Id,
        tcg.Timecard_Gross_Id,
        ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY
                                                   t.Client_Id,
                                                   ps.Eor_Employee_Id,
                                                   sr.Rule_Id
                                               ORDER BY
                                                   tcg.Work_End_Date
                                              ), tcg.Work_Start_Date
              )                                                AS Previous_Work_End_Date,
        tcg.Work_Start_Date,
        tcg.Work_End_Date,
        DATEDIFF(
                    DAY, ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY
                                                                    t.Client_Id,
                                                                    ps.Eor_Employee_Id,
                                                                    sr.Rule_Id
                                                                ORDER BY
                                                                    tcg.Work_End_Date
                                                               ), tcg.Work_Start_Date
                               ), tcg.Work_Start_Date
                )                                              AS Days_Gap,
        CONVERT(   DECIMAL(18, 6), CASE
                                       WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                                            AND pt.Is_Sicktime_Accrual = 1
                                           THEN
                                           tcg.Sick_Time_Hours
                                       ELSE
                                           0
                                   END
               )                                               AS totalWorkedHours,
        CONVERT(
                   DECIMAL(18, 6),
                   CASE
                       WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                            AND pt.Is_Sicktime_Accrual = 1
                           THEN
                           IIF((tcg.Sick_Time_Hours * sr.Accrual_Rate) = 0,
                               0,
                               IIF(sr.Accrual_Min_Hours = 0,
                               0,
                               (tcg.Sick_Time_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours))
                       ELSE
                           0
                   END
               )                                               AS totalAccruedHours,
        CONVERT(   DECIMAL(18, 6), CASE
                                       WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                                            AND ISNULL(pt.Is_Sick_Pay, 0) = 1
                                           THEN
                                           tcg.Sick_Time_Hours
                                       ELSE
                                           0
                                   END
               )                                               AS totalSickTakenHours,
        CONVERT(   DECIMAL(18, 6), CASE
                                       WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                                            AND pt.Is_Sicktime_Accrual = 1
                                           THEN
                                           tcg.Sick_Time_Hours
                                       ELSE
                                           0
                                   END
               )                                               AS totalPrevWorkedHours,
        CONVERT(
                   DECIMAL(18, 6),
                   CASE
                       WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                            AND pt.Is_Sicktime_Accrual = 1
                           THEN
                           IIF((tcg.Sick_Time_Hours * sr.Accrual_Rate) = 0,
                               0,
                               IIF(sr.Accrual_Min_Hours = 0,
                               0,
                               (tcg.Sick_Time_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours))
                       ELSE
                           0
                   END
               )                                               AS totalPrevAccruedHours,
        CONVERT(   DECIMAL(18, 6), CASE
                                       WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                                            AND ISNULL(pt.Is_Sick_Pay, 0) = 1
                                           THEN
                                           tcg.Sick_Time_Hours
                                       ELSE
                                           0
                                   END
               )                                               AS totalPrevSickTakenHours,
        CONVERT(DECIMAL(18, 6), 0)                             AS PYC,
        tcg.G_Hours                                            AS workedhours,
        0                                                      AS rehire,
        CONVERT(DATE, NULL)                                    AS rehireDate,
        CONVERT(BIT, 0)                                        AS isDeleted,
        IIF(YEAR(tcg.Work_Start_Date) < YEAR(GETDATE()), 0, 1) AS isCurrentYear
INTO
        #tempsickhourdetails_H
FROM
        #test_sick_data                         t
    JOIN
        CapsPay.Ps_Pay_Sheet                    ps
            ON ps.Eor_Employee_Id = t.Eor_Employee_Id
               AND ps.Is_Deleted = 0
    JOIN
        CapsPay.Pr_Invoice_Group                ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
               AND t.Client_Id = ig.Client_Id
    JOIN
        CapsPay.Tc_Timecard_Header              tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
    JOIN
        CapsPay.Tc_Timecard_Gross               tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
               AND t.Work_State = tcg.Work_State
    JOIN
        CapsPay.Pr_Pay_Type                     pt
            ON pt.Pay_Type_Id = tcg.Pay_Type_Id
               AND pt.Is_Deleted = 0
    JOIN
        CapsPay.Cl_Project_Location             projloc
            ON projloc.Project_Location_Id = tcg.Project_Location_Id
               AND projloc.Is_Deleted = 0
    JOIN
        #Sick_Time_Accrual_Rule_H               sr
            ON sr.State = tcg.Work_State
               AND sr.Effective_Date <= tcg.Work_Start_Date
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
               AND sr.Rule_Id = t.rule_id
    JOIN
        CapsPay.Sick_Time_City_Zip_Code_Mapping zip
            ON zip.State = tcg.Work_State
               AND projloc.Zip
               BETWEEN zip.zip_from AND zip.zip_to
               AND zip.is_deleted = 0
               AND tcg.Work_Start_Date >= zip.effective_date
               AND sr.Rule_Id = zip.sick_rule_id
WHERE
        ig.Is_Sent_To_Accounting = 1
        AND
            (
                pt.Is_Sicktime_Accrual = 1
                OR pt.Is_Sick_Pay = 1
            )
        AND
            (
                zip.Sick_Time_City_Zip_Code_Mapping_Id IS NULL
                OR ISNULL(sr.City, '') = zip.City
            )
        AND
            (
                @holdReleaseOn IS NULL
                OR ig.Hold_Release_On < @holdReleaseOn
            );

INSERT INTO #tempsickhourdetails_H
            SELECT
                    ps.Eor_Employee_Id,
                    t.Client_Id,
                    sr.Rule_Id,
                    tcg.Timecard_Gross_Id,
                    ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY
                                                               t.Client_Id,
                                                               ps.Eor_Employee_Id,
                                                               sr.Rule_Id
                                                           ORDER BY
                                                               ps.Pay_Date,
                                                               tcg.Work_End_Date
                                                          ), tcg.Work_Start_Date
                          )                                                AS Previous_Work_End_Date,
                    tcg.Work_Start_Date,
                    tcg.Work_End_Date,
                    DATEDIFF(
                                DAY, ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY
                                                                                t.Client_Id,
                                                                                ps.Eor_Employee_Id,
                                                                                sr.Rule_Id
                                                                            ORDER BY
                                                                                tcg.Work_End_Date
                                                                           ), tcg.Work_Start_Date
                                           ), tcg.Work_Start_Date
                            )                                              AS Days_Gap,
                    CONVERT(   DECIMAL(18, 6), CASE
                                                   WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                                                        AND pt.Is_Sicktime_Accrual = 1
                                                       THEN
                                                       tcg.Sick_Time_Hours
                                                   ELSE
                                                       0
                                               END
                           )                                               AS totalWorkedHours,
                    CONVERT(
                               DECIMAL(18, 6),
                               CASE
                                   WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                                        AND pt.Is_Sicktime_Accrual = 1
                                       THEN
                                       IIF((tcg.Sick_Time_Hours * sr.Accrual_Rate) = 0,
                                           0,
                                           IIF(sr.Accrual_Min_Hours = 0,
                                           0,
                                           (tcg.Sick_Time_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours))
                                   ELSE
                                       0
                               END
                           )                                               AS totalAccruedHours,
                    CONVERT(   DECIMAL(18, 6), CASE
                                                   WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                                                        AND ISNULL(pt.Is_Sick_Pay, 0) = 1
                                                       THEN
                                                       tcg.Sick_Time_Hours
                                                   ELSE
                                                       0
                                               END
                           )                                               AS totalSickTakenHours,
                    CONVERT(   DECIMAL(18, 6), CASE
                                                   WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                                                        AND pt.Is_Sicktime_Accrual = 1
                                                       THEN
                                                       tcg.Sick_Time_Hours
                                                   ELSE
                                                       0
                                               END
                           )                                               AS totalPrevWorkedHours,
                    CONVERT(
                               DECIMAL(18, 6),
                               CASE
                                   WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                                        AND pt.Is_Sicktime_Accrual = 1
                                       THEN
                                       IIF((tcg.Sick_Time_Hours * sr.Accrual_Rate) = 0,
                                           0,
                                           IIF(sr.Accrual_Min_Hours = 0,
                                           0,
                                           (tcg.Sick_Time_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours))
                                   ELSE
                                       0
                               END
                           )                                               AS totalPrevAccruedHours,
                    CONVERT(   DECIMAL(18, 6), CASE
                                                   WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                                                        AND ISNULL(pt.Is_Sick_Pay, 0) = 1
                                                       THEN
                                                       tcg.Sick_Time_Hours
                                                   ELSE
                                                       0
                                               END
                           )                                               AS totalPrevSickTakenHours,
                    CONVERT(DECIMAL(18, 6), 0)                             AS PYC,
                    tcg.G_Hours                                            AS workedhours,
                    0                                                      AS rehire,
                    CONVERT(DATE, NULL)                                    AS rehireDate,
                    CONVERT(BIT, 0)                                        AS isDeleted,
                    IIF(YEAR(tcg.Work_Start_Date) < YEAR(GETDATE()), 0, 1) AS isCurrentYear
            FROM
                    #test_sick_data             t
                JOIN
                    CapsPay.Ps_Pay_Sheet        ps
                        ON ps.Eor_Employee_Id = t.Eor_Employee_Id
                           AND ps.Is_Deleted = 0
                JOIN
                    CapsPay.Pr_Invoice_Group    ig
                        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                           AND ig.Is_Deleted = 0
                           AND t.Client_Id = ig.Client_Id
                JOIN
                    CapsPay.Tc_Timecard_Header  tch
                        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                           AND tch.Is_Deleted = 0
                JOIN
                    CapsPay.Tc_Timecard_Gross   tcg
                        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tcg.Is_Deleted = 0
                           AND t.Work_State = tcg.Work_State
                JOIN
                    CapsPay.Pr_Pay_Type         pt
                        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                           AND pt.Is_Deleted = 0
                JOIN
                    CapsPay.Cl_Project_Location projloc
                        ON projloc.Project_Location_Id = tcg.Project_Location_Id
                           AND projloc.Is_Deleted = 0
                JOIN
                    #Sick_Time_Accrual_Rule_H   sr
                        ON sr.State = tcg.Work_State
                           AND sr.Effective_Date <= tcg.Work_Start_Date
                           AND sr.Is_Deleted = 0
                           AND sr.Is_Active = 1
                           AND sr.Rule_Id = t.rule_id
            WHERE
                    ig.Is_Sent_To_Accounting = 1
                    AND
                        (
                            pt.Is_Sicktime_Accrual = 1
                            OR pt.Is_Sick_Pay = 1
                        )
                    AND ISNULL(sr.City, '') = ''
                    AND
                        (
                            @holdReleaseOn IS NULL
                            OR ig.Hold_Release_On < @holdReleaseOn
                        );

UPDATE
        t
SET
        t.rehireDate = Work_Start_Date,
        t.rehire = 1
FROM
        #tempsickhourdetails_H    t
    JOIN
        #Sick_Time_Accrual_Rule_H sr
            ON sr.Rule_Id = t.Rule_Id
               AND sr.Is_Carry_On_Rehire = 1
               AND sr.Rehired_Days > 0
               AND Days_Gap > sr.Rehired_Days;



DROP TABLE IF EXISTS #rehiredate_H;
SELECT
    t.Client_Id,
    t.Eor_Employee_Id,
    t.Rule_Id,
    MAX(t.rehireDate) AS rehireDate
INTO
    #rehiredate_H
FROM
    #tempsickhourdetails_H t
WHERE
    t.rehire = 1
GROUP BY
    t.Client_Id,
    t.Eor_Employee_Id,
    t.Rule_Id;

UPDATE
        t
SET
        t.isDeleted = 1
FROM
        #tempsickhourdetails_H t
    JOIN
        #rehiredate_H          r
            ON r.Client_Id = t.Client_Id
               AND r.Eor_Employee_Id = t.Eor_Employee_Id
               AND r.Rule_Id = t.Rule_Id
               AND t.Work_End_Date < r.rehireDate;
/*
DROP TABLE IF EXISTS #rehiredList2_H;
SELECT t.Client_Id,
       t.Eor_Employee_Id,
       t.Rule_Id,
       MAX(t.Work_End_Date) AS lastWorkedDate
INTO #rehiredList2_H
FROM #tempsickhourdetails_H t
    JOIN #Sick_Time_Accrual_Rule_H sr
        ON sr.Rule_Id = t.Rule_Id
WHERE t.isDeleted = 0
       AND sr.Is_Carry_On_Rehire = 1
           AND sr.Rehired_Days > 0
GROUP BY t.Client_Id,
         t.Eor_Employee_Id,
         t.Rule_Id
HAVING DATEDIFF(DAY, MAX(t.Work_End_Date), CONVERT(DATE, CONCAT('01/01/', YEAR(GETDATE())))) > MAX(sr.Rehired_Days);



UPDATE t
SET t.rehireDate = lastWorkedDate,
    t.rehire = 1
FROM #tempsickhourdetails_H t
    JOIN #rehiredList2_H r
        ON r.Rule_Id = t.Rule_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Client_Id = t.Client_Id
	WHERE t.isDeleted=0

DROP TABLE IF EXISTS #rehiredate_H2;
SELECT t.Client_Id,
       t.Eor_Employee_Id,
       t.Rule_Id,
       MAX(t.rehireDate) AS rehireDate
INTO #rehiredate_H2
FROM #tempsickhourdetails_H t
WHERE t.rehire = 1
      AND t.isDeleted = 0
GROUP BY t.Client_Id,
         t.Eor_Employee_Id,
         t.Rule_Id;

UPDATE t
SET t.isDeleted = 1
FROM #tempsickhourdetails_H t
    JOIN #rehiredate_H2 r
        ON r.Client_Id = t.Client_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Rule_Id = t.Rule_Id
           AND t.Work_End_Date <= r.rehireDate
           AND t.isDeleted = 0
	WHERE t.isDeleted=0
*/
DROP TABLE IF EXISTS #tempsickhours_H;
SELECT
    t.Eor_Employee_Id,
    t.Client_Id,
    t.Rule_Id,
    CONVERT(DECIMAL(18, 6), SUM(t.totalWorkedHours))        AS totalWorkedHours,
    CONVERT(DECIMAL(18, 6), SUM(t.totalAccruedHours))       AS totalAccruedHours,
    CONVERT(DECIMAL(18, 6), SUM(t.totalSickTakenHours))     AS totalSickTakenHours,
    SUM(t.totalPrevWorkedHours)                             AS totalPrevWorkedHours,
    CONVERT(DECIMAL(18, 6), SUM(t.totalPrevAccruedHours))   AS totalPrevAccruedHours,
    CONVERT(DECIMAL(18, 6), SUM(t.totalPrevSickTakenHours)) AS totalPrevSickTakenHours,
    CONVERT(DECIMAL(18, 6), 0)                              AS PYC,
    SUM(t.workedhours)                                      AS workedhours,
    YEAR(t.Work_Start_Date)                                 AS paidYear,
    ISNULL(t.isCurrentYear, 0)                              AS isCurrentYear,
    MAX(t.Work_End_Date)                                    AS lastWorkedDate
INTO
    #tempsickhours_H
FROM
    #tempsickhourdetails_H t
WHERE
    t.isDeleted = 0
GROUP BY
    t.Eor_Employee_Id,
    t.Client_Id,
    t.Rule_Id,
    ISNULL(t.isCurrentYear, 0),
    YEAR(t.Work_Start_Date);

DROP TABLE IF EXISTS #paidYears_H;
CREATE TABLE #paidYears_H
    (
        Id       INT IDENTITY(1, 1),
        paidyear INT
    );

INSERT INTO #paidYears_H
    (
        paidyear
    )
            SELECT DISTINCT
                   paidYear
            FROM
                   #tempsickhours_H
            ORDER BY
                   paidYear;

DECLARE @i INT = 1;
WHILE (@i <=
          (
              SELECT
                  COUNT(*)
              FROM
                  #paidYears_H
          )
      )
    BEGIN

        UPDATE
                t
        SET
                t.PYC = tp.PYC
        FROM
                #tempsickhours_H t
            JOIN
                #paidYears_H     p
                    ON p.paidyear = t.paidYear
            JOIN
                #tempsickhours_H tp
                    ON tp.Client_Id = t.Client_Id
                       AND tp.Eor_Employee_Id = t.Eor_Employee_Id
                       AND tp.Rule_Id = t.Rule_Id
                       AND tp.paidYear < t.paidYear
        WHERE
                p.Id = @i
                AND tp.paidYear = p.paidyear - 1;

        UPDATE
            t
        SET
            t.PYC = 0
        FROM
            #tempsickhours_H t
        WHERE
            t.PYC IS NULL;

        UPDATE
                t
        SET
                t.totalPrevAccruedHours = IIF(sr.Max_Accrual_Per_Year > 0,
                                              IIF(sr.Max_Accrual_Per_Year < (t.PYC + t.totalPrevAccruedHours),
                                                  IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                                      0,
                                                      IIF(sr.Max_Accrual_Per_Year - (t.PYC + t.totalPrevAccruedHours) < 0,
                                                          IIF(t.PYC > t.totalPrevAccruedHours,
                                                              sr.Max_Accrual_Per_Year - t.PYC,
                                                              IIF(t.totalPrevAccruedHours > t.PYC,
                                                              (sr.Max_Accrual_Per_Year - t.PYC),
                                                              t.totalPrevAccruedHours)),
                                                          t.totalPrevAccruedHours)),
                                                  t.totalPrevAccruedHours),
                                              t.totalPrevAccruedHours)
        FROM
                #tempsickhours_H          t
            JOIN
                #paidYears_H              p
                    ON p.paidyear = t.paidYear
            JOIN
                #Sick_Time_Accrual_Rule_H sr
                    ON sr.Rule_Id = t.Rule_Id
                       AND sr.Is_Deleted = 0
                       AND sr.Is_Active = 1
        WHERE
                p.Id = @i;

        UPDATE
                t
        SET
                t.PYC = IIF(sr.Balance_Carry_Over_Cap > 0,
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
                t.totalPrevAccruedHours = IIF(sr.Max_Accrual_Per_Year > 0,
                                              IIF(sr.Max_Accrual_Per_Year < (t.PYC + t.totalPrevAccruedHours),
                                                  IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                                      0,
                                                      IIF(sr.Max_Accrual_Per_Year - (t.PYC + t.totalPrevAccruedHours) < 0,
                                                          IIF(t.PYC > t.totalPrevAccruedHours,
                                                              sr.Max_Accrual_Per_Year - t.PYC,
                                                              IIF(t.totalPrevAccruedHours > t.PYC,
                                                              (sr.Max_Accrual_Per_Year - t.PYC),
                                                              t.totalPrevAccruedHours)),
                                                          t.totalPrevAccruedHours)),
                                                  t.totalPrevAccruedHours),
                                              t.totalPrevAccruedHours)
        FROM
                #tempsickhours_H          t
            JOIN
                #paidYears_H              p
                    ON p.paidyear = t.paidYear
            JOIN
                #Sick_Time_Accrual_Rule_H sr
                    ON sr.Rule_Id = t.Rule_Id
                       AND sr.Is_Deleted = 0
                       AND sr.Is_Active = 1
        WHERE
                p.Id = @i;

        UPDATE
                t
        SET
                t.totalPrevAccruedHours = IIF(sr.Max_Accrual_Per_Year > 0,
                                              IIF(sr.Max_Accrual_Per_Year < (t.PYC + t.totalPrevAccruedHours),
                                                  IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                                      0,
                                                      IIF(sr.Max_Accrual_Per_Year - (t.PYC + t.totalPrevAccruedHours) < 0,
                                                          IIF(t.PYC > t.totalPrevAccruedHours,
                                                              sr.Max_Accrual_Per_Year - t.PYC,
                                                              IIF(t.totalPrevAccruedHours > t.PYC,
                                                              (sr.Max_Accrual_Per_Year - t.PYC),
                                                              t.totalPrevAccruedHours)),
                                                          t.totalPrevAccruedHours)),
                                                  t.totalPrevAccruedHours),
                                              t.totalPrevAccruedHours)
        FROM
                #tempsickhours_H          t
            JOIN
                #paidYears_H              p
                    ON p.paidyear = t.paidYear
            JOIN
                #Sick_Time_Accrual_Rule_H sr
                    ON sr.Rule_Id = t.Rule_Id
                       AND sr.Is_Deleted = 0
                       AND sr.Is_Active = 1
        WHERE
                p.Id = @i;

        SET @i = @i + 1;
    END;

UPDATE
        t
SET
        t.totalAccruedHours = IIF(sr.Max_Accrual_Per_Year > 0,
                                  IIF(sr.Max_Accrual_Per_Year < (t.PYC + t.totalAccruedHours),
                                      IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                          0,
                                          IIF(sr.Max_Accrual_Per_Year - (t.PYC + t.totalAccruedHours) < 0,
                                              IIF(t.PYC > t.totalAccruedHours,
                                                  sr.Max_Accrual_Per_Year - t.PYC,
                                                  IIF(t.totalAccruedHours > t.PYC,
                                                  (sr.Max_Accrual_Per_Year - t.PYC),
                                                  t.totalAccruedHours)),
                                              t.totalAccruedHours)),
                                      t.totalAccruedHours),
                                  t.totalAccruedHours)
FROM
        #tempsickhours_H                         t
    JOIN
        CapsPay.Sick_Time_Accrual_Processed_Data sp
            ON sp.Client_Id = t.Client_Id
               AND sp.Eor_Employee_Id = t.Eor_Employee_Id
               AND sp.rule_id = t.Rule_Id
               AND sp.is_deleted = 0
    JOIN
        #test_sick_data                          ts
            ON ts.Employee_Accrual_Id = sp.Employee_Accrual_Id
    JOIN
        #Sick_Time_Accrual_Rule_H                sr
            ON sr.Rule_Id = sp.rule_id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    JOIN
        #paidYears_H                             p
            ON p.paidyear = t.paidYear
WHERE
        sr.Max_Accrual_Per_Year > 0
        AND sr.Max_Accrual_Per_Year < (t.totalAccruedHours + t.PYC)
        AND p.paidyear = YEAR(GETDATE());

DROP TABLE IF EXISTS #tempsickhourdetails_C;
SELECT
        ps.Eor_Employee_Id,
        t.Client_Id,
        sr.Rule_Id,
        tcg.Timecard_Gross_Id,
        ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY
                                                   t.Client_Id,
                                                   ps.Eor_Employee_Id,
                                                   sr.Rule_Id --,
                                               -- YEAR(ps.Pay_Date)
                                               ORDER BY
                                                   tcg.Work_End_Date
                                              ), tcg.Work_Start_Date
              )                                                AS Previous_Work_End_Date,
        tcg.Work_Start_Date,
        tcg.Work_End_Date,
        DATEDIFF(
                    DAY, ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY
                                                                    t.Client_Id,
                                                                    ps.Eor_Employee_Id,
                                                                    sr.Rule_Id
                                                                ORDER BY
                                                                    tcg.Work_End_Date
                                                               ), tcg.Work_Start_Date
                               ), tcg.Work_Start_Date
                )                                              AS Days_Gap,
        CONVERT(   DECIMAL(18, 6), CASE
                                       WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                                            AND pt.Is_Sicktime_Accrual = 1
                                           THEN
                                           tcg.Sick_Time_Hours
                                       ELSE
                                           0
                                   END
               )                                               AS totalWorkedHours,
        CONVERT(
                   DECIMAL(18, 6),
                   CASE
                       WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                            AND pt.Is_Sicktime_Accrual = 1
                           THEN
                           IIF((tcg.Sick_Time_Hours * sr.Accrual_Rate) = 0,
                               0,
                               IIF(sr.Accrual_Min_Hours = 0,
                               0,
                               (tcg.Sick_Time_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours))
                       ELSE
                           0
                   END
               )                                               AS totalAccruedHours,
        CONVERT(   DECIMAL(18, 6), CASE
                                       WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                                            AND ISNULL(pt.Is_Sick_Pay, 0) = 1
                                           THEN
                                           tcg.Sick_Time_Hours
                                       ELSE
                                           0
                                   END
               )                                               AS totalSickTakenHours,
        CONVERT(   DECIMAL(18, 6), CASE
                                       WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                                            AND pt.Is_Sicktime_Accrual = 1
                                           THEN
                                           tcg.Sick_Time_Hours
                                       ELSE
                                           0
                                   END
               )                                               AS totalPrevWorkedHours,
        CONVERT(
                   DECIMAL(18, 6),
                   CASE
                       WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                            AND pt.Is_Sicktime_Accrual = 1
                           THEN
                           IIF((tcg.Sick_Time_Hours * sr.Accrual_Rate) = 0,
                               0,
                               IIF(sr.Accrual_Min_Hours = 0,
                               0,
                               (tcg.Sick_Time_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours))
                       ELSE
                           0
                   END
               )                                               AS totalPrevAccruedHours,
        CONVERT(   DECIMAL(18, 6), CASE
                                       WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                                            AND ISNULL(pt.Is_Sick_Pay, 0) = 1
                                           THEN
                                           tcg.Sick_Time_Hours
                                       ELSE
                                           0
                                   END
               )                                               AS totalPrevSickTakenHours,
        CONVERT(DECIMAL(18, 6), 0)                             AS PYC,
        tcg.G_Hours                                            AS workedhours,
        0                                                      AS rehire,
        CONVERT(DATE, NULL)                                    AS rehireDate,
        CONVERT(BIT, 0)                                        AS isDeleted,
        IIF(YEAR(tcg.Work_Start_Date) < YEAR(GETDATE()), 0, 1) AS isCurrentYear,
        sr.Accrual_Rate,
        sr.Accrual_Min_Hours
INTO
        #tempsickhourdetails_C
FROM
        #test_sick_data                         t
    JOIN
        CapsPay.Ps_Pay_Sheet                    ps
            ON ps.Eor_Employee_Id = t.Eor_Employee_Id
               AND ps.Is_Deleted = 0
    JOIN
        CapsPay.Pr_Invoice_Group                ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
               AND t.Client_Id = ig.Client_Id
    JOIN
        CapsPay.Tc_Timecard_Header              tch
            ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
    JOIN
        CapsPay.Tc_Timecard_Gross               tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
               AND t.Work_State = tcg.Work_State
    JOIN
        CapsPay.Pr_Pay_Type                     pt
            ON pt.Pay_Type_Id = tcg.Pay_Type_Id
               AND pt.Is_Deleted = 0
    JOIN
        CapsPay.Cl_Project_Location             projloc
            ON projloc.Project_Location_Id = tcg.Project_Location_Id
               AND projloc.Is_Deleted = 0
    JOIN
        #Sick_Time_Accrual_Rule_C               sr
            ON sr.State = tcg.Work_State
               AND sr.Effective_Date <= tcg.Work_Start_Date
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
               AND sr.Rule_Id = t.rule_id
    JOIN
        CapsPay.Sick_Time_City_Zip_Code_Mapping zip
            ON zip.State = tcg.Work_State
               AND projloc.Zip
               BETWEEN zip.zip_from AND zip.zip_to
               AND zip.is_deleted = 0
               AND tcg.Work_Start_Date >= zip.effective_date
               AND sr.Rule_Id = zip.sick_rule_id
WHERE
        ig.Is_Sent_To_Accounting = 1
        AND
            (
                pt.Is_Sicktime_Accrual = 1
                OR pt.Is_Sick_Pay = 1
            )
        AND
            (
                zip.Sick_Time_City_Zip_Code_Mapping_Id IS NULL
                OR ISNULL(sr.City, '') = zip.City
            )
        AND
            (
                @holdReleaseOn IS NULL
                OR ig.Hold_Release_On >= @holdReleaseOn
            )
        AND ig.Hold_Release_On <= @enddate;

INSERT INTO #tempsickhourdetails_C
            SELECT
                    ps.Eor_Employee_Id,
                    t.Client_Id,
                    sr.Rule_Id,
                    tcg.Timecard_Gross_Id,
                    ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY
                                                               t.Client_Id,
                                                               ps.Eor_Employee_Id,
                                                               sr.Rule_Id
                                                           ORDER BY
                                                               ps.Pay_Date,
                                                               tcg.Work_End_Date
                                                          ), tcg.Work_Start_Date
                          )                                                AS Previous_Work_End_Date,
                    tcg.Work_Start_Date,
                    tcg.Work_End_Date,
                    DATEDIFF(
                                DAY, ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY
                                                                                t.Client_Id,
                                                                                ps.Eor_Employee_Id,
                                                                                sr.Rule_Id
                                                                            ORDER BY
                                                                                tcg.Work_End_Date
                                                                           ), tcg.Work_Start_Date
                                           ), tcg.Work_Start_Date
                            )                                              AS Days_Gap,
                    CONVERT(   DECIMAL(18, 6), CASE
                                                   WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                                                        AND pt.Is_Sicktime_Accrual = 1
                                                       THEN
                                                       tcg.Sick_Time_Hours
                                                   ELSE
                                                       0
                                               END
                           )                                               AS totalWorkedHours,
                    CONVERT(
                               DECIMAL(18, 6),
                               CASE
                                   WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                                        AND pt.Is_Sicktime_Accrual = 1
                                       THEN
                                       IIF((tcg.Sick_Time_Hours * sr.Accrual_Rate) = 0,
                                           0,
                                           IIF(sr.Accrual_Min_Hours = 0,
                                           0,
                                           (tcg.Sick_Time_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours))
                                   ELSE
                                       0
                               END
                           )                                               AS totalAccruedHours,
                    CONVERT(   DECIMAL(18, 6), CASE
                                                   WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                                                        AND ISNULL(pt.Is_Sick_Pay, 0) = 1
                                                       THEN
                                                       tcg.Sick_Time_Hours
                                                   ELSE
                                                       0
                                               END
                           )                                               AS totalSickTakenHours,
                    CONVERT(   DECIMAL(18, 6), CASE
                                                   WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                                                        AND pt.Is_Sicktime_Accrual = 1
                                                       THEN
                                                       tcg.Sick_Time_Hours
                                                   ELSE
                                                       0
                                               END
                           )                                               AS totalPrevWorkedHours,
                    CONVERT(
                               DECIMAL(18, 6),
                               CASE
                                   WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                                        AND pt.Is_Sicktime_Accrual = 1
                                       THEN
                                       IIF((tcg.Sick_Time_Hours * sr.Accrual_Rate) = 0,
                                           0,
                                           IIF(sr.Accrual_Min_Hours = 0,
                                           0,
                                           (tcg.Sick_Time_Hours * sr.Accrual_Rate) / sr.Accrual_Min_Hours))
                                   ELSE
                                       0
                               END
                           )                                               AS totalPrevAccruedHours,
                    CONVERT(   DECIMAL(18, 6), CASE
                                                   WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                                                        AND ISNULL(pt.Is_Sick_Pay, 0) = 1
                                                       THEN
                                                       tcg.Sick_Time_Hours
                                                   ELSE
                                                       0
                                               END
                           )                                               AS totalPrevSickTakenHours,
                    CONVERT(DECIMAL(18, 6), 0)                             AS PYC,
                    tcg.G_Hours                                            AS workedhours,
                    0                                                      AS rehire,
                    CONVERT(DATE, NULL)                                    AS rehireDate,
                    CONVERT(BIT, 0)                                        AS isDeleted,
                    IIF(YEAR(tcg.Work_Start_Date) < YEAR(GETDATE()), 0, 1) AS isCurrentYear,
                    sr.Accrual_Rate,
                    sr.Accrual_Min_Hours
            FROM
                    #test_sick_data             t
                JOIN
                    CapsPay.Ps_Pay_Sheet        ps
                        ON ps.Eor_Employee_Id = t.Eor_Employee_Id
                           AND ps.Is_Deleted = 0
                JOIN
                    CapsPay.Pr_Invoice_Group    ig
                        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                           AND ig.Is_Deleted = 0
                           AND t.Client_Id = ig.Client_Id
                JOIN
                    CapsPay.Tc_Timecard_Header  tch
                        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                           AND tch.Is_Deleted = 0
                JOIN
                    CapsPay.Tc_Timecard_Gross   tcg
                        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tcg.Is_Deleted = 0
                           AND t.Work_State = tcg.Work_State
                JOIN
                    CapsPay.Pr_Pay_Type         pt
                        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                           AND pt.Is_Deleted = 0
                JOIN
                    CapsPay.Cl_Project_Location projloc
                        ON projloc.Project_Location_Id = tcg.Project_Location_Id
                           AND projloc.Is_Deleted = 0
                JOIN
                    #Sick_Time_Accrual_Rule_C   sr
                        ON sr.State = tcg.Work_State
                           AND sr.Effective_Date <= tcg.Work_Start_Date
                           AND sr.Is_Deleted = 0
                           AND sr.Is_Active = 1
                           AND sr.Rule_Id = t.rule_id
            WHERE
                    ig.Is_Sent_To_Accounting = 1
                    AND
                        (
                            pt.Is_Sicktime_Accrual = 1
                            OR pt.Is_Sick_Pay = 1
                        )
                    AND ISNULL(sr.City, '') = ''
                    AND
                        (
                            @holdReleaseOn IS NULL
                            OR ig.Hold_Release_On >= @holdReleaseOn
                        )
                    AND ig.Hold_Release_On <= @enddate;


UPDATE
        t
SET
        t.rehireDate = Work_Start_Date,
        t.rehire = 1
FROM
        #tempsickhourdetails_C    t
    JOIN
        #Sick_Time_Accrual_Rule_C sr
            ON sr.Rule_Id = t.Rule_Id
               AND sr.Is_Carry_On_Rehire = 1
               AND sr.Rehired_Days > 0
               AND Days_Gap > sr.Rehired_Days;



DROP TABLE IF EXISTS #rehiredate_C;
SELECT
    t.Client_Id,
    t.Eor_Employee_Id,
    t.Rule_Id,
    MAX(t.rehireDate) AS rehireDate
INTO
    #rehiredate_C
FROM
    #tempsickhourdetails_C t
WHERE
    t.rehire = 1
GROUP BY
    t.Client_Id,
    t.Eor_Employee_Id,
    t.Rule_Id;

UPDATE
        t
SET
        t.isDeleted = 1
FROM
        #tempsickhourdetails_C t
    JOIN
        #rehiredate_C          r
            ON r.Client_Id = t.Client_Id
               AND r.Eor_Employee_Id = t.Eor_Employee_Id
               AND r.Rule_Id = t.Rule_Id
               AND t.Work_End_Date < r.rehireDate;
/*
DROP TABLE IF EXISTS #rehiredList2_C;
SELECT t.Client_Id,
       t.Eor_Employee_Id,
       t.Rule_Id,
       MAX(t.Work_End_Date) AS lastWorkedDate
INTO #rehiredList2_C
FROM #tempsickhourdetails_C t
    JOIN #Sick_Time_Accrual_Rule_C sr
        ON sr.Rule_Id = t.Rule_Id
WHERE t.isDeleted = 0
       AND sr.Is_Carry_On_Rehire = 1
           AND sr.Rehired_Days > 0
GROUP BY t.Client_Id,
         t.Eor_Employee_Id,
         t.Rule_Id
HAVING DATEDIFF(DAY, MAX(t.Work_End_Date), CONVERT(DATE, CONCAT('01/01/', YEAR(GETDATE())))) > MAX(sr.Rehired_Days);

UPDATE t
SET t.rehireDate = lastWorkedDate,
    t.rehire = 1
FROM #tempsickhourdetails_C t
    JOIN #rehiredList2_C r
        ON r.Rule_Id = t.Rule_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Client_Id = t.Client_Id
	WHERE t.isDeleted=0

DROP TABLE IF EXISTS #rehiredate_C2;
SELECT t.Client_Id,
       t.Eor_Employee_Id,
       t.Rule_Id,
       MAX(t.rehireDate) AS rehireDate
INTO #rehiredate_C2
FROM #tempsickhourdetails_C t
WHERE t.rehire = 1
      AND t.isDeleted = 0
GROUP BY t.Client_Id,
         t.Eor_Employee_Id,
         t.Rule_Id;

UPDATE t
SET t.isDeleted = 1
FROM #tempsickhourdetails_C t
    JOIN #rehiredate_C2 r
        ON r.Client_Id = t.Client_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Rule_Id = t.Rule_Id
           AND t.Work_End_Date <= r.rehireDate
           AND t.isDeleted = 0
	WHERE t.isDeleted=0
*/

;WITH currentfirst_date
AS (   SELECT
           t.Eor_Employee_Id,
           t.Client_Id,
           t.Rule_Id,
           MIN(t.Work_Start_Date) AS Work_Start_Date
       FROM
           #tempsickhourdetails_C t
       GROUP BY
           t.Eor_Employee_Id,
           t.Client_Id,
           t.Rule_Id),
      histlastdate
AS (   SELECT
           t.Eor_Employee_Id,
           t.Client_Id,
           t.Rule_Id,
           MAX(t.lastWorkedDate) AS Work_End_Date
       FROM
           #tempsickhours_H t
       GROUP BY
           t.Eor_Employee_Id,
           t.Client_Id,
           t.Rule_Id)
UPDATE
        h
SET
        h.totalPrevWorkedHours = 0,
        h.totalPrevSickTakenHours = 0,
		h.PYC=0
FROM
        #tempsickhours_H    h
    JOIN
        currentfirst_date         c
            ON c.Client_Id = h.Client_Id
               AND c.Eor_Employee_Id = h.Eor_Employee_Id
               AND c.Rule_Id = h.Rule_Id
    JOIN
        histlastdate              hl
            ON hl.Client_Id = h.Client_Id
               AND hl.Eor_Employee_Id = h.Eor_Employee_Id
               AND hl.Rule_Id = h.Rule_Id
    JOIN
        #Sick_Time_Accrual_Rule_C sr
            ON sr.Rule_Id = h.Rule_Id
               AND sr.Is_Carry_On_Rehire = 1
               AND sr.Rehired_Days > 0
               AND DATEDIFF(DAY, hl.Work_End_Date, c.Work_Start_Date) > sr.Rehired_Days






DROP TABLE IF EXISTS #tempsickhours_C;
SELECT
    t.Eor_Employee_Id,
    t.Client_Id,
    t.Rule_Id,
    CONVERT(DECIMAL(18, 6), SUM(t.totalWorkedHours))        AS totalWorkedHours,
    CONVERT(DECIMAL(18, 6), 0)                              AS totalAccruedHours,
    CONVERT(DECIMAL(18, 6), SUM(t.totalSickTakenHours))     AS totalSickTakenHours,
    SUM(t.totalPrevWorkedHours)                             AS totalPrevWorkedHours,
    CONVERT(DECIMAL(18, 6), 0)                              AS totalPrevAccruedHours,
    CONVERT(DECIMAL(18, 6), SUM(t.totalPrevSickTakenHours)) AS totalPrevSickTakenHours,
    CONVERT(DECIMAL(18, 6), 0)                              AS PYC,
    SUM(t.workedhours)                                      AS workedhours,
    YEAR(t.Work_Start_Date)                                 AS paidYear,
    ISNULL(t.isCurrentYear, 0)                              AS isCurrentYear,
    MAX(t.Work_End_Date)                                    AS lastWorkedDate,
    MAX(t.Accrual_Rate)                                     AS Accrual_Rate,
    MAX(t.Accrual_Min_Hours)                                AS Accrual_Min_Hours
INTO
    #tempsickhours_C
FROM
    #tempsickhourdetails_C t
WHERE
    t.isDeleted = 0
GROUP BY
    t.Eor_Employee_Id,
    t.Client_Id,
    t.Rule_Id,
    ISNULL(t.isCurrentYear, 0),
    YEAR(t.Work_Start_Date);

UPDATE
    t
SET
    totalAccruedHours = CONVERT(
                                   DECIMAL(18, 6),
                                   IIF((t.totalWorkedHours * t.Accrual_Rate) = 0,
                                       0,
                                       IIF(t.Accrual_Min_Hours = 0,
                                           0,
                                           (t.totalWorkedHours * t.Accrual_Rate) / t.Accrual_Min_Hours))
                               ),
    t.totalPrevAccruedHours = CONVERT(
                                         DECIMAL(18, 6),
                                         IIF((t.totalPrevWorkedHours * t.Accrual_Rate) = 0,
                                             0,
                                             IIF(t.Accrual_Min_Hours = 0,
                                                 0,
                                                 (t.totalPrevWorkedHours * t.Accrual_Rate) / t.Accrual_Min_Hours))
                                     )
FROM
    #tempsickhours_C t;


DROP TABLE IF EXISTS #tempsickhours_Rehire;
SELECT
    t.Eor_Employee_Id,
    t.Client_Id,
    t.Rule_Id,
    YEAR(t.Work_Start_Date)    AS paidYear,
    0                          AS totalWorkedHours,
    0                          AS totalAccruedHours,
    0                          AS totalSickTakenHours,
    0                          AS totalPrevAccruedHours,
    0                          AS totalPrevSickTakenHours,
    0                          AS PYC,
    0                          AS workedhours,
    ISNULL(t.isCurrentYear, 0) AS isCurrentYear
INTO
    #tempsickhours_Rehire
FROM
    #tempsickhourdetails_H t
WHERE
    NOT EXISTS
    (
        SELECT
            1
        FROM
            #tempsickhours_H th
        WHERE
            t.Eor_Employee_Id = th.Eor_Employee_Id
            AND t.Client_Id = th.Client_Id
            AND t.Rule_Id = th.Rule_Id
    )
GROUP BY
    t.Eor_Employee_Id,
    t.Client_Id,
    t.Rule_Id,
    ISNULL(t.isCurrentYear, 0),
    YEAR(t.Work_Start_Date);

DROP TABLE IF EXISTS #paidYears_C;
CREATE TABLE #paidYears_C
    (
        Id       INT IDENTITY(1, 1),
        paidyear INT
    );

INSERT INTO #paidYears_C
    (
        paidyear
    )
            SELECT DISTINCT
                   paidYear
            FROM
                   #tempsickhours_C
            ORDER BY
                   paidYear;

DECLARE @j INT = 1;
WHILE (@j <=
          (
              SELECT
                  COUNT(*)
              FROM
                  #paidYears_C
          )
      )
    BEGIN

        UPDATE
                t
        SET
                t.PYC = tp.PYC
        FROM
                #tempsickhours_C t
            JOIN
                #paidYears_C     p
                    ON p.paidyear = t.paidYear
            JOIN
                #tempsickhours_C tp
                    ON tp.Client_Id = t.Client_Id
                       AND tp.Eor_Employee_Id = t.Eor_Employee_Id
                       AND tp.Rule_Id = t.Rule_Id
                       AND tp.paidYear < t.paidYear
        WHERE
                p.Id = @j
                AND tp.paidYear = p.paidyear - 1;

        UPDATE
            t
        SET
            t.PYC = 0
        FROM
            #tempsickhours_C t
        WHERE
            t.PYC IS NULL;

        UPDATE
                t
        SET
                t.totalPrevAccruedHours = IIF(sr.Max_Accrual_Per_Year > 0,
                                              IIF(sr.Max_Accrual_Per_Year < (t.PYC + t.totalPrevAccruedHours),
                                                  IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                                      0,
                                                      IIF(sr.Max_Accrual_Per_Year - (t.PYC + t.totalPrevAccruedHours) < 0,
                                                          IIF(t.PYC > t.totalPrevAccruedHours,
                                                              sr.Max_Accrual_Per_Year - t.PYC,
                                                              IIF(t.totalPrevAccruedHours > t.PYC,
                                                              (sr.Max_Accrual_Per_Year - t.PYC),
                                                              t.totalPrevAccruedHours)),
                                                          t.totalPrevAccruedHours)),
                                                  t.totalPrevAccruedHours),
                                              t.totalPrevAccruedHours)
        FROM
                #tempsickhours_C          t
            JOIN
                #paidYears_C              p
                    ON p.paidyear = t.paidYear
            JOIN
                #Sick_Time_Accrual_Rule_C sr
                    ON sr.Rule_Id = t.Rule_Id
                       AND sr.Is_Deleted = 0
                       AND sr.Is_Active = 1
        WHERE
                p.Id = @j;

        UPDATE
                t
        SET
                t.PYC = IIF(sr.Balance_Carry_Over_Cap > 0,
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
                t.totalPrevAccruedHours = IIF(sr.Max_Accrual_Per_Year > 0,
                                              IIF(sr.Max_Accrual_Per_Year < (t.PYC + t.totalPrevAccruedHours),
                                                  IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                                      0,
                                                      IIF(sr.Max_Accrual_Per_Year - (t.PYC + t.totalPrevAccruedHours) < 0,
                                                          IIF(t.PYC > t.totalPrevAccruedHours,
                                                              sr.Max_Accrual_Per_Year - t.PYC,
                                                              IIF(t.totalPrevAccruedHours > t.PYC,
                                                              (sr.Max_Accrual_Per_Year - t.PYC),
                                                              t.totalPrevAccruedHours)),
                                                          t.totalPrevAccruedHours)),
                                                  t.totalPrevAccruedHours),
                                              t.totalPrevAccruedHours)
        FROM
                #tempsickhours_C          t
            JOIN
                #paidYears_C              p
                    ON p.paidyear = t.paidYear
            JOIN
                #Sick_Time_Accrual_Rule_C sr
                    ON sr.Rule_Id = t.Rule_Id
                       AND sr.Is_Deleted = 0
                       AND sr.Is_Active = 1
        WHERE
                p.Id = @j;

        UPDATE
                t
        SET
                t.totalPrevAccruedHours = IIF(sr.Max_Accrual_Per_Year > 0,
                                              IIF(sr.Max_Accrual_Per_Year < (t.PYC + t.totalPrevAccruedHours),
                                                  IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                                      0,
                                                      IIF(sr.Max_Accrual_Per_Year - (t.PYC + t.totalPrevAccruedHours) < 0,
                                                          IIF(t.PYC > t.totalPrevAccruedHours,
                                                              sr.Max_Accrual_Per_Year - t.PYC,
                                                              IIF(t.totalPrevAccruedHours > t.PYC,
                                                              (sr.Max_Accrual_Per_Year - t.PYC),
                                                              t.totalPrevAccruedHours)),
                                                          t.totalPrevAccruedHours)),
                                                  t.totalPrevAccruedHours),
                                              t.totalPrevAccruedHours)
        FROM
                #tempsickhours_C          t
            JOIN
                #paidYears_C              p
                    ON p.paidyear = t.paidYear
            JOIN
                #Sick_Time_Accrual_Rule_C sr
                    ON sr.Rule_Id = t.Rule_Id
                       AND sr.Is_Deleted = 0
                       AND sr.Is_Active = 1
        WHERE
                p.Id = @j;

        SET @j = @j + 1;
    END;

UPDATE
        t
SET
        t.totalAccruedHours = IIF(sr.Max_Accrual_Per_Year > 0,
                                  IIF(sr.Max_Accrual_Per_Year < (t.PYC + t.totalAccruedHours),
                                      IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                          0,
                                          IIF(sr.Max_Accrual_Per_Year - (t.PYC + t.totalAccruedHours) < 0,
                                              IIF(t.PYC > t.totalAccruedHours,
                                                  sr.Max_Accrual_Per_Year - t.PYC,
                                                  IIF(t.totalAccruedHours > t.PYC,
                                                  (sr.Max_Accrual_Per_Year - t.PYC),
                                                  t.totalAccruedHours)),
                                              t.totalAccruedHours)),
                                      t.totalAccruedHours),
                                  t.totalAccruedHours)
FROM
        #tempsickhours_C                         t
    JOIN
        CapsPay.Sick_Time_Accrual_Processed_Data sp
            ON sp.Client_Id = t.Client_Id
               AND sp.Eor_Employee_Id = t.Eor_Employee_Id
               AND sp.rule_id = t.Rule_Id
               AND sp.is_deleted = 0
    JOIN
        #test_sick_data                          ts
            ON ts.Employee_Accrual_Id = sp.Employee_Accrual_Id
    JOIN
        #Sick_Time_Accrual_Rule_C                sr
            ON sr.Rule_Id = sp.rule_id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    JOIN
        #paidYears_C                             p
            ON p.paidyear = t.paidYear
WHERE
        sr.Max_Accrual_Per_Year > 0
        AND sr.Max_Accrual_Per_Year < (t.totalAccruedHours + t.PYC)
        AND p.paidyear = YEAR(GETDATE());



--SELECT c.*,h.*
UPDATE
        c
SET
        c.PYC = IIF(sr.Balance_Carry_Over_Cap > 0,
                    IIF(sr.Balance_Carry_Over_Cap < (c.PYC + h.PYC), sr.Balance_Carry_Over_Cap, (c.PYC + h.PYC)),
                    c.PYC + h.PYC)
FROM
        #tempsickhours_C          c
    JOIN
        #tempsickhours_H          h
            ON h.Rule_Id = c.Rule_Id
               AND h.Eor_Employee_Id = c.Eor_Employee_Id
               AND h.Client_Id = c.Client_Id
    JOIN
        (
            SELECT
                Eor_Employee_Id,
                MAX(paidYear)  AS paidYear,
                Rule_Id,
                Client_Id
            FROM
                #tempsickhours_H
            GROUP BY
                Eor_Employee_Id,
                Rule_Id,
                Client_Id
        )                         maxhistory
            ON maxhistory.Client_Id = h.Client_Id
               AND maxhistory.Eor_Employee_Id = h.Eor_Employee_Id
               AND maxhistory.Rule_Id = h.Rule_Id
               AND maxhistory.paidYear = h.paidYear
    JOIN
        #Sick_Time_Accrual_Rule_C sr
            ON sr.Rule_Id = c.Rule_Id
WHERE
        c.isCurrentYear = 1;

UPDATE
        c
SET
        c.totalAccruedHours = IIF(sr.Max_Accrual_Per_Year > 0,
                                  IIF(sr.Max_Accrual_Per_Year < (c.PYC + c.totalAccruedHours),
                                      IIF(sr.Max_Accrual_Per_Year <= c.PYC,
                                          0,
                                          IIF(sr.Max_Accrual_Per_Year - (c.PYC + c.totalAccruedHours) < 0,
                                              IIF(c.PYC > c.totalAccruedHours,
                                                  sr.Max_Accrual_Per_Year - c.PYC,
                                                  IIF(c.totalAccruedHours > c.PYC,
                                                  (sr.Max_Accrual_Per_Year - c.PYC),
                                                  c.totalAccruedHours)),
                                              c.totalAccruedHours)),
                                      c.totalAccruedHours),
                                  c.totalAccruedHours)
FROM
        #tempsickhours_C          c
    JOIN
        #Sick_Time_Accrual_Rule_C sr
            ON sr.Rule_Id = c.Rule_Id
WHERE
        c.isCurrentYear = 1;


DROP TABLE IF EXISTS #missingcurrentemployees;
SELECT
    h.Eor_Employee_Id,
    h.Client_Id,
    h.Rule_Id,
    MAX(h.paidYear) AS paidyear
INTO
    #missingcurrentemployees
FROM
    #tempsickhours_H h
WHERE
    NOT EXISTS
    (
        SELECT
            1
        FROM
            #tempsickhours_C c
        WHERE
            h.Eor_Employee_Id = c.Eor_Employee_Id
            AND h.Client_Id = c.Client_Id
            AND h.Rule_Id = c.Rule_Id
    )
GROUP BY
    h.Eor_Employee_Id,
    h.Client_Id,
    h.Rule_Id;

INSERT INTO #tempsickhours_C
    (
        Eor_Employee_Id,
        Client_Id,
        Rule_Id,
        paidYear,
        totalWorkedHours,
        totalAccruedHours,
        totalSickTakenHours,
        totalPrevAccruedHours,
        totalPrevSickTakenHours,
        PYC,
        workedhours,
        isCurrentYear
    )
            SELECT
                    h.Eor_Employee_Id,
                    h.Client_Id,
                    h.Rule_Id,
                    h.paidYear,
                    h.totalWorkedHours,
                    h.totalAccruedHours,
                    h.totalSickTakenHours,
                    h.totalPrevAccruedHours,
                    h.totalPrevSickTakenHours,
                    h.PYC,
                    h.workedhours,
                    1 AS isCurrentYear
            FROM
                    #tempsickhours_H         h
                JOIN
                    #missingcurrentemployees m
                        ON m.Client_Id = h.Client_Id
                           AND m.Eor_Employee_Id = h.Eor_Employee_Id
                           AND m.paidyear = h.paidYear
                           AND m.Rule_Id = h.Rule_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        #tempsickhours_C c
                    WHERE
                        h.Eor_Employee_Id = c.Eor_Employee_Id
                        AND h.Client_Id = c.Client_Id
                        AND h.Rule_Id = c.Rule_Id
                );


DROP TABLE IF EXISTS #missingrehireemployees;
SELECT
    h.Eor_Employee_Id,
    h.Client_Id,
    h.Rule_Id,
    MAX(h.paidYear) AS paidyear
INTO
    #missingrehireemployees
FROM
    #tempsickhours_Rehire h
WHERE
    NOT EXISTS
    (
        SELECT
            1
        FROM
            #tempsickhours_C c
        WHERE
            h.Eor_Employee_Id = c.Eor_Employee_Id
            AND h.Client_Id = c.Client_Id
            AND h.Rule_Id = c.Rule_Id
    )
GROUP BY
    h.Eor_Employee_Id,
    h.Client_Id,
    h.Rule_Id;

INSERT INTO #tempsickhours_C
    (
        Eor_Employee_Id,
        Client_Id,
        Rule_Id,
        paidYear,
        totalWorkedHours,
        totalAccruedHours,
        totalSickTakenHours,
        totalPrevAccruedHours,
        totalPrevSickTakenHours,
        PYC,
        workedhours,
        isCurrentYear
    )
            SELECT
                    h.Eor_Employee_Id,
                    h.Client_Id,
                    h.Rule_Id,
                    h.paidYear,
                    h.totalWorkedHours,
                    h.totalAccruedHours,
                    h.totalSickTakenHours,
                    h.totalPrevAccruedHours,
                    h.totalPrevSickTakenHours,
                    h.PYC,
                    h.workedhours,
                    1 AS isCurrentYear
            FROM
                    #tempsickhours_Rehire   h
                JOIN
                    #missingrehireemployees m
                        ON m.Client_Id = h.Client_Id
                           AND m.Eor_Employee_Id = h.Eor_Employee_Id
                           AND m.paidyear = h.paidYear
                           AND m.Rule_Id = h.Rule_Id
            WHERE
                    NOT EXISTS
                (
                    SELECT
                        1
                    FROM
                        #tempsickhours_C c
                    WHERE
                        h.Eor_Employee_Id = c.Eor_Employee_Id
                        AND h.Client_Id = c.Client_Id
                        AND h.Rule_Id = c.Rule_Id
                );

DROP TABLE IF EXISTS #maxpaidyear_C;
SELECT
    Client_Id,
    Eor_Employee_Id,
    Rule_Id,
    MAX(paidYear) AS paidYear
INTO
    #maxpaidyear_C
FROM
    #tempsickhours_C
GROUP BY
    Client_Id,
    Eor_Employee_Id,
    Rule_Id;

SELECT
        cl.Client_Name,
        cl.Am_Customer_Num,
        sr.Rule_Name,
        em.First_Name,
        em.Last_Name,
        RIGHT(em.SSN, 4)                                                                                    AS last4ssn,
        sr.State,
        sr.City,
        t.paidYear,
        t.lastWorkedDate,
        sp.Employee_Accrual_Id,
        sp.Client_Id,
        sp.Eor_Employee_Id,
        sp.rule_id,
        CONVERT(DECIMAL(18, 6), t.totalWorkedHours)                                                         AS 'Current Year Worked Hours(Revised)',
        CONVERT(DECIMAL(18, 6), sp.Total_Worked_Hours)                                                      AS 'Current Year Worked Hours',
        CONVERT(DECIMAL(18, 6), t.totalWorkedHours) - CONVERT(DECIMAL(18, 6), sp.Total_Worked_Hours)        AS 'diff worked hours',
        CONVERT(DECIMAL(18, 6), t.totalAccruedHours)                                                        AS 'Current Year Hours Accrued(Revised)',
        CONVERT(DECIMAL(18, 6), sp.Total_Sick_Time_Availble)                                                AS 'Current Year Hours Accrued',
        CONVERT(DECIMAL(18, 6), t.totalAccruedHours) - CONVERT(DECIMAL(18, 6), sp.Total_Sick_Time_Availble) AS 'diff accrued hours',
        CONVERT(DECIMAL(18, 6), t.totalSickTakenHours)                                                      AS 'Current Year Total SickTime Taken(Revised)',
        CONVERT(DECIMAL(18, 6), sp.Total_Sick_Time_Taken)                                                   AS 'Current Year Total SickTime Taken',
        CONVERT(DECIMAL(18, 6), t.totalSickTakenHours) - CONVERT(DECIMAL(18, 6), sp.Total_Sick_Time_Taken)  AS 'diff taken hours',
        CONVERT(DECIMAL(18, 6), t.PYC)                                                                      AS 'Prior Year Carryover(Revised)',
        CONVERT(DECIMAL(18, 6), sp.prev_year_sick_time_available)                                           AS 'Prior Year Carryover',
        CONVERT(DECIMAL(18, 6), t.PYC) - CONVERT(DECIMAL(18, 6), sp.prev_year_sick_time_available)          AS 'diff PYC',
        --sr.Max_Accrual_Per_Year,
        --sr.Balance_Carry_Over_Cap,
        --sr.Is_Balance_Carry_Over,
        --sp.Rehire_Date,
        '--"Total PYC: "' + CONVERT(VARCHAR(100), sp.prev_year_sick_time_available) + CHAR(10)
        + ' UPDATE sp SET sp.prev_year_sick_time_available=' + CONVERT(VARCHAR(100), t.PYC)
        + ', last_run_date=getdate() FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE Client_Id='
        + CONVERT(VARCHAR(100), sp.Client_Id) + ' AND Eor_Employee_Id=' + CONVERT(VARCHAR(100), t.Eor_Employee_Id)
        + ' AND rule_id=' + CONVERT(VARCHAR(100), t.Rule_Id) + CHAR(10) + 'GO'                              AS pychoursdiff,
        '--"Total Worked Hours: "' + CONVERT(VARCHAR(100), sp.Total_Worked_Hours) + CHAR(10)
        + ' UPDATE sp SET sp.Total_Worked_Hours=' + CONVERT(VARCHAR(100), t.totalWorkedHours)
        + ', last_run_date=getdate() FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE Client_Id='
        + CONVERT(VARCHAR(100), sp.Client_Id) + ' AND Eor_Employee_Id=' + CONVERT(VARCHAR(100), t.Eor_Employee_Id)
        + ' AND rule_id=' + CONVERT(VARCHAR(100), t.Rule_Id) + CHAR(10) + 'GO'                              AS workedhoursdiff,
        '--"Total Accrued Hours: "' + CONVERT(VARCHAR(100), sp.Total_Sick_Time_Availble) + CHAR(10)
        + ' UPDATE sp SET sp.Total_Sick_Time_Availble=' + CONVERT(VARCHAR(100), t.totalAccruedHours)
        + ', last_run_date=getdate() FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE Client_Id='
        + CONVERT(VARCHAR(100), sp.Client_Id) + ' AND Eor_Employee_Id=' + CONVERT(VARCHAR(100), t.Eor_Employee_Id)
        + ' AND rule_id=' + CONVERT(VARCHAR(100), t.Rule_Id) + CHAR(10) + 'GO'                              AS AccruedHoursDiff,
        '--"Total Taken Hours: "' + CONVERT(VARCHAR(100), sp.Total_Sick_Time_Taken) + CHAR(10)
        + ' UPDATE sp SET sp.Total_Sick_Time_Taken=' + CONVERT(VARCHAR(100), t.totalSickTakenHours)
        + ', last_run_date=getdate() FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE Client_Id='
        + CONVERT(VARCHAR(100), sp.Client_Id) + ' AND Eor_Employee_Id=' + CONVERT(VARCHAR(100), t.Eor_Employee_Id)
        + ' AND rule_id=' + CONVERT(VARCHAR(100), t.Rule_Id) + CHAR(10) + 'GO'                              AS takenhoursdiff
FROM
        #tempsickhours_C                         t
    JOIN
        CapsPay.Sick_Time_Accrual_Processed_Data sp
            ON sp.Client_Id = t.Client_Id
               AND sp.Eor_Employee_Id = t.Eor_Employee_Id
               AND sp.rule_id = t.Rule_Id
               AND sp.is_deleted = 0
    JOIN
        #test_sick_data                          ts
            ON ts.Employee_Accrual_Id = sp.Employee_Accrual_Id
    JOIN
        #Sick_Time_Accrual_Rule_C                sr
            ON sr.Rule_Id = sp.rule_id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    JOIN
        #maxpaidyear_C                           mp
            ON mp.Client_Id = t.Client_Id
               AND mp.Eor_Employee_Id = t.Eor_Employee_Id
               AND mp.Rule_Id = t.Rule_Id
               AND mp.paidYear = t.paidYear
    JOIN
        CapsPay.Cl_Client                        cl
            ON cl.Client_Id = t.Client_Id
               AND cl.Is_Deleted = 0
    JOIN
        CapsPay.Eo_Eor_Employee                  ee
            ON ee.Eor_Employee_Id = t.Eor_Employee_Id
               AND ee.Is_Deleted = 0
    JOIN
        CapsPay.Eo_Eor_Employee_Master           em
            ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
               AND em.Is_Deleted = 0
WHERE
        (
            (
                sp.Total_Worked_Hours != t.totalWorkedHours
                AND
                    (
                        (sp.Total_Worked_Hours - t.totalWorkedHours) > 0.000001
                        OR (t.totalWorkedHours - sp.Total_Worked_Hours) > 0.000001
                    )
            )
            OR
                (
                    sp.Total_Sick_Time_Availble != t.totalAccruedHours
                    AND
                        (
                            (sp.Total_Sick_Time_Availble - t.totalAccruedHours) > 0.000001
                            OR (t.totalAccruedHours - sp.Total_Sick_Time_Availble) > 0.000001
                        )
                )
            OR
                (
                    sp.Total_Sick_Time_Taken != t.totalSickTakenHours
                    AND
                        (
                            (sp.Total_Sick_Time_Taken - t.totalSickTakenHours) > 0.000001
                            OR (t.totalSickTakenHours - sp.Total_Sick_Time_Taken) > 0.000001
                        )
                )
            --OR
            --    (
            --        t.PYC != sp.prev_year_sick_time_available
            --        AND
            --            (
            --                (sp.prev_year_sick_time_available - t.PYC) > 0.000001
            --                OR (t.PYC - sp.prev_year_sick_time_available) > 0.000001
            --            )
            --        AND
            --            (
            --                sr.Is_Carry_On_Rehire = 0
            --                OR sr.Rehired_Days < DATEDIFF(DAY, t.lastWorkedDate, @enddate)
            --            )
            --    )
        );

--SELECT *
--FROM #tempsickhours_H
--SELECT *
--FROM #tempsickhours_C

----SELECT *
----FROM #tempsickhourdetails_C

--SELECT *
--from CapsPay.Sick_Time_Accrual_Processed_History_Data
--WHERE Eor_Employee_Id=@eoremployeeid AND rule_id=@ruleid
--ORDER BY Processeed_History_Id desc