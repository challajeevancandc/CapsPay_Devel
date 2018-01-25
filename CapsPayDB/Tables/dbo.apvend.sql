CREATE TABLE [dbo].[apvend]
(
[eor_id] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[am_vendor_no] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[vendor_name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[addr_line_1] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[addr_line_2] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[city] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[state] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[zip] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[county] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[is_active] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[created_on] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[is_deleted] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
