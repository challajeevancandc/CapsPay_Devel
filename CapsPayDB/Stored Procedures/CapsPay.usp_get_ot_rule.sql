SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE CapsPay.usp_get_ot_rule
    @P_Contract_Id                       INT,
    @P_Hourly_Payrate_Flag               BIT               = NULL, 
    @P_Union_Contract_Id                 INT               = NULL,
    @P_Schedule_Id                       INT               = NULL,
    @P_Schedule_Occupation_Id            INT               = NULL,
    @P_Project_Category_Id               INT               = NULL,
    @P_Project_Special_Rule_Id           INT               = NULL,
    @P_Budget_Id                         INT               = NULL,
    @P_Work_Zone                         NVARCHAR(50)      = NULL,
    @P_Prod                              NVARCHAR(10)      = NULL,
    @P_Day_Type                          NVARCHAR(50)      = NULL,
    @P_Day_Of_Week                       NVARCHAR(50)      = NULL,
    @P_Work_Status_Desc                  NVARCHAR(100)     = NULL,
    @P_Holiday_Name                      NVARCHAR(100)     = NULL,
    @P_Number_Of_Days_Worked             INT               = NULL,
    @P_Day_Number                        NVARCHAR(10)      = NULL,
    @P_Effective_Date                    DATE,
    @P_Detail_Day_Type                   NVARCHAR(50),
    @P_Work_State                        NVARCHAR(50)      = NULL,
    @P_Is_111_Line_Producer_Ot_Approved  BIT               = NULL
    WITH RECOMPILE
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @ProcName SYSNAME = N'Capspay.usp_get_ot_rule';

    BEGIN TRY
     /*
        /* ------------------------------------------------------------------
           Log INPUT parameters as JSON
           ------------------------------------------------------------------ */
        DECLARE @ParamMsg NVARCHAR(MAX) =
        (
            SELECT
                @P_Contract_Id                      AS ContractId,
                @P_Hourly_Payrate_Flag              AS HourlyPayrateFlag,
                @P_Union_Contract_Id                AS UnionContractId,
                @P_Schedule_Id                      AS ScheduleId,
                @P_Schedule_Occupation_Id           AS ScheduleOccupationId,
                @P_Project_Category_Id              AS ProjectCategoryId,
                @P_Project_Special_Rule_Id          AS ProjectSpecialRuleId,
                @P_Budget_Id                        AS BudgetId,
                @P_Work_Zone                        AS WorkZone,
                @P_Prod                             AS Prod,
                @P_Day_Type                         AS DayType,
                @P_Day_Of_Week                      AS DayOfWeek,
                @P_Work_Status_Desc                 AS WorkStatusDesc,
                @P_Holiday_Name                     AS HolidayName,
                @P_Number_Of_Days_Worked            AS NumberOfDaysWorked,
                @P_Day_Number                       AS DayNumber,
                @P_Effective_Date                   AS EffectiveDate,
                @P_Detail_Day_Type                  AS DetailDayType,
                @P_Work_State                       AS WorkState,
                @P_Is_111_Line_Producer_Ot_Approved AS Is111LineProducerOTApproved
            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
        );
        
        INSERT INTO CapsPay.API_Log (Method_Name, Step, Msg, Created_On, Created_By)
        VALUES (N'CapsPay.usp_get_ot_rule', N'INPUT', @ParamMsg, GETDATE(), NULL);
        */
        /* ------------------------------------------------------------------
           Parameter validation (fail fast)
           ------------------------------------------------------------------ */
        IF @P_Contract_Id IS NULL OR @P_Contract_Id <= 0
            THROW 50001, 'Invalid @P_Contract_Id. Must be a positive INT.', 1;

        IF @P_Effective_Date IS NULL
            THROW 50002, 'Invalid @P_Effective_Date. Must be provided.', 1;

        /* ------------------------------------------------------------------
           Main selection (TOP 1) + OPTION (RECOMPILE)
           ------------------------------------------------------------------ */
        ;WITH otRule
        AS (
        SELECT TOP (1)
            oth.ot_rule_id                          AS otRuleId,
            oth.ot_rule_header_id                   AS otRuleHeaderId,
            oth.rule_long_day_id                    AS otRuleLongDayId,
            otd.ot_rule_detail_id                   AS otRuleDetailId,
            ot.rule_name                            AS ruleName,
            oth.rule_calc_method                    AS ruleCalcMethod,
            oth.wk_tot_1x                           AS weekOtAfter,
            oth.wk_tot_calc_method                  AS weekTotalCalcMethod,
            oth.is_ot_calc_elapsed                  AS isOtOnElapsed,
            oth.is_gold_calc_elapsed                AS isGoldOnElapsed,
            oth.wk_tot_days_to_count                AS workTotalDaysToCount,
            oth.is_wk_tot_include_travel            AS isIncludeTravelInWorkTotal,
            oth.daily_unpaid_travel                 AS dailyUnPaidTravel,
            otd.gold_time_after                     AS goldTimeAfterHours,
            otd.is_gold_time_round_1st_hour         AS isGoldTimeRound1stHour,
            otd.is_apply_ot_ceiling                 AS isApplyOtCeiling,
            otd.travel_min_mult                     AS travelMinMultiplier,
            otd.travel_max_mult                     AS travelMaxMultiplier,
            otd.is_travel_in_min_call               AS isTravelInMinCall,
            otd.short_week_proration_percent        AS shortWeekProrationPercent,
            otd.ot_premium                          AS premiumDay,
            otd.is_travel_outside_mc_counts_to_gold AS isTravelCountsToGold,
            otd.is_multi_gold_time_rule             AS isMultiGoldTimeRule,
            otd.day_code                            AS dayCode,
            oth.Is_Drive_Time_In_Ot_Calculation     AS isDriveTimeOtCalc,
            ota.Is_111_Line_Producer_OT_Approved    AS is111LineProducerOTApproved,
            otd.day_code
        FROM       Capspay.Hg_ot_rule_assignment AS ota WITH (NOLOCK)
        INNER JOIN Capspay.Hg_ot_rule            AS ot  WITH (NOLOCK)
            ON ot.ot_rule_id = ota.ot_rule_id
        CROSS APPLY (
            SELECT TOP (1)
                   h.Ot_Rule_Id,
                   h.Ot_Rule_Header_Id,
                   h.Rule_Long_Day_Id,
                   h.Rule_Calc_Method,
                   h.Wk_Tot_1X,
                   h.Wk_Tot_Calc_Method,
                   h.Is_Ot_Calc_Elapsed,
                   h.Is_Gold_Calc_Elapsed,
                   h.Wk_Tot_Days_To_Count,
                   h.Is_Wk_Tot_Include_Travel,
                   h.Daily_Unpaid_Travel,
                   h.Is_Drive_Time_In_Ot_Calculation
            FROM CapsPay.Hg_Ot_Rule_Header AS h WITH (NOLOCK)
            WHERE h.Is_Deleted = 0
                  AND h.Ot_Rule_Id = ot.Ot_Rule_Id
                  AND h.Effective_Date <= @P_Effective_Date
            ORDER BY h.Effective_Date DESC
        ) AS oth
        INNER JOIN Capspay.Hg_ot_rule_detail    AS otd WITH (NOLOCK)
            ON otd.ot_rule_header_id = oth.ot_rule_header_id
        LEFT  JOIN Capspay.Cl_budget_type       AS bt  WITH (NOLOCK)
            ON bt.budget_type_id = ota.budget_type_id
        LEFT  JOIN Capspay.Cl_project_category  AS cpc WITH (NOLOCK)
            ON cpc.project_category_id = ota.project_category_id
        LEFT  JOIN Capspay.Cl_project_special_rule AS cpsr WITH (NOLOCK)
            ON cpsr.project_special_rule_id = ota.project_special_rule_id
        WHERE
              ota.is_deleted = 0
          AND ot.is_deleted  = 0
          AND ot.is_Active   = 1
          AND ota.contract_id = @P_Contract_Id

          AND (
                @P_Hourly_Payrate_Flag IS NULL
             OR ISNULL(ota.hourly_pay_rate, '') = ''
             OR ota.hourly_pay_rate = CASE WHEN @P_Hourly_Payrate_Flag = 1 THEN 'GEMW1.5' ELSE 'LMW1.5' END
          )

          AND (ota.union_contract_id        = @P_Union_Contract_Id        OR ota.union_contract_id        IS NULL)
          AND (ota.schedule_id              = @P_Schedule_Id              OR ota.schedule_id              IS NULL)
          AND (ota.schedule_occupation_id   = @P_Schedule_Occupation_Id   OR ota.schedule_occupation_id   IS NULL)

          AND (ota.project_category_id      = @P_Project_Category_Id      OR ota.project_category_id      IS NULL)
          AND (ota.project_special_rule_id  = @P_Project_Special_Rule_Id  OR ota.project_special_rule_id  IS NULL)
          AND (ota.budget_type_id           = @P_Budget_Id                OR ota.budget_type_id           IS NULL)

          AND ota.work_zone IN (@P_Work_Zone, N'')
          AND ota.is_prod   IN (@P_Prod, N'')

          AND (ota.day_type    = @P_Day_Type    OR ISNULL(ota.day_type,    N'') = N'')
          AND (ota.day_of_week = @P_Day_Of_Week OR ISNULL(ota.day_of_week, N'') = N'')

          AND ISNULL(ota.work_status_desc, N'') IN (@P_Work_Status_Desc, N'')

          AND (
                 ota.holiday_code = @P_Holiday_Name
              OR (ISNULL(ota.holiday_code, N'') = N'ANY' AND ISNULL(@P_Holiday_Name, N'') > N'')
              OR  ISNULL(ota.holiday_code, N'') = N''
          )

          AND (ota.number_of_days_worked <= ISNULL(@P_Number_Of_Days_Worked, ota.number_of_days_worked) OR ota.number_of_days_worked IS NULL)

          AND (
                 ISNULL(ota.day_number, N'') IN (@P_Day_Number, N'')
              OR (ota.day_number = N'5'  AND @P_Day_Number <= N'5')
              OR (ota.day_number = N'5X' AND @P_Day_Number =  N'5')
          )

          AND otd.day_code = @P_Detail_Day_Type
          AND (ota.Work_State = @P_Work_State OR ISNULL(ota.Work_State, N'') = N'')

          AND (
                @P_Is_111_Line_Producer_Ot_Approved =0
             OR @P_Is_111_Line_Producer_Ot_Approved = ISNULL(ota.Is_111_Line_Producer_OT_Approved,0)
          )
        ORDER BY 
            COALESCE(ota.schedule_occupation_id, -1) DESC,
            COALESCE(ota.schedule_id, -1)            DESC,
            COALESCE(ota.union_contract_id, -1)      DESC,
            bt.budget_type                           DESC,
            COALESCE(cpsr.project_special_rule, N'') DESC,
            COALESCE(ota.work_state, N'')            DESC,
            COALESCE(cpc.project_category, N'')      DESC,
            ota.work_zone                            DESC,
            ota.is_prod                              DESC,    
            COALESCE(ota.holiday_code, N'')          DESC,
            COALESCE(ota.number_of_days_worked, 0)   DESC,
            COALESCE(ota.day_type, N'')              DESC,
            COALESCE(ota.work_status_desc, N'0')     DESC,
            COALESCE(ota.day_number, N'0')           DESC,
            COALESCE(ota.day_of_week, N'0')          DESC,
            ota.Is_111_Line_Producer_OT_Approved     DESC),
        otRuleNon111Line
        AS (
        SELECT TOP (1)
            oth.ot_rule_id                          AS otRuleId,
            oth.ot_rule_header_id                   AS otRuleHeaderId,
            oth.rule_long_day_id                    AS otRuleLongDayId,
            otd.ot_rule_detail_id                   AS otRuleDetailId,
            ot.rule_name                            AS ruleName,
            oth.rule_calc_method                    AS ruleCalcMethod,
            oth.wk_tot_1x                           AS weekOtAfter,
            oth.wk_tot_calc_method                  AS weekTotalCalcMethod,
            oth.is_ot_calc_elapsed                  AS isOtOnElapsed,
            oth.is_gold_calc_elapsed                AS isGoldOnElapsed,
            oth.wk_tot_days_to_count                AS workTotalDaysToCount,
            oth.is_wk_tot_include_travel            AS isIncludeTravelInWorkTotal,
            oth.daily_unpaid_travel                 AS dailyUnPaidTravel,
            otd.gold_time_after                     AS goldTimeAfterHours,
            otd.is_gold_time_round_1st_hour         AS isGoldTimeRound1stHour,
            otd.is_apply_ot_ceiling                 AS isApplyOtCeiling,
            otd.travel_min_mult                     AS travelMinMultiplier,
            otd.travel_max_mult                     AS travelMaxMultiplier,
            otd.is_travel_in_min_call               AS isTravelInMinCall,
            otd.short_week_proration_percent        AS shortWeekProrationPercent,
            otd.ot_premium                          AS premiumDay,
            otd.is_travel_outside_mc_counts_to_gold AS isTravelCountsToGold,
            otd.is_multi_gold_time_rule             AS isMultiGoldTimeRule,
            otd.day_code                            AS dayCode,
            oth.Is_Drive_Time_In_Ot_Calculation     AS isDriveTimeOtCalc,
            ota.Is_111_Line_Producer_OT_Approved    AS is111LineProducerOTApproved,
            otd.day_code
        FROM       Capspay.Hg_ot_rule_assignment AS ota WITH (NOLOCK)
        INNER JOIN Capspay.Hg_ot_rule            AS ot  WITH (NOLOCK)
            ON ot.ot_rule_id = ota.ot_rule_id
        CROSS APPLY (
            SELECT TOP (1)
                   h.Ot_Rule_Id,
                   h.Ot_Rule_Header_Id,
                   h.Rule_Long_Day_Id,
                   h.Rule_Calc_Method,
                   h.Wk_Tot_1X,
                   h.Wk_Tot_Calc_Method,
                   h.Is_Ot_Calc_Elapsed,
                   h.Is_Gold_Calc_Elapsed,
                   h.Wk_Tot_Days_To_Count,
                   h.Is_Wk_Tot_Include_Travel,
                   h.Daily_Unpaid_Travel,
                   h.Is_Drive_Time_In_Ot_Calculation
            FROM CapsPay.Hg_Ot_Rule_Header AS h WITH (NOLOCK)
            WHERE h.Is_Deleted = 0
                  AND h.Ot_Rule_Id = ot.Ot_Rule_Id
                  AND h.Effective_Date <= @P_Effective_Date
            ORDER BY h.Effective_Date DESC
        ) AS oth
        INNER JOIN Capspay.Hg_ot_rule_detail    AS otd WITH (NOLOCK)
            ON otd.ot_rule_header_id = oth.ot_rule_header_id
        LEFT  JOIN Capspay.Cl_budget_type       AS bt  WITH (NOLOCK)
            ON bt.budget_type_id = ota.budget_type_id
        LEFT  JOIN Capspay.Cl_project_category  AS cpc WITH (NOLOCK)
            ON cpc.project_category_id = ota.project_category_id
        LEFT  JOIN Capspay.Cl_project_special_rule AS cpsr WITH (NOLOCK)
            ON cpsr.project_special_rule_id = ota.project_special_rule_id
        WHERE
              ota.is_deleted = 0
          AND ot.is_deleted  = 0
          AND ot.is_Active   = 1
          AND ota.contract_id = @P_Contract_Id

          AND (
                @P_Hourly_Payrate_Flag IS NULL
             OR ISNULL(ota.hourly_pay_rate, '') = ''
             OR ota.hourly_pay_rate = CASE WHEN @P_Hourly_Payrate_Flag = 1 THEN 'GEMW1.5' ELSE 'LMW1.5' END
          )

          AND (ota.union_contract_id        = @P_Union_Contract_Id        OR ota.union_contract_id        IS NULL)
          AND (ota.schedule_id              = @P_Schedule_Id              OR ota.schedule_id              IS NULL)
          AND (ota.schedule_occupation_id   = @P_Schedule_Occupation_Id   OR ota.schedule_occupation_id   IS NULL)

          AND (ota.project_category_id      = @P_Project_Category_Id      OR ota.project_category_id      IS NULL)
          AND (ota.project_special_rule_id  = @P_Project_Special_Rule_Id  OR ota.project_special_rule_id  IS NULL)
          AND (ota.budget_type_id           = @P_Budget_Id                OR ota.budget_type_id           IS NULL)

          AND ota.work_zone IN (@P_Work_Zone, N'')
          AND ota.is_prod   IN (@P_Prod, N'')

          AND (ota.day_type    = @P_Day_Type    OR ISNULL(ota.day_type,    N'') = N'')
          AND (ota.day_of_week = @P_Day_Of_Week OR ISNULL(ota.day_of_week, N'') = N'')

          AND ISNULL(ota.work_status_desc, N'') IN (@P_Work_Status_Desc, N'')

          AND (
                 ota.holiday_code = @P_Holiday_Name
              OR (ISNULL(ota.holiday_code, N'') = N'ANY' AND ISNULL(@P_Holiday_Name, N'') > N'')
              OR  ISNULL(ota.holiday_code, N'') = N''
          )

          AND (ota.number_of_days_worked <= ISNULL(@P_Number_Of_Days_Worked, ota.number_of_days_worked) OR ota.number_of_days_worked IS NULL)

          AND (
                 ISNULL(ota.day_number, N'') IN (@P_Day_Number, N'')
              OR (ota.day_number = N'5'  AND @P_Day_Number <= N'5')
              OR (ota.day_number = N'5X' AND @P_Day_Number =  N'5')
          )

          AND otd.day_code = @P_Detail_Day_Type
          AND (ota.Work_State = @P_Work_State OR ISNULL(ota.Work_State, N'') = N'')

          AND (
                @P_Is_111_Line_Producer_Ot_Approved =1
             OR 0 = ISNULL(ota.Is_111_Line_Producer_OT_Approved,0)
          )
          AND NOT EXISTS(SELECT 1 FROM otRule)
        ORDER BY 
            COALESCE(ota.schedule_occupation_id, -1) DESC,
            COALESCE(ota.schedule_id, -1)            DESC,
            COALESCE(ota.union_contract_id, -1)      DESC,
            bt.budget_type                           DESC,
            COALESCE(cpsr.project_special_rule, N'') DESC,
            COALESCE(ota.work_state, N'')            DESC,
            COALESCE(cpc.project_category, N'')      DESC,
            ota.work_zone                            DESC,
            ota.is_prod                              DESC,    
            COALESCE(ota.holiday_code, N'')          DESC,
            COALESCE(ota.number_of_days_worked, 0)   DESC,
            COALESCE(ota.day_type, N'')              DESC,
            COALESCE(ota.work_status_desc, N'0')     DESC,
            COALESCE(ota.day_number, N'0')           DESC,
            COALESCE(ota.day_of_week, N'0')          DESC,
            ota.Is_111_Line_Producer_OT_Approved     DESC)

            SELECT otRule.otRuleId,
                   otRule.otRuleHeaderId,
                   otRule.otRuleLongDayId,
                   otRule.otRuleDetailId,
                   otRule.ruleName,
                   otRule.ruleCalcMethod,
                   otRule.weekOtAfter,
                   otRule.weekTotalCalcMethod,
                   otRule.isOtOnElapsed,
                   otRule.isGoldOnElapsed,
                   otRule.workTotalDaysToCount,
                   otRule.isIncludeTravelInWorkTotal,
                   otRule.dailyUnPaidTravel,
                   otRule.goldTimeAfterHours,
                   otRule.isGoldTimeRound1stHour,
                   otRule.isApplyOtCeiling,
                   otRule.travelMinMultiplier,
                   otRule.travelMaxMultiplier,
                   otRule.isTravelInMinCall,
                   otRule.shortWeekProrationPercent,
                   otRule.premiumDay,
                   otRule.isTravelCountsToGold,
                   otRule.isMultiGoldTimeRule,
                   otRule.dayCode,
                   otRule.isDriveTimeOtCalc,
                   otRule.is111LineProducerOTApproved,
                   otRule.Day_Code
            FROM otRule
            UNION ALL
            SELECT otRuleNon111Line.otRuleId,
                   otRuleNon111Line.otRuleHeaderId,
                   otRuleNon111Line.otRuleLongDayId,
                   otRuleNon111Line.otRuleDetailId,
                   otRuleNon111Line.ruleName,
                   otRuleNon111Line.ruleCalcMethod,
                   otRuleNon111Line.weekOtAfter,
                   otRuleNon111Line.weekTotalCalcMethod,
                   otRuleNon111Line.isOtOnElapsed,
                   otRuleNon111Line.isGoldOnElapsed,
                   otRuleNon111Line.workTotalDaysToCount,
                   otRuleNon111Line.isIncludeTravelInWorkTotal,
                   otRuleNon111Line.dailyUnPaidTravel,
                   otRuleNon111Line.goldTimeAfterHours,
                   otRuleNon111Line.isGoldTimeRound1stHour,
                   otRuleNon111Line.isApplyOtCeiling,
                   otRuleNon111Line.travelMinMultiplier,
                   otRuleNon111Line.travelMaxMultiplier,
                   otRuleNon111Line.isTravelInMinCall,
                   otRuleNon111Line.shortWeekProrationPercent,
                   otRuleNon111Line.premiumDay,
                   otRuleNon111Line.isTravelCountsToGold,
                   otRuleNon111Line.isMultiGoldTimeRule,
                   otRuleNon111Line.dayCode,
                   otRuleNon111Line.isDriveTimeOtCalc,
                   otRuleNon111Line.is111LineProducerOTApproved,
                   otRuleNon111Line.Day_Code
            FROM otRuleNon111Line

        

    END TRY
    BEGIN CATCH
        /* ------------------------------------------------------------------
           Error handling: log details and rethrow
           ------------------------------------------------------------------ */
        DECLARE @ErrMsg NVARCHAR(MAX) =
            CONCAT(
                'ErrorNumber=', ERROR_NUMBER(),
                '; Severity=', ERROR_SEVERITY(),
                '; State=', ERROR_STATE(),
                '; Line=', ERROR_LINE(),
                '; Procedure=', COALESCE(ERROR_PROCEDURE(), N''),
                '; Message=', ERROR_MESSAGE()
            );

        INSERT INTO CapsPay.API_Log (Method_Name, Step, Msg, Created_On, Created_By)
        VALUES (@ProcName, N'ERROR', @ErrMsg, GETDATE(), NULL);

        THROW;  -- preserve original error context
    END CATCH
END;
GO
