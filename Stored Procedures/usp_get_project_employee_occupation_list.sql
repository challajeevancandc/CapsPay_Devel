DROP PROCEDURE [Capspay].[usp_get_project_employee_occupation_list]
GO
CREATE PROCEDURE [Capspay].[usp_get_project_employee_occupation_list] (@P_Project_Employee_Id            INT,
                                                                   @P_Project_Employee_Occupation_Id INT)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      BEGIN Try
          SELECT     Occ.Occupation_id AS Projectemployeeoccupationid,
                     Occ.Effective_date AS Effectivedate,
                     Sched.Schedule_code AS Schedulecode,
                     Sched_occ.Occ_code AS Occupationcode,
                     Occ.Schedule_occupation_id AS Contractunionscheduleoccupationid,
                     Occ.Pay_rate AS Payrate,
                     Occ.Rate_units AS Rateunits,
                     Occ.Hourly_pay_rate AS Hourlypayrate,
                     Occ.Hourly_ot_rate AS Hourlyotrate,
                     Occ.Is_pay_premium_ot AS Ispaypremiumot,
                     Occ.Ot_premium_based_on AS Paypremiumotbasedon,
                     Occ.Min_call_hrs AS Minimumcallhours,
                     Occ.Guarantee_days AS Guaranteedays,
                     Occ.Guarantee_hours AS Guaranteehours,
                     COALESCE(Occ.Tk1_default, '') AS Tk1default,
                     COALESCE(Occ.Tk2_default, '') AS Tk2default,
                     COALESCE(Occ.Tk3_default, '') AS Tk3default,
                     COALESCE(Occ.Tk4_default, '') AS Tk4default,
                     COALESCE(Occ.Tk5_default, '') AS Tk5default,
                     COALESCE(Occ.Tk6_default, '') AS Tk6default,
                     COALESCE(Occ.Tk7_default, '') AS Tk7default,
                     COALESCE(Occ.Tk8_default, '') AS Tk8default,
                     COALESCE(Occ.Tk9_default, '') AS Tk9default,
                     COALESCE(Occ.Tk10_default, '') AS Tk10default,
                     Sched.Schedule_id AS Contractunionscheduleid,
                     Occ.Prod_fee AS Productionfee,
                     Occ.Prod_fee_cap AS Productionfeecap,
                     Occ.Prod_fee_units AS Productionfeeunits,
                     COALESCE(Occ.Distant_pay_rate, 0) AS Distantpayrate,
                     COALESCE(Occ.Distant_hourly_pay_rate, 0) AS Distanthourlypayrate,
                     COALESCE(Occ.Distant_hourly_ot_rate, 0) AS Distanthourlyotrate,
                     COALESCE(Occ.Distant_ot_premium_based_on, 0) AS Distantpaypremiumotbasedon,
                     COALESCE(Occ.Distant_guarantee_days, 0) AS Distantguaranteedays,
                     COALESCE(Occ.Distant_guarantee_hours, 0) AS Distantguaranteehours,
                     COALESCE(Occ.Distant_prod_fee, 0) AS Distantproductionfee,
                     COALESCE(Occ.Distant_prod_fee_cap, 0) AS Distantproductionfeecap,
                     COALESCE(Occ.Distant_tk1_default, '') AS Distanttk1default,
                     COALESCE(Occ.Distant_tk2_default, '') AS Distanttk2default,
                     COALESCE(Occ.Distant_tk3_default, '') AS Distanttk3default,
                     COALESCE(Occ.Distant_tk4_default, '') AS Distanttk4default,
                     COALESCE(Occ.Distant_tk5_default, '') AS Distanttk5default,
                     COALESCE(Occ.Distant_tk6_default, '') AS Distanttk6default,
                     COALESCE(Occ.Distant_tk7_default, '') AS Distanttk7default,
                     COALESCE(Occ.Distant_tk8_default, '') AS Distanttk8default,
                     COALESCE(Occ.Distant_tk9_default, '') AS Distanttk9default,
                     COALESCE(Occ.Distant_tk10_default, '') AS Distanttk10default,
                     Occ.Project_employee_id AS Projectemployeeid,
                     Occ.Is_deleted AS Deleted,
                     Occ.Update_count AS Updatecount,
                     Occ.Updated_by AS Updateuser
          FROM       Capspay.Em_project_employee proj_emp
          INNER JOIN Capspay.Em_occupation occ ON Proj_emp.Project_employee_id = Occ.Project_employee_id
          INNER JOIN Capspay.Hg_schedule_occupation sched_occ ON Occ.Schedule_occupation_id = Sched_occ.Schedule_occupation_id
                                                                 AND Proj_emp.Schedule_id = Sched_occ.Schedule_id
          INNER JOIN Capspay.Hg_schedule sched ON Sched.Schedule_id = Sched_occ.Schedule_id
          WHERE      Occ.Is_deleted = 0
                     AND Occ.Project_employee_id = @P_Project_Employee_Id
      ORDER BY Occ.Occupation_id Offset 0 Rows FETCH Next 8 Rows Only
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END
