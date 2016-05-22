CREATE TABLE [dbo].[hg_rule_header]
(
[idhg_rule_header] [bigint] NOT NULL,
[idhg_rule] [bigint] NOT NULL,
[idrule_long_day] [bigint] NULL,
[effective_date] [date] NOT NULL,
[wk_tot_1x] [decimal] (9, 2) NOT NULL,
[wk_tot_calc_method] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[rule_calc_method] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[OT_calc_elapsed] [smallint] NOT NULL,
[gold_calc_elapsed] [smallint] NOT NULL,
[prev_wk_consec_days] [smallint] NULL,
[sunday_is_day_7] [smallint] NULL,
[wk_tot_days_to_count] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[wk_tot_include_travel] [smallint] NULL,
[daily_unpaid_travel] [decimal] (9, 2) NULL,
[default_100x] [decimal] (5, 2) NULL,
[default_150x] [decimal] (5, 2) NULL,
[default_200x] [decimal] (5, 2) NULL,
[Deleted] [smallint] NOT NULL,
[update_count] [int] NOT NULL,
[update_datetime] [datetime] NOT NULL,
[update_user] [bigint] NOT NULL
)
GO
