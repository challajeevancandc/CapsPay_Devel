CREATE TABLE [dbo].[etc_temp_project_employee]
(
[ideor_employee] [bigint] NULL,
[ssn] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[idProject] [bigint] NULL,
[idClient] [bigint] NULL,
[idProject_employee] [bigint] NULL
) ON [PRIMARY]
GO
