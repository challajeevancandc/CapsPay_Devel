CREATE TABLE [CapsPay].[Aa_Eor_State]
(
[Eor_Id] [tinyint] NULL,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Employer_State_Id_Number] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State_Unemployment_Number] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Accountmate_Db] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Aa_Eor_State_Id] [smallint] NOT NULL IDENTITY(105, 1) NOT FOR REPLICATION
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Eor_State] ADD CONSTRAINT [PK_Aa_Eor_State] PRIMARY KEY CLUSTERED  ([Aa_Eor_State_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Eor_State] WITH NOCHECK ADD CONSTRAINT [FK_Aa_Eor_State_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
