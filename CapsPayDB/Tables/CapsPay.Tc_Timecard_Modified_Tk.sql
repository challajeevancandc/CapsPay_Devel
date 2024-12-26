CREATE TABLE [CapsPay].[Tc_Timecard_Modified_Tk]
(
    [Timecard_Modified_Tk_Id] [INT] IDENTITY(1, 1) NOT FOR REPLICATION NOT NULL,
    [Timecard_Header_Id]  [BIGINT] NULL,
    [Current_Tk_Json] [VARCHAR](MAX) NULL,
    [Previous_Tk_Json] [VARCHAR](MAX) NULL,
    [Is_Deleted] [BIT] NOT NULL CONSTRAINT [DF_Tc_Timecard_Modified_Tk_Is_Deleted] DEFAULT ((0)),
    [Created_By] [INT] NULL,
    [Created_On] [DATETIME] NOT NULL CONSTRAINT [DF_Tc_Timecard_Modified_Tk_Created_On] DEFAULT ((GETDATE())),
    [Updated_By] [INT] NULL,
    [Updated_On] [DATETIME] NOT NULL CONSTRAINT [DF_Tc_Timecard_Modified_Tk_Updated_On] DEFAULT ((GETDATE())),
    [Change_Type] [VARCHAR] (10) NOT NULL CONSTRAINT [DF_Tc_Timecard_Modified_Tk_Change_Type] DEFAULT (('Timecard'))
	--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
	--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Tc_Timecard_Modified_Tk] PRIMARY KEY CLUSTERED
(
	[Timecard_Modified_Tk_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Tc_Timecard_Modified_Tk] )
--)
--GO


GO
