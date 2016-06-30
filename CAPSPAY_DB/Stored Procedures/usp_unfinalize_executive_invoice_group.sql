SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_unfinalize_executive_invoice_group] @p_Invoice_Group_Id INT,
                                                                    @p_User_id          INT,
                                                                    @p_rows_updated     INT OUTPUT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @v_is_finalized SMALLINT
      DECLARE @v_error_msg VARCHAR(100)
      DECLARE @v_client_id BIGINT
      DECLARE @v_client_billing_pool_id BIGINT
      DECLARE @v_bank_check_rows INT
      DECLARE @v_payment_rows INT
      DECLARE @v_igr_rows INT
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
		  
          -- Get client id and billing for the invoice group
          SET @v_client_id = 0
          SET @v_client_billing_pool_id = 0

          SELECT     @v_client_id = ig.client_id,
                     @v_client_billing_pool_id = cl.client_billing_pool_id
          FROM       CapsPay.pr_invoice_group ig
          INNER JOIN CapsPay.cl_client cl ON cl.client_id = ig.client_id
                                             AND ig.invoice_group_id = @p_Invoice_Group_Id

          -- get all other invoice groups which has all employee of this invoice group in the same client or billing pool.
          IF OBJECT_ID('tempdb..#tmp_executive_pay_sheets') IS NOT NULL
            DROP TABLE #tmp_executive_pay_sheets

          SELECT          DISTINCT
                          ig.invoice_group_id,
                          ps.eor_employee_id,
                          0 is_included
          INTO            #tmp_executive_pay_sheets
          FROM            CapsPay.ps_pay_sheet ps
          INNER JOIN      CapsPay.pr_invoice_group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                         AND ig.is_deleted = 0
          INNER JOIN      CapsPay.cl_client cl ON cl.client_id = ig.client_id
                                                  AND cl.is_deleted = 0
          LEFT OUTER JOIN CapsPay.cl_client_billing_pool cbp ON cl.client_billing_pool_id = cbp.client_billing_pool_id
                                                                AND cbp.is_deleted = 0
          LEFT JOIN       (SELECT          ps.eor_employee_id
                           FROM            CapsPay.ps_pay_sheet ps
                           INNER JOIN      CapsPay.pr_invoice_group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                                          AND ig.is_deleted = 0
                           INNER JOIN      CapsPay.cl_client cl ON cl.client_id = ig.client_id
                                                                   AND cl.is_deleted = 0
                           LEFT OUTER JOIN CapsPay.cl_client_billing_pool cbp ON cbp.client_billing_pool_id = cl.client_billing_pool_id
                                                                                 AND cbp.is_deleted = 0
                           WHERE           ig.invoice_group_id = @p_Invoice_Group_Id
                                           AND ig.is_executive_pay = 1
                                           AND ig.is_checks_printed = 0
                                           AND ig.is_sent_to_accounting = 0
                                           AND ((COALESCE(@v_client_billing_pool_id, 0) = 0
                                                 AND cl.client_id = @v_client_id)
                                                 OR (@v_client_billing_pool_id = cbp.client_billing_pool_id))) exec_sheet ON exec_sheet.eor_employee_id = ps.eor_employee_id
          WHERE           ig.is_executive_pay = 1
                          AND ps.is_deleted = 0
                          AND ((COALESCE(@v_client_billing_pool_id, 0) = 0
                                AND cl.client_id = @v_client_id)
                                OR (@v_client_billing_pool_id = cbp.client_billing_pool_id))
                          AND ig.is_checks_printed = 0
                          AND ig.is_sent_to_accounting = 0

          UPDATE CapsPay.aa_bank_check_num_audit
          SET    is_deleted = 1,
                 updated_by = @p_User_id
          FROM   CapsPay.aa_bank_check_num_audit chk_num_adt
                 INNER JOIN #tmp_executive_pay_sheets sheets ON sheets.invoice_group_id = chk_num_adt.invoice_group_id

          SET @v_bank_check_rows = @@ROWCOUNT

          UPDATE CapsPay.ps_payment
          SET    is_deleted = 1
          FROM   CapsPay.ps_payment pp
                 INNER JOIN CapsPay.ps_pay_sheet ps ON ps.pay_sheet_id = pp.pay_sheet_id
                                                       AND ps.is_deleted = 0
                                                       AND pp.payment_status != 'V'
                 INNER JOIN #tmp_executive_pay_sheets sheets ON sheets.invoice_group_id = ps.invoice_group_id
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
          FROM   CapsPay.pr_invoice_group ig
                 INNER JOIN #tmp_executive_pay_sheets sheets ON sheets.invoice_group_id = ig.invoice_group_id
          WHERE  is_finalized = 1
                 AND ig.is_deleted = 0

          SET @v_igr_rows = @@ROWCOUNT

          IF OBJECT_ID('tempdb..#tmp_garnishment_credit') IS NOT NULL
            DROP TABLE #tmp_garnishment_credit

          SELECT     eor_garn_cred.eor_employee_garnishment_credit_id
          INTO       #tmp_garnishment_credit
          FROM       CapsPay.pr_invoice_group ig
          INNER JOIN CapsPay.ps_pay_sheet ps ON ps.invoice_group_id = ig.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN CapsPay.eo_eor_employee_garnishment eor_garn ON eor_garn.eor_employee_id = ps.eor_employee_id
                                                                     AND eor_garn.is_deleted = 0
          INNER JOIN CapsPay.eo_eor_employee_garnishment_credit eor_garn_cred ON eor_garn_cred.eor_employee_garnishment_id = eor_garn.eor_employee_garnishment_id
                                                                                 AND eor_garn_cred.invoice_group_id = ig.invoice_group_id
                                                                                 AND eor_garn_cred.is_deleted = 0
          INNER JOIN #tmp_executive_pay_sheets sheets ON sheets.invoice_group_id = ig.invoice_group_id
          WHERE      ig.is_deleted = 0

          UPDATE CapsPay.eo_eor_employee_garnishment_credit
          SET    is_deleted = 1,
                 updated_on = GETDATE(),
                 updated_by = @p_User_id
          FROM   CapsPay.eo_eor_employee_garnishment_credit eor_garn_cred,
                 #tmp_garnishment_credit garn_cred
          WHERE  eor_garn_cred.eor_employee_garnishment_credit_id = garn_cred.eor_employee_garnishment_credit_id

          SET @v_garn_credit_rows = @@ROWCOUNT

          IF OBJECT_ID('tempdb..#tmp_garnishment_credit') IS NOT NULL
            DROP TABLE #tmp_garnishment_credit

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
                                                                                     AND eor_mtf_cred.invoice_group_id = ig.invoice_group_id
                                                                                     AND eor_mtf_cred.is_deleted = 0
          INNER JOIN #tmp_executive_pay_sheets sheets ON sheets.invoice_group_id = ig.invoice_group_id
          WHERE      ig.is_deleted = 0

          UPDATE CapsPay.eo_eor_employee_minor_trust_fund_credit
          SET    is_deleted = 1,
                 updated_on = GETDATE(),
                 updated_by = @p_User_id
          FROM   CapsPay.eo_eor_employee_minor_trust_fund_credit eor_mtf_cred,
                 #tmp_minor_trust_fund_credit mtf_cred
          WHERE  eor_mtf_cred.eor_employee_minor_trust_fund_credit_id = mtf_cred.eor_employee_minor_trust_fund_credit_id

          SET @v_mtf_credit_rows = @@ROWCOUNT

          IF OBJECT_ID('tempdb..#tmp_minor_trust_fund_credit') IS NOT NULL
            DROP TABLE #tmp_minor_trust_fund_credit

		-- Delete Errors and Warnings From pr_Invoice message for this Invoice Group
	     UPDATE CapsPay.Pr_Invoice_Messages
	     SET Is_Deleted=1
	     WHERE Invoice_Group_Id=@P_Invoice_Group_Id

          SET @v_tot_rows = @v_payment_rows + @v_igr_rows
                            + @v_bank_check_rows + @v_garn_credit_rows
                            + @v_mtf_credit_rows+@@ROWCOUNT
          SET @p_rows_updated = @v_tot_rows
      END TRY

      BEGIN CATCH
          THROW 1, @v_error_msg, 1;
      END CATCH
  END

GO
