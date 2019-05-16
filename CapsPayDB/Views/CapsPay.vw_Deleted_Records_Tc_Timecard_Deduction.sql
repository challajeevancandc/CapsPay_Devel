SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE VIEW [CapsPay].[vw_Deleted_Records_Tc_Timecard_Deduction]
AS
  SELECT *
  FROM   CapsPay.Tc_Timecard_Deduction tcd WITH (NOLOCK)
  WHERE  tcd.is_deleted >= 1
         AND tcd.timecard_deduction_id NOT IN (SELECT mtf.timecard_deduction_id
                                               FROM   CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit mtf WITH (NOLOCK)
                                               WHERE  mtf.timecard_deduction_id = tcd.timecard_deduction_id
											   UNION ALL
											   SELECT mtf.timecard_deduction_id
                                               FROM   CapsPay.Eo_Eor_Employee_Garnishment_Credit mtf WITH (NOLOCK)
                                               WHERE  mtf.timecard_deduction_id = tcd.timecard_deduction_id
											   UNION ALL
											   SELECT mtf.timecard_deduction_id
                                               FROM   CapsPay.Tc_Timecard_Deduction_Alloc mtf WITH (NOLOCK)
                                               WHERE  mtf.timecard_deduction_id = tcd.timecard_deduction_id)

GO 
