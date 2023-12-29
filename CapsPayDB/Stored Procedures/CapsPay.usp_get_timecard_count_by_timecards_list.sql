SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_get_timecard_count_by_timecards_list
    @P_Batch_Id BIGINT,
    @P_Timecard_Header_Id VARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    DECLARE @sql NVARCHAR(MAX);


    DROP TABLE IF EXISTS #tmp_tc_header_id;
    CREATE TABLE #tmp_tc_header_id
    (
        Timecard_Header_Id BIGINT
    );
    SET @sql = N'INSERT INTO #tmp_tc_header_id Select ' + REPLACE(@P_Timecard_Header_Id, ',', ' UNION ALL Select ');
    EXEC sp_executesql @sql;

    SELECT COUNT(*) AS tcCount
    FROM CapsPay.Tc_Timecard_Header tch
        JOIN #tmp_tc_header_id tmp_tch
            ON tmp_tch.Timecard_Header_Id = tch.Timecard_Header_Id
    WHERE tch.Batch_Id = @P_Batch_Id
          AND tch.Is_Deleted = 0;

    DROP TABLE IF EXISTS #tmp_tc_header_id;


END;