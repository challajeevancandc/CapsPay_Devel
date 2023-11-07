CREATE PROCEDURE CapsPay.usp_get_source_default_param_values
(
    @P_Report_Code VARCHAR(100),
    @P_Param_Id INT,
    @P_Result_Type CHAR(1)
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    DECLARE @V_Report_id INT =
            (
                SELECT Report_Id
                FROM CapsPay.Rp_Report
                WHERE Report_Code = @P_Report_Code
                      AND Is_Deleted = 0
            );
    DECLARE @sourceSQL NVARCHAR(MAX);
    DECLARE @defaultSQL NVARCHAR(MAX);

    SELECT @sourceSQL = ISNULL(rptparam.Source_Sql, param.Source_Sql),
           @defaultSQL = ISNULL(rptparam.Default_Sql, param.Default_Sql)
    FROM CapsPay.Rp_Report rpt
        JOIN CapsPay.Rp_Report_Param rptparam
            ON rptparam.Report_Id = rpt.Report_Id
               AND rptparam.Is_Deleted = 0
        JOIN CapsPay.Rp_Param param
            ON param.Param_Id = rptparam.Param_Id
               AND param.Is_Deleted = 0
    WHERE rpt.Report_Id = @V_Report_id
          AND param.Param_Id = @P_Param_Id;

    IF (@P_Result_Type = 'S')
    BEGIN
        PRINT @sourceSQL;
        EXEC sp_executesql @sourceSQL;
    END;
    ELSE IF (@P_Result_Type = 'D')
    BEGIN
        PRINT @defaultSQL;
        EXEC sp_executesql @defaultSQL;
    END;
    ELSE
    BEGIN
        SELECT 'Invalid Request' AS paramInvalidValue;
    END;
END;