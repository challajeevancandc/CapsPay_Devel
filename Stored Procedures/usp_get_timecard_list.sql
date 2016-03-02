DROP PROCEDURE [CapsPay].[usp_get_timecard_list]

Go

SET Ansi_nulls ON

Go

SET Quoted_identifier ON

Go

CREATE PROCEDURE [CapsPay].[usp_get_timecard_list] (@P_Batch_Id       BIGINT,
                                                    @P_Last_Name      VARCHAR(45),
                                                    @P_Show_Flagged   BIT,
                                                    @P_Show_Errors    BIT,
                                                    @P_Show_Notes     BIT,
                                                    @P_Order_By       VARCHAR(100),
                                                    @P_Is_Client_User BIT,
                                                    @P_Pageoffset     SMALLINT,
                                                    @P_Pagelimit      SMALLINT)
AS
    SET Nocount ON
    SET TRANSACTION Isolation Level READ Uncommitted

  BEGIN
      DECLARE @Sql NVARCHAR(4000);

      WITH Tcd_union_id(timecard_header_id, union_local_id)
           AS (SELECT DISTINCT
                      tcd.timecard_header_id,
                      tcd.union_local_id
               FROM   Capspay.Tc_Timecard_Day tcd
               JOIN   Capspay.Tc_Timecard_Header itch ON itch.timecard_header_id = tcd.timecard_header_id
                                                         AND itch.batch_id = @P_Batch_Id
                                                         AND itch.is_deleted = 0
               WHERE  tcd.is_deleted = 0),
           Tc_unions(timecard_header_id, unions)
           AS (SELECT DISTINCT
                      tcdu.timecard_header_id,
                      STUFF((SELECT DISTINCT
                                    concat(',', un.union_id)
                             FROM   Tcd_union_id itcdu
                             JOIN   Capspay.Ax_Union_Local un ON itcdu.union_local_id = un.union_local_id
                             WHERE  itcdu.timecard_header_id = tcdu.timecard_header_id
                             FOR Xml Path('')), 1, 1, '') AS unions
               FROM   Tcd_union_id tcdu),
           Tc_occ_code(timecard_header_id, occ_code)
           AS (SELECT DISTINCT
                      tch.timecard_header_id,
                      STUFF((SELECT     DISTINCT
                                        concat(',', iif(sched_occ.is_active = 1, sched_occ.occ_code, NULL))
                             FROM       Capspay.Em_Occupation occ
                             INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
                             WHERE      occ.occupation_id = tch.occupation_id
                                        AND occ.is_deleted = 0
                             FOR Xml Path('')), 1, 1, '') AS occ_codes
               FROM   Capspay.Tc_Timecard_Header tch),
           Tc_occ_desc(timecard_header_id, occ_desc)
           AS (SELECT DISTINCT
                      tch.timecard_header_id,
                      STUFF((SELECT     DISTINCT
                                        concat(',', iif(sched_occ.is_active = 1, sched_occ.[description], NULL))
                             FROM       Capspay.Em_Occupation occ
                             INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                                    AND sched_occ.is_deleted = 0
                             WHERE      occ.occupation_id = tch.occupation_id
                                        AND occ.is_deleted = 0
                             FOR Xml Path('')), 1, 1, '') AS occ_desc
               FROM   Capspay.Tc_Timecard_Header tch),
           Tc_notes(timecard_header_id, nt_count)
           AS (SELECT parent_key AS Timecard_Header_Id,
                      COUNT(*) AS notes
               FROM   Capspay.Su_Text txt
               JOIN   Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = txt.parent_key
                                                        AND txt.parent_table = 'TCH'
                                                        AND tch.batch_id = @P_Batch_Id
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
                      isnull(Tc_occ_code.occ_code, '***') AS occupationCode,
                      isnull(Tc_occ_desc.occ_desc, '***') AS jobTitle,
                      isnull(tch.total_gross, 0)
                      + isnull(tch.total_expenses, 0)
                      + isnull(tch.total_otherpay, 0) AS totalGross,
                      isnull(tch.estimated_gross, 0) AS estimatedGross,
                      isnull(tc_tp.timecard_type, '') AS timecardType,
                      isnull(prev_tc_tp.timecard_type, '') AS previousTimecardType,
                      tch.batch_id AS batchId,
                      tch.project_employee_id AS projectEmployeeId,
                      tch.occupation_id AS occupationId,
                      tch.timecard_header_id AS timecardHeaderId,
                      tch.is_deleted AS deleted,
                      tch.update_count AS updateCount,
                      tch.updated_by AS updateUser,
                      tch.is_flagged AS isFlagged,
                      tch.check_memo AS checkMemo,
                      iif(@P_Is_Client_User = 1, NULL, isnull(tch_adj_from.batch_id, '')) AS batchAdjustedFrom,
                      iif(@P_Is_Client_User = 1, NULL, isnull(tch.batch_id, '')) AS batchAdjustedTo,
                      iif(@P_Is_Client_User = 1, NULL, isnull(tc_n.nt_count, 0)) AS notes,
                      iif(@P_Is_Client_User = 1, NULL, isnull(emp.eor_employee_id, '')) AS eorEmployeeId,
                      iif(@P_Is_Client_User = 1, NULL, isnull(emp.pay_frequency, '')) AS payFrequency,
                      iif(@P_Is_Client_User = 1, NULL, CASE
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
                      iif(@P_Is_Client_User = 1, NULL, tch_adj.adjustment_type) AS adjustmentType,
                      iif(@P_Is_Client_User = 1, NULL, tch_adj.void_type) AS voidType,
                      tc_u.unions AS unions,
                      NULL AS offsetRecordCount,
				      pb.Batch_Type AS batchType,
                      '01-details' AS detail_type
      INTO            #tc_list
      FROM            Capspay.Tc_Timecard_Header tch
      INNER JOIN      Capspay.Em_Project_Employee proj_emp ON proj_emp.project_employee_id = tch.project_employee_id
                                                              AND proj_emp.is_deleted = 0
      INNER JOIN      Capspay.Em_Employee cl_emp ON cl_emp.employee_id = proj_emp.employee_id
                                                    AND cl_emp.is_deleted = 0
      INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                             AND pb.is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_Timecard_Header tch_adj_from ON tch_adj_from.timecard_header_id = tch.timecard_header_adjusted_from_id
                                                                 AND tch_adj_from.is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tch_adj ON tch_adj.timecard_header_adjustment_id = tch.timecard_header_id
                                                                       AND tch_adj.is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                     AND emp.is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp_master.eor_employee_master_id
                                                                   AND emp_master.is_deleted = 0
                                                                   AND emp_master.[status] = 'A'
      LEFT OUTER JOIN Capspay.Tc_Timecard_Type tc_tp ON tc_tp.timecard_type_id = tch.timecard_type_id
                                                        AND tc_tp.is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_Timecard_Type prev_tc_tp ON prev_tc_tp.timecard_type_id = tch.prev_timecard_type_id
                                                             AND tc_tp.is_deleted = 0
      LEFT OUTER JOIN Tc_notes tc_n ON tc_n.timecard_header_id = tch.timecard_header_id
      LEFT OUTER JOIN Tc_unions tc_u ON tc_u.timecard_header_id = tch.timecard_header_id
      LEFT OUTER JOIN Tc_occ_code ON Tc_occ_code.timecard_header_id = tch.timecard_header_id
      LEFT OUTER JOIN Tc_occ_desc ON Tc_occ_desc.timecard_header_id = tch.timecard_header_id
      WHERE           tch.batch_id = @P_Batch_Id
                      AND (@P_Last_Name IS NULL
                            OR cl_emp.last_name LIKE '%' + @P_Last_Name + '%')
                      AND tch.is_deleted = 0
                      AND (@P_Show_Notes IS NULL
                            OR (@P_Show_Notes = 1
                                AND tc_n.nt_count >= 1))
                      AND (@P_Show_Errors IS NULL
                            OR tch.is_calc_error = @P_Show_Errors)
                      AND (@P_Show_Flagged IS NULL
                            OR tch.is_flagged = @P_Show_Flagged)
                      AND (@P_Is_Client_User = 0
                            OR @P_Is_Client_User IS NULL
                            OR pb.is_internal_use <> @P_Is_Client_User)

      SELECT TOP 0 *
      INTO   #tmp_results
      FROM   #tc_list

      ALTER TABLE #tmp_results
        ADD id INT IDENTITY

      SET @Sql = 'INSERT INTO #tmp_results Select * From #tc_list ORDER BY '
                 + isnull(@P_Order_By, 'timecardHeaderId')
                 + ' OFFSET ' + CONVERT(VARCHAR, @P_Pageoffset)
                 + ' ROWS FETCH NEXT '
                 + CONVERT(VARCHAR, @P_Pagelimit)
                 + ' ROWS ONLY'

      EXEC sp_executesql
        @Sql

      INSERT INTO #tmp_results
      SELECT '' AS lastName,
             '' AS firstName,
             '' AS ssn,
             '' AS startOfWeek,
             '' AS occupationCode,
             '' AS jobTitle,
             0.00 AS totalGross,
             0.00 AS estimatedGross,
             '' AS timecardType,
             '' AS previousTimecardType,
             '' AS batchId,
             '' AS projectEmployeeId,
             '' AS occupationId,
             '' AS timecardHeaderId,
             '' AS deleted,
             '' AS updateCount,
             '' AS updateUser,
             '' AS isFlagged,
             '' AS checkMemo,
             '' AS batchAdjustedFrom,
             '' AS batchAdjustedTo,
             '' AS notes,
             '' AS eorEmployeeId,
             '' AS payFrequency,
             '' AS workPeriod,
             '' AS adjustmentType,
             ''AS voidType,
             '' AS unions,
             COUNT(*) AS offsetRecordCount,
		     '' AS batchType,
             '02-Totals' AS detail_type
      FROM   #tc_list

      SELECT *
      FROM   #tmp_results
      ORDER  BY
        id
  END

Go 
