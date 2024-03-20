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
        DROP TABLE IF EXISTS #tmpkeys;
        DROP TABLE IF EXISTS #tmp_coidetails;
        DROP TABLE IF EXISTS #tmp_countclientid;
        SELECT tch.Timecard_Header_Id,
               cl.Client_Id,
               cl.Client_Name AS clientName,
               cl.Product_Line_Id,
               proj.Proj_Name AS projectName,
               pb.Batch_Id AS batchid,
               pb.Batch_Type AS batchtype,
               pb.Batch_Description AS batchDescription,
               cl.Created_On AS createdon,
               CONCAT(
                         FORMAT(coi.GL_Expiration_Start_Date, 'MM/dd/yyyy'),
                         ' - ',
                         FORMAT(coi.GL_Expiration_Date, 'MM/dd/yyyy')
                     ) AS gLExpirationDates,
               CONCAT(
                         FORMAT(coi.Auto_Expiration_Start_Date, 'MM/dd/yyyy'),
                         ' - ',
                         FORMAT(coi.Auto_Expiration_Date, 'MM/dd/yyyy')
                     ) AS autoExpirationDates,
               CONCAT(
                         FORMAT(coi.Umbrella_Expiration_Start_Date, 'MM/dd/yyyy'),
                         ' - ',
                         FORMAT(coi.Umbrella_Expiration_Date, 'MM/dd/yyyy')
                     ) AS umbrellaExpirationDates,
               CONCAT(
                         FORMAT(coi.WComp_Expiration_Start_Date, 'MM/dd/yyyy'),
                         ' - ',
                         FORMAT(coi.WComp_Expiration_End_Date, 'MM/dd/yyyy')
                     ) AS wCompExpirationDates,
               ISNULL(coi.Policy_Holder_Broker, '') AS policyHolderBroker,
               cl.CC_ProdCo
        INTO #tmpkeys
        FROM CapsPay.Tc_Timecard_Header tch
            JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
            JOIN CapsPay.Cl_Project proj
                ON proj.Project_Id = pb.Project_Id
                   AND proj.Is_Deleted = 0
            JOIN CapsPay.Cl_Client cl
                ON cl.Client_Id = proj.Client_Id
                   AND cl.Is_Deleted = 0
            JOIN CapsPay.Cl_Client_Coi coi
                ON coi.Client_Id = cl.Client_Id
                   AND coi.Is_Deleted = 0
        WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
              AND pb.Batch_Id = @P_Batch_Id
              AND tch.Is_Deleted = 0
              AND tch.COI_Expire_Email_sent_on IS NULL;

        SELECT Client_Id,
               COUNT(Client_Id) AS count_Client_Id
        INTO #tmp_countclientid
        FROM #tmpkeys
        GROUP BY Client_Id;

        SELECT DISTINCT
               clientName,
               projectName,
               CONCAT(prod.Product_Line, ' - ', prod.Description) AS productLine,
               ISNULL(thi.Org_Type, '') AS clientorgid,
               createdon,
               (
                   SELECT FORMAT(MAX(ig.Pay_Date), 'MM/dd/yyyy')
                   FROM CapsPay.Cl_Client cli
                       JOIN CapsPay.Pr_Invoice_Group ig
                           ON ig.Client_Id = cli.Client_Id
                              AND ig.Is_Deleted = 0
                       JOIN CapsPay.Pr_Invoice inv
                           ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                              AND inv.Is_Deleted = 0
                       JOIN CapsPay.Pa_Batch pbb
                           ON pbb.Invoice_Id = inv.Invoice_Id
                              AND pbb.Is_Deleted = 0
                   WHERE cli.Client_Id = keys.Client_Id
                         AND ig.Is_Sent_To_Accounting = 1
                         AND pbb.Batch_Type IN ( 'Actors', 'Crew', 'Extras', 'PensionOnly' )
               ) AS lastCrewInvoiceDate,
               batchid,
               batchtype,
               batchDescription,
               (
                   SELECT CONCAT(
                                    FORMAT(MIN(tcg.Work_Start_Date), 'MM/dd/yyyy'),
                                    '  ',
                                    '-',
                                    '  ',
                                    FORMAT(MAX(tcg.Work_End_Date), 'MM/dd/yyyy')
                                )
                   FROM CapsPay.Tc_Timecard_Gross tcg
				   JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id AND tch.Is_Deleted=0
                   WHERE tcg.Is_Deleted = 0
                         AND tch.Batch_Id = keys.batchid
               ) AS workStartDate,
               IIF(num.count_Client_Id = 1, gLExpirationDates, '') AS gLExpirationDates,
               IIF(num.count_Client_Id = 1, autoExpirationDates, '') AS autoExpirationDates,
               IIF(num.count_Client_Id = 1, umbrellaExpirationDates, '') AS umbrellaExpirationDates,
               IIF(num.count_Client_Id = 1, wCompExpirationDates, '') AS wCompExpirationDates,
               IIF(num.count_Client_Id = 1, policyHolderBroker, '') AS policyHolderBroker,
               CONCAT(clb.Contact_First_Name, ' ', clb.Contact_Last_Name) AS clientBillingContact,
               ISNULL(clb.Email, '') AS clientBillingContactEmail,
               ISNULL(clpro.Client_Contacts, '') AS clientProtocols
        FROM #tmpkeys keys
            JOIN #tmp_countclientid num
                ON num.Client_Id = keys.Client_Id
            LEFT JOIN CapsPay.Ax_Product_Line prod
                ON prod.Product_Line_Id = keys.Product_Line_Id
                   AND prod.Is_Deleted = 0
            LEFT JOIN CapsPay.Cl_Client_Billing_Contact clb
                ON clb.Client_Id = keys.Client_Id
                   AND clb.Is_Deleted = 0
                   AND clb.Addr_Type = 'P'
            LEFT JOIN CapsPay.Cl_Client_Protocol clpro
                ON clpro.Client_Id = keys.Client_Id
                   AND clpro.Is_Deleted = 0
            LEFT JOIN CapsPay.Aa_Tca_Hierarchy thi
                ON thi.cc_prodco = keys.CC_ProdCo
                   AND thi.Is_Deleted = 0;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;
GO

