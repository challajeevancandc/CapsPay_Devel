CREATE TABLE [CapsPay].[Ax_Union_Local]
(
[Union_Local_Id] [INT] NOT NULL IDENTITY(1020, 1) NOT FOR REPLICATION,
[Union_Id] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [VARCHAR] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Parent_Union] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Non_Union] [BIT] NULL CONSTRAINT [DF_Ax_Union_Local_Is_Non_Union] DEFAULT ((0)),
[Is_Allow_Ot_Premium] [BIT] NULL CONSTRAINT [DF_Ax_Union_Local_Is_Allow_Ot_Premium] DEFAULT ((0)),
[Addr_Line_1] [VARCHAR] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_2] [VARCHAR] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [VARCHAR] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [VARCHAR] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [VARCHAR] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [VARCHAR] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Phone1] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Phone2] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Fax] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Email] [VARCHAR] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [BIT] NULL,
[Update_Count] [INT] NULL,
[Updated_On] [DATETIME] NULL,
[Updated_By] [INT] NULL,
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Is_Use_Nondiscretionary_Paycodes] [BIT] NOT NULL CONSTRAINT [DF_Ax_Union_Local_Is_Use_Nondiscretionary_Paycodes] DEFAULT((0))
 CONSTRAINT [PK_Ax_Union_Local] PRIMARY KEY CLUSTERED 
(
	[Union_Local_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Ax_Union_Local] )
--)
--GO


