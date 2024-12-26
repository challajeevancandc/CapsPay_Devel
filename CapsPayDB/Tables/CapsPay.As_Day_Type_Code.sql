CREATE TABLE [CapsPay].[As_Day_Type_Code]
(
[Day_Type_Code_Id] [smallint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Day_Type_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_Type_Group] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sort_Order] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF__As_Day_Ty__Is_De__51B3F54C] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_As_Day_Type_Code] PRIMARY KEY CLUSTERED 
(
	[Day_Type_Code_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[As_Day_Type_Code] )
--)
--GO
