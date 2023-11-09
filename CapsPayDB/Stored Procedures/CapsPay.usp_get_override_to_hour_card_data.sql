SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_get_override_to_hour_card_data] (@P_Timecard_Header_Id BIGINT)
AS
  BEGIN
      SET TRAN Isolation Level READ Uncommitted;
	  DECLARE @V_Batch_Id BIGINT;
      -- update pay_type flags before override
      EXEC Capspay.usp_htg_update_expense_line_pay_type_flags
        @P_Timecard_Header_Id

      IF @V_Batch_Id IS NULL SET @V_Batch_Id=(SELECT batch_id FROM CapsPay.Tc_Timecard_Header WHERE timecard_header_id=@P_Timecard_Header_Id)

	  INSERT   INTO CapsPay.tc_timecard_gross
                ( Timecard_Header_Id ,
                  Timecard_Day_Id ,
                  Tk1_Val ,
                  Tk2_Val ,
                  Tk3_Val ,
                  Tk4_Val ,
                  Tk5_Val ,
                  Tk6_Val ,
                  Tk7_Val ,
                  Tk8_Val ,
                  Tk9_Val ,
                  Tk10_Val ,
                  Pay_Type_Code ,
                  Pay_Type ,
                  G_Mp1units ,
                  G_Mp2units ,
                  G_Is_Force ,
                  G_Calc_Pay_Rate ,
                  G_Mult ,
                  G_Hours ,
                  G_Gross ,
                  Is_Actual_Work ,
                  Is_Pensionable ,
                  Is_Compable ,
                  Is_Billable ,
                  Is_Holidayable ,
                  Is_Vacationable ,
                  Is_Taxable ,
                  G_Pension_Hours ,
                  Is_From_Calc ,
                  Schedule_Occupation_Id ,
                  Tc_Fringe_Payout_Id ,
                  Tc_Timecard_Day_Hnw_Payout_Id ,
                  Is_Deleted ,
                  Update_Count ,
                  Updated_On ,
                  Updated_By ,
                  Temp_Id ,
                  Hourly_Scale_Rate ,
                  Benefit_Hourly_Scale_Rate ,
                  Pay_Type_Id ,
                  Scale ,
                  Job_Gl ,
                  Proj_Gl ,
                  Work_Div ,
                  Work_Dept ,
                  Is_Hide_Rate ,
                  Is_Override_Sick_Time_Hours ,
                  Sick_Time_Hours ,
                  Is_Override_Pay_Amount ,
                  Work_State ,
                  Actual_Work_Hours ,
                  Sort_Order ,
                  Is_Multiple ,
                  Is_Usage ,
                  Exp_Mask ,
                  Exp_Mask_Corp ,
                  Is_Commissionable ,
                  Is_Expense ,
                  Is_Feesable ,
                  Is_Misc ,
                  Is_Other_Pay ,
                  Is_Supplemental_Pay ,
                  Rev_Mask ,
                  Rev_Mask_Corp ,
                  Client_Prod_Job_Num_Id ,
                  Voucher_Number ,
                  Work_Zone ,
                  Work_Status ,
                  Work_Day_Num ,
                  Is_On_Prod ,
                  Work_Start_Date ,
                  Work_End_Date ,
                  Pay_Rate ,
                  Hourly_Pay_Rate ,
                  Hourly_Ot_Rate ,
                  Geocode ,
                  Project_Employee_Id ,
                  Contract_Id ,
                  Union_Local_Id ,
                  Union_Id ,
                  Project_Location_Id ,
                  Expense_Location ,
                  Occupation_Id ,
                  Location_Id ,
                  Is_Split ,
                  Is_Pay_Type_Sick_Time_Accrual ,
                  is_worked_hours,
				  G_Pension_Gross,
				  G_Pension_Units,
				  Is_Cfwt_Exempt,
				  Created_On,
				  Is_Sick_Pay,
				  Is_Meal_Penalty
                )
                SELECT  tcd.Timecard_Header_Id ,
                        tcd.Timecard_Day_Id ,
                        tcd.Tk1_Val ,
                        tcd.Tk2_Val ,
                        tcd.Tk3_Val ,
                        tcd.Tk4_Val ,
                        tcd.Tk5_Val ,
                        tcd.Tk6_Val ,
                        tcd.Tk7_Val ,
                        tcd.Tk8_Val ,
                        tcd.Tk9_Val ,
                        tcd.Tk10_Val ,
                        tcd.Work_Status AS paytypecode ,
                        '' AS paycode ,
						tcg.G_Mp1units,
						tcg.G_Mp2units,
                        0 ,
                        tcd.Hourly_Pay_Rate ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        occ.Schedule_Occupation_Id ,
                        NULL ,
                        NULL ,
                        0 ,
                        0 ,
                        0 ,
                        tcd.Updated_By ,
                        NULL ,
                        tcd.Hourly_Pay_Rate ,
                        0.00 ,
                        NULL ,
                        NULL ,
                        '' ,
                        '' ,
                        '' ,
                        tcd.G_Work_Zone ,
                        0.00 ,
                        0.00 ,
                        tcd.Sick_Or_Vacation_Hrs ,
                        0 ,
                        '' ,
                        tcd.Worked_All_Hours ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        0 ,
                        tcd.Client_Prod_Job_Num_Id ,
                        0 ,
                        tcd.G_Work_Zone ,
                        tcd.Work_Status ,
                        tcd.G_Work_Day_Num ,
                        tcd.G_Is_On_Prod ,
                        tcd.G_Date ,
                        tcd.G_Date ,
                        tcd.Pay_Rate ,
                        tcd.Hourly_Pay_Rate ,
                        tcd.Hourly_Ot_Rate ,
                        NULL ,
                        tch.Project_Employee_Id ,
                        tch.Contract_Id ,
                        tch.Union_Local_Id ,
                        ul.Union_Id ,
                        tch.Project_Location_Id ,
                        NULL ,
                        tch.Occupation_Id ,
                        tcd.Location_Id ,
                        0 ,
                        0 ,
                        tcd.G_Is_Work,
						tcg.G_Pension_Gross,
						tcg.G_Pension_Units,
						tcg.Is_Cfwt_Exempt,
						tcg.Created_On,
						tcg.Is_Sick_Pay,
						tcg.Is_Meal_Penalty
                FROM    CapsPay.Tc_Timecard_Day tcd
                        LEFT JOIN CapsPay.tc_timecard_gross tcg ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                                                              AND tcg.Is_Deleted = 0
                        JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                                                              AND tch.Is_Deleted = 0
						JOIN CapsPay.Em_Project_Employee pm ON pm.Project_Employee_Id = tch.Project_Employee_Id AND pm.Is_Deleted = 0
						JOIN CapsPay.Em_Occupation occ ON occ.Occupation_Id = tch.Occupation_Id AND occ.Is_Deleted = 0
						JOIN CapsPay.Hg_Schedule_Occupation sch_occ ON sch_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id AND sch_occ.Is_Deleted = 0
						JOIN CapsPay.Hg_Schedule sch ON sch.Schedule_Id = pm.Schedule_Id AND sch.Is_Deleted = 0
						JOIN CapsPay.Ax_Union_Local ul ON ul.Union_Local_Id = tch.Union_Local_Id AND ul.Is_Deleted = 0
                WHERE   tcg.Timecard_Gross_Id IS NULL
						AND tcd.Is_Deleted = 0
                        AND tcd.Timecard_Header_Id = @P_Timecard_Header_Id;

	  -- update pay_type flags before override
	  EXEC CapsPay.usp_htg_update_gross_line_pay_type_flags @P_Timecard_Header_Id, @V_Batch_Id

	  --Gross
      SELECT          DISTINCT
                      tch.batch_id AS batchId,
                      tch.guarantee_hours AS guaranteeHours,
                      pb.batch_type AS batchType,
                      tch.timecard_header_id AS timecardHeaderId,
                      tcd.timecard_day_id AS timecardDayId,
                      tcg.timecard_gross_id AS timecardGrossId,
                      NULL AS timecardExpenseId,
                      cont.contract_id AS contractId,
                      cont.[contract_name] AS contractName,
                      cont.is_active AS isContractActive,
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
                      isnull(tcg.scale, pt.scale) AS scale,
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
                      tcg.geocode AS residentGeoCode,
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
                      CASE
                        WHEN sched_occ.description LIKE '%Exempt%' THEN
                          tcg.sick_time_hours
                        ELSE
                          tcg.g_hours
                      END AS sickTimeHours,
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
                      loc.loc_code AS locationCode,
					  loc.Country AS workCountry,
					  tcd.G_Pension_Gross AS pensionGross,
					  tcd.G_Pension_Units AS pensionUnits,
					  CASE
                        WHEN (aul.Union_Id = '399'
                       AND iap.Contract_Id IS NOT NULL AND 
					   (ISNULL(tcg.G_Mp1units,0)!=0  OR ISNULL(tcg.G_Mp2units,0)!=0))  THEN CONCAT(ISNULL(tcg.G_Mp1units,0),'/',ISNULL(tcg.G_Mp2units,0)) 
					   ELSE ' '
						END AS isMealCon,
						tcg.G_Mp1units AS mp1Units,
						tcg.G_Mp2units AS mp2Units
      FROM            Capspay.Tc_Timecard_Header tch
      JOIN            Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                     AND tcd.is_deleted = 0
      INNER JOIN      CapsPay.Tc_timecard_gross tcg ON tcg.timecard_day_id = tcd.timecard_day_id
                                                       AND tcg.timecard_header_id = tch.timecard_header_id
                                                       AND tcg.is_deleted = 0
      LEFT OUTER JOIN Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
                                                              AND proj_loc.is_deleted = 0
      LEFT OUTER JOIN Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                 AND loc.is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = ISNULL(tcg.schedule_occupation_id, tcd.schedule_occupation_id)
      LEFT OUTER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = COALESCE(tcg.occupation_id, tcd.occupation_id, tch.occupation_id)
                                                   AND occ.is_deleted = 0
      LEFT OUTER JOIN Capspay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                AND pt.is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_Schedule sched ON sched.schedule_id = sched_occ.schedule_id
                                                   AND sched.is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_Union_Contract huc ON huc.union_contract_id = sched.union_contract_id
                                                       AND huc.is_deleted = 0
      LEFT OUTER JOIN Capspay.Ax_Union_Local aul ON aul.union_local_id = huc.union_local_id
      LEFT OUTER JOIN Capspay.Hg_Contract cont ON cont.contract_id = ISNULL(tcg.contract_id, tch.contract_id)
                                                  AND cont.is_deleted = 0
      LEFT OUTER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                             AND pb.is_deleted = 0
      LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = tcg.client_prod_job_num_id
                                                             AND cpjn.is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = cont.contract_type_id
                                                            AND cont_type.is_deleted = 0
      LEFT JOIN CapsPay.IAP_MP_Contract iap ON iap.Contract_Id = cont.Contract_Id
	  AND iap.Is_Deleted=0
      WHERE           tch.timecard_header_id = @P_Timecard_Header_Id
                      AND tch.is_deleted = 0
      --Expenses
      UNION ALL
      SELECT          DISTINCT
                      Tch.batch_id AS Batchid,
                      tch.guarantee_hours AS guaranteeHours,
                      Pb.batch_type AS Batchtype,
                      Tch.timecard_header_id AS Timecardheaderid,
                      NULL AS Timecarddayid,
                      NULL AS Timecardgrossid,
                      Tce.timecard_expense_id AS Timecardexpenseid,
                      Cont.contract_id AS Contractid,
                      cont.[contract_name] AS contractName,
                      cont.is_active AS isContractActive,
                      Aul.union_id AS Unionid,
                      COALESCE(Tch.union_local_id, Aul.union_local_id) AS Unionlocalid,
                      Tch.voucher_number AS Vouchernumber,
                      Loc.location_id AS Locationid,
                      ISNULL(Tce.project_location_id, Tch.project_location_id) AS Projectlocationid,
                      Tce.client_prod_job_num_id AS Clientproductionjobnumberid,
                      Occ.occupation_id AS Occupationid,
                      Sched_occ.schedule_occupation_id AS Contractunionscheduleoccupationid,
                      NULL AS Workstatus,
                      Sched_occ.occ_code AS Occupationcode,
                      Sched_occ.[description] AS Occupationdescription,
                      Tce.expense_rate AS Payrate,
                      Tch.hourly_pay_rate AS Hourlypayrate,
                      Tch.hourly_ot_rate AS Hourlyotrate,
                      Tce.expense_date AS Workstartdate,
                      Tce.expense_date AS Workenddate,
                      Tch.rate_units AS Rateunits,
                      NULL AS [day],
                      Loc.loc_state AS Workstate,
                      Tce.tk1_val AS Tk1value,
                      Tce.tk2_val AS Tk2value,
                      Tce.tk3_val AS Tk3value,
                      Tce.tk4_val AS Tk4value,
                      Tce.tk5_val AS Tk5value,
                      Tce.tk6_val AS Tk6value,
                      Tce.tk7_val AS Tk7value,
                      Tce.tk8_val AS Tk8value,
                      Tce.tk9_val AS Tk9value,
                      Tce.tk10_val AS Tk10value,
                      100 AS Multiplier,
                      tce.expense_quantity AS Payunits,
                      tce.expense_amount AS Payamount,
                      0 AS Actualworkhours,
                      IIF(Tce.is_fringeable = 1, IIF(Tce.expense_quantity = 0, 1.0, Tce.expense_quantity), 0) AS Pension_hours,
                      Tce.pay_type_id AS Paytypeid,
                      Tce.is_multiple AS Ismultiple,
                      Tce.is_usage AS Isusage,
                      ISNULL(Tce.scale, pt.scale) AS Scale,
                      Tce.is_vacation AS Isvacation,
                      Tce.is_holiday AS Isholiday,
                      Pt.is_misc AS Ismisc,
                      tce.is_taxable AS Istaxable,
                      Tce.is_compable AS Iscompable,
                      Tce.is_fringeable AS Isfringeable,
                      Pt.is_commissionable AS Iscommissionable,
                      Pt.is_feesable AS Isfeesable,
                      NULL AS Workzone,
                      NULL AS Isproduction,
                      NULL AS Homedivision,
                      NULL AS Workdepartment,
                      Tce.update_count AS Updatecount,
                      Tce.updated_on AS Updatedatetime,
                      Tce.updated_by AS Updateuser,
                      Pt.is_supplemental_pay AS Issupplementalpay,
                      Loc.geocode AS Residentgeocode,
                      0 AS Ispayamountoverride,
                      Pt.pay_type AS Paytype,
                      Pt.[description] AS Paytypedescription,
                      exp_def.am_pay_code AS Paytypecode,
                      COALESCE(Pt.pay_type + ' - ' + Pt.[description], '') AS Paytypecodedescription,
                      Sched_occ.schedule_id AS Contractunionscheduleid,
                      Sched.union_contract_id AS Contractunionid,
                      Cont_type.contract_type AS Contracttype,
                      Cpjn.[description] AS Productionjobdescription,
                      0 AS Ishiderateonaudit,
                      0 AS Sicktimehours,
                      0 AS Isoverridesicktimehours,
                      CASE
                        WHEN prod_job_num IS NULL THEN
                          NULL
                        ELSE
                          CONCAT(Cpjn.prod_job_num, ' : ', Cpjn.description)
                      END AS Productionjobnumberdescription,
                      Tch.is_sick_time_accrual AS Issicktimeaccrual,
                      Pt.is_show_location AS Isshowlocation,
                      tce.expense_location AS Expenselocation,
                      Tch.project_employee_id AS Projectemployeeid,
                      Loc.loc_code AS Locationcode,
					  loc.Country AS workCountry,
					  0 AS pensionGross,
					  0 AS pensionUnits,
					  CASE
                        WHEN (
						 aul.Union_Id = '399'
                       AND iap.Contract_Id IS NOT NULL AND 
					   (ISNULL(tcg.G_Mp1units,0)!=0  OR ISNULL(tcg.G_Mp2units,0)!=0))  THEN CONCAT(ISNULL(tcg.G_Mp1units,0),'/',ISNULL(tcg.G_Mp2units,0)) 
				    	ELSE ' '
						END AS isMealCon,
						tcg.G_Mp1units AS mp1Units,
						tcg.G_Mp2units AS mp2Units
      FROM            Capspay.Tc_Timecard_Header tch
      INNER JOIN      CapsPay.vw_tc_expense tce ON Tce.timecard_header_id = Tch.timecard_header_id
                                                AND Tce.is_deleted = 0
	  INNER JOIN      CapsPay.Tc_timecard_gross tcg  ON tcg.timecard_header_id = tch.timecard_header_id
                                                     AND tcg.is_deleted = 0
      LEFT OUTER JOIN Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_location_id = ISNULL(Tce.project_location_id, Tch.project_location_id)
                                                              AND Proj_loc.is_deleted = 0
      LEFT OUTER JOIN Capspay.Su_Location loc ON Loc.location_id = ISNULL(Tce.location_id, Tch.location_id)
                                                 AND Loc.is_deleted = 0
      LEFT OUTER JOIN Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                                                   AND Occ.is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                  AND Sched_occ.is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_Schedule sched ON Sched.schedule_id = Sched_occ.schedule_id
                                                   AND Sched.is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_Union_Contract huc ON Huc.union_contract_id = Sched.union_contract_id
                                                       AND Huc.is_deleted = 0
      LEFT OUTER JOIN Capspay.Ax_Union_Local aul ON Aul.union_local_id = Huc.union_local_id
      LEFT OUTER JOIN Capspay.Hg_Contract cont ON Cont.contract_id = Tch.contract_id
                                                  AND Cont.is_deleted = 0
      LEFT OUTER JOIN Capspay.Pr_Pay_Type pt ON Pt.pay_type_id = Tce.pay_type_id
                                                AND Pt.is_deleted = 0
      LEFT OUTER JOIN Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                             AND Pb.is_deleted = 0
      LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = Tce.client_prod_job_num_id
                                                             AND Cpjn.is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON Cont_type.contract_type_id = Cont.contract_type_id
                                                            AND Cont_type.is_deleted = 0
      LEFT OUTER JOIN Capspay.As_Expense_Definition Exp_def ON Exp_def.expense_definition_id = Tce.expense_definition_id
                                                               AND Exp_def.is_deleted = 0
      LEFT JOIN CapsPay.IAP_MP_Contract iap ON iap.Contract_Id = cont.Contract_Id
	  AND iap.Is_Deleted=0
      WHERE           Tch.timecard_header_id = @P_Timecard_Header_Id
                      AND Tch.is_deleted = 0
      --Other Pay
      UNION ALL
      SELECT          DISTINCT
                      Tch.batch_id AS Batchid,
                      tch.guarantee_hours AS guaranteeHours,
                      Pb.batch_type AS Batchtype,
                      Tch.timecard_header_id AS Timecardheaderid,
                      NULL AS Timecarddayid,
                      NULL AS Timecardgrossid,
                      tco.timecard_other_pay_id AS Timecardexpenseid,
                      Cont.contract_id AS Contractid,
                      cont.[contract_name] AS contractName,
                      cont.is_active AS isContractActive,
                      Aul.union_id AS Unionid,
                      COALESCE(Tch.union_local_id, Aul.union_local_id) AS Unionlocalid,
                      Tch.voucher_number AS Vouchernumber,
                      Loc.location_id AS Locationid,
                      Tch.project_location_id AS Projectlocationid,
                      tch.client_prod_job_num_id AS Clientproductionjobnumberid,
                      Occ.occupation_id AS Occupationid,
                      Sched_occ.schedule_occupation_id AS Contractunionscheduleoccupationid,
                      NULL AS Workstatus,
                      Sched_occ.occ_code AS Occupationcode,
                      Sched_occ.[description] AS Occupationdescription,
                      tco.other_pay_rate AS Payrate,
                      Tch.hourly_pay_rate AS Hourlypayrate,
                      Tch.hourly_ot_rate AS Hourlyotrate,
                      tco.other_pay_date AS Workstartdate,
                      tco.other_pay_date AS Workenddate,
                      Tch.rate_units AS Rateunits,
                      NULL AS [day],
                      Loc.loc_state AS Workstate,
                      tco.tk1_val AS Tk1value,
                      tco.tk2_val AS Tk2value,
                      tco.tk3_val AS Tk3value,
                      tco.tk4_val AS Tk4value,
                      tco.tk5_val AS Tk5value,
                      tco.tk6_val AS Tk6value,
                      tco.tk7_val AS Tk7value,
                      tco.tk8_val AS Tk8value,
                      tco.tk9_val AS Tk9value,
                      tco.tk10_val AS Tk10value,
                      100 AS Multiplier,
                      tco.other_pay_quantity AS Payunits,
                      tco.other_pay_total_gross AS Payamount,
                      0 AS Actualworkhours,
                      IIF(tco.is_fringeable = 1, IIF(tco.other_pay_quantity = 0, 1.0, tco.other_pay_quantity), 0) AS Pension_hours,
                      tco.pay_type_id AS Paytypeid,
                      tco.is_multiple AS Ismultiple,
                      tco.is_usage AS Isusage,
                      ISNULL(tco.scale, pt.scale) AS Scale,
                      tco.is_vacation AS Isvacation,
                      tco.is_holiday AS Isholiday,
                      Pt.is_misc AS Ismisc,
                      tco.is_taxable AS Istaxable,
                      tco.is_compable AS Iscompable,
                      tco.is_fringeable AS Isfringeable,
                      Pt.is_commissionable AS Iscommissionable,
                      Pt.is_feesable AS Isfeesable,
                      NULL AS Workzone,
                      NULL AS Isproduction,
                      NULL AS Homedivision,
                      NULL AS Workdepartment,
                      tco.update_count AS Updatecount,
                      tco.updated_on AS Updatedatetime,
                      tco.updated_by AS Updateuser,
                      Pt.is_supplemental_pay AS Issupplementalpay,
                      Loc.geocode AS Residentgeocode,
                      0 AS Ispayamountoverride,
                      Pt.pay_type AS Paytype,
                      Pt.[description] AS Paytypedescription,
                      other_pay_def.am_pay_code AS Paytypecode,
                      COALESCE(Pt.pay_type + ' - ' + Pt.[description], '') AS Paytypecodedescription,
                      Sched_occ.schedule_id AS Contractunionscheduleid,
                      Sched.union_contract_id AS Contractunionid,
                      Cont_type.contract_type AS Contracttype,
                      Cpjn.[description] AS Productionjobdescription,
                      0 AS Ishiderateonaudit,
                      0 AS Sicktimehours,
                      0 AS Isoverridesicktimehours,
                      CASE
                        WHEN prod_job_num IS NULL THEN
                          NULL
                        ELSE
                          concat(Cpjn.prod_job_num, ' : ', Cpjn.description)
                      END AS Productionjobnumberdescription,
                      Tch.is_sick_time_accrual AS Issicktimeaccrual,
                      pt.is_show_location AS Isshowlocation,
                      NULL AS Expenselocation,
                      Tch.project_employee_id AS Projectemployeeid,
                      Loc.loc_code AS Locationcode,
					  Loc.Country AS workCountry,
					  0 AS pensionGross,
					  0 AS pensionUnits,
					  CASE
                        WHEN (aul.Union_Id = '399'
                       AND iap.Contract_Id IS NOT NULL AND 
						(ISNULL(tcg.G_Mp1units,0)!=0  or ISNULL(tcg.G_Mp2units,0)!=0))  THEN CONCAT(ISNULL(tcg.G_Mp1units,0),'/',ISNULL(tcg.G_Mp2units,0)) 
						WHEN 
						 aul.Union_Id = '399'
                       AND iap.Contract_Id IS NOT NULL 
					   THEN CONCAT(0,'/',0)
						ELSE ' '
						END AS isMealCon,
						tcg.G_Mp1units AS mp1Units,
						tcg.G_Mp2units AS mp2Units
      FROM            Capspay.Tc_Timecard_Header tch
      INNER JOIN      CapsPay.vw_Tc_Other_Pay tco ON Tco.timecard_header_id = Tch.timecard_header_id
                                                  AND tco.is_deleted = 0
	  INNER JOIN      CapsPay.Tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                       AND tcg.is_deleted = 0
      LEFT OUTER JOIN Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_location_id = Tch.project_location_id
                                                              AND Proj_loc.is_deleted = 0
      LEFT OUTER JOIN Capspay.Su_Location loc ON Loc.location_id = Tch.location_id
                                                 AND Loc.is_deleted = 0
      LEFT OUTER JOIN Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                                                   AND Occ.is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = Occ.schedule_occupation_id
                                                                  AND Sched_occ.is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_Schedule sched ON Sched.schedule_id = Sched_occ.schedule_id
                                                   AND Sched.is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_Union_Contract huc ON Huc.union_contract_id = Sched.union_contract_id
                                                       AND Huc.is_deleted = 0
      LEFT OUTER JOIN Capspay.Ax_Union_Local aul ON Aul.union_local_id = Huc.union_local_id
      LEFT OUTER JOIN Capspay.Hg_Contract cont ON Cont.contract_id = Tch.contract_id
                                                  AND Cont.is_deleted = 0
      LEFT OUTER JOIN Capspay.Pr_Pay_Type pt ON Pt.pay_type_id = Tco.pay_type_id
                                                AND Pt.is_deleted = 0
      LEFT OUTER JOIN Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                             AND Pb.is_deleted = 0
      LEFT OUTER JOIN Capspay.Cl_Client_Prod_Job_Num cpjn ON Cpjn.client_prod_job_num_id = Tch.client_prod_job_num_id
                                                             AND Cpjn.is_deleted = 0
      LEFT OUTER JOIN Capspay.Hg_Contract_Type cont_type ON Cont_type.contract_type_id = Cont.contract_type_id
                                                            AND Cont_type.is_deleted = 0
      LEFT OUTER JOIN Capspay.As_Other_Pay_Definition other_pay_def ON other_pay_def.other_pay_definition_id = Tco.other_pay_definition_id
                                                                       AND other_pay_def.is_deleted = 0
      LEFT JOIN CapsPay.IAP_MP_Contract iap ON iap.Contract_Id = cont.Contract_Id
	  AND iap.Is_Deleted=0
      WHERE           Tch.timecard_header_id = @P_Timecard_Header_Id
                      AND Tch.is_deleted = 0
      ORDER           BY
        workstartdate,
        paytype;
  END;

Go 
