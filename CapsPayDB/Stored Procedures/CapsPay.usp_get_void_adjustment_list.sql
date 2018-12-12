SET ANSI_NULLS ON

GO

SET QUOTED_IDENTIFIER ON

GO

CREATE PROCEDURE [CapsPay].[usp_get_void_adjustment_list] (@P_Eor_Employee_Id       INT,
                                                          @P_Client_Id             INT,
                                                          @P_Project_Id            INT,
                                                          @P_Office_Id             INT,
                                                          @P_Bank_Id               VARCHAR(10),
                                                          @P_Invoice_Group_Id_From INT,
                                                          @P_Invoice_Group_Id_To   INT,
                                                          @P_Batch_Id_From         INT,
                                                          @P_Batch_Id_To           INT,
                                                          @P_Chk_Num_From          INT,
                                                          @P_Chk_Num_To            INT,
                                                          @P_Pay_Date_From         VARCHAR(12),
                                                          @P_Pay_Date_To           VARCHAR(12),
                                                          @P_Pageoffset            INT,
                                                          @P_Pagelimit             INT,
                                                          @P_Reissue_Chk           INT)
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      IF OBJECT_ID('tempdb..#tmp_pay_sheets') IS NOT NULL
        DROP TABLE #tmp_pay_sheets

      IF (@P_Eor_Employee_Id IS NULL
          AND @P_Client_Id IS NULL
          AND @P_Project_Id IS NULL
          AND @P_Office_Id IS NULL
          AND @P_Bank_Id IS NULL
          AND (@P_Invoice_Group_Id_From IS NULL
                OR @P_Invoice_Group_Id_To IS NULL)
          AND (@P_Batch_Id_From IS NULL
                OR @P_Batch_Id_To IS NULL)
          AND (@P_Chk_Num_From IS NULL
                OR @P_Chk_Num_To IS NULL)
          AND (@P_Pay_Date_From IS NULL
                OR @P_Pay_Date_To IS NULL))
        BEGIN
            RETURN;
        END

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results

      CREATE TABLE #tmp_pay_sheets
        (
           pay_sheet_id INT
        )

      CREATE INDEX Ix_tmp_pay_sheets_pay_sheet_id
        ON #tmp_pay_sheets (pay_sheet_id)

      BEGIN TRY

          INSERT INTO #tmp_pay_sheets
          SELECT           DISTINCT
                           ps.pay_sheet_id
          FROM             Capspay.Ps_Pay_Sheet ps
          INNER JOIN       Capspay.Ps_Payment pp ON Pp.pay_sheet_id = ps.pay_sheet_id
                                                    AND Pp.is_deleted = 0
		  INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
          INNER JOIN       Capspay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                                  AND Pb.is_deleted = 0
          INNER JOIN       Capspay.Pr_Invoice inv ON Pb.invoice_id = Inv.invoice_id
                                                     AND Inv.is_deleted = 0
          INNER JOIN       Capspay.Pr_Invoice_Group ig ON Inv.invoice_group_id = Ig.invoice_group_id
                                                          AND Ig.is_deleted = 0
          INNER JOIN       Capspay.Cl_Project proj ON Proj.project_id = pb.project_id
                                                      AND Proj.is_deleted = 0
          INNER JOIN       Capspay.Cl_Client cl ON Cl.client_id = proj.client_id
                                                   AND Cl.is_deleted = 0
          WHERE            (@P_Eor_Employee_Id IS NULL
                             OR ps.eor_employee_id = @P_Eor_Employee_Id)
                           AND (@P_Client_Id IS NULL
                                 OR Cl.client_id = @P_Client_Id)
                           AND (@P_Project_Id IS NULL
                                 OR Proj.project_id = @P_Project_Id)
                           AND (@P_Office_Id IS NULL
                                 OR Ig.office_id = @P_Office_Id)
                           AND (@P_Bank_Id IS NULL
                                 OR Ig.bank_id = @P_Bank_Id)
                           AND (@P_Invoice_Group_Id_From IS NULL
                                 OR ps.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To)
                           AND (@P_Batch_Id_From IS NULL
                                 OR Pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To)
                           AND (@P_Chk_Num_From IS NULL
                                 OR Pp.check_number BETWEEN @P_Chk_Num_From AND @P_Chk_Num_To)
                           AND (@P_Pay_Date_From IS NULL
                                 OR Ig.pay_date BETWEEN @P_Pay_Date_From AND Ig.pay_date)
                           AND ig.is_sent_to_accounting = 1

		  IF @P_Eor_Employee_Id IS NOT NULL
			  BEGIN
				  INSERT INTO #tmp_pay_sheets
				  SELECT           DISTINCT
								   ps.pay_sheet_id
				  FROM             Capspay.Ps_Pay_Sheet ps
				  INNER JOIN       Capspay.Ps_Payment pp ON Pp.pay_sheet_id = ps.pay_sheet_id
															AND Pp.is_deleted = 0
				  INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
				  INNER JOIN       Capspay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
														  AND Pb.is_deleted = 0
				  INNER JOIN       Capspay.Pr_Invoice inv ON Pb.invoice_id = Inv.invoice_id
															 AND Inv.is_deleted = 0
				  INNER JOIN       Capspay.Pr_Invoice_Group ig ON Inv.invoice_group_id = Ig.invoice_group_id
																  AND Ig.is_deleted = 0
				  INNER JOIN       Capspay.Cl_Project proj ON Proj.project_id = pb.project_id
															  AND Proj.is_deleted = 0
				  INNER JOIN       Capspay.Cl_Client cl ON Cl.client_id = proj.client_id
														   AND Cl.is_deleted = 0
				  WHERE            (@P_Eor_Employee_Id IS NULL
									 OR ps.eor_employee_id = @P_Eor_Employee_Id)
								   AND (@P_Client_Id IS NULL
										 OR Cl.client_id = @P_Client_Id)
								   AND (@P_Project_Id IS NULL
										 OR Proj.project_id = @P_Project_Id)
								   AND (@P_Office_Id IS NULL
										 OR Ig.office_id = @P_Office_Id)
								   AND (@P_Bank_Id IS NULL
										 OR Ig.bank_id = @P_Bank_Id)
								   AND (@P_Invoice_Group_Id_From IS NULL
										 OR ps.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To)
								   AND (@P_Batch_Id_From IS NULL
										 OR Pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To)
								   AND (@P_Chk_Num_From IS NULL
										 OR Pp.check_number BETWEEN @P_Chk_Num_From AND @P_Chk_Num_To)
								   AND (@P_Pay_Date_From IS NULL
										 OR Ig.pay_date BETWEEN @P_Pay_Date_From AND Ig.pay_date)
								   AND ig.is_sent_to_accounting = 1
				END
			ELSE
			/*this else block is specifict to cover invoice group search*/
				BEGIN
						  INSERT INTO #tmp_pay_sheets
				  SELECT           DISTINCT
								   ps.pay_sheet_id
				  FROM             CapsPay.Pr_Invoice_Group ig
				  INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
				  INNER JOIN       Capspay.Ps_Payment pp ON Pp.pay_sheet_id = ps.pay_sheet_id
															AND Pp.is_deleted = 0
				  INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
				  INNER JOIN       Capspay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
														  AND Pb.is_deleted = 0
				  INNER JOIN       Capspay.Cl_Project proj ON Proj.project_id = pb.project_id
															  AND Proj.is_deleted = 0
				  INNER JOIN       Capspay.Cl_Client cl ON Cl.client_id = proj.client_id
														   AND Cl.is_deleted = 0
				  WHERE            (@P_Eor_Employee_Id IS NULL
									 OR ps.eor_employee_id = @P_Eor_Employee_Id)
								   AND (@P_Client_Id IS NULL
										 OR Cl.client_id = @P_Client_Id)
								   AND (@P_Project_Id IS NULL
										 OR Proj.project_id = @P_Project_Id)
								   AND (@P_Office_Id IS NULL
										 OR Ig.office_id = @P_Office_Id)
								   AND (@P_Bank_Id IS NULL
										 OR Ig.bank_id = @P_Bank_Id)
								   AND (@P_Invoice_Group_Id_From IS NULL
										 OR ps.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To)
								   AND (@P_Batch_Id_From IS NULL
										 OR Pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To)
								   AND (@P_Chk_Num_From IS NULL
										 OR Pp.check_number BETWEEN @P_Chk_Num_From AND @P_Chk_Num_To)
								   AND (@P_Pay_Date_From IS NULL
										 OR Ig.pay_date BETWEEN @P_Pay_Date_From AND Ig.pay_date)
								   AND ig.is_sent_to_accounting = 1
				END
