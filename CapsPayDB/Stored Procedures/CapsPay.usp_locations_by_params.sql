SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[usp_locations_by_params] (@P_Start_Index SMALLINT, @P_Row_Count SMALLINT, @P_Filter VARCHAR(100))
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN
       SELECT 
            Location_Id AS locationId,
            Loc_Code AS locationCode,
            Loc_Name AS locationName,
            Loc_State AS state,
            Country AS country,
            Zip AS zip

        FROM CapsPay.Su_Location
        WHERE Is_Deleted=0
            AND Is_Hide_On_External = 0
            AND (@P_Filter IS NULL or Loc_Name Like '%'+@P_Filter+'%')
        ORDER BY Loc_Code OFFSET ISNULL(@P_Start_Index,0) ROWS FETCH NEXT ISNULL(@P_Row_Count,50) ROWS ONLY
    END;
GO
