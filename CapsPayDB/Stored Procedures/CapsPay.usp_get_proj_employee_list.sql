SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[usp_get_proj_employee_list] (
@P_Project_Id INT,
                                                         @P_Filter     VARCHAR(250),
                                                         @P_Order_By   VARCHAR(100),
                                                         @P_Offset     INT,
                                                         @P_Pagelimit  INT,
														 @P_isShowAllEmployees BIT)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      DECLARE @Sql NVARCHAR(4000);

      IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
        DROP TABLE #tmp_pre_results;

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

      BEGIN TRY
          WITH Min_occ(project_employee_id, occupation_id)
               AS (SELECT     Occ.project_employee_id,
                              MIN(occupation_id) AS Occupation_id
                   FROM       Capspay.Em_Occupation occ
                   INNER JOIN Capspay.Em_Project_Employee proj_emp ON Proj_emp.project_employee_id = Occ.project_employee_id
                   WHERE      Proj_emp.project_id = @P_Project_Id
                              AND Occ.is_deleted = 0
                              AND Proj_emp.is_deleted = 0
							  and (@P_isShowAllEmployees=1 or (@P_isShowAllEmployees=0 and proj_emp.is_active=1))
                   GROUP      BY
                    Occ.project_employee_id),
               Occ(occupation_id, effective_date, occ_code, schedule_occupation_id, pay_rate, rate_units, hourly_pay_rate, hourly_ot_rate, is_pay_premium_ot, ot_premium_based_on, min_call_hrs,
               guarantee_days,
               guarantee_hours, prod_fee, prod_fee_cap, prod_fee_units, tk1_default, tk2_default, tk3_default, tk4_default, tk5_default, tk6_default, tk7_default, tk8_default, tk9_default,
               tk10_default,
               distant_pay_rate, distant_hourly_pay_rate, distant_hourly_ot_rate, distant_ot_premium_based_on, distant_guarantee_days, distant_guarantee_hours, distant_prod_fee, distant_prod_fee_cap,
               distant_tk1_default, distant_tk2_default, distant_tk3_default, distant_tk4_default, distant_tk5_default, distant_tk6_default, distant_tk7_default, distant_tk8_default,
               distant_tk9_default
               ,
               distant_tk10_default, project_employee_id, update_count)
               AS (SELECT     DISTINCT
                              Occ.occupation_id,
                              Occ.effective_date,
                              Sched_occ.occ_code,
                              Occ.schedule_occupation_id,
                              Occ.pay_rate,
                              Occ.rate_units,
                              Occ.hourly_pay_rate,
                              Occ.hourly_ot_rate,
                              Occ.is_pay_premium_ot,
                              Occ.ot_premium_based_on,
                              Occ.min_call_hrs,
                              Occ.guarantee_days,
                              Occ.guarantee_hours,
                              Occ.prod_fee,
                              Occ.prod_fee_cap,
                              Occ.prod_fee_units,
                              Occ.tk1_default,
                              Occ.tk2_default,
                              Occ.tk3_default,
                              Occ.tk4_default,
                              Occ.tk5_default,
                              Occ.tk6_default,
                              Occ.tk7_default,
                              Occ.tk8_default,
                              Occ.tk9_default,
                              Occ.tk10_default,
                              Occ.distant_pay_rate,
                              Occ.distant_hourly_pay_rate,
                              Occ.distant_hourly_ot_rate,
                              Occ.distant_ot_premium_based_on,
                              Occ.distant_guarantee_days,
                              Occ.distant_guarantee_hours,
                              Occ.distant_prod_fee,
                              Occ.distant_prod_fee_cap,
                              Occ.distant_tk1_default,
                              Occ.distant_tk2_default,
                              Occ.distant_tk3_default,
                              Occ.distant_tk4_default,
                              Occ.distant_tk5_default,
                              Occ.distant_tk6_default,
                              Occ.distant_tk7_default,
                              Occ.distant_tk8_default,
                              Occ.distant_tk9_default,
                              Occ.distant_tk10_default,
                              Occ.project_employee_id,
                              Occ.update_count
                   FROM       Capspay.Em_Occupation occ
                   INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON Occ.schedule_occupation_id = Sched_occ.schedule_occupation_id
                   INNER JOIN Capspay.Em_Project_Employee proj_emp ON Occ.project_employee_id = Proj_emp.project_employee_id
                                                                      AND Proj_emp.project_id = @P_Project_Id
                   WHERE      Occ.is_deleted = 0
                              AND Sched_occ.is_deleted = 0),
               Occ_in_use(project_employee_id, occupation_id, contract_id, union_contract_id, schedule_occupation_id)
               AS (SELECT     DISTINCT
                              tch.project_employee_id,
                              occ.occupation_id,
                              proj_emp.contract_id,
                              proj_emp.union_contract_id,
                              occ.schedule_occupation_id
                   FROM       Capspay.Tc_Timecard_Header tch
                   INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                     AND pb.is_deleted = 0
                   INNER JOIN Capspay.Em_Project_Employee proj_emp ON tch.project_employee_id = proj_emp.project_employee_id
                                                                      AND proj_emp.is_deleted = 0
                   INNER JOIN Capspay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
                                                           AND occ.is_deleted = 0
                   WHERE      proj_emp.project_id = @P_Project_Id
                              AND tch.is_deleted = 0
							  and (@P_isShowAllEmployees=1 or (@P_isShowAllEmployees=0 and proj_emp.is_active=1)))
          --Results Loading
          SELECT          Proj_emp.project_employee_id AS projectEmployeeId,
                          Cl_emp.last_name AS lastName,
                          Cl_emp.first_name AS firstName,
                          Cl_emp.ssn AS ssn,
                          Un.union_id AS unionId,
                          Sched.schedule_code AS scheduleCode,
                          Proj_emp.employee_id AS clientEmployeeId,
                          Proj_emp.contract_id AS contractId,
                          Proj_emp.union_contract_id AS contractUnionId,
                          Proj_emp.hire_location_id AS hireLocationId,
                          Proj_emp.schedule_id AS contractUnionScheduleId,
                          Proj_emp.wcomp_type_code AS workersCompensationType,
                          Proj_emp.is_on_producer_week AS isOnProducerWeek,
                          Proj_emp.is_overtime_exempt AS isOvertimeExempt,
                          Proj_emp.is_restrict_to_8_per_day AS isRestrictTo8PerDay,
                          Proj_emp.project_id AS projectId,
                          Proj_emp.is_allow_pay_below_scale AS isAllowPayBelowScale,
                          COALESCE(Proj_emp.is_pay_expense_sep_check, 0) AS isPayExpenseSepCheck,
                          Proj_emp.card_number AS cardNumber,
                          Proj_emp.is_active AS isActive,
                          Dpt.department_id AS departmentId,
                          Dpt.department_name AS amDepartment,
                          Proj_emp.is_deleted AS deleted,
                          Proj_emp.update_count AS updateCount,
                          Proj_emp.updated_by AS updateUser,
                          Usr.user_id AS userId,
                          Cont.contract_name AS contractName,
                          ISNULL(cont.is_active, 0) AS isContractActive,
                          Occ.occupation_id AS occupationId,
                          Occ.occ_code AS occupationCode,
                          Occ.schedule_occupation_id AS contractUnionScheduleOccupationId,
                          Occ.pay_rate AS payRate,
                          Occ.rate_units AS rateUnits,
                          Occ.hourly_pay_rate AS hourlyPayRate,
                          Occ.hourly_ot_rate AS hourlyOTRate,
                          Occ.is_pay_premium_ot AS isPayPremiumOT,
                          Occ.ot_premium_based_on AS payPremiumOTBasedOn,
                          Occ.min_call_hrs AS minimumCallHours,
                          Occ.guarantee_days AS guaranteeDays,
                          Occ.guarantee_hours AS guaranteeHours,
                          Occ.prod_fee AS productionFee,
                          Occ.prod_fee_cap AS productionFeeCap,
                          Occ.prod_fee_units AS productionFeeUnits,
                          Occ.tk1_default AS tk1Default,
                          Occ.tk2_default AS tk2Default,
                          Occ.tk3_default AS tk3Default,
                          Occ.tk4_default AS tk4Default,
                          Occ.tk5_default AS tk5Default,
                          Occ.tk6_default AS tk6Default,
                          Occ.tk7_default AS tk7Default,
                          Occ.tk8_default AS tk8Default,
                          Occ.tk9_default AS tk9Default,
                          Occ.tk10_default AS tk10Default,
                          COALESCE(Occ.distant_pay_rate, 0) AS distantPayRate,
                          COALESCE(Occ.distant_hourly_pay_rate, 0) AS distantHourlyPayRate,
                          COALESCE(Occ.distant_hourly_ot_rate, 0) AS distantHourlyOTRate,
                          COALESCE(Occ.distant_ot_premium_based_on, 0) AS distantPayPremiumOTBasedOn,
                          COALESCE(Occ.distant_guarantee_days, 0) AS distantGuaranteeDays,
                          COALESCE(Occ.distant_guarantee_hours, 0) AS distantGuaranteeHours,
                          COALESCE(Occ.distant_prod_fee, 0) AS distantProductionFee,
                          COALESCE(Occ.distant_prod_fee_cap, 0) AS distantProductionFeeCap,
                          Occ.distant_tk1_default AS distantTk1Default,
                          Occ.distant_tk2_default AS distantTk2Default,
                          Occ.distant_tk3_default AS distantTk3Default,
                          Occ.distant_tk4_default AS distantTk4Default,
                          Occ.distant_tk5_default AS distantTk5Default,
                          Occ.distant_tk6_default AS distantTk6Default,
                          Occ.distant_tk7_default AS distantTk7Default,
                          Occ.distant_tk8_default AS distantTk8Default,
                          Occ.distant_tk9_default AS distantTk9Default,
                          Occ.distant_tk10_default AS distantTk10Default,
                          COALESCE(Occ.update_count, 0) AS occUpdateCount,
                          IIF(Occ_in_use.project_employee_id IS NOT NULL, 1, 0) AS occupationInUse,
                          proj_emp.updated_on AS updateDatetime,
                          NULL AS totalCount,
                          '01-details' AS detailType,
                          ISNULL(eor.eor_employee_id, 0) AS eorEmployeeId,
						  eor.Employee_Type_Id AS employeeTypeId,
                          con.is_apply_producers_week AS isApplyProducersWeek,
						  proj_emp.notes AS notes,
						  proj_emp.Is_Pay_To_Agent AS isPayToAgent,
						  proj_emp.Agent_Id AS agentId,
						  proj_emp.Agent_Num AS agentNum,
						  emp_type.Employee_Type AS employeeType,
						  IIF(emp_type.Employee_Type_Id=2,corp.Corp_Name,'') AS corporationName,
						  Sched.Timecard_Type_Id AS timecardTypeId
          INTO            #tmp_pre_results
          FROM            Capspay.Em_Project_Employee proj_emp
          INNER JOIN      CapsPay.Hg_Contract con ON con.contract_id = proj_emp.contract_id
                                                     AND con.is_deleted = 0
          LEFT OUTER JOIN Capspay.Sys_Security_User usr ON Usr.security_user_id = Proj_emp.updated_by
          LEFT OUTER JOIN Capspay.Em_Employee cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id
                                                        AND Cl_emp.is_deleted = 0
          LEFT OUTER JOIN CapsPay.Eo_Eor_Employee eor ON eor.eor_employee_id = cl_emp.eor_employee_id
                                                         AND eor.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON Proj_emp.union_contract_id = Un_cont.union_contract_id
                                                               AND Un_cont.is_deleted = 0
          LEFT OUTER JOIN Capspay.Ax_Union_Local un ON Un_cont.union_local_id = Un.union_local_id
                                                       AND Un.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Contract cont ON Un_cont.contract_id = Cont.contract_id
          LEFT OUTER JOIN Capspay.Hg_Schedule sched ON Proj_emp.schedule_id = Sched.schedule_id
                                                       AND Sched.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Department dpt ON Proj_emp.department_id = Dpt.department_id
                                                       AND Dpt.is_deleted = 0
          LEFT OUTER JOIN Min_occ ON Proj_emp.project_employee_id = Min_occ.project_employee_id
          LEFT OUTER JOIN Occ ON Proj_emp.project_employee_id = Occ.project_employee_id
                                 AND Occ.occupation_id = Min_occ.occupation_id
          LEFT OUTER JOIN Occ_in_use ON proj_emp.project_employee_id = Occ_in_use.project_employee_id
                                        AND Occ_in_use.occupation_id = Occ.occupation_id
                                        AND Occ_in_use.contract_id = proj_emp.contract_id
                                        AND Occ_in_use.union_contract_id = proj_emp.union_contract_id
                                        AND Occ_in_use.schedule_occupation_id = Occ.schedule_occupation_id
		LEFT JOIN CapsPay.Aa_Employee_Type emp_type ON emp_type.Employee_Type_Id = eor.Employee_Type_Id
		AND emp_type.Is_Deleted=0 
		LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp ON corp.Eor_Loan_Out_Corp_Id = eor.Eor_Loan_Out_Corp_Id
		AND corp.Is_Deleted=0
          WHERE           Proj_emp.is_deleted = 0
                          AND Proj_emp.project_id = @P_Project_Id
						  and (@P_isShowAllEmployees=1 or (@P_isShowAllEmployees=0 and proj_emp.is_active=1))

          SELECT TOP 0 *
          INTO   #tmp_results
          FROM   #tmp_pre_results;

          ALTER TABLE #tmp_results
            ADD id INT IDENTITY;

          --Insert detail records
          SET @Sql = 'Insert INTO #tmp_results SELECT * FROM   #tmp_pre_results Where '
                     + @P_Filter + ' ORDER BY '
                     + ISNULL(@P_Order_By, 'Userid') + ' Offset '
                     + CONVERT(VARCHAR, @P_Offset)
                     + ' Rows FETCH Next '
                     + CONVERT(VARCHAR, @P_Pagelimit)
                     + ' Rows Only';

          EXECUTE sp_executesql
            @Sql;

          --Insert Total Record
          SET @Sql =
