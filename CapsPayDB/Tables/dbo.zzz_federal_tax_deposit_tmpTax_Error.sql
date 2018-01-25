CREATE TABLE [dbo].[zzz_federal_tax_deposit_tmpTax_Error]
(
[ideor] [bigint] NULL,
[idInvoice_group] [bigint] NULL,
[country] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[pay_year_month] [int] NULL,
[idPay_sheet] [bigint] NULL,
[total_gross] [decimal] (20, 2) NULL,
[is_negative] [int] NOT NULL,
[idTax_type] [bigint] NULL,
[tax_code] [varchar] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[tax_code_heading] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[tax_taxable] [decimal] (38, 2) NULL,
[tax_gross] [decimal] (20, 2) NOT NULL,
[tax_amount] [decimal] (38, 2) NULL,
[pay_date] [datetime] NULL,
[pay_year_quarter] [int] NULL
) ON [PRIMARY]
GO
