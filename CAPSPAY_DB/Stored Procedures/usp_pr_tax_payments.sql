SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_pr_tax_payments] @P_Eor_Id   TINYINT,
                                                 @P_State    VARCHAR(2),
                                                 @P_Tax_Year INT,
                                                 @P_Tax_Qtr  INT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Start_Pym INT;
      DECLARE @V_End_Pym INT;

      BEGIN Try
          --If tax year or tax quarter parameters null then exit sp
          IF @P_Tax_Year IS NULL
              OR @P_Tax_Qtr IS NULL
            RETURN;

          --Derive Start Pay Month and End Pay Month based on parameters
          SET @V_Start_Pym = (@P_Tax_Year * 100) + iif(@P_Tax_Qtr = 1, 1, iif(@P_Tax_Qtr = 2, 4, iif(@P_Tax_Qtr = 3, 7, iif(@P_Tax_Qtr = 4, 10, 1))));
          SET @V_End_Pym = (@P_Tax_Year * 100) + iif(@P_Tax_Qtr = 1, 3, iif(@P_Tax_Qtr = 2, 6, iif(@P_Tax_Qtr = 3, 9, iif(@P_Tax_Qtr = 4, 12, 12))));

          WITH Paid_taxes(tax_type_id, tax_paid)
               AS (SELECT tax_type_id,
                          SUM(amount) AS tax_paid
                   FROM   Capspay.Pr_Tax_Payment
                   WHERE  tax_year_month BETWEEN @V_Start_Pym AND @V_End_Pym
                          AND is_deleted = 0
                          AND eor_id = @P_Eor_Id
                   GROUP  BY
                    tax_type_id)
          --Result
          SELECT          a.*,
                          CONVERT(FLOAT, paid.tax_paid) AS taxPaid,
                          CONVERT(FLOAT, (taxwithheld - isnull(paid.tax_paid, 0))) AS taxDue
          FROM            (SELECT          pt.tax_type_id AS taxTypeId,
                                           pt.state AS state,
                                           tt.tax_type AS taxType,
                                           tt.description AS description,
                                           tt.mastertax_code AS mastertaxCode,
                                           MIN(pt.pay_year_month) AS fromPayYearMonth,
                                           MAX(pt.pay_year_month) AS toPayYearMonth,
                                           SUM(pt.amount_calculated_on) AS calculatedOn,
                                           SUM(pt.amount) AS taxWithheld
                           FROM            Capspay.Ps_Eor_Tax pt
                           INNER JOIN      Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = pt.timecard_header_id
                                                                             AND tch.is_deleted = 0
                           INNER JOIN      Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                      AND pt.is_deleted = 0
                                                                      AND ps.is_deleted = 0
                           INNER JOIN      Capspay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                                          AND ig.eor_id = @P_Eor_Id
                                                                          AND ig.is_deleted = 0
                                                                          AND ig.is_sent_to_accounting = 1
                           INNER JOIN      Capspay.Pr_Tax_Type tt ON pt.tax_type_id = tt.tax_type_id
                           LEFT OUTER JOIN Capspay.Pr_Tax_Non_Symmetry ns ON ns.tax_type_id = tt.tax_type_id
                                                                             AND tt.is_symmetry = 0
                                                                             AND ns.is_deleted = 0
                           WHERE           (pt.state = @P_State
                                             OR (@P_State IS NULL
                                                 AND tt.is_fed = 1)
                                             OR (@P_State = 'CANADA'
                                                 AND isnull(ns.tax_type_id, 0) != 0
                                                 AND ns.country = 'CA'))
                                           AND pt.pay_year_month BETWEEN @V_Start_Pym AND @V_End_Pym
                           GROUP           BY
                            pt.tax_type_id,
                            pt.state,
                            tt.tax_type,
                            tt.description,
                            tt.mastertax_code) AS a
          LEFT OUTER JOIN Paid_taxes paid ON a.taxtypeid = paid.tax_type_id
          ORDER           BY
            state,
            mastertaxcode,
            taxtype,
            description
      END Try

      BEGIN Catch
          THROW;
      END Catch;
  END;

Go 
