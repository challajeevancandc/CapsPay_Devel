SET QUOTED_IDENTIFIER ON 

GO

SET ANSI_NULLS ON

GO
  
CREATE PROCEDURE [CapsPay].[usp_gtn_get_non_symmetry_tax_list] @P_Invoice_Group_Id BIGINT,
                                                               @P_Pay_Date         DATE
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          IF @P_Invoice_Group_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

          DECLARE @V_Eor_Id INT;

          SELECT @V_Eor_Id = eor_id
          FROM   CapsPay.Pr_Invoice_Group
          WHERE  invoice_group_id = @P_Invoice_Group_Id;

          SELECT     @P_Pay_Date = COALESCE(MAX(sheet1.pay_date), @P_Pay_Date)
          FROM       Capspay.Ps_Pay_Sheet sheet1
          INNER JOIN Capspay.Tc_Timecard_Header tch1 ON tch1.pay_sheet_id = sheet1.pay_sheet_id
          INNER JOIN(SELECT     MAX(tch.timecard_header_adjusted_from_id) AS Timecard_Header_Adjusted_From_Id
                     FROM       Capspay.Tc_Timecard_Header tch
                     INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                              AND sheet.is_deleted = 0
                     WHERE      sheet.invoice_group_id = @P_Invoice_Group_Id
                                AND tch.is_deleted = 0) cur ON cur.timecard_header_adjusted_from_id = tch1.timecard_header_id
          WHERE      tch1.is_deleted = 0
                     AND sheet1.is_deleted = 0

          SELECT          DISTINCT
                          tax.tax_type_id AS taxTypeId,
                          tax_type.tax_type AS taxType,
                          tax_type.[description] AS taxDescription,
                          tax.tax_type_to_replace_id AS taxTypeIdToReplace,
                          replace_tax_type.tax_type AS replaceTaxType,
                          ISNULL(tax.is_replace_other_local_tax, 0) AS isReplaceOtherLocalTax,
                          tax.eor_id AS eorId,
                          cl.client_id AS clientId,
                          STUFF((SELECT DISTINCT
                                        CONCAT(',', e_type.employee_type_id)
                                 FROM   CapsPay.Pr_Tax_Non_Symmetry_Employee_Type e_type
                                 JOIN   Capspay.Pr_Tax_Non_Symmetry pr_tax ON pr_tax.tax_non_symmetry_id = e_type.tax_non_symmetry_id
                                                                              AND pr_tax.is_deleted = 0
                                 WHERE  pr_tax.tax_non_symmetry_id = tax.tax_non_symmetry_id
                                        AND e_type.is_deleted = 0
                                 FOR XML PATH('')), 1, 1, '') AS employeeTypes,
                          IIF(tax.is_all_employee_types_except_corps = 1
                              AND COALESCE(emp_type.employee_type, '') != 'CORP', 1, 0) AS isAllEmployeeTypesExceptCorp,
                          ISNULL(tax.employee_type_id, -1) AS employeeTypeId,
                          ISNULL(tax.wcomp_type_code, '') AS wcCode,
                          ISNULL(tax.exclude_wcomp_type_code, '') AS excludeWcCode,
                          tax.calc_on AS calculatedOn,
                          tax.calc_by AS calculatedBy,
                          tax.tax_rate AS taxRate,
                          tax.wage_base_d AS wageBaseDay,
                          tax.wage_base_w AS wageBaseWeek,
                          tax.wage_base_bw AS wageBaseByWeekly,
                          tax.wage_base_sm AS wageBaseSemiMonthly,
                          tax.wage_base_m AS wageBaseMonthly,
                          tax.wage_base_q AS wageBaseQuarterly,
                          tax.wage_base_sa AS wageBaseSemiAnnual,
                          tax.wage_base_a AS wageBaseAnnual,
                          tax.wage_min_d AS wageMinimumDay,
                          tax.wage_min_w AS wageMinimumWeek,
                          tax.wage_min_bw AS wageMinimumByWeekly,
                          tax.wage_min_sm AS wageMinimumSemiMonthly,
                          tax.wage_min_m AS wageMinimumMonthly,
                          tax.wage_min_q AS wageMinimumQuarterly,
                          tax.wage_min_sa AS wageMinimumSemiAnnual,
                          tax.wage_min_a AS wageMinimumAnnual,
                          tax.is_based_on_location AS isBasedOnLocation,
                          tax.is_credit_fwt AS isCreditFWT,
                          tax.country AS country,
                          tax.[state] AS state,
                          ISNULL(non_sym_loc.location_id, -1) AS locationId,
                          ISNULL(non_sym_loc.location_level, '') AS locationLevel,
                          ISNULL(st.state_num, '00') AS stateCode,
                          ISNULL(loc.geocode, '99-999-999999') AS geocode,
                          ISNULL(loc.city, '') AS city,
                          ISNULL(loc.zip, '') AS zip,
                          tax.is_head_tax AS isHeadTax,
                          tax.is_allow_eor_opt_out AS isAllowEorOptOut,
                          tax.is_based_on_worked_hours AS isBasedOnWorkedHours,
                          tax.flat_cap_d AS flatCapDaily,
                          tax.flat_cap_w AS flatCapWeekly,
                          tax.flat_cap_bw AS flatCapBiWeekly,
                          tax.flat_cap_sm AS flatCapSemiMonthly,
                          tax.flat_cap_m AS flatCapMonthly,
                          tax.flat_cap_q AS flatCapQuarterly,
                          tax.flat_cap_sa AS flatCapSemiAnnual,
                          tax.flat_cap_a AS flatCapAnnual,
						  STUFF((SELECT DISTINCT
                                        CONCAT(',', c_stat.Tax_Non_Symmetry_Citizen_Status)
                                 FROM   CapsPay.Pr_Tax_Non_Symmetry_Citizen_Status c_stat
                                 JOIN   Capspay.Pr_Tax_Non_Symmetry pr_tax ON pr_tax.tax_non_symmetry_id = c_stat.tax_non_symmetry_id
                                                                              AND pr_tax.is_deleted = 0
                                 WHERE  pr_tax.tax_non_symmetry_id = tax.tax_non_symmetry_id
                                        AND c_stat.is_deleted = 0
                                 FOR XML PATH('')), 1, 1, '') AS citizenStatusList
          FROM            Capspay.Pr_Tax_Non_Symmetry tax
          INNER JOIN      Capspay.Pr_Tax_Type tax_type ON tax.tax_type_id = tax_type.tax_type_id
                                                          AND tax_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Tax_Type replace_tax_type ON tax.tax_type_to_replace_id = replace_tax_type.tax_type_id
                                                                  AND replace_tax_type.is_deleted = 0
          LEFT OUTER JOIN Capspay.Aa_Employee_Type emp_type ON tax.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = @P_Invoice_Group_Id
                                                         AND ig.is_deleted = 0
          INNER JOIN CapsPay.cl_project proj on ig.project_id=proj.project_id and proj.is_deleted=0
		  and (ISNULL(tax.Is_Tax_Incentive_Only,0)=0 OR (ISNULL(tax.Is_Tax_Incentive_Only,0)=1 and ISNULL(proj.Is_Tax_Incentive_Project,0)=1))		  
		  LEFT OUTER JOIN Capspay.Pr_Tax_States st ON tax.[state] = st.state_code
          LEFT OUTER JOIN Capspay.Pr_Tax_Non_Symmetry_Location non_sym_loc ON tax.tax_non_symmetry_id = non_sym_loc.tax_non_symmetry_id
                                                                              AND tax.is_based_on_location = 1
                                                                              AND non_sym_loc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Su_Location loc ON non_sym_loc.location_id = loc.location_id
                                                     AND loc.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Tax_Non_Symmetry_Client non_sym_cl ON tax.tax_non_symmetry_id = non_sym_cl.tax_non_symmetry_id
                                                                            AND non_sym_cl.Client_Id = ig.Client_Id AND non_sym_cl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client cl ON cl.client_id = non_sym_cl.client_id
                                                  AND cl.is_deleted = 0
          WHERE           tax.is_eor_tax = 1
						  --AND ISNULL(tax.Is_Calc_On_HF, 0) = @P_Calc_On_HF
						  AND tax_type.tax_type NOT IN ('36-000-0000-FLI-000', '53-000-0000-ER_FLI-000', '53-000-0000-FLI-000')  
                          AND (tax.eor_id IS NULL
                                OR tax.eor_id = ig.eor_id)
                          AND (non_sym_cl.client_id IS NULL
                                OR ( ig.client_id NOT IN (non_sym_cl.client_id ))
						  OR (ig.client_id IN (non_sym_cl.client_id )
                                    AND ISNULL(tax.is_exclude_client, 0) != 1))
                          AND (tax.is_based_on_location = 0
                                OR loc.location_id IS NOT NULL)
                          AND tax.is_active = 1
                          AND tax.is_deleted = 0
                          AND (tax.tax_non_symmetry_id = (SELECT TOP(1) tax_non_symmetry_id
                                                          FROM   Capspay.Pr_Tax_Non_Symmetry tax2
                                                          WHERE  tax2.tax_type_id = tax.tax_type_id
                                                                 AND COALESCE(tax2.tax_type_to_replace_id, -1) = COALESCE(tax.tax_type_to_replace_id, -1)
                                                                 AND tax2.is_eor_tax = tax.is_eor_tax
                                                                 AND tax2.is_billing_tax = tax.is_billing_tax
                                                                 AND (COALESCE(tax2.employee_type_id, -1) = COALESCE(tax.employee_type_id, -1)
                                                                     --OR (COALESCE(tax2.employee_type_id, -1) != 2
                                                                     --    AND is_all_employee_types_except_corps = 1)
                                                                     )
                                                                 AND tax2.is_deleted = 0
                                                                 AND CONVERT(DATE, tax2.effective_date) <= @P_Pay_Date
                                                                 AND (tax2.eor_id IS NULL
                                                                       OR tax2.eor_id = @V_Eor_Id)
                                                          ORDER  BY
                                                           tax2.effective_date DESC))
          ORDER           BY
            tax.eor_id,
            cl.client_id,
            employeetypeid,
            tax_type.tax_type,
            tax.wage_min_d,
            tax.wage_min_w,
            tax.wage_min_bw,
            tax.wage_min_sm,
            tax.wage_min_m,
            tax.wage_min_q,
            tax.wage_min_sa,
            tax.wage_min_a
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO 
