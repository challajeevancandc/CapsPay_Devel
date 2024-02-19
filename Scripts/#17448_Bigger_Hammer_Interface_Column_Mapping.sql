/*
DEV>>use Caps_Pay_Payroll_DEV_Redesign ---->>cpas-db-dev1.dev.aws.castandcrew.com
QA>>use Caps_Pay_Payroll_Test  ---->>cpas-db-dev1.dev.aws.castandcrew.com
Staging >> use Caps_Pay_Payroll_Stage ---->>AWSWVSCPASSQL3
Prod-Report >> use caps_pay_payroll_prod ---->>pcpaydb1-rpt.prod.aws.castandcrew.com
Prod-W2 >> use caps_pay_payroll_prod ---->>AWSWVPCPAYWDB1.corp.castandcrew.com
*/
-- select * from [CapsPay].[Vi_Incoming_Interface] where [Incoming_Interface_Id] ='BIGGER_HAMMER'
--DELETE [CapsPay].[Vi_Incoming_Interface] Where Incoming_Interface_Id ='BIGGER_HAMMER'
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
           ('BIGGER_HAMMER'                          
           ,'Bigger Hammer'  
           ,'BIGGER_HAMMER'  
           ,'NON'
           ,''
           ,''
           ,'*.txt'
           ,'*.txt'
           ,0
           ,''
           ,'')
GO
--select * from  CapsPay.Vi_Incoming_Interface_Column_Mapping Where  Incoming_Interface_Id ='BIGGER_HAMMER'
--DELETE CapsPay.Vi_Incoming_Interface_Column_Mapping Where Incoming_Interface_Id ='BIGGER_HAMMER'
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','Client ID','client_id',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','Project ID','project_id',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','Project Title','project_title',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','Adviser','adviser',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','Product','product',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','Location Description','location_description',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','Payee Number','payee_number',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','FSO Number','fso_number',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','Union','union',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','Occupation','Occupation',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','Local','local',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','401K Percentage','401k_percentage',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','Date','date',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','Work State','work_state',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','Work Locality','work_city',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','Pay Code','earnings_code',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','Hours/Units','hours',1,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','Rate','rate',1,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','Job ID','job_id',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','Account Number','account_number',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','Payee Name','last_first_name',0,'')
INSERT INTO CapsPay.Vi_Incoming_Interface_Column_Mapping (Incoming_Interface_Id, column_name_in, column_name_out, is_earnings_column, pay_type) VALUES	('BIGGER_HAMMER','Line Total','total_gross',0,'')

GO

