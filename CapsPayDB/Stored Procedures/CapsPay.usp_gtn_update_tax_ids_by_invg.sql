SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_update_tax_ids_by_invg] @P_Invoice_Group_Id BIGINT,
                                                            @P_User_Id          INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          -- 
          -- EOR Taxes
          IF OBJECT_ID('tempdb..#tmp_Eor_Tax_Type') IS NOT NULL
            DROP TABLE #tmp_eor_tax_type;

          SELECT     tax.ps_eor_tax_id,
                     tax_type.tax_type_id
          INTO       #tmp_eor_tax_type
          FROM       Capspay.Ps_Eor_Tax tax
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tax.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Pr_Tax_Type tax_type ON tax_type.tax_type = tax.tax_type
                                                     AND tax_type.is_deleted = 0
          WHERE      tax.tax_type_id IS NULL
                     AND ps.invoice_group_id = @P_Invoice_Group_Id
                     AND tax.is_deleted = 0

          CREATE INDEX Ix_#tmp_eor_tax_type
            ON #tmp_eor_tax_type (ps_eor_tax_id)

          UPDATE Capspay.Ps_Eor_Tax
          SET    tax_type_id = zz.tax_type_id,
				 Pay_Year_Month =  CONCAT(DATEPART(Yyyy, GETDATE()), format(DATEPART(Month, GETDATE()), '00'))
          FROM   Capspay.Ps_Eor_Tax tax
                 JOIN #tmp_eor_tax_type zz ON zz.ps_eor_tax_id = tax.ps_eor_tax_id

          IF OBJECT_ID('tempdb..#tmp_Eor_Tax_Rate') IS NOT NULL
            DROP TABLE #tmp_eor_tax_rate;

          -- Add logic to determine res / non-res rate 
          SELECT     tax.ps_eor_tax_id,
                     tax_rate.tax_nonres_rate AS tax_rate
          INTO       #tmp_eor_tax_rate
          FROM       Capspay.Ps_Eor_Tax tax
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tax.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                AND ps.is_deleted = 0
                                                AND ps.invoice_group_id = @P_Invoice_Group_Id
          INNER JOIN Capspay.Pr_Tax_Type_Rate tax_rate ON tax_rate.tax_type_id = tax.tax_type_id
                                                          AND tax_rate.is_deleted = 0
          WHERE      tax.tax_type_id IS NOT NULL
                     AND tax.tax_rate IS NULL
                     AND tax.is_deleted = 0
                     AND tax_rate.tax_type_rates_id = (SELECT TOP(1) t2.tax_type_rates_id
                                                       FROM   Capspay.Pr_Tax_Type_Rate t2
                                                       WHERE  t2.tax_type_id = tax_rate.tax_type_id
                                                              AND t2.is_deleted = 0
                                                              AND t2.effective_date <= COALESCE(ps.pay_date, GETDATE())
                                                       ORDER  BY
                                                        t2.effective_date DESC,
                                                        t2.updated_on DESC)

          CREATE INDEX Ix_#tmp_eor_tax_rate
            ON #tmp_eor_tax_rate (ps_eor_tax_id)

          UPDATE Capspay.Ps_Eor_Tax
          SET    tax_rate = zz.tax_rate
          FROM   Capspay.Ps_Eor_Tax tax
                 INNER JOIN #tmp_eor_tax_rate zz ON tax.ps_eor_tax_id = zz.ps_eor_tax_id
          WHERE  COALESCE(tax.tax_rate, 0.00) = 0.00 -- Don't override existing rates- PS 1/16/2014
                 AND zz.tax_rate > 0.00

          -- Now take care of rows without rates
          IF OBJECT_ID('tempdb..#tmp_Eor_Null_Tax_Rate') IS NOT NULL
            DROP TABLE #tmp_eor_null_tax_rate;

          SELECT     tax.ps_eor_tax_id,
                     0.00 AS tax_rate
          INTO       #tmp_eor_null_tax_rate
          FROM       Capspay.Ps_Eor_Tax tax
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tax.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                AND ps.is_deleted = 0
                                                AND ps.invoice_group_id = @P_Invoice_Group_Id
          WHERE      tax.tax_type_id IS NOT NULL
                     AND tax.tax_rate IS NULL
                     AND tax.is_deleted = 0

          CREATE INDEX Ix_#tmp_eor_null_tax_rate
            ON #tmp_eor_null_tax_rate (ps_eor_tax_id)

          UPDATE Capspay.Ps_Eor_Tax
          SET    tax_rate = zz.tax_rate
          FROM   Capspay.Ps_Eor_Tax tax
                 INNER JOIN #tmp_eor_null_tax_rate zz ON tax.ps_eor_tax_id = zz.ps_eor_tax_id
          WHERE  tax.tax_rate IS NULL


		  ;WITH Pay_Year_Month
		  AS (SELECT DISTINCT tax.Ps_Eor_Tax_Id,CONCAT(YEAR(ps.Pay_Date),FORMAT(MONTH(ps.Pay_Date),'00')) AS Pay_Year_Month
		            FROM   Capspay.Ps_Eor_Tax tax
		INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tax.Timecard_Header_Id AND tch.Is_Deleted=0
		INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id AND ps.Is_Deleted=0
		WHERE ps.Invoice_Group_Id=@P_Invoice_Group_Id AND tax.Is_Deleted=0)

		--Updating Pay_Year_Month based on invoice group
          UPDATE Capspay.Ps_Eor_Tax
          SET    Pay_Year_Month= pym.Pay_Year_Month
          FROM   Capspay.Ps_Eor_Tax tax
		INNER JOIN Pay_Year_Month pym ON pym.Ps_Eor_Tax_Id = tax.Ps_Eor_Tax_Id

          -- 
          -- Billing Taxes
          IF OBJECT_ID('tempdb..#tmp_billing_taxes') IS NOT NULL
            DROP TABLE #tmp_billing_taxes;

          SELECT     tax.timecard_billing_tax_id,
                     tax_type.tax_type_id
          INTO       #tmp_billing_taxes
          FROM       Capspay.Pr_Invoice inv
          INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Tc_Timecard_Billing_Tax tax ON tch.timecard_header_id = tax.timecard_header_id
                                                            AND tch.is_deleted = 0
          INNER JOIN Capspay.Pr_Tax_Type tax_type ON tax_type.tax_type = tax.tax_type
                                                     AND tax_type.is_deleted = 0
          WHERE      tax.tax_type_id IS NULL
                     AND inv.invoice_group_id = @P_Invoice_Group_Id
                     AND tax.is_deleted = 0

          CREATE INDEX Ix_#tmp_billing_taxes_
            ON #tmp_billing_taxes (timecard_billing_tax_id)

          UPDATE Capspay.Tc_Timecard_Billing_Tax
          SET    tax_type_id = zz.tax_type_id
          FROM   Capspay.Tc_Timecard_Billing_Tax tax
                 JOIN #tmp_billing_taxes zz ON tax.timecard_billing_tax_id = zz.timecard_billing_tax_id

          IF OBJECT_ID('tempdb..#tmp_tc_billing_Tax_Rate') IS NOT NULL
            DROP TABLE #tmp_tc_billing_tax_rate;

          -- Add logic to determine res / non-res rate 
          SELECT     tax.timecard_billing_tax_id,
                     tax_rate.tax_nonres_rate AS tax_rate
          INTO       #tmp_tc_billing_tax_rate
          FROM       Capspay.Tc_Timecard_Billing_Tax tax
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tax.timecard_header_id = tch.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND ig.is_deleted = 0
                                                    AND inv.invoice_group_id = @P_Invoice_Group_Id
          INNER JOIN Capspay.Pr_Tax_Type_Rate tax_rate ON tax_rate.tax_type_id = tax.tax_type_id
                                                          AND tax_rate.is_deleted = 0
          WHERE      tax.tax_type_id IS NOT NULL
                     AND tax.is_deleted = 0
                     AND tax_rate.tax_type_rates_id = (SELECT TOP(1) tax_type_rates_id
                                                       FROM   Capspay.Pr_Tax_Type_Rate t2
                                                       WHERE  t2.tax_type_id = tax_rate.tax_type_id
                                                              AND t2.is_deleted = 0
                                                              AND t2.effective_date <= COALESCE(ig.pay_date, ig.due_date, GETDATE())
                                                       ORDER  BY
                                                        t2.effective_date DESC,
                                                        t2.updated_on DESC)

          CREATE INDEX Ix_#tmp_tc_billing_tax_rate
            ON #tmp_tc_billing_tax_rate (timecard_billing_tax_id)

          UPDATE Capspay.Tc_Timecard_Billing_Tax
          SET    tax_rate = zz.tax_rate
          FROM   Capspay.Tc_Timecard_Billing_Tax tax
                 INNER JOIN #tmp_tc_billing_tax_rate zz ON zz.timecard_billing_tax_id = tax.timecard_billing_tax_id
          WHERE  COALESCE(tax.tax_rate, 0.00) = 0.00 -- Don't override existing rates- PS 1/16/2014
                 AND zz.tax_rate > 0.00

          -- Now take care of rows without rates
          IF OBJECT_ID('tempdb..#tmp_tc_billing_Null_Tax_Rate') IS NOT NULL
            DROP TABLE #tmp_tc_billing_null_tax_rate;

          -- Add logic to determine res / non-res rate 
          SELECT     tax.timecard_billing_tax_id,
                     CASE
                       WHEN tax.calc_by = 'F' THEN
                         COALESCE(tax.amount, 0.00)
                       ELSE
                         0.00
                     END AS tax_rate
          INTO       #tmp_tc_billing_null_tax_rate
          FROM       Capspay.Tc_Timecard_Billing_Tax tax
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tax.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                            AND pb.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                               AND inv.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = inv.invoice_group_id
                                                    AND ig.is_deleted = 0
          WHERE      tax.tax_type_id IS NOT NULL
                     AND inv.invoice_group_id = @P_Invoice_Group_Id
                     AND tax.tax_rate IS NULL
                     AND tax.is_deleted = 0

          CREATE INDEX Ix_#tmp_tc_billing_null_tax_rate
            ON #tmp_tc_billing_null_tax_rate (timecard_billing_tax_id)

          UPDATE Capspay.Tc_Timecard_Billing_Tax
          SET    tax_rate = zz.tax_rate
          FROM   Capspay.Tc_Timecard_Billing_Tax tax
                 INNER JOIN #tmp_tc_billing_null_tax_rate zz ON zz.timecard_billing_tax_id = tax.timecard_billing_tax_id
          WHERE  (zz.tax_rate > 0.00
                   OR tax.tax_rate IS NULL);
      END Try

      BEGIN Catch
          THROW;
      END Catch

      IF OBJECT_ID('tempdb..#tmp_Eor_Tax_Rate') IS NOT NULL
        DROP TABLE #tmp_eor_tax_rate;

      IF OBJECT_ID('tempdb..#tmp_Eor_Null_Tax_Rate') IS NOT NULL
        DROP TABLE #tmp_eor_null_tax_rate;

      IF OBJECT_ID('tempdb..#tmp_tc_billing_Tax_Rate') IS NOT NULL
        DROP TABLE #tmp_tc_billing_tax_rate;

      IF OBJECT_ID('tempdb..#tmp_tc_billing_Null_Tax_Rate') IS NOT NULL
        DROP TABLE #tmp_tc_billing_null_tax_rate;
  END

GO
