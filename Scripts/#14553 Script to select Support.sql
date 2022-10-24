SET QUOTED_IDENTIFIER ON
SET TRAN ISOLATION LEVEL READ COMMITTED;
SELECT  DISTINCT
        --empm.SSN,
        RIGHT(empm.SSN, 4)                         AS last4SSN,
        empm.First_Name,
        empm.Last_Name,
        IIF(emp.Eor_Id = 1, 'CAPS', 'PAI')         AS EOR,
        emp.Eor_Employee_Id,
        emptype.Employee_Type,
        eorgarn.Eor_Employee_Garnishment_Id,
        'Old'                                      AS oldornew,
        pt.Garnishment_Type,
        eorgarn.[Priority]                         AS [PRIORITY],
        IIF(eorgarn.Is_Active = 1, 'Y', 'N')       AS Active,
        --eorgarn.Identifier                         AS "Case Identifier",
        eorgarn.Effective_Date                     AS "Effective Date",
        eorgarn.State,
        eorgarn.Case_Identifier                    AS "Case Identifier",
        eorgarn.FIPS_Code                          AS "FIPS Code",
        eorgarn.Doc_Id                             AS "Doc Tracking Id",
        eorgarn.Ccpa_Max                           AS "CCPA MAX%",
        IIF(eorgarn.Exclude_S125 = 1, 'Y', 'N')    AS "Exclude from Disposable S125",
        IIF(eorgarn.Is_Exclude_401K = 1, 'Y', 'N') AS "Exclude from Disposable 401K",
        vendor.Am_Vendor_No                        AS "Vendor Number",
        vendor.Vendor_Name                         AS "Vendor Name",
        COALESCE((SELECT     SUM(eegc.amount)
		FROM       Capspay.Eo_Eor_Employee_Garnishment_Credit eegc
		INNER JOIN Capspay.Pr_Invoice_Group igp ON eegc.invoice_group_id = igp.invoice_group_id
		                                            AND igp.is_finalized = 1
		                                            AND igp.is_deleted = 0
		WHERE      eegc.eor_employee_garnishment_id = eorgarn.eor_employee_garnishment_id
		            AND eegc.is_deleted = 0), 0)                          AS "Outstanding Credit",
        eorgarn.Inactive_Reason                    AS "Inactive Reason",
        eorgarn.Expiry_Date                        AS "Expiry Date",
        eorgarn.Order_Identifier                   AS "Order Identifier",
        eorgarn.Pay_Period_Weekly_Amount           AS "Weekly Period amount",
        eorgarn.Pay_Period_Bi_Weekly_Amount        AS "Biweekly Period amount",
        eorgarn.Pay_Period_Semi_Monthly_Amount     AS "Semi-Monthly Period amount",
        eorgarn.Pay_Period_Monthly_Amount          AS "Monthly Period amount",
        eorgarn.Pay_Period_Annual_Amount           AS "Annual Period amount",
        eorgarn.Employee_Ganishment_Description    AS "Description",
        1                                          AS recordOrder
FROM
        CapsPay.Eo_Eor_Employee_Master      empm
    JOIN
        CapsPay.Eo_Eor_Employee             emp
            ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id
               AND  emp.Is_Deleted        = 0
    JOIN
        CapsPay.Aa_Employee_Type            emptype
            ON emptype.Employee_Type_Id   = emp.Employee_Type_Id
               AND  emptype.Is_Deleted    = 0
    JOIN
        CapsPay.Eo_Eor_Employee_Garnishment eorgarn
            ON eorgarn.Eor_Employee_Id    = emp.Eor_Employee_Id
    JOIN
        CapsPay.Pr_Garnishment_Type         pt
            ON pt.Garnishment_Type_Id     = eorgarn.Garnishment_Type_Id
               AND  pt.Is_Deleted         = 0
               AND  eorgarn.Is_Deleted    = 0
    LEFT JOIN
        CapsPay.Pr_Vendor                   vendor
            ON vendor.Pr_Vendor_Id        = eorgarn.Pr_Vendor_Id
               AND  vendor.Is_Deleted     = 0
