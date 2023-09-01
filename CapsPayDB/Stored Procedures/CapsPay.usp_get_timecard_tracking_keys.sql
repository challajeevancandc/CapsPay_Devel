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

    DROP TABLE IF EXISTS #temp_tch;
    CREATE TABLE #temp_tch
    (
        timecardHeaderId BIGINT,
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
        recordType VARCHAR(20)
    );
    INSERT INTO #temp_tch
    (
        timecardHeaderId,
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
        recordType
    )
    SELECT tch_tk.Timecard_Header_Id,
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
           'header' AS recordType
    FROM CapsPay.Tc_Timecard_Header tch
        JOIN CapsPay.Tc_Timecard_Header_Tk tch_tk
            ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tch_tk.Is_Deleted = 0
    WHERE tch.Is_Deleted = 0
          AND tch.Timecard_Header_Id = @P_Timecard_Header_Id
          AND @P_Change_Type = 'Timecard'
    UNION ALL
    SELECT tch_tk.Timecard_Header_Id,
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
           'day' AS recordType
    FROM CapsPay.Tc_Timecard_Header tch
        JOIN CapsPay.Tc_Timecard_Day tch_tk
            ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tch_tk.Is_Deleted = 0
    WHERE tch.Is_Deleted = 0
          AND tch.Timecard_Header_Id = @P_Timecard_Header_Id
          AND @P_Change_Type = 'Timecard'
    UNION ALL
    SELECT tch_tk.Timecard_Header_Id,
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
           'expense' AS recordType
    FROM CapsPay.Tc_Timecard_Header tch
        JOIN CapsPay.Tc_Expense tch_tk
            ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tch_tk.Is_Deleted = 0
    WHERE tch.Is_Deleted = 0
          AND tch.Timecard_Header_Id = @P_Timecard_Header_Id
          AND @P_Change_Type = 'Expense'
    UNION ALL
    SELECT tch_tk.Timecard_Header_Id,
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
           'deduction' AS recordType
    FROM CapsPay.Tc_Timecard_Header tch
        JOIN CapsPay.Tc_Timecard_Gross tch_tk
            ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tch_tk.Is_Deleted = 0
    WHERE tch.Is_Deleted = 0
          AND tch.Timecard_Header_Id = @P_Timecard_Header_Id
          AND @P_Change_Type = 'Deduction'
    UNION ALL
    SELECT tch_tk.Timecard_Header_Id,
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
           'HourTc' AS recordType
    FROM CapsPay.Tc_Timecard_Header tch
        JOIN CapsPay.Tc_Timecard_Gross tch_tk
            ON tch_tk.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tch_tk.Is_Deleted = 0
    WHERE tch.Is_Deleted = 0
          AND tch.Timecard_Header_Id = @P_Timecard_Header_Id
          AND @P_Change_Type = 'HourTc';


    SELECT timecardHeaderId,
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
           recordType
    FROM #temp_tch;

    DROP TABLE IF EXISTS #temp_tch;

END;

