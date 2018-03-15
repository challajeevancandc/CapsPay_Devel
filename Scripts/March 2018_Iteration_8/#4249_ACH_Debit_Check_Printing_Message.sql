IF EXISTS (
		SELECT 1
		FROM (
			SELECT ig.invoice_group_id
				,CASE 
					WHEN LEN(LTRIM(RTRIM(ISNULL(p.Credit_Terms, '')))) > 0
						THEN p.Credit_Terms
					ELSE c.Credit_Terms
					END AS Credit_Terms
				,ig.Is_ACH_Debit
				,ig.Is_Finalized
				,ig.Is_Sent_To_Accounting
			FROM CapsPay.pr_invoice_group ig
			JOIN CapsPay.pr_invoice inv ON ig.invoice_group_id = inv.invoice_group_id
				AND ig.is_deleted = 0
				AND inv.is_deleted = 0
			JOIN CapsPay.pa_batch ba ON inv.invoice_id = ba.invoice_id
				AND ba.is_deleted = 0
			JOIN CapsPay.cl_project p ON ba.project_id = p.project_id
				AND p.is_deleted = 0
			JOIN CapsPay.cl_client c ON p.client_id = c.client_id
				AND c.is_deleted = 0
			WHERE ig.invoice_group_id = 460177
				AND Is_Finalized = 1
				AND Is_Sent_To_Accounting = 0
				AND (
					Is_ach_Debit = 0
					AND CASE 
						WHEN LEN(LTRIM(RTRIM(ISNULL(p.Credit_Terms, '')))) > 0
							THEN p.Credit_Terms
						ELSE c.Credit_Terms
						END = 'COD ACH'
					)
			) t1
		)
	PRINT 'ACH Debit has not been confirmed for this ACH Invoice. Please return this batch to the appropriate Manager.'
ELSE
	PRINT 'OKAY TO PRINT CHECKS'
