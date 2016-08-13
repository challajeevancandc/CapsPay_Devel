----Cl_Project_Category

CREATE TABLE dbo.Cl_Project_Category
(Project_Category_Id TINYINT IDENTITY PRIMARY KEY,
 Project_Category VARCHAR(20),
 Project_Category_Description VARCHAR(255),
 Value_Number Decimal(12,6),
 Is_Deleted BIT,
 Update_Count INT,
 Updated_On DATETIME,
 Updated_By INT)
 GO

INSERT INTO dbo.Cl_Project_Category
SELECT Value,Description,Value_Number,Deleted,Update_Count,update_datetime,update_user
FROM dbo.Su_Lookup WHERE Lookup_Name='PROJECT-CATEGORY'
GO


----Cl_Client_Type
CREATE TABLE dbo.Cl_Client_Type
(Client_Type_Id TINYINT IDENTITY PRIMARY KEY,
 Client_Type VARCHAR(20),
 Client_Type_Description VARCHAR(255),
 Value_Number Decimal(12,6),
 Is_Deleted BIT,
 Update_Count INT,
 Updated_On DATETIME,
 Updated_By INT)
 GO

INSERT INTO dbo.Cl_Client_Type
SELECT Value,Description,Value_Number,Deleted,Update_Count,update_datetime,update_user
FROM dbo.Su_Lookup WHERE Lookup_Name='CLIENT-TYPE'
GO


----Cl_Budget_Type
CREATE TABLE dbo.Cl_Budget_Type
(Budget_Type_Id TINYINT IDENTITY PRIMARY KEY,
 Budget_Type VARCHAR(20),
 Budget_Type_Description VARCHAR(255),
 Value_Number Decimal(12,6),
 Is_Deleted BIT,
 Update_Count INT,
 Updated_On DATETIME,
 Updated_By INT)
 GO

INSERT INTO dbo.Cl_Budget_Type
SELECT Value,Description,Value_Number,Deleted,Update_Count,update_datetime,update_user
FROM dbo.Su_Lookup WHERE Lookup_Name='BUDGET'
GO


----Cl_Benefit_Project_Mapping
CREATE TABLE dbo.Cl_Benefit_Project_Mapping
(Benefit_Project_Id TINYINT IDENTITY PRIMARY KEY,
 Benefit_Project VARCHAR(10),
 Benefit_Project_Description VARCHAR(255),
 Value_Number Decimal(12,6),
 Is_Deleted BIT,
 Update_Count INT,
 Updated_On DATETIME,
 Updated_By INT)
 GO

INSERT INTO dbo.Cl_Benefit_Project_Mapping
SELECT Value,Description,Value_Number,Deleted,Update_Count,update_datetime,update_user
FROM dbo.Su_Lookup WHERE Lookup_Name='BENEFIT_PROJ'
GO


 ----Cl_Benefit_Sub_Project_Mapping
CREATE TABLE dbo.Cl_Benefit_Sub_Project_Mapping
(Benefit_Sub_Project_Id TINYINT IDENTITY PRIMARY KEY,
 Benefit_Sub_Project VARCHAR(10),
 Benefit_SubProject_Description VARCHAR(255),
 Value_Number Decimal(12,6),
 Is_Deleted BIT,
 Update_Count INT,
 Updated_On DATETIME,
 Updated_By INT)
 GO

INSERT INTO dbo.Cl_Benefit_Sub_Project_Mapping
SELECT Value,Description,Value_Number,Deleted,Update_Count,update_datetime,update_user
FROM dbo.Su_Lookup WHERE Lookup_Name='BENEFIT_SUB_PROJ'
GO


 ----Cl_Department
CREATE TABLE dbo.Cl_Department
(Department_Id TINYINT IDENTITY PRIMARY KEY,
 Department_Name VARCHAR(10),
 Department_Description VARCHAR(255),
 Value_Number Decimal(12,6),
 Is_Deleted BIT,
 Update_Count INT,
 Updated_On DATETIME,
 Updated_By INT)
 GO

INSERT INTO dbo.Cl_Department
SELECT Value,Description,Value_Number,Deleted,Update_Count,update_datetime,update_user
FROM dbo.Su_Lookup WHERE Lookup_Name='AM-DEPARTMENT'
GO

--Rename Existing Table
Sp_rename 'dbo.Pr_Garnishment_Type','Drop_Pr_Garnishment_Type','Object'


 ----Pr_Garnishment_Type
