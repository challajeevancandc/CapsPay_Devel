SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_get_main_coordinator_office_id
    (
        @P_Client_Id INT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        BEGIN TRY
            BEGIN
                SELECT TOP 1 urs.Office_Id AS officeId 
                FROM CapsPay.Cl_Client_Coordinators AS coord
                INNER JOIN CapsPay.Sys_Security_User AS urs
                    ON urs.Security_User_Id = coord.Coordinator_User_Id
                WHERE coord.Client_Id = @P_Client_Id
                AND coord.Coordinator_Type = 'M'
                AND coord.Is_Deleted = 0
                AND urs.Is_Deleted = 0
                AND urs.Is_Active = 1
                ORDER BY coord.Coordinator_Id ASC;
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