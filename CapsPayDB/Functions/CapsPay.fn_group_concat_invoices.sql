SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [CapsPay].[fn_group_concat_invoices] (@P_Invoice_Group_Id INT)
Returns VARCHAR(Max)
AS
  BEGIN
      DECLARE @Return_Val VARCHAR(Max);

      SELECT     @Return_Val = CAST((SELECT     CONVERT(VARCHAR(Max), pri.invoice_num)
                                                + ', '
                                     FROM       Capspay.Pr_Invoice pri
                                     INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON pri.invoice_group_id = inv_grp.invoice_group_id
                                                                                    AND inv_grp.is_deleted = 0
                                                                                    AND pri.is_deleted = 0
                                     WHERE      ig.invoice_group_id = pri.invoice_group_id
                                     FOR Xml Path(''))AS VARCHAR(Max))
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND ig.is_deleted = 0
                                           AND inv.is_deleted = 0
      WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
      GROUP      BY
        ig.invoice_group_id

      RETURN LEFT(@Return_Val, LEN(@Return_Val) - 1);
  END






GO
