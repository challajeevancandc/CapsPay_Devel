CREATE TABLE [dbo].[zz_tax_dept_updates$]
(
[Tax] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Overhead] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[exclude_billing] [float] NULL,
[exclude_eor] [float] NULL,
[rev_gl_acct] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[exp_gl_acct] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[lia_gl_acct] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[MasterTax] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Action_needed] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
