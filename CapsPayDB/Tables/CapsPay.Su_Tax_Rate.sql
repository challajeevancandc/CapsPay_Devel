CREATE TABLE [CapsPay].[Su_Tax_Rate]
(
[Tax_Rate_Id] [tinyint] NOT NULL IDENTITY(6, 1) NOT FOR REPLICATION,
[Location_Id] [smallint] NULL,
[Print_Order] [int] NULL,
[Tax_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tax_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tax_Rate] [decimal] (16, 6) NULL,
[Effective_Date] [date] NULL,
[Wage_Base] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Su_Tax_Rate] PRIMARY KEY CLUSTERED
(
	[Tax_Rate_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Su_Tax_Rate])
--)
--GO
ALTER TABLE [CapsPay].[Su_Tax_Rate] WITH NOCHECK ADD CONSTRAINT [FK_Su_Tax_Rate_Location_Id_Su_Location] FOREIGN KEY ([Location_Id]) REFERENCES [CapsPay].[Su_Location] ([Location_Id])
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Su_Tax_Rate]
ON [CapsPay].[Su_Tax_Rate]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Su_Tax_Rate (Tax_Rate_Id,
                                                           Location_Id,
                                                           Print_Order,
                                                           Tax_Name,
                                                           Tax_State,
                                                           Tax_Rate,
                                                           Effective_Date,
                                                           Wage_Base,
                                                           Is_Deleted,
                                                           Update_Count,
                                                           Updated_On,
                                                           Updated_By)
    SELECT      dd.Tax_Rate_Id,
                dd.Location_Id,
                dd.Print_Order,
                dd.Tax_Name,
                dd.Tax_State,
                dd.Tax_Rate,
                dd.Effective_Date,
                dd.Wage_Base,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_On,
                dd.Updated_By
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Tax_Rate_Id = dd.Tax_Rate_Id
     WHERE      (   ISNULL(id.Location_Id, 0) != ISNULL(dd.Location_Id, 0)
               OR   ISNULL(id.Print_Order, 0) != ISNULL(dd.Print_Order, 0)
               OR   ISNULL(id.Tax_Name, '') != ISNULL(dd.Tax_Name, '')
               OR   ISNULL(id.Tax_State, '') != ISNULL(dd.Tax_State, '')
               OR   ISNULL(id.Tax_Rate, 0) != ISNULL(dd.Tax_Rate, 0)
               OR   ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
               OR   ISNULL(id.Wage_Base, 0) != ISNULL(dd.Wage_Base, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0));
END;

