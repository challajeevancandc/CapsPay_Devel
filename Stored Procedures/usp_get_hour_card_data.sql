DROP PROCEDURE [CapsPay].[usp_get_hour_card_data]

Go

CREATE PROCEDURE [CapsPay].[usp_get_hour_card_data] (@P_Timecard_Header_Id BIGINT)
AS
  BEGIN
      SET TRAN Isolation Level READ Uncommitted;

      --Gross
      SELECT          DISTINCT
                      tch.batch_id AS batchId,
                      pb.batch_type AS batchType,
                      tch.timecard_header_id AS timecardHeaderId,
                      tcd.timecard_day_id AS timecardDayId,
                      tcg.timecard_gross_id AS timecardGrossId,
                      NULL AS timecardExpenseId,
                      cont.contract_id AS contractId,
                      COALESCE(aul.union_id, tcg.union_id) AS unionId,
                      COALESCE(aul.union_local_id, tcg.union_local_id) AS unionLocalId,
                      tch.voucher_number AS voucherNumber,
                      loc.location_id AS locationId,
                      isnull(tcg.project_location_id, tcd.project_location_id) AS projectLocationId,
                      tcg.client_prod_job_num_id AS clientProductionJobNumberId,
                      occ.occupation_id AS occupationId,
                      tcg.schedule_occupation_id AS contractUnionScheduleOccupationId,
                      isnull(tcg.work_status, tcd.work_status) AS workStatus,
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
                      COALESCE(tcg.pay_type + ' - ' + pt.[description], '') AS payTypeCodeDescription,
                      sched_occ.schedule_id AS contractUnionScheduleId,
                      sched.union_contract_id AS contractUnionId,
                      cont_type.contract_type AS contractType,
                      cpjn.[description] AS productionJobDescription,
                      tcg.is_hide_rate AS isHideRateOnAudit,
                      tcg.sick_time_hours AS sickTimeHours,
                      tcg.is_override_sick_time_hours AS isOverrideSickTimeHours,
                      CASE
                        WHEN prod_job_num IS NULL THEN
                          NULL
                        ELSE
                          concat(cpjn.prod_job_num, ' : ', cpjn.description)
                      END AS productionJobNumberDescription,
                      tch.is_sick_time_accrual AS isSickTimeAccrual,
                      pt.is_show_location AS isShowLocation,
                      tcg.expense_location AS expenseLocation,
                      COALESCE(tcg.project_employee_id, tch.project_employee_id) AS projectEmployeeId,
                      loc.loc_code AS locationCode
      FROM            Capspay.Tc_Timecard_Header tch
      JOIN            Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                     AND tcd.is_deleted = 0
      INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_day_id = tcd.timecard_day_id
                                                       AND tcg.timecard_header_id = tch.timecard_header_id
                                                       AND tcg.is_deleted = 0
      LEFT OUTER JOIN Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = isnull(tcg.project_location_id, tcd.project_location_id)
                                                              AND proj_loc.is_deleted = 0
      LEFT OUTER JOIN Capspay.Su_Location loc ON loc.location_id = isnull(proj_loc.location_id, tcd.location_id)
                                                 AND loc.is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, tcd.schedule_occupation_id)
      LEFT OUTER JOIN (SELECT          TOP 1 occ.schedule_occupation_id,
                                             occ.project_employee_id,
                                             occ.occupation_id
                       FROM            Capspay.Tc_Timecard_Header tch
                       JOIN            Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                      AND tcd.is_deleted = 0
                       INNER JOIN      Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_day_id = tcd.timecard_day_id
                                                                        AND tcg.timecard_header_id = tch.timecard_header_id
                                                                        AND tcg.is_deleted = 0
                       LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, tcd.schedule_occupation_id)
                       LEFT OUTER JOIN Capspay.Em_Occupation occ ON occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, tcd.schedule_occupation_id)
                                                                    AND occ.project_employee_id = tcg.project_employee_id
                                                                    AND occ.is_deleted = 0
                       WHERE           tch.timecard_header_id = @P_Timecard_Header_Id
                                       AND tch.is_deleted = 0) occ ON occ.schedule_occupation_id = isnull(tcg.schedule_occupation_id, tcd.schedule_occupation_id)
                                                                      AND occ.project_employee_id = tcg.project_employee_id
      LEFT OUTER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                AND pt.is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                   AND sched.is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_Union_Contract huc ON huc.union_contract_id = sched.union_contract_id
                                                       AND huc.is_deleted = 0
      LEFT OUTER JOIN Capspay.Ax_Union_Local aul ON aul.union_local_id = huc.union_local_id
      LEFT OUTER JOIN Capspay.Hg_Contract cont ON cont.contract_id = isnull(tcg.contract_id, tch.contract_id)
                                                  AND cont.is_deleted = 0
      LEFT OUTER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                             AND pb.is_deleted = 0
      LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tcg.client_prod_job_num_id
                                                             AND cpjn.is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                            AND cont_type.is_deleted = 0
      WHERE           tch.timecard_header_id = @P_Timecard_Header_Id
                      AND tch.is_deleted = 0
      ORDER           BY
        workstartdate,
        paytypeid
  END 
