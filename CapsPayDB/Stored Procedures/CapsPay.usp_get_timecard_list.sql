SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[usp_get_timecard_list] (@P_Batch_Id       BIGINT,
                                                    @P_Last_Name      VARCHAR(45),
                                                    @P_Show_Flagged   BIT,
                                                    @P_Show_Errors    BIT,
                                                    @P_Show_Notes     BIT,
                                                    @P_Order_By       VARCHAR(100),
                                                    @P_Is_Client_User BIT,
                                                    @P_Pageoffset     SMALLINT,
                                                    @P_Pagelimit      SMALLINT,
													@P_Filter_Param VARCHAR(200))
AS
    SET Nocount ON
    SET TRANSACTION Isolation Level READ Uncommitted

  BEGIN
      DECLARE @Sql NVARCHAR(4000);
	  Declare @payroll_source varchar(100);

	  drop table if exists #tmp_scale_rate_exists;
	  drop table if exists #tmp_eff_scale_rate_msg;
	  drop table if exists #tc_list;
	  drop table if exists #tmp_results;
	  
	  Select @payroll_source=Payroll_Soruce_Id
	  From capspay.pa_batch
	  Where batch_id=@P_Batch_Id
	  and is_deleted=0

	  Create table #tc_list
	 (lastName varchar(100) null,
      firstName varchar(100) null,
      ssn varchar(20) null,
      startOfWeek date null,
      occupationCode varchar(100),
      jobTitle varchar(500),
      totalGross decimal(32,6) null,
      estimatedGross decimal(32,6) null,
      timecardType varchar(20) null,
      previousTimecardType varchar(20) null,
      batchId bigint,
      projectEmployeeId int null,
      occupationId int null,
      timecardHeaderId bigint,
      deleted int,
      updateCount int null,
      updateUser int null,
      isFlagged int null,
      checkMemo varchar(1000) null,
      batchAdjustedFrom int null,
      batchAdjustedTo int null,
      notes int null,
      eorEmployeeId int null,
      payFrequency varchar(10) null,
      workPeriod varchar(100) null,
      adjustmentType varchar(20) null,
      voidType varchar(20) null,
      unions varchar(200) null,
      offsetRecordCount int null,
      batchType varchar(20),
      isChecksPrinted int null,
      batchStatus varchar(20) null,
      invoiceGroupId bigint null,
      isScaleRateExists int null,
	  effectiveScaleRateMessage varchar(1000) null,
      detail_type varchar(20),
	  clientEmployeeId int null,
	  workLocation varchar(50) null,
	  isDoNotReCalculateEmployerTaxes bit null,
	  isDoNotReCalculateEmployeeTaxes bit null,
	  isDoNotReCalculateWorkersComp bit null,
	  isDoNotReCalculateHandlingFees bit null,
	  isReduceFWT bit null,
	  isReduceSWT bit null,
	  isResidentAddress bit null,
	  isFederalStateW4s bit null,
	  isForceMTFRefund bit null,
	  isForceGarnRefund bit null,
	  adjustmentReason varchar(100) null,
	  isErrored int null,
	  payrollSourceId tinyint)

      --scale rate check for schedule occupation based on effective date
      SELECT     timecard_header_id,
                 MAX(scale_rate.effective_date) AS effective_date
      INTO       #tmp_scale_rate_exists
      FROM       Capspay.Hg_Scale_Rate scale_rate
      INNER JOIN (SELECT     DISTINCT
                             Tch.timecard_header_id,
                             occ.schedule_occupation_id AS Schedule_occupation_id,
					    tch.Start_Of_Week
                  FROM       Capspay.Tc_Timecard_Header tch
                  INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                                                          AND occ.is_deleted = 0
                  WHERE      Tch.batch_id = @P_Batch_Id
                             AND Tch.is_deleted = 0
                             AND occ.schedule_occupation_id IS NOT NULL) AS Sched_occ ON Sched_occ.schedule_occupation_id = Scale_rate.schedule_occupation_id
                                                                                         AND Scale_rate.is_deleted = 0
      WHERE      Scale_rate.effective_date <= Start_Of_Week
      GROUP      BY
        Sched_occ.timecard_header_id;

      SELECT     tch.timecard_header_id,
                 concat('EFFECTIVE SCALE RATE NOT FOUND FOR CONTRACT - ', MAX(cont.contract_name), ', UNION - ', MAX(un.union_id), ', CONTRACT TYPE - ', MAX(cont_type.contract_type), ', SCHEDULE - ',
                 MAX(sched.schedule_name), ', OCC - ', MAX(sched_occ.occ_code)) AS eff_scale_rate_msg
			  INTO #tmp_eff_scale_rate_msg
      FROM       Capspay.Tc_Timecard_Header tch
      INNER JOIN Capspay.Hg_Contract cont ON cont.contract_id = tch.contract_id
                                             AND cont.is_deleted = 0
      INNER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                              AND un.is_deleted = 0
      INNER JOIN Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                       AND cont_type.is_deleted = 0
      INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                                              AND occ.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                             AND sched_occ.is_deleted = 0
      INNER JOIN Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                              AND sched.is_deleted = 0
      WHERE      tch.batch_id = @P_Batch_Id
      GROUP      BY
        tch.timecard_header_id;

      WITH Tcd_union_id(timecard_header_id, union_local_id)
           AS (SELECT    DISTINCT
                         itch.timecard_header_id,
                         isnull(tcg.union_local_id, itch.union_local_id) AS union_local_id
               FROM      Capspay.Tc_Timecard_Header itch
               LEFT JOIN Capspay.Tc_Timecard_Gross tcg ON itch.timecard_header_id = tcg.timecard_header_id
                                                          AND tcg.is_deleted = 0
               WHERE     itch.is_deleted = 0
                         AND itch.batch_id = @P_Batch_Id),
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
                      Tch.timecard_header_id,
                      Sched_occ.Occ_Code AS occ_desc
               FROM   Capspay.Tc_Timecard_Header tch
			INNER JOIN  Capspay.Em_Occupation Occ ON Occ.occupation_id = tch.Occupation_Id
                                                                     AND Occ.is_deleted = 0
			INNER JOIN Capspay.Hg_Schedule_Occupation Sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                    AND Sched_occ.is_deleted = 0
               WHERE  tch.is_deleted = 0
                      AND Tch.batch_id = @P_Batch_Id),
           Tc_occ_desc(timecard_header_id, occ_desc)
           AS (SELECT DISTINCT
                      tch.timecard_header_id,
                      Sched_occ.Description AS occ_desc
               FROM   Capspay.Tc_Timecard_Header tch
			INNER JOIN  Capspay.Em_Occupation Occ ON Occ.occupation_id = tch.Occupation_Id
                                                                     AND Occ.is_deleted = 0
			INNER JOIN Capspay.Hg_Schedule_Occupation Sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                                    AND Sched_occ.is_deleted = 0
               WHERE  tch.is_deleted = 0
                      AND tch.batch_id = @P_Batch_Id),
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
                txt.parent_key),
           Tc_work_loc(timecard_header_id, work_loc)
           AS (SELECT DISTINCT
                      tch.timecard_header_id,
                      loc.Loc_Code AS work_loc
               FROM   Capspay.Tc_Timecard_Header tch
			JOIN CapsPay.Su_Location loc ON loc.Location_Id = tch.Location_Id AND loc.Is_Deleted=0
               WHERE  tch.is_deleted = 0
                      AND tch.batch_id = @P_Batch_Id)
      --------------------------------------------------------------------------------------
	 
	 insert into #tc_list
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
                      isnull(tc_type.timecard_type, '') AS timecardType,
                      isnull(prev_tc_type.timecard_type, '') AS previousTimecardType,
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
                      iif(@P_Is_Client_User = 1, NULL, isnull(tch_adj_to.batch_id, '')) AS batchAdjustedTo,
                      iif(@P_Is_Client_User = 1, NULL, isnull(tc_n.nt_count, 0)) AS notes,
                      iif(@P_Is_Client_User = 1, NULL, isnull(tch.eor_employee_id, '')) AS eorEmployeeId,
                      iif(@P_Is_Client_User = 1, NULL, COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '')) AS payFrequency,
                      iif(@P_Is_Client_User = 1, NULL, CASE
                                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'W' THEN
                                                           isnull(tch.work_period_w, 0)
                                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'BW' THEN
                                                           isnull(tch.work_period_bw, 0)
                                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'M' THEN
                                                           isnull(tch.work_period_m, 0)
                                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'SM' THEN
                                                           isnull(tch.work_period_sm, 0)
                                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'D' THEN
                                                           isnull(tch.work_period_d, 0)
                                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'Q' THEN
                                                           isnull(tch.work_period_q, 0)
                                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'A' THEN
                                                           isnull(tch.work_period_a, 0)
                                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'SA' THEN
                                                           isnull(tch.work_period_sa, 0)
                                                         ELSE
                                                           0
                                                       END) AS workPeriod,
                      iif(@P_Is_Client_User = 1, NULL, tch_adj.adjustment_type) AS adjustmentType,
                      iif(@P_Is_Client_User = 1, NULL, tch_adj.void_type) AS voidType,
                      tc_u.unions AS unions,
                      NULL AS offsetRecordCount,
                      pb.batch_type AS batchType,
                      ig.is_checks_printed AS isChecksPrinted,
                      CASE
                        WHEN @P_Is_Client_User = 1
                             AND pb.is_rxd_from_client = 1
                             AND pb.batch_status = 'Open' THEN
                          'Submitted'
                        WHEN ig.is_finalized IS NULL THEN
                          pb.batch_status
                        WHEN ig.is_finalized = 0 THEN
                          'Pre-Invoiced'
                        WHEN ig.is_sent_to_accounting = 1 THEN
                          'Sent to GL'
                        WHEN ig.is_check_numbers_assigned = 1 THEN
                          'Invoiced-cp'
                        WHEN ig.is_finalized = 1 THEN
                          'Invoiced'
                        ELSE
                          ig.status
                      END AS batchStatus,
                      ig.invoice_group_id AS invoiceGroupId,
                      IIF(ISNULL(pb.Batch_Status,'') NOT IN ('Open','InReview','Submitted'),1,IIF(#tmp_Scale_Rate_Exists.timecard_header_id IS NULL, 0, 1)) AS isScaleRateExists,
				  IIF(ISNULL(pb.Batch_Status,'') NOT IN ('Open','InReview','Submitted'),NULL,#tmp_eff_scale_rate_msg.eff_scale_rate_msg) AS effectiveScaleRateMessage,
                      '01-details' AS detail_type,
				  cl_emp.Employee_Id AS clientEmployeeId,
				  Tc_work_loc.work_loc AS workLocation,
				  ISNULL(tch_adj.Is_Do_Not_ReCalculate_Employer_Taxes,0) AS isDoNotReCalculateEmployerTaxes,
				  ISNULL(tch_adj.Is_Do_Not_ReCalculate_Employee_Taxes,0) AS isDoNotReCalculateEmployeeTaxes,
				  ISNULL(tch_adj.Is_Do_Not_ReCalculate_Workers_Comp,0) AS isDoNotReCalculateWorkersComp,
				  ISNULL(tch_adj.Is_Do_Not_ReCalculate_Handling_Fees,0) AS isDoNotReCalculateHandlingFees,
				  ISNULL(tch.is_reduce_fwt_to_avoid_recoup,0)  AS isReduceFWT,
				  ISNULL(tch.is_reduce_swt_to_avoid_recoup, 0) AS isReduceSWT,
				  ISNULL(tch_adj.Is_Adjust_Orig_Geocode, 0) AS isResidentAddress,
				  ISNULL(tch_adj.Is_Adjust_Orig_Fed_State_W4, 0) AS isFederalStateW4s,
				  ISNULL(tch_adj.Is_Force_Mtf_Refund, 0) AS isForceMTFRefund,
				  ISNULL(tch_adj.Is_Force_Garnishments_Refund,0) AS isForceGarnRefund,
				  ISNULL(tch_adj.Adjustment_Reason,'') AS adjustmentReason,
				  ISNULL(tch.is_calc_error,0) AS isErrored,
				  ISNULL(pb.Payroll_Soruce_Id,0) as payrollSourceId
      --INTO            #tc_list
      FROM            Capspay.Tc_Timecard_Header tch
      INNER JOIN CapsPay.Em_Project_Employee proj_emp ON proj_emp.Project_Employee_Id = tch.Project_Employee_Id AND proj_emp.Is_Deleted=0
	  INNER JOIN CapsPay.Em_Employee cl_emp ON cl_emp.Employee_Id = proj_emp.Employee_Id AND cl_emp.Is_Deleted=0
      INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                             AND pb.is_deleted = 0
	  INNER JOIN  Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_Timecard_Header tch_adj_from ON tch_adj_from.timecard_header_id = tch.timecard_header_adjusted_from_id
                                                                 AND tch_adj_from.is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_Timecard_Header tch_adj_to ON tch_adj_to.Timecard_Header_Adjusted_From_Id = tch.Timecard_Header_Id
                                                                 AND tch_adj_to.is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tch_adj ON tch_adj.timecard_header_id = tch.timecard_header_id
                                                                       AND tch_adj.is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                     AND emp.is_deleted = 0
                                                     AND emp.[status] = 'A'
      LEFT OUTER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                AND inv.is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_Timecard_Type prev_tc_type ON prev_tc_type.timecard_type_id = tch.Prev_Timecard_Type_Id
                                                               AND prev_tc_type.is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_Timecard_Type tc_type ON tc_type.timecard_type_id = tch.timecard_type_id
                                                          AND tc_type.is_deleted = 0
      LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = Inv.invoice_group_id
                                                     AND ig.is_deleted = 0
      LEFT OUTER JOIN Tc_notes tc_n ON tc_n.timecard_header_id = tch.timecard_header_id
      LEFT OUTER JOIN Tc_unions tc_u ON tc_u.timecard_header_id = tch.timecard_header_id
      LEFT OUTER JOIN Tc_occ_code ON Tc_occ_code.timecard_header_id = tch.timecard_header_id
      LEFT OUTER JOIN Tc_occ_desc ON Tc_occ_desc.timecard_header_id = tch.timecard_header_id
      LEFT OUTER JOIN #tmp_scale_rate_exists ON #tmp_Scale_Rate_Exists.timecard_header_id = tch.timecard_header_id
	 LEFT OUTER JOIN #tmp_eff_scale_rate_msg ON #tmp_eff_scale_rate_msg.timecard_header_id = tch.timecard_header_id
      LEFT OUTER JOIN Tc_work_loc ON Tc_work_loc.timecard_header_id = tch.Timecard_Header_Id
	 WHERE           tch.batch_id = @P_Batch_Id
                      AND (@P_Last_Name IS NULL
                            OR cl_emp.Last_Name LIKE '%' + @P_Last_Name + '%')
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
					  AND (@P_Is_Client_User = 0 
							OR (@P_Is_Client_User = 1 AND (tc_type.Timecard_Type_Id != 5)))
							and IIF(@payroll_source=10 and ISNULL(tch.is_calc_error,0)=0,1,IIF(@payroll_source!=10,1,0))=1
Insert INTO            #tc_list
SELECT          DISTINCT
                      ISNULL(cl_emp.last_name,'') AS lastName,
                      ISNULL(cl_emp.first_name,'') AS firstName,
                      ISNULL(cl_emp.ssn,'') AS ssn,
                      isnull(tch.start_of_week, pb.work_start_date) AS startOfWeek,
                      --isnull(Tc_occ_code.occ_code, '***') AS occupationCode,
					  '***' AS occupationCode,
                      '***' AS jobTitle,
                      isnull(tch.total_gross, 0)
                      + isnull(tch.total_expenses, 0)
                      + isnull(tch.total_otherpay, 0) AS totalGross,
                      isnull(tch.estimated_gross, 0) AS estimatedGross,
                      isnull(tc_type.timecard_type, '') AS timecardType,
                      isnull(prev_tc_type.timecard_type, '') AS previousTimecardType,
                      tch.batch_id AS batchId,
                      ISNULL(tch.project_employee_id,0) AS projectEmployeeId,
                      ISNULL(tch.occupation_id,0) AS occupationId,
                      tch.timecard_header_id AS timecardHeaderId,
                      tch.is_deleted AS deleted,
                      tch.update_count AS updateCount,
                      tch.updated_by AS updateUser,
                      tch.is_flagged AS isFlagged,
                      ISNULL(tch.check_memo,'') AS checkMemo,
                      iif(@P_Is_Client_User = 1, NULL, isnull(tch_adj_from.batch_id, '')) AS batchAdjustedFrom,
                      iif(@P_Is_Client_User = 1, NULL, isnull(tch_adj_to.batch_id, '')) AS batchAdjustedTo,
                      iif(@P_Is_Client_User = 1, NULL, isnull(null, 0)) AS notes,
                      iif(@P_Is_Client_User = 1, NULL, isnull(tch.eor_employee_id, '')) AS eorEmployeeId,
                      iif(@P_Is_Client_User = 1, NULL, COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '')) AS payFrequency,
                      iif(@P_Is_Client_User = 1, NULL, CASE
                                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'W' THEN
                                                           isnull(tch.work_period_w, 0)
                                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'BW' THEN
                                                           isnull(tch.work_period_bw, 0)
                                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'M' THEN
                                                           isnull(tch.work_period_m, 0)
                                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'SM' THEN
                                                           isnull(tch.work_period_sm, 0)
                                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'D' THEN
                                                           isnull(tch.work_period_d, 0)
                                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'Q' THEN
                                                           isnull(tch.work_period_q, 0)
                                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'A' THEN
                                                           isnull(tch.work_period_a, 0)
                                                         WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, '') = 'SA' THEN
                                                           isnull(tch.work_period_sa, 0)
                                                         ELSE
                                                           0
                                                       END) AS workPeriod,
                      iif(@P_Is_Client_User = 1, NULL, IIF(tch_adj.adjustment_type is null,'',tch_adj.adjustment_type)) AS adjustmentType,
                      iif(@P_Is_Client_User = 1, NULL, IIF(tch_adj.void_type is null,'',tch_adj.void_type)) AS voidType,
                      '' AS unions,
                      0 AS offsetRecordCount,
                      pb.batch_type AS batchType,
                      0 AS isChecksPrinted,
                      CASE
                        WHEN @P_Is_Client_User = 1
                             AND pb.is_rxd_from_client = 1
                             AND pb.batch_status = 'Open' THEN
                          'Submitted'
                        WHEN ig.is_finalized IS NULL THEN
                          pb.batch_status
                        WHEN ig.is_finalized = 0 THEN
                          'Pre-Invoiced'
                        WHEN ig.is_sent_to_accounting = 1 THEN
                          'Sent to GL'
                        WHEN ig.is_check_numbers_assigned = 1 THEN
                          'Invoiced-cp'
                        WHEN ig.is_finalized = 1 THEN
                          'Invoiced'
                        ELSE
                          ig.status
                      END AS batchStatus,
                      0 AS invoiceGroupId,
                      IIF(ISNULL(pb.Batch_Status,'') NOT IN ('Open','InReview','Submitted'),1,IIF(#tmp_Scale_Rate_Exists.timecard_header_id IS NULL, 0, 1)) AS isScaleRateExists,
				  IIF(ISNULL(pb.Batch_Status,'') NOT IN ('Open','InReview','Submitted'),NULL,IIF(#tmp_eff_scale_rate_msg.eff_scale_rate_msg is null,'',#tmp_eff_scale_rate_msg.eff_scale_rate_msg)) AS effectiveScaleRateMessage,
                      '01-details' AS detail_type,
				  ISNULL(cl_emp.Employee_Id,0) AS clientEmployeeId,
				  '' AS workLocation,
				  ISNULL(tch_adj.Is_Do_Not_ReCalculate_Employer_Taxes,0) AS isDoNotReCalculateEmployerTaxes,
				  ISNULL(tch_adj.Is_Do_Not_ReCalculate_Employee_Taxes,0) AS isDoNotReCalculateEmployeeTaxes,
				  ISNULL(tch_adj.Is_Do_Not_ReCalculate_Workers_Comp,0) AS isDoNotReCalculateWorkersComp,
				  ISNULL(tch_adj.Is_Do_Not_ReCalculate_Handling_Fees,0) AS isDoNotReCalculateHandlingFees,
				  ISNULL(tch.is_reduce_fwt_to_avoid_recoup,0)  AS isReduceFWT,
				  ISNULL(tch.is_reduce_swt_to_avoid_recoup, 0) AS isReduceSWT,
				  ISNULL(tch_adj.Is_Adjust_Orig_Geocode, 0) AS isResidentAddress,
				  ISNULL(tch_adj.Is_Adjust_Orig_Fed_State_W4, 0) AS isFederalStateW4s,
				  ISNULL(tch_adj.Is_Force_Mtf_Refund, 0) AS isForceMTFRefund,
				  ISNULL(tch_adj.Is_Force_Garnishments_Refund,0) AS isForceGarnRefund,
				  ISNULL(tch_adj.Adjustment_Reason,'') AS adjustmentReason,
				  ISNULL(tch.is_calc_error,0) AS isErrored,
				  ISNULL(pb.Payroll_Soruce_Id,0) as payrollSourceId     
      FROM            Capspay.Tc_Timecard_Header tch
      LEFT JOIN CapsPay.Em_Project_Employee proj_emp ON proj_emp.Project_Employee_Id = tch.Project_Employee_Id AND proj_emp.Is_Deleted=0
	  LEFT JOIN CapsPay.Em_Employee cl_emp ON cl_emp.Employee_Id = proj_emp.Employee_Id AND cl_emp.Is_Deleted=0
      INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                             AND pb.is_deleted = 0
	  INNER JOIN  Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_Timecard_Header tch_adj_from ON tch_adj_from.timecard_header_id = tch.timecard_header_adjusted_from_id
                                                                 AND tch_adj_from.is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_Timecard_Header tch_adj_to ON tch_adj_to.Timecard_Header_Adjusted_From_Id = tch.Timecard_Header_Id
                                                                 AND tch_adj_to.is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tch_adj ON tch_adj.timecard_header_id = tch.timecard_header_id
                                                                       AND tch_adj.is_deleted = 0
      LEFT OUTER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                     AND emp.is_deleted = 0
                                                     AND emp.[status] = 'A'
      LEFT OUTER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                AND inv.is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_Timecard_Type prev_tc_type ON prev_tc_type.timecard_type_id = tch.Prev_Timecard_Type_Id
                                                               AND prev_tc_type.is_deleted = 0
      LEFT OUTER JOIN Capspay.Tc_Timecard_Type tc_type ON tc_type.timecard_type_id = tch.timecard_type_id
                                                          AND tc_type.is_deleted = 0
      LEFT OUTER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = Inv.invoice_group_id
                                                     AND ig.is_deleted = 0
      --LEFT OUTER JOIN Tc_notes tc_n ON tc_n.timecard_header_id = tch.timecard_header_id
      --LEFT OUTER JOIN Tc_unions tc_u ON tc_u.timecard_header_id = tch.timecard_header_id
      --LEFT OUTER JOIN Tc_occ_code ON Tc_occ_code.timecard_header_id = tch.timecard_header_id
      --LEFT OUTER JOIN Tc_occ_desc ON Tc_occ_desc.timecard_header_id = tch.timecard_header_id
      LEFT OUTER JOIN #tmp_scale_rate_exists ON #tmp_Scale_Rate_Exists.timecard_header_id = tch.timecard_header_id
	 LEFT OUTER JOIN #tmp_eff_scale_rate_msg ON #tmp_eff_scale_rate_msg.timecard_header_id = tch.timecard_header_id
      --LEFT OUTER JOIN Tc_work_loc ON Tc_work_loc.timecard_header_id = tch.Timecard_Header_Id
	 WHERE           tch.batch_id = @P_Batch_Id
	 and @payroll_source=10 
	 AND ISNULL(tch.is_calc_error,0)=1
                      AND (@P_Last_Name IS NULL OR @P_Last_Name ='%'
                            OR cl_emp.Last_Name LIKE '%' + @P_Last_Name + '%')
                      AND tch.is_deleted = 0
                      --AND (@P_Show_Notes IS NULL
                      --      OR (@P_Show_Notes = 1
                      --          AND tc_n.nt_count >= 1))
                      AND (@P_Show_Errors IS NULL
                            OR tch.is_calc_error = @P_Show_Errors)
                      AND (@P_Show_Flagged IS NULL
                            OR tch.is_flagged = @P_Show_Flagged)
                      AND (@P_Is_Client_User = 0
                            OR @P_Is_Client_User IS NULL
                            OR pb.is_internal_use <> @P_Is_Client_User)
					  AND (@P_Is_Client_User = 0 
							OR (@P_Is_Client_User = 1 AND (tc_type.Timecard_Type_Id != 5)))

      SELECT TOP 0 *
      INTO   #tmp_results
      FROM   #tc_list

      ALTER TABLE #tmp_results
        ADD id INT IDENTITY



      SET @Sql = 'INSERT INTO #tmp_results Select * From #tc_list Where 1=1 '+ @P_Filter_Param+' ORDER BY '
                 + isnull(@P_Order_By, 'timecardHeaderId')
                 + ' OFFSET ' + CONVERT(VARCHAR, @P_Pageoffset)
                 + ' ROWS FETCH NEXT '
                 + CONVERT(VARCHAR, @P_Pagelimit)
                 + ' ROWS ONLY'
				 print @Sql;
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
             0 AS isChecksPrinted,
             '' AS batchStatus,
             '' AS invoiceGroupId,
             0 AS isScaleRateExists,
		   '' AS effectiveScaleRateMessage,
             '02-Totals' AS detail_type,
		   0 AS clientEmployeeId,
		   '' AS workLocation,
		   0 AS isDoNotReCalculateEmployerTaxes,
		   0 AS isDoNotReCalculateEmployeeTaxes,
		   0 AS isDoNotReCalculateWorkersComp,
		   0 AS isDoNotReCalculateHandlingFees,
		   0 AS isReduceFWT,
		   0 AS isReduceSWT,
		   0 AS isResidentAddress,
		   0 AS isFederalStateW4s,
		   0 AS isForceMTFRefund,
		   0 AS isForceGarnRefund,
		   '' AS adjustmentReason,
		   0 AS isErrored,
		   0 as payrollSourceId
      FROM   #tc_list

      SELECT *
      FROM   #tmp_results
      ORDER  BY
        id
  END


GO


