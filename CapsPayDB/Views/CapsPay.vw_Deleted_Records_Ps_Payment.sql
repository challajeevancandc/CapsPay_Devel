SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE VIEW [CapsPay].[vw_Deleted_Records_Ps_Payment]
AS
  SELECT pp.Ps_Payment_Id,Is_Deleted,Updated_On AS Last_Updated_On
  FROM   CapsPay.Ps_Payment pp WITH (NOLOCK)
  WHERE  pp.is_deleted >= 1
         AND pp.ps_payment_id NOT IN (SELECT ps_payment_void_from_id
                                      FROM   CapsPay.Ps_Payment WITH (NOLOCK)
                                      WHERE  ps_payment_void_from_id IS NOT NULL
                                      UNION ALL
                                      SELECT ps_payment_reissue_from_id
                                      FROM   CapsPay.Ps_Payment WITH (NOLOCK)
                                      WHERE  ps_payment_reissue_from_id IS NOT NULL
                                      UNION ALL
                                      SELECT Ps_Payment_Id
                                      FROM   CapsPay.Ps_Stop_Payment_Detail WITH (NOLOCK)
                                      WHERE  Ps_Payment_Id IS NOT NULL)

GO