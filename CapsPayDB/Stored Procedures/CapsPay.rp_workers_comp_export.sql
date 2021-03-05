SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_workers_comp_export] 
(

										@P_Office              TINYINT,
                                        @P_Client_Id           VARCHAR(Max),
                                        @P_Project_Id          VARCHAR(Max),
                                        @P_Invoice_Group_From  BIGINT,
                                        @P_Invoice_Group_To    BIGINT,
                                        @P_Invoice_Num_From    BIGINT,
                                        @P_Invoice_Num_To      BIGINT,
                                        @P_Batch_Id_From       BIGINT, 
                                        @P_Batch_Id_To         BIGINT, 
                                        @P_Invoice_Date_From   DATE,
                                        @P_Invoice_Date_To     DATE,
                                        @P_Work_Date_From      DATE,
                                        @P_Work_Date_To        DATE,
                                        @P_Invoice_State       TINYINT,--  0 = sent to A/C; 1 = finalized only (default), but not sent to A/C; 2 = unfinalized; 3 = Any State 
                                        @P_Order_By            VARCHAR(50),
										@P_Rpt_Fmt			   VARCHAR(50),
                                        @P_User_Id             VARCHAR(50),
                                        @P_Eor                 VARCHAR(50)
)
AS
BEGIN

      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
 	  SET QUOTED_IDENTIFIER OFF
	  SET ANSI_NULLS ON 

      DECLARE @Sql NVARCHAR(Max);
	  DECLARE @P_End_Date DATE;
	  DECLARE @P_Field_Delimiter VARCHAR(8000);

  	DECLARE
	@Field_Delimiter               VARCHAR(256),
	@Str_Field_Delimiter_Fbeginend VARCHAR(256),
	@Str_Field_Delimiter_Fterm     VARCHAR(256),
	@Str_Field_Delimiter_Rterm     VARCHAR(256);


   IF UPPER(@P_Rpt_Fmt) IN ('ABC', 'CSV', 'ABD', '')
	   BEGIN
