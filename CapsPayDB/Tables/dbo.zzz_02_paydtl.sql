CREATE TABLE [dbo].[zzz_02_paydtl]
(
[ideor] [bigint] NULL,
[country] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[employee_type] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[crectype] [varchar] (9) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[tax_year_month] [int] NOT NULL,
[pmt_year_month] [int] NOT NULL,
[liability_date] [date] NOT NULL,
[payment_comment] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cchkno] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[FWT] [decimal] (38, 2) NULL,
[ER_FICA] [decimal] (38, 2) NULL,
[EE_FICA] [decimal] (38, 2) NULL,
[EE_MEDI] [decimal] (38, 2) NULL,
[EE_MEDI2] [decimal] (38, 2) NULL,
[ER_MEDI] [decimal] (38, 2) NULL,
[FUTA] [decimal] (38, 2) NULL,
[OTHER] [decimal] (38, 2) NULL,
[dcheck] [date] NULL,
[AM_cReportUser] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[AM_cCompany] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[AM_cTitle] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[parameters] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
