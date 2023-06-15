SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_validate_user_access_for_eor_employee
     @P_Eor_Employee_Data VARCHAR(MAX),
    @P_Tab               VARCHAR(10)
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        DECLARE
            @Eor_Employee_Id INT,
            @Is_Valid        BIT         = 1;

 
        SELECT
            @Is_Valid AS isvalid;
    END;