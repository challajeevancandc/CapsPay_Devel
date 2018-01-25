SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_gtn_update_paydate_for_check_print] @P_Invoice_Group_Id BIGINT,
                                                                    @P_User_Id          INT,
                                                                    @P_Pay_Date         DATE
AS
  BEGIN
      DECLARE @V_Pay_Date DATE

      BEGIN Try
          IF @P_Invoice_Group_Id IS NULL
              OR @P_User_Id IS NULL
            RETURN;

          -- Check for year cross year check prints.
          IF YEAR(@P_Pay_Date) != YEAR(GETDATE())
            RETURN;

          --
          SET @V_Pay_Date = format(GETDATE(), 'yyyy-MM-dd')

          --
          IF @P_Pay_Date IS NOT NULL
             AND @P_Pay_Date > @V_Pay_Date
             -- AND (DATEDIFF(Day, @P_Pay_Date, GETDATE()) < 8)
             AND (MONTH(@P_Pay_Date) = MONTH(GETDATE()))
            SET @V_Pay_Date = @P_Pay_Date

	     IF DATEDIFF(Day, @P_Pay_Date, GETDATE()) < 1
		  SET @V_Pay_Date = format(GETDATE(), 'yyyy-MM-dd')

          --
          UPDATE Capspay.Ps_Pay_Sheet
          SET    pay_date = @V_Pay_Date,
                 pay_year = format(@V_Pay_Date, 'yyyy'),
                 pay_year_month = format(@V_Pay_Date, 'yyyyMM'),
                 pay_period_d = concat(format(@V_Pay_Date, 'yyyyMM'), DATEPART(Day, @V_Pay_Date)),
                 pay_period_w = concat(format(@V_Pay_Date, 'yyyy'), RIGHT('0'
                                                                          + CAST(DATEPART(Week, @V_Pay_Date) AS VARCHAR), 2)),
                 pay_period_bw = concat(format(@V_Pay_Date, 'yyyy'), RIGHT('0'
                                                                           + CAST(FLOOR(DATEPART(Week, @V_Pay_Date)/2) + DATEPART(Week, @V_Pay_Date) % 2 AS VARCHAR), 2)),
                 pay_period_sm = concat(format(@V_Pay_Date, 'yyyy'), RIGHT('0' + CAST (CASE WHEN DATEPART(Day, @V_Pay_Date) <= 15 THEN((MONTH(@V_Pay_Date)*2) -1) ELSE(MONTH(@V_Pay_Date)*2) END AS
                                                                           VARCHAR),
                                                                     2)),
                 pay_period_m = format(@V_Pay_Date, 'yyyyMM'),
                 pay_period_q = concat(format(@V_Pay_Date, 'yyyy'), RIGHT('0'
                                                                          + CAST(DATEPART(Quarter, @V_Pay_Date) AS VARCHAR), 2)),
                 pay_period_sa = concat(format(@V_Pay_Date, 'yyyy'), RIGHT('0' + (CASE
                                                                                    WHEN MONTH(@V_Pay_Date) < 7 THEN
                                                                                      1
                                                                                    ELSE
                                                                                      2
                                                                                  END), 2))
          WHERE  invoice_group_id = @P_Invoice_Group_Id
                 AND is_deleted = 0

          UPDATE Capspay.Pr_Invoice_Sheet
          SET    pay_date = @V_Pay_Date,
                 pay_year = format(@V_Pay_Date, 'yyyy'),
                 pay_year_month = format(@V_Pay_Date, 'yyyyMM')
          FROM   Capspay.Pr_Invoice_Sheet invs,
                 Capspay.Pr_Invoice inv
          WHERE  invs.invoice_id = inv.invoice_id
                 AND inv.invoice_group_id = @P_Invoice_Group_Id
                 AND invs.is_deleted = 0
                 AND inv.is_deleted = 0

          UPDATE Capspay.Pr_Invoice_Group
          SET    finalized_date = GETDATE()
          WHERE  invoice_group_id = @P_Invoice_Group_Id
                 AND finalized_date IS NULL

          --always update invoice_group last, so rows are returned
          UPDATE Capspay.Pr_Invoice_Group
          SET    pay_date = @V_Pay_Date,
                 updated_by = @P_User_Id,
                 updated_on = GETDATE()
          WHERE  invoice_group_id = @P_Invoice_Group_Id
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END





GO
