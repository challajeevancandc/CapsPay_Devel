SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_ph_inquiry_employee_pay_hist_w4_detail] (@P_Eor_Employee_Id INT,
                                                                         @P_Check_Number    BIGINT=NULL)
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      BEGIN TRY

	  DECLARE @V_Effective_Date DATE;

	  DECLARE @V_Invoice_Group_Id BIGINT=(SELECT TOP 1 Invoice_Group_Id FROM CapsPay.Ps_Pay_Sheet WHERE Check_Number=@P_Check_Number);

	  SELECT @V_Effective_Date=Pay_Date
	  FROM CapsPay.Ps_Pay_Sheet
	  WHERE Check_Number=@P_Check_Number;

	 
	  SET @V_Effective_Date = ISNULL(@V_Effective_Date,GETDATE());

          IF(@P_Check_Number IS NULL)
            BEGIN
				IF OBJECT_ID('tempdb..#emp_fed_id') IS NOT NULL
				DROP TABLE #emp_fed_id;

				 CREATE TABLE #emp_fed_id
				(Eor_Employee_W4_Fed_Id BIGINT);
				INSERT INTO #emp_fed_id(Eor_Employee_W4_Fed_Id)
				EXEC CapsPay.usp_eor_employee_w4_fed_details NULL,NULL,@P_Eor_Employee_Id,@V_Effective_Date;

                SELECT          TOP 1 --eor_w4_fed.filing_status AS maritalStatus,
                                      CASE WHEN eor_w4_fed.is_fwt_exempt = 1
											 AND eor_w4_fed.exempt_expiry >= CONVERT(DATE,GETDATE()) THEN 'Exempt' ELSE w4lu.description end AS maritalStatus,
									  eor_w4_fed.num_allowances AS federalAllowances,
                                      eor_w4_fed.additional_wh AS federalAdditionalWh,
                                      eor_w4_fed.res_state AS residentState,
                                      eor_w4_fed.sui_state AS suiState,
                                      CASE
                                        WHEN eor_w4_state.internal_param_name = 'REGULARALLOWANCES' THEN
                                          eor_w4_state.value
                                        ELSE
                                          '0'
                                      END AS Allowances,
                                      CASE
                                        WHEN eor_w4_state.internal_param_name = 'ADDITIONALWITHHOLDING' THEN
                                          eor_w4_state.value
                                        ELSE
                                          '0'
                                      END AS additionalAllowances
                FROM            Capspay.Eo_Eor_Employee_W4_Fed eor_w4_fed
				 LEFT JOIN  Capspay.Su_Lookup w4lu ON w4lu.lookup_name = 'FED_FILING_STATUS'
                                           AND w4lu.value = eor_w4_fed.filing_status
				INNER JOIN #emp_fed_id fedid ON fedid.Eor_Employee_W4_Fed_Id = eor_w4_fed.Eor_Employee_W4_Fed_Id
                LEFT JOIN Capspay.Eo_Eor_Employee_W4_State eor_w4_state ON eor_w4_fed.eor_employee_id = eor_w4_state.eor_employee_id
                                                                                 AND eor_w4_state.internal_param_name IN('REGULARALLOWANCES', 'ADDITIONALWITHHOLDING')
                                                                                 AND eor_w4_state.is_deleted = 0
				
				WHERE           eor_w4_fed.eor_employee_id = @P_Eor_Employee_Id
                                AND eor_w4_fed.is_deleted = 0
            END
          ELSE IF(@P_Check_Number IS NOT NULL)
            BEGIN
                SELECT          TOP 1 --eor_w4_fed.filing_status AS maritalStatus,
									CASE WHEN eor_w4_fed.is_fwt_exempt = 1
											 AND eor_w4_fed.exempt_expiry >= ps.pay_date THEN 'Exempt' ELSE w4lu.description end AS maritalStatus,
                                      eor_w4_fed.num_allowances AS federalAllowances,
                                      eor_w4_fed.additional_wh AS federalAdditionalWh,
                                      eor_w4_fed.res_state AS residentState,
                                      eor_w4_fed.sui_state AS suiState,
                                      CASE
                                        WHEN eor_w4_state.internal_param_name = 'REGULARALLOWANCES' THEN
                                          eor_w4_state.value
                                        ELSE
                                          '0'
                                      END AS Allowances,
                                      CASE
                                        WHEN eor_w4_state.internal_param_name = 'ADDITIONALWITHHOLDING' THEN
                                          eor_w4_state.value
                                        ELSE
                                          '0'
                                      END AS additionalAllowances
                FROM            CapsPay.Ps_Pay_Sheet ps
				INNER JOIN Capspay.Eo_Eor_Employee_W4_Fed eor_w4_fed ON eor_w4_fed.Eor_Employee_W4_Fed_Id = ps.Eor_Employee_W4_Fed_Id AND eor_w4_fed.Is_Deleted=0
				 LEFT JOIN  Capspay.Su_Lookup w4lu ON w4lu.lookup_name = 'FED_FILING_STATUS'
                                           AND w4lu.value = eor_w4_fed.filing_status
                LEFT JOIN Capspay.Eo_Eor_Employee_W4_State eor_w4_state ON eor_w4_fed.eor_employee_id = eor_w4_state.eor_employee_id
                                                                                 AND eor_w4_state.internal_param_name IN('REGULARALLOWANCES', 'ADDITIONALWITHHOLDING')
                                                                                 AND eor_w4_state.is_deleted = 0
                WHERE           eor_w4_fed.is_deleted = 0
                                AND ps.check_number = @P_Check_Number
            END
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
