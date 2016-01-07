DROP PROCEDURE [CapsPay].[usp_pr_tax_payments]

GO

CREATE PROCEDURE [CapsPay].[usp_pr_tax_payments] @p_eor_id   TINYINT,
                                                 @p_state    VARCHAR(2),
                                                 @p_tax_year INT,
                                                 @p_tax_qtr  INT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @v_start_pym INT;
      DECLARE @v_end_pym INT;

      BEGIN TRY
          --If tax year or tax quarter parameters null then exit sp
          IF @p_tax_year IS NULL
              OR @p_tax_qtr IS NULL
            RETURN;

          --Derive Start Pay Month and End Pay Month based on parameters
          SET @v_start_pym = (@p_tax_year * 100) + iif(@p_tax_qtr = 1, 1, iif(@p_tax_qtr = 2, 4, iif(@p_tax_qtr = 3, 7, iif(@p_tax_qtr = 4, 10, 1))));
          SET @v_end_pym = (@p_tax_year * 100) + iif(@p_tax_qtr = 1, 3, iif(@p_tax_qtr = 2, 6, iif(@p_tax_qtr = 3, 9, iif(@p_tax_qtr = 4, 12, 12))));

          WITH paid_taxes(tax_type_id, tax_paid)
               AS (SELECT tax_type_id,
                          SUM(amount) AS tax_paid
                   FROM   CapsPay.pr_tax_payment
                   WHERE  tax_year_month BETWEEN @v_start_pym AND @v_end_pym
                          AND is_deleted = 0
                          AND eor_id = @p_eor_id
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
                           FROM            CapsPay.ps_eor_tax pt
                           INNER JOIN      CapsPay.tc_timecard_header tch ON tch.timecard_header_id = pt.timecard_header_id
                                                                             AND tch.is_deleted = 0
                           INNER JOIN      CapsPay.ps_pay_sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                      AND pt.is_deleted = 0
                                                                      AND ps.is_deleted = 0
                           INNER JOIN      CapsPay.pr_invoice_group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                                          AND ig.eor_id = @p_eor_id
                                                                          AND ig.is_deleted = 0
                                                                          AND ig.is_sent_to_accounting = 1
                           INNER JOIN      CapsPay.pr_tax_type tt ON pt.tax_type_id = tt.tax_type_id
                           LEFT OUTER JOIN CapsPay.pr_tax_non_symmetry ns ON ns.tax_type_id = tt.tax_type_id
                                                                             AND tt.is_symmetry = 0
                                                                             AND ns.is_deleted = 0
                           WHERE           (pt.state = @p_state
                                             OR (@p_state IS NULL
                                                 AND tt.is_fed = 1)
                                             OR (@p_state = 'CANADA'
                                                 AND isnull(ns.tax_type_id, 0) != 0
                                                 AND ns.country = 'CA'))
                                           AND pt.pay_year_month BETWEEN @v_start_pym AND @v_end_pym
                           GROUP           BY
                            pt.tax_type_id,
                            pt.state,
                            tt.tax_type,
                            tt.description,
                            tt.mastertax_code) AS a
          LEFT OUTER JOIN paid_taxes paid ON a.taxtypeid = paid.tax_type_id
          ORDER           BY
            state,
            mastertaxcode,
            taxtype,
            description
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH;
  END;

GO 
