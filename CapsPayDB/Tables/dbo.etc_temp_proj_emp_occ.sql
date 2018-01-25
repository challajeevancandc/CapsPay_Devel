CREATE TABLE [dbo].[etc_temp_proj_emp_occ]
(
[idProject_employee] [bigint] NULL,
[idUnionContract] [bigint] NULL,
[union_id] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[idSchedule] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[schedule_code] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[occ_code] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[description] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[pay_rate] [decimal] (20, 6) NULL,
[rate_units] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[guarantee_hours] [decimal] (9, 2) NULL,
[guarantee_days] [int] NULL,
[TK1] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[TK2] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[TK3] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[TK4] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[TK5] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[TK6] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[TK7] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[TK8] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[TK9] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[TK10] [nvarchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
