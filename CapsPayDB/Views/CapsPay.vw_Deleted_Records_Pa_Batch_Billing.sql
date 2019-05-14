SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vw_Deleted_Records_Pa_Batch_Billing]
AS
SELECT *
FROM CapsPay.Pa_Batch_Billing WITH (NOLOCK)
WHERE Is_Deleted>=1;
GO
