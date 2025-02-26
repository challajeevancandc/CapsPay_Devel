SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_copy_locations] @P_Project_Id INT,
                                                @P_User_Id    INT,
												@P_Source VARCHAR(50)
AS
  BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      BEGIN Try
          IF @P_Project_Id = 0
              OR @P_User_Id = 0
            RETURN;

          BEGIN TRANSACTION

          INSERT INTO Capspay.Cl_Project_Location
                      (location_id,
                       project_id,
                       addr_line_1,
                       city,
                       state,
                       zip,
                       country,
                       geocode,
                       municipality_code,
                       school_district_code,
                       transit_district_code,
                       is_deleted,
                       update_count,
                       updated_on,
                       updated_by,
					   source)
          SELECT          DISTINCT
                          loc.location_id,
                          @P_Project_Id,
                          NULL AS address_1,
                          NULL AS city,
                          loc.loc_state AS state,
                          loc.zip,
                          loc.country,
                          loc.geocode,
                          NULL AS municipality_code,
                          NULL AS school_district_code,
                          NULL AS transit_district_code,
                          0 AS Deleted,
                          0 AS update_count,
                          GETDATE() AS update_datetime,
                          @P_User_Id AS update_user,
						  @P_Source AS source
          FROM            Capspay.Cl_Client_Contract cl_cont
          INNER JOIN      Capspay.Hg_Contract_Work_Location cont_work_loc ON cl_cont.contract_id = cont_work_loc.contract_id
                                                                             AND cont_work_loc.is_deleted = 0
          INNER JOIN      Capspay.Su_Location loc ON cont_work_loc.location_id = loc.location_id
                                                     AND loc.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON cl_cont.client_id = proj.client_id
                                                     AND proj.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Project_Location proj_loc ON proj_loc.project_id = proj.project_id
                                                                  AND proj_loc.location_id = loc.location_id
                                                                  AND proj_loc.is_deleted = 0
          WHERE           proj.project_id = @P_Project_Id
                          AND cl_cont.is_deleted = 0
                          AND proj_loc.project_location_id IS NULL

          COMMIT;
      END Try

      BEGIN Catch
          ROLLBACK;
      END Catch
  END

GO
