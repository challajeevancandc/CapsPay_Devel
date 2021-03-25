CREATE TABLE [CapsPay].[Cl_Client_Rebates]
(
[client_rebates_id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[client_id] [int] NULL,
[rate] [decimal] (4, 2) NULL,
[effective_date] [date] NULL,
[updated_on] [datetime] NULL CONSTRAINT [DF__Cl_Client__updat__3913300B] DEFAULT (getdate()),
[updated_by] [int] NULL,
[update_count] [int] NOT NULL CONSTRAINT [DF__Cl_Client__updat__3A075444] DEFAULT ((0)),
[is_deleted] [bit] NOT NULL CONSTRAINT [DF__Cl_Client__is_de__3AFB787D] DEFAULT ((0)),
[Rebate_Type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Gl_Acct_Debit] [varchar] (30) NULL,
[Gl_Acct_Credit] [varchar] (30) NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Rebates] ADD CONSTRAINT [PK_Cl_Client_Rebates] PRIMARY KEY CLUSTERED  ([client_rebates_id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Rebates] ADD CONSTRAINT [FK_Cl_Client_Rebates_Client_Id_Cl_Client] FOREIGN KEY ([client_id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
