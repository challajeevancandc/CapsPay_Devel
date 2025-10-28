SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_get_client_details_by_client_Id @P_Client_Id INT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    SELECT DISTINCT
        cl.client_id AS clientId,
        cl.client_name AS clientName,
        cl.Am_Customer_Num AS clientNumber,
        cl.Is_Deleted AS isDeleted,
        clt.client_type AS clientType,
        cl.Client_Parent_Id AS clientParentId,
		cl.pay_period_sow AS payPeriod,
        cl.eor_id AS eorId
    FROM CapsPay.Cl_Client cl
        JOIN CapsPay.Cl_Client_Type clt
        ON clt.Client_Type_Id = cl.Client_Type_Id
            AND clt.Is_Deleted = 0
    WHERE (cl.Client_Id = @P_Client_Id 
                OR cl.Client_Parent_Id = @P_Client_Id);
END;