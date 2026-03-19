SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_sum_deduction_current_period_list] @P_Invoice_Group_Id            BIGINT,
                                                                           @P_Eor_Employee_Id             INT,
                                                                           @P_Eor_Employee_Deduction_Id   INT,
                                                                           @P_Union_Contract_Deduction_Id INT,
                                                                           @P_Work_Period                 INT,
                                                                           @P_Pay_Date                    DATE,
																		   @P_Pay_Freq					  VARCHAR(2)
AS
  BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN Try
          IF @P_Eor_Employee_Id IS NULL
              OR @P_Eor_Employee_Deduction_Id IS NULL
              OR @P_Work_Period IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

          SELECT     SUM(tc_ded.amount) AS deductionAmount,
                     SUM(tc_ded.amount_calculated_on) AS amountCalculatedOn
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
													   AND ps.eor_employee_id = tch.eor_employee_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                             AND (tc_ded.eor_employee_deduction_id = @P_Eor_Employee_Deduction_Id
                                                                   OR tc_ded.union_contract_deduction_id = @P_Union_Contract_Deduction_Id)
                                                             AND tc_ded.is_deleted = 0
                                                             AND tc_ded.is_not_taken = 0
          INNER JOIN Capspay.Vw_Employee_Keys emp_keys ON emp_keys.project_employee_id = tch.project_employee_id
                                                          AND emp_keys.eor_id = ig.eor_id
                                                          AND emp_keys.eor_employee_id = @P_Eor_Employee_Id
          INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = emp_keys.eor_employee_id
		  INNER JOIN Capspay.Pa_Batch bat ON bat.batch_id = tch.batch_id
                                         AND bat.is_deleted = 0
		  INNER JOIN  Capspay.Cl_Project proj ON bat.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
          WHERE      ig.is_deleted = 0
                     AND (ig.is_finalized = 1
                           OR ig.invoice_group_id = @P_Invoice_Group_Id)
                     AND ig.pay_date <= @P_Pay_Date
                     AND YEAR(tch.start_of_week) = YEAR(@P_Pay_Date)
                     AND tc_ded.is_not_taken = 0
                     AND ((COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency) = 'D'
                           AND tch.work_period_d = @P_Work_Period AND @P_Pay_Freq = 'D')
                           OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency) = 'W'
                               AND tch.work_period_w = @P_Work_Period AND @P_Pay_Freq = 'W')
                           OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency) = 'BW'
                               AND tch.work_period_bw = @P_Work_Period AND @P_Pay_Freq = 'BW')
                           OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency) = 'SM'
                               AND tch.work_period_sm = @P_Work_Period AND @P_Pay_Freq = 'SM')
                           OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency) = 'M'
                               AND tch.work_period_m = @P_Work_Period AND @P_Pay_Freq = 'M')
                           OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency) = 'Q'
                               AND tch.work_period_q = @P_Work_Period AND @P_Pay_Freq = 'Q')
                           OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency) = 'SA'
                               AND tch.work_period_sa = @P_Work_Period AND @P_Pay_Freq = 'SA')
                           OR (COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency), emp.pay_frequency) = 'A'
                               AND tch.work_period_a = @P_Work_Period AND @P_Pay_Freq = 'A'))
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

GO
