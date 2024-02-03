SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

--/*
DROP TABLE IF EXISTS #test_sick_data;
SELECT DISTINCT
       sp.*
INTO #test_sick_data
FROM CapsPay.Sick_Time_Accrual_Processed_Data sp
    JOIN CapsPay.Client_Sick_Time_Accrual_Rule pser
        ON pser.Client_Id = sp.Client_Id
           AND pser.Is_Deleted = 0
           AND sp.rule_id = pser.Sick_Time_Rule_Id
           AND pser.Is_Active = 1
    JOIN CapsPay.Sick_Time_Accrual_Rule sr
        ON sr.Rule_Id = pser.Sick_Time_Rule_Id
           AND sr.Is_Deleted = 0
WHERE pser.Is_Active = 1 --AND sp.Eor_Employee_Id=1851985
      AND sr.Is_Active = 1
      AND sp.is_deleted = 0
      AND sp.Client_Id IN ( 10379, 12922 );


DROP TABLE IF EXISTS #tempsickhourdetails;
SELECT ps.Eor_Employee_Id,
       cl.Client_Id,
       sr.Rule_Id,
       tcg.Timecard_Gross_Id,
       ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY cl.Client_Id,
                                                           ps.Eor_Employee_Id,
                                                           sr.Rule_Id --,
                                                                      -- YEAR(ps.Pay_Date)
                                              ORDER BY tcg.Work_End_Date
                                             ),
                 tcg.Work_Start_Date
             ) AS Previous_Work_End_Date,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       ig.Pay_Date,
       DATEDIFF(
                   DAY,
                   ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY cl.Client_Id,
                                                                       ps.Eor_Employee_Id,
                                                                       sr.Rule_Id --,
                                                          --  YEAR(ps.Pay_Date)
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
       --(CASE WHEN YEAR(tcg.Work_Start_Date)<YEAR(GETDATE()) AND pay.Is_Sicktime_Accrual=1  THEN IIF((tcg.Sick_Time_Hours*sr.Accrual_Rate)=0,0,(tcg.Sick_Time_Hours*sr.Accrual_Rate))/sr.Accrual_Min_Hours ELSE 0 END)-
       --(CASE WHEN YEAR(tcg.Work_Start_Date)<YEAR(GETDATE()) AND ISNULL(pay.Is_Sicktime_Accrual,0)=0 THEN tcg.Sick_Time_Hours ELSE 0 END) AS PYC,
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
INTO #tempsickhourdetails


--SELECT 1	   
FROM #test_sick_data t
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Eor_Employee_Id = t.Eor_Employee_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
           AND proj.Client_Id = t.Client_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = proj.Client_Id
           AND cl.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
           AND projloc.Project_Id = proj.Project_Id
    JOIN CapsPay.Sick_Time_Accrual_Rule sr
        ON sr.State = tcg.Work_State
           AND sr.Effective_Date <= tcg.Work_Start_Date
           --AND sr.Effective_Date <= tcg.Work_End_Date
           AND sr.Is_Deleted = 0
           AND sr.Is_Active = 1
           AND sr.Rule_Id = t.rule_id
    INNER JOIN HIST.Client_Sick_Time_Accrual_Rule cesr
        ON cesr.Client_Id = cl.Client_Id
           AND cesr.Sick_Time_Rule_Id = sr.Rule_Id
           AND cesr.Is_Deleted = 0
           AND cesr.Is_Active = 1
           AND cesr.Effective_Date <= tcg.Work_Start_Date
    JOIN CapsPay.Sick_Time_City_Zip_Code_Mapping zip
        ON zip.State = tcg.Work_State
           AND projloc.Zip
           BETWEEN zip.zip_from AND zip.zip_to
           AND zip.is_deleted = 0
           AND tcg.Work_Start_Date >= zip.effective_date
           AND tcg.Work_End_Date >= zip.effective_date
           AND sr.Rule_Id = zip.sick_rule_id
    JOIN CapsPay.Pr_Pay_Type pt
        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
           AND pt.Is_Deleted = 0
WHERE tch.Is_Sick_Time_Processed = 1
      AND ig.Is_Sent_To_Accounting = 1
      AND
      (
          pt.Is_Sicktime_Accrual = 1
          OR pt.Is_Sick_Pay = 1
      )
      --AND
      --(
      --    pt.Is_Sicktime_Accrual = 1
      --    OR tcg.Is_Sick_Pay = 1
      --)
      AND
      (
          zip.Sick_Time_City_Zip_Code_Mapping_Id IS NOT NULL
          AND ISNULL(sr.City, '') = zip.City
      )
      AND sr.Rule_Id != 45;



INSERT INTO #tempsickhourdetails
SELECT ps.Eor_Employee_Id,
       cl.Client_Id,
       sr.Rule_Id,
       tcg.Timecard_Gross_Id,
       ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY cl.Client_Id,
                                                           ps.Eor_Employee_Id,
                                                           sr.Rule_Id --,
                                              -- YEAR(ps.Pay_Date)
                                              ORDER BY --ps.Pay_Date,
                                                  tcg.Work_End_Date
                                             ),
                 tcg.Work_Start_Date
             ) AS Previous_Work_End_Date,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       ig.Pay_Date,
       DATEDIFF(
                   DAY,
                   ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY cl.Client_Id,
                                                                       ps.Eor_Employee_Id,
                                                                       sr.Rule_Id --,
                                                          --  YEAR(ps.Pay_Date)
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
       --(CASE WHEN YEAR(tcg.Work_Start_Date)<YEAR(GETDATE()) AND pay.Is_Sicktime_Accrual=1  THEN IIF((tcg.Sick_Time_Hours*sr.Accrual_Rate)=0,0,(tcg.Sick_Time_Hours*sr.Accrual_Rate))/sr.Accrual_Min_Hours ELSE 0 END)-
       --(CASE WHEN YEAR(tcg.Work_Start_Date)<YEAR(GETDATE()) AND ISNULL(pay.Is_Sicktime_Accrual,0)=0 THEN tcg.Sick_Time_Hours ELSE 0 END) AS PYC,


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


--SELECT 1	   
FROM #test_sick_data t
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Eor_Employee_Id = t.Eor_Employee_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
           AND proj.Client_Id = t.Client_Id
           AND proj.Is_Deleted = 0
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = proj.Client_Id
           AND cl.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0
    JOIN CapsPay.Cl_Project_Location projloc
        ON projloc.Project_Location_Id = tcg.Project_Location_Id
           AND projloc.Is_Deleted = 0
           AND projloc.Project_Id = proj.Project_Id
    JOIN CapsPay.Sick_Time_Accrual_Rule sr
        ON sr.State = tcg.Work_State
           AND sr.Effective_Date <= tcg.Work_Start_Date
           AND sr.Is_Deleted = 0
           AND sr.Is_Active = 1
           AND sr.Rule_Id = t.rule_id
    INNER JOIN HIST.Client_Sick_Time_Accrual_Rule cesr
        ON cesr.Client_Id = cl.Client_Id
           AND cesr.Sick_Time_Rule_Id = sr.Rule_Id
           AND cesr.Is_Deleted = 0
           AND cesr.Is_Active = 1
           AND cesr.Effective_Date <= tcg.Work_Start_Date
    JOIN CapsPay.Pr_Pay_Type pt
        ON pt.Pay_Type_Id = tcg.Pay_Type_Id
           AND pt.Is_Deleted = 0
WHERE tch.Is_Sick_Time_Processed = 1
      AND ig.Is_Sent_To_Accounting = 1
      AND
      (
          pt.Is_Sicktime_Accrual = 1
          OR pt.Is_Sick_Pay = 1
      )
      --AND
      --(
      --    pt.Is_Sicktime_Accrual = 1
      --    OR tcg.Is_Sick_Pay = 1
      --)
      AND ISNULL(sr.City, '') = ''
      AND sr.Rule_Id != 45;



UPDATE t
SET t.rehireDate = Work_Start_Date,
    t.rehire = 1
FROM #tempsickhourdetails t
    JOIN HIST.Client_Sick_Time_Accrual_Rule sr
        ON sr.Sick_Time_Rule_Id = t.Rule_Id
           AND sr.Is_Carry_On_Rehire = 1
           AND sr.Rehired_Days > 0
           AND Days_Gap > sr.Rehired_Days;


DROP TABLE IF EXISTS #rehiredate;
SELECT t.Client_Id,
       t.Eor_Employee_Id,
       t.Rule_Id,
       MAX(t.rehireDate) AS rehireDate
INTO #rehiredate
FROM #tempsickhourdetails t
WHERE t.rehire = 1
GROUP BY t.Client_Id,
         t.Eor_Employee_Id,
         t.Rule_Id;

UPDATE t
SET t.isDeleted = 1
FROM #tempsickhourdetails t
    JOIN #rehiredate r
        ON r.Client_Id = t.Client_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Rule_Id = t.Rule_Id
           AND t.Work_End_Date < r.rehireDate;

DROP TABLE IF EXISTS #rehiredList2;
SELECT t.Client_Id,
       t.Eor_Employee_Id,
       t.Rule_Id,
       MAX(t.Work_End_Date) AS lastWorkedDate
INTO #rehiredList2
FROM #tempsickhourdetails t
    JOIN HIST.Client_Sick_Time_Accrual_Rule sr
        ON sr.Sick_Time_Rule_Id = t.Rule_Id
WHERE t.isDeleted = 0
      AND sr.Is_Carry_On_Rehire = 1
      AND sr.Rehired_Days > 0
GROUP BY t.Client_Id,
         t.Eor_Employee_Id,
         t.Rule_Id
HAVING DATEDIFF(DAY, MAX(t.Work_End_Date), CONVERT(DATE, CONCAT('01/01/', YEAR(GETDATE())))) > MAX(sr.Rehired_Days);


--SELECT * FROM #tempsickhourdetails ORDER BY Work_End_Date DESC
--SELECT t.Client_Id,
--       t.Eor_Employee_Id,
--       t.Rule_Id,
--       MAX(t.Work_End_Date) AS lastWorkedDate,
--	   MAX(sr.Rehired_Days),
--	   MAX(t.Work_End_Date)
----INTO #rehiredList2
--FROM #tempsickhourdetails t
--    JOIN HIST.Client_Sick_Time_Accrual_Rule sr
--        ON sr.Sick_Time_Rule_Id = t.Rule_Id
--WHERE t.isDeleted = 0
--       AND sr.Is_Carry_On_Rehire = 1
--           AND sr.Rehired_Days > 0
--GROUP BY t.Client_Id,
--         t.Eor_Employee_Id,
--         t.Rule_Id
--HAVING DATEDIFF(DAY, MAX(t.Work_End_Date), CONVERT(DATE, CONCAT('01/01/', YEAR(GETDATE())))) > MAX(sr.Rehired_Days);

UPDATE t
SET t.rehireDate = lastWorkedDate,
    t.rehire = 1
FROM #tempsickhourdetails t
    JOIN #rehiredList2 r
        ON r.Rule_Id = t.Rule_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Client_Id = t.Client_Id
           AND NOT EXISTS
                   (
                       SELECT 1
                       FROM #rehiredate rd
                       WHERE rd.Client_Id = t.Client_Id
                             AND rd.Eor_Employee_Id = t.Eor_Employee_Id
                             AND rd.Rule_Id = t.Rule_Id
                   );;

DROP TABLE IF EXISTS #rehiredate2;
SELECT t.Client_Id,
       t.Eor_Employee_Id,
       t.Rule_Id,
       MAX(t.rehireDate) AS rehireDate
INTO #rehiredate2
FROM #tempsickhourdetails t
WHERE t.rehire = 1
      AND t.isDeleted = 0
GROUP BY t.Client_Id,
         t.Eor_Employee_Id,
         t.Rule_Id;

UPDATE t
SET t.isDeleted = 1
FROM #tempsickhourdetails t
    JOIN #rehiredate2 r
        ON r.Client_Id = t.Client_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Rule_Id = t.Rule_Id
           AND t.Work_End_Date <= r.rehireDate
           AND t.isDeleted = 0
           AND NOT EXISTS
                   (
                       SELECT 1
                       FROM #rehiredate rd
                       WHERE rd.Client_Id = t.Client_Id
                             AND rd.Eor_Employee_Id = t.Eor_Employee_Id
                             AND rd.Rule_Id = t.Rule_Id
                   );;

DROP TABLE IF EXISTS #tempsickhours;
SELECT t.Eor_Employee_Id,
       t.Client_Id,
       t.Rule_Id,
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
INTO #tempsickhours
FROM #tempsickhourdetails t
WHERE t.isDeleted = 0
GROUP BY t.Eor_Employee_Id,
         t.Client_Id,
         t.Rule_Id,
         ISNULL(t.isCurrentYear, 0),
         YEAR(t.Work_Start_Date);

DROP TABLE IF EXISTS #prevFrontLoadHours;
SELECT t.Eor_Employee_Id,
       t.Client_Id,
       t.Rule_Id,
       MAX(t.Front_Load_All_Employees) AS frontLoadHours
INTO #prevFrontLoadHours
FROM #tempsickhourdetails t
WHERE t.isDeleted = 0
      AND isCurrentYear = 0
GROUP BY t.Eor_Employee_Id,
         t.Client_Id,
         t.Rule_Id;

UPDATE t
SET t.frontLoadHours = pt.frontLoadHours
FROM #tempsickhours t
    JOIN #prevFrontLoadHours pt
        ON pt.Client_Id = t.Client_Id
           AND pt.Eor_Employee_Id = t.Eor_Employee_Id
           AND pt.Rule_Id = t.Rule_Id;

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
FROM #tempsickhours
ORDER BY paidYear;

DECLARE @i INT = 1;
WHILE (@i <= (SELECT COUNT(*)FROM #paidYears))
BEGIN

    UPDATE t
    SET t.PYC = tp.PYC
    FROM #tempsickhours t
        JOIN #paidYears p
            ON p.paidyear = t.paidYear
        JOIN #tempsickhours tp
            ON tp.Client_Id = t.Client_Id
               AND tp.Eor_Employee_Id = t.Eor_Employee_Id
               AND tp.Rule_Id = t.Rule_Id
               AND tp.paidYear < t.paidYear
    WHERE p.Id = @i
          AND tp.paidYear = p.paidyear - 1;

    UPDATE t
    SET t.PYC = 0
    FROM #tempsickhours t
    WHERE t.PYC IS NULL;



    UPDATE t
    SET t.totalPrevAccruedHours = IIF(t.frontLoadHours > 0,
                                      t.frontLoadHours,
                                      IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                          0,
                                          IIF(sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC),
                                              (sr.Max_Accrual_Per_Year - t.PYC),
                                              t.totalPrevAccruedHours)))
    FROM #tempsickhours t
        JOIN #paidYears p
            ON p.paidyear = t.paidYear
        JOIN HIST.Client_Sick_Time_Accrual_Rule sr
            ON sr.Sick_Time_Rule_Id = t.Rule_Id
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
                                                         + IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                                               0,
                                                               IIF(sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours,
                                                                   sr.Max_Accrual_Per_Year,
                                                                   IIF(
                                                                       sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours
                                                                                                   + t.PYC
                                                                                                  ),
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
                                      IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                          0,
                                          IIF(sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours,
                                              sr.Max_Accrual_Per_Year,
                                              IIF(sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC),
                                                  sr.Max_Accrual_Per_Year - t.PYC,
                                                  t.totalPrevAccruedHours))))
    FROM #tempsickhours t
        JOIN #paidYears p
            ON p.paidyear = t.paidYear
        JOIN HIST.Client_Sick_Time_Accrual_Rule sr
            ON sr.Sick_Time_Rule_Id = t.Rule_Id
               AND sr.Client_Id = t.Client_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @i;

    UPDATE t
    SET t.totalPrevAccruedHours = IIF(t.frontLoadHours > 0,
                                      t.frontLoadHours,
                                      IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                          0,
                                          IIF(sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC),
                                              (sr.Max_Accrual_Per_Year - t.PYC),
                                              t.totalPrevAccruedHours)))
    FROM #tempsickhours t
        JOIN #paidYears p
            ON p.paidyear = t.paidYear
        JOIN HIST.Client_Sick_Time_Accrual_Rule sr
            ON sr.Sick_Time_Rule_Id = t.Rule_Id
               AND sr.Client_Id = t.Client_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @i;

    UPDATE t
    SET t.PYC = 0
    FROM #tempsickhours t
        JOIN HIST.Client_Sick_Time_Accrual_Rule sr
            ON sr.Sick_Time_Rule_Id = t.Rule_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
               AND sr.Client_Id = t.Client_Id
        JOIN #paidYears p
            ON p.paidyear = t.paidYear
        JOIN #tempsickhours cy
            ON cy.Eor_Employee_Id = t.Eor_Employee_Id
               AND cy.Client_Id = t.Client_Id
               AND cy.Rule_Id = t.Rule_Id
               AND cy.isCurrentYear = 1
    WHERE t.PYC != 0
          AND sr.Front_Load_All_Employees != 0
          AND cy.totalWorkedHours != 0
          AND p.Id = @i;

    SET @i = @i + 1;
END;

UPDATE t
SET t.totalAccruedHours = IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                              0,
                              IIF(sr.Max_Accrual_Per_Year <= t.totalAccruedHours,
                                  sr.Max_Accrual_Per_Year,
                                  IIF(sr.Max_Accrual_Per_Year <= (t.totalAccruedHours + t.PYC),
                                      sr.Max_Accrual_Per_Year - t.PYC,
                                      t.totalAccruedHours)))
FROM #tempsickhours t
    JOIN HIST.Client_Sick_Time_Accrual_Rule sr
        ON sr.Sick_Time_Rule_Id = t.Rule_Id
           AND t.Client_Id = sr.Client_Id
           AND sr.Is_Deleted = 0
           AND sr.Is_Active = 1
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
FROM #tempsickhours t
    JOIN HIST.Client_Sick_Time_Accrual_Rule sr
        ON sr.Sick_Time_Rule_Id = t.Rule_Id
           AND sr.Client_Id = t.Client_Id
           AND sr.Is_Deleted = 0
           AND sr.Is_Active = 1
    JOIN #paidYears p
        ON p.paidyear = t.paidYear
WHERE sr.Front_Load_All_Employees != 0
      AND t.totalWorkedHours != 0
      AND p.paidyear = YEAR(GETDATE());


DROP TABLE IF EXISTS #maxpaidyear;
SELECT Client_Id,
       Eor_Employee_Id,
       Rule_Id,
       MAX(paidYear) AS paidYear
INTO #maxpaidyear
FROM #tempsickhours
GROUP BY Client_Id,
         Eor_Employee_Id,
         Rule_Id;

-- */
SELECT DISTINCT
       cl.Client_Id,
       sp.Eor_Employee_Id,
       mp.Rule_Id,
       cl.Client_Name,
       cl.Am_Customer_Num,
       sr.Rule_Name,
       em.First_Name,
       em.Last_Name,
       RIGHT(em.SSN, 4) AS last4ssn,
       sr.State,
       sr.City,
       t.paidYear,
       t.totalAccruedHours - sp.Total_Sick_Time_Availble,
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
       + ' AND rule_id=' + CONVERT(VARCHAR(100), t.Rule_Id) + CHAR(10) + 'GO' AS pychoursdiff,
       '--"Total Worked Hours: "' + CONVERT(VARCHAR(100), sp.Total_Worked_Hours) + CHAR(10)
       + ' UPDATE sp SET sp.Total_Worked_Hours=' + CONVERT(VARCHAR(100), t.totalWorkedHours)
       + ', last_run_date=getdate() FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE Client_Id='
       + CONVERT(VARCHAR(100), sp.Client_Id) + ' AND Eor_Employee_Id=' + CONVERT(VARCHAR(100), t.Eor_Employee_Id)
       + ' AND rule_id=' + CONVERT(VARCHAR(100), t.Rule_Id) + CHAR(10) + 'GO' AS workedhoursdiff,
       '--"Total Accrued Hours: "' + CONVERT(VARCHAR(100), sp.Total_Sick_Time_Availble) + CHAR(10)
       + ' UPDATE sp SET sp.Total_Sick_Time_Availble=' + CONVERT(VARCHAR(100), t.totalAccruedHours)
       + ', last_run_date=getdate() FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE Client_Id='
       + CONVERT(VARCHAR(100), sp.Client_Id) + ' AND Eor_Employee_Id=' + CONVERT(VARCHAR(100), t.Eor_Employee_Id)
       + ' AND rule_id=' + CONVERT(VARCHAR(100), t.Rule_Id) + CHAR(10) + 'GO' AS AccruedHoursDiff,
       '--"Total Taken Hours: "' + CONVERT(VARCHAR(100), sp.Total_Sick_Time_Taken) + CHAR(10)
       + ' UPDATE sp SET sp.Total_Sick_Time_Taken=' + CONVERT(VARCHAR(100), t.totalSickTakenHours)
       + ', last_run_date=getdate() FROM CapsPay.Sick_Time_Accrual_Processed_Data sp WHERE Client_Id='
       + CONVERT(VARCHAR(100), sp.Client_Id) + ' AND Eor_Employee_Id=' + CONVERT(VARCHAR(100), t.Eor_Employee_Id)
       + ' AND rule_id=' + CONVERT(VARCHAR(100), t.Rule_Id) + CHAR(10) + 'GO' AS takenhoursdiff
