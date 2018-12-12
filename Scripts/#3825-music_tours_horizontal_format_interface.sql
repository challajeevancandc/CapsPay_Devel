-- Ticket #3825 : new interface deployment scripts for music tours horizontal format
IF NOT EXISTS (SELECT * FROM [CapsPay].[Vi_Incoming_Interface] WHERE Incoming_Interface_Id = 'MU-{TOUR}-Horizontal')
BEGIN
	INSERT [CapsPay].[Vi_Incoming_Interface] ([Incoming_Interface_Id], [Description], [Sort_Order], [Default_Union_Code], [Default_AM_Customer_Num], [Default_File_Location], [Default_Timecard_File_Format], [Default_Employee_File_Format], [Use_Employee_Home_Location_For_Work_Location], [Default_Work_Location], [Default_Prod_Job_Num]) VALUES (N'MU-{TOUR}-Horizontal', N'Music -> Tour -> Horizontal ', N'MUSIC TOUR Horizontal ', N'NON', N'', N'', N'*.xlsx', N'*.xlsx', 1, N'', N'')
END
ELSE
BEGIN
	PRINT 'no rows added, Music tour horizontal interface already exists'
END

IF NOT EXISTS (SELECT * FROM [CapsPay].[Vi_Incoming_Interface_Column_Mapping]  WHERE Incoming_Interface_Id = 'MU-{TOUR}-Horizontal')
BEGIN
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'MU-{TOUR}-Horizontal', N'JobNo ', N'cjobno', 0, N' ')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'MU-{TOUR}-Horizontal', N'NAME', N'full_name ', 0, N' ')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'MU-{TOUR}-Horizontal', N'SSN ', N'SSN ', 0, N' ')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'MU-{TOUR}-Horizontal', N'Home ZIP', N'home_zip', 0, N' ')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'MU-{TOUR}-Horizontal', N'Position', N'occupation', 0, N' ')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'MU-{TOUR}-Horizontal', N'CostCode', N'cost_code ', 0, N' ')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'MU-{TOUR}-Horizontal', N'Date', N'work_start_date ', 0, N' ')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'MU-{TOUR}-Horizontal', N'WorkState ', N'work_state', 0, N' ')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'MU-{TOUR}-Horizontal', N'Work ZIP', N'work_zip', 0, N' ')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'MU-{TOUR}-Horizontal', N'Amount', N'amount', 1, N' ')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'MU-{TOUR}-Horizontal', N'Per Diem - Non Taxable', N'Per Diem - Non Taxable', 1, N' ')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'MU-{TOUR}-Horizontal', N'Per Diem - Taxable', N'Per Diem - Taxable', 1, N' ')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'MU-{TOUR}-Horizontal', N'Per-Diem Advance', N'Per-Diem Advance', 1, N' ')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'MU-{TOUR}-Horizontal', N'Misc Deductions ', N'Misc Deductions ', 1, N' ')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'MU-{TOUR}-Horizontal', N'Reimbursement ', N'Reimbursement ', 1, N' ')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'MU-{TOUR}-Horizontal', N'401K', N'401K', 1, N' ')
	INSERT [CapsPay].[Vi_Incoming_Interface_Column_Mapping] ([Incoming_Interface_Id], [column_name_in], [column_name_out], [is_earnings_column], [pay_type]) VALUES (N'MU-{TOUR}-Horizontal', N'Notes ', N'Notes ', 0, N' ')
END
ELSE
BEGIN
	PRINT 'no rows added, Music tour horizontal interface column mapping already exists'
END
