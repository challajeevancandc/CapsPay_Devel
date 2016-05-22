CREATE TABLE [dbo].[hg_rule_assignment]
(
[idhg_rule_assignment] [bigint] NOT NULL,
[idContract] [bigint] NOT NULL,
[effective_date] [date] NOT NULL,
[idUnionContract] [bigint] NULL,
[idSchedule] [bigint] NULL,
[idScheduleOccupation] [bigint] NULL,
[idUnion_jurisdiction] [bigint] NULL,
[contract_type] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[holiday_code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[work_zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[work_state] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[prod] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[budget] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[project_category] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[project_special_rule] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[number_of_days_worked] [int] NULL,
[day_number] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[day_of_week] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[day_type] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[work_status_desc] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[idhg_rule] [bigint] NOT NULL,
[Deleted] [smallint] NOT NULL,
[update_count] [int] NOT NULL,
[update_datetime] [datetime] NOT NULL,
[update_user] [bigint] NOT NULL
)
GO
