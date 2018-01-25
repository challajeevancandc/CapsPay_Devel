CREATE TABLE [dbo].[zz_adjustment_tax_rows_before_pym_change_004]
(
[idps_eor_tax] [bigint] NOT NULL CONSTRAINT [DF__zz_adjust__idps___0D6FE0E5] DEFAULT ((0)),
[idpay_sheet] [bigint] NOT NULL,
[idtimecard_header] [bigint] NULL,
[idTax_type] [bigint] NULL,
[idPay_Card_Void] [bigint] NULL,
[state_W4_effective_date] [datetime] NULL,
[is_employee_tax] [smallint] NOT NULL,
[is_supplemental_pay] [smallint] NOT NULL CONSTRAINT [DF__zz_adjust__is_su__0E64051E] DEFAULT ((0)),
[is_pending] [smallint] NOT NULL CONSTRAINT [DF__zz_adjust__is_pe__0F582957] DEFAULT ((0)),
[ideor_employee_deduction] [bigint] NOT NULL CONSTRAINT [DF__zz_adjust__ideor__104C4D90] DEFAULT ((0)),
[country] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zz_adjust__count__114071C9] DEFAULT ('US'),
[state] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[amount] [decimal] (18, 2) NOT NULL,
[calc_by] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[calculated_on] [decimal] (18, 2) NOT NULL,
[taxable] [decimal] (18, 2) NOT NULL CONSTRAINT [DF__zz_adjust__taxab__12349602] DEFAULT ((0.00)),
[tax_rate] [decimal] (9, 6) NULL,
[geocode] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[pay_year_month] [int] NULL,
[orig_pay_year_month] [int] NULL,
[tax_type] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Deleted] [smallint] NOT NULL CONSTRAINT [DF__zz_adjust__Delet__1328BA3B] DEFAULT ((0)),
[update_count] [int] NOT NULL CONSTRAINT [DF__zz_adjust__updat__141CDE74] DEFAULT ((0)),
[create_datetime] [datetime] NULL,
[update_datetime] [datetime] NULL,
[update_user] [bigint] NULL,
[ideor] [bigint] NOT NULL,
[et_pay_year_month] [int] NULL,
[set_to_pay_year_month] [int] NULL,
[zz_tax_type] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [idpay_sheet] ON [dbo].[zz_adjustment_tax_rows_before_pym_change_004] ([idpay_sheet]) WITH (FILLFACTOR=80) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_zz_adjustment_tax_rows_before_pym_change_004] ON [dbo].[zz_adjustment_tax_rows_before_pym_change_004] ([idps_eor_tax]) WITH (FILLFACTOR=80) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [idTax_type] ON [dbo].[zz_adjustment_tax_rows_before_pym_change_004] ([idTax_type]) WITH (FILLFACTOR=80) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [pay_year_month] ON [dbo].[zz_adjustment_tax_rows_before_pym_change_004] ([pay_year_month]) ON [PRIMARY]
GO
