SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @P_Client_Id INT = 7867; --8499

DROP TABLE IF EXISTS #tempsickhourdetails;
SELECT ROW_NUMBER() OVER (PARTITION BY cl.Client_Sick_Time_Pool_Id,
                                       ps.Eor_Employee_Id,
                                       sr.Rule_Id,
                                       YEAR(ps.Pay_Date)
                          ORDER BY tcg.Work_End_Date
                         ) AS rowNum,
       ps.Eor_Employee_Id,
       cl.Client_Id,
       cl.Client_Sick_Time_Pool_Id,
       47 AS Rule_Id,
       tcg.Timecard_Gross_Id,
       ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY cl.Client_Sick_Time_Pool_Id,
                                                           ps.Eor_Employee_Id,
                                                           sr.Rule_Id,
                                                           YEAR(ps.Pay_Date)
                                              ORDER BY tcg.Work_End_Date
                                             ),
                 tcg.Work_Start_Date
             ) AS Previous_Work_End_Date,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       ps.Pay_Date,
       DATEDIFF(
                   DAY,
                   ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY cl.Client_Sick_Time_Pool_Id,
                                                                       ps.Eor_Employee_Id,
                                                                       sr.Rule_Id
                                                          ORDER BY tcg.Work_End_Date
                                                         ),
                             tcg.Work_Start_Date
                         ),
                   tcg.Work_Start_Date
               ) AS Days_Gap,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND tcg.Is_Pay_Type_Sick_Time_Accrual = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalWorkedHours,
       CONVERT(
                  DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) = YEAR(GETDATE())
                           AND tcg.Is_Pay_Type_Sick_Time_Accrual = 1 THEN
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
                           AND ISNULL(tcg.Is_Sick_Pay, 0) = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalSickTakenHours,
       --(CASE WHEN YEAR(tcg.Work_Start_Date)<YEAR(GETDATE()) AND tcg.Is_Pay_Type_Sick_Time_Accrual=1  THEN IIF((tcg.Sick_Time_Hours*sr.Accrual_Rate)=0,0,(tcg.Sick_Time_Hours*sr.Accrual_Rate))/sr.Accrual_Min_Hours ELSE 0 END)-
       --(CASE WHEN YEAR(tcg.Work_Start_Date)<YEAR(GETDATE()) AND ISNULL(tcg.Is_Pay_Type_Sick_Time_Accrual,0)=0 THEN tcg.Sick_Time_Hours ELSE 0 END) AS PYC,
       CONVERT(   DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND tcg.Is_Pay_Type_Sick_Time_Accrual = 1 THEN
                          tcg.Sick_Time_Hours
                      ELSE
                          0
                  END
              ) AS totalPrevWorkedHours,
       CONVERT(
                  DECIMAL(18, 6),
                  CASE
                      WHEN YEAR(tcg.Work_Start_Date) < YEAR(GETDATE())
                           AND tcg.Is_Pay_Type_Sick_Time_Accrual = 1 THEN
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
       CONVERT(INT, YEAR(tcg.Work_Start_Date)) AS paidYear
INTO #tempsickhourdetails
FROM CapsPay.Ps_Pay_Sheet ps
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
           --AND proj.client_id=t.Client_Sick_Time_Pool_Id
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
    JOIN CapsPay.Pr_Pay_Type pay
        ON pay.Pay_Type_Id = tcg.Pay_Type_Id
           AND pay.Is_Deleted = 0
    JOIN CapsPay.Sick_Time_Accrual_Rule sr
        ON 1 = 1
           ----    ON sr.State = tcg.Work_State
           --AND sr.Effective_Date <= tcg.Work_Start_Date
           --AND sr.Effective_Date <= tcg.Work_End_Date
           AND sr.Is_Deleted = 0
    --AND sr.Is_Active = 1
    JOIN CapsPay.Pool_Sick_Time_Accrual_Rule psr
        ON psr.Client_Sick_Time_Pool_Id = cl.Client_Sick_Time_Pool_Id
           AND psr.Is_Deleted = 0
           AND psr.Is_Active = 1
           AND sr.Effective_Date <= tcg.Work_Start_Date
           AND sr.Effective_Date <= tcg.Work_End_Date
WHERE cl.Client_Sick_Time_Pool_Id IS NOT NULL
      --AND tch.Is_Sick_Time_Processed=1
      AND cl.Client_Id = @P_Client_Id
      --AND ps.Eor_Employee_Id=559934
      AND ig.Is_Sent_To_Accounting = 1
      --AND sr.Rule_Id=1
      AND
      (
          tcg.Is_Pay_Type_Sick_Time_Accrual = 1
          OR tcg.Is_Sick_Pay = 1
      );
--AND ps.Eor_Employee_Id=577265
--AND
--sr.Rule_Id=47
--AND ps.Eor_Employee_Id=1801100



UPDATE t
SET t.rehireDate = Work_Start_Date,
    t.rehire = 1
FROM #tempsickhourdetails t
    JOIN CapsPay.Pool_Sick_Time_Accrual_Rule sr
        ON sr.Sick_Time_Rule_Id = t.Rule_Id
           AND sr.Is_Carry_On_Rehire = 1
           AND sr.Rehired_Days > 0
           AND Days_Gap > sr.Rehired_Days;





DROP TABLE IF EXISTS #rehiredate;
SELECT t.Client_Sick_Time_Pool_Id,
       t.Eor_Employee_Id,
       t.Rule_Id,
       MAX(t.rehireDate) AS rehireDate
INTO #rehiredate
FROM #tempsickhourdetails t
WHERE t.rehire = 1
GROUP BY t.Client_Sick_Time_Pool_Id,
         t.Eor_Employee_Id,
         t.Rule_Id;

UPDATE t
SET t.isDeleted = 1
FROM #tempsickhourdetails t
    JOIN #rehiredate r
        ON r.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Rule_Id = t.Rule_Id
           AND t.Work_End_Date < r.rehireDate;

DROP TABLE IF EXISTS #rehiredList2;
SELECT t.Client_Sick_Time_Pool_Id,
       t.Eor_Employee_Id,
       t.Rule_Id,
       MAX(t.Work_End_Date) AS lastWorkedDate
INTO #rehiredList2
FROM #tempsickhourdetails t
    JOIN CapsPay.Pool_Sick_Time_Accrual_Rule sr
        ON sr.Sick_Time_Rule_Id = t.Rule_Id
WHERE t.isDeleted = 0
GROUP BY t.Client_Sick_Time_Pool_Id,
         t.Eor_Employee_Id,
         t.Rule_Id
HAVING DATEDIFF(DAY, MAX(t.Work_End_Date), CONVERT(DATE, CONCAT('01/03/', YEAR(GETDATE())))) > MAX(sr.Rehired_Days)
       AND 1 = 2;


--SELECT t.Client_Sick_Time_Pool_Id,
--       t.Eor_Employee_Id,
--       t.Rule_Id,
--       MAX(t.Work_End_Date) AS lastWorkedDate,
--	   DATEDIFF(DAY, MAX(t.Work_End_Date), CONVERT(DATE, CONCAT('01/03/', YEAR(GETDATE())))),
--	    MAX(sr.Rehired_Days)
----INTO #rehiredList2
--FROM #tempsickhourdetails t
--    JOIN CapsPay.Pool_Sick_Time_Accrual_Rule sr
--        ON sr.Sick_Time_Rule_Id = t.Rule_Id
--WHERE t.isDeleted = 0
--GROUP BY t.Client_Sick_Time_Pool_Id,
--         t.Eor_Employee_Id,
--         t.Rule_Id
--HAVING DATEDIFF(DAY, MAX(t.Work_End_Date), CONVERT(DATE, CONCAT('01/03/', YEAR(GETDATE())))) > MAX(sr.Rehired_Days);

UPDATE t
SET t.rehireDate = lastWorkedDate,
    t.rehire = 1
FROM #tempsickhourdetails t
    JOIN #rehiredList2 r
        ON r.Rule_Id = t.Rule_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id;

DROP TABLE IF EXISTS #rehiredate2;
SELECT t.Client_Sick_Time_Pool_Id,
       t.Eor_Employee_Id,
       t.Rule_Id,
       MAX(t.rehireDate) AS rehireDate
INTO #rehiredate2
FROM #tempsickhourdetails t
WHERE t.rehire = 1
      AND t.isDeleted = 0
GROUP BY t.Client_Sick_Time_Pool_Id,
         t.Eor_Employee_Id,
         t.Rule_Id;


UPDATE t
SET t.isDeleted = 1
FROM #tempsickhourdetails t
    JOIN #rehiredate2 r
        ON r.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND r.Eor_Employee_Id = t.Eor_Employee_Id
           AND r.Rule_Id = t.Rule_Id
           AND t.Work_End_Date <= r.rehireDate
           AND t.isDeleted = 0;

DROP TABLE IF EXISTS #tempsickhours;
SELECT t.Eor_Employee_Id,
       t.Client_Sick_Time_Pool_Id,
       t.Rule_Id,
       t.Client_Id,
       YEAR(t.Pay_Date) AS paidYear,
       CONVERT(DECIMAL(18, 6), SUM(t.totalWorkedHours)) AS totalWorkedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalAccruedHours)) AS totalAccruedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalSickTakenHours)) AS totalSickTakenHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalPrevAccruedHours)) AS totalPrevAccruedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalPrevSickTakenHours)) AS totalPrevSickTakenHours,
       CONVERT(DECIMAL(18, 6), 0) AS PYC,
       CONVERT(DECIMAL(18, 6), 0) AS modifiedAccruedHours,
       SUM(t.workedhours) AS workedhours,
       ISNULL(t.isCurrentYear, 0) AS isCurrentYear
