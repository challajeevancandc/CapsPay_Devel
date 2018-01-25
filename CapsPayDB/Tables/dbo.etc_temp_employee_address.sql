CREATE TABLE [dbo].[etc_temp_employee_address]
(
[ideor_employee_address] [bigint] NULL,
[ideor_employee] [bigint] NULL,
[address_type] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[address_1] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[address_2] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[city] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[state] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[zip] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[country] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[address_geocode] [nvarchar] (250) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
