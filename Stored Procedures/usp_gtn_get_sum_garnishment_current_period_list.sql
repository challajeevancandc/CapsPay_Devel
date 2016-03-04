DROP PROCEDURE [CapsPay].[usp_gtn_get_sum_garnishment_current_period_list]
GO
CREATE  PROCEDURE [CapsPay].[usp_gtn_get_sum_garnishment_current_period_list] @P_Invoice_Group_Id           BIGINT,
                                                                           @P_Eor_Employee_Id            INT,
                                                                           @P_Eor_Employee_Garnishment_Id INT,
                                                                           @P_Work_Period               INT,
                                                                           @P_Pay_Date                 DATE
AS

  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          IF @P_Invoice_Group_Id IS NULL
              OR @P_Eor_Employee_Id IS NULL
              OR @P_Work_Period IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

              SELECT SUM(CASE
                           WHEN garn.Eor_Employee_Garnishment_Id IS NOT NULL THEN
                             garn.Amount_Calculated_On - garn.Amount
                           ELSE
                             COALESCE(tc_ded.Amount_Calculated_On, 0.00) - COALESCE(tc_ded.amount, 0.00)
                         END) AS periodNet,
                     SUM(CASE
                           WHEN garn.Eor_Employee_Garnishment_Id IS NOT NULL THEN
                             garn.amount + COALESCE(tc_ded.amount, 0.00)
                           ELSE
                             COALESCE(tc_ded.amount, 0.00)
                         END) AS periodAmount,
                     SUM(CASE
                           WHEN garn.Eor_Employee_Garnishment_Id IS NOT NULL THEN
                             garn.Amount_Calculated_On
                           ELSE
                             COALESCE(tc_ded.Amount_Calculated_On, 0.00)
                         END) AS periodCalculatedOn
              FROM   CapsPay.Pr_Invoice_Group ig
                     INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                   AND ps.Is_Deleted = 0
                     INNER JOIN CapsPay.Tc_Timecard_Header tch ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                          AND tch.Is_Deleted = 0
				 LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Adjustment_Id=tch.Timecard_Header_Id AND tcha.Is_Deleted=0
                     INNER JOIN CapsPay.Eo_Eor_Employee_Garnishment eor_garn ON eor_garn.Eor_Employee_Id = @P_Eor_Employee_Id
                                                                      AND eor_garn.pay_cycle = ps.pay_frequency
                                                                      AND (eor_garn.Eor_Employee_Garnishment_Id = @P_Eor_Employee_Garnishment_Id
                                                                            OR @P_Eor_Employee_Garnishment_Id = 0)
                                                                      AND eor_garn.Is_Deleted = 0
                     LEFT OUTER JOIN CapsPay.Ps_Deduction garn ON eor_garn.Eor_Employee_Garnishment_Id = garn.Eor_Employee_Garnishment_Id
                                                         AND ps.Pay_Sheet_Id = garn.Pay_Sheet_Id
                                                         AND garn.Pay_Card_Void_Id = tch.Timecard_Header_Id 
                                                         AND garn.Is_deleted = 0
                     LEFT OUTER JOIN CapsPay.Tc_Timecard_Deduction tc_ded ON eor_garn.Eor_Employee_Garnishment_Id = tc_ded.Eor_Employee_Garnishment_Id
                                                                  AND tch.Timecard_Header_Id = tc_ded.Timecard_Header_Id
                                                                  AND tc_ded.Is_deleted = 0
                     LEFT OUTER JOIN CapsPay.Pr_Deduction_Type ded_type ON tc_ded.Deduction_Type_Id = ded_type.Deduction_Type_Id
                     INNER JOIN CapsPay.Em_Project_Employee proj_emp ON tch.Project_Employee_Id = proj_emp.Project_Employee_Id
                                                             AND proj_emp.Is_deleted = 0
                     INNER JOIN CapsPay.Em_Employee cl_emp ON proj_emp.Employee_Id = cl_emp.Employee_Id
                                                   AND cl_emp.Is_deleted = 0
                     INNER JOIN CapsPay.Eo_Eor_Employee eoremp ON ps.Eor_Employee_Id = eoremp.Eor_Employee_Id
                                                          AND ig.Eor_Id = eoremp.Eor_Id
                                                          AND eoremp.Eor_Employee_Id = eor_garn.Eor_Employee_Id
                                                          AND eoremp.Is_deleted = 0
              WHERE  ig.Is_deleted = 0
                     AND (ig.is_finalized = 1
                           OR (ig.Invoice_Group_Id = @P_Invoice_Group_Id
                               AND tcha.is_negative_adjustment = 1))
                     AND ((eoremp.PAY_FREQUENCY = 'D'
                           AND tch.work_period_d = @P_Work_Period)
                           OR (eoremp.PAY_FREQUENCY = 'W'
                               AND tch.work_period_w = @P_Work_Period)
                           OR (eoremp.PAY_FREQUENCY = 'BW'
                               AND tch.work_period_bw = @P_Work_Period)
                           OR (eoremp.PAY_FREQUENCY = 'SM'
                               AND tch.work_period_sm = @P_Work_Period)
                           OR (eoremp.PAY_FREQUENCY = 'M'
                               AND tch.work_period_m = @P_Work_Period)
                           OR (eoremp.PAY_FREQUENCY = 'Q'
                               AND tch.work_period_q = @P_Work_Period)
                           OR (eoremp.PAY_FREQUENCY = 'SA'
                               AND tch.work_period_sa = @P_Work_Period)
                           OR (eoremp.PAY_FREQUENCY = 'A'
                               AND tch.work_period_a = @P_Work_Period))
                     AND (tc_ded.Eor_Employee_Garnishment_Id IS NULL
                           OR ded_type.deduction_type = 'OSETGARN'
                           OR ig.Invoice_Group_Id != @P_Invoice_Group_Id
                           OR COALESCE(tc_ded.Amount, 0.00) != 0.00)
      END TRY

      BEGIN CATCH
	 THROW;
      END CATCH
  END
GO