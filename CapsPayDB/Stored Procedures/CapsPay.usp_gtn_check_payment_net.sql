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
                     AND YEAR(ps.pay_date) < YEAR(GETDATE())
                     AND ps.is_deleted = 0


			INSERT INTO #pay_sheet_errors_temp
                      (emp,
                       ppnet,
                       psnet)
         SELECT     TOP(1) concat('**ERROR** invoice group: ',@P_Invoice_Group_Id,' has incorrect bank details. Please provide valid bank details ') AS emp,
                            0 AS ppNet,
                            0 AS psNet
          -- INTO #pay_sheet_errors_temp 
          FROM       CapsPay.Pr_Invoice_Group ig  
			INNER JOIN  CapsPay.Office_Bank_Mapping om ON ig.Eor_Id = om.Eor_Id 
											   AND ig.Office_Id = om.Office_Id  
											   AND ig.Is_Deleted=0
			WHERE   ig.Invoice_Group_Id=@P_Invoice_Group_Id  
					 AND  ISNULL(om.Bank_Id,0)!=ISNULL(ig.Bank_Id,0)
					 AND ig.Is_Auto_Mode=1
                     AND ig.is_deleted = 0
		 
		 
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

          SELECT TOP(1) emp
          FROM   #pay_sheet_errors_temp
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

GO
