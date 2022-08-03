CREATE PROCEDURE CapsPay.usp_get_param_values
(
    @P_Report_Code VARCHAR(100),
    @P_Param_Id INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @ssql NVARCHAR(MAX);
    DECLARE @dsql NVARCHAR(MAX);

    DROP TABLE IF EXISTS #output;
    CREATE TABLE #output
    (
        sourceReportValue VARCHAR(1000),
        sourceDisplayValue VARCHAR(1000),
        sortOrder VARCHAR(1000),
        defaultValue VARCHAR(1000),
        reportId INT,
        paramId INT
    );

    DROP TABLE IF EXISTS #default;
    CREATE TABLE #default
    (
        defaultValue VARCHAR(1000),
        reportId INT,
        paramId INT
    );

    DROP TABLE IF EXISTS #tmp;

    SELECT ROW_NUMBER() OVER (ORDER BY rptpar.Report_Param_Id) AS rownum,
           rpt.Report_Name,
           par.Param_Name,
           rptpar.Report_Param_Id,
           rpt.Report_Id,
           par.Param_Id,
           ISNULL(rptpar.Source_Sql, par.Source_Sql) AS sourcesql,
           ISNULL(rptpar.Default_Sql, par.Default_Sql) AS defaultSql
    INTO #tmp
    FROM CapsPay.Rp_Report_Param rptpar
        JOIN CapsPay.Rp_Param par
            ON par.Param_Id = rptpar.Param_Id
               AND par.Is_Deleted = 0
        JOIN CapsPay.Rp_Report rpt
            ON rpt.Report_Id = rptpar.Report_Id
               AND rpt.Is_Deleted = 0
    WHERE rpt.Report_Code = @P_Report_Code
          AND rptpar.Is_Deleted = 0
          AND par.Param_Id = @P_Param_Id;

    SELECT @ssql = sourcesql,
           @dsql = defaultSql
    FROM #tmp;

    INSERT INTO #output
    (
        sourceDisplayValue,
        sourceReportValue,
      
       -
    )
    EXEC sp_executesql @ssql;

    INSERT INTO #default
    (
        defaultValue
    )
    EXEC sp_executesql @dsql;



    UPDATE #output
    SET reportId = @P_Report_Code,
        paramId = @P_Param_Id;
    UPDATE #default
    SET reportId = @P_Report_Code,
        paramId = @P_Param_Id;


    UPDATE op
    SET op.defaultValue = dp.defaultValue
    FROM #output op
        JOIN #default dp
            ON dp.reportId = op.reportId
               AND dp.paramId = op.paramId
    WHERE dp.defaultValue IS NOT NULL;

    SELECT  sourceDisplayValue,
        sourceReportValue,
           defaultValue,
           reportId,
           paramId
    FROM #output;


END;