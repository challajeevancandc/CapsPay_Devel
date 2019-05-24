SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE VIEW [CapsPay].[vw_Deleted_Records_Pa_Batch_Deduction]
AS
  SELECT pbd.Batch_Deduction_Id,Is_Deleted,Updated_On AS Last_Updated_On
  FROM   CapsPay.Pa_Batch_Deduction pbd WITH (NOLOCK)
  WHERE  pbd.is_deleted >= 1
         AND NOT EXISTS(SELECT 1
                        FROM   CapsPay.Tc_Timecard_Deduction tcd WITH (NOLOCK)
                        WHERE  pbd.batch_deduction_id = tcd.batch_deduction_id)

GO 
