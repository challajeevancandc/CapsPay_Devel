SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
 
CREATE PROCEDURE CapsPay.usp_get_batch_and_timecard_validation
@P_Target_Batch_Id BIGINT ,
@P_Source_Batch_Id BIGINT,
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
 
    ;WITH targetBatch
		AS
		(SELECT 1 AS targetBatch
		FROM CapsPay.Pa_Batch pb
		WHERE pb.Batch_Id=@P_Target_Batch_Id
		AND pb.Is_Deleted=0),
		sourceBatch
		AS
		(SELECT 1 AS sourceBatch
		FROM CapsPay.Pa_Batch pb
		WHERE pb.Batch_Id=@P_Source_Batch_Id
		AND pb.Is_Deleted=0),
		sourceBatchTCCount
		AS
		(SELECT COUNT(*) AS tcCount
		FROM CapsPay.Tc_Timecard_Header tch
		WHERE tch.Batch_Id=@P_Source_Batch_Id
		AND tch.Timecard_Header_id IN
		(
			SELECT tcHeaderIds FROM #tmp_tc_header_id
		)
		AND tch.Is_Deleted=0)
		SELECT ISNULL(s.sourceBatch,0) AS sourceBatch,
		ISNULL(t.targetBatch,0) AS targetBatch,
		ISNULL(tcc.tcCount,0) AS tcCount
		FROM sourceBatch s
		FULL OUTER JOIN targetBatch t ON 1=1
		FULL OUTER JOIN sourceBatchTCCount tcc ON 1=1
 
END;