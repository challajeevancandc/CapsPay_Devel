CREATE TABLE [CapsPay].[Cl_Client_Prod_Job_Num]
(
[Client_Prod_Job_Num_Id] [int] NOT NULL IDENTITY(1840, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Prod_Job_Num] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cl_Client_Prod_Job_Num_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cl_Client_Prod_Job_Num_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Prod_Job_Num] ADD CONSTRAINT [PK_Cl_Client_Prod_Job_Num] PRIMARY KEY CLUSTERED  ([Client_Prod_Job_Num_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Prod_Job_Num_Is_Deleted ON [CapsPay].[Cl_Client_Prod_Job_Num] ([Is_Deleted]) INCLUDE ([Client_Id],[Prod_Job_Num], [Description])
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Prod_Job_Num_Client_Id_Is_Deleted ON [CapsPay].[Cl_Client_Prod_Job_Num] ([Client_Id],[Is_Deleted]) INCLUDE([Prod_Job_Num],[Description])
GO
CREATE NONCLUSTERED INDEX [ix_cl_client_prod_job_num_client_id_is_deleted] ON [CapsPay].[Cl_Client_Prod_Job_Num] ([Client_Id], [Is_Deleted]) INCLUDE ([Description], [Prod_Job_Num], [Updated_By]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Prod_Job_Num] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Prod_Job_Num_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
