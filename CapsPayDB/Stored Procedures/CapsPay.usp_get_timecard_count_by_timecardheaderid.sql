SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
 
CREATE PROCEDURE CapsPay.usp_get_timecard_count_by_timecardheaderid
@P_Batch_Id BIGINT,
@P_Timecard_Header_Id  VARCHAR(max)
 
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
 
	DROP TABLE IF EXISTS #tmp_tc_header_id;
    CREATE TABLE #tmp_tc_header_id
    (
        tcHeaderIds bigint
    );
    DECLARE @sql NVARCHAR(MAX);
    SET @Sql='INSERT INTO #tmp_tc_header_id Select '+ REPLACE(@P_Timecard_Header_Id , ',', ' UNION ALL Select ')
    EXEC sp_executesql @sql;
 
    
		SELECT COUNT(*) AS tcCount
		FROM CapsPay.Tc_Timecard_Header tch
		WHERE tch.Batch_Id=@P_Batch_Id
		AND tch.Timecard_Header_id IN
		(
			SELECT tcHeaderIds FROM #tmp_tc_header_id
		)
		AND tch.Is_Deleted=0
 
END;