CREATE TABLE [CapsPay].[Fr_Fringe_Rule_Assignment]
(
[Fr_Fringe_Rule_Assignment_Id] [int] NOT NULL IDENTITY(5393, 1) NOT FOR REPLICATION,
[Contract_Id] [int] NULL,
[Day_Type] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Status_Desc] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_Number] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_Of_Week] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Union_Contract_Id] [int] NULL,
[Schedule_Id] [int] NULL,
[Schedule_Occupation_Id] [int] NULL,
[Hire_Location_Id] [smallint] NULL,
[Work_Zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Prod] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Fr_Fringe_Rule_Id] [int] NULL,
[Is_Deleted] [bit] NULL,
[Updated_On] [datetime] NULL,
[Update_Count] [int] NULL,
[Updated_By] [int] NULL,
[Project_Special_Rule_Id] [smallint] NULL,
[Budget_Type_Id] [tinyint] NULL,
[Project_Category_Id] [tinyint] NULL,
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Residence_State] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
 CONSTRAINT [PK_Fr_Fringe_Rule_Assignment] PRIMARY KEY CLUSTERED 
(
	[Fr_Fringe_Rule_Assignment_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Fr_Fringe_Rule_Assignment] )
)
GO
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Rule_Assignment_Contract_Id_Is_Deleted] ON [CapsPay].[Fr_Fringe_Rule_Assignment] ([Contract_Id], [Is_Deleted], [Day_Type], [Work_Status_Desc], [Union_Contract_Id], [Fr_Fringe_Rule_Id]) INCLUDE ([Budget_Type_Id], [Fr_Fringe_Rule_Assignment_Id], [Project_Category_Id], [Project_Special_Rule_Id], [Schedule_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Rule_Assignment_Fr_Fringe_Rule_Id_Is_Deleted] ON [CapsPay].[Fr_Fringe_Rule_Assignment] ([Fr_Fringe_Rule_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Rule_Assignment_Is_Deleted_Project_Special_Rule_Id_Budget_Type_Id_Project_Category_Id] ON [CapsPay].[Fr_Fringe_Rule_Assignment] ([Is_Deleted], [Project_Special_Rule_Id], [Budget_Type_Id], [Project_Category_Id]) INCLUDE ([Contract_Id], [Day_Number], [Day_Of_Week], [Day_Type], [Fr_Fringe_Rule_Id], [Is_Prod], [Schedule_Id], [Schedule_Occupation_Id], [Union_Contract_Id], [Work_Status_Desc], [Work_Zone]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Rule_Assignment_Union_Contract_Id_Is_Deleted] ON [CapsPay].[Fr_Fringe_Rule_Assignment] ([Union_Contract_Id], [Is_Deleted]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Fr_Fringe_Rule_Assignment_Budget_Type_Id_Cl_Budget_Type] FOREIGN KEY ([Budget_Type_Id]) REFERENCES [CapsPay].[Cl_Budget_Type] ([Budget_Type_Id])
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Fr_Fringe_Rule_Assignment_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Fr_Fringe_Rule_Assignment_Fr_Fringe_Rule_Id_Fr_Fringe_Rule] FOREIGN KEY ([Fr_Fringe_Rule_Id]) REFERENCES [CapsPay].[Fr_Fringe_Rule] ([Fr_Fringe_Rule_Id])
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Fr_Fringe_Rule_Assignment_Hire_Location_Id_Su_Hire_Location] FOREIGN KEY ([Hire_Location_Id]) REFERENCES [CapsPay].[Su_Hire_Location] ([Hire_Location_Id])
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Fr_Fringe_Rule_Assignment_Project_Category_Id_Cl_Project_Category] FOREIGN KEY ([Project_Category_Id]) REFERENCES [CapsPay].[Cl_Project_Category] ([Project_Category_Id])
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Fr_Fringe_Rule_Assignment_Project_Special_Rule_Id_Cl_Project_Special_Rule] FOREIGN KEY ([Project_Special_Rule_Id]) REFERENCES [CapsPay].[Cl_Project_Special_Rule] ([Project_Special_Rule_Id])
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Fr_Fringe_Rule_Assignment_Schedule_Id_Hg_Schedule] FOREIGN KEY ([Schedule_Id]) REFERENCES [CapsPay].[Hg_Schedule] ([Schedule_Id])
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Fr_Fringe_Rule_Assignment_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Rule_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Fr_Fringe_Rule_Assignment_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO
