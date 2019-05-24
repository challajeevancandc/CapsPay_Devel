SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vw_Deleted_Records_Ps_Deduction]
AS
SELECT Ps_Deduction_Id,Is_Deleted,Updated_On AS Last_Updated_On
FROM CapsPay.Ps_Deduction WITH (NOLOCK)
WHERE Is_Deleted>=1;
GO
