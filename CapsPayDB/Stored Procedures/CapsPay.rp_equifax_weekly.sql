CREATE PROCEDURE CapsPay.rp_equifax_weekly
(
	@P_Invoice_Group_From  BIGINT,
	@P_Invoice_Group_To    BIGINT,
	@P_Invoice_Date_From   DATE,
 	@P_Invoice_Date_To     DATE,
	@P_Rpt_Fmt			   VARCHAR(50),
	@P_User_Id             BIGINT,
	@P_Eor_Id              BIGINT
)
AS
BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; 

DECLARE @start_date DATE 
DECLARE @end_date DATE 
DECLARE @start_date_ytd DATE
DECLARE @header_out VARCHAR(MAX);
DECLARE @footer_out VARCHAR(MAX)

SET @start_date_ytd = DATEADD(yy, DATEDIFF(yy, 0, @P_Invoice_Date_From), 0) -- do not change
SET @start_date = @P_Invoice_Date_From;
SET @end_date = @P_Invoice_Date_To;

/*

DECLARE @RC int
DECLARE @P_Invoice_Group_From bigint
DECLARE @P_Invoice_Group_To bigint
DECLARE @P_Invoice_Date_From date = '2018-07-02'
DECLARE @P_Invoice_Date_To date = '2018-07-02'
DECLARE @P_User_Id bigint = 707
DECLARE @P_Eor_Id bigint =  1


EXECUTE @RC = [CapsPay].[Rp_Equifax_Weekly] 
   @P_Invoice_Group_From
  ,@P_Invoice_Group_To
  ,@P_Invoice_Date_From
  ,@P_Invoice_Date_To
  ,@P_User_Id
  ,@P_Eor_Id





*/



-- FILE: caps202_emp_info.sql
-- SET @start_date = cast(DATEADD(wk, -1, DATEADD(DAY, 1-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) as date) -- Sunday of previous week
-- SET @end_date = cast(DATEADD(wk, 0, DATEADD(DAY, 0-DATEPART(WEEKDAY, GETDATE()), DATEDIFF(dd, 0, GETDATE()))) as date) -- Saturday of previous week
--set @start_date = '2017-01-15'
--set @end_date = '2017-01-21'



IF @P_Eor_Id = 1
	SET @header_out = '000HEADER                                                                                                 02.0017679EMPLOYER            I      ';
ELSE IF @P_Eor_Id = 3
	SET @header_out = '000HEADER                                                                                                 02.0017697EMPLOYER            I      ';

SET @footer_out = '999FOOTER                                                                                                                                                                                                                                                                                                                        ';

-------------------------------------------------------
-- Note:  replace with a permanent table in a later iteration
-------------------------------------------------------
CREATE TABLE #tmp_sui_acct (
	[eor_id] [bigint] NULL,
	[state] [varchar](10) NULL,
	[account_number] [varchar](20) NULL
);

INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'AK', N'01729225');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'AL', N'0030285956');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'AR', N'000327296');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'AZ', N'2582691');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'CA', N'004-4568-4');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'CO', N'763512.00-2');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'CT', N'95-037-08');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'DC', N'168693');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'DE', N'63256-2');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'FL', N'3031233');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'GA', N'623946-10');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'HI', N'0007558074');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'IA', N'00521658');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'ID', N'0002771160');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'IL', N'4631481 5');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'IN', N'462963');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'KS', N'426001');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'KY', N'00-475611A-0');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'LA', N'610804 7');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'MA', N'10-04229-3');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'MD', N'0060778558');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'ME', N'0245757000');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'MI ', N'1629774000');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'MN', N'05075376');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'MO', N'729769-2-998-0000');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'MS', N'36-03943-0-00');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'MT', N'203 0866');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'NC', N'05-28-272 8');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'ND', N'1174983');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'NE', N'0340146005');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'NH', N'000215587');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'NJ', N'274-217-142/000');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'NM', N'00282413');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'NV', N'0267167.00-5');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'NY', N'49-95493');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'OH', N'1531406-00-5');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'OK', N'01-4877618');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'OR', N'1487079-4');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'PA', N'73-55949');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'PR', N'3743230000');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'RI', N'0002253399');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'SC', N'535859');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'SD', N'10664.1-1');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'TN', N'0740-986 6');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'TX', N'13-149271-5');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'UT', N'C 3-183231-1');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'VA', N'0009390250');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'VI', N'17941');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'VT', N'207 7946');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'WA', N'434830 00 0');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'WI', N'783807-000-3');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'WV', N'28610-9');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (1, N'WY', N'109042017');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'AL', N'0030286618');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'AK', N'01738712');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'AR', N'000327473');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'AZ', N'69410617');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'CA', N'004-4358-0');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'CO', N'767327.00-4');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'CT', N'95-037-07');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'DC', N'168 692');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'DE', N'63255-4');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'FL', N'3030247');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'GA', N'001467-19');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'HI', N'0007558350');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'IA', N'00512897');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'ID', N'0002760878');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'IL', N'4630819 0');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'IN', N'677799');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'KS', N'425816');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'KY', N'00-793564A-6');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'LA', N'609490 8');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'MA', N'10-04233-6');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'MD', N'0051146891');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'ME', N'0245758006');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'MI', N'1636007000');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'MN', N'05075375');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'MO', N'514456-1-998-0000');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'MS', N'36-03941-0-00');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'MT', N'203 6322');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'NC', N'05-28-273 6');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'ND', N'1295160');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'NE', N'0340149007');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'NH', N'000215613');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'NJ', N'274-217-256/000');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'NM', N'281732');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'NV', N'329080.00');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'NY', N'49-95449');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'OH', N'1531410-00-3');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'OK', N'01-4894608');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'OR', N'1487317-6');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'PA', N'73-55897');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'PR', N'3744500000');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'RI', N'0002241900');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'SC', N'535858');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'SD', N'2167509');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'TN', N'0740-657 8');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'TX', N'13-153366-7');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'UT', N'C9-406024-1');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'VA', N'0009386513');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'VI', N'17940');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'VT', N'207 7945');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'WA', N'434831 00 3');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'WI', N'783845-000-3');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'WV', N'33748-0');
INSERT #tmp_sui_acct ([eor_id], [state], [account_number]) VALUES (3, N'WY', N'115954002');

CREATE TABLE #t_out (record_type VARCHAR(20), sort_order VARCHAR(200), data VARCHAR(MAX));


-- alt hire dates
select
	paysht.eor_employee_id
	,MIN(tcg.work_start_date) althiredate
into #backup_hiredate
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	capspay.tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
where 
	igrp.eor_id = @P_Eor_Id 
	AND (@P_Invoice_Group_From IS NULL OR igrp.invoice_group_id BETWEEN @P_Invoice_Group_From AND @P_Invoice_Group_To)
	AND (@P_Invoice_Date_From IS NULL OR igrp.pay_date BETWEEN @P_Invoice_Date_From AND @P_Invoice_Date_To)
group by
	paysht.eor_employee_id
	;


-- core query
SELECT
	zz.eor_employee_id
	,emas.last_name
	,emas.first_name
	,isnull(emas.middle_initial ,'') middle_initial
	,emas.ssn
	,emp.eor_hire_date as hire_date
	,emas.birth_date
	,CASE WHEN emp.status = 'A' THEN 'A' ELSE 'I' END as empstatus
	,CASE 
		WHEN emp.pay_frequency = 'A' THEN '01'
		WHEN emp.pay_frequency = 'BW' THEN '06' 
		WHEN emp.pay_frequency = 'D' THEN '08'
		WHEN emp.pay_frequency = 'M' THEN '04'
		WHEN emp.pay_frequency = 'Q' THEN '02'
		WHEN emp.pay_frequency = 'SA' THEN '02'
		WHEN emp.pay_frequency = 'SM' THEN '05'
		WHEN emp.pay_frequency = 'W' THEN '07'
		ELSE '02'
		END AS payfreq
	,CASE WHEN emp.employee_type_id = 2 THEN 'W' ELSE 'E' END as verdiv
	,REPLACE(REPLACE(occ.description,CHAR(10),''),CHAR(150),CHAR(45)) AS occ_description
	,paysht.pay_date

	,CASE WHEN @P_Eor_Id = 1 THEN 
		CASE 
		WHEN tcg.work_state NOT IN
			('AK','AL','AS','AR','AZ','CA','CO','CT','DC','DE','FL','FM','GA','GU','HI','IA','ID','IL',
			'IN','KS','KY','LA','MA','MD','ME','MH','MI','MN','MO','MP','MS','MT','NC','ND','NE',
			'NH','NJ','NM','NV','NY','OH','OK','OR','PA','PR','PW','RI','SC','SD','TN','TX',
			'UT','VA','VI','VT','WA','WI','WV','WY')
		THEN eadd.state
		WHEN tcg.work_state IS NULL 
		THEN eadd.state
		ELSE tcg.work_state
		END
	ELSE 
		eadd.state
	END 
	AS work_state
	,CASE 
		WHEN tcg.location_id IS NULL
		THEN eadd.state
		ELSE loc.loc_name
		END AS loc_name
	,tcg.work_end_date as workenddate
	,eadd.addr_line_1
	,eadd.addr_line_2
	,eadd.city
	,eadd.state
	,eadd.zip
