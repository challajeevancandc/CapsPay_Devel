CREATE TABLE [CapsPay].[Hg_Scale_Rate]
(
[Scale_Rate_Id] [int] NOT NULL IDENTITY(529344, 1) NOT FOR REPLICATION,
[Schedule_Occupation_Id] [int] NULL,
[Work_Zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Prod] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Scale_Rate] [decimal] (16, 6) NULL,
[Distant_Scale_Rate] [decimal] (16, 6) NULL,
[Rate_Units] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Hourly_Scale_Rate] [decimal] (16, 6) NULL,
[Distant_Hourly_Scale_Rate] [decimal] (16, 6) NULL,
[Benefit_Hourly_Scale_Rate] [decimal] (16, 6) NULL,
[Hourly_Scale_Ot_Rate] [decimal] (16, 6) NULL CONSTRAINT [DF_Hg_Scale_Rate_Hourly_Scale_Ot_Rate] DEFAULT ((0.00)),
[Distant_Hourly_Scale_Ot_Rate] [decimal] (16, 6) NULL,
[Scale_Prod_Fee] [decimal] (16, 6) NULL CONSTRAINT [DF_Hg_Scale_Rate_Scale_Prod_Fee] DEFAULT ((0.00)),
[Distant_Scale_Prod_Fee] [decimal] (16, 6) NULL,
[Scale_Prod_Fee_Units] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Effective_Date] [date] NULL,
[Import_Datetime] [datetime] NULL,
[Import_File_Name] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Contract_Type_Id] [smallint] NULL,
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Is_Presumed_Salary] [BIT]  NULL CONSTRAINT [DF_Hg_Scale_Rate_Is_Presumed_Salary] DEFAULT ((0)),
[Presumed_Salary] [decimal] (9, 2) NULL
CONSTRAINT [PK_Hg_Scale_Rate] PRIMARY KEY CLUSTERED
(
	[Scale_Rate_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Scale_Rate]
ON [CapsPay].[Hg_Scale_Rate]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Scale_Rate
    (
        Scale_Rate_Id,
        Schedule_Occupation_Id,
        Work_Zone,
        Is_Prod,
        Scale_Rate,
        Distant_Scale_Rate,
        Rate_Units,
        Hourly_Scale_Rate,
        Distant_Hourly_Scale_Rate,
        Benefit_Hourly_Scale_Rate,
        Hourly_Scale_Ot_Rate,
        Distant_Hourly_Scale_Ot_Rate,
        Scale_Prod_Fee,
        Distant_Scale_Prod_Fee,
        Scale_Prod_Fee_Units,
        Effective_Date,
        Import_Datetime,
        Import_File_Name,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Contract_Type_Id,
        Is_Presumed_Salary,
        Presumed_Salary
    )
    SELECT dd.Scale_Rate_Id,
           dd.Schedule_Occupation_Id,
           dd.Work_Zone,
           dd.Is_Prod,
           dd.Scale_Rate,
           dd.Distant_Scale_Rate,
           dd.Rate_Units,
           dd.Hourly_Scale_Rate,
           dd.Distant_Hourly_Scale_Rate,
           dd.Benefit_Hourly_Scale_Rate,
           dd.Hourly_Scale_Ot_Rate,
           dd.Distant_Hourly_Scale_Ot_Rate,
           dd.Scale_Prod_Fee,
           dd.Distant_Scale_Prod_Fee,
           dd.Scale_Prod_Fee_Units,
           dd.Effective_Date,
           dd.Import_Datetime,
           dd.Import_File_Name,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Contract_Type_Id,
           dd.Is_Presumed_Salary,
           dd.Presumed_Salary
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Scale_Rate_Id = dd.Scale_Rate_Id
    WHERE (
              ISNULL(id.Schedule_Occupation_Id, 0) != ISNULL(dd.Schedule_Occupation_Id, 0)
              OR ISNULL(id.Work_Zone, '') != ISNULL(dd.Work_Zone, '')
              OR ISNULL(id.Is_Prod, '') != ISNULL(dd.Is_Prod, '')
              OR ISNULL(id.Scale_Rate, 0) != ISNULL(dd.Scale_Rate, 0)
              OR ISNULL(id.Distant_Scale_Rate, 0) != ISNULL(dd.Distant_Scale_Rate, 0)
              OR ISNULL(id.Rate_Units, '') != ISNULL(dd.Rate_Units, '')
              OR ISNULL(id.Hourly_Scale_Rate, 0) != ISNULL(dd.Hourly_Scale_Rate, 0)
              OR ISNULL(id.Distant_Hourly_Scale_Rate, 0) != ISNULL(dd.Distant_Hourly_Scale_Rate, 0)
              OR ISNULL(id.Benefit_Hourly_Scale_Rate, 0) != ISNULL(dd.Benefit_Hourly_Scale_Rate, 0)
              OR ISNULL(id.Hourly_Scale_Ot_Rate, 0) != ISNULL(dd.Hourly_Scale_Ot_Rate, 0)
              OR ISNULL(id.Distant_Hourly_Scale_Ot_Rate, 0) != ISNULL(dd.Distant_Hourly_Scale_Ot_Rate, 0)
              OR ISNULL(id.Scale_Prod_Fee, 0) != ISNULL(dd.Scale_Prod_Fee, 0)
              OR ISNULL(id.Distant_Scale_Prod_Fee, 0) != ISNULL(dd.Distant_Scale_Prod_Fee, 0)
              OR ISNULL(id.Scale_Prod_Fee_Units, '') != ISNULL(dd.Scale_Prod_Fee_Units, '')
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Import_Datetime, '') != ISNULL(dd.Import_Datetime, '')
              OR ISNULL(id.Import_File_Name, '') != ISNULL(dd.Import_File_Name, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Contract_Type_Id, 0) != ISNULL(dd.Contract_Type_Id, 0)
              OR ISNULL(id.Is_Presumed_Salary, 0) != ISNULL(dd.Is_Presumed_Salary, 0)
              OR ISNULL(id.Presumed_Salary, 0) != ISNULL(dd.Presumed_Salary, 0)
          );
