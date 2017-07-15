DELETE FROM dbo.invoice;

IF Object_id('tempdb..#tmp_inv') IS NOT NULL
  DROP TABLE #tmp_inv;

IF Object_id('tempdb..#tmp_inv_max_work_date') IS NOT NULL
  DROP TABLE #tmp_inv_max_work_date;

IF Object_id('tempdb..#tmp_ig_net_amount') IS NOT NULL
  DROP TABLE #tmp_ig_net_amount

IF Object_id('tempdb..#tmp_ig_gross') IS NOT NULL
  DROP TABLE #tmp_ig_gross

IF Object_id('tempdb..#tmp_ig_billing') IS NOT NULL
  DROP TABLE #tmp_ig_billing

IF Object_id('tempdb..#tmp_ig_fringes') IS NOT NULL
  DROP TABLE #tmp_ig_fringes

IF Object_id('tempdb..#tmp_ig_fee') IS NOT NULL
  DROP TABLE #tmp_ig_fee

IF Object_id('tempdb..#tmp_inv_total') IS NOT NULL
  DROP TABLE #tmp_inv_total

IF Object_id('tempdb..#tmp_ig_net_amount') IS NOT NULL
    DROP TABLE #tmp_ig_net_amount;

--Net Amount By Invoice Group
SELECT tig.invoice_group_id,
       inv.invoice_num,
       Format(Sum(Ps.net_amount), 'N') AS Net_amount
INTO   #tmp_ig_net_amount
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice_Group tig
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice inv ON inv.invoice_group_id = tig.invoice_group_id
                                            AND inv.is_deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Ps_Pay_Sheet ps ON Ps.invoice_group_id = Tig.invoice_group_id
                                             AND Ps.is_deleted = 0
       LEFT OUTER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Ps_Payment pp ON Pp.pay_sheet_id = Ps.pay_sheet_id
                                                AND Pp.is_deleted = 0
                                                AND Pp.is_sep_expense = 1
                                                AND Pp.amount >= 0
                                                AND Pp.payment_status != 'V'
WHERE  Ps.net_amount >= 0
       AND tig.is_deleted = 0
       AND tig.eor_id = 3
	   -- AND tig.Client_Id = 9040 -- 9243
GROUP  BY Tig.invoice_group_id,
          inv.invoice_num

SELECT invoice_group_id,
       invoice_num,
       Sum(Isnull(pay_amount, 0)) AS Pay_amount
