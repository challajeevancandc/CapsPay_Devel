CREATE TABLE [CapsPay].[Cl_Client_Ot_Prem_Mult]
(
[Client_Ot_Prem_Mult_Id] [smallint] NOT NULL IDENTITY(27, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Ot_Premium_Based_On] [int] NULL,
[G_Mult] [int] NULL,
[Ot_Prem_Mult] [int] NULL,
[Ot_Prem_Mult_Dec] [decimal] (9, 6) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Ot_Prem_Mult] ADD CONSTRAINT [PK_Cl_Client_Ot_Prem_Mult] PRIMARY KEY CLUSTERED  ([Client_Ot_Prem_Mult_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Ot_Prem_Mult] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Ot_Prem_Mult_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
