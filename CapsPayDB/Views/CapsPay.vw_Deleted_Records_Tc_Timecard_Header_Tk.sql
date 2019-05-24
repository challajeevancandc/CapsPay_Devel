SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vw_Deleted_Records_Tc_Timecard_Header_Tk]
AS
SELECT Timecard_Header_Tk_Id,Is_Deleted,Updated_On AS Last_Updated_On
FROM CapsPay.Tc_Timecard_Header_Tk WITH (NOLOCK)
WHERE Is_Deleted>=1;
GO
