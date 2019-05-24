SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vw_Deleted_Records_Tc_Other_Pay]
AS
SELECT Timecard_Other_Pay_Id,Is_Deleted,Updated_On AS Last_Updated_On
FROM CapsPay.Tc_Other_Pay WITH (NOLOCK)
WHERE Is_Deleted>=1;
GO
