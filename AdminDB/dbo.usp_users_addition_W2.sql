USE AdminDB
GO
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[usp_users_addition_w2]  
AS  
BEGIN  
  
DECLARE @syssecurityuserid BIGINT;  
  
Declare @usersList Table  
(Email varchar(500),User_Id varchar(500),First_Name varchar(500),Last_Name Varchar(500));  
  
Insert Into @usersList  
Select 'dpamulapati@capspayroll.com' as email,'dpamulapati' as User_Id,'Divyasri Pamulapati' as First_Name,'pamulapati' As Last_Name  
UNION ALL  
Select 'jeevan.challa@castandcrew.com' as email,'jchalla' as User_Id,'jeevan' as First_Name,'challa' As Last_Name  
UNION ALL  
Select 'sasealu@capspayroll.com' as email,'sasealu' as User_Id,'Sampath Kumar Asealu' as First_Name,'asealu' As Last_Name  
UNION ALL  
SELECT 'siraj.pattan@castandcrew.com' AS email,'siraj' AS User_Id,'siraj' AS First_Name,'pattan' AS Last_Name  

  
drop table if exists #tmpusers;  
Select DISTINCT userslist.*,case when sysusr.Security_User_Id is null then 0 else 1 end userExists  
Into #tmpusers  
From @usersList userslist  
LEFT JOIN Caps_Pay_Payroll_W2.CapsPay.Sys_Security_user sysusr on userslist.Email=sysusr.Email  
AND userslist.User_Id=sysusr.User_Id AND sysusr.Is_Deleted=0  
--User Addition Script  
/*Requested by Talia on 17-Jun-2020*/  
  
INSERT INTO Caps_Pay_Payroll_W2.CapsPay.Sys_Security_User  
(  
    Office_Id,  
    Client_Id,  
    Project_Id,  
    User_Id,  
    First_Name,  
    Last_Name,  
    Email,  
    Is_Supervisor_Flag,  
    Is_Client_Coordinator,  
    Supervisor_User_Key,  
    Is_Active,  
    Is_Deleted,  
    Update_Count,  
    Updated_On,  
    Updated_By,  
    Is_Enforce_Password_Expire,  
    Is_Internal_Ops,  
    Is_Locked,  
    Last_Pwd_Updated_Date,  
    Num_Of_Failed_Attempts,  
    Password_Expiry_Date,  
    Salt,  
    Password_Hash,  
    Security_Question_1_Id,  
    Security_Question_2_Id,  
    Security_Question_3_Id,  
    Security_Answer_Salt,  
    Security_Answer_1_Hash,  
    Security_Answer_2_Hash,  
    Security_Answer_3_Hash,  
    Is_Forgot_Pwd_Link_Expired  
)  
SELECT   DISTINCT 1,         -- Office_Id - tinyint  
    NULL,         -- Client_Id - int  
    NULL,         -- Project_Id - int  
    users.User_Id,        -- User_Id - varchar(20)  
    users.First_Name,        -- First_Name - varchar(50)  
    users.Last_Name,        -- Last_Name - varchar(200)  
    users.Email,        -- Email - varchar(100)  
    0,      -- Is_Supervisor_Flag - bit  
    0,      -- Is_Client_Coordinator - bit  
    0,         -- Supervisor_User_Key - int  
    1,      -- Is_Active - bit  
    0,      -- Is_Deleted - bit  
    0,         -- Update_Count - int  
    GETDATE(), -- Updated_On - datetime  
    10347,         -- Updated_By - int  
    1,      -- Is_Enforce_Password_Expire - bit  
    0,      -- Is_Internal_Ops - bit  
    0,      -- Is_Locked - bit  
    NULL, -- Last_Pwd_Updated_Date - datetime  
    0,         -- Num_Of_Failed_Attempts - smallint  
    NULL, -- Password_Expiry_Date - datetime  
    '[B@4fc907d4',        -- Salt - varchar(max)  
    '4c7f678be3520eff61217829db99c85f45ca58becd8d4862822f462d568cf7cc3964de8e7a0bc9c556b61db7a402c2d9a62dcec65093a5ad5f40e4c67e29e136',        -- Password_Hash - varchar(max)  
    NULL,         -- Security_Question_1_Id - int  
    NULL,         -- Security_Question_2_Id - int  
    NULL,         -- Security_Question_3_Id - int  
    NULL,        -- Security_Answer_Salt - varchar(500)  
    NULL,        -- Security_Answer_1_Hash - varchar(500)  
    NULL,        -- Security_Answer_2_Hash - varchar(500)  
    NULL,        -- Security_Answer_3_Hash - varchar(500)  
    NULL       -- Is_Forgot_Pwd_Link_Expired - bit  
 FROM #tmpusers users  
 WHERE users.userExists=0;  
  
  
  
INSERT INTO Caps_Pay_Payroll_W2.CapsPay.Sys_Security_User_Role  
(  
    Security_User_Id,  
    Security_Role_Id,  
    Is_Deleted,  
    Update_Count,  
    Updated_On,  
    Updated_By  
)  
SELECT DISTINCT  
 usr.Security_User_Id,         -- Security_User_Id - int  
    1,         -- Security_Role_Id - smallint  
    0,      -- Is_Deleted - bit  
    0,         -- Update_Count - int  
    GETDATE(), -- Updated_On - datetime  
    10347          -- Updated_By - int  
FROM Caps_Pay_Payroll_W2.CapsPay.Sys_Security_User usr  
INNER JOIN #tmpusers usersList ON usersList.User_Id=usr.User_Id  
LEFT JOIN Caps_Pay_Payroll_W2.CapsPay.Sys_Security_User_Role usrrol ON usrrol.Security_User_Id=usr.Security_User_Id  
AND usrrol.Is_Deleted=0 AND usrrol.Security_Role_Id=1  
WHERE usrrol.Security_User_Id IS NULL;  
  
UPDATE usr SET usr.Is_Active=1  
FROM Caps_Pay_Payroll_W2.CapsPay.Sys_Security_User usr  
INNER JOIN #tmpusers usersList ON usersList.Email=usr.Email  
WHERE usr.is_active=0  
  
UPDATE userrol SET userrol.Is_Deleted=0  
FROM Caps_Pay_Payroll_W2.CapsPay.Sys_Security_User_Role userrol  
WHERE userrol.Security_User_Id=10347  
AND userrol.Security_User_Role_Id=13357  

UPDATE userrol SET userrol.Is_Deleted=0  
FROM Caps_Pay_Payroll_W2.CapsPay.Sys_Security_User_Role userrol  
WHERE userrol.Security_User_Id=42713  

END  