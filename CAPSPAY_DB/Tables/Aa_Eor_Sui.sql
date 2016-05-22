CREATE TABLE [CapsPay].[Aa_Eor_Sui]
(
[Eor_Sui_Id] [int] NOT NULL IDENTITY(648, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Year] [int] NULL,
[Rate] [decimal] (11, 6) NULL,
[Drop_Is_Include_Other_State_Sui_Wages_In_Ytd] [bit] NULL,
[Effective_Date] [date] NULL CONSTRAINT [DF_Aa_Eor_Sui_Effective_Date] DEFAULT ('2001-01-01'),
[Import_Datetime] [datetime] NULL,
[Import_File_Name] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Aa_Eor_Sui_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Aa_Eor_Sui_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
)
GO
ALTER TABLE [CapsPay].[Aa_Eor_Sui] ADD CONSTRAINT [PK_Aa_Eor_Sui] PRIMARY KEY CLUSTERED  ([Eor_Sui_Id])
GO
ALTER TABLE [CapsPay].[Aa_Eor_Sui] WITH NOCHECK ADD CONSTRAINT [FK_Aa_Eor_Sui_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
