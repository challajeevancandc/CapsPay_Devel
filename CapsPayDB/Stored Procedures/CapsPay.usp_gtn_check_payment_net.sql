SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_check_payment_net] @P_Invoice_Group_Id BIGINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      BEGIN Try
          IF @P_Invoice_Group_Id = 0
            RETURN

          IF OBJECT_ID('tempdb..#pay_sheet_errors_temp') IS NOT NULL
            DROP TABLE #pay_sheet_errors_temp

          CREATE TABLE #pay_sheet_errors_temp
            (
               emp   NVARCHAR(2000),
               ppnet DECIMAL(18, 2),
               psnet DECIMAL(18, 2)
            )
			

          INSERT INTO #pay_sheet_errors_temp
                      (emp,
                       ppnet,
                       psnet)
          SELECT     TOP(1) concat('**ERROR** Inovice group: ', @P_Invoice_Group_Id, ' has finalized in previous year, re-run invoicing') AS emp,
                            0 AS ppNet,
                            0 AS psNet
          -- INTO #pay_sheet_errors_temp 
          FROM       Capspay.Ps_Pay_Sheet ps
          INNER JOIN Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                    AND ig.is_deleted = 0
                                                    AND ig.is_adjusted_pre_close_w2 = 0
                                                    AND ig.is_prior_year_w2 = 0
          WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                     AND YEAR(ps.pay_date) != YEAR(GETDATE())
                     AND ps.is_deleted = 0

          INSERT INTO #pay_sheet_errors_temp
                      (emp,
                       ppnet,
                       psnet)
          SELECT          TOP(1) concat('**ERROR** Failure on SSN: ', ee.eor_ssn, ' - ', ee.eor_last_name, ', ', ee.eor_first_name, '.  Net on checks/DD should be: ', MAX(ps.net_amount),
                                 ' but is is: ',
                                 SUM
                                 (
                                 COALESCE(pp.amount, 0)))
                                 AS emp,
                                 SUM(COALESCE(pp.amount, 0)) AS ppNet,
                                 SUM(ps.net_amount) AS psNet
          FROM            Capspay.Ps_Pay_Sheet ps
          INNER JOIN      Capspay.Vw_Employee_Keys ee ON ee.eor_employee_id = ps.eor_employee_id
          LEFT OUTER JOIN (SELECT     pm.pay_sheet_id,
                                      SUM(amount) AS amount,
                                      pm.payment_status
                           FROM       Capspay.Ps_Payment pm
                           INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = pm.pay_sheet_id
                           WHERE      sheet.invoice_group_id = @P_Invoice_Group_Id
                                      AND sheet.is_deleted = 0
                                      AND pm.is_deleted = 0
                           GROUP      BY
                            pm.pay_sheet_id,
                            pm.payment_status) pp ON pp.pay_sheet_id = ps.pay_sheet_id
                                                     AND (COALESCE(pp.payment_status, '') != 'V'
                                                           OR ps.net_amount < 0)
          WHERE           ps.invoice_group_id = @P_Invoice_Group_Id
                          AND ps.net_amount != 0
                          AND ps.is_deleted = 0
          GROUP           BY
            ps.pay_sheet_id,
            ee.eor_ssn,
            ee.eor_last_name,
            ee.eor_first_name
          HAVING
            SUM(COALESCE(pp.amount, 0)) != SUM(ps.net_amount)
          ORDER           BY
            ps.pay_sheet_id DESC
			
			INSERT INTO #pay_sheet_errors_temp
        (
            emp,
            ppnet,
            psnet
        )
        SELECT TOP 1
               'Invoice Credit Terms ' + ISNULL(Inv.Credit_Terms, '') + ' does not match with the setup '
               + ISNULL(COALESCE(   CASE
                                        WHEN LEN(LTRIM(RTRIM(ISNULL(proj.Credit_Terms, '')))) = 0 THEN
                                            NULL
                                        ELSE
                                            proj.Credit_Terms
                                    END,
                                    cli.Credit_Terms
                                ),
                        ''
                       ),
               0 AS ppnet,
               0 AS psnet
        FROM CapsPay.Pr_Invoice Inv
            JOIN CapsPay.Pr_Invoice_Group Ig
                ON Ig.Invoice_Group_Id = Inv.Invoice_Group_Id
                   AND Ig.Is_Deleted = 0
                   AND Inv.Is_Deleted = 0
            JOIN [CapsPay].Pa_Batch ba
                ON Inv.Invoice_Id = ba.Invoice_Id
                   AND ba.Is_Deleted = 0
            JOIN [CapsPay].Cl_Project proj
                ON ba.Project_Id = proj.Project_Id
                   AND proj.Is_Deleted = 0
            JOIN [CapsPay].Cl_Client cli
                ON proj.Client_Id = cli.Client_Id
                   AND cli.Is_Deleted = 0
            JOIN [CapsPay].[Su_Lookup] Terms
                ON Terms.Value = COALESCE(   CASE
                                                 WHEN LEN(LTRIM(RTRIM(ISNULL(proj.Credit_Terms, '')))) = 0 THEN
                                                     NULL
                                                 ELSE
                                                     proj.Credit_Terms
                                             END,
                                             cli.Credit_Terms
                                         )
                   AND Terms.Is_Deleted = 0
        WHERE Ig.Invoice_Group_Id = @P_Invoice_Group_Id
              AND ISNULL(Inv.Credit_Terms, '') != ISNULL(
                                                            COALESCE(
                                                                        CASE
                                                                            WHEN LEN(LTRIM(RTRIM(ISNULL(
                                                                                                           proj.Credit_Terms,
                                                                                                           ''
                                                                                                       )
                                                                                                )
                                                                                          )
                                                                                    ) = 0 THEN
                                                                                NULL
                                                                            ELSE
                                                                                proj.Credit_Terms
                                                                        END,
                                                                        cli.Credit_Terms
                                                                    ),
                                                            ''
                                                        )
					AND NOT EXISTS(SELECT 1
                                FROM   CapsPay.Pr_Invoice inv
                                JOIN   CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                              AND pb.is_deleted = 0
                                WHERE  pb.is_deleted = 0
                                       AND inv.invoice_group_id = @P_Invoice_Group_Id
                                GROUP  BY
                                 inv.invoice_group_id
                                HAVING
                                 COUNT(DISTINCT pb.batch_id) > 1)
					AND ISNULL(ba.Batch_Type,'') != 'Reissue-Checks';;



          SELECT TOP(1) emp
          FROM   #pay_sheet_errors_temp
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

GO
