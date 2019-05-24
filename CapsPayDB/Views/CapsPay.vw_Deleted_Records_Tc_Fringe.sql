SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE VIEW [CapsPay].[vw_Deleted_Records_Tc_Fringe]
AS
  SELECT tcf.Tc_Fringe_Id,Is_Deleted,Updated_On AS Last_Updated_On
  FROM   CapsPay.Tc_Fringe tcf WITH (NOLOCK)
  WHERE  tcf.is_deleted >= 1
         AND NOT EXISTS (SELECT 1
                         FROM   CapsPay.Tc_Timecard_Gross tcg WITH (NOLOCK)
                         WHERE  tcf.tc_fringe_id = tcg.tc_fringe_payout_id
                                AND tc_fringe_payout_id IS NOT NULL)

GO 
