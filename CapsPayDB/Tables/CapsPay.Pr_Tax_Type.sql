CREATE TABLE [CapsPay].[Pr_Tax_Type]
(
[Tax_Type_Id] [int] NOT NULL IDENTITY(13189, 1) NOT FOR REPLICATION,
[Tax_Type] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Symmetry_Id] [bigint] NULL,
[Overhead_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Overhead_Type_Cc] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Overhead_Type_Uf] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Employer] [bit] NULL CONSTRAINT [DF_Pr_Tax_Type_Is_Employer] DEFAULT ((0)),
[Is_Fed] [bit] NULL CONSTRAINT [DF_Pr_Tax_Type_Is_Fed] DEFAULT ((0)),
[Is_State] [bit] NULL CONSTRAINT [DF_Pr_Tax_Type_Is_State] DEFAULT ((0)),
[Is_Local] [bit] NULL CONSTRAINT [DF_Pr_Tax_Type_Is_Local] DEFAULT ((0)),
[Is_Symmetry] [bit] NULL CONSTRAINT [DF_Pr_Tax_Type_Is_Symmetry] DEFAULT ((1)),
[Is_Rate_Available] [bit] NULL CONSTRAINT [DF_Pr_Tax_Type_Is_Rate_Available] DEFAULT ((0)),
[Is_Exclude_Billing] [bit] NULL CONSTRAINT [DF_Pr_Tax_Type_Is_Exclude_Billing] DEFAULT ((0)),
[Is_Exclude_Eor] [bit] NULL CONSTRAINT [DF_Pr_Tax_Type_Is_Exclude_Eor] DEFAULT ((0)),
[Sort_Order] [smallint] NULL CONSTRAINT [DF_Pr_Tax_Type_Sort_Order] DEFAULT ((0)),
[Rev_Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Exp_Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Lia_Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Mastertax_Code] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Wage_Base_Type] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Tax_Type_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Tax_Type_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Country] [varchar] (2)
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pr_Tax_Type] PRIMARY KEY CLUSTERED
(
	[Tax_Type_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Tax_Type])
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_Tax_Type]
ON [CapsPay].[Pr_Tax_Type]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Tax_Type
    (
        Tax_Type_Id,
        Tax_Type,
        DESCRIPTION,
        Symmetry_Id,
        Overhead_Type,
        Overhead_Type_Cc,
        Overhead_Type_Uf,
        STATE,
        Is_Employer,
        Is_Fed,
        Is_State,
        Is_Local,
        Is_Symmetry,
        Is_Rate_Available,
        Is_Exclude_Billing,
        Is_Exclude_Eor,
        Sort_Order,
        Rev_Gl_Acct,
        Exp_Gl_Acct,
        Lia_Gl_Acct,
        Mastertax_Code,
        Wage_Base_Type,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By,
		Country
    )
    SELECT dd.Tax_Type_Id,
           dd.Tax_Type,
           dd.Description,
           dd.Symmetry_Id,
           dd.Overhead_Type,
           dd.Overhead_Type_Cc,
           dd.Overhead_Type_Uf,
           dd.State,
           dd.Is_Employer,
           dd.Is_Fed,
           dd.Is_State,
           dd.Is_Local,
           dd.Is_Symmetry,
           dd.Is_Rate_Available,
           dd.Is_Exclude_Billing,
           dd.Is_Exclude_Eor,
           dd.Sort_Order,
           dd.Rev_Gl_Acct,
           dd.Exp_Gl_Acct,
           dd.Lia_Gl_Acct,
           dd.Mastertax_Code,
           dd.Wage_Base_Type,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By,
		   dd.Country
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Tax_Type_Id = dd.Tax_Type_Id
    WHERE (
              ISNULL(id.Tax_Type, '') != ISNULL(dd.Tax_Type, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Symmetry_Id, 0) != ISNULL(dd.Symmetry_Id, 0)
              OR ISNULL(id.Overhead_Type, '') != ISNULL(dd.Overhead_Type, '')
              OR ISNULL(id.Overhead_Type_Cc, '') != ISNULL(dd.Overhead_Type_Cc, '')
              OR ISNULL(id.Overhead_Type_Uf, '') != ISNULL(dd.Overhead_Type_Uf, '')
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Is_Employer, 0) != ISNULL(dd.Is_Employer, 0)
              OR ISNULL(id.Is_Fed, 0) != ISNULL(dd.Is_Fed, 0)
              OR ISNULL(id.Is_State, 0) != ISNULL(dd.Is_State, 0)
              OR ISNULL(id.Is_Local, 0) != ISNULL(dd.Is_Local, 0)
              OR ISNULL(id.Is_Symmetry, 0) != ISNULL(dd.Is_Symmetry, 0)
              OR ISNULL(id.Is_Rate_Available, 0) != ISNULL(dd.Is_Rate_Available, 0)
              OR ISNULL(id.Is_Exclude_Billing, 0) != ISNULL(dd.Is_Exclude_Billing, 0)
              OR ISNULL(id.Is_Exclude_Eor, 0) != ISNULL(dd.Is_Exclude_Eor, 0)
              OR ISNULL(id.Sort_Order, 0) != ISNULL(dd.Sort_Order, 0)
              OR ISNULL(id.Rev_Gl_Acct, '') != ISNULL(dd.Rev_Gl_Acct, '')
              OR ISNULL(id.Exp_Gl_Acct, '') != ISNULL(dd.Exp_Gl_Acct, '')
              OR ISNULL(id.Lia_Gl_Acct, '') != ISNULL(dd.Lia_Gl_Acct, '')
              OR ISNULL(id.Mastertax_Code, '') != ISNULL(dd.Mastertax_Code, '')
              OR ISNULL(id.Wage_Base_Type, '') != ISNULL(dd.Wage_Base_Type, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Country, '') != ISNULL(dd.Country, '')


          );
