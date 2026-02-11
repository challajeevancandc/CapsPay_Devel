USE Caps_Pay_Payroll_Prod
GO
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @holdReleaseOn DATE='01/01/2024'
DECLARE @enddate DATE='02/05/2024'
DECLARE @sicktimeruleid INT
DECLARE @eoremployeeid INT
DECLARE @clientid INT =8648

DROP TABLE IF EXISTS #historyrules
SELECT h.Client_Id,h.Sick_Time_Rule_Id,MAX(Valid_To) AS Valid_To
INTO #historyrules
FROM hist.Client_Sick_Time_Accrual_Rule h
WHERE h.Is_Deleted=0 AND (@clientid IS NULL OR h.Client_Id=@clientid)
AND (@sicktimeruleid IS NULL OR h.Sick_Time_Rule_Id=@sicktimeruleid)
AND EXISTS(SELECT 1
FROM CapsPay.Client_Sick_Time_Accrual_Rule c
WHERE c.Client_Id=h.Client_Id
AND c.Sick_Time_Rule_Id=h.Sick_Time_Rule_Id
AND c.Is_Deleted=0)
GROUP BY h.Client_Id,h.Sick_Time_Rule_Id

DROP TABLE IF EXISTS #currentrules
SELECT c.Client_Id,c.Sick_Time_Rule_Id,c.Valid_To
INTO #currentrules
FROM CapsPay.Client_Sick_Time_Accrual_Rule c
WHERE c.Is_Deleted=0 AND (@clientid IS NULL OR c.Client_Id=@clientid)
AND (@sicktimeruleid IS NULL OR c.Sick_Time_Rule_Id=@sicktimeruleid)
AND NOT EXISTS(SELECT 1
FROM hist.Client_Sick_Time_Accrual_Rule h
WHERE h.Is_Deleted=0
AND h.Client_Id=c.Client_Id
AND h.Sick_Time_Rule_Id=c.Sick_Time_Rule_Id)

DROP TABLE IF EXISTS #Sick_Time_Accrual_Rule_H
SELECT *
INTO #Sick_Time_Accrual_Rule_H
FROM (SELECT hr.*
FROM HIST.Client_Sick_Time_Accrual_Rule hr
JOIN #historyrules h ON h.Client_Id = hr.Client_Id AND h.Sick_Time_Rule_Id = hr.Sick_Time_Rule_Id
AND h.Valid_To = hr.Valid_To
WHERE hr.Is_Deleted=0
UNION ALL
SELECT hr.*
FROM CapsPay.Client_Sick_Time_Accrual_Rule hr
JOIN #currentrules h ON h.Client_Id = hr.Client_Id AND h.Sick_Time_Rule_Id = hr.Sick_Time_Rule_Id
WHERE hr.Is_Deleted=0) AS a

DROP TABLE IF EXISTS #Sick_Time_Accrual_Rule_C
SELECT hr.*
INTO #Sick_Time_Accrual_Rule_C
FROM CapsPay.Client_Sick_Time_Accrual_Rule hr
JOIN #currentrules h ON h.Client_Id = hr.Client_Id AND h.Sick_Time_Rule_Id = hr.Sick_Time_Rule_Id
WHERE hr.Is_Deleted=0

DROP TABLE IF EXISTS #test_sick_data;
SELECT DISTINCT
       sp.*
INTO #test_sick_data
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
JOIN CapsPay.Client_Sick_Time_Accrual_Rule sr ON sr.Client_Id = sp.Client_Id
and sp.rule_id=sr.Sick_Time_Rule_Id AND sr.Is_Deleted=0 AND sr.Is_Active=1
WHERE sp.is_deleted=0 
AND (@sicktimeruleid IS NULL OR sp.rule_id=@sicktimeruleid)
AND (@eoremployeeid IS NULL OR sp.Eor_Employee_Id=@eoremployeeid)
AND (@clientid IS NULL OR sp.Client_Id=@clientid)
AND 
NOT EXISTS
(
    SELECT 1
    FROM CapsPay.Client_Employee_Sick_Time_Accrual pesr
    WHERE sp.Eor_Employee_Id = pesr.Eor_Employee_Id
          AND sp.Client_Id = pesr.Client_Id
          AND sp.rule_id = pesr.Sick_Time_Rule_Id
          AND pesr.Is_Deleted = 0 
          AND pesr.Is_Apply_Sick_Time = 1
);

DROP TABLE IF EXISTS #tempsickhourdetails_H;
SELECT ps.Eor_Employee_Id,
       ig.Client_Id,
       cesr.Sick_Time_Rule_Id,
       tcg.Timecard_Gross_Id,
       ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY ig.Client_Id,
                                                           ps.Eor_Employee_Id,
                                                           cesr.Sick_Time_Rule_Id 
                                              ORDER BY tcg.Work_End_Date
                                             ),
                 tcg.Work_Start_Date
             ) AS Previous_Work_End_Date,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       ig.Pay_Date,
       DATEDIFF(
                   DAY,
                   ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY ig.Client_Id,
                                                                       ps.Eor_Employee_Id,
                                                                       cesr.Sick_Time_Rule_Id 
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
                          IIF((tcg.Sick_Time_Hours * cesr.Accrual_Rate) = 0,
                              0,
                              IIF(cesr.Accrual_Min_Hours = 0, 0, tcg.Sick_Time_Hours * cesr.Accrual_Rate)
                              / cesr.Accrual_Min_Hours)
                      ELSE
                          0
                  END
              ) AS totalAccruedHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND ISNULL(tcg.Is_Sick_Pay, 0) = 1 THEN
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
                           AND pt.Is_Sicktime_Accrual = 1
                           AND cesr.Accrual_Min_Hours = 0 THEN
                          IIF((tcg.Sick_Time_Hours * cesr.Accrual_Rate) = 0,
                              0,
                              IIF(cesr.Accrual_Min_Hours = 0, 0, tcg.Sick_Time_Hours * cesr.Accrual_Rate)
                              / cesr.Accrual_Min_Hours)
                      ELSE
                          0
                  END
              ) AS totalPrevAccruedHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND ISNULL(tcg.Is_Sick_Pay, 0) = 1 THEN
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
       cesr.Front_Load_All_Employees
