CREATE PROCEDURE [CapsPay].[usp_get_invoice_total_compare](
@P_Invoice_Group_Id BIGINT ,
        @P_User_Id INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    DROP TABLE IF EXISTS #tmpbatch;
    SELECT rpt.Report_Id,
           igt.Invoice_Group_Id,
           igt.SP_Name,
           igt.Invoice_Total AS inv_total,
           RANK() OVER (PARTITION BY rpt.Report_Name ORDER BY igt.Sub_Report_Id) AS rankF
    INTO #tmpbatch
    FROM CapsPay.Invoice_Group_Totals AS igt WITH (NOLOCK)
        JOIN CapsPay.Rp_Report rpt
            ON rpt.Report_Id = igt.Report_Id
               AND rpt.Is_Deleted = 0
        JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Invoice_Group_Id = igt.Invoice_Group_Id
               AND ps.Is_Deleted = 0
    WHERE igt.Invoice_Group_Id = @P_Invoice_Group_Id
          AND igt.Is_Deleted = 0
          AND rpt.Report_Id IN ( 391, 670 )
    GROUP BY rpt.Report_Id,
             rpt.Report_Name,
             igt.Invoice_Group_Id,
             igt.SP_Name,
             igt.Invoice_Total,
             igt.Sub_Report_Id;


    DROP TABLE IF EXISTS #tmp;

    CREATE TABLE #tmp
    (
        Report_Id INT,
        SP_Name VARCHAR(200),
        Report_Name VARCHAR(100),
        inv_total DECIMAL(18, 2),
        Ssn_masked VARCHAR(12),
        Payee VARCHAR(100),
		Invoice_Group_Id BIGINT
    );
    INSERT INTO #tmp
    (
        Report_Id,
        SP_Name,
        Report_Name,
        inv_total,
        Ssn_masked,
        Payee,
		Invoice_Group_Id
    )
    SELECT rpt.Report_Id,
           igt.SP_Name,
           rpt.Report_Name,
           igt.Invoice_Total AS inv_total,
           'xxx-xx-' + SUBSTRING(ps.Ssn, 6, 4) AS Ssn_masked,
           (ISNULL(CONCAT(ps.Last_Name, ', '), '')) + ISNULL((ps.First_Name), '')
           + (ISNULL(CONCAT(' ', ps.Middle_Initial), '')) AS Payee,
		   igt.Invoice_Group_Id
    FROM CapsPay.Invoice_Group_Totals AS igt WITH (NOLOCK)
        JOIN CapsPay.Rp_Report rpt
            ON rpt.Report_Id = igt.Report_Id
               AND rpt.Is_Deleted = 0
        JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Invoice_Group_Id = igt.Invoice_Group_Id
               AND ps.Is_Deleted = 0
    WHERE igt.Invoice_Group_Id = @P_Invoice_Group_Id
          AND igt.Is_Deleted = 0
          AND rpt.Report_Id NOT IN ( 391, 670 )
    GROUP BY rpt.Report_Id,
             igt.SP_Name,
             rpt.Report_Name,
             igt.Invoice_Total,
             'xxx-xx-' + SUBSTRING(ps.Ssn, 6, 4),
             (ISNULL(CONCAT(ps.Last_Name, ', '), '')) + ISNULL((ps.First_Name), '')
             + (ISNULL(CONCAT(' ', ps.Middle_Initial), '')),
             igt.Sub_Report_Id,
			 igt.Invoice_Group_Id;

    INSERT INTO #tmp
    (
        Report_Id,
        SP_Name,
        Report_Name,
        inv_total,
        Ssn_masked,
        Payee,
		Invoice_Group_Id
    )
    SELECT rpt.Report_Id,
           #tmpbatch.SP_Name,
           rpt.Report_Name,
           inv_total AS inv_total,
           'xxx-xx-' + SUBSTRING(ps.Ssn, 6, 4) AS Ssn_masked,
           (ISNULL(CONCAT(ps.Last_Name, ', '), '')) + ISNULL((ps.First_Name), '')
           + (ISNULL(CONCAT(' ', ps.Middle_Initial), '')) AS Payee,
		   #tmpbatch.Invoice_Group_Id
    FROM #tmpbatch
        JOIN CapsPay.Rp_Report rpt
            ON rpt.Report_Id = #tmpbatch.Report_Id
               AND rpt.Is_Deleted = 0
        JOIN CapsPay.Ps_Pay_Sheet ps
            ON ps.Invoice_Group_Id = #tmpbatch.Invoice_Group_Id
               AND ps.Is_Deleted = 0
    WHERE #tmpbatch.Invoice_Group_Id = 1045854
          AND rpt.Report_Id IN ( 391, 670 )
    GROUP BY rpt.Report_Id,
             rpt.Report_Name,
             inv_total,
             #tmpbatch.SP_Name,
             'xxx-xx-' + SUBSTRING(ps.Ssn, 6, 4),
             (ISNULL(CONCAT(ps.Last_Name, ', '), '')) + ISNULL((ps.First_Name), '')
             + (ISNULL(CONCAT(' ', ps.Middle_Initial), '')),
			 #tmpbatch.Invoice_Group_Id;
    DROP TABLE IF EXISTS #tmpinvoicetotal;
    SELECT Report_Id,
           Report_Name,
           SUM(inv_total) AS invoice_total,
           Ssn_masked,
           Payee,
		   Invoice_Group_Id
    INTO #tmpinvoicetotal
    FROM #tmp
    GROUP BY Report_Id,
             Report_Name,
             Ssn_masked,
             Payee,
			 Invoice_Group_Id;
    DROP TABLE IF EXISTS #tmpfinal;
    SELECT Report_Id,
           Report_Name,
           invoice_total,
           ISNULL(LEAD(SUM(invoice_total)) OVER (ORDER BY Report_Id), invoice_total) AS compare_total,
           Ssn_masked,
           Payee,
		   Invoice_Group_Id
    INTO #tmpfinal
    FROM #tmpinvoicetotal
    GROUP BY Report_Id,
             Report_Name,
             invoice_total,
             Ssn_masked,
             Payee,
			 Invoice_Group_Id;

	DROP TABLE IF EXISTS #tmpresult;
	SELECT Report_Id,
           Report_Name,
           #tmpfinal.invoice_total,
           compare_total,
		   Ssn_masked,
		   Payee,
		   Invoice_Group_Id
		   INTO #tmpresult
    FROM #tmpfinal
    WHERE compare_total != #tmpfinal.invoice_total;

    BEGIN TRY
        BEGIN TRANSACTION Invoice_Group_Totals;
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
               NULL,                                                                     -- Invoice_Id - bigint
               NULL,                                                                     -- Invoice_Sheet_Id - int
               'GTN',                                                                    -- Message_Type - varchar(50)
               CONCAT(Ssn_masked, ' - ', Payee, ' - ', 'HAS AN INVOICE TOTAL MISMATCH'), -- Message - varchar(255)
               0,                                                                        -- Is_Deleted - bit
               GETDATE(),                                                                -- Created_On - datetime
               @P_User_Id,                                                               -- Created_By - int
               @P_Invoice_Group_Id,                                                      -- Invoice_Group_Id - bigint
               'E'                                                                       -- Severity - varchar(3)
        FROM #tmpresult;

		 UPDATE ig
		  SET ig.Is_Invoice_Total_Mismatch=1
		   FROM CapsPay.Pr_Invoice_Group ig
		  WHERE Invoice_Group_Id=@P_Invoice_Group_Id
		  AND EXISTS
		  (
		  SELECT DISTINCT t1.Invoice_Group_Id
        FROM #tmpresult t1
		WHERE t1.Invoice_Group_Id=ig.Invoice_Group_Id
		  )

        COMMIT TRANSACTION Invoice_Group_Totals;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION Invoice_Group_Totals;
        THROW;
    END CATCH;


    
END;
GO