CREATE TABLE dbo.Pr_Garnishment_Type
(Garnishment_Type_Id TINYINT IDENTITY PRIMARY KEY,
 Garnishment_Type VARCHAR(30),
 Garnishment_Type_Description VARCHAR(255),
 Value_Number Decimal(12,6),
 Gl_Acct VARCHAR(30),
 Is_Deleted BIT,
 Update_Count INT,
 Updated_On DATETIME,
 Updated_By INT)
 GO

INSERT INTO dbo.Pr_Garnishment_Type
SELECT Replace(Garnishment_Type,'Other','OTHERS'),Replace(Garnishment_Type,'Other','OTHERS'),NULL,Gl_Acct,0,1,GETDATE(),1 FROM dbo.Drop_Pr_Garnishment_Type
WHERE garnishment_type NOT IN ('CREDIT','OTHER_IRS','OTHER_STATE','CHILD_SUPPORT','OSETGARN')
UNION ALL
SELECT 'SUPPORT','SUPPORT',NULL,NULL,0,1,GETDATE(),1
GO

ALTER TABLE dbo.eo_eor_employee_garnishment ADD Credit_Garnishment_Type_Id TINYINT
GO

 ----Hg_Contract_Type
CREATE TABLE dbo.Hg_Contract_Type
(Contract_Type_Id SMALLINT IDENTITY PRIMARY KEY,
 Contract_Type VARCHAR(30),
 Contract_Type_Description VARCHAR(255),
 Value_Number Decimal(12,6),
 Is_Deleted BIT,
 Update_Count INT,
 Updated_On DATETIME,
 Updated_By INT)
 GO

INSERT INTO dbo.Hg_Contract_Type
SELECT Value,Description,Value_Number,Deleted,Update_Count,update_datetime,update_user
FROM dbo.Su_Lookup WHERE Lookup_Name='CONTRACT-TYPE'
UNION ALL
SELECT 'NON-UNION COMM','NON-UNION COMM',NULL,0,1,GETDATE(),1
UNION ALL
SELECT 'MVA2','MVA2',NULL,0,1,GETDATE(),1
UNION ALL
SELECT 'MUSIC TOUR','MUSIC TOUR',NULL,0,1,GETDATE(),1
GO


 ----Cl_Project_Special_Rule
CREATE TABLE dbo.Cl_Project_Special_Rule
(Project_Special_Rule_Id SMALLINT IDENTITY PRIMARY KEY,
 Project_Special_Rule VARCHAR(30),
 Project_Special_Rule_Description VARCHAR(255),
 Value_Number Decimal(12,6),
 Is_Deleted BIT,
 Update_Count INT,
 Updated_On DATETIME,
 Updated_By INT)
 GO

INSERT INTO dbo.Cl_Project_Special_Rule
SELECT Value,Description,Value_Number,Deleted,Update_Count,update_datetime,update_user
FROM dbo.Su_Lookup WHERE Lookup_Name='PROJECT-SPECIAL-RULE'
UNION ALL
SELECT 'NO VACATION','NO VACATION',NULL,0,1,GETDATE(),1
UNION ALL
SELECT 'EAST','EAST',NULL,0,1,GETDATE(),1
UNION ALL
SELECT 'BROADWAY PROJECT','BROADWAY PROJECT',NULL,0,1,GETDATE(),1
GO

--Project Special Rule
ALTER table dbo.Hg_Meal_Penalty_Assignment Add Project_Special_Rule_Id smallint
GO
Alter table dbo.Hg_Min_Call_Assignment Add Project_Special_Rule_Id smallint
GO
Alter table dbo.Hg_Night_Premium_Assignment Add Project_Special_Rule_Id smallint
GO
Alter table dbo.Pa_Batch Add Project_Special_Rule_Id smallint
GO
Alter table dbo.Fr_Fringe_Rule_Assignment Add Project_Special_Rule_Id smallint
GO
Alter table dbo.Hg_Rule_Assignment Add Project_Special_Rule_Id smallint
GO
Alter table dbo.Cl_Project Add Project_Special_Rule_Id smallint
GO
Alter table dbo.Hg_Consec_Day_Rule_Assignment Add Project_Special_Rule_Id smallint
GO
Alter table dbo.Cl_Client Add Project_Special_Rule_Id smallint
GO
Alter table dbo.Hg_Change_Of_Day_Rule_Assignment Add Project_Special_Rule_Id smallint
GO
Alter table dbo.Hg_Prod_Fee_Assignment Add Project_Special_Rule_Id smallint
GO


