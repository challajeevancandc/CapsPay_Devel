SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_copy_contract_work_locations]
    @P_Contract_Id INT,
    @P_User_Id INT
AS
    BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        BEGIN TRY
            IF @P_Contract_Id = 0
                OR @P_User_Id = 0
                RETURN;

            BEGIN TRANSACTION;

            INSERT  INTO Capspay.Hg_Contract_Work_Location
                    ( location_id,
                      contract_id,
                      is_deleted,
                      update_count,
                      updated_on,
                      updated_by
                    )
                    SELECT    DISTINCT
                            loc.location_id AS location_id,
                            @P_Contract_Id AS contract_id,
                            0 AS is_deleted,
                            0 AS update_count,
                            GETDATE() AS updated_on,
                            @P_User_Id AS updated_by
                    FROM    Capspay.Su_Location loc
                            LEFT JOIN Capspay.Hg_Contract_Work_Location cont_loc ON cont_loc.location_id = loc.location_id
                                                              AND cont_loc.is_deleted = 0
                                                              AND cont_loc.contract_id = @P_Contract_Id
                    WHERE   loc.is_deleted = 0
                            AND cont_loc.contract_work_location_id IS NULL
                            AND ( loc.Country = 'US' OR loc.Country = 'USA');

            COMMIT;
        END TRY

        BEGIN CATCH
            ROLLBACK;
        END CATCH;
    END; 

GO
