CREATE TABLE [CapsPay].[Su_Tax_Rate]
(
[Tax_Rate_Id] [tinyint] NOT NULL IDENTITY(6, 1) NOT FOR REPLICATION,
[Location_Id] [smallint] NULL,
[Print_Order] [int] NULL,
[Tax_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tax_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tax_Rate] [decimal] (16, 6) NULL,
[Effective_Date] [date] NULL,
[Wage_Base] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Su_Tax_Rate] PRIMARY KEY CLUSTERED
(
	[Tax_Rate_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Su_Tax_Rate])
--)
--GO
ALTER TABLE [CapsPay].[Su_Tax_Rate] WITH NOCHECK ADD CONSTRAINT [FK_Su_Tax_Rate_Location_Id_Su_Location] FOREIGN KEY ([Location_Id]) REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO
