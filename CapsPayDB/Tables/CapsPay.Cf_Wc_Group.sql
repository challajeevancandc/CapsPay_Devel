CREATE TABLE [CapsPay].[Cf_Wc_Group]
(
[Wc_Group_Id] [int] NOT NULL IDENTITY(659, 1) NOT FOR REPLICATION,
[Wc_Group] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Ot_Premium] [bit] NULL CONSTRAINT [DF_Cf_Wc_Group_Is_Ot_Premium] DEFAULT ((0)),
[Is_Exclude_Corp] [bit] NULL CONSTRAINT [DF_Cf_Wc_Group_Is_Exclude_Corp] DEFAULT ((0)),
[Exp_Ratio] [decimal] (16, 4) NULL CONSTRAINT [DF_Cf_Wc_Group_Exp_Ratio] DEFAULT ((0.0000)),
[Exp_Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Lia_Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rev_Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Active] [bit] NULL CONSTRAINT [DF_Cf_Wc_Group_Is_Active] DEFAULT ((1)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cf_Wc_Group_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cf_Wc_Group_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cf_Wc_Group] PRIMARY KEY CLUSTERED 
(
	[Wc_Group_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cf_Wc_Group] )
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cf_Wc_Group]
ON [CapsPay].[Cf_Wc_Group]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cf_Wc_Group
    (
        Wc_Group_Id,
        Wc_Group,
        Description,
        Is_Ot_Premium,
        Is_Exclude_Corp,
        Exp_Ratio,
        Exp_Gl_Acct,
        Lia_Gl_Acct,
        Rev_Gl_Acct,
        Is_Active,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Wc_Group_Id,
           dd.Wc_Group,
           dd.Description,
           dd.Is_Ot_Premium,
           dd.Is_Exclude_Corp,
           dd.Exp_Ratio,
           dd.Exp_Gl_Acct,
           dd.Lia_Gl_Acct,
           dd.Rev_Gl_Acct,
           dd.Is_Active,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Wc_Group_Id = dd.Wc_Group_Id
    WHERE (
              ISNULL(id.Wc_Group, '') != ISNULL(dd.Wc_Group, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Is_Ot_Premium, 0) != ISNULL(dd.Is_Ot_Premium, 0)
              OR ISNULL(id.Is_Exclude_Corp, 0) != ISNULL(dd.Is_Exclude_Corp, 0)
              OR ISNULL(id.Exp_Ratio, 0) != ISNULL(dd.Exp_Ratio, 0)
              OR ISNULL(id.Exp_Gl_Acct, '') != ISNULL(dd.Exp_Gl_Acct, '')
              OR ISNULL(id.Lia_Gl_Acct, '') != ISNULL(dd.Lia_Gl_Acct, '')
              OR ISNULL(id.Rev_Gl_Acct, '') != ISNULL(dd.Rev_Gl_Acct, '')
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              
          );
END;
GO