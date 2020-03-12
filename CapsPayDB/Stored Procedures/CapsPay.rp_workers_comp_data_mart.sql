SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER OFF
GO
CREATE PROCEDURE [CapsPay].[rp_workers_comp_data_mart] (
 											       @P_Office_Id_From        INT = NULL,
                                                   @P_Client_Name_From      VARCHAR(100) = NULL,
                                                   @P_Client_Name_To        VARCHAR(100) = NULL,
                                                   @P_Proj_Name_From        VARCHAR(100) = NULL,
                                                   @P_Proj_Name_To          VARCHAR(100) = NULL,
                                                   @P_Invoice_Group_Id_From INT = NULL,
                                                   @P_Invoice_Group_Id_To   INT = NULL,
                                                   @P_Invoice_Number_From   BIGINT = NULL,
                                                   @P_Invoice_Number_To     BIGINT = NULL,
                                                   @P_Batch_Id_From         INT = NULL,
                                                   @P_Batch_Id_To           INT = NULL,
                                                   @P_Invoice_Date_From     DATE = NULL,
                                                   @P_Invoice_Date_To       DATE = NULL,
												   @P_Check_Date_From		DATE = NULL,
												   @P_Check_Date_To			DATE = NULL,
                                                   @P_Invoice_State         SMALLINT = NULL,--  0 = sent to A/C; 1 = finalized only, but not sent to A/C; 2 = unfinalized; 3 = Any State (default)
                                                   @P_Order_By              VARCHAR(100) = NULL,
												   @P_Include_Header_Row    SMALLINT = NULL,
												   @P_Rpt_Format            VARCHAR(50) = NULL,
                                                   @P_Eor_Id                TINYINT = NULL,
                                                   @P_User_Id               INT = NULL
												   ) 
AS
   BEGIN
       DECLARE @P_Work_Start_Date_From  DATE,  
		@P_Work_Start_Date_To    DATE;

      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
	  DECLARE @P_Name VARCHAR(MAX), @P_Field_Delimiter VARCHAR(MAX) = CHAR(44);
	  DECLARE @Str_Field_Delimiter_Fbeginend VARCHAR(MAX) = '''","''', @Str_Field_Delimiter_Fterm VARCHAR(MAX) = '",', @Str_Field_Delimiter_Rterm VARCHAR(MAX)= '''"''';
	  DECLARE @Str_Field_Delimiter_Column VARCHAR(MAX) = '","';
	  DECLARE @Str_Field_Delimiter_LTerm VARCHAR(MAX) = char(39)+char(34)+char(39);
	  DECLARE @P_Field_Index INT = 0;
	  -- CHAR(34) double quotes
	  -- CHAR(39) single quote
	  -- CHAR(44) comma
	  -- select '''"'''
	  DECLARE @RC int, @P_Record_Delimiter VARCHAR(4) = CHAR(13) + CHAR(10), @P_Text VARCHAR(MAX), @SQL VARCHAR(MAX);
	  DECLARE @Last_Month DATE, @m_Month INT, @m_Day INT, @m_Year INT;

	  SET @m_Year = DATEPART(YEAR, GETDATE());
	  SET @m_Day = 1;
	  SET @m_Month = DATEPART(MONTH, GETDATE()) - 1;
	  IF @m_Month < 1
	  BEGIN
		SET @m_Month = 12
		SET @m_Year = @m_Year - 1
	  END;



	  IF @P_Invoice_Date_From IS NULL AND @P_Invoice_Number_From IS NULL
	  BEGIN
		SET @P_Invoice_Date_From = DATETIMEFROMPARTS(@m_Year, @m_Month, @m_Day, 0, 0, 0, 0);
	  END;
		 

	  IF @P_Invoice_Date_To IS NULL AND @P_Invoice_Number_To IS NULL
	  BEGIN
		SET @P_Invoice_Date_To = DATEADD(MONTH, 1, @P_Invoice_Date_From);
		SET @P_Invoice_Date_To = DATEADD(DAY, -1, @P_Invoice_Date_To);
	  END;

	  IF @P_Include_Header_Row IS NULL
		SET @P_Include_Header_Row = 0;

	  /*
	  
			Risk Management uses the following codes in ClearSight for default projects that do not come from TCA:
			· 0000000001 – Legacy CAPS projects
			· 6666666666 – Defense & Historic No Location claims (claims that are set up for defense because they are not C&C employees)
			· 7777777777 – Cancelled Claims
			· 8888888888 – Claims in transition
			· 9999999999 – Corporate, C&C Internal employees
			· 0000 – No Zurich Site Code
			· 9998 – default project which triggers work flows within ClearSight for RM team
			And:
			· 0000000000 – Finance Default Project (believe this comes from TCA)

			We would prefer to use as the code to map the unmappable CAPS wages to:
			· 0000000001 – Legacy CAPS projects

	  */
	  /*

	select count(*) from [CapsPay].[Cf_Wc_Occ_Code_Department_Mapping] where is_deleted = 0
	select count(*) from capspay.cf_wc_department_type where is_deleted = 0
	select count(*) from capspay.cf_wc_type where is_deleted = 0
	select count(*) from capspay.cf_wc_cost where is_deleted = 0

	select * from capspay.cf_wc_cost where is_deleted = 0 and country = 'CA';

	  */
	  /*

	  
EXECUTE [CapsPay].[rp_workers_comp_data_mart] 

DECLARE @RC int
DECLARE @P_Office_Id_From int
DECLARE @P_Client_Name_From varchar(100)
DECLARE @P_Client_Name_To varchar(100)
DECLARE @P_Proj_Name_From varchar(100)
DECLARE @P_Proj_Name_To varchar(100)
DECLARE @P_Invoice_Group_Id_From int
DECLARE @P_Invoice_Group_Id_To int
DECLARE @P_Invoice_Number_From bigint -- = 1000163889 --  = 1000876613 -- = 1000172983 -- = 1000822406 -- = 1000831056 -- 1000161723 --  1000161723 -- = 1000841250 -- 1000165317 -- -- = 1000164960 -- =1000163200 -- = 1000165317 -- = 1000840143 -- = 1000165317 -- = 1000836695 -- = 1000164203 -- 1000832118 -- = 1000838563 --  1000164025 -- 1000835419 -- = 1000836609  -- = 1000841228 --  1000163498 -- = 1000840675 -- = 1000836695 -- = 1000835428 -- = 1000836135 -- = 1000163785                     -- 1000835617
DECLARE @P_Invoice_Number_To bigint -- = 1000163889 -- 1000876613 -- = 1000172983 -- = 1000822406 -- = 1000831056 -- 1000161723 -- 1000825192  -- 1000161723 -- = 1000841250 -- 1000165317 -- = 1000164960 -- =1000163200 -- = 1000165317-- = 1000840143 -- = 1000165317 -- = 1000836695 --  = 1000164203 -- 1000832118 -- = 1000838563 --  1000164025 --  1000835419 --  = 1000836609 -- = 1000841228 -- 1000163498  -- = 1000840675 -- = 1000836695  -- = 1000835428 -- = 1000836135 -- =   1000163785                     -- 1000835617
DECLARE @P_Batch_Id_From int
DECLARE @P_Batch_Id_To int
DECLARE @P_Invoice_Date_From date ='2019-03-01'
DECLARE @P_Invoice_Date_To date ='2019-03-31'
DECLARE @P_Check_Date_From date
DECLARE @P_Check_Date_To date
DECLARE @P_Invoice_State smallint
DECLARE @P_Order_By varchar(100)
DECLARE @P_Include_Header_Row SMALLINT
DECLARE @P_Rpt_Format VARCHAR(50) 
DECLARE @P_Eor_Id tinyint
DECLARE @P_User_Id int


EXECUTE @RC = [CapsPay].[rp_workers_comp_data_mart] 
   @P_Office_Id_From
  ,@P_Client_Name_From
  ,@P_Client_Name_To
  ,@P_Proj_Name_From
  ,@P_Proj_Name_To
  ,@P_Invoice_Group_Id_From
  ,@P_Invoice_Group_Id_To
  ,@P_Invoice_Number_From
  ,@P_Invoice_Number_To
  ,@P_Batch_Id_From
  ,@P_Batch_Id_To
  ,@P_Invoice_Date_From
  ,@P_Invoice_Date_To
  ,@P_Check_Date_From
  ,@P_Check_Date_To
  ,@P_Invoice_State
  ,@P_Order_By
  ,@P_Include_Header_Row
  ,@P_Rpt_Format
  ,@P_Eor_Id
  ,@P_User_Id

*/
      ----------------------------------------------------------------------------------------------------
      -- Temp tables
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#wc_costs') IS NOT NULL
        DROP TABLE #wc_costs

      IF OBJECT_ID('tempdb..#Product_Line') IS NOT NULL
        DROP TABLE #Product_Line

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #tExport;

	  IF OBJECT_ID('tempdb..#tmpbatch_types') IS NOT NULL
		DROP TABLE #tmpbatch_types
			

	  IF OBJECT_ID('tempdb..#tmp_invoice_count') IS NOT NULL
		DROP TABLE #tmp_invoice_count

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      IF OBJECT_ID('tempdb..#tmp_agg_lines') IS NOT NULL
        DROP TABLE #tmp_agg_lines

      IF OBJECT_ID('tempdb..#tmp_wc_lines') IS NOT NULL
        DROP TABLE #tmp_wc_lines

      IF OBJECT_ID('tempdb..#tmp_batch_billing') IS NOT NULL
        DROP TABLE #tmp_batch_billing

      IF OBJECT_ID('tempdb..#tmp_timecard_gross_emp_work_dates') IS NOT NULL
        DROP TABLE #tmp_timecard_gross_emp_work_dates

      IF OBJECT_ID('tempdb..#generic_gross_dates_stuff') IS NOT NULL
        DROP TABLE #generic_gross_dates_stuff

      IF OBJECT_ID('tempdb..#generic_dates_stuff') IS NOT NULL
        DROP TABLE #generic_dates_stuff

      IF OBJECT_ID('tempdb..#generic_dates_stuff2') IS NOT NULL
        DROP TABLE #generic_dates_stuff2

      IF OBJECT_ID('tempdb..#generic_dates_stuff3') IS NOT NULL
        DROP TABLE #generic_dates_stuff3

      IF OBJECT_ID('tempdb..#generic_dates_stuff4') IS NOT NULL
        DROP TABLE #generic_dates_stuff4

		IF OBJECT_ID('tempdb..#tmp_missing_gross') IS NOT NULL
				DROP TABLE #tmp_missing_gross

      IF OBJECT_ID('tempdb..#wc_out') IS NOT NULL
        DROP TABLE #wc_out

      IF OBJECT_ID('tempdb..#tmp_work_end_dates') IS NOT NULL
        DROP TABLE #tmp_work_end_dates

      IF OBJECT_ID('tempdb..#subject_wages') IS NOT NULL
        DROP TABLE #subject_wages

      IF OBJECT_ID('tempdb..#wa_state_wages') IS NOT NULL
        DROP TABLE #wa_state_wages

      IF OBJECT_ID('tempdb..#project_max') IS NOT NULL
        DROP TABLE #project_max

     IF OBJECT_ID('tempdb..#project_locations') IS NOT NULL
        DROP TABLE #project_locations

     IF OBJECT_ID('tempdb..#timecard_locations') IS NOT NULL
        DROP TABLE #timecard_locations

     IF OBJECT_ID('tempdb..#canada_locations') IS NOT NULL
        DROP TABLE #canada_locations

	  IF @P_Rpt_Format = 'TXT'
	  BEGIN
		SET @P_Rpt_Format = 'TXT'
		SET @Str_Field_Delimiter_Fbeginend = '';
		SET @P_Field_Delimiter = '''|''';
	    SET @Str_Field_Delimiter_Fbeginend = '''|''';
		SET @Str_Field_Delimiter_Fterm  = '''|''';
		SET @Str_Field_Delimiter_Rterm = '''|''';
	    SET @Str_Field_Delimiter_Column  = '''|''';
	    SET @Str_Field_Delimiter_LTerm  = '''|''';
		SET @P_Record_Delimiter = CHAR(13) + CHAR(10);
	  END;
	  ELSE IF ISNULL(@P_Rpt_Format, '') = ''
	  BEGIN
		SET @Str_Field_Delimiter_Fbeginend = '';
		SET @P_Field_Delimiter = '';
		SET @P_Record_Delimiter = '';
	  END;


	CREATE TABLE #Product_Line (
		[Product_Line_Id] [tinyint],
		[Product_Line] [varchar](10) NULL,
		[Description] [varchar](40) NULL,
		[Acct_Mask] [varchar](30) NULL,
		[Status] [varchar](1) NULL,
		[Is_Deleted] [bit] NULL,
		[Update_Count] [int] NULL,
		[Created_On] [datetime] NULL,
		[Updated_On] [datetime] NULL,
		[Updated_By] [int] NULL,
		[Profile_Class] VARCHAR(10) NULL);




	  IF NOT EXISTS(SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = 'CapsPay' AND TABLE_NAME = 'Ax_Product_Line' AND  COLUMN_NAME = 'Profile_Class')
	  BEGIN
			INSERT INTO #Product_Line
				   ([Product_Line_Id]
				   ,[Product_Line]
				   ,[Description]
				   ,[Acct_Mask]
				   ,[Status]
				   ,[Is_Deleted]
				   ,[Update_Count]
				   ,[Created_On]
				   ,[Updated_On]
				   ,[Updated_By])
			 SELECT
					[Product_Line_Id]
				   ,[Product_Line]
				   ,[Description]
				   ,[Acct_Mask]
				   ,[Status]
				   ,[Is_Deleted]
				   ,[Update_Count]
				   ,[Created_On]
				   ,[Updated_On]
				   ,[Updated_By]
			FROM [CapsPay].[Ax_Product_Line] WHERE is_deleted = 0
	  END
	  ELSE
	  BEGIN
			INSERT INTO #Product_Line
				   ([Product_Line_Id]
				   ,[Product_Line]
				   ,[Description]
				   ,[Acct_Mask]
				   ,[Status]
				   ,[Is_Deleted]
				   ,[Update_Count]
				   ,[Created_On]
				   ,[Updated_On]
				   ,[Updated_By]
				   ,[Profile_Class])
			 SELECT
					[Product_Line_Id]
				   ,[Product_Line]
				   ,[Description]
				   ,[Acct_Mask]
				   ,[Status]
				   ,[Is_Deleted]
				   ,[Update_Count]
				   ,[Created_On]
				   ,[Updated_On]
				   ,[Updated_By]
				   ,[Product_Line]
			FROM [CapsPay].[Ax_Product_Line] WHERE is_deleted = 0
	  END
		UPDATE #product_line SET profile_class = 'COMM'    WHERE product_line = 'BG';
		UPDATE #product_line SET profile_class = 'COMM'    WHERE product_line = 'CM';
		UPDATE #product_line SET profile_class = 'OTHER'   WHERE product_line = 'DF';
		UPDATE #product_line SET profile_class = 'FILM'    WHERE product_line = 'FF';
		UPDATE #product_line SET profile_class = 'LEV'     WHERE product_line = 'LV';
		UPDATE #product_line SET profile_class = 'MUSIC'   WHERE product_line = 'MT';
		UPDATE #product_line SET profile_class = 'TV'      WHERE product_line = 'TV';
		UPDATE #product_line SET profile_class = 'OTT'     WHERE product_line = 'OTT';
		UPDATE #product_line SET profile_class = 'THEATRE' WHERE product_line = 'LT';

      
      IF @P_Invoice_State IS NULL
        SET @P_Invoice_State = 0 --  'sent to G/L
      IF @P_Order_By IS NULL
        SET @P_Order_By = 'Invoice'

   CREATE TABLE #tExport
   (
      rec_id  BIGINT IDENTITY NOT NULL,
      record_order  INT,
      data_record  VARCHAR(MAX),
      PRIMARY KEY(rec_id)
   )

      ----------------------------------------------------------------------------------------------------
      --  --------------------------
      --  Grab the keys
      --  --------------------------
      SELECT *
      INTO   #tmpkeys
      FROM   (SELECT     inv_grp.eor_id,
						 inv_grp.invoice_group_id,
                         inv.invoice_id,
						 CONVERT(INT, 0) AS invoice_id_count
              FROM       [CapsPay].Pr_Invoice_Group inv_grp (NOLOCK)
              INNER JOIN [CapsPay].Pr_Invoice inv  (NOLOCK) ON inv_grp.invoice_group_id = inv.invoice_group_id
                                                     AND inv.is_deleted = 0
              INNER JOIN [CapsPay].Pa_Batch batch  (NOLOCK) ON inv.invoice_id = batch.invoice_id
                                                     AND batch.is_deleted = 0
              INNER JOIN [CapsPay].Pr_Invoice inv2  (NOLOCK) ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                                      AND inv2.is_deleted = 0
              INNER JOIN [CapsPay].Pa_Batch batch2  (NOLOCK) ON inv2.invoice_id = batch2.invoice_id
                                                      AND batch2.is_deleted = 0
              LEFT JOIN  [CapsPay].Ps_Pay_Sheet sheet  (NOLOCK) ON sheet.invoice_group_id = inv_grp.invoice_group_id
                                                         AND inv_grp.is_deleted = 0
              INNER JOIN [CapsPay].Cl_Project proj  (NOLOCK) ON batch.project_id = proj.project_id
                                                      AND proj.is_deleted = 0
              INNER JOIN [CapsPay].Cl_Client cli  (NOLOCK) ON proj.client_id = cli.client_id
                                                    AND cli.is_deleted = 0
              INNER JOIN [CapsPay].Ax_Office office  (NOLOCK) ON batch.office_id = office.office_id
                                                       AND office.is_deleted = 0
              LEFT JOIN  [CapsPay].Tc_Timecard_Header tch  (NOLOCK) ON tch.pay_sheet_id = sheet.pay_sheet_id
                                                             AND tch.is_deleted = 0
              LEFT JOIN  [CapsPay].Tc_Timecard_Gross tcg  (NOLOCK) ON tch.timecard_header_id = tcg.timecard_header_id
                                                            AND tcg.is_deleted = 0
              WHERE      (@P_Eor_Id IS NULL
                           OR inv_grp.eor_id = @P_Eor_Id)
                         AND -- no EOR filtering
                         (@P_Invoice_Group_Id_From IS NULL
                           OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                               AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                         AND (@P_Invoice_Number_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_Number_From
                                   AND inv.invoice_num <= @P_Invoice_Number_To))
                         AND (@P_Batch_Id_From IS NULL
                               OR (batch.batch_id >= @P_Batch_Id_From
                                   AND batch.batch_id <= @P_Batch_Id_To))
                         AND (@P_Office_Id_From IS NULL
                               OR (office.process_center_name = @P_Office_Id_From))
                         AND (@P_Client_Name_From IS NULL
                               OR (cli.am_customer_num >= @P_Client_Name_From
                                   AND cli.am_customer_num <= @P_Client_Name_To))
                         AND (@P_Proj_Name_From IS NULL
                               OR (proj.proj_name >= @P_Proj_Name_From
                                   AND proj.proj_name <= @P_Proj_Name_To))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND (@P_Work_Start_Date_From IS NULL
                               OR (tcg.work_start_date >= @P_Work_Start_Date_From
                                   AND tcg.work_start_date <= @P_Work_Start_Date_To))
                         AND ((@P_Invoice_State = 0
                               AND inv_grp.is_sent_to_accounting = 1) -- sent to A/C 
                               OR (@P_Invoice_State = 1
                                   AND inv_grp.is_finalized = 1) -- finalized only
                               OR (@P_Invoice_State = 2
                                   AND inv_grp.is_finalized = 0) -- unfinalized
                               OR (isnull(@P_Invoice_State, 3) = 3)-- don't care
                             )
                         AND inv_grp.is_deleted = 0
              UNION --  
              SELECT     inv_grp.eor_id,
						 inv_grp.invoice_group_id,
                         inv.invoice_id,
						 CONVERT(INT, 0) AS invoice_id_count
              FROM       [CapsPay].Pr_Invoice_Group  (NOLOCK) inv_grp
              INNER JOIN [CapsPay].Pr_Invoice inv  (NOLOCK) ON inv_grp.invoice_group_id = inv.invoice_group_id
                                           AND inv.is_deleted = 0
              INNER JOIN [CapsPay].Pa_Batch batch  (NOLOCK) ON inv.invoice_id = batch.invoice_id
                                                     AND batch.is_deleted = 0
              INNER JOIN [CapsPay].Pr_Invoice inv2  (NOLOCK) ON inv_grp.invoice_group_id = inv2.invoice_group_id
                                                      AND inv2.is_deleted = 0
              INNER JOIN [CapsPay].Pa_Batch batch2  (NOLOCK) ON inv2.invoice_id = batch2.invoice_id
                                                      AND batch2.is_deleted = 0
              INNER JOIN [CapsPay].Cl_Project proj  (NOLOCK) ON batch.project_id = proj.project_id
                                                      AND proj.is_deleted = 0
              INNER JOIN [CapsPay].Cl_Client cli  (NOLOCK) ON proj.client_id = cli.client_id
                                                    AND cli.is_deleted = 0
              INNER JOIN [CapsPay].Ax_Office office  (NOLOCK) ON batch.office_id = office.office_id
                                                       AND office.is_deleted = 0
              WHERE      (@P_Eor_Id IS NULL
                           OR inv_grp.eor_id = @P_Eor_Id)
                         AND (@P_Invoice_Group_Id_From IS NULL
                               OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                                   AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                         AND (@P_Invoice_Number_From IS NULL
                               OR (inv.invoice_num >= @P_Invoice_Number_From
                                   AND inv.invoice_num <= @P_Invoice_Number_To))
                         AND (@P_Batch_Id_From IS NULL
                               OR (batch.batch_id >= @P_Batch_Id_From
                                   AND batch.batch_id <= @P_Batch_Id_To))
                         AND (@P_Office_Id_From IS NULL
                               OR (office.process_center_name = @P_Office_Id_From))
                         AND (@P_Client_Name_From IS NULL
                               OR (cli.am_customer_num >= @P_Client_Name_From
                                   AND cli.am_customer_num <= @P_Client_Name_To))
                         AND (@P_Proj_Name_From IS NULL
                               OR (proj.proj_name >= @P_Proj_Name_From
                                   AND proj.proj_name <= @P_Proj_Name_To))
                         AND (@P_Invoice_Date_From IS NULL
                               OR (inv_grp.pay_date >= @P_Invoice_Date_From
                                   AND inv_grp.pay_date <= @P_Invoice_Date_To))
                         AND ((@P_Invoice_State = 0
                               AND inv_grp.is_sent_to_accounting = 1) -- sent to A/C 
                               OR (@P_Invoice_State = 1
                                   AND inv_grp.is_finalized = 1) -- finalized only
                               OR (@P_Invoice_State = 2
                                   AND inv_grp.is_finalized = 0) -- unfinalized
                               OR (isnull(@P_Invoice_State, 3) = 3)-- don't care
                             )
                         AND inv_grp.is_deleted = 0
              GROUP      BY
			    inv_grp.eor_id,
                inv_grp.invoice_group_id,
                inv.invoice_id) AS TabAl

			IF OBJECT_ID('tempdb..#tmpbatch_types') IS NOT NULL
				DROP TABLE #tmpbatch_types
			
			SELECT DISTINCT #tmpkeys.invoice_id, #tmpkeys.invoice_group_id, ba.batch_id, ba.batch_type 
			INTO #tmpbatch_types
			FROM #tmpkeys JOIN CapsPay.pa_batch ba ON ba.invoice_id = #tmpkeys.invoice_id;


			IF OBJECT_ID('tempdb..#tmp_invoice_count') IS NOT NULL
				DROP TABLE #tmp_invoice_count
	SELECT ig.invoice_group_id, invoice_id.invoice_id_count
	INTO #tmp_invoice_count
	FROM
	(
	SELECT DISTINCT invoice_group_id
	FROM #tmpKeys
	) ig
	JOIN
	(
		SELECT invoice_group_id, COUNT(*) invoice_id_count
		FROM
			(
			SELECT DISTINCT invoice_group_id, invoice_id
			FROM
				#tmpKeys
			) invoice_list_id
		GROUP BY invoice_group_id
	) invoice_id
	ON ig.invoice_group_id = invoice_id.invoice_group_id
	ORDER BY 2 DESC, 1

	UPDATE #tmpKeys SET #tmpKeys.Invoice_Id_Count = #tmp_invoice_count.Invoice_Id_Count FROM #tmpKeys JOIN #tmp_invoice_count on #tmpKeys.Invoice_Group_id =#tmp_invoice_count.Invoice_group_id;
	  CREATE TABLE #project_max (invoice_num BIGINT, project_id BIGINT, cc_project BIGINT, proj_name VARCHAR(100), client_name VARCHAR(100), cc_prodco BIGINT, project_count BIGINT)
	  INSERT INTO #project_max (invoice_num, project_id, cc_project, proj_name, client_name, cc_prodco, project_count)
		select t2.invoice_num, t2.project_id, proj.cc_project, proj.proj_name, cli.Client_Name, cli.CC_ProdCo, t2.project_count
		from
		(
		select invoice_num, max(project_id) project_id, count(*) as project_count
		from
		(
		select inv.invoice_num, ba.Project_Id
		from capspay.pr_invoice_group ig
		join capspay.pr_invoice inv
		on ig.invoice_group_id = inv.invoice_group_id
		and ig.is_deleted = 0
		and inv.is_deleted = 0
		join #tmpkeys k
		on inv.invoice_id = k.invoice_id
		and inv.is_deleted = 0
		join capspay.pa_batch ba
		on inv.invoice_id = ba.invoice_id
		and ba.is_deleted = 0
		group by inv.invoice_num, ba.Project_Id
		) t1
		group by invoice_num
		) t2
		join capspay.cl_project proj
		on t2.project_id = proj.project_id
		and proj.is_deleted = 0
		join capspay.cl_client cli
		on proj.client_id = cli.client_id
		and cli.is_deleted = 0;

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

	 CREATE TABLE #tmp_gross_lines (timecard_header_id bigint, invoice_num bigint, work_state varchar(100),  occ_code varchar(100), occ_description varchar(255), pay_type varchar(20),  pay_type_description varchar(40), schedule_occupation_id bigint, wcomp_type_code varchar(15), work_start_date date, work_end_date date, g_gross decimal(18, 2), union_id varchar(255), ssn varchar(15), res_state varchar(15), sort_order varchar(255), work_country VARCHAR(25), res_country varchar(25), source varchar(25),  sub_wc_code VARCHAR(20))

      IF OBJECT_ID('tempdb..#tmp_agg_lines') IS NOT NULL
        DROP TABLE #tmp_agg_lines

	 CREATE TABLE #tmp_agg_lines (timecard_header_id bigint, invoice_num bigint, work_state varchar(20),  occ_code varchar(20), occ_description varchar(255), pay_type varchar(20),  pay_type_description varchar(40), schedule_occupation_id bigint, wcomp_type_code varchar(15), work_start_date date, work_end_date date, g_gross decimal(18, 2), union_id varchar(255), ssn varchar(15), res_state varchar(15), sort_order varchar(255), work_country VARCHAR(25), res_country varchar(25),  sub_wc_code VARCHAR(20))

	 /* begin W2 employees */
	 insert into #tmp_gross_lines (timecard_header_id, invoice_num, work_state,  occ_code, occ_description, pay_type,  pay_type_description, schedule_occupation_id, wcomp_type_code, work_start_date, work_end_date, g_gross, Union_Id, ssn, work_country, source)
	  select tch.timecard_header_id, inv.invoice_num, 
	  case when len(rtrim(isnull(tcg.work_state, ''))) = 0 then case when len(rtrim(isnull(sloc.loc_state, ''))) = 0 then sloc.country else sloc.loc_state end else tcg.work_state end as work_state, 
	  -- sloc.Loc_State,
	  hsco.Occ_Code, hsco.Description AS occ_description, pt.pay_type, pt.Description as pay_type_description, tcg.Schedule_Occupation_Id, hsco.Wcomp_Type_Code, tcg.Work_Start_Date, tcg.Work_End_Date, SUM(tcg.G_Gross) g_gross, uloc.description as union_id, eem.ssn, 
	  sloc.country, '1'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].[Pr_Invoice] inv (nolock) ON batch.invoice_id = inv.Invoice_Id
	                                        AND inv.is_deleted = 0
	  INNER JOIN [CapsPay].[Pr_Invoice_Group] ig (NOLOCK) on inv.Invoice_Group_Id = ig.Invoice_Group_Id
	                                        AND ig.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Timecard_gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [Capspay].ps_pay_sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                             AND ps.is_deleted = 0
	  join capspay.Eo_Eor_Employee ee
	  on ee.Eor_Employee_Id = ps.Eor_Employee_Id
	  and ee.is_deleted = 0
	  join capspay.Aa_Employee_Type et
	  on ee.Employee_Type_Id = et.Employee_Type_Id
	  and et.is_deleted = 0
	  and et.Employee_Type != 'CORP'
	  join capspay.Eo_Eor_Employee_Master eem
	  on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
	  and eem.is_deleted = 0
	  INNER JOIN [Capspay].pr_pay_type pt (nolock) on tcg.pay_type_id = pt.pay_type_id
								AND pt.is_deleted = 0
								AND pt.Is_Taxable = 1
								AND (
									tcg.Rev_Mask like '4010-%' OR tcg.Rev_Mask like '4011-%'  OR tcg.rev_mask like '4710-%'
									)
      INNER JOIN [Capspay].Hg_Schedule_Occupation hsco (nolock) on tcg.Schedule_Occupation_Id = hsco.Schedule_Occupation_Id
							    AND hsco.is_deleted = 0
	  inner join [capspay].Hg_Schedule sch
	  on sch.schedule_Id = hsco.Schedule_Id
	  and sch.is_deleted = 0
	  inner join [capspay].Hg_Union_Contract ucon
	  on sch.Union_Contract_Id = ucon.Union_Contract_Id
	  and ucon.is_deleted = 0
	  inner join [capspay].Ax_Union_Local uloc
	  on ucon.Union_Local_Id = uloc.Union_Local_Id
	  and uloc.is_deleted = 0
	  left join [capspay].su_location sloc
	  on sloc.location_id = tcg.Location_Id
	  and sloc.is_deleted = 0
	  group by  tch.Timecard_Header_Id, inv.invoice_num, tcg.Work_State, pt.Description, hsco.Description, tcg.Schedule_Occupation_Id, hsco.Occ_Code, hsco.Wcomp_Type_Code, tcg.Work_Start_Date, tcg.Work_End_Date, pt.pay_type, uloc.description, eem.ssn, sloc.Country, sloc.loc_state