INTO #tempsickhours
FROM #tempsickhourdetails t
WHERE t.isDeleted = 0
GROUP BY t.Eor_Employee_Id,
         t.Client_Sick_Time_Pool_Id,
         t.Rule_Id,
         t.Client_Id,
         ISNULL(t.isCurrentYear, 0),
         YEAR(t.Pay_Date);

--SELECT * FROM #tempsickhourdetails WHERE isDeleted=1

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
            ON tp.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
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
    SET t.totalPrevAccruedHours = IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                      0,
                                      IIF(sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC),
                                          (sr.Max_Accrual_Per_Year - t.PYC),
                                          t.totalPrevAccruedHours))
    FROM #tempsickhours t
        JOIN #paidYears p
            ON p.paidyear = t.paidYear
        JOIN CapsPay.Pool_Sick_Time_Accrual_Rule sr
            ON sr.Sick_Time_Rule_Id = t.Rule_Id
               AND sr.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @i;

    UPDATE t
    SET t.PYC = IIF(sr.Balance_Carry_Over_Cap > 0,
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
                    )),
        t.totalPrevAccruedHours = IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                      0,
                                      IIF(sr.Max_Accrual_Per_Year <= t.totalPrevAccruedHours,
                                          sr.Max_Accrual_Per_Year,
                                          IIF(sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC),
                                              sr.Max_Accrual_Per_Year - t.PYC,
                                              t.totalPrevAccruedHours)))
    FROM #tempsickhours t
        JOIN #paidYears p
            ON p.paidyear = t.paidYear
        JOIN CapsPay.Pool_Sick_Time_Accrual_Rule sr
            ON sr.Sick_Time_Rule_Id = t.Rule_Id
               AND sr.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @i;

    UPDATE t
    SET t.totalPrevAccruedHours = IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                      0,
                                      IIF(sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC),
                                          (sr.Max_Accrual_Per_Year - t.PYC),
                                          t.totalPrevAccruedHours))
    FROM #tempsickhours t
        JOIN #paidYears p
            ON p.paidyear = t.paidYear
        JOIN CapsPay.Pool_Sick_Time_Accrual_Rule sr
            ON sr.Sick_Time_Rule_Id = t.Rule_Id
               AND sr.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @i;

    UPDATE t
    SET t.PYC = 0
    FROM #tempsickhours t
        JOIN CapsPay.Pool_Sick_Time_Accrual_Rule sr
            ON sr.Sick_Time_Rule_Id = t.Rule_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
               AND sr.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
        JOIN #paidYears p
            ON p.paidyear = t.paidYear
        JOIN #tempsickhours cy
            ON cy.Eor_Employee_Id = t.Eor_Employee_Id
               AND cy.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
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
    JOIN CapsPay.Pool_Sick_Time_Accrual_Rule sr
        ON sr.Sick_Time_Rule_Id = t.Rule_Id
           AND t.Client_Sick_Time_Pool_Id = sr.Client_Sick_Time_Pool_Id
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

