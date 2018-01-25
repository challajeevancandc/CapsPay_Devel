CREATE TABLE [dbo].[zz_cost_group_details_dup_acct_type]
(
[ideor] [bigint] NULL,
[idcost_group] [bigint] NOT NULL CONSTRAINT [DF__zz_cost_g__idcos__1BBE003C] DEFAULT ((0)),
[cost_group] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[idcost_code] [bigint] NOT NULL CONSTRAINT [DF__zz_cost_g__idcos__1CB22475] DEFAULT ((0)),
[tk1_val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
