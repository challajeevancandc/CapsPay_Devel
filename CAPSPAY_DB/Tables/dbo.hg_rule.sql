CREATE TABLE [dbo].[hg_rule]
(
[idhg_rule] [bigint] NOT NULL,
[rule_name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[is_standard_rule] [smallint] NOT NULL,
[is_active] [smallint] NOT NULL,
[Deleted] [smallint] NOT NULL,
[update_count] [int] NOT NULL,
[update_datetime] [datetime] NOT NULL,
[update_user] [bigint] NOT NULL
)
GO
