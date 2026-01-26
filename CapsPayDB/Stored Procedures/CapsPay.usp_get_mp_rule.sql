SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE Capspay.usp_get_mp_rule
    @P_Contract_Id              INT,
    @P_Union_Contract_Id        INT            = NULL,
    @P_Schedule_Id              INT            = NULL,
    @P_Schedule_Occupation_Id   INT            = NULL,
    @P_Project_Category_Id      INT            = NULL,
    @P_Project_Special_Rule_Id  INT            = NULL,
    @P_Budget_Id                INT            = NULL,
    @P_Work_Zone                NVARCHAR(50)   = NULL,
    @P_Prod                     NVARCHAR(10)   = NULL,
    @P_Work_State               NVARCHAR(50)   = NULL,
    @P_Is_111_MP_Approved       BIT,
    @P_Effective_Date           DATE
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    -- Optional best practice if you later add transactions: ensures statement aborts on error
    -- SET XACT_ABORT ON;

    DECLARE @ProcName SYSNAME = N'Capspay.usp_get_mp_rule';
/*
    -- 2) Load parameters into table variable for JSON PATH, WITHOUT_ARRAY_WRAPPER
    DECLARE @ParamMsg TABLE
    (
        Contract_Id               INT,
        Union_Contract_Id         INT,
        Schedule_Id               INT,
        Schedule_Occupation_Id    INT,
        Project_Category_Id       INT,
        Project_Special_Rule_Id   INT,
        Budget_Id                 INT,
        Work_Zone                 NVARCHAR(50),
        Prod                      NVARCHAR(10),
        Work_State                NVARCHAR(50),
        Is_111_MP_Approved        BIT,
        Effective_Date            DATE
    );

    INSERT INTO @ParamMsg
    (
        Contract_Id,
        Union_Contract_Id,
        Schedule_Id,
        Schedule_Occupation_Id,
        Project_Category_Id,
        Project_Special_Rule_Id,
        Budget_Id,
        Work_Zone,
        Prod,
        Work_State,
        Is_111_MP_Approved,
        Effective_Date
    )
    VALUES
    (
        @P_Contract_Id,
        @P_Union_Contract_Id,
        @P_Schedule_Id,
        @P_Schedule_Occupation_Id,
        @P_Project_Category_Id,
        @P_Project_Special_Rule_Id,
        @P_Budget_Id,
        @P_Work_Zone,
        @P_Prod,
        @P_Work_State,
        @P_Is_111_MP_Approved,
        @P_Effective_Date
    );

    DECLARE @ParamJson NVARCHAR(MAX) =
        (SELECT * FROM @ParamMsg FOR JSON PATH, WITHOUT_ARRAY_WRAPPER);

    -- 3) Insert parameter JSON into API log
    INSERT INTO CapsPay.API_Log (Method_Name, Step, Msg, Created_On, Created_By)
    VALUES (@ProcName, 'InputParameters', @ParamJson, GETDATE(), NULL);
*/
    BEGIN TRY

        SELECT TOP (1)
            mp.mp_name                               AS ruleName,
            mp.meal_penalty_id                       AS mpRuleId,
            mpd.meal_penalty_detail_id               AS mpRuleDetailId,
            mpd.effective_date,
            mpd.meal_len_min                         AS mealLengthMinimum,
            mpd.meal_len_max                         AS mealLengthMaximum,
            mpd.only_1_meal_within_code              AS only1MealWithinCode,
            mpd.only_1_meal_within_amt               AS only1MealWithinAmount,
            mpd.max_meals_with_penalty               AS maximumMealsWithPenalty,
            mpd.last_meal_min_hrs_code               AS lastMealMinimumHoursCode,
            mpd.last_meal_min_hrs_amt                AS lastMealMinimumHoursAmount,
            mpd.last_meal_total_work_min             AS lastMealTotalWorkMinimum,
            mpd.grace_period                         AS gracePeriod,
            mpd.is_grace_period_2_diff               AS isGracePeriod2Diff,
            mpd.grace_period_2                       AS gracePeriod2,
            mpd.wrap_grace_period                    AS wrapGracePeriod,
            mpd.interval_mins                        AS intervalMinutes,
            mpd.interval_mins_2                      AS intervalMinutes2,
            mpd.is_meal_2_same_as_meal_1             AS isMeal2SameAsMeal1,
            mpd.is_allow_french_hours                AS allowFrenchHours,
            mpd.is_last_meal_walking_allowed         AS lastMealWalkingAllowed,
            mpd.last_meal_walking_grace_period       AS lastMealWalkingGracePeriod,
            mpd.pay_last_meal_time_code              AS payLastMealTimeCode,
            mpd.is_meals_nd                          AS mealsNd,
            mpd.is_meal_nd_in_gold_time              AS mealNdInGoldTime,
            mpd.is_subtract_meal_in_gold_time        AS isSubtractMealInGoldTime,
            mpd.mp_buyout_amt                        AS mpBuyoutAmount,
            mpd.penalty_time_min                     AS penaltyTimeMinimum,
            mpd.penalty_time_max                     AS penaltyTimeMaximum,
            mpd.penalty_increment_mins               AS penaltyIncrementMinutes,
            mpd.penalty_meal_1_rate                  AS penaltyMeal1Rate,
            mpd.penalty_meal_1_code                  AS penaltyMeal1Code,
            mpd.ndb_cutoff_interval                  AS ndbCutoffInterval,
            mpd.is_portal_to_portal                  AS isPortalToPortal,
            mpd.is_incl_travel_am                    AS isIncludeTravelAM,
            mpd.is_incl_travel_pm                    AS isIncludeTravelPM,
            mpd.is_incl_mkup_am                      AS isIncludeMakeupAM,
            mpd.is_incl_mkup_pm                      AS isIncludeMakeupPM
        FROM       Capspay.Hg_Meal_Penalty_Assignment AS mpa WITH (NOLOCK)
        INNER JOIN Capspay.Hg_Meal_Penalty            AS mp  WITH (NOLOCK)
               ON mp.meal_penalty_id = mpa.meal_penalty_id
              AND mpa.is_deleted = 0
        INNER JOIN Capspay.Hg_Meal_Penalty_Detail     AS mpd WITH (NOLOCK)
               ON mpd.meal_penalty_id = mp.meal_penalty_id
              AND mp.is_deleted = 0
              AND mpd.is_deleted = 0
        LEFT JOIN  Capspay.Cl_budget_type             AS bt  WITH (NOLOCK)
               ON bt.budget_type_id = mpa.budget_type_id
        LEFT JOIN  Capspay.Cl_project_category        AS cpc WITH (NOLOCK)
               ON cpc.project_category_id = mpa.project_category_id
        LEFT JOIN  Capspay.Cl_project_special_rule    AS cpsr WITH (NOLOCK)
               ON cpsr.project_special_rule_id = mpa.project_special_rule_id
        WHERE mpa.contract_id = @P_Contract_Id
          AND (mpa.union_contract_id       = @P_Union_Contract_Id       OR mpa.union_contract_id IS NULL)
          AND (mpa.schedule_id             = @P_Schedule_Id             OR mpa.schedule_id IS NULL)
          AND (mpa.schedule_occupation_id  = @P_Schedule_Occupation_Id  OR mpa.schedule_occupation_id IS NULL)
          AND (mpa.project_category_id     = @P_Project_Category_Id     OR mpa.project_category_id IS NULL)
          AND (mpa.project_special_rule_id = @P_Project_Special_Rule_Id OR mpa.project_special_rule_id IS NULL)
          AND (mpa.budget_type_id          = @P_Budget_Id               OR mpa.budget_type_id IS NULL)
          AND ((mpa.work_zone              = @P_Work_Zone)              OR mpa.work_zone = '' OR mpa.work_zone IS NULL)
          AND ((mpa.is_prod                = @P_Prod)                   OR mpa.is_prod = '' OR mpa.is_prod IS NULL)
          AND ((mpa.work_state             = @P_Work_State)             OR mpa.work_state = '' OR mpa.work_state IS NULL)
          AND (ISNULL(mpa.Is_111_MP_Approved,0)      = @P_Is_111_MP_Approved)
          AND mpd.effective_date = (
                SELECT MAX(hmpd2.effective_date)
                FROM Capspay.Hg_Meal_Penalty_Detail AS hmpd2
                WHERE mp.meal_penalty_id = hmpd2.meal_penalty_id
                  AND hmpd2.is_deleted = 0
                  AND hmpd2.effective_date <= @P_Effective_Date
          )
        ORDER BY
              COALESCE(mpa.schedule_occupation_id, -1) DESC,
              COALESCE(mpa.schedule_id, -1)           DESC,
              COALESCE(mpa.union_contract_id, -1)     DESC,
              COALESCE(bt.budget_type, '')            DESC,
              COALESCE(cpsr.project_special_rule, '') DESC,
              mpa.work_state                           DESC,
              COALESCE(cpc.project_category, '')      DESC,
              mpa.work_zone                            DESC,
              mpa.is_prod                              DESC,
              mpa.Is_111_MP_Approved                   DESC
        OPTION (RECOMPILE); -- mitigate parameter sniffing

    END TRY
    BEGIN CATCH
        DECLARE
            @ErrNumber   INT           = ERROR_NUMBER(),
            @ErrSeverity INT           = ERROR_SEVERITY(),
            @ErrState    INT           = ERROR_STATE(),
            @ErrLine     INT           = ERROR_LINE(),
            @ErrMessage  NVARCHAR(MAX) = ERROR_MESSAGE(),
            @ErrProc     NVARCHAR(128) = ISNULL(ERROR_PROCEDURE(), N'');

        INSERT INTO CapsPay.API_Log (Method_Name, Step, Msg, Created_On, Created_By)
        VALUES
        (
            @ProcName,
            'Exception',
            FORMATMESSAGE(
                N'Error %d, Severity %d, State %d, Procedure %s, Line %d: %s',
                @ErrNumber, @ErrSeverity, @ErrState, @ErrProc, @ErrLine, @ErrMessage
            ),
            GETDATE(),
            NULL
        );

        THROW; -- re-throw preserves original error context
    END CATCH
END
GO
