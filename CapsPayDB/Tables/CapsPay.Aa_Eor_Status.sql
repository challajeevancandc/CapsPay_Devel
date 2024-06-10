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
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Aa_Eor_Status] PRIMARY KEY CLUSTERED 
(
	[W2_Eor_Status_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Aa_Eor_Status] )
--)
--GO
ALTER TABLE [CapsPay].[Aa_Eor_Status] WITH NOCHECK ADD CONSTRAINT [FK_Aa_Eor_Status_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
