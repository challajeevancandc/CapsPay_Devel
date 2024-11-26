CREATE PROCEDURE CapsPay.usp_get_welfare_days_by_timecard_header_id
    @P_Timecard_Header_Id BIGINT ,
    @P_Fr_Fringe_Line_Id  INT    
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @i INT = 1;
    DECLARE @counter INT = 0;
    DECLARE @weekNumber INT = 1;

    DROP TABLE IF EXISTS #workWeekDetails2;

    ;WITH workWeekDetails
    AS (   SELECT
                   ROW_NUMBER() OVER (ORDER BY
                                          tcg.Work_Start_Date
                                     )                                                                                   AS rownum,
                   tcg.Work_Start_Date                                                                                   AS workStartDate,
                   tcg.Work_End_Date                                                                                     AS workEndDate,
                   tcg.G_Hours                                                                                           AS units,
                   DATENAME(WEEKDAY, tcg.Work_Start_Date)                                                                AS dayName,
                   DATEPART(WEEKDAY, tcg.Work_Start_Date)                                                                AS weekDayNum,
                   --ROW_NUMBER() OVER (ORDER BY
                   --                       tcg.Work_Start_Date
                   --                  )                                                                                   AS workStartDate,
                   DATENAME(WEEKDAY, cl.Pay_Period_Start_Date)                                                           AS dayNamePerClientPayPeriod,
                   IIF(((7 - DATEPART(WEEKDAY, cl.Pay_Period_Start_Date) + DATEPART(WEEKDAY, tcg.Work_Start_Date)) + 1) > 7,
                       ((7 - DATEPART(WEEKDAY, cl.Pay_Period_Start_Date) + DATEPART(WEEKDAY, tcg.Work_Start_Date)) + 1) - 7,
                       ((7 - DATEPART(WEEKDAY, cl.Pay_Period_Start_Date) + DATEPART(WEEKDAY, tcg.Work_Start_Date)) + 1)) weekDayNumPerClientPayPeriod
           FROM
                   CapsPay.Tc_Timecard_Header tch
               JOIN
                   CapsPay.Tc_Timecard_Day    tcd
                       ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                          AND tcd.Is_Deleted = 0
               JOIN
                   CapsPay.Tc_Timecard_Gross  tcg
                       ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                          AND tcg.Timecard_Header_Id = tcd.Timecard_Header_Id
               JOIN
                   CapsPay.Pa_Batch           pb
                       ON pb.Batch_Id = tch.Batch_Id
                          AND pb.Is_Deleted = 0
               JOIN
                   CapsPay.Cl_Project         cp
                       ON cp.Project_Id = pb.Project_Id
                          AND cp.Is_Deleted = 0
               JOIN
                   CapsPay.Cl_Client          cl
                       ON cl.Client_Id = cp.Client_Id
                          AND cl.Is_Deleted = 0
                          AND tcg.Is_Deleted = 0
           WHERE
                   tch.Is_Deleted = 0
                   AND tch.Timecard_Header_Id = @P_Timecard_Header_Id
                   AND tcg.Is_Pensionable = 1
                   AND cl.Has_Pay_Period = 1
                   AND ISNULL(cl.Pay_Period_SOW, '') != ''
                   AND ISNULL(cl.Pay_Period_Start_Date, '') != '')
    SELECT
         w.*,
         IIF(w.weekDayNumPerClientPayPeriod < LAG(w.weekDayNumPerClientPayPeriod) OVER (ORDER BY w.workStartDate), 1, 0) AS addWeek,
         0                                                                                                               AS weekNumber
    INTO #workWeekDetails2
    FROM
         workWeekDetails w;

    SELECT
        @counter = COUNT(*)
    FROM
        #workWeekDetails2;



    WHILE (@i <= @counter)
        BEGIN


            SELECT
                @weekNumber = @weekNumber + w.addWeek
            FROM
                #workWeekDetails2 w
            WHERE
                w.rownum = @i;

            UPDATE
                w
            SET
                w.weekNumber = @weekNumber
            FROM
                #workWeekDetails2 w
            WHERE
                rownum = @i;

            SET @i = @i + 1;
        END;
    DROP TABLE IF EXISTS #weeklyHours;
    SELECT
         workStartDate,
         workEndDate,
         SUM(units)   AS hoursWorked,
         weekNumber
    INTO #weeklyHours
    FROM
         #workWeekDetails2
    GROUP BY
         workStartDate,
         workEndDate,
         weekNumber;

    DROP TABLE IF EXISTS #weeklyHoursWithShift;
    SELECT  DISTINCT
            flh.*,
            frld.Partial_Shift_Hours_From,
            frld.Partial_Shift_Hours_Upto,
            frld.Full_Shift_Hours_From,
            frld.Full_Shift_Hours_Upto,
            frld.Fr_Fringe_Line_Detail_Id,
            IIF(flh.hoursWorked BETWEEN frld.Partial_Shift_Hours_From AND frld.Partial_Shift_Hours_Upto, 1, 0) AS isPartialShift,
            IIF(flh.hoursWorked BETWEEN frld.Full_Shift_Hours_From AND frld.Full_Shift_Hours_Upto, 1, 0)       AS isFullShift
    INTO    #weeklyHoursWithShift
    FROM
            CapsPay.Fr_Fringe_Line_Detail frld
        JOIN
            #weeklyHours                  flh
                ON flh.workStartDate >= frld.Effective_Date
    WHERE
            frld.Fr_Fringe_Line_Id = @P_Fr_Fringe_Line_Id
            AND frld.Is_Shift = 1
            AND frld.Is_Deleted = 0
            AND
                (
                    ISNULL(frld.Expiry_Date, '') = ''
                    OR ISNULL(frld.Expiry_Date, '') > GETDATE()
                )
            AND EXISTS
        (
            SELECT
                1
            FROM
                CapsPay.Fr_Fringe_Line_Detail_Welfare_Days frlwd
            WHERE
                frlwd.Fr_Fringe_Line_Detail_Id = frld.Fr_Fringe_Line_Detail_Id
                AND frlwd.Is_Deleted = 0
        )
    ORDER BY
            frld.Fr_Fringe_Line_Detail_Id;

    --SELECT * FROM #weeklyHoursWithShift
    ;
    WITH shiftsCount
    AS (   SELECT
               Fr_Fringe_Line_Detail_Id,
               MAX(workStartDate)      AS workStartDate,
               weekNumber,
               SUM(   CASE
                          WHEN isPartialShift = 1
                              THEN
                              1
                          ELSE
                              0
                      END
                  )                    AS partialShiftsCount,
               SUM(   CASE
                          WHEN isFullShift = 1
                              THEN
                              1
                          ELSE
                              0
                      END
                  )                    AS fullShiftsCount
           FROM
               #weeklyHoursWithShift
           GROUP BY
               weekNumber,
               Fr_Fringe_Line_Detail_Id)
    SELECT
        sh.*,
        ISNULL(
            (
                SELECT
                    frlwd.Welfare_Days
                FROM
                    CapsPay.Fr_Fringe_Line_Detail_Welfare_Days frlwd
                WHERE
                    frlwd.Fr_Fringe_Line_Detail_Id = sh.Fr_Fringe_Line_Detail_Id
                    AND frlwd.Is_Deleted = 0
                    AND sh.partialShiftsCount = frlwd.Partial_Shifts_In_Week
            ), 0
              )          AS welfareDays,
        'Partial-Shifts' AS category
    FROM
        shiftsCount sh
    UNION ALL
    SELECT
        Fr_Fringe_Line_Detail_Id,
        workStartDate,
        weekNumber,
        0,
        0,
        1,
        'Full-Shifts' AS category
    FROM
        #weeklyHoursWithShift
    WHERE
        isFullShift = 1
	ORDER BY sh.Fr_Fringe_Line_Detail_Id,sh.workStartDate
END;
GO