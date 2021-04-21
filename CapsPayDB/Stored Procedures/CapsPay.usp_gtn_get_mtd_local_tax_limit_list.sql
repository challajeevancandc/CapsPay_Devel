SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

-- =============================================
-- Author:		Patil
-- Create date: 07/02/2016
-- Description:	Return the local tax rates for OPT 
-- =============================================
CREATE PROCEDURE [CapsPay].[usp_gtn_get_mtd_local_tax_limit_list]
With Recompile
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        ;WITH taxLimits
        AS (   SELECT
                   pt1.Tax_Limit_Amount AS taxLimit,
                   pt1.City_Tax_Rates   AS cityTaxAmount,
                   pt1.Tax_Type_Id,
                   pt1.City_Tax_Type_Id
               FROM
                   CapsPay.Pr_Tax_Limits pt1 WITH (NOLOCK)),
              taxType
        AS (   SELECT
                       tl.Tax_Type_Id,
                       pt.Tax_Type    optTaxType,
                       pt.Description AS optTaxDescription
               FROM
                       taxLimits           tl
                   JOIN
                       CapsPay.Pr_Tax_Type pt WITH (NOLOCK)
                           ON pt.Tax_Type_Id = tl.Tax_Type_Id
                              AND pt.Is_Deleted = 0),
              cityTaxType
        AS (   SELECT
                       tl.Tax_Type_Id,
                       pt.Tax_Type    AS cityTaxType,
                       pt.Description AS cityTaxDescription
               FROM
                       taxLimits           tl
                   JOIN
                       CapsPay.Pr_Tax_Type pt WITH (NOLOCK)
                           ON pt.Tax_Type_Id = tl.City_Tax_Type_Id
                              AND pt.Is_Deleted = 0)
        SELECT
                pt.optTaxType,
                pt.optTaxDescription,
                tl.taxLimit,
                tl.cityTaxAmount,
                pt1.cityTaxType,
                pt1.cityTaxDescription
        FROM
                taxLimits   tl
            LEFT JOIN
                taxType     pt
                    ON pt.Tax_Type_Id = tl.Tax_Type_Id
            LEFT JOIN
                cityTaxType pt1
                    ON pt1.Tax_Type_Id = tl.Tax_Type_Id;
    END;

GO