/* W2 - no taxable but compable wages */
	 insert into #tmp_gross_lines (timecard_header_id, invoice_num, work_state,  occ_code, occ_description, pay_type,  pay_type_description, schedule_occupation_id, wcomp_type_code, work_start_date, work_end_date, g_gross, Union_Id, ssn, work_country, source)
	  select tch.timecard_header_id, inv.invoice_num, 
	  case when len(rtrim(isnull(tcg.work_state, ''))) = 0 then case when len(rtrim(isnull(sloc.loc_state, ''))) = 0 then sloc.country else sloc.loc_state end else tcg.work_state end as work_state, 
	  -- sloc.Loc_state,
	  hsco.Occ_Code, hsco.Description AS occ_description, pt.pay_type, pt.Description as pay_type_description, tcg.Schedule_Occupation_Id, hsco.Wcomp_Type_Code, tcg.Work_Start_Date, tcg.Work_End_Date, CONVERT(DECIMAL(18, 2), 0) AS  g_gross, uloc.description as union_id, eem.ssn, 
	  sloc.country, '2'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].[Pr_Invoice] inv (nolock) ON batch.invoice_id = inv.Invoice_Id
	                                        AND inv.is_deleted = 0
	  INNER JOIN [CapsPay].[Pr_Invoice_Group] ig (NOLOCK) on inv.Invoice_Group_Id = ig.Invoice_Group_Id
	                                        AND ig.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Timecard_gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [Capspay].ps_pay_sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                             AND ps.is_deleted = 0
	  join capspay.Eo_Eor_Employee ee
	  on ee.Eor_Employee_Id = ps.Eor_Employee_Id
	  and ee.is_deleted = 0
	  join capspay.Aa_Employee_Type et
	  on ee.Employee_Type_Id = et.Employee_Type_Id
	  and et.is_deleted = 0
	  and et.Employee_Type != 'CORP'
	  join capspay.Eo_Eor_Employee_Master eem
	  on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
	  and eem.is_deleted = 0
	  INNER JOIN [Capspay].pr_pay_type pt (nolock) on tcg.pay_type_id = pt.pay_type_id
								AND pt.is_deleted = 0
								AND pt.Is_Taxable = 0
								AND pt.Is_Compable = 1
								AND (
									tcg.Rev_Mask like '4010-%' OR tcg.Rev_Mask like '4011-%'  OR tcg.rev_mask like '4710-%'
									)
      INNER JOIN [Capspay].Hg_Schedule_Occupation hsco (nolock) on tcg.Schedule_Occupation_Id = hsco.Schedule_Occupation_Id
							    AND hsco.is_deleted = 0
	  inner join [capspay].Hg_Schedule sch
	  on sch.schedule_Id = hsco.Schedule_Id
	  and sch.is_deleted = 0
	  inner join [capspay].Hg_Union_Contract ucon
	  on sch.Union_Contract_Id = ucon.Union_Contract_Id
	  and ucon.is_deleted = 0
	  inner join [capspay].Ax_Union_Local uloc
	  on ucon.Union_Local_Id = uloc.Union_Local_Id
	  and uloc.is_deleted = 0
	  left join [capspay].su_location sloc
	  on sloc.location_id = tcg.Location_Id
	  and sloc.is_deleted = 0
	  group by  tch.Timecard_Header_Id, inv.invoice_num, tcg.Work_State, pt.Description, hsco.Description, tcg.Schedule_Occupation_Id, hsco.Occ_Code, hsco.Wcomp_Type_Code, tcg.Work_Start_Date, tcg.Work_End_Date, pt.pay_type, uloc.description, eem.ssn, sloc.Country, sloc.loc_state




	 insert into #tmp_gross_lines (timecard_header_id, invoice_num, work_state,  occ_code, occ_description, pay_type,  pay_type_description, schedule_occupation_id, wcomp_type_code, work_start_date, work_end_date, g_gross, union_id, ssn, work_country, source)
	  select tch.timecard_header_id, inv.invoice_num, 
	  case when len(rtrim(isnull(tcg.work_state, ''))) = 0 then case when len(rtrim(isnull(sloc.loc_state, ''))) = 0 then sloc.country else sloc.loc_state end else tcg.work_state end as work_state, 
	  -- sloc.Loc_State,
	  hsco.Occ_Code, hsco.Description AS occ_description, pt.pay_type, pt.Description as pay_type_description, tcg.Schedule_Occupation_Id, hsco.Wcomp_Type_Code, tcg.other_pay_Date as work_start_date, tcg.other_pay_Date as work_end_date, SUM(tcg.Other_Pay_Total_Gross) g_gross, uloc.Description, eem.SSN, 
	  sloc.Country, '3'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].[Pr_Invoice] inv (nolock) ON batch.invoice_id = inv.Invoice_Id
	                                        AND inv.is_deleted = 0
	  INNER JOIN [CapsPay].[Pr_Invoice_Group] ig (NOLOCK) on inv.Invoice_Group_Id = ig.Invoice_Group_Id
	                                        AND ig.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_other_pay tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [Capspay].ps_pay_sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                             AND ps.is_deleted = 0
	  join capspay.Eo_Eor_Employee ee
	  on ee.Eor_Employee_Id = ps.Eor_Employee_Id
	  and ee.is_deleted = 0
	  join capspay.Aa_Employee_Type et
	  on ee.Employee_Type_Id = et.Employee_Type_Id
	  and et.is_deleted = 0
	  and et.Employee_Type != 'CORP'
	  join capspay.Eo_Eor_Employee_Master eem
	  on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
	  and eem.is_deleted = 0
	  INNER JOIN [Capspay].pr_pay_type pt (nolock) on tcg.pay_type_id = pt.pay_type_id
								AND pt.is_deleted = 0
								and pt.Is_Taxable = 1
								AND
								(
									tcg.Rev_Mask like '4010-%' OR tcg.Rev_Mask like '4011-%' OR tcg.Rev_Mask like '4710-%'
								)
      INNER JOIN [Capspay].Hg_Schedule_Occupation hsco (nolock) on tcg.Schedule_Occupation_Id = hsco.Schedule_Occupation_Id
							    AND hsco.is_deleted = 0
	  inner join [capspay].Hg_Schedule sch
	  on sch.schedule_Id = hsco.Schedule_Id
	  and sch.is_deleted = 0
	  inner join [capspay].Hg_Union_Contract ucon
	  on sch.Union_Contract_Id = ucon.Union_Contract_Id
	  and ucon.is_deleted = 0
	  inner join [capspay].Ax_Union_Local uloc
	  on ucon.Union_Local_Id = uloc.Union_Local_Id
	  and uloc.is_deleted = 0
  	  left join [capspay].su_location sloc
	  on sloc.location_id = tch.Location_Id
	  and sloc.is_deleted = 0
	  group by  tch.Timecard_Header_Id, inv.invoice_num, tcg.Work_State, pt.Description, hsco.Description, tcg.Schedule_Occupation_Id, hsco.Occ_Code, hsco.Wcomp_Type_Code, tcg.other_pay_date, pt.pay_type, uloc.Description, eem.ssn, sloc.Country, sloc.loc_state


/* W2 non-taxable but compable other pay type */
	 insert into #tmp_gross_lines (timecard_header_id, invoice_num, work_state,  occ_code, occ_description, pay_type,  pay_type_description, schedule_occupation_id, wcomp_type_code, work_start_date, work_end_date, g_gross, union_id, ssn, work_country, source)
	  select tch.timecard_header_id, inv.invoice_num, 
	  case when len(rtrim(isnull(tcg.work_state, ''))) = 0 then case when len(rtrim(isnull(sloc.loc_state, ''))) = 0 then sloc.country else sloc.loc_state end else tcg.work_state end as work_state, 
	  -- sloc.loc_state, 
	  hsco.Occ_Code, hsco.Description AS occ_description, pt.pay_type, pt.Description as pay_type_description, tcg.Schedule_Occupation_Id, hsco.Wcomp_Type_Code, tcg.other_pay_Date as work_start_date, tcg.other_pay_Date as work_end_date, CONVERT(DECIMAL(18, 2), 0) AS g_gross, uloc.Description, eem.SSN, 
	  sloc.Country, '4'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].[Pr_Invoice] inv (nolock) ON batch.invoice_id = inv.Invoice_Id
	                                        AND inv.is_deleted = 0
	  INNER JOIN [CapsPay].[Pr_Invoice_Group] ig (NOLOCK) on inv.Invoice_Group_Id = ig.Invoice_Group_Id
	                                        AND ig.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_other_pay tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [Capspay].ps_pay_sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                             AND ps.is_deleted = 0
	  join capspay.Eo_Eor_Employee ee
	  on ee.Eor_Employee_Id = ps.Eor_Employee_Id
	  and ee.is_deleted = 0
	  join capspay.Aa_Employee_Type et
	  on ee.Employee_Type_Id = et.Employee_Type_Id
	  and et.is_deleted = 0
--	  and et.Employee_Type != 'CORP'
	  join capspay.Eo_Eor_Employee_Master eem
	  on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
	  and eem.is_deleted = 0
	  INNER JOIN [Capspay].pr_pay_type pt (nolock) on tcg.pay_type_id = pt.pay_type_id
								AND pt.is_deleted = 0
								and pt.Is_Taxable = 0
								AND pt.Is_Compable = 1
								--AND
								--(
								--	tcg.Rev_Mask like '4010-%' OR tcg.Rev_Mask like '4011-%' OR tcg.Rev_Mask like '4710-%'
								--)
      INNER JOIN [Capspay].Hg_Schedule_Occupation hsco (nolock) on tcg.Schedule_Occupation_Id = hsco.Schedule_Occupation_Id
							    AND hsco.is_deleted = 0
	  inner join [capspay].Hg_Schedule sch
	  on sch.schedule_Id = hsco.Schedule_Id
	  and sch.is_deleted = 0
	  inner join [capspay].Hg_Union_Contract ucon
	  on sch.Union_Contract_Id = ucon.Union_Contract_Id
	  and ucon.is_deleted = 0
	  inner join [capspay].Ax_Union_Local uloc
	  on ucon.Union_Local_Id = uloc.Union_Local_Id
	  and uloc.is_deleted = 0
  	  left join [capspay].su_location sloc
	  on sloc.location_id = tch.Location_Id
	  and sloc.is_deleted = 0
	  group by  tch.Timecard_Header_Id, inv.invoice_num, tcg.Work_State, pt.Description, hsco.Description, tcg.Schedule_Occupation_Id, hsco.Occ_Code, hsco.Wcomp_Type_Code, tcg.other_pay_date, pt.pay_type, uloc.Description, eem.ssn, sloc.Country, sloc.loc_state



	 insert into #tmp_gross_lines (timecard_header_id, invoice_num, work_state,  occ_code, occ_description, pay_type,  pay_type_description, schedule_occupation_id, wcomp_type_code, work_start_date, work_end_date, g_gross, union_id, ssn, work_country, source)
	  select tch.timecard_header_id, inv.invoice_num, 
	  case when len(rtrim(isnull(tcg.work_state, ''))) = 0 then case when len(rtrim(isnull(sloc.loc_state, ''))) = 0 then sloc.country else sloc.loc_state end else tcg.work_state end as work_state, 
	  -- sloc.Loc_State,
	  hsco.Occ_Code, hsco.Description AS occ_description, pt.pay_type, pt.Description as pay_type_description, tcg.Schedule_Occupation_Id, hsco.Wcomp_Type_Code, tcg.Expense_Date as work_start_date, tcg.Expense_Date as work_end_date, SUM(tcg.Expense_Amount) g_gross, uloc.Description, eem.SSN, 
	  sloc.Country, '5'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].[Pr_Invoice] inv (nolock) ON batch.invoice_id = inv.Invoice_Id
	                                        AND inv.is_deleted = 0
	  INNER JOIN [CapsPay].[Pr_Invoice_Group] ig (NOLOCK) on inv.Invoice_Group_Id = ig.Invoice_Group_Id
	                                        AND ig.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Expense tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [Capspay].ps_pay_sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                             AND ps.is_deleted = 0
	  join capspay.Eo_Eor_Employee ee
	  on ee.Eor_Employee_Id = ps.Eor_Employee_Id
	  and ee.is_deleted = 0
	  join capspay.Aa_Employee_Type et
	  on ee.Employee_Type_Id = et.Employee_Type_Id
	  and et.is_deleted = 0
	  and et.Employee_Type != 'CORP'
	  join capspay.Eo_Eor_Employee_Master eem
	  on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
	  and eem.is_deleted = 0
	  INNER JOIN [Capspay].pr_pay_type pt (nolock) on tcg.pay_type_id = pt.pay_type_id
								AND pt.is_deleted = 0
								and pt.Is_Taxable = 1
--								AND
--								(
--									tcg.Rev_Mask like '4010-%' OR tcg.Rev_Mask like '4011-%' OR tcg.Rev_Mask like '4710-%'
--								)
	  INNER JOIN [Capspay].[em_occupation] occ ON tch.Occupation_Id = occ.Occupation_Id
	  AND occ.is_deleted = 0
      INNER JOIN [Capspay].Hg_Schedule_Occupation hsco (nolock) on occ.Schedule_Occupation_Id = hsco.Schedule_Occupation_Id
							    AND hsco.is_deleted = 0
	  inner join [capspay].Hg_Schedule sch
	  on sch.schedule_Id = hsco.Schedule_Id
	  and sch.is_deleted = 0
	  inner join [capspay].Hg_Union_Contract ucon
	  on sch.Union_Contract_Id = ucon.Union_Contract_Id
	  and ucon.is_deleted = 0
	  inner join [capspay].Ax_Union_Local uloc
	  on ucon.Union_Local_Id = uloc.Union_Local_Id
	  and uloc.is_deleted = 0
	  left join [capspay].su_location sloc
	  on sloc.location_id = coalesce(tcg.Location_Id, tch.location_id)
	  and sloc.is_deleted = 0
	  group by  tch.Timecard_Header_Id, inv.invoice_num, tcg.Work_State, pt.Description, hsco.Description, tcg.Schedule_Occupation_Id, hsco.Occ_Code, hsco.Wcomp_Type_Code, tcg.expense_date, pt.pay_type, uloc.description, eem.ssn, sloc.Country, sloc.loc_state



	 insert into #tmp_gross_lines (timecard_header_id, invoice_num, work_state,  occ_code, occ_description, pay_type,  pay_type_description, schedule_occupation_id, wcomp_type_code, work_start_date, work_end_date, g_gross, union_id, ssn, work_country, source)
	  select tch.timecard_header_id, inv.invoice_num, 
	  case when len(rtrim(isnull(tcg.work_state, ''))) = 0 then case when len(rtrim(isnull(sloc.loc_state, ''))) = 0 then sloc.country else sloc.loc_state end else tcg.work_state end as work_state, 
	  -- sloc.Loc_State,
	  hsco.Occ_Code, hsco.Description AS occ_description, pt.pay_type, pt.Description as pay_type_description, tcg.Schedule_Occupation_Id, hsco.Wcomp_Type_Code, tcg.Expense_Date as work_start_date, tcg.Expense_Date as work_end_date, CONVERT(DECIMAL(18, 2), 0) AS  g_gross, uloc.Description, eem.SSN, 
	  sloc.Country,
	  '6'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].[Pr_Invoice] inv (nolock) ON batch.invoice_id = inv.Invoice_Id
	                                        AND inv.is_deleted = 0
	  INNER JOIN [CapsPay].[Pr_Invoice_Group] ig (NOLOCK) on inv.Invoice_Group_Id = ig.Invoice_Group_Id
	                                        AND ig.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Expense tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [Capspay].ps_pay_sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                             AND ps.is_deleted = 0
	  join capspay.Eo_Eor_Employee ee
	  on ee.Eor_Employee_Id = ps.Eor_Employee_Id
	  and ee.is_deleted = 0
	  join capspay.Aa_Employee_Type et
	  on ee.Employee_Type_Id = et.Employee_Type_Id
	  and et.is_deleted = 0
--	  and et.Employee_Type != 'CORP'
	  join capspay.Eo_Eor_Employee_Master eem
	  on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
	  and eem.is_deleted = 0
	  INNER JOIN [Capspay].pr_pay_type pt (nolock) on tcg.pay_type_id = pt.pay_type_id
								AND pt.is_deleted = 0
								and pt.Is_Taxable = 0
								AND pt.Is_Compable = 1
--								AND
--								(
--									tcg.Rev_Mask like '4010-%' OR tcg.Rev_Mask like '4011-%' OR tcg.Rev_Mask like '4710-%'
--								)
	  INNER JOIN [Capspay].[em_occupation] occ ON tch.Occupation_Id = occ.Occupation_Id
	  AND occ.is_deleted = 0
      INNER JOIN [Capspay].Hg_Schedule_Occupation hsco (nolock) on occ.Schedule_Occupation_Id = hsco.Schedule_Occupation_Id
							    AND hsco.is_deleted = 0
	  inner join [capspay].Hg_Schedule sch
	  on sch.schedule_Id = hsco.Schedule_Id
	  and sch.is_deleted = 0
	  inner join [capspay].Hg_Union_Contract ucon
	  on sch.Union_Contract_Id = ucon.Union_Contract_Id
	  and ucon.is_deleted = 0
	  inner join [capspay].Ax_Union_Local uloc
	  on ucon.Union_Local_Id = uloc.Union_Local_Id
	  and uloc.is_deleted = 0
	  left join [capspay].su_location sloc
	  on sloc.location_id = coalesce(tcg.Location_Id, tch.location_id)
	  and sloc.is_deleted = 0
	  group by  tch.Timecard_Header_Id, inv.invoice_num, tcg.Work_State, pt.Description, hsco.Description, tcg.Schedule_Occupation_Id, hsco.Occ_Code, hsco.Wcomp_Type_Code, tcg.expense_date, pt.pay_type, uloc.description, eem.ssn, sloc.Country, sloc.loc_state


	  /* end W2 employees */



	  /* begin CORP employees regular pay */
	 insert into #tmp_gross_lines (timecard_header_id, invoice_num, work_state,  occ_code, occ_description, pay_type,  pay_type_description, schedule_occupation_id, wcomp_type_code, work_start_date, work_end_date, g_gross, Union_Id, ssn, work_country, source)
	  select tch.timecard_header_id, inv.invoice_num, 
	  case when len(rtrim(isnull(tcg.work_state, ''))) = 0 then case when len(rtrim(isnull(sloc.loc_state, ''))) = 0 then sloc.country else sloc.loc_state end else tcg.work_state end as work_state, 
	  -- sloc.Loc_State,
	  hsco.Occ_Code, hsco.Description AS occ_description, pt.pay_type, pt.Description as pay_type_description, tcg.Schedule_Occupation_Id, hsco.Wcomp_Type_Code, tcg.Work_Start_Date, tcg.Work_End_Date, SUM(tcg.G_Gross) g_gross, uloc.description as union_id, eem.ssn, 
	  sloc.country,
	  '7'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].[Pr_Invoice] inv (nolock) ON batch.invoice_id = inv.Invoice_Id
	                                        AND inv.is_deleted = 0
											AND inv.invoice_num not in (1000164025, 1000835419, 1000836572, 1000836609, 1000837117, 1000838563, 1000840675, 1000841228)
	  INNER JOIN [CapsPay].[Pr_Invoice_Group] ig (NOLOCK) on inv.Invoice_Group_Id = ig.Invoice_Group_Id
	                                        AND ig.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Timecard_gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [Capspay].ps_pay_sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                             AND ps.is_deleted = 0
	  join capspay.Eo_Eor_Employee ee
	  on ee.Eor_Employee_Id = ps.Eor_Employee_Id
	  and ee.is_deleted = 0
	  join capspay.Aa_Employee_Type et
	  on ee.Employee_Type_Id = et.Employee_Type_Id
	  and et.is_deleted = 0
	  and et.Employee_Type = 'CORP'
	  join capspay.Eo_Eor_Employee_Master eem
	  on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
	  and eem.is_deleted = 0
	  INNER JOIN [Capspay].pr_pay_type pt (nolock) on tcg.pay_type_id = pt.pay_type_id
								AND pt.is_deleted = 0
								AND pt.Is_Taxable = 1
								AND (pt.Is_Vacation = 0 AND pt.Is_Holiday = 0)
								AND (
--									tcg.Rev_Mask like '4010-%' OR tcg.Rev_Mask like '4011-%'  OR tcg.rev_mask like '4710-%' OR
--									tcg.Rev_Mask_Corp like '4010-%' OR tcg.Rev_Mask_CORP like '4011-%' OR tcg.rev_mask_corp like '4710-%'
									tcg.rev_mask like '4710-%' OR
									tcg.rev_mask_corp like '4710-%'
									)
      INNER JOIN [Capspay].Hg_Schedule_Occupation hsco (nolock) on tcg.Schedule_Occupation_Id = hsco.Schedule_Occupation_Id
							    AND hsco.is_deleted = 0
	  inner join [capspay].Hg_Schedule sch
	  on sch.schedule_Id = hsco.Schedule_Id
	  and sch.is_deleted = 0
	  inner join [capspay].Hg_Union_Contract ucon
	  on sch.Union_Contract_Id = ucon.Union_Contract_Id
	  and ucon.is_deleted = 0
	  inner join [capspay].Ax_Union_Local uloc
	  on ucon.Union_Local_Id = uloc.Union_Local_Id
	  and uloc.is_deleted = 0
	  left join [capspay].su_location sloc
	  on sloc.location_id = tcg.Location_Id
	  and sloc.is_deleted = 0
	  group by  tch.Timecard_Header_Id, inv.invoice_num, tcg.Work_State, pt.Description, hsco.Description, tcg.Schedule_Occupation_Id, hsco.Occ_Code, hsco.Wcomp_Type_Code, tcg.Work_Start_Date, tcg.Work_End_Date, pt.pay_type, uloc.description, eem.ssn, sloc.Country, sloc.loc_state, sloc.loc_state

	 insert into #tmp_gross_lines (timecard_header_id, invoice_num, work_state,  occ_code, occ_description, pay_type,  pay_type_description, schedule_occupation_id, wcomp_type_code, work_start_date, work_end_date, g_gross, union_id, ssn, work_country, source)
	  select tch.timecard_header_id, inv.invoice_num, 
	  case when len(rtrim(isnull(tcg.work_state, ''))) = 0 then case when len(rtrim(isnull(sloc.loc_state, ''))) = 0 then sloc.country else sloc.loc_state end else tcg.work_state end as work_state, 
	  -- sloc.Loc_State,
	  hsco.Occ_Code, hsco.Description AS occ_description, pt.pay_type, pt.Description as pay_type_description, tcg.Schedule_Occupation_Id, hsco.Wcomp_Type_Code, tcg.other_pay_Date as work_start_date, tcg.other_pay_Date as work_end_date, sum(tcg.Other_Pay_Total_Gross) g_gross, uloc.Description, eem.SSN, 
	  sloc.Country, '8'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].[Pr_Invoice] inv (nolock) ON batch.invoice_id = inv.Invoice_Id
	                                        AND inv.is_deleted = 0
											AND inv.invoice_num not in (1000164025, 1000835419, 1000836572, 1000836609, 1000837117, 1000838563, 1000840675, 1000841228)
	  INNER JOIN [CapsPay].[Pr_Invoice_Group] ig (NOLOCK) on inv.Invoice_Group_Id = ig.Invoice_Group_Id
	                                        AND ig.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_other_pay tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [Capspay].ps_pay_sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                             AND ps.is_deleted = 0
	  join capspay.Eo_Eor_Employee ee
	  on ee.Eor_Employee_Id = ps.Eor_Employee_Id
	  and ee.is_deleted = 0
	  join capspay.Aa_Employee_Type et
	  on ee.Employee_Type_Id = et.Employee_Type_Id
	  and et.is_deleted = 0
	  and et.Employee_Type = 'CORP'
	  join capspay.Eo_Eor_Employee_Master eem
	  on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
	  and eem.is_deleted = 0
	  INNER JOIN [Capspay].pr_pay_type pt (nolock) on tcg.pay_type_id = pt.pay_type_id
								AND pt.is_deleted = 0
								and pt.Is_Taxable = 1
								AND (pt.Is_Vacation = 0 AND pt.Is_Holiday = 0)
								AND
								(
									tcg.Rev_Mask like '4010-%' OR tcg.Rev_Mask like '4011-%' OR tcg.Rev_Mask like '4710-%' OR
									tcg.Rev_Mask_Corp like '4010-%' OR tcg.Rev_Mask_CORP like '4011-%' OR tcg.Rev_Mask_CORP like '4710-%'
								)
      INNER JOIN [Capspay].Hg_Schedule_Occupation hsco (nolock) on tcg.Schedule_Occupation_Id = hsco.Schedule_Occupation_Id
							    AND hsco.is_deleted = 0
	  inner join [capspay].Hg_Schedule sch
	  on sch.schedule_Id = hsco.Schedule_Id
	  and sch.is_deleted = 0
	  inner join [capspay].Hg_Union_Contract ucon
	  on sch.Union_Contract_Id = ucon.Union_Contract_Id
	  and ucon.is_deleted = 0
	  inner join [capspay].Ax_Union_Local uloc
	  on ucon.Union_Local_Id = uloc.Union_Local_Id
	  and uloc.is_deleted = 0
  	  left join [capspay].su_location sloc
	  on sloc.location_id = tch.Location_Id
	  and sloc.is_deleted = 0
	  group by  tch.Timecard_Header_Id, inv.invoice_num, tcg.Work_State, pt.Description, hsco.Description, tcg.Schedule_Occupation_Id, hsco.Occ_Code, hsco.Wcomp_Type_Code, tcg.other_pay_date, pt.pay_type, uloc.Description, eem.ssn, sloc.Country, sloc.Loc_State

	 insert into #tmp_gross_lines (timecard_header_id, invoice_num, work_state,  occ_code, occ_description, pay_type,  pay_type_description, schedule_occupation_id, wcomp_type_code, work_start_date, work_end_date, g_gross, union_id, ssn, work_country, source)
	  select tch.timecard_header_id, inv.invoice_num, 
	  case when len(rtrim(isnull(tcg.work_state, ''))) = 0 then case when len(rtrim(isnull(sloc.loc_state, ''))) = 0 then sloc.country else sloc.loc_state end else tcg.work_state end as work_state, 
	  -- sloc.Loc_State,
	  hsco.Occ_Code, hsco.Description AS occ_description, pt.pay_type, pt.Description as pay_type_description, tcg.Schedule_Occupation_Id, hsco.Wcomp_Type_Code, tcg.Expense_Date as work_start_date, tcg.Expense_Date as work_end_date, sum(tcg.Expense_Amount) as g_gross, uloc.Description, eem.SSN, 
	  sloc.Country, '9'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].[Pr_Invoice] inv (nolock) ON batch.invoice_id = inv.Invoice_Id
	                                        AND inv.is_deleted = 0
											-- AND inv.invoice_num not in (1000164025, 1000835419, 1000836572, 1000836609, 1000837117, 1000838563, 1000840675, 1000841228)
	  INNER JOIN [CapsPay].[Pr_Invoice_Group] ig (NOLOCK) on inv.Invoice_Group_Id = ig.Invoice_Group_Id
	                                        AND ig.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Expense tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [Capspay].ps_pay_sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                             AND ps.is_deleted = 0
	  join capspay.Eo_Eor_Employee ee
	  on ee.Eor_Employee_Id = ps.Eor_Employee_Id
	  and ee.is_deleted = 0
	  join capspay.Aa_Employee_Type et
	  on ee.Employee_Type_Id = et.Employee_Type_Id
	  and et.is_deleted = 0
	  and et.Employee_Type = 'CORP'
	  join capspay.Eo_Eor_Employee_Master eem
	  on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
	  and eem.is_deleted = 0
	  INNER JOIN [Capspay].pr_pay_type pt (nolock) on tcg.pay_type_id = pt.pay_type_id
								AND pt.is_deleted = 0
								and pt.Is_Taxable = 1
