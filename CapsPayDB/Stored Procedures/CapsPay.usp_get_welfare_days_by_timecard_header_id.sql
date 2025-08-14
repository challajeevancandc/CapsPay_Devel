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

    DROP TABLE IF EXISTS #weeklyHours;

    ;WITH workWeekDetails
    AS (   SELECT
                   ROW_NUMBER() OVER (ORDER BY
                                          tcg.Work_Start_Date
                                     )                    AS rownum,
                   tcg.Work_Start_Date                    AS workStartDate,
                   tcg.Work_End_Date                      AS workEndDate,
                   tcg.G_Hours                            AS units,
                   DATENAME(WEEKDAY, tcg.Work_Start_Date) AS dayName,
                  CONCAT(
                                 YEAR(tcg.Work_Start_Date),
                                 FORMAT(
                                           DATEPART(
                                                       WEEK,
                                                       (DATEADD(
                                                                   DAY,
                                                                   - ((DATEPART(WEEKDAY, tcg.Work_Start_Date)
                                                                       - DATEPART(WEEKDAY, cl.Pay_Period_Start_Date) + 7
                                                                      )
                                                                      % 7
                                                                     ), tcg.Work_Start_Date
                                                               )
                                                       )
                                                   ), '00'
                                       )
                             )                                AS weekNumber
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
				   AND tch.Timecard_Type_Id = 5
                   AND tcg.Is_Pensionable = 1
                   AND cl.Has_Pay_Period = 1
                   AND ISNULL(cl.Pay_Period_SOW, '') != ''
                   AND ISNULL(cl.Pay_Period_Start_Date, '') != '')
    SELECT
         workStartDate,
         workEndDate,
         SUM(units) AS hoursWorked,
         weekNumber AS weekNumber
    INTO #weeklyHours
    FROM
         workWeekDetails
    GROUP BY
         workStartDate,
         workEndDate,
         weekNumber;

    DROP TABLE IF EXISTS #weeklyHoursWithShift;

    SELECT  DISTINCT
            flh.workStartDate,
            flh.workEndDate,
            flh.hoursWorked,
            flh.weekNumber,
            frld.Partial_Shift_Hours_From,
            frld.Partial_Shift_Hours_Upto,
            frld.Full_Shift_Hours_From,
            frld.Full_Shift_Hours_Upto,
            frld.Fr_Fringe_Line_Detail_Id,
            IIF(flh.hoursWorked >= frld.Partial_Shift_Hours_From AND flh.hoursWorked < frld.Partial_Shift_Hours_Upto, 1, 0) AS isPartialShift,
            IIF(flh.hoursWorked >= frld.Full_Shift_Hours_From AND flh.hoursWorked < frld.Full_Shift_Hours_Upto, 1, 0)       AS isFullShift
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
                    OR ISNULL(frld.Expiry_Date, '') >= flh.workStartDate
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
    ;


    WITH partialShiftsCount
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
                  )                    AS partialShiftsCount
           FROM
               #weeklyHoursWithShift
           WHERE
               isPartialShift = 1
           GROUP BY
               weekNumber,
               Fr_Fringe_Line_Detail_Id)
    SELECT
        a.Fr_Fringe_Line_Detail_Id AS frFringeLineDetailId,
        a.workStartDate,
        a.weekNumber               AS payPeriodWeekNumber,
        SUM(a.welfareDays)         AS welfareDays
    FROM
        (
            SELECT
                sh.Fr_Fringe_Line_Detail_Id,
                sh.workStartDate,
                sh.weekNumber,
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
                      ) AS welfareDays
            FROM
                partialShiftsCount sh
            UNION ALL
	    SELECT
		sh.Fr_Fringe_Line_Detail_Id,
		sh.workStartDate,
		sh.weekNumber,
		ISNULL(
			(
				SELECT
					Welfare_Days
				FROM
					(
						SELECT
							MAX(frlwd.Partial_Shifts_In_Week) AS Partial_Shifts_In_Week,
							MAX(Welfare_Days)                 AS Welfare_Days
						FROM
							CapsPay.Fr_Fringe_Line_Detail_Welfare_Days frlwd
						WHERE
							frlwd.Fr_Fringe_Line_Detail_Id = sh.Fr_Fringe_Line_Detail_Id
							AND frlwd.Is_Deleted = 0
					) frlwd1
				WHERE
					sh.partialShiftsCount > frlwd1.Partial_Shifts_In_Week
			), 0
				) AS welfareDays
	FROM
		(
			SELECT
				MAX(partialShiftsCount) AS partialShiftsCount,
				Fr_Fringe_Line_Detail_Id,
				workStartDate,
				weekNumber
			FROM
				partialShiftsCount
			GROUP BY
				Fr_Fringe_Line_Detail_Id,
				workStartDate,
				weekNumber
		) sh
		UNION all
            SELECT
                Fr_Fringe_Line_Detail_Id,
                workStartDate,
                weekNumber,
                1
            FROM
                #weeklyHoursWithShift
            WHERE
                isFullShift = 1
        ) AS a
    GROUP BY
        a.Fr_Fringe_Line_Detail_Id,
        a.workStartDate,
        a.weekNumber
    ORDER BY
        frFringeLineDetailId,
        a.workStartDate;
END;
GO