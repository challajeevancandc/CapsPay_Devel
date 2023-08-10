SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO


CREATE PROCEDURE CapsPay.usp_get_union_occupation_details
(
    @P_Union_Local_Id INT,
    @P_Project_Id BIGINT,
    @P_Schedule_Occupation_Id INT,
    @P_Effective_Date DATE
)
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN

    SELECT DISTINCT
           hgsca.Scale_Rate AS negotiatedRate,
           hg.Guarantee_Hours AS guaranteeHours,
           em.Rate_Units AS rateUnit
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
    WHERE projem.Project_Id = @P_Project_Id
          AND ax.Union_Local_Id = @P_Union_Local_Id
          AND hg.Schedule_Occupation_Id = @P_Schedule_Occupation_Id
          AND hgsca.Effective_Date = @P_Effective_Date;

END;








