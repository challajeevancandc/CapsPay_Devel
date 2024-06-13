CREATE TABLE [CapsPay].[Su_Paytype_Mapping]
(
[Gross_Mapping_Id] [int] NOT NULL IDENTITY(858, 1) NOT FOR REPLICATION,
[Contract_Id] [int] NULL,
[Union_Contract_Id] [int] NULL,
[Schedule_Id] [int] NULL,
[Schedule_Occupation_Id] [int] NULL,
[Htg_Pay_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Pay_Type_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sort_Order] [int] NULL CONSTRAINT [DF_Su_Paytype_Mapping_Sort_Order] DEFAULT ((0)),
[Meal_Penalty] [smallint] NULL,
[G_Mult] [decimal] (12, 6) NULL,
[Work_Status_Desc] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Compable] [bit] NULL,
[Is_Billable] [bit] NULL,
[Is_Holidayable] [bit] NULL,
[Is_Vacationable] [bit] NULL,
[Is_Taxable] [bit] NULL,
[Day_Number] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Incl_Gold_Hrs_In_Weekly_Gty] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Not_Null_Count] [int] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Su_Paytype_Mapping] PRIMARY KEY CLUSTERED
(
	[Gross_Mapping_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Su_Paytype_Mapping])
--)
--GO
ALTER TABLE [CapsPay].[Su_Paytype_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Su_Paytype_Mapping_Contract_Id_Hg_Contract] FOREIGN KEY ([Contract_Id]) REFERENCES [CapsPay].[Hg_Contract] ([Contract_Id])
GO
ALTER TABLE [CapsPay].[Su_Paytype_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Su_Paytype_Mapping_Schedule_Id_Hg_Schedule] FOREIGN KEY ([Schedule_Id]) REFERENCES [CapsPay].[Hg_Schedule] ([Schedule_Id])
GO
ALTER TABLE [CapsPay].[Su_Paytype_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Su_Paytype_Mapping_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
ALTER TABLE [CapsPay].[Su_Paytype_Mapping] WITH NOCHECK ADD CONSTRAINT [FK_Su_Paytype_Mapping_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Su_Paytype_Mapping]
ON [CapsPay].[Su_Paytype_Mapping]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Su_Paytype_Mapping (Gross_Mapping_Id,
                                                                  Contract_Id,
                                                                  Union_Contract_Id,
                                                                  Schedule_Id,
                                                                  Schedule_Occupation_Id,
                                                                  Htg_Pay_Code,
                                                                  Pay_Type_Code,
                                                                  Sort_Order,
                                                                  Meal_Penalty,
                                                                  G_Mult,
                                                                  Work_Status_Desc,
                                                                  Is_Compable,
                                                                  Is_Billable,
                                                                  Is_Holidayable,
                                                                  Is_Vacationable,
                                                                  Is_Taxable,
                                                                  Day_Number,
                                                                  Incl_Gold_Hrs_In_Weekly_Gty,
                                                                  Not_Null_Count,
                                                                  Is_Deleted,
                                                                  Update_Count,
                                                                  Updated_On,
                                                                  Updated_By)
    SELECT      dd.Gross_Mapping_Id,
                dd.Contract_Id,
                dd.Union_Contract_Id,
                dd.Schedule_Id,
                dd.Schedule_Occupation_Id,
                dd.Htg_Pay_Code,
                dd.Pay_Type_Code,
                dd.Sort_Order,
                dd.Meal_Penalty,
                dd.G_Mult,
                dd.Work_Status_Desc,
                dd.Is_Compable,
                dd.Is_Billable,
                dd.Is_Holidayable,
                dd.Is_Vacationable,
                dd.Is_Taxable,
                dd.Day_Number,
                dd.Incl_Gold_Hrs_In_Weekly_Gty,
                dd.Not_Null_Count,
                dd.Is_Deleted,
                dd.Update_Count,
                dd.Updated_On,
                dd.Updated_By
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Gross_Mapping_Id = dd.Gross_Mapping_Id
     WHERE      (   ISNULL(id.Contract_Id, 0) != ISNULL(dd.Contract_Id, 0)
               OR   ISNULL(id.Union_Contract_Id, 0) != ISNULL(dd.Union_Contract_Id, 0)
               OR   ISNULL(id.Schedule_Id, 0) != ISNULL(dd.Schedule_Id, 0)
               OR   ISNULL(id.Schedule_Occupation_Id, 0) != ISNULL(dd.Schedule_Occupation_Id, 0)
               OR   ISNULL(id.Htg_Pay_Code, '') != ISNULL(dd.Htg_Pay_Code, '')
               OR   ISNULL(id.Pay_Type_Code, '') != ISNULL(dd.Pay_Type_Code, '')
               OR   ISNULL(id.Sort_Order, 0) != ISNULL(dd.Sort_Order, 0)
               OR   ISNULL(id.Meal_Penalty, 0) != ISNULL(dd.Meal_Penalty, 0)
               OR   ISNULL(id.G_Mult, 0) != ISNULL(dd.G_Mult, 0)
               OR   ISNULL(id.Work_Status_Desc, '') != ISNULL(dd.Work_Status_Desc, '')
               OR   ISNULL(id.Is_Compable, 0) != ISNULL(dd.Is_Compable, 0)
               OR   ISNULL(id.Is_Billable, 0) != ISNULL(dd.Is_Billable, 0)
               OR   ISNULL(id.Is_Holidayable, 0) != ISNULL(dd.Is_Holidayable, 0)
               OR   ISNULL(id.Is_Vacationable, 0) != ISNULL(dd.Is_Vacationable, 0)
               OR   ISNULL(id.Is_Taxable, 0) != ISNULL(dd.Is_Taxable, 0)
               OR   ISNULL(id.Day_Number, '') != ISNULL(dd.Day_Number, '')
               OR   ISNULL(id.Incl_Gold_Hrs_In_Weekly_Gty, '') != ISNULL(dd.Incl_Gold_Hrs_In_Weekly_Gty, '')
               OR   ISNULL(id.Not_Null_Count, 0) != ISNULL(dd.Not_Null_Count, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0));
END;

GO