INTO #tempsickhourdetails_H
FROM #test_sick_data t
   JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = t.rule_id
   AND sr.Is_Deleted=0
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Eor_Employee_Id = t.Eor_Employee_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0 
		   AND ig.Client_Id = t.Client_Id
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0 AND sr.State=tcg.Work_State
    JOIN CapsPay.Pr_Pay_Type pt
        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
           AND pt.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
    INNER JOIN #Sick_Time_Accrual_Rule_H cesr
        ON cesr.Client_Id = ig.Client_Id
           AND cesr.Sick_Time_Rule_Id = t.rule_id
           AND cesr.Is_Deleted = 0          
           AND cesr.Effective_Date <= tcg.Work_Start_Date
		   AND sr.Rule_Id=cesr.Sick_Time_Rule_Id
    JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip
        ON zip.State = tcg.Work_State
           AND projloc.Zip
           BETWEEN zip.zip_from AND zip.zip_to
           AND zip.is_deleted = 0
           AND tcg.Work_Start_Date >= zip.effective_date
           AND cesr.Sick_Time_Rule_Id = zip.sick_rule_id
WHERE  ig.Is_Sent_To_Accounting = 1
      AND
      (
          pt.Is_Sicktime_Accrual = 1
          OR pt.Is_Sick_Pay = 1
      )
      AND
      (
          zip.Sick_Time_City_Zip_Code_Mapping_Id IS NOT NULL
          AND ISNULL(sr.City, '') = zip.City
      )  
	  	  AND (@holdReleaseOn IS NULL OR ig.Hold_Release_On<@holdReleaseOn)



INSERT INTO #tempsickhourdetails_H
SELECT ps.Eor_Employee_Id,
       ig.Client_Id,
       cesr.Sick_Time_Rule_Id,
       tcg.Timecard_Gross_Id,
       ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY ig.Client_Id,
                                                           ps.Eor_Employee_Id,
                                                           cesr.Sick_Time_Rule_Id 
                                              ORDER BY tcg.Work_End_Date
                                             ),
                 tcg.Work_Start_Date
             ) AS Previous_Work_End_Date,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       ig.Pay_Date,
       DATEDIFF(
                   DAY,
                   ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY ig.Client_Id,
                                                                       ps.Eor_Employee_Id,
                                                                       cesr.Sick_Time_Rule_Id 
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
                          IIF((tcg.Sick_Time_Hours * cesr.Accrual_Rate) = 0,
                              0,
                              IIF(cesr.Accrual_Min_Hours = 0, 0, tcg.Sick_Time_Hours * cesr.Accrual_Rate)
                              / cesr.Accrual_Min_Hours)
                      ELSE
                          0
                  END
              ) AS totalAccruedHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND ISNULL(tcg.Is_Sick_Pay, 0) = 1 THEN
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
                          IIF((tcg.Sick_Time_Hours * cesr.Accrual_Rate) = 0,
                              0,
                              IIF(cesr.Accrual_Min_Hours = 0,
                                  0,
                                  (tcg.Sick_Time_Hours * cesr.Accrual_Rate) / cesr.Accrual_Min_Hours))
                      ELSE
                          0
                  END
              ) AS totalPrevAccruedHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND ISNULL(tcg.Is_Sick_Pay, 0) = 1 THEN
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
       cesr.Front_Load_All_Employees
FROM #test_sick_data t
   JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = t.rule_id
   AND sr.Is_Deleted=0
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Eor_Employee_Id = t.Eor_Employee_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0 
		   AND ig.Client_Id = t.Client_Id
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0 AND sr.State=tcg.Work_State
    JOIN CapsPay.Pr_Pay_Type pt
        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
           AND pt.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
    INNER JOIN #Sick_Time_Accrual_Rule_H cesr
        ON cesr.Client_Id = ig.Client_Id
           AND cesr.Sick_Time_Rule_Id = t.rule_id
           AND cesr.Is_Deleted = 0          
           AND cesr.Effective_Date <= tcg.Work_Start_Date
		   AND sr.Rule_Id=cesr.Sick_Time_Rule_Id
WHERE  ig.Is_Sent_To_Accounting = 1
      AND
      (
          pt.Is_Sicktime_Accrual = 1
          OR pt.Is_Sick_Pay = 1
  )      
  AND ISNULL(sr.City, '') = ''
	  AND (@holdReleaseOn IS NULL OR ig.Hold_Release_On<@holdReleaseOn)   



UPDATE t
SET t.rehireDate = Work_Start_Date,
    t.rehire = 1
FROM #tempsickhourdetails_H t
    JOIN #Sick_Time_Accrual_Rule_H sr
        ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND sr.Is_Carry_On_Rehire = 1
           AND sr.Rehired_Days > 0
		   AND Days_Gap > sr.Rehired_Days;


DROP TABLE IF EXISTS #rehiredate;
SELECT t.Client_Id,
       t.Eor_Employee_Id,
       t.Sick_Time_Rule_Id,
       MAX(t.rehireDate) AS rehireDate
INTO #rehiredate
FROM #tempsickhourdetails_H t
WHERE t.rehire = 1
GROUP BY t.Client_Id,
         t.Eor_Employee_Id,
         t.Sick_Time_Rule_Id;

UPDATE t
SET t.isDeleted = 1
FROM #tempsickhourdetails_H t
    JOIN #rehiredate r
        ON r.Client_Id = t.Client_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND t.Work_End_Date < r.rehireDate;

DROP TABLE IF EXISTS #rehiredList2;
SELECT t.Client_Id,
       t.Eor_Employee_Id,
       t.Sick_Time_Rule_Id,
       MAX(t.Work_End_Date) AS lastWorkedDate
INTO #rehiredList2
FROM #tempsickhourdetails_H t
    JOIN #Sick_Time_Accrual_Rule_H sr
        ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
WHERE t.isDeleted = 0
      AND sr.Is_Carry_On_Rehire = 1
      AND sr.Rehired_Days > 0
GROUP BY t.Client_Id,
         t.Eor_Employee_Id,
         t.Sick_Time_Rule_Id
HAVING DATEDIFF(DAY, MAX(t.Work_End_Date), CONVERT(DATE, CONCAT('01/01/', YEAR(GETDATE())))) > MAX(sr.Rehired_Days);


UPDATE t
SET t.rehireDate = lastWorkedDate,
    t.rehire = 1
FROM #tempsickhourdetails_H t
    JOIN #rehiredList2 r
        ON r.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Client_Id = t.Client_Id
           AND NOT EXISTS
                   (
                       SELECT 1
                       FROM #rehiredate rd
                       WHERE rd.Client_Id = t.Client_Id
                             AND rd.Eor_Employee_Id = t.Eor_Employee_Id
                             AND rd.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
                   );;

DROP TABLE IF EXISTS #rehiredate2;
SELECT t.Client_Id,
       t.Eor_Employee_Id,
       t.Sick_Time_Rule_Id,
       MAX(t.rehireDate) AS rehireDate
INTO #rehiredate2
FROM #tempsickhourdetails_H t
WHERE t.rehire = 1
      AND t.isDeleted = 0
GROUP BY t.Client_Id,
         t.Eor_Employee_Id,
         t.Sick_Time_Rule_Id;