END;
GO
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Scale_Rate] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Hg_Scale_Rate_Distant_Hourly_Scale_Rate] ON [CapsPay].[Hg_Scale_Rate] ([Distant_Hourly_Scale_Rate]) INCLUDE ([Benefit_Hourly_Scale_Rate], [Contract_Type_Id], [Distant_Hourly_Scale_Ot_Rate], [Distant_Scale_Prod_Fee], [Distant_Scale_Rate], [Effective_Date], [Hourly_Scale_Ot_Rate], [Hourly_Scale_Rate], [Import_Datetime], [Import_File_Name], [Is_Deleted], [Is_Prod], [Rate_Units], [Scale_Prod_Fee], [Scale_Prod_Fee_Units], [Scale_Rate], [Scale_Rate_Id], [Schedule_Occupation_Id], [Update_Count], [Updated_By], [Updated_On], [Work_Zone]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Scale_Rate_Distant_Hourly_Scale_Rate_Is_Deleted] ON [CapsPay].[Hg_Scale_Rate] ([Distant_Hourly_Scale_Rate], [Is_Deleted]) INCLUDE ([Benefit_Hourly_Scale_Rate], [Contract_Type_Id], [Distant_Hourly_Scale_Ot_Rate], [Distant_Scale_Prod_Fee], [Distant_Scale_Rate], [Effective_Date], [Hourly_Scale_Ot_Rate], [Hourly_Scale_Rate], [Import_Datetime], [Import_File_Name], [Is_Prod], [Rate_Units], [Scale_Prod_Fee], [Scale_Prod_Fee_Units], [Scale_Rate], [Scale_Rate_Id], [Schedule_Occupation_Id], [Update_Count], [Updated_By], [Updated_On], [Work_Zone]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Scale_Rate_Distant_Scale_Rate_Is_Deleted] ON [CapsPay].[Hg_Scale_Rate] ([Distant_Scale_Rate], [Is_Deleted]) INCLUDE ([Benefit_Hourly_Scale_Rate], [Contract_Type_Id], [Distant_Hourly_Scale_Ot_Rate], [Distant_Hourly_Scale_Rate], [Distant_Scale_Prod_Fee], [Effective_Date], [Hourly_Scale_Ot_Rate], [Hourly_Scale_Rate], [Import_Datetime], [Import_File_Name], [Is_Prod], [Rate_Units], [Scale_Prod_Fee], [Scale_Prod_Fee_Units], [Scale_Rate], [Scale_Rate_Id], [Schedule_Occupation_Id], [Update_Count], [Updated_By], [Updated_On], [Work_Zone]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Scale_Rate_Effective_Date] ON [CapsPay].[Hg_Scale_Rate] ([Effective_Date]) INCLUDE ([Schedule_Occupation_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Scale_Rate_Is_Deleted_Effective_Date] ON [CapsPay].[Hg_Scale_Rate] ([Is_Deleted], [Effective_Date]) INCLUDE ([Schedule_Occupation_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Scale_Rate_Schedule_Occupation_Id_Is_Deleted] ON [CapsPay].[Hg_Scale_Rate] ([Schedule_Occupation_Id], [Is_Deleted]) INCLUDE ([Benefit_Hourly_Scale_Rate], [Distant_Hourly_Scale_Ot_Rate], [Distant_Hourly_Scale_Rate], [Distant_Scale_Prod_Fee], [Distant_Scale_Rate], [Effective_Date], [Hourly_Scale_Ot_Rate], [Hourly_Scale_Rate], [Rate_Units], [Scale_Prod_Fee], [Scale_Prod_Fee_Units], [Scale_Rate], [Work_Zone]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Scale_Rate_Schedule_Occupation_Id_Is_Deleted_Effective_Date] ON [CapsPay].[Hg_Scale_Rate] ([Schedule_Occupation_Id], [Is_Deleted], [Effective_Date]) INCLUDE ([Contract_Type_Id], [Updated_On]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Scale_Rate] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Scale_Rate_Contract_Type_Id_Hg_Contract_Type] FOREIGN KEY ([Contract_Type_Id]) REFERENCES [CapsPay].[Hg_Contract_Type] ([Contract_Type_Id])
GO
ALTER TABLE [CapsPay].[Hg_Scale_Rate] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Scale_Rate_Schedule_Occupation_Id_Hg_Schedule_Occupation] FOREIGN KEY ([Schedule_Occupation_Id]) REFERENCES [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Occupation_Id])
GO
