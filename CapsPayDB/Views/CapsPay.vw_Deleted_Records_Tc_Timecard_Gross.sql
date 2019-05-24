SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE VIEW [CapsPay].[vw_Deleted_Records_Tc_Timecard_Gross]
AS
  SELECT tcg.Timecard_Gross_Id,Is_Deleted,Updated_On AS Last_Updated_On
  FROM   CapsPay.Tc_Timecard_Gross tcg WITH (NOLOCK)
  WHERE  tcg.is_deleted >= 1
         AND NOT EXISTS(SELECT 1
                        FROM   CapsPay.Tc_Timecard_Gross_Alloc tcga WITH (NOLOCK)
                        WHERE  tcga.timecard_gross_id = tcg.timecard_gross_id
                               AND tcga.timecard_gross_id IS NOT NULL)

GO 
