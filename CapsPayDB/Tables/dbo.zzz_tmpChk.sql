CREATE TABLE [dbo].[zzz_tmpChk]
(
[idPay_sheet] [bigint] NULL,
[payment_status] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[is_negative] [tinyint] NULL,
[check_number] [varchar] (1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
