SET QUOTED_IDENTIFIER ON;
SET TRAN ISOLATION LEVEL READ COMMITTED;
SELECT
    --empm.SSN,
        RIGHT(empm.SSN, 4)                                                                         AS last4SSN,
        empm.First_Name,
        empm.Last_Name,
        IIF(emp.Eor_Id = 1, 'CAPS', 'PAI')                                                         AS EOR,
        emp.Eor_Employee_Id,
        emptype.Employee_Type,
        eorgarn.Eor_Employee_Garnishment_Id,
        'Old'                                                                                      AS oldornew,
        pt.Garnishment_Type,
        eorgarn.[Priority]                                                                         AS [PRIORITY],
        IIF(eorgarn.Is_Active = 1, 'Y', 'N')                                                       AS Active,
        eorgarn.Identifier,
        eorgarn.Effective_Date                                                                     AS "Effective Date",
        eorgarn.Expiry_Date                                                                        AS "Expiry Date",
        eorgarn.Addl_Standard_Deduction                                                            "Addltional Standard Deduction",
        IIF(eorgarn.Filing_Status = 1,
            'Single',
            IIF(eorgarn.Filing_Status = 2,
                'Married',
                IIF(eorgarn.Filing_Status = 3,
                    'Married Use Single Rate',
                    IIF(eorgarn.Filing_Status = 4, 'Non-resident Alien', eorgarn.Filing_Status)))) AS "Filing Status",
        eorgarn.Received_668D                                                                      AS "668-D Received",
        vendor.Am_Vendor_No                                                                        AS "Vendor Number",
        eorgarn.Employee_Ganishment_Description                                                    AS "Description",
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
                )                                                                                  AS "Outstanding Credit",
        ISNULL(eorgarn.Inactive_Reason, '')                                                        AS "Inactive Reason",
        eorgarn.Pay_Period_Weekly_Exempt_Amount                                                    AS "Weekly Period Exempt amount",
        eorgarn.Pay_Period_Bi_Weekly_Exempt_Amount                                                 AS "Biweekly Period Exempt amount",
        eorgarn.Pay_Period_Semi_Monthly_Exempt_Amount                                              AS "Semi-Monthly Period Exempt amount",
        eorgarn.Pay_Period_Monthly_Exempt_Amount                                                   AS "Monthly Period Exempt amount",
        eorgarn.Pay_Period_Annual_Exempt_Amount                                                    AS "Annual Period Exempt amount",
        eorgarn.Final_Amt                                                                          AS "Final Amount",
		vendor.Vendor_Name                                                                         As "Vender Name",
        1                                                                                          AS recordOrder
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
        AND eorgarn.Garnishment_Type_Id = 2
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
        'New'                              AS oldornew,
        NULL,   --'' AS Garnishment_Type,
        NULL,   --'' AS [PRIORITY],
        NULL,   --NULL AS Active,
        NULL,   --'' AS Identifier,
        NULL,   --'' AS "Effective Date",
        NULL,   --'' AS "Expiry Date",
        NULL,   --0 "Addltional Standard Deduction",
        NULL,   --'' AS "Filing Status",
        NULL,   --'' AS "668-D Received",
        NULL,   --'' AS "Vendor Number",
        NULL,   --'' AS "Description",
        NULL,   --0 AS "Outstanding Credit",
        NULL,   --'' AS "Inactive Reason",
        NULL,   --0  AS "Weekly Period Exempt amount",
        NULL,   --0    AS "Biweekly Period Exempt amount",
        NULL,   --0 AS "Semi-Monthly Period Exempt amount",
        NULL,   --0      AS "Monthly Period Exempt amount",
        NULL,   --0       AS "Annual Period Exempt amount",
        NULL,   --0 AS "Final Amount",
		null,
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
        AND eorgarn.Garnishment_Type_Id = 2
ORDER BY
    emp.Eor_Employee_Id,
    recordOrder;