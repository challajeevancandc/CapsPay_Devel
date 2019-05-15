SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE VIEW [CapsPay].[vw_Deleted_Records_Tc_Timecard_Day]
AS
  SELECT *
  FROM   CapsPay.Tc_Timecard_Day WITH (NOLOCK)
  WHERE  is_deleted >= 1
         AND timecard_day_id NOT IN (SELECT timecard_day_id
                                     FROM   CapsPay.Tc_Fringe tcf WITH (NOLOCK)
                                     WHERE  tcf.timecard_day_id IS NOT NULL
                                     UNION ALL
                                     SELECT timecard_day_id
                                     FROM   CapsPay.Tc_Timecard_Gross WITH (NOLOCK)
                                     WHERE  timecard_day_id IS NOT NULL)

GO 
