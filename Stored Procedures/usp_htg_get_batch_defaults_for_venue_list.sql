DROP PROCEDURE [CapsPay].[usp_htg_get_batch_defaults_for_venue_list]
GO
CREATE PROCEDURE [CapsPay].[usp_htg_get_batch_defaults_for_venue_list] @P_Batch_Id      BIGINT,
                                                                       @P_Occupation_Id INT
AS
  BEGIN
      BEGIN TRY
          IF @P_Batch_Id IS NULL
              OR @P_Occupation_Id IS NULL
            RETURN;

              SELECT          pb_defaults.batch_id AS batchId,
                              pb_defaults.shoot_date AS shootDate,
                              pb_defaults.work_zone AS workZone,
                              pb_defaults.crew_call_time AS crewCallTime,
                              pb_defaults.is_ndb_flag AS isNdbFlag,
                              pb_defaults.is_walking_meal AS isWalkingMeal,
                              pb_defaults.is_grace_meal1 AS isGraceMeal1,
                              pb_defaults.is_grace_meal2 AS isGraceMeal2,
                              pb_defaults.is_grace_wrap AS isGraceWrap,
                              COALESCE(pb_defaults.time_in, 0) AS timeIn,
                              COALESCE(pb_defaults.time_m1_out, 0) AS timeM1Out,
                              COALESCE(pb_defaults.time_m1_in, 0) AS timeM1In,
                              COALESCE(pb_defaults.time_out, 0) AS [timeOut],
                              CASE
                                WHEN COALESCE(occ.tk1_default, '') > '' THEN
                                  occ.tk1_default
                                ELSE
                                  COALESCE(pb_defaults.tk1_val, '')
                              END AS tk1Value,
                              CASE
                                WHEN COALESCE(occ.tk2_default, '') > '' THEN
                                  occ.tk2_default
                                ELSE
                                  COALESCE(pb_defaults.tk2_val, '')
                              END AS tk2Value,
                              CASE
                                WHEN COALESCE(occ.tk3_default, '') > '' THEN
                                  occ.tk3_default
                                ELSE
                                  COALESCE(pb_defaults.tk3_val, '')
                              END AS tk3Value,
                              CASE
                                WHEN COALESCE(occ.tk4_default, '') > '' THEN
                                  occ.tk4_default
                                ELSE
                                  COALESCE(pb_defaults.tk4_val, '')
                              END AS tk4Value,
                              CASE
                                WHEN COALESCE(occ.tk5_default, '') > '' THEN
                                  occ.tk5_default
                                ELSE
                                  COALESCE(pb_defaults.tk5_val, '')
                              END AS tk5Value,
                              CASE
                                WHEN COALESCE(occ.tk6_default, '') > '' THEN
                                  occ.tk6_default
                                ELSE
                                  COALESCE(pb_defaults.tk6_val, '')
                              END AS tk6Value,
                              CASE
                                WHEN COALESCE(occ.tk7_default, '') > '' THEN
                                  occ.tk7_default
                                ELSE
                                  COALESCE(pb_defaults.tk7_val, '')
                              END AS tk7Value,
                              CASE
                                WHEN COALESCE(occ.tk8_default, '') > '' THEN
                                  occ.tk8_default
                                ELSE
                                  COALESCE(pb_defaults.tk8_val, '')
                              END AS tk8Value,
                              CASE
                                WHEN COALESCE(occ.tk9_default, '') > '' THEN
                                  occ.tk9_default
                                ELSE
                                  COALESCE(pb_defaults.tk9_val, '')
                              END AS tk9Value,
                              CASE
                                WHEN COALESCE(occ.tk10_default, '') > '' THEN
                                  occ.tk10_default
                                ELSE
                                  COALESCE(pb_defaults.tk10_val, '')
                              END AS tk10Value
              FROM            Capspay.Pa_Batch_Defaults pb_defaults
              LEFT OUTER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = @P_Occupation_Id
                                                           AND occ.is_deleted = 0
              WHERE           pb_defaults.batch_id = @P_Batch_Id
                              AND pb_defaults.is_deleted = 0
              ORDER           BY
                pb_defaults.shoot_date
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END


GO