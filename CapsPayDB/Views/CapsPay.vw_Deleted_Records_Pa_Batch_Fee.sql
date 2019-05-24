SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vw_Deleted_Records_Pa_Batch_Fee]
AS
SELECT Batch_Fee_Id,Is_Deleted,Updated_On AS Last_Updated_On
FROM CapsPay.Pa_Batch_Fee WITH (NOLOCK)
WHERE Is_Deleted>=1;
GO
