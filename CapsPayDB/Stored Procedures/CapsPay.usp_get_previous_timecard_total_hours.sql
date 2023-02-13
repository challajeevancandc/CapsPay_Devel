CREATE PROCEDURE [CapsPay].[usp_get_previous_timecard_total_hours]
    @P_Timecard_Header_Id BIGINT ,
    @P_Project_Employee_Id BIGINT ,
    @P_Start_Of_Week DATE ,
    @P_Day_Number INT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN
        SELECT totalHours ,
               total1xHours ,
               totalWorked1xHours ,
               totalWorkedHours
        FROM   (   SELECT SUM(tcg.G_Hours) AS totalHours ,
                          SUM(   CASE WHEN tcg.G_Mult = 100 THEN tcg.G_Hours
                                      ELSE 0
                                 END
                             ) AS total1xHours ,
                          SUM(   CASE WHEN tcg.G_Mult = 100
                                           AND tcd.Work_Status IN ( 'WORK' ,
                                                                    'HOA' ,
                                                                    'PREP' ,
                                                                    'SHOOT'
                                                                  ) THEN
                                          tcg.G_Hours
                                      ELSE 0
                                 END
                             ) AS totalWorked1xHours ,
                          SUM(   CASE WHEN tcd.Work_Status IN ( 'WORK', 'HOA' ,
                                                                'PREP' ,'SHOOT'
                                                              ) THEN
                                          tcg.G_Hours
                                      ELSE 0
                                 END
                             ) AS totalWorkedHours
                   FROM   CapsPay.vw_tc_timecard_gross tcg WITH ( NOLOCK )
                          INNER JOIN CapsPay.Tc_Timecard_Day tcd WITH ( NOLOCK ) ON tcd.Timecard_Header_Id = tcg.Timecard_Header_Id
                                                                                    AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
                          INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   WHERE  tcg.Is_Deleted = 0
                          AND tcd.Is_Deleted = 0
                          AND tch.Is_Deleted = 0
                          AND tch.Project_Employee_Id = @P_Project_Employee_Id
                          AND tch.Timecard_Header_Id != COALESCE(@P_Timecard_Header_Id, 0)
                          AND ISNULL(tch.Start_Of_Week, '') = @P_Start_Of_Week
                          AND DATEDIFF(DAY, @P_Start_Of_Week, G_Date)
                          BETWEEN 0 AND @P_Day_Number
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
                   UNION ALL
                   SELECT SUM(tcg.G_Hours) AS totalHours ,
                          SUM(   CASE WHEN tcg.G_Mult = 100 THEN tcg.G_Hours
                                      ELSE 0
                                 END
                             ) AS total1xHours ,
                          SUM(   CASE WHEN tcg.G_Mult = 100
                                           AND tcd.Work_Status IN ( 'WORK' ,
                                                                    'HOA' ,
                                                                    'PREP' ,
                                                                    'SHOOT'
                                                                  ) THEN
                                          tcg.G_Hours
                                      ELSE 0
                                 END
                             ) AS totalWorked1xHours ,
                          SUM(   CASE WHEN tcd.Work_Status IN ( 'WORK', 'HOA' ,
                                                                'PREP' ,'SHOOT'
                                                              ) THEN
                                          tcg.G_Hours
                                      ELSE 0
                                 END
                             ) AS totalWorkedHours
                   FROM   CapsPay.vw_tc_timecard_gross tcg WITH ( NOLOCK )
                          INNER JOIN CapsPay.Tc_Timecard_Day tcd WITH ( NOLOCK ) ON tcd.Timecard_Header_Id = tcg.Timecard_Header_Id
                                                                                    AND tcd.Timecard_Day_Id = tcg.Timecard_Day_Id
                          INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                   WHERE  tcg.Is_Deleted = 0
                          AND tcd.Is_Deleted = 0
                          AND tch.Is_Deleted = 0
                          AND tch.Project_Employee_Id = @P_Project_Employee_Id
                          AND tch.Timecard_Header_Id != COALESCE(@P_Timecard_Header_Id, 0)
                          AND NOT EXISTS (   SELECT 1
                                             FROM   CapsPay.Tc_Timecard_Header itch
                                             WHERE  itch.Start_Of_Week = @P_Start_Of_Week
                                                    AND itch.Timecard_Header_Id != COALESCE(@P_Timecard_Header_Id, 0)
                                                    AND itch.Is_Deleted = 0
                                                    AND itch.Project_Employee_Id = @P_Project_Employee_Id
                                         )
                          AND DATEDIFF(DAY, G_Date, @P_Start_Of_Week)
                          BETWEEN 0 AND @P_Day_Number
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
               ) AS a
        WHERE  a.totalHours IS NOT NULL;
    END;