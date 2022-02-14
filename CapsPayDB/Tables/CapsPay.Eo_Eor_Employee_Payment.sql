CREATE TABLE [CapsPay].[Eo_Eor_Employee_Payment](
	[Eor_Employee_Payment_Id] [int] IDENTITY(64119,1) NOT FOR REPLICATION NOT NULL,
	[Eor_Employee_Id] [int] NULL,
	[Bank_Name] [varchar](45) NULL,
	[Bank_Route] [varchar](15) NULL,
	[Acct_Type] [varchar](10) NULL,
	[Bank_Acct] [varchar](20) NULL,
	[Limit_Amount] [decimal](16, 2) NULL,
	[Prenote_Status] [varchar](2) NULL,
	[Prenote_Status_Date] [date] NULL,
	[Sequence] [int] NULL,
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL,
	[Created_On] [datetime] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
	[Is_Paperless_Check_Stub] [bit] NULL,
	[Split_By] [varchar](2) NOT NULL,
	[Percent_Amount] [tinyint] NULL,
	[StartTime] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
	[EndTime] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
 CONSTRAINT [PK_Eo_Eor_Employee_Payment] PRIMARY KEY CLUSTERED 
(
	[Eor_Employee_Payment_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([StartTime], [EndTime])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [Hist].[Eo_Eor_Employee_Payment] )
)
GO

ALTER TABLE [CapsPay].[Eo_Eor_Employee_Payment] ADD  CONSTRAINT [DF_Eo_Eor_Employee_Payment_Limit_Amount]  DEFAULT ((0.00)) FOR [Limit_Amount]
GO

ALTER TABLE [CapsPay].[Eo_Eor_Employee_Payment] ADD  CONSTRAINT [DF_Eo_Eor_Employee_Payment_Sequence]  DEFAULT ((0)) FOR [Sequence]
GO

ALTER TABLE [CapsPay].[Eo_Eor_Employee_Payment] ADD  CONSTRAINT [DF_Eo_Eor_Employee_Payment_Is_Deleted]  DEFAULT ((0)) FOR [Is_Deleted]
GO

ALTER TABLE [CapsPay].[Eo_Eor_Employee_Payment] ADD  CONSTRAINT [DF_Eo_Eor_Employee_Payment_Update_Count]  DEFAULT ((0)) FOR [Update_Count]
GO

ALTER TABLE [CapsPay].[Eo_Eor_Employee_Payment] ADD  CONSTRAINT [DF_Eo_Eor_Employee_Payment_Is_Paperless_Check_Stub]  DEFAULT ((0)) FOR [Is_Paperless_Check_Stub]
GO

ALTER TABLE [CapsPay].[Eo_Eor_Employee_Payment] ADD  CONSTRAINT [DF_Eo_Eor_Employee_Payment_Split_By]  DEFAULT ('F') FOR [Split_By]
GO

ALTER TABLE [CapsPay].[Eo_Eor_Employee_Payment] ADD  DEFAULT (sysutcdatetime()) FOR [StartTime]
GO

ALTER TABLE [CapsPay].[Eo_Eor_Employee_Payment] ADD  DEFAULT (CONVERT([datetime2],'9999-12-31 23:59:59.9999999')) FOR [EndTime]
GO

ALTER TABLE [CapsPay].[Eo_Eor_Employee_Payment]  WITH NOCHECK ADD  CONSTRAINT [FK_Eo_Eor_Employee_Payment_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY([Eor_Employee_Id])
REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO

ALTER TABLE [CapsPay].[Eo_Eor_Employee_Payment] CHECK CONSTRAINT [FK_Eo_Eor_Employee_Payment_Eor_Employee_Id_Eo_Eor_Employee]
GO