--								AND (pt.Is_Vacation = 0 AND pt.Is_Holiday = 0)
--								AND
--								(
--									tcg.Rev_Mask like '4010-%' OR tcg.Rev_Mask like '4011-%' OR tcg.Rev_Mask like '4710-%' OR
--									tcg.Rev_Mask_Corp like '4010-%' OR tcg.Rev_Mask_CORP like '4011-%' OR tcg.Rev_Mask_CORP like '4710-%'
--								)
	  INNER JOIN [Capspay].[em_occupation] occ ON tch.Occupation_Id = occ.Occupation_Id
	  AND occ.is_deleted = 0
      INNER JOIN [Capspay].Hg_Schedule_Occupation hsco (nolock) on occ.Schedule_Occupation_Id = hsco.Schedule_Occupation_Id
							    AND hsco.is_deleted = 0
	  inner join [capspay].Hg_Schedule sch
	  on sch.schedule_Id = hsco.Schedule_Id
	  and sch.is_deleted = 0
	  inner join [capspay].Hg_Union_Contract ucon
	  on sch.Union_Contract_Id = ucon.Union_Contract_Id
	  and ucon.is_deleted = 0
	  inner join [capspay].Ax_Union_Local uloc
	  on ucon.Union_Local_Id = uloc.Union_Local_Id
	  and uloc.is_deleted = 0
	  left join [capspay].su_location sloc
	  on sloc.location_id = coalesce(tcg.Location_Id, tch.location_id)
	  and sloc.is_deleted = 0
	  group by  tch.Timecard_Header_Id, inv.invoice_num, tcg.Work_State, pt.Description, hsco.Description, tcg.Schedule_Occupation_Id, hsco.Occ_Code, hsco.Wcomp_Type_Code, tcg.expense_date, pt.pay_type, uloc.description, eem.ssn, sloc.Country, sloc.loc_state
	  /* end CORP employees  taxable gross */


	  /* begin CORP employees vacation and holiday */
	 insert into #tmp_gross_lines (timecard_header_id, invoice_num, work_state,  occ_code, occ_description, pay_type,  pay_type_description, schedule_occupation_id, wcomp_type_code, work_start_date, work_end_date, g_gross, Union_Id, ssn, work_country, source)
	  select tch.timecard_header_id, inv.invoice_num, 
	  case when len(rtrim(isnull(tcg.work_state, ''))) = 0 then case when len(rtrim(isnull(sloc.loc_state, ''))) = 0 then sloc.country else sloc.loc_state end else tcg.work_state end as work_state, 
	  -- sloc.Loc_State,
	  hsco.Occ_Code, hsco.Description AS occ_description, pt.pay_type, pt.Description as pay_type_description, tcg.Schedule_Occupation_Id, hsco.Wcomp_Type_Code, tcg.Work_Start_Date, tcg.Work_End_Date, SUM(tcg.G_Gross) g_gross, uloc.description as union_id, eem.ssn, 
	  sloc.country,
	  '10'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].[Pr_Invoice] inv (nolock) ON batch.invoice_id = inv.Invoice_Id
	                                        AND inv.is_deleted = 0
	  INNER JOIN [CapsPay].[Pr_Invoice_Group] ig (NOLOCK) on inv.Invoice_Group_Id = ig.Invoice_Group_Id
	                                        AND ig.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Timecard_gross tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [Capspay].ps_pay_sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                             AND ps.is_deleted = 0
	  join capspay.Eo_Eor_Employee ee
	  on ee.Eor_Employee_Id = ps.Eor_Employee_Id
	  and ee.is_deleted = 0
	  join capspay.Aa_Employee_Type et
	  on ee.Employee_Type_Id = et.Employee_Type_Id
	  and et.is_deleted = 0
	  and et.Employee_Type = 'CORP'
	  join capspay.Eo_Eor_Employee_Master eem
	  on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
	  and eem.is_deleted = 0
	  INNER JOIN [Capspay].pr_pay_type pt (nolock) on tcg.pay_type_id = pt.pay_type_id
								AND pt.is_deleted = 0
								AND pt.Is_Taxable = 1
								AND (pt.Is_Vacation = 1 or pt.Is_Holiday = 1)
								AND (
									tcg.Rev_Mask like '4010-%' OR tcg.Rev_Mask like '4011-%'  OR tcg.rev_mask like '4710-%' OR
									tcg.Rev_Mask_Corp like '4010-%' OR tcg.Rev_Mask_CORP like '4011-%' OR tcg.rev_mask_corp like '4710-%'
									)
      INNER JOIN [Capspay].Hg_Schedule_Occupation hsco (nolock) on tcg.Schedule_Occupation_Id = hsco.Schedule_Occupation_Id
							    AND hsco.is_deleted = 0
	  inner join [capspay].Hg_Schedule sch
	  on sch.schedule_Id = hsco.Schedule_Id
	  and sch.is_deleted = 0
	  inner join [capspay].Hg_Union_Contract ucon
	  on sch.Union_Contract_Id = ucon.Union_Contract_Id
	  and ucon.is_deleted = 0
	  inner join [capspay].Ax_Union_Local uloc
	  on ucon.Union_Local_Id = uloc.Union_Local_Id
	  and uloc.is_deleted = 0
	  left join [capspay].su_location sloc
	  on sloc.location_id = tcg.Location_Id
	  and sloc.is_deleted = 0
	  group by  tch.Timecard_Header_Id, inv.invoice_num, tcg.Work_State, pt.Description, hsco.Description, tcg.Schedule_Occupation_Id, hsco.Occ_Code, hsco.Wcomp_Type_Code, tcg.Work_Start_Date, tcg.Work_End_Date, pt.pay_type, uloc.description, eem.ssn, sloc.Country, sloc.loc_state

	 insert into #tmp_gross_lines (timecard_header_id, invoice_num, work_state,  occ_code, occ_description, pay_type,  pay_type_description, schedule_occupation_id, wcomp_type_code, work_start_date, work_end_date, g_gross, union_id, ssn, work_country, source)
	  select tch.timecard_header_id, inv.invoice_num, 
	  case when len(rtrim(isnull(tcg.work_state, ''))) = 0 then case when len(rtrim(isnull(sloc.loc_state, ''))) = 0 then sloc.country else sloc.loc_state end else tcg.work_state end as work_state, 
	  -- sloc.loc_state,
	  hsco.Occ_Code, hsco.Description AS occ_description, pt.pay_type, pt.Description as pay_type_description, tcg.Schedule_Occupation_Id, hsco.Wcomp_Type_Code, tcg.other_pay_Date as work_start_date, tcg.other_pay_Date as work_end_date, SUM(tcg.Other_Pay_Total_Gross) g_gross, uloc.Description, eem.SSN, 
	  sloc.Country, '11'
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].[Pr_Invoice] inv (nolock) ON batch.invoice_id = inv.Invoice_Id
	                                        AND inv.is_deleted = 0
	  INNER JOIN [CapsPay].[Pr_Invoice_Group] ig (NOLOCK) on inv.Invoice_Group_Id = ig.Invoice_Group_Id
	                                        AND ig.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_other_pay tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
                                                             AND tcg.is_deleted = 0
      INNER JOIN [Capspay].ps_pay_sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
                                                             AND ps.is_deleted = 0
	  join capspay.Eo_Eor_Employee ee
	  on ee.Eor_Employee_Id = ps.Eor_Employee_Id
	  and ee.is_deleted = 0
	  join capspay.Aa_Employee_Type et
	  on ee.Employee_Type_Id = et.Employee_Type_Id
	  and et.is_deleted = 0
	  and et.Employee_Type = 'CORP'
	  join capspay.Eo_Eor_Employee_Master eem
	  on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
	  and eem.is_deleted = 0
	  INNER JOIN [Capspay].pr_pay_type pt (nolock) on tcg.pay_type_id = pt.pay_type_id
								AND pt.is_deleted = 0
								and pt.Is_Taxable = 1
								AND (pt.Is_Vacation = 1 or pt.Is_Holiday = 1)
								AND
								(
									tcg.Rev_Mask like '4010-%' OR tcg.Rev_Mask like '4011-%' OR tcg.Rev_Mask like '4710-%' OR
									tcg.Rev_Mask_Corp like '4010-%' OR tcg.Rev_Mask_CORP like '4011-%' OR tcg.Rev_Mask_CORP like '4710-%'
								)
      INNER JOIN [Capspay].Hg_Schedule_Occupation hsco (nolock) on tcg.Schedule_Occupation_Id = hsco.Schedule_Occupation_Id
							    AND hsco.is_deleted = 0
	  inner join [capspay].Hg_Schedule sch
	  on sch.schedule_Id = hsco.Schedule_Id
	  and sch.is_deleted = 0
	  inner join [capspay].Hg_Union_Contract ucon
	  on sch.Union_Contract_Id = ucon.Union_Contract_Id
	  and ucon.is_deleted = 0
	  inner join [capspay].Ax_Union_Local uloc
	  on ucon.Union_Local_Id = uloc.Union_Local_Id
	  and uloc.is_deleted = 0
  	  left join [capspay].su_location sloc
	  on sloc.location_id = tch.Location_Id
	  and sloc.is_deleted = 0
	  group by  tch.Timecard_Header_Id, inv.invoice_num, tcg.Work_State, pt.Description, hsco.Description, tcg.Schedule_Occupation_Id, hsco.Occ_Code, hsco.Wcomp_Type_Code, tcg.other_pay_date, pt.pay_type, uloc.Description, eem.ssn, sloc.Country, sloc.loc_state

--	 insert into #tmp_gross_lines (timecard_header_id, invoice_num, work_state,  occ_code, occ_description, pay_type,  pay_type_description, schedule_occupation_id, wcomp_type_code, work_start_date, work_end_date, g_gross, union_id, ssn, work_country, source)
--	  select tch.timecard_header_id, inv.invoice_num, 
--	  case when len(rtrim(isnull(tcg.work_state, ''))) = 0 then case when len(rtrim(isnull(sloc.loc_state, ''))) = 0 then sloc.country else sloc.loc_state end else tcg.work_state end as work_state, 
--	  -- sloc.loc_state,
--	  hsco.Occ_Code, hsco.Description AS occ_description, pt.pay_type, pt.Description as pay_type_description, tcg.Schedule_Occupation_Id, hsco.Wcomp_Type_Code, tcg.Expense_Date as work_start_date, tcg.Expense_Date as work_end_date, SUM(tcg.Expense_Amount) g_gross, uloc.Description, eem.SSN, 
--	  sloc.Country,
--	  '12'
--      FROM       #tmpkeys (Nolock)
--      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
--                                            AND batch.is_deleted = 0
--      INNER JOIN [CapsPay].[Pr_Invoice] inv (nolock) ON batch.invoice_id = inv.Invoice_Id
--	                                        AND inv.is_deleted = 0
--	  INNER JOIN [CapsPay].[Pr_Invoice_Group] ig (NOLOCK) on inv.Invoice_Group_Id = ig.Invoice_Group_Id
--	                                        AND ig.is_deleted = 0
--      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
--                                                              AND tch.is_deleted = 0
--                                                              AND Batch.is_deleted = 0
--      INNER JOIN [Capspay].Tc_Expense tcg (Nolock) ON tcg.timecard_header_id = tch.timecard_header_id
--                                                             AND tcg.is_deleted = 0
--      INNER JOIN [Capspay].ps_pay_sheet ps (Nolock) ON tch.pay_sheet_id = ps.pay_sheet_id
--                                                             AND ps.is_deleted = 0
--	  join capspay.Eo_Eor_Employee ee
--	  on ee.Eor_Employee_Id = ps.Eor_Employee_Id
--	  and ee.is_deleted = 0
--	  join capspay.Aa_Employee_Type et
--	  on ee.Employee_Type_Id = et.Employee_Type_Id
--	  and et.is_deleted = 0
--	  and et.Employee_Type = 'CORP'
--	  join capspay.Eo_Eor_Employee_Master eem
--	  on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
--	  and eem.is_deleted = 0
--	  INNER JOIN [Capspay].pr_pay_type pt (nolock) on tcg.pay_type_id = pt.pay_type_id
--								AND pt.is_deleted = 0
--								and pt.Is_Taxable = 1
--								AND (pt.Is_Vacation = 1 or pt.Is_Holiday = 1)
----								AND
----								(
----									tcg.Rev_Mask like '4010-%' OR tcg.Rev_Mask like '4011-%' OR tcg.Rev_Mask like '4710-%' OR
----									tcg.Rev_Mask_Corp like '4010-%' OR tcg.Rev_Mask_CORP like '4011-%' OR tcg.Rev_Mask_CORP like '4710-%'
----								)
--      INNER JOIN [Capspay].Hg_Schedule_Occupation hsco (nolock) on tcg.Schedule_Occupation_Id = hsco.Schedule_Occupation_Id
--							    AND hsco.is_deleted = 0
--	  inner join [capspay].Hg_Schedule sch
--	  on sch.schedule_Id = hsco.Schedule_Id
--	  and sch.is_deleted = 0
--	  inner join [capspay].Hg_Union_Contract ucon
--	  on sch.Union_Contract_Id = ucon.Union_Contract_Id
--	  and ucon.is_deleted = 0
--	  inner join [capspay].Ax_Union_Local uloc
--	  on ucon.Union_Local_Id = uloc.Union_Local_Id
--	  and uloc.is_deleted = 0
--	  left join [capspay].su_location sloc
--	  on sloc.location_id = coalesce(tcg.Location_Id, tch.location_id)
--	  and sloc.is_deleted = 0
--	  group by  tch.Timecard_Header_Id, inv.invoice_num, tcg.Work_State, pt.Description, hsco.Description, tcg.Schedule_Occupation_Id, hsco.Occ_Code, hsco.Wcomp_Type_Code, tcg.expense_date, pt.pay_type, uloc.description, eem.ssn, sloc.Country, sloc.loc_state
--	  /* end CORP employees  vacation and holiday */


	  update #tmp_gross_lines
	  SET res_state = a.State,
	  res_country = a.country,
	  sort_order = CONCAT(
					LEFT(CONCAT(ISNULL(ps.Last_Name, ''), SPACE(50)), 50),
					LEFT(CONCAT(ISNULL(ps.first_name, ''), SPACE(50)), 50),
					LEFT(CONCAT(ISNULL(ps.Middle_Initial, ''), SPACE(2)), 2),
					ps.ssn
					)
	  from #tmp_gross_lines t1
	  join capspay.tc_timecard_header tch
	  on t1.timecard_header_id = tch.Timecard_Header_Id
--	  and t1.timecard_header_id != 0
	  and tch.is_deleted = 0
	  join capspay.ps_pay_sheet ps
	  on tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
	  and ps.is_deleted = 0
	  join capspay.Eo_Eor_Employee_Address a
	  on ps.Eor_Employee_Address_Res_Id = a.Eor_Employee_Address_Id;


      IF OBJECT_ID('tempdb..#tmp_wc_lines') IS NOT NULL
        DROP TABLE #tmp_wc_lines
		create table #tmp_wc_lines (timecard_header_id bigint, invoice_num bigint, wc_work_state varchar(20), Wc_Code varchar(10), wc_schedule_occupation_id bigint,  wc_amount_billed_on decimal(18, 2), wc_amount decimal(18, 2), work_country VARCHAR(25), sub_wc_code VARCHAR(20), work_date DATE);
	  insert into #tmp_wc_lines (timecard_header_id, invoice_num, wc_work_state, Wc_Code, wc_schedule_occupation_id,  wc_amount_billed_on, wc_amount, work_country, sub_wc_code, work_date)
	  select tch.timecard_header_id, inv.invoice_num, b.work_state as wc_work_state, 
	  CONCAT(wc.Wc_Code, CASE WHEN ISNULL(wcs.sub_wc_code, '') IN ('F', 'FDC1', 'HF', 'PF', 'SF', 'TF') THEN ISNULL(wcs.sub_wc_code, '') ELSE '' END) as wc_code, 
	  b.Schedule_Occupation_Id as wc_schedule_occupation_id, SUM(b.Amount_Billed_On) wc_amount_billed_on, SUM(b.amount) wc_amount, 'US', CASE WHEN ISNULL(wcs.sub_wc_code, '') IN ('F', 'FDC1', 'HF', 'PF', 'SF', 'TF') THEN ISNULL(wcs.sub_wc_code, '') ELSE '' END, Work_Date
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].[Pr_Invoice] inv (nolock) ON batch.invoice_id = inv.Invoice_Id
	                                        AND inv.is_deleted = 0
	  INNER JOIN [CapsPay].[Pr_Invoice_Group] ig (NOLOCK) on inv.Invoice_Group_Id = ig.Invoice_Group_Id
	                                        AND ig.is_deleted = 0
      INNER JOIN [CapsPay].Tc_Timecard_Header tch (Nolock) ON tch.batch_id = Batch.batch_id
                                                              AND tch.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [Capspay].Tc_Timecard_Billing_Workers_Comp b (Nolock) ON b.timecard_header_id = tch.timecard_header_id
                                                             AND b.is_deleted = 0
	  INNER JOIN [CapsPay].[Cf_Wc_Code] wc
	  ON b.Wc_Code_Id = wc.Wc_Code_Id
	  and wc.is_deleted = 0
	  INNER JOIN [CapsPay].[Cf_Wc_Group] wcg
	  ON ig.Wc_Group_Id = wcg.Wc_Group_Id
	  and wcg.is_deleted = 0
	  INNER JOIN [CapsPay].[Cf_Wc_State] wcs
	  ON b.Wc_state_Id = wcs.Wc_state_Id
	  AND wcs.is_deleted = 0
	  group by  tch.Timecard_Header_Id, inv.invoice_num, b.Work_State, b.Schedule_Occupation_Id, wc.Wc_Code, wc.Description, CASE WHEN ISNULL(wcs.sub_wc_code, '') IN ('F', 'FDC1', 'HF', 'PF', 'SF', 'TF') THEN ISNULL(wcs.sub_wc_code, '') ELSE '' END, work_date


