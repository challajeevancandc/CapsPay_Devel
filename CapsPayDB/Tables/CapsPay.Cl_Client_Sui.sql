CREATE TABLE [CapsPay].[Cl_Client_Sui]
(
[Client_Sui_Id] [int] NOT NULL IDENTITY(1992, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
[Client_Id] [int] NULL,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Year] [int] NULL,
[Rate] [decimal] (11, 6) NULL,
[Effective_Date] [date] NULL CONSTRAINT [DF_Cl_Client_Sui_Effective_Date] DEFAULT ('2001-01-01'),
[Import_Datetime] [datetime] NULL,
[Import_File_Name] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cl_Client_Sui_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cl_Client_Sui_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Sui] ADD CONSTRAINT [PK_Cl_Client_Sui] PRIMARY KEY CLUSTERED  ([Client_Sui_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Sui] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Sui_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client_Sui] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Sui_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
