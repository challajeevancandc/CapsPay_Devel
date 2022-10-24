SET QUOTED_IDENTIFIER ON;
SET TRAN ISOLATION LEVEL READ COMMITTED;
SELECT  DISTINCT
    --empm.SSN,
        RIGHT(empm.SSN, 4)                                      AS last4SSN,
        empm.First_Name,
        empm.Last_Name,
        IIF(emp.Eor_Id = 1, 'CAPS', 'PAI')                      AS EOR,
        emp.Eor_Employee_Id,
        emptype.Employee_Type,
        eorgarn.Eor_Employee_Garnishment_Id,
        eorgarn.Pr_Vendor_Id,
        'old'                                                   AS oldornew,
        pt.Garnishment_Type,
        eorgarn.Priority                                        AS [PRIORITY],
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
                )                                               AS "Outstanding Credit",
        IIF(eorgarn.Is_Active = 1, 'Y', 'N')                    AS Active,
        eorgarn.Effective_Date                                  AS "Effective Date",
        eorgarn.Amount_Due_Weekly                               AS "Amount Due",
        ISNULL(eorgarn.Max_Period_Pct, 0)                       AS "Maximum Period %",
        ISNULL(eorgarn.Minimum_Wage_Multiplier_Weekly, 0)       AS "Weekly Minimum Wage Multiplier",
        ISNULL(eorgarn.Minimum_Wage_Multiplier_Bi_Weekly, 0)    AS "BiWeekly Minimum Wage Multiplier ",
        ISNULL(eorgarn.Minimum_Wage_Multiplier_Semi_Monthly, 0) AS "Semi-Monthly Minimum Wage Multiplier",
        ISNULL(eorgarn.Minimum_Wage_Multiplier_Monthly, 0)      AS "Monthly Minimum Wage Multiplier",
        ISNULL(eorgarn.Minimum_Wage_Multiplier_Annual, '')      AS "Annual Minimum Wage Multiplier",
        vendor.Am_Vendor_No                                     AS "Vendor Number",
        vendor.Vendor_Name                                      AS "Vender Name",
        ISNULL(eorgarn.State, '')                               AS "State",
        eorgarn.Identifier,
        ISNULL(eorgarn.Inactive_Reason, '')                     AS "Inactive Reason",
        eorgarn.Expiry_Date                                     AS "Expiry Date",
        eorgarn.Pay_Period_Weekly_Exempt_Amount                 AS "Weekly Period Exempt amount",
        eorgarn.Pay_Period_Bi_Weekly_Exempt_Amount              AS "Biweekly Period Exempt amount",
        eorgarn.Pay_Period_Semi_Monthly_Exempt_Amount           AS "Semi-Monthly Period Exempt amount",
        eorgarn.Pay_Period_Monthly_Exempt_Amount                AS "Monthly Period Exempt amount",
        eorgarn.Pay_Period_Annual_Exempt_Amount                 AS "Annual Period Exempt amount",
        eorgarn.Pay_Period_Weekly_Amount                        AS "Weekly Period amount",
        eorgarn.Pay_Period_Bi_Weekly_Amount                     AS "Biweekly Period amount",
        eorgarn.Pay_Period_Semi_Monthly_Amount                  AS "Semi-Monthly Period amount",
        eorgarn.Pay_Period_Monthly_Amount                       AS "Monthly Period amount",
        eorgarn.Pay_Period_Annual_Amount                        AS "Annual Period amount",
        eorgarn.Employee_Ganishment_Description                 AS "Description",
        1                                                       AS recordOrder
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
        -- AND emp.Eor_Employee_Id=1877098
        AND eorgarn.Garnishment_Type_Id = 4
UNION ALL
SELECT  DISTINCT
    --empm.SSN,
        RIGHT(empm.SSN, 4)                 AS last4SSN,
        empm.First_Name,
        empm.Last_Name,
        IIF(emp.Eor_Id = 1, 'CAPS', 'PAI') AS EOR,
        emp.Eor_Employee_Id,
        emptype.Employee_Type,
        NULL                               AS Eor_Employee_Garnishment_Id,
        eorgarn.Pr_Vendor_Id,
        'NEW'                              AS oldornew,
        NULL,   --pt.Garnishment_Type,
        NULL,   --0 AS [PRIORITY],
        NULL,   --ISNULL(0,0) AS "Outstanding Credit",
        NULL,   --IIF(eorgarn.Is_Active=1,'Y','N')  AS Active,
        NULL,   --eorgarn.Effective_Date AS "Effective Date",
        NULL,   --eorgarn.Amount_Due_Weekly AS "Amount Due",
        NULL,   --ISNULL(eorgarn.Max_Period_Pct,0) AS "Maximum Period %",
        NULL,   --ISNULL(eorgarn.Minimum_Wage_Multiplier_Weekly,0)  AS "Weekly Minimum Wage Multiplier",
        NULL,   --ISNULL(eorgarn.Minimum_Wage_Multiplier_Bi_Weekly,0) AS "BiWeekly Minimum Wage Multiplier " ,
        NULL,   --ISNULL(eorgarn.Minimum_Wage_Multiplier_Semi_Monthly,0) AS "Semi-Monthly Minimum Wage Multiplier",
        NULL,   --ISNULL(eorgarn.Minimum_Wage_Multiplier_Monthly,0) AS "Monthly Minimum Wage Multiplier",
        NULL,   --ISNULL(eorgarn.Minimum_Wage_Multiplier_Annual,'') AS "Annual Minimum Wage Multiplier",
        NULL,   --vendor.Am_Vendor_No AS "Vendor Number",
        NULL,
        NULL,   --ISNULL(eorgarn.State,'') AS "State",
        NULL,   --eorgarn.Identifier,
        NULL,   --ISNULL(eorgarn.Inactive_Reason,'') AS "Inactive Reason",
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
        AND eorgarn.Garnishment_Type_Id = 4
ORDER BY
    emp.Eor_Employee_Id ASC,
    recordOrder ASC;