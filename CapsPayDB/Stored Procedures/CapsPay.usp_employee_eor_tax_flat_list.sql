CREATE PROCEDURE CapsPay.usp_employee_eor_tax_flat_list (@P_Eor_Id           TINYINT,
                                                         @P_Invoice_Group_Id BIGINT,
                                                         @P_Eor_Employee_Id  INT,
                                                         @P_Pay_Date         DATE,
                                                         @P_Pay_Frequency    VARCHAR(2))
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      BEGIN TRY
          IF @P_Eor_Id IS NULL
              OR @P_Invoice_Group_Id IS NULL
              OR @P_Eor_Employee_Id IS NULL
              OR @P_Pay_Date IS NULL
            RETURN;

          SELECT          tax.tax_type_id AS taxtypeId,
                          tax_type.tax_type AS taxType,
                          tax.is_employee_tax AS isEmployeeTax,
                          tax.country AS country,
                          tax.[state] AS state,
                          tax.geocode AS geoCode,
                          SUM(tax.amount) AS amount,
                          SUM(tax.amount_calculated_on) AS calculatedOn,
                          SUM(tax.taxable_amount) AS taxable
          FROM            Capspay.Ps_Eor_Tax tax
          INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tax.timecard_header_id
                                                            AND tch.is_deleted = 0
          INNER JOIN      Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                     AND ps.eor_employee_id = @P_Eor_Employee_Id
                                                     AND ps.pay_year = YEAR(@P_Pay_Date)
                                                     AND (
                                                         --Daily
                                                         (@P_Pay_Frequency = 'D'
                                                          AND CASE
                                                                WHEN CAST(DATEPART(QUARTER, ps.pay_date) AS INT) = 1
                                                                      OR CAST(DATEPART(QUARTER, ps.pay_date) AS INT) = 2 THEN
                                                                  '1'
                                                                WHEN CAST(DATEPART(QUARTER, ps.pay_date) AS INT) = 3
                                                                      OR CAST(DATEPART(QUARTER, ps.pay_date) AS INT) = 4 THEN
                                                                  '2'
                                                              END = CASE
                                                                      WHEN CAST(DATEPART(QUARTER, @P_Pay_Date) AS INT) = 1
                                                                            OR CAST(DATEPART(QUARTER, @P_Pay_Date) AS INT) = 2 THEN
                                                                        '1'
                                                                      WHEN CAST(DATEPART(QUARTER, @P_Pay_Date) AS INT) = 3
                                                                            OR CAST(DATEPART(QUARTER, @P_Pay_Date) AS INT) = 4 THEN
                                                                        '2'
                                                                    END)
                                                          -- Weekly
                                                          OR (@P_Pay_Frequency = 'W'
                                                              AND DATEPART(WEEK, ps.pay_date) = DATEPART(WEEK, @P_Pay_Date))
                                                          -- BiWeekly
                                                          OR (@P_Pay_Frequency = 'BW'
                                                              AND (FLOOR(DATEPART(WEEK, ps.pay_date) / 2) + DATEPART(WEEK, ps.pay_date) % 2) = (FLOOR(DATEPART(WEEK, @P_Pay_Date) / 2) +
                                                                                                                                                DATEPART(WEEK, @P_Pay_Date) % 2))
                                                          --Semi Monthly
                                                          OR (@P_Pay_Frequency = 'SM'
                                                              AND CASE
                                                                    WHEN DATEPART(DAY, ps.pay_date) <= 15 THEN
                                                                      ((DATEPART(MONTH, ps.pay_date) * 2) - 1)
                                                                    ELSE
                                                                      (DATEPART(MONTH, ps.pay_date) * 2)
                                                                  END = CASE
                                                                          WHEN DATEPART(DAY, @P_Pay_Date) <= 15 THEN
                                                                            ((DATEPART(MONTH, @P_Pay_Date) * 2) - 1)
                                                                          ELSE
                                                                            (DATEPART(MONTH, @P_Pay_Date) * 2)
                                                                        END)
                                                          --Monthly
                                                          OR (@P_Pay_Frequency = 'M'
                                                              AND DATEPART(MONTH, ps.pay_date) = DATEPART(MONTH, @P_Pay_Date))
                                                          --Quarterly
                                                          OR (@P_Pay_Frequency = 'Q'
                                                              AND DATEPART(QUARTER, ps.pay_date) = DATEPART(QUARTER, @P_Pay_Date))
                                                          --Semi Annual
                                                          OR (@P_Pay_Frequency = 'SA'
                                                              AND IIF(DATEPART(MONTH, ps.pay_date) < 7, 1, 2) = IIF(DATEPART(MONTH, @P_Pay_Date) < 7, 1, 2))
                                                          --Annually
                                                          OR (@P_Pay_Frequency = 'A'
                                                              AND ps.pay_year = YEAR(@P_Pay_Date)))
                                                     AND ps.pay_date <= @P_Pay_Date
                                                     AND ps.is_deleted = 0
          INNER JOIN      Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                         AND ig.eor_id = @P_Eor_Id
                                                         AND ig.is_deleted = 0
          LEFT OUTER JOIN Capspay.Pr_Tax_Type tax_type ON tax.tax_type_id = tax_type.tax_type_id
                                                          AND tax_type.is_deleted = 0
          WHERE           tax.is_deleted = 0
                          AND (ig.is_finalized = 1
                                OR (ig.invoice_group_id = @P_Invoice_Group_Id
                                    AND tax.taxable_amount < 0.00--Check why it is required
                                   ))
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
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO 
