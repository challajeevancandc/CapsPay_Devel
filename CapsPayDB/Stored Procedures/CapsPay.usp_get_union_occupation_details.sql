SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO


CREATE PROCEDURE CapsPay.usp_get_union_occupation_details
(
    @P_Union_Local_Id INT,
    @P_Project_Id BIGINT,
    @P_Schedule_Occupation_Id INT,
    @P_Work_Dates VARCHAR(500)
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
           ISNULL(hgsca.Scale_Rate,0) AS negotiatedRate,
           ISNULL(hg.Guarantee_Hours,0) AS guaranteeHours,
           ISNULL(em.Rate_Units,'') AS rateUnit,
           t.workDate AS effectiveDate
    FROM CapsPay.Em_Occupation em
        JOIN CapsPay.Hg_Schedule_Occupation hg
            ON hg.Schedule_Occupation_Id = em.Schedule_Occupation_Id
               AND hg.Is_Deleted = 0
        JOIN CapsPay.Hg_Schedule schg
            ON schg.Schedule_Id = hg.Schedule_Id
               AND schg.Is_Deleted = 0
        JOIN CapsPay.Em_Project_Employee projem
            ON projem.Project_Employee_Id = em.Project_Employee_Id
               AND projem.Schedule_Id = schg.Schedule_Id
        JOIN CapsPay.Hg_Scale_Rate hgsca
            ON hgsca.Schedule_Occupation_Id = hg.Schedule_Occupation_Id
               AND hgsca.Is_Deleted = 0
        JOIN CapsPay.Hg_Union_Contract hgc
            ON hgc.Union_Contract_Id = schg.Union_Contract_Id
               AND hgc.Is_Deleted = 0
        JOIN CapsPay.Ax_Union_Local ax
            ON ax.Union_Local_Id = hgc.Union_Local_Id
               AND ax.Is_Deleted = 0
        JOIN #tmp t
            ON 1 = 1
    WHERE projem.Project_Id = @P_Project_Id
          AND ax.Union_Local_Id = @P_Union_Local_Id
          AND hg.Schedule_Occupation_Id = @P_Schedule_Occupation_Id
          AND (hgsca.Scale_Rate_Id =
              (
                  SELECT TOP (1)
                         iscale_rate.Scale_Rate_Id
                  FROM CapsPay.Hg_Scale_Rate iscale_rate
                      LEFT OUTER JOIN CapsPay.Hg_Contract_Type cont_type
                          ON cont_type.Contract_Type_Id = iscale_rate.Contract_Type_Id
                             AND cont_type.Is_Deleted = 0
                  WHERE iscale_rate.Schedule_Occupation_Id = hgsca.Schedule_Occupation_Id
                        AND iscale_rate.Is_Deleted = 0
                        AND t.workDate >= iscale_rate.Effective_Date
                  ORDER BY COALESCE(cont_type.Contract_Type, '') DESC,
                           iscale_rate.Effective_Date DESC
              )
              );


END;








