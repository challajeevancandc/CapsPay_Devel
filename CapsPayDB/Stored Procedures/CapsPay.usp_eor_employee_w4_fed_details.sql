SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [CapsPay].[usp_eor_employee_w4_fed_details] (@P_Invoice_Group_Id BIGINT,
                                                          @P_Batch_Id         BIGINT,
                                                          @P_Eor_Employee_Id  BIGINT,
                                                          @P_Pay_Date         DATE)
WITH RECOMPILE
AS
  BEGIN
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      SET NOCOUNT ON;

      BEGIN TRY
	  IF OBJECT_ID('tempdb..#fedemployeelist') IS NOT NULL
            BEGIN
			PRINT 1
                ;WITH eor_employee_w4_fed
                     AS (SELECT fed.Eor_Employee_W4_Fed_Id,fed.Eor_Employee_Id,fed.Effective_Date
					     FROM CapsPay.Eo_Eor_Employee_W4_Fed fed
						 JOIN (
						 SELECT     
                                              iemp_w4_fed.eor_employee_id,
                                              MAX(iemp_w4_fed.effective_date) AS effective_date
                         FROM       CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed
                         INNER JOIN #fedemployeelist fedemp ON fedemp.eor_employee_id = iemp_w4_fed.eor_employee_id
                         WHERE      iemp_w4_fed.is_deleted = 0
                                    AND CAST(iemp_w4_fed.effective_date AS DATE) <= fedemp.as_of_date
                                    AND YEAR(fedemp.as_of_date) <= 2020
                                    AND NOT EXISTS (SELECT 1
                                                    FROM   CapsPay.Eo_Eor_Employee_W4_Fed ifed
                                                    WHERE  ifed.eor_employee_id = iemp_w4_fed.eor_employee_id
                                                           AND ifed.is_current_w4_federal = 1
                                                           AND ifed.is_deleted = 0)
                         GROUP BY
                           iemp_w4_fed.eor_employee_id) AS maxeff ON maxeff.Eor_Employee_Id = fed.Eor_Employee_Id AND maxeff.Effective_Date = fed.Effective_Date
						   WHERE fed.Is_Current_W4_Federal=0 AND fed.Is_Deleted=0
                         UNION
                         SELECT fed.Eor_Employee_W4_Fed_Id,fed.Eor_Employee_Id,fed.Effective_Date
					     FROM CapsPay.Eo_Eor_Employee_W4_Fed fed
						 JOIN (
						 SELECT     
                                              iemp_w4_fed.eor_employee_id,
                                              MAX(iemp_w4_fed.effective_date) AS effective_date
                         FROM       CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed
                         INNER JOIN #fedemployeelist fedemp ON fedemp.eor_employee_id = iemp_w4_fed.eor_employee_id
                         WHERE      iemp_w4_fed.is_deleted = 0
                                    AND CAST(iemp_w4_fed.effective_date AS DATE) <= fedemp.as_of_date
                                    AND YEAR(fedemp.as_of_date) < 2020
                                    AND iemp_w4_fed.is_current_w4_federal = 0
                                    AND iemp_w4_fed.is_latest = 1
                         GROUP BY
                           iemp_w4_fed.eor_employee_id) AS maxeff ON maxeff.Eor_Employee_Id = fed.Eor_Employee_Id AND maxeff.Effective_Date = fed.Effective_Date
						   WHERE fed.Is_Current_W4_Federal=0 AND fed.Is_Deleted=0
                         UNION
                         SELECT fed.Eor_Employee_W4_Fed_Id,fed.Eor_Employee_Id,fed.Effective_Date
					     FROM CapsPay.Eo_Eor_Employee_W4_Fed fed
						 JOIN (
						 SELECT     
                                              iemp_w4_fed.eor_employee_id,
                                              MAX(iemp_w4_fed.effective_date) AS effective_date
                         FROM       CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed
                         INNER JOIN #fedemployeelist fedemp ON fedemp.eor_employee_id = iemp_w4_fed.eor_employee_id
                         WHERE      iemp_w4_fed.is_deleted = 0
                                    AND CAST(iemp_w4_fed.effective_date AS DATE) <= fedemp.as_of_date
                                    AND YEAR(fedemp.as_of_date) >= 2020
                                    AND iemp_w4_fed.is_current_w4_federal = 1
                                    AND iemp_w4_fed.is_latest = 1
                         GROUP BY
                           iemp_w4_fed.eor_employee_id) AS maxeff ON maxeff.Eor_Employee_Id = fed.Eor_Employee_Id AND maxeff.Effective_Date = fed.Effective_Date
						   WHERE fed.Is_Current_W4_Federal=1
						   AND fed.Is_Deleted=0 AND fed.Is_Deleted=0
                         UNION
                         SELECT fed.Eor_Employee_W4_Fed_Id,fed.Eor_Employee_Id,fed.Effective_Date
					     FROM CapsPay.Eo_Eor_Employee_W4_Fed fed
						 JOIN (
						 SELECT     
                                              iemp_w4_fed.eor_employee_id,
                                              MAX(iemp_w4_fed.effective_date) AS effective_date
                         FROM       CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed
                         INNER JOIN #fedemployeelist fedemp ON fedemp.eor_employee_id = iemp_w4_fed.eor_employee_id
                         WHERE      iemp_w4_fed.is_deleted = 0
                                    AND CAST(iemp_w4_fed.effective_date AS DATE) <= fedemp.as_of_date
                                    AND YEAR(fedemp.as_of_date) >= 2020
                                    AND NOT EXISTS (SELECT 1
                                                    FROM   CapsPay.Eo_Eor_Employee_W4_Fed ifed
                                                    WHERE  ifed.eor_employee_id = iemp_w4_fed.eor_employee_id
                                                           AND ifed.is_current_w4_federal = 1
                                                           AND ifed.is_deleted = 0)
                         GROUP BY
                           iemp_w4_fed.eor_employee_id) AS maxeff ON maxeff.Eor_Employee_Id = fed.Eor_Employee_Id AND maxeff.Effective_Date = fed.Effective_Date
						   WHERE fed.Is_Current_W4_Federal=0
						   AND fed.Is_Deleted=0 AND fed.Is_Deleted=0)
                SELECT *
                FROM   eor_employee_w4_fed;
            END;

          IF (@P_Invoice_Group_Id IS NULL
              AND @P_Eor_Employee_Id IS NOT NULL)
            BEGIN
                WITH eor_employee_w4_fed
                     AS (SELECT TOP ( 1 ) iemp_w4_fed.eor_employee_w4_fed_id
                         FROM   CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed
                         WHERE  iemp_w4_fed.eor_employee_id = @P_Eor_Employee_Id
                                AND iemp_w4_fed.is_deleted = 0
                                AND CAST(iemp_w4_fed.effective_date AS DATE) <= @P_Pay_Date
                                AND YEAR(@P_Pay_Date) < 2020
                                AND NOT EXISTS (SELECT 1
                                                FROM   CapsPay.Eo_Eor_Employee_W4_Fed ifed
                                                WHERE  ifed.eor_employee_id = iemp_w4_fed.eor_employee_id
                                                       AND ifed.is_current_w4_federal = 1
                                                       AND ifed.is_deleted = 0)
                         ORDER  BY
                           iemp_w4_fed.effective_date DESC
                         UNION
                         SELECT TOP ( 1 ) iemp_w4_fed.eor_employee_w4_fed_id
                         FROM   CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed
                         WHERE  iemp_w4_fed.eor_employee_id = @P_Eor_Employee_Id
                                AND iemp_w4_fed.is_deleted = 0
                                AND CAST(iemp_w4_fed.effective_date AS DATE) <= @P_Pay_Date
                                AND YEAR(@P_Pay_Date) < 2020
                                AND iemp_w4_fed.is_current_w4_federal = 0
                                AND iemp_w4_fed.is_latest = 1
                         ORDER  BY
                           iemp_w4_fed.effective_date DESC
                         UNION
                         SELECT TOP ( 1 ) iemp_w4_fed.eor_employee_w4_fed_id
                         FROM   CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed
                         WHERE  iemp_w4_fed.eor_employee_id = @P_Eor_Employee_Id
                                AND iemp_w4_fed.is_deleted = 0
                                AND CAST(iemp_w4_fed.effective_date AS DATE) <= @P_Pay_Date
                                AND YEAR(@P_Pay_Date) >= 2020
                                AND iemp_w4_fed.is_current_w4_federal = 1
                                AND iemp_w4_fed.is_latest = 1
                         ORDER  BY
                           iemp_w4_fed.effective_date DESC
                         UNION
                         SELECT TOP ( 1 ) iemp_w4_fed.eor_employee_w4_fed_id
                         FROM   CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed
                         WHERE  iemp_w4_fed.eor_employee_id = @P_Eor_Employee_Id
                                AND iemp_w4_fed.is_deleted = 0
                                AND CAST(iemp_w4_fed.effective_date AS DATE) <= @P_Pay_Date
                                AND YEAR(@P_Pay_Date) >= 2020
                                AND NOT EXISTS (SELECT 1
                                                FROM   CapsPay.Eo_Eor_Employee_W4_Fed ifed
                                                WHERE  ifed.eor_employee_id = iemp_w4_fed.eor_employee_id
                                                       AND ifed.is_current_w4_federal = 1
                                                       AND ifed.is_deleted = 0)
                         ORDER  BY
                           iemp_w4_fed.effective_date DESC)
                SELECT *
                FROM   eor_employee_w4_fed;
            END;

          IF (@P_Invoice_Group_Id IS NOT NULL
               OR @P_Batch_Id IS NOT NULL)
            BEGIN ;
                WITH eor_employee_w4_fed_ig
                     AS (SELECT fed.Eor_Employee_W4_Fed_Id,fed.Eor_Employee_Id,fed.Effective_Date
					     FROM CapsPay.Eo_Eor_Employee_W4_Fed fed
					     JOIN (
						SELECT   iemp_w4_fed.eor_employee_id,
                                 MAX(iemp_w4_fed.effective_date) AS effective_date
                         FROM   CapsPay.Pr_Invoice_Group ig
                         JOIN   CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                          AND inv.is_deleted = 0
                         JOIN   CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                       AND pb.is_deleted = 0
                         JOIN   CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                  AND tch.is_deleted = 0
                         JOIN   CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed ON iemp_w4_fed.eor_employee_id = tch.eor_employee_id
                         WHERE  (@P_Eor_Employee_Id IS NULL
                                  OR iemp_w4_fed.eor_employee_id = @P_Eor_Employee_Id)
                                AND (@P_Invoice_Group_Id IS NULL
                                      OR ig.invoice_group_id = @P_Invoice_Group_Id)
                                AND (@P_Batch_Id IS NULL
                                      OR pb.batch_id = @P_Batch_Id)
                                AND iemp_w4_fed.is_deleted = 0
                                AND CAST(iemp_w4_fed.effective_date AS DATE) <= @P_Pay_Date
                                AND YEAR(@P_Pay_Date) < 2020
                                AND NOT EXISTS (SELECT 1
                                                FROM   CapsPay.Eo_Eor_Employee_W4_Fed ifed
                                                WHERE  ifed.eor_employee_id = iemp_w4_fed.eor_employee_id
                                                       AND ifed.is_current_w4_federal = 1
                                                       AND ifed.is_deleted = 0)
                         GROUP BY
                           iemp_w4_fed.Eor_Employee_Id) AS maxeff ON maxeff.Eor_Employee_Id = fed.Eor_Employee_Id AND maxeff.effective_date = fed.Effective_Date
						   WHERE fed.Is_Current_W4_Federal=0 AND fed.Is_Deleted=0
                         UNION
						 SELECT fed.Eor_Employee_W4_Fed_Id,fed.Eor_Employee_Id,fed.Effective_Date
					     FROM CapsPay.Eo_Eor_Employee_W4_Fed fed
					     JOIN (
					 
						SELECT   iemp_w4_fed.eor_employee_id,
                                 MAX(iemp_w4_fed.effective_date) AS effective_date
                         FROM   CapsPay.Pr_Invoice_Group ig
                         JOIN   CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                          AND inv.is_deleted = 0
                         JOIN   CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                       AND pb.is_deleted = 0
                         JOIN   CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                  AND tch.is_deleted = 0
                         JOIN   CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed ON iemp_w4_fed.eor_employee_id = tch.eor_employee_id
                         WHERE  (@P_Eor_Employee_Id IS NULL
                                  OR iemp_w4_fed.eor_employee_id = @P_Eor_Employee_Id)
                                AND (@P_Invoice_Group_Id IS NULL
                                      OR ig.invoice_group_id = @P_Invoice_Group_Id)
                                AND (@P_Batch_Id IS NULL
                                      OR pb.batch_id = @P_Batch_Id)
                                AND iemp_w4_fed.is_deleted = 0
                                AND CAST(iemp_w4_fed.effective_date AS DATE) <= @P_Pay_Date
                                AND YEAR(@P_Pay_Date) < 2020
                                AND iemp_w4_fed.is_current_w4_federal = 0
                                AND iemp_w4_fed.is_latest = 1
                         GROUP BY
                           iemp_w4_fed.Eor_Employee_Id) AS maxeff ON maxeff.Eor_Employee_Id = fed.Eor_Employee_Id AND maxeff.effective_date = fed.Effective_Date
						   WHERE fed.Is_Current_W4_Federal=0 AND fed.Is_Deleted=0
                         UNION
						 SELECT fed.Eor_Employee_W4_Fed_Id,fed.Eor_Employee_Id,fed.Effective_Date
					     FROM CapsPay.Eo_Eor_Employee_W4_Fed fed
					     JOIN (
					 
						SELECT   iemp_w4_fed.eor_employee_id,
                                 MAX(iemp_w4_fed.effective_date) AS effective_date
                         FROM   CapsPay.Pr_Invoice_Group ig
                         JOIN   CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                          AND inv.is_deleted = 0
                         JOIN   CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                       AND pb.is_deleted = 0
                         JOIN   CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                  AND tch.is_deleted = 0
                         JOIN   CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed ON iemp_w4_fed.eor_employee_id = tch.eor_employee_id
                         WHERE  (@P_Eor_Employee_Id IS NULL
                                  OR iemp_w4_fed.eor_employee_id = @P_Eor_Employee_Id)
                                AND (@P_Invoice_Group_Id IS NULL
                                      OR ig.invoice_group_id = @P_Invoice_Group_Id)
                                AND (@P_Batch_Id IS NULL
                                      OR pb.batch_id = @P_Batch_Id)
                                AND iemp_w4_fed.is_deleted = 0
                                AND CAST(iemp_w4_fed.effective_date AS DATE) <= @P_Pay_Date
                                AND YEAR(@P_Pay_Date) >= 2020
                                AND iemp_w4_fed.is_current_w4_federal = 1
                                AND iemp_w4_fed.is_latest = 1
                         GROUP BY
                           iemp_w4_fed.Eor_Employee_Id) AS maxeff ON maxeff.Eor_Employee_Id = fed.Eor_Employee_Id AND maxeff.effective_date = fed.Effective_Date
						   WHERE fed.Is_Current_W4_Federal=1 AND fed.Is_Deleted=0
                         UNION
						 SELECT fed.Eor_Employee_W4_Fed_Id,fed.Eor_Employee_Id,fed.Effective_Date
					     FROM CapsPay.Eo_Eor_Employee_W4_Fed fed
					     JOIN (
					 
						SELECT   iemp_w4_fed.eor_employee_id,
                                 MAX(iemp_w4_fed.effective_date) AS effective_date
                         FROM   CapsPay.Pr_Invoice_Group ig
                         JOIN   CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                          AND inv.is_deleted = 0
                         JOIN   CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                       AND pb.is_deleted = 0
                         JOIN   CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                  AND tch.is_deleted = 0
                         JOIN   CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed ON iemp_w4_fed.eor_employee_id = tch.eor_employee_id
                         WHERE  (@P_Eor_Employee_Id IS NULL
                                  OR iemp_w4_fed.eor_employee_id = @P_Eor_Employee_Id)
                                AND (@P_Invoice_Group_Id IS NULL
                                      OR ig.invoice_group_id = @P_Invoice_Group_Id)
                                AND (@P_Batch_Id IS NULL
                                      OR pb.batch_id = @P_Batch_Id)
                                AND iemp_w4_fed.is_deleted = 0
                                AND CAST(iemp_w4_fed.effective_date AS DATE) <= @P_Pay_Date
                                AND YEAR(@P_Pay_Date) >= 2020
                                AND NOT EXISTS (SELECT 1
                                                FROM   CapsPay.Eo_Eor_Employee_W4_Fed ifed
                                                WHERE  ifed.eor_employee_id = iemp_w4_fed.eor_employee_id
                                                       AND ifed.is_current_w4_federal = 1
                                                       AND ifed.is_deleted = 0)
                         GROUP BY
                           iemp_w4_fed.Eor_Employee_Id) AS maxeff ON maxeff.Eor_Employee_Id = fed.Eor_Employee_Id AND maxeff.effective_date = fed.Effective_Date
						   WHERE fed.Is_Current_W4_Federal=0 AND fed.Is_Deleted=0)
                SELECT *
                FROM   eor_employee_w4_fed_ig;
            END;

			       IF (@P_Invoice_Group_Id IS NOT NULL
               OR @P_Batch_Id IS NULL)
            BEGIN ;
                WITH eor_employee_w4_fed_ig
                     AS (SELECT fed.Eor_Employee_W4_Fed_Id,fed.Eor_Employee_Id,fed.Effective_Date
					     FROM CapsPay.Eo_Eor_Employee_W4_Fed fed
					     JOIN (
						SELECT   iemp_w4_fed.eor_employee_id,
                                 MAX(iemp_w4_fed.effective_date) AS effective_date
                         FROM   CapsPay.Pr_Invoice_Group ig
                         JOIN   CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                          AND inv.is_deleted = 0
                         JOIN   CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                       AND pb.is_deleted = 0
                         JOIN   CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                  AND tch.is_deleted = 0
                         JOIN   CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed ON iemp_w4_fed.eor_employee_id = tch.eor_employee_id
                         WHERE  (@P_Eor_Employee_Id IS NULL
                                  OR iemp_w4_fed.eor_employee_id = @P_Eor_Employee_Id)
                                AND (@P_Invoice_Group_Id IS NULL
                                      OR ig.invoice_group_id = @P_Invoice_Group_Id)
                                AND (@P_Batch_Id IS NULL
                                      OR pb.batch_id = @P_Batch_Id)
                                AND iemp_w4_fed.is_deleted = 0
                                AND CAST(iemp_w4_fed.effective_date AS DATE) <= @P_Pay_Date
                                AND YEAR(@P_Pay_Date) < 2020
                                AND NOT EXISTS (SELECT 1
                                                FROM   CapsPay.Eo_Eor_Employee_W4_Fed ifed
                                                WHERE  ifed.eor_employee_id = iemp_w4_fed.eor_employee_id
                                                       AND ifed.is_current_w4_federal = 1
                                                       AND ifed.is_deleted = 0)
                         GROUP BY
                           iemp_w4_fed.Eor_Employee_Id) AS maxeff ON maxeff.Eor_Employee_Id = fed.Eor_Employee_Id AND maxeff.effective_date = fed.Effective_Date
						   WHERE fed.Is_Current_W4_Federal=0 AND fed.Is_Deleted=0
                         UNION
						 SELECT fed.Eor_Employee_W4_Fed_Id,fed.Eor_Employee_Id,fed.Effective_Date
					     FROM CapsPay.Eo_Eor_Employee_W4_Fed fed
					     JOIN (
					 
						SELECT   iemp_w4_fed.eor_employee_id,
                                 MAX(iemp_w4_fed.effective_date) AS effective_date
                         FROM   CapsPay.Pr_Invoice_Group ig
                         JOIN   CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                          AND inv.is_deleted = 0
                         JOIN   CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                       AND pb.is_deleted = 0
                         JOIN   CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                  AND tch.is_deleted = 0
                         JOIN   CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed ON iemp_w4_fed.eor_employee_id = tch.eor_employee_id
                         WHERE  (@P_Eor_Employee_Id IS NULL
                                  OR iemp_w4_fed.eor_employee_id = @P_Eor_Employee_Id)
                                AND (@P_Invoice_Group_Id IS NULL
                                      OR ig.invoice_group_id = @P_Invoice_Group_Id)
                                AND (@P_Batch_Id IS NULL
                                      OR pb.batch_id = @P_Batch_Id)
                                AND iemp_w4_fed.is_deleted = 0
                                AND CAST(iemp_w4_fed.effective_date AS DATE) <= @P_Pay_Date
                                AND YEAR(@P_Pay_Date) < 2020
                                AND iemp_w4_fed.is_current_w4_federal = 0
                                AND iemp_w4_fed.is_latest = 1
                         GROUP BY
                           iemp_w4_fed.Eor_Employee_Id) AS maxeff ON maxeff.Eor_Employee_Id = fed.Eor_Employee_Id AND maxeff.effective_date = fed.Effective_Date
						   WHERE fed.Is_Current_W4_Federal=0 AND fed.Is_Deleted=0
                         UNION
						 SELECT fed.Eor_Employee_W4_Fed_Id,fed.Eor_Employee_Id,fed.Effective_Date
					     FROM CapsPay.Eo_Eor_Employee_W4_Fed fed
					     JOIN (
					 
						SELECT   iemp_w4_fed.eor_employee_id,
                                 MAX(iemp_w4_fed.effective_date) AS effective_date
                         FROM   CapsPay.Pr_Invoice_Group ig
                         JOIN   CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                          AND inv.is_deleted = 0
                         JOIN   CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                       AND pb.is_deleted = 0
                         JOIN   CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                  AND tch.is_deleted = 0
                         JOIN   CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed ON iemp_w4_fed.eor_employee_id = tch.eor_employee_id
                         WHERE  (@P_Eor_Employee_Id IS NULL
                                  OR iemp_w4_fed.eor_employee_id = @P_Eor_Employee_Id)
                                AND (@P_Invoice_Group_Id IS NULL
                                      OR ig.invoice_group_id = @P_Invoice_Group_Id)
                                AND (@P_Batch_Id IS NULL
                                      OR pb.batch_id = @P_Batch_Id)
                                AND iemp_w4_fed.is_deleted = 0
                                AND CAST(iemp_w4_fed.effective_date AS DATE) <= @P_Pay_Date
                                AND YEAR(@P_Pay_Date) >= 2020
                                AND iemp_w4_fed.is_current_w4_federal = 1
                                AND iemp_w4_fed.is_latest = 1
                         GROUP BY
                           iemp_w4_fed.Eor_Employee_Id) AS maxeff ON maxeff.Eor_Employee_Id = fed.Eor_Employee_Id AND maxeff.effective_date = fed.Effective_Date
						   WHERE fed.Is_Current_W4_Federal=1 AND fed.Is_Deleted=0
                         UNION
						 SELECT fed.Eor_Employee_W4_Fed_Id,fed.Eor_Employee_Id,fed.Effective_Date
					     FROM CapsPay.Eo_Eor_Employee_W4_Fed fed
					     JOIN (
					 
						SELECT   iemp_w4_fed.eor_employee_id,
                                 MAX(iemp_w4_fed.effective_date) AS effective_date
                         FROM   CapsPay.Pr_Invoice_Group ig
                         JOIN   CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                          AND inv.is_deleted = 0
                         JOIN   CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                       AND pb.is_deleted = 0
                         JOIN   CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                  AND tch.is_deleted = 0
                         JOIN   CapsPay.Eo_Eor_Employee_W4_Fed iemp_w4_fed ON iemp_w4_fed.eor_employee_id = tch.eor_employee_id
                         WHERE  (@P_Eor_Employee_Id IS NULL
                                  OR iemp_w4_fed.eor_employee_id = @P_Eor_Employee_Id)
                                AND (@P_Invoice_Group_Id IS NULL
                                      OR ig.invoice_group_id = @P_Invoice_Group_Id)
                                AND (@P_Batch_Id IS NULL
                                      OR pb.batch_id = @P_Batch_Id)
                                AND iemp_w4_fed.is_deleted = 0
                                AND CAST(iemp_w4_fed.effective_date AS DATE) <= @P_Pay_Date
                                AND YEAR(@P_Pay_Date) >= 2020
                                AND NOT EXISTS (SELECT 1
                                                FROM   CapsPay.Eo_Eor_Employee_W4_Fed ifed
                                                WHERE  ifed.eor_employee_id = iemp_w4_fed.eor_employee_id
                                                       AND ifed.is_current_w4_federal = 1
                                                       AND ifed.is_deleted = 0)
                         GROUP BY
                           iemp_w4_fed.Eor_Employee_Id) AS maxeff ON maxeff.Eor_Employee_Id = fed.Eor_Employee_Id AND maxeff.effective_date = fed.Effective_Date
						   WHERE fed.Is_Current_W4_Federal=0 AND fed.Is_Deleted=0)
                SELECT *
                FROM   eor_employee_w4_fed_ig;
            END;

      END TRY

      BEGIN CATCH
          THROW;
      END CATCH;
  END; 
