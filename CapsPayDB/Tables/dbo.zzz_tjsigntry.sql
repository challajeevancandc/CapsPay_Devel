CREATE TABLE [dbo].[zzz_tjsigntry]
(
[csigno] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[csigname] [char] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[caddr1] [char] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[caddr2] [char] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ccity] [char] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cstate] [char] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[czip] [char] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ccountry] [char] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cphone1] [char] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cphone2] [char] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cfax] [char] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cemail] [char] (35) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[dcreate] [datetime] NULL,
[ideor] [bigint] NULL,
[Deleted] [smallint] NULL,
[update_count] [int] NULL,
[create_datetime] [datetime] NULL,
[update_datetime] [datetime] NULL,
[update_user] [bigint] NULL
) ON [PRIMARY]
GO
