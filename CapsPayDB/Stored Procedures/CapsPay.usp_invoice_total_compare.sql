SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_invoice_total_compare]
(
    @P_Invoice_Group_Id BIGINT,
    @P_User_Id INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    INSERT INTO CapsPay.Pr_Gtn_Invoice_Log
    (
        Invoice_Group_Id,
        Process_Type,
        Process_Start_Time,
        Updated_By,
        Check_Print_Date,
        Approval_Status
    )
    VALUES
    (   @P_Invoice_Group_Id,           -- Invoice_Group_Id - bigint
        'Invoicetotalcompare - Start', -- Process_Type - varchar(30)
        GETDATE(),                     -- Process_Start_Time - datetime
        @P_User_Id,                    -- Updated_By - int
        NULL,                          -- Check_Print_Date - date
        NULL                           -- Approval_Status - tinyint
        )

    DROP TABLE IF EXISTS #tmpbatch;
    SELECT igt.Invoice_Group_Totals_Id,
           ROW_NUMBER() OVER (PARTITION BY igt.Report_Id,
                                           igt.Sub_Report_Id
                              ORDER BY igt.Invoice_Group_Totals_Id DESC
                             ) AS rownum
    INTO #tmpbatch
    FROM CapsPay.Invoice_Group_Totals AS igt WITH (NOLOCK)
    WHERE igt.Invoice_Group_Id = @P_Invoice_Group_Id
          AND igt.Is_Deleted = 0
    --AND igt.Report_Id IN ( 391, 670 )


    DROP TABLE IF EXISTS #tmp;
    CREATE TABLE #tmp
    (
        Report_Id INT,
        SP_Name VARCHAR(200),
        Report_Name VARCHAR(100),
        inv_total DECIMAL(18, 2),
        Invoice_Group_Id BIGINT,
        Batch_Id BIGINT
    );
    --  INSERT INTO #tmp
    --  (
    --      Report_Id,
    --      SP_Name,
    --      Report_Name,
    --      inv_total,
    --Invoice_Group_Id,
    --Batch_Id
    --  )
    --  SELECT rpt.Report_Id,
    --         igt.SP_Name,
    --         rpt.Report_Name,
    --         igt.Invoice_Total AS inv_total,
    --   igt.Invoice_Group_Id,
    --   pb.Batch_Id
    --  FROM CapsPay.Invoice_Group_Totals AS igt WITH (NOLOCK)
    --JOIN CapsPay.Pr_Invoice inv	
    --	ON inv.Invoice_Group_Id = igt.Invoice_Group_Id
    --		AND inv.Is_Deleted=0
    --JOIN CapsPay.Pa_Batch pb
    --	ON pb.Invoice_Id = inv.Invoice_Id
    --		AND pb.Is_Deleted=0
    --      JOIN CapsPay.Rp_Report rpt
    --          ON rpt.Report_Id = igt.Report_Id
    --             AND rpt.Is_Deleted = 0
    --  WHERE igt.Invoice_Group_Id = @P_Invoice_Group_Id
    --        AND igt.Is_Deleted = 
    --        AND rpt.Report_Id NOT IN ( 391, 670 )
    --  GROUP BY rpt.Report_Id,
    --           igt.SP_Name,
    --           rpt.Report_Name,
    --           igt.Invoice_Total,
    --           igt.Sub_Report_Id,
    --	 igt.Invoice_Group_Id,
    --	 pb.Batch_Id;

    INSERT INTO #tmp
    (
        Report_Id,
        SP_Name,
        Report_Name,
        inv_total,
        Invoice_Group_Id,
        Batch_Id
    )
    SELECT rpt.Report_Id,
           igt.SP_Name,
           rpt.Report_Name,
           igt.Invoice_Total AS inv_total,
           igt.Invoice_Group_Id,
           pb.Batch_Id
    FROM #tmpbatch t
        JOIN CapsPay.Invoice_Group_Totals AS igt WITH (NOLOCK)
            ON igt.Invoice_Group_Totals_Id = t.Invoice_Group_Totals_Id
               AND igt.Is_Deleted = 0
        JOIN CapsPay.Pr_Invoice inv
            ON inv.Invoice_Group_Id = igt.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        JOIN CapsPay.Pa_Batch pb
            ON pb.Invoice_Id = inv.Invoice_Id
               AND pb.Is_Deleted = 0
        JOIN CapsPay.Rp_Report rpt
            ON rpt.Report_Id = igt.Report_Id
               AND rpt.Is_Deleted = 0
    WHERE igt.Invoice_Group_Id = @P_Invoice_Group_Id
          AND igt.Is_Deleted = 0
          --AND rpt.Report_Id  IN ( 391, 670 )
          AND t.rownum = 1
    GROUP BY rpt.Report_Id,
             igt.SP_Name,
             rpt.Report_Name,
             igt.Invoice_Total,
             igt.Sub_Report_Id,
             igt.Invoice_Group_Id,
             pb.Batch_Id;;


    DROP TABLE IF EXISTS #tmpinvoicetotal;
    SELECT Report_Id,
           Report_Name,
           SUM(inv_total) AS invoice_total,
           Invoice_Group_Id,
           Batch_Id
    INTO #tmpinvoicetotal
    FROM #tmp
    GROUP BY Report_Id,
             Report_Name,
             Invoice_Group_Id,
             Batch_Id;

    DROP TABLE IF EXISTS #tmpfinal;
    SELECT Report_Id,
           Report_Name,
           invoice_total,
           ISNULL(LEAD(SUM(invoice_total)) OVER (ORDER BY Report_Id), invoice_total) AS compare_total,
           Invoice_Group_Id,
           Batch_Id
    INTO #tmpfinal
    FROM #tmpinvoicetotal
    GROUP BY Report_Id,
             Report_Name,
             invoice_total,
             Invoice_Group_Id,
             Batch_Id;

    DROP TABLE IF EXISTS #tmpresult;
    SELECT Report_Id,
           Report_Name,
           #tmpfinal.invoice_total,
           compare_total,
           Invoice_Group_Id,
           Batch_Id
    INTO #tmpresult
    FROM #tmpfinal
    WHERE compare_total != #tmpfinal.invoice_total;


    BEGIN TRY

        --BEGIN TRANSACTION preDelete;

        --UPDATE invgt
        --SET invgt.Is_Deleted=1,invgt.Updated_On=GETDATE()
        --FROM CapsPay.Invoice_Group_Totals invgt
        --WHERE invgt.Invoice_Group_Id=@P_Invoice_Group_Id

        --UPDATE invmsg
        --SET invmsg.Is_Deleted=1
        --FROM CapsPay.Pr_Invoice_Messages invmsg
        --WHERE invmsg.Message LIKE '%HAS AN INVOICE TOTAL MISMATCH%'
        --AND invmsg.Is_Deleted=0

        --COMMIT TRANSACTION preDelete;

        BEGIN TRANSACTION Invoice_Group_Totals;

        --UPDATE invgt
        --SET invgt.Is_Deleted=1,invgt.Updated_On=GETDATE()
        --FROM CapsPay.Invoice_Group_Totals invgt
        --WHERE invgt.Invoice_Group_Id=@P_Invoice_Group_Id
        --AND invgt.Is_Deleted=0

        UPDATE invmsg
        SET invmsg.Is_Deleted = 1
        FROM CapsPay.Pr_Invoice_Messages invmsg
        WHERE invmsg.Message LIKE '%HAS AN INVOICE TOTAL MISMATCH%'
              AND invmsg.Is_Deleted = 0
              AND invmsg.Invoice_Group_Id = @P_Invoice_Group_Id

        UPDATE invm
        SET invm.Is_Deleted = 1
        FROM CapsPay.Pr_Invoice_Messages invm
        WHERE invm.Message LIKE '%REGENERATE REPORTS TO DISPLAY INVOICE MISMATCH IN BATCH ENTRY AUDIT%'
              AND invm.Is_Deleted = 0
              AND invm.Invoice_Group_Id = @P_Invoice_Group_Id;



        INSERT INTO CapsPay.Pr_Invoice_Messages
        (
            Invoice_Id,
            Invoice_Sheet_Id,
            Message_Type,
            Message,
            Is_Deleted,
            Created_On,
            Created_By,
            Invoice_Group_Id,
            Severity
        )
        SELECT DISTINCT
               NULL AS Invoice_Id,
               NULL AS Invoice_Sheet_Id,
               'GTN' AS Message_Type,
               CONCAT('Batch ', ' - ', t.Batch_Id, ' HAS AN INVOICE TOTAL MISMATCH') AS Message,
               0 AS Is_Deleted,
               GETDATE() AS Created_On,
               @P_User_Id AS Created_By,
               @P_Invoice_Group_Id AS Invoice_Group_Id,
               'E' AS Severity
        FROM #tmpresult t
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM CapsPay.Pr_Invoice_Messages invt
            WHERE invt.Invoice_Group_Id = t.Invoice_Group_Id
                  AND invt.Message LIKE '%HAS AN INVOICE TOTAL MISMATCH%'
                  AND invt.Is_Deleted = 0
                  AND invt.Invoice_Group_Id = @P_Invoice_Group_Id
        )
        INSERT INTO CapsPay.Pr_Invoice_Messages
        (
            Invoice_Id,
            Invoice_Sheet_Id,
            Message_Type,
            Message,
            Is_Deleted,
            Created_On,
            Created_By,
            Invoice_Group_Id,
            Severity
        )
        SELECT DISTINCT
               NULL AS Invoice_Id,
               NULL AS Invoice_Sheet_Id,
               'GTN' AS Message_Type,
               'REGENERATE REPORTS TO DISPLAY INVOICE MISMATCH IN BATCH ENTRY AUDIT' AS Message,
               0 AS Is_Deleted,
               GETDATE() AS Created_On,
               @P_User_Id AS Created_By,
               @P_Invoice_Group_Id AS Invoice_Group_Id,
               'E' AS Severity
        FROM #tmpresult t1
        WHERE NOT EXISTS
        (
            SELECT 1
            FROM CapsPay.Pr_Invoice_Messages invt
            WHERE invt.Invoice_Group_Id = t1.Invoice_Group_Id
                  AND invt.Message LIKE 'REGENERATE REPORTS TO DISPLAY INVOICE MISMATCH IN BATCH ENTRY AUDIT'
                  AND invt.Is_Deleted = 0
                  AND invt.Invoice_Group_Id = @P_Invoice_Group_Id
        )


        IF (EXISTS
        (
            SELECT DISTINCT
                   t1.Invoice_Group_Id
            FROM #tmpresult t1
            WHERE t1.Invoice_Group_Id = @P_Invoice_Group_Id
        )
           )
        BEGIN
            UPDATE ig
            SET ig.Is_Invoice_Total_Mismatch = 1
            FROM CapsPay.Pr_Invoice_Group ig
            WHERE Invoice_Group_Id = @P_Invoice_Group_Id
                  AND ig.Is_Deleted = 0
        END
        ELSE
        BEGIN
            UPDATE ig
            SET ig.Is_Invoice_Total_Mismatch = 0
            FROM CapsPay.Pr_Invoice_Group ig
            WHERE Invoice_Group_Id = @P_Invoice_Group_Id
                  AND ig.Is_Deleted = 0
        END

        COMMIT TRANSACTION Invoice_Group_Totals;
    END TRY
    BEGIN CATCH
        --ROLLBACK TRANSACTION preDelete;
        ROLLBACK TRANSACTION Invoice_Group_Totals;
        THROW;
    END CATCH;

    INSERT INTO CapsPay.Pr_Gtn_Invoice_Log
    (
        Invoice_Group_Id,
        Process_Type,
        Process_Start_Time,
        Updated_By,
        Check_Print_Date,
        Approval_Status
    )
    VALUES
    (   @P_Invoice_Group_Id,         -- Invoice_Group_Id - bigint
        'Invoicetotalcompare - End', -- Process_Type - varchar(30)
        GETDATE(),                   -- Process_Start_Time - datetime
        @P_User_Id,                  -- Updated_By - int
        NULL,                        -- Check_Print_Date - date
        NULL                         -- Approval_Status - tinyint
        )

    DROP TABLE IF EXISTS #tmpbatch;
    DROP TABLE IF EXISTS #tmp;
    DROP TABLE IF EXISTS #tmpinvoicetotal;
    DROP TABLE IF EXISTS #tmpfinal;
    DROP TABLE IF EXISTS #tmpresult;


END;
GO