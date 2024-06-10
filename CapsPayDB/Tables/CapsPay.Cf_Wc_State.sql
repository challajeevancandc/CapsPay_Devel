CREATE TABLE [CapsPay].[Cf_Wc_State]
(
[Wc_State_Id] [int] NOT NULL IDENTITY(21672, 1) NOT FOR REPLICATION,
[Wc_Group_Id] [int] NULL,
[Wc_Code_Id] [smallint] NULL,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Effective_Date] [date] NULL CONSTRAINT [DF_Cf_Wc_State_Effective_Date] DEFAULT ('2010-01-01'),
[Import_Datetime] [datetime] NULL,
[Import_File_Name] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Based_On_Hours] [bit] NULL CONSTRAINT [DF_Cf_Wc_State_Is_Based_On_Hours] DEFAULT ((0)),
[Is_Exclude_Corp] [bit] NULL CONSTRAINT [DF_Cf_Wc_State_Is_Exclude_Corp] DEFAULT ((0)),
[Rate] [decimal] (16, 6) NULL CONSTRAINT [DF_Cf_Wc_State_Rate] DEFAULT ((0.0000)),
[Limit] [decimal] (16, 4) NULL CONSTRAINT [DF_Cf_Wc_State_Limit] DEFAULT ((0.0000)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cf_Wc_State_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cf_Wc_State_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Employee_Workers_Comp] [bit] NULL,
[sub_wc_code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cf_Wc_State] PRIMARY KEY CLUSTERED 
(
	[Wc_State_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cf_Wc_State] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Cf_Wc_State_Is_Deleted] ON [CapsPay].[Cf_Wc_State] ([Is_Deleted]) INCLUDE ([Effective_Date], [Is_Based_On_Hours], [Is_Employee_Workers_Comp], [Is_Exclude_Corp], [Limit], [Rate], [State], [sub_wc_code], [Wc_Code_Id], [Wc_Group_Id], [Wc_State_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cf_Wc_State_Is_Deleted_Is_Employee_Workers_Comp] ON [CapsPay].[Cf_Wc_State] ([Is_Deleted], [Is_Employee_Workers_Comp]) INCLUDE ([Effective_Date], [Rate], [State], [Wc_Code_Id], [Wc_Group_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cf_Wc_State_Is_Employee_Workers_Comp] ON [CapsPay].[Cf_Wc_State] ([Is_Employee_Workers_Comp]) INCLUDE ([Wc_Group_Id], [Wc_Code_Id], [State], [Effective_Date], [sub_wc_code]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cf_Wc_State_Is_Employee_Workers_Comp_Effective_Date] ON [CapsPay].[Cf_Wc_State] ([Is_Employee_Workers_Comp], [Effective_Date]) INCLUDE ([State], [Wc_Code_Id], [Wc_Group_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cf_Wc_State_Wc_Code_Id] ON [CapsPay].[Cf_Wc_State] ([Wc_Code_Id]) INCLUDE ([Wc_State_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_cf_wc_state_Wc_Group_Id_Is_Deleted] ON [CapsPay].[Cf_Wc_State] ([Wc_Group_Id], [Is_Deleted]) INCLUDE ([Is_Based_On_Hours], [Is_Employee_Workers_Comp], [Is_Exclude_Corp], [Limit], [Rate], [State], [Wc_Code_Id], [Wc_State_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_cf_wc_state_Wc_Group_Id_Is_Employee_Workers_Comp_Effective_Date ON CapsPay.Cf_Wc_State ( Wc_Group_Id, Is_Employee_Workers_Comp, Effective_Date) INCLUDE ( State , sub_wc_code , Wc_Code_Id) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_cf_wc_state_Wc_Group_Id_State_Is_Deleted] ON [CapsPay].[Cf_Wc_State] ([Wc_Group_Id], [State], [Is_Deleted]) INCLUDE ([Effective_Date], [Is_Employee_Workers_Comp], [Rate], [sub_wc_code], [Updated_On], [Wc_Code_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_cf_wc_state_Wc_State_Id] ON [CapsPay].[Cf_Wc_State] ([Wc_State_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cf_Wc_State] WITH NOCHECK ADD CONSTRAINT [FK_Cf_Wc_State_Wc_Code_Id_Cf_Wc_Code] FOREIGN KEY ([Wc_Code_Id]) REFERENCES [CapsPay].[Cf_Wc_Code] ([Wc_Code_Id])
GO
ALTER TABLE [CapsPay].[Cf_Wc_State] WITH NOCHECK ADD CONSTRAINT [FK_Cf_Wc_State_Wc_Group_Id_Cf_Wc_Group] FOREIGN KEY ([Wc_Group_Id]) REFERENCES [CapsPay].[Cf_Wc_Group] ([Wc_Group_Id])
GO
