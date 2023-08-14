CREATE PROCEDURE [CapsPay].[usp_get_invouce_total_compare](
@P_Invoice_Group_Id BIGINT 
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DROP TABLE IF EXISTS #tmp;
	
    SELECT igt.Report_Id,
           rpt.Report_Name,
           SUM(igt.Invoice_Total) AS inv_total
    INTO #tmp
    FROM CapsPay.Invoice_Group_Totals AS igt WITH (NOLOCK)
        JOIN CapsPay.Rp_Report rpt
            ON rpt.Report_Id = igt.Report_Id
               AND rpt.Is_Deleted = 0
    WHERE igt.Invoice_Group_Id = @P_Invoice_Group_Id
          AND igt.Is_Deleted = 0
    GROUP BY igt.Report_Id,
             rpt.Report_Name;

	DROP TABLE IF EXISTS #tmpfinal
    SELECT Report_Id,
	Report_Name,
	inv_total,
           ISNULL(LEAD(inv_total) OVER (ORDER BY Report_Id), inv_total) AS compare_total
    INTO #tmpfinal
    FROM #tmp;

    SELECT Report_Id,
           Report_Name,
		   inv_total,
		   compare_total
    FROM #tmpfinal
    WHERE compare_total != inv_total;
END;
GO

