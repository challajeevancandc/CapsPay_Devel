SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vw_Deleted_Records_Ps_Eor_Tax]
AS
SELECT Ps_Eor_Tax_Id,Is_Deleted,Updated_On AS Last_Updated_On
FROM CapsPay.Ps_Eor_Tax WITH (NOLOCK)
WHERE Is_Deleted>=1;
GO
