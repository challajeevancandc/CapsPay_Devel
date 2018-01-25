CREATE TABLE [dbo].[vi_interface_timecard_deduction]
(
[idinterface_timecard_deduction] [bigint] NOT NULL IDENTITY(60, 1) NOT FOR REPLICATION,
[idinterface_batch] [bigint] NOT NULL,
[work_address_1] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[work_city] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[work_state] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[work_zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[work_country] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[work_start_date] [date] NULL,
[work_end_date] [date] NULL,
[week_start_date] [date] NULL,
[ssn] [varchar] (11) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[work_department] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[work_division] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[project_gl] [varchar] (12) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[job_gl] [varchar] (12) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[idclient_prod_job_num] [bigint] NULL,
[union_code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[earnings_code] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[performance_type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[contract_name] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[id_contract] [bigint] NOT NULL,
[worker_comp_type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[paid_rate] [decimal] (16, 4) NOT NULL CONSTRAINT [DF__vi_interf__paid___1486F2C8] DEFAULT ((0.0000)),
[scale_rate] [decimal] (16, 4) NOT NULL CONSTRAINT [DF__vi_interf__scale__157B1701] DEFAULT ((0.0000)),
[cost_code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[pay_period] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[work_units] [decimal] (16, 4) NOT NULL,
[time_in] [decimal] (9, 2) NULL,
[meal1_out] [decimal] (9, 2) NULL,
[meal1_in] [decimal] (9, 2) NULL,
[meal2_out] [decimal] (9, 2) NULL,
[meal2_in] [decimal] (9, 2) NULL,
[time_out] [decimal] (9, 2) NULL,
[num_100_hrs] [decimal] (5, 2) NULL,
[num_150_hrs] [decimal] (5, 2) NULL,
[num_200_hrs] [decimal] (5, 2) NULL,
[num_oth_hrs] [decimal] (5, 2) NULL,
[oth_multiplier] [decimal] (5, 2) NULL,
[per_diem_amount] [decimal] (16, 2) NULL,
[misc_amount] [decimal] (16, 2) NULL,
[STATUS] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[msg] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Deleted] [smallint] NOT NULL CONSTRAINT [DF__vi_interf__Delet__166F3B3A] DEFAULT ((0)),
[update_count] [int] NOT NULL CONSTRAINT [DF__vi_interf__updat__17635F73] DEFAULT ((0)),
[create_datetime] [datetime] NULL,
[update_datetime] [datetime] NULL,
[update_user] [bigint] NOT NULL,
[is_deduction] [smallint] NULL CONSTRAINT [DF__vi_interf__is_de__185783AC] DEFAULT ((0)),
[idtimecard_header] [bigint] NULL CONSTRAINT [DF__vi_interf__idtim__194BA7E5] DEFAULT ((0)),
[idtimecard_deduction] [bigint] NULL CONSTRAINT [DF__vi_interf__idtim__1A3FCC1E] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[vi_interface_timecard_deduction] ADD CONSTRAINT [PK__vi_inter__BF197DB9CC73A40A] PRIMARY KEY CLUSTERED  ([idinterface_timecard_deduction]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [fk_vi_interface_timecard_deduction_vi_interface_batch] ON [dbo].[vi_interface_timecard_deduction] ([idinterface_batch]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix1_vi_interface_timecard_deduction] ON [dbo].[vi_interface_timecard_deduction] ([ssn]) ON [PRIMARY]
GO
ALTER TABLE [dbo].[vi_interface_timecard_deduction] WITH NOCHECK ADD CONSTRAINT [fk_vi_interface_timecard_deduction_vi_interface_batch] FOREIGN KEY ([idinterface_batch]) REFERENCES [dbo].[vi_interface_batch] ([idinterface_batch])
GO
