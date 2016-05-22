SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_invoice_to_am2] @P_Office_Id_From INT,
    @P_Client_Name_From VARCHAR(100),
    @P_Client_Name_To VARCHAR(100),
    @P_Proj_Name_From VARCHAR(45),
    @P_Proj_Name_To VARCHAR(45),
    @P_Invoice_Group_Id_From INT,
    @P_Invoice_Group_Id_To INT,
    @P_Invoice_Number_From BIGINT,
    @P_Invoice_Number_To BIGINT,
    @P_Batch_Id_From INT,
    @P_Batch_Id_To INT,
    @P_Invoice_Date_From DATE,
    @P_Invoice_Date_To DATE,
    @P_Work_Start_Date_From DATE,
    @P_Work_Start_Date_To DATE,
    @P_Invoice_State SMALLINT,    --  0 = sent to A/C; 1 = finalized only, but not sent to A/C; 2 = unfinalized; 3 = Any State (default)
    @P_Order_By VARCHAR(50),
    @P_Eor_Id TINYINT,
    @P_User_Id INT 
AS
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
BEGIN
/*


EXEC [capspay].[rp_invoice_to_am2] 
	@P_Office_Id_From = NULL, -- VARCHAR(50),
    @P_Client_Name_From  = NULL, -- VARCHAR(50),
    @P_Client_Name_To  = NULL, -- VARCHAR(50),
    @P_Proj_Name_From  = NULL, -- VARCHAR(50),
    @P_Proj_Name_To  = NULL, -- VARCHAR(50),
    @P_Invoice_Group_Id_From  = 192583, -- VARCHAR(50),
    @P_Invoice_Group_Id_To  = 192583, -- VARCHAR(50),
    @P_Invoice_Number_From  = NULL, -- VARCHAR(50),
    @P_Invoice_Number_To  = NULL, -- VARCHAR(50),
    @P_Batch_Id_From  = NULL, -- BIGINT,
    @P_Batch_Id_To  = NULL, -- BIGINT,
    @P_Invoice_Date_From  = NULL, -- DATETIME,
    @P_Invoice_Date_To  = NULL, -- DATETIME,
    @P_Work_Start_Date_From  = NULL, -- DATETIME,
    @P_Work_Start_Date_To  = NULL, -- DATETIME,
    @P_Invoice_State  = 3, -- SMALLINT,    --  0 = sent to A/C; 1 = finalized only, but not sent to A/C; 2 = unfinalized; 3 = Any State (default)
    @P_Order_By  = NULL, -- VARCHAR(50),
    @P_Eor_Id  = 1, -- BIGINT,
    @P_User_Id  = 707 ; -- BIGINT 


*/
-- --------------------------------------------------------------------------------
--  --------------------------
--  temp tables and variables
--  --------------------------
   IF ISNULL(@P_Eor_Id,0) = 0
   BEGIN
      SET @P_Office_Id_From = NULL
      SET @P_Client_Name_From = NULL
      SET @P_Client_Name_To = NULL
      SET @P_Proj_Name_From = NULL
      SET @P_Proj_Name_To = NULL
      SET @P_Invoice_Group_Id_From = NULL
      SET @P_Invoice_Group_Id_To = NULL
      SET @P_Invoice_Number_From = NULL
      SET @P_Invoice_Number_To = NULL
      SET @P_Batch_Id_From = '56817'
      SET @P_Batch_Id_To = '56817'
      SET @P_Invoice_Date_From = NULL
      SET @P_Invoice_Date_To = NULL
      SET @P_Work_Start_Date_From = NULL
      SET @P_Work_Start_Date_To = NULL
      SET @P_Invoice_State = NULL    --  0 = sent to A/C; 1 = finalized only, but not sent to A/C; 2 = unfinalized; 3 = don't care (default)
      SET @P_Order_By = NULL
      SET @P_Eor_Id = 1
      SET @P_User_Id =(SELECT Security_User_id FROM sys_security_user WHERE user_id = 'manusd' AND Is_Deleted = 0)
   END


   IF @P_Invoice_State IS NULL
      SET @P_Invoice_State = 3  --  'Any State'/don't care


   IF @P_Order_By IS NULL
      SET @P_Order_By = 'Invoice'

	----------------------------------------------------------------------------------------------------
	-- Temp tables
   IF object_id('tempdb..#tmpKeys') IS NOT NULL
      DROP TABLE   #tmpKeys
   IF object_id('tempdb..#tmpKeys2') IS NOT NULL
      DROP TABLE   #tmpKeys2
   IF object_id('tempdb..tmpKeys3') IS NOT NULL
      DROP TABLE   tmpKeys3
   IF object_id('tempdb..#tmpTotals') IS NOT NULL
      DROP TABLE   #tmpTotals
	----------------------------------------------------------------------------------------------------

--  --------------------------
--  Grab the keys
--  --------------------------
   SELECT * INTO #tmpKeys FROM(SELECT inv_grp.Invoice_Group_Id,
    inv.Invoice_Id
      FROM [CapsPay].pr_invoice_group inv_grp
      INNER JOIN [CapsPay].pr_invoice inv
      ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
      AND inv.Is_Deleted = 0
      INNER JOIN [CapsPay].pa_batch batch
      ON inv.Invoice_Id = batch.Invoice_Id
      AND batch.Is_Deleted = 0
--  capture all invoices/batches when a single invoice number/batch is supplied            
      INNER JOIN [CapsPay].pr_invoice inv2
      ON inv_grp.Invoice_Group_Id = inv2.Invoice_Group_Id
      AND inv2.Is_Deleted = 0
      INNER JOIN [CapsPay].pa_batch batch2
      ON inv2.Invoice_Id = batch2.Invoice_Id
      AND batch2.Is_Deleted = 0
      LEFT JOIN [CapsPay].ps_pay_sheet sheet
      ON sheet.Invoice_Group_Id = inv_grp.Invoice_Group_Id
      AND inv_grp.Is_Deleted = 0
      INNER JOIN [CapsPay].cl_project proj
      ON inv_grp.Project_Id = proj.Project_Id
      AND proj.Is_Deleted = 0
      INNER JOIN [CapsPay].cl_client cli
      ON inv_grp.Client_Id = cli.Client_Id
      AND cli.Is_Deleted = 0
      INNER JOIN [CapsPay].ax_office office
      ON batch.Office_Id = office.Office_Id
      AND office.Is_Deleted = 0
      --LEFT JOIN pc_pay_card_gross pcGross
      --ON sheet.Pay_Sheet_Id = pcGross.Pay_Sheet_Id
      --AND pcGross.Is_Deleted = 0
	  LEFT JOIN [CapsPay].tc_timecard_header tch on tch.pay_sheet_id = sheet.pay_sheet_id
		and tch.Is_Deleted = 0
	 -- LEFT JOIN [CapsPay].tc_timecard_day tcd on tch.timecard_header_id = tcd.timecard_header_id
		--and tcd.Is_Deleted = 0
      LEFT JOIN [CapsPay].tc_timecard_gross tcg
		ON tch.timecard_header_id = tcg.timecard_header_id
--			and tcd.timecard_day_id = tcg.timecard_day_id
			AND tcg.Is_Deleted = 0
      WHERE -- inv_grp.Eor_Id = peorAND -- no EOR filtering
    (@P_Invoice_Group_Id_From IS NULL OR (inv_grp.Invoice_Group_Id >= @P_Invoice_Group_Id_From AND inv_grp.Invoice_Group_Id <= @P_Invoice_Group_Id_To))
      AND (@P_Invoice_Number_From IS NULL OR (inv.invoice_num >= @P_Invoice_Number_From AND inv.invoice_num <= @P_Invoice_Number_To))
      AND (@P_Batch_Id_From IS NULL OR (batch.Batch_Id >= @P_Batch_Id_From AND batch.Batch_Id <= @P_Batch_Id_To))
      AND (@P_Office_Id_From IS NULL OR (office.Process_Center_Name = @P_Office_Id_From))
      AND (@P_Client_Name_From IS NULL OR (cli.am_customer_num >= @P_Client_Name_From AND cli.am_customer_num <= @P_Client_Name_To))
      AND (@P_Proj_Name_From IS NULL OR (proj.proj_name >= @P_Proj_Name_From AND proj.proj_name <= @P_Proj_Name_To))
      AND (@P_Invoice_Date_From IS NULL OR (inv_grp.pay_date >= @P_Invoice_Date_From AND inv_grp.pay_date <= @P_Invoice_Date_To))
      AND (@P_Work_Start_Date_From IS NULL OR (tcg.work_start_date >= @P_Work_Start_Date_From AND tcg.work_start_date <= @P_Work_Start_Date_To))
      AND (
            (@P_Invoice_State = 0 AND inv_grp.is_sent_to_accounting = 1)  -- sent to A/C 
      OR
            (@P_Invoice_State = 1 AND inv_grp.is_finalized = 1)   -- finalized only
      OR
            (@P_Invoice_State = 2 AND inv_grp.is_finalized = 0)   -- unfinalized
      OR
            (ISNULL(@P_Invoice_State,3) = 3)   -- don't care
        )
      AND inv_grp.Is_Deleted = 0
      UNION   --  
      SELECT inv_grp.Invoice_Group_Id,
    inv.Invoice_Id
      FROM [CapsPay].pr_invoice_group inv_grp
      INNER JOIN pr_invoice inv
      ON inv_grp.Invoice_Group_Id = inv.Invoice_Group_Id
      AND inv.Is_Deleted = 0
      INNER JOIN [CapsPay].pa_batch batch
      ON inv.Invoice_Id = batch.Invoice_Id
      AND batch.Is_Deleted = 0
--  capture all invoices/batches when a single invoice number/batch is supplied            
      INNER JOIN [CapsPay].pr_invoice inv2
      ON inv_grp.Invoice_Group_Id = inv2.Invoice_Group_Id
      AND inv2.Is_Deleted = 0
      INNER JOIN [CapsPay].pa_batch batch2
      ON inv2.Invoice_Id = batch2.Invoice_Id
      AND batch2.Is_Deleted = 0
      INNER JOIN [CapsPay].cl_project proj
      ON inv_grp.Project_Id = proj.Project_Id
      AND proj.Is_Deleted = 0
      INNER JOIN [CapsPay].cl_client cli
      ON inv_grp.Client_Id = cli.Client_Id
      AND cli.Is_Deleted = 0
      INNER JOIN [CapsPay].ax_office office
      ON batch.Office_Id = office.Office_Id
      AND office.Is_Deleted = 0
      WHERE inv_grp.Eor_Id = @P_Eor_Id
      AND (@P_Invoice_Group_Id_From IS NULL OR (inv_grp.Invoice_Group_Id >= @P_Invoice_Group_Id_From AND inv_grp.Invoice_Group_Id <= @P_Invoice_Group_Id_To))
      AND (@P_Invoice_Number_From IS NULL OR (inv.invoice_num >= @P_Invoice_Number_From AND inv.invoice_num <= @P_Invoice_Number_To))
      AND (@P_Batch_Id_From IS NULL OR (batch.Batch_Id >= @P_Batch_Id_From AND batch.Batch_Id <= @P_Batch_Id_To))
      AND (@P_Office_Id_From IS NULL OR (office.Process_Center_Name = @P_Office_Id_From))
      AND (@P_Client_Name_From IS NULL OR (cli.am_customer_num >= @P_Client_Name_From AND cli.am_customer_num <= @P_Client_Name_To))
      AND (@P_Proj_Name_From IS NULL OR (proj.proj_name >= @P_Proj_Name_From AND proj.proj_name <= @P_Proj_Name_To))
      AND (@P_Invoice_Date_From IS NULL OR (inv_grp.pay_date >= @P_Invoice_Date_From AND inv_grp.pay_date <= @P_Invoice_Date_To))
      AND (
            (@P_Invoice_State = 0 AND inv_grp.is_sent_to_accounting = 1)  -- sent to A/C 
      OR
            (@P_Invoice_State = 1 AND inv_grp.is_finalized = 1)   -- finalized only
      OR
            (@P_Invoice_State = 2 AND inv_grp.is_finalized = 0)   -- unfinalized
      OR
            (ISNULL(@P_Invoice_State,3) = 3)   -- don't care
        )
      AND inv_grp.Is_Deleted = 0
      GROUP BY inv_grp.Invoice_Group_Id,inv.Invoice_Id
      
 -- ORDER BY NULL
 -- SQLWAYS NOTE: YOU MAY NOT USE ORDER BY NULL IN MS SQL SERVER.
) AS TabAl


