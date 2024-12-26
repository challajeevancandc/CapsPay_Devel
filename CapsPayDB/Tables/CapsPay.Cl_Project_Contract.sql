CREATE TABLE [CapsPay].[Cl_Project_Contract]
(
[Project_Contract_Id] [int] NOT NULL IDENTITY(1727, 1) NOT FOR REPLICATION,
[Project_Id] [int] NULL,
[Contract_Id] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Non_AICP] [bit] NOT NULL CONSTRAINT [DF__Cl_Project_Contract_Is_Non_AICP] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Cl_Project_Contract] PRIMARY KEY CLUSTERED
(
	[Project_Contract_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Project_Contract] )
--)
--GO
CREATE NONCLUSTERED INDEX [ix_cl_project_contract_project_id_is_deleted] ON [CapsPay].[Cl_Project_Contract] ([Project_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Contract_Contract_Id] ON [CapsPay].[Cl_Project_Contract] ([Contract_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Project_Contract] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Contract_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project_Contract] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Contract_Project_Id_Cl_Project] FOREIGN KEY ([Project_Id]) REFERENCES [CapsPay].[Cl_Project] ([Project_Id])
GO
