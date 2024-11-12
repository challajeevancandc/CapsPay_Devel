CREATE TABLE [CapsPay].[Fr_Fringe_Line_Detail]
(
[Fr_Fringe_Line_Detail_Id] [int] NOT NULL IDENTITY(5307, 1) NOT FOR REPLICATION,
[Fr_Fringe_Line_Id] [int] NULL,
[Effective_Date] [date] NULL,
[Expiry_Date] [date] NULL,
[Pr_Vendor_Id] [int] NULL,
[Amount] [decimal] (11, 6) NULL,
[Multiplier_Code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rounding_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Min_Units] [decimal] (9, 4) NULL,
[Max_Units] [decimal] (9, 4) NULL,
[Max_Units_Daily] [decimal] (9, 4) NULL CONSTRAINT [DF_Fr_Fringe_Line_Detail_Max_Units_Daily] DEFAULT ((0.0000)),
[Cap_Daily] [decimal] (9, 2) NULL,
[Cap_Episode] [decimal] (9, 2) NULL,
[Cap_Project] [decimal] (9, 2) NULL,
[Cap_Annual] [decimal] (9, 2) NULL,
[Cap_Annual_Per_Client] [decimal] (9, 2) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Min_Amt_Daily] [decimal] (9, 2) NULL,
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Er_Match_Max_Percent] [decimal] (11, 6)  NULL CONSTRAINT [DF_Fr_Fringe_Line_Detail_Er_Match_Max_Percent] DEFAULT ((0.0000)),
[Max_Units_Weekly] [decimal] (9, 4) NULL CONSTRAINT [DF_Fr_Fringe_Line_Detail_Max_Units_Weekly] DEFAULT ((0.0000)),
Is_Show_On_Check_Stub BIT NOT NULL  CONSTRAINT DF_Fr_Fringe_Line_Detail_Is_Show_On_Check_Stub DEFAULT((0)),
Full_Shift_Hours_From TINYINT NULL,
Full_Shift_Hours_Upto TINYINT NULL,
Partial_Shift_Hours_From TINYINT NULL,
Partial_Shift_Hours_Upto TINYINT NULL,
[Is_Shift] [BIT] NULL CONSTRAINT [DF_Fr_Fringe_Line_Detail_Welfare_Days_Is_Shift] DEFAULT ((0))

 CONSTRAINT [PK_Fr_Fringe_Line_Detail] PRIMARY KEY CLUSTERED 
