SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[usp_get_non_symmetry_tax_location_list]
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    SELECT DISTINCT
           t1.Tax_Non_Symmetry_Location_Id AS nonSymmetryTaxLocationId,
           t1.Tax_Non_Symmetry_Id AS nonSymmetryTaxId,
           t1.Location_Id AS locationId,
           t1.Location_Level AS locationLevel,
           IIF(ISNULL(eor.Corp_Code, '') = '', prtt.Description, CONCAT(prtt.Description, ' - ', eor.Corp_Code)) AS taxTypeDescription,
           sul.Loc_Code AS locationCode,
           sul.Loc_Name AS locationName,
           sul.Loc_State AS locationState,
           t1.Is_Deleted AS deleted,
           t1.Update_Count AS updateCount,
           t1.Updated_On AS updateDatetime,
           t1.Updated_By AS updateUser,
           t2.User_Id AS userId
    FROM CapsPay.Pr_Tax_Non_Symmetry_Location t1
        LEFT JOIN CapsPay.Sys_Security_User t2
            ON t2.Security_User_Id = t1.Updated_By
               AND t2.Is_Deleted = 0
        INNER JOIN CapsPay.Pr_Tax_Non_Symmetry prtns
            ON prtns.Tax_Non_Symmetry_Id = t1.Tax_Non_Symmetry_Id
        INNER JOIN CapsPay.Pr_Tax_Type prtt
            ON prtns.Tax_Type_Id = prtt.Tax_Type_Id
               AND prtt.Is_Deleted = 0
        INNER JOIN CapsPay.Su_Location sul
            ON sul.Location_Id = t1.Location_Id
               AND sul.Is_Deleted = 0
        LEFT JOIN CapsPay.Aa_Eor eor
            ON eor.Eor_Id = prtns.Eor_Id
               AND eor.Is_Deleted = 0
    WHERE t1.Is_Deleted = 0
    ORDER BY sul.Loc_State,
             sul.Loc_Name;

END;
GO