INTO   #tmp_ig_gross
FROM   (
       --Gross Amount By Invoice Group
       SELECT Tig.invoice_group_id,
              inv.invoice_num,
              Tcg.g_gross AS Pay_amount
       FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice_Group tig
              INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Tig.invoice_group_id
                                                   AND Inv.is_deleted = 0
              INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Project cp ON cp.Project_Id = tig.Project_Id
                                                  AND cp.Is_Deleted = 0
              INNER JOIN dbo.project t1 ON t1.project_number = cp.CC_Project
              INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Client cl ON cl.Client_Id = cp.Client_Id
                                                 AND cl.CC_ProdCo = t1.production_comp
              INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                                AND Pb.is_deleted = 0
              INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch ON Tch.batch_id = Pb.batch_id
                                                           AND Tch.is_deleted = 0
              INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Gross tcg ON Tcg.timecard_header_id = Tch.timecard_header_id
                                                          AND Tcg.is_deleted = 0
       WHERE  tig.is_deleted = 0
              AND tig.eor_id = 3
		    AND tig.Is_Sent_To_Accounting = 1
		    AND Year(tig.Pay_Date) = 2017
		    -- AND tig.Client_Id = 9040 -- 9243
       UNION ALL
       --Expenses
       SELECT Tig.invoice_group_id,
              inv.invoice_num,
              Tce.expense_amount AS Expense_pay_amount
       FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice_Group tig
              INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Tig.invoice_group_id
                                                   AND Inv.is_deleted = 0
              INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Project cp ON cp.Project_Id = tig.Project_Id
                                                  AND cp.Is_Deleted = 0
              INNER JOIN dbo.project t1 ON t1.project_number = cp.CC_Project
              INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Client cl ON cl.Client_Id = cp.Client_Id
                                                 AND cl.CC_ProdCo = t1.production_comp
              INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                                AND Pb.is_deleted = 0
              INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch ON Tch.batch_id = Pb.batch_id
                                                           AND Tch.is_deleted = 0
                                                           AND Tch.timecard_type_id != 5
              INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Expense tce ON Tce.timecard_header_id = Tch.timecard_header_id
                                                   AND Tce.is_deleted = 0
       WHERE  tig.is_deleted = 0
              AND tig.eor_id = 3
		    AND tig.Is_Sent_To_Accounting = 1
              AND Year(tig.Pay_Date) = 2017
		      -- AND tig.Client_Id = 9040 -- 9243
        UNION ALL
        --Other Pay
        SELECT Tig.invoice_group_id,
               inv.invoice_num,
               Tco.other_pay_total_gross AS Other_pay_amount
        FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice_Group tig
               INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Tig.invoice_group_id
                                                    AND Inv.is_deleted = 0
               INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Project cp ON cp.Project_Id = tig.Project_Id
                                                   AND cp.Is_Deleted = 0
               INNER JOIN dbo.project t1 ON t1.project_number = cp.CC_Project
               INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Client cl ON cl.Client_Id = cp.Client_Id
                                                  AND cl.CC_ProdCo = t1.production_comp
               INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                                 AND Pb.is_deleted = 0
               INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch ON Tch.batch_id = Pb.batch_id
                                                            AND Tch.is_deleted = 0
                                                            AND Tch.timecard_type_id != 5
               INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Other_Pay tco ON Tco.timecard_header_id = Tch.timecard_header_id
                                                      AND Tco.is_deleted = 0
        WHERE  tig.is_deleted = 0
               AND tig.eor_id = 3
			AND tig.Is_Sent_To_Accounting = 1
               AND Year(tig.Pay_Date) = 2017
			   -- AND tig.Client_Id = 9040 -- 9243
	) AS A
GROUP  BY invoice_group_id,
          invoice_num

CREATE INDEX Ix_tmp_ig_gross
  ON #tmp_ig_gross(invoice_group_id, invoice_num)
  Include(Pay_amount);

--Bill Amount By Invoice Group
SELECT Tig.invoice_group_id,
       inv.invoice_num,
       Sum(Tcb.amount) AS Bill_amount
INTO   #tmp_ig_billing
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice_Group tig
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Tig.invoice_group_id
                                            AND Inv.is_deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Project cp ON cp.Project_Id = tig.Project_Id
                                           AND cp.Is_Deleted = 0
       INNER JOIN dbo.project t1 ON t1.project_number = cp.CC_Project
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Client cl ON cl.Client_Id = cp.Client_Id
                                          AND cl.CC_ProdCo = t1.production_comp
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                         AND Pb.is_deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch ON Tch.batch_id = Pb.batch_id
                                                    AND Tch.is_deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Vw_Timecard_Billing tcb ON Tcb.timecard_header_id = Tch.timecard_header_id
                                                     AND Tcb.is_deleted = 0
WHERE  tig.is_deleted = 0
       AND tig.eor_id = 3
	  AND tig.Is_Sent_To_Accounting = 1
       AND Year(tig.Pay_Date) = 2017
	   -- AND tig.Client_Id = 9040 -- 9243
GROUP  BY Tig.invoice_group_id,
          inv.invoice_num

CREATE INDEX Ix_tmp_ig_billing
  ON #tmp_ig_billing(invoice_group_id, invoice_num);

--Fringe Amount By Invoice Group
SELECT Tig.invoice_group_id,
       inv.invoice_num,
       Sum(Tcf.fringe_amount) AS Fringe_amount
INTO   #tmp_ig_fringes
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice_Group tig
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Tig.invoice_group_id
                                            AND Inv.is_deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Project cp ON cp.Project_Id = tig.Project_Id
                                           AND cp.Is_Deleted = 0
       INNER JOIN dbo.project t1 ON t1.project_number = cp.CC_Project
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Client cl ON cl.Client_Id = cp.Client_Id
                                          AND cl.CC_ProdCo = t1.production_comp
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                         AND Pb.is_deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch ON Tch.batch_id = Pb.batch_id
                                                    AND Tch.is_deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Fringe tcf ON Tcf.timecard_header_id = Tch.timecard_header_id
                                           AND Tcf.is_deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Fr_Fringe_Line frl ON Frl.fr_fringe_line_id = Tcf.fr_fringe_line_id
                                                --AND Frl.is_deleted = 0
                                                /*removed is_deleted=0, because used fringe lines deleted */
                                                AND Frl.is_bill_to_client = 1
