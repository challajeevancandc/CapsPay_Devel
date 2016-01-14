DROP PROCEDURE [CapsPay].[usp_finalize_invoice_group]
GO

CREATE PROCEDURE [CapsPay].[usp_finalize_invoice_group] @p_Invoice_Group_Id INT,
                                                       @p_User_id          INT,
                                                       @p_rows_updated     INT OUTPUT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @ig_rows INT
      DECLARE @garn_credit_rows INT
      DECLARE @mtf_credit_rows INT
      DECLARE @recoup_rows INT
      DECLARE @tot_rows INT

      BEGIN TRY
      /* finalize process for invoice group*/
          
		--if all parameters null exit the sp
          IF @p_Invoice_Group_Id IS NULL
              OR @p_User_id IS NULL
            BEGIN
                SET @p_rows_updated = -1

                RETURN
            END
          ----------------------------
          
		--update pr_invoice_group
          UPDATE CapsPay.pr_invoice_group
          SET    is_finalized = 1,
                 updated_on = GETDATE(),
                 finalized_date = GETDATE(),
                 updated_by = @p_User_id
          WHERE  invoice_group_id = @p_Invoice_Group_Id
                 AND is_finalized = 0

          SET @ig_rows = @@ROWCOUNT
		--------------------------

          -- Insert Credit Garnishments, if any
          INSERT INTO CapsPay.eo_eor_employee_garnishment_credit
                      (eor_employee_garnishment_id,
                       invoice_group_id,
                       timecard_deduction_id,
                       amount,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by)
          SELECT     tcd.eor_employee_garnishment_id,
                     @p_Invoice_Group_Id,
                     tcd.timecard_deduction_id,
                     SUM(COALESCE(tcd.amount, 0.00)) * -1 AS amount,
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS created_on,
                     GETDATE() AS updated_on,
                     @p_User_id AS updated_by
          FROM       CapsPay.tc_timecard_deduction tcd
          INNER JOIN CapsPay.tc_timecard_header tch ON tcd.timecard_header_id = tch.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN CapsPay.ps_pay_sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                AND ps.invoice_group_id = @p_Invoice_Group_Id
                                                AND ps.is_deleted = 0
          INNER JOIN CapsPay.eo_eor_employee eoremp ON ps.eor_employee_id = eoremp.eor_employee_id
                                                       AND eoremp.is_deleted = 0
          WHERE      tcd.eor_employee_garnishment_id IS NOT NULL
                     AND tcd.is_deleted = 0
          GROUP      BY
            tcd.eor_employee_garnishment_id,
            tcd.timecard_deduction_id
          HAVING
            SUM(COALESCE(tcd.amount, 0.00)) != 0

          SET @garn_credit_rows = @@ROWCOUNT;

          -- Insert Credit MTF, if any
          WITH mtf_credit_amount(pay_sheet_id, timecard_header_id, timecard_deduction_id, timecard_header_id_old, pay_sheet_id_old, eor_employee_minor_trust_fund_id, amount)
               AS (SELECT          tch.pay_sheet_id,
                                   tch.timecard_header_id,
                                   tcd.timecard_deduction_id,
                                   tchold.timecard_header_id AS Timecard_Header_id_Old,
                                   tchold.pay_sheet_id AS Pay_Sheet_Id_old,
                                   ded.eor_employee_minor_trust_fund_id,
                                   CASE
                                     WHEN isnull(newded.amount, 0.00) = 0
                                          AND ded.amount = 0 THEN
                                       tcd.amount * -1
                                     WHEN isnull(newded.amount, 0.00) >= ded.amount THEN
                                       0.00
                                     ELSE
                                       ded.amount - isnull(newded.amount, 0.00)
                                   END AS amount
                   FROM            CapsPay.tc_timecard_header tch
                   INNER JOIN      CapsPay.pa_batch pb ON pb.batch_id = tch.batch_id
                                                          AND pb.is_deleted = 0
                   INNER JOIN      CapsPay.pr_invoice inv ON inv.invoice_id = pb.invoice_id
                                                             AND inv.is_deleted = 0
                                                             AND inv.invoice_group_id = @p_Invoice_Group_Id
                   INNER JOIN      CapsPay.tc_timecard_deduction tcd ON tch.timecard_header_id = tcd.timecard_header_id
                                                                        AND tcd.is_deleted = 0
                   INNER JOIN      CapsPay.ps_pay_sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                              AND ps.is_deleted = 0
                   LEFT OUTER JOIN CapsPay.ps_deduction newded ON ps.pay_sheet_id = newded.pay_sheet_id
                                                                  AND newded.eor_employee_minor_trust_fund_id = tcd.eor_employee_minor_trust_fund_id
                                                                  AND newded.is_deleted = 0
                   INNER JOIN      CapsPay.tc_timecard_header tchold ON tch.Timecard_Header_Adjustment_Id = tchold.timecard_header_id
                                                                        AND tchold.is_deleted = 0
			    INNER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Adjustment_Id=tch.Timecard_Header_Adjustment_Id AND tcha.Is_Deleted=0
                   INNER JOIN      CapsPay.ps_pay_sheet psold ON tchold.pay_sheet_id = psold.pay_sheet_id
                                                                 AND psold.is_deleted = 0
                   INNER JOIN      CapsPay.ps_deduction ded ON psold.pay_sheet_id = ded.pay_sheet_id
                                                               AND ded.eor_employee_minor_trust_fund_id = tcd.eor_employee_minor_trust_fund_id
                                                               AND ded.is_deleted = 0
                   WHERE           tch.is_deleted = 0
                                   AND tcha.is_check_reissue = 0)
          INSERT INTO CapsPay.eo_eor_employee_minor_trust_fund_credit
                      (eor_employee_minor_trust_fund_id,
                       invoice_group_id,
                       timecard_deduction_id,
                       amount,
                       is_deleted,
                       update_count,
                       created_on,
                       updated_on,
                       updated_by)
          SELECT     tcd.eor_employee_minor_trust_fund_id,
                     @p_Invoice_Group_Id,
                     tcd.timecard_deduction_id,
                     sel.amount * -1 AS amount,
                     0 AS Deleted,
                     0 AS update_count,
                     GETDATE() AS created_on,
                     GETDATE() AS updated_on,
                     @p_User_id AS updated_by
          FROM       CapsPay.tc_timecard_deduction tcd
          INNER JOIN mtf_credit_amount sel ON sel.timecard_deduction_id = tcd.timecard_deduction_id
                                              AND sel.amount > 0.00
          WHERE      tcd.is_deleted = 0
          ORDER      BY
            tcd.timecard_deduction_id

          SET @mtf_credit_rows = @@ROWCOUNT

          -- delete Tax Recoup Deductions as IG has been Finalized
          IF OBJECT_ID('tempdb..#zz_eor_employee_deduction') IS NOT NULL
            DROP TABLE #zz_eor_employee_deduction;

          SELECT     DISTINCT
                     eor_ded.Eor_Employee_Id,
                     eor_ded.eor_employee_deduction_id AS Eor_Employee_Deduction_Id
          INTO       #zz_eor_employee_deduction
          FROM       CapsPay.pr_invoice_group ig
          INNER JOIN CapsPay.ps_pay_sheet ps ON ps.invoice_group_id = ig.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN CapsPay.eo_eor_employee_deduction eor_ded ON eor_ded.eor_employee_id = ps.eor_employee_id
                                                                  AND eor_ded.invoice_group_id = @p_Invoice_Group_Id
                                                                  AND eor_ded.is_deleted = 1
          INNER JOIN CapsPay.pr_deduction_type pr ON eor_ded.deduction_type_id = pr.deduction_type_id
                                                     AND pr.is_deleted = 0
          INNER JOIN CapsPay.su_lookup su ON pr.deduction_type = su.value
                                             AND su.lookup_name = 'DEDUCTION_TYPE_AUTO_RECOUP'
                                             AND su.is_deleted = 0
          WHERE      ig.invoice_group_id = @p_Invoice_Group_Id

          UPDATE CapsPay.eo_eor_employee_deduction
          SET    is_deleted = 0,
                 updated_on = GETDATE(),
                 updated_by = @p_User_id
          FROM   CapsPay.eo_eor_employee_deduction eor_ded,
                 #zz_eor_employee_deduction zz
          WHERE  eor_ded.eor_employee_deduction_id = zz.eor_employee_deduction_id
                 AND eor_ded.is_deleted = 1

          SET @recoup_rows = @@ROWCOUNT
          SET @tot_rows = @ig_rows + @garn_credit_rows
                          + @mtf_credit_rows + @recoup_rows
          SET @p_rows_updated = @tot_rows
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH

      --  cleanup
      IF OBJECT_ID('tempdb..#zz_eor_employee_deduction') IS NOT NULL
        DROP TABLE #zz_eor_employee_deduction;
  END

GO