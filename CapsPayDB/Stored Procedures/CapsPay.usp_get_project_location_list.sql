SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO

CREATE PROCEDURE CapsPay.usp_get_project_location_list
(
    @P_Project_Location_Id INT,
    @P_Project_Id INT,
    @P_Is_External_User BIT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    IF @P_Project_Id IS NULL
        RETURN;

    SELECT DISTINCT
           proj_loc.Project_Location_Id AS projectLocationId,
           loc.Loc_Code AS locationCode,
           loc.Loc_Name AS locationName,
           proj_loc.Location_Id AS locationId,
           proj_loc.Project_Id AS projectId,
           proj_loc.Addr_Line_1 AS address1,
           proj_loc.City AS city,
           proj_loc.State AS state,
           proj_loc.Country AS country,
           COALESCE(proj_loc.Zip, loc.Zip) AS zip,
           COALESCE(proj_loc.Geocode, loc.Geocode) AS geocode,
           CASE
               WHEN proj_loc.Geocode IS NOT NULL THEN
                   proj_loc.Municipality_Code
               ELSE
                   loc.Municipality_Code
           END AS municipalitycode,
           CASE
               WHEN proj_loc.Geocode IS NOT NULL THEN
                   proj_loc.School_District_Code
               ELSE
                   loc.School_District_Code
           END AS schoolDistrictCode,
           CASE
               WHEN proj_loc.Geocode IS NOT NULL THEN
                   proj_loc.Transit_District_Code
               ELSE
                   loc.Transit_District_Code
           END AS transitDistrictCode,
           proj_loc.Is_Deleted AS deleted,
           proj_loc.Update_Count AS updateCount,
           usr.User_Id AS userId,
           proj_loc.Updated_On AS updateDatetime,
           ISNULL(max_tc_in_use.batch_id, max_batch_in_use.batch_id) AS batchUse
    FROM CapsPay.Cl_Project_Location proj_loc WITH (NOLOCK)
        INNER JOIN CapsPay.Su_Location loc WITH (NOLOCK)
            ON proj_loc.Location_Id = loc.Location_Id
               AND loc.Is_Deleted = 0
        LEFT JOIN CapsPay.Sys_Security_User usr WITH (NOLOCK)
            ON usr.Security_User_Id = proj_loc.Updated_By
               AND usr.Is_Deleted = 0
        LEFT JOIN
        (
            SELECT MAX(pb.Batch_Id) AS batch_id,
                   proj_loc.Project_Location_Id
            FROM CapsPay.Pa_Batch pb WITH (NOLOCK)
                INNER JOIN CapsPay.Cl_Project_Location proj_loc WITH (NOLOCK)
                    ON proj_loc.Project_Location_Id = pb.Project_Location_Id
            WHERE proj_loc.Is_Deleted = 0
                  AND pb.Is_Deleted = 0
                  AND proj_loc.Project_Id = @P_Project_Id
            GROUP BY proj_loc.Project_Location_Id
        ) AS max_batch_in_use
            ON max_batch_in_use.Project_Location_Id = proj_loc.Project_Location_Id
        LEFT JOIN
        (
            SELECT MAX(tch.Batch_Id) AS batch_id,
                   proj_loc.Project_Location_Id
            FROM CapsPay.Cl_Project_Location proj_loc WITH (NOLOCK)
                INNER JOIN CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
                    ON proj_loc.Project_Location_Id = tch.Project_Location_Id
                       AND tch.Is_Deleted = 0
            WHERE proj_loc.Is_Deleted = 0
                  AND proj_loc.Project_Id = @P_Project_Id
            GROUP BY proj_loc.Project_Location_Id
        ) AS max_tc_in_use
            ON max_tc_in_use.Project_Location_Id = proj_loc.Project_Location_Id
    WHERE proj_loc.Is_Deleted = 0
          AND
          (
              proj_loc.Project_Id = @P_Project_Id
              AND proj_loc.Project_Location_Id = ISNULL(@P_Project_Location_Id, 0)
              AND proj_loc.Is_Deleted = 0
          )
          OR (
                 proj_loc.Project_Id = @P_Project_Id
                 AND ISNULL(@P_Project_Location_Id, 0) = 0
                 AND proj_loc.Is_Deleted = 0
             )
             AND
             (
                 ISNULL(@P_Is_External_User, 0) = 0
                 OR loc.Is_Hide_On_External = 0
             )
    ORDER BY loc.Loc_Code,
             loc.Loc_Name;

END;