WHERE  tig.is_deleted = 0
       AND tig.eor_id = 3
	  AND tig.Is_Sent_To_Accounting = 1
       AND Year(tig.Pay_Date) = 2017
	   -- AND tig.Client_Id = 9040 -- 9243
GROUP  BY Tig.invoice_group_id,
          inv.invoice_num

CREATE INDEX Ix_tmp_ig_fringes
  ON #tmp_ig_fringes(invoice_group_id, invoice_num)
  Include(Fringe_amount);

--Fee Only Batches
SELECT Tig.invoice_group_id,
       inv.invoice_num,
       Sum(Pb_billing.amount) AS Bill_amount
INTO   #tmp_ig_fee
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice_Group tig
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Tig.invoice_group_id
                                            AND Inv.is_deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Project cp ON cp.Project_Id = tig.Project_Id
                                           AND cp.Is_Deleted = 0
       INNER JOIN dbo.project t1 ON t1.project_number = cp.CC_Project
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Client cl ON cl.Client_Id = cp.Client_Id
                                          AND cl.CC_ProdCo = t1.production_comp
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                         AND Pb.is_deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pa_Batch_Billing pb_billing ON Pb_billing.batch_id = Pb.batch_id
                                                         AND Pb_billing.is_deleted = 0
WHERE  tig.is_deleted = 0
       AND tig.eor_id = 3
	  AND tig.Is_Sent_To_Accounting = 1
       AND Year(tig.Pay_Date) = 2017
	   -- AND tig.Client_Id = 9040 -- 9243
GROUP  BY Tig.invoice_group_id,
          inv.invoice_num


CREATE INDEX Ix_tmp_ig_fringes
  ON #tmp_ig_fee(invoice_group_id, invoice_num)
  Include(Bill_amount);

--Result
SELECT DISTINCT Ig.invoice_group_id,
                Inv.invoice_num,
                Isnull(Na.net_amount, '0.00')                       AS Netamount,
                Round(Isnull(Igb.bill_amount, 0)
                      + Isnull(Igf.fringe_amount, 0)
                      + Isnull(Igg.pay_amount, 0)
                      + Isnull(Fee_only_batches.bill_amount, 0), 2) AS Invoicetotal
INTO   #tmp_inv_total
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice_Group Tig
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice_Group Ig ON Tig.invoice_group_id = Ig.invoice_group_id
                                                 AND Ig.is_deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice Inv ON Inv.invoice_group_id = Ig.invoice_group_id
                                            AND Inv.is_deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Project cp ON cp.Project_Id = tig.Project_Id
                                           AND cp.Is_Deleted = 0
       INNER JOIN dbo.project t1 ON t1.project_number = cp.CC_Project
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Client cl ON cl.Client_Id = cp.Client_Id
                                          AND cl.CC_ProdCo = t1.production_comp
       LEFT OUTER JOIN #tmp_ig_net_amount Na ON Na.invoice_group_id = Tig.invoice_group_id
                                                AND Na.invoice_num = Inv.invoice_num
       LEFT OUTER JOIN #tmp_ig_gross Igg ON Igg.invoice_group_id = Tig.invoice_group_id
                                            AND Igg.invoice_num = Inv.invoice_num
       LEFT OUTER JOIN #tmp_ig_billing Igb ON Igb.invoice_group_id = Tig.invoice_group_id
                                              AND Igb.invoice_num = Inv.invoice_num
       LEFT OUTER JOIN #tmp_ig_fringes Igf ON Igf.invoice_group_id = Tig.invoice_group_id
                                              AND Igf.invoice_num = Inv.invoice_num
       LEFT OUTER JOIN #tmp_ig_fee Fee_only_batches ON Fee_only_batches.invoice_group_id = Tig.invoice_group_id
                                                       AND Fee_only_batches.invoice_num = Inv.invoice_num