UPDATE t
SET t.isDeleted = 1
FROM #tempsickhourdetails_H t
    JOIN #rehiredate2 r
        ON r.Client_Id = t.Client_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND t.Work_End_Date <= r.rehireDate
           AND t.isDeleted = 0
           AND NOT EXISTS
                   (
                       SELECT 1
                       FROM #rehiredate rd
                       WHERE rd.Client_Id = t.Client_Id
                             AND rd.Eor_Employee_Id = t.Eor_Employee_Id
                             AND rd.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
                   );

DROP TABLE IF EXISTS #tempsickhours_H;
SELECT t.Eor_Employee_Id,
       t.Client_Id,
       t.Sick_Time_Rule_Id,
       YEAR(t.Work_Start_Date) AS paidYear,
       CONVERT(DECIMAL(18, 6), SUM(t.totalWorkedHours)) AS totalWorkedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalAccruedHours)) AS totalAccruedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalSickTakenHours)) AS totalSickTakenHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalPrevAccruedHours)) AS totalPrevAccruedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalPrevSickTakenHours)) AS totalPrevSickTakenHours,
       CONVERT(DECIMAL(18, 6), 0) AS PYC,
       CONVERT(DECIMAL(18, 6), 0) AS modifiedAccruedHours,
       SUM(t.workedhours) AS workedhours,
       ISNULL(t.isCurrentYear, 0) AS isCurrentYear,
       CONVERT(DECIMAL(18, 6), 0) AS frontLoadHours
INTO #tempsickhours_H
FROM #tempsickhourdetails_H t
WHERE t.isDeleted = 0
GROUP BY t.Eor_Employee_Id,
         t.Client_Id,
         t.Sick_Time_Rule_Id,
         ISNULL(t.isCurrentYear, 0),
         YEAR(t.Work_Start_Date);

DROP TABLE IF EXISTS #prevFrontLoadHours_H;
SELECT t.Eor_Employee_Id,
       t.Client_Id,
       t.Sick_Time_Rule_Id,
       MAX(t.Front_Load_All_Employees) AS frontLoadHours
INTO #prevFrontLoadHours_H
FROM #tempsickhourdetails_H t
WHERE t.isDeleted = 0
      AND t.isCurrentYear = 0
	  AND t.Front_Load_All_Employees>0
GROUP BY t.Eor_Employee_Id,
         t.Client_Id,
         t.Sick_Time_Rule_Id;

UPDATE t
SET t.frontLoadHours = pt.frontLoadHours
FROM #tempsickhours_H t
    JOIN #prevFrontLoadHours_H pt
        ON pt.Client_Id = t.Client_Id
           AND pt.Eor_Employee_Id = t.Eor_Employee_Id
           AND pt.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id;

DROP TABLE IF EXISTS #paidYears;
CREATE TABLE #paidYears
(
    Id INT IDENTITY(1, 1),
    paidyear INT
);

INSERT INTO #paidYears
(
    paidyear
)
SELECT DISTINCT
       paidYear
FROM #tempsickhours_H
ORDER BY paidYear;

DECLARE @i INT = 1;
WHILE (@i <= (SELECT COUNT(*)FROM #paidYears))
BEGIN

    UPDATE t
    SET t.PYC = tp.PYC
    FROM #tempsickhours_H t
        JOIN #paidYears p
            ON p.paidyear = t.paidYear
        JOIN #tempsickhours_H tp
            ON tp.Client_Id = t.Client_Id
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
    SET t.totalPrevAccruedHours = IIF(t.frontLoadHours > 0,
                                      t.frontLoadHours,
                                      IIF(sr.Max_Accrual_Per_Year <= t.PYC AND sr.Max_Accrual_Per_Year>0,
                                          0,
                                          IIF(sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC) AND sr.Max_Accrual_Per_Year>0,
                                              (sr.Max_Accrual_Per_Year - t.PYC),
                                              t.totalPrevAccruedHours)))
    FROM #tempsickhours_H t
        JOIN #paidYears p
            ON p.paidyear = t.paidYear
        JOIN #Sick_Time_Accrual_Rule_H sr
            ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
               AND sr.Client_Id = t.Client_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @i;

    UPDATE t
    SET t.PYC = IIF(t.frontLoadHours > 0,
                    0,
                    IIF(sr.Balance_Carry_Over_Cap > 0,
                        IIF(
                            sr.Balance_Carry_Over_Cap > (t.PYC
                                                         + IIF(sr.Max_Accrual_Per_Year <= t.PYC AND sr.Max_Accrual_Per_Year>0,
                                                               0,
                                                               IIF(sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours  AND sr.Max_Accrual_Per_Year>0,
                                                                   sr.Max_Accrual_Per_Year,
                                                                   IIF(
                                                                       sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours
                                                                                                   + t.PYC
                                                                                                  ) AND sr.Max_Accrual_Per_Year>0,
                                                                       sr.Max_Accrual_Per_Year - t.PYC,
                                                                       t.totalPrevAccruedHours)))
                                                         - t.totalPrevSickTakenHours
                                                        ),
                            (t.PYC
                             + CONVERT(
                                          DECIMAL(18, 6),
                                          IIF(sr.Max_Accrual_Per_Year <= t.PYC AND sr.Max_Accrual_Per_Year>0,
                                              0,
                                              IIF(sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours AND sr.Max_Accrual_Per_Year>0,
                                                  sr.Max_Accrual_Per_Year,
                                                  IIF(sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC) AND sr.Max_Accrual_Per_Year>0,
                                                      sr.Max_Accrual_Per_Year - t.PYC,
                                                      t.totalPrevAccruedHours))) - t.totalPrevSickTakenHours
                                      )
                            ),
                            sr.Balance_Carry_Over_Cap),
                        (t.PYC
                         + CONVERT(
                                      DECIMAL(18, 6),
                                      IIF(sr.Max_Accrual_Per_Year <= t.PYC AND sr.Max_Accrual_Per_Year>0,
                                          0,
                                          IIF(sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours AND sr.Max_Accrual_Per_Year>0,
                                              sr.Max_Accrual_Per_Year,
                                              IIF(sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC) AND sr.Max_Accrual_Per_Year>0,
                                                  sr.Max_Accrual_Per_Year - t.PYC,
                                                  t.totalPrevAccruedHours))) - t.totalPrevSickTakenHours
                                  )
                        ))),
        t.totalPrevAccruedHours = IIF(t.frontLoadHours > 0,
                                      t.frontLoadHours,
                                      IIF(sr.Max_Accrual_Per_Year <= t.PYC AND sr.Max_Accrual_Per_Year>0,
                                          0,
                                          IIF(sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours AND sr.Max_Accrual_Per_Year>0,
                                              sr.Max_Accrual_Per_Year,
                                              IIF(sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC) AND sr.Max_Accrual_Per_Year>0,
                                                  sr.Max_Accrual_Per_Year - t.PYC,
                                                  t.totalPrevAccruedHours))))
    FROM #tempsickhours_H t
        JOIN #paidYears p
            ON p.paidyear = t.paidYear
        JOIN #Sick_Time_Accrual_Rule_H sr
            ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
               AND sr.Client_Id = t.Client_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @i;

    UPDATE t
    SET t.totalPrevAccruedHours = IIF(t.frontLoadHours > 0,
                                      t.frontLoadHours,
                                      IIF(sr.Max_Accrual_Per_Year <= t.PYC AND sr.Max_Accrual_Per_Year>0,
                                          0,
                                          IIF(sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC) AND sr.Max_Accrual_Per_Year>0,
                                              (sr.Max_Accrual_Per_Year - t.PYC),
                                              t.totalPrevAccruedHours)))
    FROM #tempsickhours_H t
        JOIN #paidYears p
            ON p.paidyear = t.paidYear
        JOIN #Sick_Time_Accrual_Rule_H sr
            ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
               AND sr.Client_Id = t.Client_Id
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
               AND sr.Client_Id = t.Client_Id
        JOIN #paidYears p
            ON p.paidyear = t.paidYear
        JOIN #tempsickhours_H cy
            ON cy.Eor_Employee_Id = t.Eor_Employee_Id
               AND cy.Client_Id = t.Client_Id
               AND cy.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
               AND cy.isCurrentYear = 1
    WHERE t.PYC != 0
          AND sr.Front_Load_All_Employees != 0
          AND cy.totalWorkedHours != 0
          AND p.Id = @i;

    SET @i = @i + 1;
END;

UPDATE t
SET t.totalAccruedHours = IIF(sr.Max_Accrual_Per_Year <= t.PYC AND sr.Max_Accrual_Per_Year>0,
                              0,
                              IIF(sr.Max_Accrual_Per_Year <= t.totalAccruedHours AND sr.Max_Accrual_Per_Year>0,
                                  sr.Max_Accrual_Per_Year,
                                  IIF(sr.Max_Accrual_Per_Year <= (t.totalAccruedHours + t.PYC) AND sr.Max_Accrual_Per_Year>0,
                                      sr.Max_Accrual_Per_Year - t.PYC,
                                      t.totalAccruedHours)))
FROM #tempsickhours_H t
    JOIN #Sick_Time_Accrual_Rule_H sr
        ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND t.Client_Id = sr.Client_Id
           AND sr.Is_Deleted = 0			   
    JOIN #paidYears p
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
           AND sr.Client_Id = t.Client_Id
           AND sr.Is_Deleted = 0
    JOIN #paidYears p
        ON p.paidyear = t.paidYear
WHERE sr.Front_Load_All_Employees != 0
      AND t.totalWorkedHours != 0
      AND p.paidyear = YEAR(GETDATE())
	  AND sr.Front_Load_All_Employees>0;



		 
DROP TABLE IF EXISTS #tempsickhourdetails_C;
SELECT ps.Eor_Employee_Id,
       ig.Client_Id,
       cesr.Sick_Time_Rule_Id,
       tcg.Timecard_Gross_Id,
       ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY ig.Client_Id,
                                                           ps.Eor_Employee_Id,
                                                           cesr.Sick_Time_Rule_Id 
                                              ORDER BY tcg.Work_End_Date
                                             ),
                 tcg.Work_Start_Date
             ) AS Previous_Work_End_Date,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       ig.Pay_Date,
       DATEDIFF(
                   DAY,
                   ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY ig.Client_Id,
                                                                       ps.Eor_Employee_Id,
                                                                       cesr.Sick_Time_Rule_Id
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
                          IIF((tcg.Sick_Time_Hours * cesr.Accrual_Rate) = 0,
                              0,
                              IIF(cesr.Accrual_Min_Hours = 0, 0, tcg.Sick_Time_Hours * cesr.Accrual_Rate)
                              / cesr.Accrual_Min_Hours)
                      ELSE
                          0
                  END
              ) AS totalAccruedHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND ISNULL(tcg.Is_Sick_Pay, 0) = 1 THEN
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
                           AND pt.Is_Sicktime_Accrual = 1
                           AND cesr.Accrual_Min_Hours = 0 THEN
                          IIF((tcg.Sick_Time_Hours * cesr.Accrual_Rate) = 0,
                              0,
                              IIF(cesr.Accrual_Min_Hours = 0, 0, tcg.Sick_Time_Hours * cesr.Accrual_Rate)
                              / cesr.Accrual_Min_Hours)
                      ELSE
                          0
                  END
              ) AS totalPrevAccruedHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND ISNULL(tcg.Is_Sick_Pay, 0) = 1 THEN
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
       cesr.Front_Load_All_Employees
INTO #tempsickhourdetails_C
FROM #test_sick_data t
   JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = t.rule_id
   AND sr.Is_Deleted=0
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Eor_Employee_Id = t.Eor_Employee_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0 
		   AND ig.Client_Id = t.Client_Id
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0 AND sr.State=tcg.Work_State
    JOIN CapsPay.Pr_Pay_Type pt
        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
           AND pt.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
    INNER JOIN #Sick_Time_Accrual_Rule_H cesr
        ON cesr.Client_Id = ig.Client_Id
           AND cesr.Sick_Time_Rule_Id = t.rule_id
           AND cesr.Is_Deleted = 0          
           AND cesr.Effective_Date <= tcg.Work_Start_Date
		   AND sr.Rule_Id=cesr.Sick_Time_Rule_Id
    JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip
        ON zip.State = tcg.Work_State
           AND projloc.Zip
           BETWEEN zip.zip_from AND zip.zip_to
           AND zip.is_deleted = 0
           AND tcg.Work_Start_Date >= zip.effective_date
           AND tcg.Work_End_Date >= zip.effective_date
           AND cesr.Sick_Time_Rule_Id = zip.sick_rule_id
WHERE  ig.Is_Sent_To_Accounting = 1
      AND
      (
          pt.Is_Sicktime_Accrual = 1
          OR pt.Is_Sick_Pay = 1
      )
      AND
      (
          zip.Sick_Time_City_Zip_Code_Mapping_Id IS NOT NULL
          AND ISNULL(sr.City, '') = zip.City
      )  
	  AND (@holdReleaseOn IS NULL OR ig.Hold_Release_On>=@holdReleaseOn)
	  AND ig.Hold_Release_On<=@enddate

	  

