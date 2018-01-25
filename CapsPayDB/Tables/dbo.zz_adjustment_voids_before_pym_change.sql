CREATE TABLE [dbo].[zz_adjustment_voids_before_pym_change]
(
[idpay_sheet] [bigint] NOT NULL CONSTRAINT [DF__zz_adjust__idpay__160526E6] DEFAULT ((0)),
[idbatch] [bigint] NOT NULL,
[idPay_Card] [bigint] NOT NULL CONSTRAINT [DF__zz_adjust__idPay__16F94B1F] DEFAULT ((0)),
[idTimecard_header] [bigint] NOT NULL CONSTRAINT [DF__zz_adjust__idTim__17ED6F58] DEFAULT ((0)),
[idps_eor_tax] [bigint] NOT NULL CONSTRAINT [DF__zz_adjust__idps___18E19391] DEFAULT ((0)),
[pay_year_month] [int] NULL,
[orig_pay_year_month] [int] NULL,
[adjustment_type] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[taxable] [decimal] (18, 2) NOT NULL CONSTRAINT [DF__zz_adjust__taxab__19D5B7CA] DEFAULT ((0.00)),
[amount] [decimal] (18, 2) NOT NULL
) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [idpay_sheet] ON [dbo].[zz_adjustment_voids_before_pym_change] ([idpay_sheet]) WITH (FILLFACTOR=80) ON [PRIMARY]
GO
