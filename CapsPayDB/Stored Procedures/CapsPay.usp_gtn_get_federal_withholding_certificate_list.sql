SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_federal_withholding_certificate_list] @P_Eor_Employee_Id        INT,
                                                                              @P_Effective_Date         VARCHAR(30),
                                                                              @P_Address_Effective_Date VARCHAR(30)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Eor_Employee_Id IS NULL
              OR @P_Effective_Date IS NULL
              OR @P_Address_Effective_Date IS NULL
            RETURN;

          SET @P_Effective_Date = @P_Effective_Date + ' 23:59:59'
          SET @P_Address_Effective_Date = @P_Address_Effective_Date + ' 23:59:59';

          WITH eor_employee_w4_fed
               AS (SELECT TOP(1) iemp_w4_fed.eor_employee_w4_fed_id
                   FROM   Capspay.Eo_Eor_Employee_W4_Fed iemp_w4_fed
                   WHERE  iemp_w4_fed.eor_employee_id = @P_Eor_Employee_Id
                          AND iemp_w4_fed.is_deleted = 0
                          AND CAST(iemp_w4_fed.effective_date AS DATE) <= @P_Effective_Date
                          AND YEAR(@P_Effective_Date) < 2020
                          AND NOT EXISTS(SELECT 1
                                         FROM   CapsPay.Eo_Eor_Employee_W4_Fed ifed
                                         WHERE  ifed.eor_employee_id = iemp_w4_fed.eor_employee_id
                                                AND ifed.is_current_w4_federal = 1
                                                AND ifed.is_deleted = 0)
                   ORDER  BY
                     iemp_w4_fed.effective_date DESC
                   UNION
                   SELECT TOP(1) iemp_w4_fed.eor_employee_w4_fed_id
                   FROM   Capspay.Eo_Eor_Employee_W4_Fed iemp_w4_fed
                   WHERE  iemp_w4_fed.eor_employee_id = @P_Eor_Employee_Id
                          AND iemp_w4_fed.is_deleted = 0
                          AND CAST(iemp_w4_fed.effective_date AS DATE) <= @P_Effective_Date
                          AND YEAR(@P_Effective_Date) < 2020
						  AND iemp_w4_fed.Is_Current_W4_Federal = 0
                   ORDER  BY
                     iemp_w4_fed.effective_date DESC
                   UNION
                   SELECT TOP(1) iemp_w4_fed.eor_employee_w4_fed_id
                   FROM   Capspay.Eo_Eor_Employee_W4_Fed iemp_w4_fed
                   WHERE  iemp_w4_fed.eor_employee_id = @P_Eor_Employee_Id
                          AND iemp_w4_fed.is_deleted = 0
                          AND CAST(iemp_w4_fed.effective_date AS DATE) <= @P_Effective_Date
                          AND YEAR(@P_Effective_Date) >= 2020
                          AND iemp_w4_fed.is_current_w4_federal = 1
                   ORDER  BY
                     iemp_w4_fed.effective_date DESC
                   UNION
                   SELECT TOP(1) iemp_w4_fed.eor_employee_w4_fed_id
                   FROM   Capspay.Eo_Eor_Employee_W4_Fed iemp_w4_fed
                   WHERE  iemp_w4_fed.eor_employee_id = @P_Eor_Employee_Id
                          AND iemp_w4_fed.is_deleted = 0
                          AND CAST(iemp_w4_fed.effective_date AS DATE) <= @P_Effective_Date
                          AND YEAR(@P_Effective_Date) >= 2020
                          AND NOT EXISTS(SELECT 1
                                         FROM   CapsPay.Eo_Eor_Employee_W4_Fed ifed
                                         WHERE  ifed.eor_employee_id = iemp_w4_fed.eor_employee_id
                                                AND ifed.is_current_w4_federal = 1
                                                AND ifed.is_deleted = 0)
                   ORDER  BY
                     iemp_w4_fed.effective_date DESC)
          SELECT          emp_w4_fed.eor_employee_w4_fed_id AS eorEmployeeW4FedId,
                          CASE
                            WHEN emp_w4_fed.is_fwt_exempt = 1
                                 AND COALESCE(emp_w4_fed.exempt_expiry, '2100-01-01') < @P_Effective_Date THEN
                              1
                            ELSE
                              emp_w4_fed.filing_status
                          END AS filingStatus,
                          CASE
                            WHEN emp_w4_fed.is_fwt_exempt = 1
                                 AND COALESCE(emp_w4_fed.exempt_expiry, '2100-01-01') < @P_Effective_Date THEN
                              0
                            ELSE
                              emp_w4_fed.num_allowances
                          END AS numOfAllowances,
                          emp_w4_fed.additional_wh AS additionalWh,
                          CASE
                            WHEN emp_w4_fed.is_fwt_exempt = 1
                                 AND COALESCE(emp_w4_fed.exempt_expiry, '2100-01-01') >= @P_Effective_Date THEN
                              1
                            ELSE
                              0
                          END AS isFwtExempt,
                          CASE
                            WHEN emp_w4_fed.is_fwt_exempt = 1
                                 AND COALESCE(emp_w4_fed.exempt_expiry, '2100-01-01') < @P_Effective_Date THEN
                              1
                            ELSE
                              0
                          END AS isFwtExemptExpired,
                          emp_w4_fed.exempt_expiry AS exemptExpiry,
                          emp_w4_fed.is_sui_res_state AS isSuiResState,
                          emp_w4_fed.is_specify_sui_state AS isSpecifySuiState,
                          COALESCE(res_tax_states.state_num, '00') AS resState,
                          COALESCE(tax_states.state_num, COALESCE(res_tax_states.state_num, '00')) AS suiState,
                          emp_w4_fed.effective_date AS effectiveDate,
                          COALESCE(emp_w4_fed.is_current_w4_federal, 0) AS isCurrentW4Federal
          FROM            Capspay.Eo_Eor_Employee_W4_Fed emp_w4_fed
          LEFT OUTER JOIN Capspay.Pr_Tax_States tax_states ON emp_w4_fed.sui_state = tax_states.state_code
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Address emp_perm_addr ON emp_perm_addr.eor_employee_id = @P_Eor_Employee_Id
                                                                           AND emp_perm_addr.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Tax_States res_tax_states ON emp_perm_addr.[state] = res_tax_states.state_code
          INNER JOIN      eor_employee_w4_fed x1 ON emp_w4_fed.eor_employee_w4_fed_id = x1.eor_employee_w4_fed_id
          INNER JOIN      (SELECT TOP(1) iemp_perm_addr.eor_employee_address_id
                           FROM   Capspay.Eo_Eor_Employee_Address iemp_perm_addr
                           WHERE  iemp_perm_addr.eor_employee_id = @P_Eor_Employee_Id
                                  AND iemp_perm_addr.addr_type = 'P'
                                  AND iemp_perm_addr.is_deleted = 0
                                  AND CAST(iemp_perm_addr.effective_date AS DATE) <= @P_Address_Effective_Date
                           ORDER  BY
                            iemp_perm_addr.effective_date DESC) x2 ON emp_perm_addr.eor_employee_address_id = x2.eor_employee_address_id
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

GO
