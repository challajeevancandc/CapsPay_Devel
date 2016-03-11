DROP PROCEDURE [CapsPay].[usp_duplicate_payments_inquiry_list]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[usp_duplicate_payments_inquiry_list] (@p_client_id                 INT,
                                                                  @p_project_id                INT,
                                                                  @p_batch_id                  BIGINT,
                                                                  @p_is_check_payment_type     INT,
                                                                  @p_show_all_batches          BIT,
                                                                  @p_is_check_performance_type BIT,
                                                                  @p_is_check_costcode         BIT,
                                                                  @p_is_check_cpjn             BIT,
                                                                  @p_show_all_projects         BIT,
                                                                  @p_work_start_date_from      DATE,
                                                                  @p_work_start_date_to        DATE,                                                                  
													 @P_Filter				VARCHAR(250),
													 @P_Order_By				VARCHAR(100),
													 @P_Offset                 SMALLINT,
                                                                  @p_PageLimit                 SMALLINT)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
	 DECLARE @Sql NVARCHAR(4000);
          WITH dpk_pmt_keys(timecard_gross_id, timecard_header_id, timecard_day_id, eor_employee_id, project_id, client_id, pay_type_id, work_start_date, occ_code, tk1_val, client_prod_job_num_id)
               AS (SELECT     tcg.timecard_gross_id,
                              tch.timecard_header_id,
                              tcd.timecard_day_id,
                              emp.eor_employee_id,
                              proj.project_id,
                              proj.client_id,
                              tcg.pay_type_id,
                              tcg.work_start_date,
                              sched_occ.occ_code,
                              tcg.tk1_val,
                              tcd.client_prod_job_num_id
                   FROM       CapsPay.tc_timecard_header tch
                   INNER JOIN CapsPay.tc_timecard_day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                             AND tcd.is_deleted = 0
                   INNER JOIN CapsPay.tc_timecard_gross tcg ON tch.timecard_header_id = tcg.timecard_header_id
                                                               AND tcd.timecard_day_id = tcg.timecard_day_id
                                                               AND tcg.is_deleted = 0
                   INNER JOIN CapsPay.em_project_employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                                      AND proj_emp.is_deleted = 0
                   INNER JOIN CapsPay.em_employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                            AND cl_emp.is_deleted = 0
                   INNER JOIN CapsPay.eo_eor_employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                             AND emp.is_deleted = 0
                   INNER JOIN CapsPay.eo_eor_employee_master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                      AND emp_m.is_deleted = 0
                   INNER JOIN CapsPay.pa_batch pb ON pb.batch_id = tch.batch_id
                                                     AND pb.is_deleted = 0
                   INNER JOIN CapsPay.cl_project proj ON proj.project_id = pb.project_id
                                                         AND proj.is_deleted = 0
                   INNER JOIN CapsPay.hg_schedule_occupation sched_occ ON sched_occ.schedule_occupation_id = tcd.schedule_occupation_id
                                                                          AND sched_occ.is_deleted = 0
                   WHERE      tch.is_deleted = 0
                              AND pb.batch_type != 'Adjustment'
                              AND proj.client_id = @p_client_id
                              AND (@p_work_start_date_from IS NULL
                                    OR (tcg.work_start_date BETWEEN @p_work_start_date_from AND @p_work_start_date_to))
                              AND (@p_show_all_projects = 1
                                    OR (proj.project_id = @p_project_id))
                              AND (@p_show_all_batches = 1
                                    OR pb.batch_id = @p_batch_id))
          SELECT           DISTINCT
                           emp_m.last_name AS lastName,														
                           emp_m.first_name AS firstName,														
                           emp_m.ssn AS ssn,
                           proj.proj_name AS projectName,
                           pb.batch_id AS batchId,
                           tcg.work_start_date AS workStartDate,
					  CONCAT(sched_occ.occ_code, '-', sched_occ.[description]) AS performanceType,
                           tcg.pay_type AS paymentType,
                           tcg.tk1_val AS costCode,
                           tcd.client_prod_job_num_id AS clientProjectJobNumber,
                           tcg.g_hours   AS payUnits,
                           tcg.g_calc_pay_rate AS payRate,
                           tcg.g_gross AS payAmount,
                           tcg.Timecard_Header_Id AS timecardHeaderId,
                           IIF(tcha.timecard_header_adjustment_id IS NOT NULL, 1, 0)  AS isAdjustment,
                           pb.batch_status AS batchStatus,
					  tcg.Timecard_Gross_Id,
                           NULL AS totalCount,																
                           '01-details' AS detailType															
          INTO             #tmp_pre_results																	
          FROM             CapsPay.tc_timecard_header tch
          INNER JOIN       CapsPay.tc_timecard_day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                          AND tcd.is_deleted = 0
          INNER JOIN       CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tcd.timecard_header_id
                                                            AND tcg.timecard_day_id = tcd.timecard_day_id
                                                            AND tcg.is_deleted = 0
          INNER JOIN       CapsPay.pa_batch pb ON pb.batch_id = tch.batch_id
                                                  AND pb.is_deleted = 0
          INNER JOIN       CapsPay.cl_project proj ON proj.project_id = pb.project_id
                                                      AND proj.is_deleted = 0
          RIGHT OUTER JOIN dpk_pmt_keys dpk ON proj.client_id = dpk.client_id
          INNER JOIN       CapsPay.em_project_employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                                   AND proj_emp.is_deleted = 0
          INNER JOIN       CapsPay.em_employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
          INNER JOIN       CapsPay.eo_eor_employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
          INNER JOIN       CapsPay.eo_eor_employee_master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                                   AND emp_m.is_deleted = 0
          INNER JOIN       CapsPay.cl_client cl ON cl.client_id = proj. client_id
          INNER JOIN       CapsPay.hg_schedule_occupation sched_occ ON sched_occ.schedule_occupation_id = tcd.schedule_occupation_id
                                                                       AND sched_occ.is_deleted = 0
          LEFT JOIN        CapsPay.tc_timecard_header_adjustment tcha ON tcha.timecard_header_adjustment_id = tch.Timecard_Header_Id
                                                                         AND tcha.is_deleted = 0
          LEFT JOIN        CapsPay.sys_security_user usr ON usr.security_user_id = tcg.updated_by
          WHERE            tch.is_deleted = 0
                           AND pb.batch_type != 'Adjustment'
                           AND tcg.work_start_date = dpk.work_start_date
                           AND emp.eor_employee_id = dpk.eor_employee_id
                           AND (@p_show_all_projects = 1
                                 OR (proj.project_id = dpk.project_id))
                           AND tcg.timecard_gross_id != dpk.timecard_gross_id
                           AND (@p_is_check_payment_type = 0
                                 OR tcg.pay_type_id = dpk.pay_type_id)
                           AND (@p_is_check_costcode = 0
                                 OR (COALESCE(tcg.tk1_val, '') = COALESCE(dpk.tk1_val, '')))
                           AND (@p_is_check_cpjn = 0
                                 OR (COALESCE(tcd.client_prod_job_num_id, '') = COALESCE(dpk.client_prod_job_num_id, '')))
                           AND (@p_work_start_date_from IS NULL
                                 OR tcg.work_start_date BETWEEN @p_work_start_date_from AND @p_work_start_date_to)
                           AND (@p_is_check_performance_type = 0
                                 OR sched_occ.occ_code = dpk.occ_code)

                SELECT TOP 0
                *
        INTO    #tmp_results
        FROM    #tmp_pre_results;

	   ALTER TABLE #tmp_results
        ADD id INT IDENTITY;
	   

	   --Results Insert
        SET @Sql = 'INSERT INTO #tmp_results SELECT * FROM #tmp_pre_results WHERE 1 = 1' + @P_Filter + 
          'ORDER BY '+@P_Order_By+' OFFSET '+CONVERT(VARCHAR, @P_Offset)+' ROWS FETCH NEXT '+CONVERT(VARCHAR, @P_Pagelimit)+' ROWS ONLY'

        EXECUTE sp_executesql @Sql;

	   --Total Records Insert
        SET @Sql = 'INSERT INTO #tmp_results SELECT '''' AS lastName, '''' AS firstName, '''' AS ssn, NULL AS projectName, 
	   NULL AS batchId, NULL AS workStartDate, '''' AS performanceType, NULL AS paymentType, NULL AS costCode, NULL AS clientProjectJobNumber, NULL AS payUnits, NULL AS payRate, 
	   NULL AS payAmount, NULL AS timecardHeaderId, 0AS isAdjustment, NULL AS batchStatus, null, COUNT(*) AS totalCount, ''02-Totals'' AS detailType FROM #tmp_pre_results WHERE 1 = 1'+ @P_Filter;
        EXECUTE sp_executesql @Sql;


		SELECT * FROM #tmp_results ORDER BY id
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END 





GO


