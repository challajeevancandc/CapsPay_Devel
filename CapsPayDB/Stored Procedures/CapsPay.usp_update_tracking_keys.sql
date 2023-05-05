SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE CapsPay.usp_update_tracking_keys
(@P_Timecard_Header_Id BIGINT)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @timecard_current_tk_json VARCHAR(MAX) =
            (
                SELECT Current_Tk_Json
                FROM CapsPay.Tc_Timecard_Modified_Tk WITH (NOLOCK)
                WHERE Timecard_Header_Id = @P_Timecard_Header_Id
                      AND Change_Type = 'Timecard'
                      AND Is_Deleted = 0
            );

    DECLARE @expense_current_tk_json VARCHAR(MAX) =
            (
                SELECT Current_Tk_Json
                FROM CapsPay.Tc_Timecard_Modified_Tk WITH (NOLOCK)
                WHERE Timecard_Header_Id = @P_Timecard_Header_Id
                      AND Change_Type = 'Expense'
                      AND Is_Deleted = 0
            );

    DECLARE @userId INT =
            (
                SELECT Created_By
                FROM CapsPay.Tc_Timecard_Modified_Tk WITH (NOLOCK)
                WHERE Timecard_Header_Id = @P_Timecard_Header_Id
                      AND Change_Type = 'Timecard'
                      AND Is_Deleted = 0
            );

    DECLARE @expenseuserId INT =
            (
                SELECT Created_By
                FROM CapsPay.Tc_Timecard_Modified_Tk WITH (NOLOCK)
                WHERE Timecard_Header_Id = @P_Timecard_Header_Id
                      AND Change_Type = 'Expense'
                      AND Is_Deleted = 0
            );


    DROP TABLE IF EXISTS #timecard_header_tracking_keys;
    CREATE TABLE #timecard_header_tracking_keys
    (
        Timecard_Header_Id BIGINT,
        tch_tk1_Value VARCHAR(20),
        tch_tk2_Value VARCHAR(20),
        tch_tk3_Value VARCHAR(20),
        tch_tk4_Value VARCHAR(20),
        tch_tk5_Value VARCHAR(20),
        tch_tk6_Value VARCHAR(20),
        tch_tk7_Value VARCHAR(20),
        tch_tk8_Value VARCHAR(20),
        tch_tk9_Value VARCHAR(20),
        tch_tk10_Value VARCHAR(20),
        Created_by INT
    );

    DROP TABLE IF EXISTS #timecard_day_tracking_keys;
    CREATE TABLE #timecard_day_tracking_keys
    (
        Timecard_Day_Id BIGINT,
        tcd_tk1_Value VARCHAR(20),
        tcd_tk2_Value VARCHAR(20),
        tcd_tk3_Value VARCHAR(20),
        tcd_tk4_Value VARCHAR(20),
        tcd_tk5_Value VARCHAR(20),
        tcd_tk6_Value VARCHAR(20),
        tcd_tk7_Value VARCHAR(20),
        tcd_tk8_Value VARCHAR(20),
        tcd_tk9_Value VARCHAR(20),
        tcd_tk10_Value VARCHAR(20),
        Created_by INT
    );
    DROP TABLE IF EXISTS #timecard_expense_tracking_keys;
    CREATE TABLE #timecard_expense_tracking_keys
    (
        Timecard_Expense_Id BIGINT,
        tce_tk1_Value VARCHAR(20),
        tce_tk2_Value VARCHAR(20),
        tce_tk3_Value VARCHAR(20),
        tce_tk4_Value VARCHAR(20),
        tce_tk5_Value VARCHAR(20),
        tce_tk6_Value VARCHAR(20),
        tce_tk7_Value VARCHAR(20),
        tce_tk8_Value VARCHAR(20),
        tce_tk9_Value VARCHAR(20),
        tce_tk10_Value VARCHAR(20),
        Created_by INT
    );

    INSERT INTO #timecard_header_tracking_keys
    (
        Timecard_Header_Id,
        tch_tk1_Value,
        tch_tk2_Value,
        tch_tk3_Value,
        tch_tk4_Value,
        tch_tk5_Value,
        tch_tk6_Value,
        tch_tk7_Value,
        tch_tk8_Value,
        tch_tk9_Value,
        tch_tk10_Value,
        Created_by
    )
    SELECT DISTINCT
           Timecard_Header_Id,
           tch_tk1_Value,
           tch_tk2_Value,
           tch_tk3_Value,
           tch_tk4_Value,
           tch_tk5_Value,
           tch_tk6_Value,
           tch_tk7_Value,
           tch_tk8_Value,
           tch_tk9_Value,
           tch_tk10_Value,
           @userId
    FROM
        OPENJSON(@timecard_current_tk_json)
        WITH
        (
            Timecard_Header_Id VARCHAR(200) '$.timecardHeaderId',
            tch_tk1_Value VARCHAR(20) '$.tk1Value',
            tch_tk2_Value VARCHAR(20) '$.tk2Value',
            tch_tk3_Value VARCHAR(20) '$.tk3Value',
            tch_tk4_Value VARCHAR(20) '$.tk4Value',
            tch_tk5_Value VARCHAR(20) '$.tk5Value',
            tch_tk6_Value VARCHAR(20) '$.tk6Value',
            tch_tk7_Value VARCHAR(20) '$.tk7Value,',
            tch_tk8_Value VARCHAR(20) '$.tk8Value',
            tch_tk9_Value VARCHAR(20) '$.tk9Value',
            tch_tk10_Value VARCHAR(20) '$.tk10Value'
        );
    INSERT INTO #timecard_day_tracking_keys
    (
        Timecard_Day_Id,
        tcd_tk1_Value,
        tcd_tk2_Value,
        tcd_tk3_Value,
        tcd_tk4_Value,
        tcd_tk5_Value,
        tcd_tk6_Value,
        tcd_tk7_Value,
        tcd_tk8_Value,
        tcd_tk9_Value,
        tcd_tk10_Value,
        Created_by
    )
    SELECT DISTINCT
           Timecard_Day_Id,
           tcd_tk1_Value,
           tcd_tk2_Value,
           tcd_tk3_Value,
           tcd_tk4_Value,
           tcd_tk5_Value,
           tcd_tk6_Value,
           tcd_tk7_Value,
           tcd_tk8_Value,
           tcd_tk9_Value,
           tcd_tk10_Value,
           @userId
    FROM
        OPENJSON(@timecard_current_tk_json)
        WITH
        (
            timecardDayTrackingKeysList NVARCHAR(MAX) '$.timecardDayTrackingKeysList' AS JSON
        )
        CROSS APPLY
        OPENJSON(timecardDayTrackingKeysList)
        WITH
        (
            Timecard_Day_Id BIGINT '$.timecardDayId',
            tcd_tk1_Value BIGINT '$.tk1Value',
            tcd_tk2_Value BIGINT '$.tk2Value',
            tcd_tk3_Value BIGINT '$.tk3Value',
            tcd_tk4_Value BIGINT '$.tk4Value',
            tcd_tk5_Value BIGINT '$.tk5Value',
            tcd_tk6_Value BIGINT '$.tk6Value',
            tcd_tk7_Value BIGINT '$.tk7Value',
            tcd_tk8_Value BIGINT '$.tk8Value',
            tcd_tk9_Value BIGINT '$.tk9Value',
            tcd_tk10_Value BIGINT '$.tk10Value'
        );

    INSERT INTO #timecard_expense_tracking_keys
    (
        Timecard_Expense_Id,
        tce_tk1_Value,
        tce_tk2_Value,
        tce_tk3_Value,
        tce_tk4_Value,
        tce_tk5_Value,
        tce_tk6_Value,
        tce_tk7_Value,
        tce_tk8_Value,
        tce_tk9_Value,
        tce_tk10_Value,
        Created_by
    )
    SELECT DISTINCT
           Timecard_Expense_Id,
           tce_tk1_Value,
           tce_tk2_Value,
           tce_tk3_Value,
           tce_tk4_Value,
           tce_tk5_Value,
           tce_tk6_Value,
           tce_tk7_Value,
           tce_tk8_Value,
           tce_tk9_Value,
           tce_tk10_Value,
           @expenseuserId
    FROM
        OPENJSON(@expense_current_tk_json)
        WITH
        (
            timecardExpenseTrackingKeysList NVARCHAR(MAX) '$.timecardExpenseTrackingKeysList' AS JSON
        )
        CROSS APPLY
        OPENJSON(timecardExpenseTrackingKeysList)
        WITH
        (
            Timecard_Header_Id VARCHAR(200) '$.timecardHeaderId',
            Timecard_Expense_Id BIGINT '$.timecardExpenseId',
            tce_tk1_Value BIGINT '$.tk1Value',
            tce_tk2_Value BIGINT '$.tk2Value',
            tce_tk3_Value BIGINT '$.tk3Value',
            tce_tk4_Value BIGINT '$.tk4Value',
            tce_tk5_Value BIGINT '$.tk5Value',
            tce_tk6_Value BIGINT '$.tk6Value',
            tce_tk7_Value BIGINT '$.tk7Value',
            tce_tk8_Value BIGINT '$.tk8Value',
            tce_tk9_Value BIGINT '$.tk9Value',
            tce_tk10_Value BIGINT '$.tk10Value'
        );

    SELECT *
    FROM #timecard_header_tracking_keys;
    SELECT *
    FROM #timecard_day_tracking_keys;
    SELECT *
    FROM #timecard_expense_tracking_keys;

    --Updating Header Table  

    MERGE CapsPay.Tc_Timecard_Header_Tk AS tchtk
    USING #timecard_header_tracking_keys AS tk
    ON tk.Timecard_Header_Id = tchtk.Timecard_Header_Id
    WHEN MATCHED THEN
        UPDATE SET tchtk.tk1_Value = tk.tch_tk1_Value,
                   tchtk.tk2_Value = tk.tch_tk2_Value,
                   tchtk.tk3_Value = tk.tch_tk3_Value,
                   tchtk.tk4_Value = tk.tch_tk4_Value,
                   tchtk.tk5_Value = tk.tch_tk5_Value,
                   tchtk.tk6_Value = tk.tch_tk6_Value,
                   tchtk.tk7_Value = tk.tch_tk7_Value,
                   tchtk.tk8_Value = tk.tch_tk8_Value,
                   tchtk.tk9_Value = tk.tch_tk9_Value,
                   tchtk.tk10_Value = tk.tch_tk10_Value,
                   tchtk.Updated_By = tk.Created_by,
                   tchtk.Updated_On = GETDATE()
    WHEN NOT MATCHED BY TARGET THEN
        INSERT
        (
            Timecard_Header_Id,
            Tk1_Val,
            Tk2_Val,
            Tk3_Val,
            Tk4_Val,
            Tk5_Val,
            Tk6_Val,
            Tk7_Val,
            Tk8_Val,
            Tk9_Val,
            Tk10_Val,
            Updated_By,
            Updated_On
        )
        VALUES
        (tk.Timecard_Header_Id, tk.tch_tk1_Value, tk.tch_tk2_Value, tk.tch_tk3_Value, tk.tch_tk4_Value,
         tk.tch_tk5_Value, tk.tch_tk6_Value, tk.tch_tk7_Value, tk.tch_tk8_Value, tk.tch_tk9_Value, tk.tch_tk10_Value,
         tk.Created_by, GETDATE());


    --Updating Day Table  

    UPDATE tcd
    SET tcd.tk1_Value = tk.tcd_tk1_Value,
        tcd.tk2_Value = tk.tcd_tk2_Value,
        tcd.tk3_Value = tk.tcd_tk3_Value,
        tcd.tk4_Value = tk.tcd_tk4_Value,
        tcd.tk5_Value = tk.tcd_tk5_Value,
        tcd.tk6_Value = tk.tcd_tk6_Value,
        tcd.tk7_Value = tk.tcd_tk7_Value,
        tcd.tk8_Value = tk.tcd_tk8_Value,
        tcd.tk9_Value = tk.tcd_tk9_Value,
        tcd.tk10_Value = tk.tcd_tk10_Value,
        tcd.Updated_By = tk.Created_by,
        tcd.Updated_On = GETDATE()
    FROM CapsPay.Tc_Timecard_Day tcd
        INNER JOIN #timecard_day_tracking_keys tk
            ON tk.Timecard_Day_Id = tcd.Timecard_Day_Id
               AND tcd.Is_Deleted = 0;

    --Updating Expense Table  

    UPDATE tce
    SET tce.tk1_Value = tk.tce_tk1_Value,
        tce.tk2_Value = tk.tce_tk2_Value,
        tce.tk3_Value = tk.tce_tk3_Value,
        tce.tk4_Value = tk.tce_tk4_Value,
        tce.tk5_Value = tk.tce_tk5_Value,
        tce.tk6_Value = tk.tce_tk6_Value,
        tce.tk7_Value = tk.tce_tk7_Value,
        tce.tk8_Value = tk.tce_tk8_Value,
        tce.tk9_Value = tk.tce_tk9_Value,
        tce.tk10_Value = tk.tce_tk10_Value,
        tce.Updated_By = tk.Created_by,
        tce.Updated_On = GETDATE()
    FROM CapsPay.Tc_Expense tce
        INNER JOIN #timecard_expense_tracking_keys tk
            ON tk.Timecard_Expense_Id = tce.Timecard_Expense_Id
               AND tce.Is_Deleted = 0;

    --Updating Gross Table  

    UPDATE tcg
    SET tcg.tk1_Value = tk.tch_tk1_Value,
        tcg.tk2_Value = tk.tch_tk2_Value,
        tcg.tk3_Value = tk.tch_tk3_Value,
        tcg.tk4_Value = tk.tch_tk4_Value,
        tcg.tk5_Value = tk.tch_tk5_Value,
        tcg.tk6_Value = tk.tch_tk6_Value,
        tcg.tk7_Value = tk.tch_tk7_Value,
        tcg.tk8_Value = tk.tch_tk8_Value,
        tcg.tk9_Value = tk.tch_tk9_Value,
        tcg.tk10_Value = tk.tch_tk10_Value,
        tcg.Updated_By = tk.Created_by,
        tcg.Updated_On = GETDATE()
    FROM CapsPay.Tc_Timecard_Gross tcg
        INNER JOIN #timecard_header_tracking_keys tk
            ON tk.Timecard_Header_Id = tcg.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        INNER JOIN #timecard_day_tracking_keys tdtk
            ON tdtk.Timecard_Day_Id = tcg.Timecard_Day_Id
               AND tcg.Is_Deleted = 0;


END;

