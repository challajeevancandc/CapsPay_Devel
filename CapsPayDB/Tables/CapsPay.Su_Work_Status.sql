CREATE TABLE [CapsPay].[Su_Work_Status]
(
[Work_Status_Id] [smallint] NOT NULL IDENTITY(263, 1) NOT FOR REPLICATION,
[Union_Local_Id] [int] NULL,
[Work_Status] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Status_Desc] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Status_Order] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Contract_Type_Id] [smallint] NULL,
[Is_Hide_From_Internal_Users] [bit] NOT NULL CONSTRAINT [DF__Su_Work_S__is_Hi__679914CA] DEFAULT ((0)),
[Is_Hide_From_External_Users] [bit] NOT NULL CONSTRAINT [DF__Su_Work_S__is_Hi__688D3903] DEFAULT ((0)),
[Is_Show_Pension_Gross] [bit] NOT NULL CONSTRAINT [DF__Su_Work_S__Is_Sh__61220807] DEFAULT ((0)),
[Is_Show_Pension_Units] [bit] NOT NULL CONSTRAINT [DF__Su_Work_S__Is_Sh__7885536E] DEFAULT ((0)),
[Is_Disallow_InOut_Times] [bit] NOT NULL CONSTRAINT [DF__Su_Work_S__Is_Di__736B1404] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Su_Work_Status] PRIMARY KEY CLUSTERED
(
	[Work_Status_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Su_Work_Status])
--)
--GO
ALTER TABLE [CapsPay].[Su_Work_Status] WITH NOCHECK ADD CONSTRAINT [FK_Su_Work_Status_Contract_Type_Id_Hg_Contract_Type] FOREIGN KEY ([Contract_Type_Id]) REFERENCES [CapsPay].[Hg_Contract_Type] ([Contract_Type_Id])
GO
