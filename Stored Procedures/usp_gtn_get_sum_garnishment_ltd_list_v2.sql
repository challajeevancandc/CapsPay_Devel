DROP PROCEDURE [CapsPay].[usp_gtn_get_sum_garnishment_ltd_list_v2]

Go

CREATE PROCEDURE [CapsPay].[usp_gtn_get_sum_garnishment_ltd_list_v2] @P_Invoice_Group_Id            BIGINT,
                                                                     @P_Eor_Employee_Id             INT,
                                                                     @P_Eor_Employee_Garnishment_Id INT,
                                                                     @P_Pay_Date                    DATE
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Invoice_Group_Id IS NULL
              OR @P_Eor_Employee_Id IS NULL
              OR @P_Eor_Employee_Garnishment_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

          SELECT          COALESCE(SUM(COALESCE(ps_ded.amount, 0.00)), 0.00) AS ltdAmount,
                          COALESCE(SUM(COALESCE(ps_ded.amount_calculated_on, 0.00)), 0.00) AS ltdCalculatedOn
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ps.eor_employee_id = @P_Eor_Employee_Id
                                                     AND ps.is_deleted = 0
          -- This gets amounts on same Frequency  
          INNER JOIN      Capspay.Eo_Eor_Employee_Garnishment emp_garn_same_freq ON ps.eor_employee_id = emp_garn_same_freq.eor_employee_id
                                                                                    AND emp_garn_same_freq.eor_employee_garnishment_id = @P_Eor_Employee_Garnishment_Id
                                                                                    AND emp_garn_same_freq.is_deleted = 0
          -- This gets amounts on different Frequencies  
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Garnishment emp_garn_diff_freq ON ps.eor_employee_id = emp_garn_diff_freq.eor_employee_id
                                                                                    AND emp_garn_diff_freq.eor_employee_garnishment_id != @P_Eor_Employee_Garnishment_Id
                                                                                    AND COALESCE(emp_garn_same_freq.case_identifier, '') = COALESCE(emp_garn_diff_freq.case_identifier, '')
                                                                                    AND COALESCE(emp_garn_same_freq.identifier, '') = COALESCE(emp_garn_diff_freq.identifier, '')
                                                                                    AND COALESCE(emp_garn_same_freq.order_identifier, '') = COALESCE(emp_garn_diff_freq.order_identifier, '')
                                                                                    AND ps.pay_frequency = emp_garn_diff_freq.pay_cycle
                                                                                    AND emp_garn_diff_freq.is_deleted = 0
          INNER JOIN      Capspay.Ps_Deduction ps_ded ON (emp_garn_same_freq.eor_employee_garnishment_id = ps_ded.eor_employee_garnishment_id
                                                           OR emp_garn_diff_freq.eor_employee_garnishment_id = ps_ded.eor_employee_garnishment_id)
                                                         AND ps.pay_sheet_id = ps_ded.pay_sheet_id
                                                         AND ps_ded.is_deleted = 0
          WHERE           ig.is_deleted = 0
                          AND (ig.is_finalized = 1
                                OR ig.invoice_group_id = @P_Invoice_Group_Id) -- PS 1/26/2014 Include amounts processed in earlier worl periods 
                          AND ig.pay_date <= @P_Pay_Date
                          AND ig.is_deleted = 0
          GROUP           BY
            ps.eor_employee_id
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go