SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vw_Deleted_Records_Su_Text]
AS
SELECT Text_Id,Is_Deleted,Updated_On AS Last_Updated_On
FROM CapsPay.Su_Text WITH (NOLOCK)
WHERE Is_Deleted>=1;
GO
