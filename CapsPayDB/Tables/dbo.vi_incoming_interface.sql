CREATE TABLE [dbo].[vi_incoming_interface]
(
[idIncoming_interface] [char] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[description] [char] (240) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[sort_order] [char] (24) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[default_union_code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__vi_incomi__defau__66C02818] DEFAULT ('NON'),
[default_am_customer_num] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__vi_incomi__defau__67B44C51] DEFAULT (''),
[default_file_location] [varchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__vi_incomi__defau__68A8708A] DEFAULT (''),
[default_timecard_file_format] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__vi_incomi__defau__699C94C3] DEFAULT ('*.xls'),
[default_employee_file_format] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__vi_incomi__defau__6A90B8FC] DEFAULT ('*.csv'),
[use_employee_home_location_for_work_location] [smallint] NULL CONSTRAINT [DF__vi_incomi__use_e__6B84DD35] DEFAULT ((0)),
[default_work_location] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__vi_incomi__defau__6C79016E] DEFAULT (''),
[default_prod_job_num] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__vi_incomi__defau__6D6D25A7] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[vi_incoming_interface] ADD CONSTRAINT [PK__vi_incom__999A5295AE31BB6F] PRIMARY KEY CLUSTERED  ([idIncoming_interface]) ON [PRIMARY]
GO
