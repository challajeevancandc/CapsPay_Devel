SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE PROCEDURE CapsPay.usp_validate_client_am_customer_num
    @P_Am_Customer_Num VARCHAR(15),
    @cl_client_id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRAN ISOLATION LEVEL READ UNCOMMITTED;

    IF NOT EXISTS
    (
        SELECT 1
        FROM CapsPay.Cl_Client
        WHERE Is_Deleted = 0
              AND
              (
                  Am_Customer_Num = @P_Am_Customer_Num
                 -- OR Client_Id = @cl_client_id
              )
              --AND Is_Active = 1
    )
    BEGIN
        SELECT 1;

        RETURN;
    END;

    IF NOT EXISTS
    (
        SELECT 1
        FROM CapsPay.Cl_Client cl WITH (NOLOCK)
        WHERE cl.Am_Customer_Num = @P_Am_Customer_Num
              AND cl.Is_Deleted = 0
              --AND cl.Is_Active = 1
              AND EXISTS
        (
            SELECT 1
            FROM CapsPay.Cl_Client cl1
            WHERE cl1.Client_Id = @cl_client_id
                  AND cl.Client_Id = cl1.Client_Id
                  AND cl1.Is_Deleted = 0
        )
    )
    BEGIN

        SELECT 0;
        --RETURN;
    END;

    ELSE
    BEGIN

        SELECT 1;
        RETURN;
    END;
END;



