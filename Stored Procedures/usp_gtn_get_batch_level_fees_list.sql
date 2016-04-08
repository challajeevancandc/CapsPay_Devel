DROP PROCEDURE [CapsPay].[usp_gtn_get_batch_level_fees_list]
GO
CREATE  PROCEDURE [CapsPay].[usp_gtn_get_batch_level_fees_list] @P_Invoice_Group_Id BIGINT
AS

  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY

          IF @P_Invoice_Group_Id IS NULL
            RETURN;

              SELECT fee_type.fee_type_id AS idfeeType,
                     pb.batch_id AS idBatch,
                     pb.work_start_date AS startOfWeek,
                     YEAR(pb.work_start_date) AS workYear,
                     pb_Fee.tk1_val AS tk1,
                     pb_Fee.tk2_val AS tk2,
                     pb_Fee.tk3_val AS tk3,
                     pb_Fee.tk4_val AS tk4,
                     pb_Fee.tk5_val AS tk5,
                     pb_Fee.tk6_val AS tk6,
                     pb_Fee.tk7_val AS tk7,
                     pb_Fee.tk8_val AS tk8,
                     pb_Fee.tk9_val AS tk9,
                     pb_Fee.tk10_val AS tk10,
                     IIF(pb_Fee.rate IS NOT NULL,pb_Fee.rate,
					IIF(cl_fee.is_default = 1,fee_type.rate,cl_fee.rate)) AS feeRate,
                     cl_fee.LIMIT AS feeLimit,
                     cl_fee.min_amt AS feeMinAmt,
                     fee_type.[description] AS [description],
                     fee_type.rate_type AS rateType,
                     fee_type.is_based_on_location AS isBasedOnLocation,
                     fee_type.Fee_Employee_Type AS employee_type,
                     fee_type.is_calc_on_gross_taxable AS isCalcOnGrossTaxable,
                     fee_type.is_calc_on_gross_nontaxable AS isCalcOnGrossNontaxable,
                     fee_type.is_calc_on_expense_taxable AS isCalcOnExpenseTaxable,
                     fee_type.is_calc_on_expense_taxable AS isCalcOnExpenseNontaxable,
                     fee_type.is_calc_on_fringes AS isCalcOnFringes,
                     fee_type.is_calc_on_wcomp AS isCalcOnWComp,
                     fee_type.is_calc_on_taxes AS isCalcOnTaxes,
                     fee_type.is_calc_on_invoice_total AS isCalcOnInvoiceTotal,
                     fee_type.[STATUS] AS feeTypeStatus,
                     SUM(ISNULL(pb_Fee.min_invoice_amt, ISNULL(cl_fee.min_invoice_amt, fee_type.min_invoice_amt))) AS minInvoiceAmt,
                     SUM(ISNULL(pb_Fee.cap_total_invoice_amt, ISNULL(cl_fee.cap_total_invoice_amt, fee_type.cap_total_invoice_amt))) AS capTotalInvoiceAmt,
                     SUM(ISNULL(pb_Fee.min_person_invoice_amt, ISNULL(cl_fee.min_person_invoice_amt, fee_type.min_person_invoice_amt))) AS minPersonInvoiceAmt,
                     SUM(ISNULL(pb_Fee.cap_person_invoice_amt, ISNULL(cl_fee.cap_person_invoice_amt, fee_type.cap_person_invoice_amt))) AS capPersonInvoiceAmt,
                     SUM(ISNULL(pb_Fee.min_person_period_invoice_amt, ISNULL(cl_fee.min_person_period_invoice_amt, fee_type.min_person_period_invoice_amt))) AS minPersonPeriodInvoiceAmt,
                     SUM(ISNULL(pb_Fee.cap_person_period_invoice_amt, ISNULL(cl_fee.cap_person_period_invoice_amt, fee_type.cap_person_period_invoice_amt))) AS capPersonPeriodInvoiceAmt,
                     SUM(ISNULL(pb_Fee.min_person_day_invoice_amt, ISNULL(cl_fee.min_person_day_invoice_amt, fee_type.min_person_day_invoice_amt))) AS minPersonDayInvoiceAmt,
                     SUM(ISNULL(pb_Fee.cap_person_day_invoice_amt, ISNULL(cl_fee.cap_person_day_invoice_amt, fee_type.cap_person_day_invoice_amt))) AS capPersonDayInvoiceAmt
              FROM   CapsPay.Pr_Invoice_Group ig
                     INNER JOIN CapsPay.Pr_Invoice inv  ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                                                  AND inv.Is_Deleted = 0
                     INNER JOIN CapsPay.Pa_Batch pb  ON inv.Invoice_Id = pb.Invoice_Id
                                               AND pb.Is_Deleted = 0
                     INNER JOIN CapsPay.Pa_Batch_Fee pb_Fee  ON pb.Batch_Id = pb_Fee.Batch_Id
                                                      AND pb_Fee.is_flat_fee_for_batch = 1
                                                      AND pb_Fee.Is_Deleted = 0
                     INNER JOIN CapsPay.Cl_Project proj  ON pb.Project_Id = proj.Project_Id
                                                   AND proj.Is_Deleted = 0
                     INNER JOIN CapsPay.Cl_Client cl  ON proj.Client_Id = cl.Client_Id
                                                AND cl.Is_Deleted = 0
                     LEFT OUTER JOIN CapsPay.Cl_Client_Fee cl_fee  ON cl_fee.Client_Id = cl.Client_Id
                                                            AND pb_Fee.Fee_Type_Id = cl_fee.Fee_Type_Id
                                                            AND cl_fee.Is_Deleted = 0
                     INNER JOIN CapsPay.Cf_Fee_Type fee_type  ON fee_type.Fee_Type_Id = pb_Fee.Fee_Type_Id
                                                     AND fee_type.Is_Deleted = 0
              WHERE  ig.is_sent_to_accounting = 0
                     AND ig.Is_Deleted = 0
                     AND ig.Invoice_Group_Id = @P_Invoice_Group_Id
              GROUP  BY
                fee_type.fee_type_id,
                     pb.batch_id,
                     pb.work_start_date,
                     YEAR(pb.work_start_date),
                     pb_Fee.tk1_val,
                     pb_Fee.tk2_val,
                     pb_Fee.tk3_val,
                     pb_Fee.tk4_val,
                     pb_Fee.tk5_val,
                     pb_Fee.tk6_val,
                     pb_Fee.tk7_val,
                     pb_Fee.tk8_val,
                     pb_Fee.tk9_val,
                     pb_Fee.tk10_val,
                     IIF(pb_Fee.rate IS NOT NULL,pb_Fee.rate,
					IIF(cl_fee.is_default = 1,fee_type.rate,cl_fee.rate)),
                     cl_fee.LIMIT,
                     cl_fee.min_amt,
                     fee_type.[description],
                     fee_type.rate_type,
                     fee_type.is_based_on_location,
                     fee_type.Fee_Employee_Type,
                     fee_type.is_calc_on_gross_taxable,
                     fee_type.is_calc_on_gross_nontaxable,
                     fee_type.is_calc_on_expense_taxable,
                     fee_type.is_calc_on_expense_taxable,
                     fee_type.is_calc_on_fringes,
                     fee_type.is_calc_on_wcomp,
                     fee_type.is_calc_on_taxes,
                     fee_type.is_calc_on_invoice_total,
                     fee_type.[STATUS]
              ORDER  BY
                fee_type.Fee_Type_Id,
                pb.Batch_Id,
                pb.work_start_date,
                pb_Fee.tk1_val,
                pb_Fee.tk2_val,
                pb_Fee.tk3_val,
                pb_Fee.tk4_val,
                pb_Fee.tk5_val,
                pb_Fee.tk6_val,
                pb_Fee.tk7_val,
                pb_Fee.tk8_val,
                pb_Fee.tk9_val,
                pb_Fee.tk10_val
      END TRY

      BEGIN CATCH
	 THROW;
      END CATCH
  END 

GO
