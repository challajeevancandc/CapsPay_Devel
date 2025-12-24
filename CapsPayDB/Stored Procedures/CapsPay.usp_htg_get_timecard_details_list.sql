SET ANSI_NULLS ON;

GO

SET QUOTED_IDENTIFIER ON;

GO

CREATE PROCEDURE [CapsPay].[usp_htg_get_timecard_details_list]
    @P_Tch_Id   BIGINT,
    @P_Batch_Id BIGINT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        SET @P_Tch_Id = ISNULL(@P_Tch_Id, 0);
        SET @P_Batch_Id = ISNULL(@P_Batch_Id, 0);

        BEGIN TRY
            IF @P_Tch_Id = 0
               AND @P_Batch_Id = 0
                BEGIN
                    RETURN;
                END;

            DROP TABLE IF EXISTS #timecards;
            CREATE TABLE #timecards
                (
                    Timecard_Header_Id BIGINT,
                    Batch_Id           BIGINT
                );

            IF (ISNULL(@P_Batch_Id, 0) = 0)
                BEGIN
                    INSERT INTO #timecards
                        (
                            Timecard_Header_Id,
                            Batch_Id
                        )
                                SELECT
                                    Timecard_Header_Id,
                                    Batch_Id
                                FROM
                                    CapsPay.Tc_Timecard_Header
                                WHERE
                                    Timecard_Header_Id = @P_Tch_Id
                                    AND Is_Deleted = 0;
                END;
            ELSE IF (ISNULL(@P_Tch_Id, 0) = 0)
                BEGIN
                    INSERT INTO #timecards
                        (
                            Timecard_Header_Id,
                            Batch_Id
                        )
                                SELECT
                                    Timecard_Header_Id,
                                    Batch_Id
                                FROM
                                    CapsPay.Tc_Timecard_Header
                                WHERE
                                    Batch_Id = @P_Batch_Id
                                    AND Is_Deleted = 0;
                END;
            ELSE
                BEGIN
                    INSERT INTO #timecards
                        (
                            Timecard_Header_Id,
                            Batch_Id
                        )
                                SELECT
                                    Timecard_Header_Id,
                                    Batch_Id
                                FROM
                                    CapsPay.Tc_Timecard_Header
                                WHERE
                                    Batch_Id = @P_Batch_Id
                                    AND Timecard_Header_Id = @P_Tch_Id
                                    AND Is_Deleted = 0;
                END;
            CREATE INDEX IX_Timecards
                ON #timecards (Timecard_Header_Id)
                INCLUDE (Batch_Id);

            DROP TABLE IF EXISTS #timecard_details;
            CREATE TABLE #timecard_details
                (
                    timecardHeaderId             BIGINT,
                    timecardHeaderAdjustedFromId BIGINT,
                    isFlagged                    BIT,
                    isAllowWalkingMeals          BIT,
                    isSuppressRegPay             BIT,
                    defaultWorkZone              VARCHAR(20),
                    isDefaultOnProd              BIT,
                    isTravelAtOTPremRate         BIT,
                    isIgnorePremiumOT            BIT,
                    workStartDate                DATE,
                    batchStatus                  VARCHAR(15),
                    batchType                    VARCHAR(15),
                    dueDate                      DATE,
                    batchId                      BIGINT,
                    projectEmployeeId            BIGINT,
                    occupationId                 BIGINT,
                    timecardTypeId               INT,
                    prevTimecardTypeId           INT,
                    clientProductionJobNumberId  INT,
                    startOfWeek                  DATE,
                    contract_id                  INT,
                    Location_Id                  INT,
                    Project_Location_Id          BIGINT,
                    rate_units                   VARCHAR(3),
                    pay_rate                     DECIMAL(16, 6),
                    hourly_pay_rate              DECIMAL(16, 6),
                    is_ignore_premium_ot         BIT,
                    Ot_Premium_Based_On          DECIMAL(6, 4),
                    hourly_ot_rate               DECIMAL(16, 6),
                    Min_Call_Hrs                 DECIMAL(5, 2),
                    Guarantee_Hours              DECIMAL(5, 2),
                    Guarantee_Days               SMALLINT,
                    Is_Allow_Partial_Work_Week   BIT,
                    Hire_Location_Id             INT,
                    isNewCommercial              BIT,
                    isCalcError                  BIT,
                    dayOverride                  INT,
                    isOverrideConsecutiveDay     BIT,
                    isPayoutHoliday              BIT,
                    isPayoutVacation             BIT,
                    isPayoutOtOnly               BIT,
                    isPayoutStOnly               BIT,
                    totalGross                   DECIMAL(20, 2),
                    estimatedGross               DECIMAL(20, 2),
                    totalExpenses                DECIMAL(20, 2),
                    totalOtherPay                DECIMAL(20, 2),
                    taxFrequency                 VARCHAR(10),
                    voucherNumber                VARCHAR(15),
                    isDeductionCalculated        BIT,
                    deleted                      INT,
                    updateCount                  INT,
                    updateDatetime               DATETIME,
                    updateUser                   INT,
                    createdBy                    INT,
                    createdOn                    DATETIME,
                    isCfwtExempt                 BIT,
                    isCfwtExemptForBatch         BIT,
                    isSickTimeAccrual            BIT,
                    eorEmployeeId                INT,
                    isAuto                       BIT,
                    --isPensionAdjustment BIT,
                    payrollSourceId              INT,
                    roundedGross                 DECIMAL(2, 2),
                    source                       VARCHAR(200),
                    isPaySheetPerTimecard        BIT,
                    Tc_Automation_Tracking_Id    VARCHAR(100),
                    Batch_Project_Location_Id    BIGINT,
                    Batch_Location_Id            INT,
                    Batch_Project_Id             INT,
                    Project_Special_Rule_Id      INT,
                    client_type                  VARCHAR(500),
                    Contract_Type_Id             INT,
                    Contract_type                VARCHAR(30),
                    startOfProducersWeek         DATE,
                    projectName                  VARCHAR(45),
                    client_id                    INT,
                    isOptionToWaiveMp            BIT,
                    isForceToZeroScale           BIT,
                    isSickTimeAccrualForProject  BIT,
                    Is_Allow_Pay_Below_Scale     BIT,
                    tenantId                     INT,
                    tracking_key_set_id          SMALLINT,
                    project_category_id          TINYINT,
                    budget_type_id               TINYINT,
                    department_id                TINYINT,
                    isClientCalcTax              BIT,
                    isUnlockCommOccPayRates      BIT,
                    timecardSOW                  VARCHAR(10),
                    isUseCostcodeMapping         BIT,
                    ignore_premium_ot            SMALLINT,
                    client_type_id               TINYINT,
                    isPayPremiumOt               BIT,
                    Is_Apply_Producers_Week      BIT,
                    contractName                 VARCHAR(128),
                    isGoldTimeSuppoted           BIT,
                    isPrevWkConsecDays           BIT,
                    isSundayIsDay7               BIT,
                    isCalcFringes                BIT,
                    isRequiredHireLocation       BIT,
                    isSameBumpOnPremiumDay       BIT,
                    isForcePremOtBased10         BIT,
                    otRoundingMinutes            INT,
                    isNdbAllowed                 BIT,
                    isHalfDayAllowed             BIT,
                    isHideUnpaidTravel           BIT,
					timecardPayrollSource 		 VARCHAR(150),
                    projectSource 		         VARCHAR(150),
                    batchPayrollSource 		     VARCHAR(150),
					isStandardTime 				 BIT,
					isMpColumnShown              BIT 
                );

            INSERT INTO #timecard_details
                (
                    timecardHeaderId,
                    timecardHeaderAdjustedFromId,
                    isFlagged,
                    isAllowWalkingMeals,
                    isSuppressRegPay,
                    defaultWorkZone,
                    isDefaultOnProd,
                    isTravelAtOTPremRate,
                    isIgnorePremiumOT,
                    workStartDate,
                    batchStatus,
                    batchType,
                    dueDate,
                    batchId,
                    projectEmployeeId,
                    occupationId,
                    timecardTypeId,
                    prevTimecardTypeId,
                    clientProductionJobNumberId,
                    startOfWeek,
                    contract_id,
                    Location_Id,
                    Project_Location_Id,
                    rate_units,
                    pay_rate,
                    hourly_pay_rate,
                    is_ignore_premium_ot,
                    Ot_Premium_Based_On,
                    hourly_ot_rate,
                    Min_Call_Hrs,
                    Guarantee_Hours,
                    Guarantee_Days,
                    Is_Allow_Partial_Work_Week,
                    Hire_Location_Id,
                    isNewCommercial,
                    isCalcError,
                    dayOverride,
                    isOverrideConsecutiveDay,
                    isPayoutHoliday,
                    isPayoutVacation,
                    isPayoutOtOnly,
                    isPayoutStOnly,
                    totalGross,
                    estimatedGross,
                    totalExpenses,
                    totalOtherPay,
                    taxFrequency,
                    voucherNumber,
                    isDeductionCalculated,
                    deleted,
                    updateCount,
                    updateDatetime,
                    updateUser,
                    createdBy,
                    createdOn,
                    isCfwtExempt,
                    isCfwtExemptForBatch,
                    isSickTimeAccrual,
                    eorEmployeeId,
                    isAuto,
                    --isPensionAdjustment,
                    payrollSourceId,
                    roundedGross,
                    source,
                    isPaySheetPerTimecard,
                    Tc_Automation_Tracking_Id,
                    Batch_Project_Location_Id,
                    Batch_Location_Id,
                    Batch_Project_Id,
                    Project_Special_Rule_Id,
                    client_type,
                    Contract_Type_Id,
                    Contract_type,
                    startOfProducersWeek,
                    projectName,
                    client_id,
                    isOptionToWaiveMp,
                    isForceToZeroScale,
                    isSickTimeAccrualForProject,
                    Is_Allow_Pay_Below_Scale,
                    tenantId,
                    tracking_key_set_id,
                    project_category_id,
                    budget_type_id,
                    department_id,
                    isClientCalcTax,
                    isUnlockCommOccPayRates,
                    timecardSOW,
                    isUseCostcodeMapping,
                    ignore_premium_ot,
                    client_type_id,
                    isPayPremiumOt,
					timecardPayrollSource,
                    projectSource,
                    batchPayrollSource,
					isStandardTime,
					isMpColumnShown
                )
                        SELECT  DISTINCT
                                ISNULL(tch.Timecard_Header_Id, -1)                                            AS timecardHeaderId,
                                tch.Timecard_Header_Adjusted_From_Id                                          AS timecardHeaderAdjustedFromId,
                                ISNULL(tch.Is_Flagged, 0)                                                     AS isFlagged,
                                ISNULL(pb.Is_Allow_Walking_Meals, 0)                                          AS isAllowWalkingMeals,
                                ISNULL(pb.Is_Suppress_Reg_Pay, 0)                                             AS isSuppressRegPay,
                                COALESCE(pb.Default_Work_Zone, '')                                            AS defaultWorkZone,
                                COALESCE(pb.Is_Default_On_Prod, 0)                                            AS isDefaultOnProd,
                                ISNULL(pb.Is_Travel_At_Ot_Prem_Rate, 0)                                       AS isTravelAtOTPremRate,
                                ISNULL(pb.Is_Ignore_Premium_Ot, 0)                                            AS isIgnorePremiumOT,
                                pb.Work_Start_Date                                                            AS workStartDate,
                                pb.Batch_Status                                                               AS batchStatus,
                                pb.Batch_Type                                                                 AS batchType,
                                COALESCE(pb.Due_Date, CAST(CONVERT(VARCHAR, GETDATE(), 10) AS DATE))          AS dueDate,
                                tch.Batch_Id                                                                  AS batchId,
                                tch.Project_Employee_Id                                                       AS projectEmployeeId,
                                tch.Occupation_Id                                                             AS occupationId,
                                tch.Timecard_Type_Id                                                          AS timecardTypeId,
                                tch.Prev_Timecard_Type_Id                                                     AS prevTimecardTypeId,
                                COALESCE(tch.Client_Prod_Job_Num_Id, COALESCE(pb.Client_Prod_Job_Num_Id, '')) AS clientProductionJobNumberId,
                                COALESCE(tch.Start_Of_Week, pb.Work_Start_Date)                               AS startOfWeek,
                                tch.Contract_Id,
                                tch.Location_Id,
                                tch.Project_Location_Id,
                                tch.Rate_Units,
                                tch.Pay_Rate,
                                tch.Hourly_Pay_Rate,
                                pb.Is_Ignore_Premium_Ot,
                                tch.Ot_Premium_Based_On,
                                tch.Hourly_Ot_Rate,
                                tch.Min_Call_Hrs,
                                tch.Guarantee_Hours,
                                tch.Guarantee_Days,
                                tch.Is_Allow_Partial_Work_Week,
                                tch.Hire_Location_Id,
                                ISNULL(tch.Is_New_Commercial, 0)                                              AS isNewCommercial,
                                ISNULL(tch.Is_Calc_Error, 0)                                                  AS isCalcError,
                                ISNULL(tch.Prior_Period_Work_Days, 0)                                         AS dayOverride,
                                ISNULL(tch.Is_Override_Consec_Days, 0)                                        AS isOverrideConsecutiveDay,
                                ISNULL(tch.Is_Payout_Holiday, 0)                                              AS isPayoutHoliday,
                                ISNULL(tch.Is_Payout_Vacation, 0)                                             AS isPayoutVacation,
                                ISNULL(tch.Is_Payout_Ot_Only, 0)                                              AS isPayoutOtOnly,
                                ISNULL(tch.Is_Payout_St_Only, 0)                                              AS isPayoutStOnly,
                                ISNULL(tch.Total_Gross, 0.00)                                                 AS totalGross,
                                ISNULL(tch.Estimated_Gross, 0.00)                                             AS estimatedGross,
                                ISNULL(tch.Total_Expenses, 0.00)                                              AS totalExpenses,
                                ISNULL(tch.Total_Otherpay, 0.00)                                              AS totalOtherPay,
                                ISNULL(tch.Pay_Freq, '')                                                      AS taxFrequency,
                                ISNULL(tch.Voucher_Number, '')                                                AS voucherNumber,
                                ISNULL(tch.Is_Deductions_Calced, 0)                                           AS isDeductionCalculated,
                                ISNULL(tch.Is_Deleted, 0)                                                     AS deleted,
                                ISNULL(tch.Update_Count, 0)                                                   AS updateCount,
                                ISNULL(tch.Updated_On, 0)                                                     AS updateDatetime,
                                ISNULL(tch.Updated_By, 0)                                                     AS updateUser,
                                ISNULL(tch.Created_By, 0)                                                     AS createdBy,
                                ISNULL(tch.Created_On, '')                                                    AS createdOn,
                                tch.Is_Cfwt_Exempt                                                            AS isCfwtExempt,
                                pb.Is_Cfwt_Exempt                                                             AS isCfwtExemptForBatch,
                                tch.Is_Sick_Time_Accrual                                                      AS isSickTimeAccrual,
                                tch.Eor_Employee_Id                                                           AS eorEmployeeId,
                                ISNULL(tch.Is_Auto, 0)                                                        AS isAuto,
                                --ISNULL(tcha.is_pension_adjustment, 0) AS isPensionAdjustment,
                                ISNULL(pb.Payroll_Soruce_Id, 0)                                               AS payrollSourceId,
                                tch.Rounded_Gross                                                             AS roundedGross,
                                tch.Source                                                                    AS source,
                                ISNULL(pb.Is_Pay_Sheet_Per_Timecard, 0)                                       AS isPaySheetPerTimecard,
                                tch.Tc_Automation_Tracking_Id,
                                pb.Project_Location_Id,
                                pb.Location_Id,
                                pb.Project_Id,
                                pb.Project_Special_Rule_Id,
                                cltype.Client_Type,
                                proj.Contract_Type_Id,
                                conttype.Contract_Type,
                                proj.Start_Of_Producers_Week                                                  AS startOfProducersWeek,
                                proj.Proj_Name                                                                AS projectName,
                                cl.Client_Id                                                                  AS client_id,
                                ISNULL(proj.Is_Option_To_Waive_Mp, 0)                                         AS isOptionToWaiveMp,
                                ISNULL(proj.Is_Force_Zero_Scale, 0)                                           AS isForceToZeroScale,
                                proj.Is_Sick_Time_Accrual                                                     AS isSickTimeAccrualForProject,
                                proj.Is_Allow_Pay_Below_Scale                                                 AS Is_Allow_Pay_Below_Scale,
                                proj.Tenant_Id                                                                AS tenantId,
                                proj.Tracking_Key_Set_Id                                                      AS tracking_key_set_id,
                                proj.Project_Category_Id                                                      AS project_category_id,
                                proj.Budget_Type_Id                                                           AS budget_type_id,
                                proj.Department_Id                                                            AS department_id,
                                ISNULL(cl.Is_Calc_Taxes, 0)                                                   AS isClientCalcTax,
                                COALESCE(cl.Is_Unlock_Comm_Occ_Pay_Rates, 0)                                  AS isUnlockCommOccPayRates,
                                cl.Time_Card_Sow                                                              AS timecardSOW,
                                ISNULL(cl.Is_Use_Costcode_Mapping, 0)                                         AS isUseCostcodeMapping,
                                cl.Ignore_Premium_Ot                                                          AS ignore_premium_ot,
                                cl.Client_Type_Id                                                             AS client_type_id,
                                CASE
                                    WHEN pb.Is_Ignore_Premium_Ot = 1
                                        THEN
                                        0
                                    WHEN cl.Ignore_Premium_Ot = 1
                                        THEN
                                        0
                                    WHEN tch.Is_Pay_Premium_Ot IS NOT NULL
                                        THEN
                                        tch.Is_Pay_Premium_Ot
                                    WHEN cltype.Client_Type = 'COMMERCIAL'
                                        THEN
                                        1
                                    ELSE
                                        0
                                END                                                                           AS isPayPremiumOt,
								tch.Payroll_Source as timecardPayrollSource,
                                CASE 
									WHEN proj.Source = 'CapsPayOne' THEN 'FPS'
									WHEN proj.Source = 'CapsPay-Ext' THEN 'CAPS External'
									WHEN proj.Source = 'CapsPay-Int' THEN 'CAPS'
									ELSE ISNULL(proj.Source, '')
								END AS projectSource,
                                ISNULL(ps.Payroll_Source,pb.Source) as batchPayrollSource,
								ISNULL(tch.Is_Standard_Time, 0)  AS isStandardTime,
								ISNULL(tch.is_MpColumn_shown, 0) AS isMpColumnShown
                        FROM
                                #timecards                 t
                            JOIN
                                CapsPay.Tc_Timecard_Header tch
                                    ON tch.Timecard_Header_Id = t.Timecard_Header_Id
                            JOIN
                                CapsPay.Pa_Batch           pb
                                    ON pb.Batch_Id = t.Batch_Id
                            JOIN
                                CapsPay.Cl_Project         proj
                                    ON proj.Project_Id = pb.Project_Id
                                       AND proj.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Client          cl
                                    ON cl.Client_Id = proj.Client_Id
                                       AND cl.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Client_Type     cltype
                                    ON cltype.Client_Type_Id = cl.Client_Type_Id
                                       AND cltype.Is_Deleted = 0
                            JOIN
                                CapsPay.Hg_Contract_Type   conttype
                                    ON conttype.Contract_Type_Id = proj.Contract_Type_Id
                                       AND conttype.Is_Deleted = 0
                            LEFT Join CapsPay.Payroll_Source ps on pb.Payroll_Soruce_Id = ps.Payroll_Source_Id
                            AND ps.Is_Deleted=0

            UPDATE
                    t
            SET
                    t.Is_Apply_Producers_Week = cont.Is_Apply_Producers_Week,
                    t.contractName = cont.Contract_Name
            FROM
                    #timecard_details   t
                JOIN
                    CapsPay.Hg_Contract cont
                        ON cont.Contract_Id = t.contract_id;

            CREATE INDEX IX_Timecards
                ON #timecard_details (timecardHeaderId)
                INCLUDE (batchId);

            DROP TABLE IF EXISTS #tch_text;
            ;WITH maxtextid
            AS (   SELECT
                           txt.Parent_Key,
                           MAX(txt.Text_Id) AS Text_Id
                   FROM
                           #timecards      tch
                       JOIN
                           CapsPay.Su_Text txt
                               ON txt.Parent_Key = tch.Timecard_Header_Id
                                  AND COALESCE(txt.Is_Deleted, 0) = 0
                   WHERE
                           txt.Parent_Table = 'TCH'
                   GROUP BY
                           txt.Parent_Key)
            SELECT
                    stxt.Parent_Key,
                    stxt.Text_Id,
                    stxt.Comment,
                    stxt.Updated_On,
                    stxt.Update_Count
            INTO    #tch_text
            FROM
                    CapsPay.Su_Text stxt
                JOIN
                    maxtextid       AS a
                        ON a.Text_Id = stxt.Text_Id;

            DROP TABLE IF EXISTS #occupation_details;
            SELECT
                    t.timecardHeaderId,
                    occ.Schedule_Occupation_Id                                     AS contractUnionScheduleOccupationId,
                    occ.Distant_Pay_Rate                                           AS distantPayRate,
                    occ.Distant_Hourly_Pay_Rate                                    AS distantHourlyPayRate,
                    occ.Distant_Guarantee_Days                                     AS distantGuaranteeDays,
                    occ.Distant_Guarantee_Hours                                    AS distantGuaranteeHours,
                    occ.Distant_Hourly_Ot_Rate                                     AS distantHourlyOtRate,
                    occ.Update_Count                                               AS occUpdateCount,
                    COALESCE(sched_occ.Is_Calc_Prod_Fee, 0)                        AS isCalcProdFee,
                    occ.Tk1_Default                                                AS tk1Value,
                    occ.Tk2_Default                                                AS tk2Value,
                    occ.Tk3_Default                                                AS tk3Value,
                    occ.Tk4_Default                                                AS tk4Value,
                    occ.Tk5_Default                                                AS tk5Value,
                    occ.Tk6_Default                                                AS tk6Value,
                    occ.Tk7_Default                                                AS tk7Value,
                    occ.Tk8_Default                                                AS tk8Value,
                    occ.Tk9_Default                                                AS tk9Value,
                    occ.Tk10_Default                                               AS tk10Value,
                    sched_occ.Occ_Code                                             AS occupationCode,
                    sched_occ.[Description]                                        AS Jobtitle,
                    COALESCE(t.rate_units, occ.Rate_Units)                         AS rateUnit,
                    COALESCE(t.pay_rate, occ.Pay_Rate)                             AS payRate,
                    COALESCE(t.hourly_pay_rate, occ.Hourly_Pay_Rate)               AS hourlyPayRate,
                    CASE
                        WHEN t.client_type = 'COMMERCIAL'
                             AND occ.Ot_Premium_Based_On > 0
                            THEN
                            occ.Ot_Premium_Based_On
                        WHEN t.client_type = 'COMMERCIAL'
                             AND occ.Guarantee_Hours > 0
                             AND COALESCE(t.rate_units, occ.Rate_Units) != 'W'
                            THEN
                            occ.Guarantee_Hours
                        ELSE
                            COALESCE(t.Ot_Premium_Based_On, occ.Ot_Premium_Based_On)
                    END                                                            AS payPremiumOTBasedOn,
                    COALESCE(t.hourly_ot_rate, COALESCE(occ.Hourly_Ot_Rate, 0.00)) AS hourlyOTRate,
                    COALESCE(   t.Min_Call_Hrs, CASE
                                                    WHEN occ.Min_Call_Hrs > 0
                                                        THEN
                                                        occ.Min_Call_Hrs
                                                    ELSE
                                                        COALESCE(sched.Min_Call_Hrs, 0)
                                                END
                            )                                                      AS minCallHours,
                    COALESCE(t.Guarantee_Hours, occ.Guarantee_Hours)               AS guaranteeHours,
                    COALESCE(t.Guarantee_Days, occ.Guarantee_Days)                 AS guaranteeDays,
                    COALESCE(occ.Prod_Fee, 0.00)                                   AS prodFee,
                    COALESCE(occ.Prod_Fee_Cap, 0.00)                               AS prodFeeCap,
                    COALESCE(occ.Distant_Prod_Fee, 0.00)                           AS distantProdFee,
                    COALESCE(occ.Distant_Prod_Fee_Cap, 0.00)                       AS distantProdFeeCap,
                    COALESCE(occ.Prod_Fee_Units, '')                               AS prodFeeUnits,
                    t.startOfWeek,
                    t.Contract_Type_Id,
                    occ.Occupation_Id,
                    sched.Union_Contract_Id,
                    sched.Timecard_Type_Id,
                    COALESCE(sched.Schedule_Code, '')                              AS scheduleCode,
                    COALESCE(sched.Weekly_Cap, 0.00)                               AS weeklyCap,
                    COALESCE(sched.Sum_To_Total, '')                               AS sumToTotal,
                    COALESCE(sched.Is_Pay_Prod_Fee, 0)                             AS isPayProdFee,
                    COALESCE(sched.Is_Scale_Ot_Ind, 0)                             AS isScaleOT,
                    COALESCE(sched.Is_Hide_Guarantee_Hrs, 0)                       AS isHideGuaranteedHours,
                    COALESCE(sched.Is_Pay_At_Scale_Rate, 0)                        AS isPayAtScaleRate,
                    COALESCE(sched.Is_Venue_High_Time, 0)                          AS isVenueHighTime,
                    COALESCE(sched.Is_Venue_Rigging_Time, 0)                       AS isVenueRiggingTime,
                    COALESCE(sched.Is_Venue_Const_Time, 0)                         AS isVenueConstructTime,
                    COALESCE(sched.Is_Venue_Loading_Time, 0)                       AS isVenueLoadingTime,
                    COALESCE(sched.Is_Venue_Maint_Costcode_Time, 0)                AS isVenueMaintCostcodeTime,
                    COALESCE(sched.Venue_Maint_Costcode_Value, 0)                  AS venueMaintCostcodeValue,
                    COALESCE(sched.Is_Venue_Job_Title_Day_Split, 0)                AS isVenueJobTitleDaySplit,
                    COALESCE(sched.Is_Pay_2Nd_Meal, 0)                             AS isPay2ndMeal,
                    COALESCE(sched.Is_Pay_Wkly_Unworked_Hrs_At_1X, 0)              AS isPayWklyUnWorkedHrsAt1x,
                    COALESCE(sched.Is_Auto_Apply_Wrap_Grace, 0)                    AS isAutoApplyWrapGrace,
                    COALESCE(sched.Is_Suppress_Daily_Guar_For_Wkly, 0)             AS isSuppressDailyGuarForWkly,
                    COALESCE(sched.Is_Display_Mp_Msg, 0)                           AS isDisplayMpMsg,
                    COALESCE(sched.Is_Suppress_Mp_Waived_Msg, 0)                   AS isSuppressMpWaivedMsg,
                    COALESCE(sched.Is_Stay_On_Day7_Until_Break, 0)                 AS isStayOnDay7UntilBreak,
                    COALESCE(sched.Is_One_Idle_Breaks_Wk, 0)                       AS isOneIdleBreaksWeek,
                    COALESCE(sched.Is_Hide_Drive_Time, 0)                          AS isHideDriveTime,
                    sched.Is_Hide_Unpaid_Travel                                    AS isHideUnpaidTravel,
                    sched.Schedule_Id,
                    CONVERT(DECIMAL(16, 6), NULL)                                  AS scaleRate,
                    CONVERT(VARCHAR(3), NULL)                                      AS scaleRateUnit,
                    CONVERT(DECIMAL(16, 6), NULL)                                  AS hourlyScaleRate
            INTO    #occupation_details
            FROM
                    #timecard_details              t
                INNER JOIN
                    CapsPay.Em_Occupation          occ
                        ON t.occupationId = occ.Occupation_Id
                           AND occ.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Hg_Schedule_Occupation sched_occ
                        ON occ.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id
                           AND sched_occ.Is_Deleted = 0
                INNER JOIN
                    CapsPay.Hg_Schedule            sched
                        ON sched_occ.Schedule_Id = sched.Schedule_Id
                           AND COALESCE(sched.Is_Deleted, 0) = 0;

            CREATE NONCLUSTERED INDEX IX_occupation_details
                ON [dbo].[#occupation_details] ([timecardHeaderId], [Occupation_Id])
                INCLUDE
                ([contractUnionScheduleOccupationId],
                 [distantPayRate],
                 [distantHourlyPayRate],
                 [distantGuaranteeDays],
                 [distantGuaranteeHours],
                 [distantHourlyOtRate],
                 [occUpdateCount],
                 [isCalcProdFee],
                 [tk1Value],
                 [tk2Value],
                 [tk3Value],
                 [tk4Value],
                 [tk5Value],
                 [tk6Value],
                 [tk7Value],
                 [tk8Value],
                 [tk9Value],
                 [tk10Value],
                 [occupationCode],
                 [Jobtitle],
                 [rateUnit],
                 [payRate],
                 [hourlyPayRate],
                 [payPremiumOTBasedOn],
                 [hourlyOTRate],
                 [minCallHours],
                 [guaranteeHours],
                 [guaranteeDays],
                 [prodFee],
                 [prodFeeCap],
                 [distantProdFee],
                 [distantProdFeeCap],
                 [prodFeeUnits],
                 [Union_Contract_Id],
                 [Timecard_Type_Id],
                 [scheduleCode],
                 [weeklyCap],
                 [sumToTotal],
                 [isPayProdFee],
                 [isScaleOT],
                 [isHideGuaranteedHours],
                 [isPayAtScaleRate],
                 [isVenueHighTime],
                 [isVenueRiggingTime],
                 [isVenueConstructTime],
                 [isVenueLoadingTime],
                 [isVenueMaintCostcodeTime],
                 [venueMaintCostcodeValue],
                 [isVenueJobTitleDaySplit],
                 [isPay2ndMeal],
                 [isPayWklyUnWorkedHrsAt1x],
                 [isAutoApplyWrapGrace],
                 [isSuppressDailyGuarForWkly],
                 [isDisplayMpMsg],
                 [isSuppressMpWaivedMsg],
                 [isStayOnDay7UntilBreak],
                 [isOneIdleBreaksWeek],
                 [isHideDriveTime],
                 [isHideUnpaidTravel],
                 [scaleRate],
                 [scaleRateUnit],
                 [hourlyScaleRate]
                );



            DROP TABLE IF EXISTS #scale_rate;
            SELECT
                    occ.timecardHeaderId,
                    scale_rate.Schedule_Occupation_Id,
                    ISNULL(scale_rate.Scale_Rate, 0.000000)                   AS scaleRate,
                    scale_rate.Rate_Units                                     AS scaleRateUnit,
                    ISNULL(CONVERT(VARCHAR, scale_rate.Hourly_Scale_Rate), 0) AS hourlyScaleRate
            INTO    #scale_rate
            FROM
                    #occupation_details   occ
                JOIN
                    CapsPay.Hg_Scale_Rate scale_rate
                        ON occ.contractUnionScheduleOccupationId = scale_rate.Schedule_Occupation_Id
                           AND scale_rate.Is_Deleted = 0
            WHERE
                    (scale_rate.Scale_Rate_Id =
                        (
                            SELECT  TOP (1)
                                    iscale_Rate.Scale_Rate_Id
                            FROM
                                    CapsPay.Hg_Scale_Rate    iscale_Rate
                                LEFT OUTER JOIN
                                    CapsPay.Hg_Contract_Type cont_type
                                        ON cont_type.Contract_Type_Id = iscale_Rate.Contract_Type_Id
                            WHERE
                                    iscale_Rate.Schedule_Occupation_Id = scale_rate.Schedule_Occupation_Id
                                    AND iscale_Rate.Is_Deleted = 0
                                    AND
                                        (
                                            iscale_Rate.Contract_Type_Id = occ.Contract_Type_Id
                                            OR COALESCE(iscale_Rate.Contract_Type_Id, '') = ''
                                        )
                                    AND occ.startOfWeek >= iscale_Rate.Effective_Date
                            ORDER BY
                                    COALESCE(cont_type.Contract_Type, '') DESC,
                                    iscale_Rate.Effective_Date DESC
                        )
                    );

            UPDATE
                    occ
            SET
                    occ.scaleRate = sr.scaleRate,
                    occ.scaleRateUnit = sr.scaleRateUnit,
                    occ.hourlyScaleRate = sr.hourlyScaleRate
            FROM
                    #occupation_details occ
                JOIN
                    #scale_rate         sr
                        ON sr.timecardHeaderId = occ.timecardHeaderId
                           AND occ.contractUnionScheduleOccupationId = sr.Schedule_Occupation_Id;
            DROP TABLE IF EXISTS #employee;
            SELECT  DISTINCT
                    t.timecardHeaderId,
                    emp.Eor_Employee_Id,
                    emp.Employee_Type_Id,
                    eor_lo_corp.Corp_Name      AS corporationName,
                    emp_type.Employee_Type     AS employeeTypeName,
                    CONCAT(
                              COALESCE(emp_addr.Addr_Line_1, ''), ' ', COALESCE(emp_addr.Addr_Line_2, ''), ' ',
                              COALESCE(emp_addr.City, ''), ' ', COALESCE(emp_addr.State, ''), ' ',
                              COALESCE(emp_addr.Zip, '')
                          )                    fullAddress,
                    projemp.Agent_Id           AS project_employee_agent_id,
                    emp.Agent_Id               AS employee_agent_id,
                    projemp.Is_Pay_To_Agent    AS project_employee_is_pay_to_agent,
                    emp.Is_Pay_To_Agent        AS employee_is_pay_to_agent,
                    projemp.Contract_Id,
                    projemp.Employee_Id,
                    projemp.Hire_Location_Id,
                    CONVERT(VARCHAR(50), NULL) AS hireLocationName,
                    cl_emp.Last_Name           AS lastName,
                    cl_emp.First_Name          AS firstName,
                    cl_emp.Ssn                 AS ssn,
					COALESCE(cl_emp.Client_Employee_Alternate_Id,eo_emp_cl.Client_Employee_Alternate_Id,'')  AS   clientEmployeeAlternateId
            INTO    #employee
            FROM
                    #timecard_details               t
                JOIN
                    CapsPay.Em_Project_Employee     projemp
                        ON t.projectEmployeeId = projemp.Project_Employee_Id
                           AND projemp.Is_Deleted = 0
                JOIN
                    CapsPay.Em_Employee             cl_emp
                        ON cl_emp.Employee_Id = projemp.Employee_Id
                           AND cl_emp.Is_Deleted = 0
                LEFT JOIN
                    CapsPay.Eo_Eor_Employee         emp
                        ON cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
                           AND emp.Is_Deleted = 0
                LEFT OUTER JOIN
                    CapsPay.Eo_Eor_Loan_Out_Corp    eor_lo_corp
                        ON emp.Eor_Loan_Out_Corp_Id = eor_lo_corp.Eor_Loan_Out_Corp_Id
                           AND eor_lo_corp.Is_Deleted = 0
                LEFT OUTER JOIN
                    CapsPay.Aa_Employee_Type        emp_type
                        ON emp.Employee_Type_Id = emp_type.Employee_Type_Id
                           AND emp_type.Is_Deleted = 0
                LEFT OUTER JOIN
                    CapsPay.Eo_Eor_Employee_Address emp_addr WITH (NOLOCK)
                        ON emp_addr.Eor_Employee_Id = emp.Eor_Employee_Id
                           AND emp_addr.Addr_Type = 'P'
                           AND emp_addr.Is_Latest = 1
                           AND emp_addr.Is_Deleted = 0
				LEFT JOIN CapsPay.Eo_Eor_Employee_Client eo_emp_cl
                     ON eo_emp_cl.eor_employee_id = emp.eor_employee_id
					   AND eo_emp_cl.client_id    = cl_emp.Client_Id
                       AND  eo_emp_cl.Is_Deleted  = 0;

            UPDATE
                    emp
            SET
                    emp.hireLocationName = hirelocation.Hire_Location_Name
            FROM
                    #employee                emp
                JOIN
                    CapsPay.Su_Hire_Location hirelocation
                        ON hirelocation.Hire_Location_Id = emp.Hire_Location_Id;
            DROP TABLE IF EXISTS #agent_details;
            SELECT  DISTINCT
                    emp.timecardHeaderId,
                    emp.Eor_Employee_Id,
                    COALESCE(ag.Agent_Name, empag.Agent_Name, '') AS agentName,
                    IIF(ag.Agent_Id IS NOT NULL,
                        CONCAT(
                                  COALESCE(ag.Addr_Line_1, ''), ' ', COALESCE(ag.Addr_Line_2, ''), ' ',
                                  COALESCE(ag.City, ''), ' ', COALESCE(ag.[State], ''), ' ', COALESCE(ag.Zip, '')
                              ),
                        CONCAT(
                                  COALESCE(empag.Addr_Line_1, ''), ' ', COALESCE(empag.Addr_Line_2, ''), ' ',
                                  COALESCE(empag.City, ''), ' ', COALESCE(empag.[State], ''), ' ', COALESCE(empag.Zip, '')
                              ))                                  AS agentAddress
            INTO    #agent_details
            FROM
                    #employee        emp
                LEFT JOIN
                    CapsPay.Ax_Agent ag
                        ON ag.Agent_Id = emp.project_employee_agent_id
                           AND ag.Is_Deleted = 0
                           AND ag.Is_Active = 1
                           AND ISNULL(emp.project_employee_is_pay_to_agent, 0) = 1
                LEFT JOIN
                    CapsPay.Ax_Agent empag
                        ON empag.Agent_Id = emp.employee_agent_id
                           AND empag.Is_Deleted = 0
                           AND empag.Is_Active = 1
                           AND ISNULL(emp.employee_is_pay_to_agent, 0) = 1;
            DROP TABLE IF EXISTS #timecard_adjustment_details;
            SELECT
                    t.timecardHeaderId,
                    ISNULL(tcha.Is_Negative_Adjustment, 0)  AS isNegativeAdjustment,
                    COALESCE(tcha.Is_Pension_Adjustment, 0) AS isPensionAdjustment
            INTO    #timecard_adjustment_details
            FROM
                    #timecard_details                     t
                JOIN
                    CapsPay.Tc_Timecard_Header_Adjustment tcha
                        ON t.timecardHeaderId = tcha.Timecard_Header_Id
                           AND tcha.Is_Deleted = 0;

            DROP TABLE IF EXISTS #updated_user;
            SELECT
                    t.timecardHeaderId,
                    sysUsr.[User_Id] AS userId
            INTO    #updated_user
            FROM
                    #timecard_details         t
                JOIN
                    CapsPay.Sys_Security_User sysUsr
                        ON t.updateUser = sysUsr.Security_User_Id;

            DROP TABLE IF EXISTS #created_user;
            SELECT
                    t.timecardHeaderId,
                    cUsr.[User_Id] AS createdId
            INTO    #created_user
            FROM
                    #timecard_details         t
                JOIN
                    CapsPay.Sys_Security_User cUsr
                        ON cUsr.Security_User_Id = t.createdBy;

            DECLARE @isCPJNAvailable BIT = 0;
            SELECT
                @isCPJNAvailable = 1
            WHERE
                EXISTS
                (
                    SELECT
                            1
                    FROM
                            CapsPay.Cl_Client_Prod_Job_Num cpjn
                        JOIN
                            #timecard_details              t
                                ON t.client_id = cpjn.Client_Id
                                   AND cpjn.Is_Deleted = 0
                );

            DROP TABLE IF EXISTS #union_details;
            SELECT
                    t.timecardHeaderId,
                    ISNULL(un.Is_Allow_Ot_Premium, 0) AS isAllowPremiumOT,
                    COALESCE(un.Is_Non_Union, 0)      AS isNonUnion,
                    COALESCE(un.Union_Id, '')         AS unionid,
                    un.Union_Local_Id                 AS unionLocalId,
                    un.Description                    AS unionLocal
            INTO    #union_details
            FROM
                    #timecard_details         t
                JOIN
                    #occupation_details       occ
                        ON occ.timecardHeaderId = t.timecardHeaderId
                JOIN
                    CapsPay.Hg_Union_Contract uncont
                        ON uncont.Union_Contract_Id = occ.Union_Contract_Id
                           AND uncont.Is_Deleted = 0
                JOIN
                    CapsPay.Ax_Union_Local    un
                        ON un.Union_Local_Id = uncont.Union_Local_Id
                           AND un.Is_Deleted = 0;

            UPDATE
                    t
            SET
                    t.isGoldTimeSuppoted = ISNULL(cont.Is_Gold_Time_Supported, 0),
                    t.isPrevWkConsecDays = ISNULL(cont.Is_Prev_Wk_Consec_Days, 0),
                    t.isSundayIsDay7 = ISNULL(cont.Is_Sunday_Is_Day_7, 0),
                    t.isCalcFringes = ISNULL(cont.Is_Calc_Fringes, 0),
                    t.isRequiredHireLocation = ISNULL(cont.Is_Hire_Locations_Not_Required, 0),
                    t.isSameBumpOnPremiumDay = ISNULL(cont.Is_Same_Bump_On_Premium_Day, 0),
                    t.isForcePremOtBased10 = COALESCE(cont.Is_Force_Prem_Ot_Based_10, 0),
                    t.otRoundingMinutes = cont.Ot_Rounding_Mins,
                    t.isNdbAllowed = COALESCE(cont.Is_Ndb_Allowed, 0),
                    t.isHalfDayAllowed = ISNULL(cont.Is_Half_Day_Allowed, 0),
                    t.isHideUnpaidTravel = IIF(cont.Is_Hide_Unpaid_Travel = 1, 1, 0)
            FROM
                    #timecard_details   t
                JOIN
                    #employee           e
                        ON e.timecardHeaderId = t.timecardHeaderId
                JOIN
                    CapsPay.Hg_Contract cont
                        ON cont.Contract_Id = e.Contract_Id
                           AND cont.Is_Deleted = 0;

            UPDATE
                    t
            SET
                    t.isHideUnpaidTravel = IIF(t.isHideUnpaidTravel = 1 OR occ.isHideUnpaidTravel = 1, 1, 0)
            FROM
                    #timecard_details   t
                JOIN
                    #occupation_details occ
                        ON occ.timecardHeaderId = t.timecardHeaderId;
			
            -----Results
            SELECT  DISTINCT
                    t.timecardHeaderId,
                    t.timecardHeaderAdjustedFromId,
                    t.isFlagged,
                    tcha.isNegativeAdjustment                                                      AS isNegativeAdjustment,
                    t.isAllowWalkingMeals,
                    t.isSuppressRegPay,
                    t.defaultWorkZone,
                    t.isDefaultOnProd,
                    t.isTravelAtOTPremRate,
                    t.isIgnorePremiumOT,
                    un.isAllowPremiumOT                                                            AS isAllowPremiumOT,
                    t.workStartDate,
                    t.batchStatus,
                    t.batchType,
                    t.dueDate,
                    emp.lastName                                                                   AS lastName,
                    emp.firstName                                                                  AS firstName,
                    emp.ssn                                                                        AS ssn,
                    emp.employeeTypeName                                                           AS employeeTypeName,
                    emp.fullAddress                                                                fullAddress,
					emp.clientEmployeeAlternateId                                                  AS clientEmployeeAlternateId,
                    IIF(t.Is_Apply_Producers_Week = 1, ISNULL(proj_emp.Is_On_Producer_Week, 0), 0) AS isOnProducerWeek,
                    t.startOfProducersWeek                                                         AS startOfProducersWeek,
                    ISNULL(proj_emp.Is_Overtime_Exempt, 0)                                         AS isOvertimeExempt,
                    ISNULL(proj_emp.Is_Restrict_To_8_Per_Day, 0)                                   AS restrictTo8PerDay,
                    ISNULL(proj_emp.Is_Allow_Pay_Below_Scale, 0)                                   AS isAllowPayBelowScale,
                    ISNULL(emp.hireLocationName, '')                                               AS hireLocationName,
                    t.batchId,
                    proj_emp.Project_Id                                                            AS projectId,
                    t.projectEmployeeId,
                    proj_emp.Employee_Id                                                           AS employeeId,
                    t.occupationId,
                    occ.scaleRate,
                    occ.scaleRateUnit,
                    occ.hourlyScaleRate,
                    ISNULL(occ.Union_Contract_Id, 0)                                               AS contractUnionId,
                    proj_emp.Schedule_Id                                                           AS scheduleId,
                    occ.contractUnionScheduleOccupationId,
                    occ.distantPayRate,
                    occ.distantHourlyPayRate,
                    occ.distantGuaranteeDays,
                    occ.distantGuaranteeHours,
                    occ.distantHourlyOtRate,
                    proj_emp.Update_Count                                                          AS projectEmployeeUpdateCount,
                    occ.occUpdateCount,
                    t.projectName                                                                  AS projectName,
                    t.Contract_type                                                                AS contractType,
                    COALESCE(proj_cat.Project_Category, '')                                        AS projectCategory,
                    COALESCE(proj_sr.Project_Special_Rule, '')                                     AS projectSpecialRule,
                    budget_type.Budget_Type                                                        AS budgetType,
                    t.client_id                                                                    AS clientId,
                    t.isOptionToWaiveMp                                                            AS isOptionToWaiveMp,
                    t.isGoldTimeSuppoted                                                           AS isGoldTimeSuppoted,
                    t.isPrevWkConsecDays                                                           AS isPrevWkConsecDays,
                    t.isSundayIsDay7                                                               AS isSundayIsDay7,
                    t.isCalcFringes                                                                AS isCalcFringes,
                    t.isRequiredHireLocation                                                       AS isRequiredHireLocation,
                    t.isSameBumpOnPremiumDay                                                       AS isSameBumpOnPremiumDay,
                    t.isForcePremOtBased10                                                         AS isForcePremOtBased10,
                    t.otRoundingMinutes                                                            AS otRoundingMinutes,
                    t.isNdbAllowed                                                                 AS isNdbAllowed,
                    t.isHalfDayAllowed                                                             AS isHalfDayAllowed,
                    t.isForceToZeroScale                                                           AS isForceToZeroScale,
                    dept.Department_Name                                                           AS amDepartment,
                    t.isClientCalcTax                                                              AS isClientCalcTax,
                    t.isUnlockCommOccPayRates                                                      AS isUnlockCommOccPayRates,
                    t.timecardSOW                                                                  AS timecardSOW,
                    t.isUseCostcodeMapping                                                         AS isUseCostcodeMapping,
                    t.ignore_premium_ot                                                            AS isIgnorePremiumOT,
                    cl_type.Client_Type                                                            AS clientType,
                    occ.scheduleCode,
                    occ.weeklyCap,
                    occ.sumToTotal,
                    occ.isPayProdFee,
                    occ.isScaleOT,
                    occ.isHideGuaranteedHours,
                    occ.isPayAtScaleRate,
                    occ.isVenueHighTime,
                    occ.isVenueRiggingTime,
                    occ.isVenueConstructTime,
                    occ.isVenueLoadingTime,
                    occ.isVenueMaintCostcodeTime,
                    occ.venueMaintCostcodeValue,
                    occ.isVenueJobTitleDaySplit,
                    occ.isPay2ndMeal,
                    occ.isPayWklyUnWorkedHrsAt1x,
                    occ.isAutoApplyWrapGrace,
                    occ.isSuppressDailyGuarForWkly,
                    occ.isDisplayMpMsg,
                    occ.isSuppressMpWaivedMsg,
                    occ.isStayOnDay7UntilBreak,
                    occ.isOneIdleBreaksWeek,
                    occ.isHideDriveTime,
                    IIF(t.isHideUnpaidTravel = 1 OR occ.isHideUnpaidTravel = 1, 1, 0)              AS isHideUnpaidTravel,
                    occ.isCalcProdFee,
                    CASE
                        WHEN (COALESCE(tch_tc_type.Timecard_Type, '') != 'HRC')
                            THEN
                            COALESCE(sched_tc_type.Timecard_Type, '')
                        ELSE
                            COALESCE(tch_tc_type.Timecard_Type, sched_tc_type.Timecard_Type, '')
                    END                                                                            AS timecardType,
                    t.timecardTypeId,
                    COALESCE(tch_prev_tc_type.Timecard_Type, '')                                   AS prevTimecardType,
                    t.prevTimecardTypeId,
                    CASE
                        WHEN COALESCE(sched_tc_type.Timecard_Type, tch_tc_type.Timecard_Type, '') = '1DSAG'
                            THEN
                            COALESCE(pb_loc.Loc_Name, '')
                        ELSE
                            COALESCE(tch_loc.Loc_Name, pb_loc.Loc_Name, '')
                    END                                                                            AS workLocation,
                    CASE
                        WHEN COALESCE(sched_tc_type.Timecard_Type, tch_tc_type.Timecard_Type, '') = '1DSAG'
                            THEN
                            COALESCE(pb_loc.Loc_State, '')
                        ELSE
                            COALESCE(tch_loc.Loc_State, pb_loc.Loc_State, '')
                    END                                                                            AS workstate,
                    CASE
                        WHEN COALESCE(sched_tc_type.Timecard_Type, tch_tc_type.Timecard_Type, '') = '1DSAG'
                            THEN
                            COALESCE(pb_loc.Country, '')
                        ELSE
                            COALESCE(tch_loc.Country, pb_loc.Country, '')
                    END                                                                            AS workCountry,
                    COALESCE(tch_tk.Tk1_Val, occ.tk1Value)                                         AS tk1Value,
                    COALESCE(tch_tk.Tk2_Val, occ.tk2Value)                                         AS tk2Value,
                    COALESCE(tch_tk.Tk3_Val, occ.tk3Value)                                         AS tk3Value,
                    COALESCE(tch_tk.Tk4_Val, occ.tk4Value)                                         AS tk4Value,
                    COALESCE(tch_tk.Tk5_Val, occ.tk5Value)                                         AS tk5Value,
                    COALESCE(tch_tk.Tk6_Val, occ.tk6Value)                                         AS tk6Value,
                    COALESCE(tch_tk.Tk7_Val, occ.tk7Value)                                         AS tk7Value,
                    COALESCE(tch_tk.Tk8_Val, occ.tk8Value)                                         AS tk8Value,
                    COALESCE(tch_tk.Tk9_Val, occ.tk9Value)                                         AS tk9Value,
                    COALESCE(tch_tk.Tk10_Val, occ.tk10Value)                                       AS tk10Value,
                    t.clientProductionJobNumberId,
                    t.startOfWeek,
                    COALESCE(t.contract_id, proj_emp.Contract_Id)                                  AS contractId,
                    t.contractName                                                                 AS contractName,
                    occ.occupationCode,
                    occ.Jobtitle,
                    CASE
                        WHEN COALESCE(sched_tc_type.Timecard_Type, tch_tc_type.Timecard_Type, '') = '1DSAG'
                            THEN
                            COALESCE(pb_loc.Location_Id, t.Location_Id, -1)
                        ELSE
                            t.Location_Id
                    END                                                                            AS locationId,
                    CASE
                        WHEN COALESCE(sched_tc_type.Timecard_Type, tch_tc_type.Timecard_Type, '') = '1DSAG'
                            THEN
                            COALESCE(pb_loc.Loc_Code, tch_loc.Loc_Code, '')
                        ELSE
                            COALESCE(tch_loc.Loc_Code, pb_loc.Loc_Code, '')
                    END                                                                            AS locationCode,
                    CASE
                        WHEN COALESCE(sched_tc_type.Timecard_Type, tch_tc_type.Timecard_Type, '') = '1DSAG'
                            THEN
                            COALESCE(t.Batch_Project_Location_Id, t.Project_Location_Id, -1)
                        ELSE
                            COALESCE(t.Project_Location_Id, t.Batch_Project_Location_Id, -1)
                    END                                                                            AS projectLocationId,
                    occ.rateUnit,
                    occ.payRate,
                    occ.hourlyPayRate,
                    t.isPayPremiumOt                                                               AS isPayPremiumOt,
                    occ.payPremiumOTBasedOn,
                    occ.hourlyOTRate,
                    occ.minCallHours,
                    occ.guaranteeHours,
                    occ.guaranteeDays,
                    ISNULL(t.Is_Allow_Partial_Work_Week, 0)                                        AS isAllowPartialWorkWeek,
                    CASE
                        WHEN t.batchType != 'Extras'
                             AND cl_type.Client_Type = 'COMMERCIAL'
                            THEN
                            t.Hire_Location_Id
                        ELSE
                            COALESCE(t.Hire_Location_Id, proj_emp.Hire_Location_Id)
                    END                                                                            AS hireLocationId,
                    proj_emp.Wcomp_Type_Code                                                       AS wCompcode,
                    un.isNonUnion                                                                  AS isNonUnion,
                    un.unionid                                                                     AS unionid,
                    t.isNewCommercial,
                    t.isCalcError,
                    t.dayOverride,
                    t.isOverrideConsecutiveDay,
                    t.isPayoutHoliday,
                    t.isPayoutVacation,
                    t.isPayoutOtOnly,
                    t.isPayoutStOnly,
                    t.totalGross,
                    t.estimatedGross,
                    t.totalExpenses,
                    t.totalOtherPay,
                    t.taxFrequency,
                    t.voucherNumber,
                    t.isDeductionCalculated,
                    occ.prodFee,
                    occ.prodFeeCap,
                    occ.distantProdFee,
                    occ.distantProdFeeCap,
                    occ.prodFeeUnits,
                    t.deleted,
                    t.updateCount,
                    t.updateDatetime,
                    t.updateUser,
                    t.createdBy,
                    t.createdOn,
                    COALESCE(tch_txt.Comment, '')                                                  AS notes,
                    COALESCE(tch_txt.Update_Count, -1)                                             AS textUpdateCount,
                    @isCPJNAvailable                                                               AS isCpjnAvailable,
                    emp.corporationName                                                            AS corporationName,
                    t.isCfwtExempt,
                    t.isCfwtExemptForBatch,
                    t.isSickTimeAccrual,
                    t.isSickTimeAccrualForProject                                                  AS isSickTimeAccrualForProject,
                    sysUsr.userId                                                                  AS userId,
                    cUsr.createdId                                                                 AS createdId,
                    ISNULL(proj_emp.Is_Allow_Pay_Below_Scale, t.Is_Allow_Pay_Below_Scale)          AS Is_Allow_Pay_Below_Scale,
                    un.unionLocalId                                                                AS unionLocalId,
                    un.unionLocal                                                                  AS unionLocal,
                    tch_txt.Text_Id                                                                AS textId,
                    t.eorEmployeeId,
                    t.isAuto,
                    tcha.isPensionAdjustment                                                       AS isPensionAdjustment,
                    IIF(COALESCE(tch_loc.Loc_Name, '') = 'HOME STATE', 1, 0)                       AS isHomeState,
                    t.payrollSourceId,
                    0                                                                              AS isPEDraft,
                    0                                                                              AS isCEDraft,
                    ag.agentName                                                                   AS agentName,
                    ag.agentAddress                                                                AS agentAddress,
                    t.roundedGross,
                    t.source,
                    t.isPaySheetPerTimecard,
					t.tenantId                                                                     AS tenantId,
					@isCPJNAvailable AS isClientProdJobNumSetupExists,
                    t.timecardPayrollSource AS timecardPayrollSource,
                    t.batchPayrollSource AS batchPayrollSource,
                    t.projectSource AS projectSource,
					t.isStandardTime AS isStandardTime,
					t.isMpColumnShown AS isMpColumnShown
            FROM
                    #timecard_details               t
                INNER JOIN
                    CapsPay.Em_Project_Employee     proj_emp
                        ON t.projectEmployeeId = proj_emp.Project_Employee_Id
                           AND proj_emp.Is_Deleted = 0
                LEFT OUTER JOIN
                    #occupation_details             occ
                        ON occ.timecardHeaderId = t.timecardHeaderId
                           AND occ.Occupation_Id = t.occupationId
                LEFT OUTER JOIN
                    CapsPay.Su_Location             pb_loc
                        ON t.Batch_Location_Id = pb_loc.Location_Id
                           AND pb_loc.Is_Deleted = 0
                LEFT OUTER JOIN
                    #union_details                  un
                        ON un.timecardHeaderId = t.timecardHeaderId
                LEFT OUTER JOIN
                    CapsPay.Su_Location             tch_loc
                        ON tch_loc.Location_Id = t.Location_Id
                           AND COALESCE(tch_loc.Is_Deleted, 0) = 0
                LEFT OUTER JOIN
                    #tch_text                       tch_txt
                        ON tch_txt.Parent_Key = t.timecardHeaderId
                LEFT OUTER JOIN
                    #employee                       emp
                        ON emp.timecardHeaderId = t.timecardHeaderId
                LEFT OUTER JOIN
                    #timecard_adjustment_details    tcha
                        ON tcha.timecardHeaderId = t.timecardHeaderId
                LEFT OUTER JOIN
                    CapsPay.Cl_Project_Category     proj_cat
                        ON proj_cat.Project_Category_Id = t.project_category_id
                           AND proj_cat.Is_Deleted = 0
                LEFT OUTER JOIN
                    CapsPay.Cl_Project_Special_Rule proj_sr
                        ON t.Project_Special_Rule_Id = proj_sr.Project_Special_Rule_Id
                           AND proj_sr.Is_Deleted = 0
                LEFT OUTER JOIN
                    CapsPay.Cl_Budget_Type          budget_type
                        ON t.budget_type_id = budget_type.Budget_Type_Id
                           AND budget_type.Is_Deleted = 0
                LEFT OUTER JOIN
                    CapsPay.Cl_Department           dept
                        ON t.department_id = dept.Department_Id
                           AND dept.Is_Deleted = 0
                LEFT OUTER JOIN
                    CapsPay.Cl_Client_Type          cl_type
                        ON t.client_type_id = cl_type.Client_Type_Id
                           AND cl_type.Is_Deleted = 0
                LEFT OUTER JOIN
                    CapsPay.Tc_Timecard_Type        tch_tc_type
                        ON t.timecardTypeId = tch_tc_type.Timecard_Type_Id
                           AND tch_tc_type.Is_Deleted = 0
                LEFT OUTER JOIN
                    CapsPay.Tc_Timecard_Type        sched_tc_type
                        ON occ.Timecard_Type_Id = sched_tc_type.Timecard_Type_Id
                           AND sched_tc_type.Is_Deleted = 0
                LEFT OUTER JOIN
                    CapsPay.Tc_Timecard_Type        tch_prev_tc_type
                        ON t.prevTimecardTypeId = tch_prev_tc_type.Timecard_Type_Id
                           AND tch_prev_tc_type.Is_Deleted = 0
                LEFT OUTER JOIN
                    CapsPay.Tc_Timecard_Header_Tk   tch_tk
                        ON t.timecardHeaderId = tch_tk.Timecard_Header_Id
                           AND tch_tk.Is_Deleted = 0
                LEFT OUTER JOIN
                    #updated_user                   sysUsr
                        ON t.timecardHeaderId = sysUsr.timecardHeaderId
                LEFT OUTER JOIN
                    #created_user                   cUsr
                        ON cUsr.timecardHeaderId = t.timecardHeaderId
                LEFT JOIN
                    #agent_details                  ag
                        ON ag.timecardHeaderId = t.timecardHeaderId		   
        END TRY
        BEGIN CATCH
            THROW;
        END CATCH;
    END;
