DROP PROCEDURE Capspay.Usp_get_proj_employee_list

Go

CREATE PROCEDURE Capspay.usp_get_proj_employee_list (@P_Project_Id          INT,
                                                     @P_Project_Employee_Id AS INT,
                                                     @P_Filter              VARCHAR(250),
                                                     @P_Order_By            VARCHAR(100),
                                                     @P_Offset              INT,
                                                     @P_Pagelimit           INT)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      DECLARE @Sql NVARCHAR(4000);

      IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
        DROP TABLE #tmp_pre_results;

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results;

      BEGIN Try
          WITH Min_occ(project_employee_id, occupation_id)
               AS (SELECT     Occ.project_employee_id,
                              MIN(occupation_id) AS Occupation_id
                   FROM       Capspay.Em_Occupation occ
                   INNER JOIN Capspay.Em_Project_Employee proj_emp ON Proj_emp.project_employee_id = Occ.project_employee_id
                   WHERE      ((0 = @P_Project_Employee_Id
                                AND Proj_emp.project_id = @P_Project_Id)
                                OR Proj_emp.project_employee_id = @P_Project_Employee_Id)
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
                   WHERE      tch.project_employee_id = @P_Project_Employee_Id)
          --Results Loading
          SELECT          Proj_emp.project_employee_id AS Projectemployeeid,
                          Cl_emp.last_name AS Lastname,
                          Cl_emp.first_name AS Firstname,
                          Cl_emp.ssn AS Ssn,
                          Un.union_id AS Unionid,
                          Sched.schedule_code AS Schedulecode,
                          Proj_emp.employee_id AS Employeeid,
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
                          Usr.user_id AS Userid,
                          Cont.contract_name AS Contractname,
                          Occ.occupation_id AS Projectemployeeoccupationid,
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
                          iif(Occ_in_use.project_employee_id IS NOT NULL, 1, 0) AS occ_in_use,
                          NULL AS totalCount,
                          '01-details' AS detailType
          INTO            #tmp_pre_results
          FROM            Capspay.Em_Project_Employee proj_emp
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
          LEFT JOIN       Occ_in_use ON Occ_in_use.project_employee_id = proj_emp.project_employee_id
                                        AND Occ_in_use.occupation_id = Occ.occupation_id
                                        AND Occ_in_use.contract_id = proj_emp.contract_id
                                        AND Occ_in_use.union_contract_id = proj_emp.union_contract_id
                                        AND Occ_in_use.schedule_occupation_id = Occ.schedule_occupation_id
          WHERE           Proj_emp.is_deleted = 0
                          AND (0 = @P_Project_Employee_Id
                               AND Proj_emp.project_id = @P_Project_Id
                                OR Proj_emp.project_employee_id = @P_Project_Employee_Id)

          SELECT TOP 0 *
          INTO   #tmp_results
          FROM   #tmp_pre_results;

          ALTER TABLE #tmp_results
            ADD id INT IDENTITY;

          --Insert detail records
          SET @Sql = 'Insert INTO #tmp_results SELECT * FROM   #tmp_pre_results'
                     + @P_Filter + ' ORDER BY '
                     + isnull(@P_Order_By, 'Userid') + ' Offset '
                     + CONVERT(VARCHAR, @P_Offset)
                     + ' Rows FETCH Next '
                     + CONVERT(VARCHAR, @P_Pagelimit)
                     + ' Rows Only';

          EXECUTE sp_executesql
            @Sql;

          --Insert Total Record
          SET @Sql =
'INSERT INTO #tmp_results SELECT 0 AS Projectemployeeid,'''' AS Lastname,'''' AS Firstname,'''' AS Ssn,'''' AS Unionid,'''' AS Schedulecode,0 AS Employeeid,0 AS Contractid,0 AS Contractunionid,0 AS Hirelocationid,0 AS Contractunionscheduleid,'''' AS Workerscompensationtype,0 AS Isonproducerweek,0 AS Isovertimeexempt,0 AS Isrestrictto8perday,0 AS Projectid,0 AS Isallowpaybelowscale,0 AS Ispayexpensesepcheck,0 AS Cardnumber,0 AS Isactive,0 AS Departmentid,'''' AS Amdepartment,0 AS Deleted,0 AS Updatecount,0 AS Updateuser,0 AS Userid,'''' AS Contractname,0 AS Projectemployeeoccupationid,'''' AS Occupationcode,0 AS Contractunionscheduleoccupationid,0 AS Payrate,0 AS Rateunits,0 AS Hourlypayrate,0 AS Hourlyotrate,0 AS Ispaypremiumot,0 AS Paypremiumotbasedon,0 AS Minimumcallhours,0 AS Guaranteedays,0 AS Guaranteehours,0 AS Productionfee,0 AS Productionfeecap,0 AS Productionfeeunits,'''' AS Tk1default,'''' AS Tk2default,'''' AS Tk3default,'''' AS Tk4default,'''' AS Tk5default,'''' AS Tk6default,'''' AS Tk7default,'''' AS Tk8default,'''' AS Tk9default,'''' AS Tk10default,0 AS Distantpayrate,0 AS Distanthourlypayrate,0 AS Distanthourlyotrate,0 AS Distantpaypremiumotbasedon,0 AS Distantguaranteedays,0 AS Distantguaranteehours,0 AS Distantproductionfee,0 AS Distantproductionfeecap,'''' AS Distanttk1default,'''' AS Distanttk2default,'''' AS Distanttk3default,'''' AS Distanttk4default,'''' AS Distanttk5default,'''' AS Distanttk6default,'''' AS Distanttk7default,'''' AS Distanttk8default,'''' AS Distanttk9default,'''' AS Distanttk10default,0 AS Occupdatecount,0 AS isEnforcePasswordExpire,0 AS occ_in_use,COUNT(*) AS totalCount,''02-Totals'' AS Detail_type FROM   #tmp_pre_results Where '
+ @P_Filter

    EXECUTE sp_executesql
      @Sql;

    SELECT *
    FROM   #tmp_results
    ORDER  BY
      id;
END Try

    BEGIN Catch
        THROW;
    END Catch

    IF OBJECT_ID('tempdb..#tmp_pre_results') IS NOT NULL
      DROP TABLE #tmp_pre_results;

    IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
      DROP TABLE #tmp_results;
END

Go 
