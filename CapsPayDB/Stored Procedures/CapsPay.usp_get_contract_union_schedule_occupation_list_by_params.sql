SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_get_contract_union_schedule_occupation_list_by_params
    (
         @P_Schedule_Code varchar(20),
        @P_Project_Id             INT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        BEGIN TRY
            BEGIN
                SELECT  DISTINCT
                        occ.Schedule_Occupation_Id AS occupationId,
                        occ.Occ_Code               AS occupationCode,
                        occ.Description            AS occupationDescription,
                        sc.Schedule_Id             AS scheduleId,
                        sc.Schedule_Code           AS scheduleCode,
                        sc.Description             AS scheduleDescription,
                        un.Union_Contract_Id       AS contractUnionId,
                        uni.Union_Id               AS unionId,
                        uni.Description            AS unionDescription,
                        cont.Contract_Id           AS contractId,
                        cont.Contract_Name         AS contractName,
                        cont.Description           AS contractDescription
                FROM
                        CapsPay.Hg_Schedule_Occupation occ
                    JOIN
                        CapsPay.Hg_Schedule            sc
                            ON sc.Schedule_Id = occ.Schedule_Id
                               AND sc.Is_Deleted = 0
                    JOIN
                        CapsPay.Hg_Union_Contract      un
                            ON un.Union_Contract_Id = sc.Union_Contract_Id
                               AND un.Is_Deleted = 0
                    JOIN
                        CapsPay.Ax_Union_Local         uni
                            ON uni.Union_Local_Id = un.Union_Local_Id
                               AND uni.Is_Deleted = 0
                    JOIN
                        CapsPay.Hg_Contract            cont
                            ON cont.Contract_Id = un.Contract_Id
                               AND cont.Is_Active = 1
                               AND cont.Is_Deleted = 0
                WHERE
                        occ.Is_Deleted = 0
                        AND occ.Is_Active = 1
                        AND occ.Occ_Code=@P_Schedule_Code
                        AND
                            (
                                EXISTS
                    (
                        SELECT
                                1
                        FROM
                                CapsPay.Cl_Project         proj
                            JOIN
                                CapsPay.Cl_Client_Contract clcont
                                    ON clcont.Client_Id = proj.Client_Id
                                       AND clcont.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Client          cl
                                    ON cl.Client_Id = clcont.Client_Id
                                       AND cl.Is_Deleted = 0
                        WHERE
                                proj.Project_Id = @P_Project_Id
                                AND proj.Is_Deleted = 0
                                AND cont.Contract_Id = clcont.Contract_Id
								AND proj.Is_Active = 1
                                AND cl.Is_Active = 1
                    )
                                OR EXISTS
                    (
                        SELECT
                                1
                        FROM
                                CapsPay.Cl_Project_Contract projcont
                            JOIN
                                CapsPay.Cl_Project          proj
                                    ON proj.Project_Id = projcont.Project_Id
                                       AND proj.Is_Deleted = 0
                            JOIN
                                CapsPay.Cl_Client           cl
                                    ON cl.Client_Id = proj.Client_Id
                                       AND cl.Is_Deleted = 0
                        WHERE
                                proj.Project_Id = @P_Project_Id
                                AND projcont.Is_Deleted = 0
                                AND cont.Contract_Id = projcont.Contract_Id
								AND proj.Is_Active = 1
                                AND cl.Is_Active = 1
                    )
                            );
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