Update dbo.Hg_Meal_Penalty_Assignment Set Project_Special_Rule_Id=psr.Project_Special_Rule_Id From dbo.Hg_Meal_Penalty_Assignment As c Join dbo.Cl_Project_Special_Rule psr ON psr.Project_Special_Rule=c.Project_Special_Rule
GO
Update dbo.Hg_Min_Call_Assignment Set Project_Special_Rule_Id=psr.Project_Special_Rule_Id From dbo.Hg_Min_Call_Assignment As c Join dbo.Cl_Project_Special_Rule psr ON psr.Project_Special_Rule=c.Project_Special_Rule
GO
Update dbo.Hg_Night_Premium_Assignment Set Project_Special_Rule_Id=psr.Project_Special_Rule_Id From dbo.Hg_Night_Premium_Assignment As c Join dbo.Cl_Project_Special_Rule psr ON psr.Project_Special_Rule=c.Project_Special_Rule
GO
Update dbo.Pa_Batch Set Project_Special_Rule_Id=psr.Project_Special_Rule_Id From dbo.Pa_Batch As c Join dbo.Cl_Project_Special_Rule psr ON psr.Project_Special_Rule=c.Project_Special_Rule
GO
Update dbo.Fr_Fringe_Rule_Assignment Set Project_Special_Rule_Id=psr.Project_Special_Rule_Id From dbo.Fr_Fringe_Rule_Assignment As c Join dbo.Cl_Project_Special_Rule psr ON psr.Project_Special_Rule=c.Project_Special_Rule
GO
Update dbo.Hg_Rule_Assignment Set Project_Special_Rule_Id=psr.Project_Special_Rule_Id From dbo.Hg_Rule_Assignment As c Join dbo.Cl_Project_Special_Rule psr ON psr.Project_Special_Rule=c.Project_Special_Rule
GO
Update dbo.Cl_Project Set Project_Special_Rule_Id=psr.Project_Special_Rule_Id From dbo.Cl_Project As c Join dbo.Cl_Project_Special_Rule psr ON psr.Project_Special_Rule=c.Project_Special_Rule
GO
Update dbo.Hg_Consec_Day_Rule_Assignment Set Project_Special_Rule_Id=psr.Project_Special_Rule_Id From dbo.Hg_Consec_Day_Rule_Assignment As c Join dbo.Cl_Project_Special_Rule psr ON psr.Project_Special_Rule=c.Project_Special_Rule
GO
Update dbo.Cl_Client Set Project_Special_Rule_Id=psr.Project_Special_Rule_Id From dbo.Cl_Client As c Join dbo.Cl_Project_Special_Rule psr ON psr.Project_Special_Rule=c.Project_Special_Rule
GO
Update dbo.Hg_Change_Of_Day_Rule_Assignment Set Project_Special_Rule_Id=psr.Project_Special_Rule_Id From dbo.Hg_Change_Of_Day_Rule_Assignment As c Join dbo.Cl_Project_Special_Rule psr ON psr.Project_Special_Rule=c.Project_Special_Rule
GO
Update dbo.Hg_Prod_Fee_Assignment Set Project_Special_Rule_Id=psr.Project_Special_Rule_Id From dbo.Hg_Prod_Fee_Assignment As c Join dbo.Cl_Project_Special_Rule psr ON psr.Project_Special_Rule=c.Project_Special_Rule
GO


--sp_rename 'dbo.Hg_Meal_Penalty_Assignment.Project_Special_Rule','Drop_Project_Special_Rule','Column'
--GO
--sp_rename 'dbo.Hg_Min_Call_Assignment.Project_Special_Rule','Drop_Project_Special_Rule','Column'
--GO
--sp_rename 'dbo.Hg_Night_Premium_Assignment.Project_Special_Rule','Drop_Project_Special_Rule','Column'
--GO
--sp_rename 'dbo.Pa_Batch.Project_Special_Rule','Drop_Project_Special_Rule','Column'
--GO
--sp_rename 'dbo.Fr_Fringe_Rule_Assignment.Project_Special_Rule','Drop_Project_Special_Rule','Column'
--GO
--sp_rename 'dbo.Hg_Rule_Assignment.Project_Special_Rule','Drop_Project_Special_Rule','Column'
--GO
--sp_rename 'dbo.Cl_Project.Project_Special_Rule','Drop_Project_Special_Rule','Column'
--GO
--sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.Project_Special_Rule','Drop_Project_Special_Rule','Column'
--GO
--sp_rename 'dbo.Cl_Client.Project_Special_Rule','Drop_Project_Special_Rule','Column'
--GO
--sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.Project_Special_Rule','Drop_Project_Special_Rule','Column'
--GO
--sp_rename 'dbo.Hg_Prod_Fee_Assignment.Project_Special_Rule','Drop_Project_Special_Rule','Column'
--GO

