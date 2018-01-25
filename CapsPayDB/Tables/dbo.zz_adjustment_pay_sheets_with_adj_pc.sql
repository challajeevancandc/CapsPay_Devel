CREATE TABLE [dbo].[zz_adjustment_pay_sheets_with_adj_pc]
(
[idBatch] [bigint] NOT NULL,
[idpay_sheet] [bigint] NOT NULL CONSTRAINT [DF__zz_adjust__idpay__7A5D0C71] DEFAULT ((0)),
[idPay_Card] [bigint] NOT NULL CONSTRAINT [DF__zz_adjust__idPay__7B5130AA] DEFAULT ((0)),
[pay_frequency] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[workPeriod] [int] NULL,
[idPay_Card_adjusted_from] [bigint] NULL
) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [idpay_sheet] ON [dbo].[zz_adjustment_pay_sheets_with_adj_pc] ([idpay_sheet]) ON [PRIMARY]
GO
