DROP PROCEDURE [CapsPay].[usp_htg_get_timecard_details_list]

Go

CREATE PROCEDURE [CapsPay].[usp_htg_get_timecard_details_list] @P_Tch_Id BIGINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Tch_Id IS NULL RETURN
            
              -----Results
              SELECT          DISTINCT
                              tch.timecard_header_adjusted_from_id AS Idpaycardadjustedfrom,
                              tch.is_flagged,
                              tcha.is_negative_adjustment AS Isnegativeadjustment,
                              pb.is_use_french_hours AS Usefrenchhours,
                              pb.french_hours_day_1 AS Frenchhoursday1,
                              pb.french_hours_day_2 AS Frenchhoursday2,
                              pb.french_hours_day_3 AS Frenchhoursday3,
                              pb.french_hours_day_4 AS Frenchhoursday4,
                              pb.french_hours_day_5 AS Frenchhoursday5,
                              pb.french_hours_day_6 AS Frenchhoursday6,
                              pb.french_hours_day_7 AS Frenchhoursday7,
                              pb.is_allow_walking_meals AS Allowwalkingmeals,
                              pb.is_suppress_reg_pay AS Suppressregpay,
                              COALESCE(pb.default_work_zone, '') AS Defaultworkzone,
                              COALESCE(pb.is_default_on_prod, '0') AS Defaultonprod,
                              pb.is_travel_at_ot_prem_rate AS Travelatotpremrate,
                              pb.is_waive_mp AS Waivemp,
                              pb.is_ignore_premium_ot AS Ignorepremiumot,
                              pb.is_allow_premium_ot AS Allowpremiumot,
                              pb.work_start_date AS Batchworkstartdate,
                              pb.batch_status AS Batchstatus,
                              COALESCE(pb.due_date, CAST(CONVERT(VARCHAR, GETDATE(), 10) AS DATE)) AS Duedate,
                              cl_emp.last_name AS Lastname,
                              cl_emp.first_name AS Firstname,
                              cl_emp.ssn AS Ssn,
                              proj_emp.is_on_producer_week AS Onproducerweek,
                              proj.start_of_producers_week AS Startofproducersweek,
                              proj_emp.is_overtime_exempt AS Overtimeexempt,
                              proj_emp.is_restrict_to_8_per_day AS Restrictto8perday,
                              proj_emp.is_allow_pay_below_scale AS Allowpaybelowscale,
                              COALESCE(hire_loc.hire_location_name, '') AS Unionjurisdictionname,
                              tch.batch_id AS Idbatch,
                              proj_emp.project_id AS Idproject,
                              tch.project_employee_id AS Idprojectemployee,
                              proj_emp.employee_id AS Idemployee,
                              tch.occupation_id AS Idoccupation,
                              COALESCE(scale_rate.scale_rate, '0.000000') AS Scalerate,
                              scale_rate.rate_units AS Scalerateunits,
                              COALESCE(scale_rate.hourly_scale_rate, '') AS Hourlyscalerate,
                              tch.is_deleted AS Pcdeleted,
                              tch.update_count AS Pcupdatecount,
                              tch.updated_by AS Pcupdateuser,
                              COALESCE(un_cont.union_contract_id, -1) AS Idunioncontract,
                              proj_emp.schedule_id AS Idschedule,
                              occ.schedule_occupation_id AS Idscheduleoccupation,
                              occ.distant_pay_rate AS Distantpayrate,
                              occ.distant_hourly_pay_rate AS Distanthourlypayrate,
                              occ.distant_guarantee_days AS Distantguaranteedays,
                              occ.distant_guarantee_hours AS Distantguaranteehours,
                              occ.distant_hourly_ot_rate AS Distanthourlyotrate,
                              proj_emp.update_count AS Peupdatecount,
                              occ.update_count AS Peoccupdatecount,
                              proj.proj_name AS Projname,
                              cont_type.contract_type AS Contracttype,
                              COALESCE(proj_cat.project_category, '') AS Projectcategory,
                              COALESCE(proj_sr.project_special_rule, '') AS Projectspecialrule,
                              budget_type.budget_type AS Budget,
                              proj.client_id AS Idclient,
                              proj.is_option_to_waive_mp AS Optiontowaivemp,
                              cont.is_gold_time_supported AS Goldtimesupported,
                              cont.is_prev_wk_consec_days AS Prevwkconsecdays,
                              cont.is_sunday_is_day_7 AS Sundayisday7,
                              cont.is_calc_fringes AS Contractcalcfringes,
                              cont.is_hire_locations_not_required AS Doesnotrequirehirelocations,
                              cont.is_same_bump_on_premium_day AS Samebumponpremiumday,
                              COALESCE(cont.is_force_prem_ot_based_10, 0) AS Isforcepremotbased10,
                              cont.ot_rounding_mins AS Otroundingmins,
                              COALESCE(cont.is_ndb_allowed, 0) AS Ndballowed,
                              cont.is_half_day_allowed AS Ishalfdayallowed,
                              proj.is_force_zero_scale AS Forcezeroscale,
                              dept.department_name AS Amdept,
                              Cl.is_calc_taxes AS Clientcalctaxes,
                              COALESCE(Cl.is_unlock_comm_occ_pay_rates, 0) AS Unlockcommoccpayrates,
                              Cl.time_card_sow AS Timecardsow,
                              Cl.is_use_costcode_mapping AS Usecostcodemapping,
                              Cl.ignore_premium_ot AS Paypremiumottype,
                              CASE
                                WHEN pb.batch_type = 'Extras' THEN
                                  ''
                                ELSE
                                  Cl_type.client_type
                              END AS Clienttype,
                              COALESCE(Cl.is_auto_timecard_refresh, 0) AS Isautotimecardrefresh,
                              COALESCE(sched.schedule_code, '') AS Schedulecode,
                              COALESCE(sched.is_waive_2_of_150, '0') AS Waive2of150,
                              COALESCE(sched.is_weekly_ot, '0') AS Weeklyot,
                              COALESCE(sched.ot_hourly_cap, '0.00') AS Othourlycap,
                              COALESCE(sched.max_mult_when_ot_cap_reached, '0.00') AS Maxmultwhenotcapreached,
                              COALESCE(sched.prem_cap_day_6, '0.00') AS Premcapday6,
                              COALESCE(sched.prem_cap_day_7, '0.00') AS Premcapday7,
                              COALESCE(sched.weekly_cap, '0.00') AS Weeklycap,
                              COALESCE(sched.max_basic_hourly_rate, '0.00') AS Maxbasichourlyrate,
                              COALESCE(sched.sum_to_total, '') AS Sumtototal,
                              COALESCE(sched.is_pay_prod_fee, '0') AS Schedpayprodfee,
                              COALESCE(sched.is_on_call_ind, '0') AS Oncallind,
                              COALESCE(sched.is_on_call_pay_same_as_non_exempt, '0') AS Oncallpaysameasnonexempt,
                              COALESCE(sched.is_on_call_pay_gold_ot_only, '0') AS Oncallpaygoldotonly,
                              COALESCE(sched.is_on_call_pay_mp, '0') AS Oncallpaymp,
                              COALESCE(sched.is_on_call_pay_np, '0') AS Oncallpaynp,
                              COALESCE(sched.is_on_call_pay_rv, '0') AS Oncallpayrv,
                              COALESCE(sched.gold_time_paid_gap_interval, '0.00') AS Goldtimepaidgapinterval,
                              COALESCE(sched.gold_time_unpaid_gap_interval, '0.00') AS Goldtimeunpaidgapinterval,
                              COALESCE(sched.is_scale_ot_ind, 0) AS Scaleotind,
                              COALESCE(sched.is_hide_guarantee_hrs, 0) AS Hideguaranteehrs,
                              COALESCE(sched.is_pay_at_scale_rate, 0) AS Payatscalerate,
                              COALESCE(sched.is_venue_high_time, 0) AS Venuehightime,
                              COALESCE(sched.is_venue_rigging_time, 0) AS Venueriggingtime,
                              COALESCE(sched.is_venue_const_time, 0) AS Venueconsttime,
                              COALESCE(sched.is_venue_loading_time, 0) AS Venueloadingtime,
                              COALESCE(sched.is_venue_maint_costcode_time, 0) AS Venuemaintcostcodetime,
                              COALESCE(sched.venue_maint_costcode_value, 0) AS Venuemaintcostcodevalue,
                              COALESCE(sched.is_venue_job_title_day_split, 0) AS Venuejobtitledaysplit,
                              COALESCE(sched.is_2x_after_8hrs_1_pnt_5x, 0) AS Set2xafter8hrs15x,
                              COALESCE(sched.is_pay_2nd_meal, 0) AS Pay2ndmeal,
                              COALESCE(sched.is_pay_wkly_unworked_hrs_at_1x, 0) AS Paywklyunworkedhrsat1x,
                              COALESCE(sched.is_auto_apply_wrap_grace, 0) AS Autoapplywrapgrace,
                              COALESCE(sched.is_suppress_daily_guar_for_wkly, 0) AS Suppressdailyguarforwkly,
                              COALESCE(sched.is_display_mp_msg, 0) AS Displaympmsg,
                              COALESCE(sched.is_suppress_mp_waived_msg, 0) AS Suppressmpwaivedmsg,
                              COALESCE(sched.is_stay_on_day7_until_break, 0) AS Stayonday7untilbreak,
                              COALESCE(sched.is_one_idle_breaks_wk, '0') AS Oneidlebreakswk,
                              COALESCE(sched.is_hide_drive_time, '0') AS Hidedrivetime,
                              COALESCE(sched_occ.is_calc_prod_fee, 0) AS Calcprodfee,
                              CASE
                                WHEN (COALESCE(tch_tc_type.timecard_type, '') != 'HRC') THEN
                                  COALESCE(sched_tc_type.timecard_type, '')
                                ELSE
                                  COALESCE(tch_tc_type.timecard_type, sched_tc_type.timecard_type, '')
                              END AS Timecardtype,
                              COALESCE(tch_prev_tc_type.timecard_type, '') AS Prevtimecardtype,
                              CASE
                                WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                                  COALESCE(pb_loc.loc_name, '')
                                ELSE
                                  COALESCE(tch_loc.loc_name, pb_loc.loc_name, '')
                              END AS Worklocation,
                              CASE
                                WHEN COALESCE(sched_tc_type.timecard_type, tch_tc_type.timecard_type, '') = '1DSAG' THEN
                                  COALESCE(pb_loc.loc_state, '')
                                ELSE
                                  COALESCE(tch_loc.loc_state, pb_loc.loc_state, '')
                              END AS Workstate,
                              COALESCE(Tks.set_name, '') AS Setname,
                              COALESCE(Tks.tk1_name, '') AS Tk1name,
                              COALESCE(Tks.is_tk1_allow, '0') AS Tk1allow,
                              COALESCE(Tks.is_tk1_req, '0') AS Tk1req,
                              COALESCE(Tks.tk2_name, '') AS Tk2name,
                              COALESCE(Tks.is_tk2_allow, '0') AS Tk2allow,
                              COALESCE(Tks.is_tk2_req, '0') AS Tk2req,
                              COALESCE(Tks.tk3_name, '') AS Tk3name,
                              COALESCE(Tks.is_tk3_allow, '0') AS Tk3allow,
                              COALESCE(Tks.is_tk3_req, '0') AS Tk3req,
                              COALESCE(Tks.tk4_name, '') AS Tk4name,
                              COALESCE(Tks.is_tk4_allow, '0') AS Tk4allow,
                              COALESCE(Tks.is_tk4_req, '0') AS Tk4req,
                              COALESCE(Tks.tk5_name, '') AS Tk5name,
                              COALESCE(Tks.is_tk5_allow, '0') AS Tk5allow,
                              COALESCE(Tks.is_tk5_req, '0') AS Tk5req,
                              COALESCE(Tks.tk6_name, '') AS Tk6name,
                              COALESCE(Tks.is_tk6_allow, '0') AS Tk6allow,
                              COALESCE(Tks.is_tk6_req, '0') AS Tk6req,
                              COALESCE(Tks.tk7_name, '') AS Tk7name,
                              COALESCE(Tks.is_tk7_allow, '0') AS Tk7allow,
                              COALESCE(Tks.is_tk7_req, '0') AS Tk7req,
                              COALESCE(Tks.tk8_name, '') AS Tk8name,
                              COALESCE(Tks.is_tk8_allow, '0') AS Tk8allow,
                              COALESCE(Tks.is_tk8_req, '0') AS Tk8req,
                              COALESCE(Tks.tk9_name, '') AS Tk9name,
                              COALESCE(Tks.is_tk9_allow, '0') AS Tk9allow,
                              COALESCE(Tks.is_tk9_req, '0') AS Tk9req,
                              COALESCE(Tks.tk10_name, '') AS Tk10name,
                              COALESCE(Tks.is_tk10_allow, '0') AS Tk10allow,
                              COALESCE(Tks.is_tk10_req, '0') AS Tk10req,
                              COALESCE(Tch_tk.tk1_val, occ.tk1_default) AS Tk1value,
                              COALESCE(Tch_tk.tk2_val, occ.tk2_default) AS Tk2value,
                              COALESCE(Tch_tk.tk3_val, occ.tk3_default) AS Tk3value,
                              COALESCE(Tch_tk.tk4_val, occ.tk4_default) AS Tk4value,
                              COALESCE(Tch_tk.tk5_val, occ.tk5_default) AS Tk5value,
                              COALESCE(Tch_tk.tk6_val, occ.tk6_default) AS Tk6value,
                              COALESCE(Tch_tk.tk7_val, occ.tk7_default) AS Tk7value,
                              COALESCE(Tch_tk.tk8_val, occ.tk8_default) AS Tk8value,
                              COALESCE(Tch_tk.tk9_val, occ.tk9_default) AS Tk9value,
                              COALESCE(Tch_tk.tk10_val, occ.tk10_default) AS Tk10value,
                              COALESCE(Tch.client_prod_job_num_id, COALESCE(pb.client_prod_job_num_id, '')) AS Idclientprodjobnum,
                              COALESCE(Tch.start_of_week, pb.work_start_date) AS Startofweek,
                              COALESCE(Tch.contract_id, proj_emp.contract_id) AS Idcontract,
                              COALESCE(tch_cont.[contract_name], cont.[contract_name]) AS Contractname,
                              sched_occ.occ_code AS Occcode,
                              sched_occ.[description] AS Jobtitle,
                              COALESCE(Tch.location_id, COALESCE(pb_loc.location_id, -1)) AS Idlocation,
                              COALESCE(Tch.project_location_id, pb.project_location_id, -1) AS Idprojectlocation,
                              COALESCE(Tch.rate_units, occ.rate_units) AS Rateunits,
                              COALESCE(Tch.pay_rate, occ.pay_rate) AS Payrate,
                              COALESCE(Tch.hourly_pay_rate, occ.hourly_pay_rate) AS Hourlypayrate,
                              CASE
                                WHEN pb.is_ignore_premium_ot = 1 THEN
                                  0
                                WHEN Cl.ignore_premium_ot = 1 THEN
                                  0
                                WHEN Tch.is_pay_premium_ot IS NOT NULL THEN
                                  Tch.is_pay_premium_ot
                                WHEN cl_type.client_type = 'COMMERCIAL' THEN
                                  1
                                ELSE
                                  0
                              END AS Paypremiumot,
                              CASE
                                WHEN Cl_type.client_type = 'COMMERCIAL'
                                     AND occ.ot_premium_based_on > 0 THEN
                                  occ.ot_premium_based_on
                                WHEN Cl_type.client_type = 'COMMERCIAL'
                                     AND occ.guarantee_hours > 0
                                     AND COALESCE(Tch.rate_units, occ.rate_units) != 'W' THEN
                                  occ.guarantee_hours
                                ELSE
                                  COALESCE(Tch.ot_premium_based_on, occ.ot_premium_based_on)
                              END AS Paypremiumotbasedon,
                              COALESCE(Tch.hourly_ot_rate, COALESCE(occ.hourly_ot_rate, '0.00')) AS Hourlyotrate,
                              COALESCE(Tch.min_call_hrs, CASE
                                                           WHEN occ.min_call_hrs > 0 THEN
                                                             occ.min_call_hrs
                                                           ELSE
                                                             COALESCE(sched.min_call_hrs, 0)
                                                         END) AS Mincallhrs,
                              COALESCE(Tch.guarantee_hours, occ.guarantee_hours) AS Guaranteehours,
                              COALESCE(Tch.guarantee_days, occ.guarantee_days) AS Guaranteedays,
                              COALESCE(Tch.is_allow_partial_work_week, 0) AS Allowpartialworkweek,
                              CASE
                                WHEN pb.batch_type != 'Extras'
                                     AND Cl_type.client_type = 'COMMERCIAL' THEN
                                  COALESCE(Tch.hire_location_id, '')
                                ELSE
                                  COALESCE(Tch.hire_location_id, COALESCE(proj_emp.hire_location_id, ''))
                              END AS Idunionjurisdiction,
                              proj_emp.wcomp_type_code AS Wcompcode,
                              COALESCE(un.is_non_union, 0) AS Nonunion,
                              COALESCE(un.union_id, '') AS Unionid,
                              COALESCE(Tch.is_new_commercial, 0) AS Newcommercial,
                              COALESCE(Tch.timecard_header_id, -1) AS Idtimecardheader,
                              COALESCE(Tch.is_calc_error, 'N') AS Tchcalcerror,
                              COALESCE(Tch.prior_period_work_days, 0) AS Priorperiodworkdays,
                              COALESCE(Tch.is_override_consec_days, 0) AS Consecdaysoveride,
                              COALESCE(Tch.is_payout_holiday, 0) AS Payoutholiday,
                              COALESCE(Tch.is_payout_vacation, 0) AS Payoutvacation,
                              COALESCE(Tch.is_payout_ot_only, 0) AS Payoutotonly,
                              COALESCE(Tch.is_payout_st_only, 0) AS Payoutstonly,
                              COALESCE(Tch.total_gross, 0.00) AS Totalgross,
                              COALESCE(Tch.estimated_gross, 0.00) AS Estimatedgross,
                              COALESCE(Tch.total_expenses, 0.00) AS Totalexpenses,
                              COALESCE(Tch.total_otherpay, 0.00) AS Totalotherpay,
                              COALESCE(Tch.pay_freq, '0.00') AS Payfreq,
                              COALESCE(Tch.voucher_number, '') AS Vouchernumber,
                              COALESCE(Tch.is_deductions_calced, '0') AS Deductioncalced,
                              COALESCE(occ.prod_fee, 0.00) AS Prodfee,
                              COALESCE(occ.prod_fee_cap, 0.00) AS Prodfeecap,
                              COALESCE(occ.distant_prod_fee, 0.00) AS Distantprodfee,
                              COALESCE(occ.distant_prod_fee_cap, 0.00) AS Distantprodfeecap,
                              COALESCE(occ.prod_fee_units, '') AS Prodfeeunits,
                              COALESCE(Tch.is_deleted, 0) AS Tchdeleted,
                              COALESCE(Tch.update_count, 0) AS Tchupdatecount,
                              COALESCE(Tch.updated_on, 0) AS Tchupdatedatetime,
                              COALESCE(Tch.updated_by, 0) AS Tchupdateuser,
                              COALESCE(Tch.created_by, 0) AS Tchcreatedbyuser,
                              COALESCE(tch_txt.comment, '') AS Notes,
                              COALESCE(tch_txt.update_count, -1) AS Textupdatecount,
                              CASE
                                WHEN Cpjn.client_prod_job_num_id IS NULL THEN
                                  0
                                ELSE
                                  1
                              END AS Cpjnavailable,
                              eor_lo_corp.corp_name AS Corpname,
                              tch.is_cfwt_exempt AS Iscfwtexempt,
                              pb.is_cfwt_exempt AS Iscfwtexemptforbatch,
                              tch.is_sick_time_accrual AS Issicktimeaccrual,
                              proj.is_sick_time_accrual AS Issicktimeaccrualforproject
              FROM            Capspay.Tc_Timecard_Header tch
              INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                     AND pb.is_deleted = 0
              INNER JOIN      Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                      AND proj_emp.is_deleted = 0
              INNER JOIN      Capspay.Em_Employee cl_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                            AND cl_emp.is_deleted = 0
              INNER JOIN      Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                                                           AND occ.is_deleted = 0
              INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                          AND sched_occ.is_deleted = 0
              INNER JOIN      Capspay.Hg_Scale_Rate scale_rate ON scale_rate.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                                  AND scale_rate.is_deleted = 0
              INNER JOIN      Capspay.Hg_Contract cont ON cont.contract_id = proj_emp.contract_id
              LEFT OUTER JOIN Capspay.Su_Hire_Location hire_loc ON proj_emp.hire_location_id = hire_loc.hire_location_id
              LEFT OUTER JOIN Capspay.Su_Location pb_loc ON pb.location_id = pb_loc.location_id
                                                            AND pb_loc.is_deleted = 0
              INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                         AND proj.is_deleted = 0
              INNER JOIN      Capspay.Cl_Client Cl ON proj.client_id = Cl.client_id
                                                      AND Cl.is_deleted = 0
              INNER JOIN      Capspay.Su_Tracking_Key_Set Tks ON proj.tracking_key_set_id = Tks.tracking_key_set_id
                                                                 AND Tks.is_deleted = 0
              LEFT OUTER JOIN Capspay.Hg_Schedule sched ON sched_occ.schedule_id = sched.schedule_id
                                                           AND COALESCE(sched.is_deleted, 0) = 0
              LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON un_cont.union_contract_id = sched.union_contract_id
                                                                   AND COALESCE(un_cont.is_deleted, 0) = 0
              LEFT OUTER JOIN Capspay.Ax_Union_Local un ON un.union_local_id = un_cont.union_local_id
                                                           AND COALESCE(un.is_deleted, 0) = 0
              LEFT OUTER JOIN Capspay.Su_Location tch_loc ON tch_loc.location_id = Tch.location_id
                                                             AND COALESCE(tch_loc.is_deleted, 0) = 0
              LEFT OUTER JOIN Capspay.Su_Text tch_txt ON tch_txt.parent_table = 'TCH'
                                                         AND tch_txt.parent_key = Tch.timecard_header_id
                                                         AND COALESCE(tch_txt.is_deleted, 0) = 0
              LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num Cpjn ON proj.client_id = Cpjn.client_id
                                                                     AND Cpjn.is_deleted = 0
              LEFT JOIN       Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = cl_emp.eor_employee_id
                                                             AND emp.is_deleted = 0
              LEFT JOIN       Capspay.Eo_Eor_Loan_Out_Corp eor_lo_corp ON emp.eor_loan_out_corp_id = eor_lo_corp.eor_loan_out_corp_id
                                                                          AND eor_lo_corp.is_deleted = 0
              LEFT JOIN       Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_adjusted_from_id
                                                                            AND tcha.is_deleted = 0
              LEFT JOIN       Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = proj.contract_type_id
                                                                    AND cont_type.is_deleted = 0
              LEFT JOIN       Capspay.Cl_Project_Category proj_cat ON proj_cat.project_category_id = proj.project_category_id
                                                                      AND proj_cat.is_deleted = 0
              LEFT JOIN       Capspay.Cl_Project_Special_Rule proj_sr ON proj_sr.project_special_rule_id = pb.project_special_rule_id
                                                                         AND proj_sr.is_deleted = 0
              LEFT JOIN       Capspay.Cl_Budget_Type budget_type ON budget_type.budget_type_id = proj.budget_type_id
                                                                    AND budget_type.is_deleted = 0
              LEFT JOIN       Capspay.Cl_Department dept ON dept.department_id = proj.department_id
                                                            AND dept.is_deleted = 0
              LEFT JOIN       Capspay.Cl_Client_Type cl_type ON cl_type.client_type_id = Cl.client_type_id
                                                                AND cl_type.is_deleted = 0
              INNER JOIN      Capspay.Tc_Timecard_Type tch_tc_type ON tch_tc_type.timecard_type_id = tch_tc_type.timecard_type_id
                                                                      AND tch_tc_type.is_deleted = 0
              INNER JOIN      Capspay.Tc_Timecard_Type sched_tc_type ON sched_tc_type.timecard_type_id = sched_tc_type.timecard_type_id
                                                                        AND sched_tc_type.is_deleted = 0
              LEFT JOIN       Capspay.Tc_Timecard_Type tch_prev_tc_type ON tch_prev_tc_type.timecard_type_id = tch.prev_timecard_type_id
                                                                           AND tch_prev_tc_type.is_deleted = 0
              LEFT JOIN       Capspay.Tc_Timecard_Header_Tk tch_tk ON tch_tk.timecard_header_id = tch.timecard_header_id
                                                                      AND tch_tk.is_deleted = 0
              LEFT JOIN       Capspay.Hg_Contract tch_cont ON tch_cont.contract_id = tch.contract_id
                                                              AND tch_cont.is_deleted = 0
              WHERE           tch.is_deleted = 0
                              AND (tch.timecard_header_id = @P_Tch_Id)
                              AND (scale_rate.scale_rate_id = (SELECT          TOP(1) iscale_Rate.scale_rate_id
                                                               FROM            Capspay.Hg_Scale_Rate iscale_Rate
                                                               LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = iscale_Rate.contract_type_id
                                                               WHERE           iscale_rate.schedule_occupation_id = scale_rate.schedule_occupation_id
                                                                               AND iscale_rate.is_deleted = 0
                                                                               AND (iscale_rate.contract_type_id = proj.contract_type_id
                                                                                     OR COALESCE(iscale_rate.contract_type_id, '') = '')
                                                                               AND COALESCE(Tch.start_of_week, pb.work_start_date) >= iscale_rate.effective_date
                                                               ORDER           BY
                                                                COALESCE(cont_type.contract_type, '') DESC,
                                                                iscale_rate.effective_date DESC))
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
