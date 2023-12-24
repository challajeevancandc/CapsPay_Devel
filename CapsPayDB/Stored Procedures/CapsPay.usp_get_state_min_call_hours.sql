SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE CapsPay.usp_get_state_min_call_hours
(
    @P_Union_Local_Id INT,
    @P_Location_Id INT,
    @P_Work_State VARCHAR(2),
    @P_Work_Date DATE
)
AS
BEGIN
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    SET NOCOUNT ON;

    DROP TABLE IF EXISTS #mincallhours;
    CREATE TABLE #mincallhours
    (
        Min_Call DECIMAL(9, 2)
            DEFAULT ((0.00)),
        Union_Local_Id INT NOT NULL,
        Location_Id INT NULL,
        State_Code VARCHAR(2) NOT NULL,
        Effective_Date DATETIME NOT NULL
    );

    INSERT INTO #mincallhours
    SELECT mincall.Min_Call,
           mincall.Union_Local_Id,
           mincall.Location_Id,
           mincall.State_Code,
           mincall.Effective_Date
    FROM CapsPay.Hg_State_Min_Call mincall
    WHERE mincall.Union_Local_Id = @P_Union_Local_Id
          AND mincall.Is_Deleted = 0
          AND mincall.Is_Active = 1
          AND mincall.State_Code = @P_Work_State
          AND mincall.Location_Id = @P_Location_Id
          AND mincall.Effective_Date <= @P_Work_Date
    ORDER BY mincall.Effective_Date DESC OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY;

    INSERT INTO #mincallhours
    SELECT mincall.Min_Call,
           mincall.Union_Local_Id,
           mincall.Location_Id,
           mincall.State_Code,
           mincall.Effective_Date
    FROM CapsPay.Hg_State_Min_Call mincall
    WHERE mincall.Union_Local_Id = @P_Union_Local_Id
          AND mincall.Is_Deleted = 0
          AND mincall.Is_Active = 1
          AND mincall.State_Code = @P_Work_State
          AND mincall.Location_Id IS NULL
          AND mincall.Effective_Date <= @P_Work_Date
          AND NOT EXISTS
    (
        SELECT 1
        FROM #mincallhours ctemin
        WHERE mincall.Union_Local_Id = ctemin.Union_Local_Id
              AND mincall.State_Code = ctemin.State_Code
    )
    ORDER BY mincall.Effective_Date DESC OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY;

    SELECT Min_Call AS stateMinCallHours
    FROM #mincallhours;
END;