END;
GO
CREATE NONCLUSTERED INDEX IX_Pr_Tax_Type_Is_Deleted ON CapsPay.Pr_Tax_Type ( Is_Deleted ) INCLUDE ( Description , Is_Employer , Is_Local , Sort_Order , State , Tax_Type , Tax_Type_Id) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Tax_Type_Is_Employer] ON [CapsPay].[Pr_Tax_Type] (  Is_Employer ASC  )   INCLUDE ( Description , Sort_Order )  WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Tax_Type_Is_Employer_Is_Exclude_Billing_Is_Deleted] ON [CapsPay].[Pr_Tax_Type] ([Is_Employer], [Is_Exclude_Billing], [Is_Deleted]) INCLUDE ([Description], [Tax_Type]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Tax_Type_Is_Employer_Is_Fed_Is_Deleted_Overhead_Type] ON [CapsPay].[Pr_Tax_Type] ([Is_Employer], [Is_Fed], [Is_Deleted], [Overhead_Type]) INCLUDE ([Tax_Type], [Tax_Type_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Tax_Type_Is_Employer_Is_Local_Is_Deleted] ON [CapsPay].[Pr_Tax_Type] ([Is_Employer], [Is_Local], [Is_Deleted]) INCLUDE ([Description], [State], [Tax_Type], [Tax_Type_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Tax_Type_Is_Exclude_Eor_Is_Deleted] ON [CapsPay].[Pr_Tax_Type] ([Is_Exclude_Eor], [Is_Deleted]) INCLUDE ([Description], [Tax_Type]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Tax_Type_State] ON [CapsPay].[Pr_Tax_Type] ([State]) INCLUDE ([Created_On], [Description], [Exp_Gl_Acct], [Is_Deleted], [Is_Employer], [Is_Exclude_Billing], [Is_Exclude_Eor], [Is_Fed], [Is_Local], [Is_Rate_Available], [Is_State], [Is_Symmetry], [Lia_Gl_Acct], [Mastertax_Code], [Overhead_Type], [Overhead_Type_Cc], [Overhead_Type_Uf], [Rev_Gl_Acct], [Sort_Order], [Symmetry_Id], [Tax_Type], [Tax_Type_Id], [Update_Count], [Updated_By], [Updated_On], [Wage_Base_Type]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Tax_Type_Tax_Type_Is_Deleted] ON [CapsPay].[Pr_Tax_Type] ([Tax_Type], [Is_Deleted], [Is_Fed]) ON [PRIMARY]
GO