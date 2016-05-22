CREATE TABLE [CapsPay].[Hg_Prod_Fee_Assignment]
(
[Prod_Fee_Assignment_Id] [int] NOT NULL IDENTITY(184, 1) NOT FOR REPLICATION,
[Contract_Id] [int] NULL,
[Work_Status] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Status_Desc] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_Number] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_Of_Week] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Union_Contract_Id] [int] NULL,
[Schedule_Id] [int] NULL,
[Schedule_Occupation_Id] [int] NULL,
[Hire_Location_Id] [smallint] NULL,
[Work_Zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Prod] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Pay_Prod_Fee] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Updated_On] [datetime] NULL,
[Update_Count] [int] NULL,
[Updated_By] [int] NULL,
[Project_Special_Rule_Id] [smallint] NULL,
[Budget_Type_Id] [tinyint] NULL,
[Project_Category_Id] [tinyint] NULL
)
GO
ALTER TABLE [CapsPay].[Hg_Prod_Fee_Assignment] ADD CONSTRAINT [PK_Hg_Prod_Fee_Assignment] PRIMARY KEY CLUSTERED  ([Prod_Fee_Assignment_Id])
GO
ALTER TABLE [CapsPay].[Hg_Prod_Fee_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Prod_Fee_Assignment_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Hg_Prod_Fee_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Prod_Fee_Assignment_Schedule_Id_Hg_Schedule] FOREIGN KEY ([Schedule_Id]) REFERENCES [CapsPay].[Hg_Schedule] ([Schedule_Id])
GO
ALTER TABLE [CapsPay].[Hg_Prod_Fee_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Prod_Fee_Assignment_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Hg_Prod_Fee_Assignment] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Prod_Fee_Assignment_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO
