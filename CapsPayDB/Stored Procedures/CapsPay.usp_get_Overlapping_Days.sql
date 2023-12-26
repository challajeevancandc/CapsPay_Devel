SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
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
    DECLARE @Is_OT_Across_Projects BIT;
    DECLARE @V_Project_Id INT;


    SELECT @V_Project_Id = pb.Project_Id,
           @Is_OT_Across_Projects = cl.Is_OT_Across_Projects
    FROM CapsPay.Tc_Timecard_Header tch
        JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
        JOIN CapsPay.Cl_Project proj
            ON proj.Project_Id = pb.Project_Id
               AND proj.Is_Deleted = 0
        JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = proj.Client_Id
               AND cl.Is_Deleted = 0
    WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
    ORDER BY pb.Project_Id OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY;



    IF (ISNULL(@Is_OT_Across_Projects, 0) = 1)
    BEGIN


        DROP TABLE IF EXISTS #clienttch;
        SELECT tch.Timecard_Header_Id,
               tch.Batch_Id
        INTO #clienttch
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Em_Project_Employee projemp
                ON projemp.Project_Employee_Id = tch.Project_Employee_Id
                   AND projemp.Is_Deleted = 0
                   AND projemp.Employee_Id = @P_Employee_Id
        WHERE tch.Timecard_Header_Id != @P_Timecard_Header_Id
              AND tch.Is_Deleted = 0
              AND
              (
                  @P_Timecard_Header_Adjusted_From_Id IS NULL
                  OR tch.Timecard_Header_Id != @P_Timecard_Header_Adjusted_From_Id
              );
        SELECT DISTINCT
               tch.Batch_Id AS batchId,
               1 AS isAcrossProjects
        FROM #clienttch tch
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcd.Is_Deleted = 0
        WHERE DATEDIFF(DAY, '2014-01-01', tcd.G_Date) - DATEDIFF(DAY, '2014-01-01', @P_start_Of_Week)
        BETWEEN 0 AND @p_Day_Range;
    END;
    ELSE
    BEGIN
        DROP TABLE IF EXISTS #projtch;
        SELECT tch.Timecard_Header_Id,
               tch.Batch_Id
        INTO #projtch
        FROM CapsPay.Tc_Timecard_Header tch
        WHERE tch.Project_Employee_Id = @P_Project_Employee_Id
              AND tch.Timecard_Header_Id != @P_Timecard_Header_Id
              AND tch.Is_Deleted = 0
              AND
              (
                  @P_Timecard_Header_Adjusted_From_Id IS NULL
                  OR tch.Timecard_Header_Id != @P_Timecard_Header_Adjusted_From_Id
              );
        SELECT DISTINCT
               tch.Batch_Id AS batchId,
               0 AS isAcrossProjects
        FROM #projtch tch
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcd.Is_Deleted = 0
        WHERE DATEDIFF(DAY, '2014-01-01', tcd.G_Date) - DATEDIFF(DAY, '2014-01-01', @P_start_Of_Week)
        BETWEEN 0 AND @p_Day_Range;
    END;
END;
GO