CREATE TABLE [CapsPay].[Cl_Client_Rebates]
(
[Client_Rebates_Id] [int] NOT NULL IDENTITY(1, 1),
[Client_Id] [int] NULL,
[Rate] [decimal] (4, 2) NULL,
[Effective_Date] [date] NULL,
[Updated_On] [datetime] NULL CONSTRAINT [DF__Cl_Client__Updat__70986F1F] DEFAULT (getdate()),
[Updated_By] [int] NULL,
[Update_Count] [int] NOT NULL CONSTRAINT [DF__Cl_Client__Updat__718C9358] DEFAULT ((0)),
[Is_Deleted] [bit] NOT NULL CONSTRAINT [DF__Cl_Client__Is_De__7280B791] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Rebates] ADD CONSTRAINT [PK_Cl_Client_Rebates] PRIMARY KEY CLUSTERED  ([client_rebates_id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Rebates] ADD CONSTRAINT [FK_Cl_Client_Rebates_Client_Id_Cl_Client] FOREIGN KEY ([client_id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
