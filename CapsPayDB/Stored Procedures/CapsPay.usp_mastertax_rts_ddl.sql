SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_mastertax_rts_ddl]
(
	@P_Quarter_Start_Date DATETIME,
	@P_Quarter_End_Date DATETIME,
	@P_E_Mail_List VARCHAR(MAX),
	@P_User_Id BIGINT
)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
      SET Ansi_nulls ON
      SET Quoted_identifier ON
      SET Ansi_padding ON

      /* 
	declare @P_Quarter_Start_Date DATETIME = '2017-07-01',
	@P_Quarter_End_Date DATETIME = '2017-09-30',
	@P_E_Mail_List VARCHAR(MAX) = 'dwayne.bilka@castandcrew.com',
	@P_User_Id BIGINT = 707


    exec [CapsPay].[usp_mastertax_rts_ddl] @P_Quarter_Start_Date, @P_Quarter_End_Date, @P_E_Mail_List, @P_User_Id
	  */
      IF EXISTS(SELECT 1
                FROM   Information_schema.Tables
                WHERE  table_schema = 'zz_tables'
                       AND table_name = 'sui_stats')
        BEGIN
			PRINT 'DELETE FROM [zz_tables].[Sui_Stats]';
            DELETE FROM [zz_tables].[Sui_Stats];
			IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'zz_tables' AND TABLE_NAME = 'sui_stats' AND COLUMN_NAME = 'ideor')
				EXEC sp_rename 'zz_tables.sui_stats.ideor', 'eor_id', 'COLUMN';
			IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'zz_tables' AND TABLE_NAME = 'sui_stats' AND COLUMN_NAME = 'ideor_employee')
				EXEC sp_rename 'zz_tables.sui_stats.ideor_employee', 'eor_employee_id', 'COLUMN';
			IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_Sui_Stats_Eor_Id_Mastertax_Eor' AND object_id = OBJECT_ID('[zz_tables].[Sui_Stats]'))
				CREATE INDEX IX_Sui_Stats_Eor_Id_Mastertax_Eor ON [zz_tables].[Sui_Stats]  (Eor_Id, Mastertax_Eor);
			IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_Sui_Stats_Eor_Employee_Id_State_SSN' AND object_id = OBJECT_ID('[zz_tables].[Sui_Stats]'))
				CREATE INDEX IX_Sui_Stats_Eor_Employee_Id_State_SSN ON [zz_tables].[Sui_Stats]  (Eor_Employee_Id, State, SSN);
        END
      ELSE
        BEGIN
			PRINT 'CREATE TABLE [zz_tables].[Sui_Stats]';
            CREATE TABLE [zz_tables].[Sui_Stats]
              (
                 [eor_id]                 [BIGINT] NOT NULL DEFAULT (0),
                 [mastertax_eor]          [VARCHAR](10) NOT NULL DEFAULT (''),
                 [eor_employee_id]        [BIGINT] NOT NULL DEFAULT (0),
                 [state]                  [CHAR](2) NOT NULL DEFAULT (''),
                 [pay_year]               [INT] NULL DEFAULT (NULL),
                 [ssn]                    [VARCHAR](10) NOT NULL DEFAULT (''),
                 [month_1]                [INT] NOT NULL DEFAULT (0),
                 [month_2]                [INT] NOT NULL DEFAULT (0),
                 [month_3]                [INT] NOT NULL DEFAULT (0),
                 [month_4]                [INT] NOT NULL DEFAULT (0),
                 [month_5]                [INT] NOT NULL DEFAULT (0),
                 [month_6]                [INT] NOT NULL DEFAULT (0),
                 [month_7]                [INT] NOT NULL DEFAULT (0),
                 [month_8]                [INT] NOT NULL DEFAULT (0),
                 [month_9]                [INT] NOT NULL DEFAULT (0),
                 [month_10]               [INT] NOT NULL DEFAULT (0),
                 [month_11]               [INT] NOT NULL DEFAULT (0),
                 [month_12]               [INT] NOT NULL DEFAULT (0),
                 [month_1_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_2_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_3_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_4_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_5_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_6_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_7_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_8_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_9_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_10_day_12]        [INT] NOT NULL DEFAULT (0),
                 [month_11_day_12]        [INT] NOT NULL DEFAULT (0),
                 [month_12_day_12]        [INT] NOT NULL DEFAULT (0),
                 [month_1_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_2_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_3_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_4_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_5_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_6_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_7_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_8_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_9_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_10_hours]         [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_11_hours]         [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_12_hours]         [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_1_days]           [INT] NOT NULL DEFAULT (0),
                 [month_2_days]           [INT] NOT NULL DEFAULT (0),
                 [month_3_days]           [INT] NOT NULL DEFAULT (0),
                 [month_4_days]           [INT] NOT NULL DEFAULT (0),
                 [month_5_days]           [INT] NOT NULL DEFAULT (0),
                 [month_6_days]           [INT] NOT NULL DEFAULT (0),
                 [month_7_days]           [INT] NOT NULL DEFAULT (0),
                 [month_8_days]           [INT] NOT NULL DEFAULT (0),
                 [month_9_days]           [INT] NOT NULL DEFAULT (0),
                 [month_10_days]          [INT] NOT NULL DEFAULT (0),
                 [month_11_days]          [INT] NOT NULL DEFAULT (0),
                 [month_12_days]          [INT] NOT NULL DEFAULT (0),
                 [month_1_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_2_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_3_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_4_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_5_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_6_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_7_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_8_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_9_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_10_gross_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_11_gross_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_12_gross_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_1_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_2_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_3_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_4_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_5_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_6_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_7_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_8_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_9_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_10_taxable_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_11_taxable_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_12_taxable_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00)
              )
            ON [PRIMARY];
			CREATE INDEX IX_Sui_Stats_Eor_Id_Mastertax_Eor ON [zz_tables].[Sui_Stats] (Eor_Id, Mastertax_Eor);
			CREATE INDEX IX_Sui_Stats_Eor_Employee_Id_State_SSN ON [zz_tables].[Sui_Stats]  (Eor_Employee_Id, State, SSN);

			PRINT 'CREATE TABLE [##fli_Stats]';
            CREATE TABLE [##fli_Stats]
              (
                 [eor_id]                 [BIGINT] NOT NULL DEFAULT (0),
                 [mastertax_eor]          [VARCHAR](10) NOT NULL DEFAULT (''),
                 [eor_employee_id]        [BIGINT] NOT NULL DEFAULT (0),
                 [state]                  [CHAR](2) NOT NULL DEFAULT (''),
                 [pay_year]               [INT] NULL DEFAULT (NULL),
                 [ssn]                    [VARCHAR](10) NOT NULL DEFAULT (''),
                 [month_1]                [INT] NOT NULL DEFAULT (0),
                 [month_2]                [INT] NOT NULL DEFAULT (0),
                 [month_3]                [INT] NOT NULL DEFAULT (0),
                 [month_4]                [INT] NOT NULL DEFAULT (0),
                 [month_5]                [INT] NOT NULL DEFAULT (0),
                 [month_6]                [INT] NOT NULL DEFAULT (0),
                 [month_7]                [INT] NOT NULL DEFAULT (0),
                 [month_8]                [INT] NOT NULL DEFAULT (0),
                 [month_9]                [INT] NOT NULL DEFAULT (0),
                 [month_10]               [INT] NOT NULL DEFAULT (0),
                 [month_11]               [INT] NOT NULL DEFAULT (0),
                 [month_12]               [INT] NOT NULL DEFAULT (0),
                 [month_1_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_2_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_3_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_4_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_5_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_6_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_7_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_8_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_9_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_10_day_12]        [INT] NOT NULL DEFAULT (0),
                 [month_11_day_12]        [INT] NOT NULL DEFAULT (0),
                 [month_12_day_12]        [INT] NOT NULL DEFAULT (0),
                 [month_1_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_2_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_3_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_4_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_5_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_6_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_7_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_8_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_9_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_10_hours]         [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_11_hours]         [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_12_hours]         [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_1_days]           [INT] NOT NULL DEFAULT (0),
                 [month_2_days]           [INT] NOT NULL DEFAULT (0),
                 [month_3_days]           [INT] NOT NULL DEFAULT (0),
                 [month_4_days]           [INT] NOT NULL DEFAULT (0),
                 [month_5_days]           [INT] NOT NULL DEFAULT (0),
                 [month_6_days]           [INT] NOT NULL DEFAULT (0),
                 [month_7_days]           [INT] NOT NULL DEFAULT (0),
                 [month_8_days]           [INT] NOT NULL DEFAULT (0),
                 [month_9_days]           [INT] NOT NULL DEFAULT (0),
                 [month_10_days]          [INT] NOT NULL DEFAULT (0),
                 [month_11_days]          [INT] NOT NULL DEFAULT (0),
                 [month_12_days]          [INT] NOT NULL DEFAULT (0),
                 [month_1_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_2_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_3_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_4_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_5_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_6_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_7_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_8_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_9_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_10_gross_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_11_gross_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_12_gross_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_1_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_2_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_3_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_4_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_5_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_6_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_7_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_8_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_9_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_10_taxable_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_11_taxable_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_12_taxable_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
				 [mastertax_code]         [VARCHAR](30) NULL,
				 [statistic_1] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
				 [statistic_2] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
				 [statistic_3] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
				 [statistic_4] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
				 [statistic_5] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
				 [statistic_6] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00)
              )
            ON [PRIMARY];
			CREATE INDEX IX_fli_Stats_Eor_Id_Mastertax_Eor ON [##fli_Stats] (Eor_Id, Mastertax_Eor, mastertax_code);
			CREATE INDEX IX_fli_Stats_Eor_Employee_Id_State_SSN ON [##fli_Stats]  (Eor_Employee_Id, State, SSN, mastertax_code);


			PRINT 'CREATE TABLE [##Swt_Stats]';
            CREATE TABLE [##Swt_Stats]
              (
                 [eor_id]                 [BIGINT] NOT NULL DEFAULT (0),
                 [mastertax_eor]          [VARCHAR](10) NOT NULL DEFAULT (''),
                 [eor_employee_id]        [BIGINT] NOT NULL DEFAULT (0),
                 [state]                  [CHAR](2) NOT NULL DEFAULT (''),
                 [pay_year]               [INT] NULL DEFAULT (NULL),
                 [ssn]                    [VARCHAR](10) NOT NULL DEFAULT (''),
                 [month_1]                [INT] NOT NULL DEFAULT (0),
                 [month_2]                [INT] NOT NULL DEFAULT (0),
                 [month_3]                [INT] NOT NULL DEFAULT (0),
                 [month_4]                [INT] NOT NULL DEFAULT (0),
                 [month_5]                [INT] NOT NULL DEFAULT (0),
                 [month_6]                [INT] NOT NULL DEFAULT (0),
                 [month_7]                [INT] NOT NULL DEFAULT (0),
                 [month_8]                [INT] NOT NULL DEFAULT (0),
                 [month_9]                [INT] NOT NULL DEFAULT (0),
                 [month_10]               [INT] NOT NULL DEFAULT (0),
                 [month_11]               [INT] NOT NULL DEFAULT (0),
                 [month_12]               [INT] NOT NULL DEFAULT (0),
                 [month_1_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_2_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_3_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_4_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_5_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_6_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_7_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_8_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_9_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_10_day_12]        [INT] NOT NULL DEFAULT (0),
                 [month_11_day_12]        [INT] NOT NULL DEFAULT (0),
                 [month_12_day_12]        [INT] NOT NULL DEFAULT (0),
                 [month_1_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_2_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_3_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_4_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_5_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_6_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_7_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_8_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_9_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_10_hours]         [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_11_hours]         [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_12_hours]         [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_1_days]           [INT] NOT NULL DEFAULT (0),
                 [month_2_days]           [INT] NOT NULL DEFAULT (0),
                 [month_3_days]           [INT] NOT NULL DEFAULT (0),
                 [month_4_days]           [INT] NOT NULL DEFAULT (0),
                 [month_5_days]           [INT] NOT NULL DEFAULT (0),
                 [month_6_days]           [INT] NOT NULL DEFAULT (0),
                 [month_7_days]           [INT] NOT NULL DEFAULT (0),
                 [month_8_days]           [INT] NOT NULL DEFAULT (0),
                 [month_9_days]           [INT] NOT NULL DEFAULT (0),
                 [month_10_days]          [INT] NOT NULL DEFAULT (0),
                 [month_11_days]          [INT] NOT NULL DEFAULT (0),
                 [month_12_days]          [INT] NOT NULL DEFAULT (0),
                 [month_1_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_2_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_3_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_4_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_5_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_6_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_7_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_8_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_9_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_10_gross_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_11_gross_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_12_gross_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_1_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_2_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_3_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_4_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_5_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_6_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_7_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_8_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_9_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_10_taxable_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_11_taxable_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_12_taxable_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
				 [mastertax_code]         [VARCHAR](30) NULL,
				 [statistic_1] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
				 [statistic_2] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
				 [statistic_3] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
				 [statistic_4] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
				 [statistic_5] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
				 [statistic_6] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00)

              )
            ON [PRIMARY];
			CREATE INDEX IX_Swt_Stats_Eor_Id_Mastertax_Eor ON [##Swt_Stats] (Eor_Id, Mastertax_Eor, mastertax_code);
			CREATE INDEX IX_Swt_Stats_Eor_Employee_Id_State_SSN ON [##Swt_Stats]  (Eor_Employee_Id, State, SSN, mastertax_code);
        END

      /* table for step #3: FUI statistics */
      IF EXISTS(SELECT 1
                FROM   Information_schema.Tables
                WHERE  table_schema = 'zz_tables'
                       AND table_name = 'Fui_Stats')
        BEGIN
			PRINT 'DELETE FROM [zz_tables].[Fui_Stats]';
            DELETE FROM [zz_tables].[Fui_Stats];
			IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'zz_tables' AND TABLE_NAME = 'Fui_stats' AND COLUMN_NAME = 'ideor')
				EXEC sp_rename 'zz_tables.Fui_stats.ideor', 'eor_id', 'COLUMN';
			IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'zz_tables' AND TABLE_NAME = 'Fui_stats' AND COLUMN_NAME = 'ideor_employee')
				EXEC sp_rename 'zz_tables.Fui_stats.ideor_employee', 'eor_employee_id', 'COLUMN';
			IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_Fui_Stats_Eor_Id_Mastertax_Eor' AND object_id = OBJECT_ID('[zz_tables].[Fui_Stats]'))
				CREATE INDEX IX_Fui_Stats_Eor_Id_Mastertax_Eor ON [zz_tables].[Fui_Stats]  (Eor_Id, Mastertax_Eor);
			IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_Fui_Stats_Eor_Employee_Id_SSN' AND object_id = OBJECT_ID('[zz_tables].[Fui_Stats]'))
				CREATE INDEX IX_Fui_Stats_Eor_Employee_Id_SSN ON [zz_tables].[Fui_Stats]  (Eor_Employee_Id, SSN);
        END
      ELSE
        BEGIN
			PRINT 'CREATE TABLE [zz_tables].[Fui_Stats]';
            CREATE TABLE [zz_tables].[Fui_Stats]
              (
                 [eor_id]                 [BIGINT] NOT NULL DEFAULT (0),
                 [mastertax_eor]          [VARCHAR](10) NOT NULL DEFAULT (''),
                 [eor_employee_id]        [BIGINT] NOT NULL DEFAULT (0),
                 [ssn]                    [VARCHAR](10) NOT NULL DEFAULT (''),
                 [pay_year]               [INT] NULL,
                 [month_1]                [INT] NOT NULL DEFAULT (0),
                 [month_2]                [INT] NOT NULL DEFAULT (0),
                 [month_3]                [INT] NOT NULL DEFAULT (0),
                 [month_4]                [INT] NOT NULL DEFAULT (0),
                 [month_5]                [INT] NOT NULL DEFAULT (0),
                 [month_6]                [INT] NOT NULL DEFAULT (0),
                 [month_7]                [INT] NOT NULL DEFAULT (0),
                 [month_8]                [INT] NOT NULL DEFAULT (0),
                 [month_9]                [INT] NOT NULL DEFAULT (0),
                 [month_10]               [INT] NOT NULL DEFAULT (0),
                 [month_11]               [INT] NOT NULL DEFAULT (0),
                 [month_12]               [INT] NOT NULL DEFAULT (0),
                 [month_1_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_2_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_3_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_4_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_5_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_6_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_7_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_8_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_9_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_10_day_12]        [INT] NOT NULL DEFAULT (0),
                 [month_11_day_12]        [INT] NOT NULL DEFAULT (0),
                 [month_12_day_12]        [INT] NOT NULL DEFAULT (0),
                 [month_1_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_2_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_3_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_4_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_5_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_6_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_7_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_8_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_9_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_10_hours]         [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_11_hours]         [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_12_hours]         [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_1_days]           [INT] NOT NULL DEFAULT (0),
                 [month_2_days]           [INT] NOT NULL DEFAULT (0),
                 [month_3_days]           [INT] NOT NULL DEFAULT (0),
                 [month_4_days]           [INT] NOT NULL DEFAULT (0),
                 [month_5_days]           [INT] NOT NULL DEFAULT (0),
                 [month_6_days]           [INT] NOT NULL DEFAULT (0),
                 [month_7_days]           [INT] NOT NULL DEFAULT (0),
                 [month_8_days]           [INT] NOT NULL DEFAULT (0),
                 [month_9_days]           [INT] NOT NULL DEFAULT (0),
                 [month_10_days]          [INT] NOT NULL DEFAULT (0),
                 [month_11_days]          [INT] NOT NULL DEFAULT (0),
                 [month_12_days]          [INT] NOT NULL DEFAULT (0),
                 [month_1_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_2_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_3_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_4_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_5_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_6_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_7_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_8_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_9_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_10_gross_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_11_gross_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_12_gross_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_1_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_2_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_3_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_4_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_5_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_6_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_7_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_8_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_9_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_10_taxable_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_11_taxable_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_12_taxable_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00)
              )
            ON [PRIMARY];
			CREATE INDEX IX_Fui_Stats_Eor_Id_Mastertax_Eor ON [zz_tables].[Fui_Stats]  (Eor_Id, Mastertax_Eor);
			CREATE INDEX IX_Fui_Stats_Eor_Employee_Id_SSN ON [zz_tables].[Fui_Stats]  (Eor_Employee_Id, SSN);
        END

      /* table for step #4: local tax statistics */
      IF EXISTS(SELECT 1
                FROM   Information_schema.Tables
                WHERE  table_schema = 'zz_tables'
                       AND table_name = 'Local_Stats')
        BEGIN
			PRINT 'DELETE FROM [zz_tables].[Local_Stats]';
            DELETE FROM [zz_tables].[Local_Stats];
			IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'zz_tables' AND TABLE_NAME = 'Local_stats' AND COLUMN_NAME = 'ideor')
				EXEC sp_rename 'zz_tables.Local_stats.ideor', 'eor_id', 'COLUMN';
			IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'zz_tables' AND TABLE_NAME = 'Local_stats' AND COLUMN_NAME = 'ideor_employee')
				EXEC sp_rename 'zz_tables.Local_stats.ideor_employee', 'eor_employee_id', 'COLUMN';
			IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_Local_Stats_Eor_Id_Mastertax_Eor' AND object_id = OBJECT_ID('[zz_tables].[Local_Stats]'))
				CREATE INDEX IX_Local_Stats_Eor_Id_Mastertax_Eor ON [zz_tables].[Local_Stats]  (Eor_Id, Mastertax_Eor);
			IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_Local_Stats_Eor_Employee_Id_State_SSN' AND object_id = OBJECT_ID('[zz_tables].[Local_Stats]'))
				CREATE INDEX IX_Local_Stats_Eor_Employee_Id_State_SSN ON [zz_tables].[Local_Stats]  (Eor_Employee_Id, State, SSN);
        END
      ELSE
        BEGIN
			PRINT 'CREATE TABLE [zz_tables].[Local_Stats]';
            CREATE TABLE [zz_tables].[Local_Stats]
              (
                 [eor_id]                 [BIGINT] NOT NULL DEFAULT (0),
                 [mastertax_eor]          [VARCHAR](10) NOT NULL DEFAULT (''),
                 [state]                  [VARCHAR](2) NOT NULL DEFAULT (''),
                 [mastertax_code]         [VARCHAR](30) NULL,
                 [pay_year]               [INT] NULL DEFAULT (NULL),
                 [eor_employee_id]        [BIGINT] NOT NULL DEFAULT (0),
                 [ssn]                    [VARCHAR](10) NOT NULL DEFAULT (''),
                 [month_1]                [INT] NOT NULL DEFAULT (0),
                 [month_2]                [INT] NOT NULL DEFAULT (0),
                 [month_3]                [INT] NOT NULL DEFAULT (0),
                 [month_4]                [INT] NOT NULL DEFAULT (0),
                 [month_5]                [INT] NOT NULL DEFAULT (0),
                 [month_6]                [INT] NOT NULL DEFAULT (0),
                 [month_7]                [INT] NOT NULL DEFAULT (0),
                 [month_8]                [INT] NOT NULL DEFAULT (0),
                 [month_9]                [INT] NOT NULL DEFAULT (0),
                 [month_10]               [INT] NOT NULL DEFAULT (0),
                 [month_11]               [INT] NOT NULL DEFAULT (0),
                 [month_12]               [INT] NOT NULL DEFAULT (0),
                 [month_1_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_2_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_3_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_4_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_5_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_6_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_7_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_8_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_9_day_12]         [INT] NOT NULL DEFAULT (0),
                 [month_10_day_12]        [INT] NOT NULL DEFAULT (0),
                 [month_11_day_12]        [INT] NOT NULL DEFAULT (0),
                 [month_12_day_12]        [INT] NOT NULL DEFAULT (0),
                 [month_1_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_2_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_3_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_4_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_5_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_6_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_7_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_8_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_9_hours]          [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_10_hours]         [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_11_hours]         [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_12_hours]         [DECIMAL](9, 2) NOT NULL DEFAULT (0.00),
                 [month_1_days]           [INT] NOT NULL DEFAULT (0),
                 [month_2_days]           [INT] NOT NULL DEFAULT (0),
                 [month_3_days]           [INT] NOT NULL DEFAULT (0),
                 [month_4_days]           [INT] NOT NULL DEFAULT (0),
                 [month_5_days]           [INT] NOT NULL DEFAULT (0),
                 [month_6_days]           [INT] NOT NULL DEFAULT (0),
                 [month_7_days]           [INT] NOT NULL DEFAULT (0),
                 [month_8_days]           [INT] NOT NULL DEFAULT (0),
                 [month_9_days]           [INT] NOT NULL DEFAULT (0),
                 [month_10_days]          [INT] NOT NULL DEFAULT (0),
                 [month_11_days]          [INT] NOT NULL DEFAULT (0),
                 [month_12_days]          [INT] NOT NULL DEFAULT (0),
                 [month_1_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_2_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_3_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_4_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_5_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_6_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_7_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_8_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_9_gross_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_10_gross_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_11_gross_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_12_gross_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_1_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_2_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_3_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_4_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_5_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_6_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_7_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_8_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_9_taxable_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_10_taxable_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_11_taxable_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [month_12_taxable_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00)
              )
            ON [PRIMARY];
			CREATE INDEX IX_Local_Stats_Eor_Id_Mastertax_Eor ON [zz_tables].[Local_Stats]  (Eor_Id, Mastertax_Eor);
			CREATE INDEX IX_Local_Stats_Eor_Employee_Id_State_SSN ON [zz_tables].[Local_Stats]  (Eor_Employee_Id, State, SSN);
        END

      /* table for step #5: sui wages */
      IF EXISTS(SELECT 1
                FROM   Information_schema.Tables
                WHERE  table_schema = 'zz_tables'
                       AND table_name = 'Sui_Wages')
        BEGIN
			PRINT 'DELETE FROM [zz_tables].[Sui_Wages]';
            DELETE FROM [zz_tables].[Sui_Wages];
			IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'zz_tables' AND TABLE_NAME = 'Sui_Wages' AND COLUMN_NAME = 'ideor')
				EXEC sp_rename 'zz_tables.Sui_Wages.ideor', 'eor_id', 'COLUMN';
			IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'zz_tables' AND TABLE_NAME = 'Sui_Wages' AND COLUMN_NAME = 'ideor_employee')
				EXEC sp_rename 'zz_tables.Sui_Wages.ideor_employee', 'eor_employee_id', 'COLUMN';
			IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_Sui_Wages_Eor_Id_Mastertax_Eor' AND object_id = OBJECT_ID('[zz_tables].[Sui_Wages]'))
				CREATE INDEX IX_Sui_Wages_Eor_Id_Mastertax_Eor ON [zz_tables].[Sui_Wages]  (Eor_Id, Mastertax_Eor);
			IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_Sui_Wages_Eor_Employee_Id_State_SSN' AND object_id = OBJECT_ID('[zz_tables].[Sui_Wages]'))
				CREATE INDEX IX_Sui_Wages_Eor_Employee_Id_State_SSN ON [zz_tables].[Sui_Wages]  (Eor_Employee_Id, State, SSN);
        END
      ELSE
        BEGIN
			PRINT 'CREATE TABLE [zz_tables].[Sui_Wages]';
            CREATE TABLE [zz_tables].[Sui_Wages]
              (
                 [eor_id]                  [BIGINT] NOT NULL DEFAULT (0),
                 [mastertax_eor]           [VARCHAR](10) NOT NULL DEFAULT (''),
                 [eor_employee_id]         [BIGINT] NOT NULL DEFAULT (0),
                 [state]                   [CHAR](2) NOT NULL DEFAULT (''),
                 [pay_year]                [INT] NULL,
                 [ssn]                     [VARCHAR](10) NOT NULL DEFAULT (''),
                 [qtr_1_gross_sui_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_1_taxable_sui_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_1_suta_tax]          [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_1_gross_sit_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_1_taxable_sit_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_1_sit_tax]           [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_1_gross_wc_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_1_taxable_wc_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_1_wc_tax]            [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_2_gross_sui_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_2_taxable_sui_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_2_suta_tax]          [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_2_gross_sit_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_2_taxable_sit_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_2_sit_tax]           [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_2_gross_wc_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_2_taxable_wc_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_2_wc_tax]            [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_3_gross_sui_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_3_taxable_sui_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_3_suta_tax]          [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_3_gross_sit_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_3_taxable_sit_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_3_sit_tax]           [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_3_gross_wc_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_3_taxable_wc_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_3_wc_tax]            [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_4_gross_sui_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_4_taxable_sui_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_4_suta_tax]          [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_4_gross_sit_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_4_taxable_sit_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_4_sit_tax]           [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_4_gross_wc_wages]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_4_taxable_wc_wages]  [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [qtr_4_wc_tax]            [DECIMAL](18, 2) NOT NULL DEFAULT (0.00)
              )
            ON [PRIMARY];
			CREATE INDEX IX_Sui_Wages_Eor_Id_Mastertax_Eor ON [zz_tables].[Sui_Wages]  (Eor_Id, Mastertax_Eor);
			CREATE INDEX IX_Sui_Wages_Eor_Employee_Id_State_SSN ON [zz_tables].[Sui_Wages]  (Eor_Employee_Id, State, SSN);
        END

      /* table for step #6: YTD sui wage information */
      IF EXISTS(SELECT 1
                FROM   Information_schema.Tables
                WHERE  table_schema = 'zz_tables'
                       AND table_name = 'Sui_Wages_Ytd')
        BEGIN
			PRINT 'DELETE FROM [zz_tables].[Sui_Wages_Ytd]';
            DELETE FROM [zz_tables].[Sui_Wages_Ytd];
			IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'zz_tables' AND TABLE_NAME = 'Sui_Wages_Ytd' AND COLUMN_NAME = 'ideor')
				EXEC sp_rename 'zz_tables.Sui_Wages_Ytd.ideor', 'eor_id', 'COLUMN';
			IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'zz_tables' AND TABLE_NAME = 'Sui_Wages_Ytd' AND COLUMN_NAME = 'ideor_employee')
				EXEC sp_rename 'zz_tables.Sui_Wages_Ytd.ideor_employee', 'eor_employee_id', 'COLUMN';
			IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_Sui_Wages_Ytd_Eor_Id_Mastertax_Eor' AND object_id = OBJECT_ID('[zz_tables].[Sui_Wages_Ytd]'))
				CREATE INDEX IX_Sui_Wages_Ytd_Eor_Id_Mastertax_Eor ON [zz_tables].[Sui_Wages_Ytd]  (Eor_Id, Mastertax_Eor);
			IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_Sui_Wages_Ytd_Eor_Employee_Id_State_SSN' AND object_id = OBJECT_ID('[zz_tables].[Sui_Wages_Ytd]'))
				CREATE INDEX IX_Sui_Wages_Ytd_Eor_Employee_Id_State_SSN ON [zz_tables].[Sui_Wages_Ytd]  (Eor_Employee_Id, State, SSN);
        END
      ELSE
        BEGIN
			PRINT 'CREATE TABLE [zz_tables].[Sui_Wages_Ytd]';
            CREATE TABLE [zz_tables].[Sui_Wages_Ytd]
              (
                 [eor_id]                [BIGINT] NOT NULL DEFAULT (0),
                 [mastertax_eor]         [VARCHAR](10) NOT NULL DEFAULT (''),
                 [eor_employee_id]       [BIGINT] NOT NULL DEFAULT (0),
                 [state]                 [CHAR](2) NOT NULL DEFAULT (''),
                 [pay_year]              [INT] NULL,
                 [ssn]                   [VARCHAR](10) NOT NULL DEFAULT (''),
                 [ytd_gross_sui_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [ytd_taxable_sui_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [ytd_suta_tax]          [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [ytd_gross_sit_wages]   [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [ytd_taxable_sit_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [ytd_sit_tax]           [DECIMAL](18, 2) NOT NULL DEFAULT (0.00)
              )
            ON [PRIMARY];
			CREATE INDEX IX_Sui_Wages_Ytd_Eor_Id_Mastertax_Eor ON [zz_tables].[Sui_Wages_Ytd]  (Eor_Id, Mastertax_Eor);
			CREATE INDEX IX_Sui_Wages_Ytd_Eor_Employee_Id_State_SSN ON [zz_tables].[Sui_Wages_Ytd]  (Eor_Employee_Id, State, SSN);
        END

      /* table for step #7: NY 4th quarter wage earnings */
      IF EXISTS(SELECT 1
                FROM   Information_schema.Tables
                WHERE  table_schema = 'zz_tables'
                       AND table_name = 'ny_sui_wages_ytd')
        BEGIN
			PRINT 'DELETE FROM [zz_tables].[Ny_Sui_Wages_Ytd]';
            DELETE FROM [zz_tables].[Ny_Sui_Wages_Ytd];
			IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'zz_tables' AND TABLE_NAME = 'Ny_Sui_Wages_Ytd' AND COLUMN_NAME = 'ideor')
				EXEC sp_rename 'zz_tables.Ny_Sui_Wages_Ytd.ideor', 'eor_id', 'COLUMN';
			IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'zz_tables' AND TABLE_NAME = 'Ny_Sui_Wages_Ytd' AND COLUMN_NAME = 'ideor_employee')
				EXEC sp_rename 'zz_tables.Ny_Sui_Wages_Ytd.ideor_employee', 'eor_employee_id', 'COLUMN';
			IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_Ny_Sui_Wages_Ytd_Eor_Id_Mastertax_Eor' AND object_id = OBJECT_ID('[zz_tables].[Ny_Sui_Wages_Ytd]'))
				CREATE INDEX IX_Ny_Sui_Wages_Ytd_Eor_Id_Mastertax_Eor ON [zz_tables].[Ny_Sui_Wages_Ytd]  (Eor_Id, Mastertax_Eor);
			IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_Ny_Sui_Wages_Ytd_Eor_Employee_Id_State_SSN' AND object_id = OBJECT_ID('[zz_tables].[Ny_Sui_Wages_Ytd]'))
				CREATE INDEX IX_Ny_Sui_Wages_Ytd_Eor_Employee_Id_State_SSN ON [zz_tables].[Ny_Sui_Wages_Ytd]  (Eor_Employee_Id, State, SSN);

        END
      ELSE
        BEGIN
			PRINT 'CREATE TABLE [zz_tables].[Ny_Sui_Wages_Ytd]';
            CREATE TABLE [zz_tables].[Ny_Sui_Wages_Ytd]
              (
                 [eor_id]            [BIGINT] NOT NULL DEFAULT (0),
                 [mastertax_eor]     [VARCHAR](10) NOT NULL DEFAULT (''),
                 [eor_employee_id]   [BIGINT] NOT NULL DEFAULT (0),
                 [state]             [CHAR](2) NOT NULL DEFAULT (''),
                 [pay_year]          [INT] NULL,
                 [ssn]               [VARCHAR](10) NOT NULL DEFAULT (''),
                 [ytd_federal_wages] [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [ytd_ny_sit_tax]    [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [ytd_nyc_tax]       [DECIMAL](18, 2) NOT NULL DEFAULT (0.00),
                 [ytd_yon_tax]       [DECIMAL](18, 2) NOT NULL DEFAULT (0.00)
              )
            ON [PRIMARY];
			CREATE INDEX IX_Ny_Sui_Wages_Ytd_Eor_Id_Mastertax_Eor ON [zz_tables].[Ny_Sui_Wages_Ytd]  (Eor_Id, Mastertax_Eor);
			CREATE INDEX IX_Ny_Sui_Wages_Ytd_Eor_Employee_Id_State_SSN ON [zz_tables].[Ny_Sui_Wages_Ytd]  (Eor_Employee_Id, State, SSN);
        END

      /* table for step #8: SUI employee name and address information for EE's with SUI wages*/
      IF EXISTS(SELECT 1
                FROM   Information_schema.Tables
                WHERE  table_schema = 'zz_tables'
                       AND table_name = 'sui_600')
        BEGIN
			PRINT 'DELETE FROM [zz_tables].[Sui_600]';
            DELETE FROM [zz_tables].[Sui_600]; 
			IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'zz_tables' AND TABLE_NAME = 'Sui_600' AND COLUMN_NAME = 'ideor')
				EXEC sp_rename 'zz_tables.Sui_600.ideor', 'eor_id', 'COLUMN';
			IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'zz_tables' AND TABLE_NAME = 'Sui_600' AND COLUMN_NAME = 'ideor_employee')
				EXEC sp_rename 'zz_tables.Sui_600.ideor_employee', 'eor_employee_id', 'COLUMN';
			IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'zz_tables' AND TABLE_NAME = 'Sui_600' AND COLUMN_NAME = 'idemployee_type')
				EXEC sp_rename 'zz_tables.Sui_600.idemployee_type', 'employee_type_id', 'COLUMN';
			IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_Sui_600_Eor_Id_Mastertax_Eor' AND object_id = OBJECT_ID('[zz_tables].[Sui_600]'))
				CREATE INDEX IX_Sui_600_Eor_Id_Mastertax_Eor ON [zz_tables].[Sui_600]  (Eor_Id, Mastertax_Eor);
			IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_Sui_600_Eor_Employee_Id_State_SSN' AND object_id = OBJECT_ID('[zz_tables].[Sui_600]'))
				CREATE INDEX IX_Sui_600_Eor_Employee_Id_State_SSN ON [zz_tables].[Sui_600]  (Eor_Employee_Id, State, SSN);
        END
      ELSE
        BEGIN
			PRINT 'CREATE TABLE [zz_tables].[Sui_600]';
            CREATE TABLE [zz_tables].[Sui_600]
              (
                 [eor_id]          [BIGINT] NULL  DEFAULT (0),
                 [mastertax_eor]   [VARCHAR](10) NULL  DEFAULT (''),
                 [eor_employee_id] [BIGINT] NULL DEFAULT (0),
                 [last_name]       [VARCHAR](45) NULL  DEFAULT (''),
                 [first_name]      [VARCHAR](45) NULL DEFAULT (''),
                 [middle_initial]  [VARCHAR](2) NULL DEFAULT (''),
                 [ssn]             [VARCHAR](10) NULL DEFAULT (''),
                 [hire_date]       [DATE] NULL,
                 [term_date]       [DATE] NULL,
                 [gender]          [CHAR](1) NULL DEFAULT (''),
                 [employee_type_id] [BIGINT] NULL,
                 [addresstype]     [VARCHAR](2) NULL DEFAULT (''),
                 [address1]        [VARCHAR](50) NULL DEFAULT (''),
                 [address2]        [VARCHAR](50) NULL DEFAULT (''),
                 [city]            [VARCHAR](50) NULL DEFAULT (''),
                 [state]           [VARCHAR](2) NULL DEFAULT (''),
                 [zip]             [VARCHAR](10) NULL DEFAULT (''),
                 [country]         [VARCHAR](20) NULL DEFAULT ('')
              )
            ON [PRIMARY];
			CREATE INDEX IX_Sui_600_Eor_Id_Mastertax_Eor ON [zz_tables].[Sui_600]  (Eor_Id, Mastertax_Eor);
			CREATE INDEX IX_Sui_600_Eor_Employee_Id_State_SSN ON [zz_tables].[Sui_600]  (Eor_Employee_Id, State, SSN);
        END

      /* table for step #9: employee sui and sit wage information */
      IF EXISTS(SELECT 1
                FROM   Information_schema.Tables
                WHERE  table_schema = 'zz_tables'
                       AND table_name = 'sui_601')
        BEGIN
			PRINT 'DELETE FROM [zz_tables].[Sui_601]';
            DELETE FROM [zz_tables].[Sui_601]; 
			IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'zz_tables' AND TABLE_NAME = 'Sui_601' AND COLUMN_NAME = 'ideor')
				EXEC sp_rename 'zz_tables.Sui_601.ideor', 'eor_id', 'COLUMN';
			IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'zz_tables' AND TABLE_NAME = 'Sui_601' AND COLUMN_NAME = 'ideor_employee')
				EXEC sp_rename 'zz_tables.Sui_601.ideor_employee', 'eor_employee_id', 'COLUMN';
			IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_Sui_601_Eor_Id_Mastertax_Eor' AND object_id = OBJECT_ID('[zz_tables].[Sui_601]'))
				CREATE INDEX IX_Sui_601_Eor_Id_Mastertax_Eor ON [zz_tables].[Sui_601]  (Eor_Id, Mastertax_Eor);
			IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_Sui_601_Eor_Employee_Id_State_SSN' AND object_id = OBJECT_ID('[zz_tables].[Sui_601]'))
				CREATE INDEX IX_Sui_601_Eor_Employee_Id_State_SSN ON [zz_tables].[Sui_601]  (Eor_Employee_Id, State, SSN);
        END
      ELSE
        BEGIN
			PRINT 'CREATE TABLE [zz_tables].[Sui_601]';
            CREATE TABLE [zz_tables].[Sui_601]
              (
                 [eor_id]                 [BIGINT] NOT NULL CONSTRAINT DF_Sui_601_eor_id DEFAULT (0),
                 [mastertax_eor]          [VARCHAR](10) NOT NULL CONSTRAINT DF_Sui_601_mastertax_eor DEFAULT (''),
                 [eor_employee_id]        [BIGINT] NOT NULL CONSTRAINT DF_Sui_601_eor_employee_id DEFAULT (0),
                 [ssn]                    [VARCHAR](10) NOT NULL CONSTRAINT DF_Sui_601_ssn DEFAULT (''),
                 [state]                  [CHAR](2) NOT NULL  CONSTRAINT DF_Sui_601_state DEFAULT (''),
                 [pay_year]               [INT] NULL,
                 [suta_taxable_wages]     [DECIMAL](18, 2) NOT NULL  CONSTRAINT DF_sui_601_suta_taxable_wages DEFAULT (0.00),
                 [suta_calculated_on]     [DECIMAL](18, 2) NOT NULL CONSTRAINT DF_sui_601_suta_calculated_on DEFAULT (0.00),
                 [sit_calculated_on]      [DECIMAL](18, 2) NOT NULL CONSTRAINT DF_sui_601_sit_calculated_on DEFAULT (0.00),
                 [sit_tax]                [DECIMAL](18, 2) NOT NULL CONSTRAINT DF_sui_601_sit_tax DEFAULT (0.00),
                 [wc_tax]                 [DECIMAL](18, 2) NOT NULL CONSTRAINT DF_sui_601_wc_tax DEFAULT (0.00),
                 [ytd_suta_taxable_wages] [DECIMAL](18, 2) NOT NULL CONSTRAINT DF_sui_601_ytd_suta_taxable_wages DEFAULT (0.00),
                 [ytd_suta_calculated_on] [DECIMAL](18, 2) NOT NULL CONSTRAINT DF_sui_601_ytd_suta_calculated_on DEFAULT (0.00),
                 [ytd_sit_calculated_on]  [DECIMAL](18, 2) NOT NULL CONSTRAINT DF_sui_601_ytd_sit_calculated_on DEFAULT (0.00),
                 [ytd_sit_tax]            [DECIMAL](18, 2) NOT NULL CONSTRAINT DF_sui_601_ytd_sit_tax DEFAULT (0.00),
                 [mastertax_code]         [VARCHAR](30) NULL,
                 [actual_work_hours]      [DECIMAL](9, 2) NOT NULL CONSTRAINT DF_sui_601_actual_work_hours DEFAULT (0.00),
                 [work_days]              [INT] NOT NULL CONSTRAINT DF_sui_601_work_days DEFAULT (0),
                 [month_10]               [INT] NOT NULL CONSTRAINT DF_sui_601_month_10 DEFAULT (0),
                 [month_11]               [INT] NOT NULL CONSTRAINT DF_sui_601_month_11 DEFAULT (0),
                 [month_12]               [INT] NOT NULL CONSTRAINT DF_sui_601_month_12 DEFAULT (0),
                 [federal_wages]          [DECIMAL](18, 2) NOT NULL CONSTRAINT DF_sui_601_federal_wages DEFAULT (0.00),
                 [ny_taxes]               [DECIMAL](18, 2) NOT NULL CONSTRAINT DF_sui_601_ny_taxes DEFAULT (0.00),
                 [month_1]                [INT] NOT NULL CONSTRAINT DF_sui_601_month_1 DEFAULT (0),
                 [month_2]                [INT] NOT NULL CONSTRAINT DF_sui_601_month_2 DEFAULT (0),
                 [month_3]                [INT] NOT NULL CONSTRAINT DF_sui_601_month_3 DEFAULT (0),
                 [month_4]                [INT] NOT NULL CONSTRAINT DF_sui_601_month_4 DEFAULT (0),
                 [month_5]                [INT] NOT NULL CONSTRAINT DF_sui_601_month_5 DEFAULT (0),
                 [month_6]                [INT] NOT NULL CONSTRAINT DF_sui_601_month_6 DEFAULT (0),
                 [month_7]                [INT] NOT NULL CONSTRAINT DF_sui_601_month_7 DEFAULT (0),
                 [month_8]                [INT] NOT NULL CONSTRAINT DF_sui_601_month_8 DEFAULT (0),
                 [month_9]                [INT] NOT NULL CONSTRAINT DF_sui_601_month_9 DEFAULT (0),
                 [job_title]              [VARCHAR](50) NULL,
                 [soc_code]               [VARCHAR](10) NULL,
                 [regular_pay_rate]       [DECIMAL](18, 2) NULL DEFAULT (0.00),
                 [hourly_pay_rate]        [DECIMAL](18, 2) NULL DEFAULT (0.00),
                 [psd_code]               [VARCHAR](10) NULL,
                 [qtr_income_tax]         [DECIMAL](18, 2) NULL DEFAULT (0.00),
                 [qtr_taxable_wages]      [DECIMAL](18, 2) NULL DEFAULT (0.00),
                 [occupation_code]        [VARCHAR](25) NULL,
                 [wc_fee_due]             [DECIMAL](18, 2) NULL DEFAULT (0.00),
                 [employee_tips]          [DECIMAL](18, 2) NULL DEFAULT (0.00),
                 [other_wages]            [DECIMAL](18, 2) NULL DEFAULT (0.00)
              )
            ON [PRIMARY];
			CREATE INDEX IX_Sui_601_Eor_Id_Mastertax_Eor ON [zz_tables].[Sui_601]  (Eor_Id, Mastertax_Eor);
			CREATE INDEX IX_Sui_601_Eor_Employee_Id_State_SSN ON [zz_tables].[Sui_601]  (Eor_Employee_Id, State, SSN);
        END
		SET Ansi_nulls OFF
		SET QUOTED_IDENTIFIER ON;
		SET Ansi_padding OFF
  END 

GO