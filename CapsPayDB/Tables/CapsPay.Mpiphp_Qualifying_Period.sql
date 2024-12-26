	CREATE TABLE [CapsPay].[Mpiphp_Qualifying_Period]
(
[Qualifying_Period_Id] [smallint] NOT NULL IDENTITY(37, 1) NOT FOR REPLICATION,
[Qualifying_Period_Start_Date] [datetime] NULL,
[Qualifying_Period_End_Date] [datetime] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Mpiphp_Qualifying_Period] PRIMARY KEY CLUSTERED
(
	[Qualifying_Period_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Mpiphp_Qualifying_Period] )
--)
GO
