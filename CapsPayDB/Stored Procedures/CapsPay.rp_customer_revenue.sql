SET QUOTED_IDENTIFIER ON

GO

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_customer_revenue] 
												 @P_Corp              TINYINT,
                                                 @P_Office_Id         TINYINT,
                                                 @P_Parent_Client_Id  VARCHAR(Max),
                                                 @P_Client_Id         VARCHAR(Max),
                                                 @P_Project_Id        VARCHAR(Max),
                                                 @P_Invoice_From      BIGINT,
                                                 @P_Invoice_To        BIGINT,
                                                 @P_Invoice_Date_From DATE,
                                                 @P_Invoice_Date_To   DATE,
                                                 @P_State_List        VARCHAR(150),
                                                 @P_Wc_Percent        DECIMAL(18, 2),
                                                 @P_Aggregate_By      VARCHAR(50),
                                                 @P_Break_By          VARCHAR(50),
                                                 @P_Eor_Id            TINYINT,
                                                 @P_User_Id           INT
AS
    SPROC:
	
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Office_Id VARCHAR(255)
      DECLARE @V_User_Name VARCHAR(255)
      DECLARE @V_Group_Concat_Max_Len VARCHAR(8000)
      DECLARE @V_Exsql VARCHAR(8000)
      DECLARE @V_Wcpct VARCHAR(8000)
      DECLARE @V_Param_String VARCHAR(8000)
      DECLARE @V_Sql NVARCHAR(Max);
	  DECLARE @V_Debug BIT = 1;


	  IF @V_Debug = 1 PRINT '1.';
      IF isnull(@P_Eor_Id, '') = '57' -- running from report designer, not Application
        BEGIN
            SET @P_Corp = '3'
            SET @P_Office_Id = NULL
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Invoice_From = NULL
            SET @P_Invoice_To = NULL
            SET @P_Invoice_Date_From = '2014-04-01'
            SET @P_Invoice_Date_To = '2014-04-30'
            SET @P_State_List = NULL
            SET @P_Wc_Percent = '2.25'
            SET @P_Aggregate_By = 'Corp'
            SET @P_Break_By = 'Client'
            SET @P_Eor_Id = '3'
            SET @P_User_Id = 1779
        END
