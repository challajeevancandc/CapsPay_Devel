SET ANSI_NULLS ON;
GO

SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE [CapsPay].[usp_unions_By_Params]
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
    SELECT Union_Local_Id AS unionLocalId,
           Union_Id AS unionId,
           Description AS description
    INTO #temp
    FROM CapsPay.Ax_Union_Local
    WHERE Is_Deleted = 0
          AND
          (
              @P_Filter IS NULL
              OR Union_Id LIKE '%' + TRIM(@P_Filter) + '%'
          );
    SELECT @record_count = COUNT(*)
    FROM #temp;

    SELECT unionLocalId,
           unionId,
           description,
           @record_count AS totalCount
    FROM #temp
    ORDER BY unionId OFFSET ISNULL(@P_Start_Index, 0)ROWS FETCH NEXT ISNULL(@P_Row_Count, 50)ROWS ONLY;
END;
GO
