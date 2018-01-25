CREATE TABLE [CapsPay].[Aa_Eor_Invoice_Num]
(
[Eor_Invoice_Num_Id] [tinyint] NOT NULL IDENTITY(4, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
[Last_Invoice_Num] [bigint] NULL,
[Lock_Number] [bigint] NULL,
[Lock_Datetime] [datetime] NULL,
[Lock_User] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Eor_Invoice_Num] ADD CONSTRAINT [PK_Aa_Eor_Invoice_Num] PRIMARY KEY CLUSTERED  ([Eor_Invoice_Num_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Eor_Invoice_Num] WITH NOCHECK ADD CONSTRAINT [FK_Aa_Eor_Invoice_Num_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
