--CPAY-2351: New Interface Format: AEG Presents TCP 
--select * from capspay.cl_client where Am_Customer_Num = 'AEGP01'
--SELECT * FROM [CapsPay].[Vi_Incoming_Interface] Where Incoming_Interface_Id ='LV-AEGP01-TCP'
--update [CapsPay].[Vi_Incoming_Interface] set [Description] = 'LiveVenue -> AEG -> AEG Presents TCP (AEGP01)'  Where Incoming_Interface_Id ='LV-AEGP01-TCP'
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
           ('LV-AEGP01-TCP'                          
           ,'LiveVenue -> AEG -> AEG Presents TCP (AEGP01)'  
           ,'LVAA-AEGP01-TCP'  
           ,'NON'
           ,''
           ,''
           ,'*.xls'
           ,'*.csv'
           ,0
           ,''
           ,'')
GO

--select * from [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping] where Incoming_Interface_Id ='LV-AEGP01-TCP'
--select * from [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping] where [column_name_out] like '%guarantee%'
--select distinct pay_type from [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','Name','full_name',0,'')
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','SSN','SSN',0,'')
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','Venue','client_production_job_description',0,'')
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','Event','cost_code_description                                                                               ',0,'')
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','Start Date','work_start_date',0,'')
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','Occupation','occ_code',0,'')
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','Subledger','cost_code',0,'')
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','Hourly Rate','hourly_rate',0,'')
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','Rate','hourly_rate',0,'')
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','ST HRS','straight_time_hours',1,'10')
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','O/T HRS','overtime_hours',1,'15')
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','D/T HRS','double_time_hours',1,'20')
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','Non-Worked Hours','Guarantee_Hours',1,'804')
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','Total Hours','total_hours',1,'')
--INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
--VALUES('LV-AEGP01-TCP','Per Diem','per_diem_nontaxable',1,'')
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','Misc Pay','miscellaneous_pay_taxable',1,'')
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','Total Gross','total_gross',1,'')
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','ST Hours ','straight_time_hours',1,'10')
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','D/T Hours','double_time_hours',1,'20')
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','O/T Hours','overtime_hours',1,'15')
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','ST  HRS','straight_time_hours',1,'10')
INSERT INTO [CAPSPAY].[Vi_Incoming_Interface_Column_Mapping]([Incoming_Interface_Id],[column_name_in],[column_name_out],[is_earnings_column],[pay_type])
VALUES('LV-AEGP01-TCP','Employee ID','employee_id',0,'')


