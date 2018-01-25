CREATE TABLE [CapsPay].[Cl_Client_Billing_Pool]
(
[Client_Billing_Pool_Id] [smallint] NOT NULL IDENTITY(112, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
[Pool_Name] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Active] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Billing_Pool] ADD CONSTRAINT [PK_Cl_Client_Billing_Pool] PRIMARY KEY CLUSTERED  ([Client_Billing_Pool_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Billing_Pool] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Billing_Pool_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
