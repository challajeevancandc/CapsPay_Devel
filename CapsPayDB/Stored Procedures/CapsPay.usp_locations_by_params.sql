SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[usp_locations_by_params]
(
    @P_Start_Index SMALLINT,
    @P_Row_Count SMALLINT,
    @P_Filter VARCHAR(100)
)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
    SET @P_Start_Index=(ISNULL(@P_Start_Index,0)-1)*ISNULL(@P_Row_Count,50);
    DECLARE @record_count INT;
    DROP TABLE IF EXISTS #temp;
    SELECT Location_Id AS locationId,
           Loc_Code AS locationCode,
           Loc_Name AS locationName,
           Loc_State AS state,
           Country AS country,
           Zip AS zip
    INTO #temp
    FROM CapsPay.Su_Location
    WHERE Is_Deleted = 0
          AND Is_Hide_On_External = 0
          AND
          (
              @P_Filter IS NULL
              OR Loc_Name LIKE '%' + TRIM(@P_Filter) + '%'
          );
    SELECT @record_count = COUNT(*)
    FROM #temp;
    SELECT locationId,
           locationCode,
           locationName,
           state,
           country,
           zip,
           @record_count AS totalCount
    FROM #temp
    ORDER BY locationCode OFFSET ISNULL(@P_Start_Index, 0)ROWS FETCH NEXT ISNULL(@P_Row_Count, 50)ROWS ONLY;
END;
GO
