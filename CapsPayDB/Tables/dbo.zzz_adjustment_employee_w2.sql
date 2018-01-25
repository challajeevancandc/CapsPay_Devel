CREATE TABLE [dbo].[zzz_adjustment_employee_w2]
(
[ideor] [bigint] NULL,
[corp_code] [char] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_adjus__corp___556091EC] DEFAULT (''),
[idDeduction_type] [bigint] NULL,
[deduction_type] [char] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_adjus__deduc__5654B625] DEFAULT (''),
[description] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_adjus__descr__5748DA5E] DEFAULT (''),
[payroll_check_number] [int] NULL CONSTRAINT [DF__zzz_adjus__payro__583CFE97] DEFAULT ((0)),
[pay_date] [datetime] NULL,
[amount] [decimal] (18, 2) NULL,
[ap_check_number] [int] NULL CONSTRAINT [DF__zzz_adjus__ap_ch__593122D0] DEFAULT ((0)),
[ap_check_date] [datetime] NULL,
[payee] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_adjus__payee__5A254709] DEFAULT (''),
[ssn] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[am_vendor_no] [char] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_adjus__am_ve__5B196B42] DEFAULT (''),
[notes] [varchar] (254) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_adjus__notes__5C0D8F7B] DEFAULT (''),
[processed_on] [datetime] NULL,
[idinterface_batch] [bigint] NULL,
[idBatch] [bigint] NULL,
[w2_code] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__zzz_adjus__w2_co__5D01B3B4] DEFAULT (''),
[id_zzz_adjustment_employee_w2] [bigint] NOT NULL IDENTITY(303, 1),
[ap_bank_no] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[last_name] [char] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[first_name] [char] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[idpay_sheet] [bigint] NULL,
[idTimecard_header] [bigint] NULL
) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [id_zzz_adjustment_employee_w2] ON [dbo].[zzz_adjustment_employee_w2] ([id_zzz_adjustment_employee_w2]) ON [PRIMARY]
GO
