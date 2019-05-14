SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vw_Deleted_Records_Tc_Timecard_Billing_Deduction]
AS
SELECT *
FROM CapsPay.Tc_Timecard_Billing_Deduction WITH (NOLOCK)
WHERE Is_Deleted>=1;
GO
