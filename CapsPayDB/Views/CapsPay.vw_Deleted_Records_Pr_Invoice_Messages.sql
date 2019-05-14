SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vw_Deleted_Records_Pr_Invoice_Messages]
AS
SELECT *
FROM CapsPay.Pr_Invoice_Messages WITH (NOLOCK)
WHERE Is_Deleted>=1;
GO