--  --------------------------
--  invoice totals
--  --------------------------
--  total billed
   SELECT Invoice_Id,
    CAST(0 AS DECIMAL(18,2)) AS total_billed,
    CAST(0 AS DECIMAL(18,2)) AS vacation_paid,
    CAST(0 AS DECIMAL(18,2)) AS holiday_accrued
   INTO #tmpTotals FROM #tmpKeys
   GROUP BY Invoice_Id
/*
--  vacation pay and holiday accrual
CREATE TEMPORARY TABLE tmpKeys2
SELECT * FROM tmpKeys;
UPDATE tmpTotals 
INNER JOIN (
    SELECT tmpKeys.Invoice_Id,
        SUM(IFNULL(payout.fringe_payout,0)) AS holiday_accrued,                
        SUM(IFNULL(tf.fringe_amount,0)) AS vacation_paid
    FROM tmpKeys
        INNER JOIN pr_invoice inv
            ON tmpKeys.Invoice_Id = inv.Invoice_Id
                AND inv.Is_Deleted = 0
        INNER JOIN pa_batch batch
            ON inv.Invoice_Id = batch.Invoice_Id
                AND batch.Is_Deleted = 0
        INNER JOIN pc_pay_card payCard
            ON batch.Batch_Id = payCard.Batch_Id
                AND payCard.Is_Deleted = 0
        INNER JOIN tc_fringe tf
            ON payCard.Timecard_Header_Id = tf.Timecard_Header_Id
                AND 0 = tf.Is_Deleted
        INNER JOIN fr_fringe_line fl
            ON tf.idfr_fringe_line = fl.idfr_fringe_line
                AND 0 = fl.Is_Deleted
        INNER JOIN fr_fringe_type ft
            ON fl.idfr_fringe_type = ft.idfr_fringe_type
                AND 0 = ft.Is_Deleted
        LEFT JOIN 
            (   SELECT inv.Invoice_Id,                
                    tcg.idtc_fringe_payout,                
                    SUM(IFNULL(tcg.g_gross,0)) AS fringe_payout
                FROM tmpKeys2 
                    INNER JOIN pr_invoice inv
                        ON tmpKeys2.Invoice_Id = inv.Invoice_Id
                            AND inv.Is_Deleted = 0
                    INNER JOIN pa_batch batch
                        ON inv.Invoice_Id = batch.Invoice_Id
                            AND batch.Is_Deleted = 0
                    INNER JOIN pc_pay_card pc 
                        ON batch.Batch_Id = pc.Batch_Id 
                            AND pc.Is_Deleted = 0 
                    INNER JOIN tc_timecard_gross tcg 
                        ON pc.Timecard_Header_Id = tcg.Timecard_Header_Id 
                            AND tcg.Is_Deleted = 0 
                WHERE batch.Batch_Type = 'Accr-Payout' 
                    AND tcg.idtc_fringe_payout IS NOT NULL 
                GROUP BY inv.Invoice_Id,                
                    tcg.idtc_fringe_payout) payout 
            ON inv.Invoice_Id = payout.Invoice_Id 
                AND tf.idtc_fringe = payout.idtc_fringe_payout
            WHERE fl.pay_to_employee = 0 
                AND tf.fringe_amount != 0
            GROUP BY tmpKeys.Invoice_Id) totals
        ON tmpTotals.Invoice_Id = totals.Invoice_Id
SET tmpTotals.vacation_paid = totals.vacation_paid,
    tmpTotals.holiday_accrued = totals.holiday_accrued
WHERE tmpTotals.Invoice_Id = totals.Invoice_Id;
*/
--  --------------------------
--  final resultset
--  --------------------------

