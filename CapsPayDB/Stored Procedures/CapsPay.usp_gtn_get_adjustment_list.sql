SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_adjustment_list] @P_Invoice_Group_Id     BIGINT,
                                                         @P_Adjust_Eor_Taxes     BIT,
                                                         @P_Adjust_Billing_Taxes BIT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          IF @P_Invoice_Group_Id IS NULL
            RETURN;
          
		  SELECT          'EORTAX' AS rowType,
                          COALESCE(pb.due_date, GETDATE()) AS payDate,
                          eor_emp.eor_id AS eorId,
                          eor_emp.eor_employee_id AS eorEmployeeId,
                          emp_master.ssn AS ssn,
                          tch.start_of_week AS startOfWeek,
                          tch.timecard_header_id AS timecardHeaderId,
                          MONTH(tch.start_of_week) AS workMonth,
                          DATEPART(QUARTER, tch.start_of_week) AS workQuarter,
                          CASE
                            WHEN IIF(ps.pay_frequency IS NULL
							OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eor_emp.pay_frequency), ps.pay_frequency) = 'D' THEN
                              work_period_d
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eor_emp.pay_frequency), ps.pay_frequency) = 'W' THEN
                              work_period_w
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eor_emp.pay_frequency), ps.pay_frequency) = 'BW' THEN
                              work_period_bw
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eor_emp.pay_frequency), ps.pay_frequency) = 'SM' THEN
                              work_period_sm
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eor_emp.pay_frequency), ps.pay_frequency) = 'M' THEN
                              work_period_m
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eor_emp.pay_frequency), ps.pay_frequency) = 'Q' THEN
                              work_period_q
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eor_emp.pay_frequency), ps.pay_frequency) = 'SA' THEN
                              work_period_sa
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eor_emp.pay_frequency), ps.pay_frequency) = 'A' THEN
                              work_period_a
                            ELSE
                              work_period_w
                          END AS workPeriod,
                          eor_tax.ps_eor_tax_id AS rowId,
                          eor_tax.update_count AS updateCount,
                          eor_tax.tax_type_id AS taxTypeId,
                          tax_type.is_employer AS isEmployer,
                          tax_type.tax_type AS rowTableType,
                          eor_tax.taxable_amount AS taxable,
                          eor_tax.amount_calculated_on AS calculatedOn,
                          eor_tax.amount AS amount,
                          eor_tax.tax_rate AS taxRate,----Ticket --2723
                          CASE
                            WHEN COALESCE(nonsym.tax_type_id, 0) > 0
                                 AND COALESCE(nonsym.wage_base_a, 0) > 0 THEN
                              nonsym.wage_base_a
                            ELSE
                              wb.base
                          END AS ytdLimit
          FROM            Capspay.Pa_Batch pb
          INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                    AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
                                                                        AND tcha.is_negative_adjustment = 1
                                                                        AND tcha.is_adjust_eor = 1
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Ps_Eor_Tax eor_tax ON tch.timecard_header_id = eor_tax.timecard_header_id
                                                        AND eor_tax.is_deleted = 0
          INNER JOIN      Capspay.Pr_Tax_Type tax_type ON eor_tax.tax_type_id = tax_type.tax_type_id
                                                          AND COALESCE(tax_type.wage_base_type, '') = 'Y' ----Only Process Taxes with a Annual Wage Base 
                                                          AND tax_type.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee eor_emp ON tch.eor_employee_id = eor_emp.eor_employee_id
                                                             AND cl.eor_id = eor_emp.eor_id
                                                             AND eor_emp.is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = eor_emp.eor_employee_master_id
                                                                       AND emp_master.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON eor_emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.is_deleted = 0
          INNER JOIN      CapsPay.Symmetry_Taxes_Tax_Locals wb ON tax_type.tax_type = wb.utaxid
                                                              OR (tax_type.tax_type = '00-000-0000-ER_FUTA-SUP'
                                                                  AND wb.utaxid = '00-000-0000-ER_FUTA-000')
          LEFT OUTER JOIN Capspay.Pr_Tax_Non_Symmetry nonsym ON tax_type.tax_type_id = nonsym.tax_type_id
																AND nonsym.Is_Deleted = 0
																AND nonsym.Is_Active = 1
          WHERE           pb.is_deleted = 0
                          AND 1 = @P_Adjust_Eor_Taxes
						  AND ISNULL(tcha.Is_Do_Not_ReCalculate_Employee_Taxes, 0) = 0
                          AND wb.id = (SELECT TOP(1) wb2.id
                                       FROM   CapsPay.Symmetry_Taxes_Tax_Locals wb2
                                       WHERE  (tax_type.tax_type = wb2.utaxid
                                                OR (tax_type.tax_type = '00-000-0000-ER_FUTA-SUP'
                                                    AND wb2.utaxid = '00-000-0000-ER_FUTA-000'))
                                              AND wb2.taxeffectivedate <= ps.pay_date
                                       ORDER  BY
                                        wb2.taxeffectivedate DESC)
          UNION ALL
          SELECT          'BILLTAX' AS rowType,
                          COALESCE(pb.due_date, GETDATE()) AS payDate,
                          eor_emp.eor_id AS eorId,
                          eor_emp.eor_employee_id AS eorEmployeeId,
                          emp_master.ssn AS ssn,
                          tch.start_of_week AS startOfWeek,
                          tch.timecard_header_id AS timecardHeaderId,
                          MONTH(tch.start_of_week) AS workMonth,
                          DATEPART(QUARTER, tch.start_of_week) AS workQuarter,
                          CASE
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eor_emp.pay_frequency), ps.pay_frequency) = 'D' THEN
                              work_period_d
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eor_emp.pay_frequency), ps.pay_frequency) = 'W' THEN
                              work_period_w
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eor_emp.pay_frequency), ps.pay_frequency) = 'BW' THEN
                              work_period_bw
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eor_emp.pay_frequency), ps.pay_frequency) = 'SM' THEN
                              work_period_sm
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eor_emp.pay_frequency), ps.pay_frequency) = 'M' THEN
                              work_period_m
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eor_emp.pay_frequency), ps.pay_frequency) = 'Q' THEN
                              work_period_q
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eor_emp.pay_frequency), ps.pay_frequency) = 'SA' THEN
                              work_period_sa
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eor_emp.pay_frequency), ps.pay_frequency) = 'A' THEN
                              work_period_a
                            ELSE
                              work_period_w
                          END AS workPeriod,
                          tcb_tax.timecard_billing_tax_id AS rowId,
                          tcb_tax.update_count AS updateCount,
                          tcb_tax.tax_type_id AS taxTypeId,
                          1 AS isEmployer,
                          tax_type.tax_type AS rowTableType,
                          COALESCE(tcb_tax.taxable_amount, tcb_tax.amount_billed_on) AS taxable,
                          tcb_tax.amount_billed_on AS calculatedOn,
                          tcb_tax.amount AS amount,
                          tcb_tax.tax_rate AS taxRate,----Ticket --2723	
                          CASE
                            WHEN COALESCE(nonsym.tax_type_id, 0) > 0
                                 AND COALESCE(nonsym.wage_base_a, 0) > 0 THEN
                              nonsym.wage_base_a
                            ELSE
                              wb.base
                          END AS ytdLimit
          FROM            Capspay.Pa_Batch pb
          INNER JOIN      Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                                    AND inv.invoice_group_id = @P_Invoice_Group_Id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                            AND tch.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
                                                                        AND tcha.is_negative_adjustment = 1
                                                                        AND tcha.is_adjust_billing = 1
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  --AND cl.is_calc_flat_percent = 0
                                                  AND cl.is_no_billing_cutoffs = 0
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Billing_Tax tcb_tax ON tch.timecard_header_id = tcb_tax.timecard_header_id
                                                                     AND tcb_tax.is_deleted = 0
          INNER JOIN      Capspay.Pr_Tax_Type tax_type ON tcb_tax.tax_type_id = tax_type.tax_type_id
                                                          AND COALESCE(tax_type.wage_base_type, '') = 'Y' ----Only Process Taxes with a Annual Wage Base 
                                                          AND tax_type.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee eor_emp ON tch.eor_employee_id = eor_emp.eor_employee_id
                                                             AND cl.eor_id = eor_emp.eor_id
                                                             AND eor_emp.is_deleted = 0
          LEFT OUTER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = eor_emp.eor_employee_master_id
                                                                       AND emp_master.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type emp_type ON eor_emp.employee_type_id = emp_type.employee_type_id
                                                               AND emp_type.is_deleted = 0
          INNER JOIN      CapsPay.Symmetry_Taxes_Tax_Locals wb ON tax_type.tax_type = wb.utaxid
                                                              OR (tax_type.tax_type = '00-000-0000-ER_FUTA-SUP'
                                                                  AND wb.utaxid = '00-000-0000-ER_FUTA-000')
          LEFT OUTER JOIN Capspay.Pr_Tax_Non_Symmetry nonsym ON tax_type.tax_type_id = nonsym.tax_type_id
																AND nonsym.Is_Deleted = 0
																AND nonsym.Is_Active = 0
          WHERE           pb.is_deleted = 0
                          AND 1 = @P_Adjust_Billing_Taxes
						  AND ISNULL(tcha.Is_Do_Not_ReCalculate_Employer_Taxes, 0) = 0
                          AND wb.id = (SELECT TOP(1) wb2.id
                                       FROM   CapsPay.Symmetry_Taxes_Tax_Locals wb2
                                       WHERE  (tax_type.tax_type = wb2.utaxid
                                                OR (tax_type.tax_type = '00-000-0000-ER_FUTA-SUP'
                                                    AND wb2.utaxid = '00-000-0000-ER_FUTA-000'))
                                              AND wb2.taxeffectivedate <= ps.pay_date
                                       ORDER  BY
                                        wb2.taxeffectivedate DESC)
          ORDER           BY
            rowtype,
            eoremployeeid,
            isemployer,
            rowtabletype,
            workperiod DESC,--payDate desc, 					----Ticket --2723 - Sort in reverse Work Period order for correct YTD / Cut-off processing   
            startofweek DESC,
            calculatedon,
            taxable,
            timecardheaderid,
            rowid
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO 
