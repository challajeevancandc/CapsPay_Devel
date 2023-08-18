CREATE PROCEDURE [CapsPay].[usp_get_invoice_total_compare]( @P_Invoice_Group_Id BIGINT ,
@P_User_Id INT )
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DROP TABLE IF EXISTS #tmp;
	
    SELECT igt.Report_Id,
           rpt.Report_Name,
           SUM(igt.Invoice_Total) AS inv_total,
		   'xxx-xx-' + SUBSTRING(ps.Ssn, 6, 4) AS Ssn_masked,
		   (ISNULL(CONCAT(ps.Last_Name, ', '), '')) + ISNULL((ps.First_Name), '') + (ISNULL(CONCAT(' ', ps.Middle_Initial), '')) AS Payee
    INTO #tmp
    FROM CapsPay.Invoice_Group_Totals AS igt WITH (NOLOCK)
        JOIN CapsPay.Rp_Report rpt
            ON rpt.Report_Id = igt.Report_Id
               AND rpt.Is_Deleted = 0
		JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = igt.Invoice_Group_Id 
			   AND ps.Is_Deleted=0
    WHERE igt.Invoice_Group_Id = @P_Invoice_Group_Id
          AND igt.Is_Deleted = 0
    GROUP BY igt.Report_Id,
             rpt.Report_Name,
			 'xxx-xx-' + SUBSTRING(ps.Ssn, 6, 4),
		   (ISNULL(CONCAT(ps.Last_Name, ', '), '')) + ISNULL((ps.First_Name), '') + (ISNULL(CONCAT(' ', ps.Middle_Initial), ''));
 
	DROP TABLE IF EXISTS #tmpfinal
    SELECT Report_Id,
	Report_Name,
	inv_total,
           ISNULL(LEAD(inv_total) OVER (ORDER BY Report_Id), inv_total) AS compare_total,
		   Ssn_masked,
		   Payee
    INTO #tmpfinal
    FROM #tmp;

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
		  SELECT  DISTINCT 
			   NULL,                -- Invoice_Id - bigint
		       NULL,                -- Invoice_Sheet_Id - int
		       'GTN',               -- Message_Type - varchar(50)
		       CONCAT(Ssn_masked, ' - ', Payee, ' - ', 'HAS AN INVOICE TOTAL MISMATCH'),    -- Message - varchar(255)
		       0,					-- Is_Deleted - bit
		       GETDATE(),			-- Created_On - datetime
		       @P_User_Id,			-- Created_By - int
		       @P_Invoice_Group_Id, -- Invoice_Group_Id - bigint
		       'E'					-- Severity - varchar(3)
		       FROM #tmpfinal;
			    COMMIT TRANSACTION Invoice_Group_Totals;
         END TRY
         BEGIN CATCH
             ROLLBACK TRANSACTION Invoice_Group_Totals;
             THROW;
         END CATCH;

    SELECT Report_Id,
           Report_Name,
		   inv_total,
		   compare_total
    FROM #tmpfinal
    WHERE compare_total != inv_total;
END;
GO

