SET Ansi_nulls ON;

Go

SET Quoted_identifier ON;

Go

CREATE PROCEDURE [CapsPay].[usp_update_sick_time_hours] @P_Timecard_Header_Id BIGINT
AS
    SET Nocount ON;

  BEGIN
      IF OBJECT_ID('tempdb..#tmp_gross_sick_time_hours') IS NOT NULL
        DROP TABLE #tmp_gross_sick_time_hours;

      CREATE TABLE #tmp_gross_sick_time_hours
        (
           work_start_date DATE,
           work_end_date   DATE,
           eor_employee_id INT
        );

      /*update previous batches 8 to 1*/
      INSERT INTO #tmp_gross_sick_time_hours
                  (work_start_date,
                   work_end_date,
                   eor_employee_id)
      SELECT tcg.work_start_date,
             tcg.work_end_date,
             tch.eor_employee_id
      FROM   Capspay.Tc_Timecard_Gross tcg
      JOIN   Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                               AND tch.is_deleted = 0
      JOIN   Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                    AND pb.is_deleted = 0
      JOIN   Capspay.Cl_Project cp ON cp.project_id = pb.project_id
                                      AND cp.is_deleted = 0
      JOIN   Capspay.Hg_Schedule_Occupation schocc ON schocc.schedule_occupation_id = tcg.schedule_occupation_id
                                                      AND schocc.is_deleted = 0
      JOIN   Capspay.Eo_Eor_Employee eor ON eor.eor_employee_id = tch.eor_employee_id
                                            AND eor.is_deleted = 0
      JOIN   Capspay.Tc_Timecard_Header tch_old_tc ON tch_old_tc.eor_employee_id = tch.eor_employee_id
                                                      AND tch_old_tc.is_deleted = 0
      JOIN   Capspay.Pa_Batch pb_old_tc ON pb_old_tc.batch_id = tch_old_tc.batch_id
                                           AND pb_old_tc.is_deleted = 0
      JOIN   Capspay.Cl_Project cp_old_tc ON cp_old_tc.project_id = pb_old_tc.project_id
                                             AND cp_old_tc.is_deleted = 0
                                             AND cp_old_tc.client_id = cp.client_id
      JOIN   Capspay.Tc_Timecard_Gross tcg_Old_tc ON tcg_Old_tc.timecard_header_id = tch_old_tc.timecard_header_id
                                                     --AND tcg.location_id = tcg_Old_tc.location_id
                                                     AND tcg_Old_tc.is_deleted = 0
                                                     AND tcg_Old_tc.g_hours = 1
      JOIN   Capspay.Hg_Schedule_Occupation schocc_old ON schocc_old.schedule_occupation_id = tcg_Old_tc.schedule_occupation_id
                                                          AND schocc_old.is_deleted = 0
      JOIN   Capspay.Eo_Eor_Employee eor_old ON eor_old.eor_employee_id = tch_old_tc.eor_employee_id
                                                AND eor_old.is_deleted = 0
      WHERE  tcg.timecard_header_id = @P_Timecard_Header_Id
             AND tcg.work_start_date = tcg_Old_tc.work_start_date
             AND tcg.work_end_date = tcg_Old_tc.work_end_date
             AND tcg.work_start_date = tcg.work_end_date
             AND tcg.is_deleted = 0
             AND tcg.g_hours = 1
             AND ((schocc.description LIKE '%EXEMPT%'
                   AND schocc.description NOT LIKE '%NON-EXEMPT%'
                   AND schocc_old.description LIKE '%EXEMPT%'
                   AND schocc_old.description NOT LIKE '%NON-EXEMPT%')
                   OR (eor.eor_id = 3
                       AND eor_old.eor_id = 3))
             AND tcg_Old_tc.is_pay_type_sick_time_accrual = 1
             AND tch_old_tc.is_sick_time_processed = 0
             AND tch.is_sick_time_processed = 0
      GROUP  BY
        tcg.work_start_date,
        tcg.work_end_date,
        tch.eor_employee_id
      HAVING
        SUM(tcg.g_hours) > 1

      UPDATE tcg
      SET    Tcg.Sick_Time_Hours = tcg.g_hours
      FROM   #tmp_gross_sick_time_hours g_sick
             INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.eor_employee_id = g_sick.eor_employee_id
             INNER JOIN Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                         AND tcg.is_deleted = 0
             INNER JOIN Capspay.Eo_Eor_Employee eor ON eor.eor_employee_id = tch.eor_employee_id
                                                       AND eor.is_deleted = 0
             INNER JOIN Capspay.Hg_Schedule_Occupation schocc ON schocc.schedule_occupation_id = tcg.schedule_occupation_id
                                                                 AND schocc.is_deleted = 0
                                                                 AND ((schocc.description LIKE '%EXEMPT%'
                                                                       AND schocc.description NOT LIKE '%NON-EXEMPT%')
                                                                       OR (eor.eor_id = 3))
      WHERE  tch.is_deleted = 0
             AND tcg.is_pay_type_sick_time_accrual = 1
             AND tch.is_sick_time_processed = 0
             AND tcg.work_start_date = g_sick.work_start_date
             AND tcg.work_end_date = g_sick.work_end_date
  END; 
