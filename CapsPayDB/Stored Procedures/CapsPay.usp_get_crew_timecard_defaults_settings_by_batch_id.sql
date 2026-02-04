SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_crew_timecard_defaults_settings_by_batch_id] @P_Batch_Id BIGINT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


        SELECT
                pb.Is_Use_French_Hours                       AS isUseFrenchHours,
                pb.French_Hours_Day_1                        AS frenchHoursDay1,
                pb.French_Hours_Day_2                        AS frenchHoursDay2,
                pb.French_Hours_Day_3                        AS frenchHoursDay3,
                pb.French_Hours_Day_4                        AS frenchHoursDay4,
                pb.French_Hours_Day_5                        AS frenchHoursDay5,
                pb.French_Hours_Day_6                        AS frenchHoursDay6,
                pb.French_Hours_Day_7                        AS frenchHoursDay7,
                pb.Is_Allow_Walking_Meals                    AS isAllowWalkingMeals,
                pb.Is_Suppress_Reg_Pay                       AS isSuppressRegPay,
                pb.Default_Work_Zone                         AS defaultWorkZone,
                pb.Is_Travel_At_Ot_Prem_Rate                 AS isTravelAtOTPremRate,
                CASE
                    WHEN cl_type.Client_Type = 'COMMERCIAL'
                        THEN
                        '0'
                    ELSE
                        pb.Is_Waive_Mp
                END                                          AS isWaiveMp,
                pb.Is_Ignore_Premium_Ot                      AS isIgnorePremiumOT,
                pb.Is_Allow_Premium_Ot                       AS isAllowPremiumOT,
                pb.Work_Start_Date                           AS workStartDate,
                pb.Work_Start_Date                           AS startOfWeek,
                pb.Batch_Status                              AS batchStatus,
                pb.Batch_Id                                  AS batchId,
                CASE
                    WHEN COALESCE(pb.Due_Date, FORMAT(GETDATE(), 'yyyy-MM-dd')) >= FORMAT(GETDATE(), 'yyyy-MM-dd')
                        THEN
                        COALESCE(pb.Due_Date, FORMAT(GETDATE(), 'yyyy-MM-dd'))
                    ELSE
                        FORMAT(GETDATE(), 'yyyy-MM-dd')
                END                                          AS dueDate,
                proj.Start_Of_Producers_Week                 AS startOfProducersWeek,
                proj.Project_Id                              AS projectId,
                proj.Proj_Name                               AS projectName,
                cont_type.Contract_Type                      AS contractType,
                COALESCE(proj_cat.Project_Category, '')      AS projectCategory,
                COALESCE(proj_spr.Project_Special_Rule, '')  AS projectSpecialRule,
                dept.Department_Name                         AS amDepartment,
                budget.Budget_Type                           AS budget,
                proj.Client_Id                               AS clientId,
                CASE
                    WHEN cl_type.Client_Type = 'COMMERCIAL'
                        THEN
                        '0'
                    ELSE
                        proj.Is_Option_To_Waive_Mp
                END                                          AS isOptionToWaiveMp,
                proj.Is_Force_Zero_Scale                     AS isForceToZeroScale,
                cl.Is_Calc_Taxes                             AS isClientTaxCalculated,
                COALESCE(cl.Is_Unlock_Comm_Occ_Pay_Rates, 0) AS isUnlockCommOccPayRates,
                cl.Time_Card_Sow                             AS timecardSOW,
                cl.Is_Use_Costcode_Mapping                   AS useCostcodeMapping,
                cl.Ignore_Premium_Ot                         AS payPremiumOtType,
                COALESCE(cl.Is_Auto_Timecard_Refresh, 0)     AS isAutoTimecardRefresh,
                pb.Location_Id                               AS locationId,
                pb.Project_Location_Id                       AS projectlocationId,
                COALESCE(loc.Loc_Name, '')                   AS worklocation,
                COALESCE(loc.Loc_State, '')                  AS workState,
                pb.Is_Cfwt_Exempt                            AS isCfwtExempt,
                proj.Is_Sick_Time_Accrual                    AS isSickTimeAccrual,
                cl_type.Client_Type                          AS clientType,
                Is_Etc_Batch                                 AS isEtcBatch,
                CASE
                    WHEN proj.Start_Of_Producers_Week IS NOT NULL
                         AND pb.Is_Ignore_Producers_Week = 0
                        THEN
                        1
                    ELSE
                        0
                END                                          AS isOnProducerWeek,
                CASE
                    WHEN EXISTS
                             (
                                 SELECT
                                     1
                                 FROM
                                     CapsPay.Cl_Client_Prod_Job_Num prodJob
                                 WHERE
                                     prodJob.Client_Id = cl.Client_Id
                                     AND prodJob.Is_Deleted = 0
                             )
                        THEN
                        1
                    ELSE
                        0
                END                                          AS isClientProdJobNumSetupExists,
				CASE 
					WHEN proj.Source = 'CapsPayOne' THEN 'FPS'
					WHEN proj.Source = 'CapsPay-Ext' THEN 'CAPS External'
					WHEN proj.Source = 'CapsPay-Int' THEN 'CAPS'
					ELSE ISNULL(proj.Source, '')
				END AS projectSource,
                ISNULL(ps.Payroll_Source,pb.Source) as batchPayrollSource,
		COALESCE(pb.Is_Standard_Time, proj.Is_Standard_Time, cl.Is_Standard_Time, 0)  AS isStandardTime,
				ISNULL(pb.Is_111_Line_Producer_OT_Approved, 0) AS is111LineProducerOtApproved,

				CASE 
					WHEN pb.Batch_Status = 'Unclaimed'  
					THEN ISNULL(proj.Is_111_MP_Approved, 0) 
					ELSE ISNULL(pb.Is_111_MP_Approved, 0) 
				END AS is111LineProducerOtApproved

        FROM
                CapsPay.Pa_Batch                pb WITH (NOLOCK)
            INNER JOIN
                CapsPay.Su_Location             loc WITH (NOLOCK)
                    ON pb.Location_Id = loc.Location_Id
                       AND loc.Is_Deleted = 0
            INNER JOIN
                CapsPay.Cl_Project              proj WITH (NOLOCK)
                    ON pb.Project_Id = proj.Project_Id
                       AND proj.Is_Deleted = 0
            INNER JOIN
                CapsPay.Cl_Client               cl WITH (NOLOCK)
                    ON proj.Client_Id = cl.Client_Id
                       AND cl.Is_Deleted = 0
            INNER JOIN
                CapsPay.Cl_Client_Type          cl_type WITH (NOLOCK)
                    ON cl_type.Client_Type_Id = cl.Client_Type_Id
                       AND cl_type.Is_Deleted = 0
            LEFT OUTER JOIN
                CapsPay.Hg_Contract_Type        cont_type WITH (NOLOCK)
                    ON cont_type.Contract_Type_Id = proj.Contract_Type_Id
                       AND cont_type.Is_Deleted = 0
            LEFT OUTER JOIN
                CapsPay.Cl_Project_Category     proj_cat WITH (NOLOCK)
                    ON proj_cat.Project_Category_Id = proj.Project_Category_Id
                       AND proj_cat.Is_Deleted = 0
            LEFT OUTER JOIN
                CapsPay.Cl_Project_Special_Rule proj_spr WITH (NOLOCK)
                    ON proj_spr.Project_Special_Rule_Id = pb.Project_Special_Rule_Id
            LEFT OUTER JOIN
                CapsPay.Cl_Department           dept WITH (NOLOCK)
                    ON dept.Department_Id = proj.Department_Id
                       AND dept.Is_Deleted = 0
            LEFT OUTER JOIN
                CapsPay.Cl_Budget_Type          budget WITH (NOLOCK)
                    ON budget.Budget_Type_Id = proj.Budget_Type_Id
                       AND budget.Is_Deleted = 0
			LEFT JOIN 
				CapsPay.Payroll_Source			ps WITH(NOLOCK)
					ON pb.Payroll_Soruce_Id = ps.Payroll_Source_Id
                       AND ps.Is_Deleted=0
        WHERE
                pb.Is_Deleted = 0
                AND pb.Batch_Id = @P_Batch_Id;


    END;
GO