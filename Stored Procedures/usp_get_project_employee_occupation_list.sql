DROP PROCEDURE [Capspay].[usp_get_project_employee_occupation_list]

Go

CREATE PROCEDURE [Capspay].[usp_get_project_employee_occupation_list] (@P_Project_Employee_Id            INT)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      BEGIN Try
          SELECT     Occ.Occupation_id AS projectEmployeeOccupationId,
                     Occ.Effective_date AS effectiveDate,
                     Sched.Schedule_code AS scheduleCode,
                     Sched_occ.Occ_code AS occupationCode,
                     Occ.Schedule_occupation_id AS contractUnionScheduleOccupationId,
                     Occ.Pay_rate AS payRate,
                     Occ.Rate_units AS rateUnits,
                     Occ.Hourly_pay_rate AS hourlyPayRate,
                     Occ.Hourly_ot_rate AS hourlyOTRate,
                     Occ.Is_pay_premium_ot AS isPayPremiumOT,
                     Occ.Ot_premium_based_on AS payPremiumOTBasedOn,
                     Occ.Min_call_hrs AS minimumCallHours,
                     Occ.Guarantee_days AS guaranteeDays,
                     Occ.Guarantee_hours AS guaranteeHours,
                     COALESCE(Occ.Tk1_default, '') AS tk1Default,
                     COALESCE(Occ.Tk2_default, '') AS tk2Default,
                     COALESCE(Occ.Tk3_default, '') AS tk3Default,
                     COALESCE(Occ.Tk4_default, '') AS tk4Default,
                     COALESCE(Occ.Tk5_default, '') AS tk5Default,
                     COALESCE(Occ.Tk6_default, '') AS tk6Default,
                     COALESCE(Occ.Tk7_default, '') AS tk7Default,
                     COALESCE(Occ.Tk8_default, '') AS tk8Default,
                     COALESCE(Occ.Tk9_default, '') AS tk9Default,
                     COALESCE(Occ.Tk10_default, '') AS tk10Default,
                     Sched.Schedule_id AS contractUnionScheduleId,
                     Occ.Prod_fee AS productionFee,
                     Occ.Prod_fee_cap AS productionFeeCap,
                     Occ.Prod_fee_units AS productionFeeUnits,
                     COALESCE(Occ.Distant_pay_rate, 0) AS distantPayRate,
                     COALESCE(Occ.Distant_hourly_pay_rate, 0) AS distantHourlyPayRate,
                     COALESCE(Occ.Distant_hourly_ot_rate, 0) AS distantHourlyOTRate,
                     COALESCE(Occ.Distant_ot_premium_based_on, 0) AS distantPayPremiumOTBasedOn,
                     COALESCE(Occ.Distant_guarantee_days, 0) AS distantGuaranteeDays,
                     COALESCE(Occ.Distant_guarantee_hours, 0) AS distantGuaranteeHours,
                     COALESCE(Occ.Distant_prod_fee, 0) AS distantProductionFee,
                     COALESCE(Occ.Distant_prod_fee_cap, 0) AS distantProductionFeeCap,
                     COALESCE(Occ.Distant_tk1_default, '') AS distantTk1Default,
                     COALESCE(Occ.Distant_tk2_default, '') AS distantTk2Default,
                     COALESCE(Occ.Distant_tk3_default, '') AS distantTk3Default,
                     COALESCE(Occ.Distant_tk4_default, '') AS distantTk4Default,
                     COALESCE(Occ.Distant_tk5_default, '') AS distantTk5Default,
                     COALESCE(Occ.Distant_tk6_default, '') AS distantTk6Default,
                     COALESCE(Occ.Distant_tk7_default, '') AS distantTk7Default,
                     COALESCE(Occ.Distant_tk8_default, '') AS distantTk8Default,
                     COALESCE(Occ.Distant_tk9_default, '') AS distantTk9Default,
                     COALESCE(Occ.Distant_tk10_default, '') AS distantTk10Default,
                     Occ.Project_employee_id AS projectEmployeeId,
                     Occ.Is_deleted AS deleted,
                     Occ.Update_count AS updateCount,
                     Occ.Updated_by AS updateUser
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
