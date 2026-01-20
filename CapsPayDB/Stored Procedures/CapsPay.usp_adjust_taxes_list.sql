SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_adjust_taxes_list] @P_Invoice_Group_Id BIGINT,@P_Eor_Employee_Id INT
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
  BEGIN
      SELECT          eor_tax.ps_eor_tax_id AS eorTaxId,
                      eor_tax.timecard_header_id AS timecardHeaderId,
                      eor_tax.tax_type_id AS taxTypeId,
                      eor_tax.timecard_header_void_id AS timecardHeaderVoidId,
                      --eor_tax.state_w4_effective_date AS stateW4EffectiveDate,
                      eor_tax.is_employee_tax AS isEmployeeTax,
                      eor_tax.country AS country,
                      eor_tax.[state] AS state,
                      eor_tax.amount AS amount,
                      --eor_tax.calc_by AS calcBy,
                      eor_tax.amount_calculated_on AS amountCalculatedOn,
                      eor_tax.taxable_amount AS taxableAmount,
                      eor_tax.geocode AS geoCode,
                      eor_tax.pay_year_month AS payYearMonth,
                      eor_tax.orig_pay_year_month AS originalPayYearMonth,
                      eor_tax.is_deleted AS deleted,
                      eor_tax.update_count AS updateCount,
                      eor_tax.created_on AS createDatetime,
                      eor_tax.updated_on AS updateDatetime,
                      eor_tax.updated_by AS updateUser,
                      usr.user_id AS userId,
                      ps.invoice_group_id AS invoiceGroupId,
                      ps.eor_employee_id AS eorEmployeeId,
                      ps.pay_date AS payDate,
                      CONCAT('xxx-xx-',RIGHT(ps.ssn ,4)) AS ssn,
                      ps.eor_loan_out_corp_id AS eorLoanOutCorpId,
                      ps.last_name AS lastName,
                      ps.first_name AS firstName,
                      ps.middle_initial AS middleInitial,
                      ps.net_amount AS netAmount,
                      COALESCE(recdemp_ded.amount, 0) AS recoupAmount,
                      COALESCE(recdemp_ded.eor_employee_deduction_id, 0) AS eorEmployeeDeductionId,
                      COALESCE(recdemp_ded.timecard_deduction_id, 0) AS timecardDeductionId,
                      tax_type.tax_type AS taxType,
                      tax_type.[description] AS description,
                      tax_type.symmetry_id AS symmetryId,
                      COALESCE(tax_type.overhead_type, '') AS overheadType,
                      tax_type.is_employer AS isEmployer,
                      tax_type.is_fed AS isFederal,
                      tax_type.is_state AS isState,
                      tax_type.is_local AS isLocal,
                      COALESCE(eor_loc_corp.corp_name, '') AS corpName,
                      COALESCE(eor_loc_corp.fed_id, '') AS federalId,
                      CASE
                        WHEN tax_type.is_employer = 0
                             AND ((tax_type.tax_type LIKE '%EIC%')
                                   OR (tax_type.tax_type LIKE '%FIT%')
                                   OR (tax_type.tax_type LIKE '%SIT%')
                                   OR (tax_type.tax_type LIKE '%CITY%')
                                   OR (tax_type.tax_type LIKE '%CNTY%')
                                   OR (tax_type.tax_type LIKE '42-%-LST-%')) THEN
                          1
                        WHEN tax_type.[description] = 'New York SDI' THEN
                          1
                        ELSE
                          0
                      END AS isOkToUpdate, 
                      iif(pb.batch_type = 'Adjustment', 1, 0) AS isAdjustmentBatch,
				  ps.Pay_Sheet_Id AS paySheetId,
				  eor_tax.Is_Pending AS isPending,
				  eor_tax.Is_Supplemental_Pay AS isSupplementalPay,
				  eor_tax.Orig_Pay_Year_Month AS originalPayYearMonth,
				  eor_tax.Tax_Rate AS taxRate,
				  recdemp_ded.Wire_Template_Id AS wireTemplateId
      FROM            Capspay.Ps_Eor_Tax eor_tax
      LEFT JOIN       Capspay.Sys_Security_User usr ON usr.security_user_id = eor_tax.updated_by
                                                       AND usr.is_deleted = 0
        
      INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = eor_tax.timecard_header_id
                                                        AND tch.is_deleted = 0
      INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                             AND pb.is_deleted = 0
      INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                 AND ps.is_deleted = 0
      INNER JOIN      Capspay.Pr_Tax_Type tax_type ON tax_type.tax_type_id = eor_tax.tax_type_id
                                                      AND tax_type.is_deleted = 0
      LEFT JOIN       Capspay.Eo_Eor_Loan_Out_Corp eor_loc_corp ON eor_loc_corp.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                                   AND eor_loc_corp.is_deleted = 0
      LEFT OUTER JOIN(SELECT     DISTINCT
                                 ps.pay_sheet_id,
                                 emp_ded.cap_lifetime_amt AS amount,
                                 emp_ded.eor_employee_deduction_id AS eor_employee_deduction_id,
                                 tc_ded.timecard_deduction_id AS timecard_deduction_id,
								                 emp_ded.Wire_Template_Id
                      FROM       Capspay.Ps_Pay_Sheet ps
                      INNER JOIN Capspay.Eo_Eor_Employee_Deduction emp_ded ON ps.eor_employee_id = emp_ded.eor_employee_id
                                                                              AND emp_ded.is_deleted = 0
                                                                              AND ISNULL(emp_ded.is_active, 0) = 0
                                                                              AND emp_ded.invoice_group_id = ps.invoice_group_id
                      INNER JOIN Capspay.Pr_Deduction_Type emp_ded_type ON emp_ded.deduction_type_id = emp_ded_type.deduction_type_id
                                                                           AND emp_ded_type.is_deleted = 0
                                                                           AND emp_ded_type.deduction_type IN('REC')
                      INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                   AND ps.is_deleted = 0
                                                                   AND tch.is_deleted = 0
                      INNER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                                         AND tc_ded.is_deleted = 0
                                                                         AND tc_ded.amount = emp_ded.cap_lifetime_amt * -1
                      INNER JOIN Capspay.Pr_Deduction_Type ded_type ON tc_ded.deduction_type_id = ded_type.deduction_type_id
                                                                       AND ded_type.Is_Active = 1
																	   AND ded_type.is_deleted = 0
                                                                       AND ded_type.deduction_type IN('OSET')
                      WHERE      ps.invoice_group_id = @P_Invoice_Group_Id) recdemp_ded ON ps.pay_sheet_id = recdemp_ded.pay_sheet_id
      WHERE           eor_tax.is_deleted = 0
                      AND eor_tax.is_employee_tax = 1
                      AND ps.is_deleted = 0
                      AND tax_type.is_deleted = 0
                      AND ps.invoice_group_id = @P_Invoice_Group_Id
				  AND ps.Eor_Employee_Id=@P_Eor_Employee_Id
      ORDER           BY
        ps.last_name,
        ps.first_name,
        ps.ssn,
        tax_type.[state],
        tax_type.sort_order,
        ps.pay_date
  END


GO
