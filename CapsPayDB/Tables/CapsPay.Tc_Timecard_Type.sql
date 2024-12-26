CREATE TABLE [CapsPay].[Tc_Timecard_Type]
(
[Timecard_Type_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Timecard_Type] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Created_By] [int] NULL,
[Updated_By] [int] NULL,
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Tc_Timecard_Type] PRIMARY KEY CLUSTERED
(
	[Timecard_Type_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Tc_Timecard_Type])
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Tc_Timecard_Type_Is_Deleted] ON [CapsPay].[Tc_Timecard_Type] ([Is_Deleted]) INCLUDE ([Timecard_Type]) ON [PRIMARY]
GO
