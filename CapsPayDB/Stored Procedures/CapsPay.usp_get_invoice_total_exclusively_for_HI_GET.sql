SET QUOTED_IDENTIFIER ON

GO

SET ANSI_NULLS ON

GO
CREATE PROCEDURE CapsPay.usp_get_invoice_total_exclusively_for_HI_GET
(@P_Invoice_Group_Id BIGINT)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


    DROP TABLE IF EXISTS #tmp_invoicetotals;

    DROP TABLE IF EXISTS #tmp_ig_employee_states;

    CREATE TABLE #tmp_ig_employee_states
    (
        eor_employee_id BIGINT,
        state VARCHAR(15),
        pay_sheet_id BIGINT,
        is_work_state BIT
            DEFAULT (0),
        [Eor_Id] [TINYINT] NULL,
        based_on_location VARCHAR(10),
    );


    DROP TABLE IF EXISTS #tmp_keys;
    CREATE TABLE #tmp_keys
    (
        Invoice_Group_Id BIGINT,
        Pay_amount DECIMAL(20, 6),
        Invoice_Id BIGINT,
        work_state VARCHAR(15),
        Timecard_Gross_Id BIGINT,
        Eor_Employee_Id INT
    );

    INSERT INTO #tmp_keys
    (
        Invoice_Group_Id,
        Pay_amount,
        Invoice_Id,
        work_state,
        Timecard_Gross_Id,
        Eor_Employee_Id
    )
    SELECT DISTINCT
           invg.Invoice_Group_Id,
           tcg.G_Gross AS Pay_amount,
           inv.Invoice_Id,
           tcg.Work_State,
           tcg.Timecard_Gross_Id,
           tch.Eor_Employee_Id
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
        INNER JOIN CapsPay.Cl_Project_Location proj_loc
            ON proj_loc.Project_Location_Id = ISNULL(tcg.Project_Location_Id, tch.Project_Location_Id)
               AND proj_loc.Is_Deleted = 0
        INNER JOIN CapsPay.Su_Location loc
            ON loc.Location_Id = COALESCE(tcg.Location_Id, proj_loc.Location_Id, tch.Location_Id)
               AND loc.Is_Deleted = 0
    WHERE invg.Is_Deleted = 0
          AND tcg.Is_Taxable = 1
          AND tcg.Is_Misc = 0
          AND invg.Invoice_Group_Id = @P_Invoice_Group_Id
          AND COALESCE(proj_loc.State, loc.State) = 'HI';

    ---------------- Expenses--------------
    INSERT INTO #tmp_keys
    (
        Invoice_Group_Id,
        Pay_amount,
        Invoice_Id,
        work_state,
        Timecard_Gross_Id,
        Eor_Employee_Id
    )
    SELECT DISTINCT
           invg.Invoice_Group_Id,
           tce.Expense_Amount AS Pay_amount,
           inv.Invoice_Id,
           tce.Work_State,
           tce.Timecard_Expense_Id AS Timecard_Gross_Id,
           tch.Eor_Employee_Id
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
        INNER JOIN CapsPay.Cl_Project_Location proj_loc
            ON proj_loc.Project_Location_Id = ISNULL(tce.Project_Location_Id, tch.Project_Location_Id)
               AND proj_loc.Is_Deleted = 0
        INNER JOIN CapsPay.Su_Location loc
            ON loc.Location_Id = COALESCE(tce.Location_Id, proj_loc.Location_Id, tch.Location_Id)
               AND loc.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Invoice_Group_Id = invg.Invoice_Group_Id
               AND ps.Is_Deleted = 0
    WHERE invg.Is_Deleted = 0
          AND tce.Is_Taxable = 1
          AND tce.Is_Misc = 0
          AND invg.Invoice_Group_Id = @P_Invoice_Group_Id
          AND COALESCE(proj_loc.State, loc.State) = 'HI';



    ------- Other Pay-------------  
    INSERT INTO #tmp_keys
    (
        Invoice_Group_Id,
        Pay_amount,
        Invoice_Id,
        work_state,
        Timecard_Gross_Id,
        Eor_Employee_Id
    )
    SELECT DISTINCT
           invg.Invoice_Group_Id,
           tco.Other_Pay_Total_Gross AS Pay_amount,
           inv.Invoice_Id,
           tco.Work_State,
           tco.Timecard_Other_Pay_Id AS Timecard_Gross_Id,
           tch.Eor_Employee_Id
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
        INNER JOIN CapsPay.Cl_Project_Location proj_loc
            ON proj_loc.Project_Location_Id = tch.Project_Location_Id
               AND proj_loc.Is_Deleted = 0
        INNER JOIN CapsPay.Su_Location loc
            ON loc.Location_Id = COALESCE(proj_loc.Location_Id, tch.Location_Id)
               AND loc.Is_Deleted = 0
    WHERE invg.Is_Deleted = 0
          AND tco.Is_Taxable = 1
          AND tco.Is_Misc = 0
          AND invg.Invoice_Group_Id = @P_Invoice_Group_Id
          AND COALESCE(proj_loc.State, loc.State) = 'HI';



    SELECT Invoice_Group_Id,
           SUM(ISNULL(Pay_amount, 0)) AS Pay_amount,
           Invoice_Id
    INTO #tmp_invoicetotals
    FROM #tmp_keys ac
    GROUP BY ac.Invoice_Group_Id,
             ac.Invoice_Id;


    INSERT INTO #tmp_ig_employee_states
    (
        eor_employee_id,
        state,
        pay_sheet_id,
        is_work_state,
        Eor_Id,
        based_on_location
    )
    ----res state -----------
    SELECT DISTINCT
           ps.Eor_Employee_Id,
           eor_emp_addr.State,
           ps.Pay_Sheet_Id,
           IIF(eor_emp_addr.State = 'CA', 1, 0) AS is_work_state,
           ig.Eor_Id,
           'Residence'
    FROM CapsPay.Ps_Pay_Sheet ps
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
        INNER JOIN #tmp_keys tcg
            ON tcg.Eor_Employee_Id = ps.Eor_Employee_Id
        LEFT JOIN CapsPay.Eo_Eor_Employee_Address eor_emp_addr
            ON ps.Eor_Employee_Address_Res_Id = eor_emp_addr.Eor_Employee_Address_Id
    WHERE ps.Invoice_Group_Id = @P_Invoice_Group_Id
          AND eor_emp_addr.Is_Deleted = 0
          AND ps.Is_Deleted = 0
    UNION -- work states  
    SELECT DISTINCT
           ps.Eor_Employee_Id,
           tcg.work_state,
           ps.Pay_Sheet_Id,
           IIF(tcg.work_state = 'HI', 1, 0) AS is_work_state,
           ig.Eor_Id,
           'work'
    FROM CapsPay.Ps_Pay_Sheet ps
        INNER JOIN #tmp_keys tcg
            ON tcg.Invoice_Group_Id = ps.Invoice_Group_Id
               AND tcg.Eor_Employee_Id = ps.Eor_Employee_Id
        INNER JOIN CapsPay.Pr_Invoice_Group ig
            ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
               AND ig.Is_Deleted = 0
    WHERE ps.Is_Deleted = 0
    GROUP BY ps.Eor_Employee_Id,
             tcg.work_state,
             ps.Pay_Sheet_Id,
             IIF(tcg.work_state = 'HI', 1, 0),
             ig.Eor_Id;


    IF OBJECT_ID('tempdb..#invoice_details') IS NOT NULL
        DROP TABLE #invoice_details;

    DROP TABLE IF EXISTS #invoice_details_HI;
    CREATE TABLE #invoice_details_HI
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

            INSERT INTO #invoice_details_HI
            EXEC [CapsPay].[rp_invoice_details] @invoice_id, --@P_Invoice_Id   BIGINT,  
                                                     0,           --@P_Is_Feedetail SMALLINT,  
                                                     0,           --@P_Is_Bmp       SMALLINT  
                                                     0,           --@P_Is_Gtn  INT  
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

        INSERT INTO #invoice_details_HI
        EXEC [CapsPay].[rp_invoice_details] @invoice_id, --@P_Invoice_Id   BIGINT,  
                                                 0,           --@P_Is_Feedetail SMALLINT,  
                                                 0,           --@P_Is_Bmp       SMALLINT  
                                                 0,           --@P_Is_Gtn   
                                                 0;
    END;
    INSERT INTO #invoice_details
    SELECT DISTINCT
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
    FROM #invoice_details_HI
    WHERE (
              ISNULL(state, '') = ''
              OR state = 'HI'
          );

    IF EXISTS
    (
        SELECT 1
        FROM #tmp_ig_employee_states rs
        WHERE based_on_location = 'Residence'
              AND state = 'CA'
              AND EXISTS
        (
            SELECT 1
            FROM #tmp_ig_employee_states ws
            WHERE ws.eor_employee_id = rs.eor_employee_id
                  AND based_on_location = 'work'
                  AND state = 'HI'
                  AND Eor_Id = 1
        )
    )
    BEGIN
        INSERT INTO #invoice_details
        SELECT DISTINCT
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
        FROM #invoice_details_HI
        WHERE ISNULL(state, '') = 'CA'
              AND item_description IN ( 'California State Unemployment Tax - CA', 'SUPPLEMENTAL FUTA - CA' );
    END;

    IF EXISTS
    (
        SELECT 1
        FROM #tmp_ig_employee_states
        WHERE state = 'HI'
              AND Eor_Id = 3
              AND based_on_location = 'work'
              AND NOT EXISTS
        (
            SELECT 1
            FROM #tmp_ig_employee_states
            WHERE state = 'HI'
                  AND Eor_Id = 3
                  AND based_on_location = 'Residence'
        )
    )
    BEGIN
        INSERT INTO #invoice_details
        SELECT DISTINCT
               invoice_id,
               idinvoice,
               batch_type,
               category_name,
               category,
               category_order,
               item_description,
               sort_order,
               amount,
               hi.state
        FROM #invoice_details_HI hi
            JOIN #tmp_ig_employee_states ws
                ON ws.state = hi.state
        WHERE item_description LIKE '%State Unemployment Tax%'
        UNION
        SELECT DISTINCT
               invoice_id,
               idinvoice,
               batch_type,
               category_name,
               category,
               category_order,
               item_description,
               sort_order,
               amount,
               hi.state
        FROM #invoice_details_HI hi
            JOIN #tmp_ig_employee_states ws
                ON ws.state = hi.state
        WHERE hi.category_name = 'Workers Compensation';
    END;

    DROP TABLE IF EXISTS #invoice_details_consol;
    SELECT DISTINCT
           *
    INTO #invoice_details_consol
    FROM #invoice_details;


    IF EXISTS (SELECT 1 FROM #tmp_keys)
    BEGIN
        SELECT invt.pay_amount AS invoiceHiAmount
        FROM CapsPay.Pr_Invoice_Group invg
            JOIN
            (
                SELECT Invoice_Group_Id,
                       SUM(ISNULL(Pay_amount, 0.00)) AS pay_amount
                FROM
                (
                    SELECT Invoice_Group_Id,
                           Pay_amount
                    FROM #tmp_invoicetotals
                    UNION ALL
                    SELECT @P_Invoice_Group_Id,
                           amount AS pay_amount
                    FROM #invoice_details_consol
                ) AS a
                GROUP BY Invoice_Group_Id
            ) AS invt
                ON invg.Invoice_Group_Id = invt.Invoice_Group_Id;
    END;
    ELSE
    BEGIN
        SELECT 0.000 AS invoiceHiAmount;
    END;

-- Update Invoice Amount  
/*  
        UPDATE invg  
        SET    invg.Invoice_Amount = invt.pay_amount  
        FROM   CapsPay.Pr_Invoice_Group invg  
               JOIN (   SELECT   Invoice_Group_Id ,  
                                 SUM(Pay_amount) AS pay_amount  
                        FROM     (   SELECT Invoice_Group_Id ,  
                                            Pay_amount  
                                     FROM   #tmp_invoicetotals  
                                     UNION ALL  
                                     SELECT @P_Invoice_Group_Id ,  
                                            amount AS pay_amount  
                                     FROM   #invoice_details  
                                 ) AS a  
                        GROUP BY Invoice_Group_Id  
                    ) AS invt ON invg.Invoice_Group_Id = invt.Invoice_Group_Id;  
  
        -- Update Invoice Balance   
        UPDATE inv  
        SET    inv.invoice_balance = invt.pay_amount  
        FROM   CapsPay.Pr_Invoice inv  
                JOIN (   SELECT   Invoice_Id ,  
        SUM(Pay_amount) AS pay_amount  
     FROM     (   SELECT Invoice_Id ,  
          Pay_amount  
         FROM   #tmp_invoicetotals  
         UNION ALL  
         SELECT Invoice_Id ,  
          amount AS pay_amount  
         FROM   #invoice_details  
        ) AS a  
     GROUP BY Invoice_Id  
    ) invt ON inv.invoice_id = invt.invoice_id;  
  
    /* copied from SP:  [CapsPay].[usp_update_invoice_group_on_hold], update credit_terms at preinvoice in addition to invoicing Hold from GL  */  
     UPDATE  capspay.Pr_Invoice  
    SET     pr_invoice.credit_terms = COALESCE(CASE WHEN LEN(LTRIM(RTRIM(ISNULL(proj.credit_terms,  
                '')))) = 0  
              THEN NULL  
              ELSE proj.credit_terms  
             END, cli.credit_terms),  
    pr_invoice.payment_due_on = DATEADD(DAY,  
             CASE WHEN TRY_PARSE( LEFT(SUBSTRING(value, PATINDEX('%[0-9.-]%', value), 8000), PATINDEX('%[^0-9.-]%', SUBSTRING(value, PATINDEX('%[0-9.-]%', value), 8000)  
                                       + 'X') - 1) AS INT) IS NULL  
               THEN 0  
               ELSE  
               TRY_PARSE( LEFT(SUBSTRING(value, PATINDEX('%[0-9.-]%', value), 8000), PATINDEX('%[^0-9.-]%', SUBSTRING(value, PATINDEX('%[0-9.-]%', value), 8000)  
                                      + 'X') - 1) AS INT)  
             END, Ig.pay_date)  
    FROM    Capspay.Pr_Invoice Inv  
    JOIN Capspay.Pr_Invoice_Group Ig ON Ig.invoice_group_id = Inv.invoice_group_id  
             AND Ig.is_deleted = 0  
             AND Inv.is_deleted = 0  
    JOIN [Capspay].Pa_Batch ba ON inv.invoice_id = ba.invoice_id  
            AND ba.is_deleted = 0  
    JOIN [Capspay].Cl_Project proj ON ba.project_id = proj.project_id  
             AND proj.is_deleted = 0  
    JOIN [capspay].Cl_Client cli ON proj.client_id = cli.client_id  
            AND cli.is_deleted = 0  
    JOIN [CapsPay].[Su_Lookup] Terms ON Terms.value = COALESCE(CASE  
                WHEN LEN(LTRIM(RTRIM(ISNULL(proj.credit_terms,  
                '')))) = 0  
                THEN NULL  
                ELSE proj.credit_terms  
                END,  
                cli.credit_terms)  
             AND Terms.is_deleted = 0  
    WHERE   ig.invoice_group_id = @P_Invoice_Group_Id;   
    */

END;