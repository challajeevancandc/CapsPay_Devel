SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vw_Deleted_Records_Tc_Timecard_Msgs]
AS
SELECT Message_Id,Is_Deleted,Created_On AS Last_Updated_On
FROM CapsPay.Tc_Timecard_Msgs WITH (NOLOCK)
WHERE Is_Deleted>=1;
GO