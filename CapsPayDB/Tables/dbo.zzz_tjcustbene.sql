CREATE TABLE [dbo].[zzz_tjcustbene]
(
[ccustno] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cbenegrp] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cbenegrpid] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[idbenefit_group] [bigint] NULL,
[benefit_grp_id] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[idclient] [bigint] NULL,
[Deleted] [smallint] NULL,
[update_count] [int] NULL,
[create_datetime] [datetime] NULL,
[update_datetime] [datetime] NULL,
[update_user] [bigint] NULL,
[idclient_benefit_grp] [bigint] NULL
) ON [PRIMARY]
GO
