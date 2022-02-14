CREATE TABLE [CapsPay].[Ps_Pay_Sheet](
	[Pay_Sheet_Id] [bigint] IDENTITY(1929624,1) NOT FOR REPLICATION NOT NULL,
	[Invoice_Group_Id] [bigint] NULL,
	[Eor_Employee_Id] [int] NULL,
	[Employee_Type_Id] [smallint] NULL,
	[Pay_Sheet_Reprint_Id] [bigint] NULL,
	[Pay_Date] [date] NULL,
	[State_W4_Effective_Date] [date] NULL,
	[Pay_Year] [int] NULL,
	[Pay_Year_Month] [int] NULL,
	[Pay_Period_D] [int] NULL,
	[Pay_Period_W] [int] NULL,
	[Pay_Period_Bw] [int] NULL,
	[Pay_Period_Sm] [int] NULL,
	[Pay_Period_M] [int] NULL,
	[Pay_Period_Q] [int] NULL,
	[Pay_Period_Sa] [int] NULL,
	[Project_Employee_Id] [int] NULL,
	[Ssn] [varchar](10) NULL,
	[Eor_Loan_Out_Corp_Id] [int] NULL,
	[Is_Pay_To_Agent] [bit] NULL,
	[Agent_Id] [int] NULL,
	[Pay_Frequency] [varchar](2) NULL,
	[Last_Name] [varchar](50) NULL,
	[First_Name] [varchar](50) NULL,
	[Middle_Initial] [varchar](2) NULL,
	[Payee] [varchar](200) NULL,
	[Eor_Employee_Address_Res_Id] [bigint] NULL,
	[Eor_Employee_Address_Mail_Id] [bigint] NULL,
	[Eor_Employee_W4_Fed_Id] [bigint] NULL,
	[Net_Amount] [decimal](18, 2) NULL,
	[Expense_Check_Number] [int] NULL,
	[Check_Number] [int] NULL,
	[Is_Error] [bit] NULL,
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL,
	[Created_On] [datetime] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
	[Is_Paper_Less] [tinyint] NULL,
	[Check_Memo] [varchar](150) NULL,
	[Is_Do_Not_Display_Checks] [bit] NOT NULL,
	[ECAD] [date] NULL,
	[File_Reference_Id] [varchar](200) NULL,
	[Fms_File_Uploaded_On] [datetime] NULL,
	[Is_Override] [bit] NULL,
	[StartTime] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
	[EndTime] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
 CONSTRAINT [PK_Ps_Pay_Sheet] PRIMARY KEY CLUSTERED 
(
	[Pay_Sheet_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([StartTime], [EndTime])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [Hist].[Ps_Pay_Sheet] )
)
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] ADD  CONSTRAINT [DF_Ps_Pay_Sheet_Pay_Period_D]  DEFAULT ((0)) FOR [Pay_Period_D]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] ADD  CONSTRAINT [DF_Ps_Pay_Sheet_Pay_Period_W]  DEFAULT ((0)) FOR [Pay_Period_W]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] ADD  CONSTRAINT [DF_Ps_Pay_Sheet_Pay_Period_Bw]  DEFAULT ((0)) FOR [Pay_Period_Bw]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] ADD  CONSTRAINT [DF_Ps_Pay_Sheet_Pay_Period_Sm]  DEFAULT ((0)) FOR [Pay_Period_Sm]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] ADD  CONSTRAINT [DF_Ps_Pay_Sheet_Pay_Period_M]  DEFAULT ((0)) FOR [Pay_Period_M]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] ADD  CONSTRAINT [DF_Ps_Pay_Sheet_Pay_Period_Q]  DEFAULT ((0)) FOR [Pay_Period_Q]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] ADD  CONSTRAINT [DF_Ps_Pay_Sheet_Pay_Period_Sa]  DEFAULT ((0)) FOR [Pay_Period_Sa]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] ADD  CONSTRAINT [DF_Ps_Pay_Sheet_Net_Amount]  DEFAULT ((0.00)) FOR [Net_Amount]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] ADD  CONSTRAINT [DF_Ps_Pay_Sheet_Is_Error]  DEFAULT ((0)) FOR [Is_Error]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] ADD  CONSTRAINT [DF_Ps_Pay_Sheet_Is_Deleted]  DEFAULT ((0)) FOR [Is_Deleted]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] ADD  CONSTRAINT [DF_Ps_Pay_Sheet_Update_Count]  DEFAULT ((0)) FOR [Update_Count]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] ADD  CONSTRAINT [DF_Ps_Pay_Sheet_Is_Do_Not_Display_Checks]  DEFAULT ((0)) FOR [Is_Do_Not_Display_Checks]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] ADD  CONSTRAINT [DF_Ps_Pay_Sheet_File_Reference_Id]  DEFAULT (NULL) FOR [File_Reference_Id]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] ADD  CONSTRAINT [DF_Ps_Pay_Sheet_Is_Override]  DEFAULT ((0)) FOR [Is_Override]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] ADD  DEFAULT (sysutcdatetime()) FOR [StartTime]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] ADD  DEFAULT (CONVERT([datetime2],'9999-12-31 23:59:59.9999999')) FOR [EndTime]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Pay_Sheet_Agent_Id_Ax_Agent] FOREIGN KEY([Agent_Id])
REFERENCES [CapsPay].[Ax_Agent] ([Agent_Id])
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] CHECK CONSTRAINT [FK_Ps_Pay_Sheet_Agent_Id_Ax_Agent]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Pay_Sheet_Employee_Type_Id_Aa_Employee_Type] FOREIGN KEY([Employee_Type_Id])
REFERENCES [CapsPay].[Aa_Employee_Type] ([Employee_Type_Id])
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] CHECK CONSTRAINT [FK_Ps_Pay_Sheet_Employee_Type_Id_Aa_Employee_Type]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Pay_Sheet_Eor_Employee_Address_Mail_Id_Eo_Eor_Employee_Address] FOREIGN KEY([Eor_Employee_Address_Mail_Id])
REFERENCES [CapsPay].[Eo_Eor_Employee_Address] ([Eor_Employee_Address_Id])
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] CHECK CONSTRAINT [FK_Ps_Pay_Sheet_Eor_Employee_Address_Mail_Id_Eo_Eor_Employee_Address]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Pay_Sheet_Eor_Employee_Address_Res_Id_Eo_Eor_Employee_Address] FOREIGN KEY([Eor_Employee_Address_Res_Id])
REFERENCES [CapsPay].[Eo_Eor_Employee_Address] ([Eor_Employee_Address_Id])
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] CHECK CONSTRAINT [FK_Ps_Pay_Sheet_Eor_Employee_Address_Res_Id_Eo_Eor_Employee_Address]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Pay_Sheet_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY([Eor_Employee_Id])
REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] CHECK CONSTRAINT [FK_Ps_Pay_Sheet_Eor_Employee_Id_Eo_Eor_Employee]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Pay_Sheet_Eor_Employee_W4_Fed_Id_Eo_Eor_Employee_W4_Fed] FOREIGN KEY([Eor_Employee_W4_Fed_Id])
REFERENCES [CapsPay].[Eo_Eor_Employee_W4_Fed] ([Eor_Employee_W4_Fed_Id])
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] CHECK CONSTRAINT [FK_Ps_Pay_Sheet_Eor_Employee_W4_Fed_Id_Eo_Eor_Employee_W4_Fed]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Pay_Sheet_Eor_Loan_Out_Corp_Id_Eo_Eor_Loan_Out_Corp] FOREIGN KEY([Eor_Loan_Out_Corp_Id])
REFERENCES [CapsPay].[Eo_Eor_Loan_Out_Corp] ([Eor_Loan_Out_Corp_Id])
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] CHECK CONSTRAINT [FK_Ps_Pay_Sheet_Eor_Loan_Out_Corp_Id_Eo_Eor_Loan_Out_Corp]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Pay_Sheet_Invoice_Group_Id_Pr_Invoice_Group] FOREIGN KEY([Invoice_Group_Id])
REFERENCES [CapsPay].[Pr_Invoice_Group] ([Invoice_Group_Id])
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] CHECK CONSTRAINT [FK_Ps_Pay_Sheet_Invoice_Group_Id_Pr_Invoice_Group]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Pay_Sheet_Pay_Sheet_Reprint_Id_Ps_Pay_Sheet] FOREIGN KEY([Pay_Sheet_Reprint_Id])
REFERENCES [CapsPay].[Ps_Pay_Sheet] ([Pay_Sheet_Id])
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] CHECK CONSTRAINT [FK_Ps_Pay_Sheet_Pay_Sheet_Reprint_Id_Ps_Pay_Sheet]
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Pay_Sheet_Project_Employee_Id_Em_Project_Employee] FOREIGN KEY([Project_Employee_Id])
REFERENCES [CapsPay].[Em_Project_Employee] ([Project_Employee_Id])
GO

ALTER TABLE [CapsPay].[Ps_Pay_Sheet] CHECK CONSTRAINT [FK_Ps_Pay_Sheet_Project_Employee_Id_Em_Project_Employee]
GO


