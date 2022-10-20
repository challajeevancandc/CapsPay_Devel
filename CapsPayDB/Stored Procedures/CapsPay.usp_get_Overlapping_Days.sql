SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_get_Overlapping_Days]
(
    @P_Timecard_Header_Id BIGINT,
    @P_Timecard_Header_Adjusted_From_Id BIGINT,
	@P_Project_Employee_Id INT,
	@P_Employee_Id INT,
	@P_start_Of_Week DATE,
	@p_Day_Range INT
)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN

DECLARE @V_Project_Id INT = (Select TOP 1 pb.Project_Id
FROM CapsPay.Tc_Timecard_Header tch
JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id AND pb.Is_Deleted=0
WHERE tch.Timecard_Header_Id=@P_Timecard_Header_Id)
  SELECT
            DISTINCT tch.Batch_Id AS batchId, IIF(pb.Project_Id!=@V_Project_Id,1,0) AS isAcrossProjects
        FROM CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
        INNER JOIN CapsPay.Em_Project_Employee epe WITH (NOLOCK) ON epe.Project_Employee_Id = tch.Project_Employee_Id
        INNER JOIN CapsPay.Em_Employee clemp WITH (NOLOCK)  ON clemp.Employee_Id = epe.Employee_Id AND clemp.Is_Deleted=0
        INNER JOIN CapsPay.Pa_Batch pb WITH (NOLOCK) ON pb.Batch_Id = tch.Batch_Id
        INNER JOIN CapsPay.Cl_Project proj WITH (NOLOCK) ON proj.Project_Id = pb.Project_Id AND proj.Is_Deleted=0
        AND proj.Project_Id=epe.Project_Id
        INNER JOIN CapsPay.Cl_Client cl WITH (NOLOCK) ON cl.Client_Id = proj.Client_Id AND cl.Is_Deleted=0
        AND clemp.Client_Id=cl.Client_Id
        INNER JOIN CapsPay.Tc_Timecard_Day tcd WITH (NOLOCK) ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
        WHERE tch.Is_Deleted = 0
        AND epe.Is_Deleted = 0
        AND pb.Is_Deleted = 0
        AND tcd.Is_Deleted = 0
        AND tch.Timecard_Header_Id != @P_Timecard_Header_Id
        AND (@P_Timecard_Header_Adjusted_From_Id IS NULL OR tch.Timecard_Header_Id != @P_Timecard_Header_Adjusted_From_Id)
        AND ((tch.Project_Employee_Id = @P_Project_Employee_Id AND cl.Is_Ot_Across_Projects=0) 
		OR (clemp.Employee_Id = @P_Employee_Id AND cl.Is_Ot_Across_Projects=1))
        AND DATEDIFF(DAY, '2014-01-01', tcd.G_Date) - DATEDIFF(DAY, '2014-01-01', @P_start_Of_Week) BETWEEN 0 AND @p_Day_Range
END;
GO