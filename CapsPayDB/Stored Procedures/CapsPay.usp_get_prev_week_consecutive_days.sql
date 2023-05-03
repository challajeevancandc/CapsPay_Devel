CREATE PROCEDURE [CapsPay].[usp_get_prev_week_consecutive_days]
(
    @Timecard_Header_Id BIGINT,
    @Project_Emp_Id INT,
    @count INT
)
AS
BEGIN
    DECLARE @Start_of_week VARCHAR(15);
    DECLARE @Batch_Id BIGINT;
    DECLARE @Project_Id BIGINT;

    SELECT @Start_of_week = DATEADD(DAY, -7, th.Start_Of_Week),
           @Batch_Id = th.Batch_Id,
           @Project_Id = pb.Project_Id
    FROM CapsPay.Tc_Timecard_Header th
        JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = th.Batch_Id
    WHERE th.Timecard_Header_Id = @Timecard_Header_Id;
    WITH prev_week
    AS (SELECT DISTINCT
               th.Start_Of_Week,
               th.Timecard_Header_Id,
               tcd.Timecard_Day_Id,
               tcd.G_Day_Of_Week,
               tcd.G_Work_Day_Num AS day_num,
               tcd.G_Date
        FROM CapsPay.Tc_Timecard_Header th
            JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Header_Id = th.Timecard_Header_Id
                   AND tcd.Is_Deleted = 0
            JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = th.Batch_Id
                   AND pb.Is_Deleted = 0
        WHERE th.Project_Employee_Id = @Project_Emp_Id
              AND th.Is_Deleted = 0
              AND th.Start_Of_Week = @Start_of_week --AND th.Start_Of_Week <= DATEADD(DAY, 7, @Start_of_week)			  
              AND pb.Project_Id = @Project_Id
              AND th.Timecard_Header_Id != @Timecard_Header_Id
              AND tcd.G_Work_Day_Num
              BETWEEN 1 AND @count+1)
    SELECT CASE
               WHEN COUNT(*) < @count THEN
                   -1
               ELSE
                   SUM(pw.day_num)
           END AS res
    FROM prev_week pw;
END;