WHERE  Ig.is_deleted = 0
       AND tig.eor_id = 3
	  AND tig.Is_Sent_To_Accounting = 1
       AND Year(tig.Pay_Date) = 2017
	   -- AND tig.Client_Id = 9040 -- 9243

SELECT DISTINCT inv.invoice_num                            AS INVOICE_NUMBER,
       cc.cc_prodco                               AS I_PROJ_PJ_PRDCO,
       cp.cc_project                              AS I_PROJ_PJ_NUM,
       CASE
         WHEN pb.batch_type = 'Adjustment' THEN 'A'
         ELSE 'N'
       END                                        AS INVOICE_TYPE,
       CONVERT(VARCHAR, NULL)                     AS SYSTEM_LOCATION,
       'STD'                                      AS INV_FORM_CODE,
       'PAI'/*eor.Corp_Code*/                     AS PAYROLL_COMPANY,
       '000'                     AS PROFIT_CENTER,
       CONVERT(VARCHAR, NULL)                     AS WORK_COUNTRY,
       CONVERT(VARCHAR, NULL)                     AS WORK_STATE,
       CONVERT(VARCHAR, NULL)                     AS WORK_COUNTY,
       CONVERT(VARCHAR, NULL)                     AS WORK_CITY,
       'S'                                        AS ON_LOCATION,                                                                                                                                                                                                                                                                                  																	
       Upper(Format(invg.pay_date, 'MM/dd/yyyy'))  AS PAY_DATE,
       Year(invg.pay_date)                        AS PAY_YEAR,
       Datepart(Week, invg.pay_date)              AS PAY_WEEK,
       Month(invg.pay_date)                       AS PAY_MONTH,
       CONVERT(VARCHAR, NULL)                     AS IS_FINAL_PR_4_YR,/*no clue what this field is. I see all nulls in c&c invoice table, leaving it as null.*/
       CONVERT(VARCHAR, NULL)                     AS EYU_SUBMISSION,/*no clue what this field is. I see all nulls in c&c invoice table, leaving it as null.*/
       CONVERT(VARCHAR, NULL)                     AS WEEK_ENDING_DATE,
       Upper(Format(invg.pay_date, 'MM/dd/yyyy'))  AS INVOICE_DATE,
       invt.invoicetotal                          AS INVOICE_TOTAL,
       'PAI'                                      AS BANK_CODE,
       CONVERT(VARCHAR, NULL)                     AS CHARGE_DESCRIPT,/*default values not given and found no clue, please provide info*/
       CONVERT(VARCHAR, NULL)                     AS DATE_POSTED,/*default values not given and found no clue, please provide info*/
       CONVERT(VARCHAR, NULL)                     AS TIME_POSTED,/*default values not given and found no clue, please provide info*/
       'A'                     AS APPROVED,
       '5'                                       AS PRINT_PRIORITY,/*No clear information, need to discuss. */
       'N'                                        AS COMBINE_CHECKS,
       CONVERT(VARCHAR, NULL)                     AS REIMBURSE_ONLY,/*C&C invoice table has 'N'/ NULL as values for this column, should i load 'N' for all ?*/
       CONVERT(VARCHAR, NULL)                     AS REMARKS,
       'N'                                        AS HANDLING_TYPE,
       'Y'                     AS INTERFACE_STATUS,
       CONVERT(VARCHAR, NULL)                     AS POSTED_TO_AR,/*default values not given and found no clue, please provide info*/
       CONVERT(VARCHAR, NULL)                     AS EXPORTED_TO_AR,/*default values not given and found no clue, please provide info*/
       NULL                                       AS REFERENCE_INV,/*default values not given and found no clue, please provide info*/
       CONVERT(VARCHAR, NULL)                     AS SEPARATE_CHECKS,/*default values not given and found no clue, please provide info*/
       CONVERT(VARCHAR, NULL)                     AS SESSION_DATE,/*default values not given and found no clue, please provide info*/
       CONVERT(VARCHAR, NULL)                     AS INVOICE_MEMO,/*default values not given and found no clue, please provide info*/
       CONVERT(VARCHAR, NULL)                     AS APPROVED_BY,/*default values not given,no relevant column in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay, please provide info*/
       CONVERT(VARCHAR, NULL)                     AS DATE_APPROVED,/*default values not given,no relevant column in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay, please provide info*/
       CONVERT(VARCHAR, NULL)                     AS TAX_SCHEDULE,/*default values not given,no relevant column in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay, please provide info*/
       CONVERT(VARCHAR, NULL)                     AS PEN_SCHEDULE,/*default values not given,no relevant column in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay, please provide info*/
       CONVERT(VARCHAR, NULL)                     AS WCI_SCHEDULE,/*default values not given,no relevant column in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay, please provide info*/
       CONVERT(VARCHAR, NULL)                     AS WKD_SCHEDULE,/*default values not given,no relevant column in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay, please provide info*/
       CONVERT(VARCHAR, NULL)                     AS GRN_SCHEDULE,/*default values not given,no relevant column in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay, please provide info*/
       CONVERT(VARCHAR, NULL)                     AS FWC_SCHEDULE,/*default values not given,no relevant column in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay, please provide info*/
       CONVERT(VARCHAR, NULL)                     AS EMPR_OF_RECORD,/*default values not given,no relevant column in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay, please provide info*/
       CONVERT(VARCHAR, NULL)                     AS DONT_COMP_DEDS,/*default values not given,no relevant column in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay, C&C column has all NULL values, leaving it as null for now.*/
       CONVERT(VARCHAR, NULL)                     AS CHECK_DESC,/*default values not given,no relevant column in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay, please provide info*/
       CONVERT(VARCHAR, NULL)                     AS MARKET_TYPE,/*default values not given,no relevant column in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay, C&C column has all NULL values, leaving it as null for now.*/
       NULL                                       AS RUN_NUMBER,/*default values not given,no relevant column in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay, C&C column has all NULL values, leaving it as null for now.*/
       CONVERT(VARCHAR, NULL)                     AS PRODUCT_MASTER,/*default values not given,no relevant column in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay, C&C column has all NULL values, leaving it as null for now.*/
       CONVERT(VARCHAR, NULL)                     AS PRODUCT_ID,/*default values not given,no relevant column in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay, C&C column has all NULL values, leaving it as null for now.*/
       CONVERT(VARCHAR, NULL)                     AS POSTED_TO_AP,/*default values not given,no relevant column in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay, please provide info- date column*/
       CONVERT(VARCHAR, NULL)                     AS EXPORTED_TO_AP,/*default values not given,no relevant column in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay, C&C column has all NULL values, leaving it as null for now.*/
       CONVERT(VARCHAR, NULL)                     AS I_CMU_CMU_CMV_CMV_CMR,/*default values not given,no relevant column in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay, C&C column has all NULL values, leaving it as null for now.*/
       CONVERT(VARCHAR, NULL)                     AS I_CMU_CMU_CMV_CMV_NUM,/*default values not given,no relevant column in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay, C&C column has all NULL values, leaving it as null for now.*/
       CONVERT(VARCHAR, NULL)                     AS I_CMU_CMU_CYCL,/*default values not given,no relevant column in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay, C&C column has all NULL values, leaving it as null for now.*/
       CONVERT(VARCHAR, NULL)                     AS PO_NUMBER,/*I see only one value 2000466941 for distinct records, I did not find any data in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay relevant to this. Will this be hard coded for all?*/
       CONVERT(VARCHAR, NULL)                     AS UNION_ID,/*I see C&C union_id column has all NULL values, if i map, it is going to have duplicate lines as it is 1-to-many. Please suggest. */
       NULL                                       AS PR_COST_PERCENT,/*Found all null values in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       NULL                                       AS PEN_COST_PERCENT,/*Found all null values in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       NULL                                       AS HANDLING_PERCENT,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       NULL                                       AS HANDLING_FLAT,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       NULL                                       AS HOLD_CYCLE_NUM,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       CONVERT(VARCHAR, NULL)                     AS FAX_RTN_RECEIPT,/*CLOB type data, did not find data for this column in C&C table*/
       NULL                                       AS MASTER_INVOICE,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       Upper(Format(invg.pay_date, 'MM/dd/yyyy'))    AS INVOICE_DUE_DATE,
       Upper(Format(invg.pay_date, 'MM/dd/yyyy'))    AS CHECKS_DUE_DATE,
       NULL                                       AS USE_WEEKS_NUM,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       NULL                                       AS OLD_ESTIMATE_NUM,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       CONVERT(VARCHAR, NULL)                     AS CLIENT_JOB_NUM,/*Found all null values for distinct records in C&C table, relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay is - Client_Prod_Job_Num_Id of pa_batch*/
       CONVERT(VARCHAR, NULL)                     AS DATE_OF_PRINTING,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       CONVERT(VARCHAR, NULL)                     AS CLIENT_PRINT_DT,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       CONVERT(VARCHAR, NULL)                     AS I_CMU2_CMU_CMV_CMV_CMR,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       CONVERT(VARCHAR, NULL)                     AS I_CMU2_CMU_CMV_CMV_NUM,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       NULL                                       AS I_CMU2_CMU_CYCL,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       CONVERT(VARCHAR, NULL)                     AS DIVISION_CODE,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       NULL                                       AS SHOW_NUMBER,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       CONVERT(VARCHAR, NULL)                     AS SHOW_NAME,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       CONVERT(VARCHAR, NULL)                     AS SHOW_DATE,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       NULL                                       AS SHOW_TIMES,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       CONVERT(VARCHAR, NULL)                     AS UNION_OFFICE_CTY,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       CONVERT(VARCHAR, NULL)                     AS UNION_OFFICE_ST,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       CONVERT(VARCHAR, NULL)                     AS ESTIMATE_NUMBER,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       NULL                                       AS USE_WEEKS_NUM2,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       NULL                                       AS SHOW_NUMBER2,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       CONVERT(VARCHAR, NULL)                     AS SEASON_CODE,/*No relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay. No default Value provided.*/
       CONVERT(VARCHAR, NULL)                     AS ALT_CLNT_NAME,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       CONVERT(VARCHAR, NULL)                     AS PROCESS_OFFICE,/*Office_Abrev(Length - varchar(10)) or Addr_State(Length - varchar(15))*/
       CONVERT(VARCHAR, NULL)                     AS ON_SITE_CHECKS,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       CONVERT(VARCHAR, NULL)                     AS WRK_SUB_DIV_TYPE,
       /*Found 'PSD' and null as values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay. Should it be hard coded for all records.? Please confirm. */
       CONVERT(VARCHAR, NULL)                     AS WRK_SUB_DIV_CODE,
       /*Found '700102', '510101' and null as values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay. On what basis we need to update this column data ? Please confirm.*/
       NULL                                       AS RELATED_INVOICE,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       CONVERT(VARCHAR, NULL)                     AS OFF_CYCLE_ACH,/*Found all null values for distinct records in C&C table, no relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.*/
       CONVERT(VARCHAR, NULL)                     AS SPECIAL_OPTIONS,/*No relevant column found in Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay. No default Value provided. Please provide info.*/
       'caps'                                     AS ENTERED_BY_USER,
       Upper(Format(inv.updated_on, 'MM/dd/yyyy')) AS DATE_ENTERED,
       Upper(Format(inv.updated_on, 'hh:mm'))     AS TIME_ENTERED,
       0                                          AS IN_USE,
       invg.invoice_group_id                      AS Invoice_Group_Id
