CREATE TABLE [CapsPay].[Hg_Scale_Rate]
(
[Scale_Rate_Id] [int] NOT NULL IDENTITY(529344, 1) NOT FOR REPLICATION,
[Schedule_Occupation_Id] [int] NULL,
[Work_Zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Prod] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Scale_Rate] [decimal] (16, 6) NULL,
[Distant_Scale_Rate] [decimal] (16, 6) NULL,
[Rate_Units] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Hourly_Scale_Rate] [decimal] (16, 6) NULL,
[Distant_Hourly_Scale_Rate] [decimal] (16, 6) NULL,
[Benefit_Hourly_Scale_Rate] [decimal] (16, 6) NULL,
[Hourly_Scale_Ot_Rate] [decimal] (16, 6) NULL CONSTRAINT [DF_Hg_Scale_Rate_Hourly_Scale_Ot_Rate] DEFAULT ((0.00)),
[Distant_Hourly_Scale_Ot_Rate] [decimal] (16, 6) NULL,
[Scale_Prod_Fee] [decimal] (16, 6) NULL CONSTRAINT [DF_Hg_Scale_Rate_Scale_Prod_Fee] DEFAULT ((0.00)),
[Distant_Scale_Prod_Fee] [decimal] (16, 6) NULL,
[Scale_Prod_Fee_Units] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Effective_Date] [date] NULL,
[Import_Datetime] [datetime] NULL,
[Import_File_Name] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Contract_Type_Id] [smallint] NULL,
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Is_Presumed_Salary] [BIT]  NULL CONSTRAINT [DF_Hg_Scale_Rate_Is_Presumed_Salary] DEFAULT ((0)),
[Presumed_Salary] [decimal] (9, 2) NULL
CONSTRAINT [PK_Hg_Scale_Rate] PRIMARY KEY CLUSTERED
(
	[Scale_Rate_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])

) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Scale_Rate] ADD CONSTRAINT [PK_Hg_Scale_Rate] PRIMARY KEY CLUSTERED  ([Scale_Rate_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Scale_Rate_Distant_Hourly_Scale_Rate] ON [CapsPay].[Hg_Scale_Rate] ([Distant_Hourly_Scale_Rate]) INCLUDE ([Benefit_Hourly_Scale_Rate], [Contract_Type_Id], [Distant_Hourly_Scale_Ot_Rate], [Distant_Scale_Prod_Fee], [Distant_Scale_Rate], [Effective_Date], [Hourly_Scale_Ot_Rate], [Hourly_Scale_Rate], [Import_Datetime], [Import_File_Name], [Is_Deleted], [Is_Prod], [Rate_Units], [Scale_Prod_Fee], [Scale_Prod_Fee_Units], [Scale_Rate], [Scale_Rate_Id], [Schedule_Occupation_Id], [Update_Count], [Updated_By], [Updated_On], [Work_Zone]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Scale_Rate_Distant_Hourly_Scale_Rate_Is_Deleted] ON [CapsPay].[Hg_Scale_Rate] ([Distant_Hourly_Scale_Rate], [Is_Deleted]) INCLUDE ([Benefit_Hourly_Scale_Rate], [Contract_Type_Id], [Distant_Hourly_Scale_Ot_Rate], [Distant_Scale_Prod_Fee], [Distant_Scale_Rate], [Effective_Date], [Hourly_Scale_Ot_Rate], [Hourly_Scale_Rate], [Import_Datetime], [Import_File_Name], [Is_Prod], [Rate_Units], [Scale_Prod_Fee], [Scale_Prod_Fee_Units], [Scale_Rate], [Scale_Rate_Id], [Schedule_Occupation_Id], [Update_Count], [Updated_By], [Updated_On], [Work_Zone]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Scale_Rate_Distant_Scale_Rate_Is_Deleted] ON [CapsPay].[Hg_Scale_Rate] ([Distant_Scale_Rate], [Is_Deleted]) INCLUDE ([Benefit_Hourly_Scale_Rate], [Contract_Type_Id], [Distant_Hourly_Scale_Ot_Rate], [Distant_Hourly_Scale_Rate], [Distant_Scale_Prod_Fee], [Effective_Date], [Hourly_Scale_Ot_Rate], [Hourly_Scale_Rate], [Import_Datetime], [Import_File_Name], [Is_Prod], [Rate_Units], [Scale_Prod_Fee], [Scale_Prod_Fee_Units], [Scale_Rate], [Scale_Rate_Id], [Schedule_Occupation_Id], [Update_Count], [Updated_By], [Updated_On], [Work_Zone]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Scale_Rate_Effective_Date] ON [CapsPay].[Hg_Scale_Rate] ([Effective_Date]) INCLUDE ([Schedule_Occupation_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Scale_Rate_Is_Deleted_Effective_Date] ON [CapsPay].[Hg_Scale_Rate] ([Is_Deleted], [Effective_Date]) INCLUDE ([Schedule_Occupation_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Scale_Rate_Schedule_Occupation_Id_Is_Deleted] ON [CapsPay].[Hg_Scale_Rate] ([Schedule_Occupation_Id], [Is_Deleted]) INCLUDE ([Benefit_Hourly_Scale_Rate], [Distant_Hourly_Scale_Ot_Rate], [Distant_Hourly_Scale_Rate], [Distant_Scale_Prod_Fee], [Distant_Scale_Rate], [Effective_Date], [Hourly_Scale_Ot_Rate], [Hourly_Scale_Rate], [Rate_Units], [Scale_Prod_Fee], [Scale_Prod_Fee_Units], [Scale_Rate], [Work_Zone]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Scale_Rate_Schedule_Occupation_Id_Is_Deleted_Effective_Date] ON [CapsPay].[Hg_Scale_Rate] ([Schedule_Occupation_Id], [Is_Deleted], [Effective_Date]) INCLUDE ([Contract_Type_Id], [Updated_On]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Scale_Rate] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Scale_Rate_Contract_Type_Id_Hg_Contract_Type] FOREIGN KEY ([Contract_Type_Id]) REFERENCES [CapsPay].[Hg_Contract_Type] ([Contract_Type_Id])
GO
ALTER TABLE [CapsPay].[Hg_Scale_Rate] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Scale_Rate_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
