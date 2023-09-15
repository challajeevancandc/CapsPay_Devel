/*
DEV>>use Caps_Pay_Payroll_DEV_Redesign ---->>cpas-db-dev1.dev.aws.castandcrew.com
QA>>use Caps_Pay_Payroll_Test  ---->>cpas-db-dev1.dev.aws.castandcrew.com
Staging >> use Caps_Pay_Payroll_Stage ---->>AWSWVSCPASSQL3
Prod-Report >> use caps_pay_payroll_prod ---->>pcpaydb1-rpt.prod.aws.castandcrew.com
Prod-W2 >> use caps_pay_payroll_prod ---->>AWSWVPCPAYWDB1.corp.castandcrew.com
*/
-- select * from [CapsPay].[Vi_Incoming_Interface] where [Incoming_Interface_Id] ='RABS'
DELETE [CapsPay].[Vi_Incoming_Interface] Where Incoming_Interface_Id ='RABS'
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
           ('RABS'                          
           ,'RABS-EXTRAS'  
           ,'RABS-EXTRAS'  
           ,'NON'
           ,''
           ,''
           ,'*.xls'
           ,'*.xlsx'
           ,0
           ,''
           ,'')
GO
--Select * FROM CapsPay.Vi_Incoming_Interface_Column_Mapping Where Incoming_Interface_Id ='RABS'
DELETE CapsPay.Vi_Incoming_Interface_Column_Mapping Where Incoming_Interface_Id ='RABS'
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('RABS','SSN','SSN',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('RABS','Last','Last_Name',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('RABS','First','First_Name',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('RABS','Rate','daily_rate',1,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('RABS','Guar. Hrs','Guarantee_Hours',1,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('RABS','Call Time','Time_In',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('RABS','Wrap Time','Time_Out',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('RABS','Overtime ','overtime',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('RABS','Rate Bump','bump',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('RABS','Net Hours','work_units',1,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('RABS','Est. Gross','Estimated_Gross',1,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('RABS','Union','union_code',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('RABS','Role Type','Occ_Code',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('RABS','Work Date','work_start_date',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('RABS','Work Loc','loc_code',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('RABS','DOB','birth_date',0,'')

GO

