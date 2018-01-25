CREATE TABLE [dbo].[zz_eor_employee_gender]
(
[ssn] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ggender] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[gender_count] [bigint] NOT NULL CONSTRAINT [DF__zz_eor_em__gende__2453463D] DEFAULT ((0))
) ON [PRIMARY]
GO
