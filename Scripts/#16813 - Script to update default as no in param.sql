IF NOT EXISTS
(
    SELECT *
    FROM CapsPay.Rp_Report_Param
    WHERE Default_Sql = 'SELECT ''false'' AS paramDefaultValue'
          AND Report_Id = 773
          AND Param_Id = 67
          AND Is_Deleted = 0
)
BEGIN

    UPDATE CapsPay.Rp_Report_Param
    SET Default_Sql = 'SELECT ''false'' AS paramDefaultValue'
    WHERE Report_Id = 773
          AND Param_Id = 67;

END;
ELSE
BEGIN
    SELECT 'Already Updated';
END;


IF NOT EXISTS
(
    SELECT *
    FROM CapsPay.Rp_Param
    WHERE Default_Sql = 'SELECT ''false'' AS paramDefaultValue'
          AND Param_Id = 67
          AND Is_Deleted = 0
)
BEGIN

    UPDATE CapsPay.Rp_Param
    SET Default_Sql = 'SELECT ''false'' AS paramDefaultValue'
    WHERE Param_Id = 67;

END;
ELSE
BEGIN
    SELECT 'Already Updated';
END;


