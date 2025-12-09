SET QUOTED_IDENTIFIER ON;
GO

SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_unfinalize_invoice_group]
    @P_Invoice_Group_Id VARCHAR(MAX),
    @P_User_Id INT,
    @P_Rows_Updated INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @Sql NVARCHAR(MAX);
    DROP TABLE IF EXISTS #tmp_invoice_group_id;
    CREATE TABLE #tmp_invoice_group_id
    (
        invoice_group_id BIGINT
    );

    SET @Sql = N'INSERT INTO #tmp_invoice_group_id Select ' + REPLACE(@P_Invoice_Group_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    DECLARE @V_Is_Finalized SMALLINT;
    DECLARE @V_Error_Msg VARCHAR(100);
    DECLARE @V_Bank_Check_Rows INT;
    DECLARE @V_Payment_Rows INT;
    DECLARE @V_Ig_Rows INT;
    DECLARE @V_Garn_Credit_Rows INT;
    DECLARE @V_Mtf_Credit_Rows INT;
    DECLARE @V_Tot_Rows INT;
    DECLARE @V_Paysheet_Rows INT;
    --DECLARE @V_inv_total INT

    BEGIN TRANSACTION UNFINALIZED;

    BEGIN TRY
        IF @P_Invoice_Group_Id IS NULL
           OR @P_User_Id IS NULL
        BEGIN
            SET @P_Rows_Updated = -1;

            RETURN;
        END;

        SET @P_Rows_Updated = 0;
        SET @V_Is_Finalized = 0;

        IF EXISTS
        (
            SELECT 1
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN #tmp_invoice_group_id tmp
                    ON tmp.invoice_group_id = ig.Invoice_Group_Id
            WHERE ig.Is_Finalized = 0
        )
        BEGIN
            SET @P_Rows_Updated = -1;

            SELECT @V_Error_Msg = CONCAT('Cannot unfinalize Invoice Group ', MAX(ig.Invoice_Group_Id))
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN #tmp_invoice_group_id tmp
                    ON tmp.invoice_group_id = ig.Invoice_Group_Id
            WHERE ig.Is_Finalized = 0;

            RETURN;
        END;
        UPDATE CapsPay.Pa_Batch
        SET Batch_Status = 'Invoiced',
            Updated_By = @P_User_Id
        FROM CapsPay.Pa_Batch pb
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Id = pb.Invoice_Id
            INNER JOIN #tmp_invoice_group_id ig
                ON ig.invoice_group_id = inv.Invoice_Group_Id
        WHERE pb.Is_Deleted = 0
              AND inv.Is_Deleted = 0;

        UPDATE CapsPay.Aa_Bank_Check_Num_Audit
        SET Is_Deleted = 1,
            Updated_By = @P_User_Id
        FROM CapsPay.Aa_Bank_Check_Num_Audit bank_audit
            INNER JOIN #tmp_invoice_group_id ig
                ON ig.invoice_group_id = bank_audit.Invoice_Group_Id;

        SET @V_Bank_Check_Rows = @@ROWCOUNT;

        UPDATE CapsPay.Ps_Payment
        SET Is_Deleted = 1
        FROM CapsPay.Ps_Payment pp
            INNER JOIN CapsPay.Ps_Pay_Sheet ps
                ON ps.Pay_Sheet_Id = pp.Pay_Sheet_Id
                   AND ps.Is_Deleted = 0
                   AND pp.Payment_Status != 'V'
            INNER JOIN #tmp_invoice_group_id ig
                ON ig.invoice_group_id = ps.Invoice_Group_Id
        WHERE pp.Is_Deleted = 0;

        SET @V_Payment_Rows = @@ROWCOUNT;

        UPDATE ps
        SET ps.Check_Number = NULL
        FROM CapsPay.Ps_Pay_Sheet ps
            INNER JOIN #tmp_invoice_group_id ig
                ON ig.invoice_group_id = ps.Invoice_Group_Id
        WHERE ps.Is_Deleted = 0;

        SET @V_Paysheet_Rows = @@ROWCOUNT;

        UPDATE CapsPay.Pr_Invoice_Group
        SET Is_Finalized = 0,
            Finalized_Date = NULL,
            Is_Check_Numbers_Assigned = 0,
            Is_Checks_Printed = 0,
            Is_On_Hold = 1,
            Updated_On = GETDATE(),
            Updated_By = @P_User_Id,
            Checks_Printed_On = NULL,
            Dd_Effective_Date = NULL,
            Process_Status = NULL,
            Invoice_Rpt_Name = NULL,
            Approval_Status = NULL,
            Is_Auto_Mode = 0,
            Auto_Fields_Updated_On = NULL,
            Auto_Fields_Updated_By = NULL,
            Is_Ready_To_Print = 0,
            Bank_Id = NULL,
            Is_Approved = 0,
            Approved_on = NULL,
            Approved_By = NULL,
            Is_Invoice_Total_Mismatch = 0,
            Is_Net_Calc_Error = 0
        FROM CapsPay.Pr_Invoice_Group ig
            INNER JOIN #tmp_invoice_group_id tmp
                ON ig.Invoice_Group_Id = tmp.invoice_group_id
        WHERE Is_Finalized = 1;

        SET @V_Ig_Rows = @@ROWCOUNT;



        DECLARE @recordexist TINYINT = 0;

        SELECT @recordexist = 1
        WHERE EXISTS
        (
            SELECT 1
            FROM #tmp_invoice_group_id ig
                JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ps.Invoice_Group_Id = ig.invoice_group_id
                       AND ps.Is_Deleted = 0
                JOIN CapsPay.Vacation_Accrual_Employee vacemp
                    ON ps.Pay_Sheet_Id = vacemp.Last_Paysheet_Id
                       AND vacemp.Is_Deleted = 0
                       AND vacemp.Is_Exclude_From_Calculation = 0
        );

        DROP TABLE IF EXISTS #vaccdetails;

        CREATE TABLE #vaccdetails
        (
            Client_Id INT,
            Eor_Employee_Id INT,
            Last_Paysheet_Id BIGINT,
            band INT,
            Wait_Period INT,
            Hire_Date DATETIME,
            Worked_Hours DECIMAL(18, 6),
            Vacation_Accrued DECIMAL(18, 6),
            Vacation_Taken DECIMAL(18, 6),
            Paysheet_Hours DECIMAL(18, 6),
            Paysheet_Accrued DECIMAL(18, 6),
            Paysheet_Taken DECIMAL(18, 6),
            AccrualRate DECIMAL(18, 6),
            MaxAccrualHours DECIMAL(18, 6),
            newTotalWorkedHours DECIMAL(18, 6),
            newTotalVacationAccrued DECIMAL(18, 6),
            newTotalVacationTaken DECIMAL(18, 6),
            newVacationAccrualBalance DECIMAL(18, 6),
			Pay_Period INT 
        );

		DECLARE @recordexist_det TINYINT = 0;

        SELECT @recordexist_det = 1
        WHERE EXISTS
        (
            SELECT 1
            FROM #tmp_invoice_group_id ig
                JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ps.Invoice_Group_Id = ig.invoice_group_id
                       AND ps.Is_Deleted = 0
                JOIN CapsPay.Vacation_Accrual_Employee vacemp
                    ON ps.Pay_Sheet_Id = vacemp.Last_Paysheet_Id
                       AND vacemp.Is_Deleted = 0
                       AND vacemp.Is_Exclude_From_Calculation = 0
        );

		SELECT @recordexist_det = 1
        WHERE EXISTS
        (
            SELECT 1
            FROM #tmp_invoice_group_id ig
                JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ps.Invoice_Group_Id = ig.invoice_group_id
                       AND ps.Is_Deleted = 0
                JOIN HIST.Vacation_Accrual_Employee vacemp
                    ON ps.Pay_Sheet_Id = vacemp.Last_Paysheet_Id
                       AND vacemp.Is_Deleted = 0
                       AND vacemp.Is_Exclude_From_Calculation = 0
        );

		IF ( @recordexist_det = 1 )
		BEGIN 

        INSERT INTO #vaccdetails
        (
            Client_Id,
            Eor_Employee_Id,
            Last_Paysheet_Id,
            band,
            Wait_Period,
            Hire_Date,
            Worked_Hours,
            Vacation_Accrued,
            Vacation_Taken,
            Paysheet_Hours,
            Paysheet_Accrued,
            Paysheet_Taken,
            newTotalWorkedHours,
            newTotalVacationAccrued,
            newTotalVacationTaken,
            newVacationAccrualBalance,
			Pay_Period
        )
        SELECT vacacc.Client_Id,
               vacemp.Eor_Employee_Id,
               vacemp.Last_Paysheet_Id,
               CASE
                   WHEN (
                            vacacc.Band5_Duration = 0
                            OR (vacacc.Band5_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE()))
                        )
                        AND vacacc.Band4_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
                        AND ISNULL(vacacc.Band5_Accrual_Rate, 0) > 0 THEN
                       5
                   WHEN (
                            vacacc.Band4_Duration = 0
                            OR (vacacc.Band4_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE()))
                        )
                        AND vacacc.Band3_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
                        AND ISNULL(vacacc.Band4_Accrual_Rate, 0) > 0 THEN
                       4
                   WHEN (
                            vacacc.Band3_Duration = 0
                            OR (vacacc.Band3_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE()))
                        )
                        AND vacacc.Band2_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
                        AND ISNULL(vacacc.Band3_Accrual_Rate, 0) > 0 THEN
                       3
                   WHEN (
                            vacacc.Band2_Duration = 0
                            OR (vacacc.Band2_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE()))
                        )
                        AND vacacc.Band1_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
                        AND ISNULL(vacacc.Band2_Accrual_Rate, 0) > 0 THEN
                       2
                   WHEN (
                            vacacc.Band1_Duration = 0
                            OR (vacacc.Band1_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE()))
                        )
                        AND ISNULL(vacacc.Band1_Accrual_Rate, 0) > 0 THEN
                       1
                   ELSE
                       5
               END AS band,
               vacacc.Wait_Period,
               vacemp.Hire_Date,
               vacemp.Worked_Hours,
               vacemp.Vacation_Accrued,
               vacemp.Vacation_Taken,
               vacemp.Paysheet_Hours,
               vacemp.Paysheet_Accrued,
               vacemp.Paysheet_Taken,
               CONVERT(DECIMAL(18, 6), NULL) AS newTotalWorkedHours,
               CONVERT(DECIMAL(18, 6), NULL) AS newTotalVacationAccrued,
               CONVERT(DECIMAL(18, 6), NULL) AS newTotalVacationTaken,
               CONVERT(DECIMAL(18, 6), NULL) AS newVacationAccrualBalance,
			   vacemp.Pay_Period
        FROM #tmp_invoice_group_id i
            JOIN CapsPay.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = i.invoice_group_id
            JOIN CapsPay.Ps_Pay_Sheet ps
                ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                   AND ps.Is_Deleted = 0
            JOIN CapsPay.Vacation_Accrual_Employee vacemp
                ON vacemp.Eor_Employee_Id = ps.Eor_Employee_Id
                   AND vacemp.Is_Deleted = 0
                   AND vacemp.Client_Id = ig.Client_Id
            JOIN CapsPay.Vacation_Accrual vacacc
                ON vacacc.Client_Id = vacemp.Client_Id
                   AND vacacc.Is_Active = 1
                   AND vacacc.Is_Deleted = 0
                   AND vacemp.Is_Exclude_From_Calculation = 0;
        END 
        UPDATE b
        SET AccrualRate = CONVERT(DECIMAL(18, 6),
                                  ISNULL(   CASE
                                                WHEN b.band = 1
                                                     AND vaccacc.Is_Override = 0 THEN
                                                    vaccacc.Band1_Accrual_Rate
                                                WHEN b.band = 2
                                                     AND vaccacc.Is_Override = 0 THEN
                                                    vaccacc.Band2_Accrual_Rate
                                                WHEN b.band = 3
                                                     AND vaccacc.Is_Override = 0 THEN
                                                    vaccacc.Band3_Accrual_Rate
                                                WHEN b.band = 4
                                                     AND vaccacc.Is_Override = 0 THEN
                                                    vaccacc.Band4_Accrual_Rate
                                                WHEN b.band = 5
                                                     AND vaccacc.Is_Override = 0 THEN
                                                    vaccacc.Band5_Accrual_Rate
                                                WHEN b.band = 1
                                                     AND vaccacc.Is_Override = 1 THEN
                                                    vaccacc.Band1_Override_Accrual_Rate
                                                WHEN b.band = 2
                                                     AND vaccacc.Is_Override = 1 THEN
                                                    vaccacc.Band2_Override_Accrual_Rate
                                                WHEN b.band = 3
                                                     AND vaccacc.Is_Override = 1 THEN
                          vaccacc.Band3_Override_Accrual_Rate
                                                WHEN b.band = 4
                                                     AND vaccacc.Is_Override = 1 THEN
                                                    vaccacc.Band4_Override_Accrual_Rate
                                                WHEN b.band = 5
                                                     AND vaccacc.Is_Override = 1 THEN
                                                    vaccacc.Band5_Override_Accrual_Rate
                                            END,
                                            0.0
                                        )
                                 ),
            MaxAccrualHours = CONVERT(   DECIMAL(18, 6),
                                         CASE
                                             WHEN b.band = 1 THEN
                                                 vaccacc.Band1_Max_Accrual_Hours
                                             WHEN b.band = 2 THEN
                                                 vaccacc.Band2_Max_Accrual_Hours
                                             WHEN b.band = 3 THEN
                                                 vaccacc.Band3_Max_Accrual_Hours
                                             WHEN b.band = 4 THEN
                                                 vaccacc.Band4_Max_Accrual_Hours
                                             WHEN b.band = 5 THEN
                                                 vaccacc.Band5_Max_Accrual_Hours
                                         END
                                     ),
            Wait_Period = vaccacc.Wait_Period
        FROM #vaccdetails b
            JOIN CapsPay.Vacation_Accrual vaccacc
                ON vaccacc.Client_Id = b.Client_Id
                   AND vaccacc.Is_Deleted = 0
                   AND vaccacc.Is_Active = 1;

        IF (@recordexist = 0)
        BEGIN
            DROP TABLE IF EXISTS #maxVacation_Accrual_Employee;
            SELECT vacemp.Vacation_Accrual_Employee_Id,
                   ps.Pay_Sheet_Id,
                   MAX(vacemp.Record_Inserted_Date) AS Record_Inserted_Date
            INTO #maxVacation_Accrual_Employee
            FROM #tmp_invoice_group_id ig
                JOIN CapsPay.Ps_Pay_Sheet ps
                    ON ps.Invoice_Group_Id = ig.invoice_group_id
                       AND ps.Is_Deleted = 0
                JOIN HIST.Vacation_Accrual_Employee vacemp
                    ON ps.Pay_Sheet_Id = vacemp.Last_Paysheet_Id
                       AND vacemp.Is_Deleted = 0
            GROUP BY vacemp.Vacation_Accrual_Employee_Id,
                     ps.Pay_Sheet_Id;

            DROP TABLE IF EXISTS #histVacation_Accrual_Employee;

            CREATE TABLE #histVacation_Accrual_Employee
            (
                Vacation_Accrual_Employee_Id INT,
                client_id INT,
                eor_employee_id INT,
                Last_Paysheet_Id INT,
                Paysheet_Hours DECIMAL(18, 6),
                Paysheet_Accrued DECIMAL(18, 6),
                Paysheet_Taken DECIMAL(18, 6),
                excess_hours DECIMAL(18, 6),
                Pay_Period INT
            );

            INSERT INTO #histVacation_Accrual_Employee
            (
                Vacation_Accrual_Employee_Id,
                client_id,
                eor_employee_id,
                Last_Paysheet_Id,
                Paysheet_Hours,
                Paysheet_Accrued,
                Paysheet_Taken,
                excess_hours,
				Pay_Period
            )
            SELECT vacemp.Vacation_Accrual_Employee_Id,
                   vacemp.client_id,
                   vacemp.eor_employee_id,
                   vacemp.Last_Paysheet_Id,
                   vacemp.Paysheet_Hours,
                   vacemp.Paysheet_Accrued,
                   vacemp.Paysheet_Taken,
          vacemp.excess_hours,
				   vacemp.Pay_Period
            FROM #maxVacation_Accrual_Employee ps
                JOIN HIST.Vacation_Accrual_Employee vacemp
                    ON vacemp.Last_Paysheet_Id = ps.Pay_Sheet_Id
                       AND vacemp.Record_Inserted_Date = ps.Record_Inserted_Date
                       AND vacemp.Vacation_Accrual_Employee_Id = ps.Vacation_Accrual_Employee_Id
                       AND vacemp.Is_Deleted = 0;


            UPDATE b
            SET b.Paysheet_Hours = h.Paysheet_Hours,
                b.Paysheet_Accrued = h.Paysheet_Accrued,
                b.Paysheet_Taken = h.Paysheet_Taken,
                b.Last_Paysheet_Id = h.Last_Paysheet_Id,
				b.Pay_Period=h.Pay_Period
            FROM #vaccdetails b
                JOIN #histVacation_Accrual_Employee h
                    ON b.Client_Id = h.client_id
                       AND b.Eor_Employee_Id = h.eor_employee_id;

        END;

		 DROP TABLE IF EXISTS #Pay_sheet
		SELECT DISTINCT pps.Pay_Sheet_Id INTO #Pay_sheet
		FROM CapsPay.Ps_Pay_Sheet AS pps
		WHERE pps.Invoice_Group_Id   = @P_Invoice_Group_Id
		AND pps.Is_Deleted = 0

		
        DROP TABLE IF EXISTS #maxVacation_Accrual_Employee_Ct;

		CREATE TABLE #maxVacation_Accrual_Employee_Ct
		(
			Vacation_Accrual_Employee_Id INT,
			Client_Id INT,
			Eor_Employee_Id INT,
			Record_Inserted_Date DATETIME
		);

		IF (@recordexist = 1)
		BEGIN
			INSERT INTO #maxVacation_Accrual_Employee_Ct
			SELECT  vacemp.Vacation_Accrual_Employee_Id,
					vacemp.Client_Id,
					vacemp.Eor_Employee_Id,
					MAX(vacemp.Record_Inserted_Date) AS Record_Inserted_Date
			FROM HIST.Vacation_Accrual_Employee vacemp
			INNER JOIN #Pay_sheet ps1
			ON	ps1.Pay_Sheet_Id = vacemp.Last_Paysheet_Id
			WHERE vacemp.Is_Deleted = 0
			GROUP BY vacemp.Vacation_Accrual_Employee_Id,
					 vacemp.Client_Id,
					 vacemp.Eor_Employee_Id;
		END;

		IF (@recordexist = 0)
		BEGIN
			INSERT INTO #maxVacation_Accrual_Employee_Ct
			SELECT  vacemp.Vacation_Accrual_Employee_Id,
					vacemp.Client_Id,
					vacemp.Eor_Employee_Id,
					MAX(vacemp.Record_Inserted_Date) AS Record_Inserted_Date
			FROM HIST.Vacation_Accrual_Employee vacemp
			INNER JOIN #Pay_sheet ps1
			ON	ps1.Pay_Sheet_Id = vacemp.Last_Paysheet_Id
			WHERE vacemp.Is_Deleted = 0
			  AND vacemp.Last_Paysheet_Id < (SELECT TOP 1 Last_Paysheet_Id FROM #vaccdetails)
			GROUP BY vacemp.Vacation_Accrual_Employee_Id,
					 vacemp.Client_Id,
					 vacemp.Eor_Employee_Id;
		END;

        
		DROP TABLE IF EXISTS #histVacation_Accrual_Employee_Ct; 

            CREATE TABLE #histVacation_Accrual_Employee_Ct
            (
                Vacation_Accrual_Employee_Id INT,
                client_id INT,
                eor_employee_id INT,
                Last_Paysheet_Id INT,
                Paysheet_Hours DECIMAL(18, 6),
                Paysheet_Accrued DECIMAL(18, 6),
                Paysheet_Taken DECIMAL(18, 6),
                excess_hours DECIMAL(18, 6),
				Vacation_Accrued  DECIMAL(18, 6),
            );

            INSERT INTO #histVacation_Accrual_Employee_Ct
            (
                Vacation_Accrual_Employee_Id,
                client_id,
                eor_employee_id,
                Last_Paysheet_Id,
                Paysheet_Hours,
                Paysheet_Accrued,
                Paysheet_Taken,
                excess_hours,
				Vacation_Accrued
            )
            SELECT vacemp.Vacation_Accrual_Employee_Id,
                   vacemp.client_id,
                   vacemp.eor_employee_id,
                   vacemp.Last_Paysheet_Id,
                   vacemp.Paysheet_Hours,
                   vacemp.Paysheet_Accrued,
                   vacemp.Paysheet_Taken,
                   vacemp.excess_hours,
				   vacemp.Vacation_Accrued
            FROM #maxVacation_Accrual_Employee_Ct ps
                JOIN HIST.Vacation_Accrual_Employee vacemp
    ON vacemp.Record_Inserted_Date = ps.Record_Inserted_Date
                       AND vacemp.Vacation_Accrual_Employee_Id = ps.Vacation_Accrual_Employee_Id
                       AND vacemp.Is_Deleted = 0;
	
		UPDATE vac
        SET vac.newTotalWorkedHours = vac.Worked_Hours - vac.Paysheet_Hours,  
            vac.newTotalVacationAccrued = CASE
												WHEN vac.Vacation_Accrued > vac.MaxAccrualHours AND
													  vac.MaxAccrualHours  + vac.Vacation_Taken  > CAST(ROUND(vac.Vacation_Accrued,0) AS DECIMAL(18,6))  AND 
													  vac.Vacation_Taken  <> 0.000000   AND  CAST(ROUND(vac.Paysheet_Accrued,2,1) AS DECIMAL(18,6)) <> 0.000000
													        THEN vac.MaxAccrualHours
												
												WHEN CAST(ROUND(vac.Vacation_Accrued,0) AS DECIMAL(18,6)) > vac.MaxAccrualHours AND
													  vac.MaxAccrualHours  + vac.Vacation_Taken  > CAST(ROUND(vac.Vacation_Accrued,0) AS DECIMAL(18,6))  AND 
													  vac.Vacation_Taken  <> 0.000000   AND  CAST(ROUND(vac.Paysheet_Accrued,2,1) AS DECIMAL(18,6)) <> 0.000000
													        THEN vac.Vacation_Accrued - CAST(ROUND(vac.Paysheet_Accrued,2,0) AS DECIMAL(18,6))

												WHEN (CAST(ROUND(vac.Vacation_Accrued,0) AS DECIMAL(18,6))) - vac.Vacation_Taken  = vac.MaxAccrualHours AND vac.Vacation_Taken <> 0.000000 AND 
								                        ((CAST(ROUND(vac.Vacation_Accrued,0) AS DECIMAL(18,6))) - vac.Paysheet_Taken) + CAST(ROUND(vac.Paysheet_Accrued,2,1) AS DECIMAL(18,6)) < (CAST(ROUND(vac.Vacation_Accrued,0) AS DECIMAL(18,6))) - vac.Paysheet_Taken
								                        THEN  (CAST(ROUND(vac.Vacation_Accrued,0) AS DECIMAL(18,6))) - vac.Vacation_Taken

												WHEN CAST(ROUND((CAST(ROUND(vac.Vacation_Accrued,0) AS DECIMAL(18,6))  - CAST(ROUND(vac.Paysheet_Accrued,2,1) AS DECIMAL(18,6))),0) AS DECIMAL(18,6))  = vac.MaxAccrualHours AND vac.Vacation_Accrued < (MaxAccrualHours + vac.Paysheet_Taken)
														THEN  CAST(ROUND((CAST(ROUND( vac.Vacation_Accrued,0) AS DECIMAL(18,6))  - CAST(ROUND(vac.Paysheet_Accrued,2,1) AS DECIMAL(18,6))),0) AS DECIMAL(18,6))
														
											    WHEN CAST(ROUND(vac.Vacation_Accrued,0) AS DECIMAL(18,6))  - vac.Vacation_Taken  = vac.MaxAccrualHours AND vac.Vacation_Taken <> 0.000000 
														THEN Pre.Vacation_Accrued   

												WHEN vac.Vacation_Accrued > vac.MaxAccrualHours THEN  CAST(ROUND((vac.Worked_Hours - vac.Paysheet_Hours )*vac.AccrualRate,2,1) AS DECIMAL(18,6))

												WHEN vac.Vacation_Accrued = vac.MaxAccrualHours THEN  CAST(ROUND((vac.Worked_Hours - vac.Paysheet_Hours )*vac.AccrualRate,2,1) AS DECIMAL(18,6))

													    ELSE CAST(ROUND(vac.Vacation_Accrued - vac.Paysheet_Accrued,2,0) AS DECIMAL(18,6)) END,
            vac.newTotalVacationTaken = vac.Vacation_Taken - vac.Paysheet_Taken,
            vac.newVacationAccrualBalance = CASE WHEN vac.Vacation_Accrued > vac.MaxAccrualHours THEN  CAST(ROUND((vac.Worked_Hours - vac.Paysheet_Hours )*vac.AccrualRate,2,1) AS DECIMAL(18,6)) 
												 WHEN vac.Vacation_Accrued = vac.MaxAccrualHours THEN  CAST(ROUND((vac.Worked_Hours - vac.Paysheet_Hours )*vac.AccrualRate,2,1) AS DECIMAL(18,6)) 
												ELSE (vac.Vacation_Accrued - CAST(ROUND(vac.Paysheet_Accrued,2,1) AS DECIMAL(18,6))) - vac.Vacation_Taken
                                            - vac.Paysheet_Taken  END
		FROM #vaccdetails vac
		  LEFT JOIN #histVacation_Accrual_Employee_Ct Pre  
			ON Pre.client_id = vac.Client_Id
				AND Pre.eor_employee_id = vac.Eor_Employee_Id

        UPDATE vacemp
        SET vacemp.Worked_Hours = vacemp.Worked_Hours - cal.Paysheet_Hours,
            vacemp.Vacation_Accrued = ISNULL(CASE
                                          /* 1. Front-loaded override */
                                          WHEN ISNULL(vacemp.Is_Front_Loaded, 0) = 1
                                               AND vacemp.Front_Load_Hours > 0 THEN
                                              vacemp.Front_Load_Hours

                                          WHEN cal.newVacationAccrualBalance > cal.MaxAccrualHours
                                               AND cal.newTotalWorkedHours * cal.AccrualRate = cal.MaxAccrualHours
                                                                                               - cal.newTotalVacationTaken THEN
                                              cal.MaxAccrualHours - cal.newTotalVacationTaken
                                          WHEN cal.newVacationAccrualBalance > cal.MaxAccrualHours
                                               AND cal.newTotalWorkedHours * cal.AccrualRate < cal.MaxAccrualHours
                                                    - cal.newTotalVacationTaken THEN
                                              cal.newTotalWorkedHours * cal.AccrualRate
                                          WHEN cal.newTotalVacationAccrued > cal.MaxAccrualHours 
										     AND cal.newTotalVacationTaken  IS  null  THEN  
                                              cal.MaxAccrualHours + cal.newTotalVacationTaken
                                          										 
										  WHEN CAST(ROUND(cal.newTotalVacationAccrued,0) AS DECIMAL(18,6))  > ( cal.MaxAccrualHours + cal.newTotalVacationTaken) AND cal.newTotalVacationTaken <> 0.000000 THEN 
												CAST(ROUND(cal.newTotalVacationAccrued - cal.Paysheet_Accrued,0) AS DECIMAL(18,6))

										  WHEN  CAST(ROUND(cal.newTotalWorkedHours * cal.AccrualRate,2,1) AS DECIMAL(18,6))  > cal.MaxAccrualHours AND  cal.newTotalVacationTaken =  0.000000  THEN  
                                                 cal.MaxAccrualHours																			
                                          ELSE
                                              cal.newTotalVacationAccrued
                                      END,0.00) ,
            vacemp.Excess_Hours = 0,
            vacemp.Vacation_Taken = vacemp.Vacation_Taken - cal.Paysheet_Taken,
            vacemp.Updated_By = @P_User_Id,
            vacemp.Updated_On = GETDATE(),
            vacemp.Last_Paysheet_Id = -cal.Last_Paysheet_Id,
            vacemp.Paysheet_Hours = -cal.Paysheet_Hours,
            vacemp.Paysheet_Accrued = -cal.Paysheet_Accrued,
            vacemp.Paysheet_Taken = -cal.Paysheet_Taken,
			vacemp.Pay_Period=cal.Pay_Period
        FROM CapsPay.Vacation_Accrual_Employee vacemp
            JOIN #vaccdetails cal
                ON cal.Client_Id = vacemp.Client_Id
                   AND cal.Eor_Employee_Id = vacemp.Eor_Employee_Id
                   AND vacemp.Is_Deleted = 0
                   AND vacemp.Is_Exclude_From_Calculation = 0;

        -- Delete Garnishment Credits as IG has been unfinalized
        UPDATE CapsPay.Eo_Eor_Employee_Garnishment_Credit
        SET Is_Deleted = 1,
            Updated_On = GETDATE(),
            Updated_By = @P_User_Id
        FROM CapsPay.Eo_Eor_Employee_Garnishment_Credit eor_gar_cred
            INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                ON sheet.Pay_Sheet_Id = eor_gar_cred.Pay_Sheet_Id
            INNER JOIN #tmp_invoice_group_id ig
                ON ig.invoice_group_id = sheet.Invoice_Group_Id;

        IF OBJECT_ID('tempdb..#tmp_minor_trust_fund_credit') IS NOT NULL
            DROP TABLE #tmp_minor_trust_fund_credit;

        SET @V_Tot_Rows = @V_Payment_Rows + @V_Ig_Rows + @V_Bank_Check_Rows + @V_Paysheet_Rows;
        --+ @V_inv_total
        SET @P_Rows_Updated = @V_Tot_Rows;
        COMMIT TRANSACTION UNFINALIZED;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION UNFINALIZED;
        THROW;
    END CATCH;
END;
GO