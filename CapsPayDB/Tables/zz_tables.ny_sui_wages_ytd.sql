CREATE TABLE [zz_tables].[ny_sui_wages_ytd]
(
[ideor] [bigint] NOT NULL,
[mastertax_eor] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__ny_sui_wa__maste__5F0AC30E] DEFAULT (''),
[ideor_employee] [bigint] NOT NULL,
[state] [char] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[pay_year] [int] NULL CONSTRAINT [DF__ny_sui_wa__pay_y__5FFEE747] DEFAULT (NULL),
[ssn] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ytd_federal_wages] [decimal] (18, 2) NOT NULL CONSTRAINT [DF__ny_sui_wa__ytd_f__60F30B80] DEFAULT ('0.00'),
[ytd_ny_sit_tax] [decimal] (18, 2) NOT NULL CONSTRAINT [DF__ny_sui_wa__ytd_n__61E72FB9] DEFAULT ('0.00'),
[ytd_nyc_tax] [decimal] (18, 2) NOT NULL CONSTRAINT [DF__ny_sui_wa__ytd_n__62DB53F2] DEFAULT ('0.00'),
[ytd_yon_tax] [decimal] (18, 2) NOT NULL CONSTRAINT [DF__ny_sui_wa__ytd_y__63CF782B] DEFAULT ('0.00')
) ON [PRIMARY]
GO
