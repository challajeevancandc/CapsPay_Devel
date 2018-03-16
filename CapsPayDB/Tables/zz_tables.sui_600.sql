CREATE TABLE [zz_tables].[sui_600]
(
[eor_id] [bigint] NULL CONSTRAINT [DF__sui_600__ideor__65B7C09D] DEFAULT (NULL),
[mastertax_eor] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__sui_600__mastert__66ABE4D6] DEFAULT (NULL),
[eor_employee_id] [bigint] NULL CONSTRAINT [DF__sui_600__ideor_e__67A0090F] DEFAULT (NULL),
[last_name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__sui_600__last_na__68942D48] DEFAULT (NULL),
[first_name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__sui_600__first_n__69885181] DEFAULT (NULL),
[middle_initial] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__sui_600__middle___6A7C75BA] DEFAULT (NULL),
[ssn] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__sui_600__ssn__6B7099F3] DEFAULT (NULL),
[hire_date] [date] NULL CONSTRAINT [DF__sui_600__hire_da__6C64BE2C] DEFAULT (NULL),
[term_date] [date] NULL CONSTRAINT [DF__sui_600__term_da__6D58E265] DEFAULT (NULL),
[gender] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__sui_600__gender__6E4D069E] DEFAULT (NULL),
[employee_type_id] [bigint] NULL CONSTRAINT [DF__sui_600__idemplo__6F412AD7] DEFAULT (NULL),
[addresstype] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__sui_600__address__70354F10] DEFAULT (NULL),
[address1] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__sui_600__address__71297349] DEFAULT (NULL),
[address2] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__sui_600__address__721D9782] DEFAULT (NULL),
[city] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__sui_600__city__7311BBBB] DEFAULT (NULL),
[state] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__sui_600__state__7405DFF4] DEFAULT (NULL),
[zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__sui_600__zip__74FA042D] DEFAULT (NULL),
[country] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF__sui_600__country__75EE2866] DEFAULT (NULL)
) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sui_600_Eor_Employee_Id_State_SSN] ON [zz_tables].[sui_600] ([eor_employee_id], [state], [ssn]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Sui_600_Eor_Id_Mastertax_Eor] ON [zz_tables].[sui_600] ([eor_id], [mastertax_eor]) ON [PRIMARY]
GO
