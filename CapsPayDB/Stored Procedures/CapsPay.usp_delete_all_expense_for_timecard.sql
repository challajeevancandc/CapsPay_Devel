CREATE PROCEDURE CapsPay.usp_delete_all_expense_for_timecard
    @P_Update_User INT,
    @P_Timecard_Header_Id BIGINT,
    @P_Exp_Code VARCHAR(MAX)
AS
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    DROP TABLE IF EXISTS #tmp_expcode;
    CREATE TABLE #tmp_expcode
    (
        expcode VARCHAR(100)
    );
    DECLARE @sql NVARCHAR(MAX);
    SET @sql = N'INSERT INTO #tmp_expcode Select ''' + REPLACE(@P_Exp_Code, ', ', ''' Union All Select ''') + N'''';
    EXEC sp_executesql @sql;
    UPDATE t1
    SET t1.Is_Deleted = 1,
        t1.Updated_On = GETDATE(),
        t1.Updated_By = @P_Update_User
    FROM CapsPay.Tc_Expense t1
        INNER JOIN CapsPay.As_Expense_Definition t2
            ON t1.Expense_Definition_Id = t2.Expense_Definition_Id
    WHERE t1.Timecard_Header_Id = @P_Timecard_Header_Id
          AND t2.Expense_Code IN
              (
                  SELECT expcode FROM #tmp_expcode
              )
          AND t1.Is_Deleted = 0;



END;