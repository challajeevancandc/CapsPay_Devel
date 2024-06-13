CREATE TABLE [CapsPay].[Rp_Report_Param]
(
[Report_Param_Id] [int] NOT NULL IDENTITY(11032, 1) NOT FOR REPLICATION,
[Report_Id] [int] NULL,
[Param_Id] [smallint] NULL,
[Display_Order] [smallint] NULL CONSTRAINT [DF_Rp_Report_Param_Display_Order] DEFAULT ((0)),
[Param_Code] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Param_Prompt] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Source_Sql] [varchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Default_Sql] [varchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Required] [bit] NULL CONSTRAINT [DF_Rp_Report_Param_Is_Required] DEFAULT ((0)),
[Is_Ignore_If_Empty] [bit] NULL CONSTRAINT [DF_Rp_Report_Param_Is_Ignore_If_Empty] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Rp_Report_Param_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Rp_Report_Param_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Rp_Report_Param] PRIMARY KEY CLUSTERED 
([Report_Param_Id] ASC)

WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Rp_Report_Param] )
--)
--GO
--) ON [PRIMARY]
--GO
--ALTER TABLE [CapsPay].[Rp_Report_Param] ADD CONSTRAINT [PK_Rp_Report_Param] PRIMARY KEY CLUSTERED  ([Report_Param_Id]) ON [PRIMARY]
--GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Param_Is_Deleted] ON [CapsPay].[Rp_Report_Param] ([Is_Deleted]) INCLUDE ([Param_Id], [Report_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Param_Param_Id_Is_Deleted] ON [CapsPay].[Rp_Report_Param] ([Param_Id], [Is_Deleted]) INCLUDE ([Report_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Param_Report_Id_Is_Deleted] ON [CapsPay].[Rp_Report_Param] ([Report_Id], [Is_Deleted]) INCLUDE ([Default_Sql], [Display_Order], [Is_Ignore_If_Empty], [Param_Id], [Param_Prompt], [Source_Sql]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Rp_Report_Param] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Report_Param_Param_Id_Rp_Param] FOREIGN KEY ([Param_Id]) REFERENCES [CapsPay].[Rp_Param] ([Param_Id])
GO
ALTER TABLE [CapsPay].[Rp_Report_Param] WITH NOCHECK ADD CONSTRAINT [FK_Rp_Report_Param_Report_Id_Rp_Report] FOREIGN KEY ([Report_Id]) REFERENCES [CapsPay].[Rp_Report] ([Report_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Rp_Report_Param]
ON [CapsPay].[Rp_Report_Param]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Rp_Report_Param
    (
        Report_Param_Id,
        Report_Id,
        Param_Id,
        Display_Order,
        Param_Code,
        Param_Prompt,
        Source_Sql,
        Default_Sql,
        Is_Required,
        Is_Ignore_If_Empty,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Report_Param_Id,
           dd.Report_Id,
           dd.Param_Id,
           dd.Display_Order,
           dd.Param_Code,
           dd.Param_Prompt,
           dd.Source_Sql,
           dd.Default_Sql,
           dd.Is_Required,
           dd.Is_Ignore_If_Empty,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Report_Param_Id = dd.Report_Param_Id
    WHERE (
              ISNULL(id.Report_Id, 0) != ISNULL(dd.Report_Id, 0)
              OR ISNULL(id.Param_Id, 0) != ISNULL(dd.Param_Id, 0)
              OR ISNULL(id.Display_Order, 0) != ISNULL(dd.Display_Order, 0)
              OR ISNULL(id.Param_Code, '') != ISNULL(dd.Param_Code, '')
              OR ISNULL(id.Param_Prompt, '') != ISNULL(dd.Param_Prompt, '')
              OR ISNULL(id.Source_Sql, '') != ISNULL(dd.Source_Sql, '')
              OR ISNULL(id.Default_Sql, '') != ISNULL(dd.Default_Sql, '')
              OR ISNULL(id.Is_Required, 0) != ISNULL(dd.Is_Required, 0)
              OR ISNULL(id.Is_Ignore_If_Empty, 0) != ISNULL(dd.Is_Ignore_If_Empty, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO