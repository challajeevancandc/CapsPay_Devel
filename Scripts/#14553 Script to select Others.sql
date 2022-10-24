SET QUOTED_IDENTIFIER ON;
SET TRAN ISOLATION LEVEL READ COMMITTED;
SELECT  DISTINCT
        RIGHT(empm.SSN, 4)                            AS last4SSN,
        empm.First_Name,
        empm.Last_Name,
        IIF(emp.Eor_Id = 1, 'CAPS', 'PAI')            AS EOR,
        emp.Eor_Employee_Id,
        emptype.Employee_Type,
        eorgarn.Eor_Employee_Garnishment_Id,
        'Old'                                         AS oldornew,
        pt.Garnishment_Type,
        eorgarn.[Priority]                            AS [PRIORITY],
        IIF(eorgarn.Is_Active = 1, 'Y', 'N')          AS Active,
        eorgarn.Identifier,
        eorgarn.Effective_Date                        AS "Effective Date",
        eorgarn.Amt_Due                               AS "Amount Due",
        eorgarn.Max_Period_Pct                        AS "Maximum Period %",
        eorgarn.Minimum_Wage_Multiplier_Weekly        AS "Weekly Minimum Wage Multiplier",
        eorgarn.Minimum_Wage_Multiplier_Bi_Weekly     AS "BiWeekly Minimum Wage Multiplier ",
        eorgarn.Minimum_Wage_Multiplier_Semi_Monthly  AS "Semi-Monthly Minimum Wage Multiplier",
        eorgarn.Minimum_Wage_Multiplier_Monthly       AS "Monthly Minimum Wage Multiplier",
        eorgarn.Minimum_Wage_Multiplier_Annual        AS "Annual Minimum Wage Multiplier",
        vendor.Am_Vendor_No                           AS "Vendor Number",
        vendor.Vendor_Name                            AS "Vender Name",
        COALESCE(
            (
                SELECT
                        SUM(eegc.Amount)
                FROM
                        CapsPay.Eo_Eor_Employee_Garnishment_Credit eegc
                    INNER JOIN
                        CapsPay.Pr_Invoice_Group                   igp
                            ON eegc.Invoice_Group_Id = igp.Invoice_Group_Id
                               AND  igp.Is_Finalized = 1
                               AND  igp.Is_Deleted   = 0
                WHERE
                        eegc.Eor_Employee_Garnishment_Id = eorgarn.Eor_Employee_Garnishment_Id
                        AND eegc.Is_Deleted              = 0
            ), 0
                )                                     AS "Outstanding Credit",
        eorgarn.Inactive_Reason                       AS "Inactive Reason",
        eorgarn.Expiry_Date                           AS "Expiry Date",
        eorgarn.Pay_Period_Weekly_Exempt_Amount       AS "Weekly Period Exempt amount",
        eorgarn.Pay_Period_Bi_Weekly_Exempt_Amount    AS "Biweekly Period Exempt amount",
        eorgarn.Pay_Period_Semi_Monthly_Exempt_Amount AS "Semi-Monthly Period Exempt amount",
        eorgarn.Pay_Period_Monthly_Exempt_Amount      AS "Monthly Period Exempt amount",
        eorgarn.Pay_Period_Annual_Exempt_Amount       AS "Annual Period Exempt amount",
        eorgarn.Pay_Period_Weekly_Amount              AS "Weekly Period amount",
        eorgarn.Pay_Period_Bi_Weekly_Amount           AS "Biweekly Period amount",
        eorgarn.Pay_Period_Semi_Monthly_Amount        AS "Semi-Monthly Period amount",
        eorgarn.Pay_Period_Monthly_Amount             AS "Monthly Period amount",
        eorgarn.Pay_Period_Annual_Amount              AS "Annual Period amount",
        eorgarn.Employee_Ganishment_Description       AS "Description",
        1                                             AS recordOrder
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
        AND eorgarn.Garnishment_Type_Id = 3
UNION ALL
SELECT  DISTINCT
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
        NULL,   --eorgarn.Identifier,
        NULL,   --eorgarn.Effective_Date AS "Effective Date",
        NULL,   --eorgarn.Amt_Due AS "Amount Due",
        NULL,   --eorgarn.Max_Period_Pct AS "Maximum Period %",
        NULL,   --eorgarn.Minimum_Wage_Multiplier_Weekly  AS "Weekly Minimum Wage Multiplier",
        NULL,   --eorgarn.Minimum_Wage_Multiplier_Bi_Weekly AS "BiWeekly Minimum Wage Multiplier " ,
        NULL,   --eorgarn.Minimum_Wage_Multiplier_Semi_Monthly AS "Semi-Monthly Minimum Wage Multiplier",
        NULL,   --eorgarn.Minimum_Wage_Multiplier_Monthly AS "Monthly Minimum Wage Multiplier",
        NULL,   --eorgarn.Minimum_Wage_Multiplier_Annual AS "Annual Minimum Wage Multiplier",
        NULL,   --vendor.Am_Vendor_No AS "Vendor Number",
        NULL,   --vendor.Vendor_Name AS "Vender Name",
        NULL,   --ISNULL(eorgarn.Credit_Amt,0) AS "Outstanding Credit",
        NULL,   --eorgarn.Inactive_Reason AS "Inactive Reason",
        NULL,   --eorgarn.EXPIRY_DATE AS "Expiry Date",
        NULL,   --eorgarn.Pay_Period_Weekly_Exempt_Amount       AS "Weekly Period Exempt amount",
        NULL,   --eorgarn.Pay_Period_Bi_Weekly_Exempt_Amount    AS "Biweekly Period Exempt amount",
        NULL,   --eorgarn.Pay_Period_Semi_Monthly_Exempt_Amount AS "Semi-Monthly Period Exempt amount",
        NULL,   --eorgarn.Pay_Period_Monthly_Exempt_Amount      AS "Monthly Period Exempt amount",
        NULL,   --eorgarn.Pay_Period_Annual_Exempt_Amount       AS "Annual Period Exempt amount",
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
        AND eorgarn.Garnishment_Type_Id = 3
ORDER BY
    emp.Eor_Employee_Id,
    recordOrder;
