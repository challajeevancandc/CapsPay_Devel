CREATE TABLE [CapsPay].[Pr_Pay_Type_Fee_Class]
(
[Pay_Type_Fee_Class_Id] [int] NOT NULL IDENTITY(15653, 1) NOT FOR REPLICATION,
[Pay_Type_Id] [int] NULL,
[Fee_Class_Id] [tinyint] NULL,
[Fee_Class] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Active] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Fee_Class_Is_Active] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Pay_Type_Fee_Class_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Pay_Type_Fee_Class_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL CONSTRAINT [DF_Pr_Pay_Type_Fee_Class_Updated_By] DEFAULT ((0)),
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pr_Pay_Type_Fee_Class] PRIMARY KEY CLUSTERED
(
	[Pay_Type_Fee_Class_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
<<<<<<< HEAD
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Pay_Type_Fee_Class] )
)
=======
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Pay_Type_Fee_Class] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Pr_Pay_Type_Fee_Class_Fee_Class_Id] ON [CapsPay].[Pr_Pay_Type_Fee_Class] ([Fee_Class_Id]) INCLUDE ([Pay_Type_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=ON) ON [PRIMARY]
>>>>>>> 1b3c46ef43 (#18726 - Created Missing Indexes)
GO
ALTER TABLE [CapsPay].[Pr_Pay_Type_Fee_Class] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Pay_Type_Fee_Class_Fee_Class_Id_Cf_Fee_Class] FOREIGN KEY ([Fee_Class_Id]) REFERENCES [CapsPay].[Cf_Fee_Class] ([Fee_Class_Id])
GO
ALTER TABLE [CapsPay].[Pr_Pay_Type_Fee_Class] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Pay_Type_Fee_Class_Pay_Type_Id_Pr_Pay_Type] FOREIGN KEY ([Pay_Type_Id]) REFERENCES [CapsPay].[Pr_Pay_Type] ([Pay_Type_Id])
GO
