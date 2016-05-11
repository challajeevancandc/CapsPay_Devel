CREATE TABLE [dbo].[cf_wc_state]
(
[idwc_state] [bigint] NOT NULL,
[idwc_group] [bigint] NOT NULL,
[idwc_code] [bigint] NOT NULL,
[state] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[effective_date] [date] NOT NULL,
[import_datetime] [datetime] NULL,
[import_file_name] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[is_based_on_hours] [smallint] NOT NULL,
[is_exclude_corp] [smallint] NOT NULL,
[rate] [decimal] (16, 4) NOT NULL,
[limit] [decimal] (16, 4) NOT NULL,
[Deleted] [smallint] NOT NULL,
[update_count] [int] NOT NULL,
[update_datetime] [datetime] NULL,
[update_user] [bigint] NULL,
[zz_wc_code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[zz_wc_group] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Employee_Workers_Comp] [bit] NULL
)
GO
