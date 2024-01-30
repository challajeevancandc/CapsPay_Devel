SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE CapsPay.usp_get_client_coi_expire_emails
    @P_Timecard_Header_Id BIGINT,
    @P_Batch_Id BIGINT,
    @P_Coi_number INT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN TRY
        SELECT cl.Client_Name AS clientname,
               proj.Proj_Name AS projectname,
               CONCAT(prod.Product_Line, ' - ', prod.Description) AS productlineid,
               thi.Org_Type AS clientorgid,
               cl.Created_On AS createdon,
               ig.Pay_Date AS last_crew_invoice_date,
               pb.Batch_Id AS batchid,
               pb.Batch_Type AS batchtype,
               pb.Batch_Description AS BatchDescription,
               pb.Work_Start_Date AS WorkStartDate,
               IIF(coi.Is_GL_Expiration = 1, CONCAT(coi.GL_Expiration_Start_Date, ' - ', coi.GL_Expiration_Date), NULL) AS GLExpirationDate,
               IIF(coi.Is_Auto_Expiration = 1,
                   CONCAT(coi.Auto_Expiration_Start_Date, ' - ', coi.Auto_Expiration_Date),
                   NULL) AS AutoExpirationDate,
               IIF(coi.Is_Umbrella_Expiration = 1,
                   CONCAT(coi.Umbrella_Expiration_Start_Date, ' - ', coi.Umbrella_Expiration_Date),
                   NULL) AS UmbrellaExpirationDate,
               IIF(coi.Is_WComp_Expiration = 1,
                   CONCAT(coi.WComp_Expiration_Start_Date, ' - ', coi.WComp_Expiration_End_Date),
                   NULL) AS WCompExpirationDate,
               coi.Policy_Holder_Broker AS PolicyHolderBroker,
               CONCAT(clb.Contact_First_Name, ' ', clb.Contact_Last_Name, ' ', clb.Email) AS client_billing_contact,
               clpro.Client_Contacts AS ClientProtocolId
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
            JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Id = pb.Invoice_Id
                   AND inv.Is_Deleted = 0
            JOIN CapsPay.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                   AND ig.Is_Deleted = 0
            JOIN CapsPay.Cl_Project proj
                ON proj.Project_Id = pb.Project_Id
                   AND proj.Is_Deleted = 0
            JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = proj.Client_Id
                   AND cl.Is_Deleted = 0
            JOIN CapsPay.Ax_Product_Line prod
                ON prod.Product_Line_Id = cl.Product_Line_Id
                   AND prod.Is_Deleted = 0
            JOIN CapsPay.Cl_Client_Coi coi
                ON coi.Client_Id = cl.Client_Id
                   AND coi.Is_Deleted = 0
            LEFT JOIN CapsPay.Cl_Client_Billing_Contact clb
                ON clb.Client_Billing_Contact_Id = proj.Client_Billing_Contact_Id
                   AND clb.Is_Deleted = 0
            JOIN CapsPay.Cl_Client_Protocol clpro
                ON clpro.Client_Id = cl.Client_Id
                   AND clpro.Is_Deleted = 0
            LEFT JOIN CapsPay.Aa_Tca_Hierarchy thi
                ON thi.cc_prodco = cl.CC_ProdCo
        WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
              AND tch.Batch_Id = @P_Batch_Id;
    --AND coi.Client_Coi_Id=@P_Coi_number;

    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;
GO

