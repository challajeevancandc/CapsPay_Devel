CREATE TABLE [dbo].[vi_interface_employee]
(
[idinterface_employee] [bigint] NOT NULL IDENTITY(188933, 1) NOT FOR REPLICATION,
[idinterface_batch] [bigint] NOT NULL,
[ssn] [varchar] (11) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[first_name] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[last_name] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[middle_initial] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[employee_type] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[fed_id] [varchar] (11) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[corp_name] [varchar] (11) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[birth_date] [date] NOT NULL,
[address_1] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[address_2] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[city] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[state] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[phone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[gender] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[ethnicity] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[EEO1_class] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[hire_date] [date] NOT NULL,
[rehire_date] [date] NULL,
[service_date] [date] NULL,
[term_date] [date] NULL,
[union_id] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[tax_state] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[eligible_for_rehire] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[marital_status] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[num_allowances] [smallint] NOT NULL,
[idEmployee] [bigint] NULL,
[idProject_employee] [bigint] NULL,
[ideor_employee] [bigint] NULL,
[ideor_loan_out_corp] [bigint] NULL,
[Deleted] [smallint] NOT NULL CONSTRAINT [DF__vi_interf__Delet__035C66C6] DEFAULT ((0)),
[status] [varchar] (14) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[msg] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[update_count] [int] NOT NULL CONSTRAINT [DF__vi_interf__updat__04508AFF] DEFAULT ((0)),
[create_datetime] [datetime] NULL,
[update_datetime] [datetime] NULL,
[update_user] [bigint] NOT NULL,
[misc_1_info] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[misc_2_info] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[misc_3_info] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[misc_4_info] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[department] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[team_area] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wt_gl_pr_code] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[pay_rate] [decimal] (16, 4) NULL,
[performance_type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[pay_frequency] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[email] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[citizen_status] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[vi_interface_employee] ADD CONSTRAINT [PK__vi_inter__6BC0780D609BCAC8] PRIMARY KEY CLUSTERED  ([idinterface_employee]) WITH (FILLFACTOR=80) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [fk_vi_interface_employee_vi_interface_batch] ON [dbo].[vi_interface_employee] ([idinterface_batch]) WITH (FILLFACTOR=80) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix1_vi_interface_timecard] ON [dbo].[vi_interface_employee] ([ssn]) WITH (FILLFACTOR=80) ON [PRIMARY]
GO
ALTER TABLE [dbo].[vi_interface_employee] WITH NOCHECK ADD CONSTRAINT [fk_vi_interface_employee_vi_interface_batch] FOREIGN KEY ([idinterface_batch]) REFERENCES [dbo].[vi_interface_batch] ([idinterface_batch])
GO
