CREATE TABLE [CapsPay].[Sys_Printer]
(
[Printer_Id] [tinyint] NOT NULL IDENTITY(86, 1) NOT FOR REPLICATION,
[Printer_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Office_Id] [tinyint] NULL,
[Is_Report_Printer] [bit] NULL,
[Is_Check_Printer] [bit] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Sys_Printer_Is_Deleted] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Update_Count] [int] NULL,
[Updated_By] [int] NULL,
[Updated_On] [datetime] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Sys_Printer] PRIMARY KEY CLUSTERED
(
	[Printer_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Sys_Printer])
--)
--GO
ALTER TABLE [CapsPay].[Sys_Printer] WITH NOCHECK ADD CONSTRAINT [FK_Sys_Printer_Office_Id_Ax_Office] FOREIGN KEY ([Office_Id]) REFERENCES [CapsPay].[Ax_Office] ([Office_Id])
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Sys_Printer]
ON [CapsPay].[Sys_Printer]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Sys_Printer (Printer_Id,
                                                           Printer_Name,
                                                           Office_Id,
                                                           Is_Report_Printer,
                                                           Is_Check_Printer,
                                                           Is_Deleted,
                                                           Created_On,
                                                           Update_Count,
                                                           Updated_By,
                                                           Updated_On)
    SELECT      dd.Printer_Id,
                dd.Printer_Name,
                dd.Office_Id,
                dd.Is_Report_Printer,
                dd.Is_Check_Printer,
                dd.Is_Deleted,
                dd.Created_On,
                dd.Update_Count,
                dd.Updated_By,
                dd.Updated_On
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Printer_Id = dd.Printer_Id
     WHERE      (   ISNULL(id.Printer_Name, '') != ISNULL(dd.Printer_Name, '')
               OR   ISNULL(id.Office_Id, 0) != ISNULL(dd.Office_Id, 0)
               OR   ISNULL(id.Is_Report_Printer, 0) != ISNULL(dd.Is_Report_Printer, 0)
               OR   ISNULL(id.Is_Check_Printer, 0) != ISNULL(dd.Is_Check_Printer, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, ''));
END;

GO