INSERT INTO #tempsickhourdetails_C
SELECT ps.Eor_Employee_Id,
       ig.Client_Id,
       cesr.Sick_Time_Rule_Id,
       tcg.Timecard_Gross_Id,
       ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY ig.Client_Id,
                                                           ps.Eor_Employee_Id,
                                                           cesr.Sick_Time_Rule_Id 
                                              ORDER BY tcg.Work_End_Date
                                             ),
                 tcg.Work_Start_Date
             ) AS Previous_Work_End_Date,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       ig.Pay_Date,
       DATEDIFF(
                   DAY,
                   ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY ig.Client_Id,
                                                                       ps.Eor_Employee_Id,
                                                                       cesr.Sick_Time_Rule_Id 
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
                          IIF((tcg.Sick_Time_Hours * cesr.Accrual_Rate) = 0,
                              0,
                              IIF(cesr.Accrual_Min_Hours = 0, 0, tcg.Sick_Time_Hours * cesr.Accrual_Rate)
                              / cesr.Accrual_Min_Hours)
                      ELSE
                          0
                  END
              ) AS totalAccruedHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND ISNULL(tcg.Is_Sick_Pay, 0) = 1 THEN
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
                          IIF((tcg.Sick_Time_Hours * cesr.Accrual_Rate) = 0,
                              0,
                              IIF(cesr.Accrual_Min_Hours = 0,
                                  0,
                                  (tcg.Sick_Time_Hours * cesr.Accrual_Rate) / cesr.Accrual_Min_Hours))
                      ELSE
                          0
                  END
              ) AS totalPrevAccruedHours,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND ISNULL(tcg.Is_Sick_Pay, 0) = 1 THEN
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
       cesr.Front_Load_All_Employees
FROM #test_sick_data t
   JOIN CapsPay.Sick_Time_Accrual_Rule sr ON sr.Rule_Id = t.rule_id
   AND sr.Is_Deleted=0
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Eor_Employee_Id = t.Eor_Employee_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0 
		   AND ig.Client_Id = t.Client_Id
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0 AND sr.State=tcg.Work_State
    JOIN CapsPay.Pr_Pay_Type pt
        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
           AND pt.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
    INNER JOIN #Sick_Time_Accrual_Rule_H cesr
        ON cesr.Client_Id = ig.Client_Id
           AND cesr.Sick_Time_Rule_Id = t.rule_id
           AND cesr.Is_Deleted = 0          
           AND cesr.Effective_Date <= tcg.Work_Start_Date
		   AND sr.Rule_Id=cesr.Sick_Time_Rule_Id
WHERE  ig.Is_Sent_To_Accounting = 1
      AND
      (
          pt.Is_Sicktime_Accrual = 1
          OR pt.Is_Sick_Pay = 1
  )     
  AND ISNULL(sr.City, '') = ''
	  AND (@holdReleaseOn IS NULL OR ig.Hold_Release_On>=@holdReleaseOn) 
	  AND ig.Hold_Release_On<=@enddate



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
SELECT t.Client_Id,
       t.Eor_Employee_Id,
       t.Sick_Time_Rule_Id,
       MAX(t.rehireDate) AS rehireDate
INTO #rehiredate_C
FROM #tempsickhourdetails_C t
WHERE t.rehire = 1
GROUP BY t.Client_Id,
         t.Eor_Employee_Id,
         t.Sick_Time_Rule_Id;

UPDATE t
SET t.isDeleted = 1
FROM #tempsickhourdetails_C t
    JOIN #rehiredate_C r
        ON r.Client_Id = t.Client_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND t.Work_End_Date < r.rehireDate;

DROP TABLE IF EXISTS #rehiredList2_C;
SELECT t.Client_Id,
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
GROUP BY t.Client_Id,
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
           AND r.Client_Id = t.Client_Id
           AND NOT EXISTS
                   (
                       SELECT 1
                       FROM #rehiredate_C rd
                       WHERE rd.Client_Id = t.Client_Id
                             AND rd.Eor_Employee_Id = t.Eor_Employee_Id
                             AND rd.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
                   );;

DROP TABLE IF EXISTS #rehiredate_C2;
SELECT t.Client_Id,
       t.Eor_Employee_Id,
       t.Sick_Time_Rule_Id,
       MAX(t.rehireDate) AS rehireDate
INTO #rehiredate_C2
FROM #tempsickhourdetails_C t
WHERE t.rehire = 1
      AND t.isDeleted = 0
GROUP BY t.Client_Id,
         t.Eor_Employee_Id,
         t.Sick_Time_Rule_Id;

UPDATE t
SET t.isDeleted = 1
FROM #tempsickhourdetails_C t
    JOIN #rehiredate_C2 r
        ON r.Client_Id = t.Client_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND t.Work_End_Date <= r.rehireDate
           AND t.isDeleted = 0
           AND NOT EXISTS
                   (
                       SELECT 1
                       FROM #rehiredate_C rd
                       WHERE rd.Client_Id = t.Client_Id
                             AND rd.Eor_Employee_Id = t.Eor_Employee_Id
                             AND rd.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
                   );

DROP TABLE IF EXISTS #tempsickhours_C;
SELECT t.Eor_Employee_Id,
       t.Client_Id,
       t.Sick_Time_Rule_Id,
       YEAR(t.Work_Start_Date) AS paidYear,
       CONVERT(DECIMAL(18, 6), SUM(t.totalWorkedHours)) AS totalWorkedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalAccruedHours)) AS totalAccruedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalSickTakenHours)) AS totalSickTakenHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalPrevAccruedHours)) AS totalPrevAccruedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalPrevSickTakenHours)) AS totalPrevSickTakenHours,
       CONVERT(DECIMAL(18, 6), 0) AS PYC,
       CONVERT(DECIMAL(18, 6), 0) AS modifiedAccruedHours,
       SUM(t.workedhours) AS workedhours,
       ISNULL(t.isCurrentYear, 0) AS isCurrentYear,
       CONVERT(DECIMAL(18, 6), 0) AS frontLoadHours
INTO #tempsickhours_C
FROM #tempsickhourdetails_C t
WHERE t.isDeleted = 0
GROUP BY t.Eor_Employee_Id,
         t.Client_Id,
         t.Sick_Time_Rule_Id,
         ISNULL(t.isCurrentYear, 0),
         YEAR(t.Work_Start_Date);
		 
DROP TABLE IF EXISTS #tempsickhours_Rehire;
SELECT t.Eor_Employee_Id,
       t.Client_Id,
       t.Sick_Time_Rule_Id,
       YEAR(t.Work_Start_Date) AS paidYear,
       0 AS totalWorkedHours,
       0 AS totalAccruedHours,
       0 AS totalSickTakenHours,
       0 AS totalPrevAccruedHours,
       0 AS totalPrevSickTakenHours,
       0 AS PYC,
       0 AS workedhours,
	   ISNULL(t.isCurrentYear,0) AS isCurrentYear,
	   ISNULL(t.Front_Load_All_Employees,0) AS frontLoadHours
