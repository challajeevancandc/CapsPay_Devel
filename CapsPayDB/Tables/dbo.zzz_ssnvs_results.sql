CREATE TABLE [dbo].[zzz_ssnvs_results]
(
[ssn] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_ssnvs_r__ssn__5EE9FC26] DEFAULT (''),
[last_name] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_ssnvs__last___5FDE205F] DEFAULT (''),
[first_name] [varchar] (11) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_ssnvs__first__60D24498] DEFAULT (''),
[middle_initial] [varchar] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_ssnvs__middl__61C668D1] DEFAULT (''),
[birth_date] [date] NULL,
[blank_1] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_ssnvs__blank__62BA8D0A] DEFAULT (''),
[confirmation_number] [varchar] (36) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_ssnvs__confi__63AEB143] DEFAULT (''),
[user_control_data] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_ssnvs__user___64A2D57C] DEFAULT (''),
[verification_code] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_ssnvs__verif__6596F9B5] DEFAULT (''),
[processing_code_214] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_ssnvs__proce__668B1DEE] DEFAULT (''),
[requestor_identification_code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_ssnvs__reque__677F4227] DEFAULT (''),
[multiple_request_identifier] [varchar] (4) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_ssnvs__multi__68736660] DEFAULT (''),
[blank_2] [varchar] (13) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_ssnvs__blank__69678A99] DEFAULT (''),
[death_indicator] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_ssnvs__death__6A5BAED2] DEFAULT (''),
[blank_3] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_ssnvs__blank__6B4FD30B] DEFAULT (''),
[ideor_employee] [bigint] NULL CONSTRAINT [DF__zzz_ssnvs__ideor__6C43F744] DEFAULT ((0)),
[birth_date_MMDDYYYY] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_ssnvs__birth__6D381B7D] DEFAULT (''),
[imported_file] [varchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_ssnvs__impor__6E2C3FB6] DEFAULT (''),
[added_on] [datetime] NULL CONSTRAINT [DF__zzz_ssnvs__added__6F2063EF] DEFAULT (getdate())
) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IDX_zzz_ssnvs_results] ON [dbo].[zzz_ssnvs_results] ([ideor_employee], [ssn], [verification_code]) WITH (FILLFACTOR=80) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [idx_zzz_ssnvs_results_ideor_employee_vcode_ssn] ON [dbo].[zzz_ssnvs_results] ([ssn], [ideor_employee], [verification_code]) WITH (FILLFACTOR=80) ON [PRIMARY]
GO
