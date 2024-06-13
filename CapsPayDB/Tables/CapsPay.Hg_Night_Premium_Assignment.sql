CREATE TABLE [CapsPay].[Hg_Night_Premium_Assignment]
(
[Night_Premium_Assignment_Id] [int] NOT NULL IDENTITY(684, 1) NOT FOR REPLICATION,
[Contract_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Union_Contract_Id] [int] NULL,
[Schedule_Id] [int] NULL,
[Schedule_Occupation_Id] [int] NULL,
[Hire_Location_Id] [smallint] NULL,
[Night_Premium_Id] [int] NULL,
[Work_Zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_State] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Prod] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Project_Special_Rule_Id] [smallint] NULL,
[Contract_Type_Id] [smallint] NULL,
[Budget_Type_Id] [tinyint] NULL,
[Project_Category_Id] [tinyint] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Hg_Night_Premium_Assignment] PRIMARY KEY CLUSTERED 
(
	[Night_Premium_Assignment_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Night_Premium_Assignment] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Hg_Night_Premium_Assignment_Contract_Id_Is_Deleted_Union_Contract_Id_Schedule_Id_Schedule_Occupation_Id_Project] ON [CapsPay].[Hg_Night_Premium_Assignment] ([Contract_Id], [Is_Deleted],[Union_Contract_Id], [Schedule_Id], [Schedule_Occupation_Id], [Project_Special_Rule_Id], [Budget_Type_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Night_Premium_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Night_Premium_Assignment_Budget_Type_Id_Cl_Budget_Type] FOREIGN KEY ([Budget_Type_Id]) REFERENCES [CapsPay].[Cl_Budget_Type] ([Budget_Type_Id])
GO
ALTER TABLE [CapsPay].[Hg_Night_Premium_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Night_Premium_Assignment_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Hg_Night_Premium_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Night_Premium_Assignment_Contract_Type_Id_Hg_Contract_Type] FOREIGN KEY ([Contract_Type_Id]) REFERENCES [CapsPay].[Hg_Contract_Type] ([Contract_Type_Id])
GO
ALTER TABLE [CapsPay].[Hg_Night_Premium_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Night_Premium_Assignment_Hire_Location_Id_Su_Hire_Location] FOREIGN KEY ([Hire_Location_Id]) REFERENCES [CapsPay].[Su_Hire_Location] ([Hire_Location_Id])
GO
ALTER TABLE [CapsPay].[Hg_Night_Premium_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Night_Premium_Assignment_Night_Premium_Id_Hg_Night_Premium] FOREIGN KEY ([Night_Premium_Id]) REFERENCES [CapsPay].[Hg_Night_Premium] ([Night_Premium_Id])
GO
ALTER TABLE [CapsPay].[Hg_Night_Premium_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Night_Premium_Assignment_Project_Category_Id_Cl_Project_Category] FOREIGN KEY ([Project_Category_Id]) REFERENCES [CapsPay].[Cl_Project_Category] ([Project_Category_Id])
GO
ALTER TABLE [CapsPay].[Hg_Night_Premium_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Night_Premium_Assignment_Project_Special_Rule_Id_Cl_Project_Special_Rule] FOREIGN KEY ([Project_Special_Rule_Id]) REFERENCES [CapsPay].[Cl_Project_Special_Rule] ([Project_Special_Rule_Id])
GO
ALTER TABLE [CapsPay].[Hg_Night_Premium_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Night_Premium_Assignment_Schedule_Id_Hg_Schedule] FOREIGN KEY ([Schedule_Id]) REFERENCES [CapsPay].[Hg_Schedule] ([Schedule_Id])
GO
ALTER TABLE [CapsPay].[Hg_Night_Premium_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Night_Premium_Assignment_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Hg_Night_Premium_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Night_Premium_Assignment_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Night_Premium_Assignment]
ON [CapsPay].[Hg_Night_Premium_Assignment]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Night_Premium_Assignment
    (
        Night_Premium_Assignment_Id,
        Contract_Id,
        Effective_Date,
        Union_Contract_Id,
        Schedule_Id,
        Schedule_Occupation_Id,
        Hire_Location_Id,
        Night_Premium_Id,
        Work_Zone,
        Work_State,
        Is_Prod,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Project_Special_Rule_Id,
        Contract_Type_Id,
        Budget_Type_Id,
        Project_Category_Id
    )
    SELECT dd.Night_Premium_Assignment_Id,
           dd.Contract_Id,
           dd.Effective_Date,
           dd.Union_Contract_Id,
           dd.Schedule_Id,
           dd.Schedule_Occupation_Id,
           dd.Hire_Location_Id,
           dd.Night_Premium_Id,
           dd.Work_Zone,
           dd.Work_State,
           dd.Is_Prod,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Project_Special_Rule_Id,
           dd.Contract_Type_Id,
           dd.Budget_Type_Id,
           dd.Project_Category_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Night_Premium_Assignment_Id = dd.Night_Premium_Assignment_Id
    WHERE (
              ISNULL(id.Contract_Id, 0) != ISNULL(dd.Contract_Id, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Union_Contract_Id, 0) != ISNULL(dd.Union_Contract_Id, 0)
              OR ISNULL(id.Schedule_Id, 0) != ISNULL(dd.Schedule_Id, 0)
              OR ISNULL(id.Schedule_Occupation_Id, 0) != ISNULL(dd.Schedule_Occupation_Id, 0)
              OR ISNULL(id.Hire_Location_Id, 0) != ISNULL(dd.Hire_Location_Id, 0)
              OR ISNULL(id.Night_Premium_Id, 0) != ISNULL(dd.Night_Premium_Id, 0)
              OR ISNULL(id.Work_Zone, '') != ISNULL(dd.Work_Zone, '')
              OR ISNULL(id.Work_State, '') != ISNULL(dd.Work_State, '')
              OR ISNULL(id.Is_Prod, '') != ISNULL(dd.Is_Prod, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Project_Special_Rule_Id, 0) != ISNULL(dd.Project_Special_Rule_Id, 0)
              OR ISNULL(id.Contract_Type_Id, 0) != ISNULL(dd.Contract_Type_Id, 0)
              OR ISNULL(id.Budget_Type_Id, 0) != ISNULL(dd.Budget_Type_Id, 0)
              OR ISNULL(id.Project_Category_Id, 0) != ISNULL(dd.Project_Category_Id, 0)
          );
END;

GO