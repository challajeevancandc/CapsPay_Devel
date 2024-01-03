SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO


CREATE PROCEDURE CapsPay.usp_get_union_occupation_details 
(
    @P_Union_Local_Id INT,
    @P_Project_Id BIGINT,
    @P_Occ_code VARCHAR(100),
    @P_Work_Dates VARCHAR(500),
    @P_Contract_Id INT,
    @P_Schedule_Id INT
)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN

    DECLARE @json VARCHAR(500);
    SET @json = @P_Work_Dates;

    DROP TABLE IF EXISTS #tmp;
    CREATE TABLE #tmp
    (
        workDate DATE NULL
    );
    INSERT INTO #tmp
    (
        workDate
    )
    SELECT workDate
    FROM
        OPENJSON(@json)
        --CROSS APPLY   
        WITH
        (
            workDate DATE '$.workDate'
        );

    SELECT DISTINCT
           ISNULL(scrate.Scale_Rate,0) AS negotiatedRate,
           ISNULL(schedocc.Guarantee_Hours,0) AS guaranteeHours,
           ISNULL(scrate.Rate_Units,'') AS rateUnit,
           t.workDate AS effectiveDate
    FROM CapsPay.Hg_Union_Contract uncont
        JOIN CapsPay.Ax_Union_Local uloc
            ON uloc.Union_Local_Id = uncont.Union_Local_Id
               AND uloc.Is_Deleted = 0
        JOIN CapsPay.Hg_Schedule sched
            ON sched.Union_Contract_Id = uncont.Union_Contract_Id
               AND sched.Is_Deleted = 0
        JOIN CapsPay.Hg_Schedule_Occupation schedocc
            ON schedocc.Schedule_Id = sched.Schedule_Id
               AND schedocc.Is_Deleted = 0
               AND schedocc.Is_Active = 1
        JOIN CapsPay.Hg_Scale_Rate scrate
            ON scrate.Schedule_Occupation_Id = schedocc.Schedule_Occupation_Id
               AND scrate.Is_Deleted = 0
        JOIN #tmp t
            ON 1 = 1
    WHERE uncont.Is_Deleted = 0
          AND uncont.Contract_Id = @P_Contract_Id
          AND uloc.Union_Local_Id = @P_Union_Local_Id
          AND sched.Schedule_Id = @P_Schedule_Id
          AND schedocc.Occ_Code = @P_Occ_code
          AND scrate.Scale_Rate_Id IN
              (
                  SELECT TOP (1)
                         iscrate.Scale_Rate_Id
                  FROM CapsPay.Hg_Scale_Rate iscrate
                  WHERE iscrate.Is_Deleted = 0
                        AND iscrate.Schedule_Occupation_Id = schedocc.Schedule_Occupation_Id
                        AND iscrate.Effective_Date <= t.workDate
                  ORDER BY iscrate.Scale_Rate_Id DESC
              );
END;
