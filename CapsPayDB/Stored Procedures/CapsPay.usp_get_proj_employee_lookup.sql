SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_get_proj_employee_lookup](@P_Client_Employee_Id INT,
                                                          @P_Project_Id         INT)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      BEGIN TRY
          WITH Min_occ(project_employee_id, occupation_id)
               AS (SELECT     Occ.project_employee_id,
                              MIN(occupation_id) AS Occupation_id
                   FROM       Capspay.Em_Occupation occ
                   INNER JOIN Capspay.Em_Project_Employee proj_emp ON Proj_emp.project_employee_id = Occ.project_employee_id
                   WHERE      Proj_emp.project_id = @P_Project_Id
                              AND Proj_emp.employee_id = @P_Client_Employee_Id
                              AND Occ.is_deleted = 0
                              AND Proj_emp.is_deleted = 0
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
                                                                      AND Proj_emp.employee_id = @P_Client_Employee_Id
                   WHERE      Occ.is_deleted = 0
                              AND Sched_occ.is_deleted = 0),
               Occ_in_use(project_employee_id, occupation_id, contract_id, union_contract_id, schedule_occupation_id)
               AS (SELECT     DISTINCT
                              Tch.project_employee_id,
                              Occ.occupation_id,
                              Proj_emp.contract_id,
                              Proj_emp.union_contract_id,
                              Occ.schedule_occupation_id
                   FROM       Capspay.Tc_Timecard_Header tch
                   INNER JOIN Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                     AND Pb.is_deleted = 0
                   INNER JOIN Capspay.Em_Project_Employee proj_emp ON Tch.project_employee_id = Proj_emp.project_employee_id
                                                                      AND Proj_emp.is_deleted = 0
                   INNER JOIN Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                                                           AND Occ.is_deleted = 0
                   WHERE      Proj_emp.project_id = @P_Project_Id
                              AND Proj_emp.employee_id = @P_Client_Employee_Id)
          --Results Loading
          SELECT          Proj_emp.project_employee_id AS Projectemployeeid,
                          Cl_emp.last_name AS Lastname,
                          Cl_emp.first_name AS Firstname,
                          Cl_emp.ssn AS Ssn,
                          cl_emp.eor_employee_id AS eorEmployeeId,
                          Un.union_id AS Unionid,
                          Sched.schedule_code AS Schedulecode,
                          Proj_emp.employee_id AS Clientemployeeid,
                          Proj_emp.contract_id AS Contractid,
                          Proj_emp.union_contract_id AS Contractunionid,
                          Proj_emp.hire_location_id AS Hirelocationid,
                          Proj_emp.schedule_id AS Contractunionscheduleid,
                          Proj_emp.wcomp_type_code AS Workerscompensationtype,
                          Proj_emp.is_on_producer_week AS Isonproducerweek,
                          Proj_emp.is_overtime_exempt AS Isovertimeexempt,
                          Proj_emp.is_restrict_to_8_per_day AS Isrestrictto8perday,
                          Proj_emp.project_id AS Projectid,
                          Proj_emp.is_allow_pay_below_scale AS Isallowpaybelowscale,
                          COALESCE(Proj_emp.is_pay_expense_sep_check, 0) AS Ispayexpensesepcheck,
                          Proj_emp.card_number AS Cardnumber,
                          Proj_emp.is_active AS Isactive,
                          Dpt.department_id AS Departmentid,
                          Dpt.department_name AS Amdepartment,
                          Proj_emp.is_deleted AS Deleted,
                          Proj_emp.update_count AS Updatecount,
                          Proj_emp.updated_by AS Updateuser,
						  Proj_emp.Agent_Id AS agentId,
						  Proj_emp.Agent_Num AS agentNum,
						  Proj_emp.Is_Pay_To_Agent AS isPayToAgent,
                          Usr.user_id AS Userid,
                          Cont.contract_name AS Contractname,
                          Occ.occupation_id AS Occupationid,
                          Occ.occ_code AS Occupationcode,
                          Occ.schedule_occupation_id AS Contractunionscheduleoccupationid,
                          Occ.pay_rate AS Payrate,
                          Occ.rate_units AS Rateunits,
                          Occ.hourly_pay_rate AS Hourlypayrate,
                          Occ.hourly_ot_rate AS Hourlyotrate,
                          Occ.is_pay_premium_ot AS Ispaypremiumot,
                          Occ.ot_premium_based_on AS Paypremiumotbasedon,
                          Occ.min_call_hrs AS Minimumcallhours,
                          Occ.guarantee_days AS Guaranteedays,
                          Occ.guarantee_hours AS Guaranteehours,
                          Occ.prod_fee AS Productionfee,
                          Occ.prod_fee_cap AS Productionfeecap,
                          Occ.prod_fee_units AS Productionfeeunits,
                          Occ.tk1_default AS Tk1default,
                          Occ.tk2_default AS Tk2default,
                          Occ.tk3_default AS Tk3default,
                          Occ.tk4_default AS Tk4default,
                          Occ.tk5_default AS Tk5default,
                          Occ.tk6_default AS Tk6default,
                          Occ.tk7_default AS Tk7default,
                          Occ.tk8_default AS Tk8default,
                          Occ.tk9_default AS Tk9default,
                          Occ.tk10_default AS Tk10default,
                          COALESCE(Occ.distant_pay_rate, 0) AS Distantpayrate,
                          COALESCE(Occ.distant_hourly_pay_rate, 0) AS Distanthourlypayrate,
                          COALESCE(Occ.distant_hourly_ot_rate, 0) AS Distanthourlyotrate,
                          COALESCE(Occ.distant_ot_premium_based_on, 0) AS Distantpaypremiumotbasedon,
                          COALESCE(Occ.distant_guarantee_days, 0) AS Distantguaranteedays,
                          COALESCE(Occ.distant_guarantee_hours, 0) AS Distantguaranteehours,
                          COALESCE(Occ.distant_prod_fee, 0) AS Distantproductionfee,
                          COALESCE(Occ.distant_prod_fee_cap, 0) AS Distantproductionfeecap,
                          Occ.distant_tk1_default AS Distanttk1default,
                          Occ.distant_tk2_default AS Distanttk2default,
                          Occ.distant_tk3_default AS Distanttk3default,
                          Occ.distant_tk4_default AS Distanttk4default,
                          Occ.distant_tk5_default AS Distanttk5default,
                          Occ.distant_tk6_default AS Distanttk6default,
                          Occ.distant_tk7_default AS Distanttk7default,
                          Occ.distant_tk8_default AS Distanttk8default,
                          Occ.distant_tk9_default AS Distanttk9default,
                          Occ.distant_tk10_default AS Distanttk10default,
                          COALESCE(Occ.update_count, 0) AS Occupdatecount,
                          IIF(Occ_in_use.project_employee_id IS NOT NULL, 1, 0) AS Occupationinuse,
                          Proj_emp.updated_on AS Updatedatetime,
                          con.is_apply_producers_week AS isApplyProducersWeek,
                          NULL AS Totalcount,
                          '01-details' AS Detailtype,
						   proj_emp.notes AS notes
          FROM            Capspay.Em_Project_Employee proj_emp
          INNER JOIN      CapsPay.Hg_Contract con ON con.contract_id = proj_emp.contract_id
                                                     AND con.is_deleted = 0
          LEFT OUTER JOIN Capspay.Sys_Security_User usr ON Usr.security_user_id = Proj_emp.updated_by
          INNER JOIN      Capspay.Em_Employee cl_emp ON Proj_emp.employee_id = Cl_emp.employee_id
                                                        AND Cl_emp.is_deleted = 0
          INNER JOIN      Capspay.Hg_Union_Contract un_cont ON Proj_emp.union_contract_id = Un_cont.union_contract_id
                                                               AND Un_cont.is_deleted = 0
          INNER JOIN      Capspay.Ax_Union_Local un ON Un.union_local_id = Un_cont.union_local_id
                                                       AND Un.is_deleted = 0
          LEFT OUTER JOIN Capspay.Hg_Contract cont ON Cont.contract_id = Un_cont.contract_id
          LEFT OUTER JOIN Capspay.Hg_Schedule sched ON Sched.schedule_id = Proj_emp.schedule_id
                                                       AND Sched.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Department dpt ON Dpt.department_id = Proj_emp.department_id
                                                       AND Dpt.is_deleted = 0
          LEFT OUTER JOIN Min_occ ON Min_occ.project_employee_id = Proj_emp.project_employee_id
          LEFT OUTER JOIN Occ ON Occ.project_employee_id = Proj_emp.project_employee_id
                                 AND Occ.occupation_id = Min_occ.occupation_id
          LEFT JOIN       Occ_in_use ON Occ_in_use.project_employee_id = Proj_emp.project_employee_id
                                        AND Occ_in_use.occupation_id = Occ.occupation_id
                                        AND Occ_in_use.contract_id = Proj_emp.contract_id
                                        AND Occ_in_use.union_contract_id = Proj_emp.union_contract_id
                                        AND Occ_in_use.schedule_occupation_id = Occ.schedule_occupation_id
          WHERE           Proj_emp.is_deleted = 0
                          AND Proj_emp.project_id = @P_Project_Id
                          AND Cl_emp.employee_id = @P_Client_Employee_Id
          ORDER           BY
            Proj_emp.updated_on DESC 
		  OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO