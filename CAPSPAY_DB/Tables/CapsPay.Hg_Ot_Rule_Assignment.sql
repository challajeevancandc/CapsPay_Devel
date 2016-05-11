CREATE TABLE [CapsPay].[Hg_Ot_Rule_Assignment]
(
[Ot_Rule_Assignment_Id] [bigint] NOT NULL IDENTITY(13633, 1) NOT FOR REPLICATION,
[Contract_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Union_Contract_Id] [int] NULL,
[Schedule_Id] [int] NULL,
[Schedule_Occupation_Id] [int] NULL,
[Hire_Location_Id] [smallint] NULL,
[Holiday_Code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_State] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Prod] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Number_Of_Days_Worked] [int] NULL,
[Day_Number] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_Of_Week] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_Type] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Status_Desc] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Ot_Rule_Id] [bigint] NULL,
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
CREATE NONCLUSTERED INDEX [IX_Hg_Ot_Rule_Assignment_Contract_Id_Is_Deleted] ON [CapsPay].[Hg_Ot_Rule_Assignment] ([Contract_Id], [Is_Deleted])
GO
ALTER TABLE [CapsPay].[Hg_Ot_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_hg_ot_rule_assignment_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Hg_Ot_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Ot_Rule_Assignment_Hire_Location_Id_Su_Hire_Location] FOREIGN KEY ([Hire_Location_Id]) REFERENCES [CapsPay].[Su_Hire_Location] ([Hire_Location_Id])
GO
ALTER TABLE [CapsPay].[Hg_Ot_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_hg_ot_rule_assignment_Schedule_Id_Hg_Schedule] FOREIGN KEY ([Schedule_Id]) REFERENCES [CapsPay].[Hg_Schedule] ([Schedule_Id])
GO
ALTER TABLE [CapsPay].[Hg_Ot_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_hg_ot_rule_assignment_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Hg_Ot_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_hg_ot_rule_assignment_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO
