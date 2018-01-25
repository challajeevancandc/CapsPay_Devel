CREATE TABLE [dbo].[zz_adjustment_pairs]
(
[idpay_sheet] [bigint] NOT NULL CONSTRAINT [DF__zz_adjust__idpay__73B00EE2] DEFAULT ((0)),
[cnt] [bigint] NOT NULL CONSTRAINT [DF__zz_adjustme__cnt__74A4331B] DEFAULT ((0)),
[idPay_Card_adjusted_from] [bigint] NULL
) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [idpay_sheet] ON [dbo].[zz_adjustment_pairs] ([idpay_sheet]) ON [PRIMARY]
GO