-- SELECT * FROM tmpKeys;



   SELECT * INTO #tmpKeys2 FROM #tmpKeys 

   SELECT   ISNULL(office_inv.is_virtual_office,0) AS is_virtual_office,
    office_inv.Process_Center_Name,
    office_inv.Addr_Line_1,
    office_inv.Addr_Line_2,
    office_inv.Addr_City,
    office_inv.Addr_State,
    office_inv.Addr_Zip,
    CASE WHEN (ISNULL(office_inv.Addr_Country,'US') = 'US') THEN '' ELSE office_inv.Addr_Country END AS Addr_Country,
    office_inv.phone,
    office_inv.fax,
    SPACE(30) AS email,
    office_remit.Process_Center_Name AS remit_Process_Center_Name,
    office_remit.Addr_Line_1 AS remit_Addr_Line_1,
    office_remit.Addr_Line_2 AS remit_Addr_Line_2,
    office_remit.Addr_City AS remit_Addr_City,
    office_remit.Addr_State AS remit_Addr_State,
    office_remit.Addr_Zip AS remit_Addr_Zip,
    CASE WHEN (ISNULL(office_remit.Addr_Country,'US') = 'US') THEN '' ELSE office_remit.Addr_Country END AS remit_Country,
    office_remit.phone AS remit_phone,
    office_remit.fax AS remit_fax,
    SPACE(35) AS remit_email,
    cli.Client_Id,
    cli.am_customer_num,
    cli.client_name,
    cl_client_type.client_type,
    ISNULL(CONVERT(VARCHAR,clAddr.Addr_Line_1),'') AS billTo_Addr_Line_1,
    ISNULL(CONVERT(VARCHAR,clAddr.Addr_Line_2),'') AS billTo_Addr_Line_2,
    ISNULL(CONVERT(VARCHAR,clAddr.city),'') AS billTo_Addr_City,
    ISNULL(CONVERT(VARCHAR,clAddr.state),'') AS billTo_Addr_State,
    ISNULL(CONVERT(VARCHAR,clAddr.zip),'') AS billTo_Addr_Zip,
    CASE WHEN (ISNULL(clAddr.country,'US') = 'US') THEN '' ELSE clAddr.country END AS billTo_Addr_Country,
    (
        ISNULL(CONVERT(VARCHAR,clAddr.contact_first_name+ ' '), '')
        )+
        ISNULL(CONVERT(VARCHAR,clAddr.contact_last_name), '')
   AS billTo_contact,
    MAX(proj.Proj_Name) /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT proj.Proj_Name)*/ AS Proj_Name,
    MAX(proj.job_number) /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT proj.job_number)*/ AS job_number,
    MAX(proj.Project_Id) /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT proj.Project_Id)*/ AS Project_Id,
    [capspay].fn_group_concat_batches(@P_Invoice_Group_Id_From) /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT batch.Batch_Id)*/ AS batches,
    inv_grp.Invoice_Group_Id,
    inv_grp.pay_date,
    inv.Invoice_Id,
    inv.invoice_num,
    CASE WHEN ISNULL(inv_grp.is_finalized,0) = 1 THEN 'Invoice' ELSE 'Pre-Invoice' END AS invoice_title,
    MIN(tcg.work_start_date) AS min_work_date,
    MAX(tcg.work_end_date) AS max_work_date,
    -- **taxable is filtered in the WHERE clause
    SUM(CASE WHEN pay_type.is_taxable = 1 AND ISNULL(em.is_corp_ind,0) = 0 AND NOT(ISNULL(pay_type.is_holiday,0) = 1 OR ISNULL(pay_type.is_vacation,0) = 1)
   THEN ISNULL(tcg.G_Gross,0)
   ELSE 0  END) AS taxable_gross,
    SUM(CASE WHEN pay_type.is_taxable = 1 AND ISNULL(em.is_corp_ind,0) = 0 AND ISNULL(pay_type.is_vacation,0) = 1
   THEN ISNULL(tcg.G_Gross,0)
   ELSE 0  END) AS taxable_vacation,
    SUM(CASE WHEN pay_type.is_taxable = 1 AND ISNULL(em.is_corp_ind,0) = 0 AND ISNULL(pay_type.is_holiday,0) = 1
   THEN ISNULL(tcg.G_Gross,0)
   ELSE 0  END) AS taxable_holiday,
    SUM(CASE WHEN pay_type.is_taxable = 1 AND ISNULL(em.is_corp_ind,0) = 1 AND NOT(ISNULL(pay_type.is_holiday,0) = 1 OR ISNULL(pay_type.is_vacation,0) = 1)
   THEN ISNULL(tcg.G_Gross,0)
   ELSE 0  END) AS corporate_gross,
    SUM(CASE WHEN pay_type.is_taxable = 1 AND ISNULL(em.is_corp_ind,0) = 1 AND ISNULL(pay_type.is_vacation,0) = 1
   THEN ISNULL(tcg.G_Gross,0)
   ELSE 0  END) AS corporate_vacation,
    SUM(CASE WHEN pay_type.is_taxable = 1 AND ISNULL(em.is_corp_ind,0) = 1 AND ISNULL(pay_type.is_holiday,0) = 1
   THEN ISNULL(tcg.G_Gross,0)
   ELSE 0  END) AS corporate_holiday,
    SUM(CASE WHEN pay_type.is_taxable = 1
   THEN ISNULL(tcg.G_Gross,0)
   ELSE 0  END) AS total_gross,
    #tmpTotals.total_billed,
    #tmpTotals.vacation_paid,
    #tmpTotals.holiday_accrued,
    ISNULL(CONVERT(VARCHAR,usr.first_Name), '')+' '+ISNULL(CONVERT(VARCHAR,usr.last_name), '') AS UserName,
    inv.invoice_num AS aggregate_by,
    ISNULL(eor.logo_path,'CAPSUniversallogo.jpg') AS logo_path,
    invMsg.inv_comment AS COMMENT,
    max(tcg.rev_mask) as rev_mask,
    max(tcg.exp_mask) as exp_mask,
    max(tcg.rev_mask_corp) as rev_mask_corp,
    max(tcg.exp_mask_corp) as exp_mask_corp,
    eor.Eor_Id,
    eor.accountmate_db,
    cli.Product_Line_Id,
    ax_product_line.acct_mask,
    inv_grp.due_date,
    -- COALESCE(MAX(ISNULL(vi_interface_ar_paycode_map.cpaycode, '')),MAX(ISNULL(cli.credit_terms, ''))) AS credit_terms,
	MAX(cli.credit_terms) AS credit_terms,
    cli.credit_limit
   FROM #tmpKeys
   INNER JOIN [CapsPay].pr_invoice inv
   ON #tmpKeys.Invoice_Id = inv.Invoice_Id
   AND inv.Is_Deleted = 0
   INNER JOIN [CapsPay].pr_invoice_group inv_grp
   ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
   AND inv_grp.Is_Deleted = 0
   LEFT JOIN #tmpTotals
   ON #tmpKeys.Invoice_Id = #tmpTotals.Invoice_Id
   LEFT JOIN [CapsPay].cl_client cli
   ON inv_grp.Client_Id = cli.Client_Id
   AND cli.Is_Deleted = 0
   LEFT JOIN [CapsPay].cl_client_type
   ON cli.Client_Type_Id = cl_client_type.Client_Type_Id
   AND cl_client_type.Is_Deleted = 0
   LEFT JOIN [CapsPay].cl_client_billing_contact clAddr
   ON cli.Client_Id = clAddr.Client_Id
   AND clAddr.addr_type = 'P'
   AND clAddr.Is_Deleted = 0
   LEFT JOIN [CapsPay].pa_batch batch
   ON inv.Invoice_Id = batch.Invoice_Id
   AND batch.Is_Deleted = 0
   LEFT JOIN [CapsPay].cl_project proj
   ON batch.Project_Id = proj.Project_Id
   AND proj.Is_Deleted = 0
   LEFT JOIN [CapsPay].ax_office office_remit
   ON batch.Office_Id = office_remit.Office_Id
   AND office_remit.Is_Deleted = 0
   LEFT JOIN [CapsPay].ax_office office_inv
   ON batch.invoice_office_id = office_inv.Office_Id
   AND office_inv.Is_Deleted = 0
   left JOIN [CapsPay].Tc_Timecard_Header tch ON tch.batch_id = batch.batch_id
                                           AND tch.is_deleted = 0
                                           AND batch.is_deleted = 0
