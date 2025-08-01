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
                DROP TABLE IF EXISTS #ClientsList;
                CREATE TABLE #ClientsList
                    (
                        Client_Id INT
                    );
                INSERT INTO #ClientsList
                            SELECT  DISTINCT
                                    cl.Client_Id
                            FROM
                                    CapsPay.Cl_Client cl
                                LEFT JOIN
                                    CapsPay.Cl_Client pcl
                                        ON pcl.Client_Id = cl.Client_Parent_Id
                                           AND pcl.Is_Deleted = 0
                                           AND pcl.Is_Active = 1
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
                                        );
                DROP TABLE IF EXISTS #ProjectsList;
                CREATE TABLE #ProjectsList
                    (
                        Client_Id  INT,
                        Project_Id INT
                    );
                INSERT INTO #ProjectsList
                            SELECT  DISTINCT
                                    proj.Client_Id,
                                    proj.Project_Id
                            FROM
                                    CapsPay.Cl_Project proj
                                INNER JOIN
                                    #ClientsList       cl
                                        ON cl.Client_Id = proj.Client_Id
                            WHERE
                                    proj.Is_Deleted = 0
                                    AND proj.Is_Active = 1;
                DROP TABLE IF EXISTS #ClientContracts;
                CREATE TABLE #ClientContracts
                    (
                        Contract_Id INT
                    );
                INSERT INTO #ClientContracts
                            SELECT  DISTINCT
                                    cont.Contract_Id
                            FROM
                                    CapsPay.Cl_Client_Contract cont
                                INNER JOIN
                                    #ClientsList               cl
                                        ON cl.Client_Id = cont.Client_Id
                            WHERE
                                    cont.Is_Deleted = 0;
                DROP TABLE IF EXISTS #ProjectContracts;
                CREATE TABLE #ProjectContracts
                    (
                        Contract_Id INT
                    );
                INSERT INTO #ProjectContracts
                            SELECT  DISTINCT
                                    cont.Contract_Id
                            FROM
                                    CapsPay.Cl_Project_Contract cont
                                INNER JOIN
                                    #ProjectsList               p
                                        ON p.Project_Id = cont.Project_Id
                            WHERE
                                    cont.Is_Deleted = 0;
                DROP TABLE IF EXISTS #DistinctContracts;
                CREATE TABLE #DistinctContracts
                    (
                        Contract_Id INT
                    );
                INSERT INTO #DistinctContracts
                            SELECT
                                Contract_Id
                            FROM
                                #ClientContracts
                            UNION
                            SELECT
                                Contract_Id
                            FROM
                                #ProjectContracts;
                DROP TABLE IF EXISTS #ProjectLocationList;
                CREATE TABLE #ProjectLocationList
                    (
                        Location_Id INT
                    );
                INSERT INTO #ProjectLocationList
                            SELECT  DISTINCT
                                    pl.Location_Id
                            FROM
                                    CapsPay.Cl_Project_Location pl
                                INNER JOIN
                                    #ProjectsList               p
                                        ON p.Project_Id = pl.Project_Id
                            WHERE
                                    pl.Is_Deleted = 0;
                SELECT  DISTINCT
                        loc.Loc_Code
                FROM
                        #DistinctContracts                dc
                    INNER JOIN
                        CapsPay.Hg_Contract_Work_Location cwl
                            ON cwl.Contract_Id = dc.Contract_Id
                               AND cwl.Is_Deleted = 0
                    INNER JOIN
                        CapsPay.Su_Location               loc
                            ON loc.Location_Id = cwl.Location_Id
                               AND loc.Is_Deleted = 0
                WHERE
                        (
                            @P_Search_String = ''
                            OR loc.Loc_Code LIKE @P_Search_String + '%'
                        )
                        AND EXISTS
                    (
                        SELECT
                            1
                        FROM
                            #ProjectLocationList pl
                        WHERE
                            pl.Location_Id = loc.Location_Id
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

 