DROP PROCEDURE [CapsPay].[usp_gtn_get_eor_employee_current_period_list]

Go

CREATE PROCEDURE [CapsPay].[usp_gtn_get_eor_employee_current_period_list] @P_Eor_Id           TINYINT,
                                                                          @P_Invoice_Group_Id BIGINT,
                                                                          @P_Eor_Employee_Id  INT,
                                                                          @P_Pay_Date         DATE,
                                                                          @P_Pay_Frequency    CHAR(2),
                                                                          @P_Pay_Period       INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Pay_Date DATE

      BEGIN Try
          IF @P_Eor_Id IS NULL
              OR @P_Invoice_Group_Id IS NULL
              OR @P_Eor_Employee_Id IS NULL
              OR @P_Pay_Date IS NULL
              OR @P_Pay_Frequency IS NULL
              OR @P_Pay_Period IS NULL
            RETURN;

          -- Check for actual pay date for w2 adjustment 
          SELECT     @V_Pay_Date = COALESCE(MAX(ps1.pay_date), @P_Pay_Date)
          FROM       Capspay.Ps_Pay_Sheet ps1
          INNER JOIN Capspay.Tc_Timecard_Header tch1 ON tch1.pay_sheet_id = ps1.pay_sheet_id
          INNER JOIN(SELECT     MAX(tch.timecard_header_adjusted_from_id) AS Timecard_Header_Adjusted_From_Id
                     FROM       Capspay.Tc_Timecard_Header tch
                     INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                           AND ps.is_deleted = 0
                     WHERE      ps.invoice_group_id = @P_Invoice_Group_Id) cur ON cur.timecard_header_adjusted_from_id = tch1.timecard_header_id
          WHERE      tch1.is_deleted = 0
                     AND ps1.is_deleted = 0

          -- If null and not w2 adjustment, use current pay date
          IF @V_Pay_Date IS NULL
              OR YEAR(@V_Pay_Date) = YEAR(GETDATE())
            SET @V_Pay_Date = @P_Pay_Date

          SELECT          tax.tax_type_id AS taxTypeId,
                          tax_type.tax_type AS taxType,
                          tax.is_employee_tax AS isEmployeeTax,
                          tax.country AS country,
                          tax.[state] AS state,
                          tax.geocode AS geocode,
                          SUM(tax.amount) AS amount,
                          SUM(tax.amount_calculated_on) AS calculatedOn,
                          SUM(tax.taxable_amount) AS taxable
          FROM            Capspay.Ps_Eor_Tax tax
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tax.timecard_header_id = tch.timecard_header_id
                                                            AND ((@P_Pay_Frequency = 'W'
                                                                  AND tch.work_period_w = @P_Pay_Period)
                                                                  OR (@P_Pay_Frequency = 'D'
                                                                      AND tch.work_period_d = @P_Pay_Period)
                                                                  OR (@P_Pay_Frequency = 'BW'
                                                                      AND tch.work_period_bw = @P_Pay_Period)
                                                                  OR (@P_Pay_Frequency = 'SM'
                                                                      AND tch.work_period_sm = @P_Pay_Period)
                                                                  OR (@P_Pay_Frequency = 'M'
                                                                      AND tch.work_period_m = @P_Pay_Period)
                                                                  OR (@P_Pay_Frequency = 'Q'
                                                                      AND tch.work_period_q = @P_Pay_Period)
                                                                  OR (@P_Pay_Frequency = 'SA'
                                                                      AND tch.work_period_sa = @P_Pay_Period)
                                                                  OR (@P_Pay_Frequency = 'A'))
                                                            AND tch.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                     AND ps.eor_employee_id = @P_Eor_Employee_Id
                                                     AND ps.pay_year = YEAR(@V_Pay_Date)
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                         AND ig.eor_id = @P_Eor_Id
                                                         AND ig.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Tax_Type tax_type ON tax.tax_type_id = tax_type.tax_type_id
                                                          AND tax_type.is_deleted = 0
          WHERE           tax.is_deleted = 0
                          AND (ig.is_finalized = 1
                                OR (ig.invoice_group_id = @P_Invoice_Group_Id
                                    AND tax.taxable_amount < 0.00))
          GROUP           BY
            tax.tax_type_id,
            tax_type.[description],
            tax_type.tax_type,
            tax.is_employee_tax,
            tax.country,
            tax.[state],
            tax.geocode
          ORDER           BY
            tax.tax_type_id,
            tax_type.[description],
            country,
            [state],
            geocode,
            is_employee_tax DESC
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

Go 