INTO #tempsickhours_Rehire
FROM #tempsickhourdetails_H t
WHERE NOT EXISTS(SELECT 1
FROM #tempsickhours_H th
WHERE t.Eor_Employee_Id=th.Eor_Employee_Id
AND t.Client_Id=th.Client_Id
AND t.Sick_Time_Rule_Id=th.Sick_Time_Rule_Id)
GROUP BY t.Eor_Employee_Id,
         t.Client_Id,
         t.Sick_Time_Rule_Id,
		   ISNULL(t.isCurrentYear,0),
         YEAR(t.Work_Start_Date),
		 ISNULL(t.Front_Load_All_Employees,0);

DROP TABLE IF EXISTS #prevFrontLoadHours_c;
SELECT t.Eor_Employee_Id,
       t.Client_Id,
       t.Sick_Time_Rule_Id,
       MAX(t.Front_Load_All_Employees) AS frontLoadHours
INTO #prevFrontLoadHours_C
FROM #tempsickhourdetails_C t
WHERE t.isDeleted = 0
      AND isCurrentYear = 0
GROUP BY t.Eor_Employee_Id,
         t.Client_Id,
         t.Sick_Time_Rule_Id;

UPDATE t
SET t.frontLoadHours = pt.frontLoadHours
FROM #tempsickhours_C t
    JOIN #prevFrontLoadHours_c pt
        ON pt.Client_Id = t.Client_Id
           AND pt.Eor_Employee_Id = t.Eor_Employee_Id
           AND pt.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id;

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
            ON tp.Client_Id = t.Client_Id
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
    SET t.totalPrevAccruedHours = IIF(t.frontLoadHours > 0,
                                      t.frontLoadHours,
                                      IIF(sr.Max_Accrual_Per_Year <= t.PYC AND sr.Max_Accrual_Per_Year>0,
                                          0,
                                          IIF(sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC) AND sr.Max_Accrual_Per_Year>0,
                                              (sr.Max_Accrual_Per_Year - t.PYC),
                                              t.totalPrevAccruedHours)))
    FROM #tempsickhours_C t
        JOIN #paidYears_C p
            ON p.paidyear = t.paidYear
        JOIN #Sick_Time_Accrual_Rule_C sr
            ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
               AND sr.Client_Id = t.Client_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @j;

    UPDATE t
    SET t.PYC = IIF(t.frontLoadHours > 0,
                    0,
                    IIF(sr.Balance_Carry_Over_Cap > 0,
                        IIF(
                            sr.Balance_Carry_Over_Cap > (t.PYC
                                                         + IIF(sr.Max_Accrual_Per_Year <= t.PYC AND sr.Max_Accrual_Per_Year>0,
                                                               0,
                                                               IIF(sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours AND sr.Max_Accrual_Per_Year>0,
                                                                   sr.Max_Accrual_Per_Year,
                                                                   IIF(
                                                                       sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours
                                                                                                   + t.PYC
                                                                                                  ) AND sr.Max_Accrual_Per_Year>0,
                                                                       sr.Max_Accrual_Per_Year - t.PYC,
                                                                       t.totalPrevAccruedHours)))
                                                         - t.totalPrevSickTakenHours
                                                        ),
                            (t.PYC
                             + CONVERT(
                                          DECIMAL(18, 6),
                                          IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                              0,
                                              IIF(sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours,
                                                  sr.Max_Accrual_Per_Year,
                                                  IIF(sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC),
                                                      sr.Max_Accrual_Per_Year - t.PYC,
                                                      t.totalPrevAccruedHours))) - t.totalPrevSickTakenHours
                                      )
                            ),
                            sr.Balance_Carry_Over_Cap),
                        (t.PYC
                         + CONVERT(
                                      DECIMAL(18, 6),
                                      IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                          0,
                                          IIF(sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours,
                                              sr.Max_Accrual_Per_Year,
                                              IIF(sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC),
                                                  sr.Max_Accrual_Per_Year - t.PYC,
                                                  t.totalPrevAccruedHours))) - t.totalPrevSickTakenHours
                                  )
                        ))),
        t.totalPrevAccruedHours = IIF(t.frontLoadHours > 0,
                                      t.frontLoadHours,
                                      IIF(sr.Max_Accrual_Per_Year <= t.PYC AND sr.Max_Accrual_Per_Year>0,
                                          0,
                                          IIF(sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours AND sr.Max_Accrual_Per_Year>0,
                                              sr.Max_Accrual_Per_Year,
                                              IIF(sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC) AND sr.Max_Accrual_Per_Year>0,
                                                  sr.Max_Accrual_Per_Year - t.PYC,
                                                  t.totalPrevAccruedHours))))
    FROM #tempsickhours_C t
        JOIN #paidYears_C p
            ON p.paidyear = t.paidYear
        JOIN #Sick_Time_Accrual_Rule_C sr
            ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
               AND sr.Client_Id = t.Client_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @j;

    UPDATE t
    SET t.totalPrevAccruedHours = IIF(t.frontLoadHours > 0,
                                      t.frontLoadHours,
                                      IIF(sr.Max_Accrual_Per_Year <= t.PYC AND sr.Max_Accrual_Per_Year>0,
                                          0,
                                          IIF(sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC) AND sr.Max_Accrual_Per_Year>0,
                                              (sr.Max_Accrual_Per_Year - t.PYC),
                                              t.totalPrevAccruedHours)))
    FROM #tempsickhours_C t
        JOIN #paidYears_C p
            ON p.paidyear = t.paidYear
        JOIN #Sick_Time_Accrual_Rule_C sr
            ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
               AND sr.Client_Id = t.Client_Id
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
               AND sr.Client_Id = t.Client_Id
        JOIN #paidYears_C p
            ON p.paidyear = t.paidYear
        JOIN #tempsickhours_C cy
            ON cy.Eor_Employee_Id = t.Eor_Employee_Id
               AND cy.Client_Id = t.Client_Id
               AND cy.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
               AND cy.isCurrentYear = 1
    WHERE t.PYC != 0
          AND sr.Front_Load_All_Employees != 0
          AND cy.totalWorkedHours != 0
          AND p.Id = @j;

    SET @j = @j + 1;
END;

