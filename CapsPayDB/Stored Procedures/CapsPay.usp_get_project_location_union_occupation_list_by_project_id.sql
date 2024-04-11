SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_project_location_union_occupation_list_by_project_id]
(@P_Project_Id INT)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
    SELECT DISTINCT
           loc.Loc_Name AS locationName,
           un.Description AS unionDescription,
           cont.Contract_Name AS contractName,
           occ.Rate_Units AS rateUnits,
           hire_loc.Hire_Location_Name AS hireLocationName
    FROM CapsPay.Cl_Project proj
        INNER JOIN CapsPay.Em_Project_Employee proj_emp
            ON proj_emp.Project_Id = proj.Project_Id
        INNER JOIN CapsPay.Cl_Project_Location proj_loc
            ON proj_loc.Project_Id = proj.Project_Id
        INNER JOIN CapsPay.Su_Location loc
            ON loc.Location_Id = proj_loc.Location_Id
        INNER JOIN CapsPay.Em_Occupation occ
            ON occ.Project_Employee_Id = proj_emp.Project_Employee_Id
               AND occ.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Schedule sched
            ON proj_emp.Schedule_Id = sched.Schedule_Id
               AND sched.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Union_Contract un_cont
            ON sched.Union_Contract_Id = un_cont.Union_Contract_Id
               AND un_cont.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Contract cont
            ON cont.Contract_Id = un_cont.Contract_Id
               AND cont.Is_Deleted = 0
        INNER JOIN CapsPay.Ax_Union_Local un
            ON un_cont.Union_Local_Id = un.Union_Local_Id
               AND un.Is_Deleted = 0
        LEFT JOIN CapsPay.Su_Hire_Location hire_loc
            ON proj_emp.Hire_Location_Id = hire_loc.Hire_Location_Id
               AND hire_loc.Is_Deleted = 0
    WHERE proj.Project_Id = @P_Project_Id;
END;