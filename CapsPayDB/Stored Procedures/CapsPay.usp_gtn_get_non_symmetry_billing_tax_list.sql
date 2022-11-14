SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO

create PROCEDURE [CapsPay].[usp_gtn_get_non_symmetry_billing_tax_list] 
 @P_Invoice_Group_Id BIGINT,
                                                                      @P_Pay_Date         DATE,
																	  @P_Calc_On_HF     BIT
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
                     WHERE      sheet.invoice_group_id = @P_Invoice_Group_Id) cur ON cur.timecard_header_adjusted_from_id = tch1.timecard_header_id
          WHERE      tch1.is_deleted = 0
                     AND sheet1.is_deleted = 0

			DROP TABLE IF EXISTS #temp_gross_list;
SELECT a.Timecard_Header_Id,
       a.Location_Id,
       a.Geocode,
       SUM(a.pay_amount) AS payamount,
       a.Project_Location_Id,
       a.Project_Employee_Id,
       a.isCfwtExempt
INTO #temp_gross_list
FROM
(
    SELECT tch.Timecard_Header_Id,
           tcg.Location_Id,
           tcg.Geocode,
           tcg.G_Gross AS pay_amount,
           tcg.Project_Location_Id,
           tcg.Project_Employee_Id,
           COALESCE(tcg.Is_Cfwt_Exempt, tch.Is_Cfwt_Exempt, 0) AS isCfwtExempt
    FROM CapsPay.Tc_Timecard_Header tch
        INNER JOIN CapsPay.Tc_Timecard_Gross tcg
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice inv
            ON inv.Invoice_Id = pb.Invoice_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND ig.Is_Deleted = 0
    WHERE tch.Is_Deleted = 0
          AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
          AND tcg.Is_Taxable = 1
    UNION ALL
    SELECT tch.Timecard_Header_Id,
           tce.Location_Id,
           cpl.Geocode,
           tce.Expense_Amount AS pay_amount,
           tce.Project_Location_Id,
           tch.Project_Employee_Id,
           COALESCE(tch.Is_Cfwt_Exempt, 0) AS isCfwtExempt
    FROM CapsPay.Tc_Timecard_Header tch
        INNER JOIN CapsPay.Tc_Expense tce
            ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tce.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice inv
            ON inv.Invoice_Id = pb.Invoice_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project_Location cpl
            ON cpl.Project_Location_Id = tce.Project_Location_Id
               AND cpl.Is_Deleted = 0
    WHERE tch.Is_Deleted = 0
          AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
          AND tch.Timecard_Type_Id != 5
          AND tce.Is_Taxable = 1
    UNION ALL
    SELECT tch.Timecard_Header_Id,
           tch.Location_Id,
           cpl.Geocode,
           tco.Other_Pay_Total_Gross AS pay_amount,
           tch.Project_Location_Id,
           tch.Project_Employee_Id,
           COALESCE(tch.Is_Cfwt_Exempt, 0) AS isCfwtExempt
    FROM CapsPay.Tc_Timecard_Header tch
        INNER JOIN CapsPay.Tc_Other_Pay tco
            ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tco.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice inv
            ON inv.Invoice_Id = pb.Invoice_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project_Location cpl
            ON cpl.Project_Location_Id = tch.Project_Location_Id
               AND cpl.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Pay_Type pt
            ON pt.Pay_Type_Id = tco.Pay_Type_Id
               AND pt.Is_Deleted = 0
    WHERE tch.Is_Deleted = 0
          AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
          AND tch.Timecard_Type_Id != 5
          AND tco.Is_Taxable = 1
) AS a
GROUP BY a.Timecard_Header_Id,
         a.Location_Id,
         a.Geocode,
         a.Project_Location_Id,
         a.Project_Employee_Id,
         a.isCfwtExempt;

DROP TABLE IF EXISTS #temp_handling_fee;
SELECT ps.Eor_Employee_Id AS eorEmployeeId,
       ISNULL(SUM(fee.Amount), 0) AS amount
INTO #temp_handling_fee
FROM CapsPay.Ps_Pay_Sheet ps
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Billing_Fee fee
        ON fee.Timecard_Header_Id = tch.Timecard_Header_Id
           AND fee.Is_Deleted = 0
    LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
        ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcha.Is_Deleted = 0
WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
      AND ps.Is_Deleted = 0
      AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
      AND fee.Description LIKE '%Handling%'
