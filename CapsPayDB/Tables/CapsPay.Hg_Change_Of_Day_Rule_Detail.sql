CREATE TABLE [CapsPay].[Hg_Change_Of_Day_Rule_Detail]
(
[Hg_Change_Of_Day_Rule_Detail_Id] [int] NOT NULL IDENTITY(28, 1) NOT FOR REPLICATION,
[Hg_Change_Of_Day_Rule_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Is_Change_Into] [bit] NULL,
[In_Time_Of_Day] [decimal] (9, 2) NULL,
[Elapsed_Hrs] [int] NULL,
[Elapsed_Hrs_Condition] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Affects_Current_Day] [bit] NULL,
[Process_Option] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Change_Out] [bit] NULL,
[Out_Time_Of_Day] [decimal] (9, 2) NULL,
[Is_Deleted] [bit] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Change_Of_Day_Rule_Detail] PRIMARY KEY CLUSTERED 
(
	[Hg_Change_Of_Day_Rule_Detail_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Change_Of_Day_Rule_Detail] )
--)
--GO
ALTER TABLE [CapsPay].[Hg_Change_Of_Day_Rule_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Change_Of_Day_Rule_Detail_Hg_Change_Of_Day_Rule_Id_Hg_Change_Of_Day_Rule] FOREIGN KEY ([Hg_Change_Of_Day_Rule_Id]) REFERENCES [CapsPay].[Hg_Change_Of_Day_Rule] ([Hg_Change_Of_Day_Rule_Id])
GO
