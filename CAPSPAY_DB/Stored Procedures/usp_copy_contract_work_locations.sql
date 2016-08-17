SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_copy_contract_work_locations]
    @P_Contract_Id INT,
    @P_User_Id INT
AS
    BEGIN
        BEGIN TRY
            IF @P_Contract_Id = 0
                OR @P_User_Id = 0
                RETURN;

            BEGIN TRANSACTION;

            INSERT  INTO CapsPay.Hg_Contract_Work_Location
                    ( Location_Id,
                      Contract_Id,
                      Is_Deleted,
                      Update_Count,
                      Updated_On,
                      Updated_By
                    )
                    SELECT DISTINCT
                            loc.Location_Id AS Location_Id,
                            @P_Contract_Id AS Contract_Id,
                            0 AS Is_Deleted,
                            0 AS update_count,
                            GETDATE() AS Updated_On,
                            @P_User_Id AS Updated_By
                    FROM    CapsPay.Su_Location loc
                    WHERE   loc.Is_Deleted = 0
                            AND loc.Location_Id NOT  IN (
                            SELECT  con.Location_Id
                            FROM    CapsPay.Hg_Contract_Work_Location con
                            WHERE   con.Is_Deleted = 0
                                    AND con.Contract_Id = @P_Contract_Id );


            COMMIT;
        END TRY

        BEGIN CATCH
            ROLLBACK;
        END CATCH;
    END;

GO
