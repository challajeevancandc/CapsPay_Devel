CREATE TABLE [CapsPay].[Eo_Eor_Employee_Payment]
(
[Eor_Employee_Payment_Id] [int] NOT NULL IDENTITY(64119, 1) NOT FOR REPLICATION,
[Eor_Employee_Id] [int] NULL,
[Bank_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Bank_Route] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Acct_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Bank_Acct] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Limit_Amount] [decimal] (16, 2) NULL CONSTRAINT [DF_Eo_Eor_Employee_Payment_Limit_Amount] DEFAULT ((0.00)),
[Prenote_Status] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Prenote_Status_Date] [date] NULL,
[Sequence] [int] NULL CONSTRAINT [DF_Eo_Eor_Employee_Payment_Sequence] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Payment_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Eo_Eor_Employee_Payment_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Paperless_Check_Stub] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Payment_Is_Paperless_Check_Stub] DEFAULT ((0)),
[Split_By] [varchar] (2) NOT NULL CONSTRAINT [DF_Eo_Eor_Employee_Payment_Split_By]  DEFAULT ('F'),
[Percent_Amount] [TINYINT] NULL,
[Start_Time] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL CONSTRAINT DF_Eor_Employee_Payment_Start_Time DEFAULT (GETDATE()),
[End_Time] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL CONSTRAINT DF_Eor_Employee_Payment_End_Time DEFAULT (CONVERT([datetime2],'9999-12-31 23:59:59.9999999')),
 CONSTRAINT [PK_Eo_Eor_Employee_Payment] PRIMARY KEY CLUSTERED 
(
	[Eor_Employee_Payment_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Start_Time], [End_Time])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [Hist].[Eo_Eor_Employee_Payment] )
)
GO
--ALTER TABLE [CapsPay].[Eo_Eor_Employee_Payment] ADD CONSTRAINT [PK_Eo_Eor_Employee_Payment] PRIMARY KEY CLUSTERED ([Eor_Employee_Payment_Id]) ON [PRIMARY]
--GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Payment_Eor_Employee_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Payment] ([Eor_Employee_Id], [Is_Deleted]) INCLUDE ([Is_Paperless_Check_Stub]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Payment_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Payment] ([Is_Deleted]) INCLUDE ([Eor_Employee_Id], [Is_Paperless_Check_Stub]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Payment_Is_Deleted_Is_Paperless_Check_Stub] ON [CapsPay].[Eo_Eor_Employee_Payment] ([Is_Deleted], [Is_Paperless_Check_Stub]) INCLUDE ([Eor_Employee_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Payment] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Payment_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
