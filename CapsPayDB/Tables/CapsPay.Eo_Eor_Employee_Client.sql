CREATE TABLE [CapsPay].[Eo_Eor_Employee_Client]
(
[Eor_Employee_Client_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Eor_Employee_Id] [int] NULL,
[Client_Id] [int] NULL,
[Client_Employee_Alternate_Id] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Client_Is_Deleted] DEFAULT ((0)),
[Updated_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Created_By] [int] NULL,
[Created_On] [datetime] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Eo_Eor_Employee_Client] PRIMARY KEY CLUSTERED 
(
	[Eor_Employee_Client_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Employee_Client] )
--)
--GO
--ALTER TABLE [CapsPay].[Eo_Eor_Employee_Client] ADD CONSTRAINT [PK_Eo_Eor_Employee_Client] PRIMARY KEY CLUSTERED  ([Eor_Employee_Client_Id]) ON [PRIMARY]
--GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Client_Eor_Employee_Id_Client_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Client] ([Eor_Employee_Id], [Client_Id], [Is_Deleted]) INCLUDE([Client_Employee_Alternate_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Client_Client_Id_Client_Employee_Alternate_Id_Is_Deleted_Eor_Employee_Id] ON [CapsPay].[Eo_Eor_Employee_Client] (  Client_Id ASC  , Client_Employee_Alternate_Id ASC  , Is_Deleted ASC  , Eor_Employee_Id ASC  )   WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Client_Eor_Employee_Id_Client_Id_Client_Employee_Alternate_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Client] ([Eor_Employee_Id], [Client_Id], [Client_Employee_Alternate_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_Client_Eor_Employee_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_Client] ([Eor_Employee_Id], [Is_Deleted]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Client] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Client_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Client] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Client_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
