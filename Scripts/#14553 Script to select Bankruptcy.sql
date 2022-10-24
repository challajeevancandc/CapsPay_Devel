SET QUOTED_IDENTIFIER ON;
SET TRAN ISOLATION LEVEL READ COMMITTED;
SELECT
        RIGHT(empm.SSN, 4)                      AS last4SSN,
        empm.First_Name,
        empm.Last_Name,
        IIF(emp.Eor_Id = 1, 'CAPS', 'PAI')      AS EOR,
        emp.Eor_Employee_Id,
        emptype.Employee_Type,
        eorgarn.Eor_Employee_Garnishment_Id,
        eorgarn.Pr_Vendor_Id,
        'Old'                                   AS oldornew,
        pt.Garnishment_Type,
        eorgarn.[Priority]                      AS [PRIORITY],
        IIF(eorgarn.Is_Active = 1, 'Y', 'N')    AS Active,
        eorgarn.Effective_Date                  AS "Effective Date",
        eorgarn.Pay_Period_Amt                  AS "Period Amount",
        eorgarn.Identifier                      AS "Identifier",
        vendor.Am_Vendor_No                     AS "Vendor Number",
        eorgarn.Employee_Ganishment_Description AS "Description",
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
                )                               AS "Outstanding Credit",
        eorgarn.Inactive_Reason                 AS "Inactive Reason",
        eorgarn.Expiry_Date                     AS "Expiry Date",
        eorgarn.Pay_Period_Exempt_Amt           AS "period Exempt Amount",
        vendor.Vendor_Name                      AS "Vendor Name",
        1                                       AS recordOrder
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
        AND eorgarn.Garnishment_Type_Id = 1
UNION ALL
SELECT
        RIGHT(empm.SSN, 4)                 AS last4SSN,
        empm.First_Name,
        empm.Last_Name,
        IIF(emp.Eor_Id = 1, 'CAPS', 'PAI') AS EOR,
        emp.Eor_Employee_Id,
        emptype.Employee_Type,
        NULL                               AS Eor_Employee_Garnishment_Id,
        eorgarn.Pr_Vendor_Id,
        'NEW'                              AS oldornew,
        NULL,   --    pt.Garnishment_Type,
        NULL,   --	eorgarn.[PRIORITY] AS [PRIORITY],
        NULL,   --	IIF(eorgarn.Is_Active=1,'Y','N') AS Active,
        NULL,   --	eorgarn.Effective_Date AS "Effective Date",
        NULL,   --	eorgarn.Pay_Period_Amt AS "Period Amount",
        NULL,   --	eorgarn.Identifier AS "Identifier",
        NULL,   --    vendor.Am_Vendor_No AS "Vendor Number",
        NULL,   --	eorgarn.Employee_Ganishment_Description AS "Description",
        NULL,   --	ISNULL(eorgarn.Credit_Amt,0) AS "Outstanding Credit",
        NULL,   --    eorgarn.Inactive_Reason AS "Inactive Reason",
        NULL,   --	eorgarn.EXPIRY_DATE AS "Expiry Date",
        NULL,   --	eorgarn.Pay_Period_Exempt_Amt AS "period Exempt Amount",
        NULL,   --	vendor.Vendor_Name AS "Vendor Name",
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
        AND eorgarn.Garnishment_Type_Id = 1
ORDER BY
    emp.Eor_Employee_Id,
    recordOrder;



