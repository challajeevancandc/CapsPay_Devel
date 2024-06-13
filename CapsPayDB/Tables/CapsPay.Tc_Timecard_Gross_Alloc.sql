CREATE TABLE [CapsPay].[Tc_Timecard_Gross_Alloc]
(
[Timecard_Gross_Alloc_Id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Timecard_Gross_Id] [bigint] NULL,
[Tk1_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk2_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Split_Type] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Calc_By] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Split_Units] [decimal] (20, 6) NOT NULL,
[Split_Hours] [decimal] (9, 6) NOT NULL,
[Split_Gross] [decimal] (20, 6) NOT NULL,
[Is_Deleted] [smallint] NULL,
[Created_On] [datetime] NOT NULL,
[Created_By] [int] NOT NULL,
[Updated_On] [datetime] NOT NULL,
[Updated_By] [int] NOT NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Alloc] ADD CONSTRAINT [PK_Tc_Timecard_Gross_Alloc] PRIMARY KEY CLUSTERED  ([Timecard_Gross_Alloc_Id]) ON [PRIMARY]
GO
--ALTER TABLE [CapsPay].[Tc_Timecard_Gross_Alloc] WITH NOCHECK ADD CONSTRAINT [FK_Tc_Timecard_Gross_Alloc_Timecard_Gross_Id_Tc_Timecard_Gross] FOREIGN KEY ([Timecard_Gross_Id]) REFERENCES [CapsPay].[Tc_Timecard_Gross] ([Timecard_Gross_Id])
--GO
CREATE NONCLUSTERED INDEX IX_Tc_Timecard_Gross_Alloc_Timecard_Gross_Id_Is_Deleted ON [CapsPay].[Tc_Timecard_Gross_Alloc] ([Timecard_Gross_Id], [Is_Deleted]) INCLUDE([Tk1_Val], [Tk2_Val],[Tk3_Val],[Tk4_Val],[Tk5_Val],[Tk6_Val],[Tk7_Val],[Tk8_Val],[Tk9_Val],[Tk10_Val],[Split_Type],[Calc_By],[Split_Units],[Split_Hours],[Split_Gross]) ON [PRIMARY] 
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Tc_Timecard_Gross_Alloc]
ON [CapsPay].[Tc_Timecard_Gross_Alloc]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Tc_Timecard_Gross_Alloc (Timecard_Gross_Alloc_Id,
                                                                       Timecard_Gross_Id,
                                                                       Tk1_Val,
                                                                       Tk2_Val,
                                                                       Tk3_Val,
                                                                       Tk4_Val,
                                                                       Tk5_Val,
                                                                       Tk6_Val,
                                                                       Tk7_Val,
                                                                       Tk8_Val,
                                                                       Tk9_Val,
                                                                       Tk10_Val,
                                                                       Split_Type,
                                                                       Calc_By,
                                                                       Split_Units,
                                                                       Split_Hours,
                                                                       Split_Gross,
                                                                       Is_Deleted,
                                                                       Created_On,
                                                                       Created_By,
                                                                       Updated_On,
                                                                       Updated_By)
    SELECT      dd.Timecard_Gross_Alloc_Id,
                dd.Timecard_Gross_Id,
                dd.Tk1_Val,
                dd.Tk2_Val,
                dd.Tk3_Val,
                dd.Tk4_Val,
                dd.Tk5_Val,
                dd.Tk6_Val,
                dd.Tk7_Val,
                dd.Tk8_Val,
                dd.Tk9_Val,
                dd.Tk10_Val,
                dd.Split_Type,
                dd.Calc_By,
                dd.Split_Units,
                dd.Split_Hours,
                dd.Split_Gross,
                dd.Is_Deleted,
                dd.Created_On,
                dd.Created_By,
                dd.Updated_On,
                dd.Updated_By
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Timecard_Gross_Alloc_Id = dd.Timecard_Gross_Alloc_Id
     WHERE      (   ISNULL(id.Timecard_Gross_Id, 0) != ISNULL(dd.Timecard_Gross_Id, 0)
               OR   ISNULL(id.Tk1_Val, '') != ISNULL(dd.Tk1_Val, '')
               OR   ISNULL(id.Tk2_Val, '') != ISNULL(dd.Tk2_Val, '')
               OR   ISNULL(id.Tk3_Val, '') != ISNULL(dd.Tk3_Val, '')
               OR   ISNULL(id.Tk4_Val, '') != ISNULL(dd.Tk4_Val, '')
               OR   ISNULL(id.Tk5_Val, '') != ISNULL(dd.Tk5_Val, '')
               OR   ISNULL(id.Tk6_Val, '') != ISNULL(dd.Tk6_Val, '')
               OR   ISNULL(id.Tk7_Val, '') != ISNULL(dd.Tk7_Val, '')
               OR   ISNULL(id.Tk8_Val, '') != ISNULL(dd.Tk8_Val, '')
               OR   ISNULL(id.Tk9_Val, '') != ISNULL(dd.Tk9_Val, '')
               OR   ISNULL(id.Tk10_Val, '') != ISNULL(dd.Tk10_Val, '')
               OR   ISNULL(id.Split_Type, '') != ISNULL(dd.Split_Type, '')
               OR   ISNULL(id.Calc_By, '') != ISNULL(dd.Calc_By, '')
               OR   ISNULL(id.Split_Units, 0) != ISNULL(dd.Split_Units, 0)
               OR   ISNULL(id.Split_Hours, 0) != ISNULL(dd.Split_Hours, 0)
               OR   ISNULL(id.Split_Gross, 0) != ISNULL(dd.Split_Gross, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0));
END;

GO