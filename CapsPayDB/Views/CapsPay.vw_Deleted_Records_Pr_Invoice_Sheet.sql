SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vw_Deleted_Records_Pr_Invoice_Sheet]
AS
SELECT *
FROM CapsPay.Pr_Invoice_Sheet WITH (NOLOCK)
WHERE Is_Deleted>=1;
GO
