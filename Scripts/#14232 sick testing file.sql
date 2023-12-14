SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE @P_Client_Id INT = 7867; -- 7867; --8499

DECLARE @P_Rule_Id INT 
SELECT  @P_Rule_Id=csr.Sick_Time_Rule_Id FROM CapsPay.Sick_Time_Accrual_Rule sr 
JOIN CapsPay.Client_Sick_Time_Accrual_Rule csr
ON csr.Sick_Time_Rule_Id = sr.Rule_Id
AND csr.Is_Deleted=0 
WHERE sr.Is_Deleted=0 AND csr.Client_Id=@P_Client_Id AND sr.Rule_Name='GENERAL SICK TIME' 

DROP TABLE IF EXISTS #tempsickhourdetails;
SELECT DISTINCT ROW_NUMBER() OVER (PARTITION BY cl.Client_Id,
                                       ps.Eor_Employee_Id,
                                       psr.Sick_Time_Rule_Id,
                                       YEAR(ps.Pay_Date)
                          ORDER BY tcg.Work_End_Date
                         ) AS rowNum,
       ps.Eor_Employee_Id,
       cl.Client_Id,
       psr.Sick_Time_Rule_Id AS Rule_Id,
       tcg.Timecard_Gross_Id,
       ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY cl.Client_Id,
                                                           ps.Eor_Employee_Id,
                                                           psr.Sick_Time_Rule_Id,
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
                   ISNULL(   LAG(tcg.Work_End_Date) OVER (PARTITION BY cl.Client_Id,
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
                           AND ISNULL(pt.Is_Sick_Pay, 0) = 1 THEN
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
   JOIN CapsPay.Pr_Pay_Type pt 
   ON pt.Pay_Type_Id = tcg.Pay_Type_Id
   AND pt.Is_Deleted=0
    JOIN CapsPay.Pa_Batch pb
        ON pb.Batch_Id = tch.Batch_Id
           AND pb.Is_Deleted = 0
    JOIN CapsPay.Cl_Project proj
        ON proj.Project_Id = pb.Project_Id
           --AND proj.client_id=t.Client_Id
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
        ON 1 = 1
           ----    ON sr.State = tcg.Work_State
           --AND '07-01-2015' <= tcg.Work_Start_Date
           --AND sr.Effective_Date <= tcg.Work_End_Date
           AND sr.Is_Deleted = 0
    --AND sr.Is_Active = 1
    JOIN CapsPay.Client_Sick_Time_Accrual_Rule psr
        ON psr.Client_Id = cl.Client_Id
		   AND '07-01-2015' <= tcg.Work_Start_Date
           AND psr.Is_Deleted = 0
           AND psr.Is_Active = 1
           AND psr.Effective_Date <= tcg.Work_Start_Date
WHERE cl.Client_Id IS NOT NULL
        AND cl.Client_Id = @P_Client_Id
      AND ps.Eor_Employee_Id=1864915
 --AND tch.Batch_Id=758922 
      AND ig.Is_Sent_To_Accounting = 1
      AND
      (
          pt.Is_Sicktime_Accrual = 1
          OR tcg.Is_Sick_Pay = 1
      )
        AND sr.Rule_Id = @P_Rule_Id;

		--SELECT * FROM #tempsickhourdetails

		/*
		INSERT INTO CapsPay.Sick_Time_Data
		    (
		        Client_Id,
		        Eor_Employee_Id,
		        Timecard_Gross_Id,
		        Work_Start_Date,
		        Work_End_Date,
		        Total_Worked_Hours,
		        Sick_Taken_Hours,
		        Is_Negative_Adjustment,
		        Days_Gap,
		        Day_Work_Start,
		        Is_Expired,
		        Pay_Date,
		        Pay_Year,
		        Last_Run_Date,
		        Is_Deleted,
		        Is_Processed,
		        Client_Sick_Time_Pool_Id,
		        Created_On
		    )
		SELECT DISTINCT
		        Client_Id,
		        Eor_Employee_Id,
		        Timecard_Gross_Id,
		        Work_Start_Date,
		        Work_End_Date,
		        totalWorkedHours,
		        totalSickTakenHours,
		        0,
		        Days_Gap,
		        NULL,
		        0,
		        Pay_Date,
		        YEAR(Pay_Date) AS Pay_Year,
		        NULL,
		        0 AS Is_Deleted,
		        0 AS Is_Processed,
		        NULL,
		        GETDATE()
				FROM #tempsickhourdetails 
			*/	 

				
UPDATE t
SET t.rehireDate = Work_Start_Date,
    t.rehire = 1
FROM #tempsickhourdetails t
    JOIN CapsPay.Client_Sick_Time_Accrual_Rule sr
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

DROP TABLE IF EXISTS #tempsickhours;
SELECT t.Eor_Employee_Id,
       t.Client_Id,
       t.Rule_Id,
       YEAR(t.Pay_Date) AS paidYear,
       CONVERT(DECIMAL(18, 6), SUM(t.totalWorkedHours)) AS totalWorkedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalAccruedHours)) AS totalAccruedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalSickTakenHours)) AS totalSickTakenHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalPrevAccruedHours)) AS totalPrevAccruedHours,
       CONVERT(DECIMAL(18, 6), SUM(t.totalPrevSickTakenHours)) AS totalPrevSickTakenHours,
       CONVERT(DECIMAL(18, 6), 0) AS PYC,
       SUM(t.workedhours) AS workedhours,
       ISNULL(t.isCurrentYear, 0) AS isCurrentYear--,
	   --MIN(t.Work_Start_Date) AS first_Work_Start_Date,
	   --MAX(t.Work_End_Date) AS Work_end_date
