DROP PROCEDURE [CapsPay].[usp_gtn_get_client_total_gross_list]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
/*
EXEC CapsPay.[usp_gtn_get_client_total_gross_list] 7944
*/

CREATE PROCEDURE [CapsPay].[usp_gtn_get_client_total_gross_list] @P_Client_Id INT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          IF @P_Client_Id = 0
            RETURN
              SELECT     SUM(COALESCE(tch.total_gross, 0)
                             + COALESCE(tch.total_expenses, 0)) AS sumOfFeesableAmount
              FROM       Capspay.Pr_Invoice_Group ig
              INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ig.Client_Id = @P_Client_Id
                                            AND ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                            AND ig.Is_checks_printed = 1
                                            AND ps.Is_Deleted = 0
              INNER JOIN CapsPay.Tc_Timecard_Header tch ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                   AND tch.Is_Deleted = 0
      END TRY

      BEGIN CATCH
      THROW;
      END CATCH
  END






GO


