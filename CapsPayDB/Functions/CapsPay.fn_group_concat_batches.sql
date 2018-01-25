SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [CapsPay].[fn_group_concat_batches] (@P_Invoice_Group_Id INT)
Returns VARCHAR(Max)
AS
  BEGIN
      DECLARE @Return_Val VARCHAR(Max);

      SELECT     @Return_Val = CAST((SELECT     CONVERT(VARCHAR(Max), ba.batch_id) + ', '
                                     FROM       Capspay.Pa_Batch ba
                                     INNER JOIN Capspay.Pr_Invoice pri ON ba.invoice_id = pri.invoice_id
                                                                          AND pri.is_deleted = 0
                                                                          AND ba.is_deleted = 0
                                     INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON pri.invoice_group_id = inv_grp.invoice_group_id
                                                                                    AND inv_grp.is_deleted = 0
                                     WHERE      ig.invoice_group_id = pri.invoice_group_id
                                     FOR Xml Path(''))AS VARCHAR(Max))
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND ig.is_deleted = 0
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                           AND batch.is_deleted = 0
      WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
      GROUP      BY
        ig.invoice_group_id

      RETURN LEFT(@Return_Val, LEN(@Return_Val) - 1);
  END






GO
