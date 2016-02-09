DROP PROCEDURE [CapsPay].[usp_ph_inquiry_employee_pay_hist_w4_detail]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[usp_ph_inquiry_employee_pay_hist_w4_detail] (@p_eor_employee_id INT)
AS
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
  BEGIN
      BEGIN TRY
          SELECT     eor_w4_fed.filing_status AS maritalStatus,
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
          FROM       CapsPay.eo_eor_employee_w4_fed eor_w4_fed
          INNER HASH JOIN CapsPay.eo_eor_employee_w4_state eor_w4_state ON eor_w4_fed.eor_employee_id = eor_w4_state.eor_employee_id
                                                                      AND eor_w4_state.internal_param_name IN('REGULARALLOWANCES', 'ADDITIONALWITHHOLDING')
                                                                      AND eor_w4_state.is_deleted = 0
          WHERE      eor_w4_fed.eor_employee_id = @p_eor_employee_id AND eor_w4_fed.is_deleted = 0
          GROUP      BY
            eor_w4_state.eor_employee_id,
            eor_w4_fed.filing_status,
            eor_w4_fed.num_allowances,
            eor_w4_fed.additional_wh,
            eor_w4_fed.res_state,
            eor_w4_fed.sui_state
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO


