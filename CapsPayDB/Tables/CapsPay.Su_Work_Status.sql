CREATE TABLE [CapsPay].[Su_Work_Status]
(
[Work_Status_Id] [smallint] NOT NULL IDENTITY(263, 1) NOT FOR REPLICATION,
[Union_Local_Id] [int] NULL,
[Work_Status] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Status_Desc] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Work_Status_Order] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Contract_Type_Id] [smallint] NULL,
[Is_Hide_From_Internal_Users] [bit] NOT NULL CONSTRAINT [DF__Su_Work_S__is_Hi__679914CA] DEFAULT ((0)),
[Is_Hide_From_External_Users] [bit] NOT NULL CONSTRAINT [DF__Su_Work_S__is_Hi__688D3903] DEFAULT ((0)),
[Is_Show_Pension_Gross] [bit] NOT NULL CONSTRAINT [DF__Su_Work_S__Is_Sh__61220807] DEFAULT ((0)),
[Is_Show_Pension_Units] [bit] NOT NULL CONSTRAINT [DF__Su_Work_S__Is_Sh__7885536E] DEFAULT ((0)),
[Is_Disallow_InOut_Times] [bit] NOT NULL CONSTRAINT [DF__Su_Work_S__Is_Di__736B1404] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Su_Work_Status] PRIMARY KEY CLUSTERED
(
	[Work_Status_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Su_Work_Status])
--)
--GO
ALTER TABLE [CapsPay].[Su_Work_Status] WITH NOCHECK ADD CONSTRAINT [FK_Su_Work_Status_Contract_Type_Id_Hg_Contract_Type] FOREIGN KEY ([Contract_Type_Id]) REFERENCES [CapsPay].[Hg_Contract_Type] ([Contract_Type_Id])
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Su_Work_Status]
ON [CapsPay].[Su_Work_Status]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Su_Work_Status (Work_Status_Id,
                                                              Union_Local_Id,
                                                              Work_Status,
                                                              Work_Status_Desc,
                                                              Work_Status_Order,
                                                              Is_Deleted,
                                                              Update_Count,
                                                              Updated_On,
                                                              Updated_By,
                                                              Contract_Type_Id,
                                                              Is_Hide_From_Internal_Users,
                                                              Is_Hide_From_External_Users,
                                                              Is_Show_Pension_Gross,
                                                              Is_Show_Pension_Units,
                                                              Is_Disallow_InOut_Times)
    SELECT      dd.Work_Status_Id,
                dd.Union_Local_Id,
                dd.Work_Status,
                dd.Work_Status_Desc,
                dd.Work_Status_Order,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_On,
                dd.Updated_By,
                dd.Contract_Type_Id,
                dd.Is_Hide_From_Internal_Users,
                dd.Is_Hide_From_External_Users,
                dd.Is_Show_Pension_Gross,
                dd.Is_Show_Pension_Units,
                dd.Is_Disallow_InOut_Times
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Work_Status_Id = dd.Work_Status_Id
     WHERE      (   ISNULL(id.Union_Local_Id, 0) != ISNULL(dd.Union_Local_Id, 0)
               OR   ISNULL(id.Work_Status, '') != ISNULL(dd.Work_Status, '')
               OR   ISNULL(id.Work_Status_Desc, '') != ISNULL(dd.Work_Status_Desc, '')
               OR   ISNULL(id.Work_Status_Order, 0) != ISNULL(dd.Work_Status_Order, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Contract_Type_Id, 0) != ISNULL(dd.Contract_Type_Id, 0)
               OR   ISNULL(id.Is_Hide_From_Internal_Users, 0) != ISNULL(dd.Is_Hide_From_Internal_Users, 0)
               OR   ISNULL(id.Is_Hide_From_External_Users, 0) != ISNULL(dd.Is_Hide_From_External_Users, 0)
               OR   ISNULL(id.Is_Show_Pension_Gross, 0) != ISNULL(dd.Is_Show_Pension_Gross, 0)
               OR   ISNULL(id.Is_Show_Pension_Units, 0) != ISNULL(dd.Is_Show_Pension_Units, 0)
               OR   ISNULL(id.Is_Disallow_InOut_Times, 0) != ISNULL(dd.Is_Disallow_InOut_Times, 0));
END;


GO
