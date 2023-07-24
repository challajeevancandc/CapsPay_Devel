SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_gtn_employee_totals_for_period_by_union_ded_eff_date] @P_Invoice_Group_Id   BIGINT,
                                                                                      @P_Timecard_Header_Id BIGINT,
                                                                                      @P_Eor_Employee_Id    INT,
                                                                                      @P_Union_Contract_Id  SMALLINT,
                                                                                      @P_Employee_Type_Id   SMALLINT,
                                                                                      @P_Union_Local_Id     INT,
                                                                                      @P_Work_Period        INT,
                                                                                      @P_Effective_Date     DATE
AS
    SPROC:

  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          IF @P_Invoice_Group_Id IS NULL
              OR @P_Timecard_Header_Id IS NULL
              OR @P_Eor_Employee_Id IS NULL
            RETURN;

			DROP TABLE IF EXISTS #tmp_gross_lines_for_crew_card
			DROP TABLE IF EXISTS #tmp_gross_lines_for_hour_card
			DROP TABLE IF EXISTS #tmp_gross_lines

          SELECT *
          INTO   #tmp_gross_lines_for_crew_card
          FROM   (SELECT     DISTINCT
		                     tcg.Timecard_Gross_Id,
							 NULL AS Timecard_Expense_Id,
							 NULL AS Timecard_Other_Pay_Id,
                             tch.timecard_header_id,
                             tcd.timecard_day_id,
                             cont.contract_id,
                             un.union_local_id,
                             isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                             tcg.g_gross AS pay_amount,
                             tcg.g_mult AS multiplier,
                             tcg.actual_work_hours,
                             tcg.scale,
                             tcg.is_taxable,
                             tcg.is_pensionable AS is_fringeable,
                             tcg.is_vacationable AS is_vacation,
                             tcg.is_holidayable AS is_holiday,
                             tcg.is_feesable,
                             tcg.g_hours AS pay_units,
                             tcg.hourly_scale_rate,
                             tcg.benefit_hourly_scale_rate,
                             tcg.pay_type_id,
                             tcg.pay_type_code AS Pay_Type_Code,
                             tcg.is_deleted,
							 scale_rate.Is_Presumed_Salary,
							 scale_rate.Presumed_Salary,
							 ROW_NUMBER() OVER (PARTITION BY (isnull(tcg.work_start_date, tcd.g_date)) ORDER BY tcg.Pay_Type,tcg.Timecard_Gross_Id) AS Row_num
                  FROM       CapsPay.Tc_Timecard_Header tch ( NOLOCK )
                  INNER JOIN CapsPay.Tc_Timecard_Day tcd ( NOLOCK ) ON tch.timecard_header_id = tcd.timecard_header_id
                                                                       AND tcd.is_deleted = 0
                  INNER JOIN CapsPay.vw_tc_timecard_gross tcg ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                         AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                         AND tcg.is_deleted = 0
                  INNER JOIN Capspay.Hg_Contract cont (Nolock) ON cont.contract_id = isnull(tcg.contract_id, tch.contract_id)
                                                                  AND cont.is_deleted = 0
                  INNER JOIN Capspay.Ax_Union_Local un (Nolock) ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                                   AND un.is_deleted = 0
                  INNER JOIN Capspay.Hg_Scale_Rate scale_rate ON tcg.schedule_occupation_id = Scale_rate.schedule_occupation_id  
                                                                AND Scale_rate.is_deleted = 0  
                  WHERE      tch.timecard_header_id = @P_Timecard_Header_Id
                             AND tch.is_deleted = 0
							  AND tch.Timecard_Type_Id != 5
                 AND Scale_rate.scale_rate_id = (SELECT TOP(1) T2.scale_rate_id  
                                                 FROM   Capspay.Hg_Scale_Rate t2  
                                                 WHERE  T2.schedule_occupation_id = Scale_rate.schedule_occupation_id  
                                                        AND T2.is_deleted = 0  
                                                        AND T2.effective_date <= Isnull(Tcg.work_start_date, Tcd.g_date)  
                                                 ORDER  BY T2.effective_date DESC,  
                                                           T2.updated_on DESC,  
                                                           T2.scale_rate_id DESC)
                  UNION ALL
                  SELECT     DISTINCT
				             tcg.Timecard_Gross_Id,
							 NULL,
							 NULL,
                             tch.timecard_header_id,
                             NULL AS timecard_day_id,
                             cont.contract_id,
                             un.union_local_id,
                             tcg.work_start_date AS Work_Start_Date,
                             tcg.g_gross AS pay_amount,
                             tcg.g_mult AS multiplier,
                             tcg.actual_work_hours,
                             tcg.scale,
                             tcg.is_taxable,
                             tcg.is_pensionable AS is_fringeable,
                             tcg.is_vacationable AS is_vacation,
                             tcg.is_holidayable AS is_holiday,
                             tcg.is_feesable,
                             tcg.g_hours AS pay_units,
                             tcg.hourly_scale_rate,
                             tcg.benefit_hourly_scale_rate,
                             tcg.pay_type_id,
                             tcg.pay_type_code AS Pay_Type_Code,
                             tcg.is_deleted,
							 scale_rate.Is_Presumed_Salary,
							 scale_rate.Presumed_Salary,
							 ROW_NUMBER() OVER (PARTITION BY (tcg.work_start_date) ORDER BY tcg.Pay_Type,tcg.Timecard_Gross_Id) AS Row_num
                  FROM       CapsPay.Tc_Timecard_Header tch
				  INNER JOIN CapsPay.Tc_Timecard_Day tcd ( NOLOCK ) ON tch.timecard_header_id = tcd.timecard_header_id
                                                                       AND tcd.is_deleted = 0
                  INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                              AND tcg.is_deleted = 0
                  INNER JOIN Capspay.Hg_Contract cont (Nolock) ON cont.contract_id = isnull(tcg.contract_id, tch.contract_id)
                                                                  AND cont.is_deleted = 0
                  INNER JOIN Capspay.Ax_Union_Local un (Nolock) ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                                   AND un.is_deleted = 0
                    INNER JOIN Capspay.Hg_Scale_Rate scale_rate ON tcg.schedule_occupation_id = Scale_rate.schedule_occupation_id  
                                                                AND Scale_rate.is_deleted = 0  
                  WHERE      tch.timecard_header_id = @P_Timecard_Header_Id
                             AND tch.is_deleted = 0
							 AND tch.Timecard_Type_Id != 5
                             AND tcg.timecard_day_id IS NULL
							 AND Scale_rate.scale_rate_id = (SELECT TOP(1) T2.scale_rate_id  
                                                 FROM   Capspay.Hg_Scale_Rate t2  
                                                 WHERE  T2.schedule_occupation_id = Scale_rate.schedule_occupation_id  
                                                        AND T2.is_deleted = 0  
                                                        AND T2.effective_date <= Isnull(Tcg.work_start_date, Tcd.g_date)  
                                                 ORDER  BY T2.effective_date DESC,  
                                                           T2.updated_on DESC,  
                                                           T2.scale_rate_id DESC)




                  UNION ALL
                  SELECT     DISTINCT
				             NULL,
							 tce.Timecard_Expense_Id,
							 NULL,
                             tch.timecard_header_id,
                             NULL AS timecard_day_id,
                             cont.contract_id,
                             un.union_local_id,
                             tce.expense_date AS Work_Start_Date,
                             tce.expense_amount AS pay_amount,
                             100 AS multiplier,
                             0 AS actual_work_hours,
                             tce.scale AS scale,
                             tce.is_taxable,
                             tce.is_fringeable AS is_fringeable,
                             tce.is_vacation AS is_vacation,
                             tce.is_holiday AS is_holiday,
                             tce.is_feesable AS is_feesable,
                             tce.expense_quantity AS pay_units,
                             0 AS hourly_scale_rate,
                             0 AS benefit_hourly_scale_rate,
                             tce.pay_type_id,
                             exp_def.expense_code AS Pay_Type_Code,
                             tce.is_deleted,
							 scale_rate.Is_Presumed_Salary,
							 scale_rate.Presumed_Salary,
							 ROW_NUMBER() OVER (PARTITION BY (tce.expense_date) ORDER BY tcg.Pay_Type,tce.Timecard_Expense_Id) AS Row_num
                  FROM       CapsPay.Tc_Timecard_Header tch
				  INNER JOIN CapsPay.Tc_Timecard_Day tcd ( NOLOCK ) ON tch.timecard_header_id = tcd.timecard_header_id
                                                                       AND tcd.is_deleted = 0
				  INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id  
                                                              AND tcg.is_deleted = 0  
                  INNER JOIN CapsPay.vw_tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                       AND tce.is_deleted = 0
                  INNER JOIN Capspay.Hg_Contract cont (Nolock) ON cont.contract_id = tch.contract_id
                                                                  AND cont.is_deleted = 0
                  INNER JOIN Capspay.Ax_Union_Local un (Nolock) ON un.union_local_id = tch.union_local_id
                                                                   AND un.is_deleted = 0
                  INNER JOIN Capspay.As_Expense_Definition exp_def ( NOLOCK ) ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                                 AND exp_def.is_deleted = 0
                 INNER JOIN Capspay.Hg_Scale_Rate scale_rate ON tce.schedule_occupation_id = Scale_rate.schedule_occupation_id  
                                                                AND Scale_rate.is_deleted = 0  
                  WHERE      tch.timecard_header_id = @P_Timecard_Header_Id
                             AND tch.is_deleted = 0
							 AND tch.Timecard_Type_Id != 5
                 AND Scale_rate.scale_rate_id = (SELECT TOP(1) T2.scale_rate_id  
                                                 FROM   Capspay.Hg_Scale_Rate t2  
                                                 WHERE  T2.schedule_occupation_id = Scale_rate.schedule_occupation_id  
                                                        AND T2.is_deleted = 0  
                                                        AND T2.effective_date <= Isnull(tce.Expense_Date, Tcd.g_date)  
                                                 ORDER  BY T2.effective_date DESC,  
                                                           T2.updated_on DESC,  
                                                           T2.scale_rate_id DESC)
                  UNION ALL
                  SELECT     DISTINCT
				             NULL,
				             NULL,
				             tco.Timecard_Other_Pay_Id,
                             tch.timecard_header_id,
                             NULL AS timecard_day_id,
                             cont.contract_id,
                             un.union_local_id,
                             tco.other_pay_date AS Work_Start_Date,
                             tco.other_pay_total_gross AS pay_amount,
                             100 AS multiplier,
                             0 AS actual_work_hours,
                             tco.scale AS scale,
                             tco.is_taxable AS is_taxable,
                             tco.is_fringeable AS is_fringeable,
                             tco.is_vacation AS is_vacation,
                             tco.is_holiday AS is_holiday,
                             tco.is_feesable AS is_feesable,
                             tco.other_pay_quantity AS pay_units,
                             0 AS hourly_scale_rate,
                             0 AS benefit_hourly_scale_rate,
                             tco.pay_type_id,
                             other_pay_def.other_pay_code AS Pay_Type_Code,
                             tco.is_deleted,
							 scale_rate.Is_Presumed_Salary,
							 scale_rate.Presumed_Salary,
							 ROW_NUMBER() OVER (PARTITION BY (tco.other_pay_date) ORDER BY tco.Timecard_Other_Pay_Id) AS Row_num
                  FROM       CapsPay.Tc_Timecard_Header tch
				  INNER JOIN CapsPay.Tc_Timecard_Day tcd ( NOLOCK ) ON tch.timecard_header_id = tcd.timecard_header_id
                                                                       AND tcd.is_deleted = 0
                  INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                         AND tco.is_deleted = 0
                  INNER JOIN Capspay.Hg_Contract cont (Nolock) ON cont.contract_id = tch.contract_id
                                                                  AND cont.is_deleted = 0
                  INNER JOIN Capspay.Ax_Union_Local un (Nolock) ON un.union_local_id = tch.union_local_id
                                                                   AND un.is_deleted = 0
                  INNER JOIN Capspay.As_Other_Pay_Definition other_pay_def ( NOLOCK ) ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                                         AND other_pay_def.is_deleted = 0
                  INNER JOIN Capspay.Hg_Scale_Rate scale_rate ON tco.schedule_occupation_id = Scale_rate.schedule_occupation_id  
                                                                AND Scale_rate.is_deleted = 0  
                  WHERE      tch.timecard_header_id = @P_Timecard_Header_Id
                             AND tch.is_deleted = 0
							 AND tch.Timecard_Type_Id != 5
							 AND Scale_rate.scale_rate_id = (
												SELECT TOP(1) T2.scale_rate_id  
                                                 FROM   Capspay.Hg_Scale_Rate t2  
                                                 WHERE  T2.schedule_occupation_id = Scale_rate.schedule_occupation_id  
                                                        AND T2.is_deleted = 0  
                                                        AND T2.effective_date <= Isnull(tco.Other_Pay_Date, Tcd.g_date)  
                                                 ORDER  BY T2.effective_date DESC,  
                                                           T2.updated_on DESC,  
                                                           T2.scale_rate_id DESC)
																		) AS tcg_crew_card

		  SELECT *
		 INTO   #tmp_gross_lines_for_hourcard
          FROM   (SELECT     DISTINCT
		                     tcg.Timecard_Gross_Id,
							 NULL AS Timecard_Expense_Id,
							 NULL AS Timecard_Other_Pay_Id,
                             tch.timecard_header_id,
                             tcd.timecard_day_id,
                             cont.contract_id,
                             un.union_local_id,
                             isnull(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                             tcg.g_gross AS pay_amount,
                             tcg.g_mult AS multiplier,
                             tcg.actual_work_hours,
                             tcg.scale,
                             tcg.is_taxable,
                             tcg.is_pensionable AS is_fringeable,
                             tcg.is_vacationable AS is_vacation,
                             tcg.is_holidayable AS is_holiday,
                             tcg.is_feesable,
                             tcg.g_hours AS pay_units,
                             tcg.hourly_scale_rate,
                             tcg.benefit_hourly_scale_rate,
                             tcg.pay_type_id,
                             tcg.pay_type_code AS Pay_Type_Code,
                             tcg.is_deleted,
							 scale_rate.Is_Presumed_Salary,
							 scale_rate.Presumed_Salary
                  FROM       CapsPay.Tc_Timecard_Header tch ( NOLOCK )
                  INNER JOIN CapsPay.Tc_Timecard_Day tcd ( NOLOCK ) ON tch.timecard_header_id = tcd.timecard_header_id
                                                                       AND tcd.is_deleted = 0
                  INNER JOIN CapsPay.vw_tc_timecard_gross tcg ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                         AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                         AND tcg.is_deleted = 0
                  INNER JOIN Capspay.Hg_Contract cont (Nolock) ON cont.contract_id = isnull(tcg.contract_id, tch.contract_id)
                                                                  AND cont.is_deleted = 0
                  INNER JOIN Capspay.Ax_Union_Local un (Nolock) ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                                   AND un.is_deleted = 0
                  INNER JOIN Capspay.Hg_Scale_Rate scale_rate ON tcg.schedule_occupation_id = Scale_rate.schedule_occupation_id  
                                                                AND Scale_rate.is_deleted = 0  
                  WHERE      tch.timecard_header_id = @P_Timecard_Header_Id
                             AND tch.is_deleted = 0
							 AND tch.Timecard_Type_Id = 5
                 AND Scale_rate.scale_rate_id = (SELECT TOP(1) T2.scale_rate_id  
                                                 FROM   Capspay.Hg_Scale_Rate t2  
                                                 WHERE  T2.schedule_occupation_id = Scale_rate.schedule_occupation_id  
                                                        AND T2.is_deleted = 0  
                                                        AND T2.effective_date <= Isnull(Tcg.work_start_date, Tcd.g_date)  
                                                 ORDER  BY T2.effective_date DESC,  
                                                           T2.updated_on DESC,  
                                                           T2.scale_rate_id DESC)
                  UNION ALL
                  SELECT     DISTINCT
				             tcg.Timecard_Gross_Id,
							 NULL,
							 NULL,
                             tch.timecard_header_id,
                             NULL AS timecard_day_id,
                             cont.contract_id,
                             un.union_local_id,
                             tcg.work_start_date AS Work_Start_Date,
                             tcg.g_gross AS pay_amount,
                             tcg.g_mult AS multiplier,
                             tcg.actual_work_hours,
                             tcg.scale,
                             tcg.is_taxable,
                             tcg.is_pensionable AS is_fringeable,
                             tcg.is_vacationable AS is_vacation,
                             tcg.is_holidayable AS is_holiday,
                             tcg.is_feesable,
                             tcg.g_hours AS pay_units,
                             tcg.hourly_scale_rate,
                             tcg.benefit_hourly_scale_rate,
                             tcg.pay_type_id,
                             tcg.pay_type_code AS Pay_Type_Code,
                             tcg.is_deleted,
							 scale_rate.Is_Presumed_Salary,
							 scale_rate.Presumed_Salary
                  FROM       CapsPay.Tc_Timecard_Header tch
				  INNER JOIN CapsPay.Tc_Timecard_Day tcd ( NOLOCK ) ON tch.timecard_header_id = tcd.timecard_header_id
                                                                       AND tcd.is_deleted = 0
                  INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                              AND tcg.is_deleted = 0
                  INNER JOIN Capspay.Hg_Contract cont (Nolock) ON cont.contract_id = isnull(tcg.contract_id, tch.contract_id)
                                                                  AND cont.is_deleted = 0
                  INNER JOIN Capspay.Ax_Union_Local un (Nolock) ON un.union_local_id = isnull(tcg.union_local_id, tch.union_local_id)
                                                                   AND un.is_deleted = 0
                    INNER JOIN Capspay.Hg_Scale_Rate scale_rate ON tcg.schedule_occupation_id = Scale_rate.schedule_occupation_id  
                                                                AND Scale_rate.is_deleted = 0  
                  WHERE      tch.timecard_header_id = @P_Timecard_Header_Id
                             AND tch.is_deleted = 0
							 AND tch.Timecard_Type_Id = 5
                             AND tcg.timecard_day_id IS NULL
							 AND Scale_rate.scale_rate_id = (SELECT TOP(1) T2.scale_rate_id  
                                                 FROM   Capspay.Hg_Scale_Rate t2  
                                                 WHERE  T2.schedule_occupation_id = Scale_rate.schedule_occupation_id  
                                                        AND T2.is_deleted = 0  
                                                        AND T2.effective_date <= Isnull(Tcg.work_start_date, Tcd.g_date)  
                                                 ORDER  BY T2.effective_date DESC,  
                                                           T2.updated_on DESC,  
                                                           T2.scale_rate_id DESC)




                  UNION ALL
                  SELECT     DISTINCT
				             NULL,
							 tce.Timecard_Expense_Id,
							 NULL,
                             tch.timecard_header_id,
                             NULL AS timecard_day_id,
                             cont.contract_id,
                             un.union_local_id,
                             tce.expense_date AS Work_Start_Date,
                             tce.expense_amount AS pay_amount,
                             100 AS multiplier,
                             0 AS actual_work_hours,
                             tce.scale AS scale,
                             tce.is_taxable,
                             tce.is_fringeable AS is_fringeable,
                             tce.is_vacation AS is_vacation,
                             tce.is_holiday AS is_holiday,
                             tce.is_feesable AS is_feesable,
                             tce.expense_quantity AS pay_units,
                             0 AS hourly_scale_rate,
                             0 AS benefit_hourly_scale_rate,
                             tce.pay_type_id,
                             exp_def.expense_code AS Pay_Type_Code,
                             tce.is_deleted,
							 scale_rate.Is_Presumed_Salary,
							 scale_rate.Presumed_Salary
                  FROM       CapsPay.Tc_Timecard_Header tch
				  INNER JOIN CapsPay.Tc_Timecard_Day tcd ( NOLOCK ) ON tch.timecard_header_id = tcd.timecard_header_id
                                                                       AND tcd.is_deleted = 0
                  INNER JOIN CapsPay.vw_tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                       AND tce.is_deleted = 0
                  INNER JOIN Capspay.Hg_Contract cont (Nolock) ON cont.contract_id = tch.contract_id
                                                                  AND cont.is_deleted = 0
                  INNER JOIN Capspay.Ax_Union_Local un (Nolock) ON un.union_local_id = tch.union_local_id
                                                                   AND un.is_deleted = 0
                  INNER JOIN Capspay.As_Expense_Definition exp_def ( NOLOCK ) ON exp_def.expense_definition_id = tce.expense_definition_id
                                                                                 AND exp_def.is_deleted = 0
                 INNER JOIN Capspay.Hg_Scale_Rate scale_rate ON tce.schedule_occupation_id = Scale_rate.schedule_occupation_id  
                                                                AND Scale_rate.is_deleted = 0  
                  WHERE      tch.timecard_header_id = @P_Timecard_Header_Id
                             AND tch.is_deleted = 0
							 AND tch.Timecard_Type_Id = 5
                 AND Scale_rate.scale_rate_id = (SELECT TOP(1) T2.scale_rate_id  
                                                 FROM   Capspay.Hg_Scale_Rate t2  
                                                 WHERE  T2.schedule_occupation_id = Scale_rate.schedule_occupation_id  
                                                        AND T2.is_deleted = 0  
                                                        AND T2.effective_date <= Isnull(tce.Expense_Date, Tcd.g_date)  
                                                 ORDER  BY T2.effective_date DESC,  
                                                           T2.updated_on DESC,  
                                                           T2.scale_rate_id DESC)
                  UNION ALL
                  SELECT     DISTINCT
				             NULL,
				             NULL,
				             tco.Timecard_Other_Pay_Id,
                             tch.timecard_header_id,
                             NULL AS timecard_day_id,
                             cont.contract_id,
                             un.union_local_id,
                             tco.other_pay_date AS Work_Start_Date,
                             tco.other_pay_total_gross AS pay_amount,
                             100 AS multiplier,
                             0 AS actual_work_hours,
                             tco.scale AS scale,
                             tco.is_taxable AS is_taxable,
                             tco.is_fringeable AS is_fringeable,
                             tco.is_vacation AS is_vacation,
                             tco.is_holiday AS is_holiday,
                             tco.is_feesable AS is_feesable,
                             tco.other_pay_quantity AS pay_units,
                             0 AS hourly_scale_rate,
                             0 AS benefit_hourly_scale_rate,
                             tco.pay_type_id,
                             other_pay_def.other_pay_code AS Pay_Type_Code,
                             tco.is_deleted,
							 scale_rate.Is_Presumed_Salary,
							 scale_rate.Presumed_Salary
                  FROM       CapsPay.Tc_Timecard_Header tch
				  INNER JOIN CapsPay.Tc_Timecard_Day tcd ( NOLOCK ) ON tch.timecard_header_id = tcd.timecard_header_id
                                                                       AND tcd.is_deleted = 0
                  INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                         AND tco.is_deleted = 0
                  INNER JOIN Capspay.Hg_Contract cont (Nolock) ON cont.contract_id = tch.contract_id
                                                                  AND cont.is_deleted = 0
                  INNER JOIN Capspay.Ax_Union_Local un (Nolock) ON un.union_local_id = tch.union_local_id
                                                                   AND un.is_deleted = 0
                  INNER JOIN Capspay.As_Other_Pay_Definition other_pay_def ( NOLOCK ) ON other_pay_def.other_pay_definition_id = tco.other_pay_definition_id
                                                                                         AND other_pay_def.is_deleted = 0
                  INNER JOIN Capspay.Hg_Scale_Rate scale_rate ON tco.schedule_occupation_id = Scale_rate.schedule_occupation_id  
                                                                AND Scale_rate.is_deleted = 0  
                  WHERE      tch.timecard_header_id = @P_Timecard_Header_Id
                             AND tch.is_deleted = 0
							 AND tch.Timecard_Type_Id = 5
							 AND Scale_rate.scale_rate_id = (
												SELECT TOP(1) T2.scale_rate_id  
                                                 FROM   Capspay.Hg_Scale_Rate t2  
                                                 WHERE  T2.schedule_occupation_id = Scale_rate.schedule_occupation_id  
                                                        AND T2.is_deleted = 0  
                                                        AND T2.effective_date <= Isnull(tco.Other_Pay_Date, Tcd.g_date)  
                                                 ORDER  BY T2.effective_date DESC,  
                                                           T2.updated_on DESC,  
                                                           T2.scale_rate_id DESC)
																		) AS tcg_hour_card

					 SELECT *
          INTO   #tmp_gross_lines
          FROM   (														
					SELECT DISTINCT
				       Timecard_Gross_Id,
                       Timecard_Expense_Id,
                       Timecard_Other_Pay_Id,
                       Timecard_Header_Id,
                       Timecard_Day_Id,
                       Contract_Id,
                       Union_Local_Id,
                       Work_Start_Date,
                       pay_amount,
                       multiplier,
                       Actual_Work_Hours,
                       Scale,
                       Is_Taxable,
                       is_fringeable,
                       is_vacation,
                       is_holiday,
                       Is_Feesable,
                       pay_units,
                       Hourly_Scale_Rate,
                       Benefit_Hourly_Scale_Rate,
                       Pay_Type_Id,
                       Pay_Type_Code,
                       Is_Deleted,
                       Is_Presumed_Salary,
                       Presumed_Salary
				FROM #tmp_gross_lines_for_crew_card
				WHERE Row_num = 1
				UNION ALL
                SELECT DISTINCT Timecard_Gross_Id,
                                Timecard_Expense_Id,
                                Timecard_Other_Pay_Id,
                                Timecard_Header_Id,
                                Timecard_Day_Id,
                                Contract_Id,
                                Union_Local_Id,
                                Work_Start_Date,
                                pay_amount,
                                multiplier,
                                Actual_Work_Hours,
                                Scale,
                                Is_Taxable,
                                is_fringeable,
                                is_vacation,
                                is_holiday,
                                Is_Feesable,
                                pay_units,
                                Hourly_Scale_Rate,
                                Benefit_Hourly_Scale_Rate,
                                Pay_Type_Id,
                                Pay_Type_Code,
                                Is_Deleted,
                                Is_Presumed_Salary,
                                Presumed_Salary
								FROM #tmp_gross_lines_for_hourcard) AS tmp_gross


          CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
            ON #tmp_gross_lines(timecard_header_id)

          SELECT *
          INTO   #tmp_gtn_employee_totals_for_period
          FROM   (SELECT          Tcg.timecard_header_id AS timecardHeaderId,
                                  tcg.work_start_date,
                                  CASE
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                                      work_period_d
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                                      work_period_w
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                                      work_period_bw
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                                      work_period_sm
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                                      work_period_m
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                                      work_period_q
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                                      work_period_sa
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                                      work_period_a
                                    ELSE
                                      work_period_w
                                  END AS workPeriod,
                                  'Taxable Gross' AS wageType,
                                  SUM(CASE WHEN tcg.Is_Presumed_Salary = 1 AND cont_dedu.Is_Calc_On_Presumed_Sal = 1 THEN 
								  CASE WHEN tcg.pay_type_code LIKE 'FR%' THEN 0
						          ELSE
						          tcg.Presumed_Salary	
								  END
                                  ELSE 
						           tcg.pay_amount END) AS payAmount
                  FROM            Capspay.Pr_Invoice_Group ig
                  INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                             AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                             AND Ps.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                                    AND Tch.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                                AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                                AND Tcha.is_deleted = 0
                  INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                  --                                       AND Pb.is_deleted = 0
                  --INNER JOIN      Capspay.Tc_Timecard_Day tcd ON Tcd.timecard_header_id = Tch.timecard_header_id
                  --                                               AND Tcd.is_deleted = 0
                  INNER JOIN      #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                          --AND tcd.timecard_day_id = tcg.timecard_day_id
                                                          AND (@P_Union_Local_Id IS NULL
                                                                OR (COALESCE(Tcg.union_local_id, tch.union_local_id) = @P_Union_Local_Id))
                                                          AND Tcg.is_taxable = 1
                                                          AND Tcg.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                                       AND isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                                       AND @P_Union_Contract_Id IS NOT NULL
                                                                       AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                                       AND Un_cont.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                                 AND Ig.eor_id = Emp.eor_id
                                                                 AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                                 AND Emp.is_deleted = 0
                  INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                       AND Emp_type.is_deleted = 0
                  INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                             AND 0 = Proj.is_deleted
                  INNER JOIN Capspay.Hg_Union_Contract_Deduction cont_dedu  ON cont_dedu.Union_Contract_Id = un_cont.Union_Contract_Id AND cont_dedu.Is_Deleted = 0
				  WHERE           Ig.is_deleted = 0
                                  AND Ig.invoice_group_id = @P_Invoice_Group_Id
                                  AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                                  AND (@P_Union_Contract_Id IS NULL
                                        OR @P_Union_Contract_Id = Un_cont.union_contract_id)
                                  AND ((COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D'
                                        AND work_period_d = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W'
                                            AND work_period_w = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW'
                                            AND work_period_bw = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM'
                                            AND work_period_sm = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M'
                                            AND work_period_m = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q'
                                            AND work_period_q = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA'
                                            AND work_period_sa = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A'
                                            AND work_period_a = @P_Work_Period)
                                        OR (work_period_w = @P_Work_Period))
                  GROUP           BY
                    CASE
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                        work_period_d
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                        work_period_w
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                        work_period_bw
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                        work_period_sm
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                        work_period_m
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                        work_period_q
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                        work_period_sa
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                        work_period_a
                      ELSE
                        work_period_w
                    END,
                    Tcg.timecard_header_id,
                    tcg.work_start_date
                  UNION ALL
                  SELECT          Tcg.timecard_header_id AS timecardHeaderId,
                                  tcg.work_start_date,
                                  CASE
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                                      work_period_d
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                                      work_period_w
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                                      work_period_bw
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                                      work_period_sm
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                                      work_period_m
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                                      work_period_q
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                                      work_period_sa
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                                      work_period_a
                                    ELSE
                                      work_period_w
                                  END AS workPeriod,
                                  'Gross' AS wageType,
                                  SUM(CASE WHEN tcg.Is_Presumed_Salary = 1 AND cont_dedu.Is_Calc_On_Presumed_Sal = 1 THEN 
								  CASE WHEN tcg.pay_type_code LIKE 'FR%' THEN 0
						          ELSE
						          tcg.Presumed_Salary
								  END
                                  ELSE 
						            tcg.pay_amount END) AS payAmount
                  FROM            Capspay.Pr_Invoice_Group ig
                  INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                             AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                             AND Ps.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                                    AND Tch.is_deleted = 0
                  LEFT JOIN       Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                                AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                                AND Tcha.is_deleted = 0
                  INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                         AND Pb.is_deleted = 0
                  INNER JOIN      #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                          AND (@P_Union_Local_Id IS NULL
                                                                OR (COALESCE(Tcg.union_local_id, Tch.union_local_id) = @P_Union_Local_Id))
                                                          AND Tcg.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                                       AND isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                                       AND @P_Union_Contract_Id IS NOT NULL
                                                                       AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                                       AND Un_cont.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                                 AND Ig.eor_id = Emp.eor_id
                                                                 AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                                 AND Emp.is_deleted = 0
                  INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                       AND Emp_type.is_deleted = 0
				  INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                             AND 0 = Proj.is_deleted
                  INNER JOIN Capspay.Hg_Union_Contract_Deduction cont_dedu  ON cont_dedu.Union_Contract_Id = un_cont.Union_Contract_Id AND cont_dedu.Is_Deleted = 0
				  WHERE           Ig.is_deleted = 0
                                  AND Ig.invoice_group_id = @P_Invoice_Group_Id
                                  AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                                  AND (@P_Union_Contract_Id IS NULL
                                        OR @P_Union_Contract_Id = Un_cont.union_contract_id)
                                  AND ((COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D'
                                        AND work_period_d = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W'
                                            AND work_period_w = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW'
                                            AND work_period_bw = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM'
                                            AND work_period_sm = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M'
                                            AND work_period_m = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q'
                                            AND work_period_q = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA'
                                            AND work_period_sa = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A'
                                            AND work_period_a = @P_Work_Period)
                                        OR (work_period_w = @P_Work_Period))
                  GROUP           BY
                    CASE
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                        work_period_d
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                        work_period_w
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                        work_period_bw
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                        work_period_sm
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                        work_period_m
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                        work_period_q
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                        work_period_sa
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                        work_period_a
                      ELSE
                        work_period_w
                    END,
                    Tcg.timecard_header_id,
                    tcg.work_start_date
                  UNION ALL
                  SELECT          Tcg.timecard_header_id AS timecardHeaderId,
                                  tcg.work_start_date,
                                  CASE
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                                      work_period_d
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                                      work_period_w
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                                      work_period_bw
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                                      work_period_sm
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                                      work_period_m
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                                      work_period_q
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                                      work_period_sa
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                                      work_period_a
                                    ELSE
                                      work_period_w
                                  END AS workPeriod,
                                  'Gross 1X' AS wageType,
                                  SUM(CASE WHEN ptype.Pay_Type = '10'
								  THEN 
								  CASE WHEN                                   
								  tcg.Is_Presumed_Salary = 1 AND cont_dedu.Is_Calc_On_Presumed_Sal = 1 THEN 
								  CASE WHEN tcg.pay_type_code LIKE 'FR%' THEN 0
						          ELSE
						          tcg.Presumed_Salary
								  END
                                  ELSE tcg.pay_amount END ELSE 0.00 END) AS payAmount
                  FROM            Capspay.Pr_Invoice_Group ig
                  INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                             AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                             AND Ps.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                                    AND Tch.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                                AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                                AND Tcha.is_deleted = 0
                  INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                         AND Pb.is_deleted = 0
                  INNER JOIN      #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id

				  INNER JOIN CapsPay.Pr_Pay_Type ptype ON ptype.Pay_Type_Id = tcg.Pay_Type_Id AND ptype.Is_Deleted = 0
                  
                  INNER JOIN      Capspay.Ax_Union_Local un ON isnull(Tcg.union_local_id, Tch.union_local_id) = Un.union_local_id
                                                               AND (@P_Union_Local_Id IS NULL
                                                                     OR (COALESCE(Tcg.union_local_id, Tch.union_local_id) = @P_Union_Local_Id))
                                                               AND Tcg.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                                       AND isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                                       AND @P_Union_Contract_Id IS NOT NULL
                                                                       AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                                       AND Un_cont.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                                 AND Ig.eor_id = Emp.eor_id
                                                                 AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                                 AND Emp.is_deleted = 0
                  INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                       AND Emp_type.is_deleted = 0
				  INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                             AND 0 = Proj.is_deleted
                  INNER JOIN Capspay.Hg_Union_Contract_Deduction cont_dedu  ON cont_dedu.Union_Contract_Id = un_cont.Union_Contract_Id AND cont_dedu.Is_Deleted = 0
				  WHERE           Ig.is_deleted = 0
                                  AND Ig.invoice_group_id = @P_Invoice_Group_Id
                                  AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                                  AND (@P_Union_Contract_Id IS NULL
                                        OR @P_Union_Contract_Id = Un_cont.union_contract_id)
                                  AND ((COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D'
                                        AND work_period_d = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W'
                                            AND work_period_w = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW'
                                            AND work_period_bw = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM'
                                            AND work_period_sm = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M'
                                            AND work_period_m = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q'
                                            AND work_period_q = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA'
                                            AND work_period_sa = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A'
                                            AND work_period_a = @P_Work_Period)
                                        OR (work_period_w = @P_Work_Period))
                  GROUP           BY
                    CASE
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                        work_period_d
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                        work_period_w
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                        work_period_bw
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                        work_period_sm
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                        work_period_m
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                        work_period_q
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                        work_period_sa
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                        work_period_a
                      ELSE
                        work_period_w
                    END,
                    Tcg.timecard_header_id,
                    tcg.work_start_date
                  UNION ALL
                  SELECT          Tcg.timecard_header_id AS timecardHeaderId,
                                  tcg.work_start_date,
                                  CASE
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                                      work_period_d
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                                      work_period_w
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                                      work_period_bw
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                                      work_period_sm
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                                      work_period_m
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                                      work_period_q
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                                      work_period_sa
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                                      work_period_a
                                    ELSE
                                      work_period_w
                                  END AS workPeriod,
                                  'Hours' AS wageType,
                                  SUM(actual_work_hours) AS payAmount
                  FROM            Capspay.Pr_Invoice_Group ig
                  INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                             AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                             AND Ps.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                                    AND Tch.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                                AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                                AND Tcha.is_deleted = 0
                  INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = Pb.batch_id
                                                         AND Pb.is_deleted = 0
                  INNER JOIN      #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                          AND (@P_Union_Local_Id IS NULL
                                                                OR (COALESCE(Tcg.union_local_id, Tch.union_local_id) = @P_Union_Local_Id))
                                                          AND Tcg.is_deleted = 0
                  INNER JOIN      CapsPay.Pr_Pay_Type ppt ON tcg.pay_type_id = ppt.pay_type_id
                                                             AND ppt.is_deleted = 0
                                                             AND ppt.is_fringeable = 1
                  LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                                       AND isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                                       AND @P_Union_Contract_Id IS NOT NULL
                                                                       AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                                       AND Un_cont.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                                 AND Ig.eor_id = Emp.eor_id
                                                                 AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                                 AND Emp.is_deleted = 0
                  INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                       AND Emp_type.is_deleted = 0
				  INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                             AND 0 = Proj.is_deleted
                  WHERE           Ig.is_deleted = 0
                                  AND Ig.invoice_group_id = @P_Invoice_Group_Id
                                  AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                                  AND (@P_Union_Contract_Id IS NULL
                                        OR @P_Union_Contract_Id = Un_cont.union_contract_id)
                                  AND ((COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D'
                                        AND work_period_d = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W'
                                            AND work_period_w = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW'
                                            AND work_period_bw = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM'
                                            AND work_period_sm = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M'
                                            AND work_period_m = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q'
                                            AND work_period_q = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA'
                                            AND work_period_sa = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A'
                                            AND work_period_a = @P_Work_Period)
                                        OR (work_period_w = @P_Work_Period))
                  GROUP           BY
                    CASE
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                        work_period_d
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                        work_period_w
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                        work_period_bw
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                        work_period_sm
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                        work_period_m
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                        work_period_q
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                        work_period_sa
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                        work_period_a
                      ELSE
                        work_period_w
                    END,
                    Tcg.timecard_header_id,
                    tcg.work_start_date
                  UNION ALL
                  SELECT          Tcg.timecard_header_id AS timecardHeaderId,
                                  tcg.work_start_date,
                                  CASE
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                                      work_period_d
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                                      work_period_w
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                                      work_period_bw
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                                      work_period_sm
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                                      work_period_m
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                                      work_period_q
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                                      work_period_sa
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                                      work_period_a
                                    ELSE
                                      work_period_w
                                  END AS workPeriod,
                                  'Hours 1X' AS wageType,
                                  SUM(actual_work_hours) AS payAmount
                  FROM            Capspay.Pr_Invoice_Group ig
                  INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                             AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                             AND Ps.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                                    AND Tch.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                                AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                                AND Tcha.is_deleted = 0
                  INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                         AND Pb.is_deleted = 0
                  INNER JOIN      #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                          AND (@P_Union_Local_Id IS NULL
                                                                OR (COALESCE(Tcg.union_local_id, Tch.union_local_id) = @P_Union_Local_Id))
                                                          AND Tcg.scale = 1.00
                                                          AND Tcg.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                                       AND isnull(tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                                       AND @P_Union_Contract_Id IS NOT NULL
                                                                       AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                                       AND Un_cont.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                                 AND Ig.eor_id = Emp.eor_id
                                                                 AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                                 AND Emp.is_deleted = 0
                  INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                       --  AND emp_type.employee_type = @Employee_Type  
                                                                       AND Emp_type.is_deleted = 0
				  INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                             AND 0 = Proj.is_deleted
                  WHERE           Ig.is_deleted = 0
                                  AND Ig.invoice_group_id = @P_Invoice_Group_Id
                                  AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                                  AND (@P_Union_Contract_Id IS NULL
                                        OR @P_Union_Contract_Id = Un_cont.union_contract_id)
                                  AND ((COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D'
                                        AND work_period_d = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W'
                                            AND work_period_w = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW'
                                            AND work_period_bw = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM'
                                            AND work_period_sm = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M'
                                            AND work_period_m = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q'
                                            AND work_period_q = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA'
                                            AND work_period_sa = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A'
                                            AND work_period_a = @P_Work_Period)
                                        OR (work_period_w = @P_Work_Period))
                  GROUP           BY
                    CASE
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                        work_period_d
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                        work_period_w
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                        work_period_bw
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                        work_period_sm
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                        work_period_m
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                        work_period_q
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                        work_period_sa
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                        work_period_a
                      ELSE
                        work_period_w
                    END,
                    Tcg.timecard_header_id,
                    tcg.work_start_date
                  UNION ALL
                  SELECT          Tcg.timecard_header_id AS timecardHeaderId,
                                  tcg.work_start_date,
                                  CASE
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                                      work_period_d
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                                      work_period_w
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                                      work_period_bw
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                                      work_period_sm
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                                      work_period_m
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                                      work_period_q
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                                      work_period_sa
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                                      work_period_a
                                    ELSE
                                      work_period_w
                                  END AS workPeriod,
                                  'Pensionable Gross' AS wageType,
                                  SUM(CASE WHEN Tcg.is_fringeable = 1 THEN
								  CASE
								  WHEN tcg.Is_Presumed_Salary = 1 AND cont_dedu.Is_Calc_On_Presumed_Sal = 1 THEN 
								  CASE WHEN tcg.pay_type_code LIKE 'FR%' THEN 0
						          ELSE
						          tcg.Presumed_Salary
								  END
                                  ELSE
                                       Tcg.pay_amount END
                                  ELSE
                                        0.00
                                  END) AS payAmount
                  FROM            Capspay.Pr_Invoice_Group ig
                  INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                             AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                             AND Ps.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                                    AND Tch.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                                AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                                AND Tcha.is_deleted = 0
                  INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                         AND Tch.is_deleted = 0
                  INNER JOIN      #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                          AND (@P_Union_Local_Id IS NULL
                                                                OR (COALESCE(Tcg.union_local_id, Tch.union_local_id) = @P_Union_Local_Id))
                                                          AND Tcg.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Hg_Union_Contract Un_cont ON isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                                       AND isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                                       AND @P_Union_Contract_Id IS NOT NULL
                                                                       AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                                       AND Un_cont.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee Emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                                 AND Ig.eor_id = Emp.eor_id
                                                                 AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                                 AND Emp.is_deleted = 0
                  INNER JOIN      Capspay.Aa_Employee_Type Emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                       --  AND emp_type.employee_type = @Employee_Type  
                                                                       AND Emp_type.is_deleted = 0
				  INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                             AND 0 = Proj.is_deleted
                  INNER JOIN Capspay.Hg_Union_Contract_Deduction cont_dedu  ON cont_dedu.Union_Contract_Id = Un_cont.Union_Contract_Id AND cont_dedu.Is_Deleted = 0
				  WHERE           Ig.is_deleted = 0
                                  AND Ig.invoice_group_id = @P_Invoice_Group_Id
                                  AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                                  AND (@P_Union_Contract_Id IS NULL
                                        OR @P_Union_Contract_Id = Un_cont.union_contract_id)
                                  AND ((COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D'
                                        AND work_period_d = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W'
                                            AND work_period_w = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW'
                                            AND work_period_bw = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM'
                                            AND work_period_sm = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M'
                                            AND work_period_m = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q'
                                            AND work_period_q = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA'
                                            AND work_period_sa = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A'
                                            AND work_period_a = @P_Work_Period)
                                        OR (work_period_w = @P_Work_Period))
                  GROUP           BY
                    CASE
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                        work_period_d
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                        work_period_w
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                        work_period_bw
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                        work_period_sm
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                        work_period_m
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                        work_period_q
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                        work_period_sa
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                        work_period_a
                      ELSE
                        work_period_w
                    END,
                    Tcg.timecard_header_id,
                    tcg.work_start_date
                  UNION ALL
                  SELECT          Tcg.timecard_header_id AS timecardHeaderId,
                                  tcg.work_start_date,
                                  CASE
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                                      work_period_d
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                                      work_period_w
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                                      work_period_bw
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                                      work_period_sm
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                                      work_period_m
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                                      work_period_q
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                                      work_period_sa
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                                      work_period_a
                                    ELSE
                                      work_period_w
                                  END AS workPeriod,
                                  'Scale Gross' AS wageType,
                                  --  SUM(tcg.hourly_scale_rate * tcg.pay_units * tcg.scale) AS payAmount
                                  SUM(CASE WHEN tcg.Is_Presumed_Salary = 1 AND cont_dedu.Is_Calc_On_Presumed_Sal = 1 THEN 
								  CASE WHEN tcg.pay_type_code LIKE 'FR%' THEN 0
						          ELSE
						          tcg.Presumed_Salary
								  END
                                    WHEN COALESCE((Tcg.hourly_scale_rate), 0.00) > 0 THEN
                                      CONVERT(DECIMAL(18, 2), ROUND(COALESCE(Tcg.hourly_scale_rate, 0.00) * Tcg.pay_units * Tcg.scale, 2))
                                    ELSE
                                      CONVERT(DECIMAL(18, 2), ROUND(COALESCE(Tcg.benefit_hourly_scale_rate, 0.00) * Tcg.pay_units * Tcg.scale, 2))
                                  END) AS payAmount
                  FROM            Capspay.Pr_Invoice_Group ig
                  INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                             AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                             AND Ps.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                                    AND Tch.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                                AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                                AND Tcha.is_deleted = 0
                  INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                         AND Pb.is_deleted = 0
                  INNER JOIN      #tmp_gross_lines tcg ON Tch.timecard_header_id = Tch.timecard_header_id
                                                          AND Tcg.is_feesable = 1
                                                          AND (@P_Union_Local_Id IS NULL
                                                                OR (COALESCE(Tcg.union_local_id, Tch.union_local_id) = @P_Union_Local_Id))
                                                          AND Tcg.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                                       AND isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                                       AND @P_Union_Contract_Id IS NOT NULL
                                                                       AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                                       AND Un_cont.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                                 AND Ig.eor_id = Emp.eor_id
                                                                 AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                                 AND Emp.is_deleted = 0
                  INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                       AND Emp_type.is_deleted = 0
				  INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                             AND 0 = Proj.is_deleted
                  INNER JOIN Capspay.Hg_Union_Contract_Deduction cont_dedu  ON cont_dedu.Union_Contract_Id = Un_cont.Union_Contract_Id AND cont_dedu.Is_Deleted = 0
				  WHERE           Ig.is_deleted = 0
                                  AND Ig.invoice_group_id = @P_Invoice_Group_Id
                                  AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                                  AND (@P_Union_Contract_Id IS NULL
                                        OR @P_Union_Contract_Id = Un_cont.union_contract_id)
                                  AND (Tcg.is_vacation != 1
                                       AND Tcg.is_holiday != 1)
                                  AND ((COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D'
                                        AND work_period_d = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W'
                                            AND work_period_w = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW'
                                            AND work_period_bw = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM'
                                            AND work_period_sm = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M'
                                            AND work_period_m = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q'
                                            AND work_period_q = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA'
                                            AND work_period_sa = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A'
                                            AND work_period_a = @P_Work_Period)
                                        OR (work_period_w = @P_Work_Period))
                  GROUP           BY
                    CASE
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                        work_period_d
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                        work_period_w
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                        work_period_bw
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                        work_period_sm
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                        work_period_m
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                        work_period_q
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                        work_period_sa
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                        work_period_a
                      ELSE
                        work_period_w
                    END,
                    Tcg.timecard_header_id,
                    tcg.work_start_date
                  UNION ALL
                  SELECT          Tcg.timecard_header_id AS timecardHeaderId,
                                  tcg.work_start_date,
                                  CASE
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                                      work_period_d
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                                      work_period_w
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                                      work_period_bw
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                                      work_period_sm
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                                      work_period_m
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                                      work_period_q
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                                      work_period_sa
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                                      work_period_a
                                    ELSE
                                      work_period_w
                                  END AS workPeriod,
                                  'Vac' AS wageType,
                                  SUM(Tcg.pay_amount) AS payAmount
                  FROM            Capspay.Pr_Invoice_Group ig
                  INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                             AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                             AND Ps.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                                    AND Tch.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                                AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                                AND Tcha.is_deleted = 0
                  INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                         AND Pb.is_deleted = 0
                  INNER JOIN      #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                          AND (@P_Union_Local_Id IS NULL
                                                                OR (COALESCE(Tcg.union_local_id, Tch.union_local_id) = @P_Union_Local_Id))
                                                          AND (Tcg.is_vacation = 1)
                                                          AND Tcg.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                                       AND isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                                       AND @P_Union_Contract_Id IS NOT NULL
                                                                       AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                                       AND Un_cont.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                                 AND Ig.eor_id = Emp.eor_id
                                                                 AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                                 AND Emp.is_deleted = 0
                  INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                       AND Emp_type.is_deleted = 0
				  INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                             AND 0 = Proj.is_deleted
                  WHERE           Ig.is_deleted = 0
                                  AND Ig.invoice_group_id = @P_Invoice_Group_Id
                                  AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                                  AND (@P_Union_Contract_Id IS NULL
                                        OR @P_Union_Contract_Id = Un_cont.union_contract_id)
                                  AND ((COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D'
                                        AND work_period_d = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W'
                                            AND work_period_w = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW'
                                            AND work_period_bw = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM'
                                            AND work_period_sm = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M'
                                            AND work_period_m = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q'
                                            AND work_period_q = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA'
                                            AND work_period_sa = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A'
                                            AND work_period_a = @P_Work_Period)
                                        OR (work_period_w = @P_Work_Period))
                  GROUP           BY
                    CASE
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                        work_period_d
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                        work_period_w
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                        work_period_bw
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                        work_period_sm
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                        work_period_m
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                        work_period_q
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                        work_period_sa
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                        work_period_a
                      ELSE
                        work_period_w
                    END,
                    Tcg.timecard_header_id,
                    tcg.work_start_date
                  UNION ALL
                  SELECT          Tcg.timecard_header_id AS timecardHeaderId,
                                  tcg.work_start_date,
                                  CASE
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                                      work_period_d
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                                      work_period_w
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                                      work_period_bw
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                                      work_period_sm
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                                      work_period_m
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                                      work_period_q
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                                      work_period_sa
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                                      work_period_a
                                    ELSE
                                      work_period_w
                                  END AS workPeriod,
                                  'Hol' AS wageType,
                                  SUM(Tcg.pay_amount) AS payAmount
                  FROM            Capspay.Pr_Invoice_Group ig
                  INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                             AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                             AND Ps.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                                    AND Tch.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                                AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                                AND Tcha.is_deleted = 0
                  INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                         AND Tch.is_deleted = 0
                  INNER JOIN      #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                          AND (@P_Union_Local_Id IS NULL
                                                                OR (COALESCE(Tcg.union_local_id, Tch.union_local_id) = @P_Union_Local_Id))
                                                          AND (Tcg.is_holiday = 1)
                                                          AND Tcg.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                                       AND isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                                       AND @P_Union_Contract_Id IS NOT NULL
                                                                       AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                                       AND Un_cont.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                                 AND Ig.eor_id = Emp.eor_id
                                                                 AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                                 AND Emp.is_deleted = 0
                  INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                       AND Emp_type.is_deleted = 0
				  INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                             AND 0 = Proj.is_deleted
                  WHERE           Ig.is_deleted = 0
                                  AND Ig.invoice_group_id = @P_Invoice_Group_Id
                                  AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                                  AND (@P_Union_Contract_Id IS NULL
                                        OR @P_Union_Contract_Id = Un_cont.union_contract_id)
                                  AND ((COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D'
                                        AND work_period_d = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W'
                                            AND work_period_w = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW'
                                            AND work_period_bw = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM'
                                            AND work_period_sm = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M'
                                            AND work_period_m = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q'
                                            AND work_period_q = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA'
                                            AND work_period_sa = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A'
                                            AND work_period_a = @P_Work_Period)
                                        OR (work_period_w = @P_Work_Period))
                  GROUP           BY
                    CASE
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                        work_period_d
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                        work_period_w
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                        work_period_bw
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                        work_period_sm
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                        work_period_m
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                        work_period_q
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                        work_period_sa
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                        work_period_a
                      ELSE
                        work_period_w
                    END,
                    Tcg.timecard_header_id,
                    tcg.work_start_date
                  UNION ALL
                  SELECT          Tcg.timecard_header_id AS timecardHeaderId,
                                  tcg.work_start_date,
                                  CASE
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                                      work_period_d
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                                      work_period_w
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                                      work_period_bw
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                                      work_period_sm
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                                      work_period_m
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                                      work_period_q
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                                      work_period_sa
                                    WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                                      work_period_a
                                    ELSE
                                      work_period_w
                                  END AS workPeriod,
                                  'Days' AS wageType,
                                  COUNT(DISTINCT Tcg.timecard_day_id) AS payAmount
                  FROM            Capspay.Pr_Invoice_Group ig
                  INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                             AND Ps.eor_employee_id = @P_Eor_Employee_Id
                                                             AND Ps.is_deleted = 0
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                                    AND Tch.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                                AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                                AND Tcha.is_deleted = 0
                  INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                         AND Pb.is_deleted = 0
                  INNER JOIN      #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                          AND (@P_Union_Local_Id IS NULL
                                                                OR (COALESCE(Tcg.union_local_id, Tch.union_local_id) = @P_Union_Local_Id))
                                                          AND Tcg.is_deleted = 0
                  LEFT OUTER JOIN Capspay.Hg_Union_Contract un_cont ON isnull(Tcg.contract_id, Tch.contract_id) = Un_cont.contract_id
                                                                       AND isnull(Tcg.union_local_id, Tch.union_local_id) = Un_cont.union_local_id
                                                                       AND @P_Union_Contract_Id IS NOT NULL
                                                                       AND @P_Union_Contract_Id = Un_cont.union_contract_id
                                                                       AND Un_cont.is_deleted = 0
                  INNER JOIN      Capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = Emp.eor_employee_id
                                                                 AND Ig.eor_id = Emp.eor_id
                                                                 AND Emp.eor_employee_id = @P_Eor_Employee_Id
                                                                 AND Emp.is_deleted = 0
                  INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                       --  AND emp_type.employee_type = @Employee_Type  
                                                                       AND Emp_type.is_deleted = 0
				  INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                             AND 0 = Proj.is_deleted
                  WHERE           Ig.is_deleted = 0
                                  AND Ig.invoice_group_id = @P_Invoice_Group_Id
                                  AND Tcg.timecard_header_id = @P_Timecard_Header_Id
                                  AND (@P_Union_Contract_Id IS NULL
                                        OR @P_Union_Contract_Id = Un_cont.union_contract_id)
                                  AND ((COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D'
                                        AND work_period_d = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W'
                                            AND work_period_w = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW'
                                            AND work_period_bw = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM'
                                            AND work_period_sm = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M'
                                            AND work_period_m = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q'
                                            AND work_period_q = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA'
                                            AND work_period_sa = @P_Work_Period)
                                        OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A'
                                            AND work_period_a = @P_Work_Period)
                                        OR (work_period_w = @P_Work_Period))
                  GROUP           BY
                    CASE
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'D' THEN
                        work_period_d
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'W' THEN
                        work_period_w
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'BW' THEN
                        work_period_bw
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SM' THEN
                        work_period_sm
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'M' THEN
                        work_period_m
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'Q' THEN
                        work_period_q
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'SA' THEN
                        work_period_sa
                      WHEN COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency) = 'A' THEN
                        work_period_a
                      ELSE
                        work_period_w
                    END,
                    Tcg.timecard_header_id,
                    tcg.work_start_date) AS a

          SELECT     DISTINCT
                     tcg.contract_id,
                     cont_ded.deduction_type_id,
                     cont_ded.effective_date,
                     REPLACE(lead(cont_ded.effective_date, 1, DATEADD(DAY, 1, tcg.work_start_date))
                               OVER(
                                 PARTITION BY cont_ded.deduction_type_id
                                 ORDER BY cont_ded.effective_date, tcg.work_start_date), 'Jan  1 1900 12:00AM', DATEADD(DAY, 1, tcg.work_start_date)) AS next_Effective_Date--,tcg.Work_Start_Date
          INTO       #tmp_union_cont_ded
          FROM       Capspay.Tc_Timecard_Header tch
          INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                      AND tcg.is_deleted = 0
          INNER JOIN Capspay.Hg_Union_Contract un_cont ON un_cont.contract_id = tcg.contract_id
                                                          AND un_cont.union_local_id = tcg.union_local_id
                                                          AND un_cont.is_deleted = 0
          INNER JOIN Capspay.Hg_Union_Contract_Deduction cont_ded ON cont_ded.union_contract_id = un_cont.union_contract_id
                                                                     AND cont_ded.is_deleted = 0
          WHERE      tch.timecard_header_id = @P_Timecard_Header_Id
                     AND tch.is_deleted = 0
                     AND (isnull(@P_Union_Contract_Id, 0) = 0
                           OR @P_Union_Contract_Id = un_cont.union_contract_id)
                     AND (@P_Union_Local_Id IS NULL
                           OR (COALESCE(tcg.union_local_id, tch.union_local_id) = @P_Union_Local_Id))
                     AND tch.eor_employee_id = @P_Eor_Employee_Id
                     AND cont_ded.effective_date <= tcg.work_start_date
                     AND cont_ded.is_active = 1

          SELECT     ded.contract_id,
                     ded.deduction_type_id,
                     tcg.timecardheaderid,
                     tcg.workperiod,
                     tcg.wagetype,
                     ded.effective_date AS effectiveDate,
                     SUM(tcg.payamount) AS payAmount
          FROM       #tmp_union_cont_ded ded
          INNER JOIN #tmp_gtn_employee_totals_for_period tcg ON tcg.work_start_date < ded.next_effective_date
                                                                AND ded.effective_date <= tcg.work_start_date
                                                                AND isnull(ded.effective_date, '2001-01-01') = @P_Effective_Date
          GROUP      BY
            ded.contract_id,
            ded.deduction_type_id,
            tcg.timecardheaderid,
            tcg.workperiod,
            tcg.wagetype,
            ded.effective_date
          ORDER      BY
            workperiod,
            wagetype

			DROP TABLE IF EXISTS #tmp_gross_lines_for_crew_card
			DROP TABLE IF EXISTS #tmp_gross_lines_for_hour_card
			DROP TABLE IF EXISTS #tmp_gross_lines

      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO 