(
	[Fr_Fringe_Line_Detail_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Fr_Fringe_Line_Detail] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Line_Detail_Is_Deleted_Effective_Date_Expiry_Date] ON [CapsPay].[Fr_Fringe_Line_Detail] (  Is_Deleted ASC  , Effective_Date ASC  , Expiry_Date ASC  )   INCLUDE ( Fr_Fringe_Line_Id )  WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Line_Detail_Fr_Fringe_Line_Id_Effective_Date_Is_Deleted] ON [CapsPay].[Fr_Fringe_Line_Detail] ([Fr_Fringe_Line_Id], [Effective_Date], [Is_Deleted]) INCLUDE ([Amount], [Cap_Annual], [Cap_Annual_Per_Client], [Cap_Daily], [Cap_Episode], [Cap_Project], [Expiry_Date], [Fr_Fringe_Line_Detail_Id], [Max_Units], [Max_Units_Daily], [Min_Units], [Multiplier_Code], [Pr_Vendor_Id], [Rounding_Code],[ER_MATCH_MAX_PERCENT], [Update_Count], [Updated_By], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Line_Detail_Fr_Fringe_Line_Id_Is_Deleted] ON [CapsPay].[Fr_Fringe_Line_Detail] ([Fr_Fringe_Line_Id], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Line_Detail_Fr_Fringe_Line_Id_Is_Deleted_Effective_Date] ON [CapsPay].[Fr_Fringe_Line_Detail] ([Fr_Fringe_Line_Id], [Is_Deleted], [Effective_Date]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Line_Detail_Is_Deleted_Amount] ON [CapsPay].[Fr_Fringe_Line_Detail] ([Is_Deleted], [Amount]) INCLUDE ([Cap_Annual], [Cap_Annual_Per_Client], [Cap_Daily], [Cap_Episode], [Cap_Project], [Effective_Date], [Expiry_Date], [Fr_Fringe_Line_Detail_Id], [Fr_Fringe_Line_Id], [Max_Units], [Max_Units_Daily], [Min_Units], [Multiplier_Code], [Rounding_Code],[ER_MATCH_MAX_PERCENT]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Line_Detail_Multiplier_Code_Is_Deleted] ON [CapsPay].[Fr_Fringe_Line_Detail] ([Multiplier_Code], [Is_Deleted]) INCLUDE ([Fr_Fringe_Line_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Line_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Fr_Fringe_Line_Detail_Fr_Fringe_Line_Id_Fr_Fringe_Line] FOREIGN KEY ([Fr_Fringe_Line_Id]) REFERENCES [CapsPay].[Fr_Fringe_Line] ([Fr_Fringe_Line_Id])
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Line_Detail] WITH NOCHECK ADD CONSTRAINT [FK_Fr_Fringe_Line_Detail_Pr_Vendor_Id_Pr_Vendor] FOREIGN KEY ([Pr_Vendor_Id]) REFERENCES [CapsPay].[Pr_Vendor] ([Pr_Vendor_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Fr_Fringe_Line_Detail]
ON [CapsPay].[Fr_Fringe_Line_Detail]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Fr_Fringe_Line_Detail
    (
        Fr_Fringe_Line_Detail_Id,
        Fr_Fringe_Line_Id,
        Effective_Date,
        Expiry_Date,
        Pr_Vendor_Id,
        Amount,
        Multiplier_Code,
        Rounding_Code,
        Min_Units,
        Max_Units,
        Max_Units_Daily,
        Cap_Daily,
        Cap_Episode,
        Cap_Project,
        Cap_Annual,
        Cap_Annual_Per_Client,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Min_Amt_Daily,
        Er_Match_Max_Percent,
        Max_Units_Weekly
    )
    SELECT dd.Fr_Fringe_Line_Detail_Id,
           dd.Fr_Fringe_Line_Id,
           dd.Effective_Date,
           dd.Expiry_Date,
           dd.Pr_Vendor_Id,
           dd.Amount,
           dd.Multiplier_Code,
           dd.Rounding_Code,
           dd.Min_Units,
           dd.Max_Units,
           dd.Max_Units_Daily,
           dd.Cap_Daily,
           dd.Cap_Episode,
           dd.Cap_Project,
           dd.Cap_Annual,
           dd.Cap_Annual_Per_Client,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Min_Amt_Daily,
           dd.Er_Match_Max_Percent,
           dd.Max_Units_Weekly
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Fr_Fringe_Line_Detail_Id = dd.Fr_Fringe_Line_Detail_Id
    WHERE (
              ISNULL(id.Fr_Fringe_Line_Id, 0) != ISNULL(dd.Fr_Fringe_Line_Id, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Expiry_Date, '') != ISNULL(dd.Expiry_Date, '')
              OR ISNULL(id.Pr_Vendor_Id, 0) != ISNULL(dd.Pr_Vendor_Id, 0)
              OR ISNULL(id.Amount, 0) != ISNULL(dd.Amount, 0)
              OR ISNULL(id.Multiplier_Code, '') != ISNULL(dd.Multiplier_Code, '')
              OR ISNULL(id.Rounding_Code, '') != ISNULL(dd.Rounding_Code, '')
              OR ISNULL(id.Min_Units, 0) != ISNULL(dd.Min_Units, 0)
              OR ISNULL(id.Max_Units, 0) != ISNULL(dd.Max_Units, 0)
              OR ISNULL(id.Max_Units_Daily, 0) != ISNULL(dd.Max_Units_Daily, 0)
              OR ISNULL(id.Cap_Daily, 0) != ISNULL(dd.Cap_Daily, 0)
              OR ISNULL(id.Cap_Episode, 0) != ISNULL(dd.Cap_Episode, 0)
              OR ISNULL(id.Cap_Project, 0) != ISNULL(dd.Cap_Project, 0)
              OR ISNULL(id.Cap_Annual, 0) != ISNULL(dd.Cap_Annual, 0)
              OR ISNULL(id.Cap_Annual_Per_Client, 0) != ISNULL(dd.Cap_Annual_Per_Client, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Min_Amt_Daily, 0) != ISNULL(dd.Min_Amt_Daily, 0)
              OR ISNULL(id.Er_Match_Max_Percent, 0) != ISNULL(dd.Er_Match_Max_Percent, 0)
              OR ISNULL(id.Max_Units_Weekly, 0) != ISNULL(dd.Max_Units_Weekly, 0)
          );
END;

GO