INTO   #tmp_inv
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice inv
       JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice_Group invg ON invg.invoice_group_id = inv.invoice_group_id
                                             AND invg.is_deleted = 0

       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Client cc ON cc.client_id = invg.client_id
                                          AND cc.is_deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Cl_Project cp ON cp.project_id = invg.project_id
                                           AND cp.is_deleted = 0

	   INNER JOIN dbo.project t1 ON t1.project_number = cp.CC_Project AND t1.production_comp = cc.CC_ProdCo
       --INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Aa_Eor eor ON eor.Eor_Id = invg.Eor_Id AND eor.Is_Deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                         AND pb.is_deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Ax_Office ofc ON ofc.office_id = invg.office_id
                                           AND ofc.is_deleted = 0
       LEFT JOIN #tmp_inv_total invt ON invt.invoice_group_id = invg.invoice_group_id
                                        AND invt.invoice_num = inv.invoice_num
WHERE  cc.eor_id = 3
       AND Year(invg.pay_date) = 2017
	  AND invg.Is_Sent_To_Accounting = 1
	  -- AND invg.Client_Id = 9040 -- 9243
       AND invg.is_sent_to_accounting = 1;

--UPDATE #tmp_inv
--SET    combine_checks = (SELECT iif(COUNT(inv.invoice_num) > 1, 'Y', 'N') AS isCombined
--                         FROM   #tmp_inv tmp
--                         JOIN   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice inv ON inv.invoice_group_id = tmp.invoice_group_id
--                                                          AND inv.is_deleted = 0); 
-- WEEK_ENDING_DATE
SELECT inv.invoice_group_id,
       inv.invoice_num,
       Max(tcg.work_start_date) AS work_start_date
