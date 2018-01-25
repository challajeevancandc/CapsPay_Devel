CREATE TABLE [dbo].[bmp_payroll_deductions_2017_2]
(
[Plan Year] [float] NULL,
[SSN] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Employee Name] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Show] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Benefit Type] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Benefit] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Benefit Option] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Benefit Start Date] [datetime] NULL,
[Projected End Date] [datetime] NULL,
[EE Weekly Rate] [money] NULL,
[ER Weekly Rate] [money] NULL,
[Notes] [nvarchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[eor_employee_id] [bigint] NULL,
[client_id] [bigint] NULL,
[project_id] [bigint] NULL,
[deduction_type_id] [bigint] NULL,
[union_contract_id] [bigint] NULL,
[union_local_id] [bigint] NULL,
[tk1_val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[tk2_val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[is_deleted] [bit] NULL,
[Updated_By] [bigint] NULL
) ON [PRIMARY]
GO
