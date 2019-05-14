SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vw_Deleted_Records_Pa_Batch_Deduction]
AS
SELECT *
FROM CapsPay.Pa_Batch_Deduction WITH (NOLOCK)
WHERE Is_Deleted>=1;
GO
