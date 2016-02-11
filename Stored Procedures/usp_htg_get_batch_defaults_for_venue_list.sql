DROP PROCEDURE [CapsPay].[usp_htg_get_batch_defaults_for_venue_list]
GO
CREATE PROCEDURE [CapsPay].[usp_htg_get_batch_defaults_for_venue_list] @P_Batch_Id      BIGINT,
                                                                       @P_Occupation_Id INT
AS
  BEGIN
      BEGIN Try
          IF @P_Batch_Id IS NULL
              OR @P_Occupation_Id IS NULL
            RETURN
              SELECT          pb_defaults.batch_id AS idbatch,
                              pb_defaults.shoot_date AS shootDate,
                              pb_defaults.work_zone AS workZone,
                              pb_defaults.crew_call_time AS crewCallTime,
                              pb_defaults.is_ndb_flag AS ndbFlag,
                              pb_defaults.is_walking_meal AS walkingMeal,
                              pb_defaults.is_grace_meal1 AS graceMeal1,
                              pb_defaults.is_grace_meal2 AS graceMeal2,
                              pb_defaults.is_grace_wrap AS graceWrap,
                              COALESCE(pb_defaults.time_in, 0) AS timeIn,
                              COALESCE(pb_defaults.time_m1_out, 0) AS timeM1Out,
                              COALESCE(pb_defaults.time_m1_in, 0) AS timeM1In,
                              COALESCE(pb_defaults.time_out, 0) AS [timeOut],
                              CASE
                                WHEN COALESCE(occ.tk1_default, '') > '' THEN
                                  occ.tk1_default
                                ELSE
                                  COALESCE(pb_defaults.tk1_val, '')
                              END AS tk1Val,
                              CASE
                                WHEN COALESCE(occ.tk2_default, '') > '' THEN
                                  occ.tk2_default
                                ELSE
                                  COALESCE(pb_defaults.tk2_val, '')
                              END AS tk2Val,
                              CASE
                                WHEN COALESCE(occ.tk3_default, '') > '' THEN
                                  occ.tk3_default
                                ELSE
                                  COALESCE(pb_defaults.tk3_val, '')
                              END AS tk3Val,
                              CASE
                                WHEN COALESCE(occ.tk4_default, '') > '' THEN
                                  occ.tk4_default
                                ELSE
                                  COALESCE(pb_defaults.tk4_val, '')
                              END AS tk4Val,
                              CASE
                                WHEN COALESCE(occ.tk5_default, '') > '' THEN
                                  occ.tk5_default
                                ELSE
                                  COALESCE(pb_defaults.tk5_val, '')
                              END AS tk5Val,
                              CASE
                                WHEN COALESCE(occ.tk6_default, '') > '' THEN
                                  occ.tk6_default
                                ELSE
                                  COALESCE(pb_defaults.tk6_val, '')
                              END AS tk6Val,
                              CASE
                                WHEN COALESCE(occ.tk7_default, '') > '' THEN
                                  occ.tk7_default
                                ELSE
                                  COALESCE(pb_defaults.tk7_val, '')
                              END AS tk7Val,
                              CASE
                                WHEN COALESCE(occ.tk8_default, '') > '' THEN
                                  occ.tk8_default
                                ELSE
                                  COALESCE(pb_defaults.tk8_val, '')
                              END AS tk8Val,
                              CASE
                                WHEN COALESCE(occ.tk9_default, '') > '' THEN
                                  occ.tk9_default
                                ELSE
                                  COALESCE(pb_defaults.tk9_val, '')
                              END AS tk9Val,
                              CASE
                                WHEN COALESCE(occ.tk10_default, '') > '' THEN
                                  occ.tk10_default
                                ELSE
                                  COALESCE(pb_defaults.tk10_val, '')
                              END AS tk10Val
              FROM            Capspay.Pa_Batch_Defaults pb_defaults
              LEFT OUTER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = @P_Occupation_Id
                                                           AND occ.is_deleted = 0
              WHERE           pb_defaults.batch_id = @P_Batch_Id
                              AND pb_defaults.is_deleted = 0
              ORDER           BY
                pb_defaults.shoot_date
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go

GRANT EXECUTE ON [dbo].[usp_htg_get_batch_defaults_for_venue_list] TO [db_executor]

Go