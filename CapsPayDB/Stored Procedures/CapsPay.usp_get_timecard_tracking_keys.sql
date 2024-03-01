SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE CapsPay.usp_get_timecard_tracking_keys 
(
    @P_Timecard_Header_Id BIGINT,
    @P_Change_Type VARCHAR(10)
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    IF @P_Timecard_Header_Id IS NULL
       OR @P_Change_Type IS NULL
    BEGIN

        RETURN;
    END;

    IF @P_Change_Type = 'Timecard'
    BEGIN

        DROP TABLE IF EXISTS #temp_tch;
        CREATE TABLE #temp_tch
        (
            timecardHeaderId BIGINT,
            timecardDayId BIGINT,
            tk1Value VARCHAR(20),
            tk2Value VARCHAR(20),
            tk3Value VARCHAR(20),
            tk4Value VARCHAR(20),
            tk5Value VARCHAR(20),
            tk6Value VARCHAR(20),
            tk7Value VARCHAR(20),
            tk8Value VARCHAR(20),
            tk9Value VARCHAR(20),
            tk10Value VARCHAR(20),
            updatedBy INT,
            recordType VARCHAR(20)
        );

        INSERT INTO #temp_tch
        (
            timecardHeaderId,
            timecardDayId,
            tk1Value,
            tk2Value,
            tk3Value,
            tk4Value,
            tk5Value,
            tk6Value,
            tk7Value,
            tk8Value,
            tk9Value,
            tk10Value,
            updatedBy,
            recordType
        )
        SELECT ISNULL(tch_tk.Timecard_Header_Id, tch.Timecard_Header_Id) AS timecardHeaderId,
               NULL AS timecardDayId,
               tch_tk.Tk1_Val,
               tch_tk.Tk2_Val,
               tch_tk.Tk3_Val,
               tch_tk.Tk4_Val,
               tch_tk.Tk5_Val,
               tch_tk.Tk6_Val,
               tch_tk.Tk7_Val,
               tch_tk.Tk8_Val,
               tch_tk.Tk9_Val,
               tch_tk.Tk10_Val,
               ISNULL(tch_tk.Updated_By, tch.Updated_By) UpdatedBy,
               'header' AS recordType
        FROM CapsPay.Tc_Timecard_Header tch
            LEFT JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk
                ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tch_tk.Is_Deleted = 0
            LEFT JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
        WHERE tch.Is_Deleted = 0
              AND tch.Timecard_Header_Id = @P_Timecard_Header_Id
              AND @P_Change_Type = 'Timecard';

        INSERT INTO #temp_tch
        (
            timecardHeaderId,
            timecardDayId,
            tk1Value,
            tk2Value,
            tk3Value,
            tk4Value,
            tk5Value,
            tk6Value,
            tk7Value,
            tk8Value,
            tk9Value,
            tk10Value,
            updatedBy,
            recordType
        )
        SELECT tch_tk.Timecard_Header_Id,
               tch_tk.Timecard_Day_Id AS timecardDayId,
               tch_tk.Tk1_Val,
               tch_tk.Tk2_Val,
               tch_tk.Tk3_Val,
               tch_tk.Tk4_Val,
               tch_tk.Tk5_Val,
               tch_tk.Tk6_Val,
               tch_tk.Tk7_Val,
               tch_tk.Tk8_Val,
               tch_tk.Tk9_Val,
               tch_tk.Tk10_Val,
               tch_tk.Updated_By,
               'day' AS recordType
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Tc_Timecard_Day tch_tk
                ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tch_tk.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0
              AND tch.Timecard_Header_Id = @P_Timecard_Header_Id
              AND @P_Change_Type = 'Timecard';

        DECLARE @i INT =
                (
                    SELECT COUNT(*)
                    FROM CapsPay.Tc_Timecard_Day
                    WHERE Timecard_Header_Id = @P_Timecard_Header_Id
                          AND Is_Deleted = 0
                );
        WHILE (@i < 7)
        BEGIN
            INSERT INTO #temp_tch
            (
                timecardHeaderId,
                timecardDayId,
                tk1Value,
                tk2Value,
                tk3Value,
                tk4Value,
                tk5Value,
                tk6Value,
                tk7Value,
                tk8Value,
                tk9Value,
                tk10Value,
                updatedBy,
                recordType
            )
            SELECT @P_Timecard_Header_Id AS timecardHeaderId,
                   NULL AS timecardDayId,
                   NULL AS Tk1_Val,
                   NULL AS Tk2_Val,
                   NULL AS Tk3_Val,
                   NULL AS Tk4_Val,
                   NULL AS Tk5_Val,
                   NULL AS Tk6_Val,
                   NULL AS Tk7_Val,
                   NULL AS Tk8_Val,
                   NULL AS Tk9_Val,
                   NULL AS Tk10_Val,
                   NULL AS updatedBy,
                   'day' AS recordType;
            SET @i = @i + 1;
        END;
        SELECT TOP 222
               *
        FROM #temp_tch;
    END;

    IF @P_Change_Type = 'Expense'
    BEGIN
        SELECT tch_tk.Timecard_Header_Id AS timecardHeaderId,
               tch_tk.Timecard_Expense_Id AS timecardExpenseId,
               tch_tk.Tk1_Val AS tk1Value,
               tch_tk.Tk2_Val AS tk2Value,
               tch_tk.Tk3_Val AS tk3Value,
               tch_tk.Tk4_Val AS tk4Value,
               tch_tk.Tk5_Val AS tk5Value,
               tch_tk.Tk6_Val AS tk6Value,
               tch_tk.Tk7_Val AS tk7Value,
               tch_tk.Tk8_Val AS tk8Value,
               tch_tk.Tk9_Val AS tk9Value,
               tch_tk.Tk10_Val AS tk10Value,
               tch_tk.Updated_By AS updatedBy,
               'expense' AS recordType
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Tc_Expense tch_tk
                ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tch_tk.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0
              AND tch.Timecard_Header_Id = @P_Timecard_Header_Id
              AND @P_Change_Type = 'Expense';
    END;

    IF @P_Change_Type = 'Deduction'
    BEGIN
        SELECT tch_tk.Timecard_Header_Id AS timecardHeaderId,
               tch_tk.Timecard_Deduction_Id AS timecardDeductionId,
               tch_tk.Tk1_Val AS tk1Value,
               tch_tk.Tk2_Val AS tk2Value,
               tch_tk.Tk3_Val AS tk3Value,
               tch_tk.Tk4_Val AS tk4Value,
               tch_tk.Tk5_Val AS tk5Value,
               tch_tk.Tk6_Val AS tk6Value,
               tch_tk.Tk7_Val AS tk7Value,
               tch_tk.Tk8_Val AS tk8Value,
               tch_tk.Tk9_Val AS tk9Value,
               tch_tk.Tk10_Val AS tk10Value,
               tch_tk.Updated_By AS updatedBy,
               'deduction' AS recordType
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN CapsPay.Tc_Timecard_Deduction tch_tk
                ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tch_tk.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0
              AND ISNULL(tch_tk.Tk1_Val, '') != ''
              AND tch.Timecard_Header_Id = @P_Timecard_Header_Id
              AND @P_Change_Type = 'Deduction';
    END;

    IF @P_Change_Type = 'HourTc'
    BEGIN
        SELECT tch_tk.Timecard_Header_Id,
               tch_tk.Timecard_Gross_Id,
               tch_tk.Tk1_Val AS tk1Value,
               tch_tk.Tk2_Val AS tk2Value,
               tch_tk.Tk3_Val AS tk3Value,
               tch_tk.Tk4_Val AS tk4Value,
               tch_tk.Tk5_Val AS tk5Value,
               tch_tk.Tk6_Val AS tk6Value,
               tch_tk.Tk7_Val AS tk7Value,
               tch_tk.Tk8_Val AS tk8Value,
               tch_tk.Tk9_Val AS tk9Value,
               tch_tk.Tk10_Val AS tk10Value,
               tch_tk.Updated_By AS updatedBy,
               'HourTc' AS recordType
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Tc_Timecard_Gross tch_tk
                ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tch_tk.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0
              AND tch.Timecard_Header_Id = @P_Timecard_Header_Id
              AND @P_Change_Type = 'HourTc';
    END;

    DROP TABLE IF EXISTS #temp_tch;


END;

