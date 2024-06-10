CREATE TABLE [CapsPay].[Cl_Client_Coordinators]
(
[Coordinator_Id] [int] NOT NULL IDENTITY(17, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Coordinator_User_Id] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cl_Client_Coordinators_Is_Deleted] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Coordinator_Type] [VARCHAR] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
--[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [DATETIME2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cl_Client_Coordinators] PRIMARY KEY CLUSTERED 
(
	[Coordinator_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Client_Coordinators] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Coordinators_Client_Id_Is_Deleted_Coordinator_Type] on [CapsPay].[Cl_Client_Coordinators] ([Client_Id], [Is_Deleted], [Coordinator_Type])  include ([Coordinator_User_id]) with (sort_in_tempdb = on, online = off, drop_existing = off) on [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Coordinators_Is_Deleted_Coordinator_Type] on [CapsPay].[Cl_Client_Coordinators] ([Is_Deleted], [Coordinator_Type])  include ([Client_Id], [Coordinator_User_Id]) with (sort_in_tempdb = on, online = off, drop_existing = off) on [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_cl_client_coordinators_coordinator_user_id_is_deleted_coordinator_type] ON [CapsPay].[Cl_Client_Coordinators] ([Coordinator_User_Id], [Is_Deleted], [Coordinator_Type]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Coordinators] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Coordinators_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client_Coordinators] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Coordinators_Coordinator_User_Id_Sys_Security_User] FOREIGN KEY ([Coordinator_User_Id]) REFERENCES [CapsPay].[Sys_Security_User] ([Security_User_Id])
GO
