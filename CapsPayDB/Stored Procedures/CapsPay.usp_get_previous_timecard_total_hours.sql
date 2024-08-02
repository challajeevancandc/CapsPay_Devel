CREATE PROCEDURE [CapsPay].[usp_get_previous_timecard_total_hours]
    @P_Timecard_Header_Id BIGINT,
    @P_Project_Employee_Id BIGINT,
    @P_Start_Of_Week DATE,
    @P_Day_Number INT
AS
BEGIN
    --DECLARE @previoustimecard BIGINT;
    --DECLARE @P_Timecard_Header_Id BIGINT = null;
    --DECLARE @P_Project_Employee_Id BIGINT=4302900;
    DECLARE @batchid BIGINT; --= 1676414;
    --DECLARE @batchid2 BIGINT;

    --DECLARE @P_Start_Of_Week DATE = '2024-08-02';

    DROP TABLE IF EXISTS #tmp_gap_dates;
    DROP TABLE IF EXISTS #tmp_previous_timecards;

    CREATE TABLE #tmp_previous_timecards
    (
        Timecard_Header_Id BIGINT
    );

    IF ISNULL(@P_Timecard_Header_Id, 0) = 0
    BEGIN
        INSERT INTO #tmp_previous_timecards
        (
            Timecard_Header_Id
        )
        SELECT DISTINCT
               tch.Timecard_Header_Id
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Day_Id = tcd.Timecard_Day_Id
                   AND tcd.Is_Deleted = 0
        WHERE Project_Employee_Id = @P_Project_Employee_Id
              AND Start_Of_Week = @P_Start_Of_Week
              AND tch.Is_Deleted = 0
              AND tcd.G_Date
              BETWEEN tch.Start_Of_Week AND DATEADD(DAY, 7, tch.Start_Of_Week)
              AND tch.Batch_Id = @batchid;
    END;
    ELSE
    BEGIN
        INSERT INTO #tmp_previous_timecards
        (
            Timecard_Header_Id
        )
        SELECT DISTINCT
               Timecard_Header_Id
        FROM CapsPay.Tc_Timecard_Header
        WHERE Is_Deleted = 0
              AND Batch_Id = @batchid
              AND Is_Deleted = 0
              AND Start_Of_Week = @P_Start_Of_Week
              AND Timecard_Header_Id != @P_Timecard_Header_Id;
    END;


    WITH DateDifferences
    AS (SELECT G_Date,
               tcd.Timecard_Header_Id,
               LEAD(G_Date) OVER (PARTITION BY tcd.Timecard_Header_Id ORDER BY G_Date) AS NextDate,
               DATEDIFF(DAY, G_Date, LEAD(G_Date) OVER (PARTITION BY tcd.Timecard_Header_Id ORDER BY G_Date)) AS DayDifference
        FROM CapsPay.Tc_Timecard_Day tcd
            JOIN #tmp_previous_timecards tmp_pt
                ON tmp_pt.Timecard_Header_Id = tcd.Timecard_Header_Id
        WHERE tcd.Is_Deleted = 0),
         GapStart
    AS (SELECT G_Date,
               Timecard_Header_Id
        FROM DateDifferences
        WHERE DayDifference > 2),
         DatesAfterGap
    AS (SELECT tcd.G_Date
        FROM CapsPay.Tc_Timecard_Day tcd
            JOIN #tmp_previous_timecards tmp_pt
                ON tmp_pt.Timecard_Header_Id = tcd.Timecard_Header_Id
        WHERE tcd.Is_Deleted = 0
              AND tcd.G_Date >
              (
                  SELECT MIN(G_Date)
                  FROM GapStart
                  WHERE GapStart.Timecard_Header_Id = tcd.Timecard_Header_Id
              ))
    SELECT *
    INTO #tmp_gap_dates
    FROM DatesAfterGap;

    IF EXISTS (SELECT 1 FROM #tmp_gap_dates)
    BEGIN
        SELECT MAX(tch.Timecard_Header_Id),
               SUM(tcg.G_Hours) AS totalHours,
               SUM(   CASE
                          WHEN tcg.G_Mult = 100 THEN
                              tcg.G_Hours
                          ELSE
                              0
                      END
                  ) AS total1xHours,
               SUM(   CASE
                          WHEN tcg.G_Mult = 100
                               AND tcd.Work_Status IN ( 'WORK', 'HOA', 'PREP', 'SHOOT' ) THEN
                              tcg.G_Hours
                          ELSE
                              0
                      END
                  ) AS totalWorked1xHours,
               SUM(   CASE
                          WHEN tcd.Work_Status IN ( 'WORK', 'HOA', 'PREP', 'SHOOT' ) THEN
                              tcg.G_Hours
                          ELSE
                              0
                      END
                  ) AS totalWorkedHours
        FROM CapsPay.Tc_Timecard_Gross tcg
            JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
                   AND tcd.Is_Deleted = 0
            JOIN #tmp_gap_dates gap
                ON gap.G_Date = tcd.G_Date
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            JOIN #tmp_previous_timecards tmp_pt
                ON tch.Timecard_Header_Id = tmp_pt.Timecard_Header_Id
        WHERE tcg.Project_Employee_Id = @P_Project_Employee_Id
              AND tcg.Is_Deleted = 0
              AND tcg.G_Mult = 100
              AND tcd.Work_Status IN ( 'WORK', 'HOA', 'PREP', 'SHOOT' )
              AND tch.Timecard_Type_Id != 5
              AND
              (
                  tcg.Pay_Type_Code IN ( 'REG', 'OREG', 'DAY', 'PWEEK' )
                  OR
                  (
                      tcd.Is_Wk_Tot_Include_Travel = 1
                      OR tcg.Pay_Type_Code IN ( 'TRVD', 'TRVT' )
                  )
              );
    END;
    ELSE
    BEGIN

        SELECT MAX(tch.Timecard_Header_Id),
               SUM(tcg.G_Hours) AS totalHours,
               SUM(   CASE
                          WHEN tcg.G_Mult = 100 THEN
                              tcg.G_Hours
                          ELSE
                              0
                      END
                  ) AS total1xHours,
               SUM(   CASE
                          WHEN tcg.G_Mult = 100
                               AND tcd.Work_Status IN ( 'WORK', 'HOA', 'PREP', 'SHOOT' ) THEN
                              tcg.G_Hours
                          ELSE
                              0
                      END
                  ) AS totalWorked1xHours,
               SUM(   CASE
                          WHEN tcd.Work_Status IN ( 'WORK', 'HOA', 'PREP', 'SHOOT' ) THEN
                              tcg.G_Hours
                          ELSE
                              0
                      END
                  ) AS totalWorkedHours
        FROM CapsPay.Tc_Timecard_Gross tcg
            JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
                   AND tcd.Is_Deleted = 0
            JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   AND tch.Is_Deleted = 0
            JOIN #tmp_previous_timecards pr
                ON tch.Timecard_Header_Id = pr.Timecard_Header_Id
        WHERE tcg.Project_Employee_Id IS NOT NULL
              AND tcg.Is_Deleted = 0
              AND tch.Timecard_Type_Id != 5
              AND
              (
                  tcg.Pay_Type_Code IN ( 'REG', 'OREG', 'DAY', 'PWEEK' )
                  OR
                  (
                      tcd.Is_Wk_Tot_Include_Travel = 1
                      OR tcg.Pay_Type_Code IN ( 'TRVD', 'TRVT' )
                  )
              );

    END;
END;