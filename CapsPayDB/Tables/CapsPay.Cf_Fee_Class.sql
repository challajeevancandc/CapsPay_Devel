CREATE TABLE [CapsPay].[Cf_Fee_Class]
(
[Fee_Class_Id] [tinyint] NOT NULL IDENTITY(11, 1) NOT FOR REPLICATION,
[Fee_Class] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Wc] [bit] NULL CONSTRAINT [DF_Cf_Fee_Class_Is_Wc] DEFAULT ((0)),
[Is_Pension] [bit] NULL CONSTRAINT [DF_Cf_Fee_Class_Is_Pension] DEFAULT ((0)),
[Is_Taxable] [bit] NULL CONSTRAINT [DF_Cf_Fee_Class_Is_Taxable] DEFAULT ((0)),
[Is_Commission] [bit] NULL CONSTRAINT [DF_Cf_Fee_Class_Is_Commission] DEFAULT ((0)),
[Is_Handle] [bit] NULL CONSTRAINT [DF_Cf_Fee_Class_Is_Handle] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cf_Fee_Class_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cf_Fee_Class_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cf_Fee_Class] PRIMARY KEY CLUSTERED 
(
	[Fee_Class_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cf_Fee_Class] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cf_Fee_Class]
ON [CapsPay].[Cf_Fee_Class]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cf_Fee_Class
    (
        Fee_Class_Id,
        Fee_Class,
        Description,
        Is_Wc,
        Is_Pension,
        Is_Taxable,
        Is_Commission,
        Is_Handle,
        Created_On,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Fee_Class_Id,
           dd.Fee_Class,
           dd.Description,
           dd.Is_Wc,
           dd.Is_Pension,
           dd.Is_Taxable,
           dd.Is_Commission,
           dd.Is_Handle,
           dd.Created_On,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Fee_Class_Id = dd.Fee_Class_Id
    WHERE (
              ISNULL(id.Fee_Class, '') != ISNULL(dd.Fee_Class, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Is_Wc, 0) != ISNULL(dd.Is_Wc, 0)
              OR ISNULL(id.Is_Pension, 0) != ISNULL(dd.Is_Pension, 0)
              OR ISNULL(id.Is_Taxable, 0) != ISNULL(dd.Is_Taxable, 0)
              OR ISNULL(id.Is_Commission, 0) != ISNULL(dd.Is_Commission, 0)
              OR ISNULL(id.Is_Handle, 0) != ISNULL(dd.Is_Handle, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              
          );
END;
GO