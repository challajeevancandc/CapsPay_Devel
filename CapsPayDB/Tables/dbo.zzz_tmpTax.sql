CREATE TABLE [dbo].[zzz_tmpTax]
(
[idtable] [bigint] NOT NULL IDENTITY(1, 1),
[ideor] [bigint] NULL,
[idInvoice_group] [bigint] NULL,
[country] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[pay_year_month] [int] NULL,
[idPay_sheet] [bigint] NULL,
[total_gross] [decimal] (20, 2) NULL,
[is_void] [tinyint] NULL,
[is_negative] [tinyint] NULL,
[idTax_type] [bigint] NULL,
[tax_code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[tax_code_heading] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[tax_taxable] [decimal] (20, 2) NULL,
[tax_gross] [decimal] (20, 2) NULL,
[tax_amount] [decimal] (20, 2) NULL,
[pay_date] [datetime] NULL,
[pay_year_quarter] [int] NULL
) ON [PRIMARY]
GO