UPDATE t
SET t.totalAccruedHours = IIF(sr.Max_Accrual_Per_Year <= t.PYC AND sr.Max_Accrual_Per_Year>0,
                              0,
                              IIF(sr.Max_Accrual_Per_Year <= t.totalAccruedHours AND sr.Max_Accrual_Per_Year>0,
                                  sr.Max_Accrual_Per_Year,
                                  IIF(sr.Max_Accrual_Per_Year <= (t.totalAccruedHours + t.PYC) AND sr.Max_Accrual_Per_Year>0,
                                      sr.Max_Accrual_Per_Year - t.PYC,
                                      t.totalAccruedHours)))
FROM #tempsickhours_C t
    JOIN #Sick_Time_Accrual_Rule_C sr
        ON sr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND t.Client_Id = sr.Client_Id
           AND sr.Is_Deleted = 0			   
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
           AND sr.Client_Id = t.Client_Id
           AND sr.Is_Deleted = 0
    JOIN #paidYears_C p
        ON p.paidyear = t.paidYear
WHERE sr.Front_Load_All_Employees != 0
      AND t.totalWorkedHours != 0
      AND p.paidyear = YEAR(GETDATE());




UPDATE c SET c.PYC=IIF(sr.Balance_Carry_Over_Cap>0,
				   IIF(sr.Balance_Carry_Over_Cap<(c.PYC+h.PYC),
				   sr.Balance_Carry_Over_Cap,(c.PYC+h.PYC)),c.PYC+h.PYC)
FROM #tempsickhours_C c
JOIN #tempsickhours_H h ON h.Sick_Time_Rule_Id = c.Sick_Time_Rule_Id
AND h.Eor_Employee_Id = c.Eor_Employee_Id
AND h.Client_Id = c.Client_Id
JOIN (SELECT Eor_Employee_Id,MAX(paidYear) AS paidYear,Sick_Time_Rule_Id,Client_Id
FROM #tempsickhours_H
GROUP BY Eor_Employee_Id,Sick_Time_Rule_Id,client_id) maxhistory ON maxhistory.Client_Id = h.Client_Id
AND maxhistory.Eor_Employee_Id = h.Eor_Employee_Id
AND maxhistory.Sick_Time_Rule_Id = h.Sick_Time_Rule_Id
AND maxhistory.paidYear = h.paidYear
JOIN #Sick_Time_Accrual_Rule_C sr ON sr.Sick_Time_Rule_Id = c.Sick_Time_Rule_Id
WHERE c.isCurrentYear=1	

UPDATE c SET c.totalAccruedHours=IIF(sr.Max_Accrual_Per_Year>0,
				   IIF(sr.Max_Accrual_Per_Year<(c.PYC+c.totalAccruedHours),
				   IIF(sr.Max_Accrual_Per_Year-(c.PYC+c.totalAccruedHours)<0,0,
				   sr.Max_Accrual_Per_Year-(c.PYC+c.totalAccruedHours)),c.totalAccruedHours),c.totalAccruedHours)
FROM #tempsickhours_C c
JOIN #Sick_Time_Accrual_Rule_C sr ON sr.Sick_Time_Rule_Id = c.Sick_Time_Rule_Id
WHERE c.isCurrentYear=1



DROP TABLE IF EXISTS #missingcurrentemployees
SELECT h.Eor_Employee_Id,h.Client_Id,h.Sick_Time_Rule_Id,MAX(h.paidYear) as paidyear
INTO #missingcurrentemployees
FROM #tempsickhours_H h
WHERE NOT EXISTS(
SELECT 1
FROM #tempsickhours_C c
WHERE h.Eor_Employee_Id=c.Eor_Employee_Id
AND h.Client_Id =c.Client_Id
AND h.Sick_Time_Rule_Id=c.Sick_Time_Rule_Id)
GROUP BY h.Eor_Employee_Id,h.Client_Id,h.Sick_Time_Rule_Id

INSERT INTO #tempsickhours_C
(
Eor_Employee_Id,
Client_Id,
Sick_Time_Rule_Id,
paidYear,
totalWorkedHours,
totalAccruedHours,
totalSickTakenHours	,
totalPrevAccruedHours,
totalPrevSickTakenHours,
PYC,
workedhours,
isCurrentYear,
frontLoadHours
)
SELECT h.Eor_Employee_Id,
h.Client_Id,
h.Sick_Time_Rule_Id,
h.paidYear,
h.totalWorkedHours,
h.totalAccruedHours,
h.totalSickTakenHours	,
h.totalPrevAccruedHours,
h.totalPrevSickTakenHours,
h.PYC,
h.workedhours,
1 AS isCurrentYear,
h.frontLoadHours
FROM #tempsickhours_H h
JOIN #missingcurrentemployees m ON  m.Client_Id = h.Client_Id
AND m.Eor_Employee_Id = h.Eor_Employee_Id
AND m.paidyear = h.paidYear
AND m.Sick_Time_Rule_Id = h.Sick_Time_Rule_Id
WHERE NOT EXISTS(
SELECT 1
FROM #tempsickhours_C c
WHERE h.Eor_Employee_Id=c.Eor_Employee_Id
AND h.Client_Id =c.Client_Id
AND h.Sick_Time_Rule_Id=c.Sick_Time_Rule_Id)


DROP TABLE IF EXISTS #missingrehireemployees
SELECT h.Eor_Employee_Id,h.Client_Id,h.Sick_Time_Rule_Id,MAX(h.paidYear) as paidyear
INTO #missingrehireemployees
FROM #tempsickhours_Rehire h
WHERE NOT EXISTS(
SELECT 1
FROM #tempsickhours_C c
WHERE h.Eor_Employee_Id=c.Eor_Employee_Id
AND h.Client_Id =c.Client_Id
AND h.Sick_Time_Rule_Id=c.Sick_Time_Rule_Id)
GROUP BY h.Eor_Employee_Id,h.Client_Id,h.Sick_Time_Rule_Id

INSERT INTO #tempsickhours_C
(
Eor_Employee_Id,
Client_Id,
Sick_Time_Rule_Id,
paidYear,
totalWorkedHours,
totalAccruedHours,
totalSickTakenHours	,
totalPrevAccruedHours,
totalPrevSickTakenHours,
PYC,
workedhours,
isCurrentYear,
frontLoadHours
)
SELECT h.Eor_Employee_Id,
h.Client_Id,
h.Sick_Time_Rule_Id,
h.paidYear,
h.totalWorkedHours,
h.totalAccruedHours,
h.totalSickTakenHours	,
h.totalPrevAccruedHours,
h.totalPrevSickTakenHours,
h.PYC,
h.workedhours,
1 AS isCurrentYear,
h.frontLoadHours
FROM #tempsickhours_Rehire h
JOIN #missingrehireemployees m ON  m.Client_Id = h.Client_Id
AND m.Eor_Employee_Id = h.Eor_Employee_Id
AND m.paidyear = h.paidYear
AND m.Sick_Time_Rule_Id = h.Sick_Time_Rule_Id
WHERE NOT EXISTS(
SELECT 1
FROM #tempsickhours_C c
WHERE h.Eor_Employee_Id=c.Eor_Employee_Id
AND h.Client_Id =c.Client_Id
AND h.Sick_Time_Rule_Id=c.Sick_Time_Rule_Id)

