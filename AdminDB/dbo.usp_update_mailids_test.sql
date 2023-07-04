CREATE PROCEDURE [dbo].[usp_update_mailids_test]  
AS  
    SET NOCOUNT ON;  
  
    BEGIN  
        UPDATE  
            cl  
        SET  
            cl.Client_Coordinator_Email = 'capspayprojectdevteam@capspayroll.com'  
        FROM  
            Caps_Pay_Payroll_Test.CapsPay.Cl_Client cl  
        WHERE  
            ISNULL(cl.Client_Coordinator_Email, '')NOT LIKE '%capspayroll.com%'  
            AND ISNULL(cl.Client_Coordinator_Email, '')NOT LIKE '%castandcrew.com%'  
            AND cl.Client_Coordinator_Email IS NOT NULL;  
  
UPDATE clp SET clp.Other_Invoice_Delivery='capspayprojectdevteam@capspayroll.com'  
FROM Caps_Pay_Payroll_Test.CapsPay.Cl_Client cl  
JOIN Caps_Pay_Payroll_Test.CapsPay.Cl_Client_Protocol clp ON clp.Client_Id = cl.Client_Id AND clp.Is_Deleted=0  
WHERE cl.Is_Deleted=0 AND ISNULL(clp.Other_Invoice_Delivery,'') !=''  
  
UPDATE clp SET clp.Other_Check_Delivery='capspayprojectdevteam@capspayroll.com'  
FROM Caps_Pay_Payroll_Test.CapsPay.Cl_Client cl  
JOIN Caps_Pay_Payroll_Test.CapsPay.Cl_Client_Protocol clp ON clp.Client_Id = cl.Client_Id AND clp.Is_Deleted=0  
WHERE cl.Is_Deleted=0 AND ISNULL(clp.Other_Check_Delivery,'') !=''  
  
        UPDATE  
            cl  
        SET  
            cl.Contact_Email = 'capspayprojectdevteam@capspayroll.com'  
        FROM  
            Caps_Pay_Payroll_Test.CapsPay.Cl_Project cl  
        WHERE  
            ISNULL(cl.Contact_Email, '')NOT LIKE '%capspayroll.com%'  
            AND ISNULL(cl.Contact_Email, '')NOT LIKE '%castandcrew.com%'  
            AND cl.Contact_Email IS NOT NULL;  
  
        UPDATE  
            Caps_Pay_Payroll_Test.CapsPay.Cl_Client  
        SET  
            Client_Org_Id = NULL,  
            Parent_Client_Org_Id = NULL  
        WHERE  
            Is_Deleted = 0;  
  
        UPDATE  
            Caps_Pay_Payroll_Test.CapsPay.Cl_Project  
        SET  
            Project_Org_Id = NULL  
        WHERE  
            Is_Deleted = 0;  
  
  
  
        UPDATE  
            Caps_Pay_Payroll_Test.CapsPay.Schedule_Jobs  
        SET  
            Is_Deleted = 1  
        WHERE  
            Schedule_Job = 'Auto_Send_Invoice_Report_Mail';  
  
  
   UPDATE Caps_Pay_Payroll_Test.CapsPay.Cl_Client_Protocol  
SET Is_Deleted=1  
  
  
UPDATE co SET co.Is_Deleted=1  
FROM Caps_Pay_Payroll_Test.capspay.Cl_Client_Coordinators co  
WHERE co.Is_Deleted=0  
  
  
UPDATE Caps_Pay_Payroll_Test.CapsPay.Sys_Printer  
SET Is_Deleted = 1;  
    END;  
  