>>>>>>> afbe55dd6... 6271 performance fix for invoce group id parameter

          SELECT *,
                 row_number()
                   OVER(
                     ORDER BY bankname, checknumbersmaximum) AS R_num,
                 NULL AS totalRows
          INTO   #tmp_results
          FROM   (SELECT           DISTINCT
                                   Bat.project_id AS Projectid,
                                   ps.pay_sheet_id AS Paysheetid,
                                   Bank.bank_no AS Banknumber,
                                   Bank.bank_name AS Bankname,
                                   Pmt.min_check_number AS Checknumbersminimum,
                                   Pmt.max_check_number AS Checknumbersmaximum,
                                   CASE
                                     WHEN (Pmt.payment_type = 'D'
                                          --OR ps.net_amount = 0
                                          ) THEN
                                       'C'
                                     ELSE
                                       RTRIM(LTRIM(Pmt.payment_status))
                                   END AS Paymentstatus,
                                   Pmt.payment_type AS Paymenttype,
                                   ps.ssn AS Ssn,
                                   ps.last_name AS Lastname,
                                   ps.first_name AS Firstname,
                                   Ig.pay_date AS Paydate,
                                   Bat.client_name AS Clientname,
                                   Bat.proj_name AS Projectname,
                                   Bat.min_idbatch AS Batchid,
                                   Bat.max_idbatch AS Maxbatchid,
                                   Bat.batch_type AS Batchtype,
                                   ps.net_amount AS Paymentamount,
                                   'PensionAdjustments' AS Eorstatus,
                                   ps.eor_employee_id AS eorEmployeeId
                  FROM             Capspay.Ps_Pay_Sheet ps
                  INNER JOIN       #tmp_pay_sheets Zz ON ps.pay_sheet_id = zz.pay_sheet_id
                  INNER JOIN       Capspay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                                  AND Ig.is_deleted = 0
                  INNER JOIN       Capspay.Aa_Bank Bank ON Bank.bank_id = Ig.bank_id
                  INNER JOIN       (SELECT     Pp.pay_sheet_id,
                                               MIN(check_number) AS Min_check_number,
                                               MAX(check_number) AS Max_check_number,
                                               payment_status AS Payment_status,
                                               payment_type AS Payment_type
                                    FROM       Capspay.Ps_Payment pp
                                    INNER JOIN #tmp_pay_sheets zz ON zz.pay_sheet_id = Pp.pay_sheet_id
                                    WHERE      Pp.is_deleted = 0
                                               AND isnull(Pp.payment_status, '') != 'V'
                                    GROUP      BY
                                     Pp.pay_sheet_id,
                                     payment_status,
                                     payment_type) Pmt ON Pmt.pay_sheet_id = ps.pay_sheet_id
                                                          AND ps.is_deleted = 0
                  INNER JOIN       (SELECT     Tch.pay_sheet_id,
                                               MIN(Tch.batch_id) AS Min_idbatch,
                                               MAX(Tch.batch_id) AS Max_idbatch,
                                               Pb.batch_type Batch_type,
                                               Cl.client_name AS Client_name,
                                               Proj.project_id AS Project_id,
                                               Proj.proj_name AS Proj_name
                                    FROM       Capspay.Tc_Timecard_Header tch
                                    INNER JOIN #tmp_pay_sheets zz ON zz.pay_sheet_id = Tch.pay_sheet_id
                                    INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                          AND ps.is_deleted = 0
                                    INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                                              AND ig.is_deleted = 0
                                    INNER JOIN Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                                      AND Pb.is_deleted = 0
                                                                      AND isnull(Pb.batch_status, '') != 'open'
                                    INNER JOIN Capspay.Cl_Project proj ON Proj.project_id = pb.project_id
                                                                          AND Proj.is_deleted = 0
                                    INNER JOIN Capspay.Cl_Client cl ON Cl.client_id = proj.client_id
                                                                       AND Cl.is_deleted = 0
                                    LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                             AND tcha.is_deleted = 0
                                    LEFT JOIN  Capspay.Tc_Timecard_Header tchadj ON tchadj.timecard_header_adjusted_from_id = tch.timecard_header_id
                                                                                    AND tchadj.is_deleted = 0
                                    LEFT JOIN  Capspay.Tc_Timecard_Header tchadjv ON tchadjv.timecard_header_adjusted_from_id = tchadj.timecard_header_id
                                                                                     AND tchadjv.is_deleted = 0
                                    WHERE      (tchadj.timecard_header_adjusted_from_id IS NULL
                                                 OR 1 = @P_Reissue_Chk)
                                               AND COALESCE(tcha.is_negative_adjustment, 0) = 0
                                               AND Tch.is_deleted = 0
                                    GROUP      BY
                                     Tch.pay_sheet_id,
                                     Pb.batch_type,
                                     Cl.client_name,
                                     Proj.project_id,
                                     Proj.proj_name) Bat ON Bat.pay_sheet_id = ps.pay_sheet_id
                  INNER JOIN       Capspay.Aa_Eor_Status Eor_status ON Eor_status.eor_id = Ig.eor_id
                                                                       AND Eor_status.eor_year = YEAR(Ig.pay_date)
                  INNER JOIN       CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                                                  AND emp.is_deleted = 0
                  RIGHT OUTER JOIN Capspay.Em_Employee cl_emp ON cl_emp.eor_employee_id = emp.eor_employee_id
                                                                 AND cl_emp.is_deleted = 0
                                                                 AND cl_emp.client_id = ig.client_id
                  INNER JOIN       Capspay.Em_Project_Employee proj_emp ON proj_emp.employee_id = cl_emp.employee_id
                                                                           AND proj_emp.is_deleted = 0
                                                                           AND proj_emp.project_id = ig.project_id
                  WHERE            ps.is_deleted = 0
                                   AND ps.net_amount >= 0) AS A

          IF(@P_Pageoffset IS NULL
             AND @P_Pagelimit IS NULL)
            BEGIN
                SELECT COUNT(*) AS Total_rows
                FROM   #tmp_results
            END
          ELSE
            BEGIN
                SELECT TOP(@P_Pagelimit) *
                FROM   #tmp_results
                WHERE  r_num > @P_Pageoffset
                UNION ALL
                SELECT 0 AS Projectid,
                       0 AS Paysheetid,
                       '' AS Banknumber,
                       '' AS Bankname,
                       0 AS Checknumbersminimum,
                       0 AS Checknumbersmaximum,
                       '' AS Paymentstatus,
                       '' AS Paymenttype,
                       '' AS Ssn,
                       '' AS Lastname,
                       '' AS Firstname,
                       '' AS Paydate,
                       '' AS Clientname,
                       '' AS Projectname,
                       0 AS Batchid,
                       0 AS Maxbatchid,
                       '' AS Batchtype,
                       0 AS Paymentamount,
                       '' AS Eorstatus,
                       '' AS eorEmployeeId,
                       NULL AS rownum,
                       COUNT(*) AS totalRows
                FROM   #tmp_results
            END
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH

      IF OBJECT_ID('tempdb..#tmp_pay_sheets') IS NOT NULL
        DROP TABLE #tmp_pay_sheets

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results
  END 
