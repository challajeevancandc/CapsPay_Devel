CREATE TABLE [dbo].[zz_adjustment_tax_rows_before_pym_change]
(
[idps_eor_tax] [bigint] NOT NULL CONSTRAINT [DF__zz_adjust__idps___04DA9AE4] DEFAULT ((0)),
[idpay_sheet] [bigint] NOT NULL,
[idtimecard_header] [bigint] NULL,
[idTax_type] [bigint] NULL,
[idPay_Card_Void] [bigint] NULL,
[state_W4_effective_date] [datetime] NULL,
[is_employee_tax] [smallint] NOT NULL,
[is_supplemental_pay] [smallint] NOT NULL CONSTRAINT [DF__zz_adjust__is_su__05CEBF1D] DEFAULT ((0)),
[is_pending] [smallint] NOT NULL CONSTRAINT [DF__zz_adjust__is_pe__06C2E356] DEFAULT ((0)),
[ideor_employee_deduction] [bigint] NOT NULL CONSTRAINT [DF__zz_adjust__ideor__07B7078F] DEFAULT ((0)),
[country] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zz_adjust__count__08AB2BC8] DEFAULT ('US'),
[state] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[amount] [decimal] (18, 2) NOT NULL,
[calc_by] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[calculated_on] [decimal] (18, 2) NOT NULL,
[taxable] [decimal] (18, 2) NOT NULL CONSTRAINT [DF__zz_adjust__taxab__099F5001] DEFAULT ((0.00)),
[tax_rate] [decimal] (9, 6) NULL,
[geocode] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[pay_year_month] [int] NULL,
[orig_pay_year_month] [int] NULL,
[tax_type] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Deleted] [smallint] NOT NULL CONSTRAINT [DF__zz_adjust__Delet__0A93743A] DEFAULT ((0)),
[update_count] [int] NOT NULL CONSTRAINT [DF__zz_adjust__updat__0B879873] DEFAULT ((0)),
[create_datetime] [datetime] NULL,
[update_datetime] [datetime] NULL,
[update_user] [bigint] NULL,
[ideor] [bigint] NOT NULL,
[et_pay_year_month] [int] NULL,
[set_to_pay_year_month] [int] NULL,
[zz_tax_type] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [idpay_sheet] ON [dbo].[zz_adjustment_tax_rows_before_pym_change] ([idpay_sheet]) WITH (FILLFACTOR=80) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_zz_adjustment_tax_rows_before_pym_change] ON [dbo].[zz_adjustment_tax_rows_before_pym_change] ([idps_eor_tax]) WITH (FILLFACTOR=80) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [idTax_type] ON [dbo].[zz_adjustment_tax_rows_before_pym_change] ([idTax_type]) WITH (FILLFACTOR=80) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [pay_year_month] ON [dbo].[zz_adjustment_tax_rows_before_pym_change] ([pay_year_month]) WITH (FILLFACTOR=80) ON [PRIMARY]
GO
