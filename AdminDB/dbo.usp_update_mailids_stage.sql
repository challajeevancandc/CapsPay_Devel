USE AdminDB;
GO
CREATE PROCEDURE [dbo].[usp_update_mailids_stage]
AS
SET NOCOUNT ON;

BEGIN

    ---scrubbing email related tables---  
    UPDATE sig
    SET sig.Email = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.CapsPay.Aa_Signatory sig
    WHERE ISNULL(sig.Email, '') != ''
          AND ISNULL(sig.Email, '')NOT LIKE '%capspayroll.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%castandcrew.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%theteamcompanies.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%mediaservices.com%';

    UPDATE sig
    SET sig.Email = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.CapsPay.Ax_Agent sig
    WHERE ISNULL(sig.Email, '') != ''
          AND ISNULL(sig.Email, '')NOT LIKE '%capspayroll.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%castandcrew.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%theteamcompanies.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%mediaservices.com%';


    UPDATE sig
    SET sig.Email = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.CapsPay.Ax_Union_Local sig
    WHERE ISNULL(sig.Email, '') != ''
          AND ISNULL(sig.Email, '')NOT LIKE '%capspayroll.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%castandcrew.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%theteamcompanies.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%mediaservices.com%';

    UPDATE sig
    SET sig.Email = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.CapsPay.Cc_Benefit_Group sig
    WHERE ISNULL(sig.Email, '') != ''
          AND ISNULL(sig.Email, '')NOT LIKE '%capspayroll.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%castandcrew.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%theteamcompanies.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%mediaservices.com%';

    UPDATE sig
    SET sig.Client_Coordinator_Email = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.CapsPay.Cl_Client sig
    WHERE ISNULL(sig.Client_Coordinator_Email, '') != ''
          AND ISNULL(sig.Client_Coordinator_Email, '')NOT LIKE '%capspayroll.com%'
          AND ISNULL(sig.Client_Coordinator_Email, '')NOT LIKE '%castandcrew.com%'
          AND ISNULL(sig.Client_Coordinator_Email, '')NOT LIKE '%theteamcompanies.com%'
          AND ISNULL(sig.Client_Coordinator_Email, '')NOT LIKE '%mediaservices.com%';


    UPDATE sig
    SET sig.Email = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.CapsPay.Cl_Client_Billing_Contact sig
    WHERE ISNULL(sig.Email, '') != ''
          AND ISNULL(sig.Email, '')NOT LIKE '%capspayroll.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%castandcrew.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%theteamcompanies.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%mediaservices.com%';

    UPDATE sig
    SET sig.Client_Coordinator_Email = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.CapsPay.Cl_Client_History sig
    WHERE ISNULL(sig.Client_Coordinator_Email, '') != ''
          AND ISNULL(sig.Client_Coordinator_Email, '')NOT LIKE '%capspayroll.com%'
          AND ISNULL(sig.Client_Coordinator_Email, '')NOT LIKE '%castandcrew.com%'
          AND ISNULL(sig.Client_Coordinator_Email, '')NOT LIKE '%theteamcompanies.com%'
          AND ISNULL(sig.Client_Coordinator_Email, '')NOT LIKE '%mediaservices.com%';


    UPDATE sig
    SET sig.Contact_Email = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.CapsPay.Cl_Project sig
    WHERE ISNULL(sig.Contact_Email, '') != ''
          AND ISNULL(sig.Contact_Email, '')NOT LIKE '%capspayroll.com%'
          AND ISNULL(sig.Contact_Email, '')NOT LIKE '%castandcrew.com%'
          AND ISNULL(sig.Contact_Email, '')NOT LIKE '%theteamcompanies.com%'
          AND ISNULL(sig.Contact_Email, '')NOT LIKE '%mediaservices.com%';


    UPDATE sig
    SET sig.Email = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.CapsPay.Em_Employee sig
    WHERE ISNULL(sig.Email, '') != ''
          AND ISNULL(sig.Email, '')NOT LIKE '%capspayroll.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%castandcrew.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%theteamcompanies.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%mediaservices.com%';


    UPDATE sig
    SET sig.Email = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.CapsPay.Em_Employee_History sig
    WHERE ISNULL(sig.Email, '') != ''
          AND ISNULL(sig.Email, '')NOT LIKE '%capspayroll.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%castandcrew.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%theteamcompanies.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%mediaservices.com%';


    UPDATE sig
    SET sig.Email = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.CapsPay.Eo_Eor_Employee_Master sig
    WHERE ISNULL(sig.Email, '') != ''
          AND ISNULL(sig.Email, '')NOT LIKE '%capspayroll.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%castandcrew.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%theteamcompanies.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%mediaservices.com%';

    UPDATE sig
    SET sig.email = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.CapsPay.Pr_AR_Invoice sig
    WHERE ISNULL(sig.email, '') != ''
          AND ISNULL(sig.email, '')NOT LIKE '%capspayroll.com%'
          AND ISNULL(sig.email, '')NOT LIKE '%castandcrew.com%'
          AND ISNULL(sig.email, '')NOT LIKE '%theteamcompanies.com%'
          AND ISNULL(sig.email, '')NOT LIKE '%mediaservices.com%';


    UPDATE sig
    SET sig.Email = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.CapsPay.Sys_Security_User sig
    WHERE ISNULL(sig.Email, '') != ''
          AND ISNULL(sig.Email, '')NOT LIKE '%capspayroll.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%castandcrew.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%theteamcompanies.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%mediaservices.com%';


    UPDATE sig
    SET sig.Email = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.CapsPay.Vi_Interface_Employee sig
    WHERE ISNULL(sig.Email, '') != ''
          AND ISNULL(sig.Email, '')NOT LIKE '%capspayroll.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%castandcrew.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%theteamcompanies.com%'
          AND ISNULL(sig.Email, '')NOT LIKE '%mediaservices.com%';

    UPDATE sig
    SET sig.ccontemail = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.dbo.w2_static sig
    WHERE ISNULL(sig.ccontemail, '') != ''
          AND ISNULL(sig.ccontemail, '')NOT LIKE '%capspayroll.com%'
          AND ISNULL(sig.ccontemail, '')NOT LIKE '%castandcrew.com%'
          AND ISNULL(sig.ccontemail, '')NOT LIKE '%theteamcompanies.com%'
          AND ISNULL(sig.ccontemail, '')NOT LIKE '%mediaservices.com%';



    UPDATE sig
    SET sig.email = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.dbo.zzz_ar sig
    WHERE ISNULL(sig.email, '') != ''
          AND ISNULL(sig.email, '')NOT LIKE '%capspayroll.com%'
          AND ISNULL(sig.email, '')NOT LIKE '%castandcrew.com%'
          AND ISNULL(sig.email, '')NOT LIKE '%theteamcompanies.com%'
          AND ISNULL(sig.email, '')NOT LIKE '%mediaservices.com%';

    UPDATE sig
    SET sig.ccontemail = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.dbo.zzz_w2_export sig
    WHERE ISNULL(sig.ccontemail, '') != ''
          AND ISNULL(sig.ccontemail, '')NOT LIKE '%capspayroll.com%'
          AND ISNULL(sig.ccontemail, '')NOT LIKE '%castandcrew.com%'
          AND ISNULL(sig.ccontemail, '')NOT LIKE '%theteamcompanies.com%'
          AND ISNULL(sig.ccontemail, '')NOT LIKE '%mediaservices.com%';

    UPDATE sig
    SET sig.ccontemail = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.dbo.zzz_w2_export_20150121_caps sig
    WHERE ISNULL(sig.ccontemail, '') != ''
          AND ISNULL(sig.ccontemail, '')NOT LIKE '%capspayroll.com%'
          AND ISNULL(sig.ccontemail, '')NOT LIKE '%castandcrew.com%'
          AND ISNULL(sig.ccontemail, '')NOT LIKE '%theteamcompanies.com%'
          AND ISNULL(sig.ccontemail, '')NOT LIKE '%mediaservices.com%';



    UPDATE sig
    SET sig.ccontemail = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.dbo.zzz_w2_export_20150121_pallc sig
    WHERE ISNULL(sig.ccontemail, '') != ''
          AND ISNULL(sig.ccontemail, '')NOT LIKE '%capspayroll.com%'
          AND ISNULL(sig.ccontemail, '')NOT LIKE '%castandcrew.com%'
          AND ISNULL(sig.ccontemail, '')NOT LIKE '%theteamcompanies.com%'
          AND ISNULL(sig.ccontemail, '')NOT LIKE '%mediaservices.com%';


    UPDATE sig
    SET sig.cemail = LEFT('capspayprojectdevteam@capspayroll.com', 35)
    FROM Caps_Pay_Payroll_Stage.dbo.zzz_tjsigntry sig
    WHERE ISNULL(sig.cemail, '') != ''
          AND ISNULL(sig.cemail, '')NOT LIKE '%capspayroll.c%'
          AND ISNULL(sig.cemail, '')NOT LIKE '%castandcrew.c%'
          AND ISNULL(sig.cemail, '')NOT LIKE '%theteamcompanies.c%'
          AND ISNULL(sig.cemail, '')NOT LIKE '%mediaservices.c%';


    UPDATE clp
    SET clp.Other_Invoice_Delivery = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.CapsPay.Cl_Client cl
        JOIN Caps_Pay_Payroll_Stage.CapsPay.Cl_Client_Protocol clp
            ON clp.Client_Id = cl.Client_Id
               AND clp.Is_Deleted = 0
    WHERE cl.Is_Deleted = 0
          AND ISNULL(clp.Other_Invoice_Delivery, '') != '';

    UPDATE clp
    SET clp.Other_Check_Delivery = 'capspayprojectdevteam@capspayroll.com'
    FROM Caps_Pay_Payroll_Stage.CapsPay.Cl_Client cl
        JOIN Caps_Pay_Payroll_Stage.CapsPay.Cl_Client_Protocol clp
            ON clp.Client_Id = cl.Client_Id
               AND clp.Is_Deleted = 0
    WHERE cl.Is_Deleted = 0
          AND ISNULL(clp.Other_Check_Delivery, '') != '';

    UPDATE usr
    SET usr.Email = CONCAT(
                              SUBSTRING(usr.Email, CHARINDEX('@', usr.Email, 1) + 1, 1000),
                              '@',
                              SUBSTRING(usr.Email, 1, CHARINDEX('@', usr.Email, 1) - 1)
                          )
    FROM Caps_Pay_Payroll_Stage.CapsPay.Cl_Client cl
        JOIN Caps_Pay_Payroll_Stage.CapsPay.Cl_Client_Coordinators coo
            ON coo.Client_Id = cl.Client_Id
               AND coo.Is_Deleted = 0
        JOIN Caps_Pay_Payroll_Stage.CapsPay.Sys_Security_User usr
            ON usr.Security_User_Id = coo.Coordinator_User_Id
               AND usr.Is_Deleted = 0
    WHERE cl.Is_Deleted = 0
          AND usr.Email NOT IN ( 'rcampos@capspayroll.com', 'Justin.Rosenberg@capspayroll.com',
                                 'Iryna.Tereshchuk@capspayroll.com', 'DPerera@capspayroll.com',
                                 'srinivas.marumoju@castandcrew.com', 'nikitha.menga@castandcrew.com',
                                 'geetha.brundavanam@castandcrew.com', 'harish.gudi@castandcrew.com',
                                 'vaishnavi.goski@castandcrew.com', 'dpamulapati@capspayroll.com',
                                 'siraj.pattan@castandcrew.com','harish.dommeti@castandcrew.com'
                               );

    UPDATE Caps_Pay_Payroll_Stage.CapsPay.Cl_Client
    SET Client_Org_Id = NULL,
        Parent_Client_Org_Id = NULL;
    UPDATE Caps_Pay_Payroll_Stage.CapsPay.Cl_Project
    SET Project_Org_Id = NULL;

    UPDATE Caps_Pay_Payroll_Stage.CapsPay.Schedule_Jobs
    SET Is_Deleted = 1
    WHERE Schedule_Job = 'Auto_Send_Invoice_Report_Mail';


    /*UPDATE Caps_Pay_Payroll_Stage.CapsPay.Cl_Client_Protocol
    SET Is_Deleted = 1;*/


    UPDATE co
    SET co.Is_Deleted = 1
    FROM Caps_Pay_Payroll_Stage.CapsPay.Cl_Client_Coordinators co
    WHERE co.Is_Deleted = 0;

    UPDATE Caps_Pay_Payroll_Stage.CapsPay.Sys_Printer
    SET Is_Deleted = 1;


END;
