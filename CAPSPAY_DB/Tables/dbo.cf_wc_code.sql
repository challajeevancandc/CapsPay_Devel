CREATE TABLE [dbo].[cf_wc_code]
(
[idwc_code] [bigint] NOT NULL,
[wc_code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[description] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[Deleted] [smallint] NOT NULL,
[update_count] [int] NOT NULL,
[update_datetime] [datetime] NULL,
[update_user] [bigint] NULL
)
GO
