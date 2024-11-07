USE AdminDB
GO
CREATE PROCEDURE [dbo].[usp_users_addition_Dev]  
AS  
BEGIN  
  
DECLARE @syssecurityuserid BIGINT;  
  
Declare @usersList Table  
(Email varchar(500),User_Id varchar(500),First_Name varchar(500),Last_Name Varchar(500));  
  
Insert Into @usersList  
--Select 'jkuraku@capspayroll.com' as email,'jkuraku' as User_Id,'Jaya Krishna' as First_Name,'Kuraku' As Last_Name  
--UNION ALL  
-- Select 'mgaggutur@capspayroll.com' as email,'mgaggutur' as User_Id,'Mohammed Thousif' as First_Name,'Gaggutur' As Last_Name  
--UNION ALL  
--Select 'mchennuri@capspayroll.com' as email,'mchennuri' as User_Id,'Mamatha' as First_Name,'Chennuri' As Last_Name  
--UNION ALL  
--Select 'bill.chen@castandcrew.com' as email,'bchen' as User_Id,'Bill' as First_Name,'chen' As Last_Name  
-- UNION ALL  
Select 'gaganpreetk@mediaservices.com' as email,'gkaur' as User_Id,'Gaganpreet' as First_Name,'Kaur' As Last_Name  
--UNION ALL  
--Select 'Gaganpreetk@mediaservices.com' as email,'gkaurms' as User_Id,'Gaganpreet' as First_Name,'Kaur' As Last_Name  
--UNION ALL  
--Select 'bdasam@capspayroll.com' as email,'bdasam' as User_Id,'Bharathi' as First_Name,'Dasam' As Last_Name  
--UNION ALL  
--Select 'mmusam@capspayroll.com' as email,'mmusam' as User_Id,'Mahitha' as First_Name,'Musam' As Last_Name  
UNION ALL  
Select 'bill.chen@castandcrew.com' as email,'bchen' as User_Id,'Bill' as First_Name,'chen' As Last_Name  
UNION ALL  
Select 'dpamulapati@capspayroll.com' as email,'dpamulapati' as User_Id,'Divyasri Pamulapati' as First_Name,'pamulapati' As Last_Name  
UNION ALL  
-- Select 'avinash.nallamothu@castandcrew.com' as email,'anallamothu' as User_Id,'avinash' as First_Name,'nallamothu' As Last_Name  
-- UNION ALL  
Select 'jeevan.challa@castandcrew.com' as email,'jchalla' as User_Id,'jeevan' as First_Name,'challa' As Last_Name  
UNION ALL  
Select 'spinaganti@capspayroll.com' as email,'spinaganti' as User_Id,'Sanmukha Srinivas Pinaganti' as First_Name,'pinaganti' As Last_Name  
UNION ALL  
Select 'sasealu@capspayroll.com' as email,'sasealu' as User_Id,'Sampath Kumar Asealu' as First_Name,'asealu' As Last_Name  
UNION ALL  
--Select 'geetha.brundavanam@castandcrew.com' as email,'gbrundavanam' as User_Id,'geetha' as First_Name,'brundavanam' As Last_Name  
--UNION ALL  
Select 'mahender.muske@castandcrew.com' as email,'mmuske' as User_Id,'mahender' as First_Name,'muske' As Last_Name  
UNION ALL  
SELECT 'jane.augustine@castandcrew.com' AS email,'jaugustine' AS User_Id,'jane' AS First_Name,'augustine' AS Last_Name  
UNION ALL  
--SELECT 'vidya.gunapati@castandcrew.com' AS email,'vgunapati' AS User_Id,'vidya' AS First_Name,'gunapati' AS Last_Name  
--UNION ALL  
SELECT 'harish.gudi@castandcrew.com' AS email,'hgudi' AS User_Id,'harish' AS First_Name,'gudi' AS Last_Name  
UNION ALL  
SELECT 'srinivas.marumoju@castandcrew.com' AS email,'smarumoju' AS User_Id,'srinivas' AS First_Name,'marumoju' AS Last_Name  
UNION ALL  
SELECT 'sai.navilipuri@castandcrew.com' AS email,'snavilipuri' AS User_Id,'sai' AS First_Name,'navilipuri' AS Last_Name  
UNION ALL  
SELECT 'khusab.ansari@castandcrew.com' AS email,'kansari' AS User_Id,'khusab' AS First_Name,'ansari' AS Last_Name  
UNION ALL  
--SELECT 'dwayne.bilka@castandcrew.com' AS email,'dbilka' AS User_Id,'dwayne' AS First_Name,'bilka' AS Last_Name  
--UNION ALL  
--SELECT 'stammisetti@capspayroll.com' AS email,'stammi' AS User_Id,'sivaji' AS First_Name,'setti' AS Last_Name  
--UNION ALL  
SELECT 'lakshmi.challagulla@castandcrew.com' AS email,'lakshmi' AS User_Id,'challagulla' AS First_Name,'lakshmi' AS Last_Name  
UNION ALL  
SELECT 'sai.menga@castandcrew.com' AS email,'sai' AS User_Id,'menga' AS First_Name,'sai' AS Last_Name  
UNION ALL  
SELECT 'siraj.pattan@castandcrew.com' AS email,'siraj' AS User_Id,'siraj' AS First_Name,'pattan' AS Last_Name  
UNION ALL  
SELECT 'ravi.maddoju@castandcrew.com' AS email,'Ravi' AS User_Id,'maddoju' AS First_Name,'ravi' AS Last_Name  
UNION ALL  
--SELECT 'vijaya.tella@castandcrew.com' AS email,'Vijay' AS User_Id,'tella' AS First_Name,'vijay' AS Last_Name  
--UNION ALL  
SELECT 'nikitha.menga@castandcrew.com' AS email,'nikitha' AS User_Id,'nikitha' AS First_Name,'menga' AS Last_Name  
UNION ALL  
SELECT 'vaishnavi.goski@castandcrew.com' AS email,'vaishnavi' AS User_Id,'goski' AS First_Name,'vaishnavi' AS Last_Name
UNION ALL  
SELECT 'srikanth.malladi@castandcrew.com' AS email,'srikanth' AS User_Id,'malladi' AS First_Name,'srikanth' AS Last_Name 
UNION ALL  
SELECT 'varun.malempati@castandcrew.com' AS email,'varun' AS User_Id,'malempati' AS First_Name,'varun' AS Last_Name
UNION ALL  
SELECT 'khaleequz.baig@castandcrew.com' AS email,'khaleequz' AS User_Id,'Mohammed' AS First_Name,'khaleequz' AS Last_Name
UNION ALL  
SELECT 'harish.dommeti@castandcrew.com' AS email,'HARISH_DOMMETI' AS User_Id,'HARISH' AS First_Name,'DOMMETI' AS Last_Name
UNION ALL  
SELECT 'lakshmi.bezavada@castandcrew.com' AS email,'ANUSHA_EXT' AS User_Id,'BEZAVADA' AS First_Name,'LAKSHMI' AS Last_Name
UNION ALL  
SELECT 'sasealu@capspayroll.com' AS email,'sasealu' AS User_Id,'asealu' AS First_Name,'sampath' AS Last_Name
UNION ALL  
SELECT 'sasealu@capspayroll.com' AS email,'DAST_ADMIN' AS User_Id,'ADMIN' AS First_Name,'DAST' AS Last_Name


