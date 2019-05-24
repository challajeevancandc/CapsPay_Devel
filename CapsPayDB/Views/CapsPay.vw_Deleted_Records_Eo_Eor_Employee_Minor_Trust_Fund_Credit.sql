SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vw_Deleted_Records_Eo_Eor_Employee_Minor_Trust_Fund_Credit]
AS
SELECT Eor_Employee_Minor_Trust_Fund_Credit_Id,Is_Deleted,Updated_On AS Last_Updated_On
FROM CapsPay.Eo_Eor_Employee_Minor_Trust_Fund_Credit WITH (NOLOCK)
WHERE Is_Deleted>=1;
GO
