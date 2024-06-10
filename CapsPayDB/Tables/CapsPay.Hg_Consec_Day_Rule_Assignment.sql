CREATE TABLE [CapsPay].[Hg_Consec_Day_Rule_Assignment]
(
[Hg_Consec_Day_Rule_Assignment_Id] [int] NOT NULL IDENTITY(18979, 1) NOT FOR REPLICATION,
[Contract_Id] [int] NULL,
[Unworked_Day_Type] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Status_Desc] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_Number] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_Of_Week] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Union_Contract_Id] [int] NULL,
[Schedule_Id] [int] NULL,
[Schedule_Occupation_Id] [int] NULL,
[Hire_Location_Id] [smallint] NULL,
[Work_Zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Prod] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Hg_Consec_Day_Rule_Id] [int] NULL,
[Is_Deleted] [bit] NULL,
[Updated_On] [datetime] NULL,
[Update_Count] [int] NULL,
[Updated_By] [int] NULL,
[Project_Special_Rule_Id] [smallint] NULL,
[Contract_Type_Id] [smallint] NULL,
[Budget_Type_Id] [tinyint] NULL,
[Project_Category_Id] [tinyint] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Consec_Day_Rule_Assignment] PRIMARY KEY CLUSTERED 
(
	[Hg_Consec_Day_Rule_Assignment_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Consec_Day_Rule_Assignment] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Hg_Consec_Day_Rule_Assignment_Contract_Id_Is_Deleted] ON [CapsPay].[Hg_Consec_Day_Rule_Assignment] ([Contract_Id], [Is_Deleted]) INCLUDE ([Budget_Type_Id], [Day_Number], [Day_Of_Week], [Hg_Consec_Day_Rule_Id], [Is_Prod], [Project_Category_Id], [Project_Special_Rule_Id], [Schedule_Id], [Schedule_Occupation_Id], [Union_Contract_Id], [Unworked_Day_Type], [Work_Status_Desc], [Work_Zone]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Consec_Day_Rule_Assignment_Hg_Consec_Day_Rule_Id_Is_Deleted] ON [CapsPay].[Hg_Consec_Day_Rule_Assignment] ([Hg_Consec_Day_Rule_Id], [Is_Deleted]) INCLUDE ([Contract_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Consec_Day_Rule_Assignment_Is_Deleted] ON [CapsPay].[Hg_Consec_Day_Rule_Assignment] ([Is_Deleted]) INCLUDE ([Contract_Id], [Hg_Consec_Day_Rule_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Consec_Day_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Consec_Day_Rule_Assignment_Budget_Type_Id_Cl_Budget_Type] FOREIGN KEY ([Budget_Type_Id]) REFERENCES [CapsPay].[Cl_Budget_Type] ([Budget_Type_Id])
GO
ALTER TABLE [CapsPay].[Hg_Consec_Day_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Consec_Day_Rule_Assignment_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Hg_Consec_Day_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Consec_Day_Rule_Assignment_Contract_Type_Id_Hg_Contract_Type] FOREIGN KEY ([Contract_Type_Id]) REFERENCES [CapsPay].[Hg_Contract_Type] ([Contract_Type_Id])
GO
ALTER TABLE [CapsPay].[Hg_Consec_Day_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Consec_Day_Rule_Assignment_Hg_Consec_Day_Rule_Id_Hg_Consec_Day_Rule] FOREIGN KEY ([Hg_Consec_Day_Rule_Id]) REFERENCES [CapsPay].[Hg_Consec_Day_Rule] ([Hg_Consec_Day_Rule_Id])
GO
ALTER TABLE [CapsPay].[Hg_Consec_Day_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Consec_Day_Rule_Assignment_Hire_Location_Id_Su_Hire_Location] FOREIGN KEY ([Hire_Location_Id]) REFERENCES [CapsPay].[Su_Hire_Location] ([Hire_Location_Id])
GO
ALTER TABLE [CapsPay].[Hg_Consec_Day_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Consec_Day_Rule_Assignment_Project_Category_Id_Cl_Project_Category] FOREIGN KEY ([Project_Category_Id]) REFERENCES [CapsPay].[Cl_Project_Category] ([Project_Category_Id])
GO
ALTER TABLE [CapsPay].[Hg_Consec_Day_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Consec_Day_Rule_Assignment_Project_Special_Rule_Id_Cl_Project_Special_Rule] FOREIGN KEY ([Project_Special_Rule_Id]) REFERENCES [CapsPay].[Cl_Project_Special_Rule] ([Project_Special_Rule_Id])
GO
ALTER TABLE [CapsPay].[Hg_Consec_Day_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Consec_Day_Rule_Assignment_Schedule_Id_Hg_Schedule] FOREIGN KEY ([Schedule_Id]) REFERENCES [CapsPay].[Hg_Schedule] ([Schedule_Id])
GO
ALTER TABLE [CapsPay].[Hg_Consec_Day_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Consec_Day_Rule_Assignment_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Hg_Consec_Day_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Consec_Day_Rule_Assignment_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO
