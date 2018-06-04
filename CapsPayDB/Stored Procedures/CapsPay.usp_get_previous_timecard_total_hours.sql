   CREATE PROCEDURE [CapsPay].[usp_get_previous_timecard_total_hours]
   @P_Timecard_Header_Id BIGINT,
   @P_Project_Employee_Id BIGINT,
   @P_Start_Of_Week  DATE,
   @P_Day_Number  INT
   AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
   SELECT totalhours,
       total1xhours,
       totalworked1xhours,
       totalworkedhours
    FROM   (SELECT SUM(tcg.g_hours) AS totalHours,
                   SUM(CASE
                         WHEN tcg.g_mult = 100 THEN
                           tcg.g_hours
                         ELSE
                           0
                       END) AS total1xHours,
                   SUM(CASE
                         WHEN tcg.g_mult = 100
                              AND tcd.work_status IN ('WORK', 'HOA', 'PREP', 'SHOOT') THEN
                           tcg.g_hours
                         ELSE
                           0
                       END) AS totalWorked1xHours,
                   SUM(CASE
                         WHEN tcd.work_status IN ('WORK', 'HOA', 'PREP', 'SHOOT') THEN
                           tcg.g_hours
                         ELSE
                           0
                       END) AS totalWorkedHours
        FROM       CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK )
        INNER JOIN CapsPay.Tc_Timecard_Day tcd WITH ( NOLOCK ) ON tcd.timecard_header_id = tcg.timecard_header_id
                                                                  AND tcd.timecard_day_id = tcg.timecard_day_id
        INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON tch.timecard_header_id = tcd.timecard_header_id
        WHERE      tcg.is_deleted = 0
                   AND tcd.is_deleted = 0
                   AND tch.is_deleted = 0
                   AND tch.project_employee_id = @P_Project_Employee_Id
                   AND tch.timecard_header_id != COALESCE(@P_Timecard_Header_Id, 0)
                   AND ISNULL(tch.Start_Of_Week,'')=@P_Start_Of_Week
                    AND DATEDIFF(DAY, @P_Start_Of_Week, g_date) BETWEEN 0 AND @P_Day_Number                                  
                   AND tch.timecard_type_id != 5
                   AND (tcg.pay_type_code IN ('REG', 'OREG', 'DAY', 'PWEEK')
                         OR (tcd.is_wk_tot_include_travel = 1
                              OR tcg.pay_type_code IN ('TRVD', 'TRVT')))
        UNION ALL
        SELECT     SUM(tcg.g_hours) AS totalHours,
                   SUM(CASE
                         WHEN tcg.g_mult = 100 THEN
                           tcg.g_hours
                         ELSE
                           0
                       END) AS total1xHours,
                   SUM(CASE
                         WHEN tcg.g_mult = 100
                              AND tcd.work_status IN ('WORK', 'HOA', 'PREP', 'SHOOT') THEN
                           tcg.g_hours
                         ELSE
                           0
                       END) AS totalWorked1xHours,
                   SUM(CASE
                         WHEN tcd.work_status IN ('WORK', 'HOA', 'PREP', 'SHOOT') THEN
                           tcg.g_hours
                         ELSE
                           0
                       END) AS totalWorkedHours
        FROM       CapsPay.Tc_Timecard_Gross tcg WITH ( NOLOCK )
        INNER JOIN CapsPay.Tc_Timecard_Day tcd WITH ( NOLOCK ) ON tcd.timecard_header_id = tcg.timecard_header_id
                                                                  AND tcd.timecard_day_id = tcg.timecard_day_id
        INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON tch.timecard_header_id = tcd.timecard_header_id
        WHERE      tcg.is_deleted = 0
                   AND tcd.is_deleted = 0
                   AND tch.is_deleted = 0
                   AND tch.project_employee_id = @P_Project_Employee_Id
                   AND tch.timecard_header_id != COALESCE(@P_Timecard_Header_Id, 0)
                                      AND NOT EXISTS (SELECT 1
                                   FROM   CapsPay.Tc_Timecard_Header itch
                                   WHERE  itch.start_of_week = (SELECT start_of_week
                                                                FROM   CapsPay.Tc_Timecard_Header
                                                                WHERE  timecard_header_id = COALESCE(@P_Timecard_Header_Id, 0) 
                                                               )
                                          AND itch.timecard_header_id != COALESCE(@P_Timecard_Header_Id, 0)
                                          AND itch.is_deleted = 0
                                          AND itch.project_employee_id = @P_Project_Employee_Id
                                          
                                            )
                  AND DATEDIFF(DAY, g_date,@P_Start_Of_Week) BETWEEN 0 AND @P_Day_Number
                   AND tch.timecard_type_id != 5
                   AND (tcg.pay_type_code IN ('REG', 'OREG', 'DAY', 'PWEEK')
                         OR (tcd.is_wk_tot_include_travel = 1
                              OR tcg.pay_type_code IN ('TRVD', 'TRVT')))) AS a
     WHERE  a.totalhours IS NOT NULL;
	 END