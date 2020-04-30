CREATE TABLE [CapsPay].[Hg_Spread_Of_Hours_Rule_Assignment]
(
[Spread_Of_Hours_Rule_Assignment_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Spread_Of_Hours_Rule_Id] [int] NULL,
[Contract_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Union_Contract_Id] [int] NULL,
[Schedule_Id] [int] NULL,
[Schedule_Occupation_Id] [int] NULL,
[Work_State] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Spread_Of_Hours_Rule_Assignment] ADD CONSTRAINT [PK_Hg_Spread_Of_Hours_Rule_Assignment] PRIMARY KEY CLUSTERED  ([Spread_Of_Hours_Rule_Assignment_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Spread_Of_Hours_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Spread_Of_Hours_Rule_Assignment_Spread_Of_Hours_Rule_Id_Hg_Spread_Of_Hours_Rule] FOREIGN KEY ([Spread_Of_Hours_Rule_Id]) REFERENCES [CapsPay].[Hg_Spread_Of_Hours_Rule] ([Spread_Of_Hours_Rule_Id])
GO
ALTER TABLE [CapsPay].[Hg_Spread_Of_Hours_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Spread_Of_Hours_Rule_Assignment_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Hg_Spread_Of_Hours_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Spread_Of_Hours_Rule_Assignment_Schedule_Id_Hg_Schedule] FOREIGN KEY ([Schedule_Id]) REFERENCES [CapsPay].[Hg_Schedule] ([Schedule_Id])
GO
ALTER TABLE [CapsPay].[Hg_Spread_Of_Hours_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Spread_Of_Hours_Rule_Assignment_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Hg_Spread_Of_Hours_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Spread_Of_Hours_Rule_Assignment_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO