SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_get_project_special_rules
    (
        @P_Client_Id  INT,
        @P_Project_Id INT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        BEGIN TRY
            DECLARE @ClientId INT;

            IF @P_Project_Id IS NOT NULL
                BEGIN
                    SELECT
                        @ClientId = proj.Client_Id
                    FROM
                        CapsPay.Cl_Project proj
                    WHERE
                        proj.Project_Id = @P_Project_Id
                        AND Is_Deleted = 0;
                END;
            ELSE
                BEGIN
                    SET @ClientId = @P_Client_Id;
                END;

            DROP TABLE IF EXISTS #tempContracts;
            CREATE TABLE #tempContracts
                (
                    Contract_Id INT 
                );

            INSERT INTO #tempContracts
                (
                    Contract_Id
                )
                        SELECT DISTINCT
                               pc.Contract_Id
                        FROM
                               CapsPay.Cl_Project_Contract pc
                        WHERE
                               pc.Project_Id = @P_Project_Id
                               AND pc.Is_Deleted = 0;

            INSERT INTO #tempContracts
                (
                    Contract_Id
                )
                        SELECT  DISTINCT
                                cc.Contract_Id
                        FROM
                                CapsPay.Cl_Client_Contract cc
                            LEFT JOIN
                                #tempContracts             tc
                                    ON cc.Contract_Id = tc.Contract_Id
                        WHERE
                                cc.Client_Id = @ClientId
                                AND cc.Is_Deleted = 0;


            DROP TABLE IF EXISTS #tempRuleIds;
            CREATE TABLE #tempRuleIds
                (
                    Project_special_Rule_id INT PRIMARY KEY
                );

            INSERT INTO #tempRuleIds
                        SELECT  DISTINCT
                                r.Project_Special_Rule_Id
                        FROM
                                CapsPay.Hg_Ot_Rule_Assignment r
                            JOIN
                                #tempContracts                tc
                                    ON r.Contract_Id = tc.Contract_Id
                        WHERE
                                r.Is_Deleted = 0
								AND r.Project_Special_Rule_Id IS NOT NULL;

            INSERT INTO #tempRuleIds
                        SELECT  DISTINCT
                                r.Project_Special_Rule_Id
                        FROM
                                CapsPay.Hg_Meal_Penalty_Assignment r
                            JOIN
                                #tempContracts                     tc
                                    ON r.Contract_Id = tc.Contract_Id
                            LEFT JOIN
                                #tempRuleIds                       tr
                                    ON r.Project_Special_Rule_Id = tr.Project_special_Rule_id
                        WHERE
                                r.Is_Deleted = 0
                                AND r.Project_Special_Rule_Id IS NOT NULL
								AND isnull(tr.Project_Special_Rule_Id,0) != isnull(r.Project_Special_Rule_Id,0);

            INSERT INTO #tempRuleIds
                        SELECT  DISTINCT
                                r.Project_Special_Rule_Id
                        FROM
                                CapsPay.Hg_Consec_Day_Rule_Assignment r
                            JOIN
                                #tempContracts                        tc
                                    ON r.Contract_Id = tc.Contract_Id
                            LEFT JOIN
                                #tempRuleIds                          tr
                                    ON r.Project_Special_Rule_Id = tr.Project_special_Rule_id
                        WHERE
                                r.Is_Deleted = 0
                                AND r.Project_Special_Rule_Id IS NOT NULL
								AND isnull(tr.Project_Special_Rule_Id,0) != isnull(r.Project_Special_Rule_Id,0);

            INSERT INTO #tempRuleIds
                        SELECT  DISTINCT
                                r.Project_Special_Rule_Id
                        FROM
                                CapsPay.Hg_Night_Premium_Assignment r
                            JOIN
                                #tempContracts                      tc
                                    ON r.Contract_Id = tc.Contract_Id
                            LEFT JOIN
                                #tempRuleIds                        tr
                                    ON r.Project_Special_Rule_Id = tr.Project_special_Rule_id
                        WHERE
                                r.Is_Deleted = 0
                                AND r.Project_Special_Rule_Id IS NOT NULL
								AND isnull(tr.Project_Special_Rule_Id,0) != isnull(r.Project_Special_Rule_Id,0);

            INSERT INTO #tempRuleIds
                        SELECT  DISTINCT
                                r.Project_Special_Rule_Id
                        FROM
                                CapsPay.Fr_Fringe_Rule_Assignment r
                            JOIN
                                #tempContracts                    tc
                                    ON r.Contract_Id = tc.Contract_Id
                            LEFT JOIN
                                #tempRuleIds                      tr
                                    ON r.Project_Special_Rule_Id = tr.Project_special_Rule_id
                        WHERE
                                r.Is_Deleted = 0
                                AND r.Project_Special_Rule_Id IS NOT NULL
								AND isnull(tr.Project_Special_Rule_Id,0) != isnull(r.Project_Special_Rule_Id,0);

            INSERT INTO #tempRuleIds
                        SELECT  DISTINCT
                                r.Project_Special_Rule_Id
                        FROM
                                CapsPay.Hg_Change_Of_Day_Rule_Assignment r
                            JOIN
                                #tempContracts                           tc
                                    ON r.Contract_Id = tc.Contract_Id
                            LEFT JOIN
                                #tempRuleIds                             tr
                                    ON r.Project_Special_Rule_Id = tr.Project_special_Rule_id
                        WHERE
                                r.Is_Deleted = 0
                                AND r.Project_Special_Rule_Id IS NOT NULL
								AND isnull(tr.Project_Special_Rule_Id,0) != isnull(r.Project_Special_Rule_Id,0);

            INSERT INTO #tempRuleIds
                        SELECT  DISTINCT
                                r.Project_Special_Rule_Id
                        FROM
                                CapsPay.Hg_Prod_Fee_Assignment r
                            JOIN
                                #tempContracts                 tc
                                    ON r.Contract_Id = tc.Contract_Id
                            LEFT JOIN
                                #tempRuleIds                   tr
                                    ON r.Project_Special_Rule_Id = tr.Project_special_Rule_id
                        WHERE
                                r.Is_Deleted = 0
                                AND r.Project_Special_Rule_Id IS NOT NULL
								AND isnull(tr.Project_Special_Rule_Id,0) != isnull(r.Project_Special_Rule_Id,0);


            DROP TABLE IF EXISTS #tempRuleNames;
            CREATE TABLE #tempRuleNames
                (
                    project_special_rule NVARCHAR(255) PRIMARY KEY
                );

            INSERT INTO #tempRuleNames
                        SELECT  DISTINCT
                                r.Project_Special_Rule
                        FROM
                                CapsPay.Hg_Rest_Violation_Rule_Assignment r
                            JOIN
                                #tempContracts                            tc
                                    ON r.Contract_Id = tc.Contract_Id
                        WHERE
                                ISNULL(r.Project_Special_Rule, '') != ''
                                AND r.Is_Deleted = 0;


            SELECT
                    t1.Project_Special_Rule_Id          AS lookupId,
                    'PROJECT-SPECIAL-RULE'              AS lookupName,
                    t1.Project_Special_Rule             AS value,
                    t1.Project_Special_Rule_Description AS description,
                    t1.Is_Deleted                       AS deleted,
                    t1.Update_Count                     AS updateCount,
                    t1.Updated_By                       AS updateUser
            FROM
                    CapsPay.Cl_Project_Special_Rule t1
                LEFT JOIN
                    #tempRuleIds                    ids
                        ON t1.Project_Special_Rule_Id = ids.Project_special_Rule_id
                LEFT JOIN
                    #tempRuleNames                  names
                        ON t1.Project_Special_Rule = names.project_special_rule
            WHERE
                    t1.Is_Deleted = 0
                    AND
                        (
                            ids.Project_special_Rule_id IS NOT NULL
                            OR names.project_special_rule IS NOT NULL
                        )
            ORDER BY
                    t1.Project_Special_Rule;

        END TRY
        BEGIN CATCH
            DECLARE @ErrorMessage NVARCHAR(4000);
            DECLARE @ErrorSeverity INT;
            DECLARE @ErrorState INT;

            SET @ErrorMessage
                = CONCAT(
                            'Error occurred in procedure ', ISNULL(ERROR_PROCEDURE(), 'no sproc'), ' at line number ',
                            ISNULL(ERROR_LINE(), 0), ' and error message is ', ERROR_MESSAGE()
                        );
            SET @ErrorSeverity = ERROR_SEVERITY();
            SET @ErrorState = ERROR_STATE();

            RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
        END CATCH;
    END;