INTO   #tmp_inv_max_work_date
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice inv
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                         AND pb.is_deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                    AND tch.is_deleted = 0
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                   AND tcg.is_deleted = 0
       INNER JOIN #tmp_inv tinv ON tinv.invoice_group_id = inv.invoice_group_id
                                   AND tinv.invoice_number = inv.invoice_num
WHERE  inv.is_deleted = 0
       AND Datename(Dw, ( tcg.work_start_date )) = 'Saturday'
GROUP  BY inv.invoice_group_id,
          inv.invoice_num

UPDATE #tmp_inv
SET    week_ending_date = Upper(Format(a.week_ending_date, 'MM/dd/yyyy'))
FROM   #tmp_inv t_inv
       JOIN (SELECT CASE
                      WHEN Max(timw.work_start_date) IS NULL THEN ( CASE
                                                                      WHEN Datename(Dw, Max(tcg.work_start_date)) = 'Saturday' THEN Max(tcg.work_start_date)
                                                                      WHEN Datename(Dw, Max(tcg.work_start_date)) = 'Friday' THEN Dateadd(Dd, 1, Max(tcg.work_start_date))
                                                                      WHEN Datename(Dw, Max(tcg.work_start_date)) = 'Thursday' THEN Dateadd(Dd, 2, Max(tcg.work_start_date))
                                                                      WHEN Datename(Dw, Max(tcg.work_start_date)) = 'Wednesday' THEN Dateadd(Dd, 3, Max(tcg.work_start_date))
                                                                      WHEN Datename(Dw, Max(tcg.work_start_date)) = 'Tuesday' THEN Dateadd(Dd, 4, Max(tcg.work_start_date))
                                                                      WHEN Datename(Dw, Max(tcg.work_start_date)) = 'Monday' THEN Dateadd(Dd, 5, Max(tcg.work_start_date))
                                                                      WHEN Datename(Dw, Max(tcg.work_start_date)) = 'Sunday' THEN Dateadd(Dd, 6, Max(tcg.work_start_date))
                                                                    END )
                      ELSE Max(tcg.work_start_date)
                    END AS week_ending_date,
                    inv.invoice_group_id,
                    inv.invoice_num
             FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pr_Invoice inv
                    INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                      AND pb.is_deleted = 0
                    INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                 AND tch.is_deleted = 0
                    INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                AND tcg.is_deleted = 0
                    INNER JOIN #tmp_inv tinv ON tinv.invoice_group_id = inv.invoice_group_id
                                                AND tinv.invoice_number = inv.invoice_num
                    LEFT JOIN #tmp_inv_max_work_date timw ON timw.invoice_group_id = inv.invoice_group_id
                                                             AND timw.invoice_num = inv.invoice_num
             WHERE  inv.is_deleted = 0
             GROUP  BY inv.invoice_group_id,
                       inv.invoice_num) a ON a.invoice_group_id = t_inv.invoice_group_id
                                             AND a.invoice_num = t_inv.invoice_number

