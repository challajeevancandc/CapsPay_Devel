CREATE TABLE [CapsPay].[Hg_Union_Contract_Benefit_Group]
(
[Union_Contract_Benefit_Group_Id] [int] NOT NULL IDENTITY(1010, 1) NOT FOR REPLICATION,
[Union_Contract_Id] [int] NULL,
[Benefit_Group_Id] [tinyint] NULL,
[Effective_Date] [date] NULL,
[Union_Code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rate_Group] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Production_Code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Hg_Union_Contract_Benefit_Group_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Hg_Union_Contract_Benefit_Group_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Sag_Xml_Contract_Type_Id] [INT] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Hg_Union_Contract_Benefit_Group] PRIMARY KEY CLUSTERED
(
	[Union_Contract_Benefit_Group_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
GO
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Union_Contract_Benefit_Group] )
--)
--GO
CREATE NONCLUSTERED INDEX ix_Hg_Union_Contract_Benefit_Group_Benefit_Group_Id_Is_Deleted ON CapsPay.Hg_Union_Contract_Benefit_Group ( Benefit_Group_Id ASC  , Is_Deleted ASC )   INCLUDE ( Effective_Date , Union_Contract_Id)  ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Union_Contract_Benefit_Group_Union_Contract_Id_Effective_Date_Is_Deleted] ON [CapsPay].[Hg_Union_Contract_Benefit_Group] ([Union_Contract_Id], [Effective_Date], [Is_Deleted]) INCLUDE ([Benefit_Group_Id], [Rate_Group]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Union_Contract_Benefit_Group_Is_Deleted] ON [CapsPay].[Hg_Union_Contract_Benefit_Group] ([Is_Deleted]) INCLUDE ([Effective_Date], [Union_Contract_Id], [Rate_Group]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO	
ALTER TABLE [CapsPay].[Hg_Union_Contract_Benefit_Group] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Union_Contract_Benefit_Group_Benefit_Group_Id_Cc_Benefit_Group] FOREIGN KEY ([Benefit_Group_Id]) REFERENCES [CapsPay].[Cc_Benefit_Group] ([Benefit_Group_Id])
GO
ALTER TABLE [CapsPay].[Hg_Union_Contract_Benefit_Group] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Union_Contract_Benefit_Group_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO
