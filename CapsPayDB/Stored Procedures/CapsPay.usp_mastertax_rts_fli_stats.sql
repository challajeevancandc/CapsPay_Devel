
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_mastertax_rts_fli_stats] (@P_Quarter_Start_Date DATETIME,
                                                       @P_Quarter_End_Date   DATETIME,
                                                       @P_E_Mail_List        VARCHAR(Max),
                                                       @P_User_Id            BIGINT)
AS
BEGIN

-- use caps_pay_payroll_dev_redesign
-- use Caps_Pay_Payroll_Prod
-- select * from [##fli_Stats]
/*
PFL:  CT, MA, WA
MasterTax RTS file update for new/revised tax code details.
MasterTax RTS - quarterly import file
-updates based on MasterTax RTS spec v42, revised 2022-04-05
-601 record: CT-PFML
-601 record: IL-SWT
-601 record: ME-SWT
-601 record: MA-PFML
-601 record: OR-STT
-601 record: WA-PFML
--
CT-PFML pgs 110-111 in RTS spec: 501 record does not exist in current RTS, modify 601 record
500MTRTSV42 CT0000-040 232352 0050000000000011160+0000000011160+0000002232070+0000002232070+0000002984605+0000002984605+
501MTRTSV42 CT0000-040 0000000000000+0000000000000+0000000000000+0000000000000+0000000000000+0000000000000+
601MTRTSV42 CT0000-040 1 123679858YN135200000000009000+0000002000000+0000002000000+ 00000YYY
--
IL-SWT pg 112 in RTS spec: 601 record does not exist in current RTS
500MTRTSV42 IL0000-001 32-9878988 0000000000004615700+0000004615700+0000039068300+0000039068300+0000000000000+0000000000000+
501MTRTSV42 IL0000-001 0000000000000+0000000000000+0000000000000+0000000000000+0000000000000+0000000000000+
601MTRTSV42 IL0000-001 1 101846566NN135200000039068300+0000004615700+ 00000YYY
--
ME-SWT pg 113 in RTS spec: modify 601 record
No sample RTS lines
--
MA-PFML pgs 114-115 in RTS spec: 501 record does not exist in current RTS, modify 601 record
500MTRTSV42 MA0000-014 PFM45698732145 0000000000000000000+0000000000000+0000005500000+0000005500000+0000051900000+0000051900000+
501MTRTSV42 MA0000-014 0000000000000+0000000000000+0000000000000+0000000000000+0000000000000+0000000000000+
601MTRTSV42 MA0000-014 1 101846566YN135200000051000000+0000004700000+NY0000005100000+060040 00000YYY
--
OR-STT pg 116 in RTS spec: modify 601 record
No sample RTS lines
--
WA-PFML pgs 119-120 in RTS spec: 501 record does not exist in current RTS, modify 601 record
500MTRTSV42 WA0000-014 C989700588 0000000000000000000+0000000000000+0000000000000+0000000000000+0000231376289+0000231376289+
501MTRTSV42 WA0000-014 0000000000000+0000000000000+0000000000000+0000000000000+0000000000000+0000000000000+
601MTRTSV42 WA0000-014 1 101846566NN135200000231376289+0000079086719+ 00000YYY
--
END



MasterTax RTS file update for new/revised tax code details.
MasterTax RTS - quarterly import file
-updates based on MasterTax RTS spec v42, revised 2022-04-05
-601 record: CT-PFML
-601 record: IL-SWT
-601 record: ME-SWT
-601 record: MA-PFML
-601 record: OR-STT
-601 record: WA-PFML
--
CT-PFML pgs 110-111 in RTS spec: 501 record does not exist in current RTS, modify 601 record
501MTRTSV42 CT0000-040 0000000000000+0000000000000+0000000000000+0000000000000+0000000000000+0000000000000+
--
IL-SWT pg 112 in RTS spec: 601 record does not exist in current RTS
501MTRTSV42 IL0000-001 0000000000000+0000000000000+0000000000000+0000000000000+0000000000000+0000000000000+
--
ME-SWT pg 113 in RTS spec: modify 601 record
No sample RTS lines
--
MA-PFML pgs 114-115 in RTS spec: 501 record does not exist in current RTS, modify 601 record
501MTRTSV42 MA0000-014 0000000000000+0000000000000+0000000000000+0000000000000+0000000000000+0000000000000+
--
WA-PFML pgs 119-120 in RTS spec: 501 record does not exist in current RTS, modify 601 record
501MTRTSV42 WA0000-014 0000000000000+0000000000000+0000000000000+0000000000000+0000000000000+0000000000000+

13208, 13200, 13202, 13201, 13195, 13196
SELECT distinct mastertax_code FROM  [##fli_Stats] order by mastertax_code
select tax_type_id, tax_type, mastertax_code, state from capspay.pr_tax_type where is_deleted = 0 and (tax_type like '%fli-%' or tax_type like '%stt%')
select tax_type_id, tax_type, DESCRIPTION, mastertax_code, state from capspay.pr_tax_type where is_deleted = 0 and state = 'OR'
select count(*), tax_type from capspay.ps_eor_tax (nolock)
where is_deleted = 0 and tax_type_id in (
13280,
13279,
13278,
13277)
group by tax_type


SELECT * FROM [##fli_Stats]
*/

			IF OBJECT_ID('tempdb..##fli_Stats') IS NOT NULL
				BEGIN
					PRINT 'TABLE EXISTS [##fli_Stats], truncating table [##fli_Stats]';
					truncate table [##fli_Stats]
					SELECT distinct mastertax_code FROM  [##fli_Stats] order by mastertax_code
				END
			ELSE
			BEGIN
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
				CREATE INDEX IX_fli_Stats_Eor_Employee_Id_State_SSN ON [##fli_Stats] (Eor_Employee_Id, State, SSN, mastertax_code);
			END
			IF OBJECT_ID('tempdb..##rec_501_fli') IS NOT NULL
				PRINT 'TABLE EXISTS [##rec_501_fli]';
			ELSE
			BEGIN
			    PRINT 'CREATE TABLE [##rec_501_fli]';
			    DROP TABLE IF EXISTS [##rec_501_fli]
                CREATE TABLE [##rec_501_fli]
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
			    CREATE INDEX IX_rec_501_fli_Eor_Id_Mastertax_Eor ON [##rec_501_fli] (Eor_Id, Mastertax_Eor, mastertax_code);
			    CREATE INDEX IX_rec_501_fli_Employee_Id_State_SSN ON [##rec_501_fli] (Eor_Employee_Id, State, SSN, mastertax_code);
		    END

--SET QUOTED_IDENTIFIER ON
--GO
--SET ANSI_NULLS ON
--GO
-- create PROCEDURE ##usp_mastertax_rts_fli_stats (
--DECLARE
--@P_Quarter_Start_Date DATETIME='2023-01-01',
--                                                       @P_Quarter_End_Date   DATETIME='2023-03-31',
--                                                       @P_E_Mail_List        VARCHAR(Max)='dwayne.bilka@castandcrew.com',
--                                                       @P_User_Id            BIGINT=707
----													   )
--AS
--  BEGIN
  /* step #2 */
  /* FLI stats */
  /*
exec ##usp_mastertax_rts_fli_stats '2023-01-01', '2023-03-31', 'dwayne.bilka@castandcrew.com', 707;


  */
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE
        @Month1_Start  DATETIME,
        @Month1_End    DATETIME,
        @Month1_Day_7  DATETIME,
        @Month1_Day_17 DATETIME;
      DECLARE
        @Month2_Start  DATETIME,
        @Month2_End    DATETIME,
        @Month2_Day_7  DATETIME,
        @Month2_Day_17 DATETIME;
      DECLARE
        @Month3_Start  DATETIME,
        @Month3_End    DATETIME,
        @Month3_Day_7  DATETIME,
        @Month3_Day_17 DATETIME;
      DECLARE
        @Month1 SMALLINT,
        @Month2 SMALLINT,
        @Month3 SMALLINT;
      DECLARE
        @Eor        SMALLINT,
        @Mastercode VARCHAR(20),
        @Work_State VARCHAR(2);
      DECLARE
        @Taxsubtype    VARCHAR(50),
        @Which_Quarter INT,
        @Pay_Year      CHAR(4);

      /* ---------------[ begin: set these variables ]------------------- */
      SET @Month1_Start = @P_Quarter_Start_Date
      SET @Eor = NULL; -- SET TO NULL to run both Caps and PALLC at the same time
      SET @Work_State = NULL; -- SET TO 'IL' when running Illinois monthly

      /* ---------------[ end ]------------------- */
      SELECT @Mastercode = mastertax_code
      FROM   [CapsPay].Aa_Eor (Nolock)
      WHERE  eor_id = @Eor;

      -- SET @Taxsubtype = 'ER_SUTA-000';
	  /*
	   select tax_type_id, mastertax_code, tax_type, description, symmetry_id, is_employer, is_fed, is_state, is_local, is_symmetry from capspay.pr_tax_type where is_deleted = 0 and tax_type like '%fli-%' order by state
	   select tax_type_id, mastertax_code, tax_type, description, symmetry_id, is_employer, is_fed, is_state, is_local, is_symmetry from capspay.pr_tax_type where is_deleted = 0 and MASTERTAX_CODE like '%fli%' order by state
	   */
	  SET @Taxsubtype = '%FLI-%';
      SET @Which_Quarter = DATEPART(Quarter, @Month1_Start);
      SET @Pay_Year = CONVERT(CHAR(4), DATEPART(Year, @Month1_Start));
      SET @Month1_Day_7 = DATEADD(Day, 6, @Month1_Start);
      SET @Month1_Day_17 = DATEADD(Day, 16, @Month1_Start);
      SET @Month1_End = DATEADD(M, 1, @Month1_Start);
      SET @Month1_End = DATEADD(Ms, -10, @Month1_End);
      SET @Month1 = MONTH(@Month1_Start);
      SET @Month2_Start = DATEADD(M, 1, @Month1_Start);
      SET @Month2_Day_7 = DATEADD(Day, 6, @Month2_Start);
      SET @Month2_Day_17 = DATEADD(Day, 16, @Month2_Start);
      SET @Month2_End = DATEADD(M, 1, @Month1_End);
      SET @Month2_End = DATEADD(Ms, -10, @Month2_End);
      SET @Month2 = MONTH(@Month2_Start);
      SET @Month3_Start = DATEADD(M, 2, @Month1_Start);
      SET @Month3_Day_7 = DATEADD(Day, 6, @Month3_Start);
      SET @Month3_Day_17 = DATEADD(Day, 16, @Month3_Start);
      SET @Month3_End = DATEADD(M, 2, @Month1_End);
      SET @Month3_End = DATEADD(Ms, -10, @Month3_End);
      SET @Month3 = MONTH(@Month3_Start);


	  print concat('month 1: from ', @Month1_start, ' to ', @Month1_end);
	  print concat('month 2: from ', @Month2_start, ' to ', @Month2_end);
	  print concat('month 2: from ', @Month3_start, ' to ', @Month3_end);


      IF OBJECT_ID('tempdb..#zz_month1') IS NOT NULL
        DROP TABLE #zz_month1

      IF OBJECT_ID('tempdb..#zz_month2') IS NOT NULL
        DROP TABLE #zz_month2

      IF OBJECT_ID('tempdb..#zz_month3') IS NOT NULL
        DROP TABLE #zz_month3

      IF OBJECT_ID('tempdb..#zz_month1_final') IS NOT NULL
        DROP TABLE #zz_month1_final

      IF OBJECT_ID('tempdb..#zz_month2_final') IS NOT NULL
        DROP TABLE #zz_month2_final

      IF OBJECT_ID('tempdb..#zz_month3_final') IS NOT NULL
        DROP TABLE #zz_month3_final

      IF OBJECT_ID('tempdb..#zz_employee_list') IS NOT NULL
        DROP TABLE #zz_employee_list

      IF OBJECT_ID('tempdb..#allemps') IS NOT NULL
        DROP TABLE #allemps

      IF OBJECT_ID('tempdb..#suta_data') IS NOT NULL
        DROP TABLE #suta_data

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#wc_data') IS NOT NULL
        DROP TABLE #wc_data

      IF OBJECT_ID('tempdb..#sit_data') IS NOT NULL
        DROP TABLE #sit_data

      IF OBJECT_ID('tempdb..#sui_stats') IS NOT NULL
        DROP TABLE #sui_stats;

      CREATE TABLE #zz_month1
        (
           eor_id            BIGINT,
           eor_employee_id   BIGINT,
           timecard_type     VARCHAR(5),
           state             VARCHAR(2),
           work_days         INT,
           actual_work_hours DECIMAL(20, 2),
           work_7_to_17      INT,
		   mastertax_code   VARCHAR(30) NULL,
		   gross_wages		DECIMAL(20, 2)
        );

      CREATE TABLE #zz_month2
        (
           eor_id            BIGINT,
           eor_employee_id   BIGINT,
           timecard_type     VARCHAR(5),
           state             VARCHAR(2),
           work_days         INT,
           actual_work_hours DECIMAL(20, 2),
           work_7_to_17      INT,
		   mastertax_code   VARCHAR(30) NULL,
		   gross_wages		DECIMAL(20, 2)
        );

      CREATE TABLE #zz_month3
        (
           eor_id            BIGINT,
           eor_employee_id   BIGINT,
           timecard_type     VARCHAR(5),
           state             VARCHAR(2),
           work_days         INT,
           actual_work_hours DECIMAL(20, 2),
           work_7_to_17      INT,
		   mastertax_code   VARCHAR(30) NULL,
		   gross_wages		DECIMAL(20, 2)
        );

      CREATE TABLE #zz_month1_final
        (
           eor_id            BIGINT,
           eor_employee_id   BIGINT,
           state             VARCHAR(2),
           work_days         INT,
           actual_work_hours DECIMAL(20, 2),
           work_7_to_17      INT,
		   mastertax_code   VARCHAR(30) NULL,
		   gross_wages		DECIMAL(20, 2)
        );
		-- drop table if exists #zz_month2_final
      CREATE TABLE #zz_month2_final
        (
           eor_id            BIGINT,
           eor_employee_id   BIGINT,
           state             VARCHAR(2),
           work_days         INT,
           actual_work_hours DECIMAL(20, 2),
           work_7_to_17      INT,
		   mastertax_code   VARCHAR(30) NULL,
		   gross_wages		DECIMAL(20, 2)
        );

      CREATE TABLE #zz_month3_final
        (
           eor_id            BIGINT,
           eor_employee_id   BIGINT,
           state             VARCHAR(2),
           work_days         INT,
           actual_work_hours DECIMAL(20, 2),
           work_7_to_17      INT,
		   mastertax_code   VARCHAR(30) NULL,
		   gross_wages		DECIMAL(20, 2)
        );

      CREATE TABLE #zz_employee_list
        (
           eor_employee_id BIGINT
        );

      CREATE TABLE #sui_stats
        (
           eor_id          BIGINT,
           mastertax_eor   VARCHAR(10),
           eor_employee_id BIGINT,
           ssn             VARCHAR(10),
           state           VARCHAR(2),
           pay_year        INT,
           month_1_days    INT,
           month_1_hours   DECIMAL(20, 2),
           month_1         INT,
		   month_1_gross_wages   DECIMAL(20, 2),
           month_1_day_12  INT,
           month_2_days    INT,
           month_2_hours   DECIMAL(20, 2),
           month_2         INT,
           month_2_day_12  INT,
		   month_2_gross_wages   DECIMAL(20, 2),
           month_3_days    INT,
           month_3_hours   DECIMAL(20, 2),
           month_3         INT,
           month_3_day_12  INT,
		   month_3_gross_wages   DECIMAL(20, 2),
		   mastertax_code   VARCHAR(30) NULL
        );

      INSERT INTO #zz_month1
      SELECT     ig.eor_id,
                 sheet.eor_employee_id,
                 tt.timecard_type,
                 -- SUBSTRING(taxType.mastertax_code, 1, 2) AS state,
                 tax.state,
                 CASE
                   WHEN (tt.timecard_type = 'HRC'
                         AND pcg.work_end_date != pcg.work_start_date) THEN
                     DATEDIFF(D, pcg.work_end_date, pcg.work_start_date)
                     + 1
                   ELSE
                     COUNT(DISTINCT CASE
                                      WHEN (isnull(pcg.actual_work_hours, 0) != 0
                                             OR (tch.rate_units = 'H'
                                                 AND isnull(pcg.g_hours, 0) != 0)) THEN
                                        pcg.work_start_date
                                      ELSE
                                        NULL
                                    END)
                 END AS work_days,
                 SUM(isnull(pcg.actual_work_hours, 0)) AS actual_work_hours,
                 SUM(CASE
                       WHEN pcg.work_start_date BETWEEN @Month1_Day_7 AND @Month1_Day_17
                             OR pcg.work_end_date BETWEEN @Month1_Day_7 AND @Month1_Day_17 THEN
                         1
                       ELSE
                         0
                     END) AS work_7_to_17,
					 taxType.mastertax_code,
					 sum(isnull(pcg.g_gross, 0)) as gross_wages
      FROM       [capspay].Ps_Pay_Sheet sheet (Nolock)
      LEFT JOIN  [CapsPay].Aa_Employee_Type (Nolock) et ON sheet.employee_type_id = et.employee_type_id
                                                           AND sheet.is_deleted = 0
                                                           AND et.is_deleted = 0
                                                           AND et.employee_type != 'CORP'
      INNER JOIN [capspay].Eo_Eor_Employee eo (Nolock) ON eo.eor_employee_id = sheet.eor_employee_id
                                                          AND eo.is_deleted = 0
      INNER JOIN [capspay].Pr_Invoice_Group ig (Nolock) ON ig.invoice_group_id = sheet.invoice_group_id
                                                           AND ig.is_deleted = 0
      INNER JOIN [capspay].Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                              AND tch.is_deleted = 0
      INNER JOIN [capspay].Tc_Timecard_Type tt (Nolock) ON tch.timecard_type_id = tt.timecard_type_id
                                                           AND tt.is_deleted = 0
      INNER JOIN [capspay].Tc_Timecard_Gross pcg (Nolock) ON pcg.timecard_header_id = tch.timecard_header_id
                                                             AND pcg.is_deleted = 0
      INNER JOIN [capspay].Ps_Eor_Tax tax (Nolock) ON tch.timecard_header_id = tax.timecard_header_id
                                                      AND tax.is_deleted = 0
      INNER JOIN [capspay].Pr_Tax_Type taxType (Nolock) ON tax.tax_type_id = taxType.tax_type_id
                                                           -- AND taxType.is_state = 1
                                                           AND taxType.is_deleted = 0
														   and (tax.Tax_Type_Id in (13193, 13208, 13200, 13202, 13201, 13195, 13196))
														   -- AND (taxType.Tax_Type LIKE @Taxsubtype)
                                                           -- AND (taxType.Mastertax_Code IN ('ILSIT', 'MESIT', 'UTSIT', 'VTSIT'))
      WHERE      sheet.is_deleted = 0
                 AND eo.is_deleted = 0
                 AND ig.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND pcg.is_deleted = 0
                 AND tax.is_deleted = 0
                 AND taxType.is_deleted = 0
                 AND ig.is_sent_to_accounting = 1
                 AND sheet.pay_date BETWEEN @Month1_Start AND @Month1_End
      -- AND SUBSTRING(taxType.tax_type, 13, 11) = @taxSubType
      -- AND ig.eor_id = 1
      --           AND eo.Employee_Type_Id != 2
      --           AND pcg.work_state = 'IL'
      GROUP      BY
        ig.eor_id,
        sheet.eor_employee_id,
        tt.timecard_type,
        -- SUBSTRING(taxType.mastertax_code, 1, 2),
        tax.state,
        pcg.work_start_date,
        pcg.work_end_date,
		taxType.mastertax_code;

      -- Month 2 data
	  --declare @Month2_Start datetime = '2023-02-01', @Month2_End datetime = '2023-02-01';
	  --declare @Month2_Day_7 datetime = DATEADD(Day, 6, @Month2_Start);
	  --declare @Month2_Day_17 datetime = DATEADD(Day, 17, @Month2_Start);
	  --declare @Taxsubtype varchar(20) = 'swt-';
      INSERT INTO #zz_month2
      SELECT     ig.eor_id,
                 sheet.eor_employee_id,
                 tt.timecard_type,
                 -- SUBSTRING(taxType.mastertax_code, 1, 2) AS state,
                 tax.state,
                 CASE
                   WHEN (tt.timecard_type = 'HRC'
                         AND pcg.work_end_date != pcg.work_start_date) THEN
                     DATEDIFF(D, pcg.work_end_date, pcg.work_start_date)
                     + 1
                   ELSE
                     COUNT(DISTINCT CASE
                                      WHEN (isnull(pcg.actual_work_hours, 0) != 0
                                             OR (tch.rate_units = 'H'
                                                 AND isnull(pcg.g_hours, 0) != 0)) THEN
                                        pcg.work_start_date
                                      ELSE
                                        NULL
                                    END)
                 END AS work_days,
                 SUM(isnull(pcg.actual_work_hours, 0)) AS actual_work_hours,
                 SUM(CASE
                       WHEN pcg.work_start_date BETWEEN @Month2_Day_7 AND @Month2_Day_17
                             OR pcg.work_end_date BETWEEN @Month2_Day_7 AND @Month2_Day_17 THEN
                         1
                       ELSE
                         0
                     END) AS work_7_to_17,
					 taxType.mastertax_code,
					 sum(isnull(pcg.g_gross, 0)) as gross_wages
      FROM       [capspay].Ps_Pay_Sheet sheet (Nolock)
      LEFT JOIN  [CapsPay].Aa_Employee_Type et (Nolock) ON sheet.employee_type_id = et.employee_type_id
                                                           AND sheet.is_deleted = 0
                                                           AND et.is_deleted = 0
                                                           AND et.employee_type != 'CORP'
      INNER JOIN [capspay].Eo_Eor_Employee eo (Nolock) ON eo.eor_employee_id = sheet.eor_employee_id
      INNER JOIN [capspay].Pr_Invoice_Group ig (Nolock) ON ig.invoice_group_id = sheet.invoice_group_id
      INNER JOIN [capspay].Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = sheet.pay_sheet_id
      INNER JOIN [capspay].Tc_Timecard_Type tt (Nolock) ON tch.timecard_type_id = tt.timecard_type_id
      INNER JOIN [capspay].Tc_Timecard_Gross pcg (Nolock) ON pcg.timecard_header_id = tch.timecard_header_id
      INNER JOIN [capspay].Ps_Eor_Tax tax (Nolock) ON tch.timecard_header_id = tax.timecard_header_id
      INNER JOIN [capspay].Pr_Tax_Type taxType (Nolock) ON tax.tax_type_id = taxType.tax_type_id
                                                           -- AND taxType.is_state = 1
														   -- AND (taxType.Tax_Type LIKE @Taxsubtype)
														   and (tax.Tax_Type_Id in (13193, 13208, 13200, 13202, 13201, 13195, 13196))
														   -- AND (taxType.Mastertax_Code LIKE '%SIT')
             --                                              AND (taxType.tax_type LIKE concat('%', @Taxsubtype, '%'))
      WHERE      sheet.is_deleted = 0
                 AND eo.is_deleted = 0
                 AND ig.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND pcg.is_deleted = 0
                 AND tax.is_deleted = 0
                 AND taxType.is_deleted = 0
                 AND ig.is_sent_to_accounting = 1
                 AND ig.pay_date BETWEEN @Month2_Start AND @Month2_End
      --           AND SUBSTRING(taxType.tax_type, 13, 11) = @taxSubType
      -- AND ig.eor_id = 1
      --           AND eo.Employee_Type_Id != 2
      --           AND pcg.work_state = 'IL'
      GROUP      BY
        ig.eor_id,
        sheet.eor_employee_id,
        tt.timecard_type,
        -- SUBSTRING(taxType.mastertax_code, 1, 2),
        tax.state,
        pcg.work_start_date,
        pcg.work_end_date,
		taxType.mastertax_code
      -- Month 3 data



      INSERT INTO #zz_month3
      SELECT     ig.eor_id,
                 sheet.eor_employee_id,
                 tt.timecard_type,
                 -- SUBSTRING(taxType.mastertax_code, 1, 2) AS state,
                 tax.state,
                 CASE
                   WHEN (tt.timecard_type = 'HRC'
                         AND pcg.work_end_date != pcg.work_start_date) THEN
                     DATEDIFF(D, pcg.work_end_date, pcg.work_start_date)
                     + 1
                   ELSE
                     COUNT(DISTINCT CASE
                                      WHEN (isnull(pcg.actual_work_hours, 0) != 0
                                             OR (tch.rate_units = 'H'
                                                 AND isnull(pcg.g_hours, 0) != 0)) THEN
                                        pcg.work_start_date
                                      ELSE
                                        NULL
                                    END)
                 END AS work_days,
                 SUM(isnull(pcg.actual_work_hours, 0)) AS actual_work_hours,
                 SUM(CASE
                       WHEN pcg.work_start_date BETWEEN @Month3_Day_7 AND @Month3_Day_17
                             OR pcg.work_end_date BETWEEN @Month3_Day_7 AND @Month2_Day_17 THEN
                         1
                       ELSE
                         0
                     END) AS work_7_to_17,
					 taxType.mastertax_code,
					 sum(isnull(pcg.g_gross, 0)) as gross_wages
      FROM       [capspay].Ps_Pay_Sheet sheet (Nolock)
      INNER JOIN [capspay].Eo_Eor_Employee eo (Nolock) ON eo.eor_employee_id = sheet.eor_employee_id
      INNER JOIN [capspay].Pr_Invoice_Group ig (Nolock) ON ig.invoice_group_id = sheet.invoice_group_id
      INNER JOIN [capspay].Tc_Timecard_Header tch (Nolock) ON tch.pay_sheet_id = sheet.pay_sheet_id
      INNER JOIN [capspay].Tc_Timecard_Type tt (Nolock) ON tch.timecard_type_id = tt.timecard_type_id
      INNER JOIN [capspay].Tc_Timecard_Gross pcg (Nolock) ON pcg.timecard_header_id = tch.timecard_header_id
      INNER JOIN [capspay].Ps_Eor_Tax tax (Nolock) ON tch.timecard_header_id = tax.timecard_header_id
      INNER JOIN [capspay].Pr_Tax_Type taxType (Nolock) ON tax.tax_type_id = taxType.tax_type_id
                                                           --AND taxType.is_state = 1
														   -- AND (taxType.Tax_Type LIKE @Taxsubtype)
														   and (tax.Tax_Type_Id in (13193, 13208, 13200, 13202, 13201, 13195, 13196))
														   -- AND (taxType.Mastertax_Code LIKE '%SIT')
                                                           -- AND (taxType.tax_type LIKE concat('%', @Taxsubtype, '%'))
      WHERE      sheet.is_deleted = 0
                 AND eo.is_deleted = 0
                 AND ig.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND pcg.is_deleted = 0
                 AND tax.is_deleted = 0
                 AND taxType.is_deleted = 0
                 AND ig.is_sent_to_accounting = 1
                 AND ig.pay_date BETWEEN @Month3_Start AND @Month3_End
                 --           AND SUBSTRING(taxType.tax_type, 13, 11) = @taxSubType
                 -- AND ig.eor_id = 1
                 AND eo.employee_type_id != 2
      --           AND pcg.work_state = 'IL'
      GROUP      BY
        ig.eor_id,
        sheet.eor_employee_id,
        tt.timecard_type,
        -- SUBSTRING(taxType.mastertax_code, 1, 2),
        tax.state,
        pcg.work_start_date,
        pcg.work_end_date,
		taxType.mastertax_code;

		--select * from #zz_month1
		--select * from #zz_month2
		--select * from #zz_month3


      -- Combine all timecards in each month


      INSERT INTO #zz_month1_final
      SELECT t1.eor_id,
             t1.eor_employee_id,
             t1.state,
             SUM(isnull(t1.work_days, 0)) AS work_days,
             SUM(isnull(t1.actual_work_hours, 0)) AS actual_work_hours,
             SUM(isnull(t1.work_7_to_17, 0)) AS work_7_to_17,
			 t1.mastertax_code,
			 sum(isnull(t1.gross_wages, 0)) as gross_wages
      FROM   #zz_month1 t1 (Nolock)
      GROUP  BY
        t1.eor_id,
        t1.eor_employee_id,
        t1.state,
		t1.mastertax_code
		-- SELECT * FROM #zz_month2
      INSERT INTO #zz_month2_final
      SELECT t1.eor_id,
             t1.eor_employee_id,
             t1.state,
             SUM(isnull(t1.work_days, 0)) AS work_days,
             SUM(isnull(t1.actual_work_hours, 0)) AS actual_work_hours,
             SUM(isnull(t1.work_7_to_17, 0)) AS work_7_to_17,
			 t1.mastertax_code,
			 sum(isnull(t1.gross_wages, 0)) as gross_wages
      FROM   #zz_month2 t1 (Nolock)
      GROUP  BY
        t1.eor_id,
        t1.eor_employee_id,
        t1.state,
	    t1.mastertax_code

      INSERT INTO #zz_month3_final
      SELECT t1.eor_id,
             t1.eor_employee_id,
             t1.state,
             SUM(isnull(t1.work_days, 0)) AS work_days,
             SUM(isnull(t1.actual_work_hours, 0)) AS actual_work_hours,
             SUM(isnull(t1.work_7_to_17, 0)) AS work_7_to_17,
			 t1.mastertax_code,
			 sum(isnull(t1.gross_wages, 0)) as gross_wages
      FROM   #zz_month3 t1 (Nolock)
      GROUP  BY
        t1.eor_id,
        t1.eor_employee_id,
        t1.state,
	    t1.mastertax_code

      -- Get distinct employee from all 3 months
      INSERT INTO #zz_employee_list
      SELECT DISTINCT
             eor_employee_id
      FROM   (SELECT eor_employee_id
              FROM   #zz_month1_final t1 (Nolock)
              UNION
              SELECT eor_employee_id
              FROM   #zz_month2_final t2 (Nolock)
              UNION
              SELECT eor_employee_id
              FROM   #zz_month3_final t3 (Nolock)) t

      /* 2016-01-04 original code is below
      INSERT INTO #sui_stats
                  (eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   month_1_days,
                   month_1_hours,
                   month_1,
                   month_1_day_12,
                   month_2_days,
                   month_2_hours,
                   month_2,
                   month_2_day_12,
                   month_3_days,
                   month_3_hours,
                   month_3,
                   month_3_day_12)
      SELECT     aa.eor_id,
                 aa.mastertax_code,
                 eo.eor_employee_id,
                 eo.SSN,
                 coalesce(t3.state, t4.state, t5.state, '  ') AS state,
                 @pay_year AS pay_year,
                 isnull(t3.work_days, 0) AS month_1_days,
                 isnull(t3.actual_work_hours, 0) AS month_1_hours,
                 CASE
                   WHEN t3.work_days IS NULL THEN
                     0
                   ELSE
                     1
                 END AS month_1,
                 CASE
                   WHEN t3.work_7_to_17 IS NULL
                         OR t3.work_7_to_17 = 0 THEN
                     0
                   ELSE
                     1
                 END AS month_1_day_12,
                 isnull(t4.work_days, 0) AS month_2_days,
                 isnull(t4.actual_work_hours, 0) AS month_2_hours,
                 CASE
                   WHEN t4.work_days IS NULL THEN
                     0
                   ELSE
                     1
                 END AS month_2,
                 CASE
                   WHEN t4.work_7_to_17 IS NULL
                         OR t4.work_7_to_17 = 0 THEN
                     0
                   ELSE
                     1
                 END AS month_2_day_12,
                 isnull(t5.work_days, 0) AS month_3_days,
                 isnull(t5.actual_work_hours, 0) AS month_3_hours,
                 CASE
                   WHEN t5.work_days IS NULL THEN
                     0
                   ELSE
                     1
                 END AS month_3,
                 CASE
                   WHEN t5.work_7_to_17 IS NULL
                         OR t5.work_7_to_17 = 0 THEN
                     0
                   ELSE
                     1
                 END AS month_3_day_12
      FROM       #zz_employee_list t1
      INNER JOIN [capspay].eo_eor_employee eo ON eo.eor_employee_id = t1.eor_employee_id
      INNER JOIN [capspay].aa_eor aa ON aa.eor_id = eo.eor_id
      LEFT JOIN  #zz_month1_final t3 ON t3.eor_employee_id = t1.eor_employee_id
      LEFT JOIN  #zz_month2_final t4 ON t4.eor_employee_id = t1.eor_employee_id
      LEFT JOIN  #zz_month3_final t5 ON t5.eor_employee_id = t1.eor_employee_id
      WHERE      eo.Is_Deleted = 0
                 AND aa.Is_Deleted = 0
      ORDER      BY
        eo.ssn
      */
      INSERT INTO #sui_stats
                  (eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   month_1_days,
                   month_1_hours,
                   month_1,
                   month_1_day_12,
			       mastertax_code,
				   month_1_gross_wages)
      SELECT     aa.eor_id,
                 aa.mastertax_code,
                 eo.eor_employee_id,
                 eemast.ssn,
                 isnull(t3.state, '  ') AS state,
                 @Pay_Year AS pay_year,
                 isnull(t3.work_days, 0) AS month_1_days,
                 isnull(t3.actual_work_hours, 0) AS month_1_hours,
                 CASE
                   WHEN t3.work_days IS NULL THEN
                     0
                   ELSE
                     1
                 END AS month_1,
                 CASE
                   WHEN t3.work_7_to_17 IS NULL
                         OR t3.work_7_to_17 = 0 THEN
                     0
                   ELSE
                     1
                 END AS month_1_day_12,
			     t3.mastertax_code,
				 (isnull(t3.gross_wages, 0)) as gross_wages
      FROM       #zz_employee_list t1 (Nolock)
      INNER JOIN [capspay].Eo_Eor_Employee eo (Nolock) ON eo.eor_employee_id = t1.eor_employee_id
      INNER JOIN [capspay].Eo_Eor_Employee_Master eemast (Nolock) ON eo.eor_employee_master_id = eemast.eor_employee_master_id
      INNER JOIN [capspay].Aa_Eor aa (Nolock) ON aa.eor_id = eo.eor_id
      INNER JOIN #zz_month1_final t3 (Nolock) ON t3.eor_employee_id = t1.eor_employee_id
      WHERE      eo.is_deleted = 0
                 AND aa.is_deleted = 0
      ORDER      BY
        eemast.ssn

      INSERT INTO #sui_stats
                  (eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   month_2_days,
                   month_2_hours,
                   month_2,
                   month_2_day_12,
			       mastertax_code,
				   month_2_gross_wages)
      SELECT     aa.eor_id,
                 aa.mastertax_code,
                 eo.eor_employee_id,
                 eemast.ssn,
                 isnull(t4.state, '  ') AS state,
                 @Pay_Year AS pay_year,
                 isnull(t4.work_days, 0) AS month_2_days,
                 isnull(t4.actual_work_hours, 0) AS month_2_hours,
                 CASE
                   WHEN t4.work_days IS NULL THEN
                     0
                   ELSE
                     1
                 END AS month_2,
                 CASE
                   WHEN t4.work_7_to_17 IS NULL
                         OR t4.work_7_to_17 = 0 THEN
                     0
                   ELSE
                     1
                 END AS month_2_day_12,
			     t4.mastertax_code,
				 (isnull(t4.gross_wages, 0)) as gross_wages
      FROM       #zz_employee_list t1 (Nolock)
      INNER JOIN [capspay].Eo_Eor_Employee eo (Nolock) ON eo.eor_employee_id = t1.eor_employee_id
      INNER JOIN [capspay].Eo_Eor_Employee_Master eemast (Nolock) ON eo.eor_employee_master_id = eemast.eor_employee_master_id
      INNER JOIN [capspay].Aa_Eor aa (Nolock) ON aa.eor_id = eo.eor_id
      INNER JOIN #zz_month2_final t4 (Nolock) ON t4.eor_employee_id = t1.eor_employee_id
      WHERE      eo.is_deleted = 0
                 AND aa.is_deleted = 0
      ORDER      BY
        eemast.ssn
		
      INSERT INTO #sui_stats
                  (eor_id,
                   mastertax_eor,
                   eor_employee_id,
                   ssn,
                   state,
                   pay_year,
                   month_3_days,
                   month_3_hours,
                   month_3,
                   month_3_day_12,
			       mastertax_code,
				   month_3_gross_wages)
      SELECT     aa.eor_id,
                 aa.mastertax_code,
                 eo.eor_employee_id,
                 eemast.ssn,
                 isnull(t5.state, '  ') AS state,
                 @Pay_Year AS pay_year,
                 isnull(t5.work_days, 0) AS month_3_days,
                 isnull(t5.actual_work_hours, 0) AS month_3_hours,
                 CASE
                   WHEN t5.work_days IS NULL THEN
                     0
                   ELSE
                     1
                 END AS month_3,
                 CASE
                   WHEN t5.work_7_to_17 IS NULL
                         OR t5.work_7_to_17 = 0 THEN
                     0
                   ELSE
                     1
                 END AS month_3_day_12,
			     t5.mastertax_code,
				 (isnull(t5.gross_wages, 0)) as gross_wages
      FROM       #zz_employee_list t1 (Nolock)
      INNER JOIN [capspay].Eo_Eor_Employee eo (Nolock) ON eo.eor_employee_id = t1.eor_employee_id
      INNER JOIN [capspay].Eo_Eor_Employee_Master eemast (Nolock) ON eo.eor_employee_master_id = eemast.eor_employee_master_id
      INNER JOIN [capspay].Aa_Eor aa (Nolock) ON aa.eor_id = eo.eor_id
      INNER JOIN #zz_month3_final t5 (Nolock) ON t5.eor_employee_id = t1.eor_employee_id
      WHERE      eo.is_deleted = 0
                 AND aa.is_deleted = 0
      ORDER      BY
        eemast.ssn

      -- SELECT * from ##fli_stats

      IF @Which_Quarter = 1
        INSERT INTO ##fli_Stats
                    (eor_id,
                     mastertax_eor,
                     eor_employee_id,
                     ssn,
                     state,
                     pay_year,
                     month_1_days,
                     month_1_hours,
                     month_1,
                     month_1_day_12,
                     month_2_days,
                     month_2_hours,
                     month_2,
                     month_2_day_12,
                     month_3_days,
                     month_3_hours,
                     month_3,
                     month_3_day_12,
			         mastertax_code,
					 month_1_gross_wages,
					 month_2_gross_wages,
					 month_3_gross_wages,
					 statistic_4)
        SELECT eor_id,
               mastertax_eor,
               eor_employee_id,
               ssn,
               state,
               pay_year,
               SUM(isnull(month_1_days, 0)),
               SUM(isnull(month_1_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_1, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_1_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(isnull(month_2_days, 0)),
               SUM(isnull(month_2_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_2, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_2_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(isnull(month_3_days, 0)),
               SUM(isnull(month_3_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_3, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_3_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
			   mastertax_code,
			   SUM(isnull(#sui_stats.month_1_gross_wages, 0)),
			   SUM(isnull(#sui_stats.month_2_gross_wages, 0)),
			   SUM(isnull(#sui_stats.month_3_gross_wages, 0)),
			   0 as statistic_4
			   -- case when mastertax_code not in ('UTSIT') THEN 1 ELSE SUM(isnull(month_1_gross_wages, 0)) + SUM(isnull(month_2_gross_wages, 0)) + SUM(isnull(month_3_gross_wages, 0)) END as statistic_4
        FROM   #sui_stats (Nolock)
        GROUP  BY
          eor_id,
          mastertax_eor,
          eor_employee_id,
          ssn,
          state,
          pay_year,
		  mastertax_code;
      ELSE IF @Which_Quarter = 2
        INSERT INTO ##fli_Stats
                    (eor_id,
                     mastertax_eor,
                     eor_employee_id,
                     ssn,
                     state,
                     pay_year,
                     month_4_days,
                     month_4_hours,
                     month_4,
                     month_4_day_12,
                     month_5_days,
                     month_5_hours,
                     month_5,
                     month_5_day_12,
                     month_6_days,
                     month_6_hours,
                     month_6,
                     month_6_day_12,
			         mastertax_code,
					 month_4_gross_wages,
					 month_5_gross_wages,
					 month_6_gross_wages,
					 statistic_4)
        SELECT eor_id,
               mastertax_eor,
               eor_employee_id,
               ssn,
               state,
               pay_year,
               SUM(isnull(month_1_days, 0)),
               SUM(isnull(month_1_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_1, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_1_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(isnull(month_2_days, 0)),
               SUM(isnull(month_2_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_2, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_2_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(isnull(month_3_days, 0)),
               SUM(isnull(month_3_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_3, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_3_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
			   mastertax_code,
			   SUM(isnull(#sui_stats.month_1_gross_wages, 0)),
			   SUM(isnull(#sui_stats.month_2_gross_wages, 0)),
			   SUM(isnull(#sui_stats.month_3_gross_wages, 0)),
			   0 as statistic_4
			   -- case when mastertax_code not in ('UTSIT') THEN 1 ELSE SUM(isnull(month_1_gross_wages, 0)) + SUM(isnull(month_2_gross_wages, 0)) + SUM(isnull(month_3_gross_wages, 0)) END as statistic_4
        FROM   #sui_stats (Nolock)
        GROUP  BY
          eor_id,
          mastertax_eor,
          eor_employee_id,
          ssn,
          state,
          pay_year,
		  mastertax_code;
      ELSE IF @Which_Quarter = 3
        INSERT INTO ##fli_Stats
                    (eor_id,
                     mastertax_eor,
                     eor_employee_id,
                     ssn,
                     state,
                     pay_year,
                     month_7_days,
                     month_7_hours,
                     month_7,
                     month_7_day_12,
                     month_8_days,
                     month_8_hours,
                     month_8,
                     month_8_day_12,
                     month_9_days,
                     month_9_hours,
                     month_9,
                     month_9_day_12,
		             mastertax_code,
					 month_7_gross_wages,
					 month_8_gross_wages,
					 month_9_gross_wages,
					 statistic_4)
        SELECT eor_id,
               mastertax_eor,
               eor_employee_id,
               ssn,
               state,
               pay_year,
               SUM(isnull(month_1_days, 0)),
               SUM(isnull(month_1_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_1, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_1_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(isnull(month_2_days, 0)),
               SUM(isnull(month_2_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_2, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_2_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(isnull(month_3_days, 0)),
               SUM(isnull(month_3_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_3, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_3_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
		       mastertax_code,
			   SUM(isnull(#sui_stats.month_1_gross_wages, 0)),			   
			   SUM(isnull(#sui_stats.month_2_gross_wages, 0)),
			   SUM(isnull(#sui_stats.month_3_gross_wages, 0)),
			   0 as statistic_4
			   -- case when mastertax_code not in ('UTSIT') THEN 1 ELSE SUM(isnull(month_1_gross_wages, 0)) + SUM(isnull(month_2_gross_wages, 0)) + SUM(isnull(month_3_gross_wages, 0)) END as statistic_4
        FROM   #sui_stats (Nolock)
        GROUP  BY
          eor_id,
          mastertax_eor,
          eor_employee_id,
          ssn,
          state,
          pay_year,
		  mastertax_code;
      ELSE IF @Which_Quarter = 4
        INSERT INTO ##fli_Stats
                    (eor_id,
                     mastertax_eor,
                     eor_employee_id,
                     ssn,
                     state,
                     pay_year,
                     month_10_days,
                     month_10_hours,
                     month_10,
                     month_10_day_12,
                     month_11_days,
                     month_11_hours,
                     month_11,
                     month_11_day_12,
                     month_12_days,
                     month_12_hours,
                     month_12,
                     month_12_day_12,
		             mastertax_code,
					 month_10_gross_wages,
					 month_11_gross_wages,
					 month_12_gross_wages,
					 statistic_4)
        SELECT eor_id,
               mastertax_eor,
               eor_employee_id,
               ssn,
               state,
               pay_year,
               SUM(isnull(month_1_days, 0)),
               SUM(isnull(month_1_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_1, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_1_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(isnull(month_2_days, 0)),
               SUM(isnull(month_2_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_2, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_2_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               SUM(isnull(month_3_days, 0)),
               SUM(isnull(month_3_hours, 0)),
               CASE
                 WHEN SUM(isnull(month_3, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
               CASE
                 WHEN SUM(isnull(month_3_day_12, 0)) > 0 THEN
                   1
                 ELSE
                   0
               END,
		       mastertax_code,
			   SUM(isnull(#sui_stats.month_1_gross_wages, 0)),
			   SUM(isnull(#sui_stats.month_2_gross_wages, 0)),
			   SUM(isnull(#sui_stats.month_3_gross_wages, 0)),
			   0 as statistic_4
			   -- case when mastertax_code not in ('UTSIT') THEN 1 ELSE SUM(isnull(month_1_gross_wages, 0)) + SUM(isnull(month_2_gross_wages, 0)) + SUM(isnull(month_3_gross_wages, 0)) END as statistic_4
        FROM   #sui_stats (Nolock)
        GROUP  BY
          eor_id,
          mastertax_eor,
          eor_employee_id,
          ssn,
          state,
          pay_year,
		  mastertax_code;

		  -- 			 FROM ##swt_Stats swt
		  -- select * from ##fli_stats 
		  -- select distinct mastertax_code from ##rec_501_fli
		  -- delete from from ##rec_501_fli
		  --
		   -- SELECT * FROM #zz_month2_final

			INSERT INTO [##rec_501_fli]
			(
                 [eor_id],
                 [mastertax_eor],
                 [eor_employee_id],
                 [state],
                 [pay_year],
                 [ssn],
                 [month_1],
                 [month_2],
                 [month_3],
                 [month_4],
                 [month_5],
                 [month_6],
                 [month_7],
                 [month_8],
                 [month_9],
                 [month_10],
                 [month_11],
                 [month_12],
                 [month_1_day_12],
                 [month_2_day_12],
                 [month_3_day_12],
                 [month_4_day_12],
                 [month_5_day_12],
                 [month_6_day_12],
                 [month_7_day_12],
                 [month_8_day_12],
                 [month_9_day_12],
                 [month_10_day_12],
                 [month_11_day_12],
                 [month_12_day_12],
                 [month_1_hours],
                 [month_2_hours],
                 [month_3_hours],
                 [month_4_hours],
                 [month_5_hours],
                 [month_6_hours],
                 [month_7_hours],
                 [month_8_hours],
                 [month_9_hours],
                 [month_10_hours],
                 [month_11_hours],
                 [month_12_hours],
                 [month_1_days],
                 [month_2_days],
                 [month_3_days],
                 [month_4_days],
                 [month_5_days],
                 [month_6_days],
                 [month_7_days],
                 [month_8_days],
                 [month_9_days],
                 [month_10_days],
                 [month_11_days],
                 [month_12_days],
                 [month_1_gross_wages],
                 [month_2_gross_wages],
                 [month_3_gross_wages],
                 [month_4_gross_wages],
                 [month_5_gross_wages],
                 [month_6_gross_wages],
                 [month_7_gross_wages],
                 [month_8_gross_wages],
                 [month_9_gross_wages],
                 [month_10_gross_wages],
                 [month_11_gross_wages],
                 [month_12_gross_wages],
                 [month_1_taxable_wages],
                 [month_2_taxable_wages],
                 [month_3_taxable_wages],
                 [month_4_taxable_wages],
                 [month_5_taxable_wages],
                 [month_6_taxable_wages],
                 [month_7_taxable_wages],
                 [month_8_taxable_wages],
                 [month_9_taxable_wages],
                 [month_10_taxable_wages],
                 [month_11_taxable_wages],
                 [month_12_taxable_wages],
				 [mastertax_code],
				 [statistic_1],
				 [statistic_2],
				 [statistic_3],
				 [statistic_4],
				 [statistic_5],
				 [statistic_6]
				)
			    SELECT
				 [eor_id],
                 [mastertax_eor],
                 0 AS [eor_employee_id],
                 [state],
                 [pay_year],
                 SPACE(9) AS [ssn],
                 SUM(ISNULL([month_1], 0)) AS month_1,
                 SUM(ISNULL([month_2], 0)) AS month_2,
                 SUM(ISNULL([month_3], 0)) AS month_3,
                 SUM(ISNULL([month_4], 0)) AS month_4,
                 SUM(ISNULL([month_5], 0)) AS month_5,
                 SUM(ISNULL([month_6], 0)) AS month_6,
                 SUM(ISNULL([month_7], 0)) AS month_7,
                 SUM(ISNULL([month_8], 0)) AS month_8,
                 SUM(ISNULL([month_9], 0)) AS month_9,
                 SUM(ISNULL([month_10], 0)) AS month_10,
                 SUM(ISNULL([month_11], 0)) AS month_11,
                 SUM(ISNULL([month_12], 0)) AS month_12,
                 SUM(ISNULL([month_1_day_12], 0)) AS month_1_day_12,
                 SUM(ISNULL([month_2_day_12], 0)) AS month_2_day_12,
                 SUM(ISNULL([month_3_day_12], 0)) AS month_3_day_12,
                 SUM(ISNULL([month_4_day_12], 0)) AS month_4_day_12,
                 SUM(ISNULL([month_5_day_12], 0)) AS month_5_day_12,
                 SUM(ISNULL([month_6_day_12], 0)) AS month_6_day_12,
                 SUM(ISNULL([month_7_day_12], 0)) AS month_7_day_12,
                 SUM(ISNULL([month_8_day_12], 0)) AS month_8_day_12,
                 SUM(ISNULL([month_9_day_12], 0)) AS month_9_day_12,
                 SUM(ISNULL([month_10_day_12], 0)) AS month_10_day_12,
                 SUM(ISNULL([month_11_day_12], 0)) AS month_11_day_12,
                 SUM(ISNULL([month_12_day_12], 0)) AS month_12_day_12,
                 SUM(ISNULL([month_1_hours], 0)) AS month_1_hours,
                 SUM(ISNULL([month_2_hours], 0)) AS month_2_hours,
                 SUM(ISNULL([month_3_hours], 0)) AS month_3_hours,
                 SUM(ISNULL([month_4_hours], 0)) AS month_4_hours,
                 SUM(ISNULL([month_5_hours], 0)) AS month_5_hours,
                 SUM(ISNULL([month_6_hours], 0)) AS month_6_hours,
                 SUM(ISNULL([month_7_hours], 0)) AS month_7_hours,
                 SUM(ISNULL([month_8_hours], 0)) AS month_8_hours,
                 SUM(ISNULL([month_9_hours], 0)) AS month_9_hours,
                 SUM(ISNULL([month_10_hours], 0)) AS month_10_hours,
                 SUM(ISNULL([month_11_hours], 0)) AS month_11_hours,
                 SUM(ISNULL([month_12_hours], 0)) AS month_12_hours,
                 SUM(ISNULL([month_1_days], 0)) AS month_1_days,
                 SUM(ISNULL([month_2_days], 0)) AS month_2_days,
                 SUM(ISNULL([month_3_days], 0)) AS month_3_days,
                 SUM(ISNULL([month_4_days], 0)) AS month_4_days,
                 SUM(ISNULL([month_5_days], 0)) AS month_5_days,
                 SUM(ISNULL([month_6_days], 0)) AS month_6_days,
                 SUM(ISNULL([month_7_days], 0)) AS month_7_days,
                 SUM(ISNULL([month_8_days], 0)) AS month_8_days,
                 SUM(ISNULL([month_9_days], 0)) AS month_9_days,
                 SUM(ISNULL([month_10_days], 0)) AS month_10_days,
                 SUM(ISNULL([month_11_days], 0)) AS month_11_days,
                 SUM(ISNULL([month_12_days], 0)) AS month_12_days,
                 SUM(ISNULL([month_1_gross_wages], 0)) AS month_1_gross_wages,
                 SUM(ISNULL([month_2_gross_wages], 0)) AS month_2_gross_wages,
                 SUM(ISNULL([month_3_gross_wages], 0)) AS month_3_gross_wages,
                 SUM(ISNULL([month_4_gross_wages], 0)) AS month_4_gross_wages,
                 SUM(ISNULL([month_5_gross_wages], 0)) AS month_5_gross_wages,
                 SUM(ISNULL([month_6_gross_wages], 0)) AS month_6_gross_wages,
                 SUM(ISNULL([month_7_gross_wages], 0)) AS month_7_gross_wages,
                 SUM(ISNULL([month_8_gross_wages], 0)) AS month_8_gross_wages,
                 SUM(ISNULL([month_9_gross_wages], 0)) AS month_9_gross_wages,
                 SUM(ISNULL([month_10_gross_wages], 0)) AS month_10_gross_wages,
                 SUM(ISNULL([month_11_gross_wages], 0)) AS month_11_gross_wages,
                 SUM(ISNULL([month_12_gross_wages], 0)) AS month_12_gross_wages,
                 SUM(ISNULL([month_1_taxable_wages], 0)) AS month_1_taxable_wages,
                 SUM(ISNULL([month_2_taxable_wages], 0)) AS month_2_taxable_wages,
                 SUM(ISNULL([month_3_taxable_wages], 0)) AS month_3_taxable_wages,
                 SUM(ISNULL([month_4_taxable_wages], 0)) AS month_4_taxable_wages,
                 SUM(ISNULL([month_5_taxable_wages], 0)) AS month_5_taxable_wages,
                 SUM(ISNULL([month_6_taxable_wages], 0)) AS month_6_taxable_wages,
                 SUM(ISNULL([month_7_taxable_wages], 0)) AS month_7_taxable_wages,
                 SUM(ISNULL([month_8_taxable_wages], 0)) AS month_8_taxable_wages,
                 SUM(ISNULL([month_9_taxable_wages], 0)) AS month_9_taxable_wages,
                 SUM(ISNULL([month_10_taxable_wages], 0)) AS month_10_taxable_wages,
                 SUM(ISNULL([month_11_taxable_wages], 0)) AS month_11_taxable_wages,
                 SUM(ISNULL([month_12_taxable_wages], 0)) AS month_12_taxable_wages,
				 ISNULL([mastertax_code], '') as mastertax_code,
				 SUM(ISNULL([statistic_1], 0)) AS statistic_1,
				 SUM(ISNULL([statistic_2], 0)) AS statistic_2,
				 SUM(ISNULL([statistic_3], 0)) AS statistic_3,
				 SUM(ISNULL([statistic_4], 0)) AS statistic_4,
				 SUM(ISNULL([statistic_5], 0)) AS statistic_5,
				 SUM(ISNULL([statistic_6], 0)) AS statistic_6
				 FROM ##fli_stats swt
				 WHERE mastertax_code like '%fli%'
				 GROUP BY swt.eor_id, swt.mastertax_code, swt.mastertax_eor, swt.pay_year, swt.state

--IF 1 = 2
--BEGIN
      IF OBJECT_ID('tempdb..#sui_stats') IS NOT NULL
        DROP TABLE #sui_stats

      IF OBJECT_ID('tempdb..#zz_month1') IS NOT NULL
        DROP TABLE #zz_month1

      IF OBJECT_ID('tempdb..#zz_month2') IS NOT NULL
        DROP TABLE #zz_month2

      IF OBJECT_ID('tempdb..#zz_month3') IS NOT NULL
        DROP TABLE #zz_month3

      IF OBJECT_ID('tempdb..#zz_month1_final') IS NOT NULL
        DROP TABLE #zz_month1_final

      IF OBJECT_ID('tempdb..#zz_month2_final') IS NOT NULL
        DROP TABLE #zz_month2_final

      IF OBJECT_ID('tempdb..#zz_month3_final') IS NOT NULL
        DROP TABLE #zz_month3_final

      IF OBJECT_ID('tempdb..#zz_employee_list') IS NOT NULL
        DROP TABLE #zz_employee_list

      IF OBJECT_ID('tempdb..#allemps') IS NOT NULL
        DROP TABLE #allemps

      IF OBJECT_ID('tempdb..#suta_data') IS NOT NULL
        DROP TABLE #suta_data

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#wc_data') IS NOT NULL
        DROP TABLE #wc_data

      IF OBJECT_ID('tempdb..#sit_data') IS NOT NULL
        DROP TABLE #sit_data

      IF OBJECT_ID('tempdb..#sui_stats') IS NOT NULL
        DROP TABLE #sui_stats;
--END

END

GO