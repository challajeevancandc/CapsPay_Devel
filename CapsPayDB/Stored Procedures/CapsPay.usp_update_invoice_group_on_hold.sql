SET ANSI_NULLS ON;

GO

SET QUOTED_IDENTIFIER ON;

GO

CREATE PROCEDURE [CapsPay].[usp_update_invoice_group_on_hold]
    @P_Invoice_Group_Ids VARCHAR(MAX),
    @P_Is_On_Hold BIT
AS
    SET NOCOUNT ON;

    BEGIN

        DECLARE @Sql NVARCHAR(MAX);

        IF OBJECT_ID('tempdb..#tmp_invg_id') IS NOT NULL
            DROP TABLE #tmp_invg_id;

        CREATE TABLE #tmp_invg_id
            (
              invoice_group_id BIGINT
            );


        IF @P_Invoice_Group_Ids IS NOT NULL
            BEGIN
                SET @Sql = 'INSERT INTO #tmp_invg_id Select '
                    + REPLACE(@P_Invoice_Group_Ids, ',', ' UNION ALL Select ');

                EXEC sp_executesql @Sql;
            END;

		SELECT DISTINCT ig.Invoice_Group_Id
			INTO #bankmismatchinvg
		FROM CapsPay.Pr_Invoice_Group ig WITH (NOLOCK)
		JOIN #tmp_invg_id invg ON invg.invoice_group_id = ig.Invoice_Group_Id
		JOIN CapsPay.Office_Bank_Mapping ofc ON ofc.Eor_Id = ig.Eor_Id
		AND ofc.Office_Id = ig.Office_Id
		WHERE ofc.Bank_Id != ig.Bank_Id AND ig.Is_Deleted=0
		AND ig.Is_Auto_Mode=1

		BEGIN TRY
        BEGIN TRAN errored;
			UPDATE ig SET ig.Status='Errored',ig.Updated_On=GETDATE()
			FROM CapsPay.Pr_Invoice_Group ig
			JOIN #bankmismatchinvg igmismatch ON igmismatch.Invoice_Group_Id = ig.Invoice_Group_Id;

			INSERT INTO CapsPay.Pr_Invoice_Messages
				(Invoice_Id, 
				 Invoice_Sheet_Id, 
				 Message_Type, 
				 Message, 
				 Is_Deleted, 
				 Created_On, 
				 Created_By, 
				 Invoice_Group_Id, 
				 Severity)
			SELECT NULL,
					NULL,
					'GTN',
					'**ERROR** invoice group: '+CONVERT(VARCHAR(50),Invoice_Group_Id)+' has incorrect bank details. Please provide valid bank details ',
					0,
					GETDATE(),
					NULL,
					Invoice_Group_Id,
					'E'
			FROM #bankmismatchinvg
		COMMIT TRAN errored;
		END TRY
		BEGIN CATCH
		ROLLBACK TRAN errored;
		END CATCH

        UPDATE  ig
        SET     ig.is_on_hold = @P_Is_On_Hold,
                ig.is_sent_to_accounting = 1,
				ig.hold_release_on = GETDATE(),
				ig.is_ready_to_push_fms = 1,
				ig.is_auto_invoice_report_sent=0
        FROM CapsPay.Pr_Invoice_Group ig
		WHERE   ig.invoice_group_id IN ( SELECT * FROM #tmp_invg_id )
                AND ig.is_checks_printed = 1
                AND ig.is_finalized = 1
                AND ig.is_sent_to_accounting = 0
                AND ig.is_deleted = 0
				AND ig.Status='Processed'
				AND NOT EXISTS(SELECT 1
				FROM #bankmismatchinvg invg
				WHERE invg.Invoice_Group_Id=ig.Invoice_Group_Id);

		UPDATE pb SET pb.ECAD=CASE WHEN ((pb.Batch_Type='Adjustment' OR pb.Batch_Type='Reissue-Checks') AND ig.Net_Amount=0) THEN NULL ELSE CONVERT(DATE,ig.Hold_Release_On) END
		FROM CapsPay.Pr_Invoice_Group ig
		JOIN CapsPay.Pr_Invoice inv ON Inv.Invoice_Group_Id = Ig.Invoice_Group_Id AND inv.Is_Deleted=0
		JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = Inv.Invoice_Id AND pb.Is_Deleted=0
		WHERE ig.Invoice_Group_Id IN (SELECT * FROM #tmp_invg_id)
		AND ISNULL(pb.ECAD,'')='' AND ISNULL(pb.Is_Do_Not_Display_Checks,0)=0
		AND ig.Status='Processed';

		/* moving functionality to:  CapsPay.usp_update_invoice_total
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
        WHERE   ig.invoice_group_id IN ( SELECT * FROM #tmp_invg_id ); 
		*/
    END; 
