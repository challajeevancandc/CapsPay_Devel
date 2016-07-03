SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		Patil
-- Create date: 07/02/2016
-- Description:	Return the local tax rates for OPT 
-- =============================================
CREATE PROCEDURE [CapsPay].usp_gtn_get_mtd_local_tax_limit_list
AS
BEGIN	
	SET NOCOUNT ON;
	SET TRANSACTION Isolation Level READ Uncommitted;

   SELECT    pt.tax_type optTaxType,
          pt.description AS optTaxDescription,
          ptl.Tax_Limit_Amount AS taxLimit,
		ptl.City_Tax_Rates AS cityTaxAmount,
		pt1.Tax_Type AS cityTaxType,
		pt1.Description AS cityTaxDescription
    FROM      Capspay.Pr_Tax_Limits ptl
    LEFT JOIN Capspay.Pr_Tax_Type pt ON pt.tax_type_id = ptl.tax_type_id
    LEFT JOIN Capspay.Pr_Tax_Type pt1 ON pt1.tax_type_id = ptl.city_tax_type_id; 

END
GO
