SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_unfinalize_executive_invoice_group] @P_Invoice_Group_Id VARCHAR(Max),
                                                                    @P_User_Id          INT,
                                                                    @P_Rows_Updated     INT Output
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

	 DECLARE @Sql NVARCHAR(Max);

      DECLARE @V_Is_Finalized SMALLINT
      DECLARE @V_Error_Msg VARCHAR(100)
      DECLARE @V_Client_Id BIGINT
      DECLARE @V_Client_Billing_Pool_Id BIGINT
      DECLARE @V_Bank_Check_Rows INT
      DECLARE @V_Payment_Rows INT
      DECLARE @V_Igr_Rows INT
      DECLARE @V_Garn_Credit_Rows INT
      DECLARE @V_Mtf_Credit_Rows INT
      DECLARE @V_Tot_Rows INT

	 IF OBJECT_ID('tempdb..#tmp_invoice_group_id ') IS NOT NULL
	 DROP TABLE #tmp_invoice_group_id

	 IF OBJECT_ID('tempdb..#tmp_client_billing_pool ') IS NOT NULL
	 DROP TABLE #tmp_client_billing_pool

      CREATE TABLE #tmp_invoice_group_id
        (
           invoice_group_id BIGINT
        )

      SET @Sql='INSERT INTO #tmp_invoice_group_id Select '
               + REPLACE(@P_Invoice_Group_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      BEGIN Try
          IF @P_Invoice_Group_Id IS NULL
              OR @P_User_Id IS NULL
            BEGIN
                SET @P_Rows_Updated = -1

                RETURN
            END

          IF EXISTS(SELECT     1
                    FROM       Capspay.Pr_Invoice_Group ig
                    INNER JOIN #tmp_invoice_group_id tmp ON tmp.invoice_group_id = ig.invoice_group_id
                    WHERE      ig.is_finalized = 0)
            BEGIN
                SET @P_Rows_Updated = -1

                SELECT     @V_Error_Msg = concat('Cannot unfinalize Invoice Group ', MAX(ig.invoice_group_id))
                FROM       Capspay.Pr_Invoice_Group ig
                INNER JOIN #tmp_invoice_group_id tmp ON tmp.invoice_group_id = ig.invoice_group_id
                WHERE      ig.is_finalized = 0

                RETURN
            END;

		  WITH exec_ig(Invoice_group_id)
		  AS(
		  SELECT DISTINCT ig.Invoice_Group_Id
		  FROM CapsPay.Ps_Pay_Sheet ps_emp
		  INNER JOIN (
		  SELECT DISTINCT ps.Eor_Employee_Id
		  FROM CapsPay.Ps_Pay_Sheet ps
		  INNER JOIN #tmp_invoice_group_id ig ON ig.invoice_group_id = ps.Invoice_Group_Id) AS exec_pay_emp ON exec_pay_emp.Eor_Employee_Id = ps_emp.Eor_Employee_Id
		  INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps_emp.Invoice_Group_Id AND ig.Is_Deleted=0
		  WHERE ps_emp.Is_Deleted=0
		  AND ig.Is_Sent_To_Accounting=0 AND ((ig.is_checks_printed in (1,0) AND ig.Invoice_Group_Id=@P_Invoice_Group_Id) OR ig.Is_Checks_Printed=0)
		  AND ig.Is_Finalized=1
		  AND ig.Is_Executive_Pay=1)

		  INSERT INTO #tmp_invoice_group_id
		  SELECT invoice_group_id FROM exec_ig

          UPDATE Capspay.Pa_Batch
          SET    batch_status = 'Invoiced',
                 updated_by = @P_User_Id
          FROM   Capspay.Pa_Batch pb
                 INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
			  INNER JOIN #tmp_invoice_group_id ig ON ig.invoice_group_id = inv.invoice_group_id
          WHERE  pb.is_deleted = 0
                 AND inv.is_deleted = 0

          -- Get client id and billing for the invoice group
          SET @V_Client_Id = 0
          SET @V_Client_Billing_Pool_Id = 0

          SELECT     ig.client_id,
                     cl.client_billing_pool_id
				 INTO #tmp_client_billing_pool
          FROM       Capspay.Pr_Invoice_Group ig
		INNER JOIN #tmp_invoice_group_id tmp ON ig.invoice_group_id = tmp.invoice_group_id
          INNER JOIN Capspay.Cl_Client cl ON cl.client_id = ig.client_id


          -- get all other invoice groups which has all employee of this invoice group in the same client or billing pool.
          IF OBJECT_ID('tempdb..#tmp_executive_pay_sheets') IS NOT NULL
            DROP TABLE #tmp_executive_pay_sheets

          SELECT          DISTINCT
                          ig.invoice_group_id,
                          ps.eor_employee_id,
                          0 is_included
          INTO            #tmp_executive_pay_sheets
          FROM            Capspay.Ps_Pay_Sheet ps
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                         AND ig.is_deleted = 0
          INNER JOIN #tmp_invoice_group_id tmp ON ig.invoice_group_id = tmp.invoice_group_id
          INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = ig.client_id
                                                  AND cl.is_deleted = 0
          LEFT OUTER JOIN Capspay.Cl_Client_Billing_Pool cbp ON cl.client_billing_pool_id = cbp.client_billing_pool_id
                                                                AND cbp.is_deleted = 0
          LEFT JOIN #tmp_client_billing_pool clbp ON clbp.Client_Id = cl.Client_Id
		LEFT JOIN       (SELECT          ps.eor_employee_id
                           FROM            Capspay.Ps_Pay_Sheet ps
                           INNER JOIN      Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                                          AND ig.is_deleted = 0
                           INNER JOIN #tmp_invoice_group_id tmp ON ig.invoice_group_id = tmp.invoice_group_id
					  INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = ig.client_id
                                                                   AND cl.is_deleted = 0
                           LEFT OUTER JOIN Capspay.Cl_Client_Billing_Pool cbp ON cbp.client_billing_pool_id = cl.client_billing_pool_id
                                                                                 AND cbp.is_deleted = 0
					  LEFT JOIN #tmp_client_billing_pool clbp ON clbp.Client_Id = cl.Client_Id
                           WHERE           ig.is_executive_pay = 1
                                           AND ((ig.is_checks_printed in (1,0) AND ig.Invoice_Group_Id=@P_Invoice_Group_Id) OR ig.Is_Checks_Printed=0)
                                           AND ig.is_sent_to_accounting = 0
                                           AND ((COALESCE(clbp.Client_Billing_Pool_Id, 0) = 0
                                                 AND cl.client_id = clbp.Client_Id)
                                                 OR (clbp.Client_Billing_Pool_Id = cbp.client_billing_pool_id))) exec_sheet ON exec_sheet.eor_employee_id = ps.eor_employee_id
          WHERE           ig.is_executive_pay = 1
                          AND ps.is_deleted = 0
                          AND ((COALESCE(clbp.Client_Billing_Pool_Id, 0) = 0
                                AND cl.client_id = clbp.Client_Id)
                                OR (clbp.Client_Billing_Pool_Id = cbp.client_billing_pool_id))
                          AND ((ig.is_checks_printed in (1,0) AND ig.Invoice_Group_Id=@P_Invoice_Group_Id) OR ig.Is_Checks_Printed=0)
                          AND ig.is_sent_to_accounting = 0


          UPDATE Capspay.Aa_Bank_Check_Num_Audit
          SET    is_deleted = 1,
                 updated_by = @P_User_Id
          FROM   Capspay.Aa_Bank_Check_Num_Audit chk_num_adt
                 INNER JOIN #tmp_executive_pay_sheets sheets ON sheets.invoice_group_id = chk_num_adt.invoice_group_id

          SET @V_Bank_Check_Rows = @@ROWCOUNT

          UPDATE Capspay.Ps_Payment
          SET    is_deleted = 1
          FROM   Capspay.Ps_Payment pp
                 INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = pp.pay_sheet_id
                                                       AND ps.is_deleted = 0
                                                       AND pp.payment_status != 'V'
                 INNER JOIN #tmp_executive_pay_sheets sheets ON sheets.invoice_group_id = ps.invoice_group_id
          WHERE  pp.is_deleted = 0

          SET @V_Payment_Rows = @@ROWCOUNT

          UPDATE Capspay.Pr_Invoice_Group
          SET    is_finalized = 0,
                 finalized_date = NULL,
                 is_check_numbers_assigned = 0,
                 is_checks_printed = 0,
                 is_on_hold = 1,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id,
				 dd_effective_date = NULL
          FROM   Capspay.Pr_Invoice_Group ig
                 INNER JOIN #tmp_executive_pay_sheets sheets ON sheets.invoice_group_id = ig.invoice_group_id
          WHERE  is_finalized = 1
                 AND ig.is_deleted = 0

          SET @V_Igr_Rows = @@ROWCOUNT

          IF OBJECT_ID('tempdb..#tmp_garnishment_credit') IS NOT NULL
            DROP TABLE #tmp_garnishment_credit

          SELECT     eor_garn_cred.eor_employee_garnishment_credit_id
          INTO       #tmp_garnishment_credit
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.invoice_group_id = ig.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Garnishment eor_garn ON eor_garn.eor_employee_id = ps.eor_employee_id
                                                                     AND eor_garn.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Garnishment_Credit eor_garn_cred ON eor_garn_cred.eor_employee_garnishment_id = eor_garn.eor_employee_garnishment_id
                                                                                 AND eor_garn_cred.invoice_group_id = ig.invoice_group_id
                                                                                 AND eor_garn_cred.is_deleted = 0
          INNER JOIN #tmp_executive_pay_sheets sheets ON sheets.invoice_group_id = ig.invoice_group_id
          WHERE      ig.is_deleted = 0

          UPDATE Capspay.Eo_Eor_Employee_Garnishment_Credit
          SET    is_deleted = 1,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   Capspay.Eo_Eor_Employee_Garnishment_Credit eor_garn_cred,
                 #tmp_garnishment_credit garn_cred
          WHERE  eor_garn_cred.eor_employee_garnishment_credit_id = garn_cred.eor_employee_garnishment_credit_id

          SET @V_Garn_Credit_Rows = @@ROWCOUNT

          IF OBJECT_ID('tempdb..#tmp_garnishment_credit') IS NOT NULL
            DROP TABLE #tmp_garnishment_credit

          IF OBJECT_ID('tempdb..#tmp_minor_trust_fund_credit') IS NOT NULL
            DROP TABLE #tmp_minor_trust_fund_credit

          SELECT     eor_mtf_cred.eor_employee_minor_trust_fund_credit_id
          INTO       #tmp_minor_trust_fund_credit
          FROM       Capspay.Pr_Invoice_Group ig
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.invoice_group_id = ig.invoice_group_id
                                                AND ps.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund eor_mtf ON eor_mtf.eor_employee_id = ps.eor_employee_id
                                                                         AND eor_mtf.is_deleted = 0
          INNER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund_Credit eor_mtf_cred ON eor_mtf_cred.eor_employee_minor_trust_fund_id = eor_mtf.eor_employee_minor_trust_fund_id
                                                                                     AND eor_mtf_cred.invoice_group_id = ig.invoice_group_id
                                                                                     AND eor_mtf_cred.is_deleted = 0
          INNER JOIN #tmp_executive_pay_sheets sheets ON sheets.invoice_group_id = ig.invoice_group_id
          WHERE      ig.is_deleted = 0

          UPDATE Capspay.Eo_Eor_Employee_Minor_Trust_Fund_Credit
          SET    is_deleted = 1,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   Capspay.Eo_Eor_Employee_Minor_Trust_Fund_Credit eor_mtf_cred,
                 #tmp_minor_trust_fund_credit mtf_cred
          WHERE  eor_mtf_cred.eor_employee_minor_trust_fund_credit_id = mtf_cred.eor_employee_minor_trust_fund_credit_id

          SET @V_Mtf_Credit_Rows = @@ROWCOUNT

          IF OBJECT_ID('tempdb..#tmp_minor_trust_fund_credit') IS NOT NULL
            DROP TABLE #tmp_minor_trust_fund_credit

          SET @V_Tot_Rows = @V_Payment_Rows + @V_Igr_Rows
                            + @V_Bank_Check_Rows + @V_Garn_Credit_Rows
                            + @V_Mtf_Credit_Rows
          SET @P_Rows_Updated = @V_Tot_Rows
      END Try

      BEGIN Catch
          THROW 1, @V_Error_Msg, 1;
      END Catch
  END

GO
