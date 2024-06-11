SET QUOTED_IDENTIFIER ON
GO
--CREATE PROCEDURE [CapsPay].[rp_equifax_weekly] (
DECLARE
										   @P_Invoice_Group_From BIGINT,
                                           @P_Invoice_Group_To   BIGINT,
                                           @P_Invoice_Date_From  DATE = '05/09/2024',
                                           @P_Invoice_Date_To    DATE = '05/09/2024',
                                           @P_Rpt_Fmt            VARCHAR(50),
                                           @P_User_Id            BIGINT = 47069,
                                           @P_Eor_Id             BIGINT = 1
--)
--AS
   BEGIN


      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF OBJECT_ID('tempdb..#pe_pay_rate') IS NOT NULL
    DROP TABLE #pe_pay_rate;


	IF OBJECT_ID('tempdb..#backup_hiredate') IS NOT NULL
    DROP TABLE #backup_hiredate;

	IF OBJECT_ID('tempdb..#final') IS NOT NULL
    DROP TABLE #final;

	IF OBJECT_ID('tempdb..#emppayinfo') IS NOT NULL
    DROP TABLE #emppayinfo

	IF OBJECT_ID('tempdb..#empgross') IS NOT NULL
    DROP TABLE #empgross

	IF OBJECT_ID('tempdb..#partsinfo') IS NOT NULL
    DROP TABLE #partsinfo

	IF OBJECT_ID('tempdb..#rate1') IS NOT NULL
    DROP TABLE #rate1

	IF OBJECT_ID('tempdb..#rate2') IS NOT NULL
    DROP TABLE #rate2

	IF OBJECT_ID('tempdb..#rate3') IS NOT NULL
    DROP TABLE #rate3

	IF OBJECT_ID('tempdb..#calcrate') IS NOT NULL
    DROP TABLE #calcrate

	IF OBJECT_ID('tempdb..#final210') IS NOT NULL
    DROP TABLE #final210

	IF OBJECT_ID('tempdb..#dwe') IS NOT NULL
    DROP TABLE #dwe;

	IF OBJECT_ID('tempdb..#gross') IS NOT NULL
    DROP TABLE #gross;

	IF OBJECT_ID('tempdb..#net') IS NOT NULL
    DROP TABLE #net;

	IF OBJECT_ID('tempdb..#breakout') IS NOT NULL
    DROP TABLE #breakout;

	IF OBJECT_ID('tempdb..#deductions') IS NOT NULL
    DROP TABLE #deductions;

	IF OBJECT_ID('tempdb..#tmpmonth') IS NOT NULL
    DROP TABLE #tmpmonth

	IF OBJECT_ID('tempdb..#hours') IS NOT NULL
    DROP TABLE #hours;

	IF OBJECT_ID('tempdb..#final220') IS NOT NULL
    DROP TABLE #final220;

	IF OBJECT_ID('tempdb..#t_out') IS NOT NULL
    DROP TABLE #t_out

	IF OBJECT_ID('tempdb..#tmp_sui_acct') IS NOT NULL
    DROP TABLE #tmp_sui_acct

	IF OBJECT_ID('tempdb..#ps_proj_payfreq') IS NOT NULL
	DROP TABLE #ps_proj_payfreq



      DECLARE @start_date DATE
      DECLARE @end_date DATE
      DECLARE @start_date_ytd DATE
      DECLARE @header_out VARCHAR(MAX);
      DECLARE @footer_out VARCHAR(MAX)

      IF @P_Invoice_Date_From IS NULL
        BEGIN
            SELECT @P_Invoice_Date_From = MIN(pay_date),
                   @P_Invoice_Date_To = MAX(pay_date)
            FROM   Capspay.Pr_Invoice_Group
            WHERE  invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_From
                   AND is_deleted = 0
        END

      SET @start_date_ytd = DATEADD(yy, DATEDIFF(yy, 0, @P_Invoice_Date_From), 0) -- do not change
	  -- SET @start_date_ytd = @P_Invoice_Date_From;
      SET @start_date = @P_Invoice_Date_From;
      SET @end_date = @P_Invoice_Date_To;

      -- FILE: caps202_emp_info.sql
      -- SET @start_date = cast(DATEADD(wk, -1, DATEADD(DAY, 1-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) as date) -- Sunday of previous week
      -- SET @end_date = cast(DATEADD(wk, 0, DATEADD(DAY, 0-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) as date) -- Saturday of previous week
      --set @start_date = '2017-01-15'
      --set @end_date = '2017-01-21'
      IF @P_Eor_Id = 1
        SET @header_out = '000HEADER                                                                                                 02.0017679EMPLOYER            I      ';
      ELSE IF @P_Eor_Id = 3
        SET @header_out = '000HEADER                                                                                                 02.0017697EMPLOYER            I      ';

      SET @footer_out =
'999FOOTER                                                                                                                                                                                                                                                                                                                        '
    ;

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

    CREATE TABLE #t_out
      (
         record_type VARCHAR(20),
         sort_order  VARCHAR(500),
         data        VARCHAR(MAX)
      );

    -- alt hire dates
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
               AND (@P_Invoice_Group_From IS NULL
                     OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
               AND (@P_Invoice_Date_From IS NULL
                     OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
			   AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
    GROUP      BY
      paysht.eor_employee_id;


   CREATE INDEX idx_backup_hiredate ON #backup_hiredate (eor_employee_id);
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
                 WHEN isnull(proj.pay_frequency, emp.pay_frequency) = 'A' THEN
                   '01'
                 WHEN isnull(proj.pay_frequency, emp.pay_frequency) = 'BW' THEN
                   '06'
                 WHEN isnull(proj.pay_frequency, emp.pay_frequency) = 'D' THEN
                   '08'
                 WHEN isnull(proj.pay_frequency, emp.pay_frequency) = 'M' THEN
                   '04'
                 WHEN isnull(proj.pay_frequency, emp.pay_frequency) = 'Q' THEN
                   '09'
                 WHEN isnull(proj.pay_frequency, emp.pay_frequency) = 'SA' THEN
                   '02'
                 WHEN isnull(proj.pay_frequency, emp.pay_frequency) = 'SM' THEN
                   '05'
                 WHEN isnull(proj.pay_frequency, emp.pay_frequency) = 'W' THEN
                   '07'
                 ELSE
                   '02'
               END AS payfreq,
               CASE
                 WHEN emp.employee_type_id = 2 THEN
                   'W'
                 ELSE
                   'E'
               END AS verdiv,
               REPLACE(REPLACE(occ.description, CHAR(10), ''), CHAR(150), CHAR(45)) AS occ_description,
               paysht.pay_date,
               CASE
                 WHEN @P_Eor_Id = 1 THEN
                   CASE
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
                   END
                 ELSE
                   eadd.state
               END AS work_state,
               CASE
                 WHEN tcg.location_id IS NULL THEN
                   eadd.state
                 ELSE
                   loc.loc_name
               END AS loc_name,
               tcg.work_end_date AS workenddate,
               eadd.addr_line_1,
               eadd.addr_line_2,
               eadd.city,
               eadd.state,
               eadd.zip
    INTO       #final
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
                INNER JOIN capspay.Su_Location loc ON tcg.location_id = loc.location_id
                INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
				join capspay.aa_employee_type et
				on emp.employee_type_id = et.employee_type_id
				and et.is_deleted = 0
				and et.employee_type != 'CORP'
                INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
				LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                WHERE      igrp.eor_id = @P_Eor_Id
                           AND (@P_Invoice_Group_From IS NULL
                                 OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                           AND (@P_Invoice_Date_From IS NULL
                                 OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
                           AND emas.ssn NOT LIKE '9%'
                           AND loc.country = 'US'
						   AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
                GROUP      BY
                 paysht.eor_employee_id) zz
    INNER JOIN CapsPay.tc_timecard_gross tcg ON zz.tcgid = tcg.timecard_gross_id
                                                AND tcg.is_deleted = 0
    INNER JOIN capspay.Tc_Timecard_Header hed ON tcg.timecard_header_id = hed.timecard_header_id
                                                 AND hed.is_deleted = 0
    INNER JOIN capspay.Ps_Pay_Sheet paysht ON hed.pay_sheet_id = paysht.pay_sheet_id
                                              AND paysht.is_deleted = 0
    INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
    INNER JOIN capspay.Su_Location loc ON tcg.location_id = loc.location_id
    INNER JOIN capspay.Eo_Eor_Employee emp ON zz.eor_employee_id = emp.eor_employee_id
	join capspay.aa_employee_type et
	on emp.employee_type_id = et.employee_type_id
	and et.is_deleted = 0
	and et.employee_type != 'CORP'
    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON zz.eor_employee_id = eadd.eor_employee_id
                                                       AND eadd.is_latest = 1
                                                       AND eadd.addr_type = 'P'
    INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = hed.batch_id
                                      AND pb.is_deleted = 0
    INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                          AND proj.is_deleted = 0
	LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
    WHERE      eadd.country = 'US' AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'));

	CREATE INDEX idx_final ON #final (eor_employee_id);
    -- final query
    INSERT INTO #t_out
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
              CHAR(60), #final.addr_line_1), CONVERT(CHAR(60), isnull(#final.addr_line_2, '')), CONVERT(CHAR(60), ' '), CONVERT(CHAR(60), #final.city), CONVERT(CHAR(2), #final.state),
              CONVERT(CHAR(16), #final.zip),
              CONVERT(CHAR(2), ' '), CONVERT(CHAR(20), ' '), CONVERT(CHAR(64), ' '), CONVERT(CHAR(2777), ' '), CONVERT(CHAR(8), CONVERT(VARCHAR, birth_date, 112)), CONVERT(CHAR(1175), ' '),
              CONVERT(CHAR(1), ' '),
              CONVERT(CHAR(1), ' '), CONVERT(CHAR(1), ' '), CONVERT(CHAR(1), ' '), CONVERT(CHAR(1), ' '), CONVERT(CHAR(1), ' '), CONVERT(CHAR(1), ' '), CONVERT(CHAR(1), ' '), CONVERT(CHAR(1), ' '),
              CONVERT(CHAR(20), ' '))
    FROM      #final
    LEFT JOIN #tmp_sui_acct zzsui ON #final.work_state = zzsui.state
                                     AND zzsui.eor_id = @P_Eor_Id
    LEFT JOIN #backup_hiredate ON #final.eor_employee_id = #backup_Hiredate.eor_employee_id
    JOIN      CapsPay.Aa_Eor eor ON eor.eor_id = @P_Eor_Id
    ORDER     BY
      ssn,
      workenddate;

    -- FILE: caps210_work_period_info.sql
    ---------------------------------------
    --emp info
    SELECT     DISTINCT
               paysht.eor_employee_id,
               emas.ssn,
               CASE
                 WHEN emp.employee_type_id = 2 THEN
                   'W'
                 ELSE
                   'E'
               END AS verdiv
    INTO       #emppayinfo
    FROM       capspay.Pr_Invoice_Group igrp
    INNER JOIN capspay.Ps_Pay_Sheet paysht ON igrp.invoice_group_id = paysht.invoice_group_id
                                              AND igrp.is_deleted = 0
                                              AND igrp.is_error = 0
                                              AND igrp.is_sent_to_accounting = 1
                                              AND paysht.is_deleted = 0
    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
	join capspay.aa_employee_type et
	on emp.employee_type_id = et.employee_type_id
	and et.is_deleted = 0
	and et.employee_type != 'CORP'
    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
                                                       AND eadd.is_latest = 1
                                                       AND eadd.addr_type = 'P'
    WHERE      (@P_Invoice_Group_From IS NULL
                 OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
               AND (@P_Invoice_Date_From IS NULL
                     OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
               AND igrp.eor_id = @P_Eor_Id
               AND eadd.country = 'us'
               AND emas.ssn NOT LIKE '9%'

	CREATE INDEX idx_emp_pay_info ON #emppayinfo (eor_employee_id);
    -- gross
    SELECT eor_employee_id,
           SUM(grs) ytdgross
    INTO   #empgross
    FROM   (SELECT     paysht.eor_employee_id,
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
														AND tcg.Is_Taxable = 1
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
                                                               AND eadd.is_latest = 1
                                                               AND eadd.addr_type = 'P'
			LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
            WHERE      (@P_Invoice_Group_From IS NULL
                         OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                       AND (@P_Invoice_Date_From IS NULL
                             OR igrp.pay_date BETWEEN @start_date_ytd AND @end_date)
                       AND igrp.eor_id = @P_Eor_Id
                       AND eadd.country = 'us'
                       AND emas.ssn NOT LIKE '9%'
					   AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id
            UNION ALL
            SELECT     paysht.eor_employee_id,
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
												 AND tce.Is_Taxable = 1
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
                                                               AND eadd.is_latest = 1
                                                               AND eadd.addr_type = 'P'
			LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
            WHERE      igrp.pay_date BETWEEN @start_date_ytd AND @end_date
                       AND igrp.eor_id = @P_Eor_Id
                       AND eadd.country = 'us'
                       AND emas.ssn NOT LIKE '9%'
					   AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id
            UNION ALL
            SELECT     paysht.eor_employee_id,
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
												   AND tco.Is_Taxable = 1
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
                                                               AND eadd.is_latest = 1
                                                               AND eadd.addr_type = 'P'
			LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
            WHERE      igrp.pay_date BETWEEN @start_date_ytd AND @end_date
                       AND igrp.eor_id = @P_Eor_Id
                       AND eadd.country = 'us'
                       AND emas.ssn NOT LIKE '9%'
					   AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id) zz
    GROUP  BY
      eor_employee_id;
	CREATE INDEX idx_empgross ON #empgross (eor_employee_id);

    -- gross by payment type
    SELECT eor_employee_id,
           SUM(regpay) regpay,
           SUM(overtime) overtime,
           SUM(bonus) bonus,
           SUM(commpay) commpay,
           SUM(miscpay) miscpay
    INTO   #partsinfo
    FROM   (SELECT     paysht.eor_employee_id,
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
            INNER JOIN capspay.Pr_Pay_Type payty ON tcg.pay_type_id = payty.pay_type_id
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
                                                               AND eadd.is_latest = 1
                                                               AND eadd.addr_type = 'P'
			LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
            WHERE      igrp.pay_date BETWEEN @start_date_ytd AND @end_date
                       AND igrp.eor_id = @P_Eor_Id
                       AND eadd.country = 'us'
                       AND emas.ssn NOT LIKE '9%'
					   AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id
            UNION ALL
            SELECT     paysht.eor_employee_id,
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
            INNER JOIN capspay.Pr_Pay_Type payty ON tce.pay_type_id = payty.pay_type_id
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
                                                               AND eadd.is_latest = 1
                                                               AND eadd.addr_type = 'P'
			LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
            WHERE      igrp.pay_date BETWEEN @start_date_ytd AND @end_date
                       AND igrp.eor_id = @P_Eor_Id
                       AND eadd.country = 'us'
                       AND emas.ssn NOT LIKE '9%'
					   AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id
            UNION ALL
            SELECT     paysht.eor_employee_id,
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
            INNER JOIN capspay.Pr_Pay_Type payty ON tco.pay_type_id = payty.pay_type_id
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
                                                               AND eadd.is_latest = 1
                                                               AND eadd.addr_type = 'P'
			LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
            WHERE      igrp.pay_date BETWEEN @start_date_ytd AND @end_date
                       AND igrp.eor_id = @P_Eor_Id
                       AND eadd.country = 'us'
                       AND emas.ssn NOT LIKE '9%'
					   AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id) zz
    GROUP  BY
      eor_employee_id;
	  CREATE INDEX idx_partsinfo ON #partsinfo (eor_employee_id);


    SELECT     hed.Eor_Employee_Id, MAX(occ.Pay_Rate) as rate, MAX(occ.Rate_Units) AS rate_units,                
				MAX(paysht.pay_sheet_id) AS pay_sheet_id,
               CONVERT(VARCHAR, MAX(igrp.pay_date), 112) AS pasofdate
	INTO #pe_pay_rate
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
				LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                WHERE
                 (@P_Invoice_Group_From IS NULL
                   OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                 AND (@P_Invoice_Date_From IS NULL
                       OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
                 AND igrp.eor_id = @P_Eor_Id
				 AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
				 GROUP BY hed.Eor_Employee_Id;
                
                 



    -- RATE : TC_TIMECARD_GROSS
    SELECT     zz.eor_employee_id,
               tcg.g_calc_pay_rate AS rate,
			   SPACE(5) AS rate_units,
               paysht.pay_sheet_id,
               CONVERT(VARCHAR, MAX(ig.pay_date), 112) AS pasofdate
    INTO       #rate1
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
                INNER JOIN capspay.Pr_Pay_Type payty ON tcg.pay_type_id = payty.pay_type_id
                INNER JOIN capspay.Su_Location loc ON tcg.location_id = loc.location_id
                INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
				join capspay.aa_employee_type et
				on emp.employee_type_id = et.employee_type_id
				and et.is_deleted = 0
				and et.employee_type != 'CORP'
                INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
                INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON paysht.eor_employee_id = eadd.eor_employee_id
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
                 AND eadd.country = 'us'
                 AND loc.country = 'us'
                 AND emas.ssn NOT LIKE '9%'
				 AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
                GROUP      BY
                 paysht.eor_employee_id) zz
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
      tcg.g_calc_pay_rate,
      paysht.pay_sheet_id;
	  CREATE INDEX idx_rate1 ON #rate1 (eor_employee_id, pay_sheet_id);
    -- RATE : TC_EXPENSE
    SELECT     zz.eor_employee_id,
               tce.expense_rate AS rate,
			   SPACE(5) AS rate_units,
               paysht.pay_sheet_id,
               CONVERT(VARCHAR, MAX(ig.pay_date), 112) AS pasofdate
    INTO       #rate2
    FROM       (SELECT     paysht.eor_employee_id,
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
                INNER JOIN capspay.Pr_Pay_Type payty ON tce.pay_type_id = payty.pay_type_id
                INNER JOIN capspay.Su_Location loc ON hed.location_id = loc.location_id
                INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
				join capspay.aa_employee_type et
				on emp.employee_type_id = et.employee_type_id
				and et.is_deleted = 0
				and et.employee_type != 'CORP'
                INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
                INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON paysht.eor_employee_id = eadd.eor_employee_id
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
                 AND eadd.country = 'us'
                 AND loc.country = 'us'
                 AND emas.ssn NOT LIKE '9%'
                 AND paysht.eor_employee_id NOT IN (SELECT DISTINCT
                                                           eor_employee_id
                                                    FROM   #rate1)
				AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
                GROUP      BY
                 paysht.eor_employee_id) zz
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
      tce.expense_rate,
      paysht.pay_sheet_id;
	CREATE INDEX idx_rate2 ON #rate2 (eor_employee_id, pay_sheet_id);
    -- RATE : TC_OTHER_PAY
    SELECT     zz.eor_employee_id,
               tco.other_pay_rate AS rate,
			   SPACE(5) AS rate_units,
               paysht.pay_sheet_id,
               CONVERT(VARCHAR, MAX(paysht.pay_date), 112) AS pasofdate
    INTO       #rate3
    FROM       (SELECT     paysht.eor_employee_id,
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
                INNER JOIN capspay.Pr_Pay_Type payty ON tco.pay_type_id = payty.pay_type_id
                INNER JOIN capspay.Su_Location loc ON hed.location_id = loc.location_id
                INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
				join capspay.aa_employee_type et
				on emp.employee_type_id = et.employee_type_id
				and et.is_deleted = 0
				and et.employee_type != 'CORP'
                INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
                INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON paysht.eor_employee_id = eadd.eor_employee_id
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
                 AND eadd.country = 'us'
                 AND loc.country = 'us'
                 AND emas.ssn NOT LIKE '9%'
                 AND paysht.eor_employee_id NOT IN (SELECT DISTINCT
                                                           eor_employee_id
                                                    FROM   #rate1)
                 AND paysht.eor_employee_id NOT IN (SELECT DISTINCT
                                                           eor_employee_id
                                                    FROM   #rate2)
				AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
                GROUP      BY
                 paysht.eor_employee_id) zz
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
      tco.other_pay_rate,
      paysht.pay_sheet_id;
	CREATE INDEX idx_rate3 ON #rate3 (eor_employee_id, pay_sheet_id);
    -- CALC RATE
    SELECT xx.eor_employee_id,
           xx.pasofdate pasofdate,
           CAST(ROUND(xx.rate, 2) AS DECIMAL(22, 2)) payrate,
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
                 WHEN isnull(Rate_Units, '') = 'W' THEN
                   '07'
                 ELSE
                   '02'
               END AS payfreq
    INTO   #calcrate
    FROM   (SELECT distinct *
            FROM #pe_pay_rate --   #rate1
            -- UNION ALL
            -- SELECT *
            -- FROM   #rate2
            -- UNION ALL
            -- SELECT *
            --FROM   #rate3
			) xx

    -- FINAL QUERY	
    SELECT     #emppayinfo.eor_employee_id,
               #emppayinfo.ssn AS ssn,
               #emppayinfo.verdiv,
               #calcrate.pasofdate AS pasofdate,
               #calcrate.payrate,
               #partsinfo.regpay AS base_1,
               #partsinfo.overtime AS ot_1,
               #partsinfo.bonus AS bon_1,
               #partsinfo.commpay AS com_1,
               #partsinfo.miscpay AS other_1,
               #empgross.ytdgross AS total_1
    INTO       #final210
    FROM       #emppayinfo
    INNER JOIN #empgross ON #emppayinfo.eor_employee_id = #empgross.eor_employee_id
    INNER JOIN #partsinfo ON #emppayinfo.eor_employee_id = #partsinfo.eor_employee_id
    INNER JOIN #calcrate ON #emppayinfo.eor_employee_id = #calcrate.eor_employee_id;
	CREATE INDEX idx_calcrate ON #calcrate (eor_employee_id);


    INSERT INTO #t_out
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
    FROM   #final210
    JOIN   CapsPay.Aa_Eor eor ON eor.eor_id = @P_Eor_Id
    ORDER  BY
      ssn,
      pasofdate;

    -- FILE: capsytd_220_info.sql
    -- weekending date
    SELECT     paysht.eor_employee_id,
               paysht.pay_sheet_id,
               DATEADD(wk, DATEDIFF(wk, 0, MAX(tcg.work_end_date)), 5) wkend
    INTO       #dwe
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
    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
	join capspay.aa_employee_type et
	on emp.employee_type_id = et.employee_type_id
	and et.is_deleted = 0
	and et.employee_type != 'CORP'
    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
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
      AND eadd.country = 'us'
      AND emas.ssn NOT LIKE '9%'
      AND tcg.work_end_date IS NOT NULL
	  AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
    GROUP      BY
      paysht.eor_employee_id,
      paysht.pay_sheet_id
    UNION
    SELECT     zz.eor_employee_id,
               zz.pay_sheet_id,
               DATEADD(wk, DATEDIFF(wk, 0, MAX(tcd.g_date)), 5) wkend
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
                INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
				join capspay.aa_employee_type et
				on emp.employee_type_id = et.employee_type_id
				and et.is_deleted = 0
				and et.employee_type != 'CORP'
                INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
                INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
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
                 AND eadd.country = 'us'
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


	CREATE INDEX idx_dwe ON #dwe (eor_employee_id, pay_sheet_id);

    -- gross
    SELECT eor_employee_id,
           pay_sheet_id,
           verdiv,
           pay_date,
           SUM(grs) ytdgross
    INTO   #gross
    FROM   (SELECT     paysht.eor_employee_id,
                       paysht.pay_sheet_id,
                       CASE
                         WHEN emp.employee_type_id = 2 THEN
                           'W'
                         ELSE
                           'E'
                       END AS verdiv,
                       igrp.pay_date,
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
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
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
              AND eadd.country = 'us'
              AND emas.ssn NOT LIKE '9%'
			  AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id,
              paysht.pay_sheet_id,
              CASE
                WHEN emp.employee_type_id = 2 THEN
                  'W'
                ELSE
                  'E'
              END,
              igrp.pay_date
            UNION ALL
            SELECT     paysht.eor_employee_id,
                       paysht.pay_sheet_id,
                       CASE
                         WHEN emp.employee_type_id = 2 THEN
                           'W'
                         ELSE
                           'E'
                       END AS verdiv,
                       igrp.pay_date,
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
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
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
              AND eadd.country = 'us'
              AND emas.ssn NOT LIKE '9%'
			  AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id,
              paysht.pay_sheet_id,
              CASE
                WHEN emp.employee_type_id = 2 THEN
                  'W'
                ELSE
                  'E'
              END,
              igrp.pay_date
            UNION ALL
            SELECT     paysht.eor_employee_id,
                       paysht.pay_sheet_id,
                       CASE
                         WHEN emp.employee_type_id = 2 THEN
                           'W'
                         ELSE
                           'E'
                       END AS verdiv,
                       igrp.pay_date,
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
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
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
              AND eadd.country = 'us'
              AND emas.ssn NOT LIKE '9%'
			  AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
            GROUP      BY
              paysht.eor_employee_id,
              paysht.pay_sheet_id,
              CASE
                WHEN emp.employee_type_id = 2 THEN
                  'W'
                ELSE
                  'E'
              END,
              igrp.pay_date) zz
    GROUP  BY
      eor_employee_id,
      pay_sheet_id,
      verdiv,
      pay_date
    ORDER  BY
      eor_employee_id,
      pay_sheet_id,
      verdiv,
      pay_date;
	CREATE INDEX idx_gross ON #gross (eor_employee_id, pay_sheet_id);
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
    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
	join capspay.aa_employee_type et
	on emp.employee_type_id = et.employee_type_id
	and et.is_deleted = 0
	and et.employee_type != 'CORP'
    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
                                                       AND eadd.is_latest = 1
                                                       AND eadd.addr_type = 'P'
    WHERE
      (@P_Invoice_Group_From IS NULL
        OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
      AND (@P_Invoice_Date_From IS NULL
            OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
      AND igrp.eor_id = @P_EOR_ID
      AND eadd.country = 'us'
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
    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
	join capspay.aa_employee_type et
	on emp.employee_type_id = et.employee_type_id
	and et.is_deleted = 0
	and et.employee_type != 'CORP'
    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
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
      AND eadd.country = 'us'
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
    -- Paytype amount breakouts
    SELECT eor_employee_id,
           pay_sheet_id,
           pay_date,
           work_state,
           workloc,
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
    INTO   #breakout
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
                       loc.loc_name AS workloc,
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
            INNER JOIN capspay.Pr_Pay_Type payty ON tcg.pay_type_id = payty.pay_type_id
            INNER JOIN capspay.Su_Location loc ON hed.location_id = loc.location_id
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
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
              AND eadd.country = 'us'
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
              loc.loc_name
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
                       loc.loc_name AS workloc,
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
            INNER JOIN capspay.Pr_Pay_Type payty ON tce.pay_type_id = payty.pay_type_id
            INNER JOIN capspay.Su_Location loc ON hed.location_id = loc.location_id
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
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
              AND eadd.country = 'us'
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
              loc.loc_name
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
                       loc.loc_name AS workloc,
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
            INNER JOIN capspay.Pr_Pay_Type payty ON tco.pay_type_id = payty.pay_type_id
            INNER JOIN capspay.Su_Location loc ON hed.location_id = loc.location_id
            INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
			join capspay.aa_employee_type et
			on emp.employee_type_id = et.employee_type_id
			and et.is_deleted = 0
			and et.employee_type != 'CORP'
            INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
            INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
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
              AND eadd.country = 'us'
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
              loc.loc_name) zz
    GROUP  BY
      eor_employee_id,
      pay_sheet_id,
      pay_date,
      work_state,
      workloc
    ORDER  BY
      eor_employee_id,
      pay_sheet_id,
      pay_date,
      work_state,
      workloc;
	  CREATE INDEX idx_breakout ON #breakout (eor_employee_id, pay_sheet_id);
    -- HOURS
    ---- standard hours 
    SELECT eor_employee_id,
           pay_sheet_id,
           check_number,
           description,
           SUM(CASE
                 WHEN description LIKE '%EXEMPT%' THEN
                   days * 8
                 WHEN range_dates = 1 AND days < 32 THEN
                   days * 8
                 ELSE
                   days
               END) AS month_hours
    INTO   #tmpmonth
    FROM   (SELECT eor_employee_id,
                   pay_sheet_id,
                   timecard_gross_id,
                   description,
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
                                   'NON'
                               END AS description,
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
									  AND emp.Pay_Frequency IN ('W', 'D', 'W', 'BW', 'M', 'Q', 'SA', 'A')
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
                    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
					join capspay.aa_employee_type et
					on emp.employee_type_id = et.employee_type_id
					and et.is_deleted = 0
					and et.employee_type != 'CORP'
                    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
                    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
                                                                       AND eadd.is_latest = 1
                                                                       AND eadd.addr_type = 'P'
                    INNER JOIN capspay.Cl_Client cli ON igrp.client_id = cli.client_id
                    INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                    INNER JOIN capspay.Hg_Schedule sch ON occ.schedule_id = sch.schedule_id
					LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON hed.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
                    WHERE
                     (@P_Invoice_Group_From IS NULL
                       OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
                     AND (@P_Invoice_Date_From IS NULL
                           OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
                     AND igrp.eor_id = @P_EOR_ID
                     AND paysht.check_number IS NOT NULL
                     AND eadd.country = 'us'
                     AND MONTH(work_start_date) = MONTH(work_end_date)
   	 			     AND (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))
					 )zz
					 )yy
    GROUP  BY
      eor_employee_id,
      pay_sheet_id,
      check_number,
      description;

	CREATE INDEX idx_tmpmonth ON #tmpmonth (eor_employee_id, pay_sheet_id);

    --STANDARD HOURS2
    INSERT INTO #tmpmonth
    SELECT eor_employee_id,
           pay_sheet_id,
           check_number,
           description,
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
               END) * 8 AS month_hours
    FROM   (SELECT eor_employee_id,
                   pay_sheet_id,
                   timecard_gross_id,
                   description,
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
                    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
					join capspay.aa_employee_type et
					on emp.employee_type_id = et.employee_type_id
					and et.is_deleted = 0
					and et.employee_type != 'CORP'
                    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
                    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
                                                                       AND eadd.is_latest = 1
                                                                       AND eadd.addr_type = 'P'
                    INNER JOIN capspay.Cl_Client cli ON igrp.client_id = cli.client_id
                    INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                    INNER JOIN capspay.Hg_Schedule sch ON occ.schedule_id = sch.schedule_id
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
                    INNER JOIN capspay.Eo_Eor_Employee emp ON paysht.eor_employee_id = emp.eor_employee_id
					join capspay.aa_employee_type et
					on emp.employee_type_id = et.employee_type_id
					and et.is_deleted = 0
					and et.employee_type != 'CORP'
                    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
                    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
                                                                       AND eadd.is_latest = 1
                                                                       AND eadd.addr_type = 'P'
                    INNER JOIN capspay.Cl_Client cli ON igrp.client_id = cli.client_id
                    INNER JOIN capspay.Hg_Schedule_Occupation occ ON tcg.schedule_occupation_id = occ.schedule_occupation_id
                    INNER JOIN capspay.Hg_Schedule sch ON occ.schedule_id = sch.schedule_id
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
					  )zz
					  )yy
    GROUP  BY
      eor_employee_id,
      pay_sheet_id,
      check_number,
      description;

    --STANDARD HOURS SUMMED
    SELECT eor_employee_id,
           pay_sheet_id,
           check_number,
           SUM(month_hours) AS hoursworked
    INTO   #hours
    FROM   #tmpmonth
    GROUP  BY
      eor_employee_id,
      pay_sheet_id,
      check_number;

	CREATE INDEX idx_hours ON #hours (eor_employee_id, pay_sheet_id);
	
    SELECT     DISTINCT
               tcg.pay_sheet_id,
               proj.pay_frequency
    INTO       #ps_proj_payfreq
    FROM       #gross tcg
    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = tcg.pay_sheet_id
                                                 AND tch.is_deleted = 0
    INNER JOIN CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                      AND pb.is_deleted = 0
    INNER JOIN CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                          AND proj.is_deleted = 0
	LEFT JOIN CapsPay.Tc_timecard_Header_adjustment tcha ON tch.Timecard_Header_Id = tcha.Timecard_Header_Id
												AND tcha.is_deleted = 0
	WHERE (tcha.adjustment_type is null or tcha.adjustment_type  NOT IN ('REISSUE_CHECK', 'REISSUE_CHECK_PRIOR'))

	CREATE INDEX idx_ps_proj_payfreq ON #ps_proj_payfreq (pay_sheet_id);

    -- Final query
    SELECT     DISTINCT
               #gross.eor_employee_id,
               emas.ssn,
               #gross.verdiv,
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
                   '02'
                 WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'SA' THEN
                   '02'
                 WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'SM' THEN
                   '05'
                 WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'W' THEN
                   '07'
                 ELSE
                   '02'
               END AS payfreq,
               isnull(zzsui.account_number, '') AS suinum,
               #breakout.work_state,
               #breakout.workloc AS wrkloccd,
               CONVERT(VARCHAR, #dwe.wkend, 112) AS enddate,
               CONVERT(VARCHAR, #gross.pay_date, 112) AS paydate,
               SUM(#gross.ytdgross) AS gross_A,
               SUM(#net.net) AS netpay_A,
               SUM(isnull(#hours.hoursworked, 0)) AS hours_A,
               CASE
                 WHEN #breakout.regpay <> 0 THEN
                   'R'
                 ELSE
                   ''
               END AS paytype_R,
               SUM(CASE
                     WHEN #breakout.regpay = 0 THEN
                       0
                     WHEN #breakout.regpay IS NULL THEN
                       0
                     ELSE
                       #breakout.regpay
                   END) AS gross_R,
               CASE
                 WHEN #breakout.overtime <> 0 THEN
                   'O'
                 ELSE
                   ''
               END AS paytype_O,
               SUM(CASE
                     WHEN #breakout.overtime = 0 THEN
                       0
                     WHEN #breakout.overtime IS NULL THEN
                       0
                     ELSE
                       #breakout.overtime
                   END) AS gross_O,
               CASE
                 WHEN #breakout.vacay <> 0 THEN
                   'V'
                 ELSE
                   ''
               END AS paytype_V,
               SUM(CASE
                     WHEN #breakout.vacay = 0 THEN
                       0
                     WHEN #breakout.vacay IS NULL THEN
                       0
                     ELSE
                       #breakout.vacay
                   END) AS gross_V,
               CASE
                 WHEN #breakout.sickpay <> 0 THEN
                   'S'
                 ELSE
                   ''
               END AS paytype_S,
               SUM(CASE
                     WHEN #breakout.sickpay = 0 THEN
                       0
                     WHEN #breakout.sickpay IS NULL THEN
                       0
                     ELSE
                       #breakout.sickpay
                   END) AS gross_S,
               CASE
                 WHEN #breakout.holiday <> 0 THEN
                   'H'
                 ELSE
                   ''
               END AS paytype_H,
               SUM(CASE
                     WHEN #breakout.holiday = 0 THEN
                       0
                     WHEN #breakout.holiday IS NULL THEN
                       0
                     ELSE
                       #breakout.holiday
                   END) AS gross_H,
               CASE
                 WHEN #breakout.bonus <> 0 THEN
                   'B'
                 ELSE
                   ''
               END AS paytype_B,
               SUM(CASE
                     WHEN #breakout.bonus = 0 THEN
                       0
                     WHEN #breakout.bonus IS NULL THEN
                       0
                     ELSE
                       #breakout.bonus
                   END) AS gross_B,
               CASE
                 WHEN #breakout.sevpay <> 0 THEN
                   'E'
                 ELSE
                   ''
               END AS paytype_E,
               SUM(CASE
                     WHEN #breakout.sevpay = 0 THEN
                       0
                     WHEN #breakout.sevpay IS NULL THEN
                       0
                     ELSE
                       #breakout.sevpay
                   END) AS gross_E,
               CASE
                 WHEN #deductions.pended <> 0 THEN
                   'P'
                 ELSE
                   ''
               END AS paytype_P,
               SUM(CASE
                     WHEN #deductions.pended = 0 THEN
                       0
                     WHEN #deductions.pended IS NULL THEN
                       0
                     ELSE
                       #deductions.pended
                   END) AS gross_P,
               CASE
                 WHEN #breakout.commpay <> 0 THEN
                   'C'
                 ELSE
                   ''
               END AS paytype_C,
               SUM(CASE
                     WHEN #breakout.commpay = 0 THEN
                       0
                     WHEN #breakout.commpay IS NULL THEN
                       0
                     ELSE
                       #breakout.commpay
                   END) AS gross_C,
               CASE
                 WHEN #breakout.tippay <> 0 THEN
                   'T'
                 ELSE
                   ''
               END AS paytype_T,
               SUM(CASE
                     WHEN #breakout.tippay = 0 THEN
                       0
                     WHEN #breakout.tippay IS NULL THEN
                       0
                     ELSE
                       #breakout.tippay
                   END) AS gross_T,
               CASE
                 WHEN #breakout.miscpay <> 0 THEN
                   'M'
                 ELSE
                   ''
               END AS paytype_M,
               SUM(CASE
                     WHEN #breakout.miscpay = 0 THEN
                       0
                     WHEN #breakout.miscpay IS NULL THEN
                       0
                     ELSE
                       #breakout.miscpay
                   END) AS gross_M
    INTO       #final220
    FROM       #gross
    LEFT JOIN  #dwe ON #gross.eor_employee_id = #dwe.eor_employee_id
                       AND #gross.pay_sheet_id = #dwe.pay_sheet_id
    INNER JOIN #net ON #gross.eor_employee_id = #net.eor_employee_id
                       AND #gross.pay_sheet_id = #net.pay_sheet_id
    INNER JOIN #breakout ON #gross.eor_employee_id = #breakout.eor_employee_id
                            AND #gross.pay_sheet_id = #breakout.pay_sheet_id
    LEFT JOIN  #deductions ON #gross.eor_employee_id = #deductions.eor_employee_id
                              AND #gross.pay_sheet_id = #deductions.pay_sheet_id
    LEFT JOIN  #hours ON #gross.eor_employee_id = #hours.eor_employee_id
                         AND #gross.pay_sheet_id = #hours.pay_sheet_id
    INNER JOIN capspay.Ps_Pay_Sheet paysht ON #gross.eor_employee_id = paysht.eor_employee_id
                                              AND #gross.pay_sheet_id = paysht.pay_sheet_id
    INNER JOIN capspay.Eo_Eor_Employee emp ON #gross.eor_employee_id = emp.eor_employee_id
	join capspay.aa_employee_type et
	on emp.employee_type_id = et.employee_type_id
	and et.is_deleted = 0
	and et.employee_type != 'CORP'
    INNER JOIN capspay.Eo_Eor_Employee_Master emas ON emp.eor_employee_master_id = emas.eor_employee_master_id
    INNER JOIN capspay.Eo_Eor_Employee_Address eadd ON emp.eor_employee_id = eadd.eor_employee_id
                                                       AND eadd.is_latest = 1
                                                       AND eadd.addr_type = 'P'
    LEFT JOIN  #tmp_sui_acct zzsui ON #breakout.work_state = zzsui.state
                                      AND zzsui.eor_id = @P_Eor_Id
    INNER JOIN #ps_proj_payfreq pp ON pp.pay_sheet_id = #gross.pay_sheet_id
    GROUP      BY
      #gross.eor_employee_id,
      emas.ssn,
      #gross.verdiv,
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
          '02'
        WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'SA' THEN
          '02'
        WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'SM' THEN
          '05'
        WHEN isnull(pp.pay_frequency, emp.pay_frequency) = 'W' THEN
          '07'
        ELSE
          '02'
      END,
      isnull(zzsui.account_number, ''),
      #breakout.work_state,
      #breakout.workloc,
      CONVERT(VARCHAR, #dwe.wkend, 112),
      CONVERT(VARCHAR, #gross.pay_date, 112),
      CASE
        WHEN #breakout.regpay <> 0 THEN
          'R'
        ELSE
          ''
      END,
      CASE
        WHEN #breakout.overtime <> 0 THEN
          'O'
        ELSE
          ''
      END,
      CASE
        WHEN #breakout.vacay <> 0 THEN
          'V'
        ELSE
          ''
      END,
      CASE
        WHEN #breakout.sickpay <> 0 THEN
          'S'
        ELSE
          ''
      END,
      CASE
        WHEN #breakout.holiday <> 0 THEN
          'H'
        ELSE
          ''
      END,
      CASE
        WHEN #breakout.bonus <> 0 THEN
          'B'
        ELSE
          ''
      END,
      CASE
        WHEN #breakout.sevpay <> 0 THEN
          'E'
        ELSE
          ''
      END,
      CASE
        WHEN #deductions.pended <> 0 THEN
          'P'
        ELSE
          ''
      END,
      CASE
        WHEN #breakout.commpay <> 0 THEN
          'C'
        ELSE
          ''
      END,
      CASE
        WHEN #breakout.tippay <> 0 THEN
          'T'
        ELSE
          ''
      END,
      CASE
        WHEN #breakout.miscpay <> 0 THEN
          'M'
        ELSE
          ''
      END
    ORDER      BY
      #gross.eor_employee_id,
      paydate,
      enddate;
	CREATE INDEX idx_final220 ON #final220 (eor_employee_id);

	update #final220 set hours_a = -5999 where Eor_Employee_Id = 1788130 and hours_A = -47944.00;
    -----TEXT OUTPUT--------
    INSERT INTO #t_out
                (record_type,
                 sort_order,
                 data)
    SELECT '000header',
           '00000000000',
           @header_out;



    INSERT INTO #t_out
                (record_type,
                 sort_order,
                 data)
    SELECT '220EMPLPAYDTL',
           concat(isnull(ssn, SPACE(9)), SPACE(1), paydate, SPACE(1), enddate, SPACE(1), work_state, SPACE(1), verdiv),
           concat(CONVERT(CHAR(15), '220EMPLPAYDTL'), RIGHT('           ' + CASE WHEN @P_EOR_ID = 1 THEN '17679' ELSE '17697' END, 16), CONVERT(CHAR(11), ssn), CONVERT(CHAR(64), ''),
           CONVERT(CHAR(12), verdiv),
           CONVERT(CHAR(2), payfreq), RIGHT('     ' + eor.fed_id, 15), CONVERT(CHAR(15), suinum), CONVERT(CHAR(2), work_state), CONVERT(CHAR(20), wrkloccd), CONVERT(CHAR(2), 'US'),
           CONVERT(CHAR(11), ''),
           CONVERT
           (CHAR(11), ''), CONVERT(CHAR(11), ''), CONVERT(CHAR(11), ''), CONVERT(CHAR(11), ''), CONVERT(CHAR(11), ''), CONVERT(CHAR(11), ''), CONVERT(CHAR(11), ''), CONVERT(CHAR(11), ''),
           CONVERT(CHAR(11), ''),
           CONVERT(CHAR(11), ''), CONVERT(CHAR(8), enddate), CONVERT(CHAR(8), ''), CONVERT(CHAR(8), paydate), CONVERT(CHAR(11), ''), CONVERT(CHAR(1), 'A'), CONVERT(CHAR(11), gross_a),
           CONVERT(CHAR(11), netpay_a)
           , CONVERT(CHAR(8), hours_a), 
		   CONVERT(CHAR(4), 'C948'), 
		   CONVERT(CHAR(1), paytype_r), CASE
           WHEN gross_r = 0 THEN
             CONVERT(CHAR(20), '')
           ELSE
             CONVERT(CHAR(20), gross_r)
           END, 
		   CONVERT(CHAR(11), ''), 
		   CONVERT(CHAR(8), ''), 
		   CONVERT(CHAR(1), paytype_o), 
		   CASE
                                                                                            WHEN gross_o = 0 THEN
                                                                                              CONVERT(CHAR(11), '')
                                                                                            ELSE
                                                                                              CONVERT(CHAR(11), gross_o)
                                                                                          END, 
																						  CONVERT(CHAR(11), ''), 
																						  CONVERT(CHAR(8), ''), 
																						  CONVERT(CHAR(1), paytype_v), 
																						  CASE                                                                                                                                                                         WHEN gross_v = 0 THEN
                                                                                                CONVERT(CHAR(11), '')
                                                                                            ELSE
                                                                                                CONVERT(CHAR(11), gross_v)
                                                                                            END, 
																							CONVERT(CHAR(11), ''),
           CONVERT(CHAR(8), ''), CONVERT(CHAR(1), paytype_s), CASE
           WHEN gross_s = 0 THEN
             CONVERT(CHAR(11), '')
           ELSE
             CONVERT(CHAR(11), gross_s)
           END, CONVERT(CHAR(11), ''), CONVERT(CHAR(8), ''), CONVERT(CHAR(1), paytype_h), CASE
                                                                                            WHEN gross_h = 0 THEN
                                                                                              CONVERT(CHAR(11), '')
                                                                                            ELSE
                                                                                              CONVERT(CHAR(11), gross_h)
                                                                                          END, CONVERT(CHAR(11), ''), CONVERT(CHAR(8), ''), CONVERT(CHAR(1), paytype_b), CASE
                                                                                                                                                                           WHEN gross_b = 0 THEN
                                                                                                                                                                             CONVERT(CHAR(11), '')
                                                                                                                                                                           ELSE
                                                                                                                                                                             CONVERT(CHAR(11), gross_b)
                                                                                                                                                                         END, CONVERT(CHAR(11), ''),
           CONVERT(CHAR(8), ''), CONVERT(CHAR(1), paytype_e), CASE
           WHEN gross_e = 0 THEN
             CONVERT(CHAR(11), '')
           ELSE
             CONVERT(CHAR(11), gross_e)
           END, CONVERT(CHAR(11), ''), CONVERT(CHAR(8), ''), CONVERT(CHAR(1), paytype_p), CASE
                                                                                            WHEN gross_p = 0 THEN
                                                                                              CONVERT(CHAR(11), '')
                                                                                            ELSE
                                                                                              CONVERT(CHAR(11), gross_p)
                                                                                          END, CONVERT(CHAR(11), ''), CONVERT(CHAR(8), ''), CONVERT(CHAR(1), ''), CONVERT(CHAR(11), ''),
           CONVERT(CHAR(11), ''),
           CONVERT(CHAR(8), ''), CONVERT(CHAR(1), ''), CONVERT(CHAR(11), ''), CONVERT(CHAR(11), ''), CONVERT(CHAR(8), ''), CONVERT(CHAR(1), paytype_c), CASE
           WHEN gross_c = 0 THEN
             CONVERT(CHAR(11), '')
           ELSE
             CONVERT(CHAR(11), gross_c)
           END, CONVERT(CHAR(11), ''), CONVERT(CHAR(8), ''), CONVERT(CHAR(1), paytype_t), CASE
                                                                                            WHEN gross_t = 0 THEN
                                                                                              CONVERT(CHAR(11), '')
                                                                                            ELSE
                                                                                              CONVERT(CHAR(11), gross_t)
                                                                                          END, CONVERT(CHAR(11), ''), CONVERT(CHAR(8), ''), CONVERT(CHAR(1), paytype_m), CASE
                                                                                                                                                                           WHEN gross_m = 0 THEN
                                                                                                                                                                             CONVERT(CHAR(11), '')
                                                                                                                                                                           ELSE
                                                                                                                                                                             CONVERT(CHAR(11), gross_m)
                                                                                                                                                                         END, CONVERT(CHAR(11), ''),
           CONVERT(CHAR(8), ''), CONVERT(CHAR(1), ''), CONVERT(CHAR(1), ''), CONVERT(CHAR(1), ''), CONVERT(CHAR(1), ''))
    FROM   #final220
    JOIN   CapsPay.Aa_Eor eor ON eor.eor_id = @P_Eor_Id
    ORDER  BY
      ssn,
      paydate,
      enddate,
      work_state;
    INSERT INTO #t_out
                (record_type,
                 sort_order,
                 data)
    SELECT '999footer',
           '9999999999',
           @footer_out;

    --SELECT data
    --FROM   #t_out
    --ORDER  BY
    --  record_type,
    --  sort_order;

	--testing
	select '#pe_pay_rate', * from #pe_pay_rate
	select '#gross', * from #gross
	select '#emppayinfo', * from #emppayinfo
	select '#empgross', * from #empgross
	select '#hours', * from #hours
	 
	--IF OBJECT_ID('tempdb..#pe_pay_rate') IS NOT NULL
 --   DROP TABLE #pe_pay_rate;

	--IF OBJECT_ID('tempdb..#backup_hiredate') IS NOT NULL
 --   DROP TABLE #backup_hiredate;

	--IF OBJECT_ID('tempdb..#final') IS NOT NULL
 --   DROP TABLE #final;

	--IF OBJECT_ID('tempdb..#emppayinfo') IS NOT NULL
 --   DROP TABLE #emppayinfo

	--IF OBJECT_ID('tempdb..#empgross') IS NOT NULL
 --   DROP TABLE #empgross

	--IF OBJECT_ID('tempdb..#partsinfo') IS NOT NULL
 --   DROP TABLE #partsinfo

	--IF OBJECT_ID('tempdb..#rate1') IS NOT NULL
 --   DROP TABLE #rate1

	--IF OBJECT_ID('tempdb..#rate2') IS NOT NULL
 --   DROP TABLE #rate2

	--IF OBJECT_ID('tempdb..#rate3') IS NOT NULL
 --   DROP TABLE #rate3

	--IF OBJECT_ID('tempdb..#calcrate') IS NOT NULL
 --   DROP TABLE #calcrate

	--IF OBJECT_ID('tempdb..#final210') IS NOT NULL
 --   DROP TABLE #final210

	--IF OBJECT_ID('tempdb..#dwe') IS NOT NULL
 --   DROP TABLE #dwe;

	--IF OBJECT_ID('tempdb..#gross') IS NOT NULL
 --   DROP TABLE #gross;

	--IF OBJECT_ID('tempdb..#net') IS NOT NULL
 --   DROP TABLE #net;

	--IF OBJECT_ID('tempdb..#breakout') IS NOT NULL
 --   DROP TABLE #breakout;

	--IF OBJECT_ID('tempdb..#deductions') IS NOT NULL
 --   DROP TABLE #deductions;

	--IF OBJECT_ID('tempdb..#tmpmonth') IS NOT NULL
 --   DROP TABLE #tmpmonth

	--IF OBJECT_ID('tempdb..#hours') IS NOT NULL
 --   DROP TABLE #hours;

	--IF OBJECT_ID('tempdb..#final220') IS NOT NULL
 --   DROP TABLE #final220;

	--IF OBJECT_ID('tempdb..#t_out') IS NOT NULL
 --   DROP TABLE #t_out

	--IF OBJECT_ID('tempdb..#tmp_sui_acct') IS NOT NULL
 --   DROP TABLE #tmp_sui_acct

	--IF OBJECT_ID('tempdb..#ps_proj_payfreq') IS NOT NULL
	--DROP TABLE #ps_proj_payfreq

END 

