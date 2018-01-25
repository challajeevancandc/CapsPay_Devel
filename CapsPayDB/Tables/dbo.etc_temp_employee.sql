CREATE TABLE [dbo].[etc_temp_employee]
(
[ideor_employee] [bigint] NULL,
[first_name] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[middle_initial] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[last_name] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[gender] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[email] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[phone1] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[SSN] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
