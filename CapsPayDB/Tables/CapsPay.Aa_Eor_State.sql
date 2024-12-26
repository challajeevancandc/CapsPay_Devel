CREATE TABLE [CapsPay].[Aa_Eor_State]
(
[Eor_Id] [tinyint] NULL,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Employer_State_Id_Number] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State_Unemployment_Number] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Accountmate_Db] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Aa_Eor_State_Id] [smallint] NOT NULL IDENTITY(105, 1) NOT FOR REPLICATION
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Aa_Eor_State] PRIMARY KEY CLUSTERED 
(
	[Aa_Eor_State_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Aa_Eor_State] )
--)
--GO
ALTER TABLE [CapsPay].[Aa_Eor_State] WITH NOCHECK ADD CONSTRAINT [FK_Aa_Eor_State_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