/*



select count(*), file_name from capspay.pr_ar_invoice (nolock) group by file_name order by file_name
select * from capspay.pr_ar_invoice (nolock) where file_name = 'ar_CAPS_210930_2109302316.csv'
select * from capspay.pr_ar_invoice (nolock) where TYPE = 'Rebate' and file_name = 'ar_CAPS_210930_2109302316.csv'
select * from capspay.pr_ar_invoice (nolock) where TYPE = 'Rebate' and file_name = 'ar_CAPS_210930_2109302316.csv'

PENSION
select left(gl_account, 4) as gl_account, pay_code, sum(item_amount) item_amount from capspay.pr_ar_invoice (nolock) where pay_date between '2021-08-01' and '2021-08-31' and left(gl_account, 4) = '4850' group by left(gl_account, 4), pay_code
select left(gl_account, 4) as gl_account, pay_code, sum(item_amount) item_amount from capspay.pr_ar_invoice (nolock) where pay_date between '2021-09-01' and '2021-09-30' and item_type = 'Union Fringes' and left(gl_account, 1) = '4' group by left(gl_account, 4), pay_code

select invoice_num, left(gl_account, 4) as gl_account, pay_code, item_type, sum(Item_amount) item_amount from capspay.pr_ar_invoice (nolock) 
where invoice_num = 1001031125
-- pay_date between '2021-09-01' and '2021-09-30' and left(gl_account, 4) = '4850' and invoice_num = 1001031125
group by left(gl_account, 4) , pay_code, item_type, invoice_num
order by invoice_num
1001031125
8253.18

select * from tempdb..rp_customer_revenue 


select left(gl_account, 4) as gl_account, * from capspay.pr_ar_invoice (nolock) where pay_date between '2021-09-01' and '2021-09-30' and item_type = 'Union Fringes' and left(gl_account, 1) = '4' 
select left(gl_account, 4) as gl_account, * from capspay.pr_ar_invoice (nolock) where pay_date between '2021-09-01' and '2021-09-30' and item_type = 'Union Fringes' and left(gl_account, 1) != '4' 
#401005

select sum(item_amount) sum_amount
from capspay.pr_ar_invoice (nolock) where pay_date between '2021-08-01' and '2021-08-31' and item_type = 'Union Fringes';

select eor.corp_code, FORMAT(inv.pay_date, 'yyyy-MM') as gl_period, gl.oracle_gl_acct, left(inv.gl_account, 4) as caps_gl_account, gl.description, sum(item_amount) sum_amount
from capspay.pr_ar_invoice inv (nolock) 
left join capspay.pr_gl_acct gl (nolock)
on (inv.gl_account) = (gl.gl_acct)
and gl.is_deleted = 0
left join capspay.aa_eor eor (nolock)
on inv.eor_id = eor.eor_id
and eor.is_deleted = 0
where pay_date between '2021-08-01' and '2021-08-31' and item_type = 'Union Fringes'
group by eor.corp_code, left(gl_account, 4), gl.description, gl.oracle_gl_acct, FORMAT(inv.pay_date, 'yyyy-MM') 
order by eor.corp_code, left(gl_account, 4), gl.description, gl.oracle_gl_acct, FORMAT(inv.pay_date, 'yyyy-MM') 

select eor.corp_code, inv.gl_account, sum(item_amount) sum_amount
from capspay.pr_ar_invoice inv (nolock) 
left join capspay.aa_eor eor (nolock)
on inv.eor_id = eor.eor_id
where pay_date between '2021-09-01' and '2021-09-30' and item_type = 'Union Fringes'
group by eor.corp_code, gl_account
order by eor.corp_code, gl_account


select * from capspay.pr_gl_acct where left(gl_acct, 2) LIKE '48%' ORDER by gl_acct


alter TABLE [CapsPay].[Pr_Gl_Acct]
add [Oracle_Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL;

alter TABLE [CapsPay].[Pr_Gl_Acct]
add [Oracle_Extras_Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL

UPDATE Capspay.pr_gl_acct SET Oracle_GL_Acct = '104001', Updated_By =707, Updated_On=GETDATE() WHERE left(gl_acct, 4) ='1005';
UPDATE Capspay.pr_gl_acct SET Oracle_Extras_GL_Acct = '', Updated_By =707, Updated_On=GETDATE() WHERE left(gl_acct, 4) ='1005' AND LTRIM(RTRIM('')) != '';





select * from capspay.pr_gl_acct where oracle_gl_acct = '440015'   -- 4850
select * from capspay.pr_gl_acct where is_deleted = 0 and oracle_gl_acct = '440025'
select * from capspay.pr_gl_acct where is_deleted = 0 and gl_acct like '4012%'
select * from capspay.pr_gl_acct where is_deleted = 0 and description like '%advance%';
select * from capspay.pr_gl_acct where is_deleted = 0 order by gl_acct;
select * from capspay.pr_gl_acct where oracle_gl_acct = '401005'   -- 4020 and 4060
select * from capspay.pr_gl_acct where oracle_gl_acct = '440025'   -- 4012
select * from capspay.pr_gl_acct where oracle_gl_acct = '401005'   -- 4012
select * from capspay.pr_gl_acct where left(gl_acct,4) = '4330'   -- 4012
select * from capspay.pr_gl_acct where left(gl_acct,4) IN ('4012', '4015')
select * from capspay.pr_pay_type where is_deleted = 0 and (left(rev_mask, 4) = '4012' OR left(rev_mask_corp, 4) = '4012')
select * from capspay.pr_deduction_type where is_deleted = 0 and (left(gl_acct, 4) = '4012') or deduction_type = 'PD'

select eor_id, left(gl_account, 4) as gl_account, sum(item_amount) item_amount from capspay.pr_ar_invoice (nolock) where pay_date between '2021-08-01' and '2021-08-31' and left(gl_account, 4) = '4012'  group by left(gl_account, 4), eor_id
select eor_id, left(gl_account, 4) as gl_account, sum(item_amount) item_amount from capspay.pr_ar_invoice (nolock) where pay_date between '2021-08-01' and '2021-08-31' and (left(gl_account, 4) = '4020' or left(gl_account, 4) = '4060')  group by left(gl_account, 4), eor_id

select eor_id, sum(item_amount) item_amount
from
(
select * from capspay.pr_ar_invoice (nolock) where pay_date between '2021-08-01' and '2021-08-31' and (left(gl_account, 4) = '4012')  and eor_id = 1
) list
group by eor_id
select * from capspay.pr_pay_type where is_deleted = 0


5:12 qa
select ig.pay_date, ig.invoice_group_id, ig.eor_id, tch.timecard_header_id , tch.batch_id, tcg.g_gross, tcg.rev_mask, tcg.rev_mask_corp, tcg.exp_mask, tcg.exp_mask_corp
from capspay.pr_invoice_group ig (nolock)
join capspay.ps_pay_sheet ps (nolock)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
and ig.pay_date between '2021-08-01' and '2021-08-31'
join capspay.tc_timecard_header tch (nolock)
on ps.pay_sheet_id = tch.pay_sheet_id
and tch.is_deleted = 0
join CapsPay.vw_tc_timecard_gross tcg (nolock)
on tch.timecard_header_id = tcg.timecard_header_id
and tcg.is_deleted = 0
join capspay.pr_pay_type pt (nolock)
on tcg.pay_type_id = pt.pay_type_id
and pt.is_deleted = 0
and (
left(tcg.rev_mask,4) = '4012'
or left(tcg.rev_mask_corp,4) = '4012'
or left(tcg.exp_mask,4) = '4012'
or left(tcg.exp_mask_corp,4) = '4012'
or left(pt.rev_mask, 4) = '4012'
or left(pt.exp_mask, 4) = '4012'
or left(pt.rev_mask_corp, 4) = '4012'
or left(pt.exp_mask_corp, 4) = '4012'
)

4:45 qa
select ig.pay_date, ig.invoice_group_id, ig.eor_id, tch.timecard_header_id , tch.batch_id, tcg.g_gross, tcg.rev_mask, tcg.rev_mask_corp, tcg.exp_mask, tcg.exp_mask_corp
from capspay.pr_invoice_group ig (nolock)
join capspay.ps_pay_sheet ps (nolock)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
and ig.pay_date between '2021-08-01' and '2021-08-31'
join capspay.tc_timecard_header tch (nolock)
on ps.pay_sheet_id = tch.pay_sheet_id
and tch.is_deleted = 0
join CapsPay.vw_tc_timecard_gross tcg (nolock)
on tch.timecard_header_id = tcg.timecard_header_id
and tcg.is_deleted = 0
join capspay.pr_pay_type pt (nolock)
on tcg.pay_type_id = pt.pay_type_id
and pt.is_deleted = 0
and (
left(tcg.rev_mask,4) = '4012'
or left(tcg.rev_mask_corp,4) = '4012'
or left(pt.rev_mask, 4) = '4012'
or left(pt.rev_mask_corp, 4) = '4012'
)
2:06 qa
select ig.pay_date, ig.invoice_group_id, ig.eor_id, tch.timecard_header_id , tch.batch_id, tcg.g_gross, tcg.rev_mask, tcg.rev_mask_corp, pt.rev_mask, pt.rev_mask_corp
from capspay.pr_invoice_group ig (nolock)
join capspay.ps_pay_sheet ps (nolock)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
and ig.pay_date between '2021-08-01' and '2021-08-31'
join capspay.tc_timecard_header tch (nolock)
on ps.pay_sheet_id = tch.pay_sheet_id
and tch.is_deleted = 0
join CapsPay.vw_tc_timecard_gross tcg (nolock)
on tch.timecard_header_id = tcg.timecard_header_id
and tcg.is_deleted = 0
join capspay.pr_pay_type pt (nolock)
on tcg.pay_type_id = pt.pay_type_id
and pt.is_deleted = 0
and (
left(tcg.rev_mask,4) = '4012'
or left(tcg.rev_mask_corp,4) = '4012'
or left(pt.rev_mask, 4) = '4012'
or left(pt.rev_mask_corp, 4) = '4012'
)







where is_deleted = 0 and (left(rev_mask, 4) = '4012' OR left(rev_mask_corp, 4) = '4012')


rebates: 4020-00-00, 4060-00-00
advances: 4012-00-00

select eor_id, left(gl_account, 4) as gl_account, sum(item_amount) item_amount from capspay.pr_ar_invoice (nolock) where pay_date between '2021-09-01' and '2021-09-30' and left(gl_account, 4) = '4850'  group by left(gl_account, 4), eor_id
select eor_id, left(gl_account, 4) as gl_account, sum(item_amount) item_amount from capspay.pr_ar_invoice (nolock) where pay_date between '2021-09-01' and '2021-09-30' and item_type = 'Union Fringes' and left(gl_account, 1) = '4'  group by left(gl_account, 4),eor_id
select * from tempdb..rp_customer_revenue

exec Capspay.rp_customer_revenue NULL,NULL,NULL,NULL,NULL,NULL,NULL,N'2021-08-01',N'2021-08-31',NULL,NULL,N'State',N'Client',N'1',N'707'

exec Capspay.rp_customer_revenue NULL,NULL,NULL,NULL,NULL,NULL,NULL,N'2021-08-31',N'2021-08-31',NULL,NULL,N'State',N'Client',N'1',N'707'

exec Capspay.rp_customer_revenue NULL,NULL,NULL,NULL,NULL,N'1001013581',N'1001013581',NULL,NULL,NULL,NULL,N'State',N'Client',N'1',N'707'

#advances
exec Capspay.rp_customer_revenue NULL,NULL,NULL,NULL,NULL,N'1001017782',N'1001017782',NULL,NULL,NULL,NULL,N'State',N'Client',N'1',N'707'

exec Capspay.rp_customer_revenue NULL,NULL,NULL,NULL,NULL,N'1001019606',N'1001019606',NULL,NULL,NULL,NULL,N'State',N'Client',N'1',N'707'

exec Capspay.rp_customer_revenue
 @P0 ,
 @P1 ,
 @P2 ,
 @P3 ,
 @P4 ,
 @P5 ,
 @P6 ,
 @P7 ,
 @P8 ,
 @P9 ,
 @P10 ,
 @P11 ,
 @P12 ,
 @P13 ,
 @P14


DECLARE @RC int
DECLARE @P_Corp tinyint=3
DECLARE @P_Office_Id tinyint
DECLARE @P_Parent_Client_Id varchar(max)
DECLARE @P_Client_Id varchar(max)
DECLARE @P_Project_Id varchar(max)
DECLARE @P_Invoice_From bigint -- = 1001013581 -- 1001031125 -- =1001026155
DECLARE @P_Invoice_To bigint   -- = 1001013581 -- 1001031125  -- =1001026155
DECLARE @P_Invoice_Date_From date ='2021-08-01'
DECLARE @P_Invoice_Date_To date ='2021-08-31'
DECLARE @P_State_List varchar(150)
DECLARE @P_Wc_Percent decimal(18,2)
DECLARE @P_Aggregate_By varchar(50)='Corp'
DECLARE @P_Break_By varchar(50)='Invoice'
DECLARE @P_Eor_Id tinyint=3
DECLARE @P_User_Id int=707

EXECUTE @RC = [CapsPay].[rp_customer_revenue] 
   @P_Corp
  ,@P_Office_Id
  ,@P_Parent_Client_Id
  ,@P_Client_Id
  ,@P_Project_Id
  ,@P_Invoice_From
  ,@P_Invoice_To
  ,@P_Invoice_Date_From
  ,@P_Invoice_Date_To
  ,@P_State_List
  ,@P_Wc_Percent
  ,@P_Aggregate_By
  ,@P_Break_By
  ,@P_Eor_Id
  ,@P_User_Id
GO


DECLARE @RC int
DECLARE @P_Corp tinyint=1
DECLARE @P_Office_Id tinyint
DECLARE @P_Parent_Client_Id varchar(max)
DECLARE @P_Client_Id varchar(max)
DECLARE @P_Project_Id varchar(max)
DECLARE @P_Invoice_From bigint -- =1001031125 -- =1001026155
DECLARE @P_Invoice_To bigint  -- =1001031125  -- =1001026155
DECLARE @P_Invoice_Date_From date='2021-09-01'
DECLARE @P_Invoice_Date_To date='2021-09-30'
DECLARE @P_State_List varchar(150)
DECLARE @P_Wc_Percent decimal(18,2)
DECLARE @P_Aggregate_By varchar(50)='Corp'
DECLARE @P_Break_By varchar(50)='Invoice'
DECLARE @P_Eor_Id tinyint=1
DECLARE @P_User_Id int=707

EXECUTE @RC = [CapsPay].[rp_customer_revenue] 
   @P_Corp
  ,@P_Office_Id
  ,@P_Parent_Client_Id
  ,@P_Client_Id
  ,@P_Project_Id
  ,@P_Invoice_From
  ,@P_Invoice_To
  ,@P_Invoice_Date_From
  ,@P_Invoice_Date_To
  ,@P_State_List
  ,@P_Wc_Percent
  ,@P_Aggregate_By
  ,@P_Break_By
  ,@P_Eor_Id
  ,@P_User_Id
GO



*/
      --  -----------------------------------
      --  Temp tables/variables 
      --  -----------------------------------
      IF OBJECT_ID('tempdb..#tmp_keys') IS NOT NULL
        DROP TABLE #tmp_keys

      IF OBJECT_ID('tempdb..#tmpInv') IS NOT NULL
        DROP TABLE #tmpinv

      IF OBJECT_ID('tempdb..#tmpInv1') IS NOT NULL
        DROP TABLE #tmpinv1

      IF OBJECT_ID('tempdb..#tmpInv2') IS NOT NULL
        DROP TABLE #tmpinv2

      IF OBJECT_ID('tempdb..#tmpAgg') IS NOT NULL
        DROP TABLE #tmpagg

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx

      IF OBJECT_ID('tempdb..#agg_rs') IS NOT NULL
        DROP TABLE #agg_rs

      IF OBJECT_ID('tempdb..#final_rs') IS NOT NULL
        DROP TABLE #final_rs

      IF OBJECT_ID('tempdb..#tmp_gl_overhead_type') IS NOT NULL
        DROP TABLE #tmp_gl_overhead_type

      IF OBJECT_ID('tempdb..#tmp_gross_work_states') IS NOT NULL
        DROP TABLE #tmp_gross_work_states

      IF OBJECT_ID('tempdb..#tmp_Work_States') IS NOT NULL
        DROP TABLE #tmp_work_states

      IF OBJECT_ID('tempdb..#tmpClients') IS NOT NULL
        DROP TABLE #tmpclients

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

      IF OBJECT_ID('tempdb..#tmp_parent_client_id') IS NOT NULL
        DROP TABLE #tmp_parent_client_id

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      IF OBJECT_ID('tempdb..#tmp_advances') IS NOT NULL
        DROP TABLE #tmp_advances

      IF OBJECT_ID('tempdb..#tmp_rebates') IS NOT NULL
        DROP TABLE #tmp_rebates

      IF OBJECT_ID('tempdb..#tmp_tch_keys') IS NOT NULL
        DROP TABLE #tmp_tch_keys

      IF OBJECT_ID('tempdb..#tmp_exclude_gl_accounts') IS NOT NULL
        DROP TABLE #tmp_exclude_gl_accounts

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @V_Sql='INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      CREATE TABLE #tmp_parent_client_id
        (
           parent_client_id INT
        )

      SET @V_Sql='INSERT INTO #tmp_parent_client_id Select '
                 + REPLACE(@P_Parent_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @V_Sql='INSERT INTO #tmp_project_id Select '
                 + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @V_Sql

      SET @V_Office_Id = (SELECT office_id
                          FROM   Capspay.Ax_Office
                          WHERE  office_id = @P_Office_Id
                                 AND is_deleted = 0)
      SET @V_User_Name = (SELECT concat(isnull(usr.first_name, ''), ' ', isnull(usr.last_name, ''))
                          FROM   Capspay.Sys_Security_User usr
                          WHERE  usr.security_user_id = @P_User_Id)

      CREATE TABLE #tmpclients
        (
           client_id VARCHAR(15)
        )

      IF @P_Parent_Client_Id IS NOT NULL
        BEGIN
            INSERT INTO #tmpclients
            SELECT DISTINCT
                   @P_Parent_Client_Id AS client_id
            FROM   Capspay.Cl_Client
            WHERE  client_parent_id IN (SELECT client_parent_id
                                        FROM   Capspay.Cl_Client
                                        WHERE  client_parent_id IN (SELECT *
                                                                    FROM   #tmp_parent_client_id))
            UNION ALL
            SELECT DISTINCT
                   client_id
            FROM   Capspay.Cl_Client
            WHERE  client_parent_id IN (SELECT client_parent_id
                                        FROM   Capspay.Cl_Client
                                        WHERE  client_parent_id IN (SELECT *
                                                                    FROM   #tmp_parent_client_id))
                   AND (@P_Client_Id IS NULL
                         OR client_id IN (SELECT *
                                          FROM   #tmp_client_id))
        END
      ELSE
        BEGIN
            INSERT INTO #tmpclients
            SELECT client_id
            FROM   Capspay.Cl_Client
            WHERE  client_id IN (SELECT *
                                 FROM   #tmp_client_id)
        END

      CREATE TABLE #tmp_keys
        (
           idinvoice_group BIGINT,
           client_id       BIGINT,
           pay_sheet_id    BIGINT,
           ideor_employee  BIGINT,
           ssn             VARCHAR(15),
           ssn_masked      VARCHAR(15),
           employee_number VARCHAR(45),
           employee_name   VARCHAR(100),
           corp_name       VARCHAR(50),
           corp_number     VARCHAR(15),
           employee_type   VARCHAR(200),
		   work_state      VARCHAR(50)
        )

      CREATE INDEX Ix_idinvoice_group
        ON #tmp_keys(idinvoice_group)

      CREATE INDEX Ix_pay_sheet_id
        ON #tmp_keys(pay_sheet_id)

      CREATE TABLE #tmptx
        (
           idinvoice_group     BIGINT,
           pay_sheet_id        BIGINT,
           state               VARCHAR(20),
           nontaxable_gross    DECIMAL(20, 2),
           taxable_gross       DECIMAL(20, 2),
           corp_gross          DECIMAL(20, 2),
           artist_gross        DECIMAL(20, 2),
           total_gross         DECIMAL(20, 2),
           billable_deductions DECIMAL(20, 2),
           wc_fee              DECIMAL(20, 2),
           tax_fee             DECIMAL(20, 2),
           other_fee           DECIMAL(20, 2),
           wc_cost             DECIMAL(20, 2),
           tax_cost            DECIMAL(20, 2),
           phw                 DECIMAL(20, 2),
           postage             DECIMAL(20, 2),
		   advances             DECIMAL(20, 2),
		   rebates              DECIMAL(20, 2),
		   timecard_header_id   BIGINT,
		   batch_type           VARCHAR(30),
		   item_type            VARCHAR(100),
		   lia_gl_acct          VARCHAR(30),
		   gl_account           VARCHAR(30)
        )

      CREATE INDEX Ix_idinvoice_group
        ON #tmptx(idinvoice_group)

      CREATE INDEX Ix_pay_sheet_id
        ON #tmptx(pay_sheet_id)

      --	final resultset
      CREATE TABLE #final_rs
        (
           eor_name              VARCHAR(50),
           aggregate_by_1        VARCHAR(150),
           aggregate_by_1_header VARCHAR(50),
           aggregate_by_2        VARCHAR(150),
           aggregate_by_2_header VARCHAR(50),
           product_line          VARCHAR(50),
           office_name           VARCHAR(50),
           am_customer_num       VARCHAR(25),
           client_name           VARCHAR(150),
           first_invoice         DATE,
           project_name          VARCHAR(150),
           invoice_numbers       VARCHAR(4000),
           ideor_employee        VARCHAR(20),
           ssn                   VARCHAR(10),
           ssn_masked            VARCHAR(11),
           employee_number       VARCHAR(45),
           employee_name         VARCHAR(100),
           corp_name             VARCHAR(150),
           corp_number           VARCHAR(11),
           employee_type         VARCHAR(200),
           taxable_gross         DECIMAL(20, 2),
           corp_gross            DECIMAL(20, 2),
           artist_gross          DECIMAL(20, 2),
           total_compensation    DECIMAL(20, 2),
           nontaxable_gross      DECIMAL(20, 2),
           tax_fee               DECIMAL(20, 2),
           wc_fee                DECIMAL(20, 2),
           other_fee             DECIMAL(20, 2),
           total_fee             DECIMAL(20, 2),
           tax_cost              DECIMAL(20, 2),
           wc_cost               DECIMAL(20, 2),
           total_cost            DECIMAL(20, 2),
           project_count         DECIMAL(20, 2),
           username              VARCHAR(50),
           logo_path             VARCHAR(200),
           paramstr              VARCHAR(4000),
           phw                   DECIMAL(20, 2),
		   postage               DECIMAL(20, 2),
		   advances             DECIMAL(20, 2),
		   rebates             DECIMAL(20, 2)
        )

      IF @P_Eor_Id IS NULL
        BEGIN
            SELECT *
            FROM   #final_rs

            RETURN
        END

		IF @V_Debug = 1 PRINT '2.';

		select glacct_id, gl_acct, description 
		into #tmp_exclude_gl_accounts 
		from capspay.pr_gl_acct where is_deleted = 0 and (gl_acct like '2230-%' or gl_acct like '2540-%' or gl_acct like '2542-%' or gl_acct like '2610-%' or gl_acct like '2620-%' or gl_acct like '2640-%' or gl_acct like '2650-%' or gl_acct like '2720-%' );

		select glacct_id, gl_acct, description 
		into #tmp_include_gl_accounts 
		from capspay.pr_gl_acct where is_deleted = 0 and (gl_acct like '4020-%' or gl_acct like '4060-%' or gl_acct like '4012-%');

      --	account matrix for batch fees and adjustment batches

/*	   
	   select gl.*, ot.*
	   from
	   (select * from capspay.pr_gl_acct gl where gl.Is_Deleted = 0 and gl.gl_acct in ('4810-00-00', '4310-00-00','4210-00-00','4215-00-00','4220-00-00','4250-00-00','4270-00-00','4010-00-00','1160-00-00',
			'8351-00-00',
			'2495-NY-00',
			'4015-00-00')
		) gl
		left join capspay.Cc_Overhead_Type ot on gl.Overhead_Type_Id = ot.Overhead_Type_Id and ot.Is_Deleted=0

		select distinct gl.Gl_Acct as acct_id, 'POST' as overhead_type from capspay.Cf_Fee_Type ft join capspay.Pr_Gl_Acct gl on ft.glacct_Id = gl.glacct_Id and ft.is_deleted = 0 and gl.Is_Deleted = 0 and ft.Description like '%POST%'
		select distinct gl.Gl_Acct as acct_id, 'HAND' as overhead_type from capspay.Cf_Fee_Type ft join capspay.Pr_Gl_Acct gl on ft.glacct_Id = gl.glacct_Id and ft.is_deleted = 0 and gl.Is_Deleted = 0 and ft.Description like '%hand%'
		select distinct gl.Gl_Acct as acct_id, 'FICA' as overhead_type from capspay.Cf_Fee_Type ft join capspay.Pr_Gl_Acct gl on ft.glacct_Id = gl.glacct_Id and ft.is_deleted = 0 and gl.Is_Deleted = 0 and ft.Description like '%FICA%'
		select distinct gl.Gl_Acct as acct_id, 'WC' as overhead_type from capspay.Cf_Fee_Type ft join capspay.Pr_Gl_Acct gl on ft.glacct_Id = gl.glacct_Id and ft.is_deleted = 0 and gl.Is_Deleted = 0 and ft.Description like '%WORKERS%'
		select distinct gl.Gl_Acct as acct_id, 'MED' as overhead_type, FT.Description from capspay.Cf_Fee_Type ft join capspay.Pr_Gl_Acct gl on ft.glacct_Id = gl.glacct_Id and ft.is_deleted = 0 and gl.Is_Deleted = 0 and ft.Description like '%MEDICAR%'
		select distinct gl.Gl_Acct as acct_id, 'FUI' as overhead_type, FT.Description from capspay.Cf_Fee_Type ft join capspay.Pr_Gl_Acct gl on ft.glacct_Id = gl.glacct_Id and ft.is_deleted = 0 and gl.Is_Deleted = 0 and (ft.Description like '%FUI%' OR ft.Description like '%FUTA%')
		select distinct gl.Gl_Acct as acct_id, 'SUI' as overhead_type, FT.Description from capspay.Cf_Fee_Type ft join capspay.Pr_Gl_Acct gl on ft.glacct_Id = gl.glacct_Id and ft.is_deleted = 0 and gl.Is_Deleted = 0 and (ft.Description like '%SUI%' OR ft.Description like '%SUTA%')
		select distinct gl.Gl_Acct as acct_id, 'SDI' as overhead_type, FT.Description from capspay.Cf_Fee_Type ft join capspay.Pr_Gl_Acct gl on ft.glacct_Id = gl.glacct_Id and ft.is_deleted = 0 and gl.Is_Deleted = 0 and (ft.Description like '%SDI%' OR ft.Description like '%STATE DISABILITY%')
*/
	IF @V_Debug = 1 PRINT '3.';
      SELECT *
	        INTO   #tmp_gl_overhead_type
      FROM   (SELECT '4810-00-00' AS acct_id,
                     'HAND' AS overhead_type
              UNION
              SELECT '4310-00-00',
                     'WC'
              UNION
              SELECT '4210-00-00',
                     'FICA'
              UNION
              SELECT '4215-00-00',
                     'MED'
              UNION
              SELECT '4220-00-00',
                     'FUI'
              UNION
              SELECT '4250-00-00',
                     'SUI'
              UNION
              SELECT '4270-00-00',
                     'SDI'
              UNION
              SELECT '4010-00-00',
                     'Other'
              UNION
              SELECT '1160-00-00',
                     'Other'
              UNION
              SELECT '8351-00-00',
                     'Other'
              UNION
              SELECT '2495-NY-00',
                     'Other'
              UNION
              SELECT '4015-00-00',
                     'Other'
			  UNION
				select distinct gl.Gl_Acct as acct_id, 
					'HAND' as overhead_type 
					from capspay.Cf_Fee_Type ft join capspay.Pr_Gl_Acct gl on ft.glacct_Id = gl.glacct_Id and ft.is_deleted = 0 and gl.Is_Deleted = 0 and ft.Description like '%hand%'
			  UNION
				select distinct gl.Gl_Acct as acct_id, 
					'POST' as overhead_type 
					from capspay.Cf_Fee_Type ft join capspay.Pr_Gl_Acct gl on ft.glacct_Id = gl.glacct_Id and ft.is_deleted = 0 and gl.Is_Deleted = 0 and ft.Description like '%POSTA%'
					 ) AS TabAl -- s/b other local/state taxes
      --  -----------------------------------
      --  check parameters
      --  -----------------------------------
      --  WorkState can be comma-separated list
      --  Convert to temp table
      CREATE TABLE #tmp_work_states
        (
           paramvalue VARCHAR(50)
        )

      IF @P_State_List IS NOT NULL
        BEGIN
            SET @V_Sql = 'INSERT INTO #tmp_Work_States Select '
                         + ''''
                         + REPLACE(@P_State_List, ',', ''' UNION ALL SELECT ''')
                         + ''''

            EXECUTE (@V_Sql)
        END

      --  check WC percentage
      SET @V_Wcpct = CAST(0 AS DECIMAL(5, 2))

      IF isnull(@P_Wc_Percent, '0') != '0'
        SET @V_Wcpct = ((CAST(@P_Wc_Percent AS DECIMAL(10, 2))) / 100)

      IF @P_Break_By IS NULL
        SET @P_Break_By = 'Client'

      IF @P_Aggregate_By IS NULL
        SET @P_Aggregate_By = 'Corp'

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------
      SET @V_Param_String = ''

      IF @P_Corp IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Corp: ', (SELECT corp_name
                                                                 FROM   Capspay.Aa_Eor
                                                                 WHERE  eor_id = @P_Corp), ';    ')

      IF @P_Office_Id IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Office: ', (SELECT process_center_name
                                                                   FROM   Capspay.Ax_Office
                                                                   WHERE  office_id = @P_Office_Id), ';    ')

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Client : ', (SELECT STUFF((SELECT DISTINCT
                                                                                             concat(';', icl.am_customer_num)
                                                                                      FROM   Capspay.Cl_Client icl
                                                                                      JOIN   #tmp_client_id ON #tmp_Client_Id.client_id = icl.client_id
                                                                                      ORDER  BY
                                                                                       concat(';', icl.am_customer_num)
                                                                                      FOR Xml Path ('')), 1, 1, '') AS Client_name), ';    ')
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Project : ', (SELECT DISTINCT
                                                                                STUFF((SELECT DISTINCT
                                                                                              concat(';', icl.proj_name)
                                                                                       FROM   Capspay.Cl_Project icl
                                                                                       JOIN   #tmp_project_id ON #tmp_Project_Id.project_id = icl.project_id
                                                                                       ORDER  BY
                                                                                        concat(';', icl.proj_name)
                                                                                       FOR Xml Path ('')), 1, 1, '') AS Proj_Name), ';    ')
        END

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Invoice: ', @P_Invoice_From)

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', @P_Invoice_To, ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @V_Param_String = concat(@V_Param_String, 'Invoice Date: ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @V_Param_String = concat(@V_Param_String, ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_String = concat(@V_Param_String, ';    ')
        END

      IF @P_State_List IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Work State(s): ', @P_State_List, ';    ')

      IF @P_Wc_Percent IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'WC Percent: ', @P_Wc_Percent, ';    ')

      IF @P_Aggregate_By IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      IF @P_Break_By IS NOT NULL
        SET @V_Param_String = concat(@V_Param_String, 'Break By: ', @P_Break_By, ';    ')

		-- select * from capspay.cl_project_location where is_deleted = 0 order by 1 desc;
		IF @V_Debug = 1 PRINT '5.';
      IF(@P_State_List IS NOT NULL)
        BEGIN
            SELECT gl.*
            INTO   #tmp_gross_work_states
            FROM   (SELECT     tch.pay_sheet_id,
                               case when ISNULL(tcg.work_state, '') = '' THEN proj_loc.Country end as work_state
                    FROM       Capspay.Tc_Timecard_Header tch
                    INNER JOIN Capspay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                              AND tcd.is_deleted = 0
                    INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                AND tcg.is_deleted = 0
                    LEFT JOIN  Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id, tch.project_location_id)
                                                                       AND proj_loc.is_deleted = 0
                    INNER JOIN Capspay.Su_Location loc ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                          AND loc.is_deleted = 0
                    WHERE      tch.is_deleted = 0
                               AND (@P_State_List IS NULL
                                     OR (loc.loc_state IN (SELECT paramvalue
                                                           FROM   #tmp_work_states)))
                    UNION ALL
                    --Hour card expenses with no timecard day
                    SELECT     tch.pay_sheet_id,
                               case when ISNULL(tcg.work_state, '') = '' THEN proj_loc.Country end as work_state
                    FROM       Capspay.Tc_Timecard_Header tch
                    INNER JOIN CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                AND tcg.is_deleted = 0
                    LEFT JOIN  Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = isnull(tcg.project_location_id, tch.project_location_id)
                                                                       AND proj_loc.is_deleted = 0
                    INNER JOIN Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                          AND loc.is_deleted = 0
                    WHERE      tch.is_deleted = 0
                               AND tcg.timecard_day_id IS NULL
                               AND (@P_State_List IS NULL
                                     OR (loc.loc_state IN (SELECT paramvalue
                                                           FROM   #tmp_work_states)))
                    --Expenses
                    UNION ALL
                    SELECT     tch.pay_sheet_id,
                               case when isnull(loc.loc_state, '') = '' then loc.Country else loc.State end AS work_state
                    FROM       Capspay.Tc_Timecard_Header tch
                    INNER JOIN CapsPay.tc_expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                         AND tce.is_deleted = 0
                    LEFT JOIN  Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = isnull(tce.project_location_id, tch.project_location_id)
                                                                       AND proj_loc.is_deleted = 0
                    INNER JOIN Capspay.Su_Location loc ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                          AND loc.is_deleted = 0
                    WHERE      tch.is_deleted = 0
                               AND (@P_State_List IS NULL
                                     OR (loc.loc_state IN (SELECT paramvalue
                                                           FROM   #tmp_work_states)))
                    --Other Pay
                    UNION ALL
                    SELECT     tch.pay_sheet_id,
                               case when isnull(loc.loc_state, '') = '' then loc.Country else loc.Loc_State end AS work_state
                    FROM       Capspay.Tc_Timecard_Header tch
                    LEFT JOIN  Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id
                                                                       AND proj_loc.is_deleted = 0
                    INNER JOIN Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                          AND loc.is_deleted = 0
                    WHERE      tch.is_deleted = 0
                               AND (@P_State_List IS NULL
                                     OR (loc.loc_state IN (SELECT paramvalue
                                                           FROM   #tmp_work_states))))gl
			IF @V_Debug = 1 PRINT '6.';
            --  -----------------------------------
            --  Grab the keys
            --  -----------------------------------
            INSERT #tmp_keys
			(
				   idinvoice_group,
				   client_id,
				   pay_sheet_id,
				   ideor_employee,
				   ssn,
				   ssn_masked,
				   employee_number,
				   employee_name,
				   corp_name,
				   corp_number,
				   employee_type,
				   work_state
			)
            SELECT     DISTINCT
                       ig.invoice_group_id,
                       cl.client_id AS client_id,
                       isnull(ps.pay_sheet_id, 0) AS Pay_sheet_id,
                       emp.eor_employee_id AS ideor_employee,
                       empMaster.ssn AS SSN,
                       concat('xxx-xx-', SUBSTRING(empMaster.ssn, 6, 4)) AS SSN_masked,
                       empMaster.ssn AS employee_number,
                       concat((isnull(concat(empMaster.last_name, ', '), '')), isnull(empMaster.first_name, ''), (isnull(concat(' ', empMaster.middle_initial), ''))) AS employee_name,
                       loan_out.corp_name AS corp_name,
                       loan_out.fed_id AS corp_number,
                       emp_type.description AS employee_type,
					   case when isnull(ploc.state, '') = '' then ploc.Country else ploc.state end as work_state
            FROM       Capspay.Pr_Invoice_Group ig
            INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                              AND pb.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
            INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                  AND ps.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master empMaster ON empMaster.eor_employee_master_id = emp.eor_employee_master_id
            INNER JOIN Capspay.Aa_Employee_Type emp_type ON ps.employee_type_id = emp_type.employee_type_id
            INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                         AND tch.is_deleted = 0
            INNER JOIN Capspay.cl_project_location ploc ON tch.project_location_id = ploc.Project_Location_Id
                                                         AND ploc.is_deleted = 0
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON ps.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
            LEFT JOIN  #tmp_gross_work_states tcg ON ps.pay_sheet_id = tcg.pay_sheet_id
            INNER JOIN Capspay.Ax_Office office ON ig.office_id = office.office_id
            WHERE      (ig.eor_id = isnull(@P_Corp, ig.eor_id)
                        AND (@P_Office_Id IS NULL
                              OR (office.office_id = @V_Office_Id))
                        AND ((@P_Client_Id IS NULL
                              AND @P_Parent_Client_Id IS NULL)
                              OR cl.client_id IN (SELECT client_id
                                                  FROM   #tmpclients))
                        AND (@P_Project_Id IS NULL
                              OR (Proj.project_id IN (SELECT *
                                                      FROM   #tmp_project_id)))
                        AND (@P_Invoice_Date_From IS NULL
                              OR (ig.pay_date >= @P_Invoice_Date_From
                                  AND ig.pay_date <= @P_Invoice_Date_To))
                        AND (@P_Invoice_From IS NULL
                              OR (inv.invoice_num >= @P_Invoice_From
                                  AND inv.invoice_num <= @P_Invoice_To))
                        AND (tcg.work_state IN(SELECT paramvalue
                                               FROM   #tmp_work_states))
                        AND (ig.is_sent_to_accounting = 1
                              OR (@P_Invoice_From IS NOT NULL
                                  AND @P_Invoice_From = @P_Invoice_To))
                        AND ig.is_deleted = 0)
            UNION -- batch fees and fee-only batches
            SELECT     DISTINCT
                       ig.invoice_group_id,
                       cl.client_id AS client_id,
                       0 AS Pay_sheet_id,
                       0 AS ideor_employee,
                       '' AS SSN,
                       '' AS SSN_masked,
                       '' AS employee_number,
                       '' AS employee_name,
                       '' AS corp_name,
                       '' AS corp_number,
                       '' AS employee_type,
					   case when isnull(ploc.State, '') = '' then ploc.Country else ploc.state end as work_state
            FROM       Capspay.Pr_Invoice_Group ig
            INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                              AND pb.is_deleted = 0
            INNER JOIN Capspay.Pa_Batch_Billing billing ON pb.batch_id = billing.batch_id
                                                           AND billing.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
            INNER JOIN Capspay.Ax_Office office ON ig.office_id = office.office_id
			left join capspay.cl_project_location ploc on pb.project_location_id = ploc.project_location_id and ploc.is_deleted = 0
            WHERE      (ig.eor_id = isnull(@P_Corp, ig.eor_id)
                        AND (@P_Office_Id IS NULL
                              OR (office.office_id = @V_Office_Id))
                        AND ((@P_Client_Id IS NULL
                              AND @P_Parent_Client_Id IS NULL)
                              OR cl.client_id IN (SELECT client_id
                                                  FROM   #tmpclients))
                        AND (@P_Project_Id IS NULL
                              OR (Proj.project_id IN (SELECT *
                                                      FROM   #tmp_project_id)))
                        AND (@P_Invoice_Date_From IS NULL
                              OR (ig.pay_date >= @P_Invoice_Date_From
                                  AND ig.pay_date <= @P_Invoice_Date_To))
                        AND (@P_Invoice_From IS NULL
                              OR (inv.invoice_num >= @P_Invoice_From
                                  AND inv.invoice_num <= @P_Invoice_To))
                        AND @P_State_List IS NULL
                        AND (ig.is_sent_to_accounting = 1
                              OR (@P_Invoice_From IS NOT NULL
                                  AND @P_Invoice_From = @P_Invoice_To))
                        AND ig.is_deleted = 0)
        END
      ELSE
        BEGIN
            --  -----------------------------------
            --  Grab the keys
            --  -----------------------------------
            INSERT #tmp_keys
            SELECT     ig.invoice_group_id,
                       MAX(cl.client_id) AS client_id,
                       isnull(ps.pay_sheet_id, 0) AS Pay_sheet_id,
                       MAX(emp.eor_employee_id) AS ideor_employee,
                       MAX(empMaster.ssn) AS SSN,
                       concat('xxx-xx-', SUBSTRING(MAX(empMaster.ssn), 6, 4)) AS SSN_masked,
                       MAX(empMaster.ssn) AS employee_number,
                       concat((isnull(concat(MAX(empMaster.last_name), ', '), '')), isnull(MAX(empMaster.first_name), ''), (isnull(concat(' ', MAX(empMaster.middle_initial)), ''))) AS employee_name,
                       MAX(loan_out.corp_name) AS corp_name,
                       MAX(loan_out.fed_id) AS corp_number,
                       MAX(emp_type.description) AS employee_type,
					   MAX(ploc.state) as work_state
            FROM       Capspay.Pr_Invoice_Group ig
            INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                              AND pb.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
            INNER JOIN Capspay.Ps_Pay_Sheet ps ON ig.invoice_group_id = ps.invoice_group_id
                                                  AND ps.is_deleted = 0
            INNER JOIN Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master empMaster ON empMaster.eor_employee_master_id = emp.eor_employee_master_id
            INNER JOIN Capspay.Aa_Employee_Type emp_type ON ps.employee_type_id = emp_type.employee_type_id
            INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                         AND tch.is_deleted = 0
            INNER JOIN Capspay.cl_project_location ploc ON tch.project_location_id = ploc.Project_Location_Id
                                                         AND ploc.is_deleted = 0
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan_out ON ps.eor_loan_out_corp_id = loan_out.eor_loan_out_corp_id
            INNER JOIN Capspay.Ax_Office office ON ig.office_id = office.office_id
            WHERE      (ig.eor_id = isnull(@P_Corp, ig.eor_id)
                        AND (@P_Office_Id IS NULL
                              OR (office.office_id = @V_Office_Id))
                        AND ((@P_Client_Id IS NULL
                              AND @P_Parent_Client_Id IS NULL)
                              OR cl.client_id IN (SELECT client_id
                                                  FROM   #tmpclients))
                        AND (@P_Project_Id IS NULL
                              OR (Proj.project_id IN (SELECT *
                                                      FROM   #tmp_project_id)))
                        AND (@P_Invoice_Date_From IS NULL
                              OR (ig.pay_date >= @P_Invoice_Date_From
                                  AND ig.pay_date <= @P_Invoice_Date_To))
                        AND (@P_Invoice_From IS NULL
                              OR (inv.invoice_num >= @P_Invoice_From
                                  AND inv.invoice_num <= @P_Invoice_To))
                        AND (ig.is_sent_to_accounting = 1
                              OR (@P_Invoice_From IS NOT NULL
                                  AND @P_Invoice_From = @P_Invoice_To))
                        AND ig.is_deleted = 0)
            GROUP      BY
              ig.invoice_group_id,
              ps.pay_sheet_id
            UNION -- batch fees and fee-only batches
            SELECT     ig.invoice_group_id,
                       MAX(cl.client_id) AS client_id,
                       0 AS Pay_sheet_id,
                       0 AS ideor_employee,
                       '' AS SSN,
                       '' AS SSN_masked,
                       '' AS employee_number,
                       '' AS employee_name,
                       '' AS corp_name,
                       '' AS corp_number,
                       '' AS employee_type,
					   '' as work_state
            FROM       Capspay.Pr_Invoice_Group ig
            INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                              AND pb.is_deleted = 0
            INNER JOIN Capspay.Pa_Batch_Billing billing ON pb.batch_id = billing.batch_id
                                                           AND billing.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
            INNER JOIN Capspay.Ax_Office office ON ig.office_id = office.office_id
            WHERE      (ig.eor_id = isnull(@P_Corp, ig.eor_id)
                        AND (@P_Office_Id IS NULL
                              OR (office.office_id = @V_Office_Id))
                        AND ((@P_Client_Id IS NULL
                              AND @P_Parent_Client_Id IS NULL)
                              OR cl.client_id IN (SELECT client_id
                                                  FROM   #tmpclients))
                        AND (@P_Project_Id IS NULL
                              OR (Proj.project_id IN (SELECT *
                                                      FROM   #tmp_project_id)))
                        AND (@P_Invoice_Date_From IS NULL
                              OR (ig.pay_date >= @P_Invoice_Date_From
                                  AND ig.pay_date <= @P_Invoice_Date_To))
                        AND (@P_Invoice_From IS NULL
                              OR (inv.invoice_num >= @P_Invoice_From
                                  AND inv.invoice_num <= @P_Invoice_To))
                        AND @P_State_List IS NULL
                        AND (ig.is_sent_to_accounting = 1
                              OR (@P_Invoice_From IS NOT NULL
                                  AND @P_Invoice_From = @P_Invoice_To))
                        AND ig.is_deleted = 0)
            GROUP      BY
              ig.invoice_group_id
        END


		IF @V_Debug = 1 PRINT '7.';

      SELECT gl.*
      INTO   #tmp_gross_lines
      FROM   (SELECT     tch.pay_sheet_id,
                         case when isnull(tcg.work_state, '') = '' then proj_loc.Country else tcg.work_state end as work_state,
                         tcg.g_gross AS pay_amount,
                         tcg.pay_type_id,
						 tcg.Exp_Mask,
						 tcg.Exp_Mask_Corp,
						 tcg.Rev_Mask,
						 tcg.Rev_Mask_Corp
              FROM       CapsPay.tc_timecard_gross tcg
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                           AND tch.is_deleted = 0
              LEFT JOIN  Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tch.project_location_id)
                                                                 AND proj_loc.is_deleted = 0
              LEFT JOIN  Capspay.Su_Location loc ON loc.location_id = COALESCE(proj_loc.location_id, tcg.location_id)
                                                    AND loc.is_deleted = 0
              INNER JOIN #tmp_keys ON #tmp_Keys.pay_sheet_id = tch.pay_sheet_id
              WHERE      tcg.is_deleted = 0
                         AND (@P_State_List IS NULL
                               OR (tcg.work_state IN (SELECT paramvalue
                                                      FROM   #tmp_work_states)))
              --Expenses
              UNION ALL
              SELECT     tch.pay_sheet_id,
                         case when isnull(proj_loc.state, '') = '' then proj_loc.Country else proj_loc.state end AS work_state,
                         ROUND(tce.expense_amount, 2) AS pay_amount,
                         tce.pay_type_id,
						 tce.Exp_Mask,
						 tce.Exp_Mask_Corp,
						 tce.Rev_Mask,
						 tce.Rev_Mask_Corp
              FROM       CapsPay.tc_expense tce
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tce.timecard_header_id
                                                           AND tch.is_deleted = 0
              LEFT JOIN  Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = isnull(tce.project_location_id, tch.project_location_id)
                                                                 AND proj_loc.is_deleted = 0
              LEFT JOIN  Capspay.Su_Location loc ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                    AND loc.is_deleted = 0
              INNER JOIN #tmp_keys ON #tmp_Keys.pay_sheet_id = tch.pay_sheet_id
              WHERE      tce.is_deleted = 0
                         AND (@P_State_List IS NULL
                               OR (loc.loc_state IN (SELECT paramvalue
                                                     FROM   #tmp_work_states)))
              --Other Pay
              UNION ALL
              SELECT     tch.pay_sheet_id,
                         case when isnull(proj_loc.state, '') = '' then proj_loc.Country else proj_loc.state end AS work_state,
                         tco.other_pay_total_gross AS pay_amount,
                         tco.pay_type_id,
						 tco.Exp_Mask,
						 tco.Exp_Mask_Corp,
						 tco.Rev_Mask,
						 tco.Rev_Mask_Corp
              FROM       CapsPay.Tc_Other_Pay tco
              INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tco.timecard_header_id
                                                           AND tch.is_deleted = 0
              LEFT JOIN  Capspay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id
                                                                 AND proj_loc.is_deleted = 0
              LEFT JOIN  Capspay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                    AND loc.is_deleted = 0
              INNER JOIN #tmp_keys ON #tmp_Keys.pay_sheet_id = tch.pay_sheet_id
              WHERE      tco.is_deleted = 0
                         AND (@P_State_List IS NULL
                               OR (loc.loc_state IN (SELECT paramvalue
                                                     FROM   #tmp_work_states))))gl
		IF @V_Debug = 1 PRINT '8.';
		DELETE FROM #tmp_gross_lines where Rev_Mask in  (select gl_acct from #tmp_exclude_gl_accounts)
		DELETE FROM #tmp_gross_lines where Rev_Mask_Corp in  (select gl_acct from #tmp_exclude_gl_accounts)
		DELETE FROM #tmp_gross_lines where Exp_Mask in  (select gl_acct from #tmp_exclude_gl_accounts)
		DELETE FROM #tmp_gross_lines where Exp_Mask_Corp in  (select gl_acct from #tmp_exclude_gl_accounts)
		IF @V_Debug = 1 PRINT '9.';
      IF OBJECT_ID('tempdb..#tmpCli') IS NOT NULL
        DROP TABLE #tmpcli

      SELECT     cl.am_customer_num AS am_customer_num,
                 cl.client_id AS client_id,
                 cl.client_name AS client_name,
                 fixed_cl.fixed_client_name AS fixed_Client_Name,
                 fixed_cl.fixed_client_id AS fixed_client_id
      INTO       #tmpcli
      FROM       Capspay.Cl_Client cl
      INNER JOIN(SELECT     cl.am_customer_num,
                            cl.client_name AS fixed_Client_Name,
                            MAX(cl.client_id) AS fixed_client_id
                 FROM       Capspay.Cl_Client cl
                 INNER JOIN(SELECT     cl.am_customer_num,
                                       MAX(cl.updated_on) AS last_update_datetime
                            FROM       Capspay.Cl_Client cl
                            INNER JOIN Capspay.Cl_Project proj ON cl.client_id = proj.client_id
                                                                  AND proj.is_deleted = 0
                                                                  AND cl.is_deleted = 0
                            GROUP      BY
                             cl.am_customer_num
                            HAVING
                             COUNT(DISTINCT cl.client_name) > 1) cli_dups ON cl.am_customer_num = cli_dups.am_customer_num
                                                                             AND cl.updated_on = last_update_datetime
                 GROUP      BY
                  cl.am_customer_num,
                  cl.client_name) fixed_cl ON cl.am_customer_num = fixed_cl.am_customer_num

      CREATE INDEX Ix_tmpcli_idc
        ON #tmpcli(client_id)
		IF @V_Debug = 1 PRINT '10.';
      --	------------------------------------
      --  Invoice keys
      --	------------------------------------
      SELECT idinvoice_group,
             MAX(client_id) AS client_id
      INTO   #tmpinv
      FROM   #tmp_keys
      GROUP  BY
        #tmp_Keys.idinvoice_group -- ,client_id
      CREATE INDEX Ix_tmpinv_idi
        ON #tmpinv(idinvoice_group)

      CREATE INDEX Ix_tmpinv_idc
        ON #tmpinv(client_id)

      SELECT idinvoice_group,
             MAX(client_id) AS client_id
      INTO   #tmpinv2
      FROM   #tmp_keys
      GROUP  BY
        #tmp_Keys.idinvoice_group --,client_id

      CREATE INDEX Ix_tmpinv2_idi
        ON #tmpinv2(idinvoice_group)

      CREATE INDEX Ix_tmpinv2_idc
        ON #tmpinv2(client_id)

      SELECT     #tmpinv.client_id,
                 MIN(ig.pay_date) AS first_invoice
      INTO       #tmpinv1
      FROM       #tmpinv
      INNER JOIN Capspay.Cl_Project proj ON #tmpinv.client_id = proj.client_id
      INNER JOIN Capspay.Pa_Batch pb ON proj.project_id = pb.project_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      WHERE      ig.is_sent_to_accounting = 1
      GROUP      BY
        #tmpinv.client_id

      CREATE INDEX Ix_tmpinv1_idc
        ON #tmpinv1(client_id)

      SELECT     DISTINCT
                 tch.timecard_header_id
      INTO       #tmp_tch_keys
      FROM       #tmp_keys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmp_Keys.pay_sheet_id = tch.pay_sheet_id
                                                   AND tch.is_deleted = 0
		IF @V_Debug = 1 PRINT '11.';
      --  fringes
	  /*
	  select top 5 * from capspay.hg_schedule_occupation;
	  select top 5 * from capspay.hg_schedule;
	  select top 5 * from capspay.hg_contract;

	  select ig.eor_id, uloc.union_id, inv.invoice_num, tch.batch_id, -- tch.timecard_header_id, ps.pay_sheet_id, 
	  sum(fee.Fringe_Amount) as amount -- , frtype.Fringe_Type, frtype.fringe_sub_type
	  from capspay.pr_invoice_group ig (nolock)
	  join capspay.ps_pay_sheet ps (nolock)
	  on ig.Invoice_Group_Id = ps.Invoice_Group_Id
	  and ig.Is_Sent_To_Accounting = 1
	  and ps.is_deleted = 0
	  and ig.is_deleted = 0
	  and ig.pay_date between '2021-08-01' and '2021-08-31'
	  join capspay.tc_timecard_header tch  (nolock)
	  on ps.pay_sheet_id = tch.pay_sheet_id
	  and ps.is_deleted = 0
	  and tch.is_deleted = 0
	  join capspay.tc_fringe fee (nolock)
	  on tch.Timecard_Header_Id = fee.Timecard_Header_Id
	  and fee.is_deleted = 0
	  join capspay.hg_schedule_occupation occ (nolock)
	  on fee.schedule_occupation_id = occ.schedule_occupation_id
	  and occ.is_deleted = 0
	  join capspay.hg_schedule sch (nolock)
	  on occ.schedule_id = sch.schedule_id
	  and sch.is_deleted = 0
	  join capspay.hg_union_contract ucon (nolock)
	  on sch.union_contract_id = ucon.union_contract_id
	  and ucon.is_deleted = 0
--	  join capspay.hg_contract con (nolock)
--	  on ucon.contract_id = con.contract_id
--	  and con.is_deleted = 0
	  join capspay.ax_union_local uloc (nolock)
	  on ucon.union_local_id = uloc.union_local_id
	  and uloc.is_deleted = 0
	  join capspay.pa_batch ba (nolock)
	  on tch.batch_id = ba.batch_id
	  and ba.is_deleted = 0
	  join capspay.pr_invoice inv (nolock)
	  on ba.invoice_id = inv.invoice_id
	  and inv.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine (nolock) ON fee.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                  AND frLine.is_bill_to_client = 1
      INNER JOIN Capspay.Fr_Fringe_Type frType (nolock) ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
                                                  AND frType.is_deleted = 0
      --INNER JOIN Capspay.Su_Location sloc  (nolock) ON sloc.location_id = tch.location_id
      --                                      AND sloc.is_deleted = 0
      --INNER JOIN Capspay.Cl_Project_Location ploc  (nolock) ON ploc.project_location_id = tch.project_location_id
      --                                      AND ploc.is_deleted = 0
	  where inv.invoice_num = 1001013581
		group by -- tch.timecard_header_id, ps.pay_sheet_id, 
		-- frtype.Fringe_Type, , frtype.fringe_sub_type, 
		tch.batch_id, inv.invoice_num, ig.eor_id, uloc.union_id
		order by -- tch.timecard_header_id, ps.pay_sheet_id, 
		-- frtype.Fringe_Type, 
		tch.batch_id, inv.invoice_num, ig.eor_id




	  select ig.eor_id, uloc.union_id, inv.invoice_num, tch.batch_id, 
	  fee.*, frType.*
	  from capspay.pr_invoice_group ig (nolock)
	  join capspay.ps_pay_sheet ps (nolock)
	  on ig.Invoice_Group_Id = ps.Invoice_Group_Id
	  and ig.Is_Sent_To_Accounting = 1
	  and ps.is_deleted = 0
	  and ig.is_deleted = 0
	  and ig.pay_date between '2021-08-01' and '2021-08-31'
	  join capspay.tc_timecard_header tch  (nolock)
	  on ps.pay_sheet_id = tch.pay_sheet_id
	  and ps.is_deleted = 0
	  and tch.is_deleted = 0
	  join capspay.tc_fringe fee (nolock)
	  on tch.Timecard_Header_Id = fee.Timecard_Header_Id
	  and fee.is_deleted = 0
	  join capspay.hg_schedule_occupation occ (nolock)
	  on fee.schedule_occupation_id = occ.schedule_occupation_id
	  and occ.is_deleted = 0
	  join capspay.hg_schedule sch (nolock)
	  on occ.schedule_id = sch.schedule_id
	  and sch.is_deleted = 0
	  join capspay.hg_union_contract ucon (nolock)
	  on sch.union_contract_id = ucon.union_contract_id
	  and ucon.is_deleted = 0
--	  join capspay.hg_contract con (nolock)
--	  on ucon.contract_id = con.contract_id
--	  and con.is_deleted = 0
	  join capspay.ax_union_local uloc (nolock)
	  on ucon.union_local_id = uloc.union_local_id
	  and uloc.is_deleted = 0
	  join capspay.pa_batch ba (nolock)
	  on tch.batch_id = ba.batch_id
	  and ba.is_deleted = 0
	  join capspay.pr_invoice inv (nolock)
	  on ba.invoice_id = inv.invoice_id
	  and inv.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine (nolock) ON fee.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                  AND frLine.is_bill_to_client = 1
      INNER JOIN Capspay.Fr_Fringe_Type frType (nolock) ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
                                                  AND frType.is_deleted = 0
      --INNER JOIN Capspay.Su_Location sloc  (nolock) ON sloc.location_id = tch.location_id
      --                                      AND sloc.is_deleted = 0
      --INNER JOIN Capspay.Cl_Project_Location ploc  (nolock) ON ploc.project_location_id = tch.project_location_id
      --                                      AND ploc.is_deleted = 0
	  where inv.invoice_num = 1001013581


/*											*/

      select * from #tmp_tch_keys;

	  select timecard_header_id into #tmp_tch_keys from capspay.tc_timecard_header where timecard_header_id in (8129895,
8129899,
8129900,
8129901,
8129902,
8129903,
8129904,
8129905,
8129906,
8129907,
8129908,
8129909,
8129910,
8129911,
8129912,
8129913,
8129914,
8129915,
8129916,
8129917,
8129918,
8129919,
8129920,
8129921,
8129922,
8132212,
8132351,
8133178,
8133192,
8133197,
8133267,
8133272,
8133273,
8133290,
8133300,
8133303,
8133308,
8133316,
8133321,
8133342,
8133352,
8133382,
8133393,
8133405,
8133412,
8133419,
8133425,
8133432);


select * from Capspay.Fr_Fringe_Type where is_deleted = 0;
select * from capspay.tc_fringe where is_deleted = 0 
*/
IF @V_Debug = 1 PRINT '12.pension';
      INSERT #tmptx
             (idinvoice_group,
              pay_sheet_id,
              state,
              phw,
			  advances,
			  rebates,
			  item_type,
			  lia_gl_acct,
			  gl_account)
      SELECT    ps.invoice_group_id,
                 tch.pay_sheet_id,
                 case when isnull(ploc.state, '') ='' then ploc.country else ploc.state end AS state,
				 SUM((isnull(fee.fringe_amount, 0))) as phw,
				 0 as advances,
				 0 as rebates,
				 'Union Fringes' as item_type,
				 frType.Lia_Gl_Acct,
				 ''
--                 SUM(iif(iif(ps.employee_type_id = 2, 1, 0) = 0, fee.fringe_amount, 0)) AS taxable_gross,
--                 SUM(iif(iif(ps.employee_type_id = 2, 1, 0) = 1, fee.fringe_amount, 0)) AS corp_gross
--      select tch.Pay_Sheet_Id, tch.Timecard_Header_Id
      FROM       #tmp_tch_keys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmp_Tch_Keys.timecard_header_id = tch.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Tc_Fringe fee ON tch.timecard_header_id = fee.timecard_header_id
                                          AND fee.is_deleted = 0
      INNER JOIN Capspay.Fr_Fringe_Line frLine ON fee.fr_fringe_line_id = frLine.fr_fringe_line_id
                                                  AND frLine.is_bill_to_client = 1
												  and frLine.Is_Deleted = 0
												  AND frLine.Is_Info_Only=0
      INNER JOIN Capspay.Fr_Fringe_Type frType ON frLine.fr_fringe_type_id = frType.fr_fringe_type_id
                                                  AND frType.is_deleted = 0
--												  AND frType.Lia_Gl_Acct not in  (select gl_acct from #tmp_exclude_gl_accounts)
      INNER JOIN Capspay.Su_Location loc ON loc.location_id = tch.location_id
                                            AND loc.is_deleted = 0
      INNER JOIN Capspay.Cl_Project_Location ploc ON ploc.project_location_id = tch.project_location_id
                                            AND ploc.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                            AND ps.is_deleted = 0
      --INNER JOIN Capspay.pa_batch ba ON tch.batch_id = ba.batch_id
      --                                             AND ba.is_deleted = 0
--      WHERE      (frType.is_holiday = 0

--                  AND frType.is_vacation = 0)
      GROUP      BY
        ps.invoice_group_id,
        tch.pay_sheet_id,
		frType.Lia_Gl_Acct,
		case when isnull(ploc.state, '') ='' then ploc.country else ploc.state end

      INSERT #tmptx
             (idinvoice_group,
              pay_sheet_id,
              state,
              phw,
			  advances,
			  rebates,
			  item_type,
			  lia_gl_acct,
			  gl_account)
      SELECT    ig.invoice_group_id,
                 0 as pay_sheet_id,
                 case when isnull(ploc.state, '') ='' then ploc.country else ploc.state end AS state,
				 SUM((isnull(billing.Amount, 0))) as phw,
				 0 as advances,
				 0 as rebates,
				 'Union Fringes' as item_type,
				 gl.Gl_Acct,
				 ''
--                 SUM(iif(iif(ps.employee_type_id = 2, 1, 0) = 0, fee.fringe_amount, 0)) AS taxable_gross,
--                 SUM(iif(iif(ps.employee_type_id = 2, 1, 0) = 1, fee.fringe_amount, 0)) AS corp_gross
--      select tch.Pay_Sheet_Id, tch.Timecard_Header_Id
      FROM       #tmp_keys k
            join Capspay.Pr_Invoice_Group ig
			on k.idinvoice_group = ig.Invoice_Group_Id
			and ig.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                              AND pb.is_deleted = 0
            INNER JOIN Capspay.Pa_Batch_Billing billing ON pb.batch_id = billing.batch_id
                                                           AND billing.is_deleted = 0
            INNER JOIN Capspay.Cf_Fee_Type ft ON billing.Fee_Type_Id = ft.Fee_Type_Id
                                                           AND ft.is_deleted = 0
            INNER JOIN Capspay.Pr_Gl_Acct gl ON ft.Glacct_Id = gl.Glacct_Id
                                                           AND gl.is_deleted = 0
														   and LEFT(gl.Gl_Acct,4) = '4850'
            INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
            INNER JOIN Capspay.Ax_Office office ON ig.office_id = office.office_id
			left join capspay.cl_project_location ploc on pb.project_location_id = ploc.project_location_id and ploc.is_deleted = 0
			GROUP BY ig.Invoice_Group_Id, case when isnull(ploc.state, '') ='' then ploc.country else ploc.state end, gl.Gl_Acct


		UPDATE t
		set t.batch_type = ba.Batch_Type
		FROM #tmptx t
		join capspay.Tc_Timecard_Header tch (nolock)
		on t.pay_sheet_id = tch.Pay_Sheet_Id
		JOIN capspay.pa_batch ba (nolock)
		on tch.batch_id = ba.batch_id
		and ba.is_deleted = 0


/* 2017-04-29 */
UPDATE #tmpTx 
SET #tmpTx.lia_gl_acct = '4850-00-00', 
#tmpTx.gl_account = '4850-00-00' 
FROM #tmpTx -- JOIN #tmpbatch_types ON #tmpTx.invoice_id = #tmpbatch_types.invoice_id 
WHERE #tmpTx.item_type = 'Union Fringes' 
	AND #tmpTx.lia_gl_acct = '2640-00-00' 
	AND #tmptx.batch_type NOT IN ('Adjustment', 'FeeOnly', 'Reissue-Checks');

delete from #tmptx
where lia_Gl_Acct in  (select gl_acct from #tmp_exclude_gl_accounts)


IF @V_Debug = 1 PRINT '13.';
		--select * from #tmptx where isnull(phw,0) != 0


      --  Billable Deductions
	  /*
      INSERT #tmptx
             (idinvoice_group,
              pay_sheet_id,
              state,
              taxable_gross,
              corp_gross)
      SELECT     ps.invoice_group_id,
                 tch.pay_sheet_id,
                 COALESCE(dedfee.work_state, loc.state, '') AS state,
                 SUM(iif(iif(ps.employee_type_id = 2, 1, 0) = 0, dedfee.amount, 0)) AS taxable_gross,
                 SUM(iif(iif(ps.employee_type_id = 2, 1, 0) = 1, dedfee.amount, 0)) AS corp_gross
      FROM       #tmp_tch_keys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON #tmp_Tch_Keys.timecard_header_id = tch.timecard_header_id
                                                   AND tch.is_deleted = 0
      INNER JOIN Capspay.Vw_Timecard_Billing dedfee ON tch.timecard_header_id = dedfee.timecard_header_id
                                                       AND 0 = dedfee.is_deleted
      INNER JOIN Capspay.Pr_Deduction_Type dedType ON dedfee.deduction_type_id = dedType.deduction_type_id
                                                      AND 1 = dedType.is_billable_deduction
      INNER JOIN Capspay.Su_Location loc ON loc.location_id = tch.location_id
                                            AND loc.is_deleted = 0
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                            AND ps.is_deleted = 0
      GROUP      BY
        ps.invoice_group_id,
        tch.pay_sheet_id,
        COALESCE(dedfee.work_state, loc.state, '')
		*/

/* select CASE WHEN ig.eor_id=1 THEN 'CAPS' ELSE 'PAI' END as corp_code, ig.pay_date, ig.invoice_group_id, tch.batch_id, inv.invoice_num, tch.timecard_header_id, tcg.timecard_gross_id, tcg.g_gross as amount, tcg.tk2_val, pt.description, 'tc_timecard_gross' as  source, pt.[Rev_Mask], pt.[Exp_Mask], pt.[Rev_Mask_Corp], pt.[Exp_Mask_Corp], 'check payment/invoice' as type
into #tmp_advances
FROM #tmp_keys k (nolock)
join capspay.tc_timecard_header tch (nolock)
on k.pay_sheet_id = tch.Pay_Sheet_Id
and tch.is_deleted = 0
join CapsPay.vw_tc_timecard_gross tcg (nolock)
on tch.timecard_header_id = tcg.timecard_header_id
and tch.is_deleted = 0
and tcg.is_deleted = 0
join capspay.pr_pay_type pt (nolock)
on tcg.pay_type_id = pt.pay_type_id
and pt.is_deleted = 0
and pt.description like '%adva%'
join capspay.ps_pay_sheet ps  (nolock)
on tch.pay_sheet_id = ps.pay_sheet_id
and ps.is_deleted = 0
join capspay.pr_invoice_group ig (nolock)
on ps.invoice_group_id = ig.invoice_group_id
and ig.is_deleted = 0
and ig.is_sent_to_accounting = 1
and ig.pay_date between '2021-01-01' and '2021-12-31'
join capspay.pr_invoice inv (nolock)
on inv.invoice_group_id = ig.invoice_group_id
and inv.is_deleted = 0
union all
select CASE WHEN ig.eor_id=1 THEN 'CAPS' ELSE 'PAI' END as corp_code, ig.pay_date, ig.invoice_group_id, tch.batch_id, inv.invoice_num, tch.timecard_header_id, tcg.timecard_expense_id, tcg.expense_amount, tcg.tk2_val, pt.description, 'tc_expense' as  source, pt.[Rev_Mask], pt.[Exp_Mask], pt.[Rev_Mask_Corp], pt.[Exp_Mask_Corp], 'check payment/invoice' as type
FROM #tmp_keys k (nolock)
join capspay.tc_timecard_header tch (nolock)
on k.pay_sheet_id = tch.Pay_Sheet_Id
and tch.is_deleted = 0
join CapsPay.vw_tc_expense tcg (nolock)
on tch.timecard_header_id = tcg.timecard_header_id
and tch.is_deleted = 0
and tcg.is_deleted = 0
join capspay.pr_pay_type pt (nolock)
on tcg.pay_type_id = pt.pay_type_id
and pt.is_deleted = 0
and pt.description like '%adva%'
join capspay.ps_pay_sheet ps  (nolock)
on tch.pay_sheet_id = ps.pay_sheet_id
and ps.is_deleted = 0
join capspay.pr_invoice_group ig (nolock)
on ps.invoice_group_id = ig.invoice_group_id
and ig.is_deleted = 0
and ig.is_sent_to_accounting = 1
and ig.pay_date between '2021-01-01' and '2021-12-31'
join capspay.pr_invoice inv (nolock)
on inv.invoice_group_id = ig.invoice_group_id
and inv.is_deleted = 0
union all
*/
--select CASE WHEN ig.eor_id=1 THEN 'CAPS' ELSE 'PAI' END as corp_code, ig.pay_date,ig.invoice_group_id, tch.batch_id, inv.invoice_num, tch.timecard_header_id, tcg.timecard_deduction_id, tcg.amount, tcg.tk2_val, pt.description, 'tc_timecard_deduction' as  source, pt.gl_acct as exp_gl_acct, pt.gl_acct as rev_gl_acct, pt.gl_acct_debit, pt.gl_acct_credit, 'payroll check deduction' as type, ps.Pay_Sheet_Id, ploc.state 
--into #tmp_advances
--FROM #tmp_keys k (nolock)
--join capspay.tc_timecard_header tch (nolock)
--on k.pay_sheet_id = tch.Pay_Sheet_Id
--and tch.is_deleted = 0
--join capspay.tc_timecard_deduction tcg (nolock)
--on tch.timecard_header_id = tcg.timecard_header_id
--and tch.is_deleted = 0
--and tcg.is_deleted = 0
--join capspay.pr_deduction_type pt (nolock)
--on tcg.deduction_type_id = pt.deduction_type_id
--and pt.is_deleted = 0
--and pt.description like '%adva%'
--join capspay.ps_pay_sheet ps  (nolock)
--on tch.pay_sheet_id = ps.pay_sheet_id
--and ps.is_deleted = 0
--join capspay.pr_invoice_group ig (nolock)
--on ps.invoice_group_id = ig.invoice_group_id
--and ig.is_deleted = 0
--and ig.is_sent_to_accounting = 1
--and ig.pay_date between '2021-01-01' and '2021-12-31'
--join capspay.pr_invoice inv (nolock)
--on inv.invoice_group_id = ig.invoice_group_id
--and inv.is_deleted = 0
--join capspay.Cl_Project_Location ploc (nolock)
--on tch.Project_Location_Id = ploc.Project_Id
--union all
-- select top 5 * from capspay.tc_timecard_billing_deduction

IF @V_Debug = 1 PRINT '14.';
select k.idinvoice_group as invoice_group_id, tch.batch_id, inv.invoice_num, tch.timecard_header_id, d.timecard_billing_deduction_id, 
d.amount, d.tk2_val, pt.description, 'tc_timecard_billing_deduction' as  source, 
pt.gl_acct as exp_gl_acct, pt.gl_acct as rev_gl_acct, pt.gl_acct_debit, pt.gl_acct_credit, 
'invoice billable deduction' as type, ps.Pay_Sheet_Id, case when isnull(ploc.state, '') = '' then ploc.Country else ploc.state end as state
into #tmp_advances
-- select *
FROM #tmp_keys k (nolock)
join capspay.tc_timecard_header tch (nolock)
on k.pay_sheet_id = tch.Pay_Sheet_Id
and tch.is_deleted = 0
join capspay.tc_timecard_billing_deduction d (nolock)
on tch.timecard_header_id = d.timecard_header_id
and tch.is_deleted = 0
and d.is_deleted = 0
join capspay.pr_deduction_type pt (nolock)
on d.deduction_type_id = pt.deduction_type_id
and pt.is_deleted = 0
and pt.description like '%adva%'
join capspay.ps_pay_sheet ps  (nolock)
on tch.pay_sheet_id = ps.pay_sheet_id
and ps.is_deleted = 0
join capspay.pr_invoice inv (nolock)
on inv.invoice_group_id = k.idinvoice_group
and inv.is_deleted = 0
join capspay.Cl_Project_Location ploc (nolock)
on tch.Project_Location_Id = ploc.Project_location_Id
order by pay_date

insert into #tmp_advances (invoice_group_id, batch_id, invoice_num, timecard_header_id, timecard_billing_deduction_id, 
amount, tk2_val, description, source, 
exp_gl_acct, rev_gl_acct, gl_acct_debit, gl_acct_credit, 
type, Pay_Sheet_Id, state)
select k.idinvoice_group as invoice_group_id, tch.batch_id, inv.Invoice_Num, tch.timecard_header_id , tcg.Timecard_Gross_Id,
tcg.g_gross, tcg.tk1_val, pt.Description, 'tc_timecard_gross',
tcg.rev_mask, tcg.rev_mask, tcg.rev_mask_corp, pt.rev_mask_corp,
'advance payments', tch.Pay_Sheet_Id, case when isnull(tcg.Work_State, '')='' then ploc.Country else tcg.Work_State end
from #tmp_keys k (nolock)
join capspay.tc_timecard_header tch (nolock)
on k.pay_sheet_id = tch.Pay_Sheet_Id
and tch.is_deleted = 0
join capspay.pa_batch ba (nolock)
on tch.batch_id = ba.batch_Id
and ba.is_deleted = 0
join capspay.pr_invoice inv (nolock)
on inv.invoice_id = ba.invoice_id
and inv.is_deleted = 0
join capspay.ps_pay_sheet ps (nolock)
on ps.pay_sheet_id = tch.pay_sheet_id
and ps.is_deleted = 0
join CapsPay.vw_tc_timecard_gross tcg (nolock)
on tch.timecard_header_id = tcg.timecard_header_id
and tcg.is_deleted = 0
join capspay.pr_pay_type pt (nolock)
on tcg.pay_type_id = pt.pay_type_id
and pt.is_deleted = 0
and (
left(tcg.rev_mask,4) = '4012'
or left(tcg.rev_mask_corp,4) = '4012'
or left(pt.rev_mask, 4) = '4012'
or left(pt.rev_mask_corp, 4) = '4012'
)
join capspay.Cl_Project_Location ploc (nolock)
on tcg.Project_Location_Id = ploc.Project_location_Id


/*

Oracle a/c:  440025
select * from capspay.pr_gl_acct
select eor.corp_code, ig.invoice_group_id as invoice_group_id, tch.batch_id, inv.invoice_num, tch.timecard_header_id, d.timecard_billing_deduction_id, 
d.amount, d.tk2_val, pt.description, 'tc_timecard_billing_deduction' as  source, 
pt.gl_acct as exp_gl_acct, pt.gl_acct as rev_gl_acct, pt.gl_acct_debit, pt.gl_acct_credit, 
'invoice billable deduction' as type, ps.Pay_Sheet_Id, case when isnull(ploc.state, '') = '' then ploc.Country else ploc.state end as state
FROM capspay.pr_invoice_group ig (nolock)
join capspay.ps_pay_sheet ps (nolock)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
and ig.is_sent_to_accounting = 1
and ig.pay_date between '2021-08-01' and '2021-08-31'
join capspay.tc_timecard_header tch (nolock)
on ps.pay_sheet_id = tch.Pay_Sheet_Id
and tch.is_deleted = 0
join capspay.tc_timecard_billing_deduction d (nolock)
on tch.timecard_header_id = d.timecard_header_id
and tch.is_deleted = 0
and d.is_deleted = 0
join capspay.pr_deduction_type pt (nolock)
on d.deduction_type_id = pt.deduction_type_id
and pt.is_deleted = 0
and pt.description like '%adva%'
join capspay.pr_invoice inv (nolock)
on inv.invoice_group_id = ig.invoice_group_id
and inv.is_deleted = 0
join capspay.Cl_Project_Location ploc (nolock)
on tch.Project_Location_Id = ploc.Project_location_Id
join capspay.aa_eor eor (nolock)
on ig.eor_Id = eor.eor_id
order by eor.corp_code, ig.pay_date




*/


IF @V_Debug = 1 PRINT '15.';
DELETE FROM #tmp_advances where exp_gl_acct in (select gl_acct from #tmp_exclude_gl_accounts);
DELETE FROM #tmp_advances where rev_gl_acct in (select gl_acct from #tmp_exclude_gl_accounts);
DELETE FROM #tmp_advances where gl_acct_debit in (select gl_acct from #tmp_exclude_gl_accounts);
DELETE FROM #tmp_advances where gl_acct_credit in (select gl_acct from #tmp_exclude_gl_accounts);

IF @V_Debug = 1 PRINT '16.';
      INSERT #tmptx
             (idinvoice_group,
              pay_sheet_id,
              state,
              phw,
			  advances,
			  rebates)
     SELECT invoice_group_id, pay_sheet_id, state, 0, Amount, 0
	 FROM #tmp_advances

IF @V_Debug = 1 PRINT '17.rebates';
select keys.invoice_group_id, null as pay_sheet_id, SPACE(10) as state, 0 as phw, 0 as advances, sum(ig.item_amount) as rebate, ig.GL_Account
INTO #tmp_rebates
from
(select distinct k.idinvoice_group as invoice_group_id
FROM #tmp_keys k (nolock)
group by idinvoice_group
) keys
join  capspay.pr_ar_invoice ig (nolock) 
on keys.invoice_group_id = ig.Invoice_Group_Id
where ig.TYPE = 'Rebate' and left(ig.gl_account, 4) IN ('4020', '4060')
group by keys.invoice_group_id, ig.GL_Account;
IF @V_Debug = 1 PRINT '18.';
-- select * from #tmp_rebates


IF @V_Debug = 1 PRINT '19.';
UPDATE r
SET r.state = list.state_list,
r.pay_sheet_id = list.max_pay_sheet_id
FROM #tmp_rebates r
JOIN
(
SELECT invoice_group_id, max_pay_sheet_id, STRING_AGG(states, ' ') as state_list
from
(
select distinct r.invoice_group_id, max(ps.pay_sheet_id) as max_pay_sheet_id, COALESCE(max(ploc.state), max(sloc.loc_state), '') as states
FROM #tmp_rebates r
JOIN capspay.Pr_Invoice_Group ig (nolock)
on r.invoice_group_id = ig.Invoice_Group_Id
join capspay.Pr_Invoice inv (nolock)
on ig.Invoice_Group_Id = inv.Invoice_Group_Id
and inv.is_deleted = 0
join capspay.Pa_Batch ba (nolock)
on inv.invoice_id = ba.Invoice_Id
and ba.is_deleted = 0
join capspay.Su_Location sloc (nolock)
on ba.Location_Id = sloc.Location_Id
join capspay.cl_project_location ploc (nolock)
on ploc.Project_Location_Id = ba.Project_Location_Id
and ploc.is_deleted = 0
left join capspay.ps_pay_sheet ps (nolock)
on ig.Invoice_Group_Id = ps.Invoice_Group_Id
and ps.is_deleted = 0
GROUP by r.invoice_group_id
) detail
group by invoice_group_id, max_pay_sheet_id
) list
on r.invoice_group_id  = list.invoice_group_id

-- ##
-- select * FROM #tmp_rebates

--select * from #tmp_rebates
IF @V_Debug = 1 PRINT '20.';
      INSERT #tmptx
             (idinvoice_group,
              pay_sheet_id,
              state,
              phw,
			  advances,
			  rebates)
	 SELECT
	    invoice_group_id,
		pay_sheet_id,
		state,
		phw,
		advances,
		rebate
     FROM #tmp_rebates
	 --select * from #tmptx
      --  -----------------------------------
      --  Billing 
      --  -----------------------------------
      --
      --  Gross Pay
      --
IF @V_Debug = 1 PRINT '21.';
      INSERT #tmptx
             (idinvoice_group,
              pay_sheet_id,
              state,
              nontaxable_gross,
              taxable_gross,
              corp_gross,
              artist_gross,
              total_gross,
			  phw,
			  postage,
			  advances,
			  rebates)
      SELECT     #tmp_Keys.idinvoice_group,
                 #tmp_Keys.pay_sheet_id,
                 tcg.work_state AS state,
                 SUM(CASE
                       WHEN payType.is_taxable = 0 THEN
                         isnull(tcg.pay_amount, 0)
                       ELSE
                         0
                     END) AS nontaxable_gross,
                 SUM(CASE
                       WHEN isnull(payType.is_artist, 0) = 0
                            AND isnull(iif(ps.employee_type_id = 2, 1, 0), 0) = 0
                            AND payType.is_taxable = 1 THEN
                         isnull(tcg.pay_amount, 0)
                       ELSE
                         0
                     END) AS taxable_gross,
                 SUM(CASE
                       WHEN isnull(payType.is_artist, 0) = 0
                            AND isnull(iif(ps.employee_type_id = 2, 1, 0), 0) = 1
                            AND payType.is_taxable = 1 THEN
                         isnull(tcg.pay_amount, 0)
                       ELSE
                         0
                     END) AS corp_gross,
                 SUM(CASE
                       WHEN isnull(payType.is_artist, 0) = 1 THEN
                         isnull(tcg.pay_amount, 0)
                       ELSE
                         0
                     END) AS artist_gross,
                 SUM(isnull(tcg.pay_amount, 0)) AS total_gross,
				 0 as phw,
				 0 as postage,
				 0 as advances,
				 0 as rebates
      FROM       #tmp_keys
      INNER JOIN #tmp_gross_lines tcg ON #tmp_Keys.pay_sheet_id = tcg.pay_sheet_id
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tcg.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN Capspay.Pr_Pay_Type payType ON tcg.pay_type_id = payType.pay_type_id
      GROUP      BY
        #tmp_Keys.idinvoice_group,
        #tmp_Keys.pay_sheet_id,
        tcg.work_state
		IF @V_Debug = 1 PRINT '23.';
      --  Billed Taxes, WC and Fees
      INSERT #tmptx
             (idinvoice_group,
              pay_sheet_id,
              state,
              wc_fee,
              wc_cost,
              tax_fee,
              other_fee,
			  phw,
			  postage,
			  advances,
			  rebates)
      SELECT     #tmp_Keys.idinvoice_group,
                 #tmp_Keys.pay_sheet_id,
                 CASE
                   WHEN isnull(billing.tk_work_state, '') != '' THEN
                     billing.tk_work_state
                   ELSE
                     (CASE
                        WHEN isnull(billing.work_state, '') != '' THEN
                          billing.work_state
                        ELSE
                          billing.state
                      END)
                 END AS wk_state,
                 SUM(CASE
                       WHEN billing.line_type = 'W'
                             OR isnull(OHType.overhead_type, 'OTHER') = 'WC' THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS wc_fee,
                 SUM(CASE
                       WHEN billing.line_type = 'W'
                             OR isnull(OHType.overhead_type, 'OTHER') = 'WC' THEN
                         (CASE
                            WHEN billing.amount_billed_on IS NOT NULL THEN
                              CAST((CAST(billing.amount_billed_on AS DECIMAL(20, 2)) * CAST(@V_Wcpct AS DECIMAL(20, 10)))AS DECIMAL(20, 2))
                            ELSE
                              0
                          END)
                       ELSE
                         0
                     END) AS wc_cost,
                 SUM(CASE
                       WHEN billing.line_type = 'T'
                             OR isnull(OHType.overhead_type, 'OTHER') IN('FICA', 'MED', 'FUI', 'SUI', 'SDI') THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS tax_fee,
                 SUM(CASE
                       WHEN RTRIM(LTRIM(billing.line_type)) IN('F', 'R')
                            AND (isnull(RTRIM(LTRIM(OHType.overhead_type)), 'OTHER') = 'HAND'
                                  OR OHType.overhead_type = 'OTHER'
								  OR OHType.overhead_type = 'HAND') THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS other_fee,
					 0 as phw,
                 SUM(CASE
                       WHEN RTRIM(LTRIM(billing.line_type)) IN('F', 'R')
                            AND (isnull(RTRIM(LTRIM(OHType.overhead_type)), 'OTHER') = 'POST'
                                  OR OHType.overhead_type = 'POST'
								  OR OHType.overhead_type = 'POS') THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS postage,
					 0 as advances,
					 0 as rebates
      FROM       #tmp_keys
      INNER JOIN Capspay.Tc_Timecard_Header tcHeader ON #tmp_Keys.pay_sheet_id = tcHeader.pay_sheet_id
                                                        AND tcHeader.is_deleted = 0
      INNER JOIN Capspay.Vw_Timecard_Billing billing ON tcHeader.timecard_header_id = billing.timecard_header_id
                                                        AND billing.is_deleted = 0
      LEFT JOIN  Capspay.Cf_Fee_Type feeType ON billing.fee_type_id = feeType.fee_type_id
      LEFT JOIN  Capspay.Pr_Gl_Acct acc ON acc.glacct_id = feeType.glacct_id
                                           AND acc.is_deleted = 0
										   AND acc.Gl_Acct not in  (select gl_acct from #tmp_exclude_gl_accounts)
      LEFT JOIN  #tmp_gl_overhead_type OHType ON acc.gl_acct = OHType.acct_id
      WHERE      (@P_State_List IS NULL
                   OR (CASE
                         WHEN isnull(billing.tk_work_state, '') != '' THEN
                           billing.tk_work_state
                         ELSE
                           (CASE
                              WHEN isnull(billing.work_state, '') != '' THEN
                                billing.work_state
                              ELSE
                                billing.state
                            END)
                       END IN(SELECT paramvalue
                              FROM   #tmp_work_states)))
      GROUP      BY
        #tmp_Keys.idinvoice_group,
        #tmp_Keys.pay_sheet_id,
        CASE
          WHEN isnull(billing.tk_work_state, '') != '' THEN
            billing.tk_work_state
          ELSE
            (CASE
               WHEN isnull(billing.work_state, '') != '' THEN
                 billing.work_state
               ELSE
                 billing.state
             END)
        END

      --  batch billing 
	  IF @V_Debug = 1 PRINT '24.';
      INSERT #tmptx
             (idinvoice_group,
              pay_sheet_id,
              wc_fee,
              tax_fee,
              other_fee,
			  postage,
			  advances,
			  rebates)
      SELECT     #tmpinv.idinvoice_group,
                 0,
                 SUM(CASE
                       WHEN isnull(OHType.overhead_type, 'OTHER') = 'WC' THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS wc_fee,
                 SUM(CASE
                       WHEN isnull(OHType.overhead_type, 'OTHER') IN('FICA', 'MED', 'FUI', 'SUI', 'SDI') THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS tax_fee,
                 SUM(CASE
                       WHEN (isnull(OHType.overhead_type, 'OTHER') = 'HAND'
                              OR OHType.overhead_type = 'OTHER') THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS other_fee,
                 SUM(CASE
                       WHEN (isnull(OHType.overhead_type, 'OTHER') = 'POST'
                              OR OHType.overhead_type = 'POS') THEN
                         isnull(billing.amount, 0)
                       ELSE
                         0
                     END) AS postage,
					 0 as advances,
					 0 as rebates
      FROM       #tmpinv
      INNER JOIN Capspay.Pr_Invoice inv ON #tmpinv.idinvoice_group = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch_Billing billing ON pb.batch_id = billing.batch_id
                                                     AND billing.is_deleted = 0
      INNER JOIN Capspay.Cf_Fee_Type feeType ON billing.fee_type_id = feeType.fee_type_id
      LEFT JOIN  Capspay.Pr_Gl_Acct acc ON acc.glacct_id = feeType.glacct_id
                                           AND acc.is_deleted = 0
										   AND acc.Gl_Acct not in  (select gl_acct from #tmp_exclude_gl_accounts)
      LEFT JOIN  #tmp_gl_overhead_type OHType ON acc.gl_acct = OHType.acct_id
      GROUP      BY
        #tmpinv.idinvoice_group
		IF @V_Debug = 1 PRINT '25.';
      --  -----------------------------------
      --  Cost 
      --  -----------------------------------
      --
      --  EOR Taxes
      --
      INSERT #tmptx
             (idinvoice_group,
              pay_sheet_id,
              state,
              tax_cost)
      SELECT     #tmp_Keys.idinvoice_group,
                 #tmp_Keys.pay_sheet_id,
                 eor_tax.state,
                 SUM(isnull(eor_tax.amount, 0)) AS tax_cost
      FROM       #tmp_keys
      INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.pay_sheet_id = #tmp_Keys.pay_sheet_id
      INNER JOIN Capspay.Ps_Eor_Tax eor_tax ON tch.timecard_header_id = eor_tax.timecard_header_id
                                               AND eor_tax.is_deleted = 0
      INNER JOIN Capspay.Pr_Tax_Type taxType ON eor_tax.tax_type_id = taxType.tax_type_id
                                                AND taxType.is_employer = 1
												AND (taxType.Exp_Gl_Acct not in  (select gl_acct from #tmp_exclude_gl_accounts)
													AND taxType.lia_Gl_Acct not in  (select gl_acct from #tmp_exclude_gl_accounts)
													AND taxType.Rev_Gl_Acct not in  (select gl_acct from #tmp_exclude_gl_accounts)
													)
      WHERE      (@P_State_List IS NULL
                   OR (eor_tax.state IN(SELECT paramvalue
                                        FROM   #tmp_work_states)))
      GROUP      BY
        #tmp_Keys.idinvoice_group,
        #tmp_Keys.pay_sheet_id,
        eor_tax.state

  /*updating fringes, billable deductions and postage to taxable and corp gross columns*/
      --UPDATE #tmptx
      --SET taxable_gross=ISNULL(taxable_gross,0)+IIF(IIF(ps.employee_type_id = 2, 1, 0) = 0,ISNULL(f.amount,0)+ISNULL(bd.amount,0)+ISNULL(post.amount,0),0),
      --corp_gross=ISNULL(corp_gross,0)+IIF(IIF(ps.employee_type_id = 2, 1, 0) = 1,ISNULL(f.amount,0)+ISNULL(bd.amount,0)+ISNULL(post.amount,0),0)
      --FROM #tmptx t
      --INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = t.pay_sheet_id AND ps.Is_Deleted=0
      --LEFT JOIN #tmp_fringes f ON f.Pay_Sheet_Id = ps.Pay_Sheet_Id AND f.State=ISNULL(t.state,'')
      --LEFT JOIN #tmp_billable_deductions bd ON bd.Pay_Sheet_Id = ps.Pay_Sheet_Id AND bd.State=ISNULL(t.state,'')
      --LEFT JOIN #tmp_postage post ON post.Pay_Sheet_Id = ps.Pay_Sheet_Id AND post.State=ISNULL(t.state,'')
      --  -----------------------------------
      --  aggregated results
      --  -----------------------------------
      --
      --	agg. tx
      --

--      select * from  #tmp_keys
--	  select * from  #tmptx
	  UPDATE t
	  set t.state  = k.work_state
	  FROM #tmptx t
	  JOIN #tmp_keys k
	  on t.pay_sheet_id = k.pay_sheet_id
	  and ISNULL(t.state, '') = ''

	  IF @V_Debug = 1 PRINT '26.';
      SELECT    MAX(#tmp_Keys.idinvoice_group) AS idInvoice_group,
                CASE
                  WHEN @P_Aggregate_By = 'Employee'
                        OR @P_Break_By = 'Employee' THEN
                    #tmp_Keys.pay_sheet_id
                  ELSE
                     0 -- #tmp_Keys.pay_sheet_id -- 0
                END AS Pay_sheet_id,
                MIN(#tmp_Keys.client_id) AS client_id,
                MIN(#tmp_Keys.ideor_employee) AS ideor_employee,
                MIN(#tmp_Keys.ssn) AS SSN,
                MIN(#tmp_Keys.ssn_masked) AS SSN_masked,
                MIN(#tmp_Keys.employee_number) AS employee_number,
                MIN(#tmp_Keys.employee_name) AS employee_name,
                MIN(#tmp_Keys.corp_name) AS corp_name,
                MIN(#tmp_Keys.corp_number) AS corp_number,
                MIN(#tmp_Keys.employee_type) AS employee_type,
                CASE
                  WHEN @P_State_List IS NULL
                       AND @P_Aggregate_By != 'State' THEN
                       '' -- MIN(#tmp_keys.work_state) -- MIN(#tmp_keys.work_state) --''
                  ELSE
                    tx.state
                END AS state,
                SUM(isnull(tx.taxable_gross, 0)) AS taxable_gross,
                SUM(isnull(tx.nontaxable_gross, 0)) AS nontaxable_gross,
                SUM(isnull(tx.corp_gross, 0)) AS corp_gross,
                SUM(isnull(tx.artist_gross, 0)) AS artist_gross,
                SUM(isnull(tx.billable_deductions, 0)) AS billable_deductions,
                SUM(isnull(tx.tax_fee, 0)) AS tax_fee,
                SUM(isnull(tx.wc_fee, 0)) AS wc_fee,
                SUM(isnull(tx.other_fee, 0)) AS other_fee,
                SUM(isnull(tx.tax_cost, 0)) AS tax_cost,
                SUM(isnull(tx.wc_cost, 0)) AS wc_cost,
                SUM(isnull(tx.phw, 0)) AS phw,
				SUM(isnull(tx.postage, 0)) AS postage,
				SUM(isnull(tx.advances, 0)) AS advances,
				SUM(isnull(tx.rebates, 0)) AS rebates,
				max(#tmp_keys.work_state) as work_state
      INTO      #tmpagg
      FROM      #tmp_keys
      LEFT JOIN #tmptx tx ON #tmp_Keys.idinvoice_group = tx.idinvoice_group
                             AND #tmp_Keys.pay_sheet_id = tx.pay_sheet_id
	-- join capspay.tc_timecard_header tch (nolock)
	-- on #tmp_keys.pay_sheet_id = tx.pay_sheet_id
	--JOIN capspay.cl_project_location ploc (nolock)
	--on tch.Project_Location_Id = ploc.Project_Location_Id
	--JOIN capspay.su_location sloc (nolock)
	--on tch.Location_Id = sloc.Location_Id
      WHERE     @P_State_List IS NULL
                 OR tx.state IS NOT NULL
      GROUP     BY
        tx.idinvoice_group,
		-- #tmp_Keys.pay_sheet_id,
        CASE
          WHEN @P_Aggregate_By = 'Employee'
                OR @P_Break_By = 'Employee' THEN
            #tmp_Keys.pay_sheet_id
          ELSE
            0
        END,
        CASE
          WHEN @P_State_List IS NULL
               AND @P_Aggregate_By != 'State' THEN
             '' -- #tmp_keys.work_state -- #tmp_keys.work_state --  ''
          ELSE
            tx.state
        END


--		select * from #tmpagg

		IF @V_Debug = 1 PRINT '27.';
      CREATE INDEX Ix_tmpagg_id_inv
        ON #tmpagg(idinvoice_group, pay_sheet_id)

      CREATE TABLE #agg_rs
        (
           pay_sheet_id        BIGINT,
           eor_name            VARCHAR(500),
           process_center_name VARCHAR(500),
           product_line        VARCHAR(500),
           client_id           BIGINT,
           am_customer_num     VARCHAR(15),
           client_name         VARCHAR(2000),
           client_type         VARCHAR(200),
           first_invoice       DATE,
           work_state          VARCHAR(200),
           proj_name           VARCHAR(4000),
           job_number          VARCHAR(1000),
           ideor_employee      BIGINT,
           ssn                 VARCHAR(10),
           ssn_masked          VARCHAR(11),
           employee_number     VARCHAR(45),
           employee_name       VARCHAR(95),
           corp_name           VARCHAR(100),
           corp_number         VARCHAR(11),
           employee_type       VARCHAR(200),
           aggregate_by        VARCHAR(4000),
           idinvoice_group     BIGINT,
           invoice_numbers     VARCHAR(4000),
           pay_year            INT,
           pay_month           INT,
           pay_quarter         INT,
           taxable_gross       DECIMAL(20, 2),
           nontaxable_gross    DECIMAL(20, 2),
           corp_gross          DECIMAL(20, 2),
           artist_gross        DECIMAL(20, 2),
           billable_deductions DECIMAL(20, 2),
           tax_fee             DECIMAL(20, 2),
           wc_fee              DECIMAL(20, 2),
           other_fee           DECIMAL(20, 2),
           tax_cost            DECIMAL(20, 2),
           wc_cost             DECIMAL(20, 2),
           project_count       DECIMAL(20, 2),
           order_by_1          VARCHAR(4000),
           order_by_2          VARCHAR(4000),
		   phw                 DECIMAL(20, 2),
		   postage             DECIMAL(20, 2),
		   advances            DECIMAL(20, 2),
		   rebates             DECIMAL(20, 2)
        )

      CREATE INDEX Ix_pay_sheet_id
        ON #agg_rs(idinvoice_group, pay_sheet_id)
		IF @V_Debug = 1 PRINT '28.';
      --
      --
      INSERT INTO #agg_rs
                  (pay_sheet_id,
                   eor_name,
                   process_center_name,
                   product_line,
                   client_id,
                   am_customer_num,
                   client_name,
                   client_type,
                   first_invoice,
                   work_state,
                   proj_name,
                   job_number,
                   ideor_employee,
                   ssn,
                   ssn_masked,
                   employee_number,
                   employee_name,
                   corp_name,
                   corp_number,
                   employee_type,
                   idinvoice_group,
                   invoice_numbers,
                   pay_year,
                   pay_month,
                   pay_quarter,
                   taxable_gross,
                   nontaxable_gross,
                   corp_gross,
                   artist_gross,
                   billable_deductions,
                   tax_fee,
                   wc_fee,
                   other_fee,
                   tax_cost,
                   wc_cost,
                   project_count,
				   phw,
				   postage,
				   advances,
				   rebates)
      SELECT     txs.pay_sheet_id,
                 MAX(eor.corp_name) AS corp_name,
                 '' AS Process_Center_Name,
                 MAX(PL.product_line) AS product_line,
                 MAX(cl.client_id) AS client_id,
                 MAX(cl.am_customer_num) AS am_customer_num,
                 CASE
                   WHEN isnull(MAX(clAddr.production_company), '') != '' THEN
                     MAX(clAddr.production_company)
                   ELSE
                     COALESCE(MAX(#tmpcli.fixed_client_name), MAX(cl.client_name))
                 END AS Client_Name,
                 MAX(con.contract_name) AS client_type,
                 MAX(cliYear1.first_invoice) AS first_invoice,
                 CASE
                   WHEN isnull(txs.state, '') = '' THEN
                     ' N/A'
                   ELSE
                     txs.state
                 END AS state,
                 REPLACE(STUFF((SELECT DISTINCT
                                       concat(',', proj_name)
                                FROM   Capspay.Cl_Project cp
                                WHERE  MAX(pb.project_id) = cp.project_id
                                       AND cp.is_deleted = 0
                                ORDER  BY
                                 concat(',', proj_name)
                                FOR Xml Path ('')), 1, 1, ''), '&amp;', '&') AS Proj_Name,
                 STUFF((SELECT DISTINCT
                               concat(',', job_number)
                        FROM   Capspay.Cl_Project proj
                        WHERE  MAX(pb.project_id) = proj.project_id
                               AND proj.is_deleted = 0
                        ORDER  BY
                         concat(',', job_number)
                        FOR Xml Path ('')), 1, 1, '') AS job_number,
                 MAX(txs.ideor_employee) AS ideor_employee,
                 MAX(txs.ssn) AS SSN,
                 MAX(txs.ssn_masked) AS SSN_masked,
                 MAX(txs.employee_number) AS employee_number,
                 MAX(txs.employee_name) AS employee_name,
                 MAX(txs.corp_name) AS corp_name,
                 MAX(txs.corp_number) AS corp_number,
                 MAX(txs.employee_type) AS employee_type,
                 MAX(ig.invoice_group_id) AS idInvoice_group,
                 STUFF((SELECT DISTINCT
                               concat(',', invoice_num)
                        FROM   Capspay.Pr_Invoice prinv
                        WHERE  MAX(ig.invoice_group_id) = prinv.invoice_group_id
                               AND prinv.is_deleted = 0
                        ORDER  BY
                         concat(',', invoice_num)
                        FOR Xml Path ('')), 1, 1, '') AS invoice_numbers,
                 YEAR(MAX(ig.pay_date)) AS pay_year,
                 MONTH(MAX(ig.pay_date)) AS pay_month,
                 DATEPART(Qq, MAX(ig.pay_date)) AS pay_quarter,
                 (isnull(MAX(txs.taxable_gross), 0)) AS taxable_gross,
                 (isnull(MAX(txs.nontaxable_gross), 0)) AS nontaxable_gross,
                 (isnull(MAX(txs.corp_gross), 0)) AS corp_gross,
                 (isnull(MAX(txs.artist_gross), 0)) AS artist_gross,
                 (isnull(MAX(txs.billable_deductions), 0)) AS billable_deductions,
                 (isnull(MAX(txs.tax_fee), 0)) AS tax_fee,
                 (isnull(MAX(txs.wc_fee), 0)) AS wc_fee,
                 (isnull(MAX(txs.other_fee), 0)) AS other_fee,
                 (isnull(MAX(txs.tax_cost), 0)) AS tax_cost,
                 (isnull(MAX(txs.wc_cost), 0)) AS wc_cost,
                 COUNT(DISTINCT proj.project_id) AS project_count,
				(isnull(MAX(txs.phw), 0)) AS phw,
				(isnull(MAX(txs.postage), 0)) AS postage,
				(isnull(MAX(txs.advances), 0)) AS advances,
				(isnull(MAX(txs.rebates), 0)) AS rebates
      FROM       #tmpagg txs
      INNER JOIN Capspay.Pr_Invoice_Group ig ON txs.idinvoice_group = ig.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch pb ON inv.invoice_id = pb.invoice_id
                                        AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON txs.client_id = cl.client_id
      LEFT JOIN  Capspay.Cl_Client_Billing_Contact clAddr ON cl.client_id = clAddr.client_id
                                                             AND clAddr.addr_type = 'P'
                                                             AND clAddr.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
      INNER JOIN Capspay.Hg_Contract con ON con.contract_type_id = proj.contract_type_id
                                            AND con.is_deleted = 0
      INNER JOIN Capspay.Aa_Eor eor ON ig.eor_id = eor.eor_id
      LEFT JOIN  Capspay.Ax_Product_Line PL ON cl.product_line_id = PL.product_line_id
                                               AND PL.is_deleted = 0
      INNER JOIN #tmpinv1 cliYear1 ON txs.client_id = cliYear1.client_id
      LEFT JOIN  #tmpcli ON cl.client_id = #tmpcli.client_id
      GROUP      BY
        txs.idinvoice_group,
        txs.pay_sheet_id,
        txs.state

--		select * from #tmp_keys
--		select * from #tmpagg

/*
		select txs.Pay_sheet_id, txs.state, COALESCE(ploc.State, sloc.loc_state) as work_location
		FROM #tmpagg txs
		join capspay.tc_timecard_header tch (nolock)
		on txs.Pay_sheet_id = tch.Pay_Sheet_Id
		and tch.is_deleted = 0
		and txs.state = 'N/A'
		JOIN capspay.cl_project_location ploc (nolock)
		on tch.Project_Location_Id = ploc.Project_Location_Id
		JOIN capspay.su_location sloc (nolock)
		on tch.Location_Id = sloc.Location_Id
		*/

		IF @V_Debug = 1 PRINT '29.';
		update txs
		set txs.state = COALESCE(ploc.State, sloc.loc_state)
		FROM #tmpagg txs
		join capspay.tc_timecard_header tch (nolock)
		on txs.Pay_sheet_id = tch.Pay_Sheet_Id
		and tch.is_deleted = 0
		and txs.state = ' N/A'
		JOIN capspay.cl_project_location ploc (nolock)
		on tch.Project_Location_Id = ploc.Project_Location_Id
		JOIN capspay.su_location sloc (nolock)
		on tch.Location_Id = sloc.Location_Id

		update txs
		set txs.state = COALESCE(
		CASE WHEN LTRIM(RTRIM(ISNULL(ploc.State, ''))) = '' THEN NULL ELSE ploc.state END,
		CASE WHEN LTRIM(RTRIM(ISNULL(sloc.loc_state, ''))) = '' THEN NULL ELSE sloc.loc_state END,
		CASE WHEN LTRIM(RTRIM(ISNULL(ploc.country, ''))) = '' THEN NULL ELSE ploc.country END,
		CASE WHEN LTRIM(RTRIM(ISNULL(sloc.country, ''))) = '' THEN NULL ELSE sloc.country END,
		' N/A')
		FROM #tmpagg txs
		join capspay.pr_invoice inv (nolock)
		on txs.idInvoice_group = inv.invoice_group_id
		and inv.is_deleted = 0
		and txs.state = ' N/A'
		join capspay.pa_batch ba (nolock)
		on inv.invoice_id = ba.invoice_id
		and ba.is_deleted = 0
		JOIN capspay.cl_project_location ploc (nolock)
		on ba.Project_Location_Id = ploc.Project_Location_Id
		JOIN capspay.su_location sloc (nolock)
		on ba.Location_Id = sloc.Location_Id



		IF @V_Debug = 1 PRINT '30.';


--		select * from #tmptx

      --  -----------------------------
      --  final resultset
      --  -----------------------------
      --
      INSERT #final_rs
             (eor_name,
              aggregate_by_1,
              aggregate_by_1_header,
              aggregate_by_2,
              aggregate_by_2_header,
              product_line,
              office_name,
              am_customer_num,
              client_name,
              first_invoice,
              project_name,
              invoice_numbers,
              ideor_employee,
              ssn,
              ssn_masked,
              employee_number,
              employee_name,
              corp_name,
              corp_number,
              employee_type,
              taxable_gross,
              corp_gross,
              artist_gross,
              total_compensation,
              nontaxable_gross,
              tax_fee,
              wc_fee,
              other_fee,
              total_fee,
              tax_cost,
              wc_cost,
              total_cost,
              project_count,
              username,
              logo_path,
              paramstr,
			  phw,
			  postage,
			  advances,
			  rebates)
      SELECT CASE
               WHEN @P_Aggregate_By = 'Corp'
                    AND @P_Break_By = 'Corp' THEN
                 NULL
               ELSE
                 eor_name
             END AS eor_name,
             CASE
               WHEN @P_Aggregate_By = 'Corp' THEN
                 eor_name
               WHEN @P_Aggregate_By = 'State' THEN
                 work_state
               WHEN @P_Aggregate_By = 'Product Line' THEN
                 product_line
               WHEN @P_Aggregate_By = 'Office' THEN
                 process_center_name
               WHEN @P_Aggregate_By = 'Client' THEN
                 client_name
               WHEN @P_Aggregate_By = 'Project' THEN
                 proj_name
               WHEN @P_Aggregate_By = 'Employee' THEN
                 employee_name
             END AS aggregate_by_1,
             @P_Aggregate_By AS aggregate_by_1_header,
             CASE
               WHEN @P_Break_By = 'Corp' THEN
                 eor_name
               WHEN @P_Break_By = 'Product Line' THEN
                 product_line
               WHEN @P_Break_By = 'Office' THEN
                 process_center_name
               WHEN @P_Break_By = 'Client' THEN
                 client_name
               WHEN @P_Break_By = 'Project' THEN
                 proj_name
               WHEN @P_Break_By = 'Employee' THEN
                 employee_name
               WHEN @P_Break_By = 'Invoice' THEN
                 invoice_numbers
               WHEN @P_Break_By = 'State' THEN
                 work_state
               WHEN @P_Break_By = 'Month' THEN
                 CAST(pay_month AS CHAR)
               WHEN @P_Break_By = 'Quarter' THEN
                 CAST(pay_quarter AS CHAR)
               WHEN @P_Break_By = 'Year' THEN
                 CAST(pay_year AS CHAR)
             END AS aggregate_by_2,
             @P_Break_By AS aggregate_by_2_header,
             CASE
               WHEN @P_Break_By = 'Client' THEN
                 MAX(product_line)
               ELSE
                 ''
             END AS product_line,
             CASE
               WHEN @P_Break_By = 'Office' THEN
                 MAX(process_center_name)
               ELSE
                 ''
             END AS office_name,
             CASE
               WHEN @P_Break_By = 'Client' THEN
                 MAX(am_customer_num)
               ELSE
                 ''
             END AS am_customer_num,
             CASE
               WHEN @P_Break_By = 'Client' THEN
                 MAX(client_name)
               ELSE
                 ''
             END AS Client_Name,
             CASE
               WHEN @P_Break_By = 'Client' THEN
                 MIN(first_invoice)
               ELSE
                 NULL
             END AS first_invoice,
             CASE
               WHEN @P_Break_By = 'Project' THEN
                 MAX(proj_name)
               ELSE
                 ''
             END AS project_name,
             CASE
               WHEN @P_Break_By = 'Invoice' THEN
                 MAX(invoice_numbers)
               ELSE
                 ''
             END AS invoice_numbers,
             CASE
               WHEN @P_Break_By = 'Employee' THEN
                 CAST(MAX(ideor_employee) AS CHAR)
               ELSE
                 ''
             END AS ideor_employee,
             CASE
               WHEN @P_Break_By = 'Employee' THEN
                 MAX(ssn)
               ELSE
                 ''
             END AS ssn,
             CASE
               WHEN @P_Break_By = 'Employee' THEN
                 MAX(ssn_masked)
               ELSE
                 ''
             END AS ssn_masked,
             CASE
               WHEN @P_Break_By = 'Employee' THEN
                 MAX(employee_number)
               ELSE
                 ''
             END AS employee_number,
             CASE
               WHEN @P_Break_By = 'Employee' THEN
                 MAX(employee_name)
               ELSE
                 ''
             END AS employee_name,
             CASE
               WHEN @P_Break_By = 'Employee' THEN
                 MAX(corp_name)
               ELSE
                 ''
             END AS corp_name,
             CASE
               WHEN @P_Break_By = 'Employee' THEN
                 MAX(corp_number)
               ELSE
                 ''
             END AS corp_number,
             CASE
               WHEN @P_Break_By = 'Employee' THEN
                 MAX(employee_type)
               ELSE
                 ''
             END AS employee_type,
             SUM(taxable_gross) AS taxable_gross,
             SUM(corp_gross) AS corp_gross,
             SUM(artist_gross) AS artist_gross,
             SUM(taxable_gross + corp_gross + artist_gross) AS total_compensation,
             SUM(nontaxable_gross + billable_deductions) AS nontaxable_gross,
             SUM(tax_fee) AS tax_fee,
             SUM(wc_fee) AS wc_fee,
             SUM(other_fee) AS other_fee,
             SUM(tax_fee + wc_fee + other_fee) AS total_fee,
             SUM(tax_cost) AS tax_cost,
             SUM(wc_cost) AS wc_cost,
             SUM(tax_cost + wc_cost) AS total_cost,
             COUNT(DISTINCT proj_name) AS project_count,
             @V_User_Name,
             '',
             @V_Param_String,
			SUM(phw) AS phw,
			SUM(postage) AS postage,
			SUM(advances) AS advances,
			SUM(rebates) AS rebates
      FROM   #agg_rs
      GROUP  BY
        CASE
          WHEN @P_Aggregate_By = 'Corp'
               AND @P_Break_By = 'Corp' THEN
            NULL
          ELSE
            eor_name
        END,
        CASE
          WHEN @P_Aggregate_By = 'State' THEN
            work_state
          ELSE
            ''
        END,
        CASE
          WHEN @P_Break_By = 'Client'
                OR @P_Aggregate_By = 'Client' THEN
            am_customer_num
          ELSE
            ''
        END,
        CASE
          WHEN @P_Aggregate_By = 'Corp' THEN
            eor_name
          WHEN @P_Aggregate_By = 'State' THEN
            work_state
          WHEN @P_Aggregate_By = 'Product Line' THEN
            product_line
          WHEN @P_Aggregate_By = 'Office' THEN
            process_center_name
          WHEN @P_Aggregate_By = 'Client' THEN
            client_name
          WHEN @P_Aggregate_By = 'Project' THEN
            proj_name
          WHEN @P_Aggregate_By = 'Employee' THEN
            employee_name
        END,
        CASE
          WHEN @P_Break_By = 'Corp' THEN
            eor_name
          WHEN @P_Break_By = 'Product Line' THEN
            product_line
          WHEN @P_Break_By = 'Office' THEN
            process_center_name
          WHEN @P_Break_By = 'Client' THEN
            client_name
          WHEN @P_Break_By = 'Project' THEN
            proj_name
          WHEN @P_Break_By = 'Employee' THEN
            employee_name
          WHEN @P_Break_By = 'Invoice' THEN
            invoice_numbers
          WHEN @P_Break_By = 'State' THEN
            work_state
          WHEN @P_Break_By = 'Month' THEN
            CAST(pay_month AS CHAR)
          WHEN @P_Break_By = 'Quarter' THEN
            CAST(pay_quarter AS CHAR)
          WHEN @P_Break_By = 'Year' THEN
            CAST(pay_year AS CHAR)
        END
		IF @V_Debug = 1 PRINT '32.';

		select CONVERT(VARCHAR(20), invoice_num) AS invoice_num, left(gl_account, 4) as gl_account, sum(item_amount) item_amount 
		into #pensions
		from capspay.pr_ar_invoice (nolock) 
		where pay_date between '2021-08-01' and '2021-08-31' and left(gl_account, 4) = '4850' 
		group by left(gl_account, 4), invoice_num
		order by invoice_num


      SELECT eor_name,
             aggregate_by_1,
             aggregate_by_1_header,
             REPLACE(aggregate_by_2, '&amp;', '&') AS aggregate_by_2,
             aggregate_by_2_header,
             product_line,
             office_name,
             am_customer_num,
             client_name,
             format(first_invoice, 'MM/dd/yyyy') AS first_invoice,
             REPLACE(project_name, '&amp;', '&') AS project_name,
             invoice_numbers,
             ideor_employee,
             ssn,
             ssn_masked,
             employee_number,
             employee_name,
             corp_name,
             corp_number,
             employee_type,
             taxable_gross,
             corp_gross,
             artist_gross,
             total_compensation,
             nontaxable_gross,
             tax_fee,
             wc_fee,
             other_fee,
             total_fee,
             tax_cost,
             wc_cost,
             total_cost,
             project_count,
             username,
             logo_path,
             paramstr,
			 phw,
			 postage,
			 advances,
			 rebates,
			 item_amount
	 --into tempdb..rp_customer_revenue
      FROM   #final_rs
	  left join #pensions on #final_rs.invoice_numbers = #pensions.Invoice_Num
      ORDER  BY
        CASE
          WHEN @P_Aggregate_By = 'Corp'
               AND @P_Break_By = 'Corp' THEN
            NULL
          ELSE
            eor_name
        END,
        aggregate_by_1,
        aggregate_by_2,
        CASE
          WHEN @P_Break_By = 'Client'
                OR @P_Aggregate_By = 'Client' THEN
            am_customer_num
          ELSE
            ''
        END,
        CASE
          WHEN @P_Aggregate_By = 'Employee' THEN
            ideor_employee
          ELSE
            ''
        END

--select * from #agg_rs
--select * from #final_rs
IF @V_Debug = 1 PRINT '33.';







/*
select sum(phw), eor_name from tempdb..rp_customer_revenue group by eor_name

select * from tempdb..rp_customer_revenue where phw != 0

-- drop table tempdb..rp_customer_revenue


*/


      IF OBJECT_ID('tempdb..#tmp_keys') IS NOT NULL
        DROP TABLE #tmp_keys

      IF OBJECT_ID('tempdb..#tmpInv') IS NOT NULL
        DROP TABLE #tmpinv

      IF OBJECT_ID('tempdb..#tmpInv1') IS NOT NULL
        DROP TABLE #tmpinv1

      IF OBJECT_ID('tempdb..#tmpInv2') IS NOT NULL
        DROP TABLE #tmpinv2

      IF OBJECT_ID('tempdb..#tmpAgg') IS NOT NULL
        DROP TABLE #tmpagg

      IF OBJECT_ID('tempdb..#tmpTx') IS NOT NULL
        DROP TABLE #tmptx

      IF OBJECT_ID('tempdb..#agg_rs') IS NOT NULL
        DROP TABLE #agg_rs

      IF OBJECT_ID('tempdb..#final_rs') IS NOT NULL
        DROP TABLE #final_rs

      IF OBJECT_ID('tempdb..#tmp_gl_overhead_type') IS NOT NULL
        DROP TABLE #tmp_gl_overhead_type

      IF OBJECT_ID('tempdb..#tmp_Work_States') IS NOT NULL
        DROP TABLE #tmp_work_states

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      IF OBJECT_ID('tempdb..#tmp_advances') IS NOT NULL
        DROP TABLE #tmp_advances

      IF OBJECT_ID('tempdb..#tmp_rebates') IS NOT NULL
        DROP TABLE #tmp_rebates

	  IF OBJECT_ID('tempdb..#tmp_exclude_gl_accounts') IS NOT NULL
	    DROP TABLE #tmp_exclude_gl_accounts
  END