DROP TABLE IF EXISTS #maxpaidyear_C;
SELECT Client_Id,
       Eor_Employee_Id,
       Sick_Time_Rule_Id,
       MAX(paidYear) AS paidYear
INTO #maxpaidyear_C
FROM #tempsickhours_C
GROUP BY Client_Id,
         Eor_Employee_Id,
         Sick_Time_Rule_Id;
-- */
SELECT DISTINCT
       cl.Client_Id,
       sp.Eor_Employee_Id,       
       cl.Client_Name,
       cl.Am_Customer_Num,
       sr.Rule_Name,
       em.First_Name,
       em.Last_Name,
       RIGHT(em.SSN, 4) AS last4ssn,
       sr.State,
       sr.City,
       t.paidYear,
       sp.Employee_Accrual_Id,
       sp.Client_Id,
       sp.Eor_Employee_Id,
       sp.rule_id,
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
       csr.Front_Load_All_Employees,
       '--"Total PYC: "' + CONVERT(VARCHAR(100), sp.prev_year_sick_time_available) + CHAR(10)
       + ' UPDATE sp SET sp.prev_year_sick_time_available=' + CONVERT(VARCHAR(100), t.PYC)
       + ', last_run_date=getdate() FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE Client_Id='
       + CONVERT(VARCHAR(100), sp.Client_Id) + ' AND Eor_Employee_Id=' + CONVERT(VARCHAR(100), t.Eor_Employee_Id)
       + ' AND Sick_Time_Rule_Id=' + CONVERT(VARCHAR(100), t.Sick_Time_Rule_Id) + CHAR(10) + 'GO' AS pychoursdiff,
	          '--"Total Worked Hours: "' + CONVERT(VARCHAR(100), sp.Total_Worked_Hours) + CHAR(10)
       + ' UPDATE sp SET sp.Total_Worked_Hours=' + CONVERT(VARCHAR(100), t.totalWorkedHours)
       + ', last_run_date=getdate() FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE Client_Id='
       + CONVERT(VARCHAR(100), sp.Client_Id) + ' AND Eor_Employee_Id=' + CONVERT(VARCHAR(100), t.Eor_Employee_Id)
       + ' AND rule_id=' + CONVERT(VARCHAR(100), t.Sick_Time_Rule_Id) + CHAR(10) + 'GO' AS workedhoursdiff,
       '--"Total Accrued Hours: "' + CONVERT(VARCHAR(100), sp.Total_Sick_Time_Availble) + CHAR(10)
       + ' UPDATE sp SET sp.Total_Sick_Time_Availble=' + CONVERT(VARCHAR(100), t.totalAccruedHours)
       + ', last_run_date=getdate() FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE Client_Id='
       + CONVERT(VARCHAR(100), sp.Client_Id) + ' AND Eor_Employee_Id=' + CONVERT(VARCHAR(100), t.Eor_Employee_Id)
       + ' AND rule_id=' + CONVERT(VARCHAR(100), t.Sick_Time_Rule_Id) + CHAR(10) + 'GO' AS AccruedHoursDiff,
       '--"Total Taken Hours: "' + CONVERT(VARCHAR(100), sp.Total_Sick_Time_Taken) + CHAR(10)
       + ' UPDATE sp SET sp.Total_Sick_Time_Taken=' + CONVERT(VARCHAR(100), t.totalSickTakenHours)
       + ', last_run_date=getdate() FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE Client_Id='
       + CONVERT(VARCHAR(100), sp.Client_Id) + ' AND Eor_Employee_Id=' + CONVERT(VARCHAR(100), t.Eor_Employee_Id)
       + ' AND rule_id=' + CONVERT(VARCHAR(100), t.Sick_Time_Rule_Id) + CHAR(10) + 'GO' AS takenhoursdiff	
FROM #tempsickhours_C t
    JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp
        ON sp.Client_Id = t.Client_Id
           AND sp.Eor_Employee_Id = t.Eor_Employee_Id
           AND sp.rule_id = t.Sick_Time_Rule_Id
    JOIN #test_sick_data ts
        ON ts.Employee_Accrual_Id = sp.Employee_Accrual_Id
    JOIN CapsPay.Sick_Time_Accrual_Rule sr
        ON sr.Rule_Id = sp.rule_id
           AND sr.Is_Deleted = 0
           AND sr.Is_Active = 1
    JOIN #maxpaidyear_C mp
        ON mp.Client_Id = t.Client_Id
           AND mp.Eor_Employee_Id = t.Eor_Employee_Id
           AND mp.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND mp.paidYear = t.paidYear
    JOIN #Sick_Time_Accrual_Rule_C csr
        ON csr.Client_Id = t.Client_Id
           AND csr.Sick_Time_Rule_Id = t.Sick_Time_Rule_Id
           AND csr.Is_Active = 1
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = csr.Client_Id
           AND cl.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee ee
        ON ee.Eor_Employee_Id = t.Eor_Employee_Id
           AND ee.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master em
        ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
           AND em.Is_Deleted = 0
WHERE (
          ( sp.Total_Worked_Hours != t.totalWorkedHours
		  AND ((sp.Total_Worked_Hours-t.totalWorkedHours)>0.1 OR (t.totalWorkedHours-sp.Total_Worked_Hours)>0.1))
          OR (sp.Total_Sick_Time_Availble != t.totalAccruedHours
		  AND ((sp.Total_Sick_Time_Availble-t.totalAccruedHours)>0.1 OR (t.totalAccruedHours-sp.Total_Sick_Time_Availble)>0.1))
          OR (sp.Total_Sick_Time_Taken != t.totalSickTakenHours
		  AND ((sp.Total_Sick_Time_Taken-t.totalSickTakenHours)>0.1 OR (t.totalSickTakenHours-sp.Total_Sick_Time_Taken)>0.1))
OR
    (
        t.PYC != sp.prev_year_sick_time_available
        AND
        (
            (sp.prev_year_sick_time_available - t.PYC) > 0.1
            OR (t.PYC - sp.prev_year_sick_time_available) > 0.1
        )
    )
      );
--AND  t.PYC<0
--AND sp.Eor_Employee_Id=1759713

SELECT *
FROM #tempsickhours_C
where eor_employee_id=622776

SELECT *
FROM #tempsickhourdetails_C
where Eor_Employee_Id=622776

SELECT *
FROM #test_sick_data
WHERE Eor_Employee_Id=622776



