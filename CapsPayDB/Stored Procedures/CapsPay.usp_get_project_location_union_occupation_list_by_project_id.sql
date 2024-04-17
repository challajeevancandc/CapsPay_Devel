SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_project_location_union_occupation_list_by_project_id]
(@P_Project_Id INT)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DROP TABLE IF EXISTS #tmp_results;
    CREATE TABLE #tmp_results
    (
        projectId INT,
        projectlocationName VARCHAR(45),
        [union] VARCHAR(255),
        occupation VARCHAR(255),
        hireLocationName VARCHAR(50),
        rateUnits VARCHAR(3),
    );

    INSERT INTO #tmp_results
    (
        projectId,
        projectlocationName,
        [union],
        occupation,
        hireLocationName,
        rateUnits
    )
    SELECT DISTINCT
           proj.Project_Id AS projectId,
           loc.Loc_Name AS projectlocationName,
           un.Description AS [union],
           sch_occ.Description AS occupation,
           hire_loc.Hire_Location_Name AS hireLocationName,
           sr.Rate_Units AS rateUnits
    FROM CapsPay.Cl_Project proj
        INNER JOIN CapsPay.Cl_Project_Location proj_loc
            ON proj_loc.Project_Id = proj.Project_Id
               AND proj_loc.Is_Deleted = 0
        INNER JOIN CapsPay.Su_Location loc
            ON loc.Location_Id = proj_loc.Location_Id
               AND loc.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project_Contract proj_con
            ON proj_con.Project_Id = proj.Project_Id
               AND proj_con.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Contract cont
            ON cont.Contract_Id = proj_con.Contract_Id
               AND cont.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Union_Contract un_cont
            ON proj_con.Contract_Id = un_cont.Contract_Id
               AND un_cont.Is_Deleted = 0
        INNER JOIN CapsPay.Ax_Union_Local un
            ON un.Union_Local_Id = un_cont.Union_Local_Id
               AND un.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Schedule sched
            ON sched.Union_Contract_Id = un_cont.Union_Contract_Id
               AND sched.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Schedule_Occupation sch_occ
            ON sch_occ.Schedule_Id = sched.Schedule_Id
               AND sch_occ.Is_Deleted = 0
               AND sch_occ.Is_Active = 1
        INNER JOIN CapsPay.Hg_Scale_Rate sr
            ON sr.Schedule_Occupation_Id = sch_occ.Schedule_Occupation_Id
               AND sr.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Contract_Hire_Location con_hire
            ON con_hire.Contract_Id = cont.Contract_Id
               AND con_hire.Is_Deleted = 0
        INNER JOIN CapsPay.Su_Hire_Location hire_loc
            ON hire_loc.Hire_Location_Id = con_hire.Hire_Location_Id
               AND hire_loc.Is_Deleted = 0
    WHERE proj.Project_Id = @P_Project_Id
          AND proj.Is_Deleted = 0
    UNION ALL
    SELECT DISTINCT
           proj.Project_Id AS projectId,
           loc.Loc_Name AS projectlocationName,
           un.Description AS [union],
           sch_occ.Description AS occupation,
           hire_loc.Hire_Location_Name AS hireLocationName,
           sr.Rate_Units AS rateUnits
    FROM CapsPay.Cl_Client cl
        JOIN CapsPay.Cl_Project proj
            ON proj.Client_Id = cl.Client_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project_Location proj_loc
            ON proj_loc.Project_Id = proj.Project_Id
               AND proj_loc.Is_Deleted = 0
        INNER JOIN CapsPay.Su_Location loc
            ON loc.Location_Id = proj_loc.Location_Id
               AND loc.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client_Contract cl_con
            ON cl_con.Client_Id = cl.Client_Id
               AND cl_con.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Contract cont
            ON cont.Contract_Id = cl_con.Contract_Id
               AND cont.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Union_Contract un_cont
            ON cl_con.Contract_Id = un_cont.Contract_Id
               AND un_cont.Is_Deleted = 0
        INNER JOIN CapsPay.Ax_Union_Local un
            ON un.Union_Local_Id = un_cont.Union_Local_Id
               AND un.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Schedule sched
            ON sched.Union_Contract_Id = un_cont.Union_Contract_Id
               AND sched.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Schedule_Occupation sch_occ
            ON sch_occ.Schedule_Id = sched.Schedule_Id
               AND sch_occ.Is_Deleted = 0
               AND sch_occ.Is_Active = 1
        INNER JOIN CapsPay.Hg_Scale_Rate sr
            ON sr.Schedule_Occupation_Id = sch_occ.Schedule_Occupation_Id
               AND sr.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Contract_Hire_Location con_hire
            ON con_hire.Contract_Id = cont.Contract_Id
               AND con_hire.Is_Deleted = 0
        INNER JOIN CapsPay.Su_Hire_Location hire_loc
            ON hire_loc.Hire_Location_Id = con_hire.Hire_Location_Id
               AND hire_loc.Is_Deleted = 0
    WHERE proj.Project_Id = @P_Project_Id
          AND cl.Is_Deleted = 0;

    -- Return results
    SELECT DISTINCT
           projectId,
           projectlocationName,
           [union],
           occupation,
           hireLocationName,
           rateUnits
    FROM #tmp_results;

    -- Drop temporary table
    DROP TABLE IF EXISTS #tmp_results;
END;
