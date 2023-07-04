  
  
  
  
  
  
CREATE PROCEDURE [dbo].[usp_update_mailids_Dev]  
AS  
    SET NOCOUNT ON;  
  
    BEGIN  
        UPDATE  cl  
        SET     cl.Client_Coordinator_Email = 'capspayprojectdevteam@capspayroll.com'  
        FROM    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Cl_Client cl  
        WHERE   ISNULL(cl.client_coordinator_email, '') NOT LIKE '%capspayroll.com%'  
                AND ISNULL(cl.client_coordinator_email, '') NOT LIKE '%castandcrew.com%'  
                AND cl.client_coordinator_email IS NOT NULL;  
  
        UPDATE  cl  
        SET     cl.Contact_Email = 'capspayprojectdevteam@capspayroll.com'  
        FROM    Caps_Pay_Payroll_Dev_Redesign.CapsPay.Cl_Project cl  
        WHERE   ISNULL(cl.contact_email, '') NOT LIKE '%capspayroll.com%'  
                AND ISNULL(cl.contact_email, '') NOT LIKE '%castandcrew.com%'  
                AND cl.contact_email IS NOT NULL;  
  
UPDATE clp SET clp.Other_Invoice_Delivery='capspayprojectdevteam@capspayroll.com'  
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Cl_Client cl  
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Cl_Client_Protocol clp ON clp.Client_Id = cl.Client_Id AND clp.Is_Deleted=0  
WHERE cl.Is_Deleted=0 AND ISNULL(clp.Other_Invoice_Delivery,'') !=''  
  
UPDATE clp SET clp.Other_Check_Delivery='capspayprojectdevteam@capspayroll.com'  
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Cl_Client cl  
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Cl_Client_Protocol clp ON clp.Client_Id = cl.Client_Id AND clp.Is_Deleted=0  
WHERE cl.Is_Deleted=0 AND ISNULL(clp.Other_Check_Delivery,'') !=''  
  
UPDATE usr SET usr.Email=CONCAT(SUBSTRING(usr.Email,CHARINDEX('@',usr.Email,1)+1,1000),'@',SUBSTRING(usr.Email,1,CHARINDEX('@',usr.Email,1)-1))  
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Cl_Client cl  
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Cl_Client_Coordinators coo ON coo.Client_Id = cl.Client_Id AND coo.Is_Deleted=0  
JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Sys_Security_User usr ON usr.Security_User_Id = coo.Coordinator_User_Id AND usr.Is_Deleted=0  
WHERE cl.Is_Deleted=0  
  
UPDATE Caps_Pay_Payroll_Dev_Redesign.CapsPay.Cl_Client SET Client_Org_Id=NULL,Parent_Client_Org_Id=NULL  
UPDATE Caps_Pay_Payroll_Dev_Redesign.CapsPay.Cl_Project SET Project_Org_Id=NULL  
  
UPDATE Caps_Pay_Payroll_Dev_Redesign.CapsPay.Schedule_Jobs  
SET Is_Deleted=1 WHERE Schedule_Job='Auto_Send_Invoice_Report_Mail'  
  
  
UPDATE Caps_Pay_Payroll_Dev_Redesign.CapsPay.Cl_Client_Protocol  
SET Is_Deleted=1  
  
  
UPDATE co SET co.Is_Deleted=1  
FROM Caps_Pay_Payroll_Dev_Redesign.capspay.Cl_Client_Coordinators co  
WHERE co.Is_Deleted=0  
  
UPDATE Caps_Pay_Payroll_Dev_Redesign.CapsPay.Sys_Printer  
SET Is_Deleted = 1;  
  
  
    END;   
  