WHERE
        eorgarn.Is_Active               = 1
        AND empm.Is_Deleted             = 0
        --AND emp.Eor_Employee_Id=1877098
        AND eorgarn.Garnishment_Type_Id = 5
UNION ALL
SELECT  DISTINCT
       -- empm.SSN,
        RIGHT(empm.SSN, 4)                 AS last4SSN,
        empm.First_Name,
        empm.Last_Name,
        IIF(emp.Eor_Id = 1, 'CAPS', 'PAI') AS EOR,
        emp.Eor_Employee_Id,
        emptype.Employee_Type,
        NULL                               AS Eor_Employee_Garnishment_Id,
        'NEW'                              AS oldornew,
        NULL,   --pt.Garnishment_Type,
        NULL,   --eorgarn.[PRIORITY] AS [PRIORITY],
        NULL,   --IIF(eorgarn.Is_Active=1,'Y','N') AS Active,
        --NULL,   --eorgarn.Identifier AS "Case Identifier",
        NULL,   --eorgarn.Effective_Date AS "Effective Date",
        NULL,   --eorgarn.State,
        NULL,   --eorgarn.Case_Identifier AS "Case Identifier",
        NULL,   --eorgarn.FIPS_Code AS "FIPS Code",
        NULL,   --eorgarn.Doc_Id AS "Doc Tracking Id",
        NULL,   --eorgarn.Ccpa_Max AS "CCPA MAX%",
        NULL,   --CONCAT(IIF(eorgarn.Exclude_S125=1,'Y S125',''),' ,',IIF(eorgarn.Is_Exclude_401K=1,'Y 401K','')) AS "Exclude from Disposable",
        NULL,
        NULL,   --vendor.Am_Vendor_No AS "Vendor Number",
        NULL,   --vendor.Vendor_Name AS "Vendor Name",
        NULL,   --eorgarn.Credit_Amt AS "Outstanding Credit",
        NULL,   --eorgarn.Inactive_Reason AS "Inactive Reason",
        NULL,   --eorgarn.EXPIRY_DATE AS "Expiry Date",
        NULL,   --eorgarn.Order_Identifier AS "Order Identifier",
        NULL,   --eorgarn.Pay_Period_Weekly_Amount              AS "Weekly Period amount",
        NULL,   --eorgarn.Pay_Period_Bi_Weekly_Amount		      AS "Biweekly Period amount",
        NULL,   --eorgarn.Pay_Period_Semi_Monthly_Amount		   AS "Semi-Monthly Period amount",
        NULL,   --eorgarn.Pay_Period_Monthly_Amount			   AS "Monthly Period amount",
        NULL,   --eorgarn.Pay_Period_Annual_Amount			   AS "Annual Period amount",
        NULL,   --eorgarn.Employee_Ganishment_Description AS "Description",
        2                                  AS recordOrder
FROM
        CapsPay.Eo_Eor_Employee_Master      empm
    JOIN
        CapsPay.Eo_Eor_Employee             emp
            ON emp.Eor_Employee_Master_Id = empm.Eor_Employee_Master_Id
               AND  emp.Is_Deleted        = 0
    JOIN
        CapsPay.Aa_Employee_Type            emptype
            ON emptype.Employee_Type_Id   = emp.Employee_Type_Id
               AND  emptype.Is_Deleted    = 0
    JOIN
        CapsPay.Eo_Eor_Employee_Garnishment eorgarn
            ON eorgarn.Eor_Employee_Id    = emp.Eor_Employee_Id
    JOIN
        CapsPay.Pr_Garnishment_Type         pt
            ON pt.Garnishment_Type_Id     = eorgarn.Garnishment_Type_Id
               AND  pt.Is_Deleted         = 0
               AND  eorgarn.Is_Deleted    = 0
    LEFT JOIN
        CapsPay.Pr_Vendor                   vendor
            ON vendor.Pr_Vendor_Id        = eorgarn.Pr_Vendor_Id
               AND  vendor.Is_Deleted     = 0
WHERE
        eorgarn.Is_Active               = 1
        AND empm.Is_Deleted             = 0
        --AND emp.Eor_Employee_Id=1877098
        AND eorgarn.Garnishment_Type_Id = 5
ORDER BY
    emp.Eor_Employee_Id,
    recordOrder;



