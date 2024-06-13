CREATE TABLE [CapsPay].[Rp_Param]
(
[Param_Id] [smallint] NOT NULL IDENTITY(97, 1) NOT FOR REPLICATION,
[Param_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Param_Prompt] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Param_Type] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Param_Java_Type] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Filter] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Source_Sql] [varchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Source_Table] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Source_Display_Value] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Source_Report_Value] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Default_Sql] [varchar] (4000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Param_Dependent] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Fixed_Dependent] [bit] NULL,
[Is_Ignore_If_Empty] [bit] NULL CONSTRAINT [DF_Rp_Param_Is_Ignore_If_Empty] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Rp_Param_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Rp_Param_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Rp_Param] PRIMARY KEY CLUSTERED 
([Param_Id] ASC)

WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Rp_Param] )
--)
--GO
--) ON [PRIMARY]
--GO
--ALTER TABLE [CapsPay].[Rp_Param] ADD CONSTRAINT [PK_Rp_Param] PRIMARY KEY CLUSTERED  ([Param_Id]) ON [PRIMARY]
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Rp_Param]
ON [CapsPay].[Rp_Param]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON 
    INSERT INTO Caps_Pay_Payroll_History.HIST.Rp_Param
    (
        Param_Id,
        Param_Name,
        Param_Prompt,
        Param_Type,
        Param_Java_Type,
        Filter,
        Source_Sql,
        Source_Table,
        Source_Display_Value,
        Source_Report_Value,
        Default_Sql,
        Param_Dependent,
        Is_Fixed_Dependent,
        Is_Ignore_If_Empty,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Param_Id,
           dd.Param_Name,
           dd.Param_Prompt,
           dd.Param_Type,
           dd.Param_Java_Type,
           dd.Filter,
           dd.Source_Sql,
           dd.Source_Table,
           dd.Source_Display_Value,
           dd.Source_Report_Value,
           dd.Default_Sql,
           dd.Param_Dependent,
           dd.Is_Fixed_Dependent,
           dd.Is_Ignore_If_Empty,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Param_Id = dd.Param_Id
    WHERE (
              ISNULL(id.Param_Name, '') != ISNULL(dd.Param_Name, '')
              OR ISNULL(id.Param_Prompt, '') != ISNULL(dd.Param_Prompt, '')
              OR ISNULL(id.Param_Type, '') != ISNULL(dd.Param_Type, '')
              OR ISNULL(id.Param_Java_Type, '') != ISNULL(dd.Param_Java_Type, '')
              OR ISNULL(id.Filter, '') != ISNULL(dd.Filter, '')
              OR ISNULL(id.Source_Sql, '') != ISNULL(dd.Source_Sql, '')
              OR ISNULL(id.Source_Table, '') != ISNULL(dd.Source_Table, '')
              OR ISNULL(id.Source_Display_Value, '') != ISNULL(dd.Source_Display_Value, '')
              OR ISNULL(id.Source_Report_Value, '') != ISNULL(dd.Source_Report_Value, '')
              OR ISNULL(id.Default_Sql, '') != ISNULL(dd.Default_Sql, '')
              OR ISNULL(id.Param_Dependent, '') != ISNULL(dd.Param_Dependent, '')
              OR ISNULL(id.Is_Fixed_Dependent, 0) != ISNULL(dd.Is_Fixed_Dependent, 0)
              OR ISNULL(id.Is_Ignore_If_Empty, 0) != ISNULL(dd.Is_Ignore_If_Empty, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO