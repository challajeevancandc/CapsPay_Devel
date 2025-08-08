SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_get_office_id
    (
        @P_Client_Id INT,
        @P_Email     VARCHAR(100)
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        BEGIN TRY
            BEGIN
                SELECT
                    urs.Office_Id AS officeId,
					urs.Security_User_Id AS userId,
                    urs.Email AS email,
					urs.Client_Id AS clientId,
					urs.Project_Id AS projectId
                FROM
                    CapsPay.Sys_Security_User urs
                WHERE
                    urs.Is_Deleted = 0
                    AND urs.Is_Active = 1
                    AND ISNULL(urs.Client_Id,0) = 0
                    AND
                        (
                            urs.Email = @P_Email
                            OR EXISTS
                    (
                        SELECT
                                1
                        FROM
                                CapsPay.Cl_Client_Coordinators coord
                            JOIN
                                CapsPay.Cl_Client              cl
                                    ON cl.Client_Id = coord.Client_Id
                                       AND cl.Is_Deleted = 0
                                       AND cl.Is_Active = 1
                        WHERE
                                coord.Client_Id = @P_Client_Id
                                AND coord.Is_Deleted = 0
                                AND coord.Coordinator_Type = 'M'
                                AND coord.Coordinator_User_Id = urs.Security_User_Id
                    )
                        )
					ORDER BY userId DESC;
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