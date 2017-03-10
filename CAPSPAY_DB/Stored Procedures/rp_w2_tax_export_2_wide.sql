SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_w2_tax_export_2_wide] (@P_Eor_Id      VARCHAR(50) = 1,
                                                      @P_Client_Id   VARCHAR(50) = NULL,
                                                      @P_Project_Id  VARCHAR(50) = NULL,
                                                      @P_Ssn_From    VARCHAR(12) = NULL,
                                                      @P_Ssn_To      VARCHAR(12) = NULL,
                                                      @P_Year        CHAR(4) = NULL,
                                                      @P_Rpt_Fmt     VARCHAR(50) = 'PDF',
                                                      @P_User_Id     VARCHAR(50) = 707,
                                                      @P_Is_Reissued VARCHAR(10) = '1',
                                                      @P_Is_Static   VARCHAR(10) = '0'
--													  , @P_W2_Type  VARCHAR(10) = '0'
													)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	  /*
	  select * from capspay.pr_tax_type where is_deleted = 0 and description like '%puerto%';

	  SELECT a.state, ig.eor_id, ps.payee, sum(amount_calculated_on) taxable_wages, sum(amount) tax
	  FROM capspay.pr_invoice_group ig
	  JOIN capspay.ps_pay_sheet ps on ig.invoice_group_id = ps.invoice_group_id
		and ig.is_deleted = 0
		and ps.is_deleted = 0
		and year(ps.pay_date) = 2016
	    and ig.is_sent_to_accounting = 1
	  JOIN capspay.tc_timecard_header tch 
		ON ps.pay_sheet_id = tch.pay_sheet_id
		and tch.is_deleted = 0
	  JOIN capspay.ps_eor_tax tax
		on tch.timecard_header_id = tax.timecard_header_id
		and tax.is_deleted = 0
	  JOIN capspay.pr_tax_type tt 
		on tax.tax_type_id = tt.tax_type_id
		and tt.is_deleted = 0
	  JOIN capspay.eo_eor_employee ee
		on ee.eor_employee_id = ps.eor_employee_id
	    AND ee.is_deleted = 0
	  JOIN capspay.eo_eor_employee eem
		ON ee.eor_employee_master_id = eem.eor_employee_master_id
			and eem.is_deleted = 0
	  JOIN capspay.aa_employee_type et
		on ps.employee_type_id = et.employee_type_id
		and et.is_deleted = 0
	  JOIN capspay.eo_eor_employee_address a
		on ee.eor_employee_id = a.eor_employee_id
		and a.addr_type = 'P'
		and a.is_latest = 1
	  WHERE tt.tax_type_id = 9066
	   AND a.state = 'PR'
	   AND et.employee_type != 'CORP'
	   group by ps.ssn, ps.payee, a.state, ig.eor_id
	   order by eor_id, payee;

select * from [dbo].['2016_CAPS_PR_w2_output$']
select * from [dbo].['2016_PALLC_PR_w2_output$']

alter table [dbo].['2016_CAPS_PR_w2_output$'] add ssn varchar(15);
alter table [dbo].['2016_PALLC_PR_w2_output$'] add ssn varchar(15);

alter table [dbo].['2016_CAPS_PR_w2_output$'] add control_number varchar(25);
alter table [dbo].['2016_PALLC_PR_w2_output$'] add control_number varchar(25);

alter table [dbo].['2016_CAPS_PR_w2_output$'] add access_code varchar(25);
alter table [dbo].['2016_PALLC_PR_w2_output$'] add access_code varchar(25);

alter table [dbo].['2016_CAPS_PR_w2_output$'] add access_code varchar(25);
alter table [dbo].['2016_PALLC_PR_w2_output$'] add access_code varchar(25);

alter table [dbo].['2016_CAPS_PR_w2_output$'] add eor varchar(25);
alter table [dbo].['2016_PALLC_PR_w2_output$'] add eor varchar(25);

update [dbo].['2016_CAPS_PR_w2_output$'] set ssn = LTRIM(Str(tin, 25, 0))
update [dbo].['2016_PALLC_PR_w2_output$']  set ssn = LTRIM(Str(tin, 25, 0))

update [dbo].['2016_CAPS_PR_w2_output$'] set access_code = 'AP581'
update [dbo].['2016_PALLC_PR_w2_output$']  set access_code = '9P996'


update [dbo].['2016_CAPS_PR_w2_output$'] set eor = 'CAPS'
update [dbo].['2016_PALLC_PR_w2_output$']  set eor = 'PALLC'


USE [Caps_Pay_Payroll_W2]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[w2_puerto_rico](
	[Tin] [float] NULL,
	[TinType] [float] NULL,
	[Payee] [nvarchar](255) NULL,
	[Addr] [nvarchar](255) NULL,
	[Addr2] [nvarchar](255) NULL,
	[City] [nvarchar](255) NULL,
	[State] [nvarchar](255) NULL,
	[Zip] [float] NULL,
	[Account] [nvarchar](255) NULL,
	[Stat] [nvarchar](255) NULL,
	[PPlan] [nvarchar](255) NULL,
	[AllocTip] [nvarchar](255) NULL,
	[FedTax] [float] NULL,
	[Wages] [float] NULL,
	[SSTax] [float] NULL,
	[SSWage] [float] NULL,
	[SSTip] [nvarchar](255) NULL,
	[MediWage] [float] NULL,
	[MediTax] [float] NULL,
	[NQP457] [nvarchar](255) NULL,
	[NQPNon457] [nvarchar](255) NULL,
	[DCB] [nvarchar](255) NULL,
	[BoxCode1] [nvarchar](255) NULL,
	[BoxAmt1] [nvarchar](255) NULL,
	[BoxCode2] [nvarchar](255) NULL,
	[BoxAmt2] [nvarchar](255) NULL,
	[BoxCode3] [nvarchar](255) NULL,
	[BoxAmt3] [nvarchar](255) NULL,
	[BoxCode4] [nvarchar](255) NULL,
	[BoxAmt4] [nvarchar](255) NULL,
	[OtherCode1] [nvarchar](255) NULL,
	[OtherAmt1] [float] NULL,
	[OtherCode2] [nvarchar](255) NULL,
	[OtherAmt2] [nvarchar](255) NULL,
	[OtherCode3] [nvarchar](255) NULL,
	[OtherAmt3] [nvarchar](255) NULL,
	[St1] [nvarchar](255) NULL,
	[StWage1] [float] NULL,
	[StTax1] [float] NULL,
	[St2] [nvarchar](255) NULL,
	[StWage2] [nvarchar](255) NULL,
	[StTax2] [nvarchar](255) NULL,
	[Loc1] [nvarchar](255) NULL,
	[LocWage1] [nvarchar](255) NULL,
	[LocTax1] [nvarchar](255) NULL,
	[Loc2] [nvarchar](255) NULL,
	[LocWage2] [nvarchar](255) NULL,
	[LocTax2] [nvarchar](255) NULL,
	[SickPay] [nvarchar](255) NULL,
	[OtherCode4] [nvarchar](255) NULL,
	[OtherAmt4] [nvarchar](255) NULL,
	[ssn] [varchar](15) NULL,
	[control_number] [varchar](25) NULL,
	[access_code] [varchar](25) NULL,
	[eor] [varchar](25) NULL
) ON [PRIMARY]


insert into dbo.w2_puerto_rico select * from [dbo].['2016_CAPS_PR_w2_output$']
insert into dbo.w2_puerto_rico select * from [dbo].['2016_pallc_PR_w2_output$']

select * from w2_puerto_rico;
update w2_puerto_rico set stwage1 = isnull(stwage1, 0);
update w2_puerto_rico set sttax1 = isnull(sttax1, 0);
update w2_puerto_rico set fedtax = isnull(fedtax, 0);
update w2_puerto_rico set wages = isnull(wages, 0);
update w2_puerto_rico set sstax = isnull(sstax, 0);
update w2_puerto_rico set sswage = isnull(sswage, 0);
update w2_puerto_rico set meditax = isnull(meditax, 0);
update w2_puerto_rico set mediwage = isnull(mediwage, 0);

INSERT INTO [dbo].['2016_CAPS_PR_w2_output$']

           ([Tin]
           ,[TinType]
           ,[Payee]
           ,[Addr]
           ,[Addr2]
           ,[City]
           ,[State]
           ,[Zip]
           ,[Account]
           ,[Stat]
           ,[PPlan]
           ,[AllocTip]
           ,[FedTax]
           ,[Wages]
           ,[SSTax]
           ,[SSWage]
           ,[SSTip]
           ,[MediWage]
           ,[MediTax]
           ,[NQP457]
           ,[NQPNon457]
           ,[DCB]
           ,[BoxCode1]
           ,[BoxAmt1]
           ,[BoxCode2]
           ,[BoxAmt2]
           ,[BoxCode3]
           ,[BoxAmt3]
           ,[BoxCode4]
           ,[BoxAmt4]
           ,[OtherCode1]
           ,[OtherAmt1]
           ,[OtherCode2]
           ,[OtherAmt2]
           ,[OtherCode3]
           ,[OtherAmt3]
           ,[St1]
           ,[StWage1]
           ,[StTax1]
           ,[St2]
           ,[StWage2]
           ,[StTax2]
           ,[Loc1]
           ,[LocWage1]
           ,[LocTax1]
           ,[Loc2]
           ,[LocWage2]
           ,[LocTax2]
           ,[SickPay]
           ,[OtherCode4]
           ,[OtherAmt4]
           ,[ssn]
           ,[control_number]
           ,[access_code]
           ,[eor])
     VALUES
           (<Tin, float,>
           ,<TinType, float,>
           ,<Payee, nvarchar(255),>
           ,<Addr, nvarchar(255),>
           ,<Addr2, nvarchar(255),>
           ,<City, nvarchar(255),>
           ,<State, nvarchar(255),>
           ,<Zip, float,>
           ,<Account, nvarchar(255),>
           ,<Stat, nvarchar(255),>
           ,<PPlan, nvarchar(255),>
           ,<AllocTip, nvarchar(255),>
           ,<FedTax, float,>
           ,<Wages, float,>
           ,<SSTax, float,>
           ,<SSWage, float,>
           ,<SSTip, nvarchar(255),>
           ,<MediWage, float,>
           ,<MediTax, float,>
           ,<NQP457, nvarchar(255),>
           ,<NQPNon457, nvarchar(255),>
           ,<DCB, nvarchar(255),>
           ,<BoxCode1, nvarchar(255),>
           ,<BoxAmt1, nvarchar(255),>
           ,<BoxCode2, nvarchar(255),>
           ,<BoxAmt2, nvarchar(255),>
           ,<BoxCode3, nvarchar(255),>
           ,<BoxAmt3, nvarchar(255),>
           ,<BoxCode4, nvarchar(255),>
           ,<BoxAmt4, nvarchar(255),>
           ,<OtherCode1, nvarchar(255),>
           ,<OtherAmt1, float,>
           ,<OtherCode2, nvarchar(255),>
           ,<OtherAmt2, nvarchar(255),>
           ,<OtherCode3, nvarchar(255),>
           ,<OtherAmt3, nvarchar(255),>
           ,<St1, nvarchar(255),>
           ,<StWage1, float,>
           ,<StTax1, float,>
           ,<St2, nvarchar(255),>
           ,<StWage2, nvarchar(255),>
           ,<StTax2, nvarchar(255),>
           ,<Loc1, nvarchar(255),>
           ,<LocWage1, nvarchar(255),>
           ,<LocTax1, nvarchar(255),>
           ,<Loc2, nvarchar(255),>
           ,<LocWage2, nvarchar(255),>
           ,<LocTax2, nvarchar(255),>
           ,<SickPay, nvarchar(255),>
           ,<OtherCode4, nvarchar(255),>
           ,<OtherAmt4, nvarchar(255),>
           ,<ssn, varchar(15),>
           ,<control_number, varchar(25),>
           ,<access_code, varchar(25),>
           ,<eor, varchar(25),>)
GO





select * from [dbo].['2016_CAPS_PR_w2_output$'] 
select * from [dbo].['2016_PALLC_PR_w2_output$']

select * from [dbo].[W2PR$]
select * from [dbo].[W2PRC$]


update [dbo].['2016_CAPS_PR_w2_output$'] 
set [dbo].['2016_CAPS_PR_w2_output$'].control_number = t2.control_number
from [dbo].['2016_CAPS_PR_w2_output$']
JOIN [dbo].[W2PR$] t2
on [dbo].['2016_CAPS_PR_w2_output$'].ssn = t2.ssn


update [dbo].['2016_PALLC_PR_w2_output$'] 
set [dbo].['2016_PALLC_PR_w2_output$'].control_number = t2.control_number
from [dbo].['2016_PALLC_PR_w2_output$']
JOIN [dbo].[W2PR$] t2
on [dbo].['2016_PALLC_PR_w2_output$'].ssn = t2.ssn

update [dbo].['2016_PALLC_PR_w2_output$']  set access_code = '9P996'




update [dbo].[W2PR$] set ssn = replace(ssn, '-', '');
update [dbo].[W2PRC$] set f4 = replace(f4, '-', '');


	  

	  1 values: 
		0 = everything (Federal, State, Local);
		1 = Federal wages only;
		2 = Federal and State wages - no locals;
		3 = State wages only, no Federal;
		4 = State and Local wages only, no Federal;
		5 = Local wages only, no State, no Federal;

SELECT * FROM capspay.pr_tax_type tt
WHERE tt.mastertax_code in (
'KYLOU',
'LOU SCHOOL',
'KYLEX',
'KYLEX School',
'MIDET',
'MIGR',
'MOKNC',
'MOSTL',
'OHAKR',
'OHCAN',
'OHCIN',
'OHCLE',
'OHCOL',
'OHDAY',
'OHTOL',
'OH WEST',
'PAACT32',
'PALST 027451',
'PALST 460302',
'PAPHL')
AND tt.is_deleted = 0
AND tt.is_local=1
and tt.is_employer = 0





548-62-1040 -- PAI multi-state (18 states), high wage earner with box 12 401k, NY wages, non-tax states of FL, TN
012-52-2961 -- pai foreign wages, multi-state (8 states) and wages in non-tax states of AZ, NV, SD, TX; foreign wages add to home state of CA
265-73-5396 -- caps all florida non-tax wages, no state income taxes
016-60-3849


DECLARE @RC int
DECLARE @P_Eor_Id varchar(50) = '1'
DECLARE @P_Client_Id varchar(50) 
DECLARE @P_Project_Id varchar(50) 
-- DECLARE @P_Ssn_From varchar(12) = '595124480'
-- DECLARE @P_Ssn_To varchar(12) = '595124480'

DECLARE @P_Ssn_From varchar(12) = '272887859'
DECLARE @P_Ssn_To varchar(12) = '272887859'

DECLARE @P_Year char(4) = '2016'
DECLARE @P_Rpt_Fmt varchar(50) = 'TXT'
DECLARE @P_User_Id varchar(50)  = '707'
DECLARE @P_Is_Reissued varchar(10) = '1'
DECLARE @P_Is_Static varchar(10) = '0'
DECLARE @P_W2_Type varchar(10) = '0'

EXECUTE @RC = [CapsPay].[rp_w2_tax_export_2_wide] 
   @P_Eor_Id
  ,@P_Client_Id
  ,@P_Project_Id
  ,@P_Ssn_From
  ,@P_Ssn_To
  ,@P_Year
  ,@P_Rpt_Fmt
  ,@P_User_Id
  ,@P_Is_Reissued
  ,@P_Is_Static


	  */
      DECLARE
        @Ppaydate_From DATETIME = '2016-01-01 00:00:00',
        @Ppaydate_To   DATETIME = '2016-12-31 23:59:59';

		IF @P_Year IS NOT NULL
		BEGIN
			SET @pPayDate_From = CONCAT(@P_Year,'-', '01', '-', '01 00:00:00');
			SET @pPayDate_To = CONCAT(@P_Year,'-', '12', '-', '31 23:59:59')
		END

      DECLARE
        @Ee_Record_Number INT,
        @Record_Number    INT,
        @Is_First_State   SMALLINT,
        @Is_Second_State  SMALLINT,
        @Box15_State_1    VARCHAR(15),
        @Box15_State_Id_1 VARCHAR(25),
        @Er_Sui_Id_1      VARCHAR(25),
        @Box16_1          DECIMAL(16, 2),
        @Box17_1          DECIMAL(16, 2);
      DECLARE
        @Ideor_Employee        INT,
        @Box18_1               DECIMAL(16, 2),
        @Box19_1               DECIMAL(16, 2),
        @Box20_1               VARCHAR(20),
        @State_Record_Number_2 INT;
      DECLARE
        @L_Ee_Record_Number INT,
        @L_Record_Number    INT,
        @L_Is_First_State   SMALLINT,
        @L_Is_Second_State  SMALLINT,
        @L_Box15_State_1    VARCHAR(15),
        @L_Box15_State_Id_1 VARCHAR(25),
        @L_Er_Sui_Id_1      VARCHAR(25),
        @L_Box16_1          DECIMAL(16, 2),
        @L_Box17_1          DECIMAL(16, 2);
      DECLARE
        @L_Ideor_Employee        INT,
        @L_Box18_1               DECIMAL(16, 2),
        @L_Box19_1               DECIMAL(16, 2),
        @L_Box20_1               VARCHAR(20),
        @L_State_Record_Number_2 INT;
      DECLARE @Sql NVARCHAR(MAX)



      IF OBJECT_ID('tempdb..#tmp_la_sit') IS NOT NULL
        DROP TABLE #tmp_ee_taxes;

      IF OBJECT_ID('tempdb..#tmp_la_sit_exclude') IS NOT NULL
        DROP TABLE #tmp_ee_taxes;


      IF OBJECT_ID('tempdb..#tmp_ee_taxes') IS NOT NULL
        DROP TABLE #tmp_ee_taxes;

      IF OBJECT_ID('tempdb..#tmp_deductions') IS NOT NULL
        DROP TABLE #tmp_deductions;

      IF OBJECT_ID('tempdb..#tmp_garnishments') IS NOT NULL
        DROP TABLE #tmp_garnishments;

      IF OBJECT_ID('tempdb..#tmp_mtf') IS NOT NULL
        DROP TABLE #tmp_mtf;

      IF OBJECT_ID('tempdb..#tmp_all_keys') IS NOT NULL
        DROP TABLE #tmp_all_keys;

      CREATE TABLE #tmp_all_keys
        (
           ideor          INT,
           idpay_sheet    INT,
           idclient       INT,
           idproject      INT,
           ideor_employee INT,
           ssn            VARCHAR(12),
           tax_year       INT
        );

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      IF OBJECT_ID('tempdb..#tmp_eor_employee_id') IS NOT NULL
        DROP TABLE #tmp_eor_employee_id;

      CREATE TABLE #tmp_eor_employee_id
        (
           ideor_employee INT
        );

      IF OBJECT_ID('tempdb..#tmp_pay_sheet_id') IS NOT NULL
        DROP TABLE #tmp_pay_sheet_id;

      CREATE TABLE #tmp_pay_sheet_id
        (
           idpay_sheet INT
        );

      IF OBJECT_ID('tempdb..#tmp_gross_wages') IS NOT NULL
        DROP TABLE #tmp_gross_wages;

      IF OBJECT_ID('tempdb..#tmp_w2_raw') IS NOT NULL
        DROP TABLE #tmp_w2_raw;

      IF OBJECT_ID('tempdb..#tmp_ee_taxes') IS NOT NULL
        DROP TABLE #tmp_ee_taxes;

      IF OBJECT_ID('tempdb..#tmp_w2_federal') IS NOT NULL
        DROP TABLE #tmp_w2_federal;

      IF OBJECT_ID('tempdb..#tmp_w2_state') IS NOT NULL
        DROP TABLE #tmp_w2_state;

      IF OBJECT_ID('tempdb..#tmp_w2_sdi') IS NOT NULL
        DROP TABLE #tmp_w2_sdi;

      IF OBJECT_ID('tempdb..#tmp_w2_local') IS NOT NULL
        DROP TABLE #tmp_w2_local;

      IF OBJECT_ID('tempdb..#tmp_w2_final') IS NOT NULL
        DROP TABLE #tmp_w2_final;

      IF OBJECT_ID('tempdb..#tmpPayrollCompanyInfo') IS NOT NULL
        DROP TABLE #tmppayrollcompanyinfo;

      IF OBJECT_ID('tempdb..#tmpPayrollOfficeInfo') IS NOT NULL
        DROP TABLE #tmppayrollofficeinfo;

      IF OBJECT_ID('tempdb..#tmp_ee_resident_address') IS NOT NULL
        DROP TABLE #tmp_ee_resident_address;

      IF OBJECT_ID('tempdb..#tmp_ee_address') IS NOT NULL
        DROP TABLE #tmp_ee_address;

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmpKeys2') IS NOT NULL
        DROP TABLE #tmpkeys2;

      IF OBJECT_ID('tempdb..#tmpKeys3') IS NOT NULL
        DROP TABLE #tmpkeys3;

      IF OBJECT_ID('tempdb..#tmp_box14_items') IS NOT NULL
        DROP TABLE #tmp_box14_items;

      IF OBJECT_ID('tempdb..#tmp_box12_items') IS NOT NULL
        DROP TABLE #tmp_box12_items;

      IF OBJECT_ID('tempdb..#tmp_box10_items') IS NOT NULL
        DROP TABLE #tmp_box10_items;

      IF OBJECT_ID('tempdb..#tmp_ee_mail_address') IS NOT NULL
        DROP TABLE #tmp_ee_mail_address;

      IF OBJECT_ID('tempdb..#tmp_nqdc_wages') IS NOT NULL
        DROP TABLE #tmp_nqdc_wages;

      IF OBJECT_ID('tempdb..#tmpKeysSSN') IS NOT NULL
        DROP TABLE #tmpkeysssn;

      IF OBJECT_ID('tempdb..#tmp_client_project_list') IS NOT NULL
        DROP TABLE #tmp_client_project_list;

      IF OBJECT_ID('tempdb..#w2_export_static') IS NOT NULL
        DROP TABLE #w2_export_static;

      IF OBJECT_ID('tempdb..#w2_export_static_final') IS NOT NULL
        DROP TABLE #w2_export_static_final;

      IF OBJECT_ID('tempdb..#sick_pay_adjustments') IS NOT NULL
        DROP TABLE #sick_pay_adjustments;

      IF OBJECT_ID('tempdb..#california_work_dates') IS NOT NULL
        DROP TABLE #california_work_dates;

      IF OBJECT_ID('tempdb..#any_work_dates') IS NOT NULL
        DROP TABLE #any_work_dates;

      IF OBJECT_ID('tempdb..#tmp_w2_final') IS NOT NULL
        DROP TABLE #tmp_w2_final;

      CREATE TABLE #tmp_client_project_list
        (
           idclient  INT,
           idproject INT
        );

      INSERT INTO #tmp_client_project_list
                  (idclient,
                   idproject)
      SELECT     DISTINCT
                 cp.client_id AS idClient,
                 cp.project_id AS idProject
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
      INNER JOIN Capspay.Cl_Project cp ON pb.project_id = cp.project_id
                                          AND cp.is_deleted = 0
      INNER JOIN Capspay.Cl_Client c ON cp.client_id = c.client_id
                                        AND c.is_deleted = 0
      WHERE      ig.is_sent_to_accounting = 1
                 AND ig.is_finalized = 1
                 -- AND YEAR(ig.pay_date) = @P_Year
				 AND ig.pay_date BETWEEN @Ppaydate_From AND @Ppaydate_to
                 AND (@P_Client_Id IS NULL
                       OR (c.client_id IN (SELECT *
                                           FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (cp.project_id IN (SELECT *
                                             FROM   #tmp_project_id)))

      INSERT INTO #tmp_all_keys
                  (ideor,
                   idpay_sheet,
                   idclient,
                   idproject,
                   ideor_employee,
                   ssn,
                   tax_year)
      SELECT     DISTINCT
                 ig.eor_id,
                 ps.pay_sheet_id,
                 CONVERT(INT, 0) AS idClient,
                 CONVERT(INT, 0) AS idProject,
                 ee.eor_employee_id,
                 emp_master.ssn,
                 YEAR(ps.pay_date) AS tax_year
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch ba ON ba.invoice_id = inv.invoice_id
                                        AND ba.is_deleted = 0
                                        AND ig.is_deleted = 0
                                        AND ig.eor_id = @P_Eor_Id
                                        AND ig.is_sent_to_accounting = 1
                                        AND ig.is_finalized = 1
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.invoice_group_id = ig.invoice_group_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee ee ON ps.eor_employee_id = ee.eor_employee_id
                                               AND ee.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                              AND emp_master.is_deleted = 0
      INNER JOIN Capspay.Aa_Employee_Type et ON et.employee_type_id = ps.employee_type_id
                                                AND et.is_deleted = 0
		INNER JOIN Capspay.Cl_Project proj ON ba.project_id = proj.project_id
											AND proj.is_deleted = 0
		INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
											AND cli.is_deleted = 0
      WHERE      ig.eor_id = @P_Eor_Id
                 AND ig.is_finalized = 1
                 AND ig.is_sent_to_accounting = 1
                 AND YEAR(ps.pay_date) = @P_Year
				 -- AND ps.pay_date BETWEEN @Ppaydate_From AND @Ppaydate_to
                 AND ig.eor_id = @P_Eor_Id
                 AND et.employee_type NOT LIKE '%CORP%'
                 AND ((@P_Ssn_From IS NULL
                       OR (emp_master.ssn BETWEEN @P_Ssn_From AND @P_Ssn_To))
                AND (@P_Client_Id IS NULL
                    OR (cli.client_id IN (SELECT *
                                            FROM   #tmp_client_id)))
                AND (@P_Project_Id IS NULL
                    OR (Proj.project_id IN (SELECT *
                                            FROM   #tmp_project_id)))

				 -- OR (ee.eor_employee_id in (select ideor_employee from dbo.w2_external_reporting_item where pay_date = '2016-12-31')))
				 -- or (emp_master.ssn in ('435028981', '464960243', '434153312', '478042710', '663673430', '032548540', '439337658', '434390697', '257278289', '612336885', '561750867', '070920564', '453940871', '438451976'))
				  -- or (emp_master.ssn in ('430693038', '639287736', '556951879', '569735605', '024589671', '486572742'))
				  -- or (emp_master.ssn in ('225237659', '558792566', '497801693','430693038', '639287736', '556951879', '569735605', '024589671', '486572742', '626191416', '548939220', '430693038', '412451394', '489640073', '517212228', '249501960', '556951879', '603907617', '342809854', '277566759', '156668175', '620109754', '366709123'))
				  -- or (emp_master.ssn in ('397780854', '404080279', '417370996', '434473942')				  )
/*				  or (emp_master.ssn in ('230312773',
'299498453',
'366820449',
'434064132',
'458851563',
'470041011',
'556395385',
'563457106',
'567836469',
'572273563',
'592662581',
'599283015',
'602202210',
'606713511',
'607649865',
'612988746',
'620072674',
'628097362',
'039404782',
'050523078',
'197463019',
'218689282',
'360761785',
'381743150',
'462939004',
'624013457',
'876098600',
'376482940',
'425135681',
'425339936',
'433597179',
'433985532',
'436579735',
'584756018',
'597014319',
'599286488',
'039566238',
'060642681', --
'218158979',
'582893446',
'573082749',
'620308432',
'604422661',
'620722035',
'565391768',
'592916471',
'521313828',
'607056865',
'275804629',
'619090909',
'618097895',
'523556290',
'062960862',
'411674025',
'056584777',
'621349404',
'012667643',
'548471231',
'426455400',
'415595476',
'614106510',
'052828846',
'623356259',
'611682438',
'524530846',
'032462465',
'279683155',
'524871771',
'305987961',
'314688685',
'350741444',
'058581863',
'590328089',
'231351385',
'280904976',
'252551451',
'518945724',
'559172838',
'009685181',
'608242514',
'246259253',
'090700149',
'488886140',
'467870544',
'106549347',
'319404129',
'556736759',
'246885510',
'569270010',
'273807230',
'400459029',
'526695404',
'310849079',
'223374652',
'250337851',
'122622973',
'594625012',
'266830161',
'436674633',
'429679403',
'545179009',
'409875522',
'483040526',
'186644248',
'048765827',
'313880430',
'553805618',
'641161065',
'098603692',
'325424976',
'583271085',
'598203935',
'813039180',
'134467536',
'138844598',
'541061378',
'568115584',
'485156215',
'550730417',
'114564669',
'614072911',
'389749355',
'612030768',
'139247904',
'126580697',
'469197864',
'545721236',
'074561473',
'614929082',
'598483603',
'583471663',
'309081361',
'310982084',
'313084430',
'163601261',
'598364107',
'590670302',
'671148058',
'671147514',
'594967519',
'433833538',
'107804933',
'147621052',
'301605374',
'589941694',
'107804957'
)
)
*/
				  )
				 GROUP      BY
        ig.eor_id,
        ps.pay_sheet_id,
        ee.eor_employee_id,
        emp_master.ssn,
        YEAR(ps.pay_date);

      SELECT DISTINCT
             ideor,
             ideor_employee,
             ssn
      INTO   #tmpkeys
      FROM   #tmp_all_keys;

      SELECT DISTINCT
             ideor_employee
      INTO   #tmpkeys2
      FROM   #tmp_all_keys;

      SELECT DISTINCT
             ideor_employee
      INTO   #tmpkeys3
      FROM   #tmp_all_keys;

      CREATE INDEX Idx_idpay_sheet
        ON #tmp_all_keys (idpay_sheet);

      CREATE INDEX Idx_ideor_employee
        ON #tmp_all_keys (ideor_employee);

      INSERT INTO #tmp_eor_employee_id
                  (ideor_employee)
      SELECT DISTINCT
             ideor_employee
      FROM   #tmp_all_keys;

      INSERT INTO #tmp_pay_sheet_id
                  (idpay_sheet)
      SELECT DISTINCT
             idpay_sheet
      FROM   #tmp_all_keys;

      CREATE INDEX Idx_idpay_sheet
        ON #tmp_pay_sheet_id (idpay_sheet);

      CREATE INDEX Idx_ideor_employee
        ON #tmp_eor_employee_id (ideor_employee);

      IF ISNULL(@P_Is_Static, '1') = '1'
         AND ISNULL(@P_Year, '2014') = '2014'
        BEGIN
            SELECT w.ideor,
                   w.ideor_employee,
                   w.cssn AS ssn,
                   w.first_name,
                   w.last_name,
                   w.cinitial,
                   w.ee_address_1,
                   w.ee_address_2,
                   w.ee_city,
                   w.ee_state,
                   w.ee_zip,
                   w.ee_country,
                   w.ee_phone,
                   w.ee_address_1 AS mail_address_1,
                   w.ee_address_2 AS mail_address_2,
                   w.ee_city AS mail_city,
                   w.ee_state AS mail_state,
                   w.ee_zip AS mail_zip,
                   w.ee_country AS mail_country,
                   w.ee_phone AS mail_phone,
                   w.cfedid AS fed_id,
                   w.cstateid AS state_id,
                   w.er_sui_id AS er_sui_id,
                   w.er_legal_name,
                   w.er_corp_name,
                   w.er_dba_name,
                   w.er_address_1,
                   w.er_address_2,
                   w.er_city,
                   w.er_state,
                   w.er_zip,
                   w.er_country,
                   w.er_office_id,
                   w.er_office_address_1,
                   w.er_office_address_2,
                   w.er_office_city,
                   w.er_office_state,
                   w.er_office_zip,
                   w.er_office_country,
                   w.er_office_phone,
                   w.er_office_fax,
                   w.ccontname AS contact_name,
                   w.ccontemail AS contact_e_mail,
                   w.nfwtgr AS box1,
                   w.nfwt AS box2,
                   w.nficagr AS box3,
                   w.nfica AS box4,
                   w.nmedigr AS box5,
                   w.nmedi AS box6,
                   w.nficatips AS box7,
                   w.nalloctips AS box8,
                   w.neic AS box9,
                   w.ndepcare AS box10,
                   w.nnqplans AS box11,
                   w.ccode1 AS box12a_code,
                   w.ncode1 AS box12a_amount,
                   w.ccode2 AS box12b_code,
                   w.ncode2 AS box12b_amount,
                   w.ccode3 AS box12c_code,
                   w.ncode3 AS box12c_amount,
                   w.ccode4 AS box12d_code,
                   w.ncode4 AS box12d_amount,
                   SPACE(10) AS box12e_code,
                   CONVERT(DECIMAL(34, 2), 0.00) AS box12e_amount,
                   SPACE(3) AS box13,
                   CASE
                     WHEN w.nsdi <> 0 THEN
                       CONCAT(w.ctaxstate, CASE
                                             WHEN w.ctaxstate = 'WA' THEN
                                               'II'
                                             ELSE
                                               'SDI'
                                           END)
                     ELSE
                       SPACE(15)
                   END AS box14a_code,
                   w.nsdi AS box14a_amount,
                   w.cstaxcd1 AS box14b_code,
                   w.nstax1 AS box14b_amount,
                   w.cstaxcd2 AS box14c_code,
                   w.nstax2 AS box14c_amount,
                   w.cstaxcd3 AS box14d_code,
                   w.nstax3 AS box14d_amount,
                   w.box14_1_code AS box14e_code,
                   w.box14_1_amount AS box14e_amount,
                   CASE
                     WHEN w.nsdi2 <> 0 THEN
                       CONCAT(w.ctaxstate2, CASE
                                              WHEN w.ctaxstate2 = 'WA' THEN
                                                'II'
                                              ELSE
                                                'SDI'
                                            END)
                     ELSE
                       SPACE(15)
                   END AS box14f_code,
                   w.nsdi2 AS box14f_amount,
                   w.cstaxcd3 AS box14g_code,
                   CONVERT(DECIMAL(16, 2), 0.00) AS box14g_amount,
                   w.cstaxcd3 AS box14h_code,
                   CONVERT(DECIMAL(16, 2), 0.00) AS box14h_amount,
                   w.ctaxstate AS box15_state_1,
                   w.cstateid AS box15_state_id_1,
                   w.nswtgr AS box16_1,
                   w.nswt AS box17_1,
                   w.nlwtgr AS box18_1,
                   w.nlwt AS box19_1,
                   w.clocality AS box20_1,
                   w.ctaxstate2 AS box15_state_2,
                   w.cstateid2 AS box15_state_id_2,
                   w.nswtgr2 AS box16_2,
                   w.nswt2 AS box17_2,
                   w.nlwtgr2 AS box18_2,
                   w.nlwt2 AS box19_2,
                   w.clocality2 AS box20_2,
                   cw2year AS w2_year,
                   CONVERT(CHAR(1), @P_Is_Reissued) AS is_reissued,
                   CONVERT(CHAR(1), @P_Is_Static) AS is_static,
                   lpensplan AS is_retirement_plan,
                   lstatemp AS is_statutory_employee,
                   ltrdpart AS is_third_party_sick_pay,
                   w.is_first_state,
                   w.is_second_state,
                   w.ee_record_number,
                   w.state_index AS state_record_number,
                   CONVERT(DATETIME, NULL) AS first_worked,
                   CONVERT(DATETIME, NULL) AS first_worked_in_california
            INTO   #w2_export_static
            FROM   W2_Static w
            JOIN   #tmpkeys2 ON w.ideor_employee = #tmpkeys2.ideor_employee
                                AND w.cw2year = @P_Year
            ORDER  BY
              w.cssn,
              w.last_name,
              w.first_name,
              w.ctaxstate,
              w.ee_record_number;

            UPDATE #w2_export_static
            SET    is_reissued = @P_Is_Reissued;

            SELECT *
            FROM   #w2_export_static
            ORDER  BY
              ssn,
              last_name,
              first_name,
              box15_state_1,
              ee_record_number;

            IF OBJECT_ID('tempdb..#w2_export_static') IS NOT NULL
              DROP TABLE #w2_export_static;
        END
      ELSE IF ISNULL(@P_Is_Static, '1') = '1'
         AND @P_Year != '2014'
        BEGIN
            SELECT w.[ideor],
                   w.[ideor_employee],
                   [ssn],
                   [first_name],
                   [last_name],
                   [cinitial],
                   [ee_address_1],
                   [ee_address_2],
                   [ee_city],
                   [ee_state],
                   [ee_zip],
                   [ee_country],
                   [ee_phone],
                   [mail_address_1],
                   [mail_address_2],
                   [mail_city],
                   [mail_state],
                   [mail_zip],
                   [mail_country],
                   [mail_phone],
                   [fed_id],
                   [er_corp_name],
                   [er_legal_name],
                   [er_dba_name],
                   [er_address_1],
                   [er_address_2],
                   [er_city],
                   [er_state],
                   [er_zip],
                   [er_country],
                   [er_office_id],
                   [er_office_address_1],
                   [er_office_address_2],
                   [er_office_city],
                   [er_office_state],
                   [er_office_zip],
                   [er_office_country],
                   [er_office_phone],
                   [er_office_fax],
                   [contact_name],
                   [contact_e_mail],
                   [box1],
                   [box2],
                   [box3],
                   [box4],
                   [box5],
                   [box6],
                   [box7],
                   [box8],
                   [box9],
                   [box10],
                   [box11],
                   [box12a_code],
                   [box12a_amount],
                   [box12b_code],
                   [box12b_amount],
                   [box12c_code],
                   [box12c_amount],
                   [box12d_code],
                   [box12d_amount],
                   [box12e_code],
                   [box12e_amount],
                   [box13],
                   [box14a_code],
                   [box14a_amount],
                   [box14b_code],
                   [box14b_amount],
                   [box14c_code],
                   [box14c_amount],
                   [box14d_code],
                   [box14d_amount],
                   [box14e_code],
                   [box14e_amount],
                   [box14f_code],
                   [box14f_amount],
                   [box14g_code],
                   [box14g_amount],
                   [box14h_code],
                   [box14h_amount],
                   [box15_state_1],
                   [box15_state_id_1],
                   [box16_1],
                   [box17_1],
                   [box18_1],
                   [box19_1],
                   [box20_1],
                   [box15_state_2],
                   [box15_state_id_2],
                   [box16_2],
                   [box17_2],
                   [box18_2],
                   [box19_2],
                   [box20_2],
                   [w2_year],
                   [is_reissued],
                   [is_static],
                   [is_retirement_plan],
                   [is_statutory_employee],
                   [is_third_party_sick_pay],
                   [is_first_state],
                   [is_second_state],
                   [ee_record_number],
                   [state_record_number],
                   [first_worked],
                   [first_worked_in_california]
            INTO   #w2_export_static_final
            FROM   [dbo].[W2_Static_Data] w
            JOIN   #tmpkeys2 ON w.ideor_employee = #tmpkeys2.ideor_employee
                                AND w.w2_year = @P_Year
            ORDER  BY
              w.ssn,
              w.last_name,
              w.first_name,
              w.box15_state_id_1,
              w.ee_record_number;

            UPDATE #w2_export_static_final
            SET    is_reissued = @P_Is_Reissued;

            SELECT *
            FROM   #w2_export_static_final
            ORDER  BY
              ssn,
              last_name,
              first_name,
              box15_state_1,
              ee_record_number;

            IF OBJECT_ID('tempdb..#w2_export_static_final') IS NOT NULL
              DROP TABLE #w2_export_static_final;
        END
      ELSE
        BEGIN
            SELECT     ee.eor_employee_id AS ideor_employee,
                       emp_master.ssn,
                       YEAR(ps.pay_date) AS tax_year,
                       'GROSS WAGES     ' AS record_type,
                       pcg.work_state,
                       SUM(CASE
                             WHEN pcg.is_taxable = 1 THEN
                               pcg.g_gross
                             ELSE
                               0
                           END) AS taxable_gross_wages,
					  ISNULL(loc.country, 'US') AS country
            INTO       #tmp_gross_wages
            FROM       #tmp_all_keys k
            JOIN       Capspay.Ps_Pay_Sheet ps ON k.idpay_sheet = ps.pay_sheet_id
                                                  AND ps.is_deleted = 0
            JOIN       Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND tch.is_deleted = 0
            JOIN       Capspay.Tc_Timecard_Gross pcg ON tch.timecard_header_id = pcg.timecard_header_id
                                                        AND pcg.is_deleted = 0
            JOIN       Capspay.Eo_Eor_Employee ee ON ee.eor_employee_id = ps.eor_employee_id
                                                     AND ee.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0
			LEFT JOIN  Capspay.Su_Location loc ON pcg.location_id = loc.location_id
				AND loc.is_deleted = 0
            GROUP      BY
              pcg.work_state,
              ee.eor_employee_id,
              emp_master.ssn,
              YEAR(ps.pay_date),
			  ISNULL(loc.country, 'US') 

			  



 				select ps.pay_sheet_id, sum(tax.amount_calculated_on) federal_calculated_on
				into #federal_tax
			    FROM #tmp_all_keys k
				JOIN capspay.ps_pay_sheet ps
					on k.idpay_sheet = ps.pay_sheet_id
				JOIN capspay.tc_timecard_header tch
					ON ps.pay_sheet_id = tch.pay_sheet_id
					and tch.is_deleted = 0
					and ps.is_deleted = 0
				JOIN capspay.ps_eor_tax tax
					on tax.timecard_header_id = tch.timecard_header_id
					and tax.is_deleted = 0
				JOIN capspay.pr_tax_type tt
					on tax.tax_type_id = tt.tax_type_id
					and tt.is_deleted = 0
					and tt.is_fed = 1
					and tt.is_employer = 0
					and tt.description like '% Income Tax'
				JOIN capspay.aa_employee_type et on ps.employee_type_id = et.employee_type_id
					and et.is_deleted = 0
					and et.employee_type != 'CORP'
				group by ps.pay_sheet_id
			

				select ps.pay_sheet_id, sum(tax.amount_calculated_on) state_calculated_on
				into #state_tax
			    FROM #tmp_all_keys k
				JOIN capspay.ps_pay_sheet ps
					on k.idpay_sheet = ps.Pay_Sheet_Id
				JOIN capspay.tc_timecard_header tch
					ON ps.pay_sheet_id = tch.pay_sheet_id
					and tch.is_deleted = 0
					and ps.is_deleted = 0
				JOIN capspay.ps_eor_tax tax
					on tax.timecard_header_id = tch.timecard_header_id
					and tax.is_deleted = 0
				JOIN capspay.pr_tax_type tt
					on tax.tax_type_id = tt.tax_type_id
					and tt.is_deleted = 0
					and tt.is_state = 1
					and tt.is_employer = 0
					and tt.description like '% State Tax'
					-- and tt.state not in ('PR', 'VI')
				JOIN capspay.aa_employee_type et on ps.employee_type_id = et.employee_type_id
					and et.is_deleted = 0
					and et.employee_type != 'CORP'
				group by ps.pay_sheet_id


				select f.pay_sheet_id 
				into #tmp_fed_tax_list
				from #federal_tax f 
				left join #state_tax s on f.pay_sheet_id = s.pay_sheet_id
				where ISNULL(f.federal_calculated_on, 0) > ISNULL(s.state_calculated_on, 0)

				-- select * from #tmp_fed_tax_list

		  SELECT     k.Pay_Sheet_Id,
						ee.eor_employee_id AS ideor_employee,
                       emp_master.ssn,
                       YEAR(ps.pay_date) AS tax_year,
                       'FOREIGN GROSS WAGES     ' AS record_type,
                       pcg.work_state,
                       SUM(CASE
                             WHEN pcg.is_taxable = 1 THEN
                               pcg.g_gross
                             ELSE
                               0
                           END) AS taxable_gross_wages,
					  ISNULL(loc.country, 'US') AS country
            INTO       #tmp_foreign_gross_wages
            FROM       #tmp_fed_tax_list k
            JOIN       Capspay.Ps_Pay_Sheet ps ON k.pay_sheet_id = ps.pay_sheet_id
                                                  AND ps.is_deleted = 0
            JOIN       Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND tch.is_deleted = 0
            JOIN       Capspay.Tc_Timecard_Gross pcg ON tch.timecard_header_id = pcg.timecard_header_id
                                                        AND pcg.is_deleted = 0
            JOIN       Capspay.Eo_Eor_Employee ee ON ee.eor_employee_id = ps.eor_employee_id
                                                     AND ee.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0
			LEFT JOIN  Capspay.Su_Location loc ON pcg.location_id = loc.location_id
				AND loc.is_deleted = 0
			WHERE ISNULL(loc.country, 'US') != 'US'
            GROUP      BY
				k.Pay_Sheet_Id, 
              pcg.work_state,
              ee.eor_employee_id,
              emp_master.ssn,
              YEAR(ps.pay_date),
			  ISNULL(loc.country, 'US') 

			  SELECT ideor_employee, 
				SUM(taxable_gross_wages) foreign_gross_wages
			  INTO #tmp_foreign_taxable_wages
			  FROM #tmp_foreign_gross_wages
			  GROUP BY ideor_employee
			  

            SELECT     ee.eor_employee_id AS ideor_employee,
                       emp_master.ssn,
                       YEAR(ps.pay_date) AS tax_year,
                       'NQDC     ' AS record_type,
                       SUM(ISNULL(pcg.g_gross, 0)) AS nqdc_wages
            INTO       #tmp_nqdc_wages
            FROM       #tmp_all_keys k
            INNER JOIN Capspay.Ps_Pay_Sheet ps ON k.idpay_sheet = ps.pay_sheet_id
                                                  AND ps.is_deleted = 0
            INNER JOIN Capspay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND tch.is_deleted = 0
            INNER JOIN Capspay.Tc_Timecard_Gross pcg ON tch.timecard_header_id = pcg.timecard_header_id
                                                        AND pcg.is_deleted = 0
            INNER JOIN Capspay.Pr_Pay_Type pt ON pcg.pay_type_id = pt.pay_type_id
                                                 AND pt.is_deleted = 0
                                                 AND pt.pay_type = 'NQDC'
            INNER JOIN Capspay.Eo_Eor_Employee ee ON ee.eor_employee_id = ps.eor_employee_id
                                                     AND ee.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0
            GROUP      BY
              ee.eor_employee_id,
              emp_master.ssn,
              YEAR(ps.pay_date);


/* louisiana sit tax fit */

			SELECT tax_type_id, tax_type
			INTO #tmp_la_sit
			FROM capspay.pr_tax_type 
			WHERE is_deleted = 0
				AND state = 'LA'
				AND Mastertax_Code = 'LASIT'
				AND is_employer = 0;


            SELECT DISTINCT tax.ps_eor_tax_id
			INTO #tmp_la_sit_exclude
            FROM       #tmp_all_keys k
				join capspay.ps_pay_sheet ps  (NOLOCK)
					on k.idpay_sheet = ps.pay_sheet_id
				join capspay.tc_timecard_header tch (NOLOCK)
					ON tch.pay_sheet_id = ps.pay_sheet_id
					AND tch.is_deleted = 0
				join capspay.tc_timecard_deduction d (NOLOCK)
					on tch.timecard_header_id = d.timecard_header_id
					and d.is_deleted = 0
				JOIN capspay.pr_deduction_type dt (NOLOCK)
					ON d.deduction_type_id = dt.deduction_type_id
					and dt.is_deleted = 0 
					and dt.deduction_type = 'TAX-LOUISIANA-W2'
				JOIN capspay.ps_eor_tax tax (NOLOCK)
					ON tax.timecard_header_id = tch.timecard_header_id
						AND tax.is_deleted = 0
				JOIN #tmp_la_sit ON #tmp_la_sit.tax_type_id = tax.tax_type_id
					AND tax.amount = 0
					AND YEAR(ps.pay_date) = 2016;

select 
coalesce(ded.deduction_ssn, ssn) as deduction_ssn, 
coalesce(ded.deduction_payee, payee) as deduction_payee, 
coalesce(deduction_timecard_header_id, tax.timecard_header_id) as deduction_timecard_header_id,
coalesce(deduction_amount, 0) as deduction_amount,
coalesce(deduction_wages, tax.sit_wages) as deduction_wages,
coalesce(tax.Ssn, ded.deduction_ssn) as ssn,
coalesce(tax.Timecard_Header_Id, ded.deduction_timecard_header_id) timecard_header_id,
coalesce(tax.Description, 'Louisiana State Tax') as description,
coalesce(tax.Tax_Type, '22-000-0000-SIT-000') as tax_type,
coalesce(tax.sit_wages, deduction_wages) as sit_wages,
coalesce(tax.tax_amount, 0.00) as tax_amount
into #l6_wages
from
(
select ps.ssn as deduction_ssn, ps.payee as deduction_payee, tch.timecard_header_id as deduction_timecard_header_id, sum(d.amount) deduction_amount, sum(d.Amount_Calculated_On) deduction_wages
from capspay.pr_invoice_group ig (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_sent_to_accounting = 1
join 
capspay.tc_timecard_header tch (NOLOCK)
on ps.pay_sheet_id = tch.pay_sheet_id
and ps.is_deleted = 0
and tch.is_deleted = 0
and ps.pay_date between '2016-01-01' and '2016-12-31'
JOIN capspay.pa_batch ba (NOLOCK)
	ON ba.batch_id = tch.batch_id
		AND ba.is_deleted = 0
		AND ba.project_id IN (41883, 43757, 43832, 44401, 45010, 45512, 50181, 50182, 53327) AND ba.is_deleted = 0
JOIN capspay.tc_timecard_deduction d (NOLOCK)
	on tch.timecard_header_id = d.Timecard_Header_Id
		and d.is_deleted = 0
				JOIN capspay.pr_deduction_type dt (NOLOCK)
					ON d.deduction_type_id = dt.deduction_type_id
					and dt.is_deleted = 0 
					and dt.deduction_type = 'TAX-LOUISIANA-W2'
group by ps.ssn, ps.payee, tch.timecard_header_id, ps.check_number
) ded
full join		
(
select ps.ssn, ps.payee, tch.timecard_header_id, tt.description, tt.tax_type, sum(TAX.amount) tax_amount, sum(tax.Amount_Calculated_On) sit_wages
from capspay.pr_invoice_group ig  (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_sent_to_accounting = 1
join 
capspay.tc_timecard_header tch (NOLOCK)
on ps.pay_sheet_id = tch.pay_sheet_id
and ps.is_deleted = 0
and tch.is_deleted = 0
and ps.pay_date between '2016-01-01' and '2016-12-31'
JOIN capspay.pa_batch ba (NOLOCK)
	ON ba.batch_id = tch.batch_id
		AND ba.is_deleted = 0
		AND ba.project_id IN (41883, 43757, 43832, 44401, 45010, 45512, 50181, 50182, 53327) AND ba.is_deleted = 0
join capspay.ps_eor_tax tax (NOLOCK)
	on tax.Timecard_Header_Id=tch.Timecard_Header_Id
	and tax.is_deleted = 0
join capspay.pr_tax_type tt (NOLOCK)
	on tax.tax_type_id = tt.tax_type_id
		and tt.is_deleted = 0
		and tt.state='LA'
		AND tt.Is_Employer = 0
		and tt.tax_type like '%SIT%'
group by ps.ssn, ps.payee, tch.timecard_header_id, tt.description, tt.tax_type
) tax
on ded.deduction_Timecard_Header_Id = tax.Timecard_Header_Id

		
select distinct tax.Ps_Eor_Tax_Id
into #la_sit_tax_id
from capspay.pr_invoice_group ig  (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_sent_to_accounting = 1
join 
capspay.tc_timecard_header tch (NOLOCK)
on ps.pay_sheet_id = tch.pay_sheet_id
and ps.is_deleted = 0
and tch.is_deleted = 0
and ps.pay_date between '2016-01-01' and '2016-12-31'
JOIN capspay.pa_batch ba (NOLOCK)
	ON ba.batch_id = tch.batch_id
		AND ba.is_deleted = 0
		AND ba.project_id IN (41883, 43757, 43832, 44401, 45010, 45512, 50181, 50182, 53327) AND ba.is_deleted = 0
join capspay.ps_eor_tax tax (NOLOCK)
	on tax.Timecard_Header_Id=tch.Timecard_Header_Id
	and tax.is_deleted = 0
join capspay.pr_tax_type tt (NOLOCK)
	on tax.tax_type_id = tt.tax_type_id
		and tt.is_deleted = 0
		and tt.state='LA'
		AND tt.Is_Employer = 0
		and tt.tax_type like '%SIT%'

            SELECT DISTINCT k.ideor_employee, tch.timecard_header_id
			INTO #tmp_la_sit_projects
            FROM       #tmp_all_keys k
				JOIN capspay.ps_pay_sheet ps  (NOLOCK)
					ON k.idpay_sheet = ps.pay_sheet_id
				JOIN capspay.tc_timecard_header tch (NOLOCK)
					ON tch.pay_sheet_id = ps.pay_sheet_id
					AND tch.is_deleted = 0
				JOIN capspay.pa_batch ba (NOLOCK)
					ON ba.batch_id = tch.batch_id
						AND ba.is_deleted = 0
						AND ba.project_id IN (41883, 43757, 43832, 44401, 45010, 45512, 50181, 50182, 53327) AND ba.is_deleted = 0
				JOIN capspay.tc_timecard_gross tcg
					on tcg.Timecard_Header_Id = tch.Timecard_Header_Id
					and tcg.is_deleted = 0
				join capspay.Su_Location loc
					on loc.Location_Id = tcg.Location_Id
					and loc.is_deleted = 0
					and loc.Loc_State = 'LA'
					AND YEAR(ps.pay_date) = 2016;



            SELECT     ee.eor_employee_id,
                       emp_master.ssn,
                       ps.pay_date,
                       'TAXES     ' AS record_type,
                       ISNULL(tax.state, SPACE(2)) AS state,
                       ISNULL(tax.country, SPACE(10)) AS country,
                       tt.tax_type,
                       tt.mastertax_code,
                       CONCAT(CASE
                                WHEN tt.is_employer = 1 THEN
                                  'ER-'
                                ELSE
                                  'EE-'
                              END, CASE
                                     WHEN tt.is_fed = 1 THEN
                                       'FEDERAL'
                                     WHEN tt.is_state = 1 THEN
                                       'STATE'
                                     WHEN tt.is_local = 1 THEN
                                       'LOCAL'
                                     ELSE
                                       'OTHER'
                                   END) AS tax_class,
                       tt.description,
                       ISNULL(tax.amount_calculated_on, 0) amount_calculated_on,
                       ISNULL(tax.taxable_amount, 0) taxable_amount,
                       ISNULL(tax.amount, 0) AS amount,
	                  is_employer,
					  is_employee_tax,
					  is_fed,
					  is_state,
					  is_local
            INTO       #tmp_ee_taxes_raw
            FROM       #tmp_all_keys k
            JOIN       Capspay.Ps_Pay_Sheet ps ON k.idpay_sheet = ps.pay_sheet_id
                                                  AND ps.is_deleted = 0
            INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                         AND tch.is_deleted = 0
            INNER JOIN Capspay.Ps_Eor_Tax tax ON tax.timecard_header_id = tch.timecard_header_id
                                                 AND tax.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee ee ON ee.eor_employee_id = ps.eor_employee_id
                                                     AND ee.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0
            INNER JOIN Capspay.Pr_Tax_Type tt ON tax.tax_type_id = tt.tax_type_id
                                                 AND tt.is_deleted = 0
                                                 AND tax.is_employee_tax = 1
            WHERE      ISNULL(tax.country, '') = 'US'
				AND tax.ps_eor_tax_id NOT IN (SELECT ps_eor_tax_id FROM #la_sit_tax_id)
				AND ISNULL(tax.state, '') NOT IN ('AK', 'FL', 'NV', 'NH','SD', 'TN', 'TX', 'WA', 'WY')

  		    -- IF (ISNULL(@P_W2_Type, ' ') = '1')
			-- 	DELETE FROM #tmp_ee_taxes_raw WHERE (ISNULL(is_fed, 0) <> 1)


            SELECT     eor_employee_id AS ideor_employee,
                       ssn,
                       YEAR(pay_date) AS tax_year,
                       'TAXES     ' AS record_type,
                       ISNULL(state, SPACE(2)) AS tax_state,
                       ISNULL(country, SPACE(10)) AS tax_country,
                       tax_type,
                       mastertax_code,
                       CONCAT(CASE
                                WHEN is_employer = 1 THEN
                                  'ER-'
                                ELSE
                                  'EE-'
                              END, CASE
                                     WHEN is_fed = 1 THEN
                                       'FEDERAL'
                                     WHEN is_state = 1 THEN
                                       'STATE'
                                     WHEN is_local = 1 THEN
                                       'LOCAL'
                                     ELSE
                                       'OTHER'
                                   END) AS tax_class,
                       description AS tax_description,
                       SUM(ISNULL(amount_calculated_on, 0)) AS taxable_wages,
                       SUM(ISNULL(taxable_amount, 0)) AS gross_wages,
                       SUM(ISNULL(amount, 0)) AS tax_amount
            INTO       #tmp_ee_taxes
            FROM       #tmp_ee_taxes_raw
            GROUP      BY
              ISNULL(state, SPACE(2)),
              country,
              eor_employee_id,
              ssn,
              YEAR(pay_date),
              tax_type,
              description,
              mastertax_code,
              is_employer,
              is_employee_tax,
              is_fed,
              is_state,
              is_local

			  /*
		IF ISNULL(@P_W2_Type, '0') = '0'					
		BEGIN
            INSERT INTO       #tmp_ee_taxes
				(ideor_employee,
                 ssn,
                 tax_year,
                 record_type,
                 tax_state,
                 tax_country,
                 tax_type,
                 mastertax_code,
				 tax_class,
                 tax_description,
                 taxable_wages,
                 gross_wages,
                 tax_amount
				)
            SELECT     ps.eor_employee_id AS ideor_employee,
                       ps.ssn,
                       YEAR(ps.pay_date) AS tax_year,
                       'TAXES     ' AS record_type,
                       ISNULL('L6', SPACE(2)) AS tax_state,
                       ISNULL('US', SPACE(10)) AS tax_country,
                       LEFT(CONCAT('SIT-', ISNULL('TAX-LOUISIANA-W2', '')), 50) as tax_type,
                       LEFT(ISNULL('TAX-LOUISIANA-W2', ''), 30) as mastertax_code,
                       'EE-STATE' AS tax_class,
                       #l6_wages.description AS tax_description,
                       SUM(case when ABS(#l6_wages.sit_wages) > ABS(#l6_wages.deduction_wages) THEN #l6_wages.sit_wages ELSE #l6_wages.deduction_wages END) AS taxable_wages,
                       SUM(case when ABS(#l6_wages.sit_wages) > ABS(#l6_wages.deduction_wages) THEN #l6_wages.sit_wages ELSE #l6_wages.deduction_wages END) AS gross_wages,
                       SUM(ISNULL(#l6_wages.deduction_amount, 0)) + SUM(ISNULL(#l6_wages.tax_amount, 0)) AS tax_amount
            FROM     #l6_wages
			JOIN capspay.tc_timecard_header tch 
				on #l6_wages.timecard_header_id = tch.timecard_header_id
			JOIN capspay.Ps_Pay_Sheet ps
				on tch.Pay_Sheet_Id = ps.pay_sheet_id
				group by ps.eor_employee_id, ps.ssn, YEAR(ps.pay_date), #l6_wages.description
		END;
		*/
/* end Louisiana tax incentive 2016 fix */

            SELECT     ee.eor_employee_id AS ideor_employee,
                       emp_master.ssn,
                       YEAR(ps.pay_date) AS tax_year,
                       'DEDUCTIONS     ' AS record_type,
                       CASE WHEN dc.description = 'S125' THEN dc.description ELSE ISNULL(dt.w2_code, '14') END AS w2_code,
                       dc.description AS deduction_class_description,
                       CASE WHEN dc.description = 'S125' THEN dc.description ELSE dt.description END AS deduction_description,
                       SUM(tcd.amount_calculated_on) deduction_wages,
                       SUM(tcd.amount) deduction_amount
            INTO       #tmp_deductions
            FROM       #tmp_all_keys k
            JOIN       CapsPay.Ps_Pay_Sheet ps ON k.idpay_sheet = ps.pay_sheet_id
                                                  AND ps.is_deleted = 0
            JOIN       CapsPay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND tch.is_deleted = 0
            JOIN       CapsPay.Tc_Timecard_Deduction tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tcd.is_deleted = 0
                                                            AND tcd.is_not_taken = 0
            JOIN       CapsPay.Pr_Deduction_Type dt ON tcd.deduction_type_id = dt.deduction_type_id
                                                       AND dt.is_deleted = 0
            JOIN       CapsPay.Pr_Deduction_Class dc ON dt.deduction_class_id = dc.deduction_class_id
            JOIN       CapsPay.Eo_Eor_Employee ee ON ee.eor_employee_id = ps.eor_employee_id
                                                     AND ee.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0
            WHERE      (((LEN(RTRIM(dt.w2_code)) > 0) or dc.Description = 'S125'))
            GROUP      BY
              ee.eor_employee_id,
              emp_master.ssn,
              YEAR(ps.pay_date),
              dc.deduction_class_id,
              dt.w2_code,
              dt.description,
              dc.description
			HAVING SUM(tcd.amount) != 0
			/*
            UNION ALL
            SELECT     ee.eor_employee_id AS ideor_employee,
                       emp_master.ssn,
                       YEAR(ps.pay_date) AS tax_year,
                       'DEDUCTIONS     ' AS record_type,
                       ISNULL(dt.w2_code, '14') AS w2_code,
                       CASE
                         WHEN dc.description IN ('HSA', 'FSA') THEN
                           'S125'
                         ELSE
                           dc.description
                       END AS deduction_class_description,
                       CASE
                         WHEN dc.description IN ('HSA', 'FSA') THEN
                           'S125'
                         ELSE
                           dc.description
                       END AS deduction_description,
                       SUM(tcd.amount_calculated_on) deduction_wages,
                       SUM(tcd.amount) deduction_amount
            FROM       #tmp_all_keys k
            JOIN       CapsPay.Ps_Pay_Sheet ps ON k.idpay_sheet = ps.pay_sheet_id
                                                  AND ps.is_deleted = 0
            JOIN       CapsPay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                         AND tch.is_deleted = 0
            JOIN       CapsPay.Tc_Timecard_Deduction tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                            AND tcd.is_deleted = 0
                                                            AND tcd.is_not_taken = 0
            JOIN       CapsPay.Pr_Deduction_Type dt ON tcd.deduction_type_id = dt.deduction_type_id
                                                       AND dt.is_deleted = 0
            JOIN       CapsPay.Pr_Deduction_Class dc ON dt.deduction_class_id = dc.deduction_class_id
            JOIN       CapsPay.Eo_Eor_Employee ee ON ee.eor_employee_id = ps.eor_employee_id
                                                     AND ee.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0
            WHERE      (dc.description IN ('S125', 'FSA', 'HSA'))
                       AND (dt.w2_code IN ('14')
                             OR dt.w2_code IS NULL)
            GROUP      BY
              ee.eor_employee_id,
              emp_master.ssn,
              YEAR(ps.pay_date),
              dc.deduction_class_id,
              ISNULL(dt.w2_code, '14'),
              dc.description
			  HAVING SUM(tcd.amount) != 0
			  */

            SELECT     ee.eor_employee_id,
                       emp_master.ssn,
                       YEAR(ps.pay_date) AS tax_year,
                       garn_type.garnishment_type AS record_type,
                       ISNULL(eg.state, SPACE(10)) AS garnishment_state,
                       pd.amount_calculated_on,
                       pd.amount
            INTO       #tmp_garnishments
            FROM       #tmp_all_keys k
            JOIN       CapsPay.Ps_Pay_Sheet ps ON k.idpay_sheet = ps.pay_sheet_id
                                                  AND ps.is_deleted = 0
                                                  AND ps.pay_date BETWEEN @Ppaydate_From AND @Ppaydate_To
            JOIN       CapsPay.Ps_Deduction pd ON ps.pay_sheet_id = pd.pay_sheet_id
                                                  AND pd.is_deleted = 0
                                                  AND pd.is_not_taken = 0
            JOIN       CapsPay.Eo_Eor_Employee_Garnishment eg ON eg.eor_employee_garnishment_id = pd.eor_employee_garnishment_id
                                                                 AND pd.is_deleted = 0
            INNER JOIN CapsPay.Pr_Garnishment_Type garn_type ON garn_type.garnishment_type_id = eg.credit_garnishment_type_id
                                                                AND garn_type.is_deleted = 0
            JOIN       CapsPay.Eo_Eor_Employee ee ON ee.eor_employee_id = ps.eor_employee_id
                                                     AND ee.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0
            WHERE pd.amount != 0;

            SELECT     ee.eor_employee_id,
                       emp_master.ssn,
                       YEAR(ps.pay_date) AS tax_year,
                       'MINOR_TRUST_FUND     ' AS record_type,
                       ISNULL(mtf.state, SPACE(10)) AS mtf_state,
                       pd.amount_calculated_on,
                       pd.amount
            INTO       #tmp_mtf
            FROM       #tmp_all_keys k
            JOIN       CapsPay.Ps_Pay_Sheet ps ON k.idpay_sheet = ps.pay_sheet_id
                                                  AND ps.is_deleted = 0
            JOIN       CapsPay.Ps_Deduction pd ON ps.pay_sheet_id = pd.pay_sheet_id
                                                  AND pd.is_deleted = 0
                                                  AND pd.is_not_taken = 0
            JOIN       CapsPay.Eo_Eor_Employee_Minor_Trust_Fund mtf ON mtf.eor_employee_minor_trust_fund_id = pd.eor_employee_minor_trust_fund_id
                                                                       AND mtf.is_deleted = 0
            JOIN       CapsPay.Eo_Eor_Employee ee ON ee.eor_employee_id = ps.eor_employee_id
                                                     AND ee.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = ee.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0
		    WHERE pd.amount != 0




            SELECT ideor_employee,
                   ssn,
                   tax_description,
                   mastertax_code,
                   CASE
                     WHEN tax_type LIKE '%FIT%' THEN
                       taxable_wages
                   END AS box1,
                   CASE
                     WHEN tax_type LIKE '%FIT%' THEN
                       tax_amount
                   END AS box2,
                   CASE
                     WHEN tax_type LIKE '%FICA%' THEN
                       taxable_wages
                   END AS box3,
                   CASE
                     WHEN tax_type LIKE '%FICA%' THEN
                       tax_amount
                   END AS box4,
                   CASE
                     WHEN tax_type LIKE '%MEDI-%' THEN
                       taxable_wages
                   END AS box5,
                   CASE
                     WHEN tax_type LIKE '%MEDI%' THEN
                       tax_amount
                   END AS box6,
                   CASE
                     WHEN tax_type LIKE '%SIT%' THEN
                       tax_state
                   END AS box15,
                   CASE
                     WHEN tax_type LIKE '%SIT%' THEN
                       taxable_wages
                   END AS box16,
                   CASE
                     WHEN tax_type LIKE '%SIT%' THEN
                       tax_amount
                   END AS box17,
                   CASE
                     WHEN tax_type LIKE '%SDI%' THEN
                       tax_amount
                   END AS sdi_amount,
                   CASE
                     WHEN tax_type LIKE '%SDI%' THEN
                       taxable_wages
                   END AS sdi_wages,
                   CASE
                     WHEN tax_type LIKE '%SDI%' THEN
                       tax_state
                   END AS sdi_state,
                   CASE
                     WHEN tax_type LIKE '%SUI%' THEN
                       tax_amount
                   END AS sui_amount,
                   CASE
                     WHEN tax_type LIKE '%SUI%' THEN
                       taxable_wages
                   END AS sui_wages,
                   CASE
                     WHEN tax_type LIKE '%SUI%' THEN
                       tax_state
                   END AS sui_state,
                   CASE
                     WHEN tax_type LIKE '%WC%' THEN
                       tax_amount
                   END AS wc_amount,
                   CASE
                     WHEN tax_type LIKE '%WC%' THEN
                       taxable_wages
                   END AS wc_wages,
                   CASE
                     WHEN tax_type LIKE '%WC%' THEN
                       tax_state
                   END AS wc_state,
                   CASE
                     WHEN tax_type LIKE '%FLI%' THEN
                       tax_amount
                   END AS fli_amount,
                   CASE
                     WHEN tax_type LIKE '%FLI%' THEN
                       taxable_wages
                   END AS fli_wages,
                   CASE
                     WHEN tax_type LIKE '%FLI%' THEN
                       tax_state
                   END AS fli_state,
                   CASE
                     WHEN tax_type LIKE '%HCSF%' THEN
                       tax_amount
                   END AS hcsf_amount,
                   CASE
                     WHEN tax_type LIKE '%HCSF%' THEN
                       taxable_wages
                   END AS hcsf_wages,
                   CASE
                     WHEN tax_type LIKE '%HCSF%' THEN
                       tax_state
                   END AS hcsf_state,
                   CASE
                     WHEN tax_type LIKE '%EIC%' THEN
                       tax_amount
                   END AS eic_amount,
                   CASE
                     WHEN tax_type LIKE '%EIC%' THEN
                       taxable_wages
                   END AS eic_wages,
                   CASE
                     WHEN tax_type LIKE '%EIC%' THEN
                       tax_state
                   END AS eic_state,
                   CASE
                     WHEN tax_class LIKE '%LOCAL%' THEN
                       taxable_wages
                   END AS box18,
                   CASE
                     WHEN tax_class LIKE '%LOCAL%' THEN
                       tax_amount
                   END AS box19,
                   CASE
                     WHEN tax_class LIKE '%LOCAL%' THEN
                       tax_state
                   END AS box20
            INTO   #tmp_w2_raw
            FROM   #tmp_ee_taxes;

            SELECT ideor_employee,
                   ssn,
                   SUM(box1) box1,
                   SUM(box2) box2,
                   SUM(box3) box3,
                   SUM(box4) box4,
                   SUM(box5) box5,
                   SUM(box6) box6
            INTO   #tmp_w2_federal
            FROM   #tmp_w2_raw
            GROUP  BY
              ideor_employee,
              ssn;


				SELECT ideor_employee,
					   ssn,
					   box15,
					   box16,
					   box17,
					   ROW_NUMBER()
						 OVER (
						   PARTITION BY ssn, ideor_employee
						   ORDER BY ssn, ideor_employee, box15) AS state_record_number
				INTO   #tmp_w2_state
				FROM   (SELECT ideor_employee,
							   ssn,
							   box15,
							   SUM(box16) box16,
							   SUM(box17) box17
						FROM   #tmp_w2_raw
						WHERE  box15 IS NOT NULL
						GROUP  BY
						  ideor_employee,
						  ssn,
						  box15
						UNION ALL
						SELECT ideor_employee,
							   ssn,
							   work_state AS box15,
							   taxable_gross_wages AS box16,
							   CONVERT(DECIMAL(16, 2), 0.00) AS box17
						FROM   #tmp_gross_wages
						WHERE  work_state IN ('AK', 'FL', 'NV', 'NH',
											  'SD', 'TN', 'TX', 'WA', 'WY')) t_state_wages
				ORDER  BY
				  ssn,
				  ideor_employee,
				  box15;
			  

--			  IF (ISNULL(@P_W2_Type, '0') = '1')
--				TRUNCATE TABLE #tmp_w2_state;
/* puerto rico */

			  -- DELETE FROM #tmp_w2_state WHERE box15 !='PR'
			  -- DELETE FROM #tmp_w2_state WHERE box15 !='L6'

			  SELECT keys.ideor_employee, a.state
			  INTO #tmp_resident_state
			  FROM 
			  (
			  SELECT k.ideor_employee, 
				MAX(idpay_sheet) idpay_sheet
			  FROM #tmp_all_keys k
			  GROUP BY ideor_employee
			  ) keys
			  JOIN capspay.ps_pay_sheet ps
				on keys.idpay_sheet = ps.pay_sheet_id
				and ps.is_deleted = 0
			  JOIN capspay.eo_eor_employee_address a
				on a.eor_employee_address_id = ps.eor_employee_address_res_id
			  

			  -- SELECT SSN FROM capspay.Ps_Pay_Sheet where pay_sheet_id = 2581824;
				  SELECT #fed.ideor_employee, #fed.box1, #state.box16, (ISNULL(#fed.box1, 0) - ISNULL(#state.box16, 0)) as maximum_adjustment
				  INTO #tmp_res_state_adjustment
				  FROM
				  #tmp_w2_federal #fed
				  LEFT JOIN
				  (
				  SELECT ideor_employee, SUM(ISNULL(box16, 0)) as box16
				  FROM #tmp_w2_state 
				  GROUP BY ideor_employee
				  ) #state
				  on #state.ideor_employee = #fed.ideor_employee
				  -- WHERE #state.box16 < #fed.box1;

				  UPDATE #tmp_w2_state
					SET #tmp_w2_state.box16 = #tmp_w2_state.box16 + (CASE WHEN #tmp_foreign_taxable_wages.foreign_gross_wages > #tmp_res_state_adjustment.maximum_adjustment THEN #tmp_res_state_adjustment.maximum_adjustment ELSE #tmp_foreign_taxable_wages.foreign_gross_wages END)
				  FROM #tmp_w2_state
				  JOIN #tmp_resident_state
					on #tmp_w2_state.box15 = #tmp_resident_state.State
					and #tmp_w2_state.ideor_employee = #tmp_resident_state.ideor_employee
				  JOIN #tmp_foreign_taxable_wages
					ON #tmp_foreign_taxable_wages.ideor_employee = #tmp_w2_state.ideor_employee
				  JOIN #tmp_res_state_adjustment 
					on #tmp_w2_state.ideor_employee = #tmp_res_state_adjustment.ideor_employee;
            SELECT ideor_employee,
                   ssn,
                   tax_description,
                   mastertax_code,
                   amount,
                   wages,
                   ROW_NUMBER()
                     OVER (
                       PARTITION BY ssn, ideor_employee
                       ORDER BY ssn, ideor_employee, amount DESC, mastertax_code, tax_description) AS box14_record_number
            INTO   #tmp_box14_items
            FROM   (SELECT ideor_employee,
                           ssn,
                           LEFT(CONCAT(sdi_state, 'SDI', SPACE(30)), 20) AS tax_description,
                           LEFT(mastertax_code, 20) AS mastertax_code,
                           SUM(sdi_amount) amount,
                           SUM(sdi_wages) wages
                    FROM   #tmp_w2_raw
                    WHERE  sdi_amount IS NOT NULL
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      mastertax_code,
                      tax_description,
                      sdi_state
                    UNION ALL
                    SELECT ideor_employee,
                           ssn,
                           tax_description,
                           mastertax_code,
                           SUM(ISNULL(sui_amount, 0)) amount,
                           SUM(ISNULL(sui_wages, 0)) wages
                    FROM   #tmp_w2_raw
                    WHERE  sui_amount IS NOT NULL
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      tax_description,
                      mastertax_code,
                      sui_state
                    UNION ALL
                    SELECT ideor_employee,
                           ssn,
                           tax_description,
                           mastertax_code,
                           SUM(ISNULL(wc_amount, 0)) amount,
                           SUM(ISNULL(wc_wages, 0)) wages
                    FROM   #tmp_w2_raw
                    WHERE  wc_amount IS NOT NULL
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      tax_description,
                      mastertax_code,
                      wc_state
                    UNION ALL
                    SELECT ideor_employee,
                           ssn,
                           tax_description,
                           mastertax_code,
                           SUM(ISNULL(fli_amount, 0)) amount,
                           SUM(ISNULL(fli_wages, 0)) wages
                    FROM   #tmp_w2_raw
                    WHERE  fli_amount IS NOT NULL
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      tax_description,
                      mastertax_code,
                      fli_state
                    UNION ALL
                    SELECT ideor_employee,
                           ssn,
                           tax_description,
                           mastertax_code,
                           SUM(ISNULL(hcsf_amount, 0)) amount,
                           SUM(ISNULL(hcsf_wages, 0)) wages
                    FROM   #tmp_w2_raw
                    WHERE  hcsf_amount IS NOT NULL
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      tax_description,
                      mastertax_code,
                      hcsf_state
                    UNION ALL
                    SELECT ideor_employee,
                           ssn,
                           tax_description,
                           mastertax_code,
                           SUM(ISNULL(eic_amount, 0)) amount,
                           SUM(ISNULL(eic_wages, 0)) wages
                    FROM   #tmp_w2_raw
                    WHERE  eic_amount IS NOT NULL
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      tax_description,
                      mastertax_code,
                      eic_state
                    UNION ALL
                    SELECT ideor_employee,
                           ssn,
                           LEFT(CONCAT(deduction_description, SPACE(35)), 20) AS tax_description,
                           LEFT(CONCAT(deduction_class_description, SPACE(30)), 20) AS mastertax_code,
                           SUM(ISNULL(deduction_amount, 0)) amount,
                           SUM(ISNULL(deduction_wages, 0)) wages
                    FROM   #tmp_deductions
                    WHERE  deduction_amount IS NOT NULL
                           AND ISNUMERIC(w2_code) = 1
                           AND ISNULL(w2_code, '') != '10'
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      deduction_description,
                      deduction_class_description
                    UNION ALL
                    SELECT ideor_employee,
                           ssn,
                           LEFT(CONCAT(deduction_description, SPACE(35)), 20) AS tax_description,
                           LEFT(CONCAT(deduction_class_description, SPACE(30)), 20) AS mastertax_code,
                           SUM(ISNULL(deduction_amount, 0)) amount,
                           SUM(ISNULL(deduction_wages, 0)) wages
                    FROM   #tmp_deductions
                    WHERE  deduction_amount IS NOT NULL
                           AND ISNULL(w2_code, '') = 'S125'
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      deduction_description,
                      deduction_class_description
                    UNION ALL
                    SELECT ideor_employee,
                           ssn,
                           'NY Wages' AS tax_description,
                           'NY Wages' AS mastertax_code,
                           SUM(ISNULL(taxable_gross_wages, 0)) amount,
                           SUM(ISNULL(taxable_gross_wages, 0)) wages
                    FROM   #tmp_gross_wages
                    WHERE  work_state = 'NY'
                           AND taxable_gross_wages IS NOT NULL
                    GROUP  BY
                      ideor_employee,
                      ssn
                    HAVING
                      SUM(taxable_gross_wages) > 0
					  union all
						select k.ideor_employee,
							ps.ssn,
							'Medical Fringe Benefit' as description, 
							LEFT('Medical Fringe Benefit', 20) as mastertax_code,
							SUM(ISNULL(tcg.g_gross, 0)) AS amount,
							0 AS wages
						FROM   #tmp_all_keys k
								Join capspay.ps_pay_sheet ps  (NOLOCK)
								on k.idpay_sheet = ps.pay_sheet_id
							join capspay.tc_timecard_header tch (NOLOCK)
								ON tch.pay_sheet_id = ps.pay_sheet_id
								AND tch.is_deleted = 0
							join capspay.tc_timecard_gross tcg (NOLOCK)
								on tch.timecard_header_id = tcg.timecard_header_id
								and tcg.is_deleted = 0
							JOIN capspay.pr_pay_type pt (NOLOCK)
								ON tcg.pay_type_id = pt.pay_type_id
								and pt.is_deleted = 0 
								and pt.pay_type = '413'
							group by k.ideor_employee, 
								ps.ssn, 
								pt.description,
								YEAR(ps.pay_date)
					  
					  union all
						select k.ideor_employee,
							ps.ssn,
							'Medical Fringe Benefit' as description, 
							LEFT('Medical Fringe Benefit', 20) as mastertax_code,
							SUM(ISNULL(tcg.g_gross, 0)) AS amount,
							0 AS wages
						FROM   #tmp_all_keys k
								Join capspay.ps_pay_sheet ps  (NOLOCK)
								on k.idpay_sheet = ps.pay_sheet_id
							join capspay.tc_timecard_header tch (NOLOCK)
								ON tch.pay_sheet_id = ps.pay_sheet_id
								AND tch.is_deleted = 0
							join capspay.tc_timecard_gross tcg (NOLOCK)
								on tch.timecard_header_id = tcg.timecard_header_id
								and tcg.is_deleted = 0
							JOIN capspay.pr_pay_type pt (NOLOCK)
								ON tcg.pay_type_id = pt.pay_type_id
								and pt.is_deleted = 0 
								and pt.pay_type = '426'
							group by k.ideor_employee, 
								ps.ssn, 
								pt.description,
								YEAR(ps.pay_date)
					  union all
						select k.ideor_employee,
							ps.ssn,
							'Medical Fringe Benefit' as description, 
							LEFT('Medical Fringe Benefit', 20) as mastertax_code,
							SUM(ISNULL(tcg.g_gross, 0)) AS amount,
							0 AS wages
						FROM   #tmp_all_keys k
								Join capspay.ps_pay_sheet ps  (NOLOCK)
								on k.idpay_sheet = ps.pay_sheet_id
							join capspay.tc_timecard_header tch (NOLOCK)
								ON tch.pay_sheet_id = ps.pay_sheet_id
								AND tch.is_deleted = 0
							join capspay.tc_timecard_gross tcg (NOLOCK)
								on tch.timecard_header_id = tcg.timecard_header_id
								and tcg.is_deleted = 0
							JOIN capspay.pr_pay_type pt (NOLOCK)
								ON tcg.pay_type_id = pt.pay_type_id
								and pt.is_deleted = 0 
								and pt.pay_type IN ('192')
							JOIN capspay.pa_batch ba
								ON tch.batch_id = ba.batch_id
								AND ba.is_deleted = 0
							JOIN capspay.cl_project p
								ON ba.project_id = p.project_id
								AND p.is_deleted = 0
							JOIN CAPSPAY.cl_client c
								ON p.client_id = c.client_id
								AND c.is_deleted = 0
								AND (c.client_name like '%green day%' OR c.client_name like '%EBPM%')
							group by k.ideor_employee, 
								ps.ssn, 
								pt.description,
								YEAR(ps.pay_date)
					 ) t_box14_items
								
            ORDER  BY
              ssn,
              ideor_employee,
              mastertax_code,
              tax_description;

	        

            SELECT ideor_employee,
                   ssn,
                   deduction_class_description,
                   w2_code,
                   amount,
                   wages,
                   ROW_NUMBER()
                     OVER (
                       PARTITION BY ssn, ideor_employee
                       ORDER BY ssn, ideor_employee, sort_order, w2_code, deduction_class_description) AS box12_record_number
            INTO   #tmp_box12_items
            FROM   (SELECT ideor_employee,
                           ssn,
                           w2_code,
                           deduction_class_description,
                           SUM(ISNULL(deduction_amount, 0)) amount,
                           SUM(ISNULL(deduction_wages, 0)) wages,
                           CASE
                             WHEN w2_code = 'D' THEN
                               CONCAT('0000', w2_code)
                             ELSE
                               CONCAT('0001', w2_code)
                           END AS sort_order
                    FROM   #tmp_deductions
                    WHERE  deduction_amount IS NOT NULL
                           AND ISNUMERIC(w2_code) = 0
						   AND (w2_code != 'S125')
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      deduction_description,
                      deduction_class_description,
                      w2_code
                    UNION ALL
                    SELECT ideor_employee,
                           ssn,
                           w2_code,
                           LEFT(ISNULL(description, SPACE(20)), 20) AS deduction_class_description,
                           SUM(ISNULL(amount, 0)) AS amount,
                           CONVERT(DECIMAL(16, 2), 0) wages,
                           CASE
                             WHEN w2_code = 'D' THEN
                               CONCAT('0000', w2_code)
                             ELSE
                               CONCAT('0001', w2_code)
                           END AS sort_order
                    FROM   dbo.W2_External_Reporting_Item
                    WHERE  amount IS NOT NULL
                           AND ISNUMERIC(w2_code) = 0
                           AND CONVERT(CHAR(4), YEAR(pay_date)) = @P_Year
                    GROUP  BY
                      ideor_employee,
                      ssn,
                      description,
                      w2_code) t_box12_items
            ORDER  BY
              ssn,
              ideor_employee,
              w2_code,
              deduction_class_description;

            SELECT ideor_employee,
                   ssn,
                   box20,
                   -- tax_description,
				   mastertax_code AS tax_description,
                   mastertax_code,
                   SUM(box18) box18,
                   SUM(box19) box19,
                   ROW_NUMBER()
                     OVER (
                       PARTITION BY ssn, ideor_employee
                       ORDER BY ssn, ideor_employee, box20) AS local_record_number
            INTO   #tmp_w2_local
            FROM   #tmp_w2_raw
            WHERE  box18 IS NOT NULL
            GROUP  BY
              ssn,
              ideor_employee,
              -- tax_description,
              box20,
              mastertax_code
            HAVING
              SUM(box18) > 0
            ORDER  BY
              ssn,
              ideor_employee,
              box20,
              -- tax_description,
              mastertax_code


--		IF (ISNULL(@P_W2_Type, '0') = '2')
--			TRUNCATE TABLE #tmp_w2_local;

            SELECT eor_id,
                   corp_name AS er_corp_name,
                   dba_name AS er_dba_name,
                   fed_id,
                   sui_id,
                   addr_line_1 AS er_address_1,
                   addr_line_2 AS er_address_2,
                   city AS er_city,
                   state AS er_state,
                   zip AS er_zip,
                   country AS er_country,
                   export_path,
                   employer_number,
                   legal_name AS er_legal_name
            INTO   #tmppayrollcompanyinfo
            FROM   CapsPay.Aa_Eor
            WHERE  is_deleted = 0
                   AND is_active = 1;

            SELECT @P_Eor_Id AS ideor,
                   addr_line_1 AS er_office_address_1,
                   addr_line_2 AS er_office_address_2,
                   addr_city AS er_office_city,
                   addr_state AS er_office_state,
                   addr_zip AS er_office_zip,
                   addr_country AS er_office_country,
                   office_abrev AS er_office_id,
                   phone AS er_office_phone,
                   fax AS er_office_fax
            INTO   #tmppayrollofficeinfo
            FROM   CapsPay.Ax_Office
            WHERE  office_abrev = 'LA';

            SELECT addr.ideor_employee,
                   ee.eor_id,
                   addr.ideor_employee_address,
                   a.addr_line_1 AS mail_address_1,
                   a.addr_line_2 AS mail_address_2,
                   a.city AS mail_city,
                   a.state AS mail_state,
                   a.zip AS mail_zip,
                   a.country AS mail_country,
                   ISNULL(a.phone, SPACE(20)) AS mail_phone
            INTO   #tmp_ee_mail_address
            FROM   (SELECT          ISNULL(mail.ideor_employee, res.ideor_employee) ideor_employee,
                                    ISNULL(mail_address, res_address) AS ideor_employee_address
                    FROM            (SELECT     #tmpkeys.ideor_employee,
                                                MAX(ee.eor_employee_address_id) AS res_address
                                     FROM       #tmpkeys
                                     INNER JOIN CapsPay.Eo_Eor_Employee_Address ee ON #tmpkeys.ideor_employee = ee.eor_employee_id
                                                                                      AND ee.is_deleted = 0
                                                                                      AND (ISNULL(ee.addr_line_1, '') != ''
                                                                                           AND ee.addr_type = 'P')
                                     GROUP      BY
                                      #tmpkeys.ideor_employee) res
                    LEFT OUTER JOIN (SELECT     #tmpkeys2.ideor_employee,
                                                MAX(ee.eor_employee_address_id) AS mail_address
                                     FROM       #tmpkeys2
                                     INNER JOIN CapsPay.Eo_Eor_Employee_Address ee ON #tmpkeys2.ideor_employee = ee.eor_employee_id
                                                                                      AND ee.is_deleted = 0
                                                                                      AND (ISNULL(ee.addr_line_1, '') != ''
                                                                                           AND ee.addr_type = 'M'
																						   AND ee.is_latest = 1
																						   AND ee.is_mailing_active = 1
																						   )
                                     GROUP      BY
                                      #tmpkeys2.ideor_employee) mail ON res.ideor_employee = mail.ideor_employee) addr
            JOIN   #tmpkeys3 ON #tmpkeys3.ideor_employee = addr.ideor_employee
            JOIN   CapsPay.Eo_Eor_Employee_Address a ON a.eor_employee_address_id = addr.ideor_employee_address
            JOIN   CapsPay.Eo_Eor_Employee ee ON #tmpkeys3.ideor_employee = ee.eor_employee_id;

            SELECT     res_address.ideor_employee,
                       emp_master.last_name,
                       emp_master.first_name,
                       ISNULL(emp_master.middle_initial, ' ') cinitial,
                       ISNULL(a.addr_line_1, SPACE(50)) AS ee_address_1,
                       ISNULL(a.addr_line_2, SPACE(50)) AS ee_address_2,
                       a.city AS ee_city,
                       a.state AS ee_state,
                       a.zip AS ee_zip,
                       a.country AS ee_country,
                       ISNULL(a.phone, SPACE(20)) AS ee_phone
            INTO       #tmp_ee_resident_address
            FROM       CapsPay.Eo_Eor_Employee ee
            JOIN       CapsPay.Eo_Eor_Employee_Address a ON ee.eor_employee_id = a.eor_employee_id
                                                            AND ee.is_deleted = 0
                                                            AND a.is_deleted = 0
            JOIN       (SELECT #tmpkeys.ideor_employee,
                               MAX(a.eor_employee_address_id) ideor_employee_address
                        FROM   #tmpkeys
                        JOIN   CapsPay.Eo_Eor_Employee_Address a ON #tmpkeys.ideor_employee = a.eor_employee_id
                                                                    AND a.is_deleted = 0
                                                                    AND a.addr_type = 'P'
                        GROUP  BY
                         #tmpkeys.ideor_employee) res_address ON a.eor_employee_address_id = res_address.ideor_employee_address
            INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = a.eor_employee_id
                                                      AND emp.is_deleted = 0
            INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                                    AND emp_master.is_deleted = 0;



			INSERT INTO #tmp_w2_state (ideor_employee, box15, box16, box17)
			SELECT ideor_employee, box20, 0, 0
			FROM
			(
			SELECT l.ideor_employee, l.box20, 
				s.box15, s.ideor_employee as eor_employee_id
			FROM #tmp_w2_local l 
			LEFT JOIN #tmp_w2_state s
			ON l.ideor_employee = s.ideor_employee
				AND l.box20 = s.box15
			) no_state_wages
			WHERE no_state_wages.eor_employee_id IS NULL;



            SELECT    k.ideor,
                      k.ideor_employee,
                      f.ssn,
                      pa.last_name,
                      pa.first_name,
                      pa.cinitial,
                      ISNULL(ma.mail_address_1, SPACE(50)) AS mail_address_1 ,
                      ISNULL(ma.mail_address_2, SPACE(50)) AS mail_address_2,
                      ISNULL(ma.mail_city, SPACE(50)) AS mail_city,
                      ISNULL(ma.mail_state, SPACE(10)) as mail_state,
                      ISNULL(ma.mail_zip, SPACE(15)) as mail_zip,
                      ISNULL(ma.mail_country, SPACE(10)) as mail_country,
                      ISNULL(ma.mail_phone, SPACE(15)) as mail_phone,
                      ee_address_1,
                      ee_address_2,
                      ee_city,
                      ee_state,
                      ee_zip,
                      ee_country,
                      ee_phone,
                      ISNULL(f.box1, 0) AS box1,
                      ISNULL(f.box2, 0) AS box2,
                      ISNULL(f.box3, 0) AS box3,
                      ISNULL(f.box4, 0) AS box4,
                      ISNULL(f.box5, 0) AS box5,
                      ISNULL(f.box6, 0) AS box6,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box7,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box8,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box9,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box10,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box11,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box12a_amount,
                      SPACE(10) AS box12a_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box12b_amount,
                      SPACE(10) AS box12b_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box12c_amount,
                      SPACE(10) AS box12c_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box12d_amount,
                      SPACE(10) AS box12d_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box12e_amount,
                      SPACE(10) AS box12e_code,
                      SPACE(3) AS box13,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box14a_amount,
                      SPACE(20) AS box14a_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box14b_amount,
                      SPACE(20) AS box14b_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box14c_amount,
                      SPACE(20) AS box14c_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box14d_amount,
                      SPACE(20) AS box14d_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box14e_amount,
                      SPACE(20) AS box14e_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box14f_amount,
                      SPACE(20) AS box14f_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box14g_amount,
                      SPACE(20) AS box14g_code,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box14h_amount,
                      SPACE(20) AS box14h_code,
                      ISNULL(s.box15, SPACE(15)) AS box15_state_1,
                      SPACE(25) AS box15_state_id_1,
                      SPACE(25) AS er_sui_id_1,
                      ISNULL(s.box16, 0) AS box16_1,
                      ISNULL(s.box17, 0) AS box17_1,
                      ISNULL(s.state_record_number, 0) AS state_record_number,
                      CASE
                        WHEN s.state_record_number = 1 THEN
                          1
                        ELSE
                          0
                      END AS is_first_state,
                      CASE
                        WHEN (s.state_record_number % 2) = 0 THEN
                          1
                        ELSE
                          0
                      END AS is_second_state,
                      ISNULL(l.box18, 0) AS box18_1,
                      ISNULL(l.box19, 0) AS box19_1,
                      ISNULL(mastertax_code, SPACE(20)) AS box20_1,
                      SPACE(15) AS box15_state_2,
                      SPACE(25) AS box15_state_id_2,
                      SPACE(25) AS er_sui_id_2,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box16_2,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box17_2,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box18_2,
                      CONVERT(DECIMAL(16, 2), 0.00) AS box19_2,
                      SPACE(20) AS box20_2,
                      ISNULL(l.mastertax_code, SPACE(20)) AS mastertax_code,
                      ISNULL(l.local_record_number, 0) AS local_record_number,
                      ROW_NUMBER()
                        OVER (
                          PARTITION BY k.ssn, k.ideor_employee
                          ORDER BY k.ssn, k.ideor_employee, s.box15, l.box20) AS ee_record_number,
                      CONVERT(INT, 0) AS ee_record_number_2,
                      SPACE(10) AS fed_id,
                      SPACE(10) AS er_office_id,
                      SPACE(45) AS er_office_address_2,
                      SPACE(45) AS er_office_address_1,
                      SPACE(45) AS er_office_city,
                      SPACE(15) AS er_office_state,
                      SPACE(10) AS er_office_zip,
                      SPACE(25) AS er_office_country,
                      SPACE(20) AS er_office_phone,
                      SPACE(20) AS er_office_fax,
                      SPACE(45) AS er_dba_name,
                      SPACE(45) AS er_corp_name,
                      SPACE(45) AS er_legal_name,
                      SPACE(45) AS er_address_2,
                      SPACE(45) AS er_address_1,
                      SPACE(45) AS er_city,
                      SPACE(15) AS er_state,
                      SPACE(10) AS er_zip,
                      SPACE(25) AS er_country,
                      CONVERT(DATETIME, NULL) AS first_worked,
                      CONVERT(DATETIME, NULL) AS first_worked_in_california,
                      CONVERT(CHAR(1), @P_Is_Reissued) AS is_reissued,
                      CONVERT(CHAR(1), @P_Is_Static) AS is_static,
                      CONVERT(INT, ' ') AS is_retirement_plan,
                      CONVERT(INT, ' ') AS is_statutory_employee,
                      CONVERT(INT, ' ') AS is_third_party_sick_pay
            INTO      #tmp_w2_final
            FROM      #tmpkeys k
            LEFT JOIN #tmp_w2_federal f ON k.ideor_employee = f.ideor_employee
            LEFT JOIN #tmp_w2_state s ON f.ideor_employee = s.ideor_employee
            LEFT JOIN #tmp_w2_local l ON s.ideor_employee = l.ideor_employee
                                         AND s.box15 = l.box20
            JOIN      CapsPay.Eo_Eor_Employee ee ON f.ideor_employee = ee.eor_employee_id
            JOIN      #tmp_ee_mail_address ma ON f.ideor_employee = ma.ideor_employee
            JOIN      #tmp_ee_resident_address pa ON f.ideor_employee = pa.ideor_employee
            ORDER     BY
              f.ssn,
              s.state_record_number,
              s.box15;

            DELETE FROM #tmp_w2_final
            WHERE  ISNULL(box1, 0) + ISNULL(box2, 0)
                   + ISNULL(box3, 0) + ISNULL(box4, 0)
                   + ISNULL(box5, 0) + ISNULL(box6, 0)
                   + ISNULL(box16_1, 0) + ISNULL(box17_1, 0)
                   + ISNULL(box18_1, 0) + ISNULL(box19_1, 0)
                   + ISNULL(box16_2, 0) + ISNULL(box17_2, 0)
                   + ISNULL(box18_2, 0) + ISNULL(box19_2, 0) <= 0;


            ALTER TABLE #tmp_w2_final
              ADD record_number INT IDENTITY(1, 1) PRIMARY KEY;

            UPDATE #tmp_w2_final
            SET    is_first_state = (ee_record_number % 2);

            UPDATE #tmp_w2_final
            SET    is_second_state = CASE
                                       WHEN is_first_state = 1 THEN
                                         0
                                       ELSE
                                         1
                                     END;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box11 = #tmp_Nqdc_Wages.nqdc_wages
            FROM   #tmp_w2_final
                   JOIN #tmp_nqdc_wages ON #tmp_W2_Final.ideor_employee = #tmp_Nqdc_Wages.ideor_employee;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box15_state_id_1 = eor_state.employer_state_id_number,
                   #tmp_w2_final.er_sui_id_1 = eor_state.state_unemployment_number
            FROM   #tmp_w2_final
                   JOIN CapsPay.Aa_Eor_State eor_state ON #tmp_W2_Final.box15_state_1 = eor_state.state
                                                          AND #tmp_W2_Final.ideor = eor_state.eor_id;
            
			-- UPDATE #tmp_w2_final SET box15_state_id_1 = '7699853002', box15_state_1 = 'LA' WHERE box15_state_1 = 'L6';
			-- UPDATE #tmp_w2_final SET box15_state_id_2 = '7699853002', box15_state_2 = 'LA' WHERE box15_state_2 = 'L6';
            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box12a_amount = #tmp_Box12_Items.amount,
                   #tmp_w2_final.box12a_code = #tmp_Box12_Items.w2_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box12_items ON #tmp_W2_Final.ideor_employee = #tmp_Box12_Items.ideor_employee
                                            AND box12_record_number = 1;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box12b_amount = #tmp_Box12_Items.amount,
                   #tmp_w2_final.box12b_code = #tmp_Box12_Items.w2_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box12_items ON #tmp_W2_Final.ideor_employee = #tmp_Box12_Items.ideor_employee
                                            AND box12_record_number = 2;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box12c_amount = #tmp_Box12_Items.amount,
                   #tmp_w2_final.box12c_code = #tmp_Box12_Items.w2_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box12_items ON #tmp_W2_Final.ideor_employee = #tmp_Box12_Items.ideor_employee
                                            AND box12_record_number = 3;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box12d_amount = #tmp_Box12_Items.amount,
                   #tmp_w2_final.box12d_code = #tmp_Box12_Items.w2_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box12_items ON #tmp_W2_Final.ideor_employee = #tmp_Box12_Items.ideor_employee
                                            AND box12_record_number = 4;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box12e_amount = #tmp_Box12_Items.amount,
                   #tmp_w2_final.box12e_code = #tmp_Box12_Items.w2_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box12_items ON #tmp_W2_Final.ideor_employee = #tmp_Box12_Items.ideor_employee
                                            AND box12_record_number = 5;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box13 = '0X0',
                   #tmp_w2_final.is_retirement_plan = 1
            FROM   #tmp_w2_final
                   JOIN #tmp_box12_items ON #tmp_W2_Final.ideor_employee = #tmp_Box12_Items.ideor_employee
                                            AND #tmp_Box12_Items.w2_code IN ('D', 'E', 'F', 'G',
                                                                             'H', 'Y', 'AA', 'BB', 'EE');

            SELECT ideor_employee,
                   SUM(deduction_amount) box10_amount
            INTO   #tmp_box10_items
            FROM   #tmp_deductions
            WHERE  w2_code = '10'
            GROUP  BY
              ideor_employee;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box10 = #tmp_Box10_Items.box10_amount
            FROM   #tmp_w2_final
                   JOIN #tmp_box10_items ON #tmp_W2_Final.ideor_employee = #tmp_Box10_Items.ideor_employee;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box14a_amount = #tmp_Box14_Items.amount,
                   #tmp_w2_final.box14a_code = #tmp_Box14_Items.mastertax_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box14_items ON #tmp_W2_Final.ideor_employee = #tmp_Box14_Items.ideor_employee
                                            AND box14_record_number = 1;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box14b_amount = #tmp_Box14_Items.amount,
                   #tmp_w2_final.box14b_code = #tmp_Box14_Items.mastertax_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box14_items ON #tmp_W2_Final.ideor_employee = #tmp_Box14_Items.ideor_employee
                                            AND box14_record_number = 2;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box14c_amount = #tmp_Box14_Items.amount,
                   #tmp_w2_final.box14c_code = #tmp_Box14_Items.mastertax_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box14_items ON #tmp_W2_Final.ideor_employee = #tmp_Box14_Items.ideor_employee
                                            AND box14_record_number = 3;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box14d_amount = #tmp_Box14_Items.amount,
                   #tmp_w2_final.box14d_code = #tmp_Box14_Items.mastertax_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box14_items ON #tmp_W2_Final.ideor_employee = #tmp_Box14_Items.ideor_employee
                                            AND box14_record_number = 4;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box14e_amount = #tmp_Box14_Items.amount,
                   #tmp_w2_final.box14e_code = #tmp_Box14_Items.mastertax_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box14_items ON #tmp_W2_Final.ideor_employee = #tmp_Box14_Items.ideor_employee
                                            AND box14_record_number = 5;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box14f_amount = #tmp_Box14_Items.amount,
                   #tmp_w2_final.box14f_code = #tmp_Box14_Items.mastertax_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box14_items ON #tmp_W2_Final.ideor_employee = #tmp_Box14_Items.ideor_employee
                                            AND box14_record_number = 6;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box14g_amount = #tmp_Box14_Items.amount,
                   #tmp_w2_final.box14g_code = #tmp_Box14_Items.mastertax_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box14_items ON #tmp_W2_Final.ideor_employee = #tmp_Box14_Items.ideor_employee
                                            AND box14_record_number = 7;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box14h_amount = #tmp_Box14_Items.amount,
                   #tmp_w2_final.box14h_code = #tmp_Box14_Items.mastertax_code
            FROM   #tmp_w2_final
                   JOIN #tmp_box14_items ON #tmp_W2_Final.ideor_employee = #tmp_Box14_Items.ideor_employee
                                            AND box14_record_number = 8;

            UPDATE #tmp_w2_final
            SET    box16_1 = box1
            WHERE  box15_state_1 = 'NY';

            DECLARE C_rollup CURSOR FOR
              SELECT ideor_employee,
                     ee_record_number,
                     record_number,
                     is_first_state,
                     is_second_state,
                     box15_state_1,
                     box15_state_id_1,
                     er_sui_id_1,
                     box16_1,
                     box17_1,
                     box18_1,
                     box19_1,
                     box20_1
              FROM   #tmp_w2_final
              ORDER  BY
                ideor_employee,
                ee_record_number;

            OPEN C_rollup;

            FETCH NEXT FROM C_rollup INTO @Ideor_Employee,
                                          @Ee_Record_Number,
                                          @Record_Number,
                                          @Is_First_State,
                                          @Is_Second_State,
                                          @Box15_State_1,
                                          @Box15_State_Id_1,
                                          @Er_Sui_Id_1,
                                          @Box16_1,
                                          @Box17_1,
                                          @Box18_1,
                                          @Box19_1,
                                          @Box20_1;

            WHILE @@FETCH_STATUS = 0
              BEGIN
                  IF (@Ee_Record_Number = 1
                       OR @Is_First_State = 1)
                    BEGIN
                        SET @L_Ideor_Employee = @Ideor_Employee;
                        SET @L_Ee_Record_Number = @Ee_Record_Number;
                        SET @L_Record_Number = @Record_Number;
                        SET @L_Is_First_State = @Is_First_State;
                        SET @L_Is_Second_State = @Is_Second_State;
                        SET @L_Box15_State_1 = @Box15_State_1;
                        SET @L_Box15_State_Id_1 = @Box15_State_Id_1;
                        SET @L_Er_Sui_Id_1 = @Er_Sui_Id_1;
                        SET @L_Box16_1 = @Box16_1;
                        SET @L_Box17_1 = @Box17_1;
                        SET @L_Box18_1 = @Box18_1;
                        SET @L_Box19_1 = @Box19_1;
                        SET @L_Box20_1 = @Box20_1;
                    END

                  IF @Is_Second_State = 1
                    BEGIN
                        UPDATE #tmp_w2_final
                        SET    box15_state_2 = @Box15_State_1,
                               box15_state_id_2 = @Box15_State_Id_1,
                               er_sui_id_2 = @Er_Sui_Id_1,
                               box16_2 = @Box16_1,
                               box17_2 = @Box17_1,
                               box18_2 = @Box18_1,
                               box19_2 = @Box19_1,
                               box20_2 = @Box20_1,
                               ee_record_number_2 = @Ee_Record_Number
                        WHERE  record_number = @L_Record_Number;
                    END;

                  SET @L_Ideor_Employee = @Ideor_Employee;
                  SET @L_Ee_Record_Number = @Ee_Record_Number;
                  SET @L_Record_Number = @Record_Number;
                  SET @L_Is_First_State = @Is_First_State;
                  SET @L_Is_Second_State = @Is_Second_State;
                  SET @L_Box15_State_1 = @Box15_State_1;
                  SET @L_Box15_State_Id_1 = @Box15_State_Id_1;
                  SET @L_Er_Sui_Id_1 = @Er_Sui_Id_1;
                  SET @L_Box16_1 = @Box16_1;
                  SET @L_Box17_1 = @Box17_1;
                  SET @L_Box18_1 = @Box18_1;
                  SET @L_Box19_1 = @Box19_1;
                  SET @L_Box20_1 = @Box20_1;

                  FETCH NEXT FROM C_rollup INTO @Ideor_Employee,
                                                @Ee_Record_Number,
                                                @Record_Number,
                                                @Is_First_State,
                                                @Is_Second_State,
                                                @Box15_State_1,
                                                @Box15_State_Id_1,
                                                @Er_Sui_Id_1,
                                                @Box16_1,
                                                @Box17_1,
                                                @Box18_1,
                                                @Box19_1,
                                                @Box20_1;
              END;

            CLOSE C_rollup;

            DEALLOCATE C_rollup;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.er_office_address_2 = #tmppayrollofficeinfo.er_office_address_2,
                   #tmp_w2_final.er_office_address_1 = #tmppayrollofficeinfo.er_office_address_1,
                   #tmp_w2_final.er_office_city = #tmppayrollofficeinfo.er_office_city,
                   #tmp_w2_final.er_office_state = #tmppayrollofficeinfo.er_office_state,
                   #tmp_w2_final.er_office_zip = #tmppayrollofficeinfo.er_office_zip,
                   #tmp_w2_final.er_office_country = #tmppayrollofficeinfo.er_office_country,
                   #tmp_w2_final.er_office_phone = #tmppayrollofficeinfo.er_office_phone,
                   #tmp_w2_final.er_office_fax = #tmppayrollofficeinfo.er_office_fax,
                   #tmp_w2_final.er_office_id = #tmppayrollofficeinfo.er_office_id
            FROM   #tmp_w2_final
                   JOIN #tmppayrollofficeinfo ON #tmp_W2_Final.ideor = #tmppayrollofficeinfo.ideor;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.fed_id = #tmppayrollcompanyinfo.fed_id,
                   #tmp_w2_final.er_legal_name = #tmppayrollcompanyinfo.er_legal_name,
                   #tmp_w2_final.er_corp_name = #tmppayrollcompanyinfo.er_corp_name,
                   #tmp_w2_final.er_dba_name = #tmppayrollcompanyinfo.er_dba_name,
                   #tmp_w2_final.er_address_2 = #tmppayrollcompanyinfo.er_address_2,
                   #tmp_w2_final.er_address_1 = #tmppayrollcompanyinfo.er_address_1,
                   #tmp_w2_final.er_city = #tmppayrollcompanyinfo.er_city,
                   #tmp_w2_final.er_state = #tmppayrollcompanyinfo.er_state,
                   #tmp_w2_final.er_zip = #tmppayrollcompanyinfo.er_zip,
                   #tmp_w2_final.er_country = #tmppayrollcompanyinfo.er_country
            FROM   #tmp_w2_final
                   JOIN #tmppayrollcompanyinfo ON #tmp_W2_Final.ideor = #tmppayrollcompanyinfo.eor_id;

            CREATE TABLE #sick_pay_adjustments
              (
                 ideor            INT,
                 pay_date         DATETIME,
                 ssn              VARCHAR(10),
                 ideor_employee   BIGINT,
                 box1_adjustment  DECIMAL(16, 2),
                 box2_adjustment  DECIMAL(16, 2),
                 box3_adjustment  DECIMAL(16, 2),
                 box4_adjustment  DECIMAL(16, 2),
                 box5_adjustment  DECIMAL(16, 2),
                 box6_adjustment  DECIMAL(16, 2),
                 box13_checked    CHAR(3),
                 box15            CHAR(2),
                 box16_adjustment DECIMAL(16, 2),
                 box17_adjustment DECIMAL(16, 2)
              );


			IF @P_Year = '2015'
			BEGIN

				INSERT INTO #sick_pay_adjustments
							(ideor,
							 pay_date,
							 ssn,
							 box1_adjustment,
							 box2_adjustment,
							 box3_adjustment,
							 box4_adjustment,
							 box5_adjustment,
							 box6_adjustment,
							 box13_checked,
							 box15,
							 box16_adjustment,
							 box17_adjustment)
				VALUES      (1,
							 '2015-12-31 00:00:00',
							 '011488864',
							 612,
							 0,
							 612,
							 37.94,
							 612,
							 8.88,
							 'X',
							 'NY',
							 612,
							 0);

				INSERT INTO #sick_pay_adjustments
							(ideor,
							 pay_date,
							 ssn,
							 box1_adjustment,
							 box2_adjustment,
							 box3_adjustment,
							 box4_adjustment,
							 box5_adjustment,
							 box6_adjustment,
							 box13_checked,
							 box15,
							 box16_adjustment,
							 box17_adjustment)
				VALUES      (1,
							 '2015-12-31 00:00:00',
							 '097800387',
							 1054,
							 0,
							 1054,
							 65.35,
							 1054,
							 15.30,
							 'X',
							 'NY',
							 1054,
							 0);

				INSERT INTO #sick_pay_adjustments
							(ideor,
							 pay_date,
							 ssn,
							 box1_adjustment,
							 box2_adjustment,
							 box3_adjustment,
							 box4_adjustment,
							 box5_adjustment,
							 box6_adjustment,
							 box13_checked,
							 box15,
							 box16_adjustment,
							 box17_adjustment)
				VALUES      (1,
							 '2015-12-31 00:00:00',
							 '146466287',
							 1224,
							 0,
							 1224,
							 75.89,
							 1224,
							 17.75,
							 'X',
							 'NY',
							 1224,
							 0);
			END;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box1 = #tmp_W2_Final.box1 + a.box1_adjustment,
                   #tmp_w2_final.box2 = #tmp_W2_Final.box2 + a.box2_adjustment,
                   #tmp_w2_final.box3 = #tmp_W2_Final.box3 + a.box3_adjustment,
                   #tmp_w2_final.box4 = #tmp_W2_Final.box4 + a.box4_adjustment,
                   #tmp_w2_final.box5 = #tmp_W2_Final.box5 + a.box5_adjustment,
                   #tmp_w2_final.box6 = #tmp_W2_Final.box6 + a.box6_adjustment,
                   #tmp_w2_final.box13 = LEFT(STUFF(RTRIM(#tmp_W2_Final.box13) + '000', 3, 1, 'X'), 3),
                   #tmp_w2_final.is_third_party_sick_pay = 1
            FROM   #tmp_w2_final
                   JOIN #sick_pay_adjustments a ON #tmp_W2_Final.ideor = a.ideor
                                                   AND #tmp_W2_Final.ssn = a.ssn

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box16_1 = #tmp_W2_Final.box16_1 + a.box16_adjustment,
                   #tmp_w2_final.box17_1 = #tmp_W2_Final.box17_1 + a.box17_adjustment
            FROM   #tmp_w2_final
                   JOIN #sick_pay_adjustments a ON #tmp_W2_Final.ideor = a.ideor
                                                   AND #tmp_W2_Final.ssn = a.ssn
                                                   AND #tmp_W2_Final.box15_state_1 = a.box15;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.box16_2 = #tmp_W2_Final.box16_2 + a.box16_adjustment,
                   #tmp_w2_final.box17_2 = #tmp_W2_Final.box17_2 + a.box17_adjustment
            FROM   #tmp_w2_final
                   JOIN #sick_pay_adjustments a ON #tmp_W2_Final.ideor = a.ideor
                                                   AND #tmp_W2_Final.ssn = a.ssn
                                                   AND #tmp_W2_Final.box15_state_2 = a.box15;

            SELECT k.ideor_employee,
                   MIN(pcg.work_start_date) work_start_date,
                   MIN(pcg.work_end_date) work_end_date
            INTO   #california_work_dates
            FROM   #tmp_eor_employee_id k
            JOIN   CapsPay.Ps_Pay_Sheet ps ON k.ideor_employee = ps.eor_employee_id
                                              AND ps.is_deleted = 0
            JOIN   CapsPay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                     AND tch.is_deleted = 0
            JOIN   (SELECT tcg.timecard_header_id AS Timecard_Header_Id,
                           tcg.work_start_date AS Work_Start_Date,
                           tcg.work_end_date AS Work_End_Date
                    FROM   CapsPay.Tc_Timecard_Gross tcg
                    WHERE  tcg.work_state = 'CA'
                           -- AND tcg.timecard_header_id = tch.timecard_header_id
                           AND tcg.is_deleted = 0
                    UNION ALL
                    SELECT tce.timecard_header_id,
                           tce.expense_date,
                           tce.expense_date
                    FROM   CapsPay.Tc_Expense tce
                    WHERE  tce.work_state = 'CA'
                           AND tce.is_deleted = 0
                    --AND tce.timecard_header_id = tch.timecard_header_id
                    UNION ALL
                    SELECT tco.timecard_header_id,
                           tco.other_pay_date,
                           tco.other_pay_date
                    FROM   CapsPay.Tc_Other_Pay tco
                    WHERE  tco.work_state = 'CA'
                           AND tco.is_deleted = 0
                   --AND tco.timecard_header_id = tch.timecard_header_id
                   ) pcg ON tch.timecard_header_id = pcg.timecard_header_id
            GROUP  BY
              k.ideor_employee;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.first_worked_in_california = CASE
                                                                WHEN work_start_date < work_end_date THEN
                                                                  work_start_date
                                                                ELSE
                                                                  work_end_date
                                                              END
            FROM   #tmp_w2_final
                   JOIN #california_work_dates ON #tmp_W2_Final.ideor_employee = #california_Work_Dates.ideor_employee
                                                  AND #tmp_W2_Final.ee_state = 'CA';

            SELECT k.ideor_employee,
                   MIN(pcg.work_start_date) work_start_date,
                   MIN(pcg.work_end_date) work_end_date
            INTO   #any_work_dates
            FROM   #tmp_eor_employee_id k
            JOIN   CapsPay.Ps_Pay_Sheet ps ON k.ideor_employee = ps.eor_employee_id
                                              AND ps.is_deleted = 0
            JOIN   CapsPay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                     AND tch.is_deleted = 0
            JOIN   (SELECT tcg.timecard_header_id AS Timecard_Header_Id,
                           tcg.work_start_date AS Work_Start_Date,
                           tcg.work_end_date AS Work_End_Date
                    FROM   CapsPay.Tc_Timecard_Gross tcg
                    WHERE  tcg.is_deleted = 0
                    UNION ALL
                    SELECT tce.timecard_header_id,
                           tce.expense_date,
                           tce.expense_date
                    FROM   CapsPay.Tc_Expense tce
                    WHERE  tce.is_deleted = 0
                    UNION ALL
                    SELECT tco.timecard_header_id,
                           tco.other_pay_date,
                           tco.other_pay_date
                    FROM   CapsPay.Tc_Other_Pay tco
                    WHERE  tco.is_deleted = 0) pcg ON pcg.timecard_header_id = tch.timecard_header_id
            GROUP  BY
              k.ideor_employee;

            UPDATE #tmp_w2_final
            SET    #tmp_w2_final.first_worked = CASE
                                                  WHEN work_start_date < work_end_date THEN
                                                    work_start_date
                                                  ELSE
                                                    work_end_date
                                                END
            FROM   #tmp_w2_final
                   JOIN #any_work_dates ON #tmp_W2_Final.ideor_employee = #any_Work_Dates.ideor_employee;



			UPDATE #tmp_w2_final SET box3 = 118500.00 WHERE (box3 between 118400 and 118600) and (box4 = 7347) ;






			/*
			DELETE 
			FROM #tmp_w2_final
			WHERE ee_state = 'PR'
			AND box15_state_1 = 'PR'
			AND ISNULL(box15_state_2, '') = '';
			
			DELETE 
			FROM #tmp_w2_final
			WHERE ee_state = 'VI'
			AND box15_state_1 = 'VI'
			AND ISNULL(box15_state_2, '') = '';

			DELETE 
			FROM #tmp_w2_final
			WHERE ee_state = 'PR'
			AND box15_state_2 = 'PR'
			AND ISNULL(box15_state_1, '') = '';

			DELETE 
			FROM #tmp_w2_final
			WHERE ee_state = 'VI'
			AND box15_state_2 = 'VI'
			AND ISNULL(box15_state_1, '') = '';
			*/

			-- UPDATE #tmp_w2_final SET box14a_amount = 106742 WHERE box14a_amount between 106742 and 106742 and box14a_amount = 960.68 and box14a_code = 'CASDI';


			/*
			SELECT DISTINCT ideor_employee INTO #ca_ee_list FROM #tmp_gross_wages WHERE work_state = 'CA';
			*/
			
			/* non-CA wages */
			/*
			SELECT DISTINCT ideor_employee 
			into #ee_remove_list
			from #tmp_w2_final
			WHERE (box15_state_1 = 'CA' OR box15_state_2 = 'CA')

			DELETE 
			FROM #tmp_w2_final
			FROM #tmp_w2_final 
			JOIN #ee_remove_list on #tmp_w2_final.ideor_employee = #ee_remove_list.ideor_employee;
			*/
			/*  CA only wages */
/*			
			SELECT DISTINCT ideor_employee 
			into #ee_remove_list
			from #tmp_w2_final
			WHERE (box15_state_1 = 'CA' OR box15_state_2 = 'CA')

			DELETE 
			FROM #tmp_w2_final WHERE ideor_employee NOT IN (SELECT DISTINCT ideor_employee FROM #ee_remove_list);
			SELECT * FROM capspay.eo_eor_employee_address where eor_employee_id = 1562736;


			update capspay.eo_eor_employee_address set state = 'PR' where eor_employee_id = 1562736;	
			*/
/* puerto rico */
		    -- DELETE FROM #tmp_w2_final WHERE ISNULL(ee_state, '') != 'PR';

            SELECT ideor,
                   ideor_employee,
                   ssn,
                   first_name,
                   last_name,
                   cinitial,
                   ee_address_1,
                   ee_address_2,
                   ee_city,
                   ee_state,
                   ee_zip,
                   ee_country,
                   ee_phone,
                   mail_address_1,
                   mail_address_2,
                   mail_city,
                   mail_state,
                   mail_zip,
                   mail_country,
                   mail_phone,
                   fed_id,
                   er_corp_name,
                   er_legal_name,
                   er_dba_name,
                   er_address_1,
                   er_address_2,
                   er_city,
                   er_state,
                   er_zip,
                   er_country,
                   er_office_id,
                   er_office_address_1,
                   er_office_address_2,
                   er_office_city,
                   er_office_state,
                   er_office_zip,
                   er_office_country,
                   er_office_phone,
                   er_office_fax,
                   'JACK BAUZON                               ' AS contact_name,
                   'jack.bauzon@castandcrew.com               ' AS contact_e_mail,
                   box1,
                   box2,
                   box3,
                   box4,
                   box5,
                   box6,
                   box7,
                   box8,
                   box9,
                   box10,
                   box11,
                   box12a_code,
                   box12a_amount,
                   box12b_code,
                   box12b_amount,
                   box12c_code,
                   box12c_amount,
                   box12d_code,
                   box12d_amount,
                   box12e_code,
                   box12e_amount,
                   box13,
                   box14a_code,
                   box14a_amount,
                   box14b_code,
                   box14b_amount,
                   box14c_code,
                   box14c_amount,
                   box14d_code,
                   box14d_amount,
                   box14e_code,
                   box14e_amount,
                   box14f_code,
                   box14f_amount,
                   box14g_code,
                   box14g_amount,
                   box14h_code,
                   box14h_amount,
                   box15_state_1,
                   box15_state_id_1,
                   box16_1,
                   box17_1,
                   box18_1,
                   box19_1,
                   box20_1,
                   box15_state_2,
                   box15_state_id_2,
                   box16_2,
                   box17_2,
                   box18_2,
                   box19_2,
                   box20_2,
                   @P_Year AS w2_year,
                   is_reissued,
                   is_static,
                   is_retirement_plan,
                   is_statutory_employee,
                   is_third_party_sick_pay,
                   is_first_state,
                   is_second_state,
                   ee_record_number,
                   state_record_number,
                   first_worked,
                   first_worked_in_california
            FROM   #tmp_w2_final w2
            WHERE  (w2.ee_record_number % 2) = 1 
			/*
			AND (box20_1  in ('KYLOU',
					'LOU SCHOOL',
					'KYLEX',
					'KYLEX School',
					'MIDET',
					'MIGR',
					'MOKNC',
					'MOSTL',
					'OHAKR',
					'OHCAN',
					'OHCIN',
					'OHCLE',
					'OHCOL',
					'OHDAY',
					'OHTOL',
					'OH WEST',
					'PAACT32',
					'PALST 027451',
					'PALST 460302',
					'PAPHL')
					OR
					box20_2  in ('KYLOU',
					'LOU SCHOOL',
					'KYLEX',
					'KYLEX School',
					'MIDET',
					'MIGR',
					'MOKNC',
					'MOSTL',
					'OHAKR',
					'OHCAN',
					'OHCIN',
					'OHCLE',
					'OHCOL',
					'OHDAY',
					'OHTOL',
					'OH WEST',
					'PAACT32',
					'PALST 027451',
					'PALST 460302',
					'PAPHL')
					)
					*/
            ORDER  BY
              w2.ssn,
              w2.ideor_employee,
              w2.ee_record_number;






        END


--		SELECT * FROM #tmp_deductions;

	
		IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE table_name = 'la_sit' and TABLE_SCHEMA = 'zz_tables')
			DROP TABLE zz_tables.w2_federal_static

		IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE table_name = 'la_sit_exclude' and TABLE_SCHEMA = 'zz_tables')
			DROP TABLE zz_tables.w2_federal_static
		
		IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE table_name = 'w2_federal_static' and TABLE_SCHEMA = 'zz_tables')
			DROP TABLE zz_tables.w2_federal_static
		

		IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE table_name = 'w2_state_static' and TABLE_SCHEMA = 'zz_tables')
			DROP TABLE zz_tables.w2_state_static

		IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE table_name = 'w2_local_static' and TABLE_SCHEMA = 'zz_tables')
			DROP TABLE zz_tables.w2_local_static

		IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE table_name = 'w2_box10_static' and TABLE_SCHEMA = 'zz_tables')
			DROP TABLE zz_tables.w2_box10_static
		

		IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE table_name = 'w2_box12_static' and TABLE_SCHEMA = 'zz_tables')
			DROP TABLE zz_tables.w2_box12_static
		

		IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE table_name = 'w2_box14_static' and TABLE_SCHEMA = 'zz_tables')
			DROP TABLE zz_tables.w2_box14_static
		

		IF EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE table_name = 'w2_box11_static' and TABLE_SCHEMA = 'zz_tables')
			DROP TABLE zz_tables.w2_box11_static
		
  END 

