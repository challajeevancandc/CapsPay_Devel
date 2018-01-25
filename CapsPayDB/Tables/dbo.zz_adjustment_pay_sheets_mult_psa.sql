CREATE TABLE [dbo].[zz_adjustment_pay_sheets_mult_psa]
(
[ideor] [bigint] NOT NULL,
[idpay_sheet] [bigint] NOT NULL CONSTRAINT [DF__zz_adjust__idpay__768C7B8D] DEFAULT ((0)),
[pay_frequency] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[idBatch] [bigint] NOT NULL,
[idBatch_from] [bigint] NOT NULL,
[idpay_sheet_from] [bigint] NULL,
[pay_year_month] [int] NULL,
[orig_pay_year_month] [int] NULL,
[idPay_Card] [bigint] NOT NULL CONSTRAINT [DF__zz_adjust__idPay__77809FC6] DEFAULT ((0)),
[idPay_Card_adjusted_from] [bigint] NOT NULL CONSTRAINT [DF__zz_adjust__idPay__7874C3FF] DEFAULT ((0))
) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [idpay_sheet] ON [dbo].[zz_adjustment_pay_sheets_mult_psa] ([idpay_sheet]) ON [PRIMARY]
GO
