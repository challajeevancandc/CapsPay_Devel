SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vw_Deleted_Records_Tc_Timecard_Deduction_Alloc]
AS
SELECT *
FROM CapsPay.Tc_Timecard_Deduction_Alloc WITH (NOLOCK)
WHERE Is_Deleted>=1;
GO
