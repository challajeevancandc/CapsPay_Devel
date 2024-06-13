CREATE TABLE [CapsPay].[User_Preference_Page_View]
(
[User_Preference_Page_View_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
[Updated_By] [int] NULL,
[Is_Default] [bit] NULL CONSTRAINT [User_Preference_Page_View_Is_Default] DEFAULT ((0)),
[View_Name] VARCHAR(100) NULL,
[Page_View_Type] VARCHAR(100) NULL,
[Page_View_Columns] VARCHAR(3000) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_User_Preference_Page_View] PRIMARY KEY CLUSTERED
(
	[User_Preference_Page_View_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[User_Preference_Page_View])
--)
--GO
ALTER TABLE [CapsPay].[User_Preference_Page_View] WITH NOCHECK ADD CONSTRAINT [FK_User_Preference_Page_View_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_User_Preference_Page_View]
ON [CapsPay].[User_Preference_Page_View]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.User_Preference_Page_View (User_Preference_Page_View_Id,
                                                                         Eor_Id,
                                                                         Updated_By,
                                                                         Is_Default,
                                                                         View_Name,
                                                                         Page_View_Type,
                                                                         Page_View_Columns,
                                                                         Is_Deleted,
                                                                         Update_Count,
                                                                         Updated_On)
    SELECT      dd.User_Preference_Page_View_Id,
                dd.Eor_Id,
                dd.Updated_By,
                dd.Is_Default,
                dd.View_Name,
                dd.Page_View_Type,
                dd.Page_View_Columns,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_On
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.User_Preference_Page_View_Id = dd.User_Preference_Page_View_Id
     WHERE      (   ISNULL(id.Eor_Id, 0) != ISNULL(dd.Eor_Id, 0)
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Is_Default, 0) != ISNULL(dd.Is_Default, 0)
               OR   ISNULL(id.View_Name, '') != ISNULL(dd.View_Name, '')
               OR   ISNULL(id.Page_View_Type, '') != ISNULL(dd.Page_View_Type, '')
               OR   ISNULL(id.Page_View_Columns, '') != ISNULL(dd.Page_View_Columns, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, ''));
END;
GO