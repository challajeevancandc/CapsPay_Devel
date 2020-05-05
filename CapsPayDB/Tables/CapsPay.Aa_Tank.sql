CREATE TABLE [CapsPay].[Aa_Tank]
(
[Tank_Id] [tinyint] NOT NULL IDENTITY(52, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL CONSTRAINT [DF_Aa_Tank_Eor_Id] DEFAULT ((0)),
[Tank_No] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Tank] ADD CONSTRAINT [PK_Aa_Tank] PRIMARY KEY CLUSTERED  ([Tank_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Tank] WITH NOCHECK ADD CONSTRAINT [FK_Aa_Tank_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
