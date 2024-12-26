CREATE TABLE [CapsPay].[Cf_Fee_Gl]
(
[Fee_Gl_Id] [int] NOT NULL IDENTITY(17073, 1) NOT FOR REPLICATION,
[Fee_Type_Id] [int] NULL,
[Glacct_Id] [int] NULL,
[Distribution] [decimal] (9, 6) NULL,
[Created_On] [datetime] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cf_Fee_Gl_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cf_Fee_Gl_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cf_Fee_Gl] PRIMARY KEY CLUSTERED 
(
	[Fee_Gl_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cf_Fee_Gl] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Cf_Fee_Gl_Fee_Type_Id_Is_Deleted] ON [CapsPay].[Cf_Fee_Gl] ([Fee_Type_Id], [Is_Deleted]) INCLUDE ([Distribution], [Glacct_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cf_Fee_Gl_Is_Deleted] ON [CapsPay].[Cf_Fee_Gl] ([Is_Deleted]) INCLUDE ([Distribution], [Fee_Type_Id], [Glacct_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cf_Fee_Gl] WITH NOCHECK ADD CONSTRAINT [FK_Cf_Fee_Gl_Fee_Type_Id_Cf_Fee_Type] FOREIGN KEY ([Fee_Type_Id]) REFERENCES [CapsPay].[Cf_Fee_Type] ([Fee_Type_Id])
GO
ALTER TABLE [CapsPay].[Cf_Fee_Gl] WITH NOCHECK ADD CONSTRAINT [FK_Cf_Fee_Gl_Glacct_Id_Pr_Gl_Acct] FOREIGN KEY ([Glacct_Id]) REFERENCES [CapsPay].[Pr_Gl_Acct] ([Glacct_Id])
GO
