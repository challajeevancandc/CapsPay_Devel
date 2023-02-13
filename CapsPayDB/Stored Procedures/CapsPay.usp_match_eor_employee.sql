SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_match_eor_employee] @P_Batch_Id                BIGINT,
                                                   @P_Old_Project_Employee_Id INT,
                                                   @P_Old_Client_Employee_Id  INT,
                                                   @P_New_Project_Employee_Id INT,
                                                   @P_Timecard_Header_Id      BIGINT,
                                                   @P_User_Id                 INT
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @V_Project_Employee_Count INT = 0;
      DECLARE @V_Cient_Employee_Count INT = 0;
      DECLARE @V_Cient_Employee_Id INT = 0;
      DECLARE @V_Eor_Employee_Id INT = 0;
      DECLARE @V_Updated_Row_Count INT = 0;

      IF OBJECT_ID('tempdb..#tmp_tch') IS NOT NULL
        DROP TABLE #tmp_tch;

      IF OBJECT_ID('tempdb..#tmp_tcd') IS NOT NULL
        DROP TABLE #tmp_tcd;

      IF OBJECT_ID('tempdb..#tmp_tcg') IS NOT NULL
        DROP TABLE #tmp_tcg;

      IF OBJECT_ID('tempdb..#tmp_tch_old') IS NOT NULL
        DROP TABLE #tmp_tch_old;

      IF OBJECT_ID('tempdb..#tmp_new_proj_employee_details') IS NOT NULL
        DROP TABLE #tmp_new_proj_employee_details;

      BEGIN TRY
          BEGIN TRAN

          -- reading old TCG details
          SELECT     tcg.timecard_gross_id,
                     tcg.project_employee_id,
                     tcg.occupation_id,
                     tcg.schedule_occupation_id
          INTO       #tmp_tcg
          FROM       CapsPay.vw_tc_timecard_gross tcg
          INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
          LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tchadj ON tchadj.timecard_header_id = tch.timecard_header_id
                                                                     AND tchadj.is_deleted = 0
                                                                     AND tchadj.is_negative_adjustment = 0
          WHERE      tcg.is_deleted = 0
                     AND tch.is_deleted = 0
                     AND tch.batch_id = @P_Batch_Id
                     AND tch.project_employee_id = @P_Old_Project_Employee_Id;

          -- reading old TCD details
          SELECT     tcd.timecard_day_id,
                     tcd.occupation_id,
                     eo.schedule_occupation_id
          INTO       #tmp_tcd
          FROM       CapsPay.Tc_Timecard_Day tcd
          INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcd.timecard_header_id
          LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tchadj ON tchadj.timecard_header_id = tch.timecard_header_id
                                                                     AND tchadj.is_deleted = 0
                                                                     AND tchadj.is_negative_adjustment = 0
          INNER JOIN CapsPay.Em_Occupation eo ON eo.occupation_id = tcd.occupation_id
          WHERE      tcd.is_deleted = 0
                     AND tch.is_deleted = 0
                     AND eo.is_deleted = 0
                     AND tch.batch_id = @P_Batch_Id
                     AND tch.project_employee_id = @P_Old_Project_Employee_Id;

          -- reading old TCH details
          SELECT     tch.timecard_header_id,
                     tch.project_employee_id,
                     tch.occupation_id,
                     eo.schedule_occupation_id,
                     tch.eor_employee_id
          INTO       #tmp_tch
          FROM       CapsPay.Tc_Timecard_Header tch
          LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tchAdj ON tchAdj.timecard_header_id = tch.timecard_header_id
                                                                     AND tchadj.is_negative_adjustment = 0
                                                                     AND tchadj.is_deleted = 0
          INNER JOIN CapsPay.Em_Occupation eo ON eo.occupation_id = tch.occupation_id
          WHERE      tch.is_deleted = 0
                     AND eo.is_deleted = 0
                     AND tch.batch_id = @P_Batch_Id
                     AND tch.project_employee_id = @P_Old_Project_Employee_Id;

          -- Create temporary indexes
          CREATE INDEX #tmp_tcg
            ON #tmp_tcg(timecard_gross_id);

          CREATE INDEX #tmp_tcd
            ON #tmp_tcd(timecard_day_id);

          CREATE INDEX #tmp_tch
            ON #tmp_tch(timecard_header_id);
			UPDATE CapsPay.Em_Project_Employee SET Is_Deleted=0
			WHERE Project_Employee_Id=@P_New_Project_Employee_Id AND Is_Deleted IS NULL
          -- New project employee details
          SELECT     epe.project_employee_id,
                     eo.occupation_id,
                     eo.schedule_occupation_id,
                     em.eor_employee_id
          INTO       #tmp_new_proj_employee_details
          FROM       CapsPay.Em_Project_Employee epe
          INNER JOIN CapsPay.Em_Employee em ON em.employee_id = epe.employee_id
          INNER JOIN CapsPay.Em_Occupation eo ON eo.project_employee_id = epe.project_employee_id
          WHERE      epe.is_deleted = 0
                     AND em.is_deleted = 0
                     AND eo.is_deleted = 0
                     AND epe.project_employee_id = @P_New_Project_Employee_Id;

          -- TCH update 
          UPDATE #tmp_tch
          SET    project_employee_id = t2.project_employee_id,
                 occupation_id = t2.occupation_id,
                 eor_employee_id = t2.eor_employee_id
          FROM   #tmp_tch t1
                 INNER JOIN #tmp_new_proj_employee_details t2 ON t2.schedule_occupation_id = t1.schedule_occupation_id;

          UPDATE CapsPay.Tc_Timecard_Header
          SET    project_employee_id = t2.project_employee_id,
                 occupation_id = t2.occupation_id,
                 eor_employee_id = t2.eor_employee_id,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   CapsPay.Tc_Timecard_Header tch
                 INNER JOIN #tmp_tch t2 ON t2.timecard_header_id = tch.timecard_header_id
                 LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadj ON tcadj.timecard_header_id = tch.timecard_header_id
                                                                          AND tcadj.is_deleted = 0
                                                                          AND tcadj.is_negative_adjustment = 0

          SET @V_Updated_Row_Count = @V_Updated_Row_Count + @@ROWCOUNT

          -- TCD update
          UPDATE #tmp_tcd
          SET    occupation_id = t2.occupation_id
          FROM   #tmp_tcd t1
                 INNER JOIN #tmp_new_proj_employee_details t2 ON t2.schedule_occupation_id = t1.schedule_occupation_id;

          UPDATE CapsPay.Tc_Timecard_Day
          SET    occupation_id = t2.occupation_id,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   CapsPay.Tc_Timecard_Day tcd
                 INNER JOIN #tmp_tcd t2 ON t2.timecard_day_id = tcd.timecard_day_id;

          -- TCG update
          UPDATE #tmp_tcg
          SET    project_employee_id = t2.project_employee_id,
                 occupation_id = t2.occupation_id,
                 schedule_occupation_id = t2.schedule_occupation_id
          FROM   #tmp_tcg t1
                 INNER JOIN #tmp_new_proj_employee_details t2 ON t2.schedule_occupation_id = t1.schedule_occupation_id;

          UPDATE CapsPay.vw_tc_timecard_gross
          SET    project_employee_id = t2.project_employee_id,
                 occupation_id = t2.occupation_id,
                 schedule_occupation_id = t2.schedule_occupation_id,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   CapsPay.vw_tc_timecard_gross tcg
                 INNER JOIN #tmp_tcg t2 ON t2.timecard_gross_id = tcg.timecard_gross_id;

          -- Read old TCs with old Client Emp
          SELECT     DISTINCT
                     tch.timecard_header_id,
                     proj_emp.project_employee_id
          INTO       #tmp_tch_old
          FROM       CapsPay.Em_Employee emp WITH ( NOLOCK )
          INNER JOIN CapsPay.Em_Project_Employee proj_emp WITH ( NOLOCK ) ON proj_emp.employee_id = emp.employee_id
                                                                             AND proj_emp.is_deleted = 0
          INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON tch.project_employee_id = proj_emp.project_employee_id
                                                                       AND tch.is_deleted = 0
          LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tchadj ON tchadj.timecard_header_id = tch.timecard_header_id
                                                                     AND tchadj.is_deleted = 0
                                                                     AND tchadj.is_negative_adjustment = 0
          WHERE      emp.employee_id = @P_Old_Client_Employee_Id
                     AND tch.batch_id = @P_Batch_Id
                     AND tch.timecard_header_id = @P_Timecard_Header_Id
                     AND emp.is_deleted = 0;

          -- update other Timecards with old Client Emp
          IF OBJECT_ID('tempdb..#tmp_tch_old') IS NOT NULL
            SET @V_Eor_Employee_Id = (SELECT DISTINCT
                                             eor_employee_id
                                      FROM   #tmp_new_proj_employee_details WITH ( NOLOCK )
                                      WHERE  project_employee_id = @P_New_Project_Employee_Id);

          UPDATE CapsPay.Tc_Timecard_Header
          SET    eor_employee_id = @V_Eor_Employee_Id,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          --Project_Employee_Id = @P_New_Project_Employee_Id
          FROM   CapsPay.Tc_Timecard_Header tch
                 LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcj ON tcj.timecard_header_id = tch.timecard_header_id
                                                                        AND tcj.is_negative_adjustment = 0
                                                                        AND tcj.is_deleted = 0
                 INNER JOIN #tmp_tch_old tto ON tto.timecard_header_id = tch.timecard_header_id
                                                AND tch.is_deleted = 0
                                                AND tch.batch_id = @P_Batch_Id;

          SET @V_Updated_Row_Count = @V_Updated_Row_Count + @@ROWCOUNT

          -- update other project employee with old Client Emp
          IF OBJECT_ID('tempdb..#tmp_tch_old') IS NOT NULL
            SET @V_Cient_Employee_Id = (SELECT DISTINCT
                                               employee_id
                                        FROM   CapsPay.Em_Project_Employee WITH ( NOLOCK )
                                        WHERE  is_deleted = 0
                                               AND project_employee_id = @P_New_Project_Employee_Id);

          UPDATE CapsPay.Em_Project_Employee
          SET    employee_id = @V_Cient_Employee_Id,
                 update_count = update_count + 1,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id,
                 source = 'MATCH'
          FROM   CapsPay.Em_Project_Employee prj_emp
                 INNER JOIN #tmp_tch_old tto ON prj_emp.project_employee_id = tto.project_employee_id
          WHERE  prj_emp.is_deleted = 0
		  AND @V_Cient_Employee_Id IS NOT NULL;

          SET @V_Updated_Row_Count = @V_Updated_Row_Count + @@ROWCOUNT

          -- Ticket #1995 
          -- Delete old client employee/project employee/Occupation
          -- AS match functionality keeping old records as duplicates
          IF @V_Updated_Row_Count > 0
            BEGIN
                UPDATE CapsPay.Em_Occupation
                SET    is_deleted = 1,
                       updated_by = @P_User_Id,
                       updated_on = GETDATE()
                FROM   CapsPay.Em_Occupation occ
                       INNER JOIN CapsPay.Em_Project_Employee epe ON epe.project_employee_id = occ.project_employee_id
                       --AND epe.Is_Deleted = 0
                       INNER JOIN CapsPay.Em_Employee emp ON emp.employee_id = epe.employee_id
                -- AND emp.Is_Deleted = 0
                WHERE  epe.project_employee_id = @P_Old_Project_Employee_Id
                       AND occ.is_deleted = 0
                       AND emp.eor_employee_id IS NULL
                       AND NOT EXISTS (SELECT    1
                                       FROM      CapsPay.Em_Occupation occ
                                       JOIN      CapsPay.Em_Project_Employee prjEmp ON prjEmp.project_employee_id = occ.project_employee_id
                                                                                       AND prjEmp.is_deleted = 0
                                       JOIN      CapsPay.Tc_Timecard_Header tch ON tch.project_employee_id = prjEmp.project_employee_id
                                                                                   AND tch.is_deleted = 0
                                       LEFT JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.project_employee_id = prjEmp.project_employee_id
                                                                                  AND tcg.occupation_id = occ.occupation_id
                                                                                  AND tcg.timecard_header_id = tch.timecard_header_id
                                                                                  AND tcg.is_deleted = 0
                                       WHERE     occ.project_employee_id = @P_Old_Project_Employee_Id
                                                 AND tch.timecard_header_id != @P_Timecard_Header_Id)

                UPDATE CapsPay.Em_Project_Employee
                SET    is_deleted = 1,
                       updated_by = @P_User_Id,
                       updated_on = GETDATE(),
                       source = 'MATCH'
                FROM   CapsPay.Em_Project_Employee epe
                       INNER JOIN CapsPay.Em_Employee emp ON emp.employee_id = epe.employee_id
                --AND emp.Is_Deleted = 0
                WHERE  epe.project_employee_id = @P_Old_Project_Employee_Id
                       AND epe.is_deleted = 0
                       AND emp.eor_employee_id IS NULL
                       AND NOT EXISTS (SELECT    1
                                       FROM      CapsPay.Em_Project_Employee prjEmp
                                       JOIN      CapsPay.Tc_Timecard_Header tch ON tch.project_employee_id = prjEmp.project_employee_id
                                                                                   AND tch.is_deleted = 0
                                       LEFT JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.project_employee_id = prjEmp.project_employee_id
                                                                                  AND tcg.timecard_header_id = tch.timecard_header_id
                                                                                  AND tcg.is_deleted = 0
                                       WHERE     prjEmp.project_employee_id = @P_Old_Project_Employee_Id
                                                 AND tch.timecard_header_id != @P_Timecard_Header_Id)

                UPDATE CapsPay.Em_Employee
                SET    is_deleted = 1,
                       updated_by = @P_User_Id,
                       updated_on = GETDATE(),
                       source = 'MATCH'
                WHERE  employee_id = @P_Old_Client_Employee_Id
                       AND eor_employee_id IS NULL
                       AND NOT EXISTS (SELECT    1
                                       FROM      CapsPay.Em_Employee clEmp
                                       JOIN      CapsPay.Em_Project_Employee prjEmp ON prjEmp.employee_id = clEmp.employee_id
                                                                                       AND prjEmp.is_deleted = 0
                                       JOIN      CapsPay.Tc_Timecard_Header tch ON tch.project_employee_id = prjEmp.project_employee_id
                                                                                   AND tch.is_deleted = 0
                                       LEFT JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.project_employee_id = prjEmp.project_employee_id
                                                                                  AND tcg.timecard_header_id = tch.timecard_header_id
                                                                                  AND tcg.is_deleted = 0
                                       WHERE     clEmp.employee_id = @P_Old_Client_Employee_Id
                                                 AND tch.timecard_header_id != @P_Timecard_Header_Id)
            END

          COMMIT TRAN
      END TRY

      BEGIN CATCH
          ROLLBACK TRAN
      END CATCH;
  END;

GO 
