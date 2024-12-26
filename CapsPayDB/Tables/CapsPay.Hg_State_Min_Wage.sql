CREATE TABLE [CapsPay].[Hg_State_Min_Wage]
(
[State_Min_Wage_Id] [smallint] NOT NULL IDENTITY(241, 1) NOT FOR REPLICATION,
[State_Code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Location_Id] [smallint] NULL,
[Effective_Date] [date] NULL,
[Min_Wage] [decimal] (9, 2) NULL,
[Is_Deleted] [bit] NOT NULL CONSTRAINT DF_Hg_State_Min_Wage_Is_Deleted DEFAULT((0)),
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Daily_Min_Wage_Exempt] [decimal] (9, 2) NOT NULL CONSTRAINT DF_Hg_State_Min_Wage_Daily_Min_Wage_Exempt DEFAULT((0.00)),
[Weekly_Min_Wage_Exempt] [decimal] (9, 2) NOT NULL CONSTRAINT DF_Hg_State_Min_Wage_Weekly_Min_Wage_Exempt DEFAULT((0.00))
CONSTRAINT [PK_Hg_State_Min_Wage] PRIMARY KEY CLUSTERED
(
	[State_Min_Wage_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
GO
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_State_Min_Wage] )
--)
ALTER TABLE [CapsPay].[Hg_State_Min_Wage] WITH NOCHECK ADD CONSTRAINT [FK_Hg_State_Min_Wage_Location_Id_Su_Location] FOREIGN KEY ([Location_Id]) REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO
