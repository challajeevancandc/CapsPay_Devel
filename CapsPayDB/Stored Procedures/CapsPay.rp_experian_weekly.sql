SET QUOTED_IDENTIFIER ON
GO

ALTER PROCEDURE [CapsPay].[rp_experian_weekly] (
										   @P_Invoice_Group_From BIGINT,
                                           @P_Invoice_Group_To   BIGINT,
                                           @P_Invoice_Date_From  DATE,
                                           @P_Invoice_Date_To    DATE,
                                           @P_Rpt_Fmt            VARCHAR(50),
                                           @P_User_Id            BIGINT,
                                           @P_Eor_Id             BIGINT,
										   @P_File_Type			 INT = 1	--1 = EE Payroll, 2 = Location, 3 = Paycode
)
AS

   BEGIN


      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

/*
	--TESTING  
	DECLARE 
		@P_Invoice_Group_From BIGINT,
		@P_Invoice_Group_To   BIGINT,
		@P_Invoice_Date_From  DATE = '08/01/2024',
		@P_Invoice_Date_To    DATE = '08/18/2024',
		@P_Rpt_Fmt            VARCHAR(50) = 'TXT',
		@P_Eor_Id             BIGINT = 1,   --1 = CAPS, 3 = PAI
		@P_User_Id            BIGINT = 47069,
		@P_File_Type		  INT = 1

	EXEC [CapsPay].[rp_experian_weekly] @P_Invoice_Group_From
                                        , @P_Invoice_Group_To
										, @P_Invoice_Date_From
										, @P_Invoice_Date_To
										, @P_Rpt_Fmt
										, @P_User_Id
										, @P_Eor_Id
										, @P_File_Type
*/

	IF OBJECT_ID('tempdb..#pe_pay_rate') IS NOT NULL
    DROP TABLE #pe_pay_rate;

	--IF OBJECT_ID('tempdb..#ps_pay_rate') IS NOT NULL
 --   DROP TABLE #ps_pay_rate;

	IF OBJECT_ID('tempdb..#ps_proj_payfreq') IS NOT NULL
	DROP TABLE #ps_proj_payfreq

	IF OBJECT_ID('tempdb..#lastworkdate') IS NOT NULL
    DROP TABLE #lastworkdate;

	IF OBJECT_ID('tempdb..#backup_hiredate') IS NOT NULL
    DROP TABLE #backup_hiredate;

	IF OBJECT_ID('tempdb..#emppayinfo') IS NOT NULL
    DROP TABLE #emppayinfo

	IF OBJECT_ID('tempdb..#ytdgross') IS NOT NULL
    DROP TABLE #ytdgross

	IF OBJECT_ID('tempdb..#ytdgross_breakout') IS NOT NULL
    DROP TABLE #ytdgross_breakout

	--IF OBJECT_ID('tempdb..#rate1') IS NOT NULL
 --   DROP TABLE #rate1

	--IF OBJECT_ID('tempdb..#rate2') IS NOT NULL
 --   DROP TABLE #rate2

	--IF OBJECT_ID('tempdb..#rate3') IS NOT NULL
 --   DROP TABLE #rate3

	IF OBJECT_ID('tempdb..#calcrate') IS NOT NULL
    DROP TABLE #calcrate

	IF OBJECT_ID('tempdb..#wedate') IS NOT NULL
    DROP TABLE #wedate;

	IF OBJECT_ID('tempdb..#gross') IS NOT NULL
    DROP TABLE #gross;

	IF OBJECT_ID('tempdb..#gross_breakout') IS NOT NULL
    DROP TABLE #gross_breakout;

	--IF OBJECT_ID('tempdb..#net') IS NOT NULL
 --   DROP TABLE #net;

	--IF OBJECT_ID('tempdb..#deductions') IS NOT NULL
 --   DROP TABLE #deductions;

	IF OBJECT_ID('tempdb..#tmphours') IS NOT NULL
    DROP TABLE #tmphours

	IF OBJECT_ID('tempdb..#hours') IS NOT NULL
    DROP TABLE #hours;

	IF OBJECT_ID('tempdb..#tmpytdhours') IS NOT NULL
	DROP TABLE #tmpytdhours

	IF OBJECT_ID('tempdb..#ytdhours') IS NOT NULL
	DROP TABLE #ytdhours;

	IF OBJECT_ID('tempdb..#tmp_sui_acct') IS NOT NULL
    DROP TABLE #tmp_sui_acct

	IF OBJECT_ID('tempdb..#final_empinfo') IS NOT NULL
    DROP TABLE #final_empinfo;

	IF OBJECT_ID('tempdb..#final_ytd_breakout') IS NOT NULL
    DROP TABLE #final_ytd_breakout

	IF OBJECT_ID('tempdb..#final_breakout') IS NOT NULL
    DROP TABLE #final_breakout;

	--IF OBJECT_ID('tempdb..#final_out') IS NOT NULL
 --   DROP TABLE #final_out

	IF OBJECT_ID('tempdb..#final_agg') IS NOT NULL
    DROP TABLE #final_agg

	IF OBJECT_ID('tempdb..#final_out_emppayroll') IS NOT NULL
    DROP TABLE #final_out_emppayroll

	IF OBJECT_ID('tempdb..#final_out_location') IS NOT NULL
    DROP TABLE #final_out_location

	IF OBJECT_ID('tempdb..#final_out_paycode') IS NOT NULL
    DROP TABLE #final_out_paycode


      DECLARE @start_date DATE
      DECLARE @end_date DATE
      DECLARE @start_date_ytd DATE
      DECLARE @header_out VARCHAR(MAX)
      DECLARE @footer_out VARCHAR(MAX)
	  DECLARE @separator CHAR = '|'
	  DECLARE @payroll_file_name VARCHAR(MAX)
	  DECLARE @location_file_name VARCHAR(MAX)
	  DECLARE @paycode_file_name VARCHAR(MAX)

	  SET @payroll_file_name = 'CastandCrew_' + CASE WHEN @P_Eor_Id = 1 THEN 'CAPS_00037128_17679_' ELSE 'PAI_00037128_17697_' END + CONVERT(VARCHAR, GETDATE(), 112) + '_' + REPLACE(CONVERT(VARCHAR, GETDATE(), 108), ':', '') + '_EMPLOYEEPAYROLL_EESV1.txt'
	  SET @location_file_name = 'CastandCrew_' + CASE WHEN @P_Eor_Id = 1 THEN 'CAPS_00037128_17679_' ELSE 'PAI_00037128_17697_' END + CONVERT(VARCHAR, GETDATE(), 112) + '_' + REPLACE(CONVERT(VARCHAR, GETDATE(), 108), ':', '') + '_LOCATION_EESV1.txt'
	  SET @paycode_file_name = 'CastandCrew_' + CASE WHEN @P_Eor_Id = 1 THEN 'CAPS_00037128_17679_' ELSE 'PAI_00037128_17697_' END + CONVERT(VARCHAR, GETDATE(), 112) + '_' + REPLACE(CONVERT(VARCHAR, GETDATE(), 108), ':', '') + '_PAYCODE_EESV1.txt'

      IF @P_Invoice_Date_From IS NULL OR @P_Invoice_Date_To IS NULL
		BEGIN
			SET @P_Invoice_Date_From = DATEADD(dd, -180, GETDATE()) --DATEADD(wk, DATEDIFF(wk, 0, GETDATE()), 0) - 8 --Last Sun
			SET @P_Invoice_Date_To = DATEADD(wk, DATEDIFF(wk, 0, GETDATE()), 0) - 2 --Last Sat
		END
        ----BEGIN
        ----    SELECT @P_Invoice_Date_From = MIN(pay_date),
        ----           @P_Invoice_Date_To = MAX(pay_date)
        ----    FROM   Capspay.Pr_Invoice_Group
        ----    WHERE  invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_From
        ----           AND is_deleted = 0
        ----END

      SET @start_date_ytd = DATEADD(yy, DATEDIFF(yy, 0, @P_Invoice_Date_To), 0) -- 1st of the year, do not change
      SET @start_date = @P_Invoice_Date_From;
      SET @end_date = @P_Invoice_Date_To;

	  --SELECT @start_date_ytd as '@start_date_ytd', @start_date as '@start_date', @end_date as '@end_date'

      -- FILE: caps202_emp_info.sql
      -- SET @start_date = cast(DATEADD(wk, -1, DATEADD(DAY, 1-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) as date) -- Sunday of previous week
      -- SET @end_date = cast(DATEADD(wk, 0, DATEADD(DAY, 0-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) as date) -- Saturday of previous week
      --set @start_date = '2017-01-15'
      --set @end_date = '2017-01-21'
--      IF @P_Eor_Id = 1
--        SET @header_out = '000HEADER                                                                                                 02.0017679EMPLOYER            I      ';
--      ELSE IF @P_Eor_Id = 3
--        SET @header_out = '000HEADER                                                                                                 02.0017697EMPLOYER            I      ';

--      SET @footer_out =
--'999FOOTER                                                                                                                                                                                                                                                                                                                        '
--    ;

    -------------------------------------------------------
    -- Note:  replace with a permanent table in a later iteration
    -------------------------------------------------------
    CREATE TABLE #tmp_sui_acct
      (
         [eor_id]         [BIGINT] NULL,
         [state]          [VARCHAR](10) NULL,
         [account_number] [VARCHAR](20) NULL
      );


    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
	SELECT eor_id, state,  [State_Unemployment_Number]
	FROM [CapsPay].[Aa_Eor_State];
	/*
    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'AK',
            N'01729225');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'AL',
            N'0030285956');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'AR',
            N'000327296');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'AZ',
            N'2582691');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'CA',
            N'004-4568-4');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'CO',
            N'763512.00-2');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'CT',
            N'95-037-08');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'DC',
            N'168693');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'DE',
            N'63256-2');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'FL',
            N'3031233');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'GA',
            N'623946-10');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'HI',
            N'0007558074');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'IA',
            N'00521658');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'ID',
            N'0002771160');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'IL',
            N'4631481 5');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'IN',
            N'462963');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'KS',
            N'426001');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'KY',
            N'00-475611A-0');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'LA',
            N'610804 7');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'MA',
            N'10-04229-3');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'MD',
            N'0060778558');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'ME',
            N'0245757000');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'MI ',
            N'1629774000');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'MN',
            N'05075376');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'MO',
            N'729769-2-998-0000');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'MS',
            N'36-03943-0-00');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'MT',
            N'203 0866');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'NC',
            N'05-28-272 8');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'ND',
            N'1174983');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'NE',
            N'0340146005');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'NH',
            N'000215587');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'NJ',
            N'274-217-142/000');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'NM',
            N'00282413');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'NV',
            N'0267167.00-5');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'NY',
            N'49-95493');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'OH',
            N'1531406-00-5');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'OK',
            N'01-4877618');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'OR',
            N'1487079-4');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'PA',
            N'73-55949');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'PR',
            N'3743230000');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'RI',
            N'0002253399');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'SC',
            N'535859');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'SD',
            N'10664.1-1');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'TN',
            N'0740-986 6');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'TX',
            N'13-149271-5');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'UT',
            N'C 3-183231-1');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'VA',
            N'0009390250');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'VI',
            N'17941');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'VT',
            N'207 7946');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'WA',
            N'434830 00 0');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'WI',
            N'783807-000-3');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'WV',
            N'28610-9');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (1,
            N'WY',
            N'109042017');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'AL',
            N'0030286618');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'AK',
            N'01738712');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'AR',
            N'000327473');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'AZ',
            N'69410617');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'CA',
            N'004-4358-0');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'CO',
            N'767327.00-4');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'CT',
            N'95-037-07');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'DC',
            N'168 692');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'DE',
            N'63255-4');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'FL',
            N'3030247');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'GA',
            N'001467-19');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'HI',
            N'0007558350');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'IA',
            N'00512897');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'ID',
            N'0002760878');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'IL',
            N'4630819 0');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'IN',
            N'677799');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'KS',
            N'425816');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'KY',
            N'00-793564A-6');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'LA',
            N'609490 8');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'MA',
            N'10-04233-6');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'MD',
            N'0051146891');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'ME',
            N'0245758006');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'MI',
            N'1636007000');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'MN',
            N'05075375');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'MO',
            N'514456-1-998-0000');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'MS',
            N'36-03941-0-00');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'MT',
            N'203 6322');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'NC',
            N'05-28-273 6');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'ND',
            N'1295160');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'NE',
            N'0340149007');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'NH',
            N'000215613');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'NJ',
            N'274-217-256/000');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'NM',
            N'281732');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'NV',
            N'329080.00');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'NY',
            N'49-95449');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'OH',
            N'1531410-00-3');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'OK',
            N'01-4894608');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'OR',
            N'1487317-6');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'PA',
            N'73-55897');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'PR',
            N'3744500000');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'RI',
            N'0002241900');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'SC',
            N'535858');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'SD',
            N'2167509');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'TN',
            N'0740-657 8');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'TX',
            N'13-153366-7');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'UT',
            N'C9-406024-1');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'VA',
            N'0009386513');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'VI',
            N'17940');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'VT',
            N'207 7945');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'WA',
            N'434831 00 3');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'WI',
            N'783845-000-3');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'WV',
            N'33748-0');

    INSERT #tmp_sui_acct
           ([eor_id],
            [state],
            [account_number])
    VALUES (3,
            N'WY',
            N'115954002');
*/

	CREATE INDEX idx_tmp_sui_acct ON #tmp_sui_acct (eor_id, state);

    --CREATE TABLE #final_out
    --  (
    --     record_type VARCHAR(20),
    --     sort_order  VARCHAR(500),
    --     data        VARCHAR(MAX)
    --  );

	CREATE TABLE #final_out_emppayroll
      (
         recordType VARCHAR(20),
         sortOrder  VARCHAR(500),
		 ssn		 VARCHAR(20),
		 employeeId INT,
         data        VARCHAR(MAX)
      );

	CREATE TABLE #final_out_location
      (
         recordType VARCHAR(20),
		 sortOrder  VARCHAR(500),
         data        VARCHAR(MAX)
      );

	CREATE TABLE #final_out_paycode
      (
         recordType VARCHAR(20),
		 sortOrder  VARCHAR(500),
         data        VARCHAR(MAX)
      );


    -- core query
    SELECT     zz.eor_employee_id,
               emas.last_name,
               emas.first_name,
               isnull(emas.middle_initial, '') middle_initial,
               emas.ssn,
               emp.eor_hire_date AS hire_date,
               emas.birth_date,
               CASE
                 WHEN emp.status = 'A' THEN
                   'A'
                 ELSE
                   'I'
               END AS empstatus,
               CASE
                 WHEN isnull(hed.pay_freq, emp.pay_frequency) = 'A' THEN		--proj.pay_frequency
                   '01'
                 WHEN isnull(hed.pay_freq, emp.pay_frequency) = 'BW' THEN
                   '06'
                 WHEN isnull(hed.pay_freq, emp.pay_frequency) = 'D' THEN
                   '08'
                 WHEN isnull(hed.pay_freq, emp.pay_frequency) = 'M' THEN
                   '04'
                 WHEN isnull(hed.pay_freq, emp.pay_frequency) = 'Q' THEN
                   '09'
                 WHEN isnull(hed.pay_freq, emp.pay_frequency) = 'SA' THEN
                   '02'
                 WHEN isnull(hed.pay_freq, emp.pay_frequency) = 'SM' THEN
                   '05'
                 --WHEN isnull(hed.pay_freq, emp.pay_frequency) = 'W' THEN
                 --  '07'
                 ELSE
                   '07'		--default to weekly
               END AS payfreq,
               --CASE
               --  WHEN emp.employee_type_id = 2 THEN
               --    'W'
               --  ELSE
               --    'E'
               --END AS verdiv,
               --REPLACE(REPLACE(occ.description, CHAR(10), ''), CHAR(150), CHAR(45)) AS occ_description,
               --paysht.pay_date,
               CASE
                 --WHEN @P_Eor_Id = 1 THEN
                 --  CASE
                     WHEN tcg.work_state NOT IN ('AK', 'AL', 'AS', 'AR',
                                                 'AZ', 'CA', 'CO', 'CT',
                                                 'DC', 'DE', 'FL', 'FM',
                                                 'GA', 'GU', 'HI', 'IA',
                                                 'ID', 'IL', 'IN', 'KS',
                                                 'KY', 'LA', 'MA', 'MD',
                                                 'ME', 'MH', 'MI', 'MN',
                                                 'MO', 'MP', 'MS', 'MT',
                                                 'NC', 'ND', 'NE', 'NH',
                                                 'NJ', 'NM', 'NV', 'NY',
                                                 'OH', 'OK', 'OR', 'PA',
                                                 'PR', 'PW', 'RI', 'SC',
                                                 'SD', 'TN', 'TX', 'UT',
                                                 'VA', 'VI', 'VT', 'WA',
                                                 'WI', 'WV', 'WY') THEN
                       eadd.state
                     WHEN tcg.work_state IS NULL THEN
                       eadd.state
                     ELSE
                       tcg.work_state
                   --END
                 --ELSE
                 --  eadd.state
               END AS work_state,
               --CASE
               --  WHEN tcg.location_id IS NULL THEN
               --    eadd.state
               --  ELSE
               --    loc.loc_name
               --END AS loc_name,
               --tcg.work_end_date AS workenddate,
               eadd.addr_line_1,
               eadd.addr_line_2,
               eadd.city,
               eadd.state,
               eadd.zip,
			   eadd.Country,
			   emas.email
    INTO       #final_empinfo
    FROM       (SELECT     paysht.eor_employee_id,
                           MAX(tcg.timecard_gross_id) AS tcgid
                FROM       capspay.Pr_Invoice_Group igrp
                INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                          AND igrp.is_deleted = 0
                                                          AND igrp.is_error = 0
                                                          AND igrp.is_sent_to_accounting = 1
                                                          AND paysht.is_deleted = 0
                INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                             AND hed.is_deleted = 0
                INNER JOIN CapsPay.tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                            AND tcg.is_deleted = 0
                INNER JOIN capspay.Su_Location loc ON tcg.location_id = loc.location_id AND loc.Is_Deleted = 0
                INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.Is_Deleted = 0
				join capspay.aa_employee_type et
				on emp.employee_type_id = et.employee_type_id
				and et.is_deleted = 0
				and et.employee_type != 'CORP'
                INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.Is_Deleted = 0
				LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                WHERE      igrp.eor_id = @P_Eor_Id
                           AND (@P_Invoice_Group_From IS NULL
                                 OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                           AND (@P_Invoice_Date_From IS NULL
                                 OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
                           AND emas.ssn NOT LIKE '9%'
                           --AND loc.country = 'US'
						   AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
                GROUP      BY
                  paysht.eor_employee_id
				) zz
    INNER JOIN CapsPay.tc_timecard_gross tcg ON zz.tcgid = tcg.timecard_gross_id
                                                AND tcg.is_deleted = 0
    INNER JOIN capspay.Tc_Timecard_Header hed ON tcg.timecard_header_id = hed.timecard_header_id
                                                 AND hed.is_deleted = 0
    INNER JOIN capspay.Ps_Pay_Sheet paysht ON hed.pay_sheet_id = paysht.pay_sheet_id
                                              AND paysht.is_deleted = 0
    INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id AND occ.Is_Deleted = 0
    INNER JOIN capspay.Su_Location loc ON tcg.location_id = loc.location_id AND loc.Is_Deleted = 0
    INNER JOIN capspay.Eo_Eor_Employee emp ON zz.eor_employee_id = emp.eor_employee_id AND emp.Is_Deleted = 0
	join capspay.aa_employee_type et
	on emp.employee_type_id = et.employee_type_id
	and et.is_deleted = 0
	and et.employee_type != 'CORP'
    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.Is_Deleted = 0 --and emas.SSN = '096526098'
    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON zz.eor_employee_id = eadd.eor_employee_id
														AND eadd.Is_Deleted = 0
														AND eadd.is_latest = 1
														AND eadd.addr_type = 'P'
    INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = hed.batch_id
                                      AND pb.is_deleted = 0
    INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                      AND proj.is_deleted = 0
	LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
									  AND tcha.is_deleted = 0
    WHERE      --eadd.country = 'US' 
	 (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'));

	CREATE INDEX idx_final_empinfo ON #final_empinfo (eor_employee_id);

	--testing
	--select * from #final_empinfo where eor_employee_id = 1457201
	--select * from #final_empinfo WHERE hire_date is null

	--update the last work date since the above uses the max(tcg.timecard_gross_id) which may not be the last day worked
	--UPDATE #final_empinfo set workenddate = zz.work_end_date
	--FROM (
		SELECT paysht.Eor_Employee_Id, 
			   MAX(tcg.work_end_date) as work_end_date
		INTO #lastworkdate
		FROM #final_empinfo A
		INNER JOIN capspay.Ps_Pay_Sheet paysht ON paysht.Eor_Employee_Id = A.Eor_Employee_Id
													AND paysht.is_deleted = 0
		INNER JOIN capspay.Pr_Invoice_Group igrp ON igrp.invoice_group_id = paysht.invoice_group_id
													AND igrp.is_deleted = 0
													AND igrp.is_error = 0
													AND igrp.is_sent_to_accounting = 1
		INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
														AND hed.is_deleted = 0
		INNER JOIN CapsPay.tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
													AND tcg.is_deleted = 0
		LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
													AND tcha.is_deleted = 0
		WHERE      igrp.eor_id = @P_Eor_Id
					AND (@P_Invoice_Group_From IS NULL
							OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
					AND (@P_Invoice_Date_From IS NULL
							OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
					AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
		GROUP      BY
			paysht.eor_employee_id
		--) zz
	--WHERE #final_empinfo.eor_employee_id = zz.Eor_Employee_Id

	--testing
	--select '#lastworkdate', * from #lastworkdate --where eor_employee_id = 1457201


	 -- alt hire dates: use earliest work date if employee doesn't have the eor hire date
    SELECT     paysht.eor_employee_id,
               MIN(tcg.work_start_date) althiredate
    INTO       #backup_hiredate
    FROM       capspay.Pr_Invoice_Group igrp
    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                              AND igrp.is_deleted = 0
                                              AND igrp.is_error = 0
                                              AND igrp.is_sent_to_accounting = 1
                                              AND paysht.is_deleted = 0
    INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                 AND hed.is_deleted = 0
    INNER JOIN CapsPay.tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                AND tcg.is_deleted = 0
	LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
    WHERE      igrp.eor_id = @P_Eor_Id
               --AND (@P_Invoice_Group_From IS NULL
               --      OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
               --AND (@P_Invoice_Date_From IS NULL
               --      OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
			   AND igrp.pay_date <= @P_Invoice_Date_To
			   AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
    GROUP      BY
      paysht.eor_employee_id;

   CREATE INDEX idx_backup_hiredate ON #backup_hiredate (eor_employee_id);

   /*
    -- final query
    INSERT INTO #final_out
                (record_type,
                 sort_order,
                 data)
    SELECT    '202EMPLPIM',
              concat(isnull(ssn, SPACE(9)), SPACE(1), workenddate, SPACE(1), verdiv),
              concat(CONVERT(CHAR(15), '202EMPLPIM'), RIGHT('           ' + CASE WHEN @P_EOR_ID = 1 THEN '17679' ELSE '17697' END, 16), CONVERT(CHAR(11), ssn), CONVERT(CHAR(64), ' '),
              CONVERT(CHAR(64), ssn),
              CONVERT(CHAR(4), 'C948'), CONVERT(CHAR(8), CONVERT(VARCHAR, pay_date, 112)), CONVERT(CHAR(64), first_name, 64), CONVERT(CHAR(64), middle_initial), CONVERT(CHAR(64), last_name),
              CONVERT(CHAR(12), ' '),
              CONVERT(CHAR(5), ' '), CONVERT(CHAR(8), CONVERT(VARCHAR, birth_date, 112)), CONVERT(CHAR(1), 'Y'), CONVERT(CHAR(12), verdiv), CONVERT(CHAR(64), occ_description),
              CONVERT(CHAR(1), empstatus),
			  /* most recent hire date */
              CASE WHEN hire_date IS NOT NULL THEN
                CONVERT(CHAR(8), CONVERT(VARCHAR, hire_date, 112))
              ELSE
                CONVERT(CHAR(8), CONVERT(VARCHAR, #backup_Hiredate.althiredate, 112))
              END,
			  /* employee status type */
			  CONVERT(CHAR(1), ' '), 
			  /* original hire date */
              CASE WHEN hire_date IS NOT NULL THEN
                    CONVERT(CHAR(8), CONVERT(VARCHAR, hire_date, 112))
                ELSE
                    CONVERT(CHAR(8), CONVERT(VARCHAR, #backup_Hiredate.althiredate, 112))
                END, 
				/* term date */
				CASE WHEN empstatus <> 'A' THEN
                        CONVERT(CHAR(8), CONVERT(VARCHAR, workenddate, 112))
                        ELSE
                        CONVERT(CHAR(8), '')
                    END, 
				/* term reason */
			 CASE WHEN empstatus <> 'A' THEN
                CONVERT(CHAR(2), '03')
                ELSE
                CONVERT(CHAR(2), ' ')
            END, 
			/* uctermreason */
            CASE    WHEN empstatus <> 'A' THEN
                    CONVERT(CHAR(10), '7680')
                ELSE
                    CONVERT(CHAR(10), ' ')
                END, 
			CASE
            WHEN empstatus <> 'A' THEN
                CONVERT(CHAR(8), CONVERT(VARCHAR, workenddate, 112))
            WHEN workenddate is not null THEN
				CONVERT(CHAR(8), CONVERT(VARCHAR, workenddate, 112))
			ELSE
                CONVERT(CHAR(8), '')
            END, 
			CONVERT(CHAR(2), work_state), CONVERT(CHAR(20), loc_name), RIGHT('     ' + eor.fed_id, 15), CONVERT(CHAR(15),
                                                                                                                                                               isnull(zzsui.account_number, '')),
              CONVERT(CHAR(8), ' '), CONVERT(CHAR(3), ' '), CONVERT(CHAR(2), ' '), CONVERT(CHAR(2), payfreq), CONVERT(CHAR(1), ' '), CONVERT(CHAR(1), ' '), CONVERT(CHAR(1), ' '),
              CONVERT(CHAR(20), 'HOME')
              , CONVERT(
              CHAR(60), #final_empinfo.addr_line_1), CONVERT(CHAR(60), isnull(#final_empinfo.addr_line_2, '')), CONVERT(CHAR(60), ' '), CONVERT(CHAR(60), #final_empinfo.city), CONVERT(CHAR(2), #final_empinfo.state),
              CONVERT(CHAR(16), #final_empinfo.zip),
              CONVERT(CHAR(2), ' '), CONVERT(CHAR(20), ' '), CONVERT(CHAR(64), ' '), CONVERT(CHAR(2777), ' '), CONVERT(CHAR(8), CONVERT(VARCHAR, birth_date, 112)), CONVERT(CHAR(1175), ' '),
              CONVERT(CHAR(1), ' '),
              CONVERT(CHAR(1), ' '), CONVERT(CHAR(1), ' '), CONVERT(CHAR(1), ' '), CONVERT(CHAR(1), ' '), CONVERT(CHAR(1), ' '), CONVERT(CHAR(1), ' '), CONVERT(CHAR(1), ' '), CONVERT(CHAR(1), ' '),
              CONVERT(CHAR(20), ' '))
    FROM      #final_empinfo
    LEFT JOIN #tmp_sui_acct zzsui ON #final_empinfo.work_state = zzsui.state
                                     AND zzsui.eor_id = @P_Eor_Id
    LEFT JOIN #backup_hiredate ON #final_empinfo.eor_employee_id = #backup_Hiredate.eor_employee_id
    JOIN      CapsPay.Aa_Eor eor ON eor.eor_id = @P_Eor_Id
    ORDER     BY
      ssn,
      workenddate;
	*/

    --emp info
    SELECT     DISTINCT
               paysht.eor_employee_id,
               emas.ssn
               --CASE
               --  WHEN emp.employee_type_id = 2 THEN
               --    'W'
               --  ELSE
               --    'E'
               --END AS verdiv
    INTO       #emppayinfo
    FROM       capspay.Pr_Invoice_Group igrp
    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                              AND igrp.is_deleted = 0
                                              AND igrp.is_error = 0
                                              AND igrp.is_sent_to_accounting = 1
                                              AND paysht.is_deleted = 0
    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.Is_Deleted = 0
	join capspay.aa_employee_type et
	on emp.employee_type_id = et.employee_type_id
	and et.is_deleted = 0
	and et.employee_type != 'CORP'
    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.Is_Deleted = 0
    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
														AND eadd.Is_Deleted = 0
														AND eadd.is_latest = 1
														AND eadd.addr_type = 'P'
    WHERE      (@P_Invoice_Group_From IS NULL
                 OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
               AND (@P_Invoice_Date_From IS NULL
                     OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
               AND igrp.eor_id = @P_Eor_Id
               --AND eadd.country = 'US'
               AND emas.ssn NOT LIKE '9%'

	CREATE INDEX idx_emp_pay_info ON #emppayinfo (eor_employee_id);

    -- ytd gross
    SELECT eor_employee_id,
		   pay_type,
		   work_state,
		   occ_description,
           SUM(grs) ytdgross
    INTO   #ytdgross
    FROM   (SELECT     paysht.eor_employee_id,
					   payty.pay_type,
					   tcg.work_state,
					   occ.description as occ_description,
                       SUM(tcg.g_gross) AS grs
            FROM       capspay.Pr_Invoice_Group igrp
            INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                      AND igrp.is_deleted = 0
                                                      AND igrp.is_error = 0
                                                      AND igrp.is_sent_to_accounting = 1
                                                      AND paysht.is_deleted = 0
            INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                         AND hed.is_deleted = 0
            INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                        AND tcg.is_deleted = 0
														--AND tcg.Is_Taxable = 1
			INNER JOIN capspay.Pr_Pay_Type payty ON tcg.pay_type_id = payty.pay_type_id AND payty.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
			INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id and occ.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																AND eadd.Is_Deleted = 0
																AND eadd.is_latest = 1
																AND eadd.addr_type = 'P'
			LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
            WHERE      (@P_Invoice_Group_From IS NULL
                         OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                       AND (@P_Invoice_Date_From IS NULL
                             OR igrp.pay_date BETWEEN @start_date_ytd AND @end_date)
                       AND igrp.eor_id = @P_Eor_Id
                       --AND eadd.country = 'US'
                       AND emas.ssn NOT LIKE '9%'
					   AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id,
			  payty.pay_type,
			  tcg.work_state,
			  occ.description
            UNION ALL
            SELECT     paysht.eor_employee_id,
					   payty.pay_type,
					   tce.work_state,
					   occ.description as occ_description,
                       SUM(tce.expense_amount) AS grs
            FROM       capspay.Pr_Invoice_Group igrp
            INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                      AND igrp.is_deleted = 0
                                                      AND igrp.is_error = 0
                                                      AND igrp.is_sent_to_accounting = 1
                                                      AND paysht.is_deleted = 0
            INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                         AND hed.is_deleted = 0
            INNER JOIN CapsPay.vw_tc_expense tce ON hed.timecard_header_id = tce.timecard_header_id
                                                 AND tce.is_deleted = 0
												 --AND tce.Is_Taxable = 1
			INNER JOIN capspay.Pr_Pay_Type payty ON tce.pay_type_id = payty.pay_type_id AND payty.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
			INNER JOIN capspay.Hg_Schedule_Occupation occ ON tce.schedule_occupation_id = occ.schedule_occupation_id and occ.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																AND eadd.Is_Deleted = 0
																AND eadd.is_latest = 1
																AND eadd.addr_type = 'P'
			LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
            WHERE      igrp.pay_date BETWEEN @start_date_ytd AND @end_date
                       AND igrp.eor_id = @P_Eor_Id
                       --AND eadd.country = 'US'
                       AND emas.ssn NOT LIKE '9%'
					   AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id,
			  payty.pay_type,
			  tce.work_state,
			  occ.description
            UNION ALL
            SELECT     paysht.eor_employee_id,
					   payty.pay_type,
					   tco.work_state,
					   occ.description as occ_description,
                       SUM(tco.other_pay_total_gross) AS grs
            FROM       capspay.Pr_Invoice_Group igrp
            INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                      AND igrp.is_deleted = 0
                                                      AND igrp.is_error = 0
                                                      AND igrp.is_sent_to_accounting = 1
                                                      AND paysht.is_deleted = 0
            INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                         AND hed.is_deleted = 0
            INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON hed.timecard_header_id = tco.timecard_header_id
                                                   AND tco.is_deleted = 0
												   --AND tco.Is_Taxable = 1
			INNER JOIN capspay.Pr_Pay_Type payty ON tco.pay_type_id = payty.pay_type_id AND payty.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
			INNER JOIN capspay.Hg_Schedule_Occupation occ ON tco.schedule_occupation_id = occ.schedule_occupation_id and occ.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																AND eadd.Is_Deleted = 0
																AND eadd.is_latest = 1
																AND eadd.addr_type = 'P'
			LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
            WHERE      igrp.pay_date BETWEEN @start_date_ytd AND @end_date
                       AND igrp.eor_id = @P_Eor_Id
                       --AND eadd.country = 'US'
                       AND emas.ssn NOT LIKE '9%'
					   AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id, 
			  payty.pay_type,
			  tco.work_state,
			  occ.description) zz
    GROUP  BY
      eor_employee_id,
	  pay_type,
	  work_state,
	  occ_description;

	CREATE INDEX idx_ytdgross ON #ytdgross (eor_employee_id);

    -- ytd gross by payment type
    SELECT eor_employee_id,
		   pay_type,
		   work_state,
		   occ_description,
           SUM(regpay) regpay,
           SUM(overtime) overtime,
           SUM(bonus) bonus,
           SUM(commpay) commpay,
           SUM(miscpay) miscpay
    INTO   #ytdgross_breakout
    FROM   (SELECT     paysht.eor_employee_id,
					   payty.pay_type,
					   tcg.work_state,
					   occ.description as occ_description,
                       SUM(CASE
                             WHEN payty.is_regular_pay = 1
                                  AND payty.is_overtime_pay = 0
								  AND payty.Is_Misc = 0
								  AND payty.Is_Other_Pay = 0
								  AND payty.Is_Expense = 0
                                  AND payty.description NOT LIKE '%bonus%'
                                  AND payty.description NOT LIKE '%commission%' THEN
                               tcg.g_gross
                             ELSE
                               0
                           END) regpay,
                       SUM(CASE
                             WHEN payty.is_overtime_pay = 1 THEN
                               tcg.g_gross
                             ELSE
                               0
                           END) overtime,
                       SUM(CASE
                             WHEN payty.description LIKE '%bonus%' THEN
                               tcg.g_gross
                             ELSE
                               0
                           END) bonus,
                       SUM(CASE
                             WHEN payty.description LIKE '%commission%' THEN
                               tcg.g_gross
                             ELSE
                               0
                           END) commpay,
                       SUM(CASE
                             WHEN -- payty.is_regular_pay = 0
							      (payty.Is_Misc = 1 OR payty.Is_Other_Pay = 1 or payty.Is_Expense = 1)
                                  AND payty.is_overtime_pay = 0
                                  AND payty.description NOT LIKE '%bonus%'
                                  AND payty.description NOT LIKE '%commission%' THEN
                               tcg.g_gross
                             ELSE
                               0
                           END) miscpay
            FROM       capspay.Pr_Invoice_Group igrp
            INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                      AND igrp.is_deleted = 0
                                                      AND igrp.is_error = 0
                                                      AND igrp.is_sent_to_accounting = 1
                                                      AND paysht.is_deleted = 0
            INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                         AND hed.is_deleted = 0
            INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                        AND tcg.is_deleted = 0
														AND tcg.Is_Taxable = 1
            INNER JOIN capspay.Pr_Pay_Type payty ON tcg.pay_type_id = payty.pay_type_id AND payty.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
			INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id and occ.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																AND eadd.Is_Deleted = 0
																AND eadd.is_latest = 1
																AND eadd.addr_type = 'P'
			LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
            WHERE      igrp.pay_date BETWEEN @start_date_ytd AND @end_date
                       AND igrp.eor_id = @P_Eor_Id
                       --AND eadd.country = 'US'
                       AND emas.ssn NOT LIKE '9%'
					   AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id,
			  payty.pay_type,
			  tcg.work_state,
			  occ.description
            UNION ALL
            SELECT     paysht.eor_employee_id,
					   payty.pay_type,
					   tce.work_state,
					   occ.description as occ_description,
                       SUM(CASE
                             WHEN payty.is_regular_pay = 1
                                  AND payty.is_overtime_pay = 0
								  AND payty.Is_Misc = 0
								  AND payty.Is_Expense = 0
								  AND payty.Is_Other_Pay = 0
                                  AND payty.description NOT LIKE '%bonus%'
                                  AND payty.description NOT LIKE '%commission%' THEN
                               tce.expense_amount
                             ELSE
                               0
                           END) regpay,
                       SUM(CASE
                             WHEN payty.is_overtime_pay = 1 THEN
                               tce.expense_amount
                             ELSE
                               0
                           END) overtime,
                       SUM(CASE
                             WHEN payty.description LIKE '%bonus%' THEN
                               tce.expense_amount
                             ELSE
                               0
                           END) bonus,
                       SUM(CASE
                             WHEN payty.description LIKE '%commission%' THEN
                               tce.expense_amount
                             ELSE
                               0
                           END) commpay,
                       SUM(CASE
                             WHEN (payty.Is_Misc = 1 OR payty.Is_Other_Pay = 1 or payty.Is_Expense = 1)
                                  AND payty.description NOT LIKE '%bonus%'
                                  AND payty.description NOT LIKE '%commission%' THEN
                               tce.expense_amount
                             ELSE
                               0
                           END) miscpay
            FROM       capspay.Pr_Invoice_Group igrp
            INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                      AND igrp.is_deleted = 0
                                                      AND igrp.is_error = 0
                                                      AND igrp.is_sent_to_accounting = 1
                                                      AND paysht.is_deleted = 0
            INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                         AND hed.is_deleted = 0
            INNER JOIN CapsPay.vw_tc_expense tce ON hed.timecard_header_id = tce.timecard_header_id
                                                 AND tce.is_deleted = 0
												 AND tce.Is_Taxable = 1
            INNER JOIN capspay.Pr_Pay_Type payty ON tce.pay_type_id = payty.pay_type_id AND payty.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
			INNER JOIN capspay.Hg_Schedule_Occupation occ ON tce.schedule_occupation_id = occ.schedule_occupation_id and occ.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																AND eadd.Is_Deleted = 0
																AND eadd.is_latest = 1
																AND eadd.addr_type = 'P'
			LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
            WHERE      igrp.pay_date BETWEEN @start_date_ytd AND @end_date
                       AND igrp.eor_id = @P_Eor_Id
                       --AND eadd.country = 'US'
                       AND emas.ssn NOT LIKE '9%'
					   AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id,
			  payty.pay_type,
			  tce.work_state,
			  occ.description
            UNION ALL
            SELECT     paysht.eor_employee_id,
					   payty.pay_type,
					   tco.work_state,
					   occ.description as occ_description,
                       SUM(CASE
                             WHEN payty.is_regular_pay = 1
                                  AND payty.is_overtime_pay = 0
								  AND payty.Is_Misc = 0
								  AND payty.Is_Expense = 0
								  AND payty.Is_Other_Pay = 0
                                  AND payty.description NOT LIKE '%bonus%'
                                  AND payty.description NOT LIKE '%commission%' THEN
                               tco.other_pay_total_gross
                             ELSE
                               0
                           END) regpay,
                       SUM(CASE
                             WHEN payty.is_overtime_pay = 1 THEN
                               tco.other_pay_total_gross
                             ELSE
                               0
                           END) overtime,
                       SUM(CASE
                             WHEN payty.description LIKE '%bonus%' THEN
                               tco.other_pay_total_gross
                             ELSE
                               0
                           END) bonus,
                       SUM(CASE
                             WHEN payty.description LIKE '%commission%' THEN
                               tco.other_pay_total_gross
                             ELSE
                               0
                           END) commpay,
                       SUM(CASE
                             WHEN (payty.Is_Misc = 1 OR payty.Is_Other_Pay = 1 or payty.Is_Expense = 1)
                                  AND payty.is_overtime_pay = 0
                                  AND payty.description NOT LIKE '%bonus%'
                                  AND payty.description NOT LIKE '%commission%' THEN
                               tco.other_pay_total_gross
                             ELSE
                               0
                           END) miscpay
            FROM       capspay.Pr_Invoice_Group igrp
            INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                      AND igrp.is_deleted = 0
                                                      AND igrp.is_error = 0
                                                      AND igrp.is_sent_to_accounting = 1
                                                      AND paysht.is_deleted = 0
            INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                         AND hed.is_deleted = 0
            INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON hed.timecard_header_id = tco.timecard_header_id
                                                   AND tco.is_deleted = 0
												   AND tco.Is_Taxable = 1
            INNER JOIN capspay.Pr_Pay_Type payty ON tco.pay_type_id = payty.pay_type_id AND payty.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
			INNER JOIN capspay.Hg_Schedule_Occupation occ ON tco.schedule_occupation_id = occ.schedule_occupation_id and occ.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																AND eadd.is_deleted = 0
																AND eadd.is_latest = 1
																AND eadd.addr_type = 'P'
			LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
																AND tcha.is_deleted = 0
            WHERE      igrp.pay_date BETWEEN @start_date_ytd AND @end_date
                       AND igrp.eor_id = @P_Eor_Id
                       --AND eadd.country = 'US'
                       AND emas.ssn NOT LIKE '9%'
					   AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id, 
			  payty.pay_type,
			  tco.work_state,
			  occ.description) zz
    GROUP  BY
      eor_employee_id,
	  pay_type,
	  work_state,
	  occ_description;
	  
	CREATE INDEX idx_ytdgross_breakout ON #ytdgross_breakout (eor_employee_id);

	/* for testing 
	SELECT		hed.Eor_Employee_Id, 
				paysht.pay_sheet_id,
				occ.Occupation_Id,
				occ.Schedule_Occupation_Id,
				hed.Pay_Rate as rate, 
				hed.Rate_Units AS rate_units,         
				socc.description as occ_description,
				CONVERT(VARCHAR, igrp.pay_date, 112) AS pasofdate
	--INTO #ps_pay_rate
    FROM       capspay.Pr_Invoice_Group igrp
    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                AND igrp.is_deleted = 0
                                                AND igrp.is_error = 0
                                                AND igrp.is_sent_to_accounting = 1
                                                AND paysht.is_deleted = 0
    INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
												AND hed.is_deleted = 0
    INNER JOIN capspay.Em_Occupation occ ON hed.Occupation_Id = occ.Occupation_Id
												AND occ.is_deleted = 0
	INNER JOIN capspay.Hg_Schedule_Occupation socc ON occ.schedule_occupation_id = socc.schedule_occupation_id 
												AND socc.Is_Deleted = 0
	LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
    WHERE
        (@P_Invoice_Group_From IS NULL
			OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
        AND (@P_Invoice_Date_From IS NULL
            OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
        AND igrp.eor_id = @P_Eor_Id
		AND (tcha.adjustment_type is null or tcha.adjustment_type NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
	*/

	-- get max pay rate for the period by employee
    SELECT		hed.Eor_Employee_Id, 
				--socc.description as occ_description,            
				--MAX(paysht.pay_sheet_id) AS pay_sheet_id,
				--CONVERT(VARCHAR, MAX(igrp.pay_date), 112) AS pasofdate
				--CONVERT(VARCHAR, igrp.pay_date, 112) AS pasofdate,
				MAX(hed.Pay_Rate) as rate, 
				MAX(hed.Rate_Units) AS rate_units
	INTO #pe_pay_rate
    FROM       capspay.Pr_Invoice_Group igrp
    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                AND igrp.is_deleted = 0
                                                AND igrp.is_error = 0
                                                AND igrp.is_sent_to_accounting = 1
                                                AND paysht.is_deleted = 0
    INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
												AND hed.is_deleted = 0
 --   INNER JOIN capspay.Em_Occupation occ ON hed.Occupation_Id = occ.Occupation_Id
	--											AND occ.is_deleted = 0
	--INNER JOIN capspay.Hg_Schedule_Occupation socc ON occ.schedule_occupation_id = socc.schedule_occupation_id 
	--											AND socc.Is_Deleted = 0
	LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
    WHERE
        (@P_Invoice_Group_From IS NULL
			OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
        AND (@P_Invoice_Date_From IS NULL
            OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
        AND igrp.eor_id = @P_Eor_Id
		AND (tcha.adjustment_type is null or tcha.adjustment_type NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
	GROUP BY hed.Eor_Employee_Id--, socc.description, igrp.pay_date;

/* not used                       
    -- RATE : TC_TIMECARD_GROSS
    SELECT     zz.eor_employee_id,
			   zz.pay_type,
               tcg.g_calc_pay_rate AS rate,
			   SPACE(5) AS rate_units,
               paysht.pay_sheet_id,
               CONVERT(VARCHAR, MAX(ig.pay_date), 112) AS pasofdate
    INTO       #rate1
    FROM       (SELECT     paysht.eor_employee_id,
						   payty.pay_type,
                           MAX(tcg.timecard_gross_id) AS tcgid
                FROM       capspay.Pr_Invoice_Group igrp
                INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                          AND igrp.is_deleted = 0
                                                          AND igrp.is_error = 0
                                                          AND igrp.is_sent_to_accounting = 1
                                                          AND paysht.is_deleted = 0
                INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                             AND hed.is_deleted = 0
                INNER JOIN CapsPay.tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                            AND tcg.is_deleted = 0
                INNER JOIN capspay.Pr_Pay_Type payty ON tcg.pay_type_id = payty.pay_type_id AND payty.is_deleted = 0
                INNER JOIN capspay.Su_Location loc ON tcg.location_id = loc.location_id AND loc.is_deleted = 0
                INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
				join capspay.aa_employee_type et
				on emp.employee_type_id = et.employee_type_id
				and et.is_deleted = 0
				and et.employee_type != 'CORP'
                INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
                INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON paysht.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
																	AND eadd.is_latest = 1
																	AND eadd.addr_type = 'P'
				LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                WHERE
                 (@P_Invoice_Group_From IS NULL
					OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                 AND (@P_Invoice_Date_From IS NULL
                       OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
                 AND igrp.eor_id = @P_Eor_Id
                 AND tcg.g_calc_pay_rate <> 0
                 --AND eadd.country = 'us'
                 --AND loc.country = 'us'
                 AND emas.ssn NOT LIKE '9%'
				 AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
                GROUP      BY
                 paysht.eor_employee_id, payty.pay_type) zz
    INNER JOIN CapsPay.tc_timecard_gross tcg ON zz.tcgid = tcg.timecard_gross_id
    INNER JOIN capspay.Tc_Timecard_Header hed ON tcg.timecard_header_id = hed.timecard_header_id
                                                 AND hed.is_deleted = 0
    INNER JOIN capspay.Ps_Pay_Sheet paysht ON hed.pay_sheet_id = paysht.pay_sheet_id
                                              AND paysht.is_deleted = 0
    INNER JOIN capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = paysht.invoice_group_id
                                              AND ig.is_deleted = 0
	LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
    WHERE (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
    GROUP      BY
      zz.eor_employee_id,
	  zz.pay_type,
      tcg.g_calc_pay_rate,
      paysht.pay_sheet_id;

	CREATE INDEX idx_rate1 ON #rate1 (eor_employee_id, pay_sheet_id);

    -- RATE : TC_EXPENSE
    SELECT     zz.eor_employee_id,
			   zz.pay_type,
               tce.expense_rate AS rate,
			   SPACE(5) AS rate_units,
               paysht.pay_sheet_id,
               CONVERT(VARCHAR, MAX(ig.pay_date), 112) AS pasofdate
    INTO       #rate2
    FROM       (SELECT     paysht.eor_employee_id,
						   payty.pay_type,
                           MAX(tce.timecard_expense_id) AS tceid
                FROM       capspay.Pr_Invoice_Group igrp
                INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                          AND igrp.is_deleted = 0
                                                          AND igrp.is_error = 0
                                                          AND igrp.is_sent_to_accounting = 1
                                                          AND paysht.is_deleted = 0
                INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                             AND hed.is_deleted = 0
                INNER JOIN CapsPay.tc_expense tce ON hed.timecard_header_id = tce.timecard_header_id
                                                     AND tce.is_deleted = 0
                INNER JOIN capspay.Pr_Pay_Type payty ON tce.pay_type_id = payty.pay_type_id AND payty.is_deleted = 0
                INNER JOIN capspay.Su_Location loc ON hed.location_id = loc.location_id AND loc.is_deleted = 0
                INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
				join capspay.aa_employee_type et
				on emp.employee_type_id = et.employee_type_id
				and et.is_deleted = 0
				and et.employee_type != 'CORP'
                INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
                INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON paysht.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
																	AND eadd.is_latest = 1
																	AND eadd.addr_type = 'P'
				LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                WHERE
                 (@P_Invoice_Group_From IS NULL
                   OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                 AND (@P_Invoice_Date_From IS NULL
                       OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
                 AND igrp.eor_id = @P_Eor_Id
                 --AND eadd.country = 'us'
                 --AND loc.country = 'us'
                 AND emas.ssn NOT LIKE '9%'
                 AND paysht.eor_employee_id NOT IN (SELECT DISTINCT
                                                           eor_employee_id
                                                    FROM   #rate1)
				AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
                GROUP      BY
                 paysht.eor_employee_id, payty.pay_type) zz
    INNER JOIN CapsPay.tc_expense tce ON zz.tceid = tce.timecard_expense_id
    INNER JOIN capspay.Tc_Timecard_Header hed ON tce.timecard_header_id = hed.timecard_header_id
                                                 AND hed.is_deleted = 0
    INNER JOIN capspay.Ps_Pay_Sheet paysht ON hed.pay_sheet_id = paysht.pay_sheet_id
                                              AND paysht.is_deleted = 0
    INNER JOIN capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = paysht.invoice_group_id
                                              AND ig.is_deleted = 0
	LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
	WHERE (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
    GROUP      BY
      zz.eor_employee_id,
	  zz.pay_type,
      tce.expense_rate,
      paysht.pay_sheet_id;

	CREATE INDEX idx_rate2 ON #rate2 (eor_employee_id, pay_sheet_id);

    -- RATE : TC_OTHER_PAY
    SELECT     zz.eor_employee_id,
			   zz.pay_type,
               tco.other_pay_rate AS rate,
			   SPACE(5) AS rate_units,
               paysht.pay_sheet_id,
               CONVERT(VARCHAR, MAX(paysht.pay_date), 112) AS pasofdate
    INTO       #rate3
    FROM       (SELECT     paysht.eor_employee_id,
						   payty.pay_type,
                           MAX(tco.timecard_other_pay_id) AS tcoid
                FROM       capspay.Pr_Invoice_Group igrp
                INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                          AND igrp.is_deleted = 0
                                                          AND igrp.is_error = 0
                                                          AND igrp.is_sent_to_accounting = 1
                                                          AND paysht.is_deleted = 0
                INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                             AND hed.is_deleted = 0
                INNER JOIN CapsPay.Tc_Other_Pay tco ON hed.timecard_header_id = tco.timecard_header_id
                                                       AND tco.is_deleted = 0
                INNER JOIN capspay.Pr_Pay_Type payty ON tco.pay_type_id = payty.pay_type_id AND payty.is_deleted = 0
                INNER JOIN capspay.Su_Location loc ON hed.location_id = loc.location_id AND loc.is_deleted = 0
                INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
				join capspay.aa_employee_type et
				on emp.employee_type_id = et.employee_type_id
				and et.is_deleted = 0
				and et.employee_type != 'CORP'
                INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
                INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON paysht.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
																	AND eadd.is_latest = 1
																	AND eadd.addr_type = 'P'
				LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                WHERE
                 (@P_Invoice_Group_From IS NULL
                   OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                 AND (@P_Invoice_Date_From IS NULL
                       OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
                 AND igrp.eor_id = @P_Eor_Id
                 --AND eadd.country = 'us'
                 --AND loc.country = 'us'
                 AND emas.ssn NOT LIKE '9%'
                 AND paysht.eor_employee_id NOT IN (SELECT DISTINCT
                                                           eor_employee_id
                                                    FROM   #rate1)
                 AND paysht.eor_employee_id NOT IN (SELECT DISTINCT
                                                           eor_employee_id
                                                    FROM   #rate2)
				AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
                GROUP      BY
                 paysht.eor_employee_id, payty.pay_type) zz
    INNER JOIN CapsPay.Tc_Other_Pay tco ON zz.tcoid = tco.timecard_other_pay_id
    INNER JOIN capspay.Tc_Timecard_Header hed ON tco.timecard_header_id = hed.timecard_header_id
                                                 AND hed.is_deleted = 0
    INNER JOIN capspay.Ps_Pay_Sheet paysht ON hed.pay_sheet_id = paysht.pay_sheet_id
                                              AND paysht.is_deleted = 0
	LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
    WHERE (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
    GROUP      BY
      zz.eor_employee_id,
	  zz.pay_type,
      tco.other_pay_rate,
      paysht.pay_sheet_id;

	CREATE INDEX idx_rate3 ON #rate3 (eor_employee_id, pay_sheet_id);
*/

    -- CALC RATE
    SELECT	eor_employee_id,
			--pasofdate pasofdate,
			CAST(ROUND(rate, 2) AS DECIMAL(22, 2)) payrate,
			Rate_Units,
			CASE 
                WHEN isnull(Rate_Units, '') = 'A' THEN
                '01'
                WHEN isnull(Rate_Units, '') = 'BW' THEN
                '06'
                WHEN isnull(Rate_Units, '') = 'D' THEN
                '08'
                WHEN isnull(Rate_Units, '') = 'M' THEN
                '04'
                WHEN isnull(Rate_Units, '') = 'Q' THEN
                '09'
                WHEN isnull(Rate_Units, '') = 'SA' THEN
                '02'
                WHEN isnull(Rate_Units, '') = 'SM' THEN
                '05'
                --WHEN isnull(Rate_Units, '') = 'W' THEN
                --'07'
                ELSE
                '07'	--default to weekly
            END AS payfreq
    INTO   #calcrate
    FROM   #pe_pay_rate
   --	   (SELECT distinct *
   --         FROM	 #rate1
   --         UNION ALL
   --         SELECT *
   --         FROM   #rate2
   --         UNION ALL
   --         SELECT *
   --         FROM   #rate3
   --      ) xx

	CREATE INDEX idx_calcrate ON #calcrate (eor_employee_id);

    -- ytd breakout by payment type	
    SELECT     #emppayinfo.eor_employee_id,
               #emppayinfo.ssn AS ssn,
               --#emppayinfo.verdiv,
               --#calcrate.pasofdate AS pasofdate,
               #calcrate.payrate,
			   #ytdgross_breakout.pay_type,
               #ytdgross_breakout.regpay AS base_1,
               #ytdgross_breakout.overtime AS ot_1,
               #ytdgross_breakout.bonus AS bon_1,
               #ytdgross_breakout.commpay AS com_1,
               #ytdgross_breakout.miscpay AS other_1,
               #ytdgross.ytdgross AS total_1
    INTO       #final_ytd_breakout
    FROM       #emppayinfo
    INNER JOIN #ytdgross ON #emppayinfo.eor_employee_id = #ytdgross.eor_employee_id
    INNER JOIN #ytdgross_breakout ON #ytdgross.eor_employee_id = #ytdgross_breakout.eor_employee_id and #ytdgross.pay_type = #ytdgross_breakout.pay_type
    INNER JOIN #calcrate ON #ytdgross.eor_employee_id = #calcrate.eor_employee_id --and #ytdgross.pay_type = #calcrate.pay_type
	--WHERE #emppayinfo.Eor_employee_id = 1830953

	/*
    INSERT INTO #final_out
                (record_type,
                 sort_order,
                 data)
    SELECT '210EMPLPAYINFO',
           concat(isnull(ssn, SPACE(9)), SPACE(1), pasofdate, SPACE(1), verdiv),
           concat(CONVERT(CHAR(15), '210EMPLPAYINFO'), RIGHT('           ' + CASE WHEN @P_Eor_Id = 1 THEN '17679' ELSE '17697' END, 16), CONVERT(CHAR(11), ssn), CONVERT(CHAR(64), ''),
           RIGHT('     ' + eor.fed_id, 15), CONVERT(CHAR(12), verdiv), CONVERT(CHAR(1), 'N'), CONVERT(CHAR(8), pasofdate), CONVERT(CHAR(3), ''), CONVERT(CHAR(1), ''), CONVERT(CHAR(30), ''),
           CONVERT(CHAR(8), ''),
           CONVERT(
           CHAR(8), ''), CONVERT(CHAR(1), ''), CONVERT(CHAR(12), ''), CONVERT(CHAR(30), ''), CONVERT(CHAR(30), ''), CONVERT(CHAR(20), ''), CONVERT(CHAR(2), ''), CONVERT(CHAR(10), ''),
           CONVERT(CHAR(2), '')
           ,
           CONVERT(CHAR(10), ''), CONVERT(CHAR(6), ''), CONVERT(CHAR(1), ''), CONVERT(CHAR(15), ''), CONVERT(CHAR(8), ''), CONVERT(CHAR(11), ''), CONVERT(CHAR(8), ''), CONVERT(CHAR(11), ''),
           CONVERT(CHAR(1), '')
           , CONVERT(CHAR(1), ''), CONVERT(CHAR(1), ''), CONVERT(CHAR(4), ''), CONVERT(CHAR(8), ''), CONVERT(CHAR(8), ''), CONVERT(CHAR(13), payrate), CONVERT(CHAR(2), '09'), CONVERT(CHAR(8), ''),
           CONVERT(CHAR(2), ''), CONVERT(CHAR(8), pasofdate), CONVERT(CHAR(11), base_1), CONVERT(CHAR(11), ot_1), CONVERT(CHAR(11), bon_1), CONVERT(CHAR(11), com_1), CONVERT(CHAR(11), other_1),
           CONVERT(CHAR(13), total_1), CONVERT(CHAR(8), ''), CONVERT(CHAR(11), ''), CONVERT(CHAR(11), ''), CONVERT(CHAR(11), ''), CONVERT(CHAR(11), ''), CONVERT(CHAR(11), ''), CONVERT(CHAR(13), ''),
           CONVERT(CHAR(8), ''), CONVERT(CHAR(11), ''), CONVERT(CHAR(11), ''), CONVERT(CHAR(11), ''), CONVERT(CHAR(11), ''), CONVERT(CHAR(11), ''), CONVERT(CHAR(13), ''), CONVERT(CHAR(4), 'C948'),
           CONVERT(CHAR(1), ''), CONVERT(CHAR(1), ''), CONVERT(CHAR(1), ''), CONVERT(CHAR(1), ''), CONVERT(CHAR(1), ''), CONVERT(CHAR(1), ''))
    FROM   #final_ytd_breakout
    JOIN   CapsPay.Aa_Eor eor ON eor.eor_id = @P_Eor_Id
    ORDER  BY
      ssn,
      pasofdate;
	*/

    -- paysheet start and end	 date
    SELECT     paysht.eor_employee_id,
               paysht.pay_sheet_id,
               --DATEADD(wk, DATEDIFF(wk, 0, MAX(tcg.work_end_date)), 5) wkend
			   MIN(tcg.work_start_date) as work_start_date,
			   MAX(tcg.work_end_date) as work_end_date
    INTO       #wedate
    FROM       capspay.Pr_Invoice_Group igrp
    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                              AND igrp.is_deleted = 0
                                              AND igrp.is_error = 0
                                              AND igrp.is_sent_to_accounting = 1
                                              AND paysht.is_deleted = 0
    INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                 AND hed.is_deleted = 0
    INNER JOIN CapsPay.tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                AND tcg.is_deleted = 0
    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id and emp.Is_Deleted = 0
	join capspay.aa_employee_type et
	on emp.employee_type_id = et.employee_type_id
	and et.is_deleted = 0
	and et.employee_type != 'CORP'
    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id and emas.Is_Deleted = 0
    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
														AND eadd.is_deleted = 0
														AND eadd.is_latest = 1
														AND eadd.addr_type = 'P'
	LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
    WHERE
      (@P_Invoice_Group_From IS NULL
        OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
      AND (@P_Invoice_Date_From IS NULL
            OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
      AND igrp.eor_id = @P_EOR_ID
      --AND eadd.country = 'US'
      AND emas.ssn NOT LIKE '9%'
      AND tcg.work_end_date IS NOT NULL
	  AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
    GROUP      BY
      paysht.eor_employee_id,
      paysht.pay_sheet_id
    UNION
    SELECT     zz.eor_employee_id,
               zz.pay_sheet_id,
               --DATEADD(wk, DATEDIFF(wk, 0, MAX(tcd.g_date)), 5) wkend
			   MIN(tcd.g_date) as work_start_date,
			   MAX(tcd.g_date) as work_end_date
    FROM       (SELECT     DISTINCT
                           paysht.eor_employee_id,
                           paysht.pay_sheet_id
                FROM       capspay.Pr_Invoice_Group igrp
                INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                          AND igrp.is_deleted = 0
                                                          AND igrp.is_error = 0
                                                          AND igrp.is_sent_to_accounting = 1
                                                          AND paysht.is_deleted = 0
                INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                             AND hed.is_deleted = 0
                INNER JOIN CapsPay.tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                            AND tcg.is_deleted = 0
                INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id and emp.Is_Deleted = 0
				join capspay.aa_employee_type et
				on emp.employee_type_id = et.employee_type_id
				and et.is_deleted = 0
				and et.employee_type != 'CORP'
                INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id and emas.Is_Deleted = 0
                INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
																	AND eadd.is_latest = 1
																	AND eadd.addr_type = 'P'
				LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                WHERE
                 (@P_Invoice_Group_From IS NULL
                   OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                 AND (@P_Invoice_Date_From IS NULL
                       OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
                 AND igrp.eor_id = @P_Eor_Id
                 --AND eadd.country = 'US'
                 AND emas.ssn NOT LIKE '9%'
                 AND tcg.work_end_date IS NULL
				 AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
			) zz
    INNER JOIN capspay.Tc_Timecard_Header hed ON zz.pay_sheet_id = hed.pay_sheet_id
                                                 AND hed.is_deleted = 0
    INNER JOIN capspay.Tc_Timecard_Day tcd ON hed.timecard_header_id = tcd.timecard_header_id
                                              AND tcd.is_deleted = 0
    GROUP      BY
      zz.eor_employee_id,
      zz.pay_sheet_id;

	CREATE INDEX idx_wedate ON #wedate (eor_employee_id, pay_sheet_id);

    -- paysheet gross
    SELECT eor_employee_id,
           pay_sheet_id,
           --verdiv,
           pay_date,
		   pay_type,
		   work_state,
		   occ_description,
           SUM(grs) gross
    INTO   #gross
    FROM   (SELECT     paysht.eor_employee_id,
                       paysht.pay_sheet_id,
                       --CASE
                       --  WHEN emp.employee_type_id = 2 THEN
                       --    'W'
                       --  ELSE
                       --    'E'
                       --END AS verdiv,
                       igrp.pay_date,
					   payty.pay_type,
					   tcg.work_state,
					   occ.Description as occ_description,
                       SUM(tcg.g_gross) AS grs
            FROM       capspay.Pr_Invoice_Group igrp
            INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                      AND igrp.is_deleted = 0
                                                      AND igrp.is_error = 0
                                                      AND igrp.is_sent_to_accounting = 1
                                                      AND paysht.is_deleted = 0
            INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                      AND hed.is_deleted = 0
            INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                      AND tcg.is_deleted = 0
			INNER JOIN capspay.Pr_Pay_Type payty ON tcg.pay_type_id = payty.pay_type_id AND payty.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
			INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id and occ.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
																	AND eadd.is_latest = 1
																	AND eadd.addr_type = 'P'
			LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
            WHERE
              (@P_Invoice_Group_From IS NULL
                OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
              AND (@P_Invoice_Date_From IS NULL
                    OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
              AND igrp.eor_id = @P_EOR_ID
              --AND eadd.country = 'US'
              AND emas.ssn NOT LIKE '9%'
			  AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id,
              paysht.pay_sheet_id,
              --CASE
              --  WHEN emp.employee_type_id = 2 THEN
              --    'W'
              --  ELSE
              --    'E'
              --END,
              igrp.pay_date,
			  payty.pay_type,
			  tcg.work_state,
			  occ.description
            UNION ALL
            SELECT     paysht.eor_employee_id,
                       paysht.pay_sheet_id,
                       --CASE
                       --  WHEN emp.employee_type_id = 2 THEN
                       --    'W'
                       --  ELSE
                       --    'E'
                       --END AS verdiv,
                       igrp.pay_date,
					   payty.pay_type,
					   tce.work_state,
					   occ.Description as occ_description,
                       SUM(tce.expense_amount) AS grs
            FROM       capspay.Pr_Invoice_Group igrp
            INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                      AND igrp.is_deleted = 0
                                                      AND igrp.is_error = 0
                                                      AND igrp.is_sent_to_accounting = 1
                                                      AND paysht.is_deleted = 0
            INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                      AND hed.is_deleted = 0
            INNER JOIN CapsPay.vw_tc_expense tce ON hed.timecard_header_id = tce.timecard_header_id
													  AND tce.is_deleted = 0
			INNER JOIN capspay.Pr_Pay_Type payty ON tce.Pay_Type_Id = payty.pay_type_id AND payty.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
			INNER JOIN capspay.Hg_Schedule_Occupation occ ON tce.schedule_occupation_id = occ.schedule_occupation_id and occ.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
																	AND eadd.is_latest = 1
																	AND eadd.addr_type = 'P'
			LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
            WHERE
              (@P_Invoice_Group_From IS NULL
                OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
              AND (@P_Invoice_Date_From IS NULL
                    OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
              AND igrp.eor_id = @P_EOR_ID
              --AND eadd.country = 'US'
              AND emas.ssn NOT LIKE '9%'
			  AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id,
              paysht.pay_sheet_id,
              --CASE
              --  WHEN emp.employee_type_id = 2 THEN
              --    'W'
              --  ELSE
              --    'E'
              --END,
              igrp.pay_date,
			  payty.pay_type,
			  tce.work_state,
			  occ.description
            UNION ALL
            SELECT     paysht.eor_employee_id,
                       paysht.pay_sheet_id,
                       --CASE
                       --  WHEN emp.employee_type_id = 2 THEN
                       --    'W'
                       --  ELSE
                       --    'E'
                       --END AS verdiv,
                       igrp.pay_date,
					   payty.pay_type,
					   tco.work_state,
					   occ.Description as occ_description,
                       SUM(tco.other_pay_total_gross) AS grs
            FROM       capspay.Pr_Invoice_Group igrp
            INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                      AND igrp.is_deleted = 0
                                                      AND igrp.is_error = 0
                                                      AND igrp.is_sent_to_accounting = 1
                                                      AND paysht.is_deleted = 0
            INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                         AND hed.is_deleted = 0
            INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON hed.timecard_header_id = tco.timecard_header_id
                                                   AND tco.is_deleted = 0
			INNER JOIN capspay.Pr_Pay_Type payty ON tco.Pay_Type_Id = payty.pay_type_id AND payty.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
			INNER JOIN capspay.Hg_Schedule_Occupation occ ON tco.schedule_occupation_id = occ.schedule_occupation_id and occ.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
																	AND eadd.is_latest = 1
																	AND eadd.addr_type = 'P'
			LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
            WHERE
              (@P_Invoice_Group_From IS NULL
                OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
              AND (@P_Invoice_Date_From IS NULL
                    OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
              AND igrp.eor_id = @P_EOR_ID
              --AND eadd.country = 'US'
              AND emas.ssn NOT LIKE '9%'
			  AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id,
              paysht.pay_sheet_id,
              --CASE
              --  WHEN emp.employee_type_id = 2 THEN
              --    'W'
              --  ELSE
              --    'E'
              --END,
              igrp.pay_date, 
			  payty.pay_type,
			  tco.work_state,
			  occ.description) zz
    GROUP  BY
      eor_employee_id,
      pay_sheet_id,
      --verdiv,
      pay_date,
	  pay_type,
	  work_state,
	  occ_description
    ORDER  BY
      eor_employee_id,
      pay_sheet_id,
      --verdiv,
      pay_date,
	  pay_type,
	  occ_description;

	CREATE INDEX idx_gross ON #gross (eor_employee_id, pay_sheet_id);

	/* don't need NET and Deductions for Experian
    -- NET 
    SELECT     paysht.eor_employee_id,
               paysht.pay_sheet_id,
               igrp.pay_date,
               SUM(paysht.net_amount) net
    INTO       #net
    FROM       capspay.Pr_Invoice_Group igrp
    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                              AND igrp.is_deleted = 0
                                              AND igrp.is_error = 0
                                              AND igrp.is_sent_to_accounting = 1
                                              AND paysht.is_deleted = 0
    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id and emp.Is_Deleted = 0
	join capspay.aa_employee_type et
	on emp.employee_type_id = et.employee_type_id
	and et.is_deleted = 0
	and et.employee_type != 'CORP'
    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id and emas.Is_Deleted = 0
    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
														AND eadd.is_deleted = 0
														AND eadd.is_latest = 1
														AND eadd.addr_type = 'P'
    WHERE
      (@P_Invoice_Group_From IS NULL
        OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
      AND (@P_Invoice_Date_From IS NULL
            OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
      AND igrp.eor_id = @P_EOR_ID
      --AND eadd.country = 'us'
      AND paysht.check_number IS NOT NULL
      AND emas.ssn NOT LIKE '9%'
    GROUP      BY
      paysht.eor_employee_id,
      paysht.pay_sheet_id,
      igrp.pay_date,
      paysht.net_amount
    ORDER      BY
      paysht.eor_employee_id,
      paysht.pay_sheet_id,
      igrp.pay_date,
      paysht.net_amount;

	CREATE INDEX idx_net ON #net (eor_employee_id, pay_sheet_id);

    -- Pension Deductions
    SELECT     paysht.eor_employee_id,
               paysht.pay_sheet_id,
               igrp.pay_date,
               SUM(CASE
                     WHEN dedty.description LIKE '%pension%' THEN
                       tcd.amount
                     ELSE
                       0
                   END) AS pended
    INTO       #deductions
    FROM       capspay.Pr_Invoice_Group igrp
    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                              AND igrp.is_deleted = 0
                                              AND igrp.is_error = 0
                                              AND igrp.is_sent_to_accounting = 1
                                              AND paysht.is_deleted = 0
    INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                 AND hed.is_deleted = 0
    INNER JOIN capspay.Tc_Timecard_Deduction tcd ON hed.timecard_header_id = tcd.timecard_header_id
                                                    AND tcd.is_deleted = 0
    INNER JOIN capspay.Pr_Deduction_Type dedty ON tcd.deduction_type_id = dedty.deduction_type_id
    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id and emp.Is_Deleted = 0
	join capspay.aa_employee_type et
	on emp.employee_type_id = et.employee_type_id
	and et.is_deleted = 0
	and et.employee_type != 'CORP'
    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id and emas.Is_Deleted = 0
    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
														AND eadd.is_deleted = 0
														AND eadd.is_latest = 1
														AND eadd.addr_type = 'P'
	LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
    WHERE
      (@P_Invoice_Group_From IS NULL
        OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
      AND (@P_Invoice_Date_From IS NULL
            OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
      AND igrp.eor_id = @P_EOR_ID
      AND paysht.check_number IS NOT NULL
      --AND eadd.country = 'us'
      AND emas.ssn NOT LIKE '9%'
	  AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
    GROUP      BY
      paysht.eor_employee_id,
      paysht.pay_sheet_id,
      igrp.pay_date
    ORDER      BY
      paysht.eor_employee_id,
      paysht.pay_sheet_id,
      igrp.pay_date;
	
	CREATE INDEX idx_deductions ON #deductions (eor_employee_id, pay_sheet_id);
	*/

    -- Paytype amount breakouts
    SELECT eor_employee_id,
           pay_sheet_id,
           pay_date,
           work_state,
           --workloc,
		   pay_type,
		   occ_description,
           SUM(regpay) AS regpay,
           SUM(overtime) AS overtime,
           SUM(vacay) AS vacay,
           SUM(sickpay) AS sickpay,
           SUM(holiday) AS holiday,
           SUM(bonus) AS bonus,
           SUM(sevpay) AS sevpay,
           SUM(commpay) AS commpay,
           SUM(tippay) AS tippay,
           SUM(miscpay) AS miscpay
    INTO   #gross_breakout
    FROM   (SELECT     paysht.eor_employee_id,
                       paysht.pay_sheet_id,
                       igrp.pay_date,
                       CASE
                         WHEN loc.loc_state NOT IN ('AK', 'AL', 'AS', 'AR',
                                                    'AZ', 'CA', 'CO', 'CT',
                                                    'DC', 'DE', 'FL', 'FM',
                                                    'GA', 'GU', 'HI', 'IA',
                                                    'ID', 'IL', 'IN', 'KS',
                                                    'KY', 'LA', 'MA', 'MD',
                                                    'ME', 'MH', 'MI', 'MN',
                                                    'MO', 'MP', 'MS', 'MT',
                                                    'NC', 'ND', 'NE', 'NH',
                                                    'NJ', 'NM', 'NV', 'NY',
                                                    'OH', 'OK', 'OR', 'PA',
                                                    'PR', 'PW', 'RI', 'SC',
                                                    'SD', 'TN', 'TX', 'UT',
                                                    'VA', 'VI', 'VT', 'WA',
                                                    'WI', 'WV', 'WY') THEN
                           eadd.state
                         ELSE
                           loc.loc_state
                       END AS work_state,
                       --loc.loc_name AS workloc,
					   payty.pay_type,
					   occ.description as occ_description,
                       SUM(CASE
                             WHEN payty.is_regular_pay = 1
                                  AND payty.is_overtime_pay = 0
                                  AND payty.description NOT LIKE '%vacation%'
                                  AND payty.description NOT LIKE '%sick%'
                                  AND payty.description NOT LIKE '%holiday%'
                                  AND payty.description NOT LIKE '%bonus%'
                                  AND payty.description NOT LIKE '%severance%'
                                  AND payty.description NOT LIKE '%commission%'
                                  AND payty.description != 'tips' THEN
                               tcg.g_gross
                             ELSE
                               0
                           END) AS regpay,
                       SUM(CASE
                             WHEN payty.is_overtime_pay = 1 THEN
                               tcg.g_gross
                             ELSE
                               0
                           END) AS overtime,
                       SUM(CASE
                             WHEN payty.description LIKE '%vacation%' THEN
                               tcg.g_gross
                             ELSE
                               0
                           END) AS vacay,
                       SUM(CASE
                             WHEN payty.description LIKE '%sick%' THEN
                               tcg.g_gross
                             ELSE
                               0
                           END) AS sickpay,
                       SUM(CASE
                             WHEN payty.description LIKE '%holiday%' THEN
                               tcg.g_gross
                             ELSE
                               0
                           END) AS holiday,
                       SUM(CASE
                             WHEN payty.description LIKE '%bonus%' THEN
                               tcg.g_gross
                             ELSE
                               0
                           END) AS bonus,
                       SUM(CASE
                             WHEN payty.description LIKE '%severance%' THEN
                               tcg.g_gross
                             ELSE
                               0
                           END) AS sevpay,
                       SUM(CASE
                             WHEN payty.description LIKE '%commission%' THEN
                               tcg.g_gross
                             ELSE
                               0
                           END) AS commpay,
                       SUM(CASE
                             WHEN payty.description = 'tips' THEN
                               tcg.g_gross
                             ELSE
                               0
                           END) AS tippay,
                       SUM(CASE
                             WHEN payty.is_regular_pay = 0
                                  AND payty.is_overtime_pay = 0
                                  AND payty.description NOT LIKE '%vacation%'
                                  AND payty.description NOT LIKE '%sick%'
                                  AND payty.description NOT LIKE '%holiday%'
                                  AND payty.description NOT LIKE '%bonus%'
                                  AND payty.description NOT LIKE '%severance%'
                                  AND payty.description NOT LIKE '%commission%'
                                  AND payty.description != 'tips' THEN
                               tcg.g_gross
                             ELSE
                               0
                           END) AS miscpay
            FROM       capspay.Pr_Invoice_Group igrp
            INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                      AND igrp.is_deleted = 0
                                                      AND igrp.is_error = 0
                                                      AND igrp.is_sent_to_accounting = 1
                                                      AND paysht.is_deleted = 0
            INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                         AND hed.is_deleted = 0
            INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                        AND tcg.is_deleted = 0
            INNER JOIN capspay.Pr_Pay_Type payty ON tcg.pay_type_id = payty.pay_type_id AND payty.is_deleted = 0
            INNER JOIN capspay.Su_Location loc ON hed.location_id = loc.location_id AND loc.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
			INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id and occ.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																AND eadd.is_deleted = 0
																AND eadd.is_latest = 1
																AND eadd.addr_type = 'P'
			LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
            WHERE
              (@P_Invoice_Group_From IS NULL
                OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
              AND (@P_Invoice_Date_From IS NULL
                    OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
              AND igrp.eor_id = @P_EOR_ID
              --AND eadd.country = 'US'
              AND paysht.check_number IS NOT NULL
              AND emas.ssn NOT LIKE '9%'
  			  AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id,
              paysht.pay_sheet_id,
              igrp.pay_date,
              CASE
                WHEN loc.loc_state NOT IN ('AK', 'AL', 'AS', 'AR',
                                           'AZ', 'CA', 'CO', 'CT',
                                           'DC', 'DE', 'FL', 'FM',
                                           'GA', 'GU', 'HI', 'IA',
                                           'ID', 'IL', 'IN', 'KS',
                                           'KY', 'LA', 'MA', 'MD',
                                           'ME', 'MH', 'MI', 'MN',
                                           'MO', 'MP', 'MS', 'MT',
                                           'NC', 'ND', 'NE', 'NH',
                                           'NJ', 'NM', 'NV', 'NY',
                                           'OH', 'OK', 'OR', 'PA',
                                           'PR', 'PW', 'RI', 'SC',
                                           'SD', 'TN', 'TX', 'UT',
                                           'VA', 'VI', 'VT', 'WA',
                                           'WI', 'WV', 'WY') THEN
                  eadd.state
                ELSE
                  loc.loc_state
              END,
              --loc.loc_name,
			  payty.pay_type,
			  occ.description
            UNION ALL
            SELECT     paysht.eor_employee_id,
                       paysht.pay_sheet_id,
                       igrp.pay_date,
                       CASE
                         WHEN loc.loc_state NOT IN ('AK', 'AL', 'AS', 'AR',
                                                    'AZ', 'CA', 'CO', 'CT',
                                                    'DC', 'DE', 'FL', 'FM',
                                                    'GA', 'GU', 'HI', 'IA',
                                                    'ID', 'IL', 'IN', 'KS',
                                                    'KY', 'LA', 'MA', 'MD',
                                                    'ME', 'MH', 'MI', 'MN',
                                                    'MO', 'MP', 'MS', 'MT',
                                                    'NC', 'ND', 'NE', 'NH',
                                                    'NJ', 'NM', 'NV', 'NY',
                                                    'OH', 'OK', 'OR', 'PA',
                                                    'PR', 'PW', 'RI', 'SC',
                                                    'SD', 'TN', 'TX', 'UT',
                                                    'VA', 'VI', 'VT', 'WA',
                                                    'WI', 'WV', 'WY') THEN
                           eadd.state
                         ELSE
                           loc.loc_state
                       END AS work_state,
                       --loc.loc_name AS workloc,
					   payty.pay_type,
					   occ.description as occ_description,
                       SUM(CASE
                             WHEN payty.is_regular_pay = 1
								  and payty.Is_Other_Pay = 0
                                  AND payty.is_overtime_pay = 0
                                  AND payty.description NOT LIKE '%vacation%'
                                  AND payty.description NOT LIKE '%sick%'
                                  AND payty.description NOT LIKE '%holiday%'
                                  AND payty.description NOT LIKE '%bonus%'
                                  AND payty.description NOT LIKE '%severance%'
                                  AND payty.description NOT LIKE '%commission%'
                                  AND payty.description != 'tips' THEN
                               tce.expense_amount
                             ELSE
                               0
                           END) AS regpay,
                       SUM(CASE
                             WHEN payty.is_overtime_pay = 1 THEN
                               tce.expense_amount
                             ELSE
                               0
                           END) AS overtime,
                       SUM(CASE
                             WHEN payty.description LIKE '%vacation%' THEN
                               tce.expense_amount
                             ELSE
                               0
                           END) AS vacay,
                       SUM(CASE
                             WHEN payty.description LIKE '%sick%' THEN
                               tce.expense_amount
                             ELSE
                               0
                           END) AS sickpay,
                       SUM(CASE
                             WHEN payty.description LIKE '%holiday%' THEN
                               tce.expense_amount
                             ELSE
                               0
                           END) AS holiday,
                       SUM(CASE
                             WHEN payty.description LIKE '%bonus%' THEN
                               tce.expense_amount
                             ELSE
                               0
                           END) AS bonus,
                       SUM(CASE
                             WHEN payty.description LIKE '%severance%' THEN
                               tce.expense_amount
                             ELSE
                               0
                           END) AS sevpay,
                       SUM(CASE
                             WHEN payty.description LIKE '%commission%' THEN
                               tce.expense_amount
                             ELSE
                               0
                           END) AS commpay,
                       SUM(CASE
                             WHEN payty.description = 'tips' THEN
                               tce.expense_amount
                             ELSE
                               0
                           END) AS tippay,
                       SUM(CASE
                             WHEN payty.Is_Other_Pay = 1
                                  AND payty.description NOT LIKE '%vacation%'
                                  AND payty.description NOT LIKE '%sick%'
                                  AND payty.description NOT LIKE '%holiday%'
                                  AND payty.description NOT LIKE '%bonus%'
                                  AND payty.description NOT LIKE '%severance%'
                                  AND payty.description NOT LIKE '%commission%'
                                  AND payty.description != 'tips' THEN
                               tce.expense_amount
                             ELSE
                               0
                           END) AS miscpay
            FROM       capspay.Pr_Invoice_Group igrp
            INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                      AND igrp.is_deleted = 0
                                                      AND igrp.is_error = 0
                                                      AND igrp.is_sent_to_accounting = 1
                                                      AND paysht.is_deleted = 0
            INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                         AND hed.is_deleted = 0
            INNER JOIN CapsPay.vw_tc_expense tce ON hed.timecard_header_id = tce.timecard_header_id
                                                 AND tce.is_deleted = 0
            INNER JOIN capspay.Pr_Pay_Type payty ON tce.pay_type_id = payty.pay_type_id AND payty.is_deleted = 0
            INNER JOIN capspay.Su_Location loc ON hed.location_id = loc.location_id AND loc.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
			INNER JOIN capspay.Hg_Schedule_Occupation occ ON tce.schedule_occupation_id = occ.schedule_occupation_id and occ.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
                                                               AND eadd.is_latest = 1
                                                               AND eadd.addr_type = 'P'
			LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
            WHERE
              (@P_Invoice_Group_From IS NULL
                OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
              AND (@P_Invoice_Date_From IS NULL
                    OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
              AND igrp.eor_id = @P_EOR_ID
              --AND eadd.country = 'US'
              AND paysht.check_number IS NOT NULL
              AND emas.ssn NOT LIKE '9%'
  			  AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id,
              paysht.pay_sheet_id,
              igrp.pay_date,
              CASE
                WHEN loc.loc_state NOT IN ('AK', 'AL', 'AS', 'AR',
                                           'AZ', 'CA', 'CO', 'CT',
                                           'DC', 'DE', 'FL', 'FM',
                                           'GA', 'GU', 'HI', 'IA',
                                           'ID', 'IL', 'IN', 'KS',
                                           'KY', 'LA', 'MA', 'MD',
                                           'ME', 'MH', 'MI', 'MN',
                                           'MO', 'MP', 'MS', 'MT',
                                           'NC', 'ND', 'NE', 'NH',
                                           'NJ', 'NM', 'NV', 'NY',
                                           'OH', 'OK', 'OR', 'PA',
                                           'PR', 'PW', 'RI', 'SC',
                                           'SD', 'TN', 'TX', 'UT',
                                           'VA', 'VI', 'VT', 'WA',
                                           'WI', 'WV', 'WY') THEN
                  eadd.state
                ELSE
                  loc.loc_state
              END,
              --loc.loc_name,
			  payty.pay_type,
			  occ.description
            UNION ALL
            SELECT     paysht.eor_employee_id,
                       paysht.pay_sheet_id,
                       igrp.pay_date,
                       CASE
                         WHEN loc.loc_state NOT IN ('AK', 'AL', 'AS', 'AR',
                                                    'AZ', 'CA', 'CO', 'CT',
                                                    'DC', 'DE', 'FL', 'FM',
                                                    'GA', 'GU', 'HI', 'IA',
                                                    'ID', 'IL', 'IN', 'KS',
                                                    'KY', 'LA', 'MA', 'MD',
                                                    'ME', 'MH', 'MI', 'MN',
                                                    'MO', 'MP', 'MS', 'MT',
                                                    'NC', 'ND', 'NE', 'NH',
                                                    'NJ', 'NM', 'NV', 'NY',
                                                    'OH', 'OK', 'OR', 'PA',
                                                    'PR', 'PW', 'RI', 'SC',
                                                    'SD', 'TN', 'TX', 'UT',
                                                    'VA', 'VI', 'VT', 'WA',
                                                    'WI', 'WV', 'WY') THEN
                           eadd.state
                         ELSE
                           loc.loc_state
                       END AS work_state,
                       --loc.loc_name AS workloc,
					   payty.pay_type,
					   occ.description as occ_description,
                       SUM(CASE
                             WHEN payty.is_regular_pay = 1
                                  AND payty.is_overtime_pay = 0
                                  AND payty.description NOT LIKE '%vacation%'
                                  AND payty.description NOT LIKE '%sick%'
                                  AND payty.description NOT LIKE '%holiday%'
                                  AND payty.description NOT LIKE '%bonus%'
                                  AND payty.description NOT LIKE '%severance%'
                                  AND payty.description NOT LIKE '%commission%'
                                  AND payty.description != 'tips' THEN
                               tco.other_pay_total_gross
                             ELSE
                               0
                           END) AS regpay,
                       SUM(CASE
                             WHEN payty.is_overtime_pay = 1 THEN
                               tco.other_pay_total_gross
                             ELSE
                               0
                           END) AS overtime,
                       SUM(CASE
                             WHEN payty.description LIKE '%vacation%' THEN
                               tco.other_pay_total_gross
                             ELSE
                               0
                           END) AS vacay,
                       SUM(CASE
                             WHEN payty.description LIKE '%sick%' THEN
                               tco.other_pay_total_gross
                             ELSE
                               0
                           END) AS sickpay,
                       SUM(CASE
                             WHEN payty.description LIKE '%holiday%' THEN
                               tco.other_pay_total_gross
                             ELSE
                               0
                           END) AS holiday,
                       SUM(CASE
                             WHEN payty.description LIKE '%bonus%' THEN
                               tco.other_pay_total_gross
                             ELSE
                               0
                           END) AS bonus,
                       SUM(CASE
                             WHEN payty.description LIKE '%severance%' THEN
                               tco.other_pay_total_gross
                             ELSE
                               0
                           END) AS sevpay,
                       SUM(CASE
                             WHEN payty.description LIKE '%commission%' THEN
                               tco.other_pay_total_gross
                             ELSE
                               0
                           END) AS commpay,
                       SUM(CASE
                             WHEN payty.description = 'tips' THEN
                               tco.other_pay_total_gross
                             ELSE
                               0
                           END) AS tippay,
                       SUM(CASE
                             WHEN payty.is_regular_pay = 0
                                  AND payty.is_overtime_pay = 0
                                  AND payty.description NOT LIKE '%vacation%'
                                  AND payty.description NOT LIKE '%sick%'
                                  AND payty.description NOT LIKE '%holiday%'
                                  AND payty.description NOT LIKE '%bonus%'
                                  AND payty.description NOT LIKE '%severance%'
                                  AND payty.description NOT LIKE '%commission%'
                                  AND payty.description != 'tips' THEN
                               tco.other_pay_total_gross
                             ELSE
                               0
                           END) AS miscpay
            FROM       capspay.Pr_Invoice_Group igrp
            INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                      AND igrp.is_deleted = 0
                                                      AND igrp.is_error = 0
                                                      AND igrp.is_sent_to_accounting = 1
                                                      AND paysht.is_deleted = 0
            INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                         AND hed.is_deleted = 0
            INNER JOIN CapsPay.vw_Tc_Other_Pay tco ON hed.timecard_header_id = tco.timecard_header_id
                                                   AND tco.is_deleted = 0
            INNER JOIN capspay.Pr_Pay_Type payty ON tco.pay_type_id = payty.pay_type_id AND payty.is_deleted = 0
            INNER JOIN capspay.Su_Location loc ON hed.location_id = loc.location_id AND loc.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
			INNER JOIN capspay.Hg_Schedule_Occupation occ ON tco.schedule_occupation_id = occ.schedule_occupation_id and occ.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
                                                               AND eadd.is_latest = 1
                                                               AND eadd.addr_type = 'P'
			LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
            WHERE
              (@P_Invoice_Group_From IS NULL
                OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
              AND (@P_Invoice_Date_From IS NULL
                    OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
              AND igrp.eor_id = @P_EOR_ID
              --AND eadd.country = 'US'
              AND paysht.check_number IS NOT NULL
              AND emas.ssn NOT LIKE '9%'
  			  AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id,
              paysht.pay_sheet_id,
              igrp.pay_date,
              CASE
                WHEN loc.loc_state NOT IN ('AK', 'AL', 'AS', 'AR',
                                           'AZ', 'CA', 'CO', 'CT',
                                           'DC', 'DE', 'FL', 'FM',
                                           'GA', 'GU', 'HI', 'IA',
                                           'ID', 'IL', 'IN', 'KS',
                                           'KY', 'LA', 'MA', 'MD',
                                           'ME', 'MH', 'MI', 'MN',
                                           'MO', 'MP', 'MS', 'MT',
                                           'NC', 'ND', 'NE', 'NH',
                                           'NJ', 'NM', 'NV', 'NY',
                                           'OH', 'OK', 'OR', 'PA',
                                           'PR', 'PW', 'RI', 'SC',
                                           'SD', 'TN', 'TX', 'UT',
                                           'VA', 'VI', 'VT', 'WA',
                                           'WI', 'WV', 'WY') THEN
                  eadd.state
                ELSE
                  loc.loc_state
              END,
              --loc.loc_name,
			  payty.pay_type,
			  occ.description) zz
    GROUP  BY
      eor_employee_id,
      pay_sheet_id,
      pay_date,
      work_state,
      --workloc,
	  pay_type,
	  occ_description
    ORDER  BY
      eor_employee_id,
      pay_sheet_id,
      pay_date,
      work_state,
      --workloc,
	  pay_type,
	  occ_description;

	CREATE INDEX idx_gross_breakout ON #gross_breakout (eor_employee_id, pay_sheet_id);

	/*
    -- HOURS
    ---- standard hours 
    SELECT eor_employee_id,
           pay_sheet_id,
           check_number,
           description,
		   --occ_description,
		   pay_type,
		   --work_state,
           SUM(CASE
                 WHEN description LIKE '%EXEMPT%' THEN
                   days * 8
                 WHEN range_dates = 1 AND days < 32 THEN
                   days * 8
                 ELSE
                   days
               END) AS hoursworked
    INTO   #tmphours
    FROM   (SELECT eor_employee_id,
                   pay_sheet_id,
                   timecard_gross_id,
                   description,
				   --occ_description,
				   pay_type,
				   --work_state,
                   CASE
                     WHEN range_dates = 1
                          AND d >= 28 THEN
                       d - 8
                     WHEN range_dates = 1
                          AND d >= 21 THEN
                       d - 6
                     WHEN range_dates = 1
                          AND d >= 14 THEN
                       d - 4
                     WHEN range_dates = 1
                          AND d >= 7 THEN
                       d - 2
                     ELSE
                       d
                   END AS days,
                   check_number,
                   range_dates
            FROM   (SELECT     paysht.eor_employee_id,
                               paysht.pay_sheet_id,
                               tcg.timecard_gross_id,
                               CASE
                                 WHEN sch.is_exempt_ind = 1 THEN
                                   'Exempt'
                                 ELSE
                                   'Non-Exempt'
                               END AS description,
							   --occ.Description as occ_description,
							   pt.pay_type,
							   --tcg.work_state,
                               CASE
                                 WHEN tcg.work_start_date != work_end_date
                                      AND tcg.g_hours = 1 
									  AND pt.Is_Regular_Pay = 1
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN
										(DATEDIFF(d, work_start_date, work_end_date) + 1) * 8
                                 WHEN tcg.work_start_date = work_end_date
                                      AND tcg.g_hours = 1 
									  AND pt.Is_Regular_Pay = 1
									  AND isnull(hed.pay_freq, emp.pay_frequency) IN ('W', 'D', 'W', 'BW', 'M', 'Q', 'SA', 'A')		--emp.pay_frequency
									  AND hed.rate_units = 'H'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 8
/*                                  WHEN tcg.work_start_date = work_end_date
                                      AND tcg.g_hours = 1 
									  AND pt.Is_Regular_Pay = 1
									  AND isnull(hed.pay_freq, emp.pay_frequency) = 'M'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 173.33
                                 WHEN tcg.work_start_date = work_end_date
									  AND pt.Is_Regular_Pay = 1
                                      AND tcg.g_hours = 1 
									  AND isnull(hed.pay_freq, emp.pay_frequency) = 'SM'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 86.67
                                 WHEN tcg.work_start_date = work_end_date
									  AND pt.Is_Regular_Pay = 1
                                      AND tcg.g_hours = 1 
									  AND isnull(hed.pay_frequency, emp.pay_frequency) = 'Q'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 520
                                 WHEN tcg.work_start_date = work_end_date
									  AND pt.Is_Regular_Pay = 1
                                      AND tcg.g_hours = 1 
									  AND isnull(hed.pay_frequency, emp.pay_frequency) = 'SA'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 1040
                                 WHEN tcg.work_start_date = work_end_date
									  AND pt.Is_Regular_Pay = 1
                                      AND tcg.g_hours = 1 
									  AND isnull(hed.pay_frequency, emp.pay_frequency) = 'A'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 2080
*/
                                 WHEN tcg.work_start_date != work_end_date
                                      AND tcg.g_hours < 0 THEN
										   (DATEDIFF(d, work_start_date, work_end_date)
											+ 1) * -1
                                 WHEN tcg.work_start_date != work_end_date
                                      AND tcg.g_hours != 1 THEN
										   (DATEDIFF(d, work_start_date, work_end_date)
											+ 1)
                                 WHEN tcg.work_start_date != work_end_date
                                      AND tcg.g_hours > 14 THEN
										   (DATEDIFF(d, work_start_date, work_end_date)
											+ 1)
                                 ELSE
                                   tcg.g_hours
                               END AS d,
                               tcg.work_start_date,
                               tcg.work_end_date,
                               CASE
                                 WHEN tcg.work_start_date != tcg.work_end_date THEN
                                   1
                                 ELSE
                                   0
                               END AS range_dates,
                               paysht.check_number
                    --	,sum(distinct case 
                    --		when tcg.work_start_date != tcg.work_end_date then (datediff(d,tcg.work_start_date,tcg.work_end_date) + 1) * 8
                    --		else tcg.G_Hours * 8 end) as hrs
                    FROM       capspay.Pr_Invoice_Group igrp
                    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                              AND igrp.is_deleted = 0
                                                              AND igrp.is_error = 0
                                                              AND igrp.is_sent_to_accounting = 1
                                                              AND paysht.is_deleted = 0
                    INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                                 AND hed.is_deleted = 0
                    INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                                AND tcg.is_deleted = 0
					INNER JOIN Capspay.pr_pay_type pt on tcg.Pay_Type_Id = pt.pay_type_id
																AND pt.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
					join capspay.aa_employee_type et
					on emp.employee_type_id = et.employee_type_id
					and et.is_deleted = 0
					and et.employee_type != 'CORP'
                    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
                                                                       AND eadd.is_latest = 1
                                                                       AND eadd.addr_type = 'P'
                    INNER JOIN capspay.Cl_Client cli ON igrp.client_id = cli.client_id and cli.is_deleted = 0
                    INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id and occ.is_deleted = 0
                    INNER JOIN capspay.Hg_Schedule sch ON occ.schedule_id = sch.schedule_id and sch.is_deleted = 0
					LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                    WHERE
                     (@P_Invoice_Group_From IS NULL
                       OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                     AND (@P_Invoice_Date_From IS NULL
                           OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
                     AND igrp.eor_id = @P_EOR_ID
                     AND paysht.check_number IS NOT NULL
                     --AND eadd.country = 'us'
                     AND MONTH(work_start_date) = MONTH(work_end_date)
   	 			     AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
					) zz
				) yy
    GROUP  BY
      eor_employee_id,
      pay_sheet_id,
      check_number,
      description,
	  --occ_description,
	  pay_type;
	  --work_state;

	CREATE INDEX idx_tmphours ON #tmphours (eor_employee_id, pay_sheet_id);

	select * from #tmphours where Eor_Employee_Id = 1830953 order by pay_type

    --STANDARD HOURS2
    INSERT INTO #tmphours
    SELECT eor_employee_id,
           pay_sheet_id,
           check_number,
           description,
		   --occ_description,
		   pay_type,
		   --work_state,
           SUM(CASE
                 WHEN d >= 28 THEN
                   d - 8
                 WHEN d >= 21 THEN
                   d - 6
                 WHEN d >= 14 THEN
                   d - 4
                 WHEN d >= 7 THEN
                   d - 2
                 ELSE
                   d
               END) * 8 AS hoursworked
    FROM   (SELECT eor_employee_id,
                   pay_sheet_id,
                   timecard_gross_id,
                   description,
				   --occ_description,
				   pay_type,
				   --work_state,
                   DATEDIFF(d, work_start_date, work_end_date)
                   + 1 AS d,
                   check_number
            FROM   (SELECT     paysht.eor_employee_id,
                               paysht.pay_sheet_id,
                               tcg.timecard_gross_id,
                               YEAR(tcg.work_start_date) AS y,
                               CASE
                                 WHEN tcg.g_hours > 1 THEN
                                   1
                                 WHEN tcg.g_hours < 0 THEN
                                   -1
                                 ELSE
                                   tcg.g_hours
                               END pay_units,
                               CASE
                                 WHEN sch.is_exempt_ind = 1 THEN
                                   'Exempt'
                                 ELSE
                                   'Non-Exempt'
                               END AS description,
							   --occ.Description as occ_description,
							   pt.pay_type,
							   --tcg.work_state,
                               CASE
                                 WHEN DATENAME(dw, work_start_date) = 'Saturday' THEN
                                   DATEADD(d, 1, work_start_date)
                                 WHEN DATENAME(dw, work_start_date) = 'Sunday' THEN
                                   DATEADD(d, 2, work_start_date)
                                 ELSE
                                   work_start_date
                               END AS work_start_date,
                               CASE
                                 WHEN DATENAME(dw, DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, tcg.work_start_date) + 1, 0))) = 'Saturday' THEN
                                   DATEADD(d, -1, DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, tcg.work_start_date) + 1, 0)))
                                 WHEN DATENAME(dw, DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, tcg.work_start_date) + 1, 0))) = 'Sunday' THEN
                                   DATEADD(d, -2, DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, tcg.work_start_date) + 1, 0)))
                                 ELSE
                                   DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, tcg.work_start_date) + 1, 0))
                               END AS work_end_date,
                               paysht.check_number
                    FROM       capspay.Pr_Invoice_Group igrp
                    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                              AND igrp.is_deleted = 0
                                                              AND igrp.is_error = 0
                                                              AND igrp.is_sent_to_accounting = 1
                                                              AND paysht.is_deleted = 0
                    INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                                 AND hed.is_deleted = 0
                    INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                                AND tcg.is_deleted = 0
					INNER JOIN Capspay.pr_pay_type pt on tcg.Pay_Type_Id = pt.pay_type_id
																AND pt.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
					join capspay.aa_employee_type et
					on emp.employee_type_id = et.employee_type_id
					and et.is_deleted = 0
					and et.employee_type != 'CORP'
                    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
                                                                       AND eadd.is_latest = 1
                                                                       AND eadd.addr_type = 'P'
                    INNER JOIN capspay.Cl_Client cli ON igrp.client_id = cli.client_id AND cli.Is_Deleted = 0
                    INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id and occ.Is_Deleted = 0
                    INNER JOIN capspay.Hg_Schedule sch ON occ.schedule_id = sch.schedule_id and sch.Is_Deleted = 0
					LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                    WHERE
                      --	igrp.pay_date between @start_date and @end_date
                      (@P_Invoice_Group_From IS NULL
                        OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                      AND (@P_Invoice_Date_From IS NULL
                            OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
                      AND igrp.eor_id = @P_EOR_ID
                      AND paysht.check_number IS NOT NULL
                      --AND eadd.country = 'us'
                      AND MONTH(work_start_date) != MONTH(work_end_date)
					  AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
                    UNION
                    SELECT     paysht.eor_employee_id,
                               paysht.pay_sheet_id,
                               tcg.timecard_gross_id,
                               YEAR(tcg.work_end_date) y,
                               CASE
                                 WHEN tcg.g_hours > 1 THEN
                                   1
                                 WHEN tcg.g_hours < 0 THEN
                                   -1
                                 ELSE
                                   tcg.g_hours
                               END pay_units,
                               CASE
                                 WHEN sch.is_exempt_ind = 1 THEN
                                   'Exempt'
                                 ELSE
                                   'Non-Exempt'
                               END AS description,
							   --occ.Description as occ_description,
							   pt.pay_type,
							   --tcg.work_state,
                               CASE
                                 WHEN DATENAME(dw, DATEADD(mm, DATEDIFF(mm, 0, tcg.work_end_date), 0)) = 'Saturday' THEN
                                   DATEADD(d, 2, DATEADD(mm, DATEDIFF(mm, 0, tcg.work_end_date), 0))
                                 WHEN DATENAME(dw, DATEADD(mm, DATEDIFF(mm, 0, tcg.work_end_date), 0)) = 'Sunday' THEN
                                   DATEADD(d, 1, DATEADD(mm, DATEDIFF(mm, 0, tcg.work_end_date), 0))
                                 ELSE
                                   DATEADD(mm, DATEDIFF(mm, 0, tcg.work_end_date), 0)
                               END AS work_start_date,
                               CASE
                                 WHEN DATENAME(dw, work_end_date) = 'Saturday' THEN
                                   DATEADD(d, -1, work_end_date)
                                 WHEN DATENAME(dw, work_end_date) = 'Sunday' THEN
                                   DATEADD(d, -2, work_end_date)
                                 ELSE
                                   work_end_date
                               END AS work_end_date,
                               paysht.check_number
                    FROM       capspay.Pr_Invoice_Group igrp
                    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                              AND igrp.is_deleted = 0
                                                              AND igrp.is_error = 0
                                                              AND igrp.is_sent_to_accounting = 1
                                                              AND paysht.is_deleted = 0
                    INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                                 AND hed.is_deleted = 0
                    INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                                AND tcg.is_deleted = 0
					INNER JOIN Capspay.pr_pay_type pt on tcg.Pay_Type_Id = pt.pay_type_id
																AND pt.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
					join capspay.aa_employee_type et
					on emp.employee_type_id = et.employee_type_id
					and et.is_deleted = 0
					and et.employee_type != 'CORP'
                    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
                                                                       AND eadd.is_latest = 1
                                                                       AND eadd.addr_type = 'P'
                    INNER JOIN capspay.Cl_Client cli ON igrp.client_id = cli.client_id and cli.Is_Deleted = 0
                    INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id and occ.Is_Deleted = 0
                    INNER JOIN capspay.Hg_Schedule sch ON occ.schedule_id = sch.schedule_id and sch.Is_Deleted = 0
					LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                    WHERE
                      --	igrp.pay_date between @start_date and @end_date
                      (@P_Invoice_Group_From IS NULL
                        OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                      AND (@P_Invoice_Date_From IS NULL
                            OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
                      AND igrp.eor_id = @P_EOR_ID
                      AND paysht.check_number IS NOT NULL
                      --AND eadd.country = 'us'
                      AND MONTH(work_start_date) != MONTH(work_end_date)
		  			  AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
					) zz
				) yy
    GROUP  BY
      eor_employee_id,
      pay_sheet_id,
      check_number,
      description,
	  --occ_description,
	  pay_type;
	  --work_state;


    --STANDARD HOURS SUMMED
    SELECT eor_employee_id,
           pay_sheet_id,
           check_number,
		   --occ_description,
		   pay_type,
		   --work_state,
           SUM(hoursworked) AS hoursworked
    INTO   #hours
    FROM   #tmphours
    GROUP  BY
      eor_employee_id,
      pay_sheet_id,
      check_number,
	  --occ_description,
	  pay_type;
	  --work_state;

	CREATE INDEX idx_hours ON #hours (eor_employee_id, pay_sheet_id);
	*/

	-- HOURS
    ---- standard hours 
	-- use the sick time hours 
    SELECT eor_employee_id,
           pay_sheet_id,
           check_number,
           description,
		   pay_type,
		   work_state,
		   occ_description,
           SUM(
			   --CASE
      --           WHEN description LIKE '%EXEMPT%' THEN
      --             days * 8
      --           WHEN range_dates = 1 AND days < 32 THEN
      --             days * 8
      --           ELSE
      --             days
      --         END
				days
			  ) AS hoursworked
    INTO   #tmphours
    FROM   (SELECT eor_employee_id,
                   pay_sheet_id,
                   timecard_gross_id,
                   description,
				   pay_type,
				   work_state,
				   occ_description,
                   --CASE
                   --  WHEN range_dates = 1
                   --       AND d >= 28 THEN
                   --    d - 8
                   --  WHEN range_dates = 1
                   --       AND d >= 21 THEN
                   --    d - 6
                   --  WHEN range_dates = 1
                   --       AND d >= 14 THEN
                   --    d - 4
                   --  WHEN range_dates = 1
                   --       AND d >= 7 THEN
                   --    d - 2
                   --  ELSE
                   --    d
                   --END 
				   d AS days,
                   check_number,
                   range_dates
            FROM   (
					SELECT     paysht.eor_employee_id,
                               paysht.pay_sheet_id,
                               tcg.timecard_gross_id,
                               CASE
                                 WHEN sch.is_exempt_ind = 1 THEN
                                   'Exempt'
                                 ELSE
                                   'NON'
                               END AS description,
							   pt.pay_type,
							   tcg.work_state,
							   occ.description as occ_description,
                               CASE
                                 WHEN tcg.work_start_date != work_end_date
                                      AND tcg.g_hours = 1 
									  AND pt.Is_Regular_Pay = 1
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN
										(DATEDIFF(d, work_start_date, work_end_date) + 1) * 8
                                 WHEN tcg.work_start_date = work_end_date
                                      AND tcg.g_hours = 1 
									  AND pt.Is_Regular_Pay = 1
									  AND isnull(hed.Pay_Freq, emp.Pay_Frequency) IN ('W', 'D', 'W', 'BW', 'M', 'Q', 'SA', 'A')		-- emp.Pay_Frequency
									  AND hed.rate_units = 'H'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 8
/*                                  WHEN tcg.work_start_date = work_end_date
                                      AND tcg.g_hours = 1 
									  AND pt.Is_Regular_Pay = 1
									  AND isnull(hed.Pay_Freq, emp.Pay_Frequency) = 'M'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 173.33
                                 WHEN tcg.work_start_date = work_end_date
									  AND pt.Is_Regular_Pay = 1
                                      AND tcg.g_hours = 1 
									  AND isnull(hed.Pay_Freq, emp.Pay_Frequency) = 'SM'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 86.67
                                 WHEN tcg.work_start_date = work_end_date
									  AND pt.Is_Regular_Pay = 1
                                      AND tcg.g_hours = 1 
									  AND isnull(hed.Pay_Freq, emp.Pay_Frequency) = 'Q'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 520
                                 WHEN tcg.work_start_date = work_end_date
									  AND pt.Is_Regular_Pay = 1
                                      AND tcg.g_hours = 1 
									  AND isnull(hed.Pay_Freq, emp.Pay_Frequency) = 'SA'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 1040
                                 WHEN tcg.work_start_date = work_end_date
									  AND pt.Is_Regular_Pay = 1
                                      AND tcg.g_hours = 1 
									  AND isnull(hed.Pay_Freq, emp.Pay_Frequency) = 'A'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 2080
*/
                                 WHEN tcg.work_start_date != work_end_date
                                      AND tcg.g_hours < 0 THEN
										 tcg.sick_time_hours	--  (DATEDIFF(d, work_start_date, work_end_date) + 1) * -1
                                 WHEN tcg.work_start_date != work_end_date
                                      AND tcg.g_hours != 1 THEN
										 tcg.sick_time_hours	--  (DATEDIFF(d, work_start_date, work_end_date) + 1)
                                 WHEN tcg.work_start_date != work_end_date
                                      AND tcg.g_hours > 14 THEN
										 tcg.sick_time_hours	--  (DATEDIFF(d, work_start_date, work_end_date) + 1)
                                 ELSE
                                   tcg.sick_time_hours --g_hours
                               END AS d,
                               tcg.work_start_date,
                               tcg.work_end_date,
                               CASE
                                 WHEN tcg.work_start_date != tcg.work_end_date THEN
                                   1
                                 ELSE
                                   0
                               END AS range_dates,
                               paysht.check_number
                    --	,sum(distinct case 
                    --		when tcg.work_start_date != tcg.work_end_date then (datediff(d,tcg.work_start_date,tcg.work_end_date) + 1) * 8
                    --		else tcg.G_Hours * 8 end) as hrs
                    FROM       capspay.Pr_Invoice_Group igrp
                    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                              AND igrp.is_deleted = 0
                                                              AND igrp.is_error = 0
                                                              AND igrp.is_sent_to_accounting = 1
                                                              AND paysht.is_deleted = 0
                    INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                                 AND hed.is_deleted = 0
                    INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                                AND tcg.is_deleted = 0
					INNER JOIN Capspay.pr_pay_type pt on tcg.Pay_Type_Id = pt.pay_type_id
																AND pt.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
					join capspay.aa_employee_type et
					on emp.employee_type_id = et.employee_type_id
					and et.is_deleted = 0
					and et.employee_type != 'CORP'
                    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
                                                                       AND eadd.is_latest = 1
                                                                       AND eadd.addr_type = 'P'
                    INNER JOIN capspay.Cl_Client cli ON igrp.client_id = cli.client_id and cli.is_deleted = 0
                    INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id and occ.is_deleted = 0
                    INNER JOIN capspay.Hg_Schedule sch ON occ.schedule_id = sch.schedule_id and sch.is_deleted = 0
					LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                    WHERE
                     (@P_Invoice_Group_From IS NULL
                       OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                     AND (@P_Invoice_Date_From IS NULL
                           OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
                     AND igrp.eor_id = @P_EOR_ID
                     AND paysht.check_number IS NOT NULL
                     --AND eadd.country = 'US'
					 AND emas.ssn NOT LIKE '9%'
                     --AND MONTH(work_start_date) = MONTH(work_end_date)
   	 			     AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))

					 /* --testing
					 SELECT     paysht.eor_employee_id,
                               paysht.pay_sheet_id,
                               tcg.timecard_gross_id,
                               CASE
                                 WHEN sch.is_exempt_ind = 1 THEN
                                   'Exempt'
                                 ELSE
                                   'NON'
                               END AS description,
							   pt.pay_type,
							   --pt.Is_Regular_Pay,
							   --hed.Pay_Freq,
							   --emp.Pay_Frequency,
							   --hed.rate_units,
							   tcg.work_state,
							   ----tcg.g_hours,
							   occ.description as occ_description,
                               CASE
                                 WHEN tcg.work_start_date != work_end_date
                                      AND tcg.g_hours = 1 
									  AND pt.Is_Regular_Pay = 1
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN
										(DATEDIFF(d, work_start_date, work_end_date) + 1) * 8
                                 WHEN tcg.work_start_date = work_end_date
                                      AND tcg.g_hours = 1 
									  AND pt.Is_Regular_Pay = 1
									  AND isnull(hed.Pay_Freq, emp.Pay_Frequency) IN ('W', 'D', 'W', 'BW', 'M', 'Q', 'SA', 'A')		-- emp.Pay_Frequency
									  AND hed.rate_units = 'H'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 8
/*                                  WHEN tcg.work_start_date = work_end_date
                                      AND tcg.g_hours = 1 
									  AND pt.Is_Regular_Pay = 1
									  AND emp.Pay_Frequency = 'M'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 173.33
                                 WHEN tcg.work_start_date = work_end_date
									  AND pt.Is_Regular_Pay = 1
                                      AND tcg.g_hours = 1 
									  AND emp.Pay_Frequency = 'SM'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 86.67
                                 WHEN tcg.work_start_date = work_end_date
									  AND pt.Is_Regular_Pay = 1
                                      AND tcg.g_hours = 1 
									  AND emp.Pay_Frequency = 'Q'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 520
                                 WHEN tcg.work_start_date = work_end_date
									  AND pt.Is_Regular_Pay = 1
                                      AND tcg.g_hours = 1 
									  AND emp.Pay_Frequency = 'SA'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 1040
                                 WHEN tcg.work_start_date = work_end_date
									  AND pt.Is_Regular_Pay = 1
                                      AND tcg.g_hours = 1 
									  AND emp.Pay_Frequency = 'A'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 2080
*/
                                 WHEN tcg.work_start_date != work_end_date
                                      AND tcg.g_hours < 0 THEN
										   (DATEDIFF(d, work_start_date, work_end_date)
											+ 1) * -1
                                 WHEN tcg.work_start_date != work_end_date
                                      AND tcg.g_hours != 1 THEN
										   (DATEDIFF(d, work_start_date, work_end_date)
											+ 1)
                                 WHEN tcg.work_start_date != work_end_date
                                      AND tcg.g_hours > 14 THEN
										   (DATEDIFF(d, work_start_date, work_end_date)
											+ 1)
                                 ELSE
                                   tcg.Sick_Time_Hours --g_hours
                               END AS d,
                               tcg.work_start_date,
                               tcg.work_end_date,
                               CASE
                                 WHEN tcg.work_start_date != tcg.work_end_date THEN
                                   1
                                 ELSE
                                   0
                               END AS range_dates,
                               paysht.check_number
                    --	,sum(distinct case 
                    --		when tcg.work_start_date != tcg.work_end_date then (datediff(d,tcg.work_start_date,tcg.work_end_date) + 1) * 8
                    --		else tcg.G_Hours * 8 end) as hrs
                    FROM       capspay.Pr_Invoice_Group igrp
                    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                              AND igrp.is_deleted = 0
                                                              AND igrp.is_error = 0
                                                              AND igrp.is_sent_to_accounting = 1
                                                              AND paysht.is_deleted = 0
                    INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                                 AND hed.is_deleted = 0
                    INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                                AND tcg.is_deleted = 0
					INNER JOIN Capspay.pr_pay_type pt on tcg.Pay_Type_Id = pt.pay_type_id
																AND pt.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
					join capspay.aa_employee_type et
					on emp.employee_type_id = et.employee_type_id
					and et.is_deleted = 0
					and et.employee_type != 'CORP'
                    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
                                                                       AND eadd.is_latest = 1
                                                                       AND eadd.addr_type = 'P'
                    INNER JOIN capspay.Cl_Client cli ON igrp.client_id = cli.client_id and cli.is_deleted = 0
                    INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id and occ.is_deleted = 0
                    INNER JOIN capspay.Hg_Schedule sch ON occ.schedule_id = sch.schedule_id and sch.is_deleted = 0
					LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                    WHERE
                     igrp.pay_date = '05/09/2024'
                     AND igrp.eor_id = 3
                     AND paysht.check_number IS NOT NULL
                     --AND eadd.country = 'us'
                     --AND MONTH(work_start_date) = MONTH(work_end_date)
   	 			     AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
					 and emp.Eor_Employee_Id = 1787593--1920752
					 */
					 ) zz
				) yy
    GROUP  BY
      eor_employee_id,
      pay_sheet_id,
      check_number,
      description,
	  pay_type,
	  work_state,
	  occ_description;

	--testing
	--select '#tmphours', * from #tmphours where Eor_Employee_Id = 1944411  --1920752

	CREATE INDEX idx_tmphours ON #tmphours (eor_employee_id, pay_sheet_id);

	/*  -- this is for when work start and end date not in the same month, when there is a work date range looks like the sick time hours can be used for the work hours in above
    --STANDARD HOURS2
    INSERT INTO #tmphours
    SELECT eor_employee_id,
           pay_sheet_id,
           check_number,
           description,
		   pay_type,
		   work_state,
		   occ_description,
           SUM(CASE
                 WHEN d >= 28 THEN
                   d - 8
                 WHEN d >= 21 THEN
                   d - 6
                 WHEN d >= 14 THEN
                   d - 4
                 WHEN d >= 7 THEN
                   d - 2
                 ELSE
                   d
               END) * 8 AS hoursworked
    FROM   (SELECT eor_employee_id,
                   pay_sheet_id,
                   timecard_gross_id,
                   description,
				   pay_type,
				   work_state,
				   occ_description,
                   DATEDIFF(d, work_start_date, work_end_date) + 1 AS d,
                   check_number
            FROM   (SELECT     paysht.eor_employee_id,
                               paysht.pay_sheet_id,
                               tcg.timecard_gross_id,
                               YEAR(tcg.work_start_date) AS y,
                               CASE
                                 WHEN tcg.g_hours > 1 THEN
                                   1
                                 WHEN tcg.g_hours < 0 THEN
                                   -1
                                 ELSE
                                   tcg.g_hours
                               END pay_units,
                               CASE
                                 WHEN sch.is_exempt_ind = 1 THEN
                                   'Exempt'
                                 ELSE
                                   'NON'
                               END AS description,
							   pt.pay_type,
							   tcg.work_state,
							   occ.description as occ_description,
                               CASE
                                 WHEN DATENAME(dw, work_start_date) = 'Saturday' THEN
                                   DATEADD(d, 1, work_start_date)
                                 WHEN DATENAME(dw, work_start_date) = 'Sunday' THEN
                                   DATEADD(d, 2, work_start_date)
                                 ELSE
                                   work_start_date
                               END AS work_start_date,
                               CASE
                                 WHEN DATENAME(dw, DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, tcg.work_start_date) + 1, 0))) = 'Saturday' THEN
                                   DATEADD(d, -1, DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, tcg.work_start_date) + 1, 0)))
                                 WHEN DATENAME(dw, DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, tcg.work_start_date) + 1, 0))) = 'Sunday' THEN
                                   DATEADD(d, -2, DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, tcg.work_start_date) + 1, 0)))
                                 ELSE
                                   DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, tcg.work_start_date) + 1, 0))
                               END AS work_end_date,
                               paysht.check_number
                    FROM       capspay.Pr_Invoice_Group igrp
                    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                              AND igrp.is_deleted = 0
                                                              AND igrp.is_error = 0
                                                              AND igrp.is_sent_to_accounting = 1
                                                              AND paysht.is_deleted = 0
                    INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                                 AND hed.is_deleted = 0
                    INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                                AND tcg.is_deleted = 0
					INNER JOIN Capspay.pr_pay_type pt on tcg.Pay_Type_Id = pt.pay_type_id
																AND pt.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
					join capspay.aa_employee_type et
					on emp.employee_type_id = et.employee_type_id
					and et.is_deleted = 0
					and et.employee_type != 'CORP'
                    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
                                                                       AND eadd.is_latest = 1
                                                                       AND eadd.addr_type = 'P'
                    INNER JOIN capspay.Cl_Client cli ON igrp.client_id = cli.client_id AND cli.Is_Deleted = 0
                    INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id and occ.Is_Deleted = 0
                    INNER JOIN capspay.Hg_Schedule sch ON occ.schedule_id = sch.schedule_id and sch.Is_Deleted = 0
					LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                    WHERE
                      --	igrp.pay_date between @start_date and @end_date
                      (@P_Invoice_Group_From IS NULL
                        OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                      AND (@P_Invoice_Date_From IS NULL
                            OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
                      AND igrp.eor_id = @P_EOR_ID
                      AND paysht.check_number IS NOT NULL
                      --AND eadd.country = 'us'
                      AND MONTH(work_start_date) != MONTH(work_end_date)
					  AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
                    UNION
                    SELECT     paysht.eor_employee_id,
                               paysht.pay_sheet_id,
                               tcg.timecard_gross_id,
                               YEAR(tcg.work_end_date) y,
                               CASE
                                 WHEN tcg.g_hours > 1 THEN
                                   1
                                 WHEN tcg.g_hours < 0 THEN
                                   -1
                                 ELSE
                                   tcg.g_hours
                               END pay_units,
                               CASE
                                 WHEN sch.is_exempt_ind = 1 THEN
                                   'Exempt'
                                 ELSE
                                   'NON'
                               END AS description,
							   pt.pay_type,
							   tcg.work_state,
							   occ.description as occ_description,
                               CASE
                                 WHEN DATENAME(dw, DATEADD(mm, DATEDIFF(mm, 0, tcg.work_end_date), 0)) = 'Saturday' THEN
                                   DATEADD(d, 2, DATEADD(mm, DATEDIFF(mm, 0, tcg.work_end_date), 0))
                                 WHEN DATENAME(dw, DATEADD(mm, DATEDIFF(mm, 0, tcg.work_end_date), 0)) = 'Sunday' THEN
                                   DATEADD(d, 1, DATEADD(mm, DATEDIFF(mm, 0, tcg.work_end_date), 0))
                                 ELSE
                                   DATEADD(mm, DATEDIFF(mm, 0, tcg.work_end_date), 0)
                               END AS work_start_date,
                               CASE
                                 WHEN DATENAME(dw, work_end_date) = 'Saturday' THEN
                                   DATEADD(d, -1, work_end_date)
                                 WHEN DATENAME(dw, work_end_date) = 'Sunday' THEN
                                   DATEADD(d, -2, work_end_date)
                                 ELSE
                                   work_end_date
                               END AS work_end_date,
                               paysht.check_number
                    FROM       capspay.Pr_Invoice_Group igrp
                    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                              AND igrp.is_deleted = 0
                                                              AND igrp.is_error = 0
                                                              AND igrp.is_sent_to_accounting = 1
                                                              AND paysht.is_deleted = 0
                    INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                                 AND hed.is_deleted = 0
                    INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                                AND tcg.is_deleted = 0
					INNER JOIN Capspay.pr_pay_type pt on tcg.Pay_Type_Id = pt.pay_type_id
																AND pt.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
					join capspay.aa_employee_type et
					on emp.employee_type_id = et.employee_type_id
					and et.is_deleted = 0
					and et.employee_type != 'CORP'
                    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
                                                                       AND eadd.is_latest = 1
                                                                       AND eadd.addr_type = 'P'
                    INNER JOIN capspay.Cl_Client cli ON igrp.client_id = cli.client_id and cli.Is_Deleted = 0
                    INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id and occ.Is_Deleted = 0
                    INNER JOIN capspay.Hg_Schedule sch ON occ.schedule_id = sch.schedule_id and sch.Is_Deleted = 0
					LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                    WHERE
                      --	igrp.pay_date between @start_date and @end_date
                      (@P_Invoice_Group_From IS NULL
                        OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                      AND (@P_Invoice_Date_From IS NULL
                            OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
                      AND igrp.eor_id = @P_EOR_ID
                      AND paysht.check_number IS NOT NULL
                      AND eadd.country = 'us'
                      AND MONTH(work_start_date) != MONTH(work_end_date)
		  			  AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
					  ) zz
				) yy
    GROUP  BY
      eor_employee_id,
      pay_sheet_id,
      check_number,
      description,
	  pay_type,
	  work_state,
	  occ_description;

	 --testing
	select '#tmphours after standard hours 2', * from #tmphours where Eor_Employee_Id = 1944411  --1920752
	*/

    --update non-hourly payments to 0 hours
	update a
	set a.hoursworked = 0
	from #tmphours a
	join CapsPay.Pr_Pay_Type b on b.Pay_Type = a.Pay_Type
	where b.is_worked_hours = 0

	--testing
	--select '#tmphours after updating non-hourly', * from #tmphours where Eor_Employee_Id = 1944411  --1920752

    --STANDARD HOURS SUMMED
    SELECT eor_employee_id,
           pay_sheet_id,
           check_number,
		   pay_type,
		   work_state,
		   occ_description,
           SUM(hoursworked) AS hoursworked
    INTO   #hours
    FROM   #tmphours
    GROUP  BY
      eor_employee_id,
      pay_sheet_id,
      check_number,
	  pay_type,
	  work_state,
	  occ_description;

	--testing
	--select '#tmphours', * from #tmphours where Eor_Employee_Id = 1787593 order by Pay_Type
	--select '#hours', * from #hours where Eor_Employee_Id = 1787593 order by Pay_Type 
	--select '#gross', * from #gross where Eor_Employee_Id = 1787593 order by Pay_Type


	/*  --non-working code
	-- ytd hours
	---- standard hours 
    SELECT eor_employee_id,
           pay_sheet_id,
           check_number,
           description,
		   occ_description,
		   pay_type,
		   work_state,
           SUM(CASE
                 WHEN description LIKE '%EXEMPT%' THEN
                   days * 8
                 WHEN range_dates = 1 AND days < 32 THEN
                   days * 8
                 ELSE
                   days
               END) AS hoursworked
	INTO #tmpytdhours
    FROM   (SELECT eor_employee_id,
                   pay_sheet_id,
                   timecard_gross_id,
                   description,
				   occ_description,
				   pay_type,
				   work_state,
                   CASE
                     WHEN range_dates = 1
                          AND d >= 28 THEN
                       d - 8
                     WHEN range_dates = 1
                          AND d >= 21 THEN
                       d - 6
                     WHEN range_dates = 1
                          AND d >= 14 THEN
                       d - 4
                     WHEN range_dates = 1
                          AND d >= 7 THEN
                       d - 2
                     ELSE
                       d
                   END AS days,
                   check_number,
                   range_dates
            FROM   (SELECT     paysht.eor_employee_id,
                               paysht.pay_sheet_id,
                               tcg.timecard_gross_id,
                               CASE
                                 WHEN sch.is_exempt_ind = 1 THEN
                                   'Exempt'
                                 ELSE
                                   'Non-Exempt'
                               END AS description,
							   occ.Description as occ_description,
							   pt.pay_type,
							   tcg.work_state,
                               CASE
                                 WHEN tcg.work_start_date != work_end_date
                                      AND tcg.g_hours = 1 
									  AND pt.Is_Regular_Pay = 1
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN
                                   (DATEDIFF(d, work_start_date, work_end_date) + 1) * 8
                                 WHEN tcg.work_start_date = work_end_date
                                      AND tcg.g_hours = 1 
									  AND pt.Is_Regular_Pay = 1
									  AND isnull(hed.Pay_Freq, emp.Pay_Frequency) IN ('W', 'D', 'W', 'BW', 'M', 'Q', 'SA', 'A')
									  AND hed.rate_units = 'H'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 8
/*                                  WHEN tcg.work_start_date = work_end_date
                                      AND tcg.g_hours = 1 
									  AND pt.Is_Regular_Pay = 1
									  AND isnull(hed.Pay_Freq, emp.Pay_Frequency) = 'M'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 173.33
                                 WHEN tcg.work_start_date = work_end_date
									  AND pt.Is_Regular_Pay = 1
                                      AND tcg.g_hours = 1 
									  AND isnull(hed.Pay_Freq, emp.Pay_Frequency) = 'SM'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 86.67
                                 WHEN tcg.work_start_date = work_end_date
									  AND pt.Is_Regular_Pay = 1
                                      AND tcg.g_hours = 1 
									  AND isnull(hed.Pay_Freq, emp.Pay_Frequency) = 'Q'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 520
                                 WHEN tcg.work_start_date = work_end_date
									  AND pt.Is_Regular_Pay = 1
                                      AND tcg.g_hours = 1 
									  AND isnull(hed.Pay_Freq, emp.Pay_Frequency) = 'SA'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 1040
                                 WHEN tcg.work_start_date = work_end_date
									  AND pt.Is_Regular_Pay = 1
                                      AND tcg.g_hours = 1 
									  AND isnull(hed.Pay_Freq, emp.Pay_Frequency) = 'A'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 2080
*/
                                 WHEN tcg.work_start_date != work_end_date
                                      AND tcg.g_hours < 0 THEN
                                   (DATEDIFF(d, work_start_date, work_end_date)
                                    + 1) * -1
                                 WHEN tcg.work_start_date != work_end_date
                                      AND tcg.g_hours != 1 THEN
                                   (DATEDIFF(d, work_start_date, work_end_date)
                                    + 1)
                                 WHEN tcg.work_start_date != work_end_date
                                      AND tcg.g_hours > 14 THEN
                                   (DATEDIFF(d, work_start_date, work_end_date)
                                    + 1)
                                 ELSE
                                   tcg.g_hours
                               END AS d,
                               tcg.work_start_date,
                               tcg.work_end_date,
                               CASE
                                 WHEN tcg.work_start_date != tcg.work_end_date THEN
                                   1
                                 ELSE
                                   0
                               END AS range_dates,
                               paysht.check_number
                    --	,sum(distinct case 
                    --		when tcg.work_start_date != tcg.work_end_date then (datediff(d,tcg.work_start_date,tcg.work_end_date) + 1) * 8
                    --		else tcg.G_Hours * 8 end) as hrs
                    FROM       capspay.Pr_Invoice_Group igrp
                    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                              AND igrp.is_deleted = 0
                                                              AND igrp.is_error = 0
                                                              AND igrp.is_sent_to_accounting = 1
                                                              AND paysht.is_deleted = 0
                    INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                                 AND hed.is_deleted = 0
                    INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                                AND tcg.is_deleted = 0
					INNER JOIN Capspay.pr_pay_type pt on tcg.Pay_Type_Id = pt.pay_type_id
																AND pt.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
					join capspay.aa_employee_type et
					on emp.employee_type_id = et.employee_type_id
					and et.is_deleted = 0
					and et.employee_type != 'CORP'
                    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
                                                                       AND eadd.is_latest = 1
                                                                       AND eadd.addr_type = 'P'
                    --INNER JOIN capspay.Cl_Client cli ON igrp.client_id = cli.client_id and cli.is_deleted = 0
                    INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id and occ.is_deleted = 0
                    INNER JOIN capspay.Hg_Schedule sch ON occ.schedule_id = sch.schedule_id and sch.is_deleted = 0
					LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                    WHERE
                     (@P_Invoice_Group_From IS NULL
                       OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                     AND (@P_Invoice_Date_From IS NULL
                           OR igrp.pay_date BETWEEN @start_date_ytd AND @P_Invoice_Date_To)
                     AND igrp.eor_id = @P_EOR_ID
                     AND paysht.check_number IS NOT NULL
                     AND eadd.country = 'us'
                     AND MONTH(work_start_date) = MONTH(work_end_date)
   	 			     AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
					 ) zz
				) yy
    GROUP  BY
      eor_employee_id,
      pay_sheet_id,
      check_number,
      description,
	  occ_description,
	  pay_type,
	  work_state;

	CREATE INDEX idx_tmpytdhours ON #tmpytdhours (eor_employee_id, pay_sheet_id);

    --STANDARD HOURS2
    INSERT INTO #tmpytdhours
    SELECT eor_employee_id,
           pay_sheet_id,
           check_number,
           description,
		   occ_description,
		   pay_type,
		   work_state,
           SUM(CASE
                 WHEN d >= 28 THEN
                   d - 8
                 WHEN d >= 21 THEN
                   d - 6
                 WHEN d >= 14 THEN
                   d - 4
                 WHEN d >= 7 THEN
                   d - 2
                 ELSE
                   d
               END) * 8 AS hoursworked
    FROM   (SELECT eor_employee_id,
                   pay_sheet_id,
                   timecard_gross_id,
                   description,
				   occ_description,
				   pay_type,
				   work_state,
                   DATEDIFF(d, work_start_date, work_end_date)
                   + 1 AS d,
                   check_number
            FROM   (SELECT     paysht.eor_employee_id,
                               paysht.pay_sheet_id,
                               tcg.timecard_gross_id,
                               YEAR(tcg.work_start_date) AS y,
                               CASE
                                 WHEN tcg.g_hours > 1 THEN
                                   1
                                 WHEN tcg.g_hours < 0 THEN
                                   -1
                                 ELSE
                                   tcg.g_hours
                               END pay_units,
                               CASE
                                 WHEN sch.is_exempt_ind = 1 THEN
                                   'Exempt'
                                 ELSE
                                   'Non-Exempt'
                               END AS description,
							   occ.Description as occ_description,
							   pt.pay_type,
							   tcg.work_state,
                               CASE
                                 WHEN DATENAME(dw, work_start_date) = 'Saturday' THEN
                                   DATEADD(d, 1, work_start_date)
                                 WHEN DATENAME(dw, work_start_date) = 'Sunday' THEN
                                   DATEADD(d, 2, work_start_date)
                                 ELSE
                                   work_start_date
                               END AS work_start_date,
                               CASE
                                 WHEN DATENAME(dw, DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, tcg.work_start_date) + 1, 0))) = 'Saturday' THEN
                                   DATEADD(d, -1, DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, tcg.work_start_date) + 1, 0)))
                                 WHEN DATENAME(dw, DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, tcg.work_start_date) + 1, 0))) = 'Sunday' THEN
                                   DATEADD(d, -2, DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, tcg.work_start_date) + 1, 0)))
                                 ELSE
                                   DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, tcg.work_start_date) + 1, 0))
                               END AS work_end_date,
                               paysht.check_number
                    FROM       capspay.Pr_Invoice_Group igrp
                    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                              AND igrp.is_deleted = 0
                                                              AND igrp.is_error = 0
                                                              AND igrp.is_sent_to_accounting = 1
                                                              AND paysht.is_deleted = 0
                    INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                                 AND hed.is_deleted = 0
                    INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                                AND tcg.is_deleted = 0
					INNER JOIN Capspay.pr_pay_type pt on tcg.Pay_Type_Id = pt.pay_type_id
																AND pt.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
					join capspay.aa_employee_type et
					on emp.employee_type_id = et.employee_type_id
					and et.is_deleted = 0
					and et.employee_type != 'CORP'
                    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
                                                                       AND eadd.is_latest = 1
                                                                       AND eadd.addr_type = 'P'
                    --INNER JOIN capspay.Cl_Client cli ON igrp.client_id = cli.client_id AND cli.Is_Deleted = 0
                    INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id and occ.Is_Deleted = 0
                    INNER JOIN capspay.Hg_Schedule sch ON occ.schedule_id = sch.schedule_id and sch.Is_Deleted = 0
					LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                    WHERE
                      --	igrp.pay_date between @start_date and @end_date
                      (@P_Invoice_Group_From IS NULL
                        OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                      AND (@P_Invoice_Date_From IS NULL
                            OR igrp.pay_date BETWEEN @start_date_ytd AND @P_Invoice_Date_To)
                      AND igrp.eor_id = @P_EOR_ID
                      AND paysht.check_number IS NOT NULL
                      AND eadd.country = 'us'
                      AND MONTH(work_start_date) != MONTH(work_end_date)
					  AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
                    UNION
                    SELECT     paysht.eor_employee_id,
                               paysht.pay_sheet_id,
                               tcg.timecard_gross_id,
                               YEAR(tcg.work_end_date) y,
                               CASE
                                 WHEN tcg.g_hours > 1 THEN
                                   1
                                 WHEN tcg.g_hours < 0 THEN
                                   -1
                                 ELSE
                                   tcg.g_hours
                               END pay_units,
                               CASE
                                 WHEN sch.is_exempt_ind = 1 THEN
                                   'Exempt'
                                 ELSE
                                   'Non-Exempt'
                               END AS description,
							   occ.Description as occ_description,
							   pt.pay_type,
							   tcg.work_state,
                               CASE
                                 WHEN DATENAME(dw, DATEADD(mm, DATEDIFF(mm, 0, tcg.work_end_date), 0)) = 'Saturday' THEN
                                   DATEADD(d, 2, DATEADD(mm, DATEDIFF(mm, 0, tcg.work_end_date), 0))
                                 WHEN DATENAME(dw, DATEADD(mm, DATEDIFF(mm, 0, tcg.work_end_date), 0)) = 'Sunday' THEN
                                   DATEADD(d, 1, DATEADD(mm, DATEDIFF(mm, 0, tcg.work_end_date), 0))
                                 ELSE
                                   DATEADD(mm, DATEDIFF(mm, 0, tcg.work_end_date), 0)
                               END AS work_start_date,
                               CASE
                                 WHEN DATENAME(dw, work_end_date) = 'Saturday' THEN
                                   DATEADD(d, -1, work_end_date)
                                 WHEN DATENAME(dw, work_end_date) = 'Sunday' THEN
                                   DATEADD(d, -2, work_end_date)
                                 ELSE
                                   work_end_date
                               END AS work_end_date,
                               paysht.check_number
                    FROM       capspay.Pr_Invoice_Group igrp
                    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                              AND igrp.is_deleted = 0
                                                              AND igrp.is_error = 0
                                                              AND igrp.is_sent_to_accounting = 1
                                                              AND paysht.is_deleted = 0
                    INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                                 AND hed.is_deleted = 0
                    INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                                AND tcg.is_deleted = 0
					INNER JOIN Capspay.pr_pay_type pt on tcg.Pay_Type_Id = pt.pay_type_id
																AND pt.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
					join capspay.aa_employee_type et
					on emp.employee_type_id = et.employee_type_id
					and et.is_deleted = 0
					and et.employee_type != 'CORP'
                    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
                                                                       AND eadd.is_latest = 1
                                                                       AND eadd.addr_type = 'P'
                    --INNER JOIN capspay.Cl_Client cli ON igrp.client_id = cli.client_id and cli.Is_Deleted = 0
                    INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id and occ.Is_Deleted = 0
                    INNER JOIN capspay.Hg_Schedule sch ON occ.schedule_id = sch.schedule_id and sch.Is_Deleted = 0
					LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                    WHERE
                      --	igrp.pay_date between @start_date and @end_date
                      (@P_Invoice_Group_From IS NULL
                        OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                      AND (@P_Invoice_Date_From IS NULL
                            OR igrp.pay_date BETWEEN @start_date_ytd AND @P_Invoice_Date_To)
                      AND igrp.eor_id = @P_EOR_ID
                      AND paysht.check_number IS NOT NULL
                      AND eadd.country = 'us'
                      AND MONTH(work_start_date) != MONTH(work_end_date)
		  			  AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
					  ) zz
				) yy
    GROUP  BY
      eor_employee_id,
      pay_sheet_id,
      check_number,
      description,
	  occ_description,
	  pay_type,
	  work_state;

    --STANDARD HOURS SUMMED
    SELECT eor_employee_id,
           --pay_sheet_id,
           --check_number,
		   occ_description,
		   pay_type,
		   work_state,
           SUM(hoursworked) AS ytdhoursworked
    INTO   #ytdhours
    FROM   #tmpytdhours
    GROUP  BY
      eor_employee_id,
      --pay_sheet_id,
      --check_number,
	  occ_description,
	  pay_type,
	  work_state;
	*/--non-working code

	-- ytd hours
	---- standard hours 
    SELECT eor_employee_id,
           pay_sheet_id,
           check_number,
           description,
		   pay_type,
		   work_state,
		   occ_description,
           SUM(
			   --CASE
      --           WHEN description LIKE '%EXEMPT%' THEN
      --             days * 8
      --           WHEN range_dates = 1 AND days < 32 THEN
      --             days * 8
      --           ELSE
      --             days
      --         END
			 days ) AS hoursworked
	INTO #tmpytdhours
    FROM   (SELECT eor_employee_id,
                   pay_sheet_id,
                   timecard_gross_id,
                   description,
				   pay_type,
				   work_state,
				   occ_description,
                   --CASE
                   --  WHEN range_dates = 1
                   --       AND d >= 28 THEN
                   --    d - 8
                   --  WHEN range_dates = 1
                   --       AND d >= 21 THEN
                   --    d - 6
                   --  WHEN range_dates = 1
                   --       AND d >= 14 THEN
                   --    d - 4
                   --  WHEN range_dates = 1
                   --       AND d >= 7 THEN
                   --    d - 2
                   --  ELSE
                   --    d
                   --END 
				   d AS days,
                   check_number,
                   range_dates
            FROM   (SELECT     paysht.eor_employee_id,
                               paysht.pay_sheet_id,
                               tcg.timecard_gross_id,
                               CASE
                                 WHEN sch.is_exempt_ind = 1 THEN
                                   'Exempt'
                                 ELSE
                                   'NON'
                               END AS description,
							   pt.pay_type,
							   tcg.work_state,
							   occ.description as occ_description,
                               CASE
                                 WHEN tcg.work_start_date != work_end_date
                                      AND tcg.g_hours = 1 
									  AND pt.Is_Regular_Pay = 1
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN
                                   (DATEDIFF(d, work_start_date, work_end_date) + 1) * 8
                                 WHEN tcg.work_start_date = work_end_date
                                      AND tcg.g_hours = 1 
									  AND pt.Is_Regular_Pay = 1
									  AND isnull(hed.Pay_Freq, emp.Pay_Frequency) IN ('W', 'D', 'W', 'BW', 'M', 'Q', 'SA', 'A')		--emp.Pay_Frequency
									  AND hed.rate_units = 'H'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 8
/*                                  WHEN tcg.work_start_date = work_end_date
                                      AND tcg.g_hours = 1 
									  AND pt.Is_Regular_Pay = 1
									  AND isnull(hed.Pay_Freq, emp.Pay_Frequency) = 'M'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 173.33
                                 WHEN tcg.work_start_date = work_end_date
									  AND pt.Is_Regular_Pay = 1
                                      AND tcg.g_hours = 1 
									  AND isnull(hed.Pay_Freq, emp.Pay_Frequency) = 'SM'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 86.67
                                 WHEN tcg.work_start_date = work_end_date
									  AND pt.Is_Regular_Pay = 1
                                      AND tcg.g_hours = 1 
									  AND isnull(hed.Pay_Freq, emp.Pay_Frequency) = 'Q'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 520
                                 WHEN tcg.work_start_date = work_end_date
									  AND pt.Is_Regular_Pay = 1
                                      AND tcg.g_hours = 1 
									  AND isnull(hed.Pay_Freq, emp.Pay_Frequency) = 'SA'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 1040
                                 WHEN tcg.work_start_date = work_end_date
									  AND pt.Is_Regular_Pay = 1
                                      AND tcg.g_hours = 1 
									  AND isnull(hed.Pay_Freq, emp.Pay_Frequency) = 'A'
									  AND hed.rate_units = 'D'
									  AND pt.Description not like '%meal%'
									  AND pt.Description not like '%travel%'
									  THEN 2080
*/
                                 WHEN tcg.work_start_date != work_end_date
                                      AND tcg.g_hours < 0 THEN
                                   tcg.sick_time_hours --(DATEDIFF(d, work_start_date, work_end_date) + 1) * -1
                                 WHEN tcg.work_start_date != work_end_date
                                      AND tcg.g_hours != 1 THEN
                                   tcg.sick_time_hours --(DATEDIFF(d, work_start_date, work_end_date) + 1)
                                 WHEN tcg.work_start_date != work_end_date
                                      AND tcg.g_hours > 14 THEN
                                   tcg.sick_time_hours --(DATEDIFF(d, work_start_date, work_end_date) + 1)
                                 ELSE
                                   tcg.sick_time_hours --g_hours
                               END AS d,
                               tcg.work_start_date,
                               tcg.work_end_date,
                               CASE
                                 WHEN tcg.work_start_date != tcg.work_end_date THEN
                                   1
                                 ELSE
                                   0
                               END AS range_dates,
                               paysht.check_number
                    --	,sum(distinct case 
                    --		when tcg.work_start_date != tcg.work_end_date then (datediff(d,tcg.work_start_date,tcg.work_end_date) + 1) * 8
                    --		else tcg.G_Hours * 8 end) as hrs
                    FROM       capspay.Pr_Invoice_Group igrp
                    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                              AND igrp.is_deleted = 0
                                                              AND igrp.is_error = 0
                                                              AND igrp.is_sent_to_accounting = 1
                                                              AND paysht.is_deleted = 0
                    INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                                 AND hed.is_deleted = 0
                    INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                                AND tcg.is_deleted = 0
					INNER JOIN Capspay.pr_pay_type pt on tcg.Pay_Type_Id = pt.pay_type_id
																AND pt.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
					join capspay.aa_employee_type et
					on emp.employee_type_id = et.employee_type_id
					and et.is_deleted = 0
					and et.employee_type != 'CORP'
                    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
                                                                       AND eadd.is_latest = 1
                                                                       AND eadd.addr_type = 'P'
                    INNER JOIN capspay.Cl_Client cli ON igrp.client_id = cli.client_id and cli.is_deleted = 0
                    INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id and occ.is_deleted = 0
                    INNER JOIN capspay.Hg_Schedule sch ON occ.schedule_id = sch.schedule_id and sch.is_deleted = 0
					LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                    WHERE
                     (@P_Invoice_Group_From IS NULL
                       OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                     AND (@P_Invoice_Date_From IS NULL
                           OR igrp.pay_date BETWEEN @start_date_ytd AND @P_Invoice_Date_To)
                     AND igrp.eor_id = @P_EOR_ID
                     AND paysht.check_number IS NOT NULL
                     --AND eadd.country = 'US'
					 AND emas.ssn NOT LIKE '9%'
                     --AND MONTH(work_start_date) = MONTH(work_end_date)
   	 			     AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
					 ) zz
				) yy
    GROUP  BY
      eor_employee_id,
      pay_sheet_id,
      check_number,
      description,
	  pay_type,
	  work_state,
	  occ_description;

	CREATE INDEX idx_tmpytdhours ON #tmpytdhours (eor_employee_id, pay_sheet_id);

	/* -- this is for when work start and end date not in the same month, when there is a work date range looks like the sick time hours can be used for the work hours in above
    --STANDARD HOURS2
    INSERT INTO #tmpytdhours
    SELECT eor_employee_id,
           pay_sheet_id,
           check_number,
           description,
		   pay_type,
		   work_state,
		   occ_description,
           SUM(CASE
                 WHEN d >= 28 THEN
                   d - 8
                 WHEN d >= 21 THEN
                   d - 6
                 WHEN d >= 14 THEN
                   d - 4
                 WHEN d >= 7 THEN
                   d - 2
                 ELSE
                   d
               END) * 8 AS hoursworked
    FROM   (SELECT eor_employee_id,
                   pay_sheet_id,
                   timecard_gross_id,
                   description,
				   pay_type,
				   work_state,
				   occ_description,
                   DATEDIFF(d, work_start_date, work_end_date)
                   + 1 AS d,
                   check_number
            FROM   (SELECT     paysht.eor_employee_id,
                               paysht.pay_sheet_id,
                               tcg.timecard_gross_id,
                               YEAR(tcg.work_start_date) AS y,
                               CASE
                                 WHEN tcg.g_hours > 1 THEN
                                   1
                                 WHEN tcg.g_hours < 0 THEN
                                   -1
                                 ELSE
                                   tcg.g_hours
                               END pay_units,
                               CASE
                                 WHEN sch.is_exempt_ind = 1 THEN
                                   'Exempt'
                                 ELSE
                                   'NON'
                               END AS description,
							   pt.pay_type,
							   tcg.work_state,
							   occ.description as occ_description,
                               CASE
                                 WHEN DATENAME(dw, work_start_date) = 'Saturday' THEN
                                   DATEADD(d, 1, work_start_date)
                                 WHEN DATENAME(dw, work_start_date) = 'Sunday' THEN
                                   DATEADD(d, 2, work_start_date)
                                 ELSE
                                   work_start_date
                               END AS work_start_date,
                               CASE
                                 WHEN DATENAME(dw, DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, tcg.work_start_date) + 1, 0))) = 'Saturday' THEN
                                   DATEADD(d, -1, DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, tcg.work_start_date) + 1, 0)))
                                 WHEN DATENAME(dw, DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, tcg.work_start_date) + 1, 0))) = 'Sunday' THEN
                                   DATEADD(d, -2, DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, tcg.work_start_date) + 1, 0)))
                                 ELSE
                                   DATEADD(s, -1, DATEADD(mm, DATEDIFF(m, 0, tcg.work_start_date) + 1, 0))
                               END AS work_end_date,
                               paysht.check_number
                    FROM       capspay.Pr_Invoice_Group igrp
                    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                              AND igrp.is_deleted = 0
                                                              AND igrp.is_error = 0
                                                              AND igrp.is_sent_to_accounting = 1
                                                              AND paysht.is_deleted = 0
                    INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                                 AND hed.is_deleted = 0
                    INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                                AND tcg.is_deleted = 0
					INNER JOIN Capspay.pr_pay_type pt on tcg.Pay_Type_Id = pt.pay_type_id
																AND pt.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
					join capspay.aa_employee_type et
					on emp.employee_type_id = et.employee_type_id
					and et.is_deleted = 0
					and et.employee_type != 'CORP'
                    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
                                                                       AND eadd.is_latest = 1
                                                                       AND eadd.addr_type = 'P'
                    INNER JOIN capspay.Cl_Client cli ON igrp.client_id = cli.client_id AND cli.Is_Deleted = 0
                    INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id and occ.Is_Deleted = 0
                    INNER JOIN capspay.Hg_Schedule sch ON occ.schedule_id = sch.schedule_id and sch.Is_Deleted = 0
					LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                    WHERE
                      --	igrp.pay_date between @start_date and @end_date
                      (@P_Invoice_Group_From IS NULL
                        OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                      AND (@P_Invoice_Date_From IS NULL
                            OR igrp.pay_date BETWEEN @start_date_ytd AND @P_Invoice_Date_To)
                      AND igrp.eor_id = @P_EOR_ID
                      AND paysht.check_number IS NOT NULL
                      AND eadd.country = 'us'
                      AND MONTH(work_start_date) != MONTH(work_end_date)
					  AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
                    UNION
                    SELECT     paysht.eor_employee_id,
                               paysht.pay_sheet_id,
                               tcg.timecard_gross_id,
                               YEAR(tcg.work_end_date) y,
                               CASE
                                 WHEN tcg.g_hours > 1 THEN
                                   1
                                 WHEN tcg.g_hours < 0 THEN
                                   -1
                                 ELSE
                                   tcg.g_hours
                               END pay_units,
                               CASE
                                 WHEN sch.is_exempt_ind = 1 THEN
                                   'Exempt'
                                 ELSE
                                   'NON'
                               END AS description,
							   pt.pay_type,
							   tcg.work_state,
							   occ.description as occ_description,
                               CASE
                                 WHEN DATENAME(dw, DATEADD(mm, DATEDIFF(mm, 0, tcg.work_end_date), 0)) = 'Saturday' THEN
                                   DATEADD(d, 2, DATEADD(mm, DATEDIFF(mm, 0, tcg.work_end_date), 0))
                                 WHEN DATENAME(dw, DATEADD(mm, DATEDIFF(mm, 0, tcg.work_end_date), 0)) = 'Sunday' THEN
                                   DATEADD(d, 1, DATEADD(mm, DATEDIFF(mm, 0, tcg.work_end_date), 0))
                                 ELSE
                                   DATEADD(mm, DATEDIFF(mm, 0, tcg.work_end_date), 0)
                               END AS work_start_date,
                               CASE
                                 WHEN DATENAME(dw, work_end_date) = 'Saturday' THEN
                                   DATEADD(d, -1, work_end_date)
                                 WHEN DATENAME(dw, work_end_date) = 'Sunday' THEN
                                   DATEADD(d, -2, work_end_date)
                                 ELSE
                                   work_end_date
                               END AS work_end_date,
                               paysht.check_number
                    FROM       capspay.Pr_Invoice_Group igrp
                    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                                              AND igrp.is_deleted = 0
                                                              AND igrp.is_error = 0
                                                              AND igrp.is_sent_to_accounting = 1
                                                              AND paysht.is_deleted = 0
                    INNER JOIN capspay.Tc_Timecard_Header hed ON paysht.pay_sheet_id = hed.pay_sheet_id
                                                                 AND hed.is_deleted = 0
                    INNER JOIN CapsPay.vw_tc_timecard_gross tcg ON hed.timecard_header_id = tcg.timecard_header_id
                                                                AND tcg.is_deleted = 0
					INNER JOIN Capspay.pr_pay_type pt on tcg.Pay_Type_Id = pt.pay_type_id
																AND pt.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
					join capspay.aa_employee_type et
					on emp.employee_type_id = et.employee_type_id
					and et.is_deleted = 0
					and et.employee_type != 'CORP'
                    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.is_deleted = 0
                    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
																	AND eadd.is_deleted = 0
                                                                       AND eadd.is_latest = 1
                                                                       AND eadd.addr_type = 'P'
                    INNER JOIN capspay.Cl_Client cli ON igrp.client_id = cli.client_id and cli.Is_Deleted = 0
                    INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id and occ.Is_Deleted = 0
                    INNER JOIN capspay.Hg_Schedule sch ON occ.schedule_id = sch.schedule_id and sch.Is_Deleted = 0
					LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                    WHERE
                      --	igrp.pay_date between @start_date and @end_date
                      (@P_Invoice_Group_From IS NULL
                        OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                      AND (@P_Invoice_Date_From IS NULL
                            OR igrp.pay_date BETWEEN @start_date_ytd AND @P_Invoice_Date_To)
                      AND igrp.eor_id = @P_EOR_ID
                      AND paysht.check_number IS NOT NULL
                      AND eadd.country = 'us'
                      AND MONTH(work_start_date) != MONTH(work_end_date)
		  			  AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
					  ) zz
				) yy
    GROUP  BY
      eor_employee_id,
      pay_sheet_id,
      check_number,
      description,
	  pay_type,
	  work_state,
	  occ_description;
	*/

	--update non-hourly payments to 0 hours
	update a
	set a.hoursworked = 0
	from #tmpytdhours a
	join CapsPay.Pr_Pay_Type b on b.Pay_Type = a.Pay_Type
	where b.is_worked_hours = 0

    --STANDARD HOURS SUMMED
    SELECT eor_employee_id,
           --pay_sheet_id,
           --check_number,
		   pay_type,
		   work_state,
		   occ_description,
           SUM(hoursworked) AS ytdhoursworked
    INTO   #ytdhours
    FROM   #tmpytdhours
    GROUP  BY
      eor_employee_id,
      --pay_sheet_id,
      --check_number,
	  pay_type,
	  work_state,
	  occ_description;

	CREATE INDEX idx_ytdhours ON #ytdhours (eor_employee_id) --, pay_sheet_id);

	
	-- paysheet project pay frequency
    SELECT     DISTINCT
               tcg.pay_sheet_id,
			   --tch.Pay_Freq, 
			   --proj.pay_frequency,
			   --emp.pay_frequency
               max(coalesce(tch.Pay_Freq, proj.pay_frequency, emp.pay_frequency)) as pay_frequency	--proj.pay_frequency  -- a pay_sheet could have multiple pay frequencies from the timecards
    INTO       #ps_proj_payfreq
    FROM       #gross tcg
    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = tcg.pay_sheet_id
											AND tch.is_deleted = 0
    INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
											AND pb.is_deleted = 0
    INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
											AND proj.is_deleted = 0
    INNER JOIN capspay.Eo_Eor_Employee emp ON tch.eor_employee_id = emp.eor_employee_id AND emp.is_deleted = 0
	--join capspay.aa_employee_type et
	--on emp.employee_type_id = et.employee_type_id
	--and et.is_deleted = 0
	--and et.employee_type != 'CORP'
	LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON tch.Timecard_Header_Id = tcha.Timecard_Header_Id
											AND tcha.is_deleted = 0
	WHERE (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
	--and tcg.Eor_Employee_Id = 1860092
	--and tcg.Pay_Sheet_Id = 12297364
	GROUP BY tcg.pay_sheet_id

	--update frequency to NULL if empty string
	update #ps_proj_payfreq set pay_frequency = NULL where pay_frequency = ''

	--testing
	--select * from #pe_pay_rate where Eor_Employee_Id = 1798907
	--select '#gross', * from #gross where Eor_Employee_Id = 1798907
	--select '#ps_proj_payfreq', * from #ps_proj_payfreq where Pay_Sheet_Id in (12587832, 12601275)

	CREATE INDEX idx_ps_proj_payfreq ON #ps_proj_payfreq (pay_sheet_id);


    -- Final query
    SELECT     DISTINCT
               #gross.eor_employee_id,
               emas.ssn,
               --#gross.verdiv, 
               CASE
                 WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'A' THEN
                   '01'
                 WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'BW' THEN
                   '06'
                 WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'D' THEN
                   '08'
                 WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'M' THEN
                   '04'
                 WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'Q' THEN
                   '09'
                 WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'SA' THEN
                   '02'
                 WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'SM' THEN
                   '05'
                 --WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'W' THEN
                 --  '07'
                 ELSE
                   '07'		--default to weekly
               END AS payfreq, 	   
               isnull(zzsui.account_number, '') AS suinum,
               #gross.work_state,
               --#gross_breakout.workloc AS wrkloccd,
			   #gross.occ_description,
			   /*
			   CONVERT(VARCHAR, min(CASE 
				 WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'D' THEN DATEADD(dd, -1, #wedate.wkend)		-- 'Daily'
				 WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'BW' THEN DATEADD(dd, -13, #wedate.wkend)	-- 'Bi-weekly'
				 WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'SM' THEN CASE 
																				WHEN DATEPART(dd, #wedate.wkend) = 15 THEN DATEADD(DAY, 1, EOMONTH(#wedate.wkend, -1)) 
																				WHEN #wedate.wkend = EOMONTH(#wedate.wkend) THEN DATEADD(DAY, 16, EOMONTH(#wedate.wkend, -1)) 
																				ELSE DATEADD(dd, -15, #wedate.wkend)
																			  END  -- 'Semi-monthly'
				 WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'M' THEN CASE 
																				WHEN EOMONTH(#wedate.wkend) = #wedate.wkend THEN DATEADD(DAY, 1, EOMONTH(#wedate.wkend, -1)) 
																				ELSE DATEADD(dd, 1, DATEADD(mm, -1, #wedate.wkend)) 
																			 END  -- 'Monthly'
				 WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'Q' THEN DATEADD(dd, -119, #wedate.wkend)	-- 'Quarterly'
				 WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'SA' THEN DATEADD(dd, -182, #wedate.wkend)	-- 'Semi-annually'
				 WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'A' THEN DATEADD(dd, -365, #wedate.wkend)	-- 'Annual'
				 --WHEN isnull(B.payfreq, '') = '07' THEN DATEADD(dd, -6, #wedate.wkend)						-- 'Weekly'
				 ELSE DATEADD(dd, -6, #wedate.wkend)      -- default to weekly
		       END), 112) as startdate,
               CONVERT(VARCHAR, MAX(#wedate.wkend), 112) as enddate,
			   */
			   CONVERT(VARCHAR, MIN(#wedate.work_start_date), 112) as startdate,
			   CONVERT(VARCHAR, MAX(#wedate.work_end_date), 112) as enddate,
               CONVERT(VARCHAR, #gross.pay_date, 112) AS paydate,
			   #gross.pay_type,
               SUM(#gross.gross) AS gross_A,
               --SUM(#net.net) AS netpay_A,
               SUM(ISNULL(#hours.hoursworked, 0)) AS hours_A
			/* don't need these
               CASE
                 WHEN #gross_breakout.regpay <> 0 THEN
                   'R'
                 ELSE
                   ''
               END AS paytype_R,
               SUM(CASE
                     WHEN #gross_breakout.regpay = 0 THEN
                       0
                     WHEN #gross_breakout.regpay IS NULL THEN
                       0
                     ELSE
                       #gross_breakout.regpay
                   END) AS gross_R,
               CASE
                 WHEN #gross_breakout.overtime <> 0 THEN
                   'O'
                 ELSE
                   ''
               END AS paytype_O,
               SUM(CASE
                     WHEN #gross_breakout.overtime = 0 THEN
                       0
                     WHEN #gross_breakout.overtime IS NULL THEN
                       0
                     ELSE
                       #gross_breakout.overtime
                   END) AS gross_O,
               CASE
                 WHEN #gross_breakout.vacay <> 0 THEN
                   'V'
                 ELSE
                   ''
               END AS paytype_V,
               SUM(CASE
                     WHEN #gross_breakout.vacay = 0 THEN
                       0
                     WHEN #gross_breakout.vacay IS NULL THEN
                       0
                     ELSE
                       #gross_breakout.vacay
                   END) AS gross_V,
               CASE
                 WHEN #gross_breakout.sickpay <> 0 THEN
                   'S'
                 ELSE
                   ''
               END AS paytype_S,
               SUM(CASE
                     WHEN #gross_breakout.sickpay = 0 THEN
                       0
                     WHEN #gross_breakout.sickpay IS NULL THEN
                       0
                     ELSE
                       #gross_breakout.sickpay
                   END) AS gross_S,
               CASE
                 WHEN #gross_breakout.holiday <> 0 THEN
                   'H'
                 ELSE
                   ''
               END AS paytype_H,
               SUM(CASE
                     WHEN #gross_breakout.holiday = 0 THEN
                       0
                     WHEN #gross_breakout.holiday IS NULL THEN
                       0
                     ELSE
                       #gross_breakout.holiday
                   END) AS gross_H,
               CASE
                 WHEN #gross_breakout.bonus <> 0 THEN
                   'B'
                 ELSE
                   ''
               END AS paytype_B,
               SUM(CASE
                     WHEN #gross_breakout.bonus = 0 THEN
                       0
                     WHEN #gross_breakout.bonus IS NULL THEN
                       0
                     ELSE
                       #gross_breakout.bonus
                   END) AS gross_B,
               CASE
                 WHEN #gross_breakout.sevpay <> 0 THEN
                   'E'
                 ELSE
                   ''
               END AS paytype_E,
               SUM(CASE
                     WHEN #gross_breakout.sevpay = 0 THEN
                       0
                     WHEN #gross_breakout.sevpay IS NULL THEN
                       0
                     ELSE
                       #gross_breakout.sevpay
                   END) AS gross_E,
               --CASE
               --  WHEN #deductions.pended <> 0 THEN
               --    'P'
               --  ELSE
               --    ''
               --END AS paytype_P,
               --SUM(CASE
               --      WHEN #deductions.pended = 0 THEN
               --        0
               --      WHEN #deductions.pended IS NULL THEN
               --        0
               --      ELSE
               --        #deductions.pended
               --    END) AS gross_P,
               CASE
                 WHEN #gross_breakout.commpay <> 0 THEN
                   'C'
                 ELSE
                   ''
               END AS paytype_C,
               SUM(CASE
                     WHEN #gross_breakout.commpay = 0 THEN
                       0
                     WHEN #gross_breakout.commpay IS NULL THEN
                       0
                     ELSE
                       #gross_breakout.commpay
                   END) AS gross_C,
               CASE
                 WHEN #gross_breakout.tippay <> 0 THEN
                   'T'
                 ELSE
                   ''
               END AS paytype_T,
               SUM(CASE
                     WHEN #gross_breakout.tippay = 0 THEN
                       0
                     WHEN #gross_breakout.tippay IS NULL THEN
                       0
                     ELSE
                       #gross_breakout.tippay
                   END) AS gross_T,
               CASE
                 WHEN #gross_breakout.miscpay <> 0 THEN
                   'M'
                 ELSE
                   ''
               END AS paytype_M,
               SUM(CASE
                     WHEN #gross_breakout.miscpay = 0 THEN
                       0
                     WHEN #gross_breakout.miscpay IS NULL THEN
                       0
                     ELSE
                       #gross_breakout.miscpay
                   END) AS gross_M
			*/
    INTO       #final_breakout
    FROM       #gross
    LEFT JOIN  #wedate ON #gross.eor_employee_id = #wedate.eor_employee_id
                       AND #gross.pay_sheet_id = #wedate.pay_sheet_id
    --INNER JOIN #net ON #gross.eor_employee_id = #net.eor_employee_id
    --                   AND #gross.pay_sheet_id = #net.pay_sheet_id
    --INNER JOIN #gross_breakout ON #gross.eor_employee_id = #gross_breakout.eor_employee_id
    --                        --AND #gross.pay_sheet_id = #gross_breakout.pay_sheet_id
				--			AND #gross.pay_type = #gross_breakout.pay_type
				--			AND #gross.work_state = #gross_breakout.work_state
				--			AND #gross.occ_description = #gross_breakout.occ_description
    --LEFT JOIN  #deductions ON #gross.eor_employee_id = #deductions.eor_employee_id
    --                          AND #gross.pay_sheet_id = #deductions.pay_sheet_id
    LEFT JOIN  #hours ON #gross.eor_employee_id = #hours.eor_employee_id
                         AND #gross.pay_sheet_id = #hours.pay_sheet_id
						 AND #gross.pay_type = #hours.pay_type
						 AND #gross.work_state = #hours.work_state
						 AND #gross.occ_description = #hours.occ_description
    --INNER JOIN capspay.Ps_Pay_Sheet paysht ON #gross.eor_employee_id = paysht.eor_employee_id
    --                                          AND #gross.pay_sheet_id = paysht.pay_sheet_id
				--							  AND paysht.Is_Deleted = 0
    INNER JOIN capspay.Eo_Eor_Employee emp ON #gross.eor_employee_id = emp.eor_employee_id AND emp.Is_Deleted = 0
	join capspay.aa_employee_type et
	on emp.employee_type_id = et.employee_type_id
	and et.is_deleted = 0
	and et.employee_type != 'CORP'
    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id AND emas.Is_Deleted = 0
    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
													   AND eadd.Is_Deleted = 0
                                                       AND eadd.is_latest = 1
                                                       AND eadd.addr_type = 'P'
    INNER JOIN #ps_proj_payfreq pp ON pp.pay_sheet_id = #gross.pay_sheet_id
	LEFT JOIN  #tmp_sui_acct zzsui ON #gross.work_state = zzsui.state
                                      AND zzsui.eor_id = @P_Eor_Id
	--WHERE #gross.Eor_Employee_Id = 1798907
    GROUP      BY
      #gross.eor_employee_id,
      emas.ssn,
      --#gross.verdiv,
      CASE
		WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'A' THEN
            '01'
        WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'BW' THEN
            '06'
        WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'D' THEN
            '08'
        WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'M' THEN
            '04'
        WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'Q' THEN
            '09'
        WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'SA' THEN
            '02'
        WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'SM' THEN
            '05'
        --WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'W' THEN
        --    '07'
        ELSE
            '07'	--default to weekly
      END,
      isnull(zzsui.account_number, ''),
      #gross.work_state,
	  #gross.occ_description,
      --#gross_breakout.workloc,
      --CONVERT(VARCHAR, #wedate.wkend, 112),  
      CONVERT(VARCHAR, #gross.pay_date, 112),
	  #gross.pay_type
	  /*
      CASE
        WHEN #gross_breakout.regpay <> 0 THEN
          'R'
        ELSE
          ''
      END,
      CASE
        WHEN #gross_breakout.overtime <> 0 THEN
          'O'
        ELSE
          ''
      END,
      CASE
        WHEN #gross_breakout.vacay <> 0 THEN
          'V'
        ELSE
          ''
      END,
      CASE
        WHEN #gross_breakout.sickpay <> 0 THEN
          'S'
        ELSE
          ''
      END,
      CASE
        WHEN #gross_breakout.holiday <> 0 THEN
          'H'
        ELSE
          ''
      END,
      CASE
        WHEN #gross_breakout.bonus <> 0 THEN
          'B'
        ELSE
          ''
      END,
      CASE
        WHEN #gross_breakout.sevpay <> 0 THEN
          'E'
        ELSE
          ''
      END,
      --CASE
      --  WHEN #deductions.pended <> 0 THEN
      --    'P'
      --  ELSE
      --    ''
      --END,
      CASE
        WHEN #gross_breakout.commpay <> 0 THEN
          'C'
        ELSE
          ''
      END,
      CASE
        WHEN #gross_breakout.tippay <> 0 THEN
          'T'
        ELSE
          ''
      END,
      CASE
        WHEN #gross_breakout.miscpay <> 0 THEN
          'M'
        ELSE
          ''
      END
	  */
    ORDER      BY
      #gross.eor_employee_id,
      paydate;
      --enddate;

	CREATE INDEX idx_final_breakout ON #final_breakout (eor_employee_id);

	/*
	--testing
	select * from #gross where Eor_Employee_Id = 1662563 and pay_sheet_id = 12610412 and pay_date = '2024-05-10'
	select * from #hours where Eor_Employee_Id = 1662563  and check_number = 500818064 --and pay_date = '2024-05-10'
	select * from #wedate where Eor_Employee_Id = 1662563 and Pay_Sheet_Id = 12610412
	select * from #ps_proj_payfreq where Pay_Sheet_Id = 12297364
	select * from #final_breakout where Eor_Employee_Id = 1607408 and paydate = '20200730' order by paydate, Pay_Type
	select Eor_Employee_Id, Pay_Date, sum(gross) from #gross where Eor_Employee_Id = 1798907 group by Eor_Employee_Id, pay_date order by Eor_Employee_Id, Pay_Date
	select Eor_Employee_Id, paydate, sum(gross_A) from #final_breakout where Eor_Employee_Id = 1798907 group by Eor_Employee_Id, paydate order by Eor_Employee_Id, paydate
	*/

	--testing
	--select '#wedate', we.*, ps.pay_date from #wedate we 
	--join capspay.ps_pay_sheet ps on ps.pay_sheet_id = we.pay_sheet_id
	--where we.Eor_Employee_Id = 1456177 --1662563
	--select '#final_breakout', * from #final_breakout where Eor_Employee_Id = 1457201 --1662563 --and paydate = '20240508'
	--select '#final_agg', * from #final_agg where employee_Id = 1278507 --1662563 --1456177 --and paydate = '20240508'

	--gather report data
	SELECT DISTINCT
			CONVERT(VARCHAR, A.ssn) as ssn, 
			CONVERT(VARCHAR, A.Eor_Employee_Id) as employee_id, 
			CONVERT(VARCHAR, ISNULL(B.Birth_Date, ''), 112) as birth_date,
			REPLACE(REPLACE(REPLACE(ISNULL(B.First_Name, ''),'&',''),'''',''),'|','') as first_name,
			REPLACE(REPLACE(REPLACE(ISNULL(B.middle_initial, ''),'&',''),'''',''),'|','') as middle_initial,
			REPLACE(REPLACE(REPLACE(ISNULL(B.Last_Name, ''),'&',''),'''',''),'|','') as last_name,
			LEFT(REPLACE(REPLACE(REPLACE(ISNULL(B.Addr_Line_1,'') + ' ' + ISNULL(B.Addr_Line_2, ''),'&',''),'''',''),'|',''), 30) as street,
			REPLACE(REPLACE(REPLACE(ISNULL(B.City, ''),'&',''),'''',''),'|','') as city,
			REPLACE(REPLACE(REPLACE(ISNULL(B.[State], ''),'&',''),'''',''),'|','') as [state],
			REPLACE(REPLACE(REPLACE(LEFT(ISNULL(B.Zip, ''), 5),'&',''),'''',''),'|','') as zip,
			REPLACE(REPLACE(REPLACE(LEFT(ISNULL(B.Country, ''), 2),'&',''),'''',''),'|','') as country,
			CONVERT(VARCHAR, ISNULL(B.hire_date, ISNULL(H.althiredate,'')), 112) as hire_date,
			CONVERT(VARCHAR, ISNULL(B.hire_date, ISNULL(H.althiredate,'')), 112) as rehire_date,		--use the orig hire date as the rehire date  --CONVERT(VARCHAR, ISNULL(ISNULL(H.althiredate, B.hire_date), ''), 112) 
			CONVERT(VARCHAR, ISNULL(W.work_end_date, ''), 112) as lastworkdate,
			REPLACE(REPLACE(REPLACE(REPLACE(ISNULL(A.suinum, ''),'&',''),'''',''),'|',''),'-','') as suinum,
			REPLACE(REPLACE(REPLACE(REPLACE(ISNULL(A.occ_description, ''),'&',''),'''',''),'|',''),'"','') as occ_description,
			ISNULL(A.work_state, '') as work_state,
			--populate these with the min start date and max end date in case of multiple start/end dates
			/*
			CONVERT(VARCHAR, (CASE 
				 WHEN isnull(B.payfreq, '') = '08' THEN DATEADD(dd, -1, A.enddate)		-- 'Daily'
				 WHEN isnull(B.payfreq, '') = '06' THEN DATEADD(dd, -13, A.enddate)		-- 'Bi-weekly'
				 WHEN isnull(B.payfreq, '') = '05' THEN CASE WHEN DATEPART(dd, A.enddate) = 15 THEN DATEADD(DAY, 1, EOMONTH(A.enddate, -1)) WHEN A.enddate = EOMONTH(A.enddate) THEN DATEADD(DAY, 16, EOMONTH(A.enddate, -1)) END  -- 'Semi-monthly'
				 WHEN isnull(B.payfreq, '') = '04' THEN CASE WHEN EOMONTH(A.enddate) = A.enddate THEN DATEADD(DAY, 1, EOMONTH(A.enddate, -1)) ELSE DATEADD(dd, 1, DATEADD(mm, -1, A.enddate)) END  -- 'Monthly'
				 WHEN isnull(B.payfreq, '') = '09' THEN DATEADD(dd, -119, A.enddate)	-- 'Quarterly'
				 WHEN isnull(B.payfreq, '') = '02' THEN DATEADD(dd, -182, A.enddate)	-- 'Semi-annually'
				 WHEN isnull(B.payfreq, '') = '01' THEN DATEADD(dd, -365, A.enddate)	-- 'Annual'
				 --WHEN isnull(B.payfreq, '') = '07' THEN DATEADD(dd, -6, A.enddate)	-- 'Weekly'
				 ELSE DATEADD(dd, -6, A.enddate)      -- default to weekly
		       END), 112) as periodstartdate,
			ISNULL(A.enddate, '') as periodenddate,
			*/
			CONVERT(VARCHAR, startdate) as periodstartdate,
			CONVERT(VARCHAR, enddate) as periodenddate,
			CONVERT(VARCHAR, ISNULL(A.paydate, ''), 112) as paydate,
			CASE 
                 WHEN isnull(B.payfreq, '') = '01' THEN
                   'Annual'
                 WHEN isnull(B.payfreq, '') = '06' THEN
                   'Bi-weekly'
                 WHEN isnull(B.payfreq, '') = '08' THEN
                   'Daily'
                 WHEN isnull(B.payfreq, '') = '04' THEN
                   'Monthly'
                 WHEN isnull(B.payfreq, '') = '09' THEN
                   'Quarterly'
                 --WHEN isnull(B.payfreq, '') = '02' THEN	--no Semi-annual option in Experian
                 --  'Semi-annual'
                 WHEN isnull(B.payfreq, '') = '05' THEN
                   'Semi-monthly'
                 WHEN isnull(B.payfreq, '') = '07' THEN
                   'Weekly'
                 ELSE
                   'Other' 
			END as payfrequency,
			CONVERT(VARCHAR, ISNULL(A.hours_A, 0)) as hours,
			CONVERT(VARCHAR, ISNULL(O.ytdhoursworked, 0)) as ytdhours,
			CONVERT(VARCHAR, ISNULL(A.gross_A, 0)) as gross,
			CONVERT(VARCHAR, ISNULL(C.ytdgross, 0)) as ytdgross,
			CONVERT(VARCHAR, F.rate) as rate,
			CONVERT(VARCHAR, CASE WHEN F.rate_units = 'H' THEN 'Hourly'
								  WHEN F.rate_units = 'D' THEN 'Daily'
								  WHEN F.rate_units = 'W' THEN 'Weekly'
								  WHEN F.rate_units = 'BW' THEN 'Bi-weekly'
								  WHEN F.rate_units = 'SM' THEN 'Semi-monthly'
								  WHEN F.rate_units = 'M' THEN 'Monthly'
								  WHEN F.rate_units = 'Q' THEN 'Quarterly'
								  WHEN F.rate_units = 'A' THEN 'Annual'
								  ELSE 'Lump-sum'
			END) as ratetype,
			ISNULL(A.pay_type, '') as pay_type,
			ISNULL(B.empstatus, '') as empstatus,
			REPLACE(REPLACE(REPLACE(ISNULL(B.Email, ''),'&',''),'''',''),'|','') as email
	INTO   #final_agg
	FROM   #final_breakout A
	JOIN #final_empinfo B on B.Eor_Employee_Id = A.Eor_Employee_Id --and B.Pay_Date = A.paydate
	JOIN #pe_pay_rate F on F.Eor_Employee_Id = A.Eor_Employee_Id --and F.pasofdate = A.paydate and F.occ_description = A.occ_description
	LEFT JOIN #backup_hiredate H on H.Eor_Employee_Id = A.Eor_Employee_Id		--  use the original hire date
	LEFT JOIN #lastworkdate W on W.Eor_Employee_Id = A.Eor_Employee_Id
	--JOIN #gross G on G.Eor_Employee_Id = A.Eor_Employee_Id and G.pay_type = A.pay_type and G.Pay_Date = A.paydate --and G.work_state = A.work_state
	LEFT JOIN #ytdgross C on C.Eor_Employee_Id = A.Eor_Employee_Id and C.pay_type = A.pay_type and C.work_state = A.work_state and C.occ_description = A.occ_description
	--JOIN #hours E on E.Eor_Employee_Id = A.Eor_Employee_Id and E.pay_type = G.pay_type --and E.Pay_Date = A.paydate and E.work_state = A.work_state
	LEFT JOIN #ytdhours O on O.Eor_Employee_Id = A.Eor_Employee_Id and O.pay_type = A.pay_type and O.work_state = A.work_state and O.occ_description = A.occ_description
	--WHERE A.Eor_Employee_Id = 567542

	--testing
	--select '#final_empinfo', * from #final_empinfo WHERE Eor_Employee_Id = 1457201
	--select '#final_breakout', * from #final_breakout WHERE Eor_Employee_Id = 1457201 order by paydate
	--select '#final_agg', * from #final_agg WHERE employee_id = 1457201 order by paydate

	--update the period start/end dates with the min and max of start/end dates for that paydate if there are multiple checks for the same paydate to reflect the overall range and also to avoid inflating the YTDs
	update A set A.periodstartdate = B.startdate, A.periodenddate = B.enddate
	from #final_agg A
	JOIN (select distinct eor_employee_id, paydate, min(startdate) as startdate, max(enddate) as enddate from #final_breakout group by eor_employee_id, paydate) B 
		on B.eor_employee_id = A.employee_id and B.paydate = A.paydate

	--testing 
	--select * from #final_breakout where Eor_Employee_Id = 1662563 and paydate = '20240510'
	--select * from #ytdgross where Eor_Employee_Id = 1662563
	--select * from #final_agg where employee_id = 1662563
	
	--The following takes care of 2 scenarios:
	-- 1. where the current period doesn't have some of the paycodes, work states, or occupations that were in the year-to-date, we should add the records with the YTD amounts but leave the current period hours and wages as 0
	-- 2. where some paycodes have ytdgross but no corresponding ytdhours
	;WITH employees AS (
	  SELECT
		*,
		ROW_NUMBER() OVER(PARTITION BY employee_id ORDER BY employee_id DESC) AS row_number
	  FROM #final_agg
	)

	insert into #final_agg
	select distinct y.ssn, y.employee_id, y.birth_date, y.first_name, y.middle_initial, y.last_name, y.street, y.city, y.state, y.zip, y.country, y.hire_date, y.rehire_date, y.lastworkdate, 
		x.suinum, x.occ_description, isnull(x.Work_State,''), y.periodstartdate, y.periodenddate, y.paydate, y.payfrequency, 0 as hours, x.ytdhoursworked as ytdhours, 0 as gross, x.ytdgross, y.rate, y.ratetype, x.pay_type, y.empstatus, y.email
	from (select ssn, employee_id, birth_date, first_name, middle_initial, last_name, street, city, state, zip, country, hire_date, rehire_date, lastworkdate, 
		periodstartdate, periodenddate, paydate, payfrequency, rate, ratetype, pay_type, empstatus, email
		from employees
		where row_number = 1
		--where employee_id = 1758468
	) y
	join (SELECT distinct A.Eor_Employee_Id, A.Pay_Type, A.Work_State, A.occ_description, isnull(B.ytdhoursworked, 0) as ytdhoursworked, isnull(A.ytdgross, 0) as ytdgross, D.account_number as suinum 
			FROM #ytdgross A
			LEFT JOIN #ytdhours B on B.Eor_Employee_Id = A.Eor_Employee_Id and B.pay_type = A.pay_type and B.work_state = A.work_state and B.occ_description = A.occ_description
			LEFT JOIN #tmp_sui_acct D on D.eor_id = @P_Eor_Id and D.state = a.Work_State
			LEFT JOIN #final_agg C on C.employee_id = A.Eor_Employee_Id and C.pay_type = A.pay_type and C.work_state = A.work_state and C.occ_description = A.occ_description
			WHERE C.employee_id is null
			--AND A.Eor_Employee_Id = 1758468
		) x on x.eor_employee_id = y.employee_id


/*
	--testing 
	--FEINs
	select * from CapsPay.Aa_Eor where eor_id = 1  --CAPS: 27-4217142, PAI: 27-4217256
	--report period vs. ytd
	select '#hours', * from #hours where Eor_Employee_Id = 1748123 order by Pay_Type , Work_State, occ_description
	select '#gross', * from #gross where Eor_Employee_Id = 1748123 order by Pay_Type, Work_State, occ_description
	select '#final_breakout', * from #final_breakout where Eor_Employee_Id = 1748123 order by Pay_Type, Work_State, occ_description
	select '#tmpytdhours', * from #tmpytdhours where Eor_Employee_Id = 1748123 order by Pay_Type, Work_State, occ_description
	select '#ytdhours', * from #ytdhours where Eor_Employee_Id = 1748123 order by Pay_Type, Work_State , occ_description
	select '#ytdgross', * from #ytdgross where Eor_Employee_Id = 1748123 order by Pay_Type, Work_State, occ_description
	select '#final_agg', * from #final_agg where employee_id = 1748123 order by Pay_Type, Work_State, occ_description

	--employee counts
	select count(distinct Eor_Employee_Id) from #final_empinfo
	select count(distinct Eor_Employee_Id) from #emppayinfo
	select count(distinct Eor_Employee_Id) from #backup_hiredate
	select count(distinct Eor_Employee_Id) from #pe_pay_rate 
	select count(distinct Eor_Employee_Id) from #gross
	select count(distinct Eor_Employee_Id) from #ytdgross
	select count(distinct Eor_Employee_Id) from #pe_pay_rate 
	select count(distinct Eor_Employee_Id) from #final_breakout where gross_A <> 0
	select count(distinct employee_id) from #final_agg where CONVERT(decimal, gross) <> 0
	select A.* from #final_breakout A
	left join #final_agg B on A.Eor_Employee_Id = B.employee_id
	where B.employee_id is null
	select count(distinct B.ssn) from #final_agg A 
	join #final_agg B on B.employee_id = A.employee_id where CONVERT(decimal, B.gross) <> 0
	select pay_type, count(distinct ssn) from #final_agg group by Pay_Type order by Pay_Type

	--wages
	select pay_type, sum(convert(decimal, gross)) from #gross group by Pay_Type order by Pay_Type
	select pay_type, sum(convert(decimal, gross)) from #final_agg group by Pay_Type order by Pay_Type
	select Eor_Employee_Id, sum(convert(decimal, gross)) from #gross where Pay_Type = '20' group by Eor_Employee_Id order by Eor_Employee_Id
	select Eor_Employee_Id, sum(convert(decimal, gross_A)) from #final_breakout where Pay_Type = '20' group by Eor_Employee_Id order by Eor_Employee_Id
	select employee_id, sum(convert(decimal, gross)) from #final_agg where Pay_Type = '20' group by employee_id order by employee_id

	select Eor_Employee_Id, Pay_Date, sum(gross) from #gross where Eor_Employee_Id = 1607408 and pay_type = 497 group by Eor_Employee_Id, pay_date order by Eor_Employee_Id, Pay_Date
	select Eor_Employee_Id, paydate, sum(gross_A) from #final_breakout where Eor_Employee_Id = 1607408 and pay_type = 497 group by Eor_Employee_Id, paydate order by Eor_Employee_Id, paydate
	select * from #gross where Eor_Employee_Id = 1607408 and pay_type = 497 --pay_date = '2020-07-30' order by pay_date, Pay_Type
	select * from #final_breakout where Eor_Employee_Id = 1607408 and pay_type = 497 --paydate = '20200730' order by paydate, Pay_Type
	select * from #final_agg where employee_id = 1607408 and pay_type = 497 --order by paydate, Pay_Type
	select * from #wedate where Eor_Employee_Id = 1607408
*/


    -----TEXT OUTPUT--------
	--FINAL OUTPUT
	----EmployeePayroll data: : CastandCrew_CAPS_00037128_YYYYMMDD_HHMMSS_EMPLOYEEPAYROLL_EESV1.txt
	SELECT @header_out = 'SSN|EmployeeID|DateOfBirth|FirstName|MiddleName|LastName|GenerationCode|Street|City|State|PostalCode|CountryCode|OriginalHireDate|RehireDate|TerminationDate|LastDayWorked|TerminationReasonCode|SeparationComments|SUI|JobTitle|JobTenure|EmployerLocationID|FEIN|WorkSiteLocationID|WorkState|PayPeriodStartDate|PayPeriodEndDate|PayCheckDate|PayFrequency|Hours|HoursYTD|Wages|WagesYTD|WageRate|WageRateType|Currency|PayCode|EmploymentType|WageType|SalarySchedule|EmploymentStatus|EmploymentStatusDescription|LeaveStartDate|LeaveEndDate|ApplicantID|Email|Union|SupervisorName|SupervisorSSN|SupervisorEmployeeID|SupervisorEmail|SupervisorPhone'

	INSERT INTO #final_out_emppayroll
                (recordType,
                 sortOrder,
				 ssn,
				 employeeId,
                 data)
    SELECT '000header',
           '00000000000',
		   '000000000',
		   0,
           @header_out;

	INSERT INTO #final_out_emppayroll
                (recordType,
                 sortOrder,
				 ssn,
				 employeeId,
                 data)
	SELECT 'EEPAYROLL',
        '00000000001',
		ssn,
		employee_id,
		concat( 
			A.ssn, @separator, 
			A.employee_id, @separator, 
			A.birth_date, @separator,
			A.first_name, @separator,
			A.middle_initial, @separator,
			A.last_name, @separator,
			'', @separator,		--GenerationCode, no info skipped
			A.street, @separator,
			A.city, @separator,
			A.[state], @separator,
			A.zip, @separator,
			A.country, @separator,
			A.hire_date, @separator,
			A.rehire_date, @separator,		--rehire date
			'', @separator,		--TerminationDate, not required
			A.lastworkdate, @separator,
			'', @separator,		--TerminationReason Code, not required
			'', @separator,		--SeparationComments, not required
			A.suinum, @separator,
			A.occ_description, @separator,
			'', @separator,		--JobTenure
			CASE WHEN @P_EOR_ID = 1 THEN '17679' ELSE '17697' END, @separator,
			REPLACE(REPLACE(REPLACE(REPLACE(ISNULL(D.Fed_Id, ''),'&',''),'''',''),'|',''),'-',''), @separator,
			'', @separator,		--WorkSiteLocationID
			work_state, @separator,
			periodstartdate, @separator,
			periodenddate, @separator,
			paydate, @separator,
			payfrequency, @separator,
			hours, @separator,
			ytdhours, @separator,
			gross, @separator,
			ytdgross, @separator,
			rate, @separator,
			ratetype, @separator,
			'USD', @separator,
			A.pay_type, @separator,
			'', @separator,			--EmploymentType: no info skipped
			CASE WHEN payty.Description LIKE '%salary%' THEN 'Salary'
				WHEN (payty.is_regular_pay = 1 OR payty.is_overtime_pay = 1)
								  AND payty.Is_Misc = 0
								  AND payty.Is_Expense = 0
								  AND payty.Is_Other_Pay = 0
								  AND payty.description NOT LIKE '%salary%'
                                  AND payty.description NOT LIKE '%bonus%'
                                  AND payty.description NOT LIKE '%commission%' 
								  AND payty.description NOT LIKE '%diem%'
								  AND payty.description NOT LIKE '%mileage%' THEN 'Hourly'
				 WHEN ratetype = 'Hourly' THEN 'Hourly'
                 WHEN payty.description like '%diem%' THEN 'Per Diem'
                 WHEN payty.description LIKE '%commission%' THEN 'Commission'
				 WHEN payty.description LIKE '%mileage%' THEN 'Mileage'
                 --WHEN (payty.Is_Misc = 1 OR payty.Is_Other_Pay = 1 or payty.Is_Expense = 1)
                 --                 AND payty.description NOT LIKE '%bonus%'
                 --                 AND payty.description NOT LIKE '%commission%' THEN 'miscpay'
				 ELSE 'Other'
			END, @separator,
			'', @separator,		--SalarySchedule, not required
			ISNULL(A.empstatus, ''), @separator,
			ISNULL(CASE WHEN A.empstatus = 'A' THEN 'Active' ELSE 'Inactive' END, ''), @separator,
			'', @separator,		--LeaveStartDate, not required
			'', @separator,		--LeaveEndDate, not required
			'', @separator,		--ApplicantID, not required
			A.email, @separator,
			'',  @separator,	--Union, not required
			'' , @separator,	--SupervisorName, not required
			'' , @separator,	--SupervisorSSN, not required
			'' , @separator,	--Supervisor EmployeeID, not required
			'' , @separator,	--SupervisorEmail, not required
			''					--SupervisorPhone, not required
		)
	FROM   #final_agg A
	JOIN CapsPay.Aa_Eor D on D.Eor_Id = @P_Eor_Id
	JOIN Capspay.Pr_Pay_Type payty on payty.pay_type = A.pay_type

	--INSERT INTO #final_out_emppayroll (recordType, sortOrder, data) SELECT '000footer', '99999999999', ''  --add carriage return

	--testing
	--select '#final_out_emppayroll', * from #final_out_emppayroll where employeeId = 1758468 order by sortOrder

	----Location data: CastandCrew_CAPS_00037128_YYYYMMDD_HHMMSS_LOCATION_EESV1.txt
	INSERT INTO #final_out_location (recordType, sortOrder, data)
	SELECT '000header',
           '00000000000',
		   'EmployerLocationID|FEIN|SEIN|EntityName|InternalLocationName|ExternalLocationName|LocationType|DateOpened|DateClosed|Street|City|State|PostalCode|CountryCode|PhoneNumber|FaxNumber|EmailAddress|ContactName|ContactStreet|ContactCity|ContactState|ContactPostalCode|ContactPhoneNumber|ContactFaxNumber|ContactEmailAddress'  
	UNION ALL
	SELECT
		'LOCATION',
        '00000000001',
	concat(CASE WHEN @P_Eor_Id = 1 THEN '17679' ELSE '17697' END, @separator,
		REPLACE(REPLACE(REPLACE(REPLACE(ISNULL(Fed_Id, ''),'&',''),'''',''),'|',''),'-',''), @separator,
		'', @separator,
		Corp_Name, @separator,
		'', @separator,
		'', @separator,
		'Office', @separator,
		'', @separator,
		'', @separator,
		REPLACE(REPLACE(REPLACE(ISNULL(Addr_Line_1, ''),'&',''),'''',''),'|','') + ' ' + REPLACE(REPLACE(REPLACE(ISNULL(Addr_Line_2, ''),'&',''),'''',''),'|',''), @separator,
		ISNULL(City, ''), @separator,
		[State], @separator,
		LEFT(Zip, 5), @separator,
		Country, @separator,
		'', @separator,
		'', @separator,
		'', @separator,
		'', @separator,
		'', @separator,
		'', @separator,
		'', @separator,
		'', @separator,
		'', @separator,
		'', @separator,
		''
	)
	FROM Capspay.Aa_Eor 
	WHERE --Eor_Id in (1,3) 
	Eor_Id = @P_Eor_Id

	--INSERT INTO #final_out_location (recordType, sortOrder, data) SELECT '000footer', '99999999999', ''  --add carriage return
				
	--testing
	--select '#final_out_location', * from #final_out_location order by sortOrder

	----PayCode data: : CastandCrew_CAPS_00037128_YYYYMMDD_HHMMSS_PAYCODE_EESV1.txt
	INSERT INTO #final_out_paycode (recordType, sortOrder, data)
	SELECT '000header',
           '00000000000',
		'PayCode|Description|Category'  
	UNION ALL
	SELECT 'PAYCODE',
           '00000000001',
	concat(
		pay_type, @separator,
		REPLACE(REPLACE(REPLACE(ISNULL(Description, ''),'&',''),'''',''),'|',''), @separator,
		''
	)
	FROM Capspay.Pr_Pay_Type 
	WHERE Is_Deleted = 0
	AND (Status = 'A'
			OR Pay_Type in (select distinct Pay_Type from #final_agg))  -- include those that were used in the payroll but maybe inactivated

	--INSERT INTO #final_out_paycode (recordType, sortOrder, data) SELECT '000footer', '99999999999', ''  --add carriage return

	--testing
	--select '#final_out_paycode', * from #final_out_paycode order by sortOrder


	/*
	--TESTING
	--select '#tmp_sui_acct', * from #tmp_sui_acct order by eor_id, state
	select '#emppayinfo', * from #emppayinfo where Eor_Employee_Id = 1860092 order by Eor_Employee_Id
	select '#wedate', * from #wedate where Eor_Employee_Id = 1860092 order by Eor_Employee_Id
	select distinct '#ps_proj_payfreq', A.* from #ps_proj_payfreq A
		join #gross B on B.pay_sheet_id = A.Pay_Sheet_Id where B.Eor_Employee_Id = 1860092 order by A.pay_sheet_id
	select '#pe_pay_rate', * from #pe_pay_rate where Eor_Employee_Id = 1860092 order by Eor_Employee_Id--, pay_sheet_id
	--select '#ps_pay_rate', * from #ps_pay_rate where Eor_Employee_Id = 1860092 order by Eor_Employee_Id, pay_sheet_id
	--select '#rate1', * from #rate1 where Eor_Employee_Id = 1830953 order by Eor_Employee_Id
	--select '#rate2', * from #rate2 where Eor_Employee_Id = 1830953 order by Eor_Employee_Id
	--select '#rate3', * from #rate3 where Eor_Employee_Id = 1830953 order by Eor_Employee_Id
	--select '#calcrate', * from #calcrate where Eor_Employee_Id = 1830953 order by Eor_Employee_Id
	select '#lastworkdate', * from #lastworkdate where Eor_Employee_Id = 1860092 order by Eor_Employee_Id
	select '#backup_hiredate', * from #backup_hiredate where Eor_Employee_Id = 1860092 order by Eor_Employee_Id
	select '#gross', * from #gross where Eor_Employee_Id = 1335215 order by Eor_Employee_Id, pay_sheet_id
	select '#gross_breakout', * from #gross_breakout where Eor_Employee_Id = 1335215 order by Eor_Employee_Id
	select '#tmphours', * from #tmphours where Eor_Employee_Id = 1335215 order by Eor_Employee_Id
	select '#hours', * from #hours where Eor_Employee_Id = 1335215 order by Eor_Employee_Id, pay_sheet_id
	select '#ytdgross', * from #ytdgross where Eor_Employee_Id = 1335215 order by Eor_Employee_Id
	select '#ytdgross_breakout', * from #ytdgross_breakout where Eor_Employee_Id = 1335215 order by Eor_Employee_Id
	select '#tmpytdhours', * from #tmpytdhours where Eor_Employee_Id = 1335215 and work_state = 'NY' order by Eor_Employee_Id
	select '#ytdhours', * from #ytdhours where Eor_Employee_Id = 1335215 order by Eor_Employee_Id
    --select '#net', * from #net where Eor_Employee_Id = 1830953 order by Eor_Employee_Id
	--select '#deductions', * from #deductions where Eor_Employee_Id = 1830953 order by Eor_Employee_Id
		
	select '#final_empinfo', * from #final_empinfo where Eor_Employee_Id = 1860092 order by Eor_Employee_Id
	select '#final_breakout', * from #final_breakout where Eor_Employee_Id = 1457201 order by Eor_Employee_Id
	select '#final_ytd_breakout', * from #final_ytd_breakout where Eor_Employee_Id = 1860092 order by Eor_Employee_Id
	select '#final_agg', * from #final_agg where employee_id = 1457201 order by employee_id     --ssn = '154845530'
	select '#final_out_emppayroll', * from #final_out_emppayroll where EmployeeId = 1451800	--ssn = '154845530'
	*/

	--Final output
	--select @payroll_file_name, @location_file_name, @paycode_file_name
	if @P_File_Type = 1
		select [data] from #final_out_emppayroll order by sortOrder, data
	else if @P_File_Type = 2
		select [data] from #final_out_location order by sortOrder, data
	else if @P_File_Type = 3
		select [data] from #final_out_paycode order by sortOrder, data


	IF OBJECT_ID('tempdb..#pe_pay_rate') IS NOT NULL
    DROP TABLE #pe_pay_rate;

 	--IF OBJECT_ID('tempdb..#ps_pay_rate') IS NOT NULL
  --  DROP TABLE #ps_pay_rate;

	IF OBJECT_ID('tempdb..#lastworkdate') IS NOT NULL
    DROP TABLE #lastworkdate;

	IF OBJECT_ID('tempdb..#backup_hiredate') IS NOT NULL
    DROP TABLE #backup_hiredate;

	IF OBJECT_ID('tempdb..#final_empinfo') IS NOT NULL
    DROP TABLE #final_empinfo;

	IF OBJECT_ID('tempdb..#emppayinfo') IS NOT NULL
    DROP TABLE #emppayinfo

	IF OBJECT_ID('tempdb..#ytdgross') IS NOT NULL
    DROP TABLE #ytdgross

	IF OBJECT_ID('tempdb..#ytdgross_breakout') IS NOT NULL
    DROP TABLE #ytdgross_breakout

	--IF OBJECT_ID('tempdb..#rate1') IS NOT NULL
 --   DROP TABLE #rate1

	--IF OBJECT_ID('tempdb..#rate2') IS NOT NULL
 --   DROP TABLE #rate2

	--IF OBJECT_ID('tempdb..#rate3') IS NOT NULL
 --   DROP TABLE #rate3

	IF OBJECT_ID('tempdb..#calcrate') IS NOT NULL
    DROP TABLE #calcrate

	IF OBJECT_ID('tempdb..#final_ytd_breakout') IS NOT NULL
    DROP TABLE #final_ytd_breakout

	IF OBJECT_ID('tempdb..#wedate') IS NOT NULL
    DROP TABLE #wedate;

	IF OBJECT_ID('tempdb..#gross') IS NOT NULL
    DROP TABLE #gross;

	--IF OBJECT_ID('tempdb..#net') IS NOT NULL
 --   DROP TABLE #net;

	IF OBJECT_ID('tempdb..#gross_breakout') IS NOT NULL
    DROP TABLE #gross_breakout;

	--IF OBJECT_ID('tempdb..#deductions') IS NOT NULL
 --   DROP TABLE #deductions;

	IF OBJECT_ID('tempdb..#tmphours') IS NOT NULL
    DROP TABLE #tmphours

	IF OBJECT_ID('tempdb..#hours') IS NOT NULL
    DROP TABLE #hours;

 	IF OBJECT_ID('tempdb..#tmpytdhours') IS NOT NULL
    DROP TABLE #tmpytdhours

 	IF OBJECT_ID('tempdb..#ytdhours') IS NOT NULL
    DROP TABLE #ytdhours;

	IF OBJECT_ID('tempdb..#final_breakout') IS NOT NULL
    DROP TABLE #final_breakout;
 
	IF OBJECT_ID('tempdb..#final_agg') IS NOT NULL
    DROP TABLE #final_agg
  
	IF OBJECT_ID('tempdb..#final_out') IS NOT NULL
    DROP TABLE #final_out

 	IF OBJECT_ID('tempdb..#final_out_emppayroll') IS NOT NULL
    DROP TABLE #final_out_emppayroll

  	IF OBJECT_ID('tempdb..#final_out_location') IS NOT NULL
    DROP TABLE #final_out_location

  	IF OBJECT_ID('tempdb..#final_out_paycode') IS NOT NULL
    DROP TABLE #final_out_paycode

	IF OBJECT_ID('tempdb..#tmp_sui_acct') IS NOT NULL
    DROP TABLE #tmp_sui_acct
	
	IF OBJECT_ID('tempdb..#ps_proj_payfreq') IS NOT NULL
	DROP TABLE #ps_proj_payfreq
	

END 