GROUP BY ps.Eor_Employee_Id;

DROP TABLE IF EXISTS #tresult;
SELECT emp.Eor_Employee_Id AS eorEmployeeId,
       tcg.isCfwtExempt AS isCfwtExempt,
       tch.Timecard_Header_Id AS timecardHeaderId,
       tcg.Location_Id AS locationId,
       CASE
           WHEN COALESCE(tcg.Geocode, '') > ' ' THEN
               tcg.Geocode
           WHEN COALESCE(proj_loc.Geocode, '') > ' ' THEN
               proj_loc.Geocode
           WHEN COALESCE(loc.Geocode, '') > ' ' THEN
               loc.Geocode
           ELSE
               '99-999-999999'
       END AS workGeoCode,
       COALESCE(proj_loc.City, loc.City, '') AS workCity,
       COALESCE(proj_loc.Zip, loc.Zip, '') AS workZip,
       COALESCE(st.State_Code, 'XX') AS workState,
       SUM(   CASE
                  WHEN proj_loc.Country = 'CA'
                       AND tcg.isCfwtExempt = 1 THEN
                      0
                  ELSE
                      tcg.payamount
              END
          ) AS sumTaxableAmount
INTO #tresult
FROM CapsPay.Pr_Invoice_Group ig
    INNER JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
           AND ps.Is_Deleted = 0
    INNER JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
        ON tch.Timecard_Header_Id = tcha.Timecard_Header_Id
           AND tcha.Is_Deleted = 0
    INNER JOIN #temp_gross_list tcg
        ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
    INNER JOIN CapsPay.Su_Location loc
        ON tcg.Location_Id = loc.Location_Id
           AND loc.Is_Deleted = 0
    LEFT OUTER JOIN CapsPay.Cl_Project_Location proj_loc
        ON tcg.Project_Location_Id = proj_loc.Project_Location_Id
           AND proj_loc.Is_Deleted = 0
    INNER JOIN CapsPay.Em_Project_Employee proj_emp
        ON tcg.Project_Employee_Id = proj_emp.Project_Employee_Id
           AND proj_emp.Is_Deleted = 0
    INNER JOIN CapsPay.Em_Employee cl_emp
        ON proj_emp.Employee_Id = cl_emp.Employee_Id
           AND cl_emp.Is_Deleted = 0
    INNER JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Employee_Id = cl_emp.Eor_Employee_Id
           AND ig.Eor_Id = emp.Eor_Id
           AND emp.Is_Deleted = 0
    INNER JOIN CapsPay.Aa_Employee_Type emp_type
        ON emp_type.Employee_Type_Id = emp.Employee_Type_Id
           AND emp_type.Is_Deleted = 0
    LEFT OUTER JOIN CapsPay.Pr_Tax_States st
        ON (
               COALESCE(tcg.Geocode, '') > ''
               AND SUBSTRING(tcg.Geocode, 1, 2) = st.State_Num
           )
    LEFT OUTER JOIN CapsPay.Eo_Eor_Loan_Out_Corp corp_fed
        ON emp.Eor_Loan_Out_Corp_Id = corp_fed.Eor_Loan_Out_Corp_Id
           AND corp_fed.Is_Deleted = 0
           AND emp_type.Employee_Type = 'CORP'
    LEFT OUTER JOIN CapsPay.Eo_Eor_Loan_Out_Corp_State corp_st
        ON corp_fed.Eor_Loan_Out_Corp_Id = corp_st.Eor_Loan_Out_Corp_Id
           AND st.[State_Code] = corp_st.[State]
           AND corp_st.Is_Deleted = 0
    INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m
        ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
           AND emp_m.Is_Deleted = 0
WHERE ig.Is_Sent_To_Accounting = 0
      AND ISNULL(tcha.Is_Negative_Adjustment, 0) = 0
      AND
      (
          COALESCE(emp_m.Citizen_Status, '') != 'N'
          OR COALESCE(proj_loc.Country, loc.Country) = 'US'
      ) -- Exclude any wages outside USA for Foreigners 
GROUP BY emp.Eor_Employee_Id,
         tcg.isCfwtExempt,
         tch.Timecard_Header_Id,
         tcg.Location_Id,
         tcg.Geocode,
         proj_loc.Geocode,
         loc.Geocode,
         proj_loc.City,
         loc.City,
         proj_loc.Zip,
         loc.Zip,
         st.State_Code;

