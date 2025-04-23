SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_get_location_list_By_Params
    (
        @P_Search_String VARCHAR(100),
        @P_Eor_Id        BIT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        BEGIN TRY
            SET @P_Search_String = ISNULL(@P_Search_String, '');



            SELECT  DISTINCT
                    loc.Loc_Code,
                    zip.Zip_Code
            FROM
                    CapsPay.Su_Location        loc
                JOIN
                    CapsPay.Zip_Codes_Location ziploc
                        ON ziploc.Location_Id = loc.Location_Id
                           AND ziploc.Is_Deleted = 0
                JOIN
                    CapsPay.Zip_Codes          zip
                        ON zip.Zip_Code_Id = ziploc.Zip_Code_Id
                           AND zip.Is_Deleted = 0
            WHERE
                    loc.Is_Deleted = 0
                    AND
                        (
                            @P_Search_String = ''
                            OR zip.Zip_Code LIKE @P_Search_String + '%'
                            OR loc.Loc_Code LIKE @P_Search_String + '%'
                        )
                    AND EXISTS
                (
                    SELECT
                            1
                    FROM
                            CapsPay.Cl_Client           cl
                        JOIN
                            CapsPay.Cl_Project          proj
                                ON proj.Client_Id = cl.Client_Id
                                   AND proj.Is_Deleted = 0
                                   AND proj.Is_Active = 1
                        JOIN
                            CapsPay.Cl_Project_Location projloc
                                ON projloc.Project_Id = proj.Project_Id
                                   AND projloc.Is_Deleted = 0
                    WHERE
                            (
                                ISNULL(@P_Eor_Id, 0) = 0
                                OR cl.Eor_Id = @P_Eor_Id
                            )
                            AND cl.Is_Deleted = 0
                            AND cl.Is_Active = 1
                            AND projloc.Location_Id = loc.Location_Id
                )
            ORDER BY
                    loc.Loc_Code;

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