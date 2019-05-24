SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vw_Deleted_Records_Pr_Invoice_Messages]
AS
SELECT Invoice_Messages_Id,Is_Deleted,Created_On AS Last_Updated_On
FROM CapsPay.Pr_Invoice_Messages WITH (NOLOCK)
WHERE Is_Deleted>=1;
GO
