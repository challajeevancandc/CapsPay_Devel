CREATE TABLE [CapsPay].[Cl_Client_Contract]
(
[Client_Contract_Id] [int] NOT NULL IDENTITY(37718, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Contract_Id] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Non_AICP] [bit] NOT NULL CONSTRAINT [DF__Cl_Client_Contract_Is_Non_AICP] DEFAULT ((0)),
[Start_Time] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL CONSTRAINT DF_Cl_Client_Contract_Start_Time DEFAULT (GETDATE()),
[End_Time] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL CONSTRAINT DF_Cl_Client_Contract_End_Time DEFAULT (CONVERT([datetime2],'9999-12-31 23:59:59.9999999')),
 CONSTRAINT [PK_Cl_Client_Contract] PRIMARY KEY CLUSTERED 
(
	[Client_Contract_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Start_Time], [End_Time])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [Hist].[Cl_Client_Contract] )
)
GO

--ALTER TABLE [CapsPay].[Cl_Client_Contract] ADD CONSTRAINT [PK_Cl_Client_Contract] PRIMARY KEY CLUSTERED  ([Client_Contract_Id]) ON [PRIMARY]
--GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Contract_Client_Id_Is_Deleted] ON [CapsPay].[Cl_Client_Contract] ([Client_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Contract_Contract_Id_Is_Deleted] ON [CapsPay].[Cl_Client_Contract] ([Contract_Id], [Is_Deleted]) INCLUDE ([Client_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Contract_Is_Deleted] ON [CapsPay].[Cl_Client_Contract] ([Is_Deleted]) INCLUDE ([Client_Contract_Id], [Client_Id], [Contract_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Contract] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Contract_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client_Contract] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Contract_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
