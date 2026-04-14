-- CPY-3934: Stored Procedure for Canadian Federal Tax in Payroll History
-- This procedure retrieves Canadian Federal FIT taxes separately from U.S. Federal taxes

CREATE PROCEDURE [CapsPay].[usp_ph_inquiry_employee_pay_hist_canada_federal]
    @P_Eor_Employee_Id INT,
    @P_Pay_Sheet_Id    BIGINT,
    @P_All_Chk_Dates   BIT,
    @P_CheckNumber     INT,
    @P_Chk_Date_From   DATE,
    @P_Chk_Date_To     DATE,
    @P_Tax_Year        INT,
    @P_Quarter         INT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
      DECLARE @V_Pay_Year_Month_To INT
      DECLARE @V_Pay_Year_Month_From INT

      BEGIN TRY
          IF @P_Quarter = 5
            BEGIN
                SET @V_Pay_Year_Month_To = (@P_Tax_Year * 100) + 12
                SET @V_Pay_Year_Month_From = (@P_Tax_Year * 100) + 01
            END
          ELSE
            BEGIN
                SET @V_Pay_Year_Month_To = (@P_Tax_Year * 100) + (3 * @P_Quarter)
                SET @V_Pay_Year_Month_From = (@V_Pay_Year_Month_To - 2)
            END

          SELECT *,
                 ISNULL(canadaFederalWHAmount, 0) AS totalCanadaFederal
          FROM   (SELECT
                             -- Canadian Federal FIT
                             ISNULL(SUM(CASE
                                          WHEN tt.tax_type LIKE '%-FIT-%'
                                              AND em_type.Employee_Type !='NRACW'
                                              AND (tt.country IS NULL OR tt.country = 'CA')
                                              THEN
                                               eor_tax.amount_calculated_on
                                          ELSE
                                            0
                                        END), 0) AS canadaFederalTaxableAmount,
                             ISNULL(SUM(CASE
                                          WHEN tt.tax_type LIKE '%-FIT-%'
                                              AND (tt.country IS NULL OR tt.country = 'CA')
                                              THEN
                                              eor_tax.amount
                                          ELSE
                                            0
                                        END), 0) AS canadaFederalWHAmount

                  FROM       Capspay.Ps_Eor_Tax eor_tax
                  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = eor_tax.timecard_header_id
                                                               AND tch.is_deleted = 0
                  INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                        AND (@P_Eor_Employee_Id IS NULL OR ps.eor_employee_id = @P_Eor_Employee_Id)
                                                        AND eor_tax.is_deleted = 0
                                                        AND ps.is_deleted = 0
                                                        AND (@P_Pay_Sheet_Id IS NULL
                                                              OR ps.pay_sheet_id = @P_Pay_Sheet_Id)
                                                        AND (1900 > @P_Tax_Year
                                                              OR @P_Tax_Year IS NULL
                                                              OR (eor_tax.pay_year_month BETWEEN @V_Pay_Year_Month_From AND @V_Pay_Year_Month_To))
                  INNER JOIN CapsPay.Aa_Employee_Type em_type ON em_type.Employee_Type_Id = ps.Employee_Type_Id AND em_type.Is_Deleted = 0
                  INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                            AND ig.is_checks_printed = 1
                  INNER JOIN Capspay.Pr_Tax_Type tt ON tt.tax_type_id = eor_tax.tax_type_id
                                                       AND tt.is_deleted = 0
                                                       AND tt.country = 'CA'
                  WHERE      eor_tax.is_employee_tax = 1
                             AND (@P_All_Chk_Dates = 1
                                   OR (ps.pay_date BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
                             AND (@P_CheckNumber IS NULL OR ps.Check_Number=@P_CheckNumber)) AS a
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END

GO