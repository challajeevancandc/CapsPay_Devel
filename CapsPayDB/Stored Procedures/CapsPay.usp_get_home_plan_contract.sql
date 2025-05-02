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
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        DECLARE @isHomePlanContract BIT;

        SELECT
            @isHomePlanContract = 1
        WHERE
            EXISTS
            (
                SELECT
                    1
                FROM
                    CapsPay.Home_Plan_Contract_Paid_Employees hpcpe
                WHERE
                    hpcpe.Eor_Employee_Id = @P_Eor_Employee_Id
                    AND hpcpe.Union_Local_Id = @P_Union_Local_Id
                    AND hpcpe.Is_Deleted = 0
            );

        SELECT
            ISNULL(@isHomePlanContract, 0) AS isHomePlanContract;

    END;