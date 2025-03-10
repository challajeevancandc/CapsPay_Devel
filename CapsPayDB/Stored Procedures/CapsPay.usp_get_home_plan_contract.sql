SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE CapsPay.usp_get_home_plan_contract
    (
        @P_Eor_Employee_Id INT,
        @P_Union_Local_Id  INT
    )
AS
    BEGIN
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        SET NOCOUNT ON;

        DECLARE @isHomePlanContract BIT;

        SELECT
            @isHomePlanContract = 1
        WHERE
            EXISTS
            (
                SELECT
                    1
                FROM
                    CapsPay.vw_home_plan_contract_paid_employees ps
                WHERE
                    ps.Eor_Employee_Id = @P_Eor_Employee_Id
                    AND ps.Union_Local_Id = @P_Union_Local_Id
            );

        SELECT
            ISNULL(@isHomePlanContract, 0) AS isHomePlanContract;

    END;