--		  SET @P_Field_Delimiter = ',';
		  --SET @Str_Field_Delimiter_Fbeginend = '"';
		  --SET @Str_Field_Delimiter_Fterm = '",';
		  --SET @Str_Field_Delimiter_Rterm = '"';
		  SET @P_Field_Delimiter = '","'
		  SET @Field_Delimiter = ',';
		  SET @Str_Field_Delimiter_Fbeginend = '"';
		  SET @Str_Field_Delimiter_Fterm = '"';
		  SET @Str_Field_Delimiter_Rterm = '"';
	   END
   ELSE
	   BEGIN
		  SET @P_Field_Delimiter = CHAR(9)
		  SET @Field_Delimiter = 'CHAR(9)';
		  SET @Str_Field_Delimiter_Fbeginend = '';
		  SET @Str_Field_Delimiter_Fterm = '';
		  SET @Str_Field_Delimiter_Rterm = '';
	   END

	  /*

DECLARE @RC int
DECLARE @P_Office tinyint
DECLARE @P_Client_Id varchar(max)
DECLARE @P_Project_Id varchar(max)
DECLARE @P_Invoice_Group_From bigint=789133
DECLARE @P_Invoice_Group_To bigint=789133
DECLARE @P_Invoice_Num_From bigint
DECLARE @P_Invoice_Num_To bigint
DECLARE @P_Batch_Id_From bigint
DECLARE @P_Batch_Id_To bigint
DECLARE @P_Invoice_Date_From date
DECLARE @P_Invoice_Date_To date
DECLARE @P_Work_Date_From date
DECLARE @P_Work_Date_To date
DECLARE @P_Invoice_State tinyint
DECLARE @P_Order_By varchar(50)
DECLARE @P_Rpt_Fmt varchar(50)='CSV'
DECLARE @P_User_Id varchar(50)=707
DECLARE @P_Eor varchar(50)=1

EXECUTE @RC = [CapsPay].[rp_workers_comp_export] 
   @P_Office
  ,@P_Client_Id
  ,@P_Project_Id
  ,@P_Invoice_Group_From
  ,@P_Invoice_Group_To
  ,@P_Invoice_Num_From
  ,@P_Invoice_Num_To
  ,@P_Batch_Id_From
  ,@P_Batch_Id_To
  ,@P_Invoice_Date_From
  ,@P_Invoice_Date_To
  ,@P_Work_Date_From
  ,@P_Work_Date_To
  ,@P_Invoice_State
  ,@P_Order_By
  ,@P_Rpt_Fmt
  ,@P_User_Id
  ,@P_Eor






	  */
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

     IF OBJECT_ID('tempdb..#project_locations') IS NOT NULL
        DROP TABLE #project_locations

     IF OBJECT_ID('tempdb..#timecard_locations') IS NOT NULL
        DROP TABLE #timecard_locations


	 IF OBJECT_ID('tempdb..#ee_list') IS NOT NULL
       DROP TABLE #ee_list;


   CREATE TABLE #tExport
   (
      rec_id  BIGINT IDENTITY NOT NULL,
      record_order  INT,
      data_record  VARCHAR(MAX),
      PRIMARY KEY(rec_id)
   )


      CREATE TABLE #tmpkeys
        (
           invoice_group_id BIGINT,
           invoice_id       BIGINT,
           client_id        BIGINT,
		   timecard_header_id BIGINT,
		   wc_group_id      BIGINT
        )


      CREATE INDEX Ix_tmpkeys_invoice_id
        ON #tmpkeys(invoice_id)

      CREATE INDEX Ix_tmpkeys_client_id
        ON #tmpkeys(client_id)

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      INSERT #tmpkeys 
			(invoice_group_id,
             invoice_id,
             client_id,
			 timecard_header_id,
			 wc_group_id)
      SELECT invoice_group_id,
             invoice_id,
             client_id,
			 timecard_header_id,
			 wc_group_id
      FROM   (SELECT     inv_grp.invoice_group_id AS Invoice_Group_Id,
                         inv.invoice_id AS Invoice_Id,
                         cli.client_id AS Client_Id,
						 tched.timecard_header_id,
						 inv_grp.Wc_Group_Id
              FROM       Capspay.Pr_Invoice_Group inv_grp
              INNER JOIN Capspay.Pr_Invoice inv ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                   AND inv.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch ON inv.invoice_id = batch.invoice_id
                                                   AND batch.is_deleted = 0
              --  capture all invoices/batches when a single invoice number/batch is supplied            
              INNER JOIN Capspay.Pr_Invoice inv2 ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                                    AND inv2.is_deleted = 0
              INNER JOIN Capspay.Pa_Batch batch2 ON inv2.invoice_id = batch2.invoice_id
                                                    AND batch2.is_deleted = 0
              INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                       AND inv_grp.is_deleted = 0
              INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
                                                    AND proj.is_deleted = 0
              INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                                  AND cli.is_deleted = 0
              INNER JOIN Capspay.Ax_Office office ON batch.office_id = office.office_id
                                                     AND office.is_deleted = 0
              INNER JOIN Capspay.Tc_Timecard_Header tched ON sheet.pay_sheet_id = tched.pay_sheet_id
                                                             AND tched.is_deleted = 0
              LEFT JOIN Capspay.Tc_Timecard_Billing_Workers_Comp wc ON tched.timecard_header_id = wc.timecard_header_id
                                                              AND wc.is_deleted = 0
			  left JOIN Capspay.Cf_Wc_Code wcc
					ON wcc.Wc_Code_Id = wc.Wc_Code_Id
			  left JOIN [CapsPay].[Cf_Wc_Group] wcg
					ON inv_grp.Wc_Group_Id = wcg.Wc_Group_Id
					and wcg.is_deleted = 0
			  left JOIN [CapsPay].[Cf_Wc_State] wcs
					ON wc.Wc_state_Id = wcs.Wc_state_Id
					AND wcs.is_deleted = 0
              WHERE      inv_grp.eor_id = @P_Eor
                         AND (@P_Invoice_Group_From IS NULL
                               OR (inv_grp.invoice_group_id >= @P_Invoice_Group_From
                                   AND inv_grp.invoice_group_id <= @P_Invoice_Group_To))
                         AND (@P_Invoice_Num_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_Num_From
                                   AND inv.invoice_num <= @P_Invoice_Num_To))
                         AND (@P_Batch_Id_From IS NULL
                               OR (batch.batch_id >= @P_Batch_Id_From
                                   AND batch.batch_id <= @P_Batch_Id_To))
                         AND (@P_Office IS NULL
                               OR (office.office_id = @P_Office))
                         AND (@P_Client_Id IS NULL
                               OR (cli.client_id IN (SELECT *
                                                     FROM   #tmp_client_id)))
                         AND (@P_Project_Id IS NULL
                               OR (Proj.project_id IN (SELECT *
                                                       FROM   #tmp_project_id)))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Work_Date_From IS NULL
                               OR (wc.work_date >= @P_Work_Date_From
                                   AND wc.work_date <= @P_Work_Date_To))
                         AND ((@P_Invoice_State = 0
                               AND inv_grp.is_sent_to_accounting = 1) -- sent to A/C 
                               OR (@P_Invoice_State = 1
                                   AND (inv_grp.is_sent_to_accounting = 0
                                        AND inv_grp.is_finalized = 1)) -- finalized only
                               OR (@P_Invoice_State = 2
                                   AND inv_grp.is_finalized = 0) -- unfinalized
                               OR (isnull(@P_Invoice_State, 3) = 3)-- don't care
                             )
                         AND inv_grp.is_deleted = 0
						 ) k
      WHERE k.Timecard_Header_Id is not null
      GROUP BY k.Invoice_Group_Id, k.Invoice_Id, k.Client_Id, k.timecard_header_id, k.Wc_Group_Id; -- , k.wc_code_id, k.sub_wc_code

	  select @P_End_date =  max(pay_date)
	  from #tmpkeys K 
	  JOIN CapsPay.Pr_Invoice_Group ig
	  on k.invoice_group_id = ig.Invoice_Group_Id
	  and ig.Is_Deleted = 0;


--select * from #ee_list
--drop table #ee_list
select ig.eor_id, -- ig.invoice_group_id, -- tch.timecard_header_id, 
ps.Eor_Employee_Id, ps.ssn, ps.last_name, ps.first_name, addr.State as resident_state, 1 as is_resident_state
into #ee_list
from capspay.pr_invoice_group ig (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.pr_invoice inv 
on ig.invoice_group_id = inv.Invoice_Group_Id
and inv.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.pay_sheet_id
and tch.is_deleted = 0
INNER JOIN #tmpkeys k ON k.timecard_header_id = tch.timecard_header_id
                                                AND tch.is_deleted = 0
join capspay.Eo_Eor_Employee_Address addr (NOLOCK)
on ps.Eor_Employee_Address_Res_Id = addr.Eor_Employee_Address_Id
join capspay.pa_batch ba (nolock)
on tch.batch_id = ba.batch_id
and ba.is_deleted = 0
    INNER JOIN Capspay.Cl_Project proj ON ba.project_id = proj.project_id
                                        AND proj.is_deleted = 0
    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                        AND cli.is_deleted = 0
    INNER JOIN Capspay.Ax_Office office ON ba.office_id = office.office_id
                                            AND office.is_deleted = 0
join
(
select ig.eor_id, ps.eor_employee_id -- , max(ps.pay_date) pay_date
from capspay.pr_invoice_group ig (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.pay_sheet_id
and tch.is_deleted = 0
INNER JOIN #tmpkeys k ON k.timecard_header_id = tch.timecard_header_id
                                                AND tch.is_deleted = 0
group by ps.Eor_Employee_Id, ig.eor_id
) t2
on -- ps.pay_date = t2.pay_date on
ps.Eor_Employee_Id = t2.Eor_Employee_Id
and ig.eor_id = t2.eor_id
group by ps.Eor_Employee_Id, ig.eor_id, ps.ssn, ps.last_name, ps.first_name, addr.State;


IF OBJECT_ID('tempdb..#gross_wages') IS NOT NULL
       DROP TABLE #gross_wages;
SELECT eor_id, invoice_group_id, timecard_header_id, 
eor_employee_id, work_state, work_country, hire_state, sum(gross) gross_wages, schedule_occupation_id
into #gross_wages
from
(
select ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, tch.Eor_Employee_Id, sloc.loc_state as work_state, ISNULL(sloc.country, '') as work_country, case when ig.eor_id = 3 then ea.state else hloc.loc_state end as hire_state, (tcg.G_Gross) gross, tcg.schedule_occupation_id
from #tmpkeys k 
join capspay.pr_invoice_group ig (nolock)
on k.invoice_group_id = ig.Invoice_Group_Id
and ig.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
ON k.timecard_header_id = tch.timecard_header_id
                         AND tch.is_deleted = 0
join capspay.Tc_Timecard_gross tcg (NOLOCK)
on tch.Timecard_Header_Id = tcg.Timecard_Header_Id
and tcg.is_deleted = 0
join capspay.Su_Location sloc (nolock)
on tcg.Location_Id = sloc.Location_Id
and sloc.is_deleted = 0
join capspay.pa_batch ba (NOLOCK)
ON ba.batch_id = tch.batch_id
and ba.is_deleted = 0
join capspay.Cl_Project proj 
on ba.project_id = proj.project_id
and proj.is_deleted = 0
join capspay.su_location loc
on loc.Location_Id = tcg.Location_Id
and loc.is_deleted = 0
join capspay.su_location hloc
on hloc.Location_Id = tch.Location_Id
and hloc.is_deleted = 0
join capspay.ps_pay_sheet ps (nolock)
on ps.Pay_Sheet_Id=tch.pay_sheet_id
and ps.is_deleted = 0
join capspay.Eo_Eor_Employee_Address ea
on ps.Eor_Employee_Address_Res_Id = ea.Eor_Employee_Address_Id
join capspay.pr_invoice inv 
on ig.invoice_group_id = inv.Invoice_Group_Id
and inv.is_deleted = 0
    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                        AND cli.is_deleted = 0
    INNER JOIN Capspay.Ax_Office office ON ba.office_id = office.office_id
                                            AND office.is_deleted = 0
union all
select ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, tch.Eor_Employee_Id, COALESCE(tco.Work_State, loc.loc_state) as work_state, ISNULL(loc.country, '') as work_country, case when ig.eor_id = 3 then ea.state else COALESCE(tco.Work_State, loc.loc_state) end as hire_state, (tco.Other_Pay_Total_Gross) gross, tco.schedule_occupation_id
from #tmpkeys k 
join capspay.pr_invoice_group ig (NOLOCK)
ON k.invoice_group_id = ig.Invoice_Group_Id
                     AND ig.is_deleted = 0
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on k.timecard_header_id = tch.Timecard_Header_Id
and tch.Is_Deleted = 0
and tch.is_deleted = 0
join capspay.Tc_Other_Pay tco (NOLOCK)
on tch.Timecard_Header_Id = tco.Timecard_Header_Id
and tco.is_deleted = 0
join capspay.su_location loc (NOLOCK)
on loc.Location_Id = tch.Location_Id
and loc.is_deleted = 0
join capspay.Eo_Eor_Employee_Address ea
on ps.Eor_Employee_Address_Res_Id = ea.Eor_Employee_Address_Id
join capspay.pr_invoice inv 
on ig.invoice_group_id = inv.Invoice_Group_Id
and inv.is_deleted = 0
join capspay.pa_batch ba (NOLOCK)
ON ba.batch_id = tch.batch_id
and ba.is_deleted = 0
join capspay.Cl_Project proj 
on ba.project_id = proj.project_id
and proj.is_deleted = 0
    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                        AND cli.is_deleted = 0
    INNER JOIN Capspay.Ax_Office office ON ba.office_id = office.office_id
                                            AND office.is_deleted = 0
union all
select ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, tch.Eor_Employee_Id, COALESCE(tce.Work_State, loc.loc_state) as work_state, ISNULL(loc.country, '') as work_country, case when ig.eor_id = 3 then ea.state else COALESCE(tce.Work_State, loc.loc_state) end as hire_state, (tce.Expense_Amount) gross, tce.schedule_occupation_id
from #tmpkeys k 
join capspay.pr_invoice_group ig (nolock)
on k.invoice_group_id = ig.Invoice_Group_Id
and ig.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
ON k.timecard_header_id = tch.timecard_header_id
                         AND tch.is_deleted = 0
join capspay.Tc_expense tce (NOLOCK)
on tch.Timecard_Header_Id = tce.Timecard_Header_Id
and tce.is_deleted = 0
join capspay.Su_Location sloc (nolock)
on tce.Location_Id = sloc.Location_Id
and sloc.is_deleted = 0
join capspay.pa_batch ba (NOLOCK)
ON ba.batch_id = tch.batch_id
and ba.is_deleted = 0
join capspay.Cl_Project proj 
on ba.project_id = proj.project_id
and proj.is_deleted = 0
join capspay.su_location loc
on loc.Location_Id = tce.Location_Id
and loc.is_deleted = 0
join capspay.su_location hloc
on hloc.Location_Id = tch.Location_Id
and hloc.is_deleted = 0
join capspay.ps_pay_sheet ps (nolock)
on ps.Pay_Sheet_Id=tch.pay_sheet_id
and ps.is_deleted = 0
join capspay.Eo_Eor_Employee_Address ea
on ps.Eor_Employee_Address_Res_Id = ea.Eor_Employee_Address_Id
join capspay.pr_invoice inv 
on ig.invoice_group_id = inv.Invoice_Group_Id
and inv.is_deleted = 0
    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                        AND cli.is_deleted = 0
    INNER JOIN Capspay.Ax_Office office ON ba.office_id = office.office_id
                                            AND office.is_deleted = 0
) gross
group by eor_id, invoice_group_id, Timecard_Header_Id, 
Eor_Employee_Id, work_state, work_country, hire_state,schedule_occupation_id;



IF OBJECT_ID('tempdb..#wci_gross_wages') IS NOT NULL
       DROP TABLE #wci_gross_wages;
SELECT Wc_Group_Id, eor_id, invoice_group_id, timecard_header_id, 
eor_employee_id, work_state, work_country, work_year_week, sum(gross) gross_wages, rate, limit, Schedule_Occupation_Id
into #wci_gross_wages
from
(
select ig.Wc_Group_Id, ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, 
tch.Eor_Employee_Id, loc.loc_state as work_state, ISNULL(loc.country, '') as work_country, CONVERT(CHAR(2), DATEPART(week, tcg.work_start_date)) AS work_year_week, (tcg.G_Gross) gross, convert(decimal(16, 6), 0.00) as rate, convert(decimal(16, 4), 0.00) as limit, tcg.Schedule_Occupation_Id
from capspay.pr_invoice_group ig (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.pay_sheet_id
and tch.is_deleted = 0
INNER JOIN #tmpkeys k ON k.timecard_header_id = tch.timecard_header_id
                                                AND tch.is_deleted = 0
join capspay.Tc_Timecard_gross tcg (NOLOCK)
on tch.Timecard_Header_Id = tcg.Timecard_Header_Id
and tcg.is_deleted = 0
join capspay.pa_batch ba (nolock)
on ba.batch_id = tch.batch_id
and ba.is_deleted = 0
join capspay.cl_project proj (nolock)
on ba.project_id = proj.project_id
and proj.is_deleted = 0
join capspay.cl_client cli (NOLOCK)
on proj.client_id = cli.client_id
and cli.is_deleted = 0
join capspay.Su_Location loc (nolock)
on tcg.Location_Id = loc.Location_Id
and loc.is_deleted = 0
and tcg.[Is_Compable] = 1
join capspay.Aa_Employee_Type emp_type
on ps.Employee_Type_Id = emp_type.Employee_Type_Id
and emp_type.is_deleted = 0
INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON tcg.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                            AND sched_occ.is_deleted = 0
INNER JOIN      Capspay.Ax_Work_Comp_Def wcdef ON proj.contract_type_id = wcdef.contract_type_id
                                                AND sched_occ.wcomp_type_code = wcdef.work_comp_type
                                                AND wcdef.is_deleted = 0
INNER JOIN      Capspay.Ax_Work_Comp_Mapping wcmap ON wcdef.ax_work_comp_def_id = wcmap.ax_work_comp_def_id
                                                    AND loc.loc_state = wcmap.state
                                                    AND wcmap.is_deleted = 0
INNER JOIN      Capspay.Cf_Wc_Group wcg ON wcg.wc_group_id = COALESCE(proj.wc_group_id, cli.wc_group_id)
                                            AND (-- emp_type.employee_type != 'CORP' OR
                                                wcg.is_exclude_corp = 0)
                                            AND wcg.is_active = 1
                                            AND wcg.is_deleted = 0
join capspay.pr_pay_type pt (NOLOCK)
ON tcg.Pay_Type_Id = pt.pay_type_id
and pt.is_deleted = 0
and tcg.Is_Compable = 1
and (wcg.Is_Ot_Premium = 1 and pt.Is_Overtime_Pay = 0)
union all
select ig.Wc_Group_Id, ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, tch.Eor_Employee_Id, COALESCE(tco.Work_State, loc.loc_state) as work_state , ISNULL(loc.country, '') as work_country, CONCAT(CONVERT(CHAR(4), DATEPART(year, tco.Other_Pay_Date)), CONVERT(CHAR(2), DATEPART(week, tco.other_pay_date))) AS work_year_week, (tco.Other_Pay_Total_Gross) gross, convert(decimal(16, 6), 0.00) as rate, convert(decimal(16, 4), 0.00) as limit, tco.Schedule_Occupation_Id
from capspay.pr_invoice_group ig (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.pay_sheet_id
and tch.is_deleted = 0
INNER JOIN #tmpkeys k ON k.timecard_header_id = tch.timecard_header_id
                                                AND tch.is_deleted = 0
join capspay.Tc_Other_Pay tco (NOLOCK)
on tch.Timecard_Header_Id = tco.Timecard_Header_Id
and tco.is_deleted = 0
and tco.[Is_Compable] = 1
join capspay.Su_Location loc (nolock)
on tch.Location_Id = loc.Location_Id
and loc.is_deleted = 0
join capspay.pa_batch ba (NOLOCK)
ON ba.batch_id = tch.batch_id
and ba.is_deleted = 0
join capspay.Cl_Project proj 
on ba.project_id = proj.project_id
and proj.is_deleted = 0
join capspay.cl_client cli
on proj.client_id = cli.client_id
and cli.is_deleted = 0
join capspay.Aa_Employee_Type emp_type
on ps.Employee_Type_Id = emp_type.Employee_Type_Id
and emp_type.is_deleted = 0
INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON tco.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                            AND sched_occ.is_deleted = 0
INNER JOIN      Capspay.Ax_Work_Comp_Def wcdef ON proj.contract_type_id = wcdef.contract_type_id
                                                AND sched_occ.wcomp_type_code = wcdef.work_comp_type
                                                AND wcdef.is_deleted = 0
INNER JOIN      Capspay.Ax_Work_Comp_Mapping wcmap ON wcdef.ax_work_comp_def_id = wcmap.ax_work_comp_def_id
                                                    AND loc.loc_state = wcmap.state
                                                    AND wcmap.is_deleted = 0
INNER JOIN      Capspay.Cf_Wc_Group wcg ON wcg.wc_group_id = COALESCE(proj.wc_group_id, cli.wc_group_id)
                                            AND (-- emp_type.employee_type != 'CORP' OR
                                                wcg.is_exclude_corp = 0)
                                            AND wcg.is_active = 1
                                            AND wcg.is_deleted = 0
join capspay.pr_pay_type pt (NOLOCK)
ON tco.Pay_Type_Id = pt.pay_type_id
and pt.is_deleted = 0
and tco.Is_Compable = 1
and (wcg.Is_Ot_Premium = 1 and pt.Is_Overtime_Pay = 0)
--INNER JOIN      Capspay.Cf_Wc_State wcstate ON wcg.wc_group_id = wcstate.wc_group_id
--                                                AND st.state_code = wcstate.state
--                                                AND wcstate.is_deleted = 0
--                                                AND COALESCE(wcstate.is_employee_workers_comp, 0) = 1

union all
select ig.wc_group_id, ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, tch.Eor_Employee_Id, sloc.loc_state as work_state, ISNULL(sloc.country, '') as work_country, CONCAT(CONVERT(CHAR(4), DATEPART(year, tce.Expense_Date)), CONVERT(CHAR(2), DATEPART(week, tce.Expense_Date))) AS work_year_week, (tce.Expense_Amount) gross, convert(decimal(16, 6), 0.00) as rate, convert(decimal(16, 4), 0.00) as limit, tce.Schedule_Occupation_Id
from capspay.pr_invoice_group ig (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.pay_sheet_id
and tch.is_deleted = 0
INNER JOIN #tmpkeys k ON k.timecard_header_id = tch.timecard_header_id
                                                AND tch.is_deleted = 0
join capspay.Tc_expense tce (NOLOCK)
on tch.Timecard_Header_Id = tce.Timecard_Header_Id
and tce.is_deleted = 0
and tce.[Is_Compable] = 1
join capspay.Su_Location sloc (nolock)
on sloc.Location_Id = coalesce(tce.location_id, tch.location_id)
and sloc.is_deleted = 0
join capspay.pa_batch ba (NOLOCK)
ON ba.batch_id = tch.batch_id
and ba.is_deleted = 0
join capspay.Cl_Project proj 
on ba.project_id = proj.project_id
and proj.is_deleted = 0
join capspay.cl_client cli
on proj.client_id = cli.client_id
and cli.is_deleted = 0
join capspay.Aa_Employee_Type emp_type
on ps.Employee_Type_Id = emp_type.Employee_Type_Id
and emp_type.is_deleted = 0
INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON tce.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                            AND sched_occ.is_deleted = 0
INNER JOIN      Capspay.Ax_Work_Comp_Def wcdef ON proj.contract_type_id = wcdef.contract_type_id
                                                AND sched_occ.wcomp_type_code = wcdef.work_comp_type
                                                AND wcdef.is_deleted = 0
INNER JOIN      Capspay.Ax_Work_Comp_Mapping wcmap ON wcdef.ax_work_comp_def_id = wcmap.ax_work_comp_def_id
                                                    AND sloc.loc_state = wcmap.state
                                                    AND wcmap.is_deleted = 0
INNER JOIN      Capspay.Cf_Wc_Group wcg ON wcg.wc_group_id = COALESCE(proj.wc_group_id, cli.wc_group_id)
                                            AND (-- emp_type.employee_type != 'CORP' OR
                                                wcg.is_exclude_corp = 0)
                                            AND wcg.is_active = 1
                                            AND wcg.is_deleted = 0
join capspay.pr_pay_type pt (NOLOCK)
ON tce.Pay_Type_Id = pt.pay_type_id
and pt.is_deleted = 0
and tce.Is_Compable = 1
and (wcg.Is_Ot_Premium = 1 and pt.Is_Overtime_Pay = 0)
--INNER JOIN      Capspay.Cf_Wc_State wcstate ON wcg.wc_group_id = wcstate.wc_group_id
--                                                AND st.state_code = wcstate.state
--                                                AND wcstate.is_deleted = 0
--                                                AND COALESCE(wcstate.is_employee_workers_comp, 0) = 1

-- where ig.invoice_group_id = 496365
) gross
group by wc_group_id, eor_id, invoice_group_id, Timecard_Header_Id, 
Eor_Employee_Id, work_state, work_country, work_year_week, rate, limit, Schedule_Occupation_Id;



IF OBJECT_ID('tempdb..#overtime_wages') IS NOT NULL
       DROP TABLE #overtime_wages;
SELECT eor_id, invoice_group_id, timecard_header_id, 
eor_employee_id, work_state, work_country, work_year_week, sum(gross) gross_wages, rate, limit, Schedule_Occupation_Id
into #overtime_wages
from
(
select ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, tch.Eor_Employee_Id, loc.loc_state as work_state, ISNULL(loc.country, '') as work_country, CONCAT(CONVERT(CHAR(4), DATEPART(year, tcg.work_start_date)), CONVERT(CHAR(2), DATEPART(week, tcg.work_start_date))) AS work_year_week, (tcg.G_Gross) gross, convert(decimal(16, 6), 0.00) as rate, convert(decimal(16, 4), 0.00) as limit, tcg.Schedule_Occupation_Id
from capspay.pr_invoice_group ig (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.pay_sheet_id
and tch.is_deleted = 0
INNER JOIN #tmpkeys k ON k.timecard_header_id = tch.timecard_header_id
                                                AND tch.is_deleted = 0
join capspay.Tc_Timecard_gross tcg (NOLOCK)
on tch.Timecard_Header_Id = tcg.Timecard_Header_Id
and tcg.is_deleted = 0
join capspay.pa_batch ba (nolock)
on ba.batch_id = tch.batch_id
and ba.is_deleted = 0
join capspay.cl_project proj (nolock)
on ba.project_id = proj.project_id
and proj.is_deleted = 0
join capspay.cl_client cli (NOLOCK)
on proj.client_id = cli.client_id
and cli.is_deleted = 0
join capspay.Su_Location loc (nolock)
on tcg.Location_Id = loc.Location_Id
and loc.is_deleted = 0
and tcg.[Is_Compable] = 1
join capspay.Aa_Employee_Type emp_type
on ps.Employee_Type_Id = emp_type.Employee_Type_Id
and emp_type.is_deleted = 0
INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON tcg.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                            AND sched_occ.is_deleted = 0
INNER JOIN      Capspay.Ax_Work_Comp_Def wcdef ON proj.contract_type_id = wcdef.contract_type_id
                                                AND sched_occ.wcomp_type_code = wcdef.work_comp_type
                                                AND wcdef.is_deleted = 0
INNER JOIN      Capspay.Ax_Work_Comp_Mapping wcmap ON wcdef.ax_work_comp_def_id = wcmap.ax_work_comp_def_id
                                                    AND loc.loc_state = wcmap.state
                                                    AND wcmap.is_deleted = 0
INNER JOIN      Capspay.Cf_Wc_Group wcg ON wcg.wc_group_id = COALESCE(proj.wc_group_id, cli.wc_group_id)
                                            AND (-- emp_type.employee_type != 'CORP' OR
                                                wcg.is_exclude_corp = 0)
                                            AND wcg.is_active = 1
                                            AND wcg.is_deleted = 0
join capspay.pr_pay_type pt (NOLOCK)
ON tcg.Pay_Type_Id = pt.pay_type_id
and pt.is_deleted = 0
and pt.Is_Compable = 1
and (wcg.Is_Ot_Premium = 1 and pt.Is_Overtime_Pay = 1)
union all
select ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, tch.Eor_Employee_Id, COALESCE(tco.Work_State, loc.loc_state) as work_state, ISNULL(loc.country, '') as work_country, CONCAT(CONVERT(CHAR(4), DATEPART(year, tco.Other_Pay_Date)), CONVERT(CHAR(2), DATEPART(week, tco.other_pay_date))) AS work_year_week, (tco.Other_Pay_Total_Gross) gross, convert(decimal(16, 6), 0.00) as rate, convert(decimal(16, 4), 0.00) as limit, tco.Schedule_Occupation_Id
from capspay.pr_invoice_group ig (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.pay_sheet_id
and tch.is_deleted = 0
INNER JOIN #tmpkeys k ON k.timecard_header_id = tch.timecard_header_id
                                                AND tch.is_deleted = 0
join capspay.Tc_Other_Pay tco (NOLOCK)
on tch.Timecard_Header_Id = tco.Timecard_Header_Id
and tco.is_deleted = 0
and tco.[Is_Compable] = 1
join capspay.Su_Location loc (nolock)
on tch.Location_Id = loc.Location_Id
and loc.is_deleted = 0
join capspay.pa_batch ba (NOLOCK)
ON ba.batch_id = tch.batch_id
and ba.is_deleted = 0
join capspay.Cl_Project proj 
on ba.project_id = proj.project_id
and proj.is_deleted = 0
join capspay.cl_client cli
on proj.client_id = cli.client_id
and cli.is_deleted = 0
join capspay.Aa_Employee_Type emp_type
on ps.Employee_Type_Id = emp_type.Employee_Type_Id
and emp_type.is_deleted = 0
INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON tco.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                            AND sched_occ.is_deleted = 0
INNER JOIN      Capspay.Ax_Work_Comp_Def wcdef ON proj.contract_type_id = wcdef.contract_type_id
                                                AND sched_occ.wcomp_type_code = wcdef.work_comp_type
                                                AND wcdef.is_deleted = 0
INNER JOIN      Capspay.Ax_Work_Comp_Mapping wcmap ON wcdef.ax_work_comp_def_id = wcmap.ax_work_comp_def_id
                                                    AND loc.loc_state = wcmap.state
                                                    AND wcmap.is_deleted = 0
INNER JOIN      Capspay.Cf_Wc_Group wcg ON wcg.wc_group_id = COALESCE(proj.wc_group_id, cli.wc_group_id)
                                            AND (-- emp_type.employee_type != 'CORP' OR
                                                wcg.is_exclude_corp = 0)
                                            AND wcg.is_active = 1
                                            AND wcg.is_deleted = 0
join capspay.pr_pay_type pt (NOLOCK)
ON tco.Pay_Type_Id = pt.pay_type_id
and pt.is_deleted = 0
and pt.Is_Compable = 1
and (wcg.Is_Ot_Premium = 1 and pt.Is_Overtime_Pay = 1)
union all
select ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, tch.Eor_Employee_Id, sloc.loc_state as work_state, ISNULL(sloc.country, '') as work_country, CONCAT(CONVERT(CHAR(4), DATEPART(year, tce.Expense_Date)), CONVERT(CHAR(2), DATEPART(week, tce.Expense_Date))) AS work_year_week, (tce.Expense_Amount) gross, convert(decimal(16, 6), 0.00) as rate, convert(decimal(16, 4), 0.00) as limit, tce.Schedule_Occupation_Id
from capspay.pr_invoice_group ig (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.pay_sheet_id
and tch.is_deleted = 0
INNER JOIN #tmpkeys k ON k.timecard_header_id = tch.timecard_header_id
                                                AND tch.is_deleted = 0
join capspay.Tc_expense tce (NOLOCK)
on tch.Timecard_Header_Id = tce.Timecard_Header_Id
and tce.is_deleted = 0
and tce.[Is_Compable] = 1
join capspay.Su_Location sloc (nolock)
on sloc.Location_Id = coalesce(tce.location_id, tch.location_id)
and sloc.is_deleted = 0
join capspay.pa_batch ba (NOLOCK)
ON ba.batch_id = tch.batch_id
and ba.is_deleted = 0
join capspay.Cl_Project proj 
on ba.project_id = proj.project_id
and proj.is_deleted = 0
join capspay.cl_client cli
on proj.client_id = cli.client_id
and cli.is_deleted = 0
join capspay.Aa_Employee_Type emp_type
on ps.Employee_Type_Id = emp_type.Employee_Type_Id
and emp_type.is_deleted = 0
INNER JOIN      Capspay.Hg_Schedule_Occupation sched_occ ON tce.schedule_occupation_id = sched_occ.schedule_occupation_id
                                                            AND sched_occ.is_deleted = 0
INNER JOIN      Capspay.Ax_Work_Comp_Def wcdef ON proj.contract_type_id = wcdef.contract_type_id
                                                AND sched_occ.wcomp_type_code = wcdef.work_comp_type
                                                AND wcdef.is_deleted = 0
INNER JOIN      Capspay.Ax_Work_Comp_Mapping wcmap ON wcdef.ax_work_comp_def_id = wcmap.ax_work_comp_def_id
                                                    AND sloc.loc_state = wcmap.state
                                                    AND wcmap.is_deleted = 0
INNER JOIN      Capspay.Cf_Wc_Group wcg ON wcg.wc_group_id = COALESCE(proj.wc_group_id, cli.wc_group_id)
                                            AND (-- emp_type.employee_type != 'CORP' OR
                                                wcg.is_exclude_corp = 0)
                                            AND wcg.is_active = 1
                                            AND wcg.is_deleted = 0
join capspay.pr_pay_type pt (NOLOCK)
ON tce.Pay_Type_Id = pt.pay_type_id
and pt.is_deleted = 0
and pt.Is_Compable = 1
and (wcg.Is_Ot_Premium = 1 and pt.Is_Overtime_Pay = 1)
) gross
group by eor_id, invoice_group_id, Timecard_Header_Id, 
Eor_Employee_Id, work_state, work_country, work_year_week, rate, limit, Schedule_Occupation_Id;



IF OBJECT_ID('tempdb..#expense_no_wci_wages') IS NOT NULL
       DROP TABLE #expense_no_wci_wages;
SELECT eor_id, invoice_group_id, timecard_header_id, 
eor_employee_id, work_state, work_country, sum(gross) gross_wages, Schedule_Occupation_Id
into #expense_no_wci_wages
from
(
select ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, tch.Eor_Employee_Id, sloc.loc_state as work_state, ISNULL(sloc.country, '') as work_country, (tcg.G_Gross) gross, tcg.schedule_occupation_id
from capspay.pr_invoice_group ig (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.pay_sheet_id
and tch.is_deleted = 0
INNER JOIN #tmpkeys k ON k.timecard_header_id = tch.timecard_header_id
                                                AND tch.is_deleted = 0
join capspay.Tc_Timecard_gross tcg (NOLOCK)
on tch.Timecard_Header_Id = tcg.Timecard_Header_Id
and tcg.is_deleted = 0
join capspay.Su_Location sloc (nolock)
on tcg.Location_Id = sloc.Location_Id
and sloc.is_deleted = 0
join capspay.pr_pay_type pt (nolock)
ON tcg.pay_type_id = pt.pay_type_id 
and pt.is_deleted = 0
and pt.Is_Compable = 0
and pt.Is_Expense = 1
join capspay.Eo_Eor_Employee_Address ea (NOLOCK)
on ea.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
join capspay.pa_batch ba (nolock)
on tch.batch_id = ba.batch_id
and ba.is_deleted = 0
join capspay.Pr_Invoice inv (nolock)
on inv.Invoice_Group_Id = ig.Invoice_Group_Id
and inv.Is_Deleted = 0
    INNER JOIN Capspay.Cl_Project proj ON ba.project_id = proj.project_id
                                        AND proj.is_deleted = 0
    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                        AND cli.is_deleted = 0
    INNER JOIN Capspay.Ax_Office office ON ba.office_id = office.office_id
                                            AND office.is_deleted = 0
    LEFT JOIN Capspay.Tc_Timecard_Billing_Workers_Comp wc ON tch.timecard_header_id = wc.timecard_header_id
                                                    AND wc.is_deleted = 0
union all
select ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, tch.Eor_Employee_Id, COALESCE(tco.Work_State, sloc.loc_state) as work_state, ISNULL(sloc.country, '') as work_country, (tco.Other_Pay_Total_Gross) gross, tco.schedule_occupation_id
from #tmpkeys k
join capspay.pr_invoice_group ig (NOLOCK)
on k.invoice_group_id = ig.Invoice_Group_Id
and ig.is_deleted = 0
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.pay_sheet_id
and tch.is_deleted = 0
and k.timecard_header_id = tch.timecard_header_id
			AND tch.is_deleted = 0
join capspay.Tc_Other_Pay tco (NOLOCK)
on tch.Timecard_Header_Id = tco.Timecard_Header_Id
and tco.is_deleted = 0
join capspay.Su_Location sloc (nolock)
on tch.Location_Id = sloc.Location_Id
and sloc.is_deleted = 0
join capspay.pr_pay_type pt (nolock)
ON tco.pay_type_id = pt.pay_type_id 
and pt.is_deleted = 0
and pt.Is_Compable = 0
and pt.Is_Expense = 1
join capspay.Eo_Eor_Employee_Address ea (NOLOCK)
on ea.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
join capspay.pa_batch ba (nolock)
on tch.batch_id = ba.batch_id
and ba.is_deleted = 0
join capspay.Pr_Invoice inv (nolock)
on inv.Invoice_Group_Id = ig.Invoice_Group_Id
and inv.Is_Deleted = 0
    INNER JOIN Capspay.Cl_Project proj ON ba.project_id = proj.project_id
                                        AND proj.is_deleted = 0
    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                        AND cli.is_deleted = 0
    INNER JOIN Capspay.Ax_Office office ON ba.office_id = office.office_id
                                            AND office.is_deleted = 0
union all
select ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, tch.Eor_Employee_Id, sloc.loc_state as work_state, ISNULL(sloc.country, '') as work_country, (tce.Expense_Amount) gross, tce.schedule_occupation_id
from #tmpkeys k
join capspay.pr_invoice_group ig (NOLOCK)
on k.invoice_group_id =ig.Invoice_Group_Id
and ig.is_deleted = 0
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.pay_sheet_id
and tch.is_deleted = 0
and  k.timecard_header_id = tch.timecard_header_id
                           AND tch.is_deleted = 0
join capspay.Tc_expense tce (NOLOCK)
on tch.Timecard_Header_Id = tce.Timecard_Header_Id
and tce.is_deleted = 0
join capspay.Su_Location sloc (nolock)
on sloc.Location_Id = coalesce(tce.location_id, tch.location_id)
and sloc.is_deleted = 0
join capspay.pr_pay_type pt (nolock)
ON tce.pay_type_id = pt.pay_type_id 
and pt.is_deleted = 0
and pt.Is_Compable = 0
and pt.Is_Expense = 1
join capspay.Eo_Eor_Employee_Address ea (NOLOCK)
on ea.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id
join capspay.pa_batch ba (nolock)
on tch.batch_id = ba.batch_id
and ba.is_deleted = 0
join capspay.Pr_Invoice inv (nolock)
on inv.Invoice_Group_Id = ig.Invoice_Group_Id
and inv.Is_Deleted = 0
    INNER JOIN Capspay.Cl_Project proj ON ba.project_id = proj.project_id
                                        AND proj.is_deleted = 0
    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                        AND cli.is_deleted = 0
    INNER JOIN Capspay.Ax_Office office ON ba.office_id = office.office_id
                                            AND office.is_deleted = 0
) gross
group by eor_id, invoice_group_id, Timecard_Header_Id, 
Eor_Employee_Id, work_state, work_country, Schedule_Occupation_Id;




IF OBJECT_ID('tempdb..#corp_no_wci_wages') IS NOT NULL
       DROP TABLE #corp_no_wci_wages;
SELECT eor_id, invoice_group_id, timecard_header_id, 
eor_employee_id, work_state, work_country, sum(gross) gross_wages,
schedule_occupation_id
into #corp_no_wci_wages
from
(
select ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, tch.Eor_Employee_Id, sloc.loc_state as work_state, ISNULL(sloc.country, '') as work_country, (tcg.G_Gross) gross, tcg.schedule_occupation_id
from #tmpkeys k 
join capspay.pr_invoice_group ig (NOLOCK)
on k.invoice_group_id = ig.Invoice_Group_Id
and ig.is_deleted = 0
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.pay_sheet_id
and tch.is_deleted = 0
and tch.Timecard_Header_Id = k.timecard_header_id
and tch.is_deleted = 0
join capspay.Tc_Timecard_gross tcg (NOLOCK)
on tch.Timecard_Header_Id = tcg.Timecard_Header_Id
and tcg.is_deleted = 0
join capspay.Su_Location sloc (nolock)
on tcg.Location_Id = sloc.Location_Id
and sloc.is_deleted = 0
join capspay.pr_pay_type pt (nolock)
ON tcg.pay_type_id = pt.pay_type_id 
and pt.is_deleted = 0
and tcg.Is_Compable = 0
and tcg.Is_Expense = 0
join capspay.Aa_Employee_Type et (nolock)
on ps.Employee_Type_Id = et.Employee_Type_Id
and et.is_deleted = 0
and et.Employee_Type = 'CORP'
join capspay.pa_batch ba (nolock)
on tch.batch_id = ba.batch_id
and ba.is_deleted = 0
join capspay.Pr_Invoice inv (nolock)
on inv.Invoice_Group_Id = ig.Invoice_Group_Id
and inv.Is_Deleted = 0
    INNER JOIN Capspay.Cl_Project proj ON ba.project_id = proj.project_id
                                        AND proj.is_deleted = 0
    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                        AND cli.is_deleted = 0
    INNER JOIN Capspay.Ax_Office office ON ba.office_id = office.office_id
                                            AND office.is_deleted = 0
union all
select ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, tch.Eor_Employee_Id, COALESCE(tco.Work_State, sloc.loc_state) as work_state, ISNULL(sloc.country, '') as work_country ,(tco.Other_Pay_Total_Gross) gross, tco.schedule_occupation_id
from capspay.pr_invoice_group ig (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.pay_sheet_id
and tch.is_deleted = 0
INNER JOIN #tmpkeys k ON k.timecard_header_id = tch.timecard_header_id
                                                AND tch.is_deleted = 0
join capspay.Tc_Other_Pay tco (NOLOCK)
on tch.Timecard_Header_Id = tco.Timecard_Header_Id
and tco.is_deleted = 0
join capspay.Su_Location sloc (nolock)
on tch.Location_Id = sloc.Location_Id
and sloc.is_deleted = 0
join capspay.pr_pay_type pt (nolock)
ON tco.pay_type_id = pt.pay_type_id 
and pt.is_deleted = 0
and tco.Is_Compable = 0
and tco.Is_Expense = 0
join capspay.Aa_Employee_Type et (nolock)
on ps.Employee_Type_Id = et.Employee_Type_Id
and et.is_deleted = 0
and et.Employee_Type = 'CORP'
join capspay.pa_batch ba (nolock)
on tch.batch_id = ba.batch_id
and ba.is_deleted = 0
join capspay.Pr_Invoice inv (nolock)
on inv.Invoice_Group_Id = ig.Invoice_Group_Id
and inv.Is_Deleted = 0
    INNER JOIN Capspay.Cl_Project proj ON ba.project_id = proj.project_id
                                        AND proj.is_deleted = 0
    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                        AND cli.is_deleted = 0
    INNER JOIN Capspay.Ax_Office office ON ba.office_id = office.office_id
                                            AND office.is_deleted = 0
union all
select ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, tch.Eor_Employee_Id, sloc.loc_state as work_state, ISNULL(sloc.country, '') as work_country, (tce.Expense_Amount) gross, tce.schedule_occupation_id
from capspay.pr_invoice_group ig (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.pay_sheet_id
and tch.is_deleted = 0
INNER JOIN #tmpkeys k ON k.timecard_header_id = tch.timecard_header_id
                                                AND tch.is_deleted = 0
join capspay.Tc_expense tce (NOLOCK)
on tch.Timecard_Header_Id = tce.Timecard_Header_Id
and tce.is_deleted = 0
join capspay.Su_Location sloc (nolock)
on sloc.Location_Id = coalesce(tce.location_id, tch.location_id)
and sloc.is_deleted = 0
join capspay.pr_pay_type pt (nolock)
ON tce.pay_type_id = pt.pay_type_id 
and pt.is_deleted = 0
and tce.Is_Compable = 0
and tce.Is_Expense = 0
join capspay.Aa_Employee_Type et (nolock)
on ps.Employee_Type_Id = et.Employee_Type_Id
and et.is_deleted = 0
and et.Employee_Type = 'CORP'
join capspay.pa_batch ba (nolock)
on tch.batch_id = ba.batch_id
and ba.is_deleted = 0
join capspay.Pr_Invoice inv (nolock)
on inv.Invoice_Group_Id = ig.Invoice_Group_Id
and inv.Is_Deleted = 0
    INNER JOIN Capspay.Cl_Project proj ON ba.project_id = proj.project_id
                                        AND proj.is_deleted = 0
    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                        AND cli.is_deleted = 0
    INNER JOIN Capspay.Ax_Office office ON ba.office_id = office.office_id
                                            AND office.is_deleted = 0
) gross
group by eor_id, invoice_group_id, Timecard_Header_Id, 
Eor_Employee_Id, work_state, work_country, schedule_occupation_id;

IF OBJECT_ID('tempdb..#ee_no_wci_wages') IS NOT NULL
       DROP TABLE #ee_no_wci_wages;
SELECT eor_id, invoice_group_id, timecard_header_id, 
eor_employee_id, work_state, work_country, sum(gross) gross_wages,
schedule_occupation_id
into #ee_no_wci_wages
from
(
select ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, tch.Eor_Employee_Id, sloc.loc_state as work_state, ISNULL(sloc.country, '') as work_country, (tcg.G_Gross) gross, tcg.schedule_occupation_id
from capspay.pr_invoice_group ig (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.pay_sheet_id
and tch.is_deleted = 0
INNER JOIN #tmpkeys k ON k.timecard_header_id = tch.timecard_header_id
                                                AND tch.is_deleted = 0
join capspay.Tc_Timecard_gross tcg (NOLOCK)
on tch.Timecard_Header_Id = tcg.Timecard_Header_Id
and tcg.is_deleted = 0
join capspay.Su_Location sloc (nolock)
on tcg.Location_Id = sloc.Location_Id
and sloc.is_deleted = 0
join capspay.pr_pay_type pt (nolock)
ON tcg.pay_type_id = pt.pay_type_id 
and pt.is_deleted = 0
and tcg.Is_Compable = 0
and tcg.Is_Expense = 0
join capspay.Aa_Employee_Type et (nolock)
on ps.Employee_Type_Id = et.Employee_Type_Id
and et.is_deleted = 0
and et.Employee_Type != 'CORP'
join capspay.pa_batch ba (nolock)
on tch.batch_id = ba.batch_id
and ba.is_deleted = 0
join capspay.Pr_Invoice inv (nolock)
on inv.Invoice_Group_Id = ig.Invoice_Group_Id
and inv.Is_Deleted = 0
    INNER JOIN Capspay.Cl_Project proj ON ba.project_id = proj.project_id
                                        AND proj.is_deleted = 0
    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                        AND cli.is_deleted = 0
    INNER JOIN Capspay.Ax_Office office ON ba.office_id = office.office_id
                                            AND office.is_deleted = 0
union all
select ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, tch.Eor_Employee_Id, COALESCE(tco.Work_State, sloc.loc_state) as work_state, ISNULL(sloc.country, '') as work_country ,(tco.Other_Pay_Total_Gross) gross, tco.schedule_occupation_id
from capspay.pr_invoice_group ig (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.pay_sheet_id
and tch.is_deleted = 0
INNER JOIN #tmpkeys k ON k.timecard_header_id = tch.timecard_header_id
                                                AND tch.is_deleted = 0
join capspay.Tc_Other_Pay tco (NOLOCK)
on tch.Timecard_Header_Id = tco.Timecard_Header_Id
and tco.is_deleted = 0
join capspay.Su_Location sloc (nolock)
on tch.Location_Id = sloc.Location_Id
and sloc.is_deleted = 0
join capspay.pr_pay_type pt (nolock)
ON tco.pay_type_id = pt.pay_type_id 
and pt.is_deleted = 0
and tco.Is_Compable = 0
and tco.Is_Expense = 0
join capspay.Aa_Employee_Type et (nolock)
on ps.Employee_Type_Id = et.Employee_Type_Id
and et.is_deleted = 0
and et.Employee_Type != 'CORP'
join capspay.pa_batch ba (nolock)
on tch.batch_id = ba.batch_id
and ba.is_deleted = 0
join capspay.Pr_Invoice inv (nolock)
on inv.Invoice_Group_Id = ig.Invoice_Group_Id
and inv.Is_Deleted = 0
    INNER JOIN Capspay.Cl_Project proj ON ba.project_id = proj.project_id
                                        AND proj.is_deleted = 0
    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                        AND cli.is_deleted = 0
    INNER JOIN Capspay.Ax_Office office ON ba.office_id = office.office_id
                                            AND office.is_deleted = 0
union all
select ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, tch.Eor_Employee_Id, sloc.loc_state as work_state, ISNULL(sloc.country, '') as work_country, (tce.Expense_Amount) gross, tce.schedule_occupation_id
from capspay.pr_invoice_group ig (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.pay_sheet_id
and tch.is_deleted = 0
INNER JOIN #tmpkeys k ON k.timecard_header_id = tch.timecard_header_id
                                                AND tch.is_deleted = 0
join capspay.Tc_expense tce (NOLOCK)
on tch.Timecard_Header_Id = tce.Timecard_Header_Id
and tce.is_deleted = 0
join capspay.Su_Location sloc (nolock)
on sloc.Location_Id = coalesce(tce.location_id, tch.location_id)
and sloc.is_deleted = 0
join capspay.pr_pay_type pt (nolock)
ON tce.pay_type_id = pt.pay_type_id 
and pt.is_deleted = 0
and tce.Is_Compable = 0
and tce.Is_Expense = 0
join capspay.Aa_Employee_Type et (nolock)
on ps.Employee_Type_Id = et.Employee_Type_Id
and et.is_deleted = 0
and et.Employee_Type != 'CORP'
join capspay.pa_batch ba (nolock)
on tch.batch_id = ba.batch_id
and ba.is_deleted = 0
join capspay.Pr_Invoice inv (nolock)
on inv.Invoice_Group_Id = ig.Invoice_Group_Id
and inv.Is_Deleted = 0
    INNER JOIN Capspay.Cl_Project proj ON ba.project_id = proj.project_id
                                        AND proj.is_deleted = 0
    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                        AND cli.is_deleted = 0
    INNER JOIN Capspay.Ax_Office office ON ba.office_id = office.office_id
                                            AND office.is_deleted = 0
) gross
group by eor_id, invoice_group_id, Timecard_Header_Id, 
Eor_Employee_Id, work_state, work_country, schedule_occupation_id;



IF OBJECT_ID('tempdb..#federal_wages') IS NOT NULL
       DROP TABLE #federal_wages;
select ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, 
tch.Eor_Employee_Id, tt.tax_type, sum(tax.Amount) fit, sum(tax.amount_calculated_on) federal_taxable_wages
into #federal_wages
from capspay.pr_invoice_group ig (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.pay_sheet_id
and tch.is_deleted = 0
INNER JOIN #tmpkeys k ON k.timecard_header_id = tch.timecard_header_id
                                                AND tch.is_deleted = 0
join capspay.ps_eor_tax tax (NOLOCK)
on tch.Timecard_Header_Id = tax.Timecard_Header_Id
and tax.is_deleted = 0
join capspay.pr_tax_type tt (NOLOCK)
on tax.tax_type_id = tt.tax_type_id
and tt.is_deleted = 0
and tt.tax_type like '%-fit-%'
and tt.Is_Employer = 0
and tt.Is_Fed  = 1
-- where ig.invoice_group_id = 496365
join capspay.pa_batch ba (nolock)
on tch.batch_id = ba.batch_id
and ba.is_deleted = 0
join capspay.Pr_Invoice inv (nolock)
on inv.Invoice_Group_Id = ig.Invoice_Group_Id
and inv.Is_Deleted = 0
    INNER JOIN Capspay.Cl_Project proj ON ba.project_id = proj.project_id
                                        AND proj.is_deleted = 0
    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                        AND cli.is_deleted = 0
    INNER JOIN Capspay.Ax_Office office ON ba.office_id = office.office_id
                                            AND office.is_deleted = 0
group by ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, 
tch.Eor_Employee_Id, tt.tax_type


IF OBJECT_ID('tempdb..#medicare_wages') IS NOT NULL
       DROP TABLE #medicare_wages;
select ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, 
tch.Eor_Employee_Id, tt.tax_type, sum(tax.Amount) medicare, sum(tax.amount_calculated_on) medicare_wages
into #medicare_wages
from capspay.pr_invoice_group ig (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.pay_sheet_id
and tch.is_deleted = 0
INNER JOIN #tmpkeys k ON k.timecard_header_id = tch.timecard_header_id
                                                AND tch.is_deleted = 0
join capspay.ps_eor_tax tax (NOLOCK)
on tch.Timecard_Header_Id = tax.Timecard_Header_Id
and tax.is_deleted = 0
join capspay.pr_tax_type tt (NOLOCK)
on tax.tax_type_id = tt.tax_type_id
and tt.is_deleted = 0
and tt.tax_type like '%-medi-%'
and tt.Is_Employer = 0
and tt.Is_Fed  = 1
join capspay.pa_batch ba (nolock)
on tch.batch_id = ba.batch_id
and ba.is_deleted = 0
join capspay.Pr_Invoice inv (nolock)
on inv.Invoice_Group_Id = ig.Invoice_Group_Id
and inv.Is_Deleted = 0
    INNER JOIN Capspay.Cl_Project proj ON ba.project_id = proj.project_id
                                        AND proj.is_deleted = 0
    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                        AND cli.is_deleted = 0
    INNER JOIN Capspay.Ax_Office office ON ba.office_id = office.office_id
                                            AND office.is_deleted = 0
group by ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, 
tch.Eor_Employee_Id, tt.tax_type


IF OBJECT_ID('tempdb..#worker_comp') IS NOT NULL
       DROP TABLE #worker_comp;

select ig.eor_id, ig.invoice_group_id, tch.timecard_header_id, 
ig.Wc_Group_Id,
tch.Eor_Employee_Id, wc.Work_State, wccode.Wc_Code, ISNULL(wcsta.sub_wc_code, SPACE(20)) AS sub_wc_code, 
SUM(wc.Amount) as wc_amount, SUM(wc.Amount_Billed_On) as wci_wages,
wc.Wc_State_Id,
wc.Wc_Code_Id,
wc.Schedule_Occupation_Id
INTO #worker_comp
from capspay.pr_invoice_group ig (NOLOCK)
join capspay.ps_pay_sheet ps (NOLOCK)
on ig.invoice_group_id = ps.invoice_group_id
and ig.is_deleted = 0
and ps.is_deleted = 0
join capspay.tc_timecard_header tch (NOLOCK)
on ps.Pay_Sheet_Id = tch.pay_sheet_id
and tch.is_deleted = 0
INNER JOIN #tmpkeys k ON k.timecard_header_id = tch.timecard_header_id
                                                AND tch.is_deleted = 0
join capspay.Tc_Timecard_Billing_Workers_Comp wc (NOLOCK)
on tch.Timecard_Header_Id = wc.Timecard_Header_Id
and wc.is_deleted = 0
join capspay.Cf_Wc_Code wccode (NOLOCK)
on wc.Wc_Code_Id = wccode.Wc_Code_Id
and wccode.is_deleted = 0
join capspay.Cf_Wc_Group wcgrp (NOLOCK)
on ig.Wc_Group_Id = wcgrp.Wc_Group_Id
and wcgrp.is_deleted = 0
INNER JOIN [CapsPay].[Cf_Wc_State] wcsta
ON wc.Wc_state_Id = wcsta.Wc_state_Id
AND wcsta.is_deleted = 0
join capspay.pa_batch ba (nolock)
on tch.batch_id = ba.batch_id
and ba.is_deleted = 0
join capspay.Pr_Invoice inv (nolock)
on inv.Invoice_Group_Id = ig.Invoice_Group_Id
and inv.Is_Deleted = 0
    INNER JOIN Capspay.Cl_Project proj ON ba.project_id = proj.project_id
                                        AND proj.is_deleted = 0
    INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                        AND cli.is_deleted = 0
    INNER JOIN Capspay.Ax_Office office ON ba.office_id = office.office_id
                                            AND office.is_deleted = 0
group by ig.eor_id, ig.invoice_group_id, 
wccode.Wc_Code, wc.Work_State, tch.Eor_Employee_Id, wc.Wc_State_Id,
wc.Wc_Code_Id, tch.Timecard_Header_Id, wc.Schedule_Occupation_Id, ig.Wc_Group_Id, wcsta.sub_wc_code;

--select * from #worker_comp where isnull(sub_wc_code, '') !='';

IF OBJECT_ID('tempdb..#wcs') IS NOT NULL
       DROP TABLE #wcs;

select wcs.*
into #wcs
from
(
select *
from
capspay.cf_wc_state 
where is_deleted = 0
) wcs
join
(
select max(st.Effective_Date) effective_date, st.Wc_Code_Id, st.Wc_Group_Id, isnull(st.sub_wc_code, '') as sub_wc_code, st.state
from #wci_gross_wages wci
join #worker_comp wc
on wci.Timecard_Header_Id = wc.timecard_header_id
and wci.work_state = wc.Work_State
and wci.Schedule_Occupation_Id = wc.schedule_occupation_id
join capspay.Cf_Wc_State st
on wc.Wc_State_Id = st.Wc_State_Id
and wc.Wc_Code_Id =  st.Wc_Code_Id
where st.Effective_Date <=  @P_End_Date
group by st.Wc_Code_Id, st.Wc_Group_Id, st.State, isnull(st.sub_wc_code, '')
) wcs2
on wcs.Effective_Date = wcs2.effective_date
and wcs.Wc_Code_Id = wcs2.Wc_Code_Id
and wcs.Wc_Group_Id = wcs2.Wc_Group_Id
and wcs.sub_wc_code = wcs2.sub_wc_code
and wcs.State = wcs2.State;

/* original
update #wci_gross_wages
set rate = st.Rate, limit = st.Limit
from #wci_gross_wages wci
join #worker_comp wc
on wci.Timecard_Header_Id = wc.timecard_header_id
and wci.work_state = wc.Work_State
and wci.Schedule_Occupation_Id = wc.schedule_occupation_id
join capspay.Cf_Wc_State st
on wc.Wc_State_Id = st.Wc_State_Id
and wc.Wc_Code_Id =  st.Wc_Code_Id
where st.Effective_Date <=  @P_End_Date;
*/

update #wci_gross_wages
set rate = st.Rate, limit = st.Limit
from #wci_gross_wages wci
join #worker_comp wc
on wci.Timecard_Header_Id = wc.timecard_header_id
and wci.work_state = wc.Work_State
and wci.Schedule_Occupation_Id = wc.schedule_occupation_id
join #wcs st
on wc.Wc_State_Id = st.Wc_State_Id
and wc.Wc_Code_Id =  st.Wc_Code_Id
and wc.wc_group_id = st.wc_group_id;


IF OBJECT_ID('tempdb..#t_out') IS NOT NULL
       DROP TABLE #t_out;

CREATE TABLE #t_out
(
id BIGINT IDENTITY(1,1),
ee_record_id BIGINT,
ee_sub_record_id BIGINT,
eor_id INT,
timecard_header_id BIGINT,
eor_employee_id BIGINT,
ssn VARCHAR(11),
last_name VARCHAR(50),
first_name VARCHAR(50),
resident_state VARCHAR(10),
work_state VARCHAR(10),
work_country VARCHAR(10),
hire_state VARCHAR(10),
wc_code VARCHAR(10),
sub_wc_code VARCHAR(20),
gross_wages DECIMAL(18, 2),
federal_taxable_wages DECIMAL(18, 2),
medicare_wages DECIMAL(18, 2),
wci_wages DECIMAL(18, 2),
overtime_excluded_from_wci_wages DECIMAL(18, 2),
self_insured_wages DECIMAL(18, 2),
wages_over_weekly_limits DECIMAL(18, 2),
reimbursements_excluded_from_wci_wages DECIMAL(18, 2),
corp_no_wci_wages DECIMAL(18, 2),
ee_no_wci_wages DECIMAL(18, 2),
schedule_occupation_id BIGINT,
total_timecard_gross_wages DECIMAL(18,2),
is_resident_state BIT 
);

-- select * from #ee_list 

 insert into #t_out (eor_id, timecard_header_id, eor_employee_id, ssn, last_name, first_name, resident_state, work_state, work_country, hire_state, gross_wages, Schedule_Occupation_Id)
 select e.eor_id, w.Timecard_Header_Id, e.Eor_Employee_Id, 
 e.ssn, e.Last_Name,  e.First_Name, e.resident_state, w.work_state, w.work_country,
 w.hire_state,
 SUM(w.gross_wages) gross_wages, Schedule_Occupation_Id
 from #ee_list e
 join #gross_wages w
 on e.Eor_Employee_Id = w.Eor_Employee_Id
 where e.eor_id  in (1, 3)
 group by e.eor_id, e.Eor_Employee_Id, e.ssn, e.Last_Name,  e.First_Name, e.resident_state , w.work_state, w.work_country, w.hire_state, w.Timecard_Header_Id, w.Schedule_Occupation_Id
 order by e.eor_id, e.ssn

 

UPDATE #t_out set is_resident_state = 0;
UPDATE #t_out set is_resident_state = 1 where resident_state = work_state;


 update #t_out
 set federal_taxable_wages = agg.federal_taxable_wages
 FROM #t_out
 join
 (select f.Eor_Employee_Id, ISNULL(SUM(f.federal_taxable_wages), 0) as federal_taxable_wages, timecard_header_id
 FROM #federal_wages f
 group by f.Eor_Employee_Id, f.timecard_header_id
 ) agg
 on #t_out.eor_employee_id = agg.Eor_Employee_Id
 and #t_out.timecard_header_id = agg.Timecard_Header_Id;
 
 update #t_out
 set medicare_wages = agg.medicare_wages
 FROM #t_out
 join
 (select f.Eor_Employee_Id, ISNULL(SUM(f.medicare_wages), 0) as medicare_wages, f.Timecard_Header_Id
 FROM #medicare_wages f
 group by f.Eor_Employee_Id, f.Timecard_Header_Id
 ) agg
 on #t_out.eor_employee_id = agg.Eor_Employee_Id
 and #t_out.timecard_header_id = agg.Timecard_Header_Id;
 
  update #t_out
 set wci_wages = agg.wci_wages,
	wc_code = agg.wc_code,
	sub_wc_code = agg.sub_wc_code
from #t_out
join
(
 select f.Eor_Employee_Id,
 f.Wc_Code,
 f.sub_wc_code,
 f.Work_State,
 ISNULL(SUM(f.wci_wages), 0) AS wci_wages,
 f.Timecard_Header_Id, f.Schedule_Occupation_Id
 from  #worker_comp f
  -- where e.ssn = '001441919'
 group by f.eor_id, f.Eor_Employee_Id, f.wc_code , f.sub_wc_code, f.work_state, f.Timecard_Header_Id, f.Schedule_Occupation_Id
 ) agg
on #t_out.eor_employee_id = agg.Eor_Employee_Id
and #t_out.work_state = agg.Work_State
and #t_out.timecard_header_id = agg.Timecard_Header_Id
and #t_out.Schedule_Occupation_Id = agg.Schedule_Occupation_Id;



 update #t_out
set reimbursements_excluded_from_wci_wages  = agg.no_wci_wages
from #t_out
join
(
 select f.Eor_Employee_Id,
 f.Work_State,
 ISNULL(SUM(f.gross_wages), 0) AS no_wci_wages,
 f.Timecard_Header_Id, f.Schedule_Occupation_Id
 from  #expense_no_wci_wages f
 group by f.eor_id, f.Eor_Employee_Id, f.work_state, f.Timecard_Header_Id, Schedule_Occupation_Id
 ) agg
on #t_out.eor_employee_id = agg.Eor_Employee_Id
and #t_out.work_state = agg.Work_State
and #t_out.timecard_header_id = agg.Timecard_Header_Id;

UPDATE #t_out set overtime_excluded_from_wci_wages = 0;

update #t_out
set overtime_excluded_from_wci_wages  = agg.no_wci_overtime
from #t_out
join
(
 select f.Eor_Employee_Id,
 f.Work_State,
 ISNULL(SUM(f.gross_wages), 0) AS no_wci_overtime,
 f.Timecard_Header_Id, f.Schedule_Occupation_Id
 from  #overtime_wages f
 group by f.eor_id, f.Eor_Employee_Id, f.work_state, f.Timecard_Header_Id, f.Schedule_Occupation_Id
 ) agg
on #t_out.eor_employee_id = agg.Eor_Employee_Id
and #t_out.work_state = agg.Work_State
and #t_out.timecard_header_id = agg.Timecard_Header_Id
and #t_out.Schedule_Occupation_Id = agg.Schedule_Occupation_Id;



/*
corp_no_wci_wages DECIMAL(18, 2),
ee_no_wci_wages DECIMAL(18, 2),

2020-02-24
*/
update #t_out
set corp_no_wci_wages  = agg.no_wci_wages
from #t_out
join
(
 select f.Eor_Employee_Id,
 f.Work_State,
 ISNULL(SUM(f.gross_wages), 0) AS no_wci_wages,
 f.Timecard_Header_Id, f.Schedule_Occupation_Id
 from  #corp_no_wci_wages f
  group by f.eor_id, f.Eor_Employee_Id, f.work_state, f.Timecard_Header_Id, f.Schedule_Occupation_Id
 ) agg
on #t_out.eor_employee_id = agg.Eor_Employee_Id
and #t_out.work_state = agg.Work_State
and #t_out.timecard_header_id = agg.Timecard_Header_Id
and #t_out.Schedule_Occupation_Id = agg.Schedule_Occupation_Id;

update #t_out
set ee_no_wci_wages  = agg.no_wci_wages
from #t_out
join
(
 select f.Eor_Employee_Id,
 f.Work_State,
 ISNULL(SUM(f.gross_wages), 0) AS no_wci_wages,
 f.Timecard_Header_Id, f.Schedule_Occupation_Id
 from  #ee_no_wci_wages f
  group by f.eor_id, f.Eor_Employee_Id, f.work_state, f.Timecard_Header_Id, f.Schedule_Occupation_Id
 ) agg
on #t_out.eor_employee_id = agg.Eor_Employee_Id
and #t_out.work_state = agg.Work_State
and #t_out.timecard_header_id = agg.Timecard_Header_Id
and #t_out.Schedule_Occupation_Id = agg.Schedule_Occupation_Id;



update #t_out set self_insured_wages = 0 where isnull(self_insured_wages, 0) = 0

update #t_out set wages_over_weekly_limits = 0 where isnull(wages_over_weekly_limits, 0) = 0

update #t_out set reimbursements_excluded_from_wci_wages = 0 where isnull(reimbursements_excluded_from_wci_wages, 0) = 0

update #t_out set self_insured_wages = 0 where isnull(self_insured_wages, 0) = 0

update #t_out set ee_no_wci_wages = 0 where isnull(ee_no_wci_wages, 0) = 0

update #t_out set corp_no_wci_wages = 0 where isnull(corp_no_wci_wages, 0) = 0

update #t_out set reimbursements_excluded_from_wci_wages = 0 where isnull(reimbursements_excluded_from_wci_wages, 0) = 0



update #t_out set wages_over_weekly_limits = gross_wages - wci_wages where eor_id = 1;

     IF OBJECT_ID('tempdb..#project_locations') IS NOT NULL
        DROP TABLE #project_locations
	  SELECT invoice_num, MAX(country) AS country, COUNT(*) as foreign_location_count
	  INTO #project_locations
	  FROM
	  (
	  SELECT DISTINCT invoice_num, sloc.country
	  FROM 	capspay.pr_invoice_group ig (NOLOCK)
		join capspay.pr_invoice inv (NOLOCK)
		on ig.invoice_group_id = inv.invoice_group_id
		and ig.is_deleted = 0
		and inv.is_deleted = 0
	  JOIN capspay.pa_batch ba (NOLOCK)
	  ON inv.Invoice_Id = ba.Invoice_Id
	  AND ba.is_deleted = 0
	  join #tmpkeys k on k.invoice_group_id = ig.Invoice_Group_Id
	  and ig.Is_Deleted = 0
	  JOIN capspay.Cl_Project_Location pl (NOLOCK)
	  ON ba.project_id = pl.Project_Id
	  AND pl.is_deleted = 0
	  JOIN capspay.su_location sloc (NOLOCK)
	  ON pl.Location_Id = sloc.Location_Id
	  AND sloc.is_deleted = 0
	  AND ISNULL(sloc.Country, '') NOT IN ('', 'US')
	  ) floc
	  GROUP BY invoice_num;

	  
	  SELECT Timecard_Header_Id, MAX(Country) AS Country, COUNT(*) as foreign_location_count
	  INTO #timecard_locations
	  FROM
	  (
	  SELECT DISTINCT tch.Timecard_Header_Id, sloc.Country
	  FROM capspay.pr_invoice_group ig (NOLOCK)
	  JOIN capspay.pr_invoice inv (NOLOCK)
	  ON ig.invoice_group_id = inv.invoice_group_id
	  and ig.is_deleted = 0
	  and inv.is_deleted = 0
	  JOIN capspay.pa_batch ba (NOLOCK)
	  ON inv.Invoice_Id = ba.Invoice_Id
      AND ba.is_deleted = 0
	  JOIN capspay.tc_timecard_header tch (NOLOCK)
	  ON ba.batch_id = tch.batch_id
		INNER JOIN #tmpkeys k ON k.timecard_header_id = tch.timecard_header_id
                                                AND tch.is_deleted = 0
	  AND tch.is_deleted = 0
	  JOIN capspay.tc_timecard_gross tcg (nolock)
	  ON tch.timecard_header_id = tcg.timecard_header_id
	  AND tcg.is_deleted = 0
	  JOIN capspay.Cl_Project_Location pl (NOLOCK)
	  ON tcg.project_location_id = pl.Project_location_Id
	  AND pl.is_deleted = 0
	  JOIN capspay.su_location sloc (NOLOCK)
	  ON pl.Location_Id = sloc.Location_Id
	  AND sloc.is_deleted = 0
	  AND ISNULL(sloc.Country, '') NOT IN ('US', '')
	  ) floc
	  GROUP BY Timecard_Header_Id;

	  UPDATE #t_out
	  SET  work_state = '',
		work_country = ploc.Country 
	  FROM #t_out
	  JOIN capspay.tc_timecard_header tch (nolock)
	  on #t_out.timecard_header_id = tch.Timecard_Header_Id
	  and tch.is_deleted = 0
	  JOIN capspay.pa_batch ba (nolock)
	  on tch.batch_id = ba.batch_id
	  and ba.is_deleted = 0
	  JOIN capspay.pr_invoice inv (nolock)
	  on ba.invoice_id = inv.Invoice_Id
	  and inv.is_deleted = 0
	  JOIN #project_locations ploc
	  on  inv.Invoice_Num = ploc.Invoice_Num
	  AND #t_out.Eor_id = 1
	  WHERE #t_out.Eor_id = 1
	  AND
	  (#t_out.sub_wc_code like '%F'
	  OR
		#t_out.sub_wc_code  like '%FDC1'
	  OR
		#t_out.sub_wc_code  like '%HF'
	  OR
		#t_out.sub_wc_code  like '%PF'
	  OR
		#t_out.sub_wc_code  like '%SF'
	  OR
		#t_out.sub_wc_code  like '%TF'
	  );
	  
	  UPDATE #t_out
	  SET #t_out.work_state = '',
		#t_out.work_country = tloc.Country 
	  FROM #t_out
	  JOIN #timecard_locations tloc
	  on #t_out.timecard_header_id = tloc.Timecard_Header_Id
	  AND #t_out.Eor_id = 3
	  WHERE #t_out.Eor_id = 3
	  AND
	  (#t_out.sub_wc_code  like '%F'
	  OR
		#t_out.sub_wc_code  like '%FDC1'
	  OR
		#t_out.sub_wc_code  like '%HF'
	  OR
		#t_out.sub_wc_code  like '%PF'
	  OR
		#t_out.sub_wc_code  like '%SF'
	  OR
		#t_out.sub_wc_code  like '%TF'
	  )

IF OBJECT_ID('tempdb..#t_reorder') IS NOT NULL
       DROP TABLE #t_reorder;
select id, ROW_NUMBER() OVER (partition by eor_employee_id, timecard_header_id order by wci_wages desc) as new_id
into #t_reorder
FROM #t_out;

update #t_out set ee_record_id = #t_reorder.new_id
from #t_out
join #t_reorder on #t_out.id = #t_reorder.id;


IF OBJECT_ID('tempdb..#t_sub_reorder') IS NOT NULL
       DROP TABLE #t_sub_reorder;
select eor_employee_id, timecard_header_id, ROW_NUMBER() OVER (partition by eor_employee_id, timecard_header_id order by wci_wages desc) as new_id
into #t_sub_reorder
FROM #t_out

update #t_out 
set ee_sub_record_id = #t_sub_reorder.new_id
from #t_out
join #t_sub_reorder on 
#t_out.eor_employee_id = #t_sub_reorder.eor_employee_id
and #t_out.timecard_header_id = #t_sub_reorder.timecard_header_id

update #t_out set federal_taxable_wages = 0, medicare_wages = 0 where ee_record_id != 1
update #t_out set wci_wages = 0 where wci_wages is null;
update #t_out set medicare_wages = 0 where Medicare_wages is null;
update #t_out set federal_taxable_wages = 0 where federal_taxable_wages is null;




/* begin: generate data by timecard number */
/*
select timecard_header_id as timecard_number, ssn, last_name, first_name , resident_state, hire_state, work_state, work_country, ISNULL(wc_code, SPACE(10)) AS wc_code, ISNULL(sub_wc_code, SPACE(10)) AS sub_wc_code, sum(gross_wages) gross_wages, sum(federal_taxable_wages) federal_taxable_wages, sum(medicare_wages) medicare_wages, sum(wci_wages) wci_wages, sum(reimbursements_excluded_from_wci_wages) reimbursements_excluded_from_wci_wages, sum(self_insured_wages) self_insured_wages, sum(overtime_excluded_from_wci_wages) overtime_wages, sum(ee_no_wci_wages) ee_payments_excluded_from_wci_wages, sum(corp_no_wci_wages) corp_payments_excluded_from_wci_wages, sum(wages_over_weekly_limits) wages_over_weekly_limits
from #t_out where eor_id = 1
GROUP BY ssn, last_name, first_name , resident_state, work_state, work_country, wc_code, ISNULL(sub_wc_code, SPACE(10)), timecard_header_id, hire_state
ORDER BY ssn, last_name, first_name, timecard_header_id, resident_state, work_state, work_country;

select timecard_header_id as timecard_number, ssn, last_name, first_name , resident_state, hire_state, work_state, work_country, ISNULL(wc_code, SPACE(10)) AS wc_code, ISNULL(sub_wc_code, SPACE(10)) AS sub_wc_code, sum(gross_wages) gross_wages, sum(federal_taxable_wages) federal_taxable_wages, sum(medicare_wages) medicare_wages, sum(wci_wages) wci_wages, sum(reimbursements_excluded_from_wci_wages) reimbursements_excluded_from_wci_wages, sum(self_insured_wages) self_insured_wages, sum(overtime_excluded_from_wci_wages) overtime_wages, sum(ee_no_wci_wages) ee_payments_excluded_wci_from_wages, sum(corp_no_wci_wages) corp_payments_excluded_from_wci_wages, sum(wages_over_weekly_limits) wages_over_weekly_limits
from #t_out where eor_id = 3 -- AND timecard_header_id = 6103937
GROUP BY ssn, last_name, first_name , resident_state, work_state, work_country, wc_code, ISNULL(sub_wc_code, SPACE(10)), timecard_header_id, hire_state
ORDER BY ssn, last_name, first_name, timecard_header_id, resident_state, work_state
*/
/* end: generate data by timecard number */



/* begin: generate data by employee, work location, wc code, wc sub code */
/*
select ssn, last_name, first_name , resident_state, hire_state, work_state, work_country, ISNULL(wc_code, SPACE(10)) AS wc_code, ISNULL(sub_wc_code, SPACE(10)) AS sub_wc_code, sum(gross_wages) gross_wages, sum(federal_taxable_wages) federal_taxable_wages, sum(medicare_wages) medicare_wages, sum(wci_wages) wci_wages, sum(reimbursements_excluded_from_wci_wages) reimbursements_excluded_from_wci_wages, sum(self_insured_wages) self_insured_wages, sum(overtime_excluded_from_wci_wages) overtime_wages, sum(ee_no_wci_wages) ee_payments_excluded_from_wci_wages, sum(corp_no_wci_wages) corp_payments_excluded_from_wci_wages, sum(wages_over_weekly_limits) wages_over_weekly_limits
from #t_out 
GROUP BY ssn, last_name, first_name , resident_state, work_state, work_country, wc_code, ISNULL(sub_wc_code, SPACE(10)), hire_state
ORDER BY last_name, first_name, ssn, resident_state, work_state, work_country;
*/
/* end: generate data by employee, work location, wc code, wc sub code */

        INSERT INTO #tExport
               (record_order,
                data_record)
        SELECT 1 AS Record_order,
CONCAT(@Str_Field_Delimiter_Fterm,
'ssn', @p_field_delimiter,
'last_name', @p_field_delimiter,
'first_name', @p_field_delimiter,
'resident_state', @p_field_delimiter,
'hire_state', @p_field_delimiter,
'work_state', @p_field_delimiter,
'work_country', @p_field_delimiter,
'wc_code', @p_field_delimiter,
'sub_wc_code', @p_field_delimiter,
'gross_wages', @p_field_delimiter,
'federal_taxable_wages', @p_field_delimiter,
'medicare_wages', @p_field_delimiter,
'wci_wages', @p_field_delimiter,
'reimbursements_excluded_from_wci_wages', @p_field_delimiter,
'self_insured_wages', @p_field_delimiter,
'overtime_wages', @p_field_delimiter,
'ee_payments_excluded_from_wci_wages', @p_field_delimiter,
'corp_payments_excluded_from_wci_wages', @p_field_delimiter,
'wages_over_weekly_limits', @Str_Field_Delimiter_Fterm);

        INSERT INTO #tExport
               (record_order,
                data_record)
        SELECT 2 AS Record_order,
CONCAT(@Str_Field_Delimiter_Fterm,
[ssn], @p_field_delimiter,
[last_name], @p_field_delimiter,
[first_name], @p_field_delimiter,
[resident_state], @p_field_delimiter,
[hire_state], @p_field_delimiter,
[work_state], @p_field_delimiter,
[work_country], @p_field_delimiter,
isnull([wc_code], space(10)), @p_field_delimiter,
isnull([sub_wc_code], space(10)), @p_field_delimiter,
SUM(isnull([gross_wages], 0)), @p_field_delimiter,
SUM(isnull([federal_taxable_wages], 0)), @p_field_delimiter,
SUM(isnull([medicare_wages], 0)), @p_field_delimiter,
SUM(isnull([wci_wages], 0)), @p_field_delimiter,
SUM(isnull([reimbursements_excluded_from_wci_wages], 0)), @p_field_delimiter,
SUM(isnull([self_insured_wages], 0)), @p_field_delimiter,
SUM(isnull([overtime_excluded_from_wci_wages], 0)), @p_field_delimiter,
sum(isnull(ee_no_wci_wages, 0)), @p_field_delimiter,
sum(isnull(corp_no_wci_wages, 0)), @p_field_delimiter,
SUM(isnull([wages_over_weekly_limits], 0)),@Str_Field_Delimiter_Fterm)
FROM #t_out
GROUP BY ssn, last_name, first_name , resident_state, work_state, work_country, wc_code, ISNULL(sub_wc_code, SPACE(10)), hire_state
ORDER BY last_name, first_name, ssn, resident_state, work_state, work_country;


SELECT data_record FROM #tExport ORDER BY record_order, rec_id;





     IF OBJECT_ID('tempdb..#tmpkeys') IS NOT NULL
        DROP TABLE #tmpkeys

     IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

     IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

     IF OBJECT_ID('tempdb..#project_locations') IS NOT NULL
        DROP TABLE #project_locations

     IF OBJECT_ID('tempdb..#timecard_locations') IS NOT NULL
        DROP TABLE #timecard_locations


IF OBJECT_ID('tempdb..#ee_list') IS NOT NULL
       DROP TABLE #ee_list;


IF OBJECT_ID('tempdb..#gross_wages') IS NOT NULL
       DROP TABLE #gross_wages;


IF OBJECT_ID('tempdb..#wci_gross_wages') IS NOT NULL
       DROP TABLE #wci_gross_wages;

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #tExport;


END
