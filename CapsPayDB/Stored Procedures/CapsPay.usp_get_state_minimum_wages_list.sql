SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_get_state_minimum_wages_list] @P_Is_show_all BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN TRY
        DROP TABLE IF EXISTS #tmp_keys;
        SELECT t1.State_Min_Wage_Id AS stateMinimumWageId,
               t1.State_Code AS stateCode,
               COALESCE(t1.Location_Id, '') AS locationId,
               COALESCE(t2.Loc_Code, '') AS locationCode,
               t1.Min_Wage AS minimumWage,
               t1.Effective_Date AS effectiveDate,
               ISNULL(t1.Daily_Min_Wage_Exempt,0) AS dailyMinWageExempt,
               ISNULL(t1.Weekly_Min_Wage_Exempt,0) AS weeklyMinWageExempt,
               t1.Is_Deleted AS deleted,
               t1.Update_Count AS updateCount,
               t3.User_Id AS userId,
               t1.Updated_On AS updateDatetime
        INTO #tmp_keys
        FROM CapsPay.Hg_State_Min_Wage t1
            LEFT OUTER JOIN CapsPay.Su_Location t2
                ON t1.Location_Id = t2.Location_Id
            LEFT JOIN CapsPay.Sys_Security_User t3
                ON t3.Security_User_Id = t1.Updated_By
        WHERE t1.Is_Deleted = 0
        ORDER BY t1.State_Code,
                 t1.Location_Id,
                 t1.Min_Wage,
                 t1.Effective_Date;


        IF (@P_Is_show_all = 1)
        BEGIN
            DROP TABLE IF EXISTS #tmp_effe_date;
            SELECT MAX(Effective_Date) AS EffectiveDate,
                   sw.State_Code
            INTO #tmp_effe_date
            FROM CapsPay.Hg_State_Min_Wage sw
            GROUP BY sw.State_Code;

            SELECT stateMinimumWageId,
                   stateCode,
                   locationId,
                   locationCode,
                   minimumWage,
                   effectiveDate,
                   dailyMinWageExempt,
                   weeklyMinWageExempt,
                   deleted,
                   updateCount,
                   userId,
                   updateDatetime
            FROM #tmp_keys;
        END;

        IF (@P_Is_show_all = 0)
        BEGIN

            SELECT t1.stateMinimumWageId,
                   t1.stateCode,
                   t1.locationId,
                   t1.locationCode,
                   t1.minimumWage,
                   t1.effectiveDate,
                   t1.dailyMinWageExempt,
                   t1.weeklyMinWageExempt,
                   t1.deleted,
                   t1.updateCount,
                   t1.userId,
                   t1.updateDatetime
            FROM #tmp_keys t1
                JOIN #tmp_effe_date ed
                    ON t1.stateCode = ed.State_Code
                       AND t1.effectiveDate = ed.EffectiveDate
            ORDER BY t1.stateCode;
        END;

    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;

GO