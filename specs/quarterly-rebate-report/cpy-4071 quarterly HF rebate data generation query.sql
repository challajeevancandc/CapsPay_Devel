SELECT CONCAT('ap_CAPS_',FORMAT(GETDATE(),'yyMMdd'),'_',FORMAT(GETDATE(),'yyMMddHHmm')) AS fileName


DECLARE @P_Invoice_Date_From DATE = '01/01/2026',
        @P_Invoice_Date_To DATE = '04/01/2026',
        @P_AR_Date DATE = '04/05/2026',
        @P_Min_Work_Date DATE='01/01/2026',
        @P_Max_Work_Date DATE='03/31/2026'

DROP TABLE IF EXISTS #AR_Invoice_Id;
SELECT prarinv.AR_Invoice_Id,
       DENSE_RANK() OVER (PARTITION BY inv.Invoice_Num
                          ORDER BY prarinv.File_Name,
                                   CONVERT(DATE, prarinv.Created_On)
                         ) AS rownum
INTO #AR_Invoice_Id
FROM CapsPay.Pr_AR_Invoice prarinv
    JOIN CapsPay.Pr_Invoice inv
        ON inv.Invoice_Id = prarinv.Invoice_Id
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
    LEFT JOIN CapsPay.Aa_Tca_Hierarchy tca
        ON tca.cc_prodco = prarinv.CC_ProdCo
WHERE ig.Pay_Date >= @P_Invoice_Date_From
      AND ig.Pay_Date < @P_Invoice_Date_To
      AND prarinv.GL_Account LIKE '2%'
      AND prarinv.Pay_Code LIKE '%Rebate%';


DROP TABLE IF EXISTS #tmp;
SELECT prarinv.accountmate_db,
       inv.Invoice_Id AS INVOICE#,
       FORMAT(@P_AR_Date,'yyyy-MM-dd') AS ar_date,
       FORMAT(@P_Min_Work_date,'yyyy-MM-dd') AS min_work_date,
       FORMAT(@P_Max_Work_Date,'yyyy-MM-dd') AS max_work_date,
       '0000' AS ProdCo,
       '00000' AS Project,
       TRIM(prarinv.Am_Customer_Num) AS Am_Customer_Num,
       '' AS invoice_group,
       '' AS batch,
       'FINANCE DEFAULT PROJECT' AS Proj_Name,
       'FINANCE DEFAULT PROJECT' AS Client_Name,
       prarinv.remit_process_center_name,
       prarinv.Client_Type,
       prarinv.Type,
       prarinv.Client_Name AS employee_name,
       '' AS SSN,
       SUM(prarinv.Item_Amount*-1) AS amount,
       CONVERT(VARCHAR(500), NULL) AS vendor_no,
       CONVERT(VARCHAR(500), NULL) AS vendor_name,
       CONVERT(VARCHAR(500), NULL) AS vendor_no2,
       CONVERT(VARCHAR(500), NULL) AS vendor_name2,
       CONVERT(VARCHAR(500), NULL) AS additional_info,
       CONVERT(VARCHAR(500), NULL) AS state,
       prarinv.GL_Account AS lia_gl_acct,
       prarinv.GL_Account AS exp_gl_acct,
       '' AS project_id,
       '' AS idproduct_line,
       '' AS acct_mask,
       prarinv.Pay_Code AS Pay_Code,
       prarinv.item_type AS item_type,
       SUBSTRING(
                    Item_Description,
                    PATINDEX('%[0-9]%', Item_Description),
                    PATINDEX('%[%]%', Item_Description) - PATINDEX('%[0-9]%', Item_Description)
                ) AS rebate,
       prarinv.Type AS Pay_Code_Type
INTO #tmp
FROM #AR_Invoice_Id ar
    JOIN CapsPay.Pr_AR_Invoice prarinv
        ON prarinv.AR_Invoice_Id = ar.AR_Invoice_Id
    JOIN CapsPay.Pr_Invoice inv
        ON inv.Invoice_Id = prarinv.Invoice_Id
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
    LEFT JOIN CapsPay.Aa_Tca_Hierarchy tca
        ON tca.cc_prodco = prarinv.CC_ProdCo
WHERE ig.Hold_Release_On >= @P_Invoice_Date_From
      AND ig.Hold_Release_On < @P_Invoice_Date_To
      --AND prarinv.GL_Account = '2255-00-00'
      AND prarinv.Type = 'Rebate'
      AND ar.rownum = 1
GROUP BY prarinv.accountmate_db,inv.Invoice_Id,
         TRIM(prarinv.Am_Customer_Num),
         prarinv.remit_process_center_name,
         prarinv.Client_Type,
         prarinv.Type,
         prarinv.Client_Name,
         prarinv.GL_Account,
         prarinv.Pay_Code,
         prarinv.item_type,
         SUBSTRING(
                      Item_Description,
                      PATINDEX('%[0-9]%', Item_Description),
                      PATINDEX('%[%]%', Item_Description) - PATINDEX('%[0-9]%', Item_Description)
                  ),
         prarinv.Type;

UPDATE t
SET t.vendor_no = clAddr.Zip,
    t.vendor_name = clAddr.Addr_Line_1,
    t.vendor_name2 = clAddr.Addr_Line_2,
    t.additional_info = clAddr.City,
    t.state = clAddr.State,
    t.vendor_no2=CASE WHEN t.Pay_Code = 'WC Rebate' THEN 'Workers Comp Rebate' ELSE 'Handling Fee Rebate' END
FROM #tmp t
    JOIN CapsPay.Cl_Client cl
        ON cl.Am_Customer_Num = t.Am_Customer_Num
        AND cl.Is_Deleted = 0
    LEFT JOIN [CapsPay].Cl_Client_Billing_Contact clAddr
        ON cl.Client_Id = clAddr.Client_Id
           AND clAddr.Addr_Type = 'P'
           AND clAddr.Is_Deleted = 0;

SELECT accountmate_db,
       MAX(INVOICE#) AS INVOICE#,
       ar_date,
       min_work_date,
       max_work_date,
       ProdCo,
       Project,
       Am_Customer_Num,
       invoice_group,
       batch,
       Proj_Name,
       Client_Name,
       remit_process_center_name,
       Client_Type,
       Type,
       employee_name,
       SSN,
       SUM(amount) AS amount,
       vendor_no,
       vendor_name,
       vendor_no2,
       vendor_name2,
       additional_info,
       state,
       lia_gl_acct,
       exp_gl_acct,
       project_id,
       idproduct_line,
       acct_mask,
       Pay_Code,
       item_type,
       rebate,
       Pay_Code_Type
FROM #tmp
GROUP BY accountmate_db,
       ar_date,
       min_work_date,
       max_work_date,
       ProdCo,
       Project,
       Am_Customer_Num,
       invoice_group,
       batch,
       Proj_Name,
       Client_Name,
       remit_process_center_name,
       Client_Type,
       Type,
       employee_name,
       SSN,
       vendor_no,
       vendor_name,
       vendor_no2,
       vendor_name2,
       additional_info,
       state,
       lia_gl_acct,
       exp_gl_acct,
       project_id,
       idproduct_line,
       acct_mask,
       Pay_Code,
       item_type,
       rebate,
       Pay_Code_Type