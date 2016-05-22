CREATE TABLE [CapsPay].[Hg_Min_Call_Assignment]
(
[Hg_Min_Call_Assignment_Id] [int] NOT NULL IDENTITY(18681, 1) NOT FOR REPLICATION,
[Contract_Id] [int] NULL,
[Day_Type] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_Number] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_Of_Week] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Union_Contract_Id] [int] NULL,
[Schedule_Id] [int] NULL,
[Schedule_Occupation_Id] [int] NULL,
[Hire_Location_Id] [smallint] NULL,
[Work_Zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Prod] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Number_Of_Days_Worked] [int] NULL,
[Min_Call_Hours] [decimal] (9, 2) NULL,
[Rpv_Min_Call_Hours] [decimal] (9, 2) NULL CONSTRAINT [DF_Hg_Min_Call_Assignment_Rpv_Min_Call_Hours] DEFAULT ((0.00)),
[Rpv_Min_Call_Mult] [int] NULL CONSTRAINT [DF_Hg_Min_Call_Assignment_Rpv_Min_Call_Mult] DEFAULT ((0)),
[Is_Deleted] [bit] NULL,
[Updated_On] [datetime] NULL,
[Update_Count] [int] NULL,
[Updated_By] [int] NULL,
[Project_Special_Rule_Id] [smallint] NULL,
[Contract_Type_Id] [smallint] NULL,
[Budget_Type_Id] [tinyint] NULL,
[Project_Category_Id] [tinyint] NULL
)
GO
ALTER TABLE [CapsPay].[Hg_Min_Call_Assignment] ADD CONSTRAINT [PK_Hg_Min_Call_Assignment] PRIMARY KEY CLUSTERED  ([Hg_Min_Call_Assignment_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Min_Call_Assignment_Contract_Id_Is_Deleted] ON [CapsPay].[Hg_Min_Call_Assignment] ([Contract_Id], [Is_Deleted])
GO
ALTER TABLE [CapsPay].[Hg_Min_Call_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Min_Call_Assignment_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Hg_Min_Call_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Min_Call_Assignment_Schedule_Id_Hg_Schedule] FOREIGN KEY ([Schedule_Id]) REFERENCES [CapsPay].[Hg_Schedule] ([Schedule_Id])
GO
ALTER TABLE [CapsPay].[Hg_Min_Call_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Min_Call_Assignment_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Hg_Min_Call_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Min_Call_Assignment_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO
