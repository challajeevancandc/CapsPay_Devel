CREATE TABLE [dbo].[zz_adjustment_skip_pay_sheets]
(
[idpay_sheet] [bigint] NOT NULL CONSTRAINT [DF__zz_adjust__idpay__7D39791C] DEFAULT ((0))
) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [idpay_sheet] ON [dbo].[zz_adjustment_skip_pay_sheets] ([idpay_sheet]) ON [PRIMARY]
GO
