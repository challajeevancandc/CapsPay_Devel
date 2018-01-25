CREATE TABLE [zz_tables].[sui_wages_ytd]
(
[ideor] [bigint] NOT NULL,
[mastertax_eor] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__sui_wages__maste__0036ACAF] DEFAULT (''),
[ideor_employee] [bigint] NOT NULL,
[state] [char] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[pay_year] [int] NULL CONSTRAINT [DF__sui_wages__pay_y__012AD0E8] DEFAULT (NULL),
[ssn] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ytd_gross_sui_wages] [decimal] (18, 2) NOT NULL CONSTRAINT [DF__sui_wages__ytd_g__021EF521] DEFAULT ('0.00'),
[ytd_taxable_sui_wages] [decimal] (18, 2) NOT NULL CONSTRAINT [DF__sui_wages__ytd_t__0313195A] DEFAULT ('0.00'),
[ytd_suta_tax] [decimal] (18, 2) NOT NULL CONSTRAINT [DF__sui_wages__ytd_s__04073D93] DEFAULT ('0.00'),
[ytd_gross_sit_wages] [decimal] (18, 2) NOT NULL CONSTRAINT [DF__sui_wages__ytd_g__04FB61CC] DEFAULT ('0.00'),
[ytd_taxable_sit_wages] [decimal] (18, 2) NOT NULL CONSTRAINT [DF__sui_wages__ytd_t__05EF8605] DEFAULT ('0.00'),
[ytd_sit_tax] [decimal] (18, 2) NOT NULL CONSTRAINT [DF__sui_wages__ytd_s__06E3AA3E] DEFAULT ('0.00')
) ON [PRIMARY]
GO
