DROP PROCEDURE [CapsPay].[usp_htg_get_batch_defaults_list]

Go

CREATE PROCEDURE [CapsPay].[usp_htg_get_batch_defaults_list] @P_Batch_Id BIGINT
AS
  BEGIN
      BEGIN Try
          IF @P_Batch_Id = 0
            RETURN
              SELECT pb_defaults.batch_id AS idbatch,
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
                     COALESCE(pb_defaults.time_out, 0) AS timeOut,
                     COALESCE(pb_defaults.tk1_val, '') AS tk1Val,
                     COALESCE(pb_defaults.tk2_val, '') AS tk2Val,
                     COALESCE(pb_defaults.tk3_val, '') AS tk3Val,
                     COALESCE(pb_defaults.tk4_val, '') AS tk4Val,
                     COALESCE(pb_defaults.tk5_val, '') AS tk5Val,
                     COALESCE(pb_defaults.tk6_val, '') AS tk6Val,
                     COALESCE(pb_defaults.tk7_val, '') AS tk7Val,
                     COALESCE(pb_defaults.tk8_val, '') AS tk8Val,
                     COALESCE(pb_defaults.tk9_val, '') AS tk9Val,
                     COALESCE(pb_defaults.tk10_val, '') AS tk10Val
              FROM   Capspay.Pa_Batch_Defaults pb_defaults
              WHERE  pb_defaults.idbatch = @P_Batch_Id
                     AND pb_defaults.deleted = 0
              ORDER  BY
                pb_defaults.shoot_date
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
