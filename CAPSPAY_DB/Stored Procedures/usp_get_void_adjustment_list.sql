SET Ansi_nulls ON
Go

SET Quoted_identifier ON
Go

ALTER PROCEDURE [CapsPay].[usp_get_void_adjustment_list] (@P_Eor_Employee_Id       INT,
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
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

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
            --SELECT NULL AS Projectid,
            --       NULL AS Paysheetid,
            --       NULL AS Banknumber,
            --       NULL AS Bankname,
            --       NULL AS Checknumbersminimum,
            --       NULL AS Checknumbersmaximum,
            --       NULL Paymentstatus,
            --       NULL AS Paymenttype,
            --       NULL AS Ssn,
            --       NULL AS Lastname,
            --       NULL AS Firstname,
            --       NULL AS Paydate,
            --       NULL AS Clientname,
            --       NULL AS Projectname,
            --       NULL AS Batchid,
            --       NULL AS Maxbatchid,
            --       NULL AS Batchtype,
            --       NULL AS Paymentamount,
            --       'Error' AS Eorstatus;
      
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

      BEGIN Try
          INSERT INTO #tmp_pay_sheets
          SELECT     DISTINCT
                     Ps.pay_sheet_id
          FROM       Capspay.Ps_Pay_Sheet ps
          INNER JOIN Capspay.Vw_Employee_Keys emp_keys ON Emp_keys.eor_employee_id = Ps.eor_employee_id
          INNER JOIN Capspay.Ps_Payment pp ON Pp.pay_sheet_id = Ps.pay_sheet_id
                                              AND Pp.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Ps.invoice_group_id
                                                    AND Ig.is_deleted = 0
          INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Ig.invoice_group_id
                                               AND Inv.is_deleted = 0
          INNER JOIN Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                            AND Pb.is_deleted = 0
          INNER JOIN Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                AND Proj.is_deleted = 0
          INNER JOIN Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                             AND Cl.is_deleted = 0
          WHERE      (@P_Eor_Employee_Id IS NULL
                       OR Emp_keys.eor_employee_id = @P_Eor_Employee_Id)
                     AND (@P_Client_Id IS NULL
                           OR Cl.client_id = @P_Client_Id)
                     AND (@P_Project_Id IS NULL
                           OR Proj.project_id = @P_Project_Id)
                     AND (@P_Office_Id IS NULL
                           OR Ig.office_id = @P_Office_Id)
                     AND (@P_Bank_Id IS NULL
                           OR Ig.bank_id = @P_Bank_Id)
                     AND (@P_Invoice_Group_Id_From IS NULL
                           OR Ps.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To)
                     AND (@P_Batch_Id_From IS NULL
                           OR Pb.batch_id BETWEEN @P_Batch_Id_From AND @P_Batch_Id_To)
                     AND (@P_Chk_Num_From IS NULL
                           OR Pp.check_number BETWEEN @P_Chk_Num_From AND @P_Chk_Num_To)
                     AND (@P_Pay_Date_From IS NULL
                           OR Ig.pay_date BETWEEN @P_Pay_Date_From AND Ig.pay_date)

          SELECT *,
                 row_number()
                   OVER(
                     ORDER BY bankname, checknumbersmaximum) R_num
          INTO   #tmp_results
          FROM   (SELECT     DISTINCT
                             Bat.project_id AS Projectid,
                             Ps.pay_sheet_id AS Paysheetid,
                             Bank.bank_no AS Banknumber,
                             Bank.bank_name AS Bankname,
                             Pmt.min_check_number AS Checknumbersminimum,
                             Pmt.max_check_number AS Checknumbersmaximum,
                             CASE
                               WHEN (Pmt.payment_type = 'D'
                                      OR Ps.net_amount = 0) THEN
                                 'C'
                               ELSE
                                 RTRIM(LTRIM(Pmt.payment_status))
                             END AS Paymentstatus,
                             Pmt.payment_type AS Paymenttype,
                             Emp_keys.eor_ssn AS Ssn,
                             Emp_keys.eor_last_name AS Lastname,
                             Emp_keys.eor_first_name AS Firstname,
                             Ig.pay_date AS Paydate,
                             Bat.client_name AS Clientname,
                             Bat.proj_name AS Projectname,
                             Bat.min_idbatch AS Batchid,
                             Bat.max_idbatch AS Maxbatchid,
                             Bat.batch_type AS Batchtype,
                             Ps.net_amount AS Paymentamount,
                             'PensionAdjustments' AS Eorstatus
                  FROM       Capspay.Ps_Pay_Sheet Ps
                  INNER JOIN #tmp_pay_sheets Zz ON Ps.pay_sheet_id = Zz.pay_sheet_id
                  INNER JOIN Capspay.Pr_Invoice_Group Ig ON Ig.invoice_group_id = Ps.invoice_group_id
                                                            AND Ig.is_deleted = 0
                  INNER JOIN Capspay.Vw_Employee_Keys Emp_keys ON Emp_keys.eor_employee_id = Ps.eor_employee_id
                  INNER JOIN Capspay.Aa_Bank Bank ON Bank.bank_id = Ig.bank_id
                  INNER JOIN (SELECT     Pp.pay_sheet_id,
                                         MIN(check_number) AS Min_check_number,
                                         MAX(check_number) AS Max_check_number,
                                         payment_status AS Payment_status,
                                         payment_type AS Payment_type
                              FROM       Capspay.Ps_Payment pp
                              INNER JOIN #tmp_pay_sheets zz ON Zz.pay_sheet_id = Pp.pay_sheet_id
                              WHERE      Pp.is_deleted = 0
                                         AND isnull(Pp.payment_status, '') != 'V'
                              GROUP      BY
                               Pp.pay_sheet_id,
                               payment_status,
                               payment_type) Pmt ON Pmt.pay_sheet_id = Ps.pay_sheet_id
                                                    AND Ps.is_deleted = 0
                  INNER JOIN(SELECT          Tch.pay_sheet_id,
                                             MIN(Tch.batch_id) AS Min_idbatch,
                                             MAX(Tch.batch_id) AS Max_idbatch,
                                             Pb.batch_type Batch_type,
                                             Cl.client_name AS Client_name,
                                             Proj.project_id AS Project_id,
                                             Proj.proj_name AS Proj_name
                             FROM            Capspay.Tc_Timecard_Header tch
                             INNER JOIN      #tmp_pay_sheets zz ON Zz.pay_sheet_id = Tch.pay_sheet_id
                             --INNER JOIN      Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_adjustment_id = Tch.timecard_header_id
                             --                                                              AND ISNULL(tcha.is_negative_adjustment,0) = 0
                             --                                                              AND Tcha.is_deleted = 0
                             INNER JOIN      Capspay.Pa_Batch pb ON Pb.batch_id = Tch.batch_id
                                                                    AND Pb.is_deleted = 0
                                                                    AND Pb.batch_status != 'open'
                             INNER JOIN      Capspay.Cl_Project proj ON Proj.project_id = Pb.project_id
                                                                        AND Proj.is_deleted = 0
                             INNER JOIN      Capspay.Cl_Client cl ON Cl.client_id = Proj.client_id
                                                                     AND Cl.is_deleted = 0
                             LEFT OUTER JOIN Capspay.Tc_Timecard_Header tch_adj ON Tch_adj.timecard_header_id = Tch.timecard_header_adjusted_from_id
                                                                                   AND Tch_adj.is_deleted = 0
                             --INNER JOIN      Capspay.Tc_Timecard_Header tch_adj_void ON Tch_adj_void.timecard_header_id = Tch_adj.timecard_header_adjusted_from_id
                             --                                                           AND Tch_adj_void.is_deleted = 0
                             --INNER JOIN      Capspay.Tc_Timecard_Header_Adjustment tcha_adj_void ON Tcha_adj_void.timecard_header_adjustment_id = Tch_adj_void.timecard_header_id
                             --                                                                       AND Tcha_adj_void.void_type = 'Void'
                             WHERE           --1 = @P_Reissue_Chk  AND 
                              Tch.is_deleted = 0
                             GROUP           BY
                              Tch.pay_sheet_id,
                              Pb.batch_type,
                              Cl.client_name,
                              Proj.project_id,
                              Proj.proj_name) Bat ON Bat.pay_sheet_id = Ps.pay_sheet_id
                  INNER JOIN Capspay.Aa_Eor_Status Eor_status ON Eor_status.eor_id = Ig.eor_id
                                                                 AND Eor_status.eor_year = YEAR(Ig.pay_date)
                  WHERE      Ps.is_deleted = 0
                             AND Ps.net_amount >= 0) AS A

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
            END
      END Try

      BEGIN Catch
          THROW;
      END Catch

      IF OBJECT_ID('tempdb..#tmp_pay_sheets') IS NOT NULL
        DROP TABLE #tmp_pay_sheets

      IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results
  END

Go 
