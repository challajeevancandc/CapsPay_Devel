SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_finalize_invoice_group] @P_Invoice_Group_Id INT,
                                                        @P_User_Id          INT,
                                                        @P_Rows_Updated     INT Output
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Ig_Rows INT
      DECLARE @Garn_Credit_Rows INT
      DECLARE @Mtf_Credit_Rows INT
      DECLARE @Recoup_Rows INT
      DECLARE @Tot_Rows INT

      BEGIN Try
      /* finalize process for invoice group*/
          --if all parameters null exit the sp
          IF @P_Invoice_Group_Id IS NULL
              OR @P_User_Id IS NULL
            BEGIN
                SET @P_Rows_Updated = -1

                RETURN
            END

          ----------------------------
          --update pr_invoice_group
          UPDATE Capspay.Pr_Invoice_Group
          SET    is_finalized = 1,
                 updated_on = GETDATE(),
                 finalized_date = GETDATE(),
                 updated_by = @P_User_Id
          WHERE  invoice_group_id = @P_Invoice_Group_Id
                 AND is_finalized = 0

          SET @Ig_Rows = @@ROWCOUNT

          --------------------------
          -- Insert Credit Garnishments, if any
          INSERT INTO Capspay.Eo_Eor_Employee_Garnishment_Credit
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
                     @P_Invoice_Group_Id,
                     tcd.timecard_deduction_id,
                     SUM(COALESCE(tcd.amount, 0.00)) * -1 AS amount,
                     0 AS is_deleted,
                     0 AS update_count,
                     GETDATE() AS created_on,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by
          FROM       Capspay.Tc_Timecard_Deduction tcd
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tcd.timecard_header_id = tch.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                AND ps.invoice_group_id = @P_Invoice_Group_Id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee eoremp ON ps.eor_employee_id = eoremp.eor_employee_id
                                                       AND eoremp.is_deleted = 0
          WHERE      tcd.eor_employee_garnishment_id IS NOT NULL
                     AND tcd.is_deleted = 0
          GROUP      BY
            tcd.eor_employee_garnishment_id,
            tcd.timecard_deduction_id
          HAVING
            SUM(COALESCE(tcd.amount, 0.00)) != 0

          SET @Garn_Credit_Rows = @@ROWCOUNT;

          -- Insert Credit MTF, if any
          WITH Mtf_credit_amount(pay_sheet_id, timecard_header_id, timecard_deduction_id, timecard_header_id_old, pay_sheet_id_old, eor_employee_minor_trust_fund_id, amount)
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
                   FROM            Capspay.Tc_Timecard_Header tch
                   INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                          AND pb.is_deleted = 0
                   INNER JOIN      Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                                                             AND inv.is_deleted = 0
                                                             AND inv.invoice_group_id = @P_Invoice_Group_Id
                   INNER JOIN      Capspay.Tc_Timecard_Deduction tcd ON tch.timecard_header_id = tcd.timecard_header_id
                                                                        AND tcd.is_deleted = 0
                   INNER JOIN      Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                              AND ps.is_deleted = 0
                   LEFT OUTER JOIN Capspay.Ps_Deduction newded ON ps.pay_sheet_id = newded.pay_sheet_id
                                                                  AND newded.eor_employee_minor_trust_fund_id = tcd.eor_employee_minor_trust_fund_id
                                                                  AND newded.is_deleted = 0
                   INNER JOIN      Capspay.Tc_Timecard_Header tchold ON tch.timecard_header_adjusted_from_id = tchold.timecard_header_id
                                                                        AND tchold.is_deleted = 0
                   INNER JOIN      Capspay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_adjustment_id = tch.timecard_header_id
                                                                                 AND tcha.is_deleted = 0
                   INNER JOIN      Capspay.Ps_Pay_Sheet psold ON tchold.pay_sheet_id = psold.pay_sheet_id
                                                                 AND psold.is_deleted = 0
                   INNER JOIN      Capspay.Ps_Deduction ded ON psold.pay_sheet_id = ded.pay_sheet_id
                                                               AND ded.eor_employee_minor_trust_fund_id = tcd.eor_employee_minor_trust_fund_id
                                                               AND ded.is_deleted = 0
                   WHERE           tch.is_deleted = 0
                                   AND tcha.is_check_reissue = 0)
          INSERT INTO Capspay.Eo_Eor_Employee_Minor_Trust_Fund_Credit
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
                     @P_Invoice_Group_Id,
                     tcd.timecard_deduction_id,
                     sel.amount * -1 AS amount,
                     0 AS Deleted,
                     0 AS update_count,
                     GETDATE() AS created_on,
                     GETDATE() AS updated_on,
                     @P_User_Id AS updated_by
          FROM       Capspay.Tc_Timecard_Deduction tcd
          INNER JOIN Mtf_credit_amount sel ON sel.timecard_deduction_id = tcd.timecard_deduction_id
                                              AND sel.amount > 0.00
          WHERE      tcd.is_deleted = 0
          ORDER      BY
            tcd.timecard_deduction_id

          SET @Mtf_Credit_Rows = @@ROWCOUNT

          -- delete Tax Recoup Deductions as IG has been Finalized
          IF OBJECT_ID('tempdb..#zz_eor_employee_deduction') IS NOT NULL
            DROP TABLE #zz_eor_employee_deduction;

          SELECT     DISTINCT
                     eor_ded.eor_employee_id,
                     eor_ded.eor_employee_deduction_id AS Eor_Employee_Deduction_Id
          INTO       #zz_eor_employee_deduction
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.invoice_group_id = ig.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Deduction eor_ded ON eor_ded.eor_employee_id = ps.eor_employee_id
                                                                  AND eor_ded.invoice_group_id = @P_Invoice_Group_Id
                                                                  AND eor_ded.is_deleted = 1
          INNER JOIN Capspay.Pr_Deduction_Type pr ON eor_ded.deduction_type_id = pr.deduction_type_id
                                                     AND pr.is_deleted = 0
          INNER JOIN Capspay.Su_Lookup su ON pr.deduction_type = su.value
                                             AND su.lookup_name = 'DEDUCTION_TYPE_AUTO_RECOUP'
                                             AND su.is_deleted = 0
          WHERE      ig.invoice_group_id = @P_Invoice_Group_Id

          UPDATE Capspay.Eo_Eor_Employee_Deduction
          SET    is_deleted = 0,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   Capspay.Eo_Eor_Employee_Deduction eor_ded,
                 #zz_eor_employee_deduction zz
          WHERE  eor_ded.eor_employee_deduction_id = zz.eor_employee_deduction_id
                 AND eor_ded.is_deleted = 1

          SET @Recoup_Rows = @@ROWCOUNT
          SET @Tot_Rows = @Ig_Rows + @Garn_Credit_Rows
                          + @Mtf_Credit_Rows + @Recoup_Rows
          SET @P_Rows_Updated = @Tot_Rows
      END Try

      BEGIN Catch
          THROW;
      END Catch

      --  cleanup
      IF OBJECT_ID('tempdb..#zz_eor_employee_deduction') IS NOT NULL
        DROP TABLE #zz_eor_employee_deduction;
  END

Go 