/* batch billing */														
														
	  /* batch billing */
	 insert into #tmp_wc_lines (timecard_header_id, invoice_num, wc_work_state, Wc_Code, wc_schedule_occupation_id,  wc_amount_billed_on, wc_amount, work_country, sub_wc_code, work_date)
 	  select 0 AS timecard_header_id, inv.invoice_num, sloc.loc_state, 
	  -- ft.Fee_Type AS wc_code, 
	  CASE WHEN ((ft.description like '%GROSS%' OR ft.description like '%WAGE%' OR ft.description like '%SALARY%' OR ft.description like '%ADVANCE%') AND (ft.Description not like '%PER DIEM%')) THEN 'GROSS' ELSE 'WCADJ' END AS wc_code, 
	  0 as Schedule_Occupation_Id,    
	  CASE WHEN ((ft.description like '%GROSS%' OR ft.description LIKE '%WAGE%' OR ft.description like '%SALARY%' OR ft.description like '%ADVANCE%') AND (ft.Description not like '%PER DIEM%')) THEN SUM(bill.Amount) ELSE 0 END AS wc_amount_billed_on,  
	  CASE WHEN oh.Overhead_Type = 'WC' THEN SUM(bill.Amount) ELSE 0 END AS wc_amount, 
	  sloc.Country, '', ig.pay_date
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].[Pr_Invoice] inv (nolock) ON batch.invoice_id = inv.Invoice_Id
	                                        AND inv.is_deleted = 0
	  INNER JOIN [CapsPay].[Pr_Invoice_Group] ig (NOLOCK) on inv.Invoice_Group_Id = ig.Invoice_Group_Id
	                                        AND ig.is_deleted = 0
      INNER JOIN [CapsPay].[Pa_Batch_Billing] bill (Nolock) ON bill.batch_id = Batch.batch_id
                                                              AND bill.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [CapsPay].[cf_fee_type] ft (Nolock) ON bill.Fee_Type_Id = ft.Fee_Type_Id
                                                              AND bill.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [CapsPay].[Pr_Gl_Acct] gl (Nolock) ON gl.Glacct_Id = ft.glacct_Id
                                                              AND gl.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [CapsPay].[cc_overhead_type] oh (Nolock) ON ft.Overhead_Type_Id = oh.Overhead_Type_Id
                                                              AND oh.is_deleted = 0
                                                              AND Batch.is_deleted = 0
															  AND (oh.Overhead_Type = 'WC' OR ((ft.description like '%GROSS%' OR ft.description like '%WAGE%' OR ft.description like '%SALARY%' OR ft.description like '%ADVANCE%') AND (ft.Description not like '%PER DIEM%')))
      INNER JOIN [CapsPay].[Su_Location] sloc (Nolock) ON sloc.Location_Id = batch.Location_Id
                                                              AND sloc.is_deleted = 0
                                                              AND Batch.is_deleted = 0
	  group by  inv.invoice_num, sloc.Loc_State, -- ft.Fee_Type, 
	  sloc.country, oh.Overhead_Type,
	  ft.description, ig.pay_date;

      IF OBJECT_ID('tempdb..#tmp_batch_billing') IS NOT NULL
        DROP TABLE #tmp_batch_billing
	  select 0 AS timecard_header_id, inv.invoice_num, sloc.loc_state, 
	  -- ft.Fee_Type AS wc_code, 
	  CASE WHEN ((ft.description like '%GROSS%' OR ft.description like '%WAGE%' OR ft.description like '%SALARY%' OR ft.description like '%ADVANCE%') AND (ft.Description not like '%PER DIEM%')) THEN 'GROSS' ELSE 'WCADJ' END AS wc_code, 
	  0 as Schedule_Occupation_Id,    
	  CASE WHEN ((ft.description like '%GROSS%' OR ft.description LIKE '%WAGE%' OR ft.description like '%SALARY%' OR ft.description like '%ADVANCE%') AND (ft.Description not like '%PER DIEM%')) THEN SUM(bill.Amount) ELSE 0 END AS wc_amount_billed_on,  
	  CASE WHEN oh.Overhead_Type = 'WC' THEN SUM(bill.Amount) ELSE 0 END AS wc_amount, 
	  sloc.Country
	   into #tmp_batch_billing
      FROM       #tmpkeys (Nolock)
      INNER JOIN [CapsPay].Pa_Batch batch (Nolock) ON batch.invoice_id = #tmpkeys.invoice_id
                                            AND batch.is_deleted = 0
      INNER JOIN [CapsPay].[Pr_Invoice] inv (nolock) ON batch.invoice_id = inv.Invoice_Id
	                                        AND inv.is_deleted = 0
	  INNER JOIN [CapsPay].[Pr_Invoice_Group] ig (NOLOCK) on inv.Invoice_Group_Id = ig.Invoice_Group_Id
	                                        AND ig.is_deleted = 0
      INNER JOIN [CapsPay].[Pa_Batch_Billing] bill (Nolock) ON bill.batch_id = Batch.batch_id
                                                              AND bill.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [CapsPay].[cf_fee_type] ft (Nolock) ON bill.Fee_Type_Id = ft.Fee_Type_Id
                                                              AND bill.is_deleted = 0
                                                              AND Batch.is_deleted = 0
      INNER JOIN [CapsPay].[cc_overhead_type] oh (Nolock) ON ft.Overhead_Type_Id = oh.Overhead_Type_Id
                                                              AND oh.is_deleted = 0
                                                              AND Batch.is_deleted = 0
															  AND (oh.Overhead_Type = 'WC' OR (ft.description like '%GROSS%' OR ft.description like '%WAGE%' OR ft.description like '%SALARY%' OR ft.description like '%ADVANCE%'))
      INNER JOIN [CapsPay].[Su_Location] sloc (Nolock) ON sloc.Location_Id = batch.Location_Id
                                                              AND sloc.is_deleted = 0
                                                              AND Batch.is_deleted = 0
	  group by  inv.invoice_num, sloc.Loc_State, -- ft.Fee_Type, 
	  sloc.country, oh.Overhead_Type,
	  ft.description;


--      UPDATE #tmp_gross_lines SET occ_description = COALESCE(map.department, 'No Dept Match')
--	  FROM #tmp_gross_lines g
--	  JOIN [CapsPay].[Cf_Wc_Occ_Code_Department_Mapping] map
--	  ON g.occ_code = map.occ_code
--	  AND map.is_deleted = 0
						

	  insert into #tmp_agg_lines (timecard_header_id, invoice_num, work_state, occ_code, occ_description, pay_type, pay_type_description, schedule_occupation_id, wcomp_type_code, work_start_date, work_end_date, g_gross, union_id, sort_order, work_country, sub_wc_code)
	  select timecard_header_id, invoice_num, work_state, occ_code, occ_description, pay_type, pay_type_description, schedule_occupation_id, wcomp_type_code, min(work_start_date), max(work_end_date), sum(g_gross), union_id, sort_order, work_country, sub_wc_code
	  from #tmp_gross_lines
	  group by timecard_header_id, invoice_num, work_state, occ_code, occ_description, pay_type, pay_type_description, schedule_occupation_id, wcomp_type_code, union_id, sort_order, work_country,  sub_wc_code;


	  	  /*  handle sui / sdi / wc following resident state:  payroll associates */
		IF OBJECT_ID('tempdb..#tmp_missing_gross') IS NOT NULL
				DROP TABLE #tmp_missing_gross
		   
		   
		   create table #tmp_missing_gross (timecard_header_id bigint, invoice_num bigint, wc_work_state varchar(20), Wc_Code varchar(10), wc_schedule_occupation_id bigint,  wc_amount_billed_on decimal(18, 2), wc_amount decimal(18, 2), work_country VARCHAR(25), work_start_date DATE, work_end_date DATE, ssn VARCHAR(15), res_state VARCHAR(15), res_country VARCHAR(15), sub_wc_code VARCHAR(20));



		  insert into #tmp_missing_gross (timecard_header_id, invoice_num, wc_work_state, Wc_Code, wc_schedule_occupation_id,  wc_amount_billed_on, wc_amount, work_country, sub_wc_code)
		  SELECT wc.timecard_header_id, wc.invoice_num, wc.wc_work_state, wc.Wc_Code, wc.wc_schedule_occupation_id,  wc.wc_amount_billed_on, wc.wc_amount, wc.work_country, wc.sub_wc_code
		  from #tmp_wc_lines wc
		  left join #tmp_gross_lines gr
		  on wc.timecard_header_id = gr.timecard_header_id
		  and wc.invoice_num = gr.invoice_num
		  and wc.wc_work_state = gr.work_state
		  and wc.work_country = gr.work_country
		  and wc.wc_schedule_occupation_id = gr.schedule_occupation_id
		  where gr.timecard_header_id IS NULL
		  and isnull(wc.timecard_header_id, 0) != 0;
		  

		  insert into #tmp_missing_gross (timecard_header_id, invoice_num, wc_work_state, Wc_Code, wc_schedule_occupation_id,  wc_amount_billed_on, wc_amount, work_country, sub_wc_code) select timecard_header_id, invoice_num, wc_work_state, Wc_Code, wc_schedule_occupation_id,  wc_amount_billed_on, wc_amount, work_country, sub_wc_code from #tmp_wc_lines wc where wc.timecard_header_id = 0

		  UPDATE #tmp_missing_gross SET work_start_date = wc.work_date
		  FROM #tmp_missing_gross g
		  JOIN
		  (
		  SELECT g.timecard_header_id, MIN(wc.work_date) as work_date
		  FROM #tmp_missing_gross g join capspay.Tc_Timecard_Billing_Workers_Comp wc on g.timecard_header_id = wc.Timecard_Header_Id and wc.is_deleted = 0
		  WHERE wc.work_date is not null
		  GROUP BY g.timecard_header_id
		  ) wc
		  ON wc.timecard_header_id = g.timecard_header_id

		  UPDATE #tmp_missing_gross SET work_end_date = wc.work_date
		  FROM #tmp_missing_gross g
		  JOIN
		  (
		  SELECT g.timecard_header_id, MAX(wc.work_date) as work_date
		  FROM #tmp_missing_gross g join capspay.Tc_Timecard_Billing_Workers_Comp wc on g.timecard_header_id = wc.Timecard_Header_Id and wc.is_deleted = 0
		  WHERE wc.work_date is not null
		  GROUP BY g.timecard_header_id
		  ) wc
		  ON wc.timecard_header_id = g.timecard_header_id
		  
	  UPDATE #tmp_missing_gross 
	  SET #tmp_missing_gross.ssn = ps.ssn,
	  #tmp_missing_gross.res_state = CASE WHEN LEN(RTRIM(a.State)) = 0 THEN a.Country ELSE a.state END,
	  #tmp_missing_gross.res_country = ISNULL(a.Country, '')
	  FROM #tmp_missing_gross  t1
	  join capspay.tc_timecard_header tch
	  on t1.timecard_header_id = tch.Timecard_Header_Id
	  and tch.is_deleted = 0
	  join capspay.ps_pay_sheet ps
	  on tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
	  and ps.is_deleted = 0
	  join capspay.Eo_Eor_Employee_Address a
	  on ps.Eor_Employee_Address_Res_Id = a.Eor_Employee_Address_Id;


	  insert into #tmp_agg_lines (timecard_header_id, invoice_num, work_state, occ_code, occ_description, pay_type, pay_type_description, schedule_occupation_id, wcomp_type_code, work_start_date, work_end_date, g_gross, union_id, sort_order, work_country, ssn, res_state, res_country, sub_wc_code)
	  select g.timecard_header_id, invoice_num, wc_work_state, occ_code, ISNULL(hsco.Description, '') as occ_description, '' as pay_type, '' as pay_type_description, wc_schedule_occupation_id, wcomp_type_code, MIN(g.work_start_date) as min_work_start_date, MAX(g.work_end_date) as max_work_end_date, 0 as g_gross, isnull(uloc.Description, '') as sort_order, 
	  CONCAT(
					LEFT(CONCAT(ISNULL(eem.Last_Name, ''), SPACE(50)), 50),
					LEFT(CONCAT(ISNULL(eem.first_name, ''), SPACE(50)), 50),
					LEFT(CONCAT(ISNULL(eem.Middle_Initial, ''), SPACE(2)), 2),
					eem.ssn
					) as sort_order,
	  g.work_country,
	  g.ssn,
	  g.res_state,
	  g.res_country,
	  g.sub_wc_code
	  from #tmp_missing_gross g
	  left join capspay.Hg_Schedule_Occupation hsco
	  on g.wc_schedule_occupation_id = hsco.Schedule_Occupation_Id
	  and hsco.is_deleted = 0
	  left join capspay.hg_schedule sch
	  on hsco.Schedule_Id = sch.schedule_id
	  and sch.is_deleted = 0
	  left join capspay.Hg_Union_Contract ucon
	  on sch.Union_Contract_Id = ucon.Union_Contract_Id
	  and ucon.is_deleted = 0
	  left join capspay.Ax_Union_Local uloc
	  on ucon.Union_Local_Id = uloc.Union_Local_Id
	  and uloc.is_deleted = 0
	  left join capspay.tc_timecard_header tch
	  on g.timecard_header_id = tch.Timecard_Header_Id
	  and tch.is_deleted = 0
	  left join capspay.eo_eor_employee ee
	  on tch.Eor_Employee_Id = ee.Eor_Employee_Id
	  and ee.is_deleted = 0
	  left join capspay.eo_eor_employee_master eem
	  on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
	  and eem.is_deleted = 0
	  left join [capspay].su_location sloc
	  on sloc.location_id = tch.Location_Id
	  and sloc.is_deleted = 0
	  group by g.timecard_header_id, invoice_num, wc_work_state, hsco.occ_code, hsco.Description, wc_schedule_occupation_id, hsco.wcomp_type_code, uloc.Description, eem.Last_Name, eem.First_Name, eem.ssn, eem.Middle_Initial, g.work_country, g.ssn, g.res_state, g.res_country, g.sub_wc_code;


	  -- 2019-07-31 hack
--	  insert into #tmp_agg_lines (timecard_header_id, invoice_num, work_state, occ_code, occ_description, pay_type, pay_type_description, schedule_occupation_id, wcomp_type_code, work_start_date, work_end_date, g_gross, sort_order)
--	  select g.timecard_header_id, invoice_num, g.Loc_State, '', '', '' as pay_type, '' as pay_type_description, null, g.wc_code as wcomp_type_code, null as min_work_start_date, null as max_work_end_date, 0 as g_gross, g.wc_code as sort_order
--	  from #tmp_batch_billing g



	  UPDATE #tmp_agg_lines SET work_start_date = ig.pay_date FROM capspay.Pr_Invoice_Group ig JOIN capspay.Pr_Invoice inv on ig.Invoice_Group_Id = inv.Invoice_Group_Id and ig.is_deleted = 0 and inv.is_deleted = 0 join #tmp_agg_lines ag on inv.Invoice_num = ag.invoice_num and ag.work_start_date is null;
	  UPDATE #tmp_agg_lines SET work_end_date = ig.pay_date FROM capspay.Pr_Invoice_Group ig JOIN capspay.Pr_Invoice inv on ig.Invoice_Group_Id = inv.Invoice_Group_Id and ig.is_deleted = 0 and inv.is_deleted = 0 join #tmp_agg_lines ag on inv.Invoice_num = ag.invoice_num and ag.work_end_date is null;
  
     UPDATE #tmp_agg_lines set work_start_date = pay_date
	 FROM #tmp_agg_lines agg
	 join capspay.pr_invoice inv
	 on agg.invoice_num = inv.Invoice_Num
	 and inv.is_deleted = 0
	 and (agg.work_start_date is null)
	 join capspay.pr_invoice_group ig
	 on inv.Invoice_Group_Id = ig.Invoice_Group_Id
	 and ig.is_deleted = 0;

     UPDATE #tmp_agg_lines set work_end_date = pay_date
	 FROM #tmp_agg_lines agg
	 join capspay.pr_invoice inv
	 on agg.invoice_num = inv.Invoice_Num
	 and inv.is_deleted = 0
	 and (agg.work_end_date is null)
	 join capspay.pr_invoice_group ig
	 on inv.Invoice_Group_Id = ig.Invoice_Group_Id
	 and ig.is_deleted = 0;

	 -- 2019-08-16 review
	  UPDATE #tmp_agg_lines SET occ_description = 'No Dept Match';

      UPDATE #tmp_agg_lines SET occ_description = map.Description
	  FROM #tmp_agg_lines g
	  JOIN [CapsPay].[Cf_Wc_Occ_Code_Department_Mapping] map
	  ON g.occ_code = map.occ_code
	  AND map.is_deleted = 0;

      IF OBJECT_ID('tempdb..#wc_out') IS NOT NULL
        DROP TABLE #wc_out

	  create table #wc_out ([Row Number] bigint identity (1,1), [recordType] CHAR(1) DEFAULT ('D'), -- [Database Group] varchar(100) DEFAULT ('United States'),
	  [Database ID] varchar(100), -- [Currency] varchar(100) default 'USD', 
	  [Payroll Database Year] varchar(100) default '',
	  [Date Posted to AR] VARCHAR(10), [PayrollCoCode]  varchar(100), 
	  [PayrollCoName] varchar(100) DEFAULT '',
	  [ProductionCoNumber]  varchar(100), 
	  [ProductionCoName]  varchar(100),
	  [ProjectNumber] varchar(100), 
	  [ProjectName] varchar(100) default (''),
	  [ProjectTitle] varchar(100) default (''),
	  [MasterProject] varchar(100) DEFAULT '', [CustomerNumber]  varchar(100), [CollapseY/Nindicator]  varchar(20) DEFAULT 'Y',	[ProducerNumber] INT,
	  [ProducerName]  varchar(100),	[MajorClientNumber]	INT, [MajorClientName]  varchar(100),	[ClientGroupCode]  varchar(100) DEFAULT '',
	  [ProductionCategory] varchar(100),	[SSN]  varchar(20),	[EmployeeName]  varchar(100),	[TimeCardNumber]  BIGINT,	[InvoiceNumber]	BIGINT,
	  [DateOfBirth]	VARCHAR(10), [WeekEndingDate] varchar(100),	[DatesWorked]  varchar(1000),[WorkCountry]  varchar(100) DEFAULT 'US',	[WorkState]  varchar(100),	
	  [HireState]  varchar(100) DEFAULT (''),	[PayCode]  varchar(100),	[Type]  varchar(100) DEFAULT 'N',	[UnionID]  varchar(100),	[WorkersCompCode]  varchar(100),
	  [ReportingCode]  varchar(100)  default (''),	[OccupationCode]  varchar(100),	[Department]  varchar(100),
	  [PaymentType]  varchar(100),	[Gross Wages All] DECIMAL(18, 2) DEFAULT (0),	[Subject Wages]	DECIMAL (18, 2) DEFAULT (0), 
	  [Workers Comp Billed] DECIMAL(18, 2) DEFAULT (0),	[Workers Comp COS] DECIMAL(18, 2) DEFAULT (0),
	  [Workers Comp Profit]	 DECIMAL(18, 2) DEFAULT (0), [Subcontractor Earnings] DECIMAL(18, 2) DEFAULT (0), schedule_occupation_id BIGINT, tc_row_id INT CONSTRAINT DF_tc_row_id DEFAULT (0),
	  [HireCountry] VARCHAR(100), [wc_cost_rate] DECIMAL(16,6),
	  [Is_Force_Sui_On_Res] BIT,
	  [resident_state] VARCHAR(100),
	  [resident_country] VARCHAR(100),
	  [res_state_override] VARCHAR(100),
	  [sui_state_override] VARCHAR(100),
	  [sub_wc_code] VARCHAR(20),
	  [o_HireState] VARCHAR(100),
	  [o_HireCountry] VARCHAR(100),
	  [o_WorkState] VARCHAR(100),
	  [o_WorkCountry] VARCHAR(100),
	  [Work_Start_Date] DATE,
	  [Work_End_Date] DATE
	  );

	  create index tmp_idx_timecardnumber_invoicenumber on #wc_out ([TimeCardNumber], [InvoiceNumber]);

	  UPDATE #tmp_gross_lines SET occ_description = 'No Dept Match';

	  --UPDATE #tmp_gross_lines SET occ_description = map.department 
	  --FROM #tmp_gross_lines g
	  --JOIN [CapsPay].[Cf_Wc_Occ_Code_Department_Mapping] map
	  --ON g.occ_code = map.occ_code
	  --AND map.is_deleted = 0;

	  insert into #wc_out (TimeCardNumber, InvoiceNumber, WorkState, OccupationCode, Department, PayCode, PaymentType,  WorkersCompCode, schedule_occupation_id, UnionID, [Gross Wages All], WorkCountry, sub_wc_code)
	  select timecard_header_id, invoice_num, work_state, occ_code, occ_description, pay_type, pay_type_description, wcomp_type_code, schedule_occupation_id, union_id, g_gross, work_country, sub_wc_code
	  from #tmp_agg_lines
	  order by invoice_num, sort_order, work_state, timecard_header_id, occ_code, schedule_occupation_id;
	  -- 0000000001
	  update #wc_out
	  set --[Database Group] = 'United States',
	  [Database ID] = left(eor.corp_code, 100),
	  [Date Posted to AR] = FORMAT(ig.Pay_Date, 'MM/dd/yyyy'),
	  [PayrollCoCode] = left(eor.Corp_Code, 100),
	  [PayrollCoName] = left(eor.Dba_Name, 100),
	  [ProductionCoNumber] = left(right(CONCAT('00000000000000000000', CASE WHEN (cli.cc_prodco) BETWEEN 1000 AND 9999 THEN '1' END, CONVERT(VARCHAR(20), cli.cc_prodco)), 5), 100),
	  [ProductionCoName] = left(REPLACE(cli.Client_Name, '|', ''), 100),
	  [ProjectNumber] = left(right(CONCAT('00000000000000000000', CONVERT(VARCHAR(20), proj.CC_Project)), 5), 100),
	  [ProjectName] = left(REPLACE(proj.Proj_Name, '|', ''), 100),
	  [ProjectTitle] = left(REPLACE(proj.Proj_Name, '|', ''), 100),
	  [MasterProject] = '',
	  [CustomerNumber] = left(CONCAT(right(CONCAT('00000000000000000000', CASE WHEN (cli.cc_prodco) BETWEEN 1000 AND 9999 THEN '1' END, CONVERT(VARCHAR(20), cli.cc_prodco)), 5), '00000'), 100),
	  [Payroll Database Year]= CONVERT(CHAR(4), YEAR(ig.pay_date)),
	  [Is_Force_Sui_On_Res] = eor.Is_Force_Sui_On_Res
	  from #wc_out w
	  JOIN capspay.pr_invoice inv
	  on w.InvoiceNumber = inv.Invoice_Num
	  and inv.is_deleted = 0
	  join capspay.pa_batch ba
	  on ba.Invoice_Id = inv.Invoice_Id
	  and ba.is_deleted = 0
	  join capspay.pr_invoice_group ig
	  on inv.Invoice_Group_Id = ig.Invoice_Group_Id
	  and ig.is_deleted = 0
	  join capspay.cl_project proj
	  on proj.project_id = ba.Project_Id
	  and proj.is_deleted = 0
	  join capspay.cl_client cli
	  on proj.client_id = cli.client_id
	  and cli.is_deleted = 0
	  join capspay.aa_eor eor
	  on cli.eor_id = eor.eor_id
	  and eor.is_deleted = 0;

