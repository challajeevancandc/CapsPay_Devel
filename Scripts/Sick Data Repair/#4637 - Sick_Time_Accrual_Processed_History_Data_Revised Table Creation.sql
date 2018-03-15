SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Revised](
	[Processeed_History_Id] [INT] IDENTITY(19199,1) NOT FOR REPLICATION NOT NULL,
	[Client_Id] [INT] NULL,
	[Eor_Employee_Id] [INT] NULL,
	[Work_State] [VARCHAR](50) NULL,
	[City] [VARCHAR](100) NULL,
	[Total_Worked_Hours] [DECIMAL](18, 6) NULL,
	[Total_Sick_Time_Availble] [DECIMAL](18, 6) NULL,
	[Total_Sick_Time_Taken] [DECIMAL](18, 6) NULL,
	[Last_Worked_Date] [DATE] NULL,
	[Last_Paid_Date] [DATE] NULL,
	[Rehire_Date] [DATE] NULL,
	[Last_Run_Date] [DATE] NULL,
	[Num_Worked_Days] [INT] NULL,
	[Is_Eligible] [BIT] NULL,
	[prev_year_sick_time_available] [DECIMAL](18, 6) NULL,
	[partial_hours] [DECIMAL](18, 6) NULL,
	[rule_id] [INT] NULL,
	[is_deleted] [BIT] NOT NULL,
	[processed_week_number] [INT] NULL,
 CONSTRAINT [PK_Sick_Time_Accrual_Processed_History_Data_Revised] PRIMARY KEY CLUSTERED 
(
	[Processeed_History_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Revised] ADD  CONSTRAINT [DF_Sick_Time_Accrual_Processed_History_Data_Revised_Num_Worked_Days]  DEFAULT ((0)) FOR [Num_Worked_Days]
GO

ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Revised] ADD  CONSTRAINT [DF_Sick_Time_Accrual_Processed_History_Data_Revised_Is_Eligible]  DEFAULT ((0)) FOR [Is_Eligible]
GO

ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Revised] ADD  DEFAULT ((0)) FOR [prev_year_sick_time_available]
GO

ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Revised] ADD  CONSTRAINT [DF__Sick_Time__is_de__Sick_Time_Accrual_Processed_History_Data_Revised]  DEFAULT ((0)) FOR [is_deleted]
GO

ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Revised]  WITH NOCHECK ADD  CONSTRAINT [FK_Sick_Time_Accrual_Processed_History_Data_Revised_Client_Id_Cl_Client] FOREIGN KEY([Client_Id])
REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO

ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Revised] CHECK CONSTRAINT [FK_Sick_Time_Accrual_Processed_History_Data_Revised_Client_Id_Cl_Client]
GO

ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Revised]  WITH NOCHECK ADD  CONSTRAINT [FK_Sick_Time_Accrual_Processed_History_Data_Revised_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY([Eor_Employee_Id])
REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO

ALTER TABLE [CapsPay].[Sick_Time_Accrual_Processed_History_Data_Revised] CHECK CONSTRAINT [FK_Sick_Time_Accrual_Processed_History_Data_Revised_Eor_Employee_Id_Eo_Eor_Employee]
GO