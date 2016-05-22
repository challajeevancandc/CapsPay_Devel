CREATE TABLE [CapsPay].[Hg_Rest_Violation_Rule_Assignment]
(
[Hg_Rest_Violation_Rule_Assignment_Id] [int] NOT NULL IDENTITY(2338, 1) NOT FOR REPLICATION,
[Contract_Id] [int] NULL,
[Union_Contract_Id] [int] NULL,
[Schedule_Id] [int] NULL,
[Schedule_Occupation_Id] [int] NULL,
[Hire_Location_Id] [smallint] NULL,
[Work_Zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Prod] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Prior_Day_Elapsed_Hrs] [decimal] (9, 2) NULL,
[Project_Special_Rule] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_Number] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_of_Week] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Hg_Rest_Violation_Rule_Id] [int] NULL,
[Is_Deleted] [bit] NULL,
[Updated_On] [datetime] NULL,
[Update_Count] [int] NULL,
[Updated_By] [int] NULL,
[Contract_Type_Id] [smallint] NULL,
[Budget_Type_Id] [tinyint] NULL,
[Project_Category_Id] [tinyint] NULL
)
GO
ALTER TABLE [CapsPay].[Hg_Rest_Violation_Rule_Assignment] ADD CONSTRAINT [PK_Hg_Rest_Violation_Rule_Assignment] PRIMARY KEY CLUSTERED  ([Hg_Rest_Violation_Rule_Assignment_Id])
GO
ALTER TABLE [CapsPay].[Hg_Rest_Violation_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Rest_Violation_Rule_Assignment_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Hg_Rest_Violation_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Rest_Violation_Rule_Assignment_Hg_Rest_Violation_Rule_Id_Hg_Rest_Violation_Rule] FOREIGN KEY ([Hg_Rest_Violation_Rule_Id]) REFERENCES [CapsPay].[Hg_Rest_Violation_Rule] ([Hg_Rest_Violation_Rule_Id])
GO
ALTER TABLE [CapsPay].[Hg_Rest_Violation_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Rest_Violation_Rule_Assignment_Schedule_Id_Hg_Schedule] FOREIGN KEY ([Schedule_Id]) REFERENCES [CapsPay].[Hg_Schedule] ([Schedule_Id])
GO
ALTER TABLE [CapsPay].[Hg_Rest_Violation_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Rest_Violation_Rule_Assignment_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Hg_Rest_Violation_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Rest_Violation_Rule_Assignment_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO
