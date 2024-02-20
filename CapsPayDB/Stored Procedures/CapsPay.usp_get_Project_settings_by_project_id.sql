SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_get_Project_settings_by_project_Id @P_Project_Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    SELECT DISTINCT
           cl.Time_Card_Sow AS timeCardSow,
           cl.Producers_Week_Sow AS producersWeekSow,
           cl.Start_Of_Producers_Week AS startOfProducersWeek,
           proj.Is_Allow_Walking_Meals AS isAllowWalkingMeals,
           proj.Is_Ignore_Premium_Ot AS isIgnorePremiumOT,
           proj.Is_Allow_Pay_Below_Scale AS isAllowPayBelowScale,
           CASE
                WHEN cl.ignore_premium_ot = 0 
                    OR cl.ignore_premium_ot = 2 THEN
                    1
                ELSE 
                    0
           END AS isAllowPayPremiumOt 
    FROM CapsPay.Cl_Project proj
        JOIN CapsPay.Cl_Client cl
            ON cl.Client_Id = proj.Client_Id
               AND cl.Is_Deleted = 0
    WHERE proj.Project_Id = @P_Project_Id
          AND proj.Is_Deleted = 0;
END;