FROM #tempsickhours t
    JOIN CapsPay.Sick_Time_Accrual_Processed_Data sp
        ON sp.Client_Id = t.Client_Id
           AND sp.Eor_Employee_Id = t.Eor_Employee_Id
           AND sp.rule_id = t.Rule_Id
    JOIN #test_sick_data ts
        ON ts.Employee_Accrual_Id = sp.Employee_Accrual_Id
    JOIN CapsPay.Sick_Time_Accrual_Rule sr
        ON sr.Rule_Id = sp.rule_id
           AND sr.Is_Deleted = 0
           AND sr.Is_Active = 1
    JOIN #maxpaidyear mp
        ON mp.Client_Id = t.Client_Id
           AND mp.Eor_Employee_Id = t.Eor_Employee_Id
           AND mp.Rule_Id = t.Rule_Id
           AND mp.paidYear = t.paidYear
    JOIN HIST.Client_Sick_Time_Accrual_Rule csr
        ON csr.Client_Id = t.Client_Id
           --AND csr.Eor_Employee_Id = t.Eor_Employee_Id
           AND csr.Sick_Time_Rule_Id = t.Rule_Id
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


/*
SELECT * FROM CapsPay.Sick_Time_Accrual_Processed_History_Data where Eor_Employee_Id=1847078 AND Client_Id=10379 and rule_id=1 
ORDER BY 1 DESC

SELECT * FROM #tempsickhours WHERE Eor_Employee_Id=1847078 ORDER BY paidYear

SELECT ps.Eor_Employee_Id,YEAR(tcg.Work_Start_Date),SUM(tcg.Sick_Time_Hours)/30
FROM CapsPay.Ps_Pay_Sheet ps 
JOIN CapsPay.Pr_Invoice_Group ig 
ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
AND ig.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Header tch 
ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
AND tch.Is_Deleted=0
JOIN CapsPay.Tc_Timecard_Gross tcg 
ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
AND tcg.Is_Deleted=0
WHERE ps.Is_Deleted=0
AND ig.Is_Sent_To_Accounting=1
--AND =2023
AND tcg.Is_Sick_Pay=0
AND ps.Eor_Employee_Id=1847078
AND ig.Client_Id=10379 AND tcg.Work_State='CA'
GROUP BY ps.Eor_Employee_Id,YEAR(tcg.Work_Start_Date)

*/