DROP TABLE IF EXISTS #totalamount;
SELECT eorEmployeeId,
       SUM(sumTaxableAmount) AS amount
INTO #totalamount
FROM #tresult
GROUP BY eorEmployeeId;

DROP TABLE IF EXISTS #tfinal
SELECT t1.eorEmployeeId,
       t1.workGeoCode,
       t1.workCity,
       t1.workState,
       t1.workZip,
       CONCAT(CONVERT(NUMERIC, (t1.sumTaxableAmount / t2.amount) * 100), '%') AS grossContribution,
       CONVERT(DECIMAL(16, 2), fee.amount * (t1.sumTaxableAmount / t2.amount)) AS hfByEmpLocation
	   INTO #tfinal
FROM #tresult t1
    JOIN #totalamount t2
        ON t2.eorEmployeeId = t1.eorEmployeeId
    JOIN #temp_handling_fee fee
        ON fee.eorEmployeeId = t1.eorEmployeeId

          SELECT          DISTINCT
                          tax.tax_type_id AS taxTypeId,
                          tax_type.tax_type AS taxType,
                          tax_type.[description] AS taxDescription,
                          tax.tax_type_to_replace_id AS taxTypeIdToReplace,
                          replace_tax_type.tax_type AS replaceTaxType,
                          ISNULL(tax.is_replace_other_local_tax, 0) AS isReplaceOtherLocalTax,
                          cl.eor_id AS eorId,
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
                          tax.[state] AS [state],
                          ISNULL(non_sym_loc.location_id, -1) AS locationId,
                          ISNULL(non_sym_loc.location_level, '') AS locationLevel,
                          ISNULL(st.state_num, '00') AS stateCode,
                          ISNULL(loc.geocode, '99-999-999999') AS geocode,
                          ISNULL(loc.city, '') AS city,
                          ISNULL(loc.zip, '') AS zip,
                          tax.is_based_on_worked_hours AS isBasedOnWorkedHours,
						  hfByEmpLocation
						  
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
          LEFT JOIN       CapsPay.Pr_Tax_Non_Symmetry_Employee_Type tax_e_type ON tax_e_type.tax_non_symmetry_id = tax.tax_non_symmetry_id
                                                                                  AND tax_e_type.is_deleted = 0
		  INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0
		  INNER JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0
		  INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id AND tch.Is_Deleted=0
		  LEFT JOIN #tfinal ON #tfinal.eorEmployeeId = tch.Eor_Employee_Id  AND #tfinal.workZip=loc.Zip
          WHERE           tax.is_billing_tax = 1
						  AND ISNULL(tax.Is_Calc_On_HF, 0) = @P_Calc_On_HF
                          AND (cl.eor_id IS NULL
                                OR cl.eor_id = ig.eor_id)
                          AND (non_sym_cl.client_id IS NULL
                                OR ( ig.client_id NOT IN (non_sym_cl.client_id ))
						  OR (ig.client_id IN (non_sym_cl.client_id )
                                    AND ISNULL(tax.is_exclude_client, 0) != 1))
                          AND (tax.is_based_on_location = 0
                                OR loc.location_id IS NOT NULL)
                          AND tax.is_active = 1
                          AND tax.is_deleted = 0
                          AND (tax.tax_non_symmetry_id = (SELECT TOP(1) tax2.tax_non_symmetry_id
                                                          FROM   Capspay.Pr_Tax_Non_Symmetry tax2
                                                          WHERE  tax2.tax_type_id = tax.tax_type_id
                                                                 AND COALESCE(tax2.tax_type_to_replace_id, -1) = COALESCE(tax.tax_type_to_replace_id, -1)
                                                                 AND tax2.is_eor_tax = tax.is_eor_tax
                                                                 AND tax2.is_billing_tax = tax.is_billing_tax
                                                                 AND (COALESCE(tax2.employee_type_id, -1) = COALESCE(tax.employee_type_id, -1)
                                                                       OR (COALESCE(tax2.employee_type_id, -1) != 2
                                                                           AND is_all_employee_types_except_corps = 1))
                                                                 AND tax2.is_deleted = 0
                                                                 AND CONVERT(DATE, tax2.effective_date) <= @P_Pay_Date
                                                                 AND (tax2.eor_id IS NULL
                                                                       OR tax2.eor_id = @V_Eor_Id)
                                                          ORDER  BY
                                                           tax2.effective_date DESC))
          ORDER           BY
            cl.eor_id,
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