--Contract_Type
Alter table dbo.Hg_Meal_Penalty_Assignment Add Contract_Type_Id smallint
GO
Alter table dbo.Hg_Contract Add Contract_Type_Id smallint
GO
Alter table dbo.Su_Work_Status Add Contract_Type_Id smallint
GO
Alter table dbo.Hg_Min_Call_Assignment Add Contract_Type_Id smallint
GO
Alter table dbo.Su_Work_Zone Add Contract_Type_Id smallint
GO
Alter table dbo.Ax_Work_Comp_Def Add Contract_Type_Id smallint
GO
Alter table dbo.Hg_Night_Premium_Assignment Add Contract_Type_Id smallint
GO
Alter table dbo.Hg_Rest_Violation_Rule_Assignment Add Contract_Type_Id smallint
GO
Alter table dbo.Hg_Rule_Assignment Add Contract_Type_Id smallint
GO
Alter table dbo.Pa_Batch_Expense_Costcode_Mapping Add Contract_Type_Id smallint
GO
Alter table dbo.Cl_Project Add Contract_Type_Id smallint
GO
Alter table dbo.Hg_Consec_Day_Rule_Assignment Add Contract_Type_Id smallint
GO
Alter table dbo.Pa_Batch_Other_Pay_Costcode_Mapping Add Contract_Type_Id smallint
GO
Alter table dbo.Hg_Scale_Rate Add Contract_Type_Id smallint
GO

Update dbo.Hg_Meal_Penalty_Assignment Set Contract_Type_Id=psr.Contract_Type_Id From dbo.Hg_Meal_Penalty_Assignment As c Join dbo.Hg_Contract_Type psr ON psr.Contract_Type=c.Contract_Type
GO
Update dbo.Hg_Contract Set Contract_Type_Id=psr.Contract_Type_Id From dbo.Hg_Contract As c Join dbo.Hg_Contract_Type psr ON psr.Contract_Type=c.Contract_Type
GO
Update dbo.Su_Work_Status Set Contract_Type_Id=psr.Contract_Type_Id From dbo.Su_Work_Status As c Join dbo.Hg_Contract_Type psr ON psr.Contract_Type=c.Contract_Type
GO
Update dbo.Hg_Min_Call_Assignment Set Contract_Type_Id=psr.Contract_Type_Id From dbo.Hg_Min_Call_Assignment As c Join dbo.Hg_Contract_Type psr ON psr.Contract_Type=c.Contract_Type
GO
Update dbo.Su_Work_Zone Set Contract_Type_Id=psr.Contract_Type_Id From dbo.Su_Work_Zone As c Join dbo.Hg_Contract_Type psr ON psr.Contract_Type=c.Contract_Type
GO
Update dbo.Ax_Work_Comp_Def Set Contract_Type_Id=psr.Contract_Type_Id From dbo.Ax_Work_Comp_Def As c Join dbo.Hg_Contract_Type psr ON psr.Contract_Type=c.Contract_Type
GO
Update dbo.Hg_Night_Premium_Assignment Set Contract_Type_Id=psr.Contract_Type_Id From dbo.Hg_Night_Premium_Assignment As c Join dbo.Hg_Contract_Type psr ON psr.Contract_Type=c.Contract_Type
GO
Update dbo.Hg_Rest_Violation_Rule_Assignment Set Contract_Type_Id=psr.Contract_Type_Id From dbo.Hg_Rest_Violation_Rule_Assignment As c Join dbo.Hg_Contract_Type psr ON psr.Contract_Type=c.Contract_Type
GO
Update dbo.Hg_Rule_Assignment Set Contract_Type_Id=psr.Contract_Type_Id From dbo.Hg_Rule_Assignment As c Join dbo.Hg_Contract_Type psr ON psr.Contract_Type=c.Contract_Type
GO
Update dbo.Pa_Batch_Expense_Costcode_Mapping Set Contract_Type_Id=psr.Contract_Type_Id From dbo.Pa_Batch_Expense_Costcode_Mapping As c Join dbo.Hg_Contract_Type psr ON psr.Contract_Type=c.Contract_Type
GO
Update dbo.Cl_Project Set Contract_Type_Id=psr.Contract_Type_Id From dbo.Cl_Project As c Join dbo.Hg_Contract_Type psr ON psr.Contract_Type=c.Contract_Type
GO
Update dbo.Hg_Consec_Day_Rule_Assignment Set Contract_Type_Id=psr.Contract_Type_Id From dbo.Hg_Consec_Day_Rule_Assignment As c Join dbo.Hg_Contract_Type psr ON psr.Contract_Type=c.Contract_Type
GO
Update dbo.Pa_Batch_Other_Pay_Costcode_Mapping Set Contract_Type_Id=psr.Contract_Type_Id From dbo.Pa_Batch_Other_Pay_Costcode_Mapping As c Join dbo.Hg_Contract_Type psr ON psr.Contract_Type=c.Contract_Type
GO
Update dbo.Hg_Scale_Rate Set Contract_Type_Id=psr.Contract_Type_Id From dbo.Hg_Scale_Rate As c Join dbo.Hg_Contract_Type psr ON psr.Contract_Type=c.Contract_Type
GO


