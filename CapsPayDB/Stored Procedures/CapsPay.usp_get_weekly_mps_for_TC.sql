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

    SELECT @Start_of_week = th.Start_Of_Week,
           @Batch_Id = th.Batch_Id
    FROM CapsPay.Tc_Timecard_Header th
    WHERE th.Timecard_Header_Id = @Timecard_Header_Id
    ;WITH tch
    AS (SELECT DISTINCT
               th.Timecard_Header_Id,
               ISNULL(th.Total_Weekly_Mps, 0) AS totalWeeklyMps
        FROM CapsPay.Tc_Timecard_Header th
            JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Header_Id = th.Timecard_Header_Id
                   AND tcd.Is_Deleted = 0
        WHERE th.Project_Employee_Id = @Project_Emp_Id
              AND th.Is_Deleted = 0
              AND th.Start_Of_Week <= @Start_of_week
              AND th.Batch_Id = @Batch_Id
              AND th.Timecard_Header_Id != @Timecard_Header_Id
              AND DATEADD(DAY, -14, th.Start_Of_Week) <= tcd.G_Date
              AND tcd.G_Work_Day_Num
              BETWEEN 1 AND 7)
    SELECT SUM(ISNULL(tch.totalWeeklyMps, 0)) AS totalWeeklyMps
    FROM tch;

END;