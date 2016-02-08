DROP PROCEDURE [CapsPay].[usp_get_timecard_list]

GO

SET ANSI_NULLS ON

GO

SET QUOTED_IDENTIFIER ON

GO

CREATE PROCEDURE [CapsPay].[usp_get_timecard_list] (@p_batch_id       BIGINT,
                                                    @p_Last_Name      VARCHAR(45),
                                                    @p_show_flagged   BIT,
                                                    @p_show_errors    BIT,
                                                    @p_show_notes     BIT,
                                                    @p_order_by       VARCHAR(100),
                                                    @p_is_client_user BIT,
                                                    @p_PageOffset     SMALLINT,
                                                    @p_PageLimit      SMALLINT)
AS
    SET NOCOUNT ON
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

  BEGIN
      DECLARE @sql NVARCHAR(4000);

      WITH tcd_union_id(timecard_header_id, union_local_id)
           AS (SELECT DISTINCT
                      tcd.timecard_header_id,
                      tcd.union_local_id
               FROM   CapsPay.tc_timecard_day tcd
               JOIN   CapsPay.tc_timecard_header itch ON itch.timecard_header_id = tcd.timecard_header_id
                                                         AND itch.batch_id = @p_batch_id
                                                         AND itch.is_deleted = 0
               WHERE  tcd.is_deleted = 0),
           tc_unions(timecard_header_id, unions)
           AS (SELECT DISTINCT
                      tcdu.timecard_header_id,
                      STUFF((SELECT DISTINCT
                                    concat(',', un.union_id)
                             FROM   tcd_union_id itcdu
                             JOIN   CapsPay.ax_union_local un ON itcdu.union_local_id = un.union_local_id
                             WHERE  itcdu.timecard_header_id = tcdu.timecard_header_id
                             FOR XML PATH('')), 1, 1, '') AS unions
               FROM   tcd_union_id tcdu),
           tc_occ_code(timecard_header_id, occ_code)
           AS (SELECT DISTINCT
                      tch.timecard_header_id,
                      STUFF((SELECT     DISTINCT
                                        concat(',', iif(sched_occ.is_active = 1, sched_occ.occ_code, NULL))
                             FROM       CapsPay.em_occupation occ
                             INNER JOIN CapsPay.hg_schedule_occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
                             WHERE      occ.occupation_id = tch.occupation_id
                                        AND occ.is_deleted = 0
                             FOR XML PATH('')), 1, 1, '') AS occ_codes
               FROM   CapsPay.tc_timecard_header tch),
           tc_occ_desc(timecard_header_id, occ_desc)
           AS (SELECT DISTINCT
                      tch.timecard_header_id,
                      STUFF((SELECT     DISTINCT
                                        concat(',', iif(sched_occ.is_active = 1, sched_occ.[description], NULL))
                             FROM       CapsPay.em_occupation occ
                             INNER JOIN CapsPay.hg_schedule_occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
                             WHERE      occ.occupation_id = tch.occupation_id
                                        AND occ.is_deleted = 0
                             FOR XML PATH('')), 1, 1, '') AS occ_desc
               FROM   CapsPay.tc_timecard_header tch),
           tc_notes(timecard_header_id, nt_count)
           AS (SELECT parent_key AS Timecard_Header_Id,
                      COUNT(*) AS notes
               FROM   CapsPay.su_text txt
               JOIN   CapsPay.tc_timecard_header tch ON tch.timecard_header_id = txt.parent_key
                                                        AND txt.parent_table = 'TCH'
                                                        AND tch.batch_id = @p_batch_id
               WHERE  txt.is_deleted = 0
                      AND txt.comment IS NOT NULL
                      AND txt.comment <> ''
               GROUP  BY
                txt.parent_key)
      --------------------------------------------------------------------------------------
      SELECT          DISTINCT
                      cl_emp.last_name AS lastName,
                      cl_emp.first_name AS firstName,
                      cl_emp.ssn AS ssn,
                      isnull(tch.start_of_week, pb.work_start_date) AS startOfWeek,
                      isnull(tc_occ_code.occ_code, '***') AS occupationCode,
                      isnull(tc_occ_desc.occ_desc, '***') AS jobTitle,
                      isnull(tch.total_gross, 0)
                      + isnull(tch.total_expenses, 0)
                      + isnull(tch.total_otherpay, 0) AS totalGross,
                      isnull(tch.estimated_gross, 0) AS estimatedGross,
                      isnull(tc_tp.timecard_type, '') AS timecardType,
                      isnull(prev_tc_tp.timecard_type, '') AS previousTimecardType,
                      tch.batch_id AS batchId,
                      tch.project_employee_id AS projectEmployeeId,
                      tch.occupation_id AS projectEmployeeOccupationId,
                      tch.timecard_header_id AS timecardHeaderId,
                      tch.is_deleted AS deleted,
                      tch.update_count AS updateCount,
                      tch.updated_by AS updateUser,
                      tch.is_flagged AS isFlagged,
                      tch.check_memo AS checkMemo,
                      iif(@p_is_client_user = 0, NULL, isnull(tch_adj_from.batch_id, '')) AS batchAdjustedFrom,
                      iif(@p_is_client_user = 0, NULL, isnull(tch.batch_id, '')) AS batchAdjustedTo,
                      iif(@p_is_client_user = 0, NULL, isnull(tc_n.nt_count, 0)) AS notes,
                      iif(@p_is_client_user = 0, NULL, isnull(emp.eor_employee_id, '')) AS eorEmployeeId,
                      iif(@p_is_client_user = 0, NULL, isnull(emp.pay_frequency, '')) AS payFrequency,
                      iif(@p_is_client_user = 0, NULL, CASE
                                                          WHEN isnull(emp.pay_frequency, '') = 'W' THEN
                                                            isnull(tch.work_period_w, 0)
                                                          WHEN isnull(emp.pay_frequency, '') = 'BW' THEN
                                                            isnull(tch.work_period_bw, 0)
                                                          WHEN isnull(emp.pay_frequency, '') = 'M' THEN
                                                            isnull(tch.work_period_m, 0)
                                                          WHEN isnull(emp.pay_frequency, '') = 'SM' THEN
                                                            isnull(tch.work_period_sm, 0)
                                                          WHEN isnull(emp.pay_frequency, '') = 'D' THEN
                                                            isnull(tch.work_period_d, 0)
                                                          WHEN isnull(emp.pay_frequency, '') = 'Q' THEN
                                                            isnull(tch.work_period_q, 0)
                                                          WHEN isnull(emp.pay_frequency, '') = 'A' THEN
                                                            isnull(tch.work_period_a, 0)
                                                          WHEN isnull(emp.pay_frequency, '') = 'SA' THEN
                                                            isnull(tch.work_period_sa, 0)
                                                          ELSE
                                                            0
                                                        END) AS workPeriod,
                      iif(pb.is_internal_use = 0, NULL, tch_adj.adjustment_type) AS adjustmentType,
                      iif(pb.is_internal_use = 0, NULL, tch_adj.void_type) AS voidType,
                      tc_u.unions AS unions
      INTO            #tc_list
      FROM            CapsPay.tc_timecard_header tch
      INNER JOIN      CapsPay.em_project_employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                              AND proj_emp.is_deleted = 0
      INNER JOIN      CapsPay.em_employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                    AND cl_emp.is_deleted = 0
      INNER JOIN      CapsPay.pa_batch pb ON pb.batch_id = tch.batch_id
                                             AND pb.is_deleted = 0
      LEFT OUTER JOIN CapsPay.tc_timecard_header tch_adj_from ON tch_adj_from.timecard_header_id = tch.timecard_header_adjustment_id
                                                                 AND tch_adj_from.is_deleted = 0
      LEFT OUTER JOIN CapsPay.tc_timecard_header_adjustment tch_adj ON tch_adj.timecard_header_adjustment_id = tch.timecard_header_id
                                                                       AND tch_adj.is_deleted = 0
      LEFT OUTER JOIN CapsPay.eo_eor_employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                     AND emp.is_deleted = 0
      LEFT OUTER JOIN CapsPay.eo_eor_employee_master emp_master ON emp_master.eor_employee_master_id = emp_master.eor_employee_master_id
                                                                   AND emp_master.is_deleted = 0
                                                                   AND emp_master.[status] = 'A'
      LEFT OUTER JOIN capspay.tc_timecard_type tc_tp ON tc_tp.timecard_type_id = tch.timecard_type_id
                                                        AND tc_tp.is_deleted = 0
      LEFT OUTER JOIN capspay.tc_timecard_type prev_tc_tp ON prev_tc_tp.timecard_type_id = tch.prev_timecard_type_id
                                                             AND tc_tp.is_deleted = 0
      LEFT OUTER JOIN tc_notes tc_n ON tc_n.timecard_header_id = tch.timecard_header_id
      LEFT OUTER JOIN tc_unions tc_u ON tc_u.timecard_header_id = tch.timecard_header_id
      LEFT OUTER JOIN tc_occ_code ON tc_occ_code.timecard_header_id = tch.timecard_header_id
      LEFT OUTER JOIN tc_occ_desc ON tc_occ_desc.timecard_header_id = tch.timecard_header_id
      WHERE           tch.batch_id = @p_batch_id
                      AND (@p_Last_Name IS NULL
                            OR cl_emp.last_name LIKE '%' + @p_Last_Name + '%')
                      AND tch.is_deleted = 0
                      AND (@p_show_notes IS NULL
                            OR (@p_show_notes = 1
                                AND tc_n.nt_count >= 1))
                      AND (@p_show_errors IS NULL
                            OR tch.is_calc_error = @p_show_errors)
                      AND (@p_show_flagged IS NULL
                            OR tch.is_flagged = @p_show_flagged)
                      AND (@p_is_client_user = 0 OR @p_is_client_user IS NULL
                            OR pb.is_internal_use <> @p_is_client_user)

      SET @p_order_by = isnull(@p_order_by, 'timecardHeaderId')
      SET @sql = 'Select * From #tc_list ORDER BY '
                 + @p_order_by + ' OFFSET '
                 + CONVERT(VARCHAR, @p_PageOffset)
                 + ' ROWS FETCH NEXT '
                 + CONVERT(VARCHAR, @p_PageLimit)
                 + ' ROWS ONLY'

      EXEC sp_executesql
        @sql
  END

GO 