--sp_rename 'dbo.Hg_Meal_Penalty_Assignment.Contract_Type','Drop_Contract_Type','Column'
--GO
--sp_rename 'dbo.Hg_Contract.Contract_Type','Drop_Contract_Type','Column'
--GO
--sp_rename 'dbo.Su_Work_Status.Contract_Type','Drop_Contract_Type','Column'
--GO
--sp_rename 'dbo.Hg_Min_Call_Assignment.Contract_Type','Drop_Contract_Type','Column'
--GO
--sp_rename 'dbo.Su_Work_Zone.Contract_Type','Drop_Contract_Type','Column'
--GO
--sp_rename 'dbo.Ax_Work_Comp_Def.Contract_Type','Drop_Contract_Type','Column'
--GO
--sp_rename 'dbo.Hg_Night_Premium_Assignment.Contract_Type','Drop_Contract_Type','Column'
--GO
--sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.Contract_Type','Drop_Contract_Type','Column'
--GO
--sp_rename 'dbo.Hg_Rule_Assignment.Contract_Type','Drop_Contract_Type','Column'
--GO
--sp_rename 'dbo.Hg_Contract_Type.Contract_Type','Drop_Contract_Type','Column'
--GO
--sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.Contract_Type','Drop_Contract_Type','Column'
--GO
--sp_rename 'dbo.Cl_Project.Contract_Type','Drop_Contract_Type','Column'
--GO
--sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.Contract_Type','Drop_Contract_Type','Column'
--GO
--sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.Contract_Type','Drop_Contract_Type','Column'
--GO
--sp_rename 'dbo.Hg_Scale_Rate.Contract_Type','Drop_Contract_Type','Column'
--GO

--Pr_Garnishment_Type

Alter table dbo.Eo_Eor_Employee_Garnishment Add Garnishment_Type_Id TINYINT
GO

UPDATE Dbo.Eo_Eor_Employee_Garnishment
SET    garnishment_type_id = psr.garnishment_type_id
FROM   Dbo.Eo_Eor_Employee_Garnishment AS c
       JOIN Dbo.Pr_Garnishment_Type psr ON psr.garnishment_type = iif(c.garnishment_type IN ('CHILD_SUPPORT', 'SPOUSAL_SUPPORT'), 'SUPPORT',
                                                                  iif(c.garnishment_type IN ('OSETGARN', 'OTHER','OTHER_IRS','OTHER_STATE'), 'OTHERS', c.garnishment_type))

Go



--sp_rename 'dbo.Eo_Eor_Employee_Garnishment.Garnishment_Type','Drop_Garnishment_Type','Column'
--GO

--BENEFIT_SUB_PROJ
Alter table dbo.Cl_Project_Benefit_Grp Add Benefit_Sub_Project_Id TINYINT
GO

Update dbo.Cl_Project_Benefit_Grp Set Benefit_Sub_Project_Id=psr.Benefit_Sub_Project_Id From dbo.Cl_Project_Benefit_Grp As c Join dbo.Cl_Benefit_Sub_Project_Mapping psr ON psr.Benefit_Sub_Project=c.Benefit_Sub_Project
GO

--sp_rename 'dbo.Cl_Project_Benefit_Grp.Benefit_Sub_Project','Drop_Benefit_Sub_Project','Column'
--GO

--Benefit_Project
Alter table dbo.Cl_Project_Benefit_Grp Add Benefit_Project_Id TINYINT
GO

Update dbo.Cl_Project_Benefit_Grp Set Benefit_Project_Id=psr.Benefit_Project_Id From dbo.Cl_Project_Benefit_Grp As c Join dbo.Cl_Benefit_Project_Mapping psr ON psr.Benefit_Project=c.Benefit_Project
GO

--sp_rename 'dbo.Cl_Project_Benefit_Grp.Benefit_Project','Drop_Benefit_Project','Column'
--GO

