SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_get_occupation_list_by_params
    (
        @P_Search_String VARCHAR(100),
        @P_Eor_Id        BIT,
        @P_Project_Id    INT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        BEGIN TRY
            SET @P_Search_String = ISNULL(@P_Search_String, '');
            IF (ISNULL(@P_Eor_Id, 0) != 0)
                BEGIN
                    SELECT  DISTINCT
                            occ.Schedule_Occupation_Id AS scheduleOccupationId,
                            occ.Occ_Code               AS occupationCode,
                            occ.Description            AS OccupationDescription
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
                            CapsPay.Hg_Contract            cont
                                ON cont.Contract_Id = un.Contract_Id
                                   AND cont.Is_Active = 1
                                   AND cont.Is_Deleted = 0
                    WHERE
                            occ.Is_Deleted = 0
                            AND occ.Is_Active = 1
                            AND
                                (
                                    @P_Search_String = ''
                                    OR occ.Occ_Code LIKE @P_Search_String + '%'
                                    OR occ.Description LIKE @P_Search_String + '%'
                                )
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
                                    (
                                        @P_Eor_Id IS NULL
                                        OR cl.Eor_Id = @P_Eor_Id
                                    )
                                    AND proj.Is_Deleted = 0
                                    AND cont.Contract_Id = clcont.Contract_Id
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
                                    (
                                        @P_Eor_Id IS NULL
                                        OR cl.Eor_Id = @P_Eor_Id
                                    )
                                    AND projcont.Is_Deleted = 0
                                    AND cont.Contract_Id = projcont.Contract_Id
                        )
                                );
                END;
            ELSE
                BEGIN
                    SELECT  DISTINCT
                            occ.Schedule_Occupation_Id AS scheduleOccupationId,
                            occ.Occ_Code               AS occupationCode,
                            occ.Description            AS OccupationDescription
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
                            CapsPay.Hg_Contract            cont
                                ON cont.Contract_Id = un.Contract_Id
                                   AND cont.Is_Active = 1
                                   AND cont.Is_Deleted = 0
                    WHERE
                            occ.Is_Deleted = 0
                            AND occ.Is_Active = 1
                            AND
                                (
                                    @P_Search_String = ''
                                    OR occ.Occ_Code LIKE @P_Search_String + '%'
                                    OR occ.Description LIKE @P_Search_String + '%'
                                )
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
                                    AND clcont.Contract_Id = cont.Contract_Id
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
                                    projcont.Project_Id = @P_Project_Id
                                    AND projcont.Is_Deleted = 0
                                    AND projcont.Contract_Id = cont.Contract_Id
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