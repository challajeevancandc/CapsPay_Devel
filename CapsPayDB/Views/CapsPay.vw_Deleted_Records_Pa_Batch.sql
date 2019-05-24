SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO

CREATE VIEW [CapsPay].[vw_Deleted_Records_Pa_Batch]
AS
  SELECT pb.Batch_Id,Is_Deleted,Updated_On AS Last_Updated_On
  FROM   CapsPay.Pa_Batch pb WITH (NOLOCK)
  WHERE  pb.is_deleted >= 1
         AND pb.batch_id NOT IN (SELECT batch_id
                                 FROM   CapsPay.Tc_Timecard_Header WITH (NOLOCK)
                                 WHERE  batch_id IS NOT NULL
                                 UNION ALL
                                 SELECT batch_id
                                 FROM   CapsPay.Pa_Batch_Defaults WITH (NOLOCK)
                                 WHERE  batch_id IS NOT NULL
                                 UNION ALL
                                 SELECT batch_id
                                 FROM   CapsPay.Pa_Batch_Am_Tran WITH (NOLOCK)
                                 WHERE  batch_id IS NOT NULL
                                 UNION ALL
                                 SELECT batch_id
                                 FROM   CapsPay.Pa_Batch_Fee WITH (NOLOCK)
                                 WHERE  batch_id IS NOT NULL
                                 UNION ALL
                                 SELECT batch_id
                                 FROM   CapsPay.Tc_Timecard_Msgs WITH (NOLOCK)
                                 WHERE  batch_id IS NOT NULL
                                 UNION ALL
                                 SELECT batch_id
                                 FROM   CapsPay.Pa_Batch_Billing WITH (NOLOCK)
                                 WHERE  batch_id IS NOT NULL
                                 UNION ALL
                                 SELECT batch_id
                                 FROM   CapsPay.Pa_Batch_Deduction WITH (NOLOCK)
                                 WHERE  batch_id IS NOT NULL
                                 UNION ALL
                                 SELECT batch_id
                                 FROM   CapsPay.Vi_Interface_Batch WITH (NOLOCK)
                                 WHERE  batch_id IS NOT NULL
								 UNION ALL
								 SELECT Batch_Id
								 FROM CapsPay.Pa_Batch_Expense_Costcode_Mapping WITH (NOLOCK)
								 WHERE Batch_Id IS NOT NULL
								 UNION ALL
								 SELECT Batch_Id
								 FROM CapsPay.Pa_Batch_Gross_Costcode_Mapping WITH (NOLOCK)
								 WHERE Batch_Id IS NOT NULL
								 UNION ALL
								 SELECT Batch_Id
								 FROM CapsPay.Rp_Submit_Report_Audit WITH (NOLOCK)
								 WHERE Batch_Id IS NOT NULL)
GO