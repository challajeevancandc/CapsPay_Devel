CREATE TABLE [CapsPay].[Cl_Project_Show]
(
[Cl_Project_Show_Id] [smallint] NOT NULL IDENTITY(160, 1) NOT FOR REPLICATION,
[Project_Id] [int] NULL,
[Project_Show_Id] [INT] NULL
--[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [DATETIME2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cl_Project_Show] PRIMARY KEY CLUSTERED 
(
	[Cl_Project_Show_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Project_Show] )
--)
--GO
--ALTER TABLE [CapsPay].[Cl_Project_Show] ADD CONSTRAINT [PK_Cl_Project_Show] PRIMARY KEY CLUSTERED  ([Cl_Project_Show_Id]) ON [PRIMARY]
--GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Show_Project_Id] ON [CapsPay].[Cl_Project_Show] ([Project_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Project_Show] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Show_Project_Id_Cl_Project] FOREIGN KEY ([Project_Id]) REFERENCES [CapsPay].[Cl_Project] ([Project_Id])
GO
