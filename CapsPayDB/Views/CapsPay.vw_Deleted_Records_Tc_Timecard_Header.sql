SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE VIEW [CapsPay].[vw_Deleted_Records_Tc_Timecard_Header]
AS
  WITH tch
       AS (SELECT DISTINCT
                  *
           FROM   (/*SELECT DISTINCT tcd.timecard_header_id
                   FROM   CapsPay.Tc_Timecard_Day tcd WITH (NOLOCK)
				   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id AND tch.Is_Deleted=1
                   WHERE  tcd.timecard_header_id IS NOT NULL
                   UNION ALL*/
                   SELECT timecard_header_id
                   FROM   CapsPay.Tc_Expense WITH (NOLOCK)
                   WHERE  timecard_header_id IS NOT NULL
                   UNION ALL
                   SELECT timecard_header_id
                   FROM   CapsPay.Tc_Other_Pay WITH (NOLOCK)
                   WHERE  timecard_header_id IS NOT NULL
                   UNION ALL
                   SELECT timecard_header_id
                   FROM   CapsPay.Tc_Fringe WITH (NOLOCK)
                   WHERE  timecard_header_id IS NOT NULL
                   UNION ALL
                   SELECT timecard_header_id
                   FROM   CapsPay.Tc_Timecard_Deduction WITH (NOLOCK)
                   WHERE  timecard_header_id IS NOT NULL
                   UNION ALL
                   SELECT timecard_header_id
                   FROM   CapsPay.Tc_Timecard_Billing_Workers_Comp WITH (NOLOCK)
                   WHERE  timecard_header_id IS NOT NULL
                   UNION ALL
                   SELECT timecard_header_id
                   FROM   CapsPay.Ps_Eor_Tax WITH (NOLOCK)
                   WHERE  timecard_header_id IS NOT NULL
                   UNION ALL
                   SELECT timecard_header_void_id
                   FROM   CapsPay.Ps_Eor_Tax WITH (NOLOCK)
                   WHERE  timecard_header_void_id IS NOT NULL
                   UNION ALL
                   SELECT timecard_header_id
                   FROM   CapsPay.Tc_Timecard_Gross WITH (NOLOCK)
                   WHERE  timecard_header_id IS NOT NULL
                   UNION ALL
                   SELECT timecard_header_id
                   FROM   CapsPay.Vi_Interface_Timecard WITH (NOLOCK)
                   WHERE  timecard_header_id IS NOT NULL
                   UNION ALL
                   SELECT timecard_header_void_id
                   FROM   CapsPay.Ps_Payment WITH (NOLOCK)
                   WHERE  timecard_header_void_id IS NOT NULL
                   UNION ALL
                   SELECT timecard_header_id
                   FROM   CapsPay.Tc_Timecard_Header_Adjustment WITH (NOLOCK)
                   WHERE  timecard_header_id IS NOT NULL
                   UNION ALL
                   SELECT timecard_header_id
                   FROM   CapsPay.Tc_Timecard_Header_Tk WITH (NOLOCK)
                   WHERE  timecard_header_id IS NOT NULL
                   UNION ALL
                   SELECT timecard_header_adjusted_from_id
                   FROM   CapsPay.Tc_Timecard_Header WITH (NOLOCK)
                   WHERE  timecard_header_adjusted_from_id IS NOT NULL
                   /*UNION ALL
                   SELECT timecard_header_overriden_from_id
                   FROM   CapsPay.Tc_Timecard_Header WITH (NOLOCK)
                   WHERE  timecard_header_overriden_from_id IS NOT NULL
                   UNION ALL
                   SELECT timecard_header_id
                   FROM   CapsPay.Tc_Timecard_Msgs WITH (NOLOCK)
                   WHERE  timecard_header_id IS NOT NULL
                   UNION ALL
                   SELECT timecard_header_id
                   FROM   CapsPay.Tc_Timecard_Billing_Deduction WITH (NOLOCK)
                   WHERE  timecard_header_id IS NOT NULL*/)AS a)
  SELECT tch.timecard_header_id,
         is_deleted,
         tch.updated_on AS Last_Updated_On
  FROM   CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
  WHERE  tch.is_deleted >= 1
         AND tch.timecard_header_id NOT IN (SELECT *
                                            FROM   tch)
GO 