drop table if exists #tmpusers;  
Select userslist.*,case when sysusr.Security_User_Id is null then 0 else 1 end userExists  
Into #tmpusers  
From @usersList userslist  
LEFT JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Sys_Security_user sysusr on userslist.Email=sysusr.Email  
AND userslist.User_Id=sysusr.User_Id AND sysusr.Is_Deleted=0 
--User Addition Script  
/*Requested by Talia on 17-Jun-2020*/  
  
INSERT INTO Caps_Pay_Payroll_Dev_Redesign.CapsPay.Sys_Security_User  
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
SELECT   1,         -- Office_Id - tinyint  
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
    123,        -- Salt - varchar(max)  
    123,        -- Password_Hash - varchar(max)  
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
  
INSERT INTO Caps_Pay_Payroll_Dev_Redesign.CapsPay.Sys_Security_User_Role  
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
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Sys_Security_User usr  
INNER JOIN #tmpusers usersList ON usersList.User_Id=usr.User_Id  
LEFT JOIN Caps_Pay_Payroll_Dev_Redesign.CapsPay.Sys_Security_User_Role usrrol ON usrrol.Security_User_Id=usr.Security_User_Id  
AND usrrol.Is_Deleted=0  AND usrrol.Security_Role_Id=1 
WHERE usrrol.Security_User_Id IS NULL;  
  
UPDATE usr SET usr.Is_Active=1  
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Sys_Security_User usr  
INNER JOIN #tmpusers usersList ON usersList.Email=usr.Email  
WHERE usr.is_active=0  
  
UPDATE usr SET usr.Is_Active=1  
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Sys_Security_User usr  
WHERE usr.Email='Gaganpreet.Kaur@castandcrew.com' AND User_Id='gkaur'  
AND usr.is_active=0  
  
UPDATE userrol SET userrol.Is_Deleted=0  
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Sys_Security_User_Role userrol  
WHERE userrol.Security_User_Id=10347  
AND userrol.Security_User_Role_Id=13357  

UPDATE userrol SET userrol.Is_Deleted=0  
FROM Caps_Pay_Payroll_Dev_Redesign.CapsPay.Sys_Security_User_Role userrol  
WHERE userrol.Security_User_Id=42713  
END