CREATE PROCEDURE [CapsPay].[usp_get_previous_week_max_consecutive_day]
(
    @P_Batch_Id BIGINT,
    @P_Project_Emp_Id BIGINT,
	@P_Start_Of_Week VARCHAR(20)
)
AS
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @Project_id INT;
    SELECT @Project_id = Project_Id
    FROM CapsPay.Pa_Batch
    WHERE Batch_Id = @P_Batch_Id
	AND Is_Deleted=0;
    WITH #tempTable
    AS (SELECT DISTINCT
               ROW_NUMBER() OVER (ORDER BY th.Timecard_Header_Id, tcd.Timecard_Day_Id) AS rownum,
               th.Timecard_Header_Id,
               tcd.Timecard_Day_Id,
               tcd.G_Work_Day_Num,
               LAG(tcd.G_Work_Day_Num, 1, 0) OVER (ORDER BY th.Timecard_Header_Id, tcd.Timecard_Day_Id) AS prev_day,
               tcd.G_Work_Day_Num - LAG(tcd.G_Work_Day_Num, 1, 0) OVER (ORDER BY th.Timecard_Header_Id, tcd.Timecard_Day_Id) AS diff
        FROM CapsPay.Tc_Timecard_Header th
            JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Header_Id = th.Timecard_Header_Id
                   AND tcd.Is_Deleted = 0
            JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = th.Batch_Id
                   AND pb.Is_Deleted = 0
        WHERE th.Project_Employee_Id = @P_Project_Emp_Id
              AND th.Is_Deleted = 0
              AND pb.Project_Id = @Project_id
              AND th.Start_Of_Week = DATEADD(DAY, -7, @P_Start_Of_Week))
    SELECT MAX(G_Work_Day_Num) AS max_day_num
    FROM #tempTable
    WHERE rownum > ISNULL(
                   (
                       SELECT TOP 1 rownum FROM #tempTable WHERE diff < 0
                   ),
                   0
                         );

END;
