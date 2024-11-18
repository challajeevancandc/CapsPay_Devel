SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_htg_get_batch_defaults_list] @P_Batch_Id BIGINT
AS
  BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      BEGIN Try
          IF @P_Batch_Id = 0
            RETURN
              SELECT pb_defaults.batch_id AS batchId,
                     pb_defaults.shoot_date AS shootDate,
                     pb_defaults.work_zone AS workZone,
                     pb_defaults.crew_call_time AS crewCallTime,
                     pb_defaults.is_ndb_flag AS isNdbFlag,
                     pb_defaults.is_walking_meal AS isWalkingMeal,
                     pb_defaults.is_grace_meal1 AS isGraceMeal1,
                     pb_defaults.is_grace_meal2 AS isGraceMeal2,
                     pb_defaults.is_grace_wrap AS isGraceWrap,
					 pb_defaults.Project_Location_Id AS projectLocationId,
                     COALESCE(pb_defaults.time_in, 0) AS timeIn,
                     COALESCE(pb_defaults.time_m1_out, 0) AS timeM1Out,
                     COALESCE(pb_defaults.time_m1_in, 0) AS timeM1In,
                     COALESCE(pb_defaults.time_out, 0) AS timeOut,
                     COALESCE(pb_defaults.tk1_val, '') AS tk1Value,
                     COALESCE(pb_defaults.tk2_val, '') AS tk2Value,
                     COALESCE(pb_defaults.tk3_val, '') AS tk3Value,
                     COALESCE(pb_defaults.tk4_val, '') AS tk4Value,
                     COALESCE(pb_defaults.tk5_val, '') AS tk5Value,
                     COALESCE(pb_defaults.tk6_val, '') AS tk6Value,
                     COALESCE(pb_defaults.tk7_val, '') AS tk7Value,
                     COALESCE(pb_defaults.tk8_val, '') AS tk8Value,
                     COALESCE(pb_defaults.tk9_val, '') AS tk9Value,
                     COALESCE(pb_defaults.tk10_val, '') AS tk10Value
              FROM   Capspay.Pa_Batch_Defaults pb_defaults
              WHERE  pb_defaults.batch_id = @P_Batch_Id
                     AND pb_defaults.is_deleted = 0
              ORDER  BY
                pb_defaults.shoot_date
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

GO
