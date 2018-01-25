CREATE TABLE [dbo].[etc_temp_employee_i9]
(
[hire_date] [datetime] NULL,
[birth_date] [datetime] NULL,
[citizen_status] [nvarchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[ideor_employee_i9] [bigint] NULL,
[ideor_employee] [bigint] NULL,
[a_document] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[a_issuing_authority] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[a_document_num] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[a_expiry_date] [datetime] NULL,
[b_document] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[b_issuing_authority] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[b_document_num] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[b_expiry_date] [datetime] NULL,
[c_document] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[c_issuing_authority] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[c_document_num] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[c_expiry_date] [datetime] NULL
) ON [PRIMARY]
GO