--UPDATE t
--SET t.totalAccruedHours = sr.Front_Load_All_Employees,t.PYC=0
--FROM #tempsickhourdetails t
-- JOIN CapsPay.Pool_Sick_Time_Accrual_Rule sr
--        ON sr.Sick_Time_Rule_Id = t.rule_id
--		AND sr.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
--           AND sr.Is_Deleted = 0
--           AND sr.Is_Active = 1
--    JOIN #paidYears p
--        ON p.paidyear = t.paidYear
--WHERE sr.Front_Load_All_Employees!=0
--      AND t.totalWorkedHours!=0
--      AND p.paidyear = YEAR(GETDATE());


DROP TABLE IF EXISTS #maxpaidyear;
SELECT Client_Sick_Time_Pool_Id,
       Eor_Employee_Id,
       Rule_Id,
       MAX(paidYear) AS paidYear
INTO #maxpaidyear
FROM #tempsickhours
GROUP BY Client_Sick_Time_Pool_Id,
         Eor_Employee_Id,
         Rule_Id;

--INSERT INTO CapsPay.Pool_Sick_Time_Accrual_Processed_Data
--(
--    Client_Sick_Time_Pool_Id,
--    Eor_Employee_Id,
--    Work_State,
--    City,
--    Total_Worked_Hours,
--    Total_Sick_Time_Availble,
--    Total_Sick_Time_Taken,
--    Last_Worked_Date,
--    Last_Paid_Date,
--    Rehire_Date,
--    Last_Run_Date,
--    Num_Worked_Days,
--    Is_Eligible,
--    prev_year_sick_time_available,
--    partial_hours,
--    rule_id,
--    is_deleted,
--    processed_week_number,
--    tmp_id,
--    All_Years_Worked_Hours,
--    First_Worked_Date
--)

