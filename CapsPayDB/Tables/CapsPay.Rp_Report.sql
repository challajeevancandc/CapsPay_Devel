CREATE TABLE [CapsPay].[Rp_Report]
(
[Report_Id] [int] NOT NULL IDENTITY(1011, 1) NOT FOR REPLICATION,
[Report_Code] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Report_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Usercol] [bit] NULL CONSTRAINT [DF_Rp_Report_Is_Usercol] DEFAULT ((0)),
[Is_Kodak_Report] [bit] NULL CONSTRAINT [DF_Rp_Report_Is_Kodak_Report] DEFAULT ((0)),
[Export_Dir] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Child_Report_Code] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Exportpdf] [bit] NULL CONSTRAINT [DF_Rp_Report_Is_Exportpdf] DEFAULT ((0)),
[Is_Check] [bit] NULL CONSTRAINT [DF_Rp_Report_Is_Check] DEFAULT ((0)),
[Is_Run_By_Invoice] [bit] NULL CONSTRAINT [DF_Rp_Report_Is_Run_By_Invoice] DEFAULT ((0)),
[Is_Run_By_Cpjn] [bit] NULL CONSTRAINT [DF_Rp_Report_Is_Run_By_Cpjn] DEFAULT ((0)),
[Is_Generic_Disk_Export] [bit] NULL CONSTRAINT [DF_Rp_Report_Is_Generic_Disk_Export] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Rp_Report_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Rp_Report_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Crystal] [bit] NULL CONSTRAINT [DF_Rp_Report_Is_Crystal] DEFAULT ((1)),
[File_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Output_File_Name_Style] [smallint] NULL CONSTRAINT [DF_Rp_Report_Output_File_Name_Style] DEFAULT ((0)),
[Is_Database_Connection] [bit] NULL CONSTRAINT [DF_Rp_Report_Is_Database_Connection] DEFAULT ((0)),
[Report_Formats] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sproc] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Rp_Report] PRIMARY KEY CLUSTERED 
 (
	[Report_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Rp_Report]
ON [CapsPay].[Rp_Report]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Rp_Report
    (
        Report_Id,
        Report_Code,
        Report_Name,
        Is_Usercol,
        Is_Kodak_Report,
        Export_Dir,
        Child_Report_Code,
        Is_Exportpdf,
        Is_Check,
        Is_Run_By_Invoice,
        Is_Run_By_Cpjn,
        Is_Generic_Disk_Export,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Is_Crystal,
        File_Name,
        Output_File_Name_Style,
        Is_Database_Connection,
        Report_Formats,
        Sproc
    )
    SELECT dd.Report_Id,
           dd.Report_Code,
           dd.Report_Name,
           dd.Is_Usercol,
           dd.Is_Kodak_Report,
           dd.Export_Dir,
           dd.Child_Report_Code,
           dd.Is_Exportpdf,
           dd.Is_Check,
           dd.Is_Run_By_Invoice,
           dd.Is_Run_By_Cpjn,
           dd.Is_Generic_Disk_Export,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Crystal,
           dd.File_Name,
           dd.Output_File_Name_Style,
           dd.Is_Database_Connection,
           dd.Report_Formats,
           dd.Sproc
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Report_Id = dd.Report_Id
    WHERE (
              ISNULL(id.Report_Code, '') != ISNULL(dd.Report_Code, '')
              OR ISNULL(id.Report_Name, '') != ISNULL(dd.Report_Name, '')
              OR ISNULL(id.Is_Usercol, 0) != ISNULL(dd.Is_Usercol, 0)
              OR ISNULL(id.Is_Kodak_Report, 0) != ISNULL(dd.Is_Kodak_Report, 0)
              OR ISNULL(id.Export_Dir, '') != ISNULL(dd.Export_Dir, '')
              OR ISNULL(id.Child_Report_Code, '') != ISNULL(dd.Child_Report_Code, '')
              OR ISNULL(id.Is_Exportpdf, 0) != ISNULL(dd.Is_Exportpdf, 0)
              OR ISNULL(id.Is_Check, 0) != ISNULL(dd.Is_Check, 0)
              OR ISNULL(id.Is_Run_By_Invoice, 0) != ISNULL(dd.Is_Run_By_Invoice, 0)
              OR ISNULL(id.Is_Run_By_Cpjn, 0) != ISNULL(dd.Is_Run_By_Cpjn, 0)
              OR ISNULL(id.Is_Generic_Disk_Export, 0) != ISNULL(dd.Is_Generic_Disk_Export, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Crystal, 0) != ISNULL(dd.Is_Crystal, 0)
              OR ISNULL(id.File_Name, '') != ISNULL(dd.File_Name, '')
              OR ISNULL(id.Output_File_Name_Style, 0) != ISNULL(dd.Output_File_Name_Style, 0)
              OR ISNULL(id.Is_Database_Connection, 0) != ISNULL(dd.Is_Database_Connection, 0)
              OR ISNULL(id.Report_Formats, '') != ISNULL(dd.Report_Formats, '')
              OR ISNULL(id.Sproc, '') != ISNULL(dd.Sproc, '')
          );
END;
GO
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Rp_Report] )
--)
--GO

--ALTER TABLE [CapsPay].[Rp_Report] ADD CONSTRAINT [PK_Rp_Report] PRIMARY KEY CLUSTERED  ([Report_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Report_Code] ON [CapsPay].[Rp_Report]([Report_Code]) INCLUDE([Report_Id],[Is_Deleted],[Report_Name],[Is_Kodak_Report],[Is_Usercol],[Is_Exportpdf],[Export_Dir],[Is_Crystal],[File_Name],[Is_Database_Connection],[Report_Formats],[Sproc],[Is_Generic_Disk_Export],[Updated_On],[Updated_By]) ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Report_Code_Is_Deleted] ON [CapsPay].[Rp_Report](Report_Code,Is_Deleted) INCLUDE([Report_Id],[Report_Name],[Is_Kodak_Report],[Is_Usercol],[Is_Exportpdf],[Export_Dir],[Is_Crystal],[File_Name],[Is_Database_Connection],[Report_Formats],[Sproc],[Is_Generic_Disk_Export],[Updated_On],[Updated_By], [Update_Count]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Rp_Report_Report_Id_Report_Code_Is_Deleted] ON [CapsPay].[Rp_Report](Report_Id,Report_Code,Is_Deleted) INCLUDE([Report_Name],[Is_Kodak_Report],[Is_Usercol],[Is_Exportpdf],[Export_Dir],[Is_Crystal],[File_Name],[Is_Database_Connection],[Report_Formats],[Sproc],[Is_Generic_Disk_Export],[Updated_On],[Updated_By]) ON [PRIMARY]
GO