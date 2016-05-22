CREATE TABLE [CapsPay].[Hg_Meal_Penalty_Assignment]
(
[Meal_Penalty_Assignment_Id] [int] NOT NULL IDENTITY(2020, 1) NOT FOR REPLICATION,
[Contract_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Union_Contract_Id] [int] NULL,
[Schedule_Id] [int] NULL,
[Schedule_Occupation_Id] [int] NULL,
[Hire_Location_Id] [smallint] NULL,
[Work_Zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_State] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Prod] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Meal_Penalty_Id] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Project_Special_Rule_Id] [smallint] NULL,
[Contract_Type_Id] [smallint] NULL,
[Budget_Type_Id] [tinyint] NULL,
[Project_Category_Id] [tinyint] NULL
)
GO
ALTER TABLE [CapsPay].[Hg_Meal_Penalty_Assignment] ADD CONSTRAINT [PK_Hg_Meal_Penalty_Assignment] PRIMARY KEY CLUSTERED  ([Meal_Penalty_Assignment_Id])
GO
ALTER TABLE [CapsPay].[Hg_Meal_Penalty_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Meal_Penalty_Assignment_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Hg_Meal_Penalty_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Meal_Penalty_Assignment_Hire_Location_Id_Su_Hire_Location] FOREIGN KEY ([Hire_Location_Id]) REFERENCES [CapsPay].[Su_Hire_Location] ([Hire_Location_Id])
GO
ALTER TABLE [CapsPay].[Hg_Meal_Penalty_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Meal_Penalty_Assignment_Meal_Penalty_Id_Hg_Meal_Penalty] FOREIGN KEY ([Meal_Penalty_Id]) REFERENCES [CapsPay].[Hg_Meal_Penalty] ([Meal_Penalty_Id])
GO
ALTER TABLE [CapsPay].[Hg_Meal_Penalty_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Meal_Penalty_Assignment_Schedule_Id_Hg_Schedule] FOREIGN KEY ([Schedule_Id]) REFERENCES [CapsPay].[Hg_Schedule] ([Schedule_Id])
GO
ALTER TABLE [CapsPay].[Hg_Meal_Penalty_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Meal_Penalty_Assignment_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Hg_Meal_Penalty_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Meal_Penalty_Assignment_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO
