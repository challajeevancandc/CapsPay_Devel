SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE VIEW [CapsPay].[vw_Deleted_Records_Tc_Timecard_Deduction]
AS
  SELECT *
  FROM   CapsPay.Tc_Timecard_Deduction tcd WITH (NOLOCK)
  WHERE  tcd.is_deleted >= 1
         AND NOT EXISTS(SELECT 1
                        FROM   CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit mtf WITH (NOLOCK)
                        WHERE  mtf.timecard_deduction_id = tcd.timecard_deduction_id)

GO 
