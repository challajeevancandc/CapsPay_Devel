CREATE TABLE [CapsPay].[Aa_Bank_Check_Num]
(
[Bank_Check_Num_Id] [smallint] NOT NULL IDENTITY(38, 1) NOT FOR REPLICATION,
[Bank_Id] [tinyint] NULL,
[Next_Check_Num] [bigint] NULL CONSTRAINT [DF_Aa_Bank_Check_Num_Next_Check_Num] DEFAULT ((0)),
[Lock_Number] [bigint] NULL,
[Lock_Datetime] [datetime] NULL,
[Lock_User] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Bank_Check_Num] ADD CONSTRAINT [PK_Aa_Bank_Check_Num] PRIMARY KEY CLUSTERED  ([Bank_Check_Num_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Bank_Check_Num] WITH NOCHECK ADD CONSTRAINT [FK_Aa_Bank_Check_Num_Bank_Id_Aa_Bank] FOREIGN KEY ([Bank_Id]) REFERENCES [CapsPay].[Aa_Bank] ([Bank_Id])
GO
