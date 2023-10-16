SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE CapsPay.usp_get_client_not_allowed_occupation_list
(  
    @P_Schedule_Id INT,
    @P_Client_Id INT,
    @P_Project_Id INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    SELECT DISTINCT
           clientNotAllowedTitleId,
           clientId,
           clientUnionContractId,
           clientScheduleId,
           clientScheduleOccupationId,
           isAllowedForCorp,
           deleted,
           createdBy,
           createdOn,
           updatedBy,
           updateTime,
           updateCount,
           description,
           occCode
    FROM
    (
        SELECT DISTINCT
               clt.Client_Not_Allowed_Title_Id AS clientNotAllowedTitleId,
               clt.Client_Id AS clientId,
               clt.Union_Contract_Id AS clientUnionContractId,
               clt.Schedule_Id AS clientScheduleId,
               clt.Schedule_Occupation_Id AS clientScheduleOccupationId,
               IIF(clt.Is_Allowed_For_Corp = 1, 'Yes', 'No') AS isAllowedForCorp,
               clt.Is_Deleted AS deleted,
               clt.Created_By AS createdBy,
               clt.Created_On AS createdOn,
               clt.Updated_By AS updatedBy,
               clt.Updated_On AS updateTime,
               clt.Update_Count AS updateCount,
               sched_occ.Description AS description,
               sched_occ.Occ_Code AS occCode
        FROM CapsPay.Cl_Client_Not_Allowed_Title clt WITH (NOLOCK)
            JOIN CapsPay.Hg_Union_Contract unc WITH (NOLOCK)
                ON unc.Union_Contract_Id = clt.Union_Contract_Id
                   AND unc.Is_Deleted = 0
            JOIN CapsPay.Hg_Schedule sched WITH (NOLOCK)
                ON sched.Union_Contract_Id = unc.Union_Contract_Id
                   AND sched.Is_Deleted = 0
            JOIN CapsPay.Hg_Schedule_Occupation sched_occ WITH (NOLOCK)
                ON sched_occ.Schedule_Id = sched.Schedule_Id
                   AND sched_occ.Schedule_Occupation_Id = clt.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
        WHERE sched.Schedule_Id = @P_Schedule_Id
              AND clt.Client_Id = @P_Client_Id
              AND sched_occ.Is_Active = 1
        UNION ALL
        SELECT DISTINCT
               0 AS clientNotAllowedTitleId,
               ISNULL(cl_con.Client_Id, cl.Client_Id) AS clientId,
               unc.Union_Contract_Id AS clientUnionContractId,
               sched.Schedule_Id AS clientScheduleId,
               sched_occ.Schedule_Occupation_Id AS clientScheduleOccupationId,
               IIF(sched_occ.Is_Allowed_For_Corp = 1, 'Yes', 'No') AS isAllowedForCorp,
               0 AS deleted,
               NULL AS createdBy,
               NULL AS createdOn,
               NULL AS updatedBy,
               NULL AS updateTime,
               0 AS updateCount,
               sched_occ.Description AS description,
               sched_occ.Occ_Code AS occCode
        FROM CapsPay.Hg_Union_Contract unc WITH (NOLOCK)
            JOIN CapsPay.Hg_Schedule sched WITH (NOLOCK)
                ON sched.Union_Contract_Id = unc.Union_Contract_Id
                   AND sched.Is_Deleted = 0
            JOIN CapsPay.Hg_Schedule_Occupation sched_occ WITH (NOLOCK)
                ON sched_occ.Schedule_Id = sched.Schedule_Id
                   AND sched_occ.Is_Deleted = 0
            LEFT JOIN CapsPay.Cl_Client_Contract cl_con WITH (NOLOCK)
                ON cl_con.Contract_Id = unc.Contract_Id
                   AND cl_con.Is_Deleted = 0
                   AND cl_con.Client_Id = @P_Client_Id
            LEFT JOIN CapsPay.Cl_Project_Contract proj_cont WITH (NOLOCK)
                ON proj_cont.Contract_Id = unc.Contract_Id
                   AND proj_cont.Is_Deleted = 0
            --AND proj_cont.Project_Id=@P_Project_Id
            LEFT JOIN CapsPay.Cl_Project proj WITH (NOLOCK)
                ON proj.Project_Id = proj_cont.Project_Id
                   AND proj.Is_Deleted = 0
            LEFT JOIN CapsPay.Cl_Client cl WITH (NOLOCK)
                ON cl.Client_Id = ISNULL(proj.Client_Id, cl_con.Client_Id)
                   AND cl.Is_Deleted = 0
        WHERE sched_occ.Schedule_Id = @P_Schedule_Id
              AND ISNULL(cl_con.Client_Id, cl.Client_Id) = @P_Client_Id
              --AND CASE WHEN @P_Project_Id IS NOT NULL
              --THEN  COALESCE(proj_cont.Project_Id,proj.Project_Id)
            -- ELSE ISNULL(@P_Project_Id,0)
            -- END =ISNULL(@P_Project_Id,0)
              AND sched_occ.Is_Active = 1
              AND NOT EXISTS
        (
            SELECT 1
            FROM CapsPay.Cl_Client_Not_Allowed_Title clt
            WHERE clt.Union_Contract_Id = unc.Union_Contract_Id
                  AND clt.Schedule_Id = sched.Schedule_Id
                  AND clt.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id
                  AND clt.Client_Id = ISNULL(cl_con.Client_Id, cl.Client_Id)
                  AND clt.Is_Deleted = 0
        )
        UNION ALL
        SELECT DISTINCT
               0 AS clientNotAllowedTitleId,
               ISNULL(cl_con.Client_Id, cl.Client_Id) AS clientId,
               unc.Union_Contract_Id AS clientUnionContractId,
               sched.Schedule_Id AS clientScheduleId,
               sched_occ.Schedule_Occupation_Id AS clientScheduleOccupationId,
               IIF(sched_occ.Is_Allowed_For_Corp = 1, 'Yes', 'No') AS isAllowedForCorp,
               0 AS deleted,
               NULL AS createdBy,
               NULL AS createdOn,
               NULL AS updatedBy,
               NULL AS updateTime,
               0 AS updateCount,
               sched_occ.Description AS description,
               sched_occ.Occ_Code AS occCode
        FROM CapsPay.Hg_Union_Contract unc WITH (NOLOCK)
            JOIN CapsPay.Hg_Schedule sched WITH (NOLOCK)
                ON sched.Union_Contract_Id = unc.Union_Contract_Id
                   AND sched.Is_Deleted = 0
            JOIN CapsPay.Hg_Schedule_Occupation sched_occ WITH (NOLOCK)
                ON sched_occ.Schedule_Id = sched.Schedule_Id
                   AND sched_occ.Is_Deleted = 0
            LEFT JOIN CapsPay.Cl_Client_Contract cl_con WITH (NOLOCK)
                ON cl_con.Contract_Id = unc.Contract_Id
                   AND cl_con.Is_Deleted = 0
                   AND cl_con.Client_Id = @P_Client_Id
            LEFT JOIN CapsPay.Cl_Project_Contract proj_cont WITH (NOLOCK)
                ON proj_cont.Contract_Id = unc.Contract_Id
                   AND proj_cont.Is_Deleted = 0
            --AND proj_cont.Project_Id=@P_Project_Id
            LEFT JOIN CapsPay.Cl_Project proj WITH (NOLOCK)
                ON proj.Project_Id = proj_cont.Project_Id
                   AND proj.Is_Deleted = 0
            LEFT JOIN CapsPay.Cl_Client cl WITH (NOLOCK)
                ON cl.Client_Id = ISNULL(proj.Client_Id, cl_con.Client_Id)
                   AND cl.Is_Deleted = 0
        WHERE sched_occ.Schedule_Id = @P_Schedule_Id
              AND ISNULL(cl_con.Client_Id, cl.Client_Id) = @P_Client_Id
              AND CASE
                      WHEN @P_Project_Id IS NOT NULL THEN
                          COALESCE(proj_cont.Project_Id, proj.Project_Id)
                      ELSE
                          ISNULL(@P_Project_Id, 0)
                  END = ISNULL(@P_Project_Id, 0)
              AND sched_occ.Is_Active = 1
              AND NOT EXISTS
        (
            SELECT 1
            FROM CapsPay.Cl_Client_Not_Allowed_Title clt
            WHERE clt.Union_Contract_Id = unc.Union_Contract_Id
                  AND clt.Schedule_Id = sched.Schedule_Id
                  AND clt.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id
                  AND clt.Client_Id = ISNULL(cl_con.Client_Id, cl.Client_Id)
                  AND clt.Is_Deleted = 0
        )
    ) AS a
    ORDER BY a.occCode;
END;