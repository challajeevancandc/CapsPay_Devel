SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_ph_inquiry_employee_pay_hist_w4_detail] (@P_Eor_Employee_Id INT,
                                                                         @P_Check_Number    INT=NULL)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      BEGIN Try
          IF(@P_Check_Number IS NULL)
            BEGIN
                SELECT          eor_w4_fed.filing_status AS maritalStatus,
                                eor_w4_fed.num_allowances AS federalAllowances,
                                eor_w4_fed.additional_wh AS federalAdditionalWh,
                                eor_w4_fed.res_state AS residentState,
                                eor_w4_fed.sui_state AS suiState,
                                SUM(CONVERT(INT, CASE
                                                   WHEN eor_w4_state.internal_param_name = 'REGULARALLOWANCES' THEN
                                                     eor_w4_state.value
                                                   ELSE
                                                     0
                                                 END)) AS Allowances,
                                SUM(CONVERT(INT, CASE
                                                   WHEN eor_w4_state.internal_param_name = 'ADDITIONALWITHHOLDING' THEN
                                                     CAST(eor_w4_state.value AS FLOAT)
                                                   ELSE
                                                     0
                                                 END)) AS additionalAllowances
                FROM            Capspay.Eo_Eor_Employee_W4_Fed eor_w4_fed
                INNER Hash JOIN Capspay.Eo_Eor_Employee_W4_State eor_w4_state ON eor_w4_fed.eor_employee_id = eor_w4_state.eor_employee_id
                                                                                 AND eor_w4_state.internal_param_name IN('REGULARALLOWANCES', 'ADDITIONALWITHHOLDING')
                                                                                 AND eor_w4_state.is_deleted = 0
                WHERE           eor_w4_fed.eor_employee_id = @P_Eor_Employee_Id
                                AND eor_w4_fed.is_deleted = 0
                                AND eor_w4_fed.is_latest = 1
                GROUP           BY
                  eor_w4_state.eor_employee_id,
                  eor_w4_fed.filing_status,
                  eor_w4_fed.num_allowances,
                  eor_w4_fed.additional_wh,
                  eor_w4_fed.res_state,
                  eor_w4_fed.sui_state
            END
          ELSE IF(@P_Check_Number IS NOT NULL)
            BEGIN
                SELECT          eor_w4_fed.filing_status AS maritalStatus,
                                eor_w4_fed.num_allowances AS federalAllowances,
                                eor_w4_fed.additional_wh AS federalAdditionalWh,
                                eor_w4_fed.res_state AS residentState,
                                eor_w4_fed.sui_state AS suiState,
                                SUM(CONVERT(INT, CASE
                                                   WHEN eor_w4_state.internal_param_name = 'REGULARALLOWANCES' THEN
                                                     eor_w4_state.value
                                                   ELSE
                                                     0
                                                 END)) AS Allowances,
                                SUM(CONVERT(INT, CASE
                                                   WHEN eor_w4_state.internal_param_name = 'ADDITIONALWITHHOLDING' THEN
                                                     CAST(eor_w4_state.value AS FLOAT)
                                                   ELSE
                                                     0
                                                 END)) AS additionalAllowances
                FROM            Capspay.Eo_Eor_Employee_W4_Fed eor_w4_fed
                INNER Hash JOIN Capspay.Eo_Eor_Employee_W4_State eor_w4_state ON eor_w4_fed.eor_employee_id = eor_w4_state.eor_employee_id
                                                                                 AND eor_w4_state.internal_param_name IN('REGULARALLOWANCES', 'ADDITIONALWITHHOLDING')
                                                                                 AND eor_w4_state.is_deleted = 0
                INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.eor_employee_id = eor_w4_state.eor_employee_id
                                                           AND isnull(ps.state_w4_effective_date, '') = eor_w4_state.effective_date
                WHERE           eor_w4_fed.eor_employee_id = @P_Eor_Employee_Id
                                AND eor_w4_fed.is_deleted = 0
                                AND ps.check_number = @P_Check_Number
                GROUP           BY
                  eor_w4_state.eor_employee_id,
                  eor_w4_fed.filing_status,
                  eor_w4_fed.num_allowances,
                  eor_w4_fed.additional_wh,
                  eor_w4_fed.res_state,
                  eor_w4_fed.sui_state
            END
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
