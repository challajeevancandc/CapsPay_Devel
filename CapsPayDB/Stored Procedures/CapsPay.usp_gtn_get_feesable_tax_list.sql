SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_feesable_tax_list] @P_Invoice_Group_Id INT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          IF @P_Invoice_Group_Id IS NULL
            RETURN;

          SELECT          ftype.fee_type_id AS feeTypeId,
                          eoremp.eor_employee_id AS eorEmployeeId,
                          emp_m.ssn AS ssn,
                          etype.employee_type AS employeeType,
                          IIF(ps.pay_frequency IS NULL
                               OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eoremp.pay_frequency), ps.pay_frequency) AS payFrequency,
                          pb.batch_id AS batchId,
                          pb.work_start_date AS startOfWeek,
                          tch.timecard_header_id AS timecardHeaderId,
                          invoice_sheet_id AS invoiceSheetId,
                          YEAR(pb.work_start_date) AS workYear,
                          CASE
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eoremp.pay_frequency), ps.pay_frequency) = 'D' THEN
                              work_period_d
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eoremp.pay_frequency), ps.pay_frequency) = 'W' THEN
                              work_period_w
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eoremp.pay_frequency), ps.pay_frequency) = 'BW' THEN
                              work_period_bw
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eoremp.pay_frequency), ps.pay_frequency) = 'SM' THEN
                              work_period_sm
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eoremp.pay_frequency), ps.pay_frequency) = 'M' THEN
                              work_period_m
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eoremp.pay_frequency), ps.pay_frequency) = 'Q' THEN
                              work_period_q
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eoremp.pay_frequency), ps.pay_frequency) = 'SA' THEN
                              work_period_sa
                            WHEN IIF(ps.pay_frequency IS NULL
                                      OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eoremp.pay_frequency), ps.pay_frequency) = 'A' THEN
                              work_period_a
                            ELSE
                              work_period_w
                          END AS workPeriod,
                          0 AS workGeoCode,
                          '' AS state,
                          pb.work_start_date AS workStartDate,
                          0 AS payCode,
                          0 AS payRate,
                          0 AS multiplier,
                          NULL AS contractUnionScheduleOccupationId,
                          '' AS tk1Value,
                          '' AS tk2Value,
                          '' AS tk3Value,
                          '' AS tk4Value,
                          '' AS tk5Value,
                          '' AS tk6Value,
                          '' AS tk7Value,
                          '' AS tk8Value,
                          '' AS tk9Value,
                          '' AS tk10Value,
                          CASE
                            WHEN pbFee.rate IS NOT NULL THEN
                              IIF(pbFee.is_default = 1
                                  AND pbFee.rate = 0, ftype.rate, pbFee.rate)
                            WHEN clfee.is_default = 1
                                 AND clfee.rate = 0 THEN
                              ftype.rate
                            ELSE
                              clfee.rate
                          END AS feeRate,
                          clfee.cap_ytd_limit_amt AS capYtdLimitAmount,
                          clfee.min_amt AS feeMinimumAmount,
                          ftype.description AS description,
                          ftype.rate_type AS rateType,
                          ftype.is_based_on_location AS isBasedOnLocation,
                          ftype.fee_employee_type AS feeEmployeeType,
                          ftype.overhead_type_id AS overheadTypeId,
                          ftype.is_calc_on_gross_taxable AS isCalculatedOnGrossTaxable,
                          ftype.is_calc_on_gross_nontaxable AS isCalculatedOnGrossNontaxable,
                          ftype.is_calc_on_expense_taxable AS isCalculatedOnExpenseTaxable,
                          ftype.is_calc_on_expense_taxable AS isCalculatedOnExpenseNontaxable,
                          ftype.is_calc_on_fringes AS isCalculatedOnFringes,
                          ftype.is_calc_on_wcomp AS isCalculatedOnWComp,
                          ftype.is_calc_on_taxes AS isCalculatedOnTaxes,
                          ftype.is_calc_on_invoice_total AS isCalculatedOnInvoiceTotal,
                          ftype.status AS feeTypeStatus,
                          SUM(CASE
                                WHEN clfee.is_default = 1 THEN
                                  ftype.not_before_client_total_gross
                                ELSE
                                  clfee.not_before_client_total_gross
                              END) AS notBeforeClientTotalGross,
                          CASE
                            WHEN clfee.is_default = 1 THEN
                              ftype.not_before_client_payroll_weeks
                            ELSE
                              clfee.not_before_client_payroll_weeks
                          END AS notBeforeClientPayrollWeeks,
                          SUM(CASE
                                WHEN COALESCE(pbFee.is_default, -1) = 0
                                     AND COALESCE(pbFee.min_invoice_amt, -1) >= 0 THEN
                                  pbFee.min_invoice_amt
                                WHEN clfee.is_default = 1 THEN
                                  ftype.min_invoice_amt
                                ELSE
                                  clfee.min_invoice_amt
                              END) AS minimumInvoiceAmount,
                          SUM(CASE
                                WHEN COALESCE(pbFee.is_default, -1) = 0
                                     AND COALESCE(pbFee.cap_total_invoice_amt, -1) >= 0 THEN
                                  pbFee.cap_total_invoice_amt
                                WHEN clfee.is_default = 1 THEN
                                  ftype.cap_total_invoice_amt
                                ELSE
                                  clfee.cap_total_invoice_amt
                              END) AS capTotalInvoiceAmount,
                          SUM(CASE
                                WHEN COALESCE(pbFee.is_default, -1) = 0
                                     AND COALESCE(pbFee.min_person_invoice_amt, -1) >= 0 THEN
                                  pbFee.min_person_invoice_amt
                                WHEN clfee.is_default = 1 THEN
                                  ftype.min_person_invoice_amt
                                ELSE
                                  clfee.min_person_invoice_amt
                              END) AS minimumPersonInvoiceAmount,
                          SUM(CASE
                                WHEN COALESCE(pbFee.is_default, -1) = 0
                                     AND COALESCE(pbFee.cap_person_invoice_amt, -1) >= 0 THEN
                                  pbFee.cap_person_invoice_amt
                                WHEN clfee.is_default = 1 THEN
                                  ftype.cap_person_invoice_amt
                                ELSE
                                  clfee.cap_person_invoice_amt
                              END) AS capPersonInvoiceAmount,
                          SUM(CASE
                                WHEN COALESCE(pbFee.is_default, -1) = 0
                                     AND COALESCE(pbFee.min_person_period_invoice_amt, -1) >= 0 THEN
                                  pbFee.min_person_period_invoice_amt
                                WHEN clfee.is_default = 1 THEN
                                  ftype.min_person_period_invoice_amt
                                ELSE
                                  clfee.min_person_period_invoice_amt
                              END) AS minimumPersonPeriodInvoiceAmount,
                          SUM(CASE
                                WHEN COALESCE(pbFee.is_default, -1) = 0
                                     AND COALESCE(pbFee.cap_person_period_invoice_amt, -1) >= 0 THEN
                                  pbFee.cap_person_period_invoice_amt
                                WHEN clfee.is_default = 1 THEN
                                  ftype.cap_person_period_invoice_amt
                                ELSE
                                  clfee.cap_person_period_invoice_amt
                              END) AS capPersonPeriodInvoiceAmount,
                          SUM(CASE
                                WHEN COALESCE(pbFee.is_default, -1) = 0
                                     AND COALESCE(pbFee.min_person_day_invoice_amt, -1) >= 0 THEN
                                  pbFee.min_person_day_invoice_amt
                                WHEN clfee.is_default = 1 THEN
                                  ftype.min_person_day_invoice_amt
                                ELSE
                                  clfee.min_person_day_invoice_amt
                              END) AS minimumPersonDayInvoiceAmount,
                          SUM(CASE
                                WHEN COALESCE(pbFee.is_default, -1) = 0
                                     AND COALESCE(pbFee.cap_person_day_invoice_amt, -1) >= 0 THEN
                                  pbFee.cap_person_day_invoice_amt
                                WHEN clfee.is_default = 1 THEN
                                  ftype.cap_person_day_invoice_amt
                                ELSE
                                  clfee.cap_person_day_invoice_amt
                              END) AS capPersonDayInvoiceAmount,
                          1 AS sumFeesableHours,
                          SUM(tax.amount) AS sumFeesableAmount,
                          proj.project_id AS projectId
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                     AND ig.invoice_group_id = @P_Invoice_Group_Id
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Sheet ivs ON inv.invoice_id = ivs.invoice_id
                                                          AND ivs.eor_employee_id = ps.eor_employee_id
                                                          AND ivs.is_deleted = 0
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND tch.is_deleted = 0
                                                            AND tch.project_employee_id = ivs.project_employee_id
          INNER JOIN      Capspay.Tc_Timecard_Billing_Tax tax ON tch.timecard_header_id = tax.timecard_header_id
                                                                 AND tax.is_deleted = 0
          LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                        AND tcha.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON tch.batch_id = pb.batch_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee eoremp ON tch.eor_employee_id = eoremp.eor_employee_id
                                                            AND cl.eor_id = eoremp.eor_id
                                                            AND eoremp.is_deleted = 0
          INNER JOIN      Capspay.Aa_Employee_Type etype ON eoremp.employee_type_id = etype.employee_type_id
                                                            AND etype.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client_Fee clfee ON clfee.client_id = cl.client_id
                                                         AND clfee.is_deleted = 0
														 AND clfee.Effective_Date=(SELECT MAX(fee.Effective_Date)
																				FROM CapsPay.Cl_Client_Fee fee
																				WHERE fee.Client_Fee_Id=clfee.Client_Fee_Id
																				AND fee.Effective_Date<=ig.Pay_Date
																				AND (CASE WHEN fee.Expiry_Date IS NOT NULL
																				THEN
                                                                                 fee.Expiry_Date
																				 ELSE
																				 DATEADD(DAY,1,ig.Pay_Date)
																				 END )>ig.Pay_Date
																				AND fee.Is_Deleted=0)
          INNER JOIN      Capspay.Cf_Fee_Type ftype ON clfee.fee_type_id = ftype.fee_type_id
                                                       AND ftype.is_calc_on_taxes <> 0
                                                       AND (((ftype.fee_employee_type = 'All')
                                                              OR (COALESCE(ftype.fee_employee_type, '') <= ' '))
                                                             OR (ftype.fee_employee_type = 'Corporate'
                                                                 AND etype.employee_type = 'Corp')
                                                             OR (ftype.fee_employee_type = 'Non-Corporate'
                                                                 AND etype.employee_type != 'Corp'))
                                                       AND ftype.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pa_Batch_Fee pbFee ON clfee.fee_type_id = pbFee.fee_type_id
                                                        AND pb.batch_id = pbFee.batch_id
                                                        AND pbFee.is_flat_fee_for_batch = 0
                                                        AND pbFee.is_deleted = 0
          INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = eoremp.eor_employee_master_id
                                                                  AND emp_m.is_deleted = 0
          WHERE           ig.invoice_group_id = @P_Invoice_Group_Id
                          AND ISNULL(tcha.is_negative_adjustment, 0) = 0
						  AND ISNULL(tcha.Is_Do_Not_ReCalculate_Handling_Fees, 0) = 0
                          AND ig.is_deleted = 0
                          AND tax.is_deleted = 0
                          AND ((pbFee.rate IS NOT NULL)
                                OR (pbFee.rate IS NULL
                                    AND ((ftype.rate > 0)
                                          OR (clfee.rate > 0))))
          GROUP           BY
            ftype.fee_type_id,
            eoremp.eor_employee_id,
            emp_m.ssn,
            etype.employee_type,
            IIF(ps.pay_frequency IS NULL
                 OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eoremp.pay_frequency), ps.pay_frequency),
            pb.batch_id,
            pb.work_start_date,
            tch.timecard_header_id,
            invoice_sheet_id,
            YEAR(pb.work_start_date),
            CASE
              WHEN IIF(ps.pay_frequency IS NULL
                        OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eoremp.pay_frequency), ps.pay_frequency) = 'D' THEN
                work_period_d
              WHEN IIF(ps.pay_frequency IS NULL
                        OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eoremp.pay_frequency), ps.pay_frequency) = 'W' THEN
                work_period_w
              WHEN IIF(ps.pay_frequency IS NULL
                        OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eoremp.pay_frequency), ps.pay_frequency) = 'BW' THEN
                work_period_bw
              WHEN IIF(ps.pay_frequency IS NULL
                        OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eoremp.pay_frequency), ps.pay_frequency) = 'SM' THEN
                work_period_sm
              WHEN IIF(ps.pay_frequency IS NULL
                        OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eoremp.pay_frequency), ps.pay_frequency) = 'M' THEN
                work_period_m
              WHEN IIF(ps.pay_frequency IS NULL
                        OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eoremp.pay_frequency), ps.pay_frequency) = 'Q' THEN
                work_period_q
              WHEN IIF(ps.pay_frequency IS NULL
                        OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eoremp.pay_frequency), ps.pay_frequency) = 'SA' THEN
                work_period_sa
              WHEN IIF(ps.pay_frequency IS NULL
                        OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eoremp.pay_frequency), ps.pay_frequency) = 'A' THEN
                work_period_a
              ELSE
                work_period_w
            END,
            pb.work_start_date,
            CASE
              WHEN pbFee.rate IS NOT NULL THEN
                IIF(pbFee.is_default = 1
                    AND pbFee.rate = 0, ftype.rate, pbFee.rate)
              WHEN clfee.is_default = 1
                   AND clfee.rate = 0 THEN
                ftype.rate
              ELSE
                clfee.rate
            END,
            clfee.cap_ytd_limit_amt,
            clfee.min_amt,
            ftype.[description],
            ftype.rate_type,
            ftype.is_based_on_location,
            ftype.fee_employee_type,
            ftype.overhead_type_id,
            ftype.is_calc_on_gross_taxable,
            ftype.is_calc_on_gross_nontaxable,
            ftype.is_calc_on_expense_taxable,
            ftype.is_calc_on_expense_taxable,
            ftype.is_calc_on_fringes,
            ftype.is_calc_on_wcomp,
            ftype.is_calc_on_taxes,
            ftype.is_calc_on_invoice_total,
            ftype.[status],
            CASE
              WHEN clfee.is_default = 1 THEN
                ftype.not_before_client_payroll_weeks
              ELSE
                clfee.not_before_client_payroll_weeks
            END,
            proj.project_id
          ORDER           BY
            feetypeid,
            eoremployeeid,
            ssn,
            IIF(ps.pay_frequency IS NULL
                 OR ps.pay_frequency = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),eoremp.pay_frequency), ps.pay_frequency),
            etype.employee_type,
            pb.batch_id,
            pb.work_start_date,
            tch.timecard_header_id
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO 
