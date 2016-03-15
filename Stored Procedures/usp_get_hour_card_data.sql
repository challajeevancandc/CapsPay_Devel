DROP PROCEDURE CapsPay.usp_get_hour_card_data

GO

CREATE PROCEDURE CapsPay.usp_get_hour_card_data (@p_Timecard_header_Id BIGINT)
AS
  BEGIN
      SET TRAN ISOLATION LEVEL READ UNCOMMITTED;
--Gross
      SELECT          DISTINCT
                      tch.batch_id AS batchId,
                      pb.batch_type AS batchType,
                      tch.timecard_header_id AS timecardHeaderId,
                      tcd.timecard_day_id AS timecardDayId,
                      tcg.timecard_gross_id AS timecardGrossId,
                      null AS timecardExpenseId,
                      cont.contract_id AS contractId,
                      tcd.union_id AS unionId,
                      tcd.union_local_id AS unionLocalId,
                      tch.voucher_number AS voucherNumber,
                      loc.location_id AS locationId,
                      tcd.project_location_id AS projectLocationId,
                      tcg.client_prod_job_num_id AS clientProductionJobNumberId,
                      tcd.occupation_id AS occupationId,
                      tcg.schedule_occupation_id AS contractUnionScheduleOccupationId,
                      tcd.work_status AS workStatus,
                      sched_occ.occ_code AS occupationCode,
                      sched_occ.[description] AS occupationDescription,
                      tcg.g_calc_pay_rate AS payRate,
                      tcd.hourly_pay_rate AS hourlyPayRate,
                      tcd.hourly_ot_rate AS hourlyOTRate,
                      tcg.work_start_date AS workStartDate,
                      tcg.work_end_date AS workEndDate,
                      tch.rate_units AS rateUnits,
                      tcd.g_work_day_num AS [day],
                      tcg.work_state AS workState,
                      tcg.tk1_val AS tk1Value,
                      tcg.tk2_val AS tk2Value,
                      tcg.tk3_val AS tk3Value,
                      tcg.tk4_val AS tk4Value,
                      tcg.tk5_val AS tk5Value,
                      tcg.tk6_val AS tk6Value,
                      tcg.tk7_val AS tk7Value,
                      tcg.tk8_val AS tk8Value,
                      tcg.tk9_val AS tk9Value,
                      tcg.tk10_val AS tk10Value,
                      tcg.g_mult AS multiplier,
                      tcg.g_hours AS payUnits,
                      tcg.g_gross AS payAmount,
                      tcg.actual_work_hours AS actualWorkHours,
                      tcg.g_pension_hours AS pensionHours,
                      tcg.pay_type_id AS payTypeId,
                      tcg.is_multiple AS isMultiple,
                      tcg.is_usage AS isUsage,
                      tcg.scale AS scale,
                      tcg.is_vacationable AS isVacation,
                      tcg.is_holidayable AS isHoliday,
                      pt.is_misc AS isMisc,
                      tcg.is_taxable AS isTaxable,
                      tcg.is_compable AS isCompable,
                      tcg.is_pensionable AS isFringeable,
                      pt.is_commissionable AS isCommissionable,
                      pt.is_feesable AS isFeesable,
                      tcd.g_work_zone AS workZone,
                      tcd.g_is_on_prod AS isProduction,
                      tcg.work_div AS homeDivision,
                      tcg.work_dept AS workDepartment,
                      tcg.update_count AS updateCount,
                      tcg.updated_on AS updateDatetime,
                      tcg.updated_by AS updateUser,
                      pt.is_supplemental_pay AS isSupplementalPay,
                      tch.resident_geocode AS residentGeoCode,
                      tcg.is_override_pay_amount AS isPayAmountOverride,
                      tcg.pay_type AS payType,
                      pt.[description] AS payTypeDescription,
				  tcg.pay_type_code AS payTypeCode,
                      sched_occ.schedule_id AS contractUnionScheduleId,
                      sched.union_contract_id AS contractUnionId,
                      cont_type.contract_type AS contractType,
                      cpjn.[description] AS productionJobDescription,
                      tcg.is_hide_rate AS isHideRateOnAudit,
                      tcg.sick_time_hours AS sickTimeHours,
                      tcg.is_override_sick_time_hours AS isOverrideSickTimeHours,
				  CASE WHEN prod_job_num IS NULL THEN NULL 
				  ELSE CONCAT(cpjn.prod_job_num, ' : ', cpjn.description) END AS productionJobNumberDescription
      FROM            CapsPay.tc_timecard_header tch
      JOIN            CapsPay.tc_timecard_day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                     AND tcd.is_deleted = 0
      INNER JOIN      CapsPay.tc_timecard_gross tcg ON tcg.timecard_day_id = tcd.timecard_day_id
                                                       AND tcg.timecard_header_id = tch.timecard_header_id
                                                       AND tcg.is_deleted = 0
      LEFT OUTER JOIN CapsPay.su_location loc ON loc.location_id = tcd.location_id
                                                 AND loc.is_deleted = 0
      LEFT OUTER JOIN CapsPay.hg_schedule_occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, tcd.schedule_occupation_id)
      LEFT OUTER JOIN CapsPay.pr_pay_type pt ON pt.pay_type_id = tcg.pay_type_id
                                                AND pt.is_deleted = 0
      --LEFT OUTER JOIN CapsPay.tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
      --                                          AND tce.is_deleted = 0
      LEFT OUTER JOIN CapsPay.hg_contract cont ON cont.contract_id = tcd.contract_id
                                                  AND cont.is_deleted = 0
      LEFT OUTER JOIN CapsPay.pa_batch pb ON pb.batch_id = tch.batch_id
                                             AND pb.is_deleted = 0
      LEFT OUTER JOIN CapsPay.cl_client_prod_job_num cpjn ON cpjn.client_prod_job_num_id = tcg.client_prod_job_num_id
                                                             AND cpjn.is_deleted = 0
      LEFT OUTER JOIN CapsPay.hg_contract_type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                            AND cont_type.is_deleted = 0
      LEFT OUTER JOIN CapsPay.hg_schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                   AND sched.is_deleted = 0
      WHERE           tch.timecard_header_id = @p_Timecard_header_Id
                      AND tch.is_deleted = 0
      ORDER BY workStartDate,payTypeId
  END

GO 
