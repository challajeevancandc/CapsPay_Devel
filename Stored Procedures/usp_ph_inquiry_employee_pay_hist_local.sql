DROP PROCEDURE [CapsPay].[usp_ph_inquiry_employee_pay_hist_local]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [CapsPay].[usp_ph_inquiry_employee_pay_hist_local] @P_Eor_Employee_Id INT,
                                                                    @P_Pay_Sheet_Id    BIGINT,
                                                                    @P_All_Chk_Dates   INT,
                                                                    @P_Chk_Date_From   DATE,
                                                                    @P_Chk_Date_To     DATE,
                                                                    @P_Tax_Year        INT,
                                                                    @P_Quarter         INT-- 1 Q1, -- 2 Q2, -- 3 Q3, --4 Q4, --5 YTD
AS
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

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
                SET @V_Pay_Year_Month_From = @V_Pay_Year_Month_To - 2
            END

          CREATE TABLE #tmp_results
            (
               Totals           VARCHAR(10),
               localGross    DECIMAL(18, 2),
               localWh DECIMAL(18, 2),
               localCode       VARCHAR(50)
            )
	     
		INSERT INTO #tmp_results
          SELECT     'Totals' AS Totals,
		           SUM(eor_tax.amount_calculated_on) AS localGross,
                     SUM(eor_tax.amount) AS localWh,
                     tax_type.[description] AS localCode
          FROM       Capspay.Ps_Eor_Tax eor_tax
          INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = eor_tax.timecard_header_id
                                                       AND tch.is_deleted = 0
          INNER JOIN Capspay.Pr_Tax_Type tax_type ON eor_tax.tax_type_id = tax_type.tax_type_id
                                                     AND tax_type.is_local = 1
                                                     AND tax_type.is_employer = 0
                                                     AND tax_type.is_deleted = 0
                                                     AND (1900 > @P_Tax_Year
                                                           OR (eor_tax.pay_year_month BETWEEN @V_Pay_Year_Month_From AND @V_Pay_Year_Month_To))
          INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                AND ps.eor_employee_id = @P_Eor_Employee_Id
                                                AND ps.is_deleted = 0
                                                AND (@P_Pay_Sheet_Id IS NULL
                                                      OR ps.pay_sheet_id = @P_Pay_Sheet_Id)
          INNER JOIN Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                    AND ig.is_checks_printed = 1
          WHERE      eor_tax.is_deleted = 0
                     AND (@P_All_Chk_Dates = 1
                           OR (ps.pay_date BETWEEN @P_Chk_Date_From AND @P_Chk_Date_To))
          GROUP      BY
            tax_type.tax_type,
            tax_type.[state],
            tax_type.[description]

          SELECT 
                 SUM(localGross) AS localGross,
                 SUM(localWh) AS localWh,
                 localCode
          FROM   #tmp_results
          GROUP  BY
            Grouping Sets((localCode), (Totals))

      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END


GO


