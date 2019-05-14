SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vw_Deleted_Records_Tc_Timecard_Billing_Fee]
AS
SELECT *
FROM CapsPay.Tc_Timecard_Billing_Fee WITH (NOLOCK)
WHERE Is_Deleted>=1;
GO
