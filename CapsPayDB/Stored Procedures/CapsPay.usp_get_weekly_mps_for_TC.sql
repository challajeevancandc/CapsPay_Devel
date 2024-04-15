SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_weekly_mps_for_TC]
(
    @Timecard_Header_Id BIGINT,
    @Project_Emp_Id INT
)
AS 
SET NOCOUNT ON
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
BEGIN
    DECLARE @Start_of_week VARCHAR(15);
    DECLARE @Batch_Id BIGINT;
	DECLARE @Project_Id BIGINT;

    SELECT @Start_of_week = th.Start_Of_Week,
           @Batch_Id = th.Batch_Id,
		   @Project_Id = pb.Project_Id
    FROM CapsPay.Tc_Timecard_Header th
	JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = th.Batch_Id AND pb.Is_Deleted =0
    WHERE th.Project_Employee_Id = @Project_Emp_Id AND th.Is_Deleted =0
          AND
          (
              @Timecard_Header_Id IS NULL
              OR th.Timecard_Header_Id = @Timecard_Header_Id
          );
    ;WITH tch
    AS (
		SELECT DISTINCT
               th.Timecard_Header_Id,
               ISNULL(th.Total_Weekly_Mps, 0) AS totalWeeklyMps,
			   th.Start_Of_Week
        FROM CapsPay.Tc_Timecard_Header th
            JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Header_Id = th.Timecard_Header_Id AND tcd.Is_Deleted = 0
			JOIN CapsPay.Pa_Batch pb 
				ON pb.Batch_Id = th.Batch_Id AND pb.Is_Deleted = 0
        WHERE th.Project_Employee_Id = @Project_Emp_Id
              AND th.Is_Deleted = 0
              AND th.Start_Of_Week <= @Start_of_week
			  AND pb.Project_Id=@Project_Id
               AND  
               (
                  @Timecard_Header_Id IS NULL
                  OR th.Timecard_Header_Id != @Timecard_Header_Id
              )
              AND DATEADD(DAY, -14, th.Start_Of_Week) <= tcd.G_Date
              AND tcd.G_Work_Day_Num BETWEEN 1 AND 7
			  ORDER BY th.Start_Of_Week DESC
			  offset 0 rows fetch next 1 rows ONLY)

			  SELECT 
                     SUM(ISNULL(tch.totalWeeklyMps, 0)) AS totalWeeklyMps
                      FROM tch

END;

