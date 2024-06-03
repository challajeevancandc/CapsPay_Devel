CREATE PROCEDURE [CapsPay].[usp_get_previous_timecard_total_hours]
    @P_Timecard_Header_Id BIGINT ,
    @P_Project_Employee_Id BIGINT,
    @P_Start_Of_Week DATE ,
    @P_Day_Number INT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN
       
DROP TABLE IF EXISTS #dates;
SELECT DISTINCT
       tcg.Project_Employee_Id,
       tcd.G_Date,
       tcd.G_Work_Day_Num,
       DATEADD(DAY, -7, @P_Start_Of_Week) AS startDate,
       DATEADD(DAY, 7 , @P_Start_Of_Week) AS endDate
INTO #dates
FROM CapsPay.Tc_Timecard_Gross tcg
    JOIN CapsPay.Tc_Timecard_Day tcd
        ON tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
           AND tcd.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
           AND tch.Is_Deleted = 0
WHERE tcg.Project_Employee_Id = @P_Project_Employee_Id
      AND tcg.Is_Deleted = 0
      AND (@P_Timecard_Header_Id IS NULL OR tcg.Timecard_Header_Id = @P_Timecard_Header_Id)
--SELECT * FROM #dates

DROP TABLE IF EXISTS #result
SELECT DISTINCT
       --tch.Batch_Id,
       tcg.Timecard_Header_Id,
	   tcd.G_Date,
	   (tcg.G_Hours) AS totalHours,
	   (   CASE WHEN tcg.G_Mult = 100 THEN tcg.G_Hours
                                      ELSE 0
                                 END
                             ) AS total1xHours,
	(   CASE WHEN tcg.G_Mult = 100
                                           AND tcd.Work_Status IN ( 'WORK' ,
                                                                    'HOA' ,
                                                                    'PREP' ,
                                                                    'SHOOT'
                                                                  ) THEN
                                          tcg.G_Hours
                                      ELSE 0
                                 END
                             ) AS totalWorked1xHours ,
                          (   CASE WHEN tcd.Work_Status IN ( 'WORK', 'HOA' ,
                                                                'PREP' ,'SHOOT'
                                                              ) THEN
                                          tcg.G_Hours
                                      ELSE 0
                                 END
                             ) AS totalWorkedHours
	   INTO #result
FROM #dates d
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Project_Employee_Id = d.Project_Employee_Id
           AND tcg.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Day tcd
        ON tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
           AND tcd.Is_Deleted = 0
           AND tcd.G_Date
           BETWEEN d.startDate AND d.endDate
     --      AND d.G_Date >= tcd.G_Work_Day_Num
		   --AND tcd.G_Date<=d.G_Date
		   AND tcg.Work_Day_Num<=@P_Day_Number
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
           AND tch.Is_Deleted = 0
WHERE tcg.Project_Employee_Id = @P_Project_Employee_Id
      AND tcg.Is_Deleted = 0
      AND (@P_Timecard_Header_Id IS NULL OR tcg.Timecard_Header_Id != @P_Timecard_Header_Id)
              AND tch.Timecard_Type_Id != 5
                          AND (   tcg.Pay_Type_Code IN ( 'REG', 'OREG', 'DAY' ,
                                                         'PWEEK'
                                                       )
                                  OR (   tcd.Is_Wk_Tot_Include_Travel = 1
                                         OR tcg.Pay_Type_Code IN ( 'TRVD' ,
                                                                   'TRVT'
                                                                 )
                                     )
                              )


SELECT SUM(totalHours) AS totalHours,
      sum(total1xHours) AS total1xHours,
      sum(totalWorked1xHours) AS totalWorked1xHours,
      sum(totalWorkedHours) AS totalWorkedHours FROM #result	   
        WHERE  totalHours IS NOT NULL;
    END;