'INSERT INTO #tmp_results SELECT 0 AS Projectemployeeid,'''' AS Lastname,'''' AS Firstname,'''' AS Ssn,'''' AS Unionid,'''' AS Schedulecode,0 AS Employeeid,0 AS Contractid,0 AS Contractunionid,0 AS Hirelocationid,0 AS Contractunionscheduleid,'''' AS Workerscompensationtype,0 AS Isonproducerweek,0 AS Isovertimeexempt,0 AS Isrestrictto8perday,0 AS Projectid,0 AS Isallowpaybelowscale,0 AS Ispayexpensesepcheck,0 AS Cardnumber,0 AS Isactive,0 AS Departmentid,'''' AS Amdepartment,0 AS Deleted,0 AS Updatecount,0 AS Updateuser,0 AS Userid,'''' AS Contractname,0 AS isContractActive,0 AS Projectemployeeoccupationid,'''' AS Occupationcode,0 AS Contractunionscheduleoccupationid,0 AS Payrate,0 AS Rateunits,0 AS Hourlypayrate,0 AS Hourlyotrate,0 AS Ispaypremiumot,0 AS Paypremiumotbasedon,0 AS Minimumcallhours,0 AS Guaranteedays,0 AS Guaranteehours,0 AS Productionfee,0 AS Productionfeecap,0 AS Productionfeeunits,'''' AS Tk1default,'''' AS Tk2default,'''' AS Tk3default,'''' AS Tk4default,'''' AS Tk5default,'''' AS Tk6default,'''' AS Tk7default,'''' AS Tk8default,'''' AS Tk9default,'''' AS Tk10default,0 AS Distantpayrate,0 AS Distanthourlypayrate,0 AS Distanthourlyotrate,0 AS Distantpaypremiumotbasedon,0 AS Distantguaranteedays,0 AS Distantguaranteehours,0 AS Distantproductionfee,0 AS Distantproductionfeecap,'''' AS Distanttk1default,'''' AS Distanttk2default,'''' AS Distanttk3default,'''' AS Distanttk4default,'''' AS Distanttk5default,'''' AS Distanttk6default,'''' AS Distanttk7default,'''' AS Distanttk8default,'''' AS Distanttk9default,'''' AS Distanttk10default,0 AS Occupdatecount, '''' AS updateDatetime, 0 AS occ_in_use,COUNT(*) AS totalCount,''02-Totals'' AS Detail_type, 0 AS eorEmployeeId, 0 AS employeeTypeId, 0 AS isApplyProducersWeek, '''' AS notes,0 as isPayToAgent, 0 as agentid,0 as agentNum,'''' as employeeType,'''' as corporationName, 0 as timecardTypeId FROM   #tmp_pre_results Where '
+ @P_Filter

    EXECUTE sp_executesql
      @Sql;

    SELECT *
    FROM   #tmp_results
    ORDER  BY
      id;
END TRY

    BEGIN CATCH
        THROW;
    END CATCH

    IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
      DROP TABLE #tmp_pre_results;

    IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
      DROP TABLE #tmp_results;
END


GO


