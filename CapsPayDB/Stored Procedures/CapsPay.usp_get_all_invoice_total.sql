SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE CapsPay.usp_get_all_invoice_total
    @P_Invoice_Group_Id BIGINT,
    @P_Details BIT
AS

/*
--DECLARE @P_Invoice_Group_Id BIGINT = 1206784,
@P_Details =0

EXEC CapsPay.usp_get_all_invoice_total 1047090, NULL; -- bigint

*/

BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;



    SELECT @P_Details = ISNULL(@P_Details, 0);
    DROP TABLE IF EXISTS #tmp_consol_invoice_amounts;
    CREATE TABLE #tmp_consol_invoice_amounts
    (
        Invoice_Group_Id BIGINT,
        G_Gross DECIMAL(20, 2),
        Table_Name VARCHAR(20)
    );


    DROP TABLE IF EXISTS #tmp_invoicetotals;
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

    DROP TABLE IF EXISTS #invoice_details;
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
        amount DECIMAL(18, 2),
        [state] [VARCHAR](2)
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
            (
                invoice_id,
                idinvoice,
                batch_type,
                category_name,
                category,
                category_order,
                item_description,
                sort_order,
                amount,
                state
            )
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

    -------------invoice group amount----------
    INSERT INTO #tmp_consol_invoice_amounts
    (
        Invoice_Group_Id,
        G_Gross,
        Table_Name
    )
    SELECT Invoice_Group_Id,
           SUM(Pay_amount) AS pay_amount,
           a.Table_Name
    FROM
    (
        SELECT Invoice_Group_Id,
               Pay_amount,
               'Invoice_Group_Id' AS Table_Name
        FROM #tmp_invoicetotals
        UNION ALL
        SELECT @P_Invoice_Group_Id,
               amount AS pay_amount,
               'Invoice_Group_Id' AS Table_Name
        FROM #invoice_details
    ) AS a
    GROUP BY Invoice_Group_Id,
             a.Table_Name;

    ------invoice amount------------------
    INSERT INTO #tmp_consol_invoice_amounts
    (
        Invoice_Group_Id,
        G_Gross,
        Table_Name
    )
    SELECT Invoice_Id,
           SUM(Pay_amount) AS pay_amount,
           a.Table_Name
    FROM
    (
        SELECT Invoice_Id,
               Pay_amount,
               'Invoice_Id' AS Table_Name
        FROM #tmp_invoicetotals
        UNION ALL
        SELECT invoice_id,
               amount AS pay_amount,
               'Invoice_Id' AS Table_Name
        FROM #invoice_details
    ) AS a
    GROUP BY Invoice_Id,
             a.Table_Name;

    IF @P_Details = 1
    BEGIN
        SELECT DISTINCT
               Invoice_Group_Id AS InvoiceGroup,
               G_Gross AS invoiceAmount,
               Table_Name AS TableName
        FROM #tmp_consol_invoice_amounts
        ORDER BY Invoice_Group_Id;
    END;
    ELSE
    BEGIN
        SELECT G_Gross AS invoiceAmount
        FROM #tmp_consol_invoice_amounts
        WHERE Table_Name = 'Invoice_Group_Id';
    END;




END;
