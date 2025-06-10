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

            CREATE NONCLUSTERED INDEX Ix_tmp_earningsId_Tcearning_Id
                ON #tmp_earningsId (Tcearning_Id);


            INSERT INTO #tmp_earningsId
                (
                    Tcearning_Id,
                    Line_Type
                )
                        SELECT
                                tcd.Timecard_Day_Id,
                                'D' AS Line_Type                        
                        FROM
                                CapsPay.Pr_Invoice         inv
                            INNER JOIN
                                CapsPay.Pr_Invoice_Group   invg
                                    ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND invg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Ps_Pay_Sheet       ps
                                    ON ps.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND ps.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Tc_Timecard_Header tch
                                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Tc_Timecard_Day  tcd
                                    ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                                       AND tcd.Is_Deleted = 0
                        WHERE
                                tch.Is_Deleted = 0
                                AND invg.Eor_Id = @P_Eor_Id
                                AND inv.Invoice_Num = @P_Invoice_Number_From;

            INSERT INTO #tmp_earningsId
                (
                    Tcearning_Id,
                    Line_Type
                )
                        SELECT
                                tcg.Timecard_Gross_Id,
                                'G' AS Line_Type                       
                        FROM
                                CapsPay.Pr_Invoice           inv
                            INNER JOIN
                                CapsPay.Pr_Invoice_Group     invg
                                    ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND invg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Ps_Pay_Sheet         ps
                                    ON ps.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND ps.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Tc_Timecard_Header   tch
                                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Tc_Timecard_Day    tcd
                                    ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                                       AND tcd.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.vw_Tc_Timecard_Gross tcg
                                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                       AND tcg.Is_Deleted = 0
                        WHERE
                                tch.Is_Deleted = 0
                                AND invg.Eor_Id = @P_Eor_Id
                                AND inv.Invoice_Num = @P_Invoice_Number_From;


            INSERT INTO #tmp_earningsId
                (
                    Tcearning_Id,
                    Line_Type
                )
                        SELECT
                                tce.Timecard_Expense_Id,
                                'E' AS Line_Type                        
                        FROM
                                CapsPay.Pr_Invoice         inv
                            INNER JOIN
                                CapsPay.Pr_Invoice_Group   invg
                                    ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND invg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Ps_Pay_Sheet       ps
                                    ON ps.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND ps.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Tc_Timecard_Header tch
                                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Tc_Timecard_Day  tcd
                                    ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                                       AND tcd.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Tc_Expense         tce
                                    ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                                       AND tce.Is_Deleted = 0
                        WHERE
                                tch.Is_Deleted = 0
                                AND invg.Eor_Id = @P_Eor_Id
                                AND inv.Invoice_Num = @P_Invoice_Number_From;

            INSERT INTO #tmp_earningsId
                (
                    Tcearning_Id,
                    Line_Type
                )
                        SELECT
                                tco.Timecard_Other_Pay_Id,
                                'O' AS Line_Type
                        FROM
                                CapsPay.Pr_Invoice         inv
                            INNER JOIN
                                CapsPay.Pr_Invoice_Group   invg
                                    ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND invg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Ps_Pay_Sheet       ps
                                    ON ps.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND ps.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Tc_Timecard_Header tch
                                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Tc_Timecard_Day  tcd
                                    ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                                       AND tcd.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Tc_Other_Pay       tco
                                    ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                                       AND tco.Is_Deleted = 0
                        WHERE
                                tch.Is_Deleted = 0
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
                                tcg.Timecard_Gross_Id                        AS Pay_card_gross_id,
                                tch.Timecard_Header_Id                       AS Pay_card_id,
                                ISNULL(tcha.Is_Negative_Adjustment, 0)       AS Is_negative_adjustment,
                                pb.Batch_Id,
                                inv.Invoice_Id,
                                pb.Batch_Type,
                                inv.Invoice_Num,
                                invg.Pay_Date                                AS Invoice_date,
                                invg.Invoice_Group_Id,
                                tch.Timecard_Header_Id,
                                tcg.Timecard_Day_Id,
                                ps.Pay_Sheet_Id,
                                ps.Pay_Date                                  AS Pay_sheet_pay_date,
                                tcg.Tk1_Val,
                                tcg.Tk2_Val,
                                tcg.Tk3_Val,
                                tcg.Tk4_Val,
                                tcg.Tk5_Val,
                                tcg.Tk6_Val,
                                tcg.Tk7_Val,
                                tcg.Tk8_Val,
                                tcg.Tk9_Val,
                                tcg.Tk10_Val,
                                tcg.G_Mult                                   AS Multiplier,
                                tcg.G_Calc_Pay_Rate                          AS Calc_rate,
                                tcg.Hourly_Scale_Rate,
                                tcg.G_Hours                                  AS Pay_units,
                                tcg.G_Gross                                  AS Pay_amount,
                                (CASE
                                     WHEN pt.Is_Regular_Pay = 1
                                          AND ISNULL(pt.Is_Vacation, 0) <> 1
                                          AND ISNULL(pt.Is_Holiday, 0) <> 1
                                         THEN
                                         G_Hours
                                     ELSE
                                         0
                                 END
                                )                                            AS Regular_hours,
                                (CASE
                                     WHEN pt.Is_Regular_Pay = 1
                                          AND ISNULL(pt.Is_Vacation, 0) <> 1
                                          AND ISNULL(pt.Is_Holiday, 0) <> 1
                                         THEN
                                         tcg.G_Gross
                                     ELSE
                                         0
                                 END
                                )                                            AS Regular_earnings,
                                (CASE
                                     WHEN pt.Is_Overtime_Pay = 1
                                          AND ISNULL(pt.Is_Vacation, 0) <> 1
                                          AND ISNULL(pt.Is_Holiday, 0) <> 1
                                         THEN
                                         G_Hours
                                     ELSE
                                         0
                                 END
                                )                                            AS Overtime_hours,
                                (CASE
                                     WHEN pt.Is_Overtime_Pay = 1
                                          AND ISNULL(pt.Is_Vacation, 0) <> 1
                                          AND ISNULL(pt.Is_Holiday, 0) <> 1
                                         THEN
                                         tcg.G_Gross
                                     ELSE
                                         0
                                 END
                                )                                            AS Overtime_earnings,
                                (CASE
                                     WHEN pt.Is_Vacation = 1
                                         THEN
                                         G_Hours
                                     ELSE
                                         0
                                 END
                                )                                            AS Vacation_hours,
                                (CASE
                                     WHEN pt.Is_Vacation = 1
                                         THEN
                                         tcg.G_Gross
                                     ELSE
                                         0
                                 END
                                )                                            AS Vacation_earnings,
                                (CASE
                                     WHEN pt.Is_Holiday = 1
                                         THEN
                                         G_Hours
                                     ELSE
                                         0
                                 END
                                )                                            AS Holiday_hours,
                                (CASE
                                     WHEN pt.Is_Holiday = 1
                                         THEN
                                         tcg.G_Gross
                                     ELSE
                                         0
                                 END
                                )                                            AS Holiday_earnings,
                                tcg.G_Pension_Hours                          AS Pension_hours,
                                invg.Pay_Date                                AS Invoice_group_pay_date,
                                tcg.Work_Start_Date,
                                tcg.Work_End_Date,
                                tcg.Work_State,
                                tcg.Schedule_Occupation_Id,
                                schOcc.Occ_Code,
                                schOcc.Description                           AS Occ_description,
                                tcg.Pay_Type_Id,
                                pt.Pay_Type,
                                pt.Description                               AS Pay_type_description,
                                pt.Scale                                     AS Pay_type_scale,
                                pt.Is_Taxable                                AS Pay_type_is_taxable,
                                pt.Is_Fringeable                             AS Pay_type_is_fringeable,
                                pt.Is_Regular_Pay                            AS Pay_type_is_regular_pay,
                                pt.Is_Overtime_Pay                           AS Pay_type_is_overtime_pay,
                                pt.Is_Vacation                               AS Pay_type_is_vacation,
                                pt.Is_Holiday                                AS Pay_type_is_holiday,
                                pt.Is_Expense                                AS Pay_type_is_expense,
                                pt.Is_Other_Pay                              AS pay_type_is_session,
                                tcg.Union_Local_Id,
                                unLoc.Union_Id,
                                unLoc.Description                            AS Union_description,
                                tcg.Contract_Id,
                                con.Contract_Name,
                                con.Description                              AS Contract_description,
                                con.Contract_Type_Id,
                                tch.Project_Employee_Id,
                                tch.Eor_Employee_Id,
                                emp_mstr.Last_Name                           AS Eor_employee_last_name,
                                emp_mstr.First_Name                          AS Eor_employee_first_name,
                                emp_mstr.Middle_Initial                      AS Eor_employee_middle_initial,
                                emp_mstr.SSN                                 AS Eor_employee_ssn,
                                empCorp.Corp_Name                            AS Eor_loan_out_corp_name,
                                empCorp.Fed_Id                               AS Eor_loan_out_corp_fed_id,
                                clEmp.Am_Employee_Num                        AS Am_employee_num,
                                clEmp.Is_Corp_Ind                            AS Pay_card_is_corp,
                                invg.Eor_Id,
                                eor.Corp_Code                                AS Eor_corp_code,
                                eor.Corp_Name                                AS Eor_corp_name,
                                invg.Office_Id,
                                invg.Office_Id,
                                ofc.Process_Center_Name                      AS Office_process_center_name,
                                ofc.Addr_Line_1                              AS Office_addr_line_1,
                                ofc.Addr_Line_2                              AS Office_addr_line_2,
                                ofc.Addr_City                                AS Office_addr_city,
                                ofc.Addr_State                               AS Office_addr_state,
                                ofc.Addr_Zip                                 AS Office_addr_zip,
                                ofc.Addr_Country                             AS Office_addr_country,
                                ofc.Phone                                    AS Office_phone,
                                invg.Client_Id                               AS Idclient,
                                cc.Client_Name,
                                COALESCE(cp.Cost_Group_Id, cc.Cost_Group_Id) AS Idcost_group,
                                invg.Project_Id                              AS Idproject,
                                cp.Proj_Name,
                                cp.Job_Number,
                                cpjn.Client_Prod_Job_Num_Id                  AS Idclient_prod_job_num,
                                cpjn.Prod_Job_Num                            AS Client_prod_job_num,
                                cpjn.Description                             AS Client_prod_job_description,
                                signtry.Signatory_Id,
                                signtry.Signatory_Number,
                                signtry.Signatory_Name,
                                pt.Is_Fringeable,
                                invg.Is_Checks_Printed,
                                invg.Is_Sent_To_Accounting,
                                invg.Finalized_Date
                        FROM
                                #tmp_earningsId                       t
                            INNER JOIN
                                [CapsPay].Tc_Timecard_Day             tcd
                                    ON tcd.Timecard_Day_Id = t.Tcearning_Id
                                       AND tcd.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Tc_Timecard_Header          tch
                                    ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.vw_Tc_Timecard_Gross          tcg
                                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                       AND tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                                       AND tcg.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Ps_Pay_Sheet                ps
                                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                       AND ps.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pa_Batch                    pb
                                    ON tch.Batch_Id = pb.Batch_Id
                                       AND tch.Is_Deleted = 0
                                       AND pb.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Project                  cp
                                    ON pb.Project_Id = cp.Project_Id
                                       AND cp.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Client                   cc
                                    ON cp.Client_Id = cc.Client_Id
                                       AND cc.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice                  inv
                                    ON pb.Invoice_Id = inv.Invoice_Id
                                       AND inv.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice_Group            invg
                                    ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND invg.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Pay_Type                 pt
                                    ON tcg.Pay_Type_Id = pt.Pay_Type_Id
                                       AND pt.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Aa_Eor                      eor
                                    ON invg.Eor_Id = eor.Eor_Id
                                       AND eor.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Ax_Union_Local              unLoc
                                    ON unLoc.Union_Local_Id = tcg.Union_Local_Id
                                       AND unLoc.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Hg_Contract                 con
                                    ON con.Contract_Id = tcg.Contract_Id
                                       AND con.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Ax_Office                   ofc
                                    ON ofc.Office_Id = COALESCE(invg.Invoice_Office_Id, pb.Invoice_Office_Id)
                            LEFT JOIN
                                [CapsPay].Hg_Schedule_Occupation      schOcc
                                    ON schOcc.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id
                                       AND schOcc.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Cl_Client_Prod_Job_Num      cpjn
                                    ON cpjn.Client_Prod_Job_Num_Id = IIF(ISNULL(tcg.Client_Prod_Job_Num_Id, 0) <> 0,
                                                                         tcg.Client_Prod_Job_Num_Id,
                                                                         IIF(ISNULL(pb.Client_Prod_Job_Num_Id, 0) <> 0,
                                                                             pb.Client_Prod_Job_Num_Id,
                                                                             IIF(
                                                                             ISNULL(cp.Client_Prod_Job_Num_Id, 0) <> 0,
                                                                                 cp.Client_Prod_Job_Num_Id,
                                                                                 NULL)))
                                       AND cpjn.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Aa_Signatory                signtry
                                    ON signtry.Signatory_Number = cp.Signatory_Number
                                       AND signtry.Eor_Id = invg.Eor_Id
                                       AND signtry.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Employee             emp
                                    ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                                       AND emp.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Employee_Master      emp_mstr
                                    ON emp.Eor_Employee_Master_Id = emp_mstr.Eor_Employee_Master_Id
                                       AND emp_mstr.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Loan_Out_Corp        empCorp
                                    ON empCorp.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
                                       AND empCorp.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Em_Project_Employee         prjEmp
                                    ON prjEmp.Project_Employee_Id = tcg.Project_Employee_Id
                                       AND prjEmp.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Em_Employee                 clEmp
                                    ON clEmp.Employee_Id = prjEmp.Employee_Id
                                       AND clEmp.Is_Deleted = 0
                            LEFT JOIN
                                CapsPay.Tc_Timecard_Header_Adjustment tcha
                                    ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                       AND tcha.Is_Deleted = 0
                        WHERE
                                t.Line_Type = 'D'
                        UNION ALL
                        SELECT
                                tcg.Timecard_Gross_Id                        AS Pay_card_gross_id,
                                tch.Timecard_Header_Id                       AS Pay_card_id,
                                0                                            AS Is_negative_adjustment,
                                pb.Batch_Id,
                                inv.Invoice_Id,
                                pb.Batch_Type,
                                inv.Invoice_Num,
                                invg.Pay_Date                                AS Invoice_date,
                                invg.Invoice_Group_Id,
                                tch.Timecard_Header_Id,
                                tcg.Timecard_Day_Id,
                                ps.Pay_Sheet_Id,
                                ps.Pay_Date                                  AS Pay_sheet_pay_date,
                                tcg.Tk1_Val,
                                tcg.Tk2_Val,
                                tcg.Tk3_Val,
                                tcg.Tk4_Val,
                                tcg.Tk5_Val,
                                tcg.Tk6_Val,
                                tcg.Tk7_Val,
                                tcg.Tk8_Val,
                                tcg.Tk9_Val,
                                tcg.Tk10_Val,
                                tcg.G_Mult                                   AS Multiplier,
                                tcg.G_Calc_Pay_Rate                          AS Calc_rate,
                                tcg.Hourly_Scale_Rate,
                                tcg.G_Hours                                  AS Pay_units,
                                tcg.G_Gross                                  AS Pay_amount,
                                (CASE
                                     WHEN pt.Is_Regular_Pay = 1
                                          AND ISNULL(pt.Is_Vacation, 0) <> 1
                                          AND ISNULL(pt.Is_Holiday, 0) <> 1
                                         THEN
                                         G_Hours
                                     ELSE
                                         0
                                 END
                                )                                            AS Regular_hours,
                                (CASE
                                     WHEN pt.Is_Regular_Pay = 1
                                          AND ISNULL(pt.Is_Vacation, 0) <> 1
                                          AND ISNULL(pt.Is_Holiday, 0) <> 1
                                         THEN
                                         tcg.G_Gross
                                     ELSE
                                         0
                                 END
                                )                                            AS Regular_earnings,
                                (CASE
                                     WHEN pt.Is_Overtime_Pay = 1
                                          AND ISNULL(pt.Is_Vacation, 0) <> 1
                                          AND ISNULL(pt.Is_Holiday, 0) <> 1
                                         THEN
                                         G_Hours
                                     ELSE
                                         0
                                 END
                                )                                            AS Overtime_hours,
                                (CASE
                                     WHEN pt.Is_Overtime_Pay = 1
                                          AND ISNULL(pt.Is_Vacation, 0) <> 1
                                          AND ISNULL(pt.Is_Holiday, 0) <> 1
                                         THEN
                                         tcg.G_Gross
                                     ELSE
                                         0
                                 END
                                )                                            AS Overtime_earnings,
                                (CASE
                                     WHEN pt.Is_Vacation = 1
                                         THEN
                                         G_Hours
                                     ELSE
                                         0
                                 END
                                )                                            AS Vacation_hours,
                                (CASE
                                     WHEN pt.Is_Vacation = 1
                                         THEN
                                         tcg.G_Gross
                                     ELSE
                                         0
                                 END
                                )                                            AS Vacation_earnings,
                                (CASE
                                     WHEN pt.Is_Holiday = 1
                                         THEN
                                         G_Hours
                                     ELSE
                                         0
                                 END
                                )                                            AS Holiday_hours,
                                (CASE
                                     WHEN pt.Is_Holiday = 1
                                         THEN
                                         tcg.G_Gross
                                     ELSE
                                         0
                                 END
                                )                                            AS Holiday_earnings,
                                tcg.G_Pension_Hours                          AS Pension_hours,
                                invg.Pay_Date                                AS Invoice_group_pay_date,
                                tcg.Work_Start_Date,
                                tcg.Work_End_Date,
                                tcg.Work_State,
                                tcg.Schedule_Occupation_Id,
                                schOcc.Occ_Code,
                                schOcc.Description                           AS Occ_description,
                                tcg.Pay_Type_Id,
                                pt.Pay_Type,
                                pt.Description                               AS Pay_type_description,
                                pt.Scale                                     AS Pay_type_scale,
                                pt.Is_Taxable                                AS Pay_type_is_taxable,
                                pt.Is_Fringeable                             AS Pay_type_is_fringeable,
                                pt.Is_Regular_Pay                            AS Pay_type_is_regular_pay,
                                pt.Is_Overtime_Pay                           AS Pay_type_is_overtime_pay,
                                pt.Is_Vacation                               AS Pay_type_is_vacation,
                                pt.Is_Holiday                                AS Pay_type_is_holiday,
                                pt.Is_Expense                                AS Pay_type_is_expense,
                                0                                            AS Pay_type_is_session,
                                tcg.Union_Local_Id,
                                unLoc.Union_Id,
                                unLoc.Description                            AS Union_description,
                                tcg.Contract_Id,
                                con.Contract_Name,
                                con.Description                              AS Contract_description,
                                con.Contract_Type_Id,
                                tch.Project_Employee_Id,
                                tch.Eor_Employee_Id,
                                emp_mstr.Last_Name                           AS Eor_employee_last_name,
                                emp_mstr.First_Name                          AS Eor_employee_first_name,
                                emp_mstr.Middle_Initial                      AS Eor_employee_middle_initial,
                                emp_mstr.SSN                                 AS Eor_employee_ssn,
                                empCorp.Corp_Name                            AS Eor_loan_out_corp_name,
                                empCorp.Fed_Id                               AS Eor_loan_out_corp_fed_id,
                                clEmp.Am_Employee_Num                        AS Am_employee_num,
                                clEmp.Is_Corp_Ind                            AS Pay_card_is_corp,
                                invg.Eor_Id,
                                eor.Corp_Code                                AS Eor_corp_code,
                                eor.Corp_Name                                AS Eor_corp_name,
                                invg.Office_Id,
                                invg.Office_Id,
                                ofc.Process_Center_Name                      AS Office_process_center_name,
                                ofc.Addr_Line_1                              AS Office_addr_line_1,
                                ofc.Addr_Line_2                              AS Office_addr_line_2,
                                ofc.Addr_City                                AS Office_addr_city,
                                ofc.Addr_State                               AS Office_addr_state,
                                ofc.Addr_Zip                                 AS Office_addr_zip,
                                ofc.Addr_Country                             AS Office_addr_country,
                                ofc.Phone                                    AS Office_phone,
                                invg.Client_Id                               AS Idclient,
                                cc.Client_Name,
                                COALESCE(cp.Cost_Group_Id, cc.Cost_Group_Id) AS Idcost_group,
                                invg.Project_Id                              AS Idproject,
                                cp.Proj_Name,
                                cp.Job_Number,
                                cpjn.Client_Prod_Job_Num_Id                  AS Idclient_prod_job_num,
                                cpjn.Prod_Job_Num                            AS Client_prod_job_num,
                                cpjn.Description                             AS Client_prod_job_description,
                                signtry.Signatory_Id,
                                signtry.Signatory_Number,
                                signtry.Signatory_Name,
                                pt.Is_Fringeable,
                                invg.Is_Checks_Printed,
                                invg.Is_Sent_To_Accounting,
                                invg.Finalized_Date
                        FROM
                                #tmp_earningsId                  t
                            INNER JOIN
                                CapsPay.vw_Tc_Timecard_Gross     tcg
                                    ON tcg.Timecard_Gross_Id = t.Tcearning_Id
                                       AND tcg.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Tc_Timecard_Header     tch
                                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Ps_Pay_Sheet           ps
                                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                       AND ps.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pa_Batch               pb
                                    ON tch.Batch_Id = pb.Batch_Id
                                       AND tch.Is_Deleted = 0
                                       AND pb.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Project             cp
                                    ON pb.Project_Id = cp.Project_Id
                                       AND cp.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Client              cc
                                    ON cp.Client_Id = cc.Client_Id
                                       AND cc.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice             inv
                                    ON pb.Invoice_Id = inv.Invoice_Id
                                       AND inv.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice_Group       invg
                                    ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND invg.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Pay_Type            pt
                                    ON tcg.Pay_Type_Id = pt.Pay_Type_Id
                                       AND pt.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Aa_Eor                 eor
                                    ON invg.Eor_Id = eor.Eor_Id
                                       AND eor.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Ax_Union_Local         unLoc
                                    ON unLoc.Union_Local_Id = tcg.Union_Local_Id
                                       AND unLoc.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Hg_Contract            con
                                    ON con.Contract_Id = tcg.Contract_Id
                                       AND con.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Ax_Office              ofc
                                    ON ofc.Office_Id = COALESCE(invg.Invoice_Office_Id, pb.Invoice_Office_Id)
                                       AND ofc.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Hg_Schedule_Occupation schOcc
                                    ON schOcc.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id
                                       AND schOcc.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Cl_Client_Prod_Job_Num cpjn
                                    ON cpjn.Client_Prod_Job_Num_Id = IIF(ISNULL(tcg.Client_Prod_Job_Num_Id, 0) <> 0,
                                                                         tcg.Client_Prod_Job_Num_Id,
                                                                         IIF(ISNULL(pb.Client_Prod_Job_Num_Id, 0) <> 0,
                                                                             pb.Client_Prod_Job_Num_Id,
                                                                             IIF(
                                                                             ISNULL(cp.Client_Prod_Job_Num_Id, 0) <> 0,
                                                                                 cp.Client_Prod_Job_Num_Id,
                                                                                 NULL)))
                                       AND cpjn.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Aa_Signatory           signtry
                                    ON signtry.Signatory_Number = cp.Signatory_Number
                                       AND signtry.Eor_Id = invg.Eor_Id
                                       AND signtry.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Employee        emp
                                    ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                                       AND emp.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Employee_Master emp_mstr
                                    ON emp.Eor_Employee_Master_Id = emp_mstr.Eor_Employee_Master_Id
                                       AND emp_mstr.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Loan_Out_Corp   empCorp
                                    ON empCorp.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
                                       AND empCorp.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Em_Project_Employee    prjEmp
                                    ON prjEmp.Project_Employee_Id = tcg.Project_Employee_Id
                                       AND prjEmp.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Em_Employee            clEmp
                                    ON clEmp.Employee_Id = prjEmp.Employee_Id
                                       AND clEmp.Is_Deleted = 0
                        WHERE
                                tcg.Timecard_Day_Id IS NULL
                                AND t.Line_Type = 'G'
                        UNION ALL
                        SELECT
                                NULL                                                                                    AS Pay_card_gross_id,
                                tch.Timecard_Header_Id                                                                  AS Pay_card_id,
                                0                                                                                       AS Is_negative_adjustment,
                                pb.Batch_Id,
                                inv.Invoice_Id,
                                pb.Batch_Type,
                                inv.Invoice_Num,
                                invg.Pay_Date                                                                           AS Invoice_date,
                                invg.Invoice_Group_Id,
                                tch.Timecard_Header_Id,
                                NULL                                                                                    Timecard_day_id,
                                ps.Pay_Sheet_Id,
                                ps.Pay_Date                                                                             AS Pay_sheet_pay_date,
                                tce.Tk1_Val,
                                tce.Tk2_Val,
                                tce.Tk3_Val,
                                tce.Tk4_Val,
                                tce.Tk5_Val,
                                tce.Tk6_Val,
                                tce.Tk7_Val,
                                tce.Tk8_Val,
                                tce.Tk9_Val,
                                tce.Tk10_Val,
                                100                                                                                     AS Multiplier,
                                tce.Expense_Rate                                                                        AS Calc_rate,
                                0                                                                                       AS Hourly_scale_rate,
                                tce.Expense_Quantity                                                                    AS Pay_units,
                                tce.Expense_Amount                                                                      AS Pay_amount,
                                (CASE
                                     WHEN pt.Is_Regular_Pay = 1
                                          AND ISNULL(pt.Is_Vacation, 0) <> 1
                                          AND ISNULL(pt.Is_Holiday, 0) <> 1
                                         THEN
                                         tce.Expense_Quantity
                                     ELSE
                                         0
                                 END
                                )                                                                                       AS Regular_hours,
                                (CASE
                                     WHEN pt.Is_Regular_Pay = 1
                                          AND ISNULL(pt.Is_Vacation, 0) <> 1
                                          AND ISNULL(pt.Is_Holiday, 0) <> 1
                                         THEN
                                         tce.Expense_Amount
                                     ELSE
                                         0
                                 END
                                )                                                                                       AS Regular_earnings,
                                (CASE
                                     WHEN pt.Is_Overtime_Pay = 1
                                          AND ISNULL(pt.Is_Vacation, 0) <> 1
                                          AND ISNULL(pt.Is_Holiday, 0) <> 1
                                         THEN
                                         tce.Expense_Quantity
                                     ELSE
                                         0
                                 END
                                )                                                                                       AS Overtime_hours,
                                (CASE
                                     WHEN pt.Is_Overtime_Pay = 1
                                          AND ISNULL(pt.Is_Vacation, 0) <> 1
                                          AND ISNULL(pt.Is_Holiday, 0) <> 1
                                         THEN
                                         tce.Expense_Amount
                                     ELSE
                                         0
                                 END
                                )                                                                                       AS Overtime_earnings,
                                (CASE
                                     WHEN pt.Is_Vacation = 1
                                         THEN
                                         tce.Expense_Quantity
                                     ELSE
                                         0
                                 END
                                )                                                                                       AS Vacation_hours,
                                (CASE
                                     WHEN pt.Is_Vacation = 1
                                         THEN
                                         tce.Expense_Amount
                                     ELSE
                                         0
                                 END
                                )                                                                                       AS Vacation_earnings,
                                (CASE
                                     WHEN pt.Is_Holiday = 1
                                         THEN
                                         tce.Expense_Quantity
                                     ELSE
                                         0
                                 END
                                )                                                                                       AS Holiday_hours,
                                (CASE
                                     WHEN pt.Is_Holiday = 1
                                         THEN
                                         tce.Expense_Amount
                                     ELSE
                                         0
                                 END
                                )                                                                                       AS Holiday_earnings,
                                IIF(tce.Is_Fringeable = 1, IIF(tce.Expense_Quantity = 0, 1.0, tce.Expense_Quantity), 0) AS Pension_hours,
                                invg.Pay_Date                                                                           AS Invoice_group_pay_date,
                                tce.Expense_Date                                                                        AS Work_start_date,
                                tce.Expense_Date                                                                        AS Work_end_date,
                                loc.Loc_State                                                                           AS Work_state,
                                occ.Schedule_Occupation_Id,
                                sched_occ.Occ_Code,
                                sched_occ.Description                                                                   AS Occ_description,
                                tce.Pay_Type_Id,
                                pt.Pay_Type,
                                pt.Description                                                                          AS Pay_type_description,
                                pt.Scale                                                                                AS Pay_type_scale,
                                pt.Is_Taxable                                                                           AS Pay_type_is_taxable,
                                pt.Is_Fringeable                                                                        AS Pay_type_is_fringeable,
                                pt.Is_Regular_Pay                                                                       AS Pay_type_is_regular_pay,
                                pt.Is_Overtime_Pay                                                                      AS Pay_type_is_overtime_pay,
                                pt.Is_Vacation                                                                          AS Pay_type_is_vacation,
                                pt.Is_Holiday                                                                           AS Pay_type_is_holiday,
                                pt.Is_Expense                                                                           AS Pay_type_is_expense,
                                0                                                                                       AS Pay_type_is_session,
                                tch.Union_Local_Id,
                                un.Union_Id,
                                un.Description                                                                          AS Union_description,
                                tch.Contract_Id,
                                cont.Contract_Name,
                                cont.Description                                                                        AS Contract_description,
                                cont.Contract_Type_Id,
                                tch.Project_Employee_Id,
                                tch.Eor_Employee_Id,
                                emp_m.Last_Name                                                                         AS Eor_employee_last_name,
                                emp_m.First_Name                                                                        AS Eor_employee_first_name,
                                emp_m.Middle_Initial                                                                    AS Eor_employee_middle_initial,
                                emp_m.SSN                                                                               AS Eor_employee_ssn,
                                eor_loc.Corp_Name                                                                       AS Eor_loan_out_corp_name,
                                eor_loc.Fed_Id                                                                          AS Eor_loan_out_corp_fed_id,
                                cl_emp.Am_Employee_Num                                                                  AS Am_employee_num,
                                cl_emp.Is_Corp_Ind                                                                      AS Pay_card_is_corp,
                                invg.Eor_Id,
                                eor.Corp_Code                                                                           AS Eor_corp_code,
                                eor.Corp_Name                                                                           AS Eor_corp_name,
                                invg.Office_Id,
                                invg.Office_Id,
                                ofc.Process_Center_Name                                                                 AS Office_process_center_name,
                                ofc.Addr_Line_1                                                                         AS Office_addr_line_1,
                                ofc.Addr_Line_2                                                                         AS Office_addr_line_2,
                                ofc.Addr_City                                                                           AS Office_addr_city,
                                ofc.Addr_State                                                                          AS Office_addr_state,
                                ofc.Addr_Zip                                                                            AS Office_addr_zip,
                                ofc.Addr_Country                                                                        AS Office_addr_country,
                                ofc.Phone                                                                               AS Office_phone,
                                invg.Client_Id                                                                          AS Idclient,
                                cl.Client_Name,
                                COALESCE(proj.Cost_Group_Id, cl.Cost_Group_Id)                                          AS Idcost_group,
                                invg.Project_Id                                                                         AS Idproject,
                                proj.Proj_Name,
                                proj.Job_Number,
                                cpjn.Client_Prod_Job_Num_Id                                                             AS Idclient_prod_job_num,
                                cpjn.Prod_Job_Num                                                                       AS Client_prod_job_num,
                                cpjn.Description                                                                        AS Client_prod_job_description,
                                signatory.Signatory_Id,
                                signatory.Signatory_Number,
                                signatory.Signatory_Name,
                                pt.Is_Fringeable,
                                invg.Is_Checks_Printed,
                                invg.Is_Sent_To_Accounting,
                                invg.Finalized_Date
                        FROM
                                #tmp_earningsId                  t
                            INNER JOIN
                                CapsPay.Tc_Expense               tce
                                    ON tce.Timecard_Expense_Id = t.Tcearning_Id
                                       AND tce.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Tc_Timecard_Header     tch
                                    ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Ps_Pay_Sheet           ps
                                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                       AND ps.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pa_Batch               pb
                                    ON tch.Batch_Id = pb.Batch_Id
                                       AND pb.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Project             proj
                                    ON pb.Project_Id = proj.Project_Id
                                       AND proj.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Client              cl
                                    ON proj.Client_Id = cl.Client_Id
                                       AND cl.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice             inv
                                    ON pb.Invoice_Id = inv.Invoice_Id
                                       AND inv.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice_Group       invg
                                    ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND invg.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Pay_Type            pt
                                    ON tce.Pay_Type_Id = pt.Pay_Type_Id
                                       AND pt.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Aa_Eor                 eor
                                    ON invg.Eor_Id = eor.Eor_Id
                                       AND eor.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Ax_Union_Local         un
                                    ON un.Union_Local_Id = tch.Union_Local_Id
                                       AND un.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Hg_Contract            cont
                                    ON cont.Contract_Id = tch.Contract_Id
                                       AND cont.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Ax_Office              ofc
                                    ON ofc.Office_Id = COALESCE(invg.Invoice_Office_Id, pb.Invoice_Office_Id)
                                       AND ofc.Is_Deleted = 0
                            LEFT JOIN
                                CapsPay.Em_Occupation            occ
                                    ON occ.Occupation_Id = tch.Occupation_Id
                                       AND occ.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Hg_Schedule_Occupation sched_occ
                                    ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                                       AND sched_occ.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Cl_Client_Prod_Job_Num cpjn
                                    ON cpjn.Client_Prod_Job_Num_Id = IIF(ISNULL(tce.Client_Prod_Job_Num_Id, 0) <> 0,
                                                                         tce.Client_Prod_Job_Num_Id,
                                                                         IIF(ISNULL(pb.Client_Prod_Job_Num_Id, 0) <> 0,
                                                                             pb.Client_Prod_Job_Num_Id,
                                                                             IIF(
                                                                             ISNULL(proj.Client_Prod_Job_Num_Id, 0) <> 0,
                                                                                 proj.Client_Prod_Job_Num_Id,
                                                                                 NULL)))
                                       AND cpjn.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Aa_Signatory           signatory
                                    ON signatory.Signatory_Number = proj.Signatory_Number
                                       AND signatory.Eor_Id = invg.Eor_Id
                                       AND signatory.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Employee        emp
                                    ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                                       AND emp.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Employee_Master emp_m
                                    ON emp.Eor_Employee_Master_Id = emp_m.Eor_Employee_Master_Id
                                       AND emp_m.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Loan_Out_Corp   eor_loc
                                    ON eor_loc.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
                                       AND eor_loc.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Em_Project_Employee    proj_emp
                                    ON proj_emp.Project_Employee_Id = tch.Project_Employee_Id
                                       AND proj_emp.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Em_Employee            cl_emp
                                    ON cl_emp.Employee_Id = proj_emp.Employee_Id
                                       AND cl_emp.Is_Deleted = 0
                            LEFT JOIN
                                CapsPay.Su_Location              loc
                                    ON loc.Location_Id = ISNULL(tce.Location_Id, tch.Location_Id)
                                       AND loc.Is_Deleted = 0
                        WHERE
                                t.Line_Type = 'E'
                        UNION ALL
                        SELECT
                                NULL                                                                                        AS Pay_card_gross_id,
                                tch.Timecard_Header_Id                                                                      AS Pay_card_id,
                                0                                                                                           AS Is_negative_adjustment,
                                pb.Batch_Id,
                                inv.Invoice_Id,
                                pb.Batch_Type,
                                inv.Invoice_Num,
                                invg.Pay_Date                                                                               AS Invoice_date,
                                invg.Invoice_Group_Id,
                                tch.Timecard_Header_Id,
                                NULL                                                                                        Timecard_day_id,
                                ps.Pay_Sheet_Id,
                                ps.Pay_Date                                                                                 AS Pay_sheet_pay_date,
                                tco.Tk1_Val,
                                tco.Tk2_Val,
                                tco.Tk3_Val,
                                tco.Tk4_Val,
                                tco.Tk5_Val,
                                tco.Tk6_Val,
                                tco.Tk7_Val,
                                tco.Tk8_Val,
                                tco.Tk9_Val,
                                tco.Tk10_Val,
                                100                                                                                         AS Multiplier,
                                tco.Other_Pay_Rate                                                                          AS Calc_rate,
                                0                                                                                           AS Hourly_scale_rate,
                                tco.Other_Pay_Quantity                                                                      AS Pay_units,
                                tco.Other_Pay_Total_Gross                                                                   AS Pay_amount,
                                (CASE
                                     WHEN pt.Is_Regular_Pay = 1
                                          AND ISNULL(pt.Is_Vacation, 0) <> 1
                                          AND ISNULL(pt.Is_Holiday, 0) <> 1
                                         THEN
                                         tco.Other_Pay_Quantity
                                     ELSE
                                         0
                                 END
                                )                                                                                           AS Regular_hours,
                                (CASE
                                     WHEN pt.Is_Regular_Pay = 1
                                          AND ISNULL(pt.Is_Vacation, 0) <> 1
                                          AND ISNULL(pt.Is_Holiday, 0) <> 1
                                         THEN
                                         tco.Other_Pay_Total_Gross
                                     ELSE
                                         0
                                 END
                                )                                                                                           AS Regular_earnings,
                                (CASE
                                     WHEN pt.Is_Overtime_Pay = 1
                                          AND ISNULL(pt.Is_Vacation, 0) <> 1
                                          AND ISNULL(pt.Is_Holiday, 0) <> 1
                                         THEN
                                         tco.Other_Pay_Quantity
                                     ELSE
                                         0
                                 END
                                )                                                                                           AS Overtime_hours,
                                (CASE
                                     WHEN pt.Is_Overtime_Pay = 1
                                          AND ISNULL(pt.Is_Vacation, 0) <> 1
                                          AND ISNULL(pt.Is_Holiday, 0) <> 1
                                         THEN
                                         tco.Other_Pay_Total_Gross
                                     ELSE
                                         0
                                 END
                                )                                                                                           AS Overtime_earnings,
                                (CASE
                                     WHEN pt.Is_Vacation = 1
                                         THEN
                                         tco.Other_Pay_Quantity
                                     ELSE
                                         0
                                 END
                                )                                                                                           AS Vacation_hours,
                                (CASE
                                     WHEN pt.Is_Vacation = 1
                                         THEN
                                         tco.Other_Pay_Total_Gross
                                     ELSE
                                         0
                                 END
                                )                                                                                           AS Vacation_earnings,
                                (CASE
                                     WHEN pt.Is_Holiday = 1
                                         THEN
                                         tco.Other_Pay_Quantity
                                     ELSE
                                         0
                                 END
                                )                                                                                           AS Holiday_hours,
                                (CASE
                                     WHEN pt.Is_Holiday = 1
                                         THEN
                                         tco.Other_Pay_Total_Gross
                                     ELSE
                                         0
                                 END
                                )                                                                                           AS Holiday_earnings,
                                IIF(tco.Is_Fringeable = 1, IIF(tco.Other_Pay_Quantity = 0, 1.0, tco.Other_Pay_Quantity), 0) AS Pension_hours,
                                invg.Pay_Date                                                                               AS Invoice_group_pay_date,
                                tco.Other_Pay_Date                                                                          AS Work_start_date,
                                tco.Other_Pay_Date                                                                          AS Work_end_date,
                                loc.Loc_State                                                                               AS Work_state,
                                occ.Schedule_Occupation_Id,
                                sched_occ.Occ_Code,
                                sched_occ.Description                                                                       AS Occ_description,
                                tco.Pay_Type_Id,
                                pt.Pay_Type,
                                pt.Description                                                                              AS Pay_type_description,
                                pt.Scale                                                                                    AS Pay_type_scale,
                                pt.Is_Taxable                                                                               AS Pay_type_is_taxable,
                                pt.Is_Fringeable                                                                            AS Pay_type_is_fringeable,
                                pt.Is_Regular_Pay                                                                           AS Pay_type_is_regular_pay,
                                pt.Is_Overtime_Pay                                                                          AS Pay_type_is_overtime_pay,
                                pt.Is_Vacation                                                                              AS Pay_type_is_vacation,
                                pt.Is_Holiday                                                                               AS Pay_type_is_holiday,
                                pt.Is_Expense                                                                               AS Pay_type_is_expense,
                                0                                                                                           AS Pay_type_is_session,
                                tch.Union_Local_Id,
                                un.Union_Id,
                                un.Description                                                                              AS Union_description,
                                tch.Contract_Id,
                                cont.Contract_Name,
                                cont.Description                                                                            AS Contract_description,
                                cont.Contract_Type_Id,
                                tch.Project_Employee_Id,
                                tch.Eor_Employee_Id,
                                emp_m.Last_Name                                                                             AS Eor_employee_last_name,
                                emp_m.First_Name                                                                            AS Eor_employee_first_name,
                                emp_m.Middle_Initial                                                                        AS Eor_employee_middle_initial,
                                emp_m.SSN                                                                                   AS Eor_employee_ssn,
                                eor_loc.Corp_Name                                                                           AS Eor_loan_out_corp_name,
                                eor_loc.Fed_Id                                                                              AS Eor_loan_out_corp_fed_id,
                                cl_emp.Am_Employee_Num                                                                      AS Am_employee_num,
                                cl_emp.Is_Corp_Ind                                                                          AS Pay_card_is_corp,
                                invg.Eor_Id,
                                eor.Corp_Code                                                                               AS Eor_corp_code,
                                eor.Corp_Name                                                                               AS Eor_corp_name,
                                invg.Office_Id,
                                invg.Office_Id,
                                ofc.Process_Center_Name                                                                     AS Office_process_center_name,
                                ofc.Addr_Line_1                                                                             AS Office_addr_line_1,
                                ofc.Addr_Line_2                                                                             AS Office_addr_line_2,
                                ofc.Addr_City                                                                               AS Office_addr_city,
                                ofc.Addr_State                                                                              AS Office_addr_state,
                                ofc.Addr_Zip                                                                                AS Office_addr_zip,
                                ofc.Addr_Country                                                                            AS Office_addr_country,
                                ofc.Phone                                                                                   AS Office_phone,
                                invg.Client_Id                                                                              AS Idclient,
                                cl.Client_Name,
                                COALESCE(proj.Cost_Group_Id, cl.Cost_Group_Id)                                              AS Idcost_group,
                                invg.Project_Id                                                                             AS Idproject,
                                proj.Proj_Name,
                                proj.Job_Number,
                                cpjn.Client_Prod_Job_Num_Id                                                                 AS Idclient_prod_job_num,
                                cpjn.Prod_Job_Num                                                                           AS Client_prod_job_num,
                                cpjn.Description                                                                            AS Client_prod_job_description,
                                signatory.Signatory_Id,
                                signatory.Signatory_Number,
                                signatory.Signatory_Name,
                                pt.Is_Fringeable,
                                invg.Is_Checks_Printed,
                                invg.Is_Sent_To_Accounting,
                                invg.Finalized_Date
                        FROM
                                #tmp_earningsId                  t
                            INNER JOIN
                                CapsPay.Tc_Other_Pay             tco
                                    ON tco.Timecard_Other_Pay_Id = t.Tcearning_Id
                                       AND tco.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Tc_Timecard_Header     tch
                                    ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Ps_Pay_Sheet           ps
                                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                       AND ps.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pa_Batch               pb
                                    ON tch.Batch_Id = pb.Batch_Id
                                       AND pb.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Project             proj
                                    ON pb.Project_Id = proj.Project_Id
                                       AND proj.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Cl_Client              cl
                                    ON proj.Client_Id = cl.Client_Id
                                       AND cl.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice             inv
                                    ON pb.Invoice_Id = inv.Invoice_Id
                                       AND inv.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Invoice_Group       invg
                                    ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND invg.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Pr_Pay_Type            pt
                                    ON tco.Pay_Type_Id = pt.Pay_Type_Id
                                       AND pt.Is_Deleted = 0
                            INNER JOIN
                                [CapsPay].Aa_Eor                 eor
                                    ON invg.Eor_Id = eor.Eor_Id
                                       AND eor.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Ax_Union_Local         un
                                    ON un.Union_Local_Id = tch.Union_Local_Id
                                       AND un.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Hg_Contract            cont
                                    ON cont.Contract_Id = tch.Contract_Id
                                       AND cont.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Ax_Office              ofc
                                    ON ofc.Office_Id = COALESCE(invg.Invoice_Office_Id, pb.Invoice_Office_Id)
                                       AND ofc.Is_Deleted = 0
                            LEFT JOIN
                                CapsPay.Em_Occupation            occ
                                    ON occ.Occupation_Id = tch.Occupation_Id
                                       AND occ.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Hg_Schedule_Occupation sched_occ
                                    ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                                       AND sched_occ.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Cl_Client_Prod_Job_Num cpjn
                                    ON cpjn.Client_Prod_Job_Num_Id = IIF(ISNULL(tch.Client_Prod_Job_Num_Id, 0) <> 0,
                                                                         tch.Client_Prod_Job_Num_Id,
                                                                         IIF(ISNULL(pb.Client_Prod_Job_Num_Id, 0) <> 0,
                                                                             pb.Client_Prod_Job_Num_Id,
                                                                             IIF(
                                                                             ISNULL(proj.Client_Prod_Job_Num_Id, 0) <> 0,
                                                                                 proj.Client_Prod_Job_Num_Id,
                                                                                 NULL)))
                                       AND cpjn.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Aa_Signatory           signatory
                                    ON signatory.Signatory_Number = proj.Signatory_Number
                                       AND signatory.Eor_Id = invg.Eor_Id
                                       AND signatory.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Employee        emp
                                    ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                                       AND emp.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Employee_Master emp_m
                                    ON emp.Eor_Employee_Master_Id = emp_m.Eor_Employee_Master_Id
                                       AND emp_m.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Eo_Eor_Loan_Out_Corp   eor_loc
                                    ON eor_loc.Eor_Loan_Out_Corp_Id = ps.Eor_Loan_Out_Corp_Id
                                       AND eor_loc.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Em_Project_Employee    proj_emp
                                    ON proj_emp.Project_Employee_Id = tch.Project_Employee_Id
                                       AND proj_emp.Is_Deleted = 0
                            LEFT JOIN
                                [CapsPay].Em_Employee            cl_emp
                                    ON cl_emp.Employee_Id = proj_emp.Employee_Id
                                       AND cl_emp.Is_Deleted = 0
                            LEFT JOIN
                                CapsPay.Su_Location              loc
                                    ON loc.Location_Id = tch.Location_Id
                                       AND loc.Is_Deleted = 0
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