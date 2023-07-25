SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_state_withholding_certificate_list] @P_Eor_Employee_Id INT,
                                                                            @P_Effective_Date  DATE
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Eor_Employee_Id IS NULL
              OR @P_Effective_Date IS NULL
            RETURN;

          SELECT     emp_w4_state.eor_employee_w4_state_id AS Eor_Employee_W4_State_Id,
                     emp_w4_state.[state] AS [state],
                     tax_states.state_num AS stateNum,
                     emp_w4_state.internal_param_name AS internalParmName,
                     CASE WHEN emp_w4_state.internal_param_name='Exempt'
					 AND emp_w4_state.Value='true'
					 AND ISNULL(exemptexpiryw4.Value,'')='' THEN 'true'
					 WHEN emp_w4_state.internal_param_name='Exempt'
					 AND emp_w4_state.Value='true'
					 AND TRY_CONVERT(DATE,exemptexpiryw4.Value)<CONVERT(DATE,GETDATE()) THEN 'false'
					 ELSE emp_w4_state.Value END AS parmValue,
                     emp_w4_state.effective_date AS stateW4EffectiveDate
          FROM       Capspay.Eo_Eor_Employee_W4_State emp_w4_state
          INNER JOIN Capspay.Pr_Tax_States tax_states ON emp_w4_state.[state] = tax_states.state_num
                                                         AND tax_states.is_deleted = 0
          WHERE      emp_w4_state.eor_employee_id = @P_Eor_Employee_Id
                     AND emp_w4_state.is_deleted = 0
                     AND emp_w4_state.effective_date = (SELECT TOP(1) iemp_w4_state.effective_date
                                                        FROM   Capspay.Eo_Eor_Employee_W4_State iemp_w4_state
                                                        WHERE  iemp_w4_state.eor_employee_id = @P_Eor_Employee_Id
                                                               AND emp_w4_state.[state] = iemp_w4_state.[state]
                                                               AND iemp_w4_state.is_deleted = 0
                                                               AND CAST(iemp_w4_state.effective_date AS DATE) <= @P_Effective_Date
                                                        ORDER  BY
                                                         iemp_w4_state.effective_date DESC)
          ORDER      BY
            tax_states.state_num,
            emp_w4_state.internal_param_name,
            emp_w4_state.effective_date DESC
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

GO
