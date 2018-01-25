CREATE TABLE [dbo].[zzz_federal_tax_deposit_tmpTax_Error_tmpKeys]
(
[ideor] [bigint] NULL,
[idInvoice_group] [bigint] NULL,
[idPay_sheet] [bigint] NULL,
[check_number] [int] NULL,
[idPay_card] [bigint] NULL,
[idPay_sheet_reprint] [bigint] NULL,
[pay_year_month] [int] NULL,
[employee_type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[total_gross] [decimal] (20, 2) NULL,
[is_void] [tinyint] NULL,
[is_negative] [tinyint] NULL,
[is_adjustment] [tinyint] NULL,
[pay_date] [datetime] NULL
) ON [PRIMARY]
GO