--Budget
Alter table dbo.Hg_Meal_Penalty_Assignment Add Budget_Type_Id TINYINT
GO
Alter table dbo.Hg_Min_Call_Assignment Add Budget_Type_Id TINYINT
GO
Alter table dbo.Hg_Night_Premium_Assignment Add Budget_Type_Id TINYINT
GO
Alter table dbo.Hg_Prod_Fee_Assignment Add Budget_Type_Id TINYINT
GO
Alter table dbo.Hg_Rest_Violation_Rule_Assignment Add Budget_Type_Id TINYINT
GO
Alter table dbo.As_Expense_Assignment Add Budget_Type_Id TINYINT
GO
Alter table dbo.Fr_Fringe_Rule_Assignment Add Budget_Type_Id TINYINT
GO
Alter table dbo.Hg_Change_Of_Day_Rule_Assignment Add Budget_Type_Id TINYINT
GO
Alter table dbo.Hg_Rule_Assignment Add Budget_Type_Id TINYINT
GO
Alter table dbo.Pa_Batch_Expense_Costcode_Mapping Add Budget_Type_Id TINYINT
GO
Alter table dbo.Cl_Project Add Budget_Type_Id TINYINT
GO
Alter table dbo.Hg_Consec_Day_Rule_Assignment Add Budget_Type_Id TINYINT
GO
Alter table dbo.Pa_Batch_Other_Pay_Costcode_Mapping Add Budget_Type_Id TINYINT
GO
Alter table dbo.As_Other_Pay_Assignment Add Budget_Type_Id TINYINT
GO

Update dbo.Hg_Meal_Penalty_Assignment Set Budget_Type_Id=psr.Budget_Type_Id From dbo.Hg_Meal_Penalty_Assignment As c Join dbo.Cl_Budget_Type psr ON psr.Budget_Type=c.Budget
GO
Update dbo.Hg_Min_Call_Assignment Set Budget_Type_Id=psr.Budget_Type_Id From dbo.Hg_Min_Call_Assignment As c Join dbo.Cl_Budget_Type psr ON psr.Budget_Type=c.Budget
GO
Update dbo.Hg_Night_Premium_Assignment Set Budget_Type_Id=psr.Budget_Type_Id From dbo.Hg_Night_Premium_Assignment As c Join dbo.Cl_Budget_Type psr ON psr.Budget_Type=c.Budget
GO
Update dbo.Hg_Prod_Fee_Assignment Set Budget_Type_Id=psr.Budget_Type_Id From dbo.Hg_Prod_Fee_Assignment As c Join dbo.Cl_Budget_Type psr ON psr.Budget_Type=c.Budget
GO
Update dbo.Hg_Rest_Violation_Rule_Assignment Set Budget_Type_Id=psr.Budget_Type_Id From dbo.Hg_Rest_Violation_Rule_Assignment As c Join dbo.Cl_Budget_Type psr ON psr.Budget_Type=c.Budget
GO
Update dbo.As_Expense_Assignment Set Budget_Type_Id=psr.Budget_Type_Id From dbo.As_Expense_Assignment As c Join dbo.Cl_Budget_Type psr ON psr.Budget_Type=c.Budget
GO
Update dbo.Fr_Fringe_Rule_Assignment Set Budget_Type_Id=psr.Budget_Type_Id From dbo.Fr_Fringe_Rule_Assignment As c Join dbo.Cl_Budget_Type psr ON psr.Budget_Type=c.Budget
GO
Update dbo.Hg_Change_Of_Day_Rule_Assignment Set Budget_Type_Id=psr.Budget_Type_Id From dbo.Hg_Change_Of_Day_Rule_Assignment As c Join dbo.Cl_Budget_Type psr ON psr.Budget_Type=c.Budget
GO
Update dbo.Hg_Rule_Assignment Set Budget_Type_Id=psr.Budget_Type_Id From dbo.Hg_Rule_Assignment As c Join dbo.Cl_Budget_Type psr ON psr.Budget_Type=c.Budget
GO
Update dbo.Pa_Batch_Expense_Costcode_Mapping Set Budget_Type_Id=psr.Budget_Type_Id From dbo.Pa_Batch_Expense_Costcode_Mapping As c Join dbo.Cl_Budget_Type psr ON psr.Budget_Type=c.Budget
GO
Update dbo.Cl_Project Set Budget_Type_Id=psr.Budget_Type_Id From dbo.Cl_Project As c Join dbo.Cl_Budget_Type psr ON psr.Budget_Type=c.Budget
GO
Update dbo.Hg_Consec_Day_Rule_Assignment Set Budget_Type_Id=psr.Budget_Type_Id From dbo.Hg_Consec_Day_Rule_Assignment As c Join dbo.Cl_Budget_Type psr ON psr.Budget_Type=c.Budget
GO
Update dbo.Pa_Batch_Other_Pay_Costcode_Mapping Set Budget_Type_Id=psr.Budget_Type_Id From dbo.Pa_Batch_Other_Pay_Costcode_Mapping As c Join dbo.Cl_Budget_Type psr ON psr.Budget_Type=c.Budget
GO
Update dbo.As_Other_Pay_Assignment Set Budget_Type_Id=psr.Budget_Type_Id From dbo.As_Other_Pay_Assignment As c Join dbo.Cl_Budget_Type psr ON psr.Budget_Type=c.Budget
GO