INTO #tempsickhours
FROM #tempsickhourdetails t
WHERE t.isDeleted = 0
GROUP BY t.Eor_Employee_Id,
         t.Client_Id,
         t.Rule_Id,
         ISNULL(t.isCurrentYear, 0),
         YEAR(t.Pay_Date);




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
    SET t.totalPrevAccruedHours = IIF(sr.Max_Accrual_Per_Year <= t.PYC,
                                      0,
                                      IIF(sr.Max_Accrual_Per_Year <= (t.totalPrevAccruedHours + t.PYC),
                                          (sr.Max_Accrual_Per_Year - t.PYC),
                                          t.totalPrevAccruedHours))
    FROM #tempsickhours t
        JOIN #paidYears p
            ON p.paidyear = t.paidYear
        JOIN CapsPay.Client_Sick_Time_Accrual_Rule sr
            ON sr.Sick_Time_Rule_Id = t.Rule_Id
               AND sr.Client_Id = t.Client_Id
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
        JOIN CapsPay.Client_Sick_Time_Accrual_Rule sr
            ON sr.Sick_Time_Rule_Id = t.Rule_Id
               AND sr.Client_Id = t.Client_Id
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
        JOIN CapsPay.Client_Sick_Time_Accrual_Rule sr
            ON sr.Sick_Time_Rule_Id = t.Rule_Id
               AND sr.Client_Id = t.Client_Id
               AND sr.Is_Deleted = 0
               AND sr.Is_Active = 1
    WHERE p.Id = @i;

    UPDATE t
    SET t.PYC = 0
    FROM #tempsickhours t
        JOIN CapsPay.Client_Sick_Time_Accrual_Rule sr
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
    JOIN CapsPay.Client_Sick_Time_Accrual_Rule sr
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
FROM #tempsickhourdetails t
    JOIN CapsPay.Client_Sick_Time_Accrual_Rule sr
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

		     DROP TABLE IF EXISTS #work_Dates;
    SELECT 
           std.Client_Id,
           std.Eor_Employee_Id,
           std.Rule_Id,
		   MIN(std.Work_Start_Date) AS Work_Start_Date,
		   MAX (std.Work_End_Date) AS Work_End_Date,
		   MAX(std.Pay_Date) AS Pay_Date
    INTO #work_Dates
    FROM #tempsickhourdetails std
	WHERE std.isDeleted=0
    --WHERE DATEDIFF(DAY, std.Work_Start_Date, GETDATE()) >= csr.Wait_Period_Days
	GROUP BY 
	      std.Client_Id,
           std.Eor_Employee_Id,
           std.Rule_Id


		   		     DROP TABLE IF EXISTS #work_Dates_new;
    SELECT 
           std.Client_Id,
           std.Eor_Employee_Id,
           std.Rule_Id,
		   (std.Work_Start_Date) AS Work_Start_Date,
		   (std.Work_End_Date) AS Work_End_Date,
		   (std.Pay_Date) AS Pay_Date
    INTO #work_Dates_new
    FROM #tempsickhourdetails std
	WHERE std.isDeleted=0 AND std.Rule_Id=@P_Rule_Id
    --WHERE DATEDIFF(DAY, std.Work_Start_Date, GETDATE()) >= csr.Wait_Period_Days

    DROP TABLE IF EXISTS #work_Days;
    SELECT 
           wd.Client_Id,
           wd.Eor_Employee_Id,
           DATEDIFF(DAY, wd.Work_Start_Date, wd.Work_End_Date) + 1 AS workdays,
           wd.Rule_Id
    INTO #work_Days
    FROM #work_Dates_new wd;

    DROP TABLE IF EXISTS #sum_Days;
    SELECT 
           wd.Client_Id,
           wd.Eor_Employee_Id,
           SUM(wd.workdays) AS sumworkdays,
           wd.Rule_Id
    INTO #sum_Days
    FROM #work_Days wd
    GROUP BY wd.Client_Id,
             wd.Eor_Employee_Id,
             wd.Rule_Id


			 
    DROP TABLE IF EXISTS #mini_workdays_qualified_list;
    SELECT 
           sd.Client_Id,
           sd.Eor_Employee_Id,
           sumworkdays,
           sd.Rule_Id
   INTO #mini_workdays_qualified_list
    FROM #sum_Days sd
        JOIN CapsPay.Client_Sick_Time_Accrual_Rule csr
             ON csr.Client_Id = sd.Client_Id
			  AND sd.Rule_Id=csr.Sick_Time_Rule_Id 
    WHERE sd.sumworkdays >= csr.Employee_Min_Work_Days

	DROP TABLE IF EXISTS #sumhours
	        SELECT 
               std.Client_Id,
               std.Eor_Employee_Id,
               SUM(ISNULL(std.totalWorkedHours,0)) AS Total_Worked_Hours,
               std.Rule_Id
			INTO #sumhours 
        FROM #tempsickhourdetails std
        WHERE std.isDeleted = 0 AND std.Rule_Id=@P_Rule_Id
        GROUP BY std.Client_Id,
                 std.Eor_Employee_Id,
                 std.Rule_Id

    DROP TABLE IF EXISTS #min_hours_qualified_list;
    SELECT DISTINCT
           sd.Client_Id,
           sd.Eor_Employee_Id,
           Total_Worked_Hours,
           sd.Rule_Id
   INTO #min_hours_qualified_list
    FROM #sumhours sd
        JOIN CapsPay.Client_Sick_Time_Accrual_Rule csr
             ON csr.Client_Id = sd.Client_Id
			  AND sd.Rule_Id=csr.Sick_Time_Rule_Id 
    WHERE sd.Total_Worked_Hours >= csr.Employee_Min_Work_Hours

	DROP TABLE IF EXISTS #wait_period_qualified_list;
    SELECT DISTINCT
           std.Client_Id,
           std.Eor_Employee_Id,
           std.Rule_Id
    INTO #wait_period_qualified_list
    FROM #work_Dates std
        JOIN CapsPay.Client_Sick_Time_Accrual_Rule sr
		ON sr.Client_Id = std.Client_Id
			  AND std.Rule_Id=sr.Sick_Time_Rule_Id 
    WHERE DATEDIFF(DAY, std.Work_Start_Date, GETDATE()) >=  sr.Wait_Period_Days

	DROP TABLE IF EXISTS #eligile_list;
    SELECT DISTINCT
           a.Client_Id,
           a.Eor_Employee_Id,
           a.Rule_Id
    INTO #eligile_list
    FROM
    (
        SELECT DISTINCT
               Client_Id,
               Eor_Employee_Id,
               Rule_Id
        FROM #wait_period_qualified_list
        UNION
        SELECT DISTINCT
               Client_Id,
               Eor_Employee_Id,
               Rule_Id
        FROM #mini_workdays_qualified_list
        UNION
        SELECT DISTINCT
               Client_Id,
               Eor_Employee_Id,
               Rule_Id
        FROM #min_hours_qualified_list
    ) AS a
    WHERE EXISTS
    (
        SELECT 1
        FROM #wait_period_qualified_list w
        WHERE w.Client_Id = a.Client_Id
              AND w.Eor_Employee_Id = a.Eor_Employee_Id
              AND w.Rule_Id = a.Rule_Id
    )
          AND EXISTS
    (
        SELECT 1
        FROM #mini_workdays_qualified_list w
        WHERE w.Client_Id = a.Client_Id
              AND w.Eor_Employee_Id = a.Eor_Employee_Id
              AND w.Rule_Id = a.Rule_Id
    )
          AND EXISTS
    (
        SELECT 1
        FROM #min_hours_qualified_list w
        WHERE w.Client_Id = a.Client_Id
              AND w.Eor_Employee_Id = a.Eor_Employee_Id
              AND w.Rule_Id = a.Rule_Id
    );
	/*

INSERT INTO CapsPay.Sick_Time_Accrual_Processed_Data
    (
        Client_Id,
        Eor_Employee_Id,
        Work_State,
        City,
        Total_Worked_Hours,
        Total_Sick_Time_Availble,
        Total_Sick_Time_Taken,
        Last_Worked_Date,
        Last_Paid_Date,
        Rehire_Date,
        Last_Run_Date,
        Num_Worked_Days,
        Is_Eligible,
        prev_year_sick_time_available,
        partial_hours,
        rule_id,
        is_deleted,
        processed_week_number,
        tmp_id,
        All_Years_Worked_Hours,
        First_Worked_Date,
        Am_Customer_Num,
        Is_Covid_Sick_Time,
        Pay_Type_Id,
        Employee_Work_Type,
        Verbiage
    )
SELECT cl.Client_Id,
       t.Eor_Employee_Id,
	   NULL AS work_state,
	   NULL AS city,
	   t.totalWorkedHours,
	   t.totalAccruedHours,
	   t.totalSickTakenHours,
	   wd.Work_End_Date,
	   NULL AS Last_Paid_Date,
	   rehi.rehireDate,
	   GETDATE(),
	   0 AS Num_Worked_Days,
	   IIF(eli.Eor_Employee_Id IS NOT NULL,1,0) AS Is_Eligible,
	   t.PYC,
	   NULL AS partial_hours,
       t.Rule_Id,
	   0 AS is_deleted,
	   0 AS processed_week_number,
	   0 AS  tmp_id,
       0 AS All_Years_Worked_Hours,
       wd.Work_Start_Date,
	   cl.Am_Customer_Num AS Am_Customer_Num,
       0 AS Is_Covid_Sick_Time,
       NULL AS Pay_Type_Id,
       NULL AS  Employee_Work_Type,
       NULL AS Verbiage
--SELECT 1,t.Client_Id
FROM #tempsickhours t
    JOIN #maxpaidyear mp
        ON mp.Client_Id = t.Client_Id
           AND mp.Eor_Employee_Id = t.Eor_Employee_Id
           AND mp.Rule_Id = t.Rule_Id
           AND mp.paidYear = t.paidYear
		   JOIN #work_Dates wd 
		   ON wd.Client_Id = t.Client_Id
		   AND wd.Eor_Employee_Id = t.Eor_Employee_Id
		   AND wd.Rule_Id = t.Rule_Id
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = t.Client_Id
           AND cl.Client_Id IN ( @P_Client_Id )
           AND cl.Is_Deleted = 0
   LEFT JOIN #eligile_list eli
	ON eli.Client_Id = t.Client_Id
	AND eli.Eor_Employee_Id = t.Eor_Employee_Id
	AND eli.Rule_Id = t.Rule_Id
    JOIN CapsPay.Eo_Eor_Employee ee
        ON ee.Eor_Employee_Id = t.Eor_Employee_Id
           AND ee.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master em
        ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
           AND em.Is_Deleted = 0
    LEFT JOIN #rehiredate2 rehi
        ON rehi.Eor_Employee_Id = ee.Eor_Employee_Id
           AND rehi.Rule_Id = t.Rule_Id
		 --WHERE 1=2

		 WHERE t.Rule_Id=@P_Rule_Id
--AND ee.Eor_Employee_Id=559934
ORDER BY t.Client_Id,
         t.Eor_Employee_Id,
         t.Rule_Id;

		 	
	 INSERT INTO CapsPay.Sick_Time_Accrual_Processed_History_Data
  (
		         Client_Id,
		         Eor_Employee_Id,
		         Work_State,
		         City,
		         Total_Worked_Hours,
		         Total_Sick_Time_Availble,
		         Total_Sick_Time_Taken,
		         Last_Worked_Date,
		         Last_Paid_Date,
		         Rehire_Date,
		         Last_Run_Date,
		         Num_Worked_Days,
		         Is_Eligible,
		         prev_year_sick_time_available,
		         partial_hours,
		         rule_id,
		         is_deleted,
		         processed_week_number,
		         All_Years_Worked_Hours,
		         First_Worked_Date,
		         Am_Customer_Num,
		         Is_Covid_Sick_Time,
		         Pay_Type_Id,
		         Employee_Work_Type,
		         Verbiage
		     )
		
         SELECT
                 Client_Id,
		         Eor_Employee_Id,
		         Work_State,
		         City,
		         Total_Worked_Hours,
		         Total_Sick_Time_Availble,
		         Total_Sick_Time_Taken,
		         Last_Worked_Date,
		         Last_Paid_Date,
		         Rehire_Date,
		         Last_Run_Date,
		         Num_Worked_Days,
		         Is_Eligible,
		         prev_year_sick_time_available,
		         partial_hours,
		         rule_id,
		         is_deleted,
		         processed_week_number,
		         All_Years_Worked_Hours,
		         First_Worked_Date,
		         Am_Customer_Num,
		         Is_Covid_Sick_Time,
		         Pay_Type_Id,
		         Employee_Work_Type,
		         Verbiage
		FROM CapsPay.Sick_Time_Accrual_Processed_Data 
		WHERE is_deleted=0 AND Last_Run_Date=CONVERT(DATE,GETDATE())
	 
	 */
	 SELECT cl.Client_Id,
       t.Eor_Employee_Id,
	   NULL AS work_state,
	   NULL AS city,
	   t.totalWorkedHours,
	   t.totalAccruedHours,
	   t.totalSickTakenHours,
	   wd.Work_End_Date,
	   NULL AS Last_Paid_Date,
	   rehi.rehireDate,
	   GETDATE(),
	   0 AS Num_Worked_Days,
	   IIF(eli.Eor_Employee_Id IS NOT NULL,1,0) AS Is_Eligible,
	   t.PYC,
	   NULL AS partial_hours,
       t.Rule_Id,
	   0 AS is_deleted,
	   0 AS processed_week_number,
	   0 AS  tmp_id,
       0 AS All_Years_Worked_Hours,
       wd.Work_Start_Date,
	   cl.Am_Customer_Num AS Am_Customer_Num,
       0 AS Is_Covid_Sick_Time,
       NULL AS Pay_Type_Id,
       NULL AS  Employee_Work_Type,
       NULL AS Verbiage
