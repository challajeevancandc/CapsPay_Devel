DROP PROCEDURE [CapsPay].[usp_iq_employee_check]
GO
CREATE PROCEDURE [CapsPay].[usp_iq_employee_check] @p_Eor_Employee_Id   INT,
                                                   @p_check_num         INT,
                                                   @p_show_all_ck_Dates INT,
                                                   @p_ck_Date_From      VARCHAR(12),
                                                   @p_ck_Date_To        VARCHAR(12),
                                                   @p_tax_year          INT,
                                                   @p_quarter           VARCHAR(5),
                                                   @p_check_status      VARCHAR(5)
AS
  BEGIN
      BEGIN TRY
          IF OBJECT_ID('tempdb..#tmp_pay_sheets') IS NOT NULL
            DROP TABLE #tmp_pay_sheets

          SELECT     DISTINCT
                     ps.pay_sheet_id,
                     pp.check_number,
                     pb.batch_type AS batch_type,
                     pb.batch_id AS idbatch,
                     pb.invoice_id AS idinvoice
          INTO       #tmp_pay_sheets
          FROM       CapsPay.ps_pay_sheet ps
          INNER JOIN CapsPay.ps_payment pp ON pp.pay_sheet_id = ps.pay_sheet_id
                                              AND pp.is_deleted = 0
                                              AND (@p_Eor_Employee_Id IS NULL
                                                    OR ps.eor_employee_id = @p_Eor_Employee_Id)
                                              AND (@p_check_num IS NULL
                                                    OR pp.check_number = @p_check_num)
          INNER JOIN CapsPay.tc_timecard_header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                       AND tch.is_deleted = 0
          INNER JOIN CapsPay.pa_batch pb ON pb.batch_id = tch.batch_id
                                            AND pb.is_deleted = 0
                                            AND (@p_show_all_ck_Dates = 1
                                                  OR @p_ck_Date_From IS NULL
                                                  OR (ps.pay_date BETWEEN @p_ck_Date_From AND @p_ck_Date_To))
                                            AND (@p_tax_year IS NULL
                                                  OR ps.pay_year = @p_tax_year)
                                            AND (@p_quarter IS NULL
                                                  OR ps.pay_period_q = @p_tax_year + @p_quarter)
                                            AND (@p_check_status = 'A'
                                                  OR (@p_check_status = pp.payment_status))

          CREATE INDEX SWI_zz_pay_sheets
            ON #tmp_pay_sheets (idpay_sheet)

          IF OBJECT_ID('tempdb..#tmp_pay_sheets_2') IS NOT NULL
            DROP TABLE #tmp_pay_sheets_2

          SELECT *
          INTO   #tmp_pay_sheets_2
          FROM   #tmp_pay_sheets

          CREATE INDEX SWI_zz_pay_sheets_2
            ON #tmp_pay_sheets_2 (idpay_sheet)

          IF OBJECT_ID('tempdb..#tmp_pay_sheets_3') IS NOT NULL
            DROP TABLE #tmp_pay_sheets_3

          SELECT *
          INTO   #tmp_pay_sheets_3
          FROM   #tmp_pay_sheets

          CREATE INDEX SWI_zz_pay_sheets_3
            ON #tmp_pay_sheets_3 (idpay_sheet);

          WITH Pay_Sheet_tax_non_tax(pay_sheet_id, taxamount, nontaxamount, startdate, enddate)
               AS (SELECT          ps.pay_sheet_id,
                                   SUM(CONVERT(INT, CASE
                                                      WHEN tcg.is_taxable = 1 THEN
                                                        tcg.g_gross
                                                      ELSE
                                                        0
                                                    END)) AS taxAmount,
                                   SUM(CONVERT(INT, CASE
                                                      WHEN tcg.is_taxable = 0 THEN
                                                        tcg.g_gross
                                                      ELSE
                                                        0
                                                    END)) AS nontaxAmount,
                                   MIN(tcd.work_start_date) AS startDate,
                                   MAX(tcd.work_end_date) AS endDate
                   FROM            CapsPay.tc_timecard_header tch
                   INNER JOIN      CapsPay.tc_timecard_day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                                  AND tcd.is_deleted = 0
                   INNER JOIN      CapsPay.tc_timecard_gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                    AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                    AND tcg.is_deleted = 0
                   INNER JOIN      CapsPay.ps_pay_sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                              AND ps.is_deleted = 0
                   INNER JOIN      CapsPay.pr_invoice_group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                                  AND ig.is_deleted = 0
                                                                  AND ig.is_checks_printed = 1
                   LEFT OUTER JOIN CapsPay.ps_payment pp ON pp.pay_sheet_id = ps.pay_sheet_id
                                                            AND pp.is_deleted = 0
                                                            AND pp.check_number = @p_check_num
                   WHERE           (@p_Eor_Employee_Id IS NULL
                                     OR ps.eor_employee_id = @p_Eor_Employee_Id)
                                   AND (@p_check_num IS NULL
                                         OR pp.ps_payment_id IS NOT NULL)
                   GROUP           BY
                    ps.pay_sheet_id),
               pay_sheet_deductions(pay_sheet_id, amount)
               AS (SELECT     tch.pay_sheet_id,
                              SUM(td.amount) AS amount
                   FROM       #tmp_pay_sheets_2 zz
                   INNER JOIN CapsPay.tc_timecard_header tch ON tch.pay_sheet_id = zz.pay_sheet_id
                                                                AND tch.is_deleted = 0
                   INNER JOIN CapsPay.tc_timecard_deduction tc_ded ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                                      AND td.deleted = 0
                   INNER JOIN CapsPay.pr_deduction_type ded_type ON ded_type.iddeduction_type = tc_ded.iddeduction_type
                                                                    AND ded_type.deleted = 0
                                                                    AND ded_type.deduction_type = 'OSET'
                                                                    AND tc_ded.deleted = 0
                   GROUP      BY
                    tch.idpay_sheet),
               Pay_Sheet_Pay_Status(pay_sheet_id, payment_status, pay_date)
               AS (SELECT     DISTINCT
                              zz.pay_sheet_id,
                              ppv.payment_status,
                              psv.pay_date
                   FROM       #tmp_pay_sheets_3 zz
                   INNER JOIN CapsPay.ps_payment pt ON pp.pay_sheet_id = zz.pay_sheet_id
                                                       AND pp.is_deleted = 0
                                                       AND pp.check_number = zz.check_number
                   INNER JOIN CapsPay.ps_payment ppv ON ppv.ps_payment_void_from_id = pp.ps_payment_id
                                                        AND ppv.is_deleted = 0
                   INNER JOIN CapsPay.ps_pay_sheet psv ON ppv.pay_sheet_id = psv.pay_sheet_id
                                                          AND psv.is_deleted = 0
                   INNER JOIN CapsPay.pr_invoice_group igv ON igv.invoice_group_id = psv.invoice_group_id
                                                              AND igv.is_deleted = 0)
          SELECT          pp.ps_payment_id,
                          pp.check_number AS checkNo,
                          bank.bank_no AS bankNo,
                          ps.pay_date AS checkDate,
                          pcx.startdate,
                          pcx.enddate,
                          SUM(iif(pp.payment_type = 'C', pp.amount, 0)) AS checkAmount,
                          SUM(iif(pp.payment_type = 'D', pp.amount, 0)) AS eftAmount,
                          SUM(iif(ig.is_checks_printed = 1, pp.amount, 0))
                          + SUM(iif(ig.is_checks_printed = 1, oset.amount, 0)) AS paid,
                          iif(ig.is_checks_printed = 1, ig.pay_date, '') AS paidDate,
                          SUM(iif(ppv.payment_status = 'V', pp.amount, 0)) AS voided,
                          iif(ppv.payment_status = 'V', ppv.pay_date, '') AS voidDate,
                          '' AS taxState,
                          SUM(iif(zz.batch_type != 'Reissue-Checks', pcx.taxamount, 0)) AS taxAmount,
                          SUM(iif(zz.batch_type != 'Reissue-Checks', pcx.nontaxamount, 0)) AS nontaxAmount,
                          iif(pp.payment_type = 'C'
                              AND zz.batch_type = 'Reissue-Checks', 'Reissue', iif(MAX(pp.payment_type) != MIN(pp.payment_type), 'Check/DD', iif(pp.payment_type = 'D', 'Deposit',
                                                                                                                                             iif(pp.payment_type != 'D', 'Check', '')))) AS
                          checkType,
                          ' ' AS paymentType,
                          iif(pp.payment_status = '', '', CONVERT(VARCHAR, pp.cleared_datetime)) AS postDate,
                          zz.batch_id AS idbatch,
                          ig.project_id AS idproject,
                          ig.client_id AS idclient,
                          inv.invoice_num AS invoiceNum,
                          COALESCE(ps.ssn, '') AS payeeSSN,
                          COALESCE(ps.last_name, '') + ', '
                          + COALESCE(ps.first_name, '') AS payeeName,
                          iif(COALESCE(ps.ideor_loan_out_corp, 0) > 0, ps.payee, NULL) AS payeeCorp,
                          ps.eor_employee_id AS ideorEmployee
          FROM            CapsPay.ps_pay_sheet ps
          INNER JOIN      #tmp_pay_sheets zz ON ps.idpay_sheet = zz.idpay_sheet
          INNER JOIN      CapsPay.ps_payment pp ON pp.pay_sheet_id = ps.pay_sheet_id
                                                   AND pp.is_deleted = 0
                                                   AND pp.check_number = zz.check_number
          INNER JOIN      CapsPay.pr_invoice_group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                         AND ig.is_deleted = 0
                                                         AND ig.is_checks_printed = 1
          INNER JOIN      CapsPay.pr_invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                    AND inv.is_deleted = 0
                                                    AND inv.invoice_id = zz.invoice_id
          INNER JOIN      CapsPay.aa_bank bank ON bank.idbank = COALESCE(ig.bank_id, pp.bank_id)
                                                  AND bank.is_deleted = 0
          LEFT OUTER JOIN CapsPay.ps_payment ppr ON pp.ps_payment_reissue_from_id = ppr.ps_payment_id
                                                    AND ppr.is_deleted = 0
          LEFT OUTER JOIN Pay_Sheet_tax_non_tax pcx ON pcx.pay_sheet_id = COALESCE(ppr.pay_sheet_id, ps.pay_sheet_id)
          LEFT OUTER JOIN Pay_Sheet_Pay_Status ppv ON ppv.idpay_sheet = ps.pay_sheet_id
          LEFT OUTER JOIN pay_sheet_deductions pd ON pd.pay_sheet_id = ps.pay_sheet_id
          WHERE           pp.is_deleted = 0
          GROUP           BY
            pp.ps_payment_id,
            pp.check_number,
            bank.bank_no,
            ps.pay_date,
            pcx.startdate,
            pcx.enddate,
            iif(ig.is_checks_printed = 1, ig.pay_date, ''),
            iif(ppv.payment_status = 'V', ppv.pay_date, ''),
            iif(pp.payment_type = 'C'
                AND zz.batch_type = 'Reissue-Checks', 'Reissue', iif(MAX(pp.payment_type) != MIN(pp.payment_type), 'Check/DD', iif(pp.payment_type = 'D', 'Deposit',
                                                                                                                               iif(pp.payment_type != 'D', 'Check', ''))
                                                                 )),
            iif(pp.payment_status = '', '', CONVERT(VARCHAR, pp.cleared_datetime)),
            zz.batch_id,
            ig.project_id,
            ig.client_id,
            inv.invoice_num,
            COALESCE(ps.ssn, ''),
            COALESCE(ps.last_name, '') + ', '
            + COALESCE(ps.first_name, ''),
            iif(COALESCE(ps.ideor_loan_out_corp, 0) > 0, ps.payee, NULL)
          ORDER           BY
            pp.check_number,
            ps.pay_date
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH
  END 
GO