/* hacks */
	  update #wc_out
	  set [ProjectNumber] = left(right(CONCAT('00000000000000000000', CONVERT(VARCHAR(20), proj.CC_Project)), 5), 100),
	  [ProjectName] = left(REPLACE(proj.Proj_Name, '|', ''), 100),
	  [ProjectTitle] = left(REPLACE(proj.Proj_Name, '|', ''), 100)
	  from #wc_out w
	  JOIN #project_max proj
	  on w.InvoiceNumber = proj.Invoice_Num

  	  update #wc_out set projectnumber = '0000000001' where projectnumber is null; 
	  update #wc_out set projectname = '' where projectname is null;
	  update #wc_out set projecttitle = '' where projecttitle is null;


  	 UPDATE #wc_out
	 SET resident_state = a.State,
	 resident_country = a.Country
	 FROM #wc_out l
	 JOIN  capspay.tc_timecard_header tch
	 on l.timecardnumber = tch.Timecard_Header_Id
	 and tch.is_deleted = 0
	 JOIN [CapsPay].[Eo_Eor_Employee_Address] a
	 on a.Eor_Employee_Id = tch.Eor_Employee_Id
	 and a.is_deleted = 0
	 and a.Is_Latest = 1
	 and a.Addr_Type = 'P'

  	 /*UPDATE #wc_out
	 SET sui_state_override = a.State
	 FROM #wc_out l
	 JOIN  capspay.tc_timecard_header tch
	 on l.timecardnumber = tch.Timecard_Header_Id
	 and tch.is_deleted = 0
	 JOIN [CapsPay].[Eo_Eor_Employee_Address] a
	 on a.Eor_Employee_Id = tch.Eor_Employee_Id
	 and a.is_deleted = 0
	 and a.Is_Latest = 1
	 and a.Addr_Type = 'P'
	 */

	 UPDATE #wc_out
	 SET res_state_override = LEFT(w4.Res_state, 100)
	 FROM #wc_out l
	 JOIN  capspay.tc_timecard_header tch
	 on l.timecardnumber = tch.Timecard_Header_Id
	 and tch.is_deleted = 0
	 JOIN [CapsPay].[Eo_Eor_Employee_W4_Fed] w4
	 on w4.Eor_Employee_Id = tch.Eor_Employee_Id
	 and w4.is_deleted = 0
	 and w4.Is_Latest = 1
	 and w4.Is_Sui_Res_State = 1;

	 UPDATE #wc_out
	 SET sui_state_override = LEFT(w4.sui_state, 100)
	 FROM #wc_out l
	 JOIN  capspay.tc_timecard_header tch
	 on l.TimeCardNumber = tch.Timecard_Header_Id
	 and tch.is_deleted = 0
	 JOIN [CapsPay].[Eo_Eor_Employee_W4_Fed] w4
	 on w4.Eor_Employee_Id = tch.Eor_Employee_Id
	 and w4.is_deleted = 0
	 and w4.Is_Latest = 1
	 and w4.Is_Specify_Sui_State = 1;

	  update #wc_out
	  set [EmployeeName] = LEFT(concat(LTRIM(RTRIM(eem.last_name)), ', ', LTRIM(RTRIM(eem.first_name)), ' ', LTRIM(RTRIM(ISNULL(eem.middle_initial, '')))), 90),
	  [SSN] = LEFT(concat(substring(eem.SSN, 1, 3), '-', substring(eem.SSN, 4, 2), '-', substring(eem.SSN, 6, 4)), 20),
	  [DateOfBirth] = FORMAT(eem.Birth_Date, 'MM/dd/yyyy')
	  from #wc_out w
	  join capspay.tc_timecard_header tch
	  on w.TimeCardNumber = tch.Timecard_Header_Id
	  and tch.is_deleted = 0
--	  and w.TimeCardNumber != 0
	  join capspay.pa_batch ba
	  on tch.Batch_Id = ba.batch_id
	  and ba.is_deleted = 0
	  join capspay.Eo_Eor_Employee ee
	  on ee.Eor_Employee_Id = tch.Eor_Employee_Id
	  and ee.is_deleted = 0
	  join capspay.Eo_Eor_Employee_Master eem
	  on ee.Eor_Employee_Master_Id = eem.Eor_Employee_Master_Id
	  and eem.is_deleted = 0
	  join capspay.pr_invoice inv
	  on ba.invoice_id = inv.invoice_id
	  and inv.is_deleted = 0
	  join capspay.pr_invoice_group ig
	  on inv.Invoice_Group_Id = ig.Invoice_Group_Id
	  and ig.is_deleted = 0
	  join capspay.cl_project proj
	  on proj.project_id = ba.Project_Id
	  and proj.is_deleted = 0
	  join capspay.cl_client cli
	  on proj.client_id = cli.client_id
	  and cli.is_deleted = 0
	  join capspay.aa_eor eor
	  on cli.eor_id = eor.eor_id
	  and eor.is_deleted = 0;

	  update #wc_out
	  set 
	  [ProducerNumber] = COALESCE(tca.Producer_Number, ''),
	  [ProducerName] = LEFT(ISNULL(COALESCE(tca.Producer_Name, ''), ''), 90),
	  [MajorClientNumber] = COALESCE(tca.Major_Client_Number, ''),
	  [MajorClientName] = LEFT(ISNULL(COALESCE(tca.Major_Client_Name, ''), ''), 90),
	  [ClientGroupCode] = '',
	  [ProductionCategory] = COALESCE(pl.profile_class, '')
	  from #wc_out w
 	  join capspay.pr_invoice inv
	  on w.InvoiceNumber=inv.Invoice_Num
	  and inv.is_deleted = 0
	  join capspay.pa_batch ba
	  on ba.invoice_id = inv.invoice_id
	  and ba.is_deleted = 0
	  join capspay.pr_invoice_group ig
	  on inv.Invoice_Group_Id = ig.Invoice_Group_Id
	  and ig.is_deleted = 0
	  join capspay.cl_project proj
	  on proj.project_id = ba.Project_Id
	  and proj.is_deleted = 0
	  join capspay.cl_client cli
	  on proj.client_id = cli.client_id
	  and cli.is_deleted = 0
	  join #Product_Line pl
	  on cli.Product_Line_Id = pl.Product_Line_Id
	  and pl.is_deleted = 0
	  left join capspay.Aa_Tca_Hierarchy tca
	  on tca.cc_prodco = cli.CC_ProdCo



