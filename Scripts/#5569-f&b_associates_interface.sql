-- Ticket #5569 : new interface deployment scripts for F&B format
IF NOT EXISTS (SELECT * FROM [CapsPay].[Vi_Incoming_Interface] WHERE Incoming_Interface_Id = 'FB-{FB}')
BEGIN
	INSERT [CapsPay].[Vi_Incoming_Interface] ([Incoming_Interface_Id], [Description], [Sort_Order], [Default_Union_Code], [Default_AM_Customer_Num], [Default_File_Location], [Default_Timecard_File_Format], [Default_Employee_File_Format], [Use_Employee_Home_Location_For_Work_Location], [Default_Work_Location], [Default_Prod_Job_Num]) VALUES (N'FB-{FB}', N'F&B Associates', N'F&B Associates', N'NON', N'', N'', N'*.xlsx', N'*.xlsx', 1, N'', N'')
END
ELSE
BEGIN
	PRINT 'no rows added, F&B interface already exists'
END

IF NOT EXISTS (SELECT * FROM [CapsPay].[Vi_Incoming_Interface_Column_Mapping]  WHERE Incoming_Interface_Id = 'FB-{FB}')
BEGIN
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'FB-{FB}', 'LAST', 'last_name', 0, '')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'FB-{FB}', 'FIRST', 'first_name', 0, '')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'FB-{FB}', 'POSITION', 'occupation', 0, '')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'FB-{FB}', 'TAXABLE TIPS', 'taxable_tips', 1, '255')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'FB-{FB}', 'CREDIT CARD TIPS', 'credit_card_tips', 1, '255')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'FB-{FB}', 'Hours', 'total_hours', 1, '10')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'FB-{FB}', 'UNITS', 'straight_time_hours', 1, '10')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'FB-{FB}', 'RATE', 'hourly_rate', 0, '')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'FB-{FB}', 'TOTAL', 'total_paid', 0, '')
END
ELSE
BEGIN
	PRINT 'no rows added, F&B interface column mapping already exists'
END
