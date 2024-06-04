/*
DEV>>use Caps_Pay_Payroll_DEV_Redesign ---->>cpas-db-dev1.dev.aws.castandcrew.com
QA>>use Caps_Pay_Payroll_Test  ---->>cpas-db-dev1.dev.aws.castandcrew.com
Staging >> use Caps_Pay_Payroll_Stage ---->>AWSWVSCPASSQL3
Prod-Report >> use caps_pay_payroll_prod ---->>pcpaydb1-rpt.prod.aws.castandcrew.com
Prod-W2 >> use caps_pay_payroll_prod ---->>AWSWVPCPAYWDB1.corp.castandcrew.com
*/
--SELECT * FROM [CapsPay].[Vi_Incoming_Interface] Where Incoming_Interface_Id ='MU-{TOUR}-PAYROLL'
--DELETE [CapsPay].[Vi_Incoming_Interface] Where Incoming_Interface_Id ='MU-{TOUR}-PAYROLL'
INSERT INTO [CapsPay].[Vi_Incoming_Interface]
           ([Incoming_Interface_Id]
           ,[Description]
           ,[Sort_Order]
           ,[Default_Union_Code]
           ,[Default_AM_Customer_Num]
           ,[Default_File_Location]
           ,[Default_Timecard_File_Format]
           ,[Default_Employee_File_Format]
           ,[Use_Employee_Home_Location_For_Work_Location]
           ,[Default_Work_Location]
           ,[Default_Prod_Job_Num])
     VALUES
           ('MU-{TOUR}-PAYROLL'                          
           ,'Music -> Tour -> Payroll'  
           ,'MUSIC TOUR Payroll'  
           ,'NON'
           ,''
           ,''
           ,'*.xls'
           ,'*.csv'
           ,1
           ,''
           ,'')
GO
--Select * FROM CapsPay.Vi_Incoming_Interface_Column_Mapping Where Incoming_Interface_Id ='MU-{TOUR}-PAYROLL'
--DELETE CapsPay.Vi_Incoming_Interface_Column_Mapping Where Incoming_Interface_Id ='MU-{TOUR}-PAYROLL'
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('MU-{TOUR}-PAYROLL','Project Name','project_name',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('MU-{TOUR}-PAYROLL','LEGAL NAME','full_name',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('MU-{TOUR}-PAYROLL','SSN (Full)','SSN',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('MU-{TOUR}-PAYROLL','Home State Zip Code','home_zip',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('MU-{TOUR}-PAYROLL','Position/Job Title','Occupation',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('MU-{TOUR}-PAYROLL','Date','work_start_date',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('MU-{TOUR}-PAYROLL','WorkState','work_state',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('MU-{TOUR}-PAYROLL','Work ZIP','work_zip',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('MU-{TOUR}-PAYROLL','Amount','amount',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('MU-{TOUR}-PAYROLL','Per Diem - Non Taxable','Per Diem - Non Taxable',1,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('MU-{TOUR}-PAYROLL','Per Diem-Taxable','Per Diem - Taxable',1,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('MU-{TOUR}-PAYROLL','Reimbursement/Other Pay','Reimbursement',1,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('MU-{TOUR}-PAYROLL','Salary Advance Deduction','salary_advance_deduction',1,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('MU-{TOUR}-PAYROLL','Per-Diem Advance Deduction','per_diem_advance_deduction',1,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('MU-{TOUR}-PAYROLL','Other Employee Deduction','other_employee_deduction',1,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('MU-{TOUR}-PAYROLL','401K','401K',1,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('MU-{TOUR}-PAYROLL','Notes','Notes',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('MU-{TOUR}-PAYROLL','CostCode/GL Code','cost_code',0,'')
GO

