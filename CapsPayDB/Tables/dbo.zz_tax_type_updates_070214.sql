CREATE TABLE [dbo].[zz_tax_type_updates_070214]
(
[idTax_type] [float] NULL,
[tax_type] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[overhead_type] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[rev_gl_acct] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[exp_gl_acct] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[lia_gl_acct] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[state] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[is_employer] [float] NULL,
[is_fed] [float] NULL,
[is_state] [float] NULL,
[is_local] [float] NULL,
[is_symmetry] [float] NULL,
[is_rate_available] [float] NULL,
[exclude_billing] [float] NULL,
[exclude_eor] [float] NULL,
[sort_order] [float] NULL
) ON [PRIMARY]
GO