SELECT  
       cl.Client_Id,
       t.Eor_Employee_Id,
       t.Rule_Id,
       cl.Client_Name,
       cl.Am_Customer_Num,
       NULL AS Rule_Name,
       em.First_Name,
       em.Last_Name,
       RIGHT(em.SSN, 4) AS last4ssn,
       NULL AS State,
       NULL AS City,
       t.paidYear,
       t.totalWorkedHours,
       t.totalAccruedHours,
       t.totalSickTakenHours,
       t.PYC,
       t.Rule_Id,
	   rehi.rehireDate 
--SELECT 1,t.Client_Sick_Time_Pool_Id
FROM #tempsickhours t
    JOIN #maxpaidyear mp
        ON mp.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND mp.Eor_Employee_Id = t.Eor_Employee_Id
           AND mp.Rule_Id = t.Rule_Id
           AND mp.paidYear = t.paidYear
    --  JOIN CapsPay.Pool_Sick_Time_Accrual_Rule sr
    --      ON sr.Sick_Time_Rule_Id = t.Rule_Id
    --AND sr.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
    --         AND sr.Is_Deleted = 0
    --         AND sr.Is_Active = 1
    --JOIN CapsPay.Sick_Time_Accrual_Rule sru
    --    ON sr.Sick_Time_Rule_Id = sru.Rule_Id
    --       AND sru.Is_Deleted = 0
    --       AND sru.Is_Active = 1
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Sick_Time_Pool_Id = t.Client_Sick_Time_Pool_Id
           AND cl.Client_Id = t.Client_Id
           AND cl.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee ee
        ON ee.Eor_Employee_Id = t.Eor_Employee_Id
           AND ee.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master em
        ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
           AND em.Is_Deleted = 0
    LEFT JOIN #rehiredate2 rehi ON rehi.Eor_Employee_Id = ee.Eor_Employee_Id
	AND rehi.Rule_Id = t.Rule_Id 
--AND ee.Eor_Employee_Id=559934
ORDER BY t.Client_Sick_Time_Pool_Id,
         t.Eor_Employee_Id,
         t.Rule_Id;