--	left join [CapsPay].ps_pay_sheet ps on tch.pay_sheet_id = ps.pay_sheet_id
--		and ps.Is_Deleted = 0
	left join em_employee em on tch.eor_employee_id = em.eor_employee_id
		and em.is_Deleted = 0
   --LEFT JOIN pc_pay_card pc
   --ON batch.Batch_Id = pc.Batch_Id
   --AND pc.Is_Deleted = 0
   --LEFT JOIN pc_pay_card_gross pcGross
   --ON pc.Pay_Card_Id = pcGross.Pay_Card_Id
   --AND pcGross.Is_Deleted = 0
          --left JOIN [Capspay].Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
          --                                            AND tcd.is_deleted = 0
          left JOIN [Capspay].Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
--                                                        AND tcg.timecard_day_id = tcd.timecard_day_id
                                                        AND tcg.is_deleted = 0

   LEFT JOIN [CapsPay].aa_eor eor
   ON inv_grp.Eor_Id = eor.Eor_Id
   AND eor.Is_Deleted = 0
   LEFT JOIN [CapsPay].pr_pay_type pay_type
   ON tcg.Pay_Type_Id = pay_type.Pay_Type_Id
   AND pay_type.Is_Deleted = 0
   LEFT JOIN(SELECT #tmpKeys2.Invoice_Id,
            NULL/* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT s.comment SEPARATOR '; ')*/ AS inv_comment
      FROM #tmpKeys2
      INNER JOIN [CapsPay].pa_batch b
      ON #tmpKeys2.Invoice_Id = b.Invoice_Id
      AND b.Is_Deleted = 0
      INNER JOIN [CapsPay].su_text s
      ON b.Batch_Id = s.parent_key
      AND 'VACN' = s.parent_table
      AND s.is_show_on_invoice = 1
      AND s.Is_Deleted = 0) invMsg
   ON #tmpKeys.Invoice_Id = invMsg.Invoice_Id
   LEFT JOIN [CapsPay].sys_security_user usr
   ON usr.Security_User_id = @P_User_Id
   LEFT JOIN [CapsPay].ax_product_line ON cli.Product_Line_Id = ax_product_line.Product_Line_Id
   -- LEFT JOIN [CapsPay].vi_interface_ar_paycode_map ON vi_interface_ar_paycode_map.credit_terms = cli.credit_terms
   GROUP BY inv.Invoice_Id,office_inv.Process_Center_Name,office_inv.Addr_Line_1,office_inv.Addr_Line_2,
   office_inv.Addr_City,office_inv.Addr_State,office_inv.Addr_Zip,
   office_inv.Addr_Country,
   office_inv.phone,office_inv.fax, --office_inv.email,
   office_remit.Process_Center_Name,
   office_remit.Addr_Line_1,office_remit.Addr_Line_2,
   office_remit.Addr_City,office_remit.Addr_State,office_remit.Addr_Zip,
   office_remit.Addr_Country,
   office_remit.phone,office_remit.fax, -- office_remit.email,
   cli.Client_Id,
   cli.am_customer_num,cli.client_name,cl_client_type.client_type,inv_grp.Invoice_Group_Id,
   inv_grp.pay_date,inv.invoice_num, #tmpTotals.total_billed, #tmpTotals.vacation_paid,
   #tmpTotals.holiday_accrued,inv.invoice_num,invMsg.inv_comment,
   -- pcGross.rev_mask,pcGross.exp_mask,pcGross.rev_mask_corp,pcGross.exp_mask_corp,
   eor.Eor_Id,eor.accountmate_db,cli.Product_Line_Id,ax_product_line.acct_mask,
   inv_grp.due_date,cli.credit_limit, office_inv.is_virtual_office,
   clAddr.Addr_Line_1,
    clAddr.Addr_Line_2,
    clAddr.city,
    clAddr.state,
    clAddr.zip,
    clAddr.country,
	clAddr.contact_first_name,
	clAddr.contact_last_name, 
	inv_grp.is_finalized,
	usr.first_name,
	usr.last_name,
	eor.logo_path
   ORDER BY CASE WHEN @P_Order_By = 'Invoice' THEN inv.invoice_num END

	----------------------------------------------------------------------------------------------------
	-- Temp tables
   IF object_id('tempdb..#tmpKeys') IS NOT NULL
      DROP TABLE   #tmpKeys
   IF object_id('tempdb..#tmpKeys2') IS NOT NULL
      DROP TABLE   #tmpKeys2
   IF object_id('tempdb..tmpKeys3') IS NOT NULL
      DROP TABLE   tmpKeys3
   IF object_id('tempdb..#tmpTotals') IS NOT NULL
      DROP TABLE   #tmpTotals
	----------------------------------------------------------------------------------------------------
END

GO
GRANT EXECUTE ON  [CapsPay].[rp_invoice_to_am2] TO [db_executor]
GO
