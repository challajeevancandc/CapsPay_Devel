CREATE TABLE [CapsPay].[Cl_Client_Contract](
	[Client_Contract_Id] [int] IDENTITY(37718,1) NOT FOR REPLICATION NOT NULL,
	[Client_Id] [int] NULL,
	[Contract_Id] [int] NULL,
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL,
	[Is_Non_AICP] [bit] NOT NULL,
	[StartTime] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
	[EndTime] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
 CONSTRAINT [PK_Cl_Client_Contract] PRIMARY KEY CLUSTERED 
(
	[Client_Contract_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([StartTime], [EndTime])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [Hist].[Cl_Client_Contract] )
)
GO

ALTER TABLE [CapsPay].[Cl_Client_Contract] ADD  CONSTRAINT [DF__Cl_Client_Contract_Is_Non_AICP]  DEFAULT ((0)) FOR [Is_Non_AICP]
GO

ALTER TABLE [CapsPay].[Cl_Client_Contract] ADD  DEFAULT (sysutcdatetime()) FOR [StartTime]
GO

ALTER TABLE [CapsPay].[Cl_Client_Contract] ADD  DEFAULT (CONVERT([datetime2],'9999-12-31 23:59:59.9999999')) FOR [EndTime]
GO

ALTER TABLE [CapsPay].[Cl_Client_Contract]  WITH NOCHECK ADD  CONSTRAINT [FK_Cl_Client_Contract_Client_Id_Cl_Client] FOREIGN KEY([Client_Id])
REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO

ALTER TABLE [CapsPay].[Cl_Client_Contract] CHECK CONSTRAINT [FK_Cl_Client_Contract_Client_Id_Cl_Client]
GO

ALTER TABLE [CapsPay].[Cl_Client_Contract]  WITH NOCHECK ADD  CONSTRAINT [FK_Cl_Client_Contract_Contract_Id_Hg_Contract] FOREIGN KEY([Contract_Id])
REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO

ALTER TABLE [CapsPay].[Cl_Client_Contract] CHECK CONSTRAINT [FK_Cl_Client_Contract_Contract_Id_Hg_Contract]
GO


