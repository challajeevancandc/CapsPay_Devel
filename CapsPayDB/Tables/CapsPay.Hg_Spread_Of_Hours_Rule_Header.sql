CREATE TABLE [CapsPay].[Hg_Spread_Of_Hours_Rule_Header]
(
[Spread_Of_Hours_Rule_Header_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Spread_Of_Hours_Rule_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Elapsed_Hours] [decimal] (9, 2) NULL CONSTRAINT [DF_Hg_Spread_Of_Hours_Rule_Header_Elapsed_Hours] DEFAULT ((0.000000)),
[Minimum_Rate] [decimal] (9, 2) NULL CONSTRAINT [DF_Hg_Spread_Of_Hours_Rule_Header_Minimum_Rate] DEFAULT ((0.000000)),
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Work_State] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Location_Id] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Spread_Of_Hours_Rule_Header] ADD CONSTRAINT [PK_Hg_Spread_Of_Hours_Rule_Header] PRIMARY KEY CLUSTERED  ([Spread_Of_Hours_Rule_Header_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Spread_Of_Hours_Rule_Header] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Spread_Of_Hours_Rule_Header_Spread_Of_Hours_Rule_Id_Hg_Spread_Of_Hours_Rule] FOREIGN KEY ([Spread_Of_Hours_Rule_Id]) REFERENCES [CapsPay].[Hg_Spread_Of_Hours_Rule] ([Spread_Of_Hours_Rule_Id])
GO
