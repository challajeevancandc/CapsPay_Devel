CREATE TABLE [CapsPay].[Aa_Eor_Status]
(
[W2_Eor_Status_Id] [int] NOT NULL IDENTITY(5, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
[Eor_Year] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Eor_Status] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[W2_Period_Last_Work_Date] [date] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Eor_Status] ADD CONSTRAINT [PK_Aa_Eor_Status] PRIMARY KEY CLUSTERED  ([W2_Eor_Status_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Eor_Status] WITH NOCHECK ADD CONSTRAINT [FK_Aa_Eor_Status_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