--SELECT 1,t.Client_Id
FROM #tempsickhours t
    JOIN #maxpaidyear mp
        ON mp.Client_Id = t.Client_Id
           AND mp.Eor_Employee_Id = t.Eor_Employee_Id
           AND mp.Rule_Id = t.Rule_Id
           AND mp.paidYear = t.paidYear
		   JOIN #work_Dates wd 
		   ON wd.Client_Id = t.Client_Id
		   AND wd.Eor_Employee_Id = t.Eor_Employee_Id
		   AND wd.Rule_Id = t.Rule_Id
    JOIN CapsPay.Cl_Client cl
        ON cl.Client_Id = t.Client_Id
           AND cl.Client_Id IN ( @P_Client_Id )
           AND cl.Is_Deleted = 0
   LEFT JOIN #eligile_list eli
	ON eli.Client_Id = t.Client_Id
	AND eli.Eor_Employee_Id = t.Eor_Employee_Id
	AND eli.Rule_Id = t.Rule_Id
    JOIN CapsPay.Eo_Eor_Employee ee
        ON ee.Eor_Employee_Id = t.Eor_Employee_Id
           AND ee.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master em
        ON em.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
           AND em.Is_Deleted = 0
    LEFT JOIN #rehiredate rehi
        ON rehi.Eor_Employee_Id = ee.Eor_Employee_Id
           AND rehi.Rule_Id = t.Rule_Id
		 --WHERE 1=2

		 WHERE t.Rule_Id=@P_Rule_Id
		 --AND NOT EXISTS (SELECT 1
		 --FROM CapsPay.Sick_Time_Accrual_Processed_Data spo
		 --WHERE ee.Eor_Employee_Id=spo.Eor_Employee_Id
		 --AND spo.rule_id=@P_Rule_Id AND spo.is_deleted=0)
--AND ee.Eor_Employee_Id=559934
ORDER BY t.Client_Id,
         t.Eor_Employee_Id,
         t.Rule_Id


