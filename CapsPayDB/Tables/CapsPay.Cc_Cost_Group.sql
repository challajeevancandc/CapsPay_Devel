CREATE TABLE [CapsPay].[Cc_Cost_Group]
(
[Cost_Group_Id] [int] NOT NULL IDENTITY(3255, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
[Cost_Group] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Acct_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cc_Cost_Group_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cc_Cost_Group_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cc_Cost_Group] PRIMARY KEY CLUSTERED 
(
	[Cost_Group_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cc_Cost_Group] )
)
GO
ALTER TABLE [CapsPay].[Cc_Cost_Group] WITH NOCHECK ADD CONSTRAINT [FK_Cc_Cost_Group_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Group_Eor_Id_Is_Deleted] ON [CapsPay].[Cc_Cost_Group] ([Eor_Id], [Is_Deleted]) INCLUDE ([Cost_Group], [Description], [Acct_Type], [Update_Count], [Updated_By]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Group_Is_Deleted] ON [CapsPay].[Cc_Cost_Group] ([Is_Deleted]) INCLUDE ([Eor_Id], [Acct_Type]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cc_Cost_Group_Eor_Id_Is_Deleted] ON [CapsPay].[Cc_Cost_Group] ([Eor_Id], [Is_Deleted]) INCLUDE ([Updated_On], [Updated_By], [Update_Count], [Cost_Group], [Acct_Type], [Description]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO