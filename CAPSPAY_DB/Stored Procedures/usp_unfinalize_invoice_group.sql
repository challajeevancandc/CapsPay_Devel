SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_unfinalize_invoice_group] @p_Invoice_Group_Id BIGINT,
                                                          @p_User_id          INT,
                                                          @p_rows_updated     INT OUTPUT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @v_is_finalized SMALLINT
      DECLARE @v_error_msg VARCHAR(100)
      DECLARE @v_bank_check_rows INT
      DECLARE @v_payment_rows INT
      DECLARE @v_ig_rows INT
      DECLARE @v_garn_credit_rows INT
      DECLARE @v_mtf_credit_rows INT
      DECLARE @v_tot_rows INT

      BEGIN TRY
          IF @p_Invoice_Group_Id = 0
              OR @p_User_id = 0
            BEGIN
                SET @p_rows_updated = -1

                RETURN
            END

          SET @p_rows_updated = 0
          SET @v_is_finalized = 0

          SELECT @v_is_finalized = ig.is_finalized
          FROM   CapsPay.pr_invoice_group ig
          WHERE  ig.invoice_group_id = @p_Invoice_Group_Id

          IF @v_is_finalized != 1
            BEGIN
                SET @p_rows_updated = -1
                SET @v_error_msg = concat('Cannot unfinalize Invoice Group ', @p_Invoice_Group_Id)

                RETURN
            END

		  UPDATE CapsPay.Pa_Batch
			SET Batch_Status = 'Invoiced', Updated_By = @p_User_id
		  FROM CapsPay.Pa_Batch pb 
		  INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = pb.Invoice_Id
		  WHERE pb.Is_Deleted = 0 AND inv.Is_Deleted = 0 
			AND inv.Invoice_Group_Id = @p_Invoice_Group_Id
		  
          UPDATE CapsPay.aa_bank_check_num_audit
          SET    is_deleted = 1,
                 updated_by = @p_User_id
          WHERE  invoice_group_id = @p_Invoice_Group_Id

          SET @v_bank_check_rows = @@ROWCOUNT

          UPDATE CapsPay.ps_payment
          SET    is_deleted = 1
          FROM   CapsPay.ps_payment pp
                 INNER JOIN CapsPay.ps_pay_sheet ps ON ps.pay_sheet_id = pp.pay_sheet_id
                                                       AND ps.invoice_group_id = @p_Invoice_Group_Id
                                                       AND ps.is_deleted = 0
                                                       AND pp.payment_status != 'V'
          WHERE  pp.is_deleted = 0

          SET @v_payment_rows = @@ROWCOUNT

          UPDATE CapsPay.pr_invoice_group
          SET    is_finalized = 0,
                 finalized_date = NULL,
                 is_check_numbers_assigned = 0,
                 is_checks_printed = 0,
                 is_on_hold = 1,
                 updated_on = GETDATE(),
                 updated_by = @p_User_id
          WHERE  invoice_group_id = @p_Invoice_Group_Id
                 AND is_finalized = 1

          SET @v_ig_rows = @@ROWCOUNT

          -- Delete Garnishment Credits as IG has been unfinalized
          IF OBJECT_ID('tempdb..#tmp_garnishment_credit') IS NOT NULL
            DROP TABLE #tmp_garnishment_credit

          SELECT     eor_gar_cred.eor_employee_garnishment_credit_id
          INTO       #tmp_garnishment_credit
          FROM       CapsPay.pr_invoice_group ig
          INNER JOIN CapsPay.ps_pay_sheet ps ON ps.invoice_group_id = ig.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN CapsPay.eo_eor_employee_garnishment eor_gar ON eor_gar.eor_employee_id = ps.eor_employee_id
                                                                    AND eor_gar.is_deleted = 0
          INNER JOIN CapsPay.eo_eor_employee_garnishment_credit eor_gar_cred ON eor_gar_cred.eor_employee_garnishment_id = eor_gar.eor_employee_garnishment_id
                                                                                AND eor_gar_cred.invoice_group_id = ig.invoice_group_id
                                                                                AND eor_gar_cred.is_deleted = 0
          WHERE      ig.invoice_group_id = @p_Invoice_Group_Id

          UPDATE CapsPay.eo_eor_employee_garnishment_credit
          SET    is_deleted = 1,
                 updated_on = GETDATE(),
                 updated_by = @p_User_id
          FROM   CapsPay.eo_eor_employee_garnishment_credit eor_gar_cred,
                 #tmp_garnishment_credit gar_cred
          WHERE  eor_gar_cred.eor_employee_garnishment_credit_id = gar_cred.eor_employee_garnishment_credit_id

          SET @v_garn_credit_rows = @@ROWCOUNT

          IF OBJECT_ID('tempdb..#tmp_garnishment_credit') IS NOT NULL
            DROP TABLE #tmp_garnishment_credit

          -- Delete MTF Credits as IG has been unfinalized
          IF OBJECT_ID('tempdb..#tmp_minor_trust_fund_credit') IS NOT NULL
            DROP TABLE #tmp_minor_trust_fund_credit

          SELECT     eor_mtf_cred.eor_employee_minor_trust_fund_credit_id
          INTO       #tmp_minor_trust_fund_credit
          FROM       CapsPay.pr_invoice_group ig
          INNER JOIN CapsPay.ps_pay_sheet ps ON ps.invoice_group_id = ig.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN CapsPay.eo_eor_employee_minor_trust_fund eor_mtf ON eor_mtf.eor_employee_id = ps.eor_employee_id
                                                                         AND eor_mtf.is_deleted = 0
          INNER JOIN CapsPay.eo_eor_employee_minor_trust_fund_credit eor_mtf_cred ON eor_mtf_cred.eor_employee_minor_trust_fund_id = eor_mtf.eor_employee_minor_trust_fund_id
                                                                                     AND eor_mtf_cred.invoice_group_id = Ig.invoice_group_id
                                                                                     AND eor_mtf_cred.is_deleted = 0
          WHERE      ig.invoice_group_id = @p_Invoice_Group_Id

          UPDATE CapsPay.eo_eor_employee_minor_trust_fund_credit
          SET    is_deleted = 1,
                 Updated_On = GETDATE(),
                 Updated_By = @p_User_id
          FROM   CapsPay.eo_eor_employee_minor_trust_fund_credit eor_mtf_cred
                 INNER JOIN #tmp_minor_trust_fund_credit mtf_cred ON mtf_cred.eor_employee_minor_trust_fund_credit_id = eor_mtf_cred.eor_employee_minor_trust_fund_credit_id

          SET @v_mtf_credit_rows = @@ROWCOUNT

          IF OBJECT_ID('tempdb..#tmp_minor_trust_fund_credit') IS NOT NULL
            DROP TABLE #tmp_minor_trust_fund_credit

		-- Delete Errors and Warnings From pr_Invoice message for this Invoice Group
	     UPDATE CapsPay.Pr_Invoice_Messages
	     SET Is_Deleted=1
	     WHERE Invoice_Group_Id=@P_Invoice_Group_Id

          SET @v_tot_rows = @v_payment_rows + @v_ig_rows
                            + @v_bank_check_rows + @v_garn_credit_rows
                            + @v_mtf_credit_rows+@@ROWCOUNT
          SET @p_rows_updated = @v_tot_rows
      END TRY

      BEGIN CATCH
          THROW 1, @v_error_msg, 1;
      END CATCH
  END

GO