/* begin work dates */
      IF OBJECT_ID('tempdb..#tmp_timecard_gross_emp_work_dates') IS NOT NULL
        DROP TABLE #tmp_timecard_gross_emp_work_dates

      SELECT timecard_header_id,
             MIN(work_start_date) AS min_work_date,
             MAX(work_end_date) AS max_work_date,
             ROW_NUMBER()
               OVER(
                 ORDER BY timecard_header_id) AS rownum
      INTO   #tmp_timecard_gross_emp_work_dates
      FROM   #tmp_agg_lines
	  group by timecard_header_id
	
      IF OBJECT_ID('tempdb..#generic_gross_dates_stuff') IS NOT NULL
        DROP TABLE #generic_gross_dates_stuff
      CREATE TABLE #generic_gross_dates_stuff
        (
           timecard_header_id    BIGINT,
           work_start_date DATE,
           dt              INT,
           dm              INT,
           dy              INT
        )
		
	  DECLARE @v_timecards bigint, @J bigint, @v_min_work_date date, @v_max_work_date date, @V_Date_Diff INT, @I bigint
      SET @V_timecards =(SELECT COUNT(*)
                         FROM   #tmp_timecard_gross_emp_work_dates)

      WHILE @J <= @V_timecards
        BEGIN
            SELECT @V_Min_Work_Date = min_work_date,
                   @V_Max_Work_Date = max_work_date
            FROM   #tmp_timecard_gross_emp_work_dates
            WHERE  rownum = @J

            SET @V_Date_Diff= DATEDIFF(DAY, @V_Min_Work_Date, @V_Max_Work_Date)

            WHILE @I <= @V_Date_Diff
              BEGIN
                  INSERT INTO #generic_gross_dates_stuff
                  SELECT DISTINCT
                         timecard_header_id,
                         DATEADD(DAY, @I, @V_Min_Work_Date),
                         DATENAME(DAY, DATEADD(DAY, @I, @V_Min_Work_Date)) AS dt,
                         MONTH(DATEADD(DAY, @I, @V_Min_Work_Date)) AS dm,
                         YEAR(DATEADD(DAY, @I, @V_Min_Work_Date)) AS dy
                  FROM   #tmp_timecard_gross_emp_work_dates
                  WHERE  rownum = @J

                  SET @I=@I + 1
              END

            SET @I=0
            SET @J=@J + 1
        END

      IF OBJECT_ID('tempdb..#generic_dates_stuff') IS NOT NULL
        DROP TABLE #generic_dates_stuff

      SELECT DISTINCT
             *
      INTO   #generic_dates_stuff
      FROM   #generic_gross_dates_stuff


      IF OBJECT_ID('tempdb..#generic_dates_stuff2') IS NOT NULL
        DROP TABLE #generic_dates_stuff2

      SELECT DISTINCT
             t2.timecard_header_id,
             DENSE_RANK()
               OVER(
                 ORDER BY dy, dm) AS rk,
             dy,
             CONCAT(' ', dm, '/', STUFF((SELECT CONCAT(', ', dt)
                                         FROM   #generic_dates_stuff AS t1
                                         WHERE  t1.timecard_header_id = t2.timecard_header_id
                                                AND t1.dm = t2.dm
                                                AND t1.dy = t2.dy
                                         GROUP  BY
                                          dt
                                         ORDER  BY
                                          CONVERT(INT, dt)
                                         FOR XML PATH('')), 1, 1, '')) AS returnval
      INTO   #generic_dates_stuff2
      FROM   #generic_dates_stuff AS t2



      IF OBJECT_ID('tempdb..#generic_dates_stuff3') IS NOT NULL
        DROP TABLE #generic_dates_stuff3

      SELECT DISTINCT
             timecard_header_id,
             DENSE_RANK()
               OVER(
                 ORDER BY dy) AS rk,
             CONCAT(STUFF((SELECT CONCAT(',', t1.returnval)
                           FROM   #generic_dates_stuff2 t1
                           WHERE  t1.timecard_header_id = t2.timecard_header_id
                                  AND t1.dy = t2.dy
                           ORDER  BY
                            rk
                           FOR XML PATH('')), 1, 1, ''), '/', dy) AS returnval
      INTO   #generic_dates_stuff3
      FROM   #generic_dates_stuff2 t2

      IF OBJECT_ID('tempdb..#generic_dates_stuff4') IS NOT NULL
        DROP TABLE #generic_dates_stuff4

      SELECT DISTINCT
             t2.timecard_header_id,
             STUFF((SELECT CONCAT(',', t1.returnval)
                    FROM   #generic_dates_stuff3 t1
                    WHERE  t1.timecard_header_id = t2.timecard_header_id
                    ORDER  BY
                     rk
                    FOR XML PATH('')), 1, 1, '') AS returnval
      INTO   #generic_dates_stuff4
      FROM   #generic_dates_stuff3 t2


	  
	  update #wc_out
	  set #wc_out.[DatesWorked] = t.work_range
	  from #wc_out
	  join
	  (
	  select 
	  timecard_header_id, 
	  work_range = CONCAT(FORMAT(MIN(wd.min_work_date), 'MM/dd/yyyy'), '-', FORMAT(MAX(wd.max_work_date), 'MM/dd/yyyy'))
	  from #tmp_timecard_gross_emp_work_dates wd
	  group by timecard_header_id
	  ) t
	  on #wc_out.TimeCardNumber = t.timecard_header_id;

/* fix me */	  
	  update #wc_out
	  set #wc_out.tc_row_id = new_id.new_id
	  FROM
	  #wc_out
	  join
	  (
		  select #wc_out.[Row Number], ROW_NUMBER() OVER (partition by ssn, TimecardNumber, WorkState, Schedule_Occupation_Id order by [row number] asc) as new_id
			FROM #wc_out
	  ) new_id
	  on #wc_out.[Row Number] = new_id.[Row Number]


      IF OBJECT_ID('tempdb..#tmp_work_end_dates') IS NOT NULL
        DROP TABLE #tmp_work_end_dates
	  select invoice_num, MAX(work_start_date) max_work_start, MAX(work_end_date) max_work_end, CONVERT(date, null) as week_ending_date INTO #tmp_work_end_dates from #tmp_agg_lines group by invoice_num
	  update #tmp_work_end_dates set week_ending_date = case when max_work_start > max_work_end then max_work_start else max_work_end end;
	  update #tmp_work_end_dates set week_ending_date = dateadd(day,  (7 - datepart(WEEKDAY, week_ending_date)), week_ending_date)  from #tmp_work_end_dates


	  update #wc_out set WeekEndingDate = FORMAT(#tmp_work_end_dates.week_ending_date, 'MM/dd/yyyy') from #wc_out join #tmp_work_end_dates on #wc_out.InvoiceNumber = #tmp_work_end_dates.invoice_num
	  



	  update #wc_out
	  set #wc_out.ReportingCode = wc.wc_code,
	  #wc_out.[Subject Wages] = 0,
	  #wc_out.[Workers Comp Billed] = 0
	  from #wc_out
	  join
	  (	  
	  select timecard_header_id, invoice_num, wc_work_state, max(wc_code) wc_code, wc_schedule_occupation_id, sum(wc_amount_billed_on) wc_amount_billed_on, sum(wc_amount) wc_amount from #tmp_wc_lines
	  group by timecard_header_id, invoice_num, wc_work_state, wc_schedule_occupation_id
	  ) wc
	  on #wc_out.TimeCardNumber = wc.timecard_header_id
	  and #wc_out.WorkState = wc.wc_work_state
	  and #wc_out.schedule_occupation_id = wc.wc_schedule_occupation_id

	  update #wc_out
	  set 
	  #wc_out.[Subject Wages] = wc.wc_amount_billed_on,
	  #wc_out.[Workers Comp Billed] = wc.wc_amount
	  from #wc_out
	  join
	  (	  
	  select timecard_header_id, invoice_num, wc_work_state, max(wc_code) wc_code, wc_schedule_occupation_id, sum(wc_amount_billed_on) wc_amount_billed_on, sum(wc_amount) wc_amount from #tmp_wc_lines
	  group by timecard_header_id, invoice_num, wc_work_state, wc_schedule_occupation_id
	  ) wc
	  on #wc_out.TimeCardNumber = wc.timecard_header_id
	  and #wc_out.WorkState = wc.wc_work_state
	  and #wc_out.schedule_occupation_id = wc.wc_schedule_occupation_id
	  and #wc_out.tc_row_id = 1
	  
	  /* default the hire state to the work location in the timecard header */

	  update #wc_out
	  set HireState = #wc_out.WorkState,
	  HireCountry = #wc_out.WorkCountry
	  WHERE WorkState IS NOT NULL;


	  update #wc_out
	  set HireState = CASE WHEN LEN(RTRIM(ISNULL(sloctc.loc_state, ''))) = 0 THEN sloctc.Country ELSE sloctc.Loc_State END,
	  HireCountry = CASE WHEN LEN(RTRIM(ISNULL(sloctc.country, ''))) = 0 THEN 'US' ELSE sloctc.Country END
	  from #wc_out
	  join capspay.pr_invoice inv
	  on #wc_out.InvoiceNumber = inv.Invoice_Num
	  and inv.is_deleted = 0
	  and isnull(#wc_out.HireState, '') = ''
	  join capspay.pa_batch ba
	  on inv.invoice_id = ba.Invoice_Id
	  and ba.is_deleted = 0
	  join capspay.Su_Location sloctc
	  on ba.Location_Id = sloctc.Location_Id
	  and sloctc.is_deleted = 0


	  /* payroll associates: set hire state to permanent resident location */
	  update #wc_out
	  set HireState = CASE WHEN LEN(RTRIM(ISNULL(ea.State, ''))) = 0 THEN ea.Country ELSE ea.State END,
	  HireCountry = CASE WHEN LEN(RTRIM(ISNULL(ea.Country, ''))) = 0 THEN 'US' ELSE ea.Country END
	  FROM #wc_out wc
	  JOIN capspay.tc_timecard_header tch
	  on wc.TimeCardNumber = tch.Timecard_Header_Id
	  and tch.is_deleted = 0
	  JOIN capspay.eo_eor_employee ee
	  on tch.Eor_Employee_Id = ee.Eor_Employee_Id
	  and ee.is_deleted = 0
	  join capspay.aa_eor eor
	  on ee.eor_id = eor.eor_id
	  and eor.is_deleted = 0
--	  and eor.Corp_Code = 'PAI'
	  AND eor.[Is_Force_Sui_On_Res] = 1
	  join capspay.Eo_Eor_Employee_Address ea
	  on ee.Eor_Employee_Id = ea.Eor_Employee_Id
	  and ea.is_deleted = 0
	  and ea.Is_Latest = 1
	  and ea.Addr_Type = 'P';


	  
	  /* payroll associates: set hire state to permanent resident location */
	  update #wc_out
	  set HireState = ISNULL(ea.State, ''),
	  HireCountry = CASE WHEN LEN(RTRIM(ISNULL(ea.Country, ''))) = 0 THEN 'US' ELSE ea.Country END
	  FROM #wc_out wc
	  JOIN capspay.tc_timecard_header tch
	  on wc.TimeCardNumber = tch.Timecard_Header_Id
	  and tch.is_deleted = 0
	  JOIN capspay.eo_eor_employee ee
	  on tch.Eor_Employee_Id = ee.Eor_Employee_Id
	  and ee.is_deleted = 0
	  join capspay.aa_eor eor
	  on ee.eor_id = eor.eor_id
	  and eor.is_deleted = 0
--	  and eor.Corp_Code = 'PAI'
	  AND eor.[Is_Force_Sui_On_Res] = 1
	  join capspay.Eo_Eor_Employee_Address ea
	  on ee.Eor_Employee_Id = ea.Eor_Employee_Id
	  and ea.is_deleted = 0
	  and ea.Is_Latest = 1
	  and ea.Addr_Type = 'P';


	  update #wc_out
	  SET o_HireState = HireState, o_HireCountry = HireCountry, o_WorkState = WorkState, o_WorkCountry = WorkCountry;

	  update #wc_out
	  set HireState = '', WorkState = '', HireCountry = WorkCountry
	  FROM #wc_out wc
	  JOIN capspay.tc_timecard_header tch
	  on wc.TimeCardNumber = tch.Timecard_Header_Id
	  and tch.is_deleted = 0
	  JOIN capspay.eo_eor_employee ee
	  on tch.Eor_Employee_Id = ee.Eor_Employee_Id
	  and ee.is_deleted = 0
	  join capspay.aa_eor eor
	  on ee.eor_id = eor.eor_id
	  and eor.is_deleted = 0
	  AND eor.[Is_Force_Sui_On_Res] = 1
	  AND wc.resident_country = 'US'
	  AND wc.WorkCountry NOT IN ('US', 'CA');

	  /* Final Hacks - C&C missing hire country hack */
	  update #wc_out
	  set HireState = CASE WHEN ea.country = 'CA' THEN ea.state ELSE '' END, WorkState =  CASE WHEN ea.country = 'CA' THEN ea.state ELSE '' END, WorkCountry = EA.Country
	  FROM #wc_out wc
	  JOIN capspay.tc_timecard_header tch
	  on wc.TimeCardNumber = tch.Timecard_Header_Id
	  and tch.is_deleted = 0
	  JOIN capspay.eo_eor_employee ee
	  on tch.Eor_Employee_Id = ee.Eor_Employee_Id
	  and ee.is_deleted = 0
	  join capspay.aa_eor eor
	  on ee.eor_id = eor.eor_id
	  and eor.is_deleted = 0
	  AND eor.[Is_Force_Sui_On_Res] = 1
	  join capspay.Eo_Eor_Employee_Address ea
	  on ee.Eor_Employee_Id = ea.Eor_Employee_Id
	  and ea.is_deleted = 0
	  and ea.Is_Latest = 1
	  and ea.Addr_Type = 'P'
	  AND ea.Country NOT IN ('US')
	  AND wc.WorkCountry IN ('US')
	  


  	  update #wc_out
	  set HireState = sui_state_override, HireCountry = 'US'
	  FROM #wc_out wc
	  JOIN capspay.tc_timecard_header tch
	  on wc.TimeCardNumber = tch.Timecard_Header_Id
	  and tch.is_deleted = 0
	  JOIN capspay.eo_eor_employee ee
	  on tch.Eor_Employee_Id = ee.Eor_Employee_Id
	  and ee.is_deleted = 0
	  join capspay.aa_eor eor
	  on ee.eor_id = eor.eor_id
	  and eor.is_deleted = 0
	  AND eor.[Is_Force_Sui_On_Res] = 1
	  AND LEN(RTRIM(ISNULL(sui_state_override, ''))) > 0


      IF OBJECT_ID('tempdb..#subject_wages') IS NOT NULL
        DROP TABLE #subject_wages
 	  select [TimeCardNumber], SUM(ISNULL([subject wages], 0)) subject_wages INTO #subject_wages from #wc_out group by [TimeCardNumber];

	  -- begin hacks
	  update #wc_out set ReportingCode = 'WCADJ' WHERE ReportingCode = 'GROSS' and TimeCardNumber=0;
	  update #wc_out set WorkersCompCode = 'WCADJ' where WorkersCompCode = '' and TimeCardNumber = 0;

	  
	  update #wc_out
	  set #wc_out.[Workers Comp Billed] = amt.amount
	  FROM #wc_out
	  JOIN
	  (SELECT SUM(#tmp_batch_billing.wc_amount) AS amount, #tmp_batch_billing.invoice_num, #tmp_batch_billing.timecard_header_id
	  from #wc_out
	  join #tmp_batch_billing
	  on #wc_out.InvoiceNumber = #tmp_batch_billing.Invoice_Num
	  AND #tmp_batch_billing.wc_amount != 0
	  and #tmp_batch_billing.wc_code = 'WCADJ'
	  and #wc_out.TimeCardNumber = #tmp_batch_billing.timecard_header_id
	  GROUP BY #tmp_batch_billing.invoice_num, #tmp_batch_billing.timecard_header_id
	  ) amt
	  ON #wc_out.InvoiceNumber = amt.invoice_num
	  and #wc_out.TimeCardNumber = amt.timecard_header_id

	  update #wc_out
	  set #wc_out.[Subject Wages] = amt.wc_amount_billed_on,
	   #wc_out.[Gross Wages All]  = amt.wc_amount_billed_on
	   from #wc_out
	   join
	   (
	   select SUM(#tmp_batch_billing.wc_amount_billed_on) as wc_amount_billed_on, #tmp_batch_billing.invoice_num, #tmp_batch_billing.timecard_header_id
	  from #wc_out
	  join #tmp_batch_billing
	  on #wc_out.InvoiceNumber = #tmp_batch_billing.Invoice_Num
	  AND #tmp_batch_billing.wc_amount_billed_on != 0
	  AND #tmp_batch_billing.wc_code IN ('GROSS', 'WAGE')
	  and #wc_out.TimeCardNumber = #tmp_batch_billing.timecard_header_id
	  GROUP by #tmp_batch_billing.invoice_num, #tmp_batch_billing.timecard_header_id
	  ) amt
	  on #wc_out.InvoiceNumber = amt.invoice_num
	  AND #wc_out.TimeCardNumber = amt.timecard_header_id


	  -- update #wc_out set Department = 'CAPS OTHER' WHERE ReportingCode LIKE '%WCADJ%' AND (Department = 'No Dept Match' or len(rtrim(isnull(Department, ''))) = 0);
	  update #wc_out set Department = 'CAPS OTHER' WHERE (Department = 'No Dept Match' or len(rtrim(isnull(Department, ''))) = 0);

	-- Washington State WA II hacks, replace hours with gross wages
      IF OBJECT_ID('tempdb..#wa_state_wages') IS NOT NULL
        DROP TABLE #wa_state_wages

	  CREATE TABLE #wa_state_wages (timecardnumber BIGINT, schedule_occupation_id BIGINT, WorkState VARCHAR(100), gross_wages DECIMAL(18, 2));

	  INSERT INTO #wa_state_wages(timecardnumber, schedule_occupation_id, WorkState, gross_wages)
	  SELECT
		timecardnumber, schedule_occupation_id, WorkState, SUM([Gross Wages All]) AS gross_wages
	  FROM #wc_out 
	  WHERE WorkState = 'WA'
	  GROUP BY timecardnumber, schedule_occupation_id, WorkState;

	  UPDATE w
		SET w.[Subject Wages] = CASE WHEN tc_row_id = 1 THEN wa.gross_wages ELSE 0 END
	  FROM #wc_out w
	  JOIN #wa_state_wages wa
	  ON w.TimeCardNumber = wa.timecardnumber
	  AND w.schedule_occupation_id = wa.schedule_occupation_id
	  AND w.WorkState = wa.WorkState;

	  UPDATE #wc_out
	  set [Subject Wages] = 0
	  from #wc_out
	  WHERE WorkState = 'WA' AND WorkCountry = 'US' AND [Workers Comp Billed] = 0;


	  -- end hacks


      IF OBJECT_ID('tempdb..#wc_costs') IS NOT NULL
        DROP TABLE #wc_costs


	  CREATE TABLE #wc_costs ([Row Number] BIGINT,  wc_cost DECIMAL(18, 2), [Workers Comp Billed] DECIMAL(18, 2), wc_profit DECIMAL(18, 2), wc_cost_rate DECIMAL(16, 6), wc_state varchar(100), wc_country varchar(100));


	  INSERT INTO #wc_costs ([Row Number],  wc_cost, [Workers Comp Billed], wc_profit, wc_cost_rate, wc_state, wc_country)
	  select w.[Row Number], 
		w.[Subject Wages] * 
		(
		CONVERT(DECIMAL(16, 6),
		CASE WHEN MONTH(w.[Date Posted to AR]) =  1 THEN c.month_1 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  2 THEN c.month_2 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  3 THEN c.month_3 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  4 THEN c.month_4 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  5 THEN c.month_5 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  6 THEN c.month_6 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  7 THEN c.month_7 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  8 THEN c.month_8 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  9 THEN c.month_9 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 10 THEN c.month_10 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 11 THEN c.month_11 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 12 THEN c.month_12 ELSE 0 END  
		)
		/ 100.0) as wc_cost, 
		w.[Workers Comp Billed], 
		CONVERT(decimal(18, 6), 0) as wc_profit,
		CONVERT(DECIMAL(16, 6),
		CASE WHEN MONTH(w.[Date Posted to AR]) =  1 THEN c.month_1 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  2 THEN c.month_2 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  3 THEN c.month_3 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  4 THEN c.month_4 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  5 THEN c.month_5 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  6 THEN c.month_6 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  7 THEN c.month_7 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  8 THEN c.month_8 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  9 THEN c.month_9 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 10 THEN c.month_10 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 11 THEN c.month_11 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 12 THEN c.month_12 ELSE 0 END  
		)
		as wc_cost_rate,
		c.state,
		c.country
	  from #wc_out w 
	  JOIN CapsPay.Cf_Wc_Cost c
	  on c.country = 'US'
	  AND c.state = w.HireState
	  AND year(w.[Date Posted to AR]) = c.year
	  JOIN capspay.aa_eor eor
	  on w.PayrollCoCode = eor.Corp_Code
	  and eor.is_deleted = 0
	  and eor.Is_Force_Sui_On_Res = 1;


	  INSERT INTO #wc_costs ([Row Number],  wc_cost, [Workers Comp Billed], wc_profit, wc_cost_rate, wc_state, wc_country)
	  select w.[Row Number], 
		w.[Subject Wages] * 
		(
		CONVERT(DECIMAL(16, 6),
		CASE WHEN MONTH(w.[Date Posted to AR]) =  1 THEN c.month_1 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  2 THEN c.month_2 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  3 THEN c.month_3 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  4 THEN c.month_4 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  5 THEN c.month_5 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  6 THEN c.month_6 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  7 THEN c.month_7 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  8 THEN c.month_8 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  9 THEN c.month_9 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 10 THEN c.month_10 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 11 THEN c.month_11 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 12 THEN c.month_12 ELSE 0 END  
		)
		/ 100.0) as wc_cost, 
		w.[Workers Comp Billed], 
		CONVERT(decimal(18, 6), 0) as wc_profit,
		CONVERT(DECIMAL(16, 6),
		CASE WHEN MONTH(w.[Date Posted to AR]) =  1 THEN c.month_1 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  2 THEN c.month_2 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  3 THEN c.month_3 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  4 THEN c.month_4 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  5 THEN c.month_5 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  6 THEN c.month_6 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  7 THEN c.month_7 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  8 THEN c.month_8 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  9 THEN c.month_9 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 10 THEN c.month_10 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 11 THEN c.month_11 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 12 THEN c.month_12 ELSE 0 END  
		)
		as wc_cost_rate,
		c.state,
		c.country
	  from #wc_out w 
	  JOIN CapsPay.Cf_Wc_Cost c
	  on c.country = w.HireCountry
	  AND c.state = ISNULL(w.HireState, '')
	  AND year(w.[Date Posted to AR]) = c.year
	  JOIN capspay.aa_eor eor
	  on w.PayrollCoCode = eor.Corp_Code
	  and eor.is_deleted = 0
	  and eor.Is_Force_Sui_On_Res = 1;

	  
	  INSERT INTO #wc_costs ([Row Number],  wc_cost, [Workers Comp Billed], wc_profit, wc_cost_rate, wc_state, wc_country)
	  select w.[Row Number], 
		w.[Subject Wages] * 
		(
		CONVERT(DECIMAL(16, 6),
		CASE WHEN MONTH(w.[Date Posted to AR]) =  1 THEN c.month_1 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  2 THEN c.month_2 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  3 THEN c.month_3 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  4 THEN c.month_4 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  5 THEN c.month_5 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  6 THEN c.month_6 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  7 THEN c.month_7 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  8 THEN c.month_8 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  9 THEN c.month_9 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 10 THEN c.month_10 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 11 THEN c.month_11 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 12 THEN c.month_12 ELSE 0 END  
		)
		/ 100.0) as wc_cost, 
	  w.[Workers Comp Billed], 
	  CONVERT(decimal(18, 2), 0) as wc_profit,
	  CONVERT(DECIMAL(16, 6),
		CASE WHEN MONTH(w.[Date Posted to AR]) =  1 THEN c.month_1 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  2 THEN c.month_2 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  3 THEN c.month_3 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  4 THEN c.month_4 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  5 THEN c.month_5 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  6 THEN c.month_6 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  7 THEN c.month_7 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  8 THEN c.month_8 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  9 THEN c.month_9 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 10 THEN c.month_10 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 11 THEN c.month_11 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 12 THEN c.month_12 ELSE 0 END  
		)
		as wc_cost_rate,
		c.state,
		c.country
	  from #wc_out w 
	  JOIN CapsPay.Cf_Wc_Cost c
	  on w.WorkCountry = c.country
	  AND w.WorkState = c.state
  	  and year(w.[Date Posted to AR]) = c.year
	  JOIN capspay.aa_eor eor
	  on w.PayrollCoCode = eor.Corp_Code
	  and eor.is_deleted = 0
	  and eor.Is_Force_Sui_On_Res = 0;







	  update #wc_costs set wc_profit = [Workers Comp Billed] - wc_cost;

	  update #wc_out
	  set [Workers Comp COS] = #wc_costs.wc_cost,
	  [Workers Comp Profit] = #wc_costs.wc_profit,
	  [wc_cost_rate] = #wc_costs.wc_cost_rate
	  FROM #wc_out
	  join #wc_costs on #wc_out.[Row Number] = #wc_costs.[Row Number];


	  update #wc_out SET PayCode = CONCAT(ISNULL([WorkState], ''), ISNULL(ReportingCode, '')) 
  	  FROM #wc_out wc
	  --JOIN capspay.tc_timecard_header tch
	  --on wc.TimeCardNumber = tch.Timecard_Header_Id
	  --and tch.is_deleted = 0
	  --JOIN capspay.eo_eor_employee ee
	  --on tch.Eor_Employee_Id = ee.Eor_Employee_Id
	  --and ee.is_deleted = 0
	  --join capspay.aa_eor eor
	  --on ee.eor_id = eor.eor_id
	  --and eor.is_deleted = 0
	  -- AND eor.[Is_Force_Sui_On_Res] = 0;
	  -- WHERE [PayrollCoCode] != 'PAI';

	  update #wc_out SET PayCode = CONCAT(ISNULL([HireState], ''), ISNULL(ReportingCode, '')) 
  	  FROM #wc_out wc
	  JOIN capspay.tc_timecard_header tch
	  on wc.TimeCardNumber = tch.Timecard_Header_Id
	  and tch.is_deleted = 0
	  JOIN capspay.eo_eor_employee ee
	  on tch.Eor_Employee_Id = ee.Eor_Employee_Id
	  and ee.is_deleted = 0
	  join capspay.aa_eor eor
	  on ee.eor_id = eor.eor_id
	  and eor.is_deleted = 0
	  AND eor.[Is_Force_Sui_On_Res] = 1;
	  -- WHERE [PayrollCoCode] = 'PAI';

	  UPDATE #wc_out
	  set ReportingCode='9999', PayCode = 'Blank-SW=0', WorkersCompCode = 'Blank-SW=0', HireState = 'Blank-SW=0' 
	  from #wc_out
	  JOIN #subject_wages 
	  ON #wc_out.TimeCardNumber = #subject_wages.TimeCardNumber 
	  AND #subject_wages.subject_wages = 0

	  UPDATE #wc_out
	  set ReportingCode='9999', PayCode = 'Blank-SW=0', WorkersCompCode = 'Blank-SW=0', HireState = 'Blank-SW=0' 
	  from #wc_out
	  WHERE ISNULL(ReportingCode, '') = '';

	  /*
	  UPDATE #wc_out
	  set Department = 'Blank-SW=0'
	  from #wc_out
	  WHERE [Subject Wages] = 0;
	  */

     IF OBJECT_ID('tempdb..#project_locations') IS NOT NULL
        DROP TABLE #project_locations

	  SELECT invoice_num, MAX(country) AS country, COUNT(*) as foreign_location_count
	  INTO #project_locations
	  FROM
	  (
	  SELECT DISTINCT invoice_num, sloc.country
	  FROM #tmpkeys k
	  JOIN capspay.pa_batch ba (NOLOCK)
	  ON k.Invoice_Id = ba.Invoice_Id
	  AND ba.is_deleted = 0
	  JOIN capspay.pr_invoice inv (NOLOCK)
	  ON ba.invoice_id = inv.invoice_id
	  AND inv.is_deleted = 0
	  JOIN capspay.Cl_Project_Location pl (NOLOCK)
	  ON ba.project_id = pl.Project_Id
	  AND pl.is_deleted = 0
	  JOIN capspay.su_location sloc (NOLOCK)
	  ON pl.Location_Id = sloc.Location_Id
	  AND sloc.is_deleted = 0
	  AND ISNULL(sloc.Country, '') NOT IN ('', 'US')
	  ) floc
	  GROUP BY invoice_num;

     IF OBJECT_ID('tempdb..#timecard_locations') IS NOT NULL
        DROP TABLE #timecard_locations
	  SELECT Timecard_Header_Id, MAX(Country) AS Country, COUNT(*) as foreign_location_count
	  INTO #timecard_locations
	  FROM
	  (
	  SELECT DISTINCT tch.Timecard_Header_Id, sloc.Country
	  FROM #tmpkeys k
	  JOIN capspay.pa_batch ba (NOLOCK)
	  ON k.Invoice_Id = ba.Invoice_Id
	  AND ba.is_deleted = 0
	  JOIN capspay.tc_timecard_header tch (NOLOCK)
	  ON ba.batch_id = tch.batch_id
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


	  UPDATE #wc_out SET PayCode = CONCAT(workcountry, reportingcode) WHERE ISNULL(PayCode, '') = ISNULL(ReportingCode, '') AND WorkState = '';
	  
	  UPDATE #wc_out
	  SET HireState = '', WorkState = '', WorkCountry = CASE WHEN ploc.foreign_location_count > 1 THEN 'Multiple' ELSE ploc.Country END
	  FROM #wc_out
	  JOIN #project_locations ploc
	  on #wc_out.InvoiceNumber = ploc.Invoice_Num
	  AND #wc_out.[Database ID] = 'CAPS'
	  WHERE [Database ID] = 'CAPS' 
	  AND
	  (ReportingCode like '%F'
	  OR
		ReportingCode like '%FDC1'
	  OR
		ReportingCode like '%HF'
	  OR
		ReportingCode like '%PF'
	  OR
		ReportingCode like '%SF'
	  OR
		ReportingCode like '%TF'
	  );
	  
	  UPDATE #wc_out
	  SET HireState = '', WorkState = '', WorkCountry = CASE WHEN tloc.foreign_location_count > 1 THEN 'Multiple' ELSE tloc.Country END
	  FROM #wc_out
	  JOIN #timecard_locations tloc
	  on #wc_out.TimeCardNumber = tloc.Timecard_Header_Id
	  AND #wc_out.[Database ID] = 'PAI'
	  WHERE [Database ID] = 'PAI' 
	  AND
	  (ReportingCode like '%F'
	  OR
		ReportingCode like '%FDC1'
	  OR
		ReportingCode like '%HF'
	  OR
		ReportingCode like '%PF'
	  OR
		ReportingCode like '%SF'
	  OR
		ReportingCode like '%TF'
	  )

	  UPDATE #wc_out
	  SET PayCode = CONCAT('MLP', ISNULL(ReportingCode, ''))
	  FROM #wc_out
	  WHERE 
	  WorkCountry = 'Multiple'
	  AND
	  (ReportingCode like '%F'
	  OR
		ReportingCode like '%FDC1'
	  OR
		ReportingCode like '%HF'
	  OR
		ReportingCode like '%PF'
	  OR
		ReportingCode like '%SF'
	  OR
		ReportingCode like '%TF'
	  );


	  UPDATE #wc_out
	  SET PayCode = CONCAT('US', ISNULL(ReportingCode, '')),
	  WorkState = '', HireState = ''
	  FROM #wc_out
	  WHERE 
	  WorkCountry = 'US'
	  AND
	  (ReportingCode like '%F'
	  OR
		ReportingCode like '%FDC1'
	  OR
		ReportingCode like '%HF'
	  OR
		ReportingCode like '%PF'
	  OR
		ReportingCode like '%SF'
	  OR
		ReportingCode like '%TF'
	  );


	  UPDATE #wc_out
	  SET PayCode = CONCAT(WorkCountry, ISNULL(ReportingCode, ''))
	  FROM #wc_out
	  WHERE 
	  WorkCountry NOT IN ('US', 'MULTIPLE', '')
	  AND
	  (ReportingCode like '%F'
	  OR
		ReportingCode like '%FDC1'
	  OR
		ReportingCode like '%HF'
	  OR
		ReportingCode like '%PF'
	  OR
		ReportingCode like '%SF'
	  OR
		ReportingCode like '%TF'
	  );


	  /* 2019-09-10 Canadian hacks */

     IF OBJECT_ID('tempdb..#canada_locations') IS NOT NULL
        DROP TABLE #canada_locations
	  select timecard_header_id, MIN(work_start_date) AS work_start_date, MAX(work_end_date) work_end_date, work_country, work_state, schedule_occupation_id
	  into #canada_locations
	  from #tmp_agg_lines
	  where work_country = 'CA'
	  group by timecard_header_id, work_country, work_state, schedule_occupation_id

	  update w
	  SET o_WorkState = c.work_state,
	  WorkState = c.work_state,
	  PayCode = CONCAT(ISNULL(c.work_state, ''), ISNULL(ReportingCode, '')),
	  HireState = c.work_state
	  FROM #wc_out w
	  JOIN #canada_locations c
	  on w.TimeCardNumber = c.timecard_header_id
	  AND w.WorkCountry = 'CA'
	  AND w.schedule_occupation_id = c.schedule_occupation_id
	  -- and ISNULL(w.o_WorkState, '') = ''
	  AND
	  (ReportingCode like '%F'
	  OR
		ReportingCode like '%FDC1'
	  OR
		ReportingCode like '%HF'
	  OR
		ReportingCode like '%PF'
	  OR
		ReportingCode like '%SF'
	  OR
		ReportingCode like '%TF'
	  );



	  /*
	  update #wc_out
	  SET WorkState = o_WorkState,
	  WorkCountry = o_WorkCountry,
	  HireState = o_HireState,
	  PayCode = CONCAT(ISNULL(o_WorkState, ''), ISNULL(ReportingCode, ''))
	  WHERE WorkCountry = 'CA'
	  AND
	  (ReportingCode like '%F'
	  OR
		ReportingCode like '%FDC1'
	  OR
		ReportingCode like '%HF'
	  OR
		ReportingCode like '%PF'
	  OR
		ReportingCode like '%SF'
	  OR
		ReportingCode like '%TF'
	  );
	  */

	  /* 2019-09-10 us / Foreign hacks */
	  update #wc_out
	  SET WorkState = '',
	  HireState = ''
	  WHERE LEFT(PayCode, 2) = 'US'





	  UPDATE w
	  SET w.[Workers Comp COS] =  
		CONVERT(decimal(18, 2), ROUND(w.[Subject Wages] * 
		(
		CASE WHEN MONTH(w.[Date Posted to AR]) =  1 THEN c.month_1 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  2 THEN c.month_2 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  3 THEN c.month_3 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  4 THEN c.month_4 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  5 THEN c.month_5 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  6 THEN c.month_6 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  7 THEN c.month_7 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  8 THEN c.month_8 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  9 THEN c.month_9 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 10 THEN c.month_10 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 11 THEN c.month_11 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 12 THEN c.month_12 ELSE 0 END  
		) / 100.00, 2))
	  from #wc_out w 
	  JOIN CapsPay.Cf_Wc_Cost c
	  on c.Country = w.WorkCountry
	  and year(w.[Date Posted to AR]) = c.year
	  WHERE 
	  w.WorkCountry NOT IN ('US', 'MULTIPLE', '')
	  AND
	  (ReportingCode like '%F'
	  OR
		ReportingCode like '%FDC1'
	  OR
		ReportingCode like '%HF'
	  OR
		ReportingCode like '%PF'
	  OR
		ReportingCode like '%SF'
	  OR
		ReportingCode like '%TF'
	  );


	  UPDATE w
	  SET w.[Workers Comp COS] =  
		CONVERT(decimal(18, 2), ROUND(w.[Subject Wages] * 
		(
		CASE WHEN MONTH(w.[Date Posted to AR]) =  1 THEN c.month_1 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  2 THEN c.month_2 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  3 THEN c.month_3 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  4 THEN c.month_4 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  5 THEN c.month_5 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  6 THEN c.month_6 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  7 THEN c.month_7 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  8 THEN c.month_8 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  9 THEN c.month_9 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 10 THEN c.month_10 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 11 THEN c.month_11 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 12 THEN c.month_12 ELSE 0 END  
		) / 100.00, 2))
	  from #wc_out w 
	  JOIN CapsPay.Cf_Wc_Cost c
	  on w.WorkCountry IN ('US', 'MULTIPLE', '')
	  AND (c.country  in ('DE') OR c.country IN ('GB') OR c.country IN ('JP') )
	  and year(w.[Date Posted to AR]) = c.year
	  WHERE 
	  WorkCountry IN ('US', 'MULTIPLE', '')
	  AND
	  (ReportingCode like '%F'
	  OR
		ReportingCode like '%FDC1'
	  OR
		ReportingCode like '%HF'
	  OR
		ReportingCode like '%PF'
	  OR
		ReportingCode like '%SF'
	  OR
		ReportingCode like '%TF'
	  );

	  UPDATE w
	  SET w.[Workers Comp COS] =  
		CONVERT(decimal(18, 2), ROUND(w.[Subject Wages] * 
		(
		CASE WHEN MONTH(w.[Date Posted to AR]) =  1 THEN c.month_1 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  2 THEN c.month_2 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  3 THEN c.month_3 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  4 THEN c.month_4 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  5 THEN c.month_5 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  6 THEN c.month_6 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  7 THEN c.month_7 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  8 THEN c.month_8 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) =  9 THEN c.month_9 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 10 THEN c.month_10 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 11 THEN c.month_11 ELSE 0 END +
		CASE WHEN MONTH(w.[Date Posted to AR]) = 12 THEN c.month_12 ELSE 0 END  
		) / 100.00, 2))
	  from #wc_out w 
	  JOIN CapsPay.Cf_Wc_Cost c
	  on w.WorkCountry = 'CA'
	  AND w.WorkState = c.State
	  and year(w.[Date Posted to AR]) = c.year
	  /*
	  WHERE 
	  WorkCountry IN ('CA')
	  AND
	  (ReportingCode like '%F'
	  OR
		ReportingCode like '%FDC1'
	  OR
		ReportingCode like '%HF'
	  OR
		ReportingCode like '%PF'
	  OR
		ReportingCode like '%SF'
	  OR
		ReportingCode like '%TF'
	  );
	  */

	  UPDATE #wc_out
	  SET #wc_out.[Workers Comp Profit] = CONVERT(DECIMAL(18, 2), ROUND(#wc_out.[Workers Comp Billed] - #wc_out.[Workers Comp COS], 2))
 	  WHERE 
	  (ReportingCode like '%F'
	  OR
		ReportingCode like '%FDC1'
	  OR
		ReportingCode like '%HF'
	  OR
		ReportingCode like '%PF'
	  OR
		ReportingCode like '%SF'
	  OR
		ReportingCode like '%TF'
	  );



	  INSERT INTO #wc_out ([recordType],
	  [Database ID], 
	  [Payroll Database Year] ,
	  [Gross Wages All],	
	  [Subject Wages], 
	  [Workers Comp Billed],	
	  [Workers Comp COS],
	  [Workers Comp Profit], 
	  [Subcontractor Earnings])
	  SELECT 
	  'T',
	  MIN(ISNULL([Database ID], 'CAPS')), 
	  MIN(ISNULL([Payroll Database Year], FORMAT(GETDATE(), 'YYYY'))) ,
	  SUM(ISNULL([Gross Wages All], 0)),
	  SUM(ISNULL([Subject Wages], 0)), 
	  SUM(ISNULL([Workers Comp Billed], 0)),
	  SUM(ISNULL([Workers Comp COS], 0)),
	  SUM(ISNULL([Workers Comp Profit], 0)), 
	  SUM(ISNULL([Subcontractor Earnings], 0))
	  FROM #wc_out;

	  ALTER TABLE #wc_out DROP CONSTRAINT df_tc_row_id;
	  ALTER TABLE #wc_out DROP COLUMN schedule_occupation_id, tc_row_id;
	  ALTER TABLE #wc_out DROP COLUMN HireCountry, wc_cost_rate;
	  ALTER TABLE #wc_out DROP COLUMN Is_Force_Sui_On_Res;
	  ALTER TABLE #wc_out DROP COLUMN resident_state;
	  ALTER TABLE #wc_out DROP COLUMN resident_country;
	  ALTER TABLE #wc_out DROP COLUMN res_state_override;
	  ALTER TABLE #wc_out DROP COLUMN sui_state_override;
	  ALTER TABLE #wc_out DROP COLUMN sub_wc_code;
	  ALTER TABLE #wc_out DROP COLUMN o_HireState;
	  ALTER TABLE #wc_out DROP COLUMN o_HireCountry;
	  ALTER TABLE #wc_out DROP COLUMN o_WorkState;
	  ALTER TABLE #wc_out DROP COLUMN o_WorkCountry;
	  ALTER TABLE #wc_out DROP COLUMN Work_Start_Date;
	  ALTER TABLE #wc_out DROP COLUMN Work_End_Date;

      --  --------------------------
      --  final resultset
      --  --------------------------


	  IF @P_Rpt_Format = 'CSV' OR @P_Rpt_Format = 'TXT' OR @P_Rpt_Format IS NULL
	  BEGIN
		DECLARE C1 CURSOR FOR SELECT name from tempdb.sys.columns where object_id = object_id('tempdb..#wc_out') ORDER BY column_id
		OPEN C1;
		FETCH NEXT FROM C1 INTO @P_Name;
  	    SET @P_Field_Index=1;
		FETCH NEXT FROM C1 INTO @P_Name;
		SET @P_Field_Index= @P_Field_Index + 1;
		IF @P_Rpt_Format = 'CSV'
		BEGIN
			SET @SQL = CONCAT('"',  @P_Name);
			SET @P_Text = CONCAT('INSERT INTO #tExport (record_order, data_record) SELECT [Row Number], CONCAT(', @Str_Field_Delimiter_Rterm, ', ISNULL(CONVERT(VARCHAR(100), [', @P_Name, ']), SPACE(0)),');
		END
		ELSE IF @P_Rpt_Format = 'TXT'
		BEGIN
			SET @SQL = CONCAT('',  @P_Name);
			SET @P_Text = CONCAT('INSERT INTO #tExport (record_order, data_record) SELECT [Row Number], CONCAT(ISNULL(CONVERT(VARCHAR(100), [', @P_Name, ']), SPACE(0)),');
		END
		ELSE
		BEGIN
			SET @SQL = CONCAT('',  @P_Name);
			SET @P_Text = CONCAT('SELECT [', @P_Name, '] ');
		END;
		
		WHILE @@FETCH_STATUS = 0 
		BEGIN
		    IF @P_Field_Index > 2
			BEGIN
				IF @P_Name IS NOT NULL
				BEGIN
					SET @SQL = CONCAT(@SQL, @Str_Field_Delimiter_Column, @P_Name)
					IF @P_Rpt_Format IS NOT NULL
						SET @P_Text = CONCAT(@P_Text, @Str_Field_Delimiter_Fbeginend, ', ISNULL(CONVERT(VARCHAR(100), [', @P_Name, ']), SPACE(0)), ');
					ELSE
						SET @P_Text = CONCAT(@P_Text, ', [', @P_Name, ']  ');
				END;
			END
  		    FETCH NEXT FROM C1 INTO @P_Name;
			SET @P_Field_Index = @P_Field_Index + 1;
		END;
		IF @P_Rpt_Format = 'CSV'
		BEGIN
			SET @SQL = CONCAT(@SQL, '"');
			SET @P_Text = CONCAT(@P_Text, '''"'') FROM #wc_out ORDER BY [Row Number]; ');
		END
		ELSE 
		  IF @P_Rpt_Format = 'TXT'
		  BEGIN
			SET @SQL = CONCAT(@SQL, '');
			SET @P_Text = CONCAT(@P_Text, ''''') FROM #wc_out ORDER BY [Row Number]; ');
		  END
		  ELSE
		  BEGIN
			SET @SQL = CONCAT(@SQL, '');
			SET @P_Text = CONCAT(@P_Text, ' FROM #wc_out ORDER BY [Row Number]; ');
		  END;
		CLOSE C1;
		DEALLOCATE C1;

		IF @P_Rpt_Format IS NOT NULL
		BEGIN
			INSERT INTO #tExport(record_order, data_record) SELECT 0, @SQL;

			EXECUTE(@P_Text);
			IF @P_Rpt_Format = 'TXT'
				UPDATE #tExport SET data_record = REPLACE(data_record, '''|''', '|') where record_order = 0;
			IF @P_Include_Header_Row = 0
			BEGIN
				DELETE FROM #tExport where record_order = 0
			END
			SELECT data_record FROM #tExport ORDER BY record_order;
		END
		ELSE
		BEGIN
			EXECUTE(@P_TEXT);
		END
	END
	ELSE
	BEGIN
		  select * from #wc_out order by [Row Number]
	END

      IF OBJECT_ID('tempdb..#Product_Line') IS NOT NULL
        DROP TABLE #Product_Line
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #tExport;

      IF OBJECT_ID('tempdb..#wc_costs') IS NOT NULL
        DROP TABLE #wc_costs

	IF OBJECT_ID('tempdb..#tmpbatch_types') IS NOT NULL
		DROP TABLE #tmpbatch_types
			

	IF OBJECT_ID('tempdb..#tmp_invoice_count') IS NOT NULL
		DROP TABLE #tmp_invoice_count

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines

      IF OBJECT_ID('tempdb..#tmp_agg_lines') IS NOT NULL
        DROP TABLE #tmp_agg_lines

      IF OBJECT_ID('tempdb..#tmp_wc_lines') IS NOT NULL
        DROP TABLE #tmp_wc_lines

      IF OBJECT_ID('tempdb..#tmp_batch_billing') IS NOT NULL
        DROP TABLE #tmp_batch_billing
      IF OBJECT_ID('tempdb..#tmp_timecard_gross_emp_work_dates') IS NOT NULL
        DROP TABLE #tmp_timecard_gross_emp_work_dates
      IF OBJECT_ID('tempdb..#generic_gross_dates_stuff') IS NOT NULL
        DROP TABLE #generic_gross_dates_stuff
      IF OBJECT_ID('tempdb..#generic_dates_stuff') IS NOT NULL
        DROP TABLE #generic_dates_stuff
      IF OBJECT_ID('tempdb..#generic_dates_stuff2') IS NOT NULL
        DROP TABLE #generic_dates_stuff2
      IF OBJECT_ID('tempdb..#generic_dates_stuff3') IS NOT NULL
        DROP TABLE #generic_dates_stuff3
      IF OBJECT_ID('tempdb..#generic_dates_stuff4') IS NOT NULL
        DROP TABLE #generic_dates_stuff4
		IF OBJECT_ID('tempdb..#tmp_missing_gross') IS NOT NULL
				DROP TABLE #tmp_missing_gross
      IF OBJECT_ID('tempdb..#wc_out') IS NOT NULL
        DROP TABLE #wc_out
      IF OBJECT_ID('tempdb..#tmp_work_end_dates') IS NOT NULL
        DROP TABLE #tmp_work_end_dates
      IF OBJECT_ID('tempdb..#subject_wages') IS NOT NULL
        DROP TABLE #subject_wages

      IF OBJECT_ID('tempdb..#wa_state_wages') IS NOT NULL
        DROP TABLE #wa_state_wages

      IF OBJECT_ID('tempdb..#project_max') IS NOT NULL
        DROP TABLE #project_max

     IF OBJECT_ID('tempdb..#project_locations') IS NOT NULL
        DROP TABLE #project_locations

     IF OBJECT_ID('tempdb..#timecard_locations') IS NOT NULL
        DROP TABLE #timecard_locations

     IF OBJECT_ID('tempdb..#canada_locations') IS NOT NULL
        DROP TABLE #canada_locations

  END
GO
GRANT EXECUTE ON  [CapsPay].[rp_workers_comp_data_mart] TO [db_executor]
GO