INSERT INTO Dbo.Invoice
            (invoice_number,
             i_proj_pj_prdco,
             i_proj_pj_num,
             invoice_type,
             system_location,
             inv_form_code,
             payroll_company,
             profit_center,
             work_country,
             work_state,
             work_county,
             work_city,
             on_location,
             pay_date,
             pay_year,
             pay_week,
             pay_month,
             is_final_pr_4_yr,
             eyu_submission,
             week_ending_date,
             invoice_date,
             invoice_total,
             bank_code,
             charge_descript,
             date_posted,
             time_posted,
             approved,
             print_priority,
             combine_checks,
             reimburse_only,
             remarks,
             handling_type,
             interface_status,
             posted_to_ar,
             exported_to_ar,
             reference_inv,
             separate_checks,
             session_date,
             invoice_memo,
             approved_by,
             date_approved,
             tax_schedule,
             pen_schedule,
             wci_schedule,
             wkd_schedule,
             grn_schedule,
             fwc_schedule,
             empr_of_record,
             dont_comp_deds,
             check_desc,
             market_type,
             run_number,
             product_master,
             product_id,
             posted_to_ap,
             exported_to_ap,
             i_cmu_cmu_cmv_cmv_cmr,
             i_cmu_cmu_cmv_cmv_num,
             i_cmu_cmu_cycl,
             po_number,
             union_id,
             pr_cost_percent,
             pen_cost_percent,
             handling_percent,
             handling_flat,
             hold_cycle_num,
             fax_rtn_receipt,
             master_invoice,
             invoice_due_date,
             checks_due_date,
             use_weeks_num,
             old_estimate_num,
             client_job_num,
             date_of_printing,
             client_print_dt,
             i_cmu2_cmu_cmv_cmv_cmr,
             i_cmu2_cmu_cmv_cmv_num,
             i_cmu2_cmu_cycl,
             division_code,
             show_number,
             show_name,
             show_date,
             show_times,
             union_office_cty,
             union_office_st,
             estimate_number,
             use_weeks_num2,
             show_number2,
             season_code,
             alt_clnt_name,
             process_office,
             on_site_checks,
             wrk_sub_div_type,
             wrk_sub_div_code,
             related_invoice,
             off_cycle_ach,
             special_options,
             entered_by_user,
             date_entered,
             time_entered,
             in_use)
