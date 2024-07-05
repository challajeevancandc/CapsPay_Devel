CREATE TABLE [CapsPay].[Hg_Schedule_Occupation]
(
[Schedule_Occupation_Id] [INT] NOT NULL IDENTITY(218435, 1) NOT FOR REPLICATION,
[Schedule_Id] [INT] NULL,
[Occ_Code] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [VARCHAR] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Am_Occ_Code] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Guarantee_Hours] [DECIMAL] (9, 2) NULL,
[Distant_Guarantee_Hours] [DECIMAL] (9, 2) NULL,
[Guarantee_Days] [INT] NULL,
[Distant_Guarantee_Days] [INT] NULL,
[Is_Calc_Prod_Fee] [BIT] NULL,
[Wcomp_Type_Code] [VARCHAR] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Wcomp_Fee_Override] [VARCHAR] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Union_Occ_Code] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Talent] [BIT] NULL CONSTRAINT [DF_Hg_Schedule_Occupation_Is_Talent] DEFAULT ((0)),
[Is_Allowed_For_Corp] [BIT] NULL CONSTRAINT [DF_Hg_Schedule_Occupation_Is_Allowed_For_Corp] DEFAULT ((0)),
[Is_Active] [BIT] NULL CONSTRAINT [DF_Hg_Schedule_Occupation_Is_Active] DEFAULT ((1)),
[Is_Deleted] [BIT] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [INT] NULL,
[Is_Executive] [BIT] NULL CONSTRAINT [DF_Hg_Schedule_Occupation_Is_Executive] DEFAULT ((0)),
[Is_Nymtf] [BIT] NULL CONSTRAINT [DF_Hg_Schedule_Occupation_Is_Nymtf] DEFAULT ((0)),
[EEO1_Code] [VARCHAR] (20) NULL,
[MDR_Rate] [DECIMAL] (16, 2) NULL CONSTRAINT [DF_Hg_Union_Contract_MDR_Rate] DEFAULT ((0.00)),
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Expiry_Date] [date] NULL
CONSTRAINT [PK_Hg_Schedule_Occupation] PRIMARY KEY CLUSTERED
(
	[Schedule_Occupation_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Schedule_Occupation]
ON [CapsPay].[Hg_Schedule_Occupation]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Schedule_Occupation
    (
        Schedule_Occupation_Id,
        Schedule_Id,
        Occ_Code,
        Description,
        Am_Occ_Code,
        Guarantee_Hours,
        Distant_Guarantee_Hours,
        Guarantee_Days,
        Distant_Guarantee_Days,
        Is_Calc_Prod_Fee,
        Wcomp_Type_Code,
        Wcomp_Fee_Override,
        Union_Occ_Code,
        Is_Talent,
        Is_Allowed_For_Corp,
        Is_Active,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Is_Executive,
        Is_Nymtf,
        EEO1_Code,
        MDR_Rate,
        Expiry_Date
    )
    SELECT dd.Schedule_Occupation_Id,
           dd.Schedule_Id,
           dd.Occ_Code,
           dd.Description,
           dd.Am_Occ_Code,
           dd.Guarantee_Hours,
           dd.Distant_Guarantee_Hours,
           dd.Guarantee_Days,
           dd.Distant_Guarantee_Days,
           dd.Is_Calc_Prod_Fee,
           dd.Wcomp_Type_Code,
           dd.Wcomp_Fee_Override,
           dd.Union_Occ_Code,
           dd.Is_Talent,
           dd.Is_Allowed_For_Corp,
           dd.Is_Active,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Executive,
           dd.Is_Nymtf,
           dd.EEO1_Code,
           dd.MDR_Rate,
           dd.Expiry_Date
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Schedule_Occupation_Id = dd.Schedule_Occupation_Id
    WHERE (
              ISNULL(id.Schedule_Id, 0) != ISNULL(dd.Schedule_Id, 0)
              OR ISNULL(id.Occ_Code, '') != ISNULL(dd.Occ_Code, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Am_Occ_Code, '') != ISNULL(dd.Am_Occ_Code, '')
              OR ISNULL(id.Guarantee_Hours, 0) != ISNULL(dd.Guarantee_Hours, 0)
              OR ISNULL(id.Distant_Guarantee_Hours, 0) != ISNULL(dd.Distant_Guarantee_Hours, 0)
              OR ISNULL(id.Guarantee_Days, 0) != ISNULL(dd.Guarantee_Days, 0)
              OR ISNULL(id.Distant_Guarantee_Days, 0) != ISNULL(dd.Distant_Guarantee_Days, 0)
              OR ISNULL(id.Is_Calc_Prod_Fee, 0) != ISNULL(dd.Is_Calc_Prod_Fee, 0)
              OR ISNULL(id.Wcomp_Type_Code, '') != ISNULL(dd.Wcomp_Type_Code, '')
              OR ISNULL(id.Wcomp_Fee_Override, '') != ISNULL(dd.Wcomp_Fee_Override, '')
              OR ISNULL(id.Union_Occ_Code, '') != ISNULL(dd.Union_Occ_Code, '')
              OR ISNULL(id.Is_Talent, 0) != ISNULL(dd.Is_Talent, 0)
              OR ISNULL(id.Is_Allowed_For_Corp, 0) != ISNULL(dd.Is_Allowed_For_Corp, 0)
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Executive, 0) != ISNULL(dd.Is_Executive, 0)
              OR ISNULL(id.Is_Nymtf, 0) != ISNULL(dd.Is_Nymtf, 0)
              OR ISNULL(id.EEO1_Code, '') != ISNULL(dd.EEO1_Code, '')
              OR ISNULL(id.MDR_Rate, 0) != ISNULL(dd.MDR_Rate, 0)
              OR ISNULL(id.Expiry_Date, '') != ISNULL(dd.Expiry_Date, '')
          );
