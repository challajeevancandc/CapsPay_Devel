SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_ph_inquiry_employee_pay_hist_fed_emp_contrib] @P_Eor_Employee_Id INT,
                                                                              @P_Pay_Sheet_Id    BIGINT,
                                                                              @P_All_Chk_Dates   BIT,
																			  @P_CheckNumber     INT,
                                                                              @P_Chk_Date_From   DATE,
                                                                              @P_Chk_Date_To     DATE,
                                                                              @P_Tax_Year        INT,
                                                                              @P_Quarter         INT-- 1 Q1, -- 2 Q2, -- 3 Q3, --4 Q4, --5 YTD
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

  BEGIN
      BEGIN Try
          DECLARE @V_Pay_Year_Month_To INT
          DECLARE @V_Pay_Year_Month_From INT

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
                 isnull(mediamount, 0)
                 + isnull(mediwhamount, 0)
                 + isnull(ficaamount, 0)
                 + isnull(ficawhamount, 0)
                 + isnull(futataxableamount, 0)
                 + isnull(futawhamount, 0) AS Total
          FROM   (SELECT          isnull(SUM(CASE
                                               WHEN tax_type.overhead_type = 'MED' THEN
                                                 eor_tax.amount_calculated_on
                                               ELSE
                                                 0.00
                                             END), 0) AS mediAmount,
                                  isnull(SUM(CASE
                                               WHEN tax_type.overhead_type = 'MED' THEN
                                                 eor_tax.amount
                                               ELSE
                                                 0.00
                                             END), 0) AS mediWHAmount,
                                  isnull(SUM(CASE
                                               WHEN tax_type.overhead_type = 'FICA' THEN
                                                 eor_tax.amount_calculated_on
                                               ELSE
                                                 0.00
                                             END), 0) AS ficaAmount,
                                  isnull(SUM(CASE
                                               WHEN tax_type.overhead_type = 'FICA' THEN
                                                 eor_tax.amount
                                               ELSE
                                                 0.00
                                             END), 0) AS ficaWHAmount,
                                  --	  SUM(IF(tax_type.overhead_type = 'FUI',eor_tax.amount_calculated_on, 0)) as futaGrossEc, 
                                  isnull(SUM(CASE
                                               WHEN tax_type.tax_type LIKE '%FUTA-000' THEN
                                                 eor_tax.amount_calculated_on
                                               ELSE
                                                 0.00
                                             END), 0) AS futaTaxableAmount,-- Only want FUTA not supplemental
                                  isnull(SUM(CASE
                                               WHEN tax_type.overhead_type = 'FUI' THEN
                                                 eor_tax.amount
                                               ELSE
                                                 0.00
                                             END), 0) AS futaWHAmount
                  FROM            Capspay.Ps_Eor_Tax eor_tax
                  LEFT OUTER JOIN Capspay.Pr_Tax_Type tax_type ON eor_tax.tax_type_id = tax_type.tax_type_id
                                                                  AND tax_type.is_fed = 1
                                                                  AND tax_type.is_employer = 1
                                                                  AND tax_type.overhead_type IN('MED', 'FICA', 'FUI')
                                                                  AND tax_type.is_deleted = 0
                                                                  AND (1900 > @P_Tax_Year
                                                                        OR @P_Tax_Year IS NULL
                                                                        OR (eor_tax.pay_year_month BETWEEN @V_Pay_Year_Month_From AND @V_Pay_Year_Month_To))
                  INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = eor_tax.timecard_header_id
                                                                    AND tch.is_deleted = 0
                  INNER JOIN      Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                             AND (@P_Eor_Employee_Id IS NULL OR ps.eor_employee_id = @P_Eor_Employee_Id)
                                                             AND ps.is_deleted = 0
                                                             AND (@P_Pay_Sheet_Id IS NULL
                                                                   OR ps.pay_sheet_id = @P_Pay_Sheet_Id)
                  INNER JOIN      Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                                 AND ig.is_checks_printed = 1
                  WHERE           eor_tax.is_employee_tax = 0
                                  AND eor_tax.is_deleted = 0
                                  AND (@P_All_Chk_Dates = 1
                                        OR (@P_Chk_Date_From IS NOT NULL
                                            AND ps.pay_date BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
							      AND (@P_CheckNumber IS NULL OR ps.Check_Number=@P_CheckNumber)) AS a
      END Try

      BEGIN Catch
          THROW;
      END Catch
  END

GO
