DECLARE @P_Report_id INT =
        (
            SELECT Report_Id
            FROM CapsPay.Rp_Report
            WHERE Report_Code = 'TJ_CHKREG'
                  AND Is_Deleted = 0
        );

DECLARE @p_Param_Id INT =
        (
            SELECT Param_Id
            FROM CapsPay.Rp_Param
            WHERE Param_Name = 'pShowReissueDetail'
                  AND Is_Deleted = 0
        );


DECLARE @p_Param_Id_Two INT =
        (
            SELECT Param_Id
            FROM CapsPay.Rp_Param
            WHERE Param_Name = 'pShowAdjustment'
                  AND Is_Deleted = 0
        );

IF NOT EXISTS
(
    SELECT *
    FROM CapsPay.Rp_Report_Param
    WHERE Default_Sql = 'SELECT ''false'' AS paramDefaultValue'
          AND Source_Sql = 'SELECT ''Yes'' AS sourceDisplayValue, ''true'' AS sourceReportValue UNION SELECT ''No'', ''false'''
          AND Report_Id = @P_Report_id
          AND Param_Id IN ( @p_Param_Id, @p_Param_Id_Two )
          AND Is_Deleted = 0
)
BEGIN

    UPDATE CapsPay.Rp_Report_Param
    SET Default_Sql = 'SELECT ''false'' AS paramDefaultValue',
        Source_Sql = 'SELECT ''Yes'' AS sourceDisplayValue, ''true'' AS sourceReportValue UNION SELECT ''No'', ''false'''
    WHERE Report_Id = @P_Report_id
          AND Param_Id IN ( @p_Param_Id, @p_Param_Id_Two )
          AND Is_Deleted = 0;

END;
ELSE
BEGIN
    SELECT 'Already Updated';
END;