END;

GO
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Schedule_Occupation] )
--)
--GO
CREATE NONCLUSTERED INDEX ix_Hg_Schedule_Occupation_Schedule_Id_Occ_Code_Is_Active_Is_Deleted ON CapsPay.Hg_Schedule_Occupation ( Schedule_Id ASC  , Occ_Code ASC  , Is_Active ASC  , Is_Deleted ASC )   INCLUDE ( Description)  ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Schedule_Occupation_Is_Deleted] ON [CapsPay].[Hg_Schedule_Occupation] ([Is_Deleted]) INCLUDE ([Description], [Occ_Code], [Schedule_Id], [Schedule_Occupation_Id], [Wcomp_Type_Code]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Schedule_Occupation_Occ_Code] ON [CapsPay].[Hg_Schedule_Occupation] ([Occ_Code]) INCLUDE ([Schedule_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Schedule_Occupation_Schedule_Id_Is_Active_Is_Deleted] ON [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Id], [Is_Active], [Is_Deleted]) INCLUDE ([Description], [Occ_Code]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Schedule_Occupation_Schedule_Id_Is_Deleted] ON [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Id], [Is_Deleted]) INCLUDE ([Schedule_Occupation_Id], [Occ_Code], [Description], [Guarantee_Hours], [Distant_Guarantee_Hours], [Guarantee_Days], [Distant_Guarantee_Days], [Is_Active], [Update_Count], [Updated_By]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Schedule_Occupation_Wcomp_Type_Code_Is_Deleted] ON [CapsPay].[Hg_Schedule_Occupation] ([Wcomp_Type_Code], [Is_Deleted]) INCLUDE ([Schedule_Occupation_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Schedule_Occupation_Is_Active_Is_Deleted] ON [CapsPay].[Hg_Schedule_Occupation] ([Is_Deleted], [Is_Active]) INCLUDE ([Schedule_Id], [Occ_Code], [Description]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Schedule_Occupation] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Schedule_Occupation_Schedule_Id_Hg_Schedule] FOREIGN KEY ([Schedule_Id]) REFERENCES [CapsPay].[Hg_Schedule] ([Schedule_Id])
GO
EXEC sp_addextendedproperty N'MS_Description', 'accountmate occ code', 'SCHEMA', N'CapsPay', 'TABLE', N'Hg_Schedule_Occupation', 'COLUMN', N'Am_Occ_Code'
GO
