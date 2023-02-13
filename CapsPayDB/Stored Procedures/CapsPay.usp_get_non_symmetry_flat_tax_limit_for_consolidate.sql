SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_get_non_symmetry_flat_tax_limit_for_consolidate] @P_Timecard_Header_Id BIGINT,
                                                                                @P_eor_employee_Id    INT,
                                                                                @P_Tax_Type_Id        INT,
                                                                                @P_Is_Eor             BIT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      IF OBJECT_ID('tempdb..#tmp_old_data') IS NOT NULL
        DROP TABLE #tmp_old_data

      IF OBJECT_ID('tempdb..#tmp_current_data') IS NOT NULL
        DROP TABLE #tmp_current_data

      IF OBJECT_ID('tempdb..#tmp_final_data') IS NOT NULL
        DROP TABLE #tmp_final_data

      IF OBJECT_ID('tempdb..#tmp_tax_amount') IS NOT NULL
        DROP TABLE #tmp_tax_amount

      IF OBJECT_ID('tempdb..#tmp_cap_data') IS NOT NULL
        DROP TABLE #tmp_cap_data

      IF OBJECT_ID('tempdb..#tmp_aggr_data') IS NOT NULL
        DROP TABLE #tmp_aggr_data

      IF OBJECT_ID('tempdb..#tmp_consol_data') IS NOT NULL
        DROP TABLE #tmp_consol_data

      IF OBJECT_ID('tempdb..#tmp_old_consol_data') IS NOT NULL
        DROP TABLE #tmp_old_consol_data

      IF OBJECT_ID('tempdb..#tmp_calc_data') IS NOT NULL
        DROP TABLE #tmp_calc_data

      IF OBJECT_ID('tempdb..#tmp_final_calc_data') IS NOT NULL
        DROP TABLE #tmp_final_calc_data

      DECLARE @V_Current_Count INT = 0;
      DECLARE @V_Old_Count INT = 0;
      DECLARE @V_Tax_Type VARCHAR(50);
      DECLARE @V_Tc_Count INT = 0;
      DECLARE @V_Timecard_Header_Id BIGINT = 0;
      DECLARE @V_Start_Of_Week DATE;
      DECLARE @V_eor_employee_Id INT = 0;
      DECLARE @V_Tax_Rate DECIMAL(18, 2) = 0;
      DECLARE @V_Tax_Amount DECIMAL(18, 2) = 0;
      DECLARE @V_Work_Period INT = 0;
      DECLARE @V_Is_first_Tc BIT = 0;

      SET @V_Tax_Rate = (SELECT tax_rate
                         FROM   CapsPay.Pr_Tax_Non_Symmetry
                         WHERE  tax_type_id = @P_Tax_Type_Id
                                AND is_deleted = 0)
      SET @V_Tax_Type = (SELECT tax_type
                         FROM   CapsPay.Pr_Tax_Type
                         WHERE  tax_type_id = @P_Tax_Type_Id
                                AND is_deleted = 0)
      SET @V_Work_Period = (SELECT          DISTINCT
                                            CASE
                                              WHEN IIF(ISNULL(ps.pay_frequency, '') = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, ''), ps.pay_frequency) = 'D' THEN
                                                work_period_d
                                              WHEN IIF(ISNULL(ps.pay_frequency, '') = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, ''), ps.pay_frequency) = 'W' THEN
                                                work_period_w
                                              WHEN IIF(ISNULL(ps.pay_frequency, '') = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, ''), ps.pay_frequency) = 'BW' THEN
                                                work_period_bw
                                              WHEN IIF(ISNULL(ps.pay_frequency, '') = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, ''), ps.pay_frequency) = 'SM' THEN
                                                work_period_sm
                                              WHEN IIF(ISNULL(ps.pay_frequency, '') = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, ''), ps.pay_frequency) = 'M' THEN
                                                work_period_m
                                              WHEN IIF(ISNULL(ps.pay_frequency, '') = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, ''), ps.pay_frequency) = 'Q' THEN
                                                work_period_q
                                              WHEN IIF(ISNULL(ps.pay_frequency, '') = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, ''), ps.pay_frequency) = 'SA' THEN
                                                work_period_sa
                                              WHEN IIF(ISNULL(ps.pay_frequency, '') = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, ''), ps.pay_frequency) = 'A' THEN
                                                work_period_a
                                              ELSE
                                                work_period_w
                                            END AS Workperiod
                            FROM            CapsPay.Ps_Pay_Sheet ps
                            JOIN            CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                              AND tch.is_deleted = 0
							INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                             AND pb.is_deleted = 0
							INNER JOIN  Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
                            JOIN            CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                                                           AND emp.is_deleted = 0
                            LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tch.timecard_header_id = tcha.timecard_header_id
                                                                                          AND (ISNULL(tch.timecard_header_adjusted_from_id, 0) = 0
                                                                                                OR (tcha.is_adjust_billing = 1
                                                                                                    AND @P_Is_Eor = 0)
                                                                                                OR (tcha.is_adjust_eor = 1
                                                                                                    AND @P_Is_Eor = 1))
                                                                                          AND tcha.is_deleted = 0
                            WHERE           tch.timecard_header_id = @P_Timecard_Header_Id
                                            AND ps.is_deleted = 0)

      CREATE TABLE #tmp_old_data
        (
           eor_employee_id INT,
           tax_type_id     INT,
           start_of_week   DATE,
           oldamount       DECIMAL(18, 2)
        )

      CREATE TABLE #tmp_calc_data
        (
           eor_employee_id    INT,
           tax_type_id        INT,
           start_of_week      DATE,
           amount             DECIMAL(18, 2),
           timecard_header_id BIGINT,
           work_period        INT
        )

      SELECT    DISTINCT
                hdr.start_of_week,
                hdr.timecard_header_id,
                tcha.is_negative_adjustment
      INTO      #tmp_tch_data
      FROM      CapsPay.Tc_Timecard_Header hdr
      LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = hdr.timecard_header_id
                                                              AND tcha.is_deleted = 0
      JOIN      CapsPay.vw_tc_timecard_gross tcg ON hdr.timecard_header_id IN (tcg.timecard_header_id)
                                                 AND tcg.is_deleted = 0
      JOIN      #tmp_non_sym_data sym ON ((sym.state = tcg.work_state
                                           AND sym.state = tcg.work_state)
                                           OR sym.state = ' ')
      JOIN      CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = hdr.pay_sheet_id
                                           AND ps.is_deleted = 0
      WHERE     ps.invoice_group_id = (SELECT DISTINCT
                                              pps.invoice_group_id
                                       FROM   CapsPay.Tc_Timecard_Header tch
                                       JOIN   CapsPay.Ps_Pay_Sheet pps ON pps.pay_sheet_id = tch.pay_sheet_id
                                                                          AND pps.is_deleted = 0
                                       WHERE  tch.timecard_header_id = @P_Timecard_Header_Id
                                              AND pps.is_deleted = 0)
                AND hdr.is_deleted = 0
      ORDER     BY
        hdr.start_of_week DESC

      SELECT start_of_week,
             timecard_header_id,
             ROW_NUMBER()
               OVER (
                 ORDER BY start_of_week DESC) AS rowNum
      INTO   #tmp_consol_data
      FROM   #tmp_tch_data
      WHERE  ISNULL(is_negative_adjustment, 0) = 0
      ORDER  BY
        start_of_week DESC

      SET @V_Tc_Count = (SELECT COUNT(DISTINCT timecard_header_id)
                         FROM   #tmp_consol_data)

      WHILE @V_Tc_Count > 0
        BEGIN
            SET @V_Timecard_Header_Id = (SELECT timecard_header_id
                                         FROM   #tmp_consol_data
                                         WHERE  rownum = @V_Tc_Count)
            SET @V_Is_first_Tc = 1;

            IF OBJECT_ID('tempdb..#tmp_current_data') IS NOT NULL
              DROP TABLE #tmp_current_data

            IF OBJECT_ID('tempdb..#tmp_final_data') IS NOT NULL
              DROP TABLE #tmp_final_data

            IF OBJECT_ID('tempdb..#tmp_tax_amount') IS NOT NULL
              DROP TABLE #tmp_tax_amount

            IF OBJECT_ID('tempdb..#tmp_cap_data') IS NOT NULL
              DROP TABLE #tmp_cap_data

            IF OBJECT_ID('tempdb..#tmp_aggr_data') IS NOT NULL
              DROP TABLE #tmp_aggr_data

            IF OBJECT_ID('tempdb..#tmp_old_consol_data') IS NOT NULL
              DROP TABLE #tmp_old_consol_data

            IF ISNULL(@P_Is_Eor, 0) = 0
              BEGIN
                  INSERT INTO #tmp_old_data
                              (eor_employee_id,
                               tax_type_id,
                               start_of_week,
                               oldamount)
                  SELECT ps.eor_employee_id,
                         ISNULL(tx.tax_type_id, @P_Tax_Type_Id),
                         tch.start_of_week,
                         SUM(tx.amount) AS oldAmount
                  FROM   CapsPay.Tc_Timecard_Billing_Tax tx
                  JOIN   CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tx.timecard_header_id
                                                           AND tch.is_deleted = 0
                  JOIN   CapsPay.vw_tc_timecard_gross tcg ON tch.timecard_header_id IN (tcg.timecard_header_id)
                                                          AND tcg.is_deleted = 0
                  JOIN   #tmp_non_sym_data sym ON ((sym.state = tcg.work_state
                                                    AND sym.state = tcg.work_state)
                                                    OR sym.state = ' ')
                  JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                    AND ps.is_deleted = 0
                  JOIN   CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                        AND ig.is_deleted = 0
                  JOIN   CapsPay.Tc_Timecard_Header tc ON tc.eor_employee_id = tch.eor_employee_id
                                                          AND tc.is_deleted = 0
                  JOIN   CapsPay.Pa_Batch pb ON pb.batch_id = tc.batch_id
                                                AND pb.is_deleted = 0
                  JOIN   CapsPay.Cl_Project cp ON cp.project_id = pb.project_id
                                                  AND cp.is_deleted = 0
                  JOIN   CapsPay.Pr_Tax_Type tt ON tt.tax_type_id = tx.tax_type_id
                                                   AND tt.is_deleted = 0
                  WHERE  tx.is_deleted = 0
                         AND tc.timecard_header_id = @V_Timecard_Header_Id
                         AND ((ig.is_checks_printed = 1
                               AND tx.tax_type_id = @P_Tax_Type_Id)
                               OR (tc.batch_id = tch.batch_id
                                   AND tx.tax_type = @V_Tax_Type))
                         AND ((cp.client_id = ig.client_id
                               AND tt.is_employer = 1)
                               OR tt.is_employer = 0)
                         AND ps.eor_employee_id = @P_eor_employee_Id
                         AND tx.timecard_header_id != @V_Timecard_Header_Id
                         AND tx.amount != 0
                  GROUP  BY
                    ps.eor_employee_id,
                    ISNULL(tx.tax_type_id, @P_Tax_Type_Id),
                    tch.start_of_week
              END
            ELSE
              BEGIN
                  INSERT INTO #tmp_old_data
                              (eor_employee_id,
                               tax_type_id,
                               start_of_week,
                               oldamount)
                  SELECT ps.eor_employee_id,
                         ISNULL(tx.tax_type_id, @P_Tax_Type_Id),
                         tch.start_of_week,
                         SUM(tx.amount) AS oldAmount
                  FROM   CapsPay.Ps_Eor_Tax tx
                  JOIN   CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tx.timecard_header_id
                                                           AND tch.is_deleted = 0
                  JOIN   CapsPay.vw_tc_timecard_gross tcg ON tch.timecard_header_id IN (tcg.timecard_header_id)
                                                          AND tcg.is_deleted = 0
                  JOIN   #tmp_non_sym_data sym ON ((sym.state = tcg.work_state
                                                    AND sym.state = tcg.work_state)
                                                    OR sym.state = ' ')
                  JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                    AND ps.is_deleted = 0
                  JOIN   CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                        AND ig.is_deleted = 0
                  JOIN   CapsPay.Tc_Timecard_Header tc ON tc.eor_employee_id = tch.eor_employee_id
                                                          AND tc.is_deleted = 0
                  JOIN   CapsPay.Pa_Batch pb ON pb.batch_id = tc.batch_id
                                                AND pb.is_deleted = 0
                  JOIN   CapsPay.Cl_Project cp ON cp.project_id = pb.project_id
                                                  AND cp.is_deleted = 0
                  JOIN   CapsPay.Pr_Tax_Type tt ON tt.tax_type_id = tx.tax_type_id
                                                   AND tt.is_deleted = 0
                  WHERE  tx.is_deleted = 0
                         AND tc.timecard_header_id = @V_Timecard_Header_Id
                         AND ((ig.is_checks_printed = 1
                               AND tx.tax_type_id = @P_Tax_Type_Id)
                               OR (tc.batch_id = tch.batch_id
                                   AND tx.tax_type = @V_Tax_Type))
                         AND ((cp.client_id = ig.client_id
                               AND tt.is_employer = 1)
                               OR tt.is_employer = 0)
                         AND ps.eor_employee_id = @P_eor_employee_Id
                         AND tx.timecard_header_id != @V_Timecard_Header_Id
                  GROUP  BY
                    ps.eor_employee_id,
                    ISNULL(tx.tax_type_id, @P_Tax_Type_Id),
                    tch.start_of_week
              END

            SELECT          DISTINCT
                            ps.eor_employee_id,
                            tch.timecard_header_id,
                            tch.start_of_week,
                            CASE
                              WHEN IIF(ISNULL(ps.pay_frequency, '') = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, ''), ps.pay_frequency) = 'D' THEN
                                work_period_d
                              WHEN IIF(ISNULL(ps.pay_frequency, '') = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, ''), ps.pay_frequency) = 'W' THEN
                                work_period_w
                              WHEN IIF(ISNULL(ps.pay_frequency, '') = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, ''), ps.pay_frequency) = 'BW' THEN
                                work_period_bw
                              WHEN IIF(ISNULL(ps.pay_frequency, '') = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, ''), ps.pay_frequency) = 'SM' THEN
                                work_period_sm
                              WHEN IIF(ISNULL(ps.pay_frequency, '') = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, ''), ps.pay_frequency) = 'M' THEN
                                work_period_m
                              WHEN IIF(ISNULL(ps.pay_frequency, '') = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, ''), ps.pay_frequency) = 'Q' THEN
                                work_period_q
                              WHEN IIF(ISNULL(ps.pay_frequency, '') = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, ''), ps.pay_frequency) = 'SA' THEN
                                work_period_sa
                              WHEN IIF(ISNULL(ps.pay_frequency, '') = '', COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,proj.pay_frequency),emp.pay_frequency, ''), ps.pay_frequency) = 'A' THEN
                                work_period_a
                              ELSE
                                work_period_w
                            END AS Workperiod
            INTO            #tmp_current_data
            FROM            CapsPay.Tc_Timecard_Header tch
            JOIN            CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                       AND ps.is_deleted = 0
            JOIN            CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                                           AND emp.is_deleted = 0
			INNER JOIN      Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                             AND pb.is_deleted = 0
			INNER JOIN  Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                                           AND proj.is_deleted = 0
            LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON tch.timecard_header_id = tcha.timecard_header_id
                                                                          AND (ISNULL(tch.timecard_header_adjusted_from_id, 0) = 0
                                                                                OR (tcha.is_adjust_billing = 1
                                                                                    AND @P_Is_Eor = 0)
                                                                                OR (tcha.is_adjust_eor = 1
                                                                                    AND @P_Is_Eor = 1))
                                                                          AND tcha.is_deleted = 0
            WHERE           tch.timecard_header_id = @V_Timecard_Header_Id
                            AND tch.is_deleted = 0
            ORDER           BY
              ps.eor_employee_id,
              tch.timecard_header_id,
              tch.start_of_week,
              workperiod

            SELECT CASE
                     WHEN old.oldamount > 0
                          AND cur.start_of_week = old.start_of_week THEN
                       old.oldamount
                     ELSE
                       0
                   END AS dayAmount,
                   ------------------------------------------------------------------------------------
                   CASE
                     WHEN old.oldamount > 0
                          AND DATEPART(WEEK, cur.start_of_week) = DATEPART(WEEK, old.start_of_week) THEN
                       old.oldamount
                     ELSE
                       0
                   END AS weekAmount,
                   ------------------------------------------------------------------------------------
                   CASE
                     WHEN old.oldamount > 0
                          AND (FLOOR(DATEPART(WEEK, cur.start_of_week) / 2) + DATEPART(WEEK, cur.start_of_week) % 2) = (FLOOR(DATEPART(WEEK, old.start_of_week) / 2) +
                                                                                                                        DATEPART(WEEK, old.start_of_week) % 2)
                   THEN
                       old.oldamount
                     ELSE
                       0
                   END AS bwAmount,
                   ------------------------------------------------------------------------------------
                   CASE
                     WHEN old.oldamount > 0
                          AND (CASE
                                 WHEN DATEPART(DAY, cur.start_of_week) <= 15 THEN
                                   ((DATEPART(MONTH, cur.start_of_week) * 2) - 1)
                                 ELSE
                                   (DATEPART(MONTH, cur.start_of_week) * 2)
                               END = CASE
                                       WHEN DATEPART(DAY, old.start_of_week) <= 15 THEN
                                         ((DATEPART(MONTH, old.start_of_week) * 2) - 1)
                                       ELSE
                                         (DATEPART(MONTH, old.start_of_week) * 2)
                                     END) THEN
                       old.oldamount
                     ELSE
                       0
                   END AS smAmount,
                   ------------------------------------------------------------------------------------
                   CASE
                     WHEN old.oldamount > 0
                          AND DATEPART(MONTH, cur.start_of_week) = DATEPART(MONTH, old.start_of_week) THEN
                       old.oldamount
                     ELSE
                       0
                   END AS monthAmount,
                   ------------------------------------------------------------------------------------
                   CASE
                     WHEN old.oldamount > 0
                          AND DATEPART(QUARTER, cur.start_of_week) = DATEPART(QUARTER, old.start_of_week) THEN
                       old.oldamount
                     ELSE
                       0
                   END AS qrtrAmount,
                   ------------------------------------------------------------------------------------
                   CASE
                     WHEN nsym.flat_cap_sa > 0
                          AND (IIF(DATEPART(MONTH, cur.start_of_week) < 7, 1, 2) = IIF(DATEPART(MONTH, old.start_of_week) < 7, 1, 2)) THEN
                       old.oldamount
                     ELSE
                       0
                   END AS saAmount,
                   ------------------------------------------------------------------------------------
                   CASE
                     WHEN old.oldamount > 0
                          AND YEAR(cur.start_of_week) = YEAR(old.start_of_week) THEN
                       old.oldamount
                     ELSE
                       0
                   END AS annualAmount,
                   ---------------------------------------------------------------------------------------
                   cur.start_of_week AS newDate,
                   cur.eor_employee_id,
                   nsym.tax_type_id
            INTO   #tmp_cap_data
            FROM   #tmp_current_data cur
            JOIN   #tmp_old_data old ON old.eor_employee_id = cur.eor_employee_id
            JOIN   CapsPay.Pr_Tax_Non_Symmetry nsym ON nsym.tax_type_id = old.tax_type_id
                                                       AND nsym.is_deleted = 0;

            SELECT SUM(dayamount) AS dayAmount,
                   SUM(weekamount) AS weekAmount,
                   SUM(bwamount) AS bwAmount,
                   SUM(smamount) AS smAmount,
                   SUM(monthamount) AS monthAmount,
                   SUM(qrtramount) AS qrtrAmount,
                   SUM(saamount) AS saAmount,
                   SUM(annualamount) AS annualAmount,
                   newdate,
                   eor_employee_id,
                   tax_type_id
            INTO   #tmp_aggr_data
            FROM   #tmp_cap_data
            GROUP  BY
              eor_employee_id,
              newdate,
              tax_type_id

            SELECT CONVERT(DECIMAL(9, 2), CASE
                                            WHEN sym.flat_cap_d > 0
                                                 AND aggr.dayamount >= sym.flat_cap_d THEN
                                              0
                                            WHEN sym.flat_cap_d > 0
                                                 AND aggr.dayamount < sym.flat_cap_d THEN
                                              IIF(sym.flat_cap_d - aggr.dayamount > sym.tax_rate, sym.tax_rate, sym.flat_cap_d - aggr.dayamount)
                                            WHEN sym.flat_cap_d = 0 THEN
                                              sym.tax_rate
                                            ELSE
                                              0
                                          END) AS dayamount,
                   CONVERT(DECIMAL(9, 2), CASE
                                            WHEN sym.flat_cap_w > 0
                                                 AND aggr.weekamount >= sym.flat_cap_w THEN
                                              0
                                            WHEN sym.flat_cap_w > 0
                                                 AND aggr.weekamount < sym.flat_cap_w THEN
                                              IIF(sym.flat_cap_w - aggr.weekamount > sym.tax_rate, sym.tax_rate, sym.flat_cap_w - aggr.weekamount)
                                            WHEN sym.flat_cap_w = 0 THEN
                                              sym.tax_rate
                                            ELSE
                                              0
                                          END) AS weekAmount,
                   CONVERT(DECIMAL(9, 2), CASE
                                            WHEN sym.flat_cap_bw > 0
                                                 AND aggr.bwamount >= sym.flat_cap_bw THEN
                                              0
                                            WHEN sym.flat_cap_bw > 0
                                                 AND aggr.bwamount < sym.flat_cap_bw THEN
                                              IIF(sym.flat_cap_bw - aggr.bwamount > sym.tax_rate, sym.tax_rate, sym.flat_cap_bw - aggr.bwamount)
                                            WHEN sym.flat_cap_bw = 0 THEN
                                              sym.tax_rate
                                            ELSE
                                              0
                                          END) AS bwAmount,
                   CONVERT(DECIMAL(9, 2), CASE
                                            WHEN sym.flat_cap_sm > 0
                                                 AND aggr.smamount >= sym.flat_cap_sm THEN
                                              0
                                            WHEN sym.flat_cap_sm > 0
                                                 AND aggr.smamount < sym.flat_cap_sm THEN
                                              IIF(sym.flat_cap_sm - aggr.smamount > sym.tax_rate, sym.tax_rate, sym.flat_cap_sm - aggr.smamount)
                                            WHEN sym.flat_cap_sm = 0 THEN
                                              sym.tax_rate
                                            ELSE
                                              0
                                          END) AS smAmount,
                   CONVERT(DECIMAL(9, 2), CASE
                                            WHEN sym.flat_cap_m > 0
                                                 AND aggr.monthamount >= sym.flat_cap_m THEN
                                              0
                                            WHEN sym.flat_cap_m > 0
                                                 AND aggr.monthamount < sym.flat_cap_m THEN
                                              IIF(sym.flat_cap_m - aggr.monthamount > sym.tax_rate, sym.tax_rate, sym.flat_cap_m - aggr.monthamount)
                                            WHEN sym.flat_cap_m = 0 THEN
                                              sym.tax_rate
                                            ELSE
                                              0
                                          END) AS monthAmount,
                   CONVERT(DECIMAL(9, 2), CASE
                                            WHEN sym.flat_cap_q > 0
                                                 AND aggr.qrtramount >= sym.flat_cap_q THEN
                                              0
                                            WHEN sym.flat_cap_q > 0
                                                 AND aggr.qrtramount < sym.flat_cap_q THEN
                                              IIF(sym.flat_cap_q - aggr.qrtramount > sym.tax_rate, sym.tax_rate, sym.flat_cap_q - aggr.qrtramount)
                                            WHEN sym.flat_cap_q = 0 THEN
                                              sym.tax_rate
                                            ELSE
                                              0
                                          END) AS qrtrAmount,
                   CONVERT(DECIMAL(9, 2), CASE
                                            WHEN sym.flat_cap_sa > 0
                                                 AND aggr.saamount >= sym.flat_cap_sa THEN
                                              0
                                            WHEN sym.flat_cap_sa > 0
                                                 AND aggr.saamount < sym.flat_cap_sa THEN
                                              IIF(sym.flat_cap_sa - aggr.saamount > sym.tax_rate, sym.tax_rate, sym.flat_cap_sa - aggr.saamount)
                                            WHEN sym.flat_cap_sa = 0 THEN
                                              sym.tax_rate
                                            ELSE
                                              0
                                          END) AS saAmount,
                   CONVERT(DECIMAL(9, 2), CASE
                                            WHEN sym.flat_cap_a > 0
                                                 AND aggr.annualamount >= sym.flat_cap_a THEN
                                              0
                                            WHEN sym.flat_cap_a > 0
                                                 AND aggr.annualamount < sym.flat_cap_a THEN
                                              IIF(sym.flat_cap_a - aggr.annualamount > sym.tax_rate, sym.tax_rate, sym.flat_cap_a - aggr.annualamount)
                                            WHEN sym.flat_cap_a = 0 THEN
                                              sym.tax_rate
                                            ELSE
                                              0
                                          END) AS annualAmount,
                   @P_Tax_Type_Id AS tax_type_id,
                   @P_eor_employee_Id AS eor_employee_id,
                   newdate AS startOfWeek
            INTO   #tmp_final_data
            FROM   #tmp_aggr_data aggr
            JOIN   CapsPay.Pr_Tax_Non_Symmetry sym ON sym.tax_type_id = aggr.tax_type_id
                                                      AND sym.is_deleted = 0;

            WITH cte (tax_type_id, eor_employee_id, dayamount, weekamount, bwamount, smamount, monthamount, qrtramount, saamount, annualamount, startofweek )
                 AS (SELECT DISTINCT
                            tax_type_id,
                            eor_employee_id,
                            dayamount,
                            weekamount,
                            bwamount,
                            smamount,
                            monthamount,
                            qrtramount,
                            saamount,
                            annualamount,
                            startofweek
                     FROM   #tmp_final_data)
            SELECT DISTINCT
                   cte.tax_type_id AS taxTypeId,
                   cte.eor_employee_id AS eorEmployeeId,
                   taxamount AS taxAmount,
                   startofweek
            INTO   #tmp_tax_amount
            FROM   cte
            JOIN   (SELECT tax_type_id,
                           amount AS taxAmount
                    FROM   cte
                           UNPIVOT (Amount
                                   FOR AmountCol IN (dayAmount,
                                                     weekAmount,
                                                     bwAmount,
                                                     smAmount,
                                                     monthAmount,
                                                     qrtrAmount,
                                                     saAmount,
                                                     annualAmount )) AS unpvt
                    WHERE  amount >= 0) AS minValues ON cte.tax_type_id = minValues.tax_type_id

            SELECT eoremployeeid,
                   taxtypeid,
                   startofweek,
                   MIN(taxamount) AS taxAmount
            INTO   #tmp_old_consol_data
            FROM   #tmp_tax_amount
            GROUP  BY
              taxtypeid,
              eoremployeeid,
              startofweek

            SET @V_Start_Of_Week = (SELECT start_of_week
                                    FROM   #tmp_current_data)
            SET @V_eor_employee_Id = (SELECT eor_employee_id
                                      FROM   #tmp_current_data)

            INSERT INTO #tmp_calc_data
                        (eor_employee_id,
                         tax_type_id,
                         start_of_week,
                         amount,
                         timecard_header_id,
                         work_period)
            SELECT    eor_employee_id,
                      @P_Tax_Type_Id,
                      start_of_week,
                      IIF(old.taxamount IS NULL
                          AND @V_Is_first_Tc = 1
                          AND NOT EXISTS (SELECT 1
                                          FROM   #tmp_old_data), @V_Tax_Rate, old.taxamount),
                      timecard_header_id,
                      crnt.workperiod
            FROM      #tmp_current_data crnt
            LEFT JOIN #tmp_old_consol_data old ON crnt.eor_employee_id = eoremployeeid
                                                  AND crnt.start_of_week = old.startofweek

            SET @V_Tax_Amount = (SELECT    IIF(old.taxamount IS NULL
                                               AND @V_Is_first_Tc = 1
                                               AND NOT EXISTS (SELECT 1
                                                               FROM   #tmp_old_data), @V_Tax_Rate, old.taxamount)
                                 FROM      #tmp_current_data crnt
                                 LEFT JOIN #tmp_old_consol_data old ON crnt.eor_employee_id = eoremployeeid
                                                                       AND crnt.start_of_week = old.startofweek)

            INSERT INTO #tmp_old_data
                        (eor_employee_id,
                         tax_type_id,
                         start_of_week,
                         oldamount)
            SELECT @V_eor_employee_Id,
                   @P_Tax_Type_Id,
                   @V_Start_Of_Week,
                   @V_Tax_Amount

            SET @V_Tc_Count = @V_Tc_Count - 1
            SET @V_Is_first_Tc = 0;
        END

      SELECT tax_type_id AS taxTypeId,
             eor_employee_id AS eorEmployeeId,
             SUM(amount) AS taxAmount,
             work_period,
             MAX(start_of_week) AS start_of_week
      INTO   #tmp_final_calc_data
      FROM   #tmp_calc_data
      GROUP  BY
        eor_employee_id,
        tax_type_id,
        work_period

      SELECT taxtypeid,
             eoremployeeid,
             taxamount,
             start_of_week AS startOfWeek
      FROM   #tmp_final_calc_data
      WHERE  work_period = @V_Work_Period
             AND eoremployeeid = @P_eor_employee_Id
             AND taxamount IS NOT NULL

      IF OBJECT_ID('tempdb..#tmp_old_data') IS NOT NULL
        DROP TABLE #tmp_old_data

      IF OBJECT_ID('tempdb..#tmp_current_data') IS NOT NULL
        DROP TABLE #tmp_current_data

      IF OBJECT_ID('tempdb..#tmp_final_data') IS NOT NULL
        DROP TABLE #tmp_final_data

      IF OBJECT_ID('tempdb..#tmp_tax_amount') IS NOT NULL
        DROP TABLE #tmp_tax_amount

      IF OBJECT_ID('tempdb..#tmp_cap_data') IS NOT NULL
        DROP TABLE #tmp_cap_data

      IF OBJECT_ID('tempdb..#tmp_aggr_data') IS NOT NULL
        DROP TABLE #tmp_aggr_data

      IF OBJECT_ID('tempdb..#tmp_consol_data') IS NOT NULL
        DROP TABLE #tmp_consol_data

      IF OBJECT_ID('tempdb..#tmp_old_consol_data') IS NOT NULL
        DROP TABLE #tmp_old_consol_data

      IF OBJECT_ID('tempdb..#tmp_calc_data') IS NOT NULL
        DROP TABLE #tmp_calc_data

      IF OBJECT_ID('tempdb..#tmp_final_calc_data') IS NOT NULL
        DROP TABLE #tmp_final_calc_data
  END

GO 