into #final
FROM
(
SELECT
	paysht.eor_employee_id
	,MAX(tcg.timecard_gross_id) AS tcgid
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	capspay.tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
inner join 
	capspay.su_location loc
		on tcg.location_id = loc.location_id
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
WHERE
	igrp.eor_id = @P_Eor_Id
	AND 
	igrp.pay_date BETWEEN @start_date AND @end_date
	AND
	emas.ssn NOT LIKE '9%'
	and 
	loc.country = 'US'
	--and paysht.eor_employee_id = 1617623
GROUP BY
	paysht.eor_employee_id
) zz
inner join
	capspay.tc_timecard_gross tcg
		on zz.tcgid = tcg.timecard_gross_id 
		and tcg.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed 
		on tcg.timecard_header_id = hed.timecard_header_id
		and hed.is_deleted = 0
inner join 
	capspay.ps_pay_sheet paysht
		on hed.pay_sheet_id = paysht.pay_sheet_id
		and paysht.is_deleted = 0
inner join 



	capspay.hg_schedule_occupation occ
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.su_location loc
		on tcg.location_id = loc.location_id
inner join
	capspay.eo_eor_employee emp
		on zz.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on zz.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
where
	eadd.country = 'US'
	;


-- final query
INSERT INTO #t_out (record_type, sort_order, data)
SELECT
	'202EMPLPIM',
	CONCAT(ISNULL(ssn, SPACE(9)), SPACE(1), workenddate),
	CONCAT(
	CONVERT(CHAR(15),'202EMPLPIM') 
	,RIGHT('           ' + CASE WHEN @P_EOR_ID = 1 THEN '17679' ELSE '17697' END, 16) 
	,CONVERT(CHAR(11),ssn)
	,CONVERT(CHAR(64),' ') 
	,CONVERT(CHAR(64),ssn) 
	,CONVERT(CHAR(4),'C948') 
	,CONVERT(CHAR(8),CONVERT(VARCHAR,pay_date,112)) 
	,CONVERT(CHAR(64),first_name,64) 
	,CONVERT(CHAR(64),middle_initial) 
	,CONVERT(CHAR(64),last_name) 
	,CONVERT(CHAR(12),' ') 
	,CONVERT(CHAR(5),' ') 
	,CONVERT(CHAR(8),CONVERT(VARCHAR,birth_date,112)) 
	,CONVERT(CHAR(1),'Y') 
	,CONVERT(CHAR(12),verdiv) 
	,CONVERT(CHAR(64),occ_description) 
	,CONVERT(CHAR(1),empstatus) 
	,CASE 
		WHEN hire_date IS NOT NULL
		THEN CONVERT(CHAR(8),CONVERT(VARCHAR,hire_date,112))
		ELSE CONVERT(CHAR(8),CONVERT(VARCHAR,#backup_hiredate.althiredate,112))
		END 
	,CONVERT(CHAR(1),' ') 
	,CASE 
		WHEN hire_date IS NOT NULL
		THEN CONVERT(CHAR(8),CONVERT(VARCHAR,hire_date,112))
		ELSE CONVERT(CHAR(8),CONVERT(VARCHAR,#backup_hiredate.althiredate,112))
		END 
	,CASE 
		WHEN empstatus <> 'A'
		THEN CONVERT(CHAR(8),CONVERT(VARCHAR,workenddate,112)) 
		ELSE CONVERT(CHAR(8), '')
		END 
	,CASE
		WHEN empstatus <> 'A'
		THEN CONVERT(CHAR(2),'03') 
		ELSE CONVERT(CHAR(2),' ')
		END 
	,CASE 
		WHEN empstatus <> 'A'
		THEN CONVERT(CHAR(10),'7680') 
		ELSE CONVERT(CHAR(10), ' ') 
		END 
	,CASE 
		WHEN empstatus <> 'A'
		THEN CONVERT(CHAR(8),CONVERT(VARCHAR,workenddate,112)) 
		ELSE CONVERT(CHAR(8), '')
		END 
	,CONVERT(CHAR(2),work_state) 
	,CONVERT(CHAR(20),loc_name) 
	,RIGHT('     ' + eor.fed_id,15) 
	,CONVERT(CHAR(15),ISNULL(zzsui.account_number,'')) 
	,CONVERT(CHAR(8),' ') 
	,CONVERT(CHAR(3),' ') 
	,CONVERT(CHAR(2),' ') 
	,CONVERT(CHAR(2),payfreq) 
	,CONVERT(CHAR(1),' ') 
	,CONVERT(CHAR(1),' ') 
	,CONVERT(CHAR(1),' ') 
	,CONVERT(CHAR(20),'HOME') 
	,CONVERT(CHAR(60),#final.addr_line_1)
	,CONVERT(CHAR(60),ISNULL(#final.addr_line_2,'')) 
	,CONVERT(CHAR(60),' ') 
	,CONVERT(CHAR(60),#final.city) 
	,CONVERT(CHAR(2),#final.state) 
	,CONVERT(CHAR(16),#final.zip) 
	,CONVERT(CHAR(2),' ')
	,CONVERT(CHAR(20),' ') 
	,CONVERT(CHAR(64),' ')
	,CONVERT(CHAR(2777),' ') 
	,CONVERT(CHAR(8),CONVERT(VARCHAR,birth_date,112))
	,CONVERT(CHAR(1175),' ')
	,CONVERT(CHAR(1),' ') 
	,CONVERT(CHAR(1),' ') 
	,CONVERT(CHAR(1),' ') 
	,CONVERT(CHAR(1),' ') 
	,CONVERT(CHAR(1),' ') 
	,CONVERT(CHAR(1),' ') 
	,CONVERT(CHAR(1),' ') 
	,CONVERT(CHAR(1),' ')
	,CONVERT(CHAR(1),' ') 
	,CONVERT(CHAR(20),' ') 
	)
from 
	#final 
LEFT JOIN
	#tmp_sui_acct zzsui
		ON #final.work_state = zzsui.state
		AND zzsui.eor_id = @P_Eor_Id
LEFT JOIN 
	#backup_hiredate
		ON #final.eor_employee_id = #backup_hiredate.eor_employee_id
JOIN CapsPay.aa_eor eor
	ON eor.eor_id = @P_Eor_Id
ORDER BY 
	ssn 
	,workenddate
	;


DROP TABLE #backup_hiredate;
drop table #final;



-- FILE: caps210_work_period_info.sql
---------------------------------------

 --emp info
SELECT DISTINCT 
	paysht.eor_employee_id
	,emas.ssn
	,CASE WHEN emp.employee_type_id = 2 THEN 'W' ELSE 'E' END AS verdiv
INTO #emppayinfo
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
WHERE
	igrp.pay_date BETWEEN @start_date AND @end_date
	AND 
	igrp.eor_id = @P_Eor_Id
	AND
	eadd.country = 'us'
	AND 
	emas.ssn NOT LIKE '9%'
	;


-- gross
select
	eor_employee_id
	,sum(grs) ytdgross
INTO #empgross
from
(
SELECT 
	paysht.eor_employee_id
	,SUM(tcg.g_gross) AS grs
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	capspay.tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
WHERE
	igrp.pay_date BETWEEN @start_date_ytd AND @end_date
	AND 
	igrp.eor_id = @P_Eor_Id
	AND 
	eadd.country = 'us'
	AND 
	emas.ssn NOT LIKE '9%'
GROUP BY
	paysht.eor_employee_id

union all

SELECT 
	paysht.eor_employee_id
	,SUM(tce.expense_amount) AS grs
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join 
	capspay.tc_expense tce
		on hed.timecard_header_id = tce.timecard_header_id 
		and tce.is_deleted = 0
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
WHERE
	igrp.pay_date BETWEEN @start_date_ytd AND @end_date
	AND 
	igrp.eor_id = @P_Eor_Id
	AND 
	eadd.country = 'us'
	AND 
	emas.ssn NOT LIKE '9%'
GROUP BY
	paysht.eor_employee_id

union all

SELECT 
	paysht.eor_employee_id
	,SUM(tco.other_pay_total_gross) AS grs
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join 
	capspay.tc_other_pay tco
		on hed.timecard_header_id = tco.timecard_header_id 
		and tco.is_deleted = 0
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
WHERE
	igrp.pay_date BETWEEN @start_date_ytd AND @end_date
	AND 
	igrp.eor_id = @P_Eor_Id
	AND 
	eadd.country = 'us'
	AND 
	emas.ssn NOT LIKE '9%'
GROUP BY
	paysht.eor_employee_id
) zz
group by 
	eor_employee_id
	;


-- gross by payment type
select
	eor_employee_id
	,sum(regpay) regpay	
	,sum(overtime) overtime
	,sum(bonus) bonus
	,sum(commpay) commpay
	,sum(miscpay) miscpay
INTO #partsinfo
from
(
SELECT 
	paysht.eor_employee_id
	,sum(CASE 
		WHEN payty.is_regular_pay = 1
		and payty.is_overtime_pay = 0
		and payty.description not like '%bonus%'
		and payty.description not like '%commission%'
		THEN tcg.g_gross 
		ELSE 0 
		END) regpay	
	,sum(CASE 
		WHEN payty.is_overtime_pay = 1 
		THEN tcg.g_gross
		ELSE 0 
		END) overtime
	,sum(CASE 
		WHEN payty.description like '%bonus%'
		THEN tcg.g_gross 
		ELSE 0 
		END) bonus
	,sum(CASE 
		WHEN payty.description like '%commission%' 
		THEN tcg.g_gross
		ELSE 0 
		END) commpay
	,sum(CASE 
		WHEN payty.is_regular_pay = 0
		and payty.is_overtime_pay = 0
		and payty.description not like '%bonus%'
		and payty.description not like '%commission%'
		THEN tcg.g_gross 
		ELSE 0 
		END) miscpay
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	capspay.tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
inner join 
	capspay.pr_pay_type payty
		on tcg.pay_type_id = payty.pay_type_id
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
WHERE
	igrp.pay_date BETWEEN @start_date_ytd AND @end_date
	AND 
	igrp.eor_id = @P_Eor_Id
	AND 
	eadd.country = 'us'
	AND 
	emas.ssn NOT LIKE '9%'
GROUP BY
	paysht.eor_employee_id

union all

SELECT 
	paysht.eor_employee_id
	,sum(CASE 
		WHEN payty.is_regular_pay = 1
		and payty.is_overtime_pay = 0
		and payty.description not like '%bonus%'
		and payty.description not like '%commission%'
		THEN tce.expense_amount 
		ELSE 0 
		END) regpay	
	,sum(CASE 
		WHEN payty.is_overtime_pay = 1 
		THEN tce.expense_amount
		ELSE 0 
		END) overtime
	,sum(CASE 
		WHEN payty.description like '%bonus%'
		THEN tce.expense_amount 
		ELSE 0 
		END) bonus
	,sum(CASE 
		WHEN payty.description like '%commission%' 
		THEN tce.expense_amount
		ELSE 0 
		END) commpay
	,sum(CASE 
		WHEN payty.is_regular_pay = 0
		and payty.is_overtime_pay = 0
		and payty.description not like '%bonus%'
		and payty.description not like '%commission%'
		THEN tce.expense_amount
		ELSE 0 
		END) miscpay
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join 
	capspay.tc_expense tce
		on hed.timecard_header_id = tce.timecard_header_id 
		and tce.is_deleted = 0
inner join 
	capspay.pr_pay_type payty
		on tce.pay_type_id = payty.pay_type_id
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
WHERE
	igrp.pay_date BETWEEN @start_date_ytd AND @end_date
	AND 
	igrp.eor_id = @P_Eor_Id
	AND 
	eadd.country = 'us'
	AND 
	emas.ssn NOT LIKE '9%'
GROUP BY
	paysht.eor_employee_id

union all

SELECT 
	paysht.eor_employee_id
	,sum(CASE 
		WHEN payty.is_regular_pay = 1
		and payty.is_overtime_pay = 0
		and payty.description not like '%bonus%'
		and payty.description not like '%commission%'
		THEN tco.other_pay_total_gross 
		ELSE 0 
		END) regpay	
	,sum(CASE 
		WHEN payty.is_overtime_pay = 1 
		THEN tco.other_pay_total_gross
		ELSE 0 
		END) overtime
	,sum(CASE 
		WHEN payty.description like '%bonus%'
		THEN tco.other_pay_total_gross 
		ELSE 0 
		END) bonus
	,sum(CASE 
		WHEN payty.description like '%commission%' 
		THEN tco.other_pay_total_gross
		ELSE 0 
		END) commpay
	,sum(CASE 
		WHEN payty.is_regular_pay = 0
		and payty.is_overtime_pay = 0
		and payty.description not like '%bonus%'
		and payty.description not like '%commission%'
		THEN tco.other_pay_total_gross
		ELSE 0 
		END) miscpay
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join 
	capspay.tc_other_pay tco
		on hed.timecard_header_id = tco.timecard_header_id 
		and tco.is_deleted = 0
inner join 
	capspay.pr_pay_type payty
		on tco.pay_type_id = payty.pay_type_id
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
WHERE
	igrp.pay_date BETWEEN @start_date_ytd AND @end_date
	AND 
	igrp.eor_id = @P_Eor_Id
	AND 
	eadd.country = 'us'
	AND 
	emas.ssn NOT LIKE '9%'
GROUP BY
	paysht.eor_employee_id
) zz
group by 
	eor_employee_id
	;


-- RATE : TC_TIMECARD_GROSS
SELECT
	zz.eor_employee_id
	,tcg.g_calc_pay_rate as rate
	,paysht.pay_sheet_id
	,CONVERT(VARCHAR,MAX(paysht.pay_date),112) AS pasofdate
into #rate1
FROM 
(
SELECT
	paysht.eor_employee_id
	,MAX(tcg.timecard_gross_id) AS tcgid
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	capspay.tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
inner join 
	capspay.pr_pay_type payty
		on tcg.pay_type_id = payty.pay_type_id
inner join 
	capspay.su_location loc 
		on tcg.location_id = loc.location_id
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on paysht.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
WHERE 
 	igrp.pay_date BETWEEN @start_date AND @end_date
 	AND 
	igrp.eor_id = @P_Eor_Id
 	AND 
	tcg.g_calc_pay_rate <> 0
	AND 
	eadd.country = 'us'
	and 
	loc.Country = 'us'
	AND 
	emas.ssn NOT LIKE '9%'
GROUP BY
	paysht.Eor_Employee_Id
) zz
inner join 
	capspay.tc_timecard_gross tcg
		on zz.tcgid = tcg.timecard_gross_id
inner join 
	capspay.tc_timecard_header hed
		on tcg.timecard_header_id = hed.timecard_header_id
		and hed.is_deleted = 0
inner join 
	capspay.ps_pay_sheet paysht
		on hed.pay_sheet_id = paysht.pay_sheet_id
		and paysht.is_deleted = 0
group by
	zz.eor_employee_id
	,tcg.G_Calc_Pay_Rate
	,paysht.pay_sheet_id
	;


-- RATE : TC_EXPENSE
SELECT
	zz.eor_employee_id
	,tce.expense_rate as rate
	,paysht.pay_sheet_id
	,CONVERT(VARCHAR,MAX(paysht.pay_date),112) AS pasofdate
into #rate2
FROM 
(
SELECT
	paysht.eor_employee_id
	,MAX(tce.timecard_expense_id) AS tceid
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	capspay.tc_expense tce
		on hed.timecard_header_id = tce.timecard_header_id 
		and tce.Is_Deleted = 0
inner join 
	capspay.pr_pay_type payty
		on tce.pay_type_id = payty.pay_type_id
inner join 
	capspay.su_location loc 
		on hed.location_id = loc.location_id
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on paysht.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
WHERE 
 	igrp.pay_date BETWEEN @start_date AND @end_date
 	AND 
	igrp.eor_id = @P_Eor_Id
	AND 
	eadd.country = 'us'
	and 
	loc.Country = 'us'
	AND 
	emas.ssn NOT LIKE '9%'
	and 
	paysht.eor_employee_id not in
		(select distinct Eor_Employee_Id from #rate1)
GROUP BY
	paysht.Eor_Employee_Id
) zz
inner join 
	capspay.tc_expense tce
		on zz.tceid = tce.timecard_expense_id
inner join 
	capspay.tc_timecard_header hed
		on tce.timecard_header_id = hed.timecard_header_id
		and hed.is_deleted = 0
inner join 
	capspay.ps_pay_sheet paysht
		on hed.pay_sheet_id = paysht.pay_sheet_id
		and paysht.is_deleted = 0
group by
	zz.eor_employee_id
	,tce.expense_rate
	,paysht.pay_sheet_id
	;


-- RATE : TC_OTHER_PAY
SELECT
	zz.eor_employee_id
	,tco.Other_Pay_Rate as rate
	,paysht.pay_sheet_id
	,CONVERT(VARCHAR,MAX(paysht.pay_date),112) AS pasofdate
into #rate3
FROM 
(
SELECT
	paysht.eor_employee_id
	,MAX(tco.Timecard_Other_Pay_Id) AS tcoid
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	capspay.tc_other_pay tco
		on hed.timecard_header_id = tco.timecard_header_id 
		and tco.Is_Deleted = 0
inner join 
	capspay.pr_pay_type payty
		on tco.pay_type_id = payty.pay_type_id
inner join 
	capspay.su_location loc 
		on hed.location_id = loc.location_id
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on paysht.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
WHERE 
 	igrp.pay_date BETWEEN @start_date AND @end_date
 	AND 
	igrp.eor_id = @P_Eor_Id
	AND 
	eadd.country = 'us'
	and 
	loc.Country = 'us'
	AND 
	emas.ssn NOT LIKE '9%'
	and 
	paysht.eor_employee_id not in
		(select distinct Eor_Employee_Id from #rate1)
	and 
	paysht.Eor_Employee_Id not in 
		(select distinct Eor_Employee_Id from #rate2)
GROUP BY
	paysht.Eor_Employee_Id
) zz
inner join 
	capspay.tc_other_pay tco
		on zz.tcoid = tco.Timecard_Other_Pay_Id
inner join 
	capspay.tc_timecard_header hed
		on tco.timecard_header_id = hed.timecard_header_id
		and hed.is_deleted = 0
inner join 
	capspay.ps_pay_sheet paysht
		on hed.pay_sheet_id = paysht.pay_sheet_id
		and paysht.is_deleted = 0
group by
	zz.eor_employee_id
	,tco.Other_Pay_Rate
	,paysht.pay_sheet_id
	;

-- CALC RATE
SELECT 
	xx.eor_employee_id
	,xx.pasofdate pasofdate
	,CAST(ROUND(xx.rate,2) AS DECIMAL(22,2)) payrate
INTO #calcrate
from 
(
select * from #rate1 
	union all 
select * from #rate2 
	union all 
select * from #rate3
) xx



-- FINAL QUERY	
SELECT
	#emppayinfo.eor_employee_id
	,#emppayinfo.SSN AS ssn
	,#emppayinfo.verdiv
	,#calcrate.pasofdate AS pasofdate
	,#calcrate.payrate
	,#partsinfo.regpay AS base_1
	,#partsinfo.overtime AS ot_1
	,#partsinfo.bonus AS bon_1
	,#partsinfo.commpay AS com_1
	,#partsinfo.miscpay AS other_1	
	,#empgross.ytdgross AS total_1
INTO #final210
FROM
	#emppayinfo
INNER JOIN 
	#empgross ON #emppayinfo.eor_employee_id = #empgross.eor_employee_id
INNER JOIN
	#partsinfo ON #emppayinfo.eor_employee_id = #partsinfo.eor_employee_id
INNER JOIN
	#calcrate ON #emppayinfo.eor_employee_id = #calcrate.eor_employee_id
	;


INSERT INTO #t_out (record_type, sort_order, data)
SELECT 
	'210EMPLPAYINFO',
	CONCAT(ISNULL(ssn, SPACE(9)), SPACE(1), pasofdate),
	CONCAT(
	CONVERT(CHAR(15),'210EMPLPAYINFO') 
	,RIGHT('           ' + CASE WHEN @P_Eor_Id = 1 THEN '17679' ELSE '17697' END ,16) 
	,CONVERT(CHAR(11),ssn) 
	,CONVERT(CHAR(64),'') 
	,RIGHT('     ' + eor.fed_id,15) 
	,CONVERT(CHAR(12),verdiv) 
	,CONVERT(CHAR(1),'N') 
	,CONVERT(CHAR(8),pasofdate) 
	,CONVERT(CHAR(3),'') 
	,CONVERT(CHAR(1),'') 
	,CONVERT(CHAR(30),'') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(1),'') 
	,CONVERT(CHAR(12),'') 
	,CONVERT(CHAR(30),'') 
	,CONVERT(CHAR(30),'') 
	,CONVERT(CHAR(20),'') 
    ,CONVERT(CHAR(2),'') 
	,CONVERT(CHAR(10),'') 
	,CONVERT(CHAR(2),'') 
	,CONVERT(CHAR(10),'') 
	,CONVERT(CHAR(6),'') 
	,CONVERT(CHAR(1),'') 
	,CONVERT(CHAR(15),'') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(1),'') 
	,CONVERT(CHAR(1),'') 
	,CONVERT(CHAR(1),'') 
	,CONVERT(CHAR(4),'') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(13),payrate) 
	,CONVERT(CHAR(2),'09') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(2),'') 
	,CONVERT(CHAR(8),pasofdate) 
	,CONVERT(CHAR(11),base_1) 
	,CONVERT(CHAR(11),ot_1) 
	,CONVERT(CHAR(11),bon_1) 
	,CONVERT(CHAR(11),com_1) 
	,CONVERT(CHAR(11),other_1) 
	,CONVERT(CHAR(13),total_1) 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(13),'') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(13),'') 
	,CONVERT(CHAR(4),'C948') 
	,CONVERT(CHAR(1),'') 
	,CONVERT(CHAR(1),'') 
	,CONVERT(CHAR(1),'') 
	,CONVERT(CHAR(1),'') 
	,CONVERT(CHAR(1),'') 
	,CONVERT(CHAR(1),'') 
	)
FROM
	#final210
	JOIN CapsPay.aa_eor eor on eor.eor_id = @P_Eor_Id
ORDER BY 
	ssn
	,pasofdate
	;


DROP TABLE #emppayinfo
DROP TABLE #empgross
DROP TABLE #partsinfo
drop table #rate1
drop table #rate2
drop table #rate3
DROP TABLE #calcrate
DROP TABLE #final210





-- FILE: capsytd_220_info.sql

-- weekending date
SELECT 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,DATEADD(wk,DATEDIFF(wk,0,MAX(tcg.work_end_date)),5) wkend
into #dwe
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	capspay.tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
WHERE
	igrp.pay_date BETWEEN @start_date AND @end_date
	AND 
	igrp.eor_id = @P_EOR_ID
	AND 
	eadd.country = 'us'
	AND 
	emas.ssn NOT LIKE '9%'
	and 
	tcg.Work_End_Date is not null
GROUP BY
	paysht.eor_employee_id
	,paysht.pay_sheet_id	

union 

select
	zz.eor_employee_id
	,zz.pay_sheet_id
	,DATEADD(wk,DATEDIFF(wk,0,MAX(tcd.g_date)),5) wkend
from
(
SELECT distinct 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	capspay.tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
WHERE
	igrp.pay_date BETWEEN @start_date AND @end_date
	AND 
	igrp.eor_id = 1
	AND 
	eadd.country = 'us'
	AND 
	emas.ssn NOT LIKE '9%'
	and 
	tcg.Work_End_Date is null
) zz 
inner join 
	capspay.tc_timecard_header hed
		on zz.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	capspay.tc_timecard_day tcd
		on hed.timecard_header_id = tcd.timecard_header_id 
		and tcd.Is_Deleted = 0
group by 
	zz.eor_employee_id
	,zz.pay_sheet_id	;


-- gross
select
	eor_employee_id
	,pay_sheet_id 
	,verdiv
	,pay_date
	,sum(grs) ytdgross
INTO #gross
from
(
SELECT 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,CASE WHEN emp.employee_type_id = 2 THEN 'W' ELSE 'E' END AS verdiv
	,igrp.pay_date
	,SUM(tcg.g_gross) AS grs
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	capspay.tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
WHERE
	igrp.pay_date BETWEEN @start_date AND @end_date
	AND 
	igrp.eor_id = @P_EOR_ID
	AND 
	eadd.country = 'us'
	AND 
	emas.ssn NOT LIKE '9%'
GROUP BY
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,CASE WHEN emp.employee_type_id = 2 THEN 'W' ELSE 'E' END 
	,igrp.pay_date

union all

SELECT 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,CASE WHEN emp.employee_type_id = 2 THEN 'W' ELSE 'E' END AS verdiv
	,igrp.pay_date
	,SUM(tce.expense_amount) AS grs
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join 
	capspay.tc_expense tce
		on hed.timecard_header_id = tce.timecard_header_id 
		and tce.is_deleted = 0
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
WHERE
	igrp.pay_date BETWEEN @start_date AND @end_date
	AND 
	igrp.eor_id = @P_EOR_ID
	AND 
	eadd.country = 'us'
	AND 
	emas.ssn NOT LIKE '9%'
GROUP BY
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,CASE WHEN emp.employee_type_id = 2 THEN 'W' ELSE 'E' END
	,igrp.pay_date

union all

SELECT 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,CASE WHEN emp.employee_type_id = 2 THEN 'W' ELSE 'E' END AS verdiv
	,igrp.pay_date
	,SUM(tco.other_pay_total_gross) AS grs
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join 
	capspay.tc_other_pay tco
		on hed.timecard_header_id = tco.timecard_header_id 
		and tco.is_deleted = 0
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
WHERE
	igrp.pay_date BETWEEN @start_date AND @end_date
	AND 
	igrp.eor_id = @P_EOR_ID
	AND 
	eadd.country = 'us'
	AND 
	emas.ssn NOT LIKE '9%'
GROUP BY
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,CASE WHEN emp.employee_type_id = 2 THEN 'W' ELSE 'E' END
	,igrp.pay_date
) zz
group by 
	eor_employee_id
	,pay_sheet_id 
	,verdiv
	,pay_date
order by 
	eor_employee_id
	,pay_sheet_id 
	,verdiv
	,pay_date	;


-- NET 
SELECT
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.pay_date
	,sum(paysht.net_amount) net
INTO #net
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
WHERE 
	igrp.pay_date between @start_date and @end_date
	AND 
	igrp.eor_id = @P_EOR_ID
	AND 
	eadd.country = 'us'
	AND 
	paysht.check_number IS NOT NULL
	AND 
	emas.ssn NOT LIKE '9%'
GROUP BY 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.pay_date
	,paysht.net_amount
order by 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.pay_date
	,paysht.net_amount
	;


-- Pension Deductions
SELECT 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.pay_date
	,sum(CASE WHEN dedty.description like '%pension%'
		THEN tcd.amount 
		ELSE 0 
		END) AS pended
INTO #deductions
FROM
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join 
	capspay.tc_timecard_deduction tcd
		on hed.timecard_header_id = tcd.timecard_header_id
		and tcd.is_deleted = 0
inner join 
	capspay.pr_deduction_type dedty
		on tcd.deduction_type_id = dedty.deduction_type_id
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
WHERE
	igrp.pay_date between @start_date and @end_date
	AND 
	igrp.eor_id = @P_EOR_ID
	AND 
	paysht.check_number IS NOT NULL
	AND 
	eadd.country = 'us'
	AND 
	emas.ssn NOT LIKE '9%'
GROUP BY 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.pay_date
order by 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.pay_date
	;


-- Paytype amount breakouts
select
	eor_employee_id 
	,pay_sheet_id 
	,pay_date 
	,work_state 
	,workloc 
	,SUM(regpay) AS regpay	
	,SUM(overtime) AS overtime
	,SUM(vacay) AS vacay
	,SUM(sickpay) AS sickpay
	,SUM(holiday) AS holiday
	,SUM(bonus) AS bonus
	,SUM(sevpay) AS sevpay
	,SUM(commpay) AS commpay
	,SUM(tippay) AS tippay
	,SUM(miscpay) AS miscpay
 into #breakout
from
(
SELECT      
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.pay_date	
	,CASE 
		WHEN loc.loc_state NOT IN 
			('AK','AL','AS','AR','AZ','CA','CO','CT','DC','DE','FL','FM','GA','GU','HI','IA','ID','IL',
			'IN','KS','KY','LA','MA','MD','ME','MH','MI','MN','MO','MP','MS','MT','NC','ND','NE',
			'NH','NJ','NM','NV','NY','OH','OK','OR','PA','PR','PW','RI','SC','SD','TN','TX',
			'UT','VA','VI','VT','WA','WI','WV','WY')
		THEN eadd.state 
		ELSE loc.loc_state 
		END AS work_state
	,loc.loc_name AS workloc
	,SUM(CASE WHEN payty.is_regular_pay = 1
		and payty.is_overtime_pay = 0
		and payty.description not like '%vacation%'
		and payty.description not like '%sick%'
		and payty.description not like '%holiday%'
		and payty.description not like '%bonus%'
		and payty.description not like '%severance%'
		and payty.description not like '%commission%'
		and payty.description != 'tips'
		THEN tcg.g_gross 
		ELSE 0 
		END) AS regpay	
	,SUM(CASE WHEN payty.is_overtime_pay = 1
		THEN tcg.g_gross 
		ELSE 0 
		END) AS overtime
	,SUM(CASE WHEN payty.description like '%vacation%' 
		THEN tcg.g_gross 
		ELSE 0 
		END) AS vacay
	,SUM(CASE WHEN payty.description like '%sick%' 
		THEN tcg.g_gross 
		ELSE 0 
		END) AS sickpay
	,SUM(CASE WHEN payty.description like '%holiday%'
		THEN tcg.g_gross 
		ELSE 0 
		END) AS holiday
	,SUM(CASE WHEN payty.description like '%bonus%'
		THEN tcg.g_gross 
		ELSE 0 
		END) AS bonus
	,SUM(CASE WHEN payty.description like '%severance%'
		THEN tcg.g_gross 
		ELSE 0 
		END) AS sevpay
	,SUM(CASE WHEN payty.description like '%commission%'
		THEN tcg.g_gross 
		ELSE 0 
		END) AS commpay
	,SUM(CASE WHEN payty.description = 'tips'
		THEN tcg.g_gross 
		ELSE 0 
		END) AS tippay
	,SUM(CASE WHEN payty.is_regular_pay = 0
		and payty.is_overtime_pay = 0
		and payty.description not like '%vacation%'
		and payty.description not like '%sick%'
		and payty.description not like '%holiday%'
		and payty.description not like '%bonus%'
		and payty.description not like '%severance%'
		and payty.description not like '%commission%'
		and payty.description != 'tips'
		THEN tcg.g_gross 
		ELSE 0 
		END) AS miscpay
FROM 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	capspay.tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
inner join 
	capspay.pr_pay_type payty
		on tcg.pay_type_id = payty.pay_type_id
inner join 
	capspay.su_location loc 
		on hed.location_id = loc.location_id
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
WHERE 
	igrp.pay_date between @start_date and @end_date
	AND 
	igrp.eor_id = @P_EOR_ID
	AND 
	eadd.country = 'us'
	AND 
	paysht.check_number IS NOT NULL
	AND 
	emas.ssn NOT LIKE '9%'
GROUP BY 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.pay_date	
	,CASE 
		WHEN loc.loc_state NOT IN 
			('AK','AL','AS','AR','AZ','CA','CO','CT','DC','DE','FL','FM','GA','GU','HI','IA','ID','IL',
			'IN','KS','KY','LA','MA','MD','ME','MH','MI','MN','MO','MP','MS','MT','NC','ND','NE',
			'NH','NJ','NM','NV','NY','OH','OK','OR','PA','PR','PW','RI','SC','SD','TN','TX',
			'UT','VA','VI','VT','WA','WI','WV','WY')
		THEN eadd.state 
		ELSE loc.loc_state 
		END 
	,loc.loc_name 

union all 

SELECT      
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.pay_date	
	,CASE 
		WHEN loc.loc_state NOT IN 
			('AK','AL','AS','AR','AZ','CA','CO','CT','DC','DE','FL','FM','GA','GU','HI','IA','ID','IL',
			'IN','KS','KY','LA','MA','MD','ME','MH','MI','MN','MO','MP','MS','MT','NC','ND','NE',
			'NH','NJ','NM','NV','NY','OH','OK','OR','PA','PR','PW','RI','SC','SD','TN','TX',
			'UT','VA','VI','VT','WA','WI','WV','WY')
		THEN eadd.state 
		ELSE loc.loc_state 
		END AS work_state
	,loc.loc_name AS workloc
	,SUM(CASE WHEN payty.is_regular_pay = 1
		and payty.is_overtime_pay = 0
		and payty.description not like '%vacation%'
		and payty.description not like '%sick%'
		and payty.description not like '%holiday%'
		and payty.description not like '%bonus%'
		and payty.description not like '%severance%'
		and payty.description not like '%commission%'
		and payty.description != 'tips'
		THEN tce.expense_amount
		ELSE 0 
		END) AS regpay	
	,SUM(CASE WHEN payty.is_overtime_pay = 1
		THEN tce.expense_amount
		ELSE 0 
		END) AS overtime
	,SUM(CASE WHEN payty.description like '%vacation%' 
		THEN tce.expense_amount
		ELSE 0 
		END) AS vacay
	,SUM(CASE WHEN payty.description like '%sick%' 
		THEN tce.expense_amount 
		ELSE 0 
		END) AS sickpay
	,SUM(CASE WHEN payty.description like '%holiday%'
		THEN tce.expense_amount
		ELSE 0 
		END) AS holiday
	,SUM(CASE WHEN payty.description like '%bonus%'
		THEN tce.expense_amount 
		ELSE 0 
		END) AS bonus
	,SUM(CASE WHEN payty.description like '%severance%'
		THEN tce.expense_amount
		ELSE 0 
		END) AS sevpay
	,SUM(CASE WHEN payty.description like '%commission%'
		THEN tce.expense_amount
		ELSE 0 
		END) AS commpay
	,SUM(CASE WHEN payty.description = 'tips'
		THEN tce.expense_amount 
		ELSE 0 
		END) AS tippay
	,SUM(CASE WHEN payty.is_regular_pay = 0
		and payty.is_overtime_pay = 0
		and payty.description not like '%vacation%'
		and payty.description not like '%sick%'
		and payty.description not like '%holiday%'
		and payty.description not like '%bonus%'
		and payty.description not like '%severance%'
		and payty.description not like '%commission%'
		and payty.description != 'tips'
		THEN tce.expense_amount 
		ELSE 0 
		END) AS miscpay
FROM 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	capspay.tc_expense tce
		on hed.timecard_header_id = tce.timecard_header_id 
		and tce.Is_Deleted = 0
inner join 
	capspay.pr_pay_type payty
		on tce.pay_type_id = payty.pay_type_id
inner join 
	capspay.su_location loc 
		on hed.location_id = loc.location_id
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
WHERE 
	igrp.pay_date between @start_date and @end_date
	AND 
	igrp.eor_id = @P_EOR_ID
	AND 
	eadd.country = 'us'
	AND 
	paysht.check_number IS NOT NULL
	AND 
	emas.ssn NOT LIKE '9%'
GROUP BY 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.pay_date	
	,CASE 
		WHEN loc.loc_state NOT IN 
			('AK','AL','AS','AR','AZ','CA','CO','CT','DC','DE','FL','FM','GA','GU','HI','IA','ID','IL',
			'IN','KS','KY','LA','MA','MD','ME','MH','MI','MN','MO','MP','MS','MT','NC','ND','NE',
			'NH','NJ','NM','NV','NY','OH','OK','OR','PA','PR','PW','RI','SC','SD','TN','TX',
			'UT','VA','VI','VT','WA','WI','WV','WY')
		THEN eadd.state 
		ELSE loc.loc_state 
		END 
	,loc.loc_name 

union all 

SELECT      
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.pay_date	
	,CASE 
		WHEN loc.loc_state NOT IN 
			('AK','AL','AS','AR','AZ','CA','CO','CT','DC','DE','FL','FM','GA','GU','HI','IA','ID','IL',
			'IN','KS','KY','LA','MA','MD','ME','MH','MI','MN','MO','MP','MS','MT','NC','ND','NE',
			'NH','NJ','NM','NV','NY','OH','OK','OR','PA','PR','PW','RI','SC','SD','TN','TX',
			'UT','VA','VI','VT','WA','WI','WV','WY')
		THEN eadd.state 
		ELSE loc.loc_state 
		END AS work_state
	,loc.loc_name AS workloc
	,SUM(CASE WHEN payty.is_regular_pay = 1
		and payty.is_overtime_pay = 0
		and payty.description not like '%vacation%'
		and payty.description not like '%sick%'
		and payty.description not like '%holiday%'
		and payty.description not like '%bonus%'
		and payty.description not like '%severance%'
		and payty.description not like '%commission%'
		and payty.description != 'tips'
		THEN tco.other_pay_total_gross
		ELSE 0 
		END) AS regpay	
	,SUM(CASE WHEN payty.is_overtime_pay = 1
		THEN tco.other_pay_total_gross
		ELSE 0 
		END) AS overtime
	,SUM(CASE WHEN payty.description like '%vacation%' 
		THEN tco.other_pay_total_gross
		ELSE 0 
		END) AS vacay
	,SUM(CASE WHEN payty.description like '%sick%' 
		THEN tco.other_pay_total_gross 
		ELSE 0 
		END) AS sickpay
	,SUM(CASE WHEN payty.description like '%holiday%'
		THEN tco.other_pay_total_gross
		ELSE 0 
		END) AS holiday
	,SUM(CASE WHEN payty.description like '%bonus%'
		THEN tco.other_pay_total_gross 
		ELSE 0 
		END) AS bonus
	,SUM(CASE WHEN payty.description like '%severance%'
		THEN tco.other_pay_total_gross
		ELSE 0 
		END) AS sevpay
	,SUM(CASE WHEN payty.description like '%commission%'
		THEN tco.other_pay_total_gross
		ELSE 0 
		END) AS commpay
	,SUM(CASE WHEN payty.description = 'tips'
		THEN tco.other_pay_total_gross 
		ELSE 0 
		END) AS tippay
	,SUM(CASE WHEN payty.is_regular_pay = 0
		and payty.is_overtime_pay = 0
		and payty.description not like '%vacation%'
		and payty.description not like '%sick%'
		and payty.description not like '%holiday%'
		and payty.description not like '%bonus%'
		and payty.description not like '%severance%'
		and payty.description not like '%commission%'
		and payty.description != 'tips'
		THEN tco.other_pay_total_gross 
		ELSE 0 
		END) AS miscpay
FROM 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	capspay.tc_other_pay tco
		on hed.timecard_header_id = tco.timecard_header_id 
		and tco.Is_Deleted = 0
inner join 
	capspay.pr_pay_type payty
		on tco.pay_type_id = payty.pay_type_id
inner join 
	capspay.su_location loc 
		on hed.location_id = loc.location_id
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
WHERE 
	igrp.pay_date between @start_date and @end_date
	AND 
	igrp.eor_id = @P_EOR_ID
	AND 
	eadd.country = 'us'
	AND 
	paysht.check_number IS NOT NULL
	AND 
	emas.ssn NOT LIKE '9%'
GROUP BY 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,igrp.pay_date	
	,CASE 
		WHEN loc.loc_state NOT IN 
			('AK','AL','AS','AR','AZ','CA','CO','CT','DC','DE','FL','FM','GA','GU','HI','IA','ID','IL',
			'IN','KS','KY','LA','MA','MD','ME','MH','MI','MN','MO','MP','MS','MT','NC','ND','NE',
			'NH','NJ','NM','NV','NY','OH','OK','OR','PA','PR','PW','RI','SC','SD','TN','TX',
			'UT','VA','VI','VT','WA','WI','WV','WY')
		THEN eadd.state 
		ELSE loc.loc_state 
		END 
	,loc.loc_name 
) zz
group by 
	eor_employee_id 
	,pay_sheet_id 
	,pay_date 
	,work_state 
	,workloc 
order by 
	eor_employee_id 
	,pay_sheet_id 
	,pay_date 
	,work_state 
	,workloc ;


-- HOURS
---- standard hours 
select


	eor_employee_id
	,pay_sheet_id
	,check_number


	,description
	,sum(CASE
		WHEN description LIKE '%EXEMPT%' THEN days * 8 
		WHEN range_dates = 1 then days * 8
		ELSE days end) as month_hours
into #tmpmonth
from
(
select
	eor_employee_id
	,pay_sheet_id
	,Timecard_Gross_Id
	,description
	,case
		when range_dates = 1 and d>=28 then d-8
		when range_dates = 1 and d>=21 then d-6
		when range_dates = 1 and d>=14 then d-4 
		when range_dates = 1 and d>=7 then d-2
		else d end as days
	,check_number
	,range_dates
from
(
select
	paysht.eor_employee_id
	,paysht.pay_sheet_id

	,tcg.Timecard_Gross_Id
	,case when sch.is_exempt_ind = 1 then 'Exempt' else 'NON' end as description
	,case 
		when tcg.work_start_date != work_end_date and tcg.g_hours = 1 then (datediff(d,work_start_date,work_end_date) + 1)* 1
		when tcg.work_start_date != work_end_date and tcg.g_hours < 0 then (datediff(d,work_start_date,work_end_date) + 1) * -1
		when tcg.work_start_date != work_end_date and tcg.g_hours != 1 then (datediff(d,work_start_date,work_end_date) + 1)
		when tcg.work_start_date != work_end_date and tcg.g_hours > 14 then (datediff(d,work_start_date,work_end_date) + 1)
		else tcg.g_hours end as d
	,tcg.work_start_date
	,tcg.work_end_date
	,case when tcg.work_start_date != tcg.work_end_date then 1 else 0 end as range_dates
	,paysht.check_number
--	,sum(distinct case 
--		when tcg.work_start_date != tcg.work_end_date then (datediff(d,tcg.work_start_date,tcg.work_end_date) + 1) * 8
--		else tcg.G_Hours * 8 end) as hrs
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	capspay.tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
inner join
	capspay.hg_schedule_occupation occ 
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.hg_schedule sch 
		on occ.schedule_id = sch.schedule_id
where 
	igrp.pay_date between @start_date and @end_date
	AND 
	igrp.eor_id = @P_EOR_ID
	AND 
	paysht.check_number IS NOT NULL
	AND 


	eadd.country = 'us'	
	and
	month(work_start_date) = month(work_end_date)
)zz)yy
group by
	eor_employee_id
	,pay_sheet_id
	,check_number
	,description
	;


--STANDARD HOURS2
insert into #tmpmonth
select 
	eor_employee_id
	,pay_sheet_id
	,check_number
	,description
	,sum(case
		when d >= 28 then d-8
		when d >= 21 then d-6
		when d >= 14 then d-4 
		when d >= 7	then d-2
		else d end) * 8 as month_hours
from
(
select
	eor_employee_id
	,pay_sheet_id
	,Timecard_Gross_Id
	,description
	,datediff(d,work_start_date,work_end_date) + 1 as d
	,check_number
from
	(
select 
	paysht.eor_employee_id
	,paysht.pay_sheet_id

	,tcg.Timecard_Gross_Id
	,year(tcg.work_start_date) as y
	,case when tcg.g_hours > 1 then 1 when tcg.g_hours < 0 then -1 else tcg.g_hours end pay_units
	,case when sch.is_exempt_ind = 1 then 'Exempt' else 'NON' end as description
	,case 
		when datename(dw,work_start_date ) = 'Saturday' then dateadd(d,1,work_start_date)
		when datename(dw,work_start_date) = 'Sunday' then dateadd(d,2,work_start_date)
		else work_start_date End as work_start_date
	,case 
		when datename(dw,DATEADD(s,-1,DATEADD(mm, DATEDIFF(m,0,tcg.work_start_date)+1,0))) = 'Saturday'
		then dateadd(d,-1,DATEADD(s,-1,DATEADD(mm, DATEDIFF(m,0,tcg.work_start_date)+1,0)))
		when datename(dw,DATEADD(s,-1,DATEADD(mm, DATEDIFF(m,0,tcg.work_start_date)+1,0))) = 'Sunday'
		then dateadd(d,-2,DATEADD(s,-1,DATEADD(mm, DATEDIFF(m,0,tcg.work_start_date)+1,0))) 
		else DATEADD(s,-1,DATEADD(mm, DATEDIFF(m,0,tcg.work_start_date)+1,0)) end as work_end_date
	,paysht.check_number
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	capspay.tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
inner join
	capspay.hg_schedule_occupation occ 
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.hg_schedule sch 
		on occ.schedule_id = sch.schedule_id
where
	igrp.pay_date between @start_date and @end_date
	AND 
	igrp.eor_id = @P_EOR_ID
	AND 
	paysht.check_number IS NOT NULL
	AND 
	eadd.country = 'us'	
	and 
	month(work_start_date) != month(work_end_date)

UNION

select 
	paysht.eor_employee_id
	,paysht.pay_sheet_id
	,tcg.Timecard_Gross_Id
	,year(tcg.work_end_date) y
	,case when tcg.g_hours > 1 then 1 when tcg.g_hours < 0 then -1 else tcg.g_hours end pay_units
	,case when sch.is_exempt_ind = 1 then 'Exempt' else 'NON' end as description
	,case 
		when datename(dw,dateadd(mm,datediff(mm,0,tcg.work_end_date),0)) = 'Saturday'
		then dateadd(d,2,dateadd(mm,datediff(mm,0,tcg.work_end_date),0))
		when datename(dw,dateadd(mm,datediff(mm,0,tcg.work_end_date),0)) = 'Sunday'
		then dateadd(d,1,dateadd(mm,datediff(mm,0,tcg.work_end_date),0))
		else dateadd(mm,datediff(mm,0,tcg.work_end_date),0) end as work_start_date
	,case	
		when datename(dw,work_end_date) = 'Saturday' then dateadd(d,-1,work_end_date)
		when datename(dw,work_end_date) = 'Sunday' then	dateadd(d,-2,work_end_date)
		else work_end_date End as work_end_date
	,paysht.check_number
from 
	capspay.pr_invoice_group igrp 
inner join 
	capspay.ps_pay_sheet paysht
		on igrp.invoice_group_id = paysht.invoice_group_id
		and igrp.Is_Deleted = 0
		and igrp.Is_Error = 0
		and igrp.Is_Sent_To_Accounting = 1
		and paysht.Is_Deleted = 0
inner join 
	capspay.tc_timecard_header hed
		on paysht.pay_sheet_id = hed.pay_sheet_id 
		and hed.Is_Deleted = 0
inner join
	capspay.tc_timecard_gross tcg
		on hed.timecard_header_id = tcg.timecard_header_id 
		and tcg.Is_Deleted = 0
inner join
	capspay.eo_eor_employee emp
		on paysht.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
inner join 
	capspay.cl_client cli
		on igrp.client_id = cli.client_id
inner join
	capspay.hg_schedule_occupation occ 
		on tcg.schedule_occupation_id = occ.schedule_occupation_id
inner join 
	capspay.hg_schedule sch 
		on occ.schedule_id = sch.schedule_id
where
	igrp.pay_date between @start_date and @end_date
	AND 
	igrp.eor_id = @P_EOR_ID
	AND 
	paysht.check_number IS NOT NULL
	AND 
	eadd.country = 'us'	
	and 
	month(work_start_date) != month(work_end_date)
)zz)yy
group by


	eor_employee_id
	,pay_sheet_id
	,check_number



	,description 
	;


--STANDARD HOURS SUMMED
select
	eor_employee_id
	,pay_sheet_id
	,check_number
	,sum(month_hours) as hoursworked
into #hours
from
	#tmpmonth
group by
	eor_employee_id
	,pay_sheet_id
	,check_number
	;


-- Final query
SELECT DISTINCT 
	#gross.eor_employee_id
	,emas.ssn 
	,#gross.verdiv
	,CASE 
		WHEN emp.pay_frequency = 'A' THEN '01'
		WHEN emp.pay_frequency = 'BW' THEN '06' 
		WHEN emp.pay_frequency = 'D' THEN '08'
		WHEN emp.pay_frequency = 'M' THEN '04'
		WHEN emp.pay_frequency = 'Q' THEN '02'
		WHEN emp.pay_frequency = 'SA' THEN '02'
		WHEN emp.pay_frequency = 'SM' THEN '05'
		WHEN emp.pay_frequency = 'W' THEN '07'
		ELSE '02'
		END AS payfreq
	,ISNULL(zzsui.account_number,'') AS suinum
	,#breakout.work_state 
	,#breakout.workloc AS wrkloccd
	,CONVERT(VARCHAR,#dwe.wkend,112) AS enddate
	,CONVERT(VARCHAR,#gross.pay_date,112) AS paydate
	,sum(#gross.ytdgross) AS gross_A
	,sum(#net.net) AS netpay_A
	,sum(ISNULL(#hours.hoursworked,0)) AS hours_A
	,CASE WHEN #breakout.regpay <> 0 THEN 'R' ELSE '' END AS paytype_R
	,sum(CASE 
		WHEN #breakout.regpay = 0 THEN 0 
		WHEN #breakout.regpay IS NULL THEN 0
		ELSE #breakout.regpay END) AS gross_R
	,CASE WHEN #breakout.overtime <> 0 THEN 'O' ELSE '' END AS paytype_O
	,sum(CASE 
		WHEN #breakout.overtime = 0 THEN 0 
		WHEN #breakout.overtime IS NULL THEN 0
		ELSE #breakout.overtime END) AS gross_O
	,CASE WHEN #breakout.vacay <> 0 THEN 'V' ELSE '' END AS paytype_V
	,sum(CASE
		WHEN #breakout.vacay = 0 THEN 0 
		WHEN #breakout.vacay IS NULL THEN 0
		ELSE #breakout.vacay END) AS gross_V
	,CASE WHEN #breakout.sickpay <> 0 THEN 'S' ELSE '' END AS paytype_S
	,sum(CASE
		WHEN #breakout.sickpay = 0 THEN 0 
		WHEN #breakout.sickpay IS NULL THEN 0
		ELSE #breakout.sickpay END) AS gross_S
	,CASE WHEN #breakout.holiday <> 0 THEN 'H' ELSE '' END AS paytype_H
	,sum(CASE
		WHEN #breakout.holiday = 0 THEN 0
		WHEN #breakout.holiday IS NULL THEN 0
		ELSE #breakout.holiday END) AS gross_H
	,CASE WHEN #breakout.bonus <> 0 THEN 'B' ELSE '' END AS paytype_B
	,sum(CASE
		WHEN #breakout.bonus = 0 THEN 0
		WHEN #breakout.bonus IS NULL THEN 0 
		ELSE #breakout.bonus END) AS gross_B
	,CASE WHEN #breakout.sevpay <> 0 THEN 'E' ELSE '' END AS paytype_E
	,sum(CASE
		WHEN #breakout.sevpay = 0 THEN 0 
		WHEN #breakout.sevpay IS NULL THEN 0
		ELSE #breakout.sevpay END) AS gross_E
	,CASE WHEN #deductions.pended <> 0 THEN 'P' ELSE '' END AS paytype_P
	,sum(CASE
		WHEN #deductions.pended = 0 THEN 0
		WHEN #deductions.pended IS NULL THEN 0
		ELSE #deductions.pended END) AS gross_P
	,CASE WHEN #breakout.commpay <> 0 THEN 'C' ELSE '' END AS paytype_C
	,sum(CASE
		WHEN #breakout.commpay = 0 THEN 0
		WHEN #breakout.commpay IS NULL THEN 0
		ELSE #breakout.commpay END) AS gross_C
	,CASE WHEN #breakout.tippay <> 0 THEN 'T' ELSE '' END AS paytype_T
	,sum(CASE
		WHEN #breakout.tippay = 0 THEN 0
		WHEN #breakout.tippay IS NULL THEN 0
		ELSE #breakout.tippay END) AS gross_T
	,CASE WHEN #breakout.miscpay <> 0 THEN 'M' ELSE '' END AS paytype_M
	,sum(CASE
		WHEN #breakout.miscpay = 0 THEN 0
		WHEN #breakout.miscpay IS NULL THEN 0 
		ELSE #breakout.miscpay END) AS gross_M
INTO #final220
FROM  
	#gross
LEFT JOIN 
	#dwe
		ON #gross.eor_employee_id = #dwe.eor_employee_id
		AND #gross.pay_sheet_id = #dwe.pay_sheet_id
INNER JOIN
	#net        
		ON #gross.eor_employee_id = #net.eor_employee_id
		AND #gross.pay_sheet_id = #net.pay_sheet_id
INNER JOIN
	#breakout        
		ON #gross.eor_employee_id = #breakout.eor_employee_id
		AND #gross.pay_sheet_id = #breakout.pay_sheet_id
LEFT JOIN 
	#deductions
		ON #gross.eor_employee_id = #deductions.eor_employee_id
		AND #gross.pay_sheet_id = #deductions.pay_sheet_id
LEFT JOIN 
	#hours
		ON #gross.eor_employee_id = #hours.eor_employee_id
		AND #gross.pay_sheet_id = #hours.pay_sheet_id
INNER JOIN 
	capspay.ps_pay_sheet paysht
		ON #gross.eor_employee_id = paysht.eor_employee_id
		AND #gross.pay_sheet_id = paysht.pay_sheet_id
inner join
	capspay.eo_eor_employee emp
		on #gross.eor_employee_id = emp.eor_employee_id 
inner join 
	capspay.eo_eor_employee_master emas
		on emp.eor_employee_master_id = emas.eor_employee_master_id
inner join
	capspay.eo_eor_employee_address eadd
		on emp.eor_employee_id = eadd.eor_employee_id
		and eadd.Is_Latest = 1
		and eadd.Addr_Type = 'P'
LEFT JOIN
	#tmp_sui_acct zzsui
		ON #breakout.work_state = zzsui.state
		AND zzsui.eor_id = 1
group by 
	#gross.eor_employee_id
	,emas.ssn 
	,#gross.verdiv
	,CASE 
		WHEN emp.pay_frequency = 'A' THEN '01'
		WHEN emp.pay_frequency = 'BW' THEN '06' 
		WHEN emp.pay_frequency = 'D' THEN '08'
		WHEN emp.pay_frequency = 'M' THEN '04'
		WHEN emp.pay_frequency = 'Q' THEN '02'
		WHEN emp.pay_frequency = 'SA' THEN '02'
		WHEN emp.pay_frequency = 'SM' THEN '05'
		WHEN emp.pay_frequency = 'W' THEN '07'
		ELSE '02'
		END 
	,ISNULL(zzsui.account_number,'') 
	,#breakout.work_state 
	,#breakout.workloc
	,CONVERT(VARCHAR,#dwe.wkend,112)
	,CONVERT(VARCHAR,#gross.pay_date,112) 
	,CASE WHEN #breakout.regpay <> 0 THEN 'R' ELSE '' END 
	,CASE WHEN #breakout.overtime <> 0 THEN 'O' ELSE '' END 
	,CASE WHEN #breakout.vacay <> 0 THEN 'V' ELSE '' END
	,CASE WHEN #breakout.sickpay <> 0 THEN 'S' ELSE '' END 
	,CASE WHEN #breakout.holiday <> 0 THEN 'H' ELSE '' END 
	,CASE WHEN #breakout.bonus <> 0 THEN 'B' ELSE '' END 
	,CASE WHEN #breakout.sevpay <> 0 THEN 'E' ELSE '' END 
	,CASE WHEN #deductions.pended <> 0 THEN 'P' ELSE '' END 
	,CASE WHEN #breakout.commpay <> 0 THEN 'C' ELSE '' END 
	,CASE WHEN #breakout.tippay <> 0 THEN 'T' ELSE '' END 
	,CASE WHEN #breakout.miscpay <> 0 THEN 'M' ELSE '' END 
ORDER BY 
	#gross.eor_employee_id
	,paydate
	,enddate
	;

-----TEXT OUTPUT--------

INSERT INTO #t_out (record_type, sort_order, data)
SELECT '000header', '00000000000', @header_out;


INSERT INTO #t_out (record_type, sort_order, data)
SELECT 
	'220EMPLPAYDTL',
	CONCAT(ISNULL(ssn, SPACE(9)), SPACE(1), paydate, SPACE(1), enddate, SPACE(1), work_state),
	CONCAT(
	CONVERT(CHAR(15),'220EMPLPAYDTL') 
	,RIGHT('           ' + CASE WHEN @P_EOR_ID = 1 THEN '17679' ELSE '17697' END ,16) 
	,CONVERT(CHAR(11),ssn) 
	,CONVERT(CHAR(64),'') 
	,CONVERT(CHAR(12),verdiv) 
	,CONVERT(CHAR(2),payfreq) 
	,RIGHT('     ' + eor.fed_id,15) 
	,CONVERT(CHAR(15),suinum) 
	,CONVERT(CHAR(2),work_state) 
	,CONVERT(CHAR(20),wrkloccd) 
	,CONVERT(CHAR(2),'US')
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(8),enddate) 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(8),paydate) 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(1),'A') 
	,CONVERT(CHAR(11),gross_A) 
	,CONVERT(CHAR(11),netpay_A) 
	,CONVERT(CHAR(8),hours_A) 			
	,CONVERT(CHAR(4),'C948') 
	,CONVERT(CHAR(1),paytype_R) 
	,CASE
		WHEN gross_R = 0
		THEN CONVERT(CHAR(11),'')
		ELSE CONVERT(CHAR(11),gross_R) 
		END
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(1),paytype_O) 
	,CASE
		WHEN gross_O = 0
		THEN CONVERT(CHAR(11),'')
		ELSE CONVERT(CHAR(11),gross_O) 
		END 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(1),paytype_V) 
	,CASE
		WHEN gross_V = 0
		THEN CONVERT(CHAR(11),'')
		ELSE CONVERT(CHAR(11),gross_V) 
		END 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(1),paytype_S) 
	,CASE
		WHEN gross_S = 0
		THEN CONVERT(CHAR(11),'')
		ELSE CONVERT(CHAR(11),gross_S) 
		END 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(1),paytype_H) 
	,CASE
		WHEN gross_H = 0
		THEN CONVERT(CHAR(11),'')
		ELSE CONVERT(CHAR(11),gross_H) 
		END 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(1),paytype_B)
	,CASE
		WHEN gross_B = 0
		THEN CONVERT(CHAR(11),'')
		ELSE CONVERT(CHAR(11),gross_B) 
		END
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(1),paytype_E) 
	,CASE
		WHEN gross_E = 0
		THEN CONVERT(CHAR(11),'')
		ELSE CONVERT(CHAR(11),gross_E) 
		END 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(1),paytype_P) 
	,CASE
		WHEN gross_P = 0
		THEN CONVERT(CHAR(11),'')
		ELSE CONVERT(CHAR(11),gross_P) 
		END 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(1),'')
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(1),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(1),paytype_C) 
	,CASE
		WHEN gross_C = 0
		THEN CONVERT(CHAR(11),'')
		ELSE CONVERT(CHAR(11),gross_C) 
		END 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(1),paytype_T) 
	,CASE
		WHEN gross_T = 0
		THEN CONVERT(CHAR(11),'')
		ELSE CONVERT(CHAR(11),gross_T) 
		END 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(1),paytype_M) 
	,CASE
		WHEN gross_M = 0
		THEN CONVERT(CHAR(11),'')
		ELSE CONVERT(CHAR(11),gross_M) 
		END 
	,CONVERT(CHAR(11),'') 
	,CONVERT(CHAR(8),'') 
	,CONVERT(CHAR(1),'') 
	,CONVERT(CHAR(1),'') 
	,CONVERT(CHAR(1),'') 
	,CONVERT(CHAR(1),'') 
	)
FROM #final220
JOIN CapsPay.aa_eor eor 
ON eor.eor_id = @P_Eor_Id
ORDER BY 
	SSN
	,paydate
	,enddate
	,work_state
;

INSERT INTO #t_out (record_type, sort_order, data)
SELECT '999footer', '9999999999', @footer_out;

SELECT data FROM #t_out ORDER by record_type, sort_order;


drop table #dwe;
DROP TABLE #gross;
DROP TABLE #net;
DROP TABLE #breakout;
DROP TABLE #deductions;
drop table #tmpmonth
DROP TABLE #hours;
DROP TABLE #final220;
DROP TABLE #t_out


END

