SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;

GO
CREATE PROCEDURE [CapsPay].[rp_stt_earnings_v3]
    @P_Eor_Id              TINYINT,
    @P_Invoice_Number_From BIGINT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        BEGIN TRY


            DROP TABLE IF EXISTS #tmp_earningsId;
            CREATE TABLE #tmp_earningsId
                (
                    Tcearning_Id BIGINT,
                    Line_Type    VARCHAR(10)
                );


            INSERT INTO #tmp_earningsId
                (
                    Tcearning_Id,
                    Line_Type
                )
                        SELECT  DISTINCT
                                tcd.Timecard_Day_Id,
                                'D' AS Line_Type
                        FROM
                                [CapsPay].Tc_Timecard_Header tch
                            INNER JOIN
                                [Capspay].Tc_Timecard_Day    tcd
                                    ON tcd.timecard_header_id = tch.timecard_header_id
                                       AND tcd.is_deleted = 0
                            INNER JOIN
                                Capspay.vw_Tc_Timecard_Gross tcg
                                    ON tcg.timecard_header_id = tch.timecard_header_id
                                       AND tcg.timecard_day_id = tcd.timecard_day_id
                                       AND tcg.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Ps_Pay_Sheet       ps
                                    ON tch.pay_sheet_id = ps.pay_sheet_id
                                       AND ps.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pa_Batch           pb
                                    ON tch.batch_id = pb.batch_id
                                       AND tch.is_deleted = 0
                                       AND pb.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Project         cp
                                    ON pb.project_id = cp.project_id
                                       AND cp.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Client          cc
                                    ON cp.client_id = cc.client_id
                                       AND cc.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice         inv
                                    ON pb.invoice_id = inv.invoice_id
                                       AND inv.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice_Group   invg
                                    ON inv.invoice_group_id = invg.invoice_group_id
                                       AND invg.is_deleted = 0
                        WHERE
                                tch.is_deleted = 0
                                AND invg.Eor_Id = @P_Eor_Id
                                AND inv.Invoice_Num = @P_Invoice_Number_From;

            INSERT INTO #tmp_earningsId
                (
                    Tcearning_Id,
                    Line_Type
                )
                        SELECT  DISTINCT
                                tcg.Timecard_Gross_Id,
                                'G' AS Line_Type
                        FROM
                                [CapsPay].Tc_Timecard_Header tch
                            INNER JOIN
                                Capspay.vw_Tc_Timecard_Gross tcg
                                    ON tcg.timecard_header_id = tch.timecard_header_id
                                       AND tcg.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Ps_Pay_Sheet       ps
                                    ON tch.pay_sheet_id = ps.pay_sheet_id
                                       AND ps.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pa_Batch           pb
                                    ON tch.batch_id = pb.batch_id
                                       AND tch.is_deleted = 0
                                       AND pb.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Project         cp
                                    ON pb.project_id = cp.project_id
                                       AND cp.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Client          cc
                                    ON cp.client_id = cc.client_id
                                       AND cc.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice         inv
                                    ON pb.invoice_id = inv.invoice_id
                                       AND inv.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice_Group   invg
                                    ON inv.invoice_group_id = invg.invoice_group_id
                                       AND invg.is_deleted = 0
                        WHERE
                                tch.is_deleted = 0
                                AND invg.Eor_Id = @P_Eor_Id
                                AND inv.Invoice_Num = @P_Invoice_Number_From;


            INSERT INTO #tmp_earningsId
                (
                    Tcearning_Id,
                    Line_Type
                )
                        SELECT  DISTINCT
                                tce.Timecard_Expense_Id,
                                'E' AS Line_Type
                        FROM
                                [CapsPay].Tc_Timecard_Header tch
                            INNER JOIN
                                Capspay.Tc_Expense           tce
                                    ON tce.timecard_header_id = tch.timecard_header_id
                                       AND tce.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Ps_Pay_Sheet       ps
                                    ON tch.pay_sheet_id = ps.pay_sheet_id
                                       AND ps.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pa_Batch           pb
                                    ON tch.batch_id = pb.batch_id
                                       AND tch.is_deleted = 0
                                       AND pb.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Project         cp
                                    ON pb.project_id = cp.project_id
                                       AND cp.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Client          cc
                                    ON cp.client_id = cc.client_id
                                       AND cc.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice         inv
                                    ON pb.invoice_id = inv.invoice_id
                                       AND inv.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice_Group   invg
                                    ON inv.invoice_group_id = invg.invoice_group_id
                                       AND invg.is_deleted = 0
                        WHERE
                                tch.is_deleted = 0
                                AND invg.Eor_Id = @P_Eor_Id
                                AND inv.Invoice_Num = @P_Invoice_Number_From;

            INSERT INTO #tmp_earningsId
                (
                    Tcearning_Id,
                    Line_Type
                )
                        SELECT  DISTINCT
                                tco.Timecard_Other_Pay_Id,
                                'O' AS Line_Type
                        FROM
                                [CapsPay].Tc_Timecard_Header tch
                            INNER JOIN
                                Capspay.tc_other_pay         tco
                                    ON tco.timecard_header_id = tch.timecard_header_id
                                       AND tco.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Ps_Pay_Sheet       ps
                                    ON tch.pay_sheet_id = ps.pay_sheet_id
                                       AND ps.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pa_Batch           pb
                                    ON tch.batch_id = pb.batch_id
                                       AND tch.is_deleted = 0
                                       AND pb.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Project         cp
                                    ON pb.project_id = cp.project_id
                                       AND cp.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Client          cc
                                    ON cp.client_id = cc.client_id
                                       AND cc.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice         inv
                                    ON pb.invoice_id = inv.invoice_id
                                       AND inv.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice_Group   invg
                                    ON inv.invoice_group_id = invg.invoice_group_id
                                       AND invg.is_deleted = 0
                        WHERE
                                tch.is_deleted = 0
                                AND invg.Eor_Id = @P_Eor_Id
                                AND inv.Invoice_Num = @P_Invoice_Number_From;

            INSERT INTO #stt_earnings
                (
                    idpay_card_gross,
                    idpay_card,
                    is_negative_adjustment,
                    idbatch,
                    idinvoice,
                    batch_type,
                    invoice_num,
                    invoice_date,
                    idinvoice_group,
                    idtimecard_header,
                    idtimecard_day,
                    idpay_sheet,
                    pay_sheet_pay_date,
                    tk1_val,
                    tk2_val,
                    tk3_val,
                    tk4_val,
                    tk5_val,
                    tk6_val,
                    tk7_val,
                    tk8_val,
                    tk9_val,
                    tk10_val,
                    pay_multiplier,
                    calc_rate,
                    hourly_scale_rate,
                    pay_units,
                    pay_amount,
                    regular_hours,
                    regular_earnings,
                    overtime_hours,
                    overtime_earnings,
                    vacation_hours,
                    vacation_earnings,
                    holiday_hours,
                    holiday_earnings,
                    pension_hours,
                    invoice_group_pay_date,
                    work_start_date,
                    work_end_date,
                    work_state,
                    idscheduleoccupation,
                    occ_code,
                    occ_description,
                    idpay_type,
                    pay_type,
                    pay_type_description,
                    pay_type_scale,
                    pay_type_is_taxable,
                    pay_type_is_fringeable,
                    pay_type_is_regular_pay,
                    pay_type_is_overtime_pay,
                    pay_type_is_vacation,
                    pay_type_is_holiday,
                    pay_type_is_expense,
                    pay_type_is_session,
                    idunionlocal,
                    union_id,
                    union_description,
                    idcontract,
                    contract_name,
                    contract_description,
                    contract_type,
                    idproject_employee,
                    ideor_employee,
                    eor_employee_last_name,
                    eor_employee_first_name,
                    eor_employee_middle_initial,
                    eor_employee_ssn,
                    eor_loan_out_corp_name,
                    eor_loan_out_corp_fed_id,
                    am_employee_num,
                    pay_card_is_corp,
                    ideor,
                    eor_corp_code,
                    eor_corp_name,
                    idoffice,
                    idoffice_invoice,
                    office_process_center_name,
                    office_addr_line_1,
                    office_addr_line_2,
                    office_addr_city,
                    office_addr_state,
                    office_addr_zip,
                    office_addr_country,
                    office_phone,
                    idclient,
                    client_name,
                    idcost_group,
                    idproject,
                    proj_name,
                    job_number,
                    idclient_prod_job_num,
                    client_prod_job_num,
                    client_prod_job_description,
                    idsignatory,
                    signatory_number,
                    signatory_name,
                    is_fringeable,
                    is_checks_printed,
                    is_sent_to_accounting,
                    invoice_group_finalized_date
                )
                        SELECT
                                tcg.timecard_gross_id                        AS Pay_card_gross_id,
                                tch.timecard_header_id                       AS Pay_card_id,
                                ISNULL(tcha.is_negative_adjustment, 0)       AS Is_negative_adjustment,
                                pb.batch_id,
                                inv.invoice_id,
                                pb.batch_type,
                                inv.invoice_num,
                                invg.pay_date                                AS Invoice_date,
                                invg.invoice_group_id,
                                tch.timecard_header_id,
                                tcg.timecard_day_id,
                                ps.pay_sheet_id,
                                ps.pay_date                                  AS Pay_sheet_pay_date,
                                tcg.tk1_val,
                                tcg.tk2_val,
                                tcg.tk3_val,
                                tcg.tk4_val,
                                tcg.tk5_val,
                                tcg.tk6_val,
                                tcg.tk7_val,
                                tcg.tk8_val,
                                tcg.tk9_val,
                                tcg.tk10_val,
                                tcg.g_mult                                   AS Multiplier,
                                tcg.g_calc_pay_rate                          AS Calc_rate,
                                tcg.hourly_scale_rate,
                                tcg.g_hours                                  AS Pay_units,
                                tcg.g_gross                                  AS Pay_amount,
                                (CASE
                                     WHEN pt.is_regular_pay = 1
                                          AND ISNULL(pt.is_vacation, 0) <> 1
                                          AND ISNULL(pt.is_holiday, 0) <> 1
                                         THEN
                                         g_hours
                                     ELSE
                                         0
                                 END
                                )                                            AS Regular_hours,
                                (CASE
                                     WHEN pt.is_regular_pay = 1
                                          AND ISNULL(pt.is_vacation, 0) <> 1
                                          AND ISNULL(pt.is_holiday, 0) <> 1
                                         THEN
                                         tcg.g_gross
                                     ELSE
                                         0
                                 END
                                )                                            AS Regular_earnings,
                                (CASE
                                     WHEN pt.is_overtime_pay = 1
                                          AND ISNULL(pt.is_vacation, 0) <> 1
                                          AND ISNULL(pt.is_holiday, 0) <> 1
                                         THEN
                                         g_hours
                                     ELSE
                                         0
                                 END
                                )                                            AS Overtime_hours,
                                (CASE
                                     WHEN pt.is_overtime_pay = 1
                                          AND ISNULL(pt.is_vacation, 0) <> 1
                                          AND ISNULL(pt.is_holiday, 0) <> 1
                                         THEN
                                         tcg.g_gross
                                     ELSE
                                         0
                                 END
                                )                                            AS Overtime_earnings,
                                (CASE
                                     WHEN pt.is_vacation = 1
                                         THEN
                                         g_hours
                                     ELSE
                                         0
                                 END
                                )                                            AS Vacation_hours,
                                (CASE
                                     WHEN pt.is_vacation = 1
                                         THEN
                                         tcg.g_gross
                                     ELSE
                                         0
                                 END
                                )                                            AS Vacation_earnings,
                                (CASE
                                     WHEN pt.is_holiday = 1
                                         THEN
                                         g_hours
                                     ELSE
                                         0
                                 END
                                )                                            AS Holiday_hours,
                                (CASE
                                     WHEN pt.is_holiday = 1
                                         THEN
                                         tcg.g_gross
                                     ELSE
                                         0
                                 END
                                )                                            AS Holiday_earnings,
                                tcg.g_pension_hours                          AS Pension_hours,
                                invg.pay_date                                AS Invoice_group_pay_date,
                                tcg.work_start_date,
                                tcg.work_end_date,
                                tcg.work_state,
                                tcg.schedule_occupation_id,
                                schOcc.occ_code,
                                schOcc.description                           AS Occ_description,
                                tcg.pay_type_id,
                                pt.pay_type,
                                pt.description                               AS Pay_type_description,
                                pt.scale                                     AS Pay_type_scale,
                                pt.is_taxable                                AS Pay_type_is_taxable,
                                pt.is_fringeable                             AS Pay_type_is_fringeable,
                                pt.is_regular_pay                            AS Pay_type_is_regular_pay,
                                pt.is_overtime_pay                           AS Pay_type_is_overtime_pay,
                                pt.is_vacation                               AS Pay_type_is_vacation,
                                pt.is_holiday                                AS Pay_type_is_holiday,
                                pt.is_expense                                AS Pay_type_is_expense,
                                pt.is_other_pay                              AS pay_type_is_session,
                                tcg.union_local_id,
                                unLoc.union_id,
                                unLoc.description                            AS Union_description,
                                tcg.contract_id,
                                con.contract_name,
                                con.description                              AS Contract_description,
                                con.contract_type_id,
                                tch.project_employee_id,
                                tch.eor_employee_id,
                                emp_mstr.last_name                           AS Eor_employee_last_name,
                                emp_mstr.first_name                          AS Eor_employee_first_name,
                                emp_mstr.middle_initial                      AS Eor_employee_middle_initial,
                                emp_mstr.ssn                                 AS Eor_employee_ssn,
                                empCorp.corp_name                            AS Eor_loan_out_corp_name,
                                empCorp.fed_id                               AS Eor_loan_out_corp_fed_id,
                                clEmp.am_employee_num                        AS Am_employee_num,
                                clEmp.is_corp_ind                            AS Pay_card_is_corp,
                                invg.eor_id,
                                eor.corp_code                                AS Eor_corp_code,
                                eor.corp_name                                AS Eor_corp_name,
                                invg.office_id,
                                invg.office_id,
                                ofc.process_center_name                      AS Office_process_center_name,
                                ofc.addr_line_1                              AS Office_addr_line_1,
                                ofc.addr_line_2                              AS Office_addr_line_2,
                                ofc.addr_city                                AS Office_addr_city,
                                ofc.addr_state                               AS Office_addr_state,
                                ofc.addr_zip                                 AS Office_addr_zip,
                                ofc.addr_country                             AS Office_addr_country,
                                ofc.phone                                    AS Office_phone,
                                invg.client_id                               AS Idclient,
                                cc.client_name,
                                COALESCE(cp.cost_group_id, cc.cost_group_id) AS Idcost_group,
                                invg.project_id                              AS Idproject,
                                cp.proj_name,
                                cp.job_number,
                                cpjn.client_prod_job_num_id                  AS Idclient_prod_job_num,
                                cpjn.prod_job_num                            AS Client_prod_job_num,
                                cpjn.description                             AS Client_prod_job_description,
                                signtry.signatory_id,
                                signtry.signatory_number,
                                signtry.signatory_name,
                                pt.is_fringeable,
                                invg.is_checks_printed,
                                invg.is_sent_to_accounting,
                                invg.finalized_date
                        FROM
                                #tmp_earningsId                       t
                            INNER JOIN
                                [Capspay].Tc_Timecard_Day             tcd
                                    ON tcd.Timecard_Day_Id = t.Tcearning_Id
                                       AND tcd.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Tc_Timecard_Header          tch
                                    ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                Capspay.vw_Tc_Timecard_Gross          tcg
                                    ON tcg.timecard_header_id = tch.timecard_header_id
                                       AND tcg.timecard_day_id = tcd.timecard_day_id
                                       AND tcg.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Ps_Pay_Sheet                ps
                                    ON tch.pay_sheet_id = ps.pay_sheet_id
                                       AND ps.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pa_Batch                    pb
                                    ON tch.batch_id = pb.batch_id
                                       AND tch.is_deleted = 0
                                       AND pb.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Project                  cp
                                    ON pb.project_id = cp.project_id
                                       AND cp.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Client                   cc
                                    ON cp.client_id = cc.client_id
                                       AND cc.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice                  inv
                                    ON pb.invoice_id = inv.invoice_id
                                       AND inv.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice_Group            invg
                                    ON inv.invoice_group_id = invg.invoice_group_id
                                       AND invg.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Pay_Type                 pt
                                    ON tcg.pay_type_id = pt.pay_type_id
                                       AND pt.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Aa_Eor                      eor
                                    ON invg.eor_id = eor.eor_id
                                       AND eor.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Ax_Union_Local              unLoc
                                    ON unLoc.union_local_id = tcg.union_local_id
                                       AND unLoc.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Hg_Contract                 con
                                    ON con.contract_id = tcg.contract_id
                                       AND con.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Ax_Office                   ofc
                                    ON ofc.office_id = COALESCE(invg.invoice_office_id, pb.invoice_office_id)
                            LEFT JOIN
                                [CapsPay].Hg_Schedule_Occupation      schOcc
                                    ON schOcc.schedule_occupation_id = tcg.schedule_occupation_id
                                       AND schOcc.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Cl_Client_Prod_Job_Num      cpjn
                                    ON cpjn.client_prod_job_num_id = IIF(ISNULL(tcg.client_prod_job_num_id, 0) <> 0,
                                                                         tcg.client_prod_job_num_id,
                                                                         IIF(ISNULL(pb.client_prod_job_num_id, 0) <> 0,
                                                                             pb.client_prod_job_num_id,
                                                                             IIF(
                                                                             ISNULL(cp.client_prod_job_num_id, 0) <> 0,
                                                                                 cp.client_prod_job_num_id,
                                                                                 NULL)))
                                       AND cpjn.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Aa_Signatory                signtry
                                    ON signtry.signatory_number = cp.signatory_number
                                       AND signtry.eor_id = invg.eor_id
                                       AND signtry.is_deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Employee             emp
                                    ON emp.eor_employee_id = tch.eor_employee_id
                                       AND emp.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Employee_Master      emp_mstr
                                    ON emp.eor_employee_master_id = emp_mstr.eor_employee_master_id
                                       AND emp_mstr.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Loan_Out_Corp        empCorp
                                    ON empCorp.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                       AND empCorp.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Em_Project_Employee         prjEmp
                                    ON prjEmp.project_employee_id = tcg.project_employee_id
                                       AND prjEmp.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Em_Employee                 clEmp
                                    ON clEmp.employee_id = prjEmp.employee_id
                                       AND clEmp.Is_Deleted = 0
                            LEFT JOIN
                                CapsPay.Tc_Timecard_Header_Adjustment tcha
                                    ON tcha.timecard_header_id = tch.timecard_header_id
                                       AND tcha.is_deleted = 0
                        WHERE
                                t.Line_Type = 'D'
                        UNION ALL
                        SELECT
                                tcg.timecard_gross_id                        AS Pay_card_gross_id,
                                tch.timecard_header_id                       AS Pay_card_id,
                                0                                            AS Is_negative_adjustment,
                                pb.batch_id,
                                inv.invoice_id,
                                pb.batch_type,
                                inv.invoice_num,
                                invg.pay_date                                AS Invoice_date,
                                invg.invoice_group_id,
                                tch.timecard_header_id,
                                tcg.timecard_day_id,
                                ps.pay_sheet_id,
                                ps.pay_date                                  AS Pay_sheet_pay_date,
                                tcg.tk1_val,
                                tcg.tk2_val,
                                tcg.tk3_val,
                                tcg.tk4_val,
                                tcg.tk5_val,
                                tcg.tk6_val,
                                tcg.tk7_val,
                                tcg.tk8_val,
                                tcg.tk9_val,
                                tcg.tk10_val,
                                tcg.g_mult                                   AS Multiplier,
                                tcg.g_calc_pay_rate                          AS Calc_rate,
                                tcg.hourly_scale_rate,
                                tcg.g_hours                                  AS Pay_units,
                                tcg.g_gross                                  AS Pay_amount,
                                (CASE
                                     WHEN pt.is_regular_pay = 1
                                          AND ISNULL(pt.is_vacation, 0) <> 1
                                          AND ISNULL(pt.is_holiday, 0) <> 1
                                         THEN
                                         g_hours
                                     ELSE
                                         0
                                 END
                                )                                            AS Regular_hours,
                                (CASE
                                     WHEN pt.is_regular_pay = 1
                                          AND ISNULL(pt.is_vacation, 0) <> 1
                                          AND ISNULL(pt.is_holiday, 0) <> 1
                                         THEN
                                         tcg.g_gross
                                     ELSE
                                         0
                                 END
                                )                                            AS Regular_earnings,
                                (CASE
                                     WHEN pt.is_overtime_pay = 1
                                          AND ISNULL(pt.is_vacation, 0) <> 1
                                          AND ISNULL(pt.is_holiday, 0) <> 1
                                         THEN
                                         g_hours
                                     ELSE
                                         0
                                 END
                                )                                            AS Overtime_hours,
                                (CASE
                                     WHEN pt.is_overtime_pay = 1
                                          AND ISNULL(pt.is_vacation, 0) <> 1
                                          AND ISNULL(pt.is_holiday, 0) <> 1
                                         THEN
                                         tcg.g_gross
                                     ELSE
                                         0
                                 END
                                )                                            AS Overtime_earnings,
                                (CASE
                                     WHEN pt.is_vacation = 1
                                         THEN
                                         g_hours
                                     ELSE
                                         0
                                 END
                                )                                            AS Vacation_hours,
                                (CASE
                                     WHEN pt.is_vacation = 1
                                         THEN
                                         tcg.g_gross
                                     ELSE
                                         0
                                 END
                                )                                            AS Vacation_earnings,
                                (CASE
                                     WHEN pt.is_holiday = 1
                                         THEN
                                         g_hours
                                     ELSE
                                         0
                                 END
                                )                                            AS Holiday_hours,
                                (CASE
                                     WHEN pt.is_holiday = 1
                                         THEN
                                         tcg.g_gross
                                     ELSE
                                         0
                                 END
                                )                                            AS Holiday_earnings,
                                tcg.g_pension_hours                          AS Pension_hours,
                                invg.pay_date                                AS Invoice_group_pay_date,
                                tcg.work_start_date,
                                tcg.work_end_date,
                                tcg.work_state,
                                tcg.schedule_occupation_id,
                                schOcc.occ_code,
                                schOcc.description                           AS Occ_description,
                                tcg.pay_type_id,
                                pt.pay_type,
                                pt.description                               AS Pay_type_description,
                                pt.scale                                     AS Pay_type_scale,
                                pt.is_taxable                                AS Pay_type_is_taxable,
                                pt.is_fringeable                             AS Pay_type_is_fringeable,
                                pt.is_regular_pay                            AS Pay_type_is_regular_pay,
                                pt.is_overtime_pay                           AS Pay_type_is_overtime_pay,
                                pt.is_vacation                               AS Pay_type_is_vacation,
                                pt.is_holiday                                AS Pay_type_is_holiday,
                                pt.is_expense                                AS Pay_type_is_expense,
                                0                                            AS Pay_type_is_session,
                                tcg.union_local_id,
                                unLoc.union_id,
                                unLoc.description                            AS Union_description,
                                tcg.contract_id,
                                con.contract_name,
                                con.description                              AS Contract_description,
                                con.contract_type_id,
                                tch.project_employee_id,
                                tch.eor_employee_id,
                                emp_mstr.last_name                           AS Eor_employee_last_name,
                                emp_mstr.first_name                          AS Eor_employee_first_name,
                                emp_mstr.middle_initial                      AS Eor_employee_middle_initial,
                                emp_mstr.ssn                                 AS Eor_employee_ssn,
                                empCorp.corp_name                            AS Eor_loan_out_corp_name,
                                empCorp.fed_id                               AS Eor_loan_out_corp_fed_id,
                                clEmp.am_employee_num                        AS Am_employee_num,
                                clEmp.is_corp_ind                            AS Pay_card_is_corp,
                                invg.eor_id,
                                eor.corp_code                                AS Eor_corp_code,
                                eor.corp_name                                AS Eor_corp_name,
                                invg.office_id,
                                invg.office_id,
                                ofc.process_center_name                      AS Office_process_center_name,
                                ofc.addr_line_1                              AS Office_addr_line_1,
                                ofc.addr_line_2                              AS Office_addr_line_2,
                                ofc.addr_city                                AS Office_addr_city,
                                ofc.addr_state                               AS Office_addr_state,
                                ofc.addr_zip                                 AS Office_addr_zip,
                                ofc.addr_country                             AS Office_addr_country,
                                ofc.phone                                    AS Office_phone,
                                invg.client_id                               AS Idclient,
                                cc.client_name,
                                COALESCE(cp.cost_group_id, cc.cost_group_id) AS Idcost_group,
                                invg.project_id                              AS Idproject,
                                cp.proj_name,
                                cp.job_number,
                                cpjn.client_prod_job_num_id                  AS Idclient_prod_job_num,
                                cpjn.prod_job_num                            AS Client_prod_job_num,
                                cpjn.description                             AS Client_prod_job_description,
                                signtry.signatory_id,
                                signtry.signatory_number,
                                signtry.signatory_name,
                                pt.is_fringeable,
                                invg.is_checks_printed,
                                invg.is_sent_to_accounting,
                                invg.finalized_date
                        FROM
                                #tmp_earningsId                  t
                            INNER JOIN
                                Capspay.vw_Tc_Timecard_Gross     tcg
                                    ON tcg.Timecard_Gross_Id = t.Tcearning_Id
                                       AND tcg.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Tc_Timecard_Header     tch
                                    ON tcg.timecard_header_id = tch.timecard_header_id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Ps_Pay_Sheet           ps
                                    ON tch.pay_sheet_id = ps.pay_sheet_id
                                       AND ps.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pa_Batch               pb
                                    ON tch.batch_id = pb.batch_id
                                       AND tch.is_deleted = 0
                                       AND pb.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Project             cp
                                    ON pb.project_id = cp.project_id
                                       AND cp.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Client              cc
                                    ON cp.client_id = cc.client_id
                                       AND cc.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice             inv
                                    ON pb.invoice_id = inv.invoice_id
                                       AND inv.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice_Group       invg
                                    ON inv.invoice_group_id = invg.invoice_group_id
                                       AND invg.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Pay_Type            pt
                                    ON tcg.pay_type_id = pt.pay_type_id
                                       AND pt.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Aa_Eor                 eor
                                    ON invg.eor_id = eor.eor_id
                                       AND eor.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Ax_Union_Local         unLoc
                                    ON unLoc.union_local_id = tcg.union_local_id
                                       AND unLoc.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Hg_Contract            con
                                    ON con.contract_id = tcg.contract_id
                                       AND con.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Ax_Office              ofc
                                    ON ofc.office_id = COALESCE(invg.invoice_office_id, pb.invoice_office_id)
                                       AND ofc.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Hg_Schedule_Occupation schOcc
                                    ON schOcc.schedule_occupation_id = tcg.schedule_occupation_id
                                       AND schOcc.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Cl_Client_Prod_Job_Num cpjn
                                    ON cpjn.client_prod_job_num_id = IIF(ISNULL(tcg.client_prod_job_num_id, 0) <> 0,
                                                                         tcg.client_prod_job_num_id,
                                                                         IIF(ISNULL(pb.client_prod_job_num_id, 0) <> 0,
                                                                             pb.client_prod_job_num_id,
                                                                             IIF(
                                                                             ISNULL(cp.client_prod_job_num_id, 0) <> 0,
                                                                                 cp.client_prod_job_num_id,
                                                                                 NULL)))
                                       AND cpjn.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Aa_Signatory           signtry
                                    ON signtry.signatory_number = cp.signatory_number
                                       AND signtry.eor_id = invg.eor_id
                                       AND signtry.is_deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Employee        emp
                                    ON emp.eor_employee_id = tch.eor_employee_id
                                       AND emp.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Employee_Master emp_mstr
                                    ON emp.eor_employee_master_id = emp_mstr.eor_employee_master_id
                                       AND emp_mstr.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Loan_Out_Corp   empCorp
                                    ON empCorp.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                       AND empCorp.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Em_Project_Employee    prjEmp
                                    ON prjEmp.project_employee_id = tcg.project_employee_id
                                       AND prjEmp.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Em_Employee            clEmp
                                    ON clEmp.employee_id = prjEmp.employee_id
                                       AND clEmp.Is_Deleted = 0
                        WHERE
                                tcg.timecard_day_id IS NULL
                                AND t.Line_Type = 'G'
                        UNION ALL
                        SELECT
                                NULL                                                                                    AS Pay_card_gross_id,
                                tch.timecard_header_id                                                                  AS Pay_card_id,
                                0                                                                                       AS Is_negative_adjustment,
                                pb.batch_id,
                                inv.invoice_id,
                                pb.batch_type,
                                inv.invoice_num,
                                invg.pay_date                                                                           AS Invoice_date,
                                invg.invoice_group_id,
                                tch.timecard_header_id,
                                NULL                                                                                    Timecard_day_id,
                                ps.pay_sheet_id,
                                ps.pay_date                                                                             AS Pay_sheet_pay_date,
                                tce.tk1_val,
                                tce.tk2_val,
                                tce.tk3_val,
                                tce.tk4_val,
                                tce.tk5_val,
                                tce.tk6_val,
                                tce.tk7_val,
                                tce.tk8_val,
                                tce.tk9_val,
                                tce.tk10_val,
                                100                                                                                     AS Multiplier,
                                tce.expense_rate                                                                        AS Calc_rate,
                                0                                                                                       AS Hourly_scale_rate,
                                tce.expense_quantity                                                                    AS Pay_units,
                                tce.expense_amount                                                                      AS Pay_amount,
                                (CASE
                                     WHEN pt.is_regular_pay = 1
                                          AND ISNULL(pt.is_vacation, 0) <> 1
                                          AND ISNULL(pt.is_holiday, 0) <> 1
                                         THEN
                                         tce.expense_quantity
                                     ELSE
                                         0
                                 END
                                )                                                                                       AS Regular_hours,
                                (CASE
                                     WHEN pt.is_regular_pay = 1
                                          AND ISNULL(pt.is_vacation, 0) <> 1
                                          AND ISNULL(pt.is_holiday, 0) <> 1
                                         THEN
                                         tce.expense_amount
                                     ELSE
                                         0
                                 END
                                )                                                                                       AS Regular_earnings,
                                (CASE
                                     WHEN pt.is_overtime_pay = 1
                                          AND ISNULL(pt.is_vacation, 0) <> 1
                                          AND ISNULL(pt.is_holiday, 0) <> 1
                                         THEN
                                         tce.expense_quantity
                                     ELSE
                                         0
                                 END
                                )                                                                                       AS Overtime_hours,
                                (CASE
                                     WHEN pt.is_overtime_pay = 1
                                          AND ISNULL(pt.is_vacation, 0) <> 1
                                          AND ISNULL(pt.is_holiday, 0) <> 1
                                         THEN
                                         tce.expense_amount
                                     ELSE
                                         0
                                 END
                                )                                                                                       AS Overtime_earnings,
                                (CASE
                                     WHEN pt.is_vacation = 1
                                         THEN
                                         tce.expense_quantity
                                     ELSE
                                         0
                                 END
                                )                                                                                       AS Vacation_hours,
                                (CASE
                                     WHEN pt.is_vacation = 1
                                         THEN
                                         tce.expense_amount
                                     ELSE
                                         0
                                 END
                                )                                                                                       AS Vacation_earnings,
                                (CASE
                                     WHEN pt.is_holiday = 1
                                         THEN
                                         tce.expense_quantity
                                     ELSE
                                         0
                                 END
                                )                                                                                       AS Holiday_hours,
                                (CASE
                                     WHEN pt.is_holiday = 1
                                         THEN
                                         tce.expense_amount
                                     ELSE
                                         0
                                 END
                                )                                                                                       AS Holiday_earnings,
                                IIF(tce.is_fringeable = 1, IIF(tce.expense_quantity = 0, 1.0, tce.expense_quantity), 0) AS Pension_hours,
                                invg.pay_date                                                                           AS Invoice_group_pay_date,
                                tce.expense_date                                                                        AS Work_start_date,
                                tce.expense_date                                                                        AS Work_end_date,
                                loc.loc_state                                                                           AS Work_state,
                                occ.schedule_occupation_id,
                                sched_occ.occ_code,
                                sched_occ.description                                                                   AS Occ_description,
                                tce.pay_type_id,
                                pt.pay_type,
                                pt.description                                                                          AS Pay_type_description,
                                pt.scale                                                                                AS Pay_type_scale,
                                pt.is_taxable                                                                           AS Pay_type_is_taxable,
                                pt.is_fringeable                                                                        AS Pay_type_is_fringeable,
                                pt.is_regular_pay                                                                       AS Pay_type_is_regular_pay,
                                pt.is_overtime_pay                                                                      AS Pay_type_is_overtime_pay,
                                pt.is_vacation                                                                          AS Pay_type_is_vacation,
                                pt.is_holiday                                                                           AS Pay_type_is_holiday,
                                pt.is_expense                                                                           AS Pay_type_is_expense,
                                0                                                                                       AS Pay_type_is_session,
                                tch.union_local_id,
                                un.union_id,
                                un.description                                                                          AS Union_description,
                                tch.contract_id,
                                cont.contract_name,
                                cont.description                                                                        AS Contract_description,
                                cont.contract_type_id,
                                tch.project_employee_id,
                                tch.eor_employee_id,
                                emp_m.last_name                                                                         AS Eor_employee_last_name,
                                emp_m.first_name                                                                        AS Eor_employee_first_name,
                                emp_m.middle_initial                                                                    AS Eor_employee_middle_initial,
                                emp_m.ssn                                                                               AS Eor_employee_ssn,
                                eor_loc.corp_name                                                                       AS Eor_loan_out_corp_name,
                                eor_loc.fed_id                                                                          AS Eor_loan_out_corp_fed_id,
                                cl_emp.am_employee_num                                                                  AS Am_employee_num,
                                cl_emp.is_corp_ind                                                                      AS Pay_card_is_corp,
                                invg.eor_id,
                                eor.corp_code                                                                           AS Eor_corp_code,
                                eor.corp_name                                                                           AS Eor_corp_name,
                                invg.office_id,
                                invg.office_id,
                                ofc.process_center_name                                                                 AS Office_process_center_name,
                                ofc.addr_line_1                                                                         AS Office_addr_line_1,
                                ofc.addr_line_2                                                                         AS Office_addr_line_2,
                                ofc.addr_city                                                                           AS Office_addr_city,
                                ofc.addr_state                                                                          AS Office_addr_state,
                                ofc.addr_zip                                                                            AS Office_addr_zip,
                                ofc.addr_country                                                                        AS Office_addr_country,
                                ofc.phone                                                                               AS Office_phone,
                                invg.client_id                                                                          AS Idclient,
                                cl.client_name,
                                COALESCE(proj.cost_group_id, cl.cost_group_id)                                          AS Idcost_group,
                                invg.project_id                                                                         AS Idproject,
                                proj.proj_name,
                                proj.job_number,
                                cpjn.client_prod_job_num_id                                                             AS Idclient_prod_job_num,
                                cpjn.prod_job_num                                                                       AS Client_prod_job_num,
                                cpjn.description                                                                        AS Client_prod_job_description,
                                signatory.signatory_id,
                                signatory.signatory_number,
                                signatory.signatory_name,
                                pt.is_fringeable,
                                invg.is_checks_printed,
                                invg.is_sent_to_accounting,
                                invg.finalized_date
                        FROM
                                #tmp_earningsId                  t
                            INNER JOIN
                                Capspay.Tc_Expense               tce
                                    ON tce.Timecard_Expense_Id = t.Tcearning_Id
                                       AND tce.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Tc_Timecard_Header     tch
                                    ON tce.timecard_header_id = tch.timecard_header_id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Ps_Pay_Sheet           ps
                                    ON tch.pay_sheet_id = ps.pay_sheet_id
                                       AND ps.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pa_Batch               pb
                                    ON tch.batch_id = pb.batch_id
                                       AND pb.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Project             proj
                                    ON pb.project_id = proj.project_id
                                       AND proj.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Client              cl
                                    ON proj.client_id = cl.client_id
                                       AND cl.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice             inv
                                    ON pb.invoice_id = inv.invoice_id
                                       AND inv.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice_Group       invg
                                    ON inv.invoice_group_id = invg.invoice_group_id
                                       AND invg.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Pay_Type            pt
                                    ON tce.pay_type_id = pt.pay_type_id
                                       AND pt.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Aa_Eor                 eor
                                    ON invg.eor_id = eor.eor_id
                                       AND eor.is_deleted = 0
                            LEFT JOIN
                                [CapsPay].Ax_Union_Local         un
                                    ON un.union_local_id = tch.union_local_id
                                       AND un.is_deleted = 0
                            LEFT JOIN
                                [CapsPay].Hg_Contract            cont
                                    ON cont.contract_id = tch.contract_id
                                       AND cont.is_deleted = 0
                            LEFT JOIN
                                [CapsPay].Ax_Office              ofc
                                    ON ofc.office_id = COALESCE(invg.invoice_office_id, pb.invoice_office_id)
                                       AND ofc.Is_Deleted = 0
                            LEFT JOIN
                                Capspay.Em_Occupation            occ
                                    ON occ.occupation_id = tch.occupation_id
                                       AND occ.is_deleted = 0
                            LEFT JOIN
                                [CapsPay].Hg_Schedule_Occupation sched_occ
                                    ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                       AND sched_occ.is_deleted = 0
                            LEFT JOIN
                                [CapsPay].Cl_Client_Prod_Job_Num cpjn
                                    ON cpjn.client_prod_job_num_id = IIF(ISNULL(tce.client_prod_job_num_id, 0) <> 0,
                                                                         tce.client_prod_job_num_id,
                                                                         IIF(ISNULL(pb.client_prod_job_num_id, 0) <> 0,
                                                                             pb.client_prod_job_num_id,
                                                                             IIF(
                                                                             ISNULL(proj.client_prod_job_num_id, 0) <> 0,
                                                                                 proj.client_prod_job_num_id,
                                                                                 NULL)))
                                       AND cpjn.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Aa_Signatory           signatory
                                    ON signatory.signatory_number = proj.signatory_number
                                       AND signatory.eor_id = invg.eor_id
                                       AND signatory.is_deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Employee        emp
                                    ON emp.eor_employee_id = tch.eor_employee_id
                                       AND emp.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Employee_Master emp_m
                                    ON emp.eor_employee_master_id = emp_m.eor_employee_master_id
                                       AND emp_m.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Loan_Out_Corp   eor_loc
                                    ON eor_loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                       AND eor_loc.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Em_Project_Employee    proj_emp
                                    ON proj_emp.project_employee_id = tch.project_employee_id
                                       AND proj_emp.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Em_Employee            cl_emp
                                    ON cl_emp.employee_id = proj_emp.employee_id
                                       AND cl_emp.Is_Deleted = 0
                            LEFT JOIN
                                Capspay.Su_Location              loc
                                    ON loc.location_id = ISNULL(tce.location_id, tch.location_id)
                                       AND loc.is_deleted = 0
                        WHERE
                                t.Line_Type = 'E'
                        UNION ALL
                        SELECT
                                NULL                                                                                        AS Pay_card_gross_id,
                                tch.timecard_header_id                                                                      AS Pay_card_id,
                                0                                                                                           AS Is_negative_adjustment,
                                pb.batch_id,
                                inv.invoice_id,
                                pb.batch_type,
                                inv.invoice_num,
                                invg.pay_date                                                                               AS Invoice_date,
                                invg.invoice_group_id,
                                tch.timecard_header_id,
                                NULL                                                                                        Timecard_day_id,
                                ps.pay_sheet_id,
                                ps.pay_date                                                                                 AS Pay_sheet_pay_date,
                                tco.tk1_val,
                                tco.tk2_val,
                                tco.tk3_val,
                                tco.tk4_val,
                                tco.tk5_val,
                                tco.tk6_val,
                                tco.tk7_val,
                                tco.tk8_val,
                                tco.tk9_val,
                                tco.tk10_val,
                                100                                                                                         AS Multiplier,
                                tco.other_pay_rate                                                                          AS Calc_rate,
                                0                                                                                           AS Hourly_scale_rate,
                                tco.other_pay_quantity                                                                      AS Pay_units,
                                tco.other_pay_total_gross                                                                   AS Pay_amount,
                                (CASE
                                     WHEN pt.is_regular_pay = 1
                                          AND ISNULL(pt.is_vacation, 0) <> 1
                                          AND ISNULL(pt.is_holiday, 0) <> 1
                                         THEN
                                         tco.other_pay_quantity
                                     ELSE
                                         0
                                 END
                                )                                                                                           AS Regular_hours,
                                (CASE
                                     WHEN pt.is_regular_pay = 1
                                          AND ISNULL(pt.is_vacation, 0) <> 1
                                          AND ISNULL(pt.is_holiday, 0) <> 1
                                         THEN
                                         tco.other_pay_total_gross
                                     ELSE
                                         0
                                 END
                                )                                                                                           AS Regular_earnings,
                                (CASE
                                     WHEN pt.is_overtime_pay = 1
                                          AND ISNULL(pt.is_vacation, 0) <> 1
                                          AND ISNULL(pt.is_holiday, 0) <> 1
                                         THEN
                                         tco.other_pay_quantity
                                     ELSE
                                         0
                                 END
                                )                                                                                           AS Overtime_hours,
                                (CASE
                                     WHEN pt.is_overtime_pay = 1
                                          AND ISNULL(pt.is_vacation, 0) <> 1
                                          AND ISNULL(pt.is_holiday, 0) <> 1
                                         THEN
                                         tco.other_pay_total_gross
                                     ELSE
                                         0
                                 END
                                )                                                                                           AS Overtime_earnings,
                                (CASE
                                     WHEN pt.is_vacation = 1
                                         THEN
                                         tco.other_pay_quantity
                                     ELSE
                                         0
                                 END
                                )                                                                                           AS Vacation_hours,
                                (CASE
                                     WHEN pt.is_vacation = 1
                                         THEN
                                         tco.other_pay_total_gross
                                     ELSE
                                         0
                                 END
                                )                                                                                           AS Vacation_earnings,
                                (CASE
                                     WHEN pt.is_holiday = 1
                                         THEN
                                         tco.other_pay_quantity
                                     ELSE
                                         0
                                 END
                                )                                                                                           AS Holiday_hours,
                                (CASE
                                     WHEN pt.is_holiday = 1
                                         THEN
                                         tco.other_pay_total_gross
                                     ELSE
                                         0
                                 END
                                )                                                                                           AS Holiday_earnings,
                                IIF(tco.is_fringeable = 1, IIF(tco.other_pay_quantity = 0, 1.0, tco.other_pay_quantity), 0) AS Pension_hours,
                                invg.pay_date                                                                               AS Invoice_group_pay_date,
                                tco.other_pay_date                                                                          AS Work_start_date,
                                tco.other_pay_date                                                                          AS Work_end_date,
                                loc.loc_state                                                                               AS Work_state,
                                occ.schedule_occupation_id,
                                sched_occ.occ_code,
                                sched_occ.description                                                                       AS Occ_description,
                                tco.pay_type_id,
                                pt.pay_type,
                                pt.description                                                                              AS Pay_type_description,
                                pt.scale                                                                                    AS Pay_type_scale,
                                pt.is_taxable                                                                               AS Pay_type_is_taxable,
                                pt.is_fringeable                                                                            AS Pay_type_is_fringeable,
                                pt.is_regular_pay                                                                           AS Pay_type_is_regular_pay,
                                pt.is_overtime_pay                                                                          AS Pay_type_is_overtime_pay,
                                pt.is_vacation                                                                              AS Pay_type_is_vacation,
                                pt.is_holiday                                                                               AS Pay_type_is_holiday,
                                pt.is_expense                                                                               AS Pay_type_is_expense,
                                0                                                                                           AS Pay_type_is_session,
                                tch.union_local_id,
                                un.union_id,
                                un.description                                                                              AS Union_description,
                                tch.contract_id,
                                cont.contract_name,
                                cont.description                                                                            AS Contract_description,
                                cont.contract_type_id,
                                tch.project_employee_id,
                                tch.eor_employee_id,
                                emp_m.last_name                                                                             AS Eor_employee_last_name,
                                emp_m.first_name                                                                            AS Eor_employee_first_name,
                                emp_m.middle_initial                                                                        AS Eor_employee_middle_initial,
                                emp_m.ssn                                                                                   AS Eor_employee_ssn,
                                eor_loc.corp_name                                                                           AS Eor_loan_out_corp_name,
                                eor_loc.fed_id                                                                              AS Eor_loan_out_corp_fed_id,
                                cl_emp.am_employee_num                                                                      AS Am_employee_num,
                                cl_emp.is_corp_ind                                                                          AS Pay_card_is_corp,
                                invg.eor_id,
                                eor.corp_code                                                                               AS Eor_corp_code,
                                eor.corp_name                                                                               AS Eor_corp_name,
                                invg.office_id,
                                invg.office_id,
                                ofc.process_center_name                                                                     AS Office_process_center_name,
                                ofc.addr_line_1                                                                             AS Office_addr_line_1,
                                ofc.addr_line_2                                                                             AS Office_addr_line_2,
                                ofc.addr_city                                                                               AS Office_addr_city,
                                ofc.addr_state                                                                              AS Office_addr_state,
                                ofc.addr_zip                                                                                AS Office_addr_zip,
                                ofc.addr_country                                                                            AS Office_addr_country,
                                ofc.phone                                                                                   AS Office_phone,
                                invg.client_id                                                                              AS Idclient,
                                cl.client_name,
                                COALESCE(proj.cost_group_id, cl.cost_group_id)                                              AS Idcost_group,
                                invg.project_id                                                                             AS Idproject,
                                proj.proj_name,
                                proj.job_number,
                                cpjn.client_prod_job_num_id                                                                 AS Idclient_prod_job_num,
                                cpjn.prod_job_num                                                                           AS Client_prod_job_num,
                                cpjn.description                                                                            AS Client_prod_job_description,
                                signatory.signatory_id,
                                signatory.signatory_number,
                                signatory.signatory_name,
                                pt.is_fringeable,
                                invg.is_checks_printed,
                                invg.is_sent_to_accounting,
                                invg.finalized_date
                        FROM
                                #tmp_earningsId                  t
                            INNER JOIN
                                Capspay.Tc_Other_Pay             tco
                                    ON tco.Timecard_Other_Pay_Id = t.Tcearning_Id
                                       AND tco.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Tc_Timecard_Header     tch
                                    ON tco.timecard_header_id = tch.timecard_header_id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Ps_Pay_Sheet           ps
                                    ON tch.pay_sheet_id = ps.pay_sheet_id
                                       AND ps.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pa_Batch               pb
                                    ON tch.batch_id = pb.batch_id
                                       AND pb.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Project             proj
                                    ON pb.project_id = proj.project_id
                                       AND proj.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Client              cl
                                    ON proj.client_id = cl.client_id
                                       AND cl.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice             inv
                                    ON pb.invoice_id = inv.invoice_id
                                       AND inv.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice_Group       invg
                                    ON inv.invoice_group_id = invg.invoice_group_id
                                       AND invg.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Pay_Type            pt
                                    ON tco.pay_type_id = pt.pay_type_id
                                       AND pt.is_deleted = 0
                            INNER JOIN
                                [CapsPay].Aa_Eor                 eor
                                    ON invg.eor_id = eor.eor_id
                                       AND eor.is_deleted = 0
                            LEFT JOIN
                                [CapsPay].Ax_Union_Local         un
                                    ON un.union_local_id = tch.union_local_id
                                       AND un.is_deleted = 0
                            LEFT JOIN
                                [CapsPay].Hg_Contract            cont
                                    ON cont.contract_id = tch.contract_id
                                       AND cont.is_deleted = 0
                            LEFT JOIN
                                [CapsPay].Ax_Office              ofc
                                    ON ofc.office_id = COALESCE(invg.invoice_office_id, pb.invoice_office_id)
                                       AND ofc.Is_Deleted = 0
                            LEFT JOIN
                                Capspay.Em_Occupation            occ
                                    ON occ.occupation_id = tch.occupation_id
                                       AND occ.is_deleted = 0
                            LEFT JOIN
                                [CapsPay].Hg_Schedule_Occupation sched_occ
                                    ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                       AND sched_occ.is_deleted = 0
                            LEFT JOIN
                                [CapsPay].Cl_Client_Prod_Job_Num cpjn
                                    ON cpjn.client_prod_job_num_id = IIF(ISNULL(tch.client_prod_job_num_id, 0) <> 0,
                                                                         tch.client_prod_job_num_id,
                                                                         IIF(ISNULL(pb.client_prod_job_num_id, 0) <> 0,
                                                                             pb.client_prod_job_num_id,
                                                                             IIF(
                                                                             ISNULL(proj.client_prod_job_num_id, 0) <> 0,
                                                                                 proj.client_prod_job_num_id,
                                                                                 NULL)))
                                       AND cpjn.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Aa_Signatory           signatory
                                    ON signatory.signatory_number = proj.signatory_number
                                       AND signatory.eor_id = invg.eor_id
                                       AND signatory.is_deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Employee        emp
                                    ON emp.eor_employee_id = tch.eor_employee_id
                                       AND emp.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Employee_Master emp_m
                                    ON emp.eor_employee_master_id = emp_m.eor_employee_master_id
                                       AND emp_m.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Loan_Out_Corp   eor_loc
                                    ON eor_loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                       AND eor_loc.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Em_Project_Employee    proj_emp
                                    ON proj_emp.project_employee_id = tch.project_employee_id
                                       AND proj_emp.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Em_Employee            cl_emp
                                    ON cl_emp.employee_id = proj_emp.employee_id
                                       AND cl_emp.Is_Deleted = 0
                            LEFT JOIN
                                Capspay.Su_Location              loc
                                    ON loc.location_id = tch.location_id
                                       AND loc.is_deleted = 0
                        WHERE
                                t.Line_Type = 'E';



        END TRY
        BEGIN CATCH
            SELECT
                ERROR_NUMBER()    AS Errornumber,
                ERROR_SEVERITY()  AS Errorseverity,
                ERROR_STATE()     AS Errorstate,
                ERROR_PROCEDURE() AS Errorprocedure,
                ERROR_LINE()      AS Errorline,
                ERROR_MESSAGE()   AS Errormessage;
        END CATCH;

    END;