CREATE TABLE [dbo].[zz_cost_group_details_wrong_acct_type]
(
[idcost_group_detail] [bigint] NOT NULL CONSTRAINT [DF__zz_cost_g__idcos__1E9A6CE7] DEFAULT ((0)),
[ideor] [bigint] NULL,
[idcost_group] [bigint] NOT NULL CONSTRAINT [DF__zz_cost_g__idcos__1F8E9120] DEFAULT ((0)),
[cost_group] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[idcost_code] [bigint] NOT NULL CONSTRAINT [DF__zz_cost_g__idcos__2082B559] DEFAULT ((0)),
[tk1_val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[cat_type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[acct_type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__zz_cost_g__acct___2176D992] DEFAULT (''),
[cc_acct_type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