--sp_rename 'dbo.Hg_Meal_Penalty_Assignment.Budget','Drop_Budget','Column'
--GO
--sp_rename 'dbo.Hg_Min_Call_Assignment.Budget','Drop_Budget','Column'
--GO
--sp_rename 'dbo.Hg_Night_Premium_Assignment.Budget','Drop_Budget','Column'
--GO
--sp_rename 'dbo.Hg_Prod_Fee_Assignment.Budget','Drop_Budget','Column'
--GO
--sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.Budget','Drop_Budget','Column'
--GO
--sp_rename 'dbo.As_Expense_Assignment.Budget','Drop_Budget','Column'
--GO
--sp_rename 'dbo.Fr_Fringe_Rule_Assignment.Budget','Drop_Budget','Column'
--GO
--sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.Budget','Drop_Budget','Column'
--GO
--sp_rename 'dbo.Hg_Rule_Assignment.Budget','Drop_Budget','Column'
--GO
--sp_rename 'dbo.Pa_Batch_Expense_Costcode_Mapping.Budget','Drop_Budget','Column'
--GO
--sp_rename 'dbo.Cl_Project.Budget','Drop_Budget','Column'
--GO
--sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.Budget','Drop_Budget','Column'
--GO
--sp_rename 'dbo.Pa_Batch_Other_Pay_Costcode_Mapping.Budget','Drop_Budget','Column'
--GO
--sp_rename 'dbo.As_Other_Pay_Assignment.Budget','Drop_Budget','Column'
--GO

--Am Department
ALTER TABLE dbo.Em_Project_Employee ADD Department_Id TINYINT
GO
ALTER TABLE dbo.Cl_Project ADD Department_Id TINYINT
GO
ALTER TABLE dbo.Cl_Client ADD Department_Id TINYINT
GO

UPDATE dbo.Em_Project_Employee
SET Department_Id = lkp.Department_Id
FROM dbo.Em_Project_Employee c JOIN dbo.Cl_Department lkp ON lkp.Department_Name=c.Am_Dept
GO
UPDATE dbo.Cl_Project
SET Department_Id = lkp.Department_Id
FROM dbo.Cl_Project c JOIN dbo.Cl_Department lkp ON lkp.Department_Name=c.Am_Dept
GO
UPDATE dbo.Cl_Client
SET Department_Id = lkp.Department_Id
FROM dbo.Cl_Client c JOIN dbo.Cl_Department lkp ON lkp.Department_Name=c.Am_Dept
GO

--sp_rename 'dbo.Em_Project_Employee.Am_Dept','Drop_Am_Dept', 'Column'
--GO
--sp_rename 'dbo.Cl_Project.Am_Dept','Drop_Am_Dept', 'Column'
--GO
--sp_rename 'dbo.Cl_Client.Am_Dept','Drop_Am_Dept', 'Column'
--GO


--Client_Type
Alter table dbo.Cl_Client Add Client_Type_Id TINYINT
GO

Update dbo.Cl_Client Set Client_Type_Id=psr.Client_Type_Id From dbo.Cl_Client As c Join dbo.Cl_Client_Type psr ON psr.Client_Type=c.Client_Type
GO

--sp_rename 'dbo.Cl_Client.Client_Type','Drop_Client_Type','Column'
--GO

--Project Category
Alter table dbo.Hg_Meal_Penalty_Assignment Add Project_Category_Id TINYINT
GO
Alter table dbo.Hg_Min_Call_Assignment Add Project_Category_Id TINYINT
GO
Alter table dbo.Hg_Night_Premium_Assignment Add Project_Category_Id TINYINT
GO
Alter table dbo.Hg_Prod_Fee_Assignment Add Project_Category_Id TINYINT
GO
Alter table dbo.Hg_Rest_Violation_Rule_Assignment Add Project_Category_Id TINYINT
GO
Alter table dbo.Fr_Fringe_Rule_Assignment Add Project_Category_Id TINYINT
GO
Alter table dbo.Hg_Change_Of_Day_Rule_Assignment Add Project_Category_Id TINYINT
GO
Alter table dbo.Hg_Rule_Assignment Add Project_Category_Id TINYINT
GO
Alter table dbo.Cl_Project Add Project_Category_Id TINYINT
GO
Alter table dbo.Hg_Consec_Day_Rule_Assignment Add Project_Category_Id TINYINT
GO

