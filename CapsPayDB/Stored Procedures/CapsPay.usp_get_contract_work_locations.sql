SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_get_contract_work_locations
    (
        @P_Parent_Client_Id INT,
        @P_Client_Id        INT,
        @P_Search_String    VARCHAR(100),
        @P_Eor_Id           INT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        BEGIN TRY
            BEGIN
                SET @P_Search_String = ISNULL(@P_Search_String, '');

                WITH clientsList
                AS (   SELECT  DISTINCT
                               cl.Client_Id
                       FROM
                               CapsPay.Cl_Client cl
                           LEFT JOIN
                               CapsPay.Cl_Client pcl
                                   ON pcl.Client_Id = cl.Client_Parent_Id
                                      AND pcl.Is_Deleted = 0
                                      AND pcl.Is_Active = 1
                       --AND pcl.Eor_Id = @P_Eor_Id
                       WHERE
                               cl.Is_Deleted = 0
                               AND cl.Is_Active = 1
                               AND cl.Eor_Id = @P_Eor_Id
                               AND
                                   (
                                       @P_Parent_Client_Id IS NULL
                                       OR pcl.Client_Id = @P_Parent_Client_Id
                                   )
                               AND
                                   (
                                       @P_Client_Id IS NULL
                                       OR cl.Client_Id = @P_Client_Id
                                   )),
                     projectsList
                AS (   SELECT  DISTINCT
                               cl.Client_Id,
                               proj.Project_Id
                       FROM
                               clientsList        cl
                           JOIN
                               CapsPay.Cl_Project proj
                                   ON proj.Client_Id = cl.Client_Id
                                      AND proj.Is_Deleted = 0
                                      AND proj.Is_Active = 1),
                     clientContracts
                AS (   SELECT
                               clcont.Contract_Id
                       FROM
                               clientsList                cl
                           JOIN
                               CapsPay.Cl_Client_Contract clcont
                                   ON clcont.Client_Id = cl.Client_Id
                                      AND clcont.Is_Deleted = 0),
                     projectContracts
                AS (   SELECT
                               clcont.Contract_Id
                       FROM
                               projectsList                cl
                           JOIN
                               CapsPay.Cl_Project_Contract clcont
                                   ON clcont.Project_Id = cl.Project_Id
                                      AND clcont.Is_Deleted = 0),
                     distinctContracts
                AS (   SELECT
                           clientContracts.Contract_Id
                       FROM
                           clientContracts
                       UNION
                       SELECT
                           projectContracts.Contract_Id
                       FROM
                           projectContracts),
                     projectlocationlist
                AS (   SELECT  DISTINCT
                               projloc.Location_Id
                       FROM
                               projectsList                proj
                           JOIN
                               CapsPay.Cl_Project_Location projloc
                                   ON projloc.Project_Id = proj.Project_Id
                                      AND projloc.Is_Deleted = 0)
                --SELECT * FROM distinctContracts

                SELECT  DISTINCT
                        loc.Loc_Code
                FROM
                        distinctContracts                 cont
                    JOIN
                        CapsPay.Hg_Contract_Work_Location contwork
                            ON contwork.Contract_Id = cont.Contract_Id
                               AND contwork.Is_Deleted = 0
                    JOIN
                        CapsPay.Su_Location               loc
                            ON loc.Location_Id = contwork.Location_Id
                               AND loc.Is_Deleted = 0
                WHERE
                        (
                            @P_Search_String IS NULL
                            OR loc.Loc_Code LIKE @P_Search_String + '%'
                        )
                        AND EXISTS
                    (
                        SELECT
                            1
                        FROM
                            projectlocationlist projloc
                        WHERE
                            projloc.Location_Id = loc.Location_Id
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