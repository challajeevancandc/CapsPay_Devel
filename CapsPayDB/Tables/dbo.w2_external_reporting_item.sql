CREATE TABLE [dbo].[w2_external_reporting_item]
(
[ideor_employee] [bigint] NULL,
[idClient] [bigint] NULL,
[idProject] [bigint] NULL,
[ssn] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[last_name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[first_name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[pay_date] [date] NULL,
[description] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[production_company] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[show_name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[w2_code] [char] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[amount] [decimal] (16, 2) NULL,
[update_count] [int] NULL,
[update_datetime] [datetime] NULL,
[update_user] [bigint] NULL,
[w2_external_reporting_item_id] [bigint] NOT NULL IDENTITY(12, 1) NOT FOR REPLICATION
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[w2_external_reporting_item] ADD CONSTRAINT [PK__w2_exter__92EABD2370D042EE] PRIMARY KEY CLUSTERED  ([w2_external_reporting_item_id]) ON [PRIMARY]
GO
