SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_copy_contract_Hire_locations]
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

            INSERT  INTO CapsPay.Hg_Contract_Hire_Location
                    ( Hire_Location_Id,
                      Contract_Id,
                      Is_Deleted,
                      Update_Count,
                      Updated_On,
                      Updated_By
                    )
                    SELECT DISTINCT
                            loc.Hire_Location_Id AS Hire_Location_Id,
                            @P_Contract_Id AS Contract_Id,
                            0 AS Is_Deleted,
                            0 AS update_count,
                            GETDATE() AS Updated_On,
                            @P_User_Id AS Updated_By
                    FROM    CapsPay.Su_Hire_Location loc
                            LEFT JOIN Capspay.Hg_Contract_Hire_Location cont_loc ON cont_loc.Hire_Location_Id = loc.Hire_Location_Id
                                                              AND cont_loc.is_deleted = 0
                                                              AND cont_loc.contract_id = @P_Contract_Id
                    WHERE   loc.Is_Deleted = 0
                            AND cont_loc.Contract_Hire_Location_Id IS NULL;
                         
                           
            COMMIT;
        END TRY

        BEGIN CATCH
            ROLLBACK;
        END CATCH;
    END;

GO