SELECT -- CONCAT('9', RIGHT(invoice_number, 7)) AS invoice_number,
       DISTINCT
       invoice_number,
       i_proj_pj_prdco,
       i_proj_pj_num,
       invoice_type,
       system_location,
       inv_form_code,
       payroll_company,
       profit_center,
       work_country,
       work_state,
       work_county,
       work_city,
       on_location,
       pay_date,
       pay_year,
       pay_week,
       pay_month,
       is_final_pr_4_yr,
       eyu_submission,
       week_ending_date,
       invoice_date,
       invoice_total,
       bank_code,
       charge_descript,
       date_posted,
       time_posted,
       approved,
       print_priority,
       combine_checks,
       reimburse_only,
       remarks,
       handling_type,
       interface_status,
       posted_to_ar,
       exported_to_ar,
       reference_inv,
       separate_checks,
       session_date,
       invoice_memo,
       approved_by,
       date_approved,
       tax_schedule,
       pen_schedule,
       wci_schedule,
       wkd_schedule,
       grn_schedule,
       fwc_schedule,
       empr_of_record,
       dont_comp_deds,
       check_desc,
       market_type,
       run_number,
       product_master,
       product_id,
       posted_to_ap,
       exported_to_ap,
       i_cmu_cmu_cmv_cmv_cmr,
       i_cmu_cmu_cmv_cmv_num,
       i_cmu_cmu_cycl,
       po_number,
       union_id,
       pr_cost_percent,
       pen_cost_percent,
       handling_percent,
       handling_flat,
       hold_cycle_num,
       fax_rtn_receipt,
       master_invoice,
       invoice_due_date,
       checks_due_date,
       use_weeks_num,
       old_estimate_num,
       client_job_num,
       date_of_printing,
       client_print_dt,
       i_cmu2_cmu_cmv_cmv_cmr,
       i_cmu2_cmu_cmv_cmv_num,
       i_cmu2_cmu_cycl,
       division_code,
       show_number,
       show_name,
       show_date,
       show_times,
       union_office_cty,
       union_office_st,
       estimate_number,
       use_weeks_num2,
       show_number2,
       season_code,
       alt_clnt_name,
       process_office,
       on_site_checks,
       wrk_sub_div_type,
       wrk_sub_div_code,
       related_invoice,
       off_cycle_ach,
       special_options,
       entered_by_user,
       date_entered,
       time_entered,
       in_use
FROM   #tmp_inv; 
