SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_get_batch_default_settings
    (@P_Project_Id INT)
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        BEGIN TRY
            BEGIN
                SELECT  TOP 1
                        ct.Client_Type                                                                             AS clientType,
                        COALESCE(cl.Eor_Id, 0)                                                                     AS eorId,
                        COALESCE(cl.Client_Id, 0)                                                                  AS clientId,
                        COALESCE(pr.Default_Work_Zone, '')                                                         AS defaultWorkZone,
                        COALESCE(pr.Is_Waive_Mp, 0)                                                                AS isWaiveMp,
                        COALESCE(pr.Is_Allow_Walking_Meals, 0)                                                     AS isAllowWalkingMeals,
                        COALESCE(pr.Is_Use_French_Hours, 0)                                                        AS isUseFrenchHours,
                        COALESCE(pr.Project_Special_Rule_Id, 0)                                                    AS projectSpecialRuleId,
                        COALESCE(pr.Is_Travel_At_Ot_Prem_Rate, 0)                                                  AS isTravelAtOTPremRate,
                        COALESCE(pr.Is_Default_On_Prod, 0)                                                         AS isDefaultOnProd,
                        pr.Signatory_Number                                                                        AS signatoryNumber,
                        COALESCE(pr.Is_Cfwt_Exempt, 0)                                                             AS isCfwtExempt,
                        IIF((ISNULL(cl.Ignore_Premium_Ot, 0) = 1 OR ISNULL(pr.Is_Ignore_Premium_Ot, 0) = 1), 1, 0) AS isIgnorePremiumOT,
                        COALESCE(pr.Report_Group_Id, cl.Report_Group_Id)                                           AS reportGroupId,
                        IIF((ISNULL(cl.Is_Pay_Sheet_Per_Timecard, 0) = 1 AND ISNULL(pr.Is_Pay_Sheet_Per_Timecard, 0) = 1),
                        1,
                        0)                                                                                         AS isPaySheetPerTimecard,
						pr.is_standard_time AS isStandardTime
                FROM
                        CapsPay.Cl_Client      cl
                    JOIN
                        CapsPay.Cl_Project     pr
                            ON pr.Client_Id = cl.Client_Id
                               AND pr.Is_Deleted = 0
                               AND pr.Is_Active = 1
                    JOIN
                        CapsPay.Cl_Client_Type ct
                            ON ct.Client_Type_Id = cl.Client_Type_Id
                WHERE
                        pr.Project_Id = @P_Project_Id
                        AND cl.Is_Deleted = 0
                        AND cl.Is_Active = 1;
            END;
        END TRY
        BEGIN CATCH
            DECLARE @ErrorMessage NVARCHAR(4000);
            DECLARE @ErrorSeverity INT;
            DECLARE @ErrorState INT;
            SET @ErrorMessage
                = CONCAT(
                            'Error occured in procedure ', ISNULL(ERROR_PROCEDURE(), 'no sproc'), ' at line number ',
                            ISNULL(ERROR_NUMBER(), '0'), ' and error message is ', ERROR_MESSAGE()
                        );
            SET @ErrorSeverity = ERROR_SEVERITY();
            SET @ErrorState = ERROR_STATE();
            RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
        END CATCH;
    END;