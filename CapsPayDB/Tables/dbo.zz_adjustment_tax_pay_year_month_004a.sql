CREATE TABLE [dbo].[zz_adjustment_tax_pay_year_month_004a]
(
[ideor] [bigint] NOT NULL,
[idInvoice_group] [bigint] NOT NULL,
[idbatch] [bigint] NOT NULL CONSTRAINT [DF__zz_adjust__idbat__010A0A00] DEFAULT ((0)),
[ssn] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[payee] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[idpay_sheet] [bigint] NOT NULL CONSTRAINT [DF__zz_adjust__idpay__01FE2E39] DEFAULT ((0)),
[psf_idpay_sheet] [bigint] NOT NULL CONSTRAINT [DF__zz_adjust__psf_i__02F25272] DEFAULT ((0)),
[is_employee_tax] [smallint] NOT NULL,
[tax_type] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[idtax_type] [bigint] NULL,
[et_state] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[taxable] [decimal] (38, 2) NULL,
[calculated_on] [decimal] (38, 2) NULL,
[amount] [decimal] (38, 2) NULL,
[et_pay_year_month] [int] NULL,
[et_orig_pay_year_month] [int] NULL,
[psf_orig_pay_year_month] [int] NULL,
[ps_pay_year_month] [int] NULL,
[set_to_pay_year_month] [int] NULL,
[pay_frequency] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [et_pay_year_month] ON [dbo].[zz_adjustment_tax_pay_year_month_004a] ([et_pay_year_month]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [idpay_sheet] ON [dbo].[zz_adjustment_tax_pay_year_month_004a] ([idpay_sheet]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [idtax_type] ON [dbo].[zz_adjustment_tax_pay_year_month_004a] ([idtax_type]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [set_to_pay_year_month] ON [dbo].[zz_adjustment_tax_pay_year_month_004a] ([set_to_pay_year_month]) ON [PRIMARY]
GO
