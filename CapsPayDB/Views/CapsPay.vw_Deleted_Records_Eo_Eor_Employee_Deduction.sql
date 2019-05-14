SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vw_Deleted_Records_Eo_Eor_Employee_Deduction]
AS
SELECT *
FROM CapsPay.Eo_Eor_Employee_Deduction WITH (NOLOCK)
WHERE Is_Deleted>=1;
GO
