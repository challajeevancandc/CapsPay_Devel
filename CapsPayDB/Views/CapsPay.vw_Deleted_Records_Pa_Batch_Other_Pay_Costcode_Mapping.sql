SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vw_Deleted_Records_Pa_Batch_Other_Pay_Costcode_Mapping]
AS
SELECT Batch_Other_Pay_Costcode_Mapping_Id,Is_Deleted,Updated_On AS Last_Updated_On
FROM CapsPay.Pa_Batch_Other_Pay_Costcode_Mapping WITH (NOLOCK)
WHERE Is_Deleted>=1;
GO
