CREATE TABLE [dbo].[zzz_federal_tax_deposit_tmpTax_Error_tmpPSTax]
(
[idPay_sheet] [bigint] NOT NULL,
[country] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[pay_year_month] [int] NULL,
[is_negative] [int] NOT NULL,
[idTax_type] [bigint] NULL,
[tax_type] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[tax_code] [varchar] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[tax_code_heading] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[tax_taxable] [decimal] (38, 2) NULL,
[tax_gross] [int] NOT NULL,
[tax_amount] [decimal] (38, 2) NULL
) ON [PRIMARY]
GO
