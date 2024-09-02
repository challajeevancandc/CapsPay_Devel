CREATE PROCEDURE CapsPay.usp_update_invoice_total
(@P_Invoice_Group_Id BIGINT)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    IF OBJECT_ID('tempdb..#tmp_invoicetotals') IS NOT NULL
        DROP TABLE #tmp_invoicetotals;
    SELECT Invoice_Group_Id,
           SUM(ISNULL(Pay_amount, 0)) AS Pay_amount,
           Invoice_Id
    INTO #tmp_invoicetotals
    FROM
    (
        SELECT invg.Invoice_Group_Id,
               tcg.G_Gross AS Pay_amount,
               inv.Invoice_Id
        FROM CapsPay.Pr_Invoice_Group invg
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Invoice_Id = inv.Invoice_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Batch_Id = pb.Batch_Id
                   AND tch.Is_Deleted = 0
            INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
        WHERE invg.Is_Deleted = 0
              AND tcg.Is_Taxable = 1
              AND tcg.Is_Misc = 0
              AND invg.Invoice_Group_Id = @P_Invoice_Group_Id
        UNION ALL
        -- Expenses
        SELECT invg.Invoice_Group_Id,
               tce.Expense_Amount AS Expense_pay_amount,
               inv.Invoice_Id
        FROM CapsPay.Pr_Invoice_Group invg
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Invoice_Id = inv.Invoice_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Batch_Id = pb.Batch_Id
                   AND tch.Is_Deleted = 0
                   AND tch.Timecard_Type_Id != 5
            INNER JOIN CapsPay.vw_Tc_Expense tce
                ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tce.Is_Deleted = 0
        WHERE invg.Is_Deleted = 0
              AND tce.Is_Taxable = 1
              AND tce.Is_Misc = 0
              AND invg.Invoice_Group_Id = @P_Invoice_Group_Id
        UNION ALL
        --Other Pay
        SELECT invg.Invoice_Group_Id,
               tco.Other_Pay_Total_Gross AS Other_pay_amount,
               inv.Invoice_Id
        FROM CapsPay.Pr_Invoice_Group invg
            LEFT JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                   AND inv.Is_Deleted = 0
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Invoice_Id = inv.Invoice_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Header tch
                ON tch.Batch_Id = pb.Batch_Id
                   AND tch.Is_Deleted = 0
                   AND tch.Timecard_Type_Id != 5
            INNER JOIN CapsPay.vw_Tc_Other_Pay tco
                ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tco.Is_Deleted = 0
        WHERE invg.Is_Deleted = 0
              AND tco.Is_Taxable = 1
              AND tco.Is_Misc = 0
              AND invg.Invoice_Group_Id = @P_Invoice_Group_Id
    ) AS ac
    GROUP BY ac.Invoice_Group_Id,
             ac.Invoice_Id;

    IF OBJECT_ID('tempdb..#invoice_details') IS NOT NULL
        DROP TABLE #invoice_details;

    CREATE TABLE #invoice_details
    (
        invoice_id BIGINT,
        idinvoice BIGINT,
        batch_type VARCHAR(50),
        category_name VARCHAR(100),
        category TINYINT,
        category_order TINYINT,
        item_description VARCHAR(1000),
        sort_order INT,
        amount DECIMAL(18, 2)
    );

    DECLARE @invoice_id BIGINT;
    DECLARE @invoice_count INT;
    DECLARE @increment INT = 1;

    IF EXISTS
    (
        SELECT 1
        FROM CapsPay.Pr_Invoice
        WHERE Invoice_Group_Id = @P_Invoice_Group_Id
              AND Is_Deleted = 0
        GROUP BY Invoice_Group_Id
        HAVING COUNT(Invoice_Id) > 1
    )
    BEGIN

        SET @invoice_count =
        (
            SELECT COUNT(*)
            FROM CapsPay.Pr_Invoice
            WHERE Is_Deleted = 0
                  AND Invoice_Group_Id = @P_Invoice_Group_Id
        );



        WHILE (@increment <= @invoice_count)
        BEGIN

            SELECT @invoice_id = Invoice_Id
            FROM CapsPay.Pr_Invoice
            WHERE Invoice_Group_Id = @P_Invoice_Group_Id
                  AND Is_Deleted = 0
            ORDER BY Invoice_Id ASC OFFSET @increment - 1 ROWS FETCH NEXT 1 ROW ONLY;

            INSERT INTO #invoice_details
            EXEC [CapsPay].[rp_invoice_details] @invoice_id, --@P_Invoice_Id   BIGINT,
                                                0,           --@P_Is_Feedetail SMALLINT,
                                                0,           --@P_Is_Bmp       SMALLINT
                                                0,           --@P_Is_Gtn		INT
                                                0;
            SET @increment = @increment + 1;

        END;
    END;
    ELSE
    BEGIN

        SELECT @invoice_id = Invoice_Id
        FROM CapsPay.Pr_Invoice
        WHERE Invoice_Group_Id = @P_Invoice_Group_Id
              AND Is_Deleted = 0;

        INSERT INTO #invoice_details
        EXEC [CapsPay].[rp_invoice_details] @invoice_id, --@P_Invoice_Id   BIGINT,
                                            0,           --@P_Is_Feedetail SMALLINT,
                                            0,           --@P_Is_Bmp       SMALLINT
                                            0,           --@P_Is_Gtn	
                                            0;
    END;

    -- Update Invoice Amount
    UPDATE invg
    SET invg.Invoice_Amount = invt.pay_amount
    FROM CapsPay.Pr_Invoice_Group invg
        JOIN
        (
            SELECT Invoice_Group_Id,
                   SUM(Pay_amount) AS pay_amount
            FROM
            (
                SELECT Invoice_Group_Id,
                       Pay_amount
                FROM #tmp_invoicetotals
                UNION ALL
                SELECT @P_Invoice_Group_Id,
                       amount AS pay_amount
                FROM #invoice_details
            ) AS a
            GROUP BY Invoice_Group_Id
        ) AS invt
            ON invg.Invoice_Group_Id = invt.Invoice_Group_Id;

    -- Update Invoice Balance 
    UPDATE inv
    SET inv.Invoice_Balance = invt.pay_amount
    FROM CapsPay.Pr_Invoice inv
        JOIN
        (
            SELECT Invoice_Id,
                   SUM(Pay_amount) AS pay_amount
            FROM
            (
                SELECT Invoice_Id,
                       Pay_amount
                FROM #tmp_invoicetotals
                UNION ALL
                SELECT invoice_id,
                       amount AS pay_amount
                FROM #invoice_details
            ) AS a
            GROUP BY Invoice_Id
        ) invt
            ON inv.Invoice_Id = invt.Invoice_Id;

    /* copied from SP:  [CapsPay].[usp_update_invoice_group_on_hold], update credit_terms at preinvoice in addition to invoicing Hold from GL  */
    UPDATE CapsPay.Pr_Invoice
    SET Pr_Invoice.Credit_Terms = COALESCE(   CASE
                                                  WHEN LEN(LTRIM(RTRIM(ISNULL(proj.Credit_Terms, '')))) = 0 THEN
                                                      NULL
                                                  ELSE
                                                      proj.Credit_Terms
                                              END,
                                              cli.Credit_Terms
                                          ),
        Pr_Invoice.Payment_Due_On = DATEADD(
                                               DAY,
                                               CASE
                                                   WHEN TRY_PARSE(LEFT(SUBSTRING(
                                                                                    value,
                                                                                    PATINDEX('%[0-9.-]%', value),
                                                                                    8000
                                                                                ), PATINDEX(
                                                                                               '%[^0-9.-]%',
                                                                                               SUBSTRING(
                                                                                                            value,
                                                                                                            PATINDEX(
                                                                                                                        '%[0-9.-]%',
                                                                                                                        value
                                                                                                                    ),
                                                                                                            8000
                                                                                                        ) + 'X'
                                                                                           ) - 1)AS INT) IS NULL THEN
                                                       0
                                                   ELSE
                                                       TRY_PARSE(LEFT(SUBSTRING(
                                                                                   value,
                                                                                   PATINDEX('%[0-9.-]%', value),
                                                                                   8000
                                                                               ), PATINDEX(
                                                                                              '%[^0-9.-]%',
                                                                                              SUBSTRING(
                                                                                                           value,
                                                                                                           PATINDEX(
                                                                                                                       '%[0-9.-]%',
                                                                                                                       value
                                                                                                                   ),
                                                                                                           8000
                                                                                                       ) + 'X'
                                                                                          ) - 1)AS INT)
                                               END,
                                               Ig.Pay_Date
                                           )
    FROM CapsPay.Pr_Invoice Inv
        JOIN CapsPay.Pr_Invoice_Group Ig
            ON Ig.Invoice_Group_Id = Inv.Invoice_Group_Id
               AND Ig.Is_Deleted = 0
               AND Inv.Is_Deleted = 0
        JOIN [CapsPay].Pa_Batch ba
            ON Inv.Invoice_Id = ba.Invoice_Id
               AND ba.Is_Deleted = 0
        JOIN [CapsPay].Cl_Project proj
            ON ba.Project_Id = proj.Project_Id
               AND proj.Is_Deleted = 0
        JOIN [CapsPay].Cl_Client cli
            ON proj.Client_Id = cli.Client_Id
               AND cli.Is_Deleted = 0
        JOIN [CapsPay].[Su_Lookup] Terms
            ON Terms.Value = COALESCE(   CASE
                                             WHEN LEN(LTRIM(RTRIM(ISNULL(proj.Credit_Terms, '')))) = 0 THEN
                                                 NULL
                                             ELSE
                                                 proj.Credit_Terms
                                         END,
                                         cli.Credit_Terms
                                     )
               AND Terms.Is_Deleted = 0
    WHERE Ig.Invoice_Group_Id = @P_Invoice_Group_Id;

END;
