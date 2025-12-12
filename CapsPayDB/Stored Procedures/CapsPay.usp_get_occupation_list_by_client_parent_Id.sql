SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_get_occupation_list_by_client_parent_Id
    (
        @P_Search_String    VARCHAR(100),
        @P_Client_Parent_Id INT,
        @P_Client_Id        INT,
        @P_Project_Id       INT,
        @P_Eor_Id           INT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        BEGIN TRY
            SET @P_Search_String = ISNULL(@P_Search_String, '');
            BEGIN;
                DROP TABLE IF EXISTS #projects;
                CREATE TABLE #projects
                    (
                        Project_Id INT
                    );

                DROP TABLE IF EXISTS #clients;
                CREATE TABLE #clients
                    (
                        Client_Id INT
                    );

                DROP TABLE IF EXISTS #clientcontracts;
                CREATE TABLE #clientcontracts
                    (
                        Contract_Id INT
                    );

                DROP TABLE IF EXISTS #projectcontracts;
                CREATE TABLE #projectcontracts
                    (
                        Contract_Id INT
                    );

                DROP TABLE IF EXISTS #projectunioncontracts;
                CREATE TABLE #projectunioncontracts
                    (
                        Union_Contract_Id INT
                    );

                DROP TABLE IF EXISTS #clientunioncontracts;
                CREATE TABLE #clientunioncontracts
                    (
                        Union_Contract_Id INT
                    );

                INSERT INTO #projects
                    (
                        Project_Id
                    )
                            SELECT  DISTINCT
                                    proj.Project_Id
                            FROM
                                    CapsPay.Cl_Project proj
                                JOIN
                                    CapsPay.Cl_Client  cl
                                        ON cl.Client_Id = proj.Client_Id
                                           AND cl.Is_Deleted = 0
                                           AND proj.Is_Deleted = 0
                                           AND
                                               (
                                                   @P_Project_Id IS NULL
                                                   OR proj.Project_Id = @P_Project_Id
                                               )
                                           AND
                                               (
                                                   @P_Client_Parent_Id IS NULL
                                                   OR cl.Client_Parent_Id = @P_Client_Parent_Id
                                               )
                                           AND
                                               (
                                                   @P_Client_Id IS NULL
                                                   OR cl.Client_Id = @P_Client_Id
                                               )
                            WHERE
                                    cl.Eor_Id = @P_Eor_Id
                                    AND proj.Is_Active = 1
                                    AND cl.Is_Active = 1;

                INSERT INTO #projectcontracts
                    (
                        Contract_Id
                    )
                            SELECT  DISTINCT
                                    projcont.Contract_Id
                            FROM
                                    #projects                   proj
                                JOIN
                                    CapsPay.Cl_Project_Contract projcont
                                        ON projcont.Project_Id = proj.Project_Id
                                           AND projcont.Is_Deleted = 0;
                INSERT INTO #clients
                    (
                        Client_Id
                    )
                            SELECT  DISTINCT
                                    cl.Client_Id
                            FROM
                                    CapsPay.Cl_Client  cl
                                JOIN
                                    CapsPay.Cl_Project proj
                                        ON proj.Client_Id = cl.Client_Id
                                           AND proj.Is_Deleted = 0
                                           AND
                                               (
                                                   @P_Client_Parent_Id IS NULL
                                                   OR cl.Client_Parent_Id = @P_Client_Parent_Id
                                               )
                                           AND
                                               (
                                                   @P_Client_Id IS NULL
                                                   OR cl.Client_Id = @P_Client_Id
                                               )
                                           AND
                                               (
                                                   @P_Project_Id IS NULL
                                                   OR proj.Project_Id = @P_Project_Id
                                               )
                            WHERE
                                    cl.Eor_Id = @P_Eor_Id
                                    AND cl.Is_Deleted = 0
                                    AND proj.Is_Deleted = 0
                                    AND proj.Is_Active = 1
                                    AND cl.Is_Active = 1;
                INSERT INTO #clientcontracts
                    (
                        Contract_Id
                    )
                            SELECT  DISTINCT
                                    clcont.Contract_Id
                            FROM
                                    #clients                   cl
                                JOIN
                                    CapsPay.Cl_Client_Contract clcont
                                        ON cl.Client_Id = clcont.Client_Id
                                           AND clcont.Is_Deleted = 0;
                INSERT INTO #clientunioncontracts
                    (
                        Union_Contract_Id
                    )
                            SELECT
                                    uncont.Union_Contract_Id
                            FROM
                                    #clientcontracts          clcont
                                JOIN
                                    CapsPay.Hg_Contract       cont
                                        ON cont.Contract_Id = clcont.Contract_Id
                                           AND cont.Is_Deleted = 0
                                           AND cont.Is_Active = 1
                                JOIN
                                    CapsPay.Hg_Union_Contract uncont
                                        ON uncont.Contract_Id = cont.Contract_Id
                                           AND uncont.Is_Deleted = 0;
                INSERT INTO #projectunioncontracts
                    (
                        Union_Contract_Id
                    )
                            SELECT
                                    uncont.Union_Contract_Id
                            FROM
                                    #projectcontracts         projcont
                                JOIN
                                    CapsPay.Hg_Contract       cont
                                        ON cont.Contract_Id = projcont.Contract_Id
                                           AND cont.Is_Deleted = 0
                                           AND cont.Is_Active = 1
                                JOIN
                                    CapsPay.Hg_Union_Contract uncont
                                        ON uncont.Contract_Id = cont.Contract_Id
                                           AND uncont.Is_Deleted = 0;
                WITH unioncontracts
                AS (   SELECT
                           Union_Contract_Id
                       FROM
                           #clientunioncontracts clcont
                       UNION ALL
                       SELECT
                           Union_Contract_Id
                       FROM
                           #projectunioncontracts projcont)
                SELECT  DISTINCT
                        occ.Occ_Code    AS occupationCode,
                        occ.Description AS OccupationDescription
                FROM
                        unioncontracts                 un
                    JOIN
                        CapsPay.Hg_Schedule            sched
                            ON sched.Union_Contract_Id = un.Union_Contract_Id
                               AND sched.Is_Deleted = 0
                    JOIN
                        CapsPay.Hg_Schedule_Occupation occ
                            ON occ.Schedule_Id = sched.Schedule_Id
                               AND occ.Is_Deleted = 0
                               AND occ.Is_Active = 1
                WHERE
                        (
                            @P_Search_String = ''
                            OR occ.Occ_Code LIKE @P_Search_String + '%'
                            OR occ.Description LIKE @P_Search_String + '%'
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