Update dbo.Hg_Meal_Penalty_Assignment Set Project_Category_Id=psr.Project_Category_Id From dbo.Hg_Meal_Penalty_Assignment As c Join dbo.Cl_Project_Category psr ON psr.Project_Category=c.Project_Category
GO
Update dbo.Hg_Min_Call_Assignment Set Project_Category_Id=psr.Project_Category_Id From dbo.Hg_Min_Call_Assignment As c Join dbo.Cl_Project_Category psr ON psr.Project_Category=c.Project_Category
GO
Update dbo.Hg_Night_Premium_Assignment Set Project_Category_Id=psr.Project_Category_Id From dbo.Hg_Night_Premium_Assignment As c Join dbo.Cl_Project_Category psr ON psr.Project_Category=c.Project_Category
GO
Update dbo.Hg_Prod_Fee_Assignment Set Project_Category_Id=psr.Project_Category_Id From dbo.Hg_Prod_Fee_Assignment As c Join dbo.Cl_Project_Category psr ON psr.Project_Category=c.Project_Category
GO
Update dbo.Hg_Rest_Violation_Rule_Assignment Set Project_Category_Id=psr.Project_Category_Id From dbo.Hg_Rest_Violation_Rule_Assignment As c Join dbo.Cl_Project_Category psr ON psr.Project_Category=c.Project_Category
GO
Update dbo.Fr_Fringe_Rule_Assignment Set Project_Category_Id=psr.Project_Category_Id From dbo.Fr_Fringe_Rule_Assignment As c Join dbo.Cl_Project_Category psr ON psr.Project_Category=c.Project_Category
GO
Update dbo.Hg_Change_Of_Day_Rule_Assignment Set Project_Category_Id=psr.Project_Category_Id From dbo.Hg_Change_Of_Day_Rule_Assignment As c Join dbo.Cl_Project_Category psr ON psr.Project_Category=c.Project_Category
GO
Update dbo.Hg_Rule_Assignment Set Project_Category_Id=psr.Project_Category_Id From dbo.Hg_Rule_Assignment As c Join dbo.Cl_Project_Category psr ON psr.Project_Category=c.Project_Category
GO
Update dbo.Cl_Project Set Project_Category_Id=psr.Project_Category_Id From dbo.Cl_Project As c Join dbo.Cl_Project_Category psr ON psr.Project_Category=c.Project_Category
GO
Update dbo.Hg_Consec_Day_Rule_Assignment Set Project_Category_Id=psr.Project_Category_Id From dbo.Hg_Consec_Day_Rule_Assignment As c Join dbo.Cl_Project_Category psr ON psr.Project_Category=c.Project_Category
GO

--sp_rename 'dbo.Hg_Meal_Penalty_Assignment.Project_Category','Drop_Project_Category','Column'
--GO
--sp_rename 'dbo.Hg_Min_Call_Assignment.Project_Category','Drop_Project_Category','Column'
--GO
--sp_rename 'dbo.Hg_Night_Premium_Assignment.Project_Category','Drop_Project_Category','Column'
--GO
--sp_rename 'dbo.Hg_Prod_Fee_Assignment.Project_Category','Drop_Project_Category','Column'
--GO
--sp_rename 'dbo.Hg_Rest_Violation_Rule_Assignment.Project_Category','Drop_Project_Category','Column'
--GO
--sp_rename 'dbo.Fr_Fringe_Rule_Assignment.Project_Category','Drop_Project_Category','Column'
--GO
--sp_rename 'dbo.Hg_Change_Of_Day_Rule_Assignment.Project_Category','Drop_Project_Category','Column'
--GO
--sp_rename 'dbo.Hg_Rule_Assignment.Project_Category','Drop_Project_Category','Column'
--GO
--sp_rename 'dbo.Cl_Project.Project_Category','Drop_Project_Category','Column'
--GO
--sp_rename 'dbo.Hg_Consec_Day_Rule_Assignment.Project_Category','Drop_Project_Category','Column'
--GO



--marking deleted in su_lookup as these values moved to separate entity

UPDATE dbo.Su_Lookup SET Deleted=1
WHERE Lookup_Name IN ('AM-DEPARTMENT',
'BENEFIT_PROJ',
'BENEFIT_SUB_PROJ',
'BUDGET',
'CLIENT-TYPE',
'CONTRACT-TYPE',
'GARNISHMENT_TYPE',
'PROJECT-CATEGORY',
'PROJECT-SPECIAL-RULE')