SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_batch_level_fees_list] @P_Invoice_Group_Id BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          IF @P_Invoice_Group_Id IS NULL
            RETURN;

          SELECT          fee_type.fee_type_id AS feeTypeId,
                          pb.batch_id AS batchId,
                          pb.work_start_date AS startOfWeek,
                          YEAR(pb.work_start_date) AS workYear,
                          pb_Fee.tk1_val AS tk1Value,
                          pb_Fee.tk2_val AS tk2Value,
                          pb_Fee.tk3_val AS tk3Value,
                          pb_Fee.tk4_val AS tk4Value,
                          pb_Fee.tk5_val AS tk5Value,
                          pb_Fee.tk6_val AS tk6Value,
                          pb_Fee.tk7_val AS tk7Value,
                          pb_Fee.tk8_val AS tk8Value,
                          pb_Fee.tk9_val AS tk9Value,
                          pb_Fee.tk10_val AS tk10Value,
                          IIF(pb_Fee.rate IS NOT NULL, IIF(pb_fee.is_default = 1
                                                           AND pb_fee.rate = 0, fee_type.rate, pb_fee.rate), IIF(cl_fee.is_default = 1, fee_type.rate, cl_fee.rate)) AS feeRate,
                          cl_fee.limit AS feeLimit,
                          cl_fee.min_amt AS feeMinimumAmount,
                          fee_type.[description] AS [description],
                          fee_type.rate_type AS rateType,
                          fee_type.is_based_on_location AS isBasedOnLocation,
                          fee_type.fee_employee_type AS feeEmployeeType,
                          fee_type.is_calc_on_gross_taxable AS isCalculatedOnGrossTaxable,
                          fee_type.is_calc_on_gross_nontaxable AS isCalculatedOnGrossNontaxable,
                          fee_type.is_calc_on_expense_taxable AS isCalculatedOnExpenseTaxable,
                          fee_type.is_calc_on_expense_taxable AS isCalculatedOnExpenseNontaxable,
                          fee_type.is_calc_on_fringes AS isCalculatedOnFringes,
                          fee_type.is_calc_on_wcomp AS isCalculatedOnWComp,
                          fee_type.is_calc_on_taxes AS isCalculatedOnTaxes,
                          fee_type.is_calc_on_invoice_total AS isCalculatedOnInvoiceTotal,
                          fee_type.[status] AS feeTypeStatus,
                          SUM(ISNULL(pb_Fee.min_invoice_amt, ISNULL(cl_fee.min_invoice_amt, fee_type.min_invoice_amt))) AS minimumInvoiceAmount,
                          SUM(ISNULL(pb_Fee.cap_total_invoice_amt, ISNULL(cl_fee.cap_total_invoice_amt, fee_type.cap_total_invoice_amt))) AS capTotalInvoiceAmount,
                          SUM(ISNULL(pb_Fee.min_person_invoice_amt, ISNULL(cl_fee.min_person_invoice_amt, fee_type.min_person_invoice_amt))) AS minimumPersonInvoiceAmount,
                          SUM(ISNULL(pb_Fee.cap_person_invoice_amt, ISNULL(cl_fee.cap_person_invoice_amt, fee_type.cap_person_invoice_amt))) AS capPersonInvoiceAmount,
                          SUM(ISNULL(pb_Fee.min_person_period_invoice_amt, ISNULL(cl_fee.min_person_period_invoice_amt, fee_type.min_person_period_invoice_amt))) AS minimumPersonPeriodInvoiceAmount,
                          SUM(ISNULL(pb_Fee.cap_person_period_invoice_amt, ISNULL(cl_fee.cap_person_period_invoice_amt, fee_type.cap_person_period_invoice_amt))) AS capPersonPeriodInvoiceAmount,
                          SUM(ISNULL(pb_Fee.min_person_day_invoice_amt, ISNULL(cl_fee.min_person_day_invoice_amt, fee_type.min_person_day_invoice_amt))) AS minimumPersonDayInvoiceAmount,
                          SUM(ISNULL(pb_Fee.cap_person_day_invoice_amt, ISNULL(cl_fee.cap_person_day_invoice_amt, fee_type.cap_person_day_invoice_amt))) AS capPersonDayInvoiceAmount
          FROM            Capspay.Pr_Invoice_Group ig
          INNER JOIN      Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND inv.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                                 AND pb.is_deleted = 0
          INNER JOIN      Capspay.Pa_Batch_Fee pb_Fee ON pb.batch_id = pb_Fee.batch_id
                                                         AND pb_Fee.is_flat_fee_for_batch = 1
                                                         AND pb_Fee.is_deleted = 0
          INNER JOIN      Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                     AND proj.is_deleted = 0
          INNER JOIN      Capspay.Cl_Client cl ON proj.client_id = cl.client_id
                                                  AND cl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Fee cl_fee ON cl_fee.client_id = cl.client_id
                                                          AND pb_Fee.fee_type_id = cl_fee.fee_type_id
                                                          AND cl_fee.is_deleted = 0
	                                                      AND cl_fee.Effective_Date=(SELECT MAX(fee.Effective_Date)
																				FROM CapsPay.Cl_Client_Fee fee
																				WHERE fee.Client_Fee_Id=cl_fee.Client_Fee_Id
																				AND fee.Effective_Date<=ig.Pay_Date
																				AND fee.Effective_Date<= GETDATE()
																				AND (CASE WHEN fee.Expiry_Date IS NOT NULL
																				THEN
                                                                                 fee.Expiry_Date
																				 ELSE
																				 DATEADD(DAY,1,ig.Pay_Date)
																				 END )>ig.Pay_Date
																				AND fee.Is_Deleted=0)
          INNER JOIN      Capspay.Cf_Fee_Type fee_type ON fee_type.fee_type_id = pb_Fee.fee_type_id
                                                          AND fee_type.is_deleted = 0
          WHERE           ig.is_sent_to_accounting = 0
                          AND ig.is_deleted = 0
                          AND ig.invoice_group_id = @P_Invoice_Group_Id
          GROUP           BY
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
            IIF(pb_Fee.rate IS NOT NULL, IIF(pb_fee.is_default = 1
                                             AND pb_fee.rate = 0, fee_type.rate, pb_fee.rate), IIF(cl_fee.is_default = 1, fee_type.rate, cl_fee.rate)),
            cl_fee.limit,
            cl_fee.min_amt,
            fee_type.[description],
            fee_type.rate_type,
            fee_type.is_based_on_location,
            fee_type.fee_employee_type,
            fee_type.is_calc_on_gross_taxable,
            fee_type.is_calc_on_gross_nontaxable,
            fee_type.is_calc_on_expense_taxable,
            fee_type.is_calc_on_expense_taxable,
            fee_type.is_calc_on_fringes,
            fee_type.is_calc_on_wcomp,
            fee_type.is_calc_on_taxes,
            fee_type.is_calc_on_invoice_total,
            fee_type.[status]
          ORDER           BY
            fee_type.fee_type_id,
            pb.batch_id,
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
            pb_Fee.tk10_val;
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH;
  END;

GO 
