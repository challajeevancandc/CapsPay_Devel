CREATE TABLE [CapsPay].[Ps_Payment](
	[Ps_Payment_Id] [bigint] IDENTITY(2826997,1) NOT FOR REPLICATION NOT NULL,
	[Pay_Sheet_Id] [bigint] NULL,
	[Bank_Id] [tinyint] NULL,
	[Ps_Payment_Void_From_Id] [bigint] NULL,
	[Ps_Payment_Reissue_From_Id] [bigint] NULL,
	[Payment_Type] [varchar](1) NULL,
	[Is_Sep_Expense] [bit] NULL,
	[Payment_Status] [varchar](1) NULL,
	[Payment_Number] [smallint] NULL,
	[Amount] [decimal](18, 2) NULL,
	[Check_Number] [int] NULL,
	[Bank_Name] [varchar](45) NULL,
	[Bank_Route] [varchar](15) NULL,
	[Acct_Type] [varchar](10) NULL,
	[Bank_Acct] [varchar](20) NULL,
	[Limit_Amount] [decimal](18, 2) NULL,
	[Memo_Line] [varchar](80) NULL,
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL,
	[Created_On] [datetime] NULL,
	[Cleared_Datetime] [datetime] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
	[Timecard_Header_Void_Id] [bigint] NULL,
	[Is_Sent_To_Bank] [bit] NOT NULL,
	[Dd_Batch_Num] [int] NULL,
	[Stop_Payment_Status_Id] [int] NULL,
	[Payment_Status_Id] [int] NULL,
	[Sent_To_Bank_On] [datetime] NULL,
	[StartTime] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
	[EndTime] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
 CONSTRAINT [PK_Ps_Payment] PRIMARY KEY CLUSTERED 
(
	[Ps_Payment_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([StartTime], [EndTime])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [Hist].[Ps_Payment] )
)
GO

ALTER TABLE [CapsPay].[Ps_Payment] ADD  CONSTRAINT [DF_Ps_Payment_Is_Sep_Expense]  DEFAULT ((0)) FOR [Is_Sep_Expense]
GO

ALTER TABLE [CapsPay].[Ps_Payment] ADD  CONSTRAINT [DF_Ps_Payment_Payment_Number]  DEFAULT ((0)) FOR [Payment_Number]
GO

ALTER TABLE [CapsPay].[Ps_Payment] ADD  CONSTRAINT [DF_Ps_Payment_Limit_Amount]  DEFAULT ((0.00)) FOR [Limit_Amount]
GO

ALTER TABLE [CapsPay].[Ps_Payment] ADD  CONSTRAINT [DF_Ps_Payment_Is_Deleted]  DEFAULT ((0)) FOR [Is_Deleted]
GO

ALTER TABLE [CapsPay].[Ps_Payment] ADD  CONSTRAINT [DF_Ps_Payment_Update_Count]  DEFAULT ((0)) FOR [Update_Count]
GO

ALTER TABLE [CapsPay].[Ps_Payment] ADD  DEFAULT ((0)) FOR [Is_Sent_To_Bank]
GO

ALTER TABLE [CapsPay].[Ps_Payment] ADD  DEFAULT (sysutcdatetime()) FOR [StartTime]
GO

ALTER TABLE [CapsPay].[Ps_Payment] ADD  DEFAULT (CONVERT([datetime2],'9999-12-31 23:59:59.9999999')) FOR [EndTime]
GO

ALTER TABLE [CapsPay].[Ps_Payment]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Payment_Bank_Id_Aa_Bank] FOREIGN KEY([Bank_Id])
REFERENCES [CapsPay].[Aa_Bank] ([Bank_Id])
GO

ALTER TABLE [CapsPay].[Ps_Payment] CHECK CONSTRAINT [FK_Ps_Payment_Bank_Id_Aa_Bank]
GO

ALTER TABLE [CapsPay].[Ps_Payment]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Payment_Pay_Sheet_Id_Ps_Pay_Sheet] FOREIGN KEY([Pay_Sheet_Id])
REFERENCES [CapsPay].[Ps_Pay_Sheet] ([Pay_Sheet_Id])
GO

ALTER TABLE [CapsPay].[Ps_Payment] CHECK CONSTRAINT [FK_Ps_Payment_Pay_Sheet_Id_Ps_Pay_Sheet]
GO

ALTER TABLE [CapsPay].[Ps_Payment]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Payment_Payment_Status_Id_Ps_Payment_Status] FOREIGN KEY([Payment_Status_Id])
REFERENCES [CapsPay].[Ps_Payment_Status] ([Payment_Status_Id])
GO

ALTER TABLE [CapsPay].[Ps_Payment] CHECK CONSTRAINT [FK_Ps_Payment_Payment_Status_Id_Ps_Payment_Status]
GO

ALTER TABLE [CapsPay].[Ps_Payment]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Payment_Ps_Payment_Reissue_From_Id_Ps_Payment] FOREIGN KEY([Ps_Payment_Reissue_From_Id])
REFERENCES [CapsPay].[Ps_Payment] ([Ps_Payment_Id])
GO

ALTER TABLE [CapsPay].[Ps_Payment] CHECK CONSTRAINT [FK_Ps_Payment_Ps_Payment_Reissue_From_Id_Ps_Payment]
GO

ALTER TABLE [CapsPay].[Ps_Payment]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Payment_Ps_Payment_Void_From_Id_Ps_Payment] FOREIGN KEY([Ps_Payment_Void_From_Id])
REFERENCES [CapsPay].[Ps_Payment] ([Ps_Payment_Id])
GO

ALTER TABLE [CapsPay].[Ps_Payment] CHECK CONSTRAINT [FK_Ps_Payment_Ps_Payment_Void_From_Id_Ps_Payment]
GO

ALTER TABLE [CapsPay].[Ps_Payment]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Payment_Stop_Payment_Status_Id_Ps_Stop_Payment_Status] FOREIGN KEY([Stop_Payment_Status_Id])
REFERENCES [CapsPay].[Ps_Stop_Payment_Status] ([Stop_Payment_Status_Id])
GO

ALTER TABLE [CapsPay].[Ps_Payment] CHECK CONSTRAINT [FK_Ps_Payment_Stop_Payment_Status_Id_Ps_Stop_Payment_Status]
GO

ALTER TABLE [CapsPay].[Ps_Payment]  WITH NOCHECK ADD  CONSTRAINT [FK_Ps_Payment_Timecard_Header_Void_Id_Tc_Timecard_Header] FOREIGN KEY([Timecard_Header_Void_Id])
REFERENCES [CapsPay].[Tc_Timecard_Header] ([Timecard_Header_Id])
GO

ALTER TABLE [CapsPay].[Ps_Payment] CHECK CONSTRAINT [FK_Ps_Payment_Timecard_Header_Void_Id_Tc_Timecard_Header]
GO


