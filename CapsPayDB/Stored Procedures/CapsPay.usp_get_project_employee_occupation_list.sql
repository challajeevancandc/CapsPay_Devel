SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_get_project_employee_occupation_list] (@P_Project_Employee_Id INT)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      BEGIN TRY
      ;WITH occinuse
	  AS(SELECT DISTINCT *
	  FROM (SELECT DISTINCT occ.Occupation_Id,proj_emp.Project_Employee_Id
	            FROM       Capspay.Em_Project_Employee proj_emp
          INNER JOIN Capspay.Em_Occupation occ ON Proj_emp.project_employee_id = Occ.project_employee_id AND occ.Is_Deleted=0
		  INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.Occupation_Id = occ.Occupation_Id 
										   AND tcg.Project_Employee_Id = proj_emp.Project_Employee_Id 
										   AND tcg.Is_Deleted=0
		  INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tch.Is_Deleted=0
          WHERE      proj_emp.is_deleted = 0
                     AND proj_emp.project_employee_id = @P_Project_Employee_Id
		  UNION ALL
          SELECT DISTINCT occ.Occupation_Id,proj_emp.Project_Employee_Id
	            FROM       Capspay.Em_Project_Employee proj_emp
          INNER JOIN Capspay.Em_Occupation occ ON Proj_emp.project_employee_id = Occ.project_employee_id AND occ.Is_Deleted=0
		  INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Project_Employee_Id = proj_emp.Project_Employee_Id AND tch.Occupation_Id = occ.Occupation_Id AND tch.Is_Deleted=0
          WHERE      Occ.is_deleted = 0
                     AND Occ.project_employee_id = @P_Project_Employee_Id
		  UNION ALL
          SELECT DISTINCT occ.Occupation_Id,proj_emp.Project_Employee_Id
	            FROM       Capspay.Em_Project_Employee proj_emp
          INNER JOIN Capspay.Em_Occupation occ ON Proj_emp.project_employee_id = Occ.project_employee_id AND occ.Is_Deleted=0
		  INNER JOIN CapsPay.Em_Project_Employee_Expense projempexp ON projempexp.Project_Employee_Id = proj_emp.Project_Employee_Id AND projempexp.Occupation_Id = occ.Occupation_Id AND projempexp.Is_Deleted=0		  
		  INNER JOIN CapsPay.vw_tc_expense tce ON tce.project_employee_expense_id = projempexp.Project_Employee_Expense_Id AND tce.Is_Deleted=0
		  INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tce.Timecard_Header_Id AND tch.Is_Deleted=0
          WHERE      Occ.is_deleted = 0
                     AND Occ.project_employee_id = @P_Project_Employee_Id) AS a)


          SELECT     Occ.occupation_id AS Occupationid,
                     Occ.effective_date AS Effectivedate,
                     Sched.schedule_code AS Schedulecode,

                     Sched_occ.occ_code AS Occupationcode,
					 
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
                     COALESCE(Occ.tk1_default, '') AS Tk1default,
                     COALESCE(Occ.tk2_default, '') AS Tk2default,
                     COALESCE(Occ.tk3_default, '') AS Tk3default,
                     COALESCE(Occ.tk4_default, '') AS Tk4default,
                     COALESCE(Occ.tk5_default, '') AS Tk5default,
                     COALESCE(Occ.tk6_default, '') AS Tk6default,
                     COALESCE(Occ.tk7_default, '') AS Tk7default,
                     COALESCE(Occ.tk8_default, '') AS Tk8default,
                     COALESCE(Occ.tk9_default, '') AS Tk9default,
                     COALESCE(Occ.tk10_default, '') AS Tk10default,
                     Sched.schedule_id AS Contractunionscheduleid,
                     Occ.prod_fee AS Productionfee,
                     Occ.prod_fee_cap AS Productionfeecap,
                     Occ.prod_fee_units AS Productionfeeunits,
                     COALESCE(Occ.distant_pay_rate, 0) AS Distantpayrate,
                     COALESCE(Occ.distant_hourly_pay_rate, 0) AS Distanthourlypayrate,
                     COALESCE(Occ.distant_hourly_ot_rate, 0) AS Distanthourlyotrate,
                     COALESCE(Occ.distant_ot_premium_based_on, 0) AS Distantpaypremiumotbasedon,
                     COALESCE(Occ.distant_guarantee_days, 0) AS Distantguaranteedays,
                     COALESCE(Occ.distant_guarantee_hours, 0) AS Distantguaranteehours,
                     COALESCE(Occ.distant_prod_fee, 0) AS Distantproductionfee,
                     COALESCE(Occ.distant_prod_fee_cap, 0) AS Distantproductionfeecap,
                     COALESCE(Occ.distant_tk1_default, '') AS Distanttk1default,
                     COALESCE(Occ.distant_tk2_default, '') AS Distanttk2default,
                     COALESCE(Occ.distant_tk3_default, '') AS Distanttk3default,
                     COALESCE(Occ.distant_tk4_default, '') AS Distanttk4default,
                     COALESCE(Occ.distant_tk5_default, '') AS Distanttk5default,
                     COALESCE(Occ.distant_tk6_default, '') AS Distanttk6default,
                     COALESCE(Occ.distant_tk7_default, '') AS Distanttk7default,
                     COALESCE(Occ.distant_tk8_default, '') AS Distanttk8default,
                     COALESCE(Occ.distant_tk9_default, '') AS Distanttk9default,
                     COALESCE(Occ.distant_tk10_default, '') AS Distanttk10default,
                     Occ.project_employee_id AS Projectemployeeid,
                     Occ.is_deleted AS Deleted,
                     Occ.update_count AS Updatecount,
                     Occ.updated_by AS Updateuser,
					 IIF(ISNULL(occinuse.Occupation_Id,0)=0, 'false', 'true') AS occInUse,
					 sched_occ.Description AS description
          FROM       Capspay.Em_Project_Employee proj_emp
          INNER JOIN Capspay.Em_Occupation occ ON Proj_emp.project_employee_id = Occ.project_employee_id
          INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON Occ.schedule_occupation_id = Sched_occ.schedule_occupation_id
                                                                 AND Proj_emp.schedule_id = Sched_occ.schedule_id
          INNER JOIN Capspay.Hg_Schedule sched ON Sched.schedule_id = Sched_occ.schedule_id
		  LEFT JOIN occinuse ON occinuse.Project_Employee_Id = proj_emp.Project_Employee_Id AND occinuse.Occupation_Id = occ.Occupation_Id
          WHERE      Occ.is_deleted = 0
                     AND Occ.project_employee_id = @P_Project_Employee_Id
      ORDER BY Occ.Occupation_id OFFSET 0 ROWS FETCH NEXT 8 ROWS ONLY
      
      END TRY

      BEGIN Catch 
          THROW;
      END Catch
  END

GO
