SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;

GO
CREATE PROCEDURE [CapsPay].[rp_stt_billings_v3]
    @P_Eor_Id              TINYINT,
    @P_Invoice_Number_From INT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        BEGIN TRY

            DROP TABLE IF EXISTS #tmp_billingkeys;
            CREATE TABLE #tmp_billingkeys
                (
                    Tcbillingkey_id BIGINT,
                    Line_Type       VARCHAR(10)
                );

            CREATE NONCLUSTERED INDEX Ix_tmp_billingkeys_Tcbillingkey_id
                ON #tmp_billingkeys (Tcbillingkey_id);


            INSERT INTO #tmp_billingkeys
                (
                    Tcbillingkey_id,
                    Line_Type
                )
                        SELECT
                                btax.Timecard_Billing_Tax_Id,
                                'T' AS line_type
                        FROM
                                CapsPay.Pr_Invoice              inv
                            INNER JOIN
                                CapsPay.Pr_Invoice_Group        invg
                                    ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND invg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Ps_Pay_Sheet            ps
                                    ON ps.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND ps.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Tc_Timecard_Header      tch
                                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Tc_Timecard_Billing_Tax btax
                                    ON tch.Timecard_Header_Id = btax.Timecard_Header_Id
                                       AND btax.Is_Deleted = 0
                        WHERE
                                inv.Is_Deleted = 0
                                AND invg.Eor_Id = @P_Eor_Id
                                AND inv.Invoice_Num = @P_Invoice_Number_From;

            INSERT INTO #tmp_billingkeys
                (
                    Tcbillingkey_id,
                    Line_Type
                )
                        SELECT
                                btax.Timecard_Billing_Fee_Id,
                                btax.Line_Type
                        FROM
                                CapsPay.Pr_Invoice              inv
                            INNER JOIN
                                CapsPay.Pr_Invoice_Group        invg
                                    ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND invg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Ps_Pay_Sheet            ps
                                    ON ps.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND ps.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Tc_Timecard_Header      tch
                                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Tc_Timecard_Billing_Fee btax
                                    ON tch.Timecard_Header_Id = btax.Timecard_Header_Id
                                       AND btax.Is_Deleted = 0
                        WHERE
                                inv.Is_Deleted = 0
                                AND invg.Eor_Id = @P_Eor_Id
                                AND inv.Invoice_Num = @P_Invoice_Number_From;

            INSERT INTO #tmp_billingkeys
                (
                    Tcbillingkey_id,
                    Line_Type
                )
                        SELECT
                                btax.Timecard_Billing_Workers_Comp_Id,
                                'W' AS line_type
                        FROM
                                CapsPay.Pr_Invoice                       inv
                            INNER JOIN
                                CapsPay.Pr_Invoice_Group                 invg
                                    ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND invg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Ps_Pay_Sheet                     ps
                                    ON ps.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND ps.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Tc_Timecard_Header               tch
                                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Tc_Timecard_Billing_Workers_Comp btax
                                    ON tch.Timecard_Header_Id = btax.Timecard_Header_Id
                                       AND btax.Is_Deleted = 0
                        WHERE
                                inv.Is_Deleted = 0
                                AND invg.Eor_Id = @P_Eor_Id
                                AND inv.Invoice_Num = @P_Invoice_Number_From;

            INSERT INTO #tmp_billingkeys
                (
                    Tcbillingkey_id,
                    Line_Type
                )
                        SELECT
                                btax.Timecard_Billing_Deduction_Id,
                                'D' AS line_type
                        FROM
                                CapsPay.Pr_Invoice                    inv
                            INNER JOIN
                                CapsPay.Pr_Invoice_Group              invg
                                    ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND invg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Ps_Pay_Sheet                  ps
                                    ON ps.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND ps.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Tc_Timecard_Header            tch
                                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Tc_Timecard_Billing_Deduction btax
                                    ON tch.Timecard_Header_Id = btax.Timecard_Header_Id
                                       AND btax.Is_Deleted = 0
                        WHERE
                                inv.Is_Deleted = 0
                                AND invg.Eor_Id = @P_Eor_Id
                                AND inv.Invoice_Num = @P_Invoice_Number_From;



            INSERT INTO #stt_billings
                (
                    idtimecard_billing,
                    idtimecard_header,
                    idpay_sheet,
                    pay_sheet_pay_date,
                    idinvoice_group,
                    idpay_card,
                    idbatch,
                    idinvoice,
                    invoice_num,
                    invoice_date,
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
                    tk1_val_fringe,
                    occ_code,
                    occ_description,
                    idfee_type,
                    fee_type,
                    fee_description,
                    idoverhead_type,
                    idtax_type,
                    tax_type,
                    tax_type_overhead_type,
                    tax_type_mastertax_code,
                    tax_type_description,
                    tax_type_state,
                    tax_type_is_employer,
                    tax_type_is_fed,
                    tax_type_is_state,
                    tax_type_is_local,
                    idwc_code,
                    iddeduction_type,
                    deduction_type,
                    deduction_type_description,
                    work_date,
                    work_state,
                    line_type,
                    billing_description,
                    amount,
                    fee_amount,
                    tax_amount,
                    wc_amount,
                    deduction_amount,
                    er_fica,
                    er_medicare,
                    ee_fica,
                    ee_medicare,
                    er_futa,
                    er_suta,
                    ee_futa,
                    ee_suta,
                    idunionlocal,
                    union_id,
                    union_description,
                    idcontract,
                    contract_name,
                    contract_description,
                    contract_type,
                    idproject_employee,
                    ideor_employee,
                    pay_card_is_corp,
                    eor_employee_last_name,
                    eor_employee_first_name,
                    eor_employee_middle_initial,
                    eor_employee_ssn,
                    eor_loan_out_corp_name,
                    eor_loan_out_corp_fed_id,
                    am_employee_num,
                    ideor,
                    eor_corp_code,
                    eor_corp_name,
                    idoffice,
                    process_center_name,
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
                    idproject,
                    proj_name,
                    job_number,
                    idclient_prod_job_num,
                    is_checks_printed,
                    is_sent_to_accounting
                )
                        SELECT
                                btax.Timecard_Billing_Tax_Id     AS timecard_billing_id,
                                tch.Timecard_Header_Id,
                                ps.Pay_Sheet_Id,
                                ps.Pay_Date                      AS pay_sheet_pay_date,
                                invg.Invoice_Group_Id,
                                tch.Timecard_Header_Id           AS pay_card_id,
                                pb.Batch_Id,
                                inv.Invoice_Id,
                                inv.Invoice_Num,
                                invg.Pay_Date                    AS invoice_date,
                                TRIM(btax.Tk1_Val)               AS TK1_val,
                                TRIM(btax.Tk2_Val)               AS tk2_val,
                                TRIM(btax.Tk3_Val)               AS tk3_val,
                                TRIM(btax.Tk4_Val)               AS tk4_val,
                                TRIM(btax.Tk5_Val)               AS tk5_val,
                                TRIM(btax.Tk6_Val)               AS tk6_val,
                                TRIM(btax.Tk7_Val)               AS tk7_val,
                                TRIM(btax.Tk8_Val)               AS tk8_val,
                                TRIM(btax.Tk9_Val)               AS tk9_val,
                                TRIM(btax.Tk10_Val)              AS tk10_val,
                                TRIM(btax.Tk1_Val_Fringe)        AS tk1_val_fringe,
                                TRIM(hgsch_occ.Occ_Code),
                                TRIM(hgsch_occ.Description)      AS occ_description,
                                NULL                             AS idFeeType,
                                NULL                             AS fee_type,
                                NULL                             AS fee_description,
                                NULL                             AS idoverhead_type,
                                CASE
                                    WHEN Pr_Tax_Type.Mastertax_Code LIKE '%WA II%'
                                        THEN
                                        NULL
                                    ELSE
                                        btax.Tax_Type_Id
                                END                              AS idTax_type,
                                Pr_Tax_Type.Tax_Type,
                                CASE
                                    WHEN Pr_Tax_Type.Mastertax_Code LIKE '%WA II%'
                                        THEN
                                        'WC'
                                    ELSE
                                        Pr_Tax_Type.Overhead_Type
                                END                              AS tax_type_overhead_type,
                                TRIM(Pr_Tax_Type.Mastertax_Code) AS tax_type_mastertax_code,
                                TRIM(Pr_Tax_Type.Description)    AS tax_type_description,
                                TRIM(Pr_Tax_Type.State)          AS tax_type_state,
                                Pr_Tax_Type.Is_Employer          AS tax_type_is_employer,
                                Pr_Tax_Type.Is_Fed               AS tax_type_is_fed,
                                Pr_Tax_Type.Is_State             AS tax_type_is_state,
                                Pr_Tax_Type.Is_Local             AS tax_type_is_local,
                                CASE
                                    WHEN Pr_Tax_Type.Mastertax_Code LIKE '%WA II%'
                                        THEN
                                        0
                                    ELSE
                                        0
                                END                              AS idwc_code,
                                0                                AS deduction_type_id,
                                NULL                             AS deduction_type,
                                ''                               AS deduction_type_description,
                                btax.Work_Date                   AS work_date,
                                TRIM(btax.Work_State)            AS work_state,
                                CASE
                                    WHEN Pr_Tax_Type.Mastertax_Code LIKE '%WA II%'
                                        THEN
                                        'W'
                                    ELSE
                                        CASE
                                            WHEN btax.Timecard_Billing_Tax_Id IS NOT NULL
                                                THEN
                                                'T'
                                        END
                                END                              AS line_type,
                                TRIM(btax.Description)           AS billing_description,
                                btax.Amount                      AS amount,
                                0                                AS fee_amount,
                                (CASE
                                     WHEN btax.Tax_Type_Id IS NOT NULL
                                          AND ISNULL(Pr_Tax_Type.Mastertax_Code, '')NOT LIKE '%WA II%'
                                         THEN
                                         ISNULL(btax.Amount, 0)
                                     ELSE
                                         0
                                 END
                                )                                AS tax_amount,
                                0                                AS wc_amount,
                                0                                AS deduction_amount,
                                (CASE
                                     WHEN btax.Tax_Type_Id IS NOT NULL
                                          AND Pr_Tax_Type.Is_Employer = 1
                                          AND Pr_Tax_Type.Tax_Type LIKE '%FICA%'
                                         THEN
                                         ISNULL(btax.Amount, 0)
                                     ELSE
                                         0
                                 END
                                )                                AS er_fica,
                                (CASE
                                     WHEN btax.Tax_Type_Id IS NOT NULL
                                          AND Pr_Tax_Type.Is_Employer = 1
                                          AND Pr_Tax_Type.Tax_Type LIKE '%MEDI%'
                                         THEN
                                         ISNULL(btax.Amount, 0)
                                     ELSE
                                         0
                                 END
                                )                                AS er_medicare,
                                (CASE
                                     WHEN btax.Tax_Type_Id IS NOT NULL
                                          AND ISNULL(Pr_Tax_Type.Is_Employer, 0) <> 1
                                          AND Pr_Tax_Type.Tax_Type LIKE '%FICA%'
                                         THEN
                                         ISNULL(btax.Amount, 0)
                                     ELSE
                                         0
                                 END
                                )                                AS ee_fica,
                                (CASE
                                     WHEN btax.Tax_Type_Id IS NOT NULL
                                          AND ISNULL(Pr_Tax_Type.Is_Employer, 0) <> 1
                                          AND Pr_Tax_Type.Tax_Type LIKE '%MEDI%'
                                         THEN
                                         ISNULL(btax.Amount, 0)
                                     ELSE
                                         0
                                 END
                                )                                AS ee_fica,
                                (CASE
                                     WHEN btax.Tax_Type_Id IS NOT NULL
                                          AND Pr_Tax_Type.Is_Employer = 1
                                          AND Pr_Tax_Type.Tax_Type LIKE '%FUTA%'
                                         THEN
                                         ISNULL(btax.Amount, 0)
                                     ELSE
                                         0
                                 END
                                )                                AS er_futa,
                                (CASE
                                     WHEN btax.Tax_Type_Id IS NOT NULL
                                          AND Pr_Tax_Type.Is_Employer = 1
                                          AND Pr_Tax_Type.Tax_Type LIKE '%SUTA%'
                                         THEN
                                         ISNULL(btax.Amount, 0)
                                     ELSE
                                         0
                                 END
                                )                                AS er_suta,
                                (CASE
                                     WHEN btax.Tax_Type_Id IS NOT NULL
                                          AND ISNULL(Pr_Tax_Type.Is_Employer, 0) <> 1
                                          AND Pr_Tax_Type.Tax_Type LIKE '%FUTA%'
                                         THEN
                                         ISNULL(btax.Amount, 0)
                                     ELSE
                                         0
                                 END
                                )                                AS ee_futa,
                                (CASE
                                     WHEN btax.Tax_Type_Id IS NOT NULL
                                          AND ISNULL(Pr_Tax_Type.Is_Employer, 0) <> 1
                                          AND Pr_Tax_Type.Tax_Type LIKE '%SUTA%'
                                         THEN
                                         ISNULL(btax.Amount, 0)
                                     ELSE
                                         0
                                 END
                                )                                AS ee_suta,
                                ulocal.Union_Local_Id            AS idUnionLocal,
                                ulocal.Union_Id,
                                TRIM(ulocal.Description)         AS union_description,
                                con.Contract_Id,
                                TRIM(con.Contract_Name),
                                TRIM(con.Description)            AS contract_description,
                                TRIM(cont_type.Contract_Type),
                                ps.Project_Employee_Id           AS idproject_employee,
                                ps.Eor_Employee_Id               AS ideor_employee,
                                CASE ISNULL(eor_corp.Eor_Loan_Out_Corp_Id, 0)
                                    WHEN 0
                                        THEN
                                        0
                                    ELSE
                                        1
                                END                              AS pay_card_is_corp,
                                TRIM(emp_master.Last_Name)       AS eor_employee_last_name,
                                TRIM(emp_master.First_Name)      AS eor_employee_first_name,
                                TRIM(emp_master.Middle_Initial)  AS eor_employee_middle_initial,
                                TRIM(emp_master.SSN)             AS eor_employee_ssn,
                                TRIM(eor_corp.Corp_Name)         AS eor_loan_out_corp_name,
                                TRIM(eor_corp.Fed_Id)            AS eor_loan_out_corp_fed_id,
                                TRIM(em.Am_Employee_Num)         AS am_employee_num,
                                invg.Eor_Id,
                                TRIM(eor.Corp_Code)              AS eor_corp_code,
                                TRIM(eor.Corp_Name)              AS eor_corp_name,
                                invg.Office_Id,
                                TRIM(ofce.Process_Center_Name),
                                TRIM(ofce.Process_Center_Name)   AS office_process_center_name,
                                TRIM(ofce.Addr_Line_1)           AS office_addr_line_1,
                                TRIM(ofce.Addr_Line_2)           AS office_addr_line_2,
                                TRIM(ofce.Addr_City)             AS office_addr_city,
                                TRIM(ofce.Addr_State)            AS office_addr_state,
                                TRIM(ofce.Addr_Zip)              AS office_addr_zip,
                                TRIM(ofce.Addr_Country)          AS office_addr_country,
                                TRIM(ofce.Phone)                 AS office_phone,
                                invg.Client_Id,
                                TRIM(cli.Client_Name),
                                invg.Project_Id,
                                TRIM(proj.Proj_Name),
                                TRIM(proj.Job_Number),
                                cpjn.Client_Prod_Job_Num_Id      AS client_prod_job_num,
                                invg.Is_Checks_Printed,
                                invg.Is_Sent_To_Accounting
                        FROM
                                #tmp_billingkeys                bkey
                            INNER JOIN
                                CapsPay.Tc_Timecard_Billing_Tax btax
                                    ON bkey.Tcbillingkey_id = btax.Timecard_Billing_Tax_Id
                                       AND btax.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Tc_Timecard_Header      tch
                                    ON tch.Timecard_Header_Id = btax.Timecard_Header_Id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Ps_Pay_Sheet            ps
                                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                       AND ps.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pa_Batch                pb
                                    ON pb.Batch_Id = tch.Batch_Id
                                       AND pb.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cl_Project              proj
                                    ON pb.Project_Id = proj.Project_Id
                            INNER JOIN
                                CapsPay.Cl_Client               cli
                                    ON proj.Client_Id = cli.Client_Id
                            INNER JOIN
                                CapsPay.Pr_Invoice              inv
                                    ON pb.Invoice_Id = inv.Invoice_Id
                                       AND inv.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pr_Invoice_Group        invg
                                    ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND invg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Aa_Eor                  eor
                                    ON invg.Eor_Id = eor.Eor_Id
                            LEFT JOIN
                                CapsPay.Hg_Schedule_Occupation  hgsch_occ
                                    ON hgsch_occ.Schedule_Occupation_Id = btax.Schedule_Occupation_Id
                            LEFT JOIN
                                CapsPay.Hg_Schedule             hg_sch
                                    ON hg_sch.Schedule_Id = hgsch_occ.Schedule_Id
                            LEFT JOIN
                                CapsPay.Hg_Union_Contract       hgUnCon
                                    ON hgUnCon.Union_Contract_Id = hg_sch.Union_Contract_Id
                            LEFT JOIN
                                CapsPay.Ax_Union_Local          ulocal
                                    ON ulocal.Union_Local_Id = hgUnCon.Union_Local_Id
                            INNER JOIN
                                CapsPay.Pr_Tax_Type
                                    ON Pr_Tax_Type.Tax_Type_Id = btax.Tax_Type_Id
                            LEFT JOIN
                                CapsPay.Hg_Contract             con
                                    ON con.Contract_Id = hgUnCon.Contract_Id
                            LEFT JOIN
                                CapsPay.Hg_Contract_Type        cont_type
                                    ON con.Contract_Type_Id = cont_type.Contract_Type_Id
                            INNER JOIN
                                CapsPay.Ax_Office               ofce
                                    ON invg.Invoice_Office_Id = ofce.Office_Id
                            INNER JOIN
                                CapsPay.Eo_Eor_Employee         emp
                                    ON ps.Eor_Employee_Id = emp.Eor_Employee_Id
                            INNER JOIN
                                CapsPay.Eo_Eor_Employee_Master  emp_master
                                    ON emp.Eor_Employee_Master_Id = emp_master.Eor_Employee_Master_Id
                            INNER JOIN
                                CapsPay.Em_Project_Employee     proj_emp
                                    ON tch.Project_Employee_Id = proj_emp.Project_Employee_Id
                            INNER JOIN
                                CapsPay.Em_Employee             em
                                    ON em.Employee_Id = proj_emp.Employee_Id
                            LEFT JOIN
                                CapsPay.Eo_Eor_Loan_Out_Corp    eor_corp
                                    ON ps.Eor_Loan_Out_Corp_Id = eor_corp.Eor_Loan_Out_Corp_Id
                            LEFT JOIN
                                CapsPay.Cl_Client_Prod_Job_Num  cpjn
                                    ON cpjn.Client_Prod_Job_Num_Id = btax.Client_Prod_Job_Num_Id
                        WHERE
                                bkey.Line_Type = 'T';

            /* fees  */
            INSERT INTO #stt_billings
                (
                    idtimecard_billing,
                    idtimecard_header,
                    idpay_sheet,
                    pay_sheet_pay_date,
                    idinvoice_group,
                    idpay_card,
                    idbatch,
                    idinvoice,
                    invoice_num,
                    invoice_date,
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
                    tk1_val_fringe,
                    occ_code,
                    occ_description,
                    idfee_type,
                    fee_type,
                    fee_description,
                    idoverhead_type,
                    idtax_type,
                    tax_type,
                    tax_type_overhead_type,
                    tax_type_mastertax_code,
                    tax_type_description,
                    tax_type_state,
                    tax_type_is_employer,
                    tax_type_is_fed,
                    tax_type_is_state,
                    tax_type_is_local,
                    idwc_code,
                    iddeduction_type,
                    deduction_type,
                    deduction_type_description,
                    work_date,
                    work_state,
                    line_type,
                    billing_description,
                    amount,
                    fee_amount,
                    tax_amount,
                    wc_amount,
                    deduction_amount,
                    er_fica,
                    er_medicare,
                    ee_fica,
                    ee_medicare,
                    er_futa,
                    er_suta,
                    ee_futa,
                    ee_suta,
                    idunionlocal,
                    union_id,
                    union_description,
                    idcontract,
                    contract_name,
                    contract_description,
                    contract_type,
                    idproject_employee,
                    ideor_employee,
                    pay_card_is_corp,
                    eor_employee_last_name,
                    eor_employee_first_name,
                    eor_employee_middle_initial,
                    eor_employee_ssn,
                    eor_loan_out_corp_name,
                    eor_loan_out_corp_fed_id,
                    am_employee_num,
                    ideor,
                    eor_corp_code,
                    eor_corp_name,
                    idoffice,
                    process_center_name,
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
                    idproject,
                    proj_name,
                    job_number,
                    idclient_prod_job_num,
                    is_checks_printed,
                    is_sent_to_accounting
                )
                        SELECT
                                bfee.Timecard_Billing_Fee_Id    AS timecard_billing_id,
                                tch.Timecard_Header_Id,
                                ps.Pay_Sheet_Id,
                                ps.Pay_Date                     AS pay_sheet_pay_date,
                                invg.Invoice_Group_Id,
                                tch.Timecard_Header_Id          AS pay_card_id,
                                pb.Batch_Id,
                                inv.Invoice_Id,
                                inv.Invoice_Num,
                                invg.Pay_Date                   AS invoice_date,
                                TRIM(bfee.Tk1_Val)              AS TK1_val,
                                TRIM(bfee.Tk2_Val)              AS tk2_val,
                                TRIM(bfee.Tk3_Val)              AS tk3_val,
                                TRIM(bfee.Tk4_Val)              AS tk4_val,
                                TRIM(bfee.Tk5_Val)              AS tk5_val,
                                TRIM(bfee.Tk6_Val)              AS tk6_val,
                                TRIM(bfee.Tk7_Val)              AS tk7_val,
                                TRIM(bfee.Tk8_Val)              AS tk8_val,
                                TRIM(bfee.Tk9_Val)              AS tk9_val,
                                TRIM(bfee.Tk10_Val)             AS tk10_val,
                                TRIM(bfee.Tk1_Val_Fringe)       AS tk1_val_fringe,
                                TRIM(hgsch_occ.Occ_Code),
                                TRIM(hgsch_occ.Description)     AS occ_description,
                                bfee.Fee_Type_Id                AS idFeeType,
                                TRIM(Cf_Fee_Type.Fee_Type),
                                TRIM(Cf_Fee_Type.Description)   AS fee_description,
                                Cf_Fee_Type.Overhead_Type_Id    AS idoverhead_type,
                                0                               AS idTax_type,
                                NULL                            AS tax_type,
                                NULL                            AS tax_type_overhead_type,
                                NULL                            AS tax_type_mastertax_code,
                                NULL                            AS tax_type_description,
                                NULL                            AS tax_type_state,
                                0                               AS tax_type_is_employer,
                                0                               AS tax_type_is_fed,
                                0                               AS tax_type_is_state,
                                0                               AS tax_type_is_local,
                                NULL                            AS idwc_code,
                                NULL                            AS deduction_type_id,
                                NULL                            AS deduction_type,
                                NULL                            AS deduction_type_description,
                                bfee.Work_Date                  AS work_date,
                                TRIM(bfee.Work_State)           AS work_state,
                                'F'                             AS line_type,
                                TRIM(bfee.Description)          AS billing_description,
                                bfee.Amount                     AS amount,
                                (CASE
                                     WHEN bfee.Fee_Type_Id IS NOT NULL
                                         THEN
                                         ISNULL(bfee.Amount, 0)
                                     ELSE
                                         0
                                 END
                                )                               AS fee_amount,
                                0                               AS tax_amount,
                                0                               AS wc_amount,
                                0                               AS deduction_amount,
                                0                               AS er_fica,
                                0                               AS er_medicare,
                                0                               AS ee_fica,
                                0                               AS ee_fica,
                                0                               AS er_futa,
                                0                               er_suta,
                                0                               AS ee_futa,
                                0                               AS ee_suta,
                                ulocal.Union_Local_Id           AS idUnionLocal,
                                ulocal.Union_Id,
                                TRIM(ulocal.Description)        AS union_description,
                                con.Contract_Id,
                                TRIM(con.Contract_Name),
                                TRIM(con.Description)           AS contract_description,
                                TRIM(cont_type.Contract_Type),
                                ps.Project_Employee_Id          AS idproject_employee,
                                ps.Eor_Employee_Id              AS ideor_employee,
                                CASE ISNULL(eor_corp.Eor_Loan_Out_Corp_Id, 0)
                                    WHEN 0
                                        THEN
                                        0
                                    ELSE
                                        1
                                END                             AS pay_card_is_corp,
                                TRIM(emp_master.Last_Name)      AS eor_employee_last_name,
                                TRIM(emp_master.First_Name)     AS eor_employee_first_name,
                                TRIM(emp_master.Middle_Initial) AS eor_employee_middle_initial,
                                TRIM(emp_master.SSN)            AS eor_employee_ssn,
                                TRIM(eor_corp.Corp_Name)        AS eor_loan_out_corp_name,
                                TRIM(eor_corp.Fed_Id)           AS eor_loan_out_corp_fed_id,
                                TRIM(em.Am_Employee_Num)        AS am_employee_num,
                                invg.Eor_Id,
                                TRIM(eor.Corp_Code)             AS eor_corp_code,
                                TRIM(eor.Corp_Name)             AS eor_corp_name,
                                invg.Office_Id,
                                TRIM(ofce.Process_Center_Name),
                                TRIM(ofce.Process_Center_Name)  AS office_process_center_name,
                                TRIM(ofce.Addr_Line_1)          AS office_addr_line_1,
                                TRIM(ofce.Addr_Line_2)          AS office_addr_line_2,
                                TRIM(ofce.Addr_City)            AS office_addr_city,
                                TRIM(ofce.Addr_State)           AS office_addr_state,
                                TRIM(ofce.Addr_Zip)             AS office_addr_zip,
                                TRIM(ofce.Addr_Country)         AS office_addr_country,
                                TRIM(ofce.Phone)                AS office_phone,
                                invg.Client_Id,
                                TRIM(cli.Client_Name),
                                invg.Project_Id,
                                TRIM(proj.Proj_Name),
                                TRIM(proj.Job_Number),
                                cpjn.Client_Prod_Job_Num_Id     AS client_prod_job_num,
                                invg.Is_Checks_Printed,
                                invg.Is_Sent_To_Accounting
                        FROM
                                #tmp_billingkeys                bkey
                            INNER JOIN
                                CapsPay.Tc_Timecard_Billing_Fee bfee
                                    ON bkey.Tcbillingkey_id = bfee.Timecard_Billing_Fee_Id
                                       AND bfee.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Tc_Timecard_Header      tch
                                    ON tch.Timecard_Header_Id = bfee.Timecard_Header_Id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Ps_Pay_Sheet            ps
                                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                       AND ps.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pa_Batch                pb
                                    ON pb.Batch_Id = tch.Batch_Id
                                       AND pb.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cl_Project              proj
                                    ON pb.Project_Id = proj.Project_Id
                            INNER JOIN
                                CapsPay.Cl_Client               cli
                                    ON proj.Client_Id = cli.Client_Id
                            INNER JOIN
                                CapsPay.Pr_Invoice              inv
                                    ON pb.Invoice_Id = inv.Invoice_Id
                                       AND inv.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pr_Invoice_Group        invg
                                    ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND invg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Aa_Eor                  eor
                                    ON invg.Eor_Id = eor.Eor_Id
                            LEFT JOIN
                                CapsPay.Hg_Schedule_Occupation  hgsch_occ
                                    ON hgsch_occ.Schedule_Occupation_Id = bfee.Schedule_Occupation_Id
                            LEFT JOIN
                                CapsPay.Hg_Schedule             hg_sch
                                    ON hg_sch.Schedule_Id = hgsch_occ.Schedule_Id
                            LEFT JOIN
                                CapsPay.Hg_Union_Contract       hgUnCon
                                    ON hgUnCon.Union_Contract_Id = hg_sch.Union_Contract_Id
                            LEFT JOIN
                                CapsPay.Ax_Union_Local          ulocal
                                    ON ulocal.Union_Local_Id = hgUnCon.Union_Local_Id
                            LEFT JOIN
                                CapsPay.Cf_Fee_Type
                                    ON Cf_Fee_Type.Fee_Type_Id = bfee.Fee_Type_Id
                            --INNER JOIN
                            --    CapsPay.Pr_Tax_Type
                            --        ON Pr_Tax_Type.tax_type_id = bfee.tax_type_id
                            LEFT JOIN
                                CapsPay.Hg_Contract             con
                                    ON con.Contract_Id = hgUnCon.Contract_Id
                            LEFT JOIN
                                CapsPay.Hg_Contract_Type        cont_type
                                    ON con.Contract_Type_Id = cont_type.Contract_Type_Id
                            INNER JOIN
                                CapsPay.Ax_Office               ofce
                                    ON invg.Invoice_Office_Id = ofce.Office_Id
                            INNER JOIN
                                CapsPay.Eo_Eor_Employee         emp
                                    ON ps.Eor_Employee_Id = emp.Eor_Employee_Id
                            INNER JOIN
                                CapsPay.Eo_Eor_Employee_Master  emp_master
                                    ON emp.Eor_Employee_Master_Id = emp_master.Eor_Employee_Master_Id
                            INNER JOIN
                                CapsPay.Em_Project_Employee     proj_emp
                                    ON tch.Project_Employee_Id = proj_emp.Project_Employee_Id
                            INNER JOIN
                                CapsPay.Em_Employee             em
                                    ON em.Employee_Id = proj_emp.Employee_Id
                            LEFT JOIN
                                CapsPay.Eo_Eor_Loan_Out_Corp    eor_corp
                                    ON ps.Eor_Loan_Out_Corp_Id = eor_corp.Eor_Loan_Out_Corp_Id
                            LEFT JOIN
                                CapsPay.Cl_Client_Prod_Job_Num  cpjn
                                    ON cpjn.Client_Prod_Job_Num_Id = bfee.Client_Prod_Job_Num_Id
                        WHERE
                                bkey.Line_Type = 'F';

            /* workers comp */
            INSERT INTO #stt_billings
                (
                    idtimecard_billing,
                    idtimecard_header,
                    idpay_sheet,
                    pay_sheet_pay_date,
                    idinvoice_group,
                    idpay_card,
                    idbatch,
                    idinvoice,
                    invoice_num,
                    invoice_date,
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
                    tk1_val_fringe,
                    occ_code,
                    occ_description,
                    idfee_type,
                    fee_type,
                    fee_description,
                    idoverhead_type,
                    idtax_type,
                    tax_type,
                    tax_type_overhead_type,
                    tax_type_mastertax_code,
                    tax_type_description,
                    tax_type_state,
                    tax_type_is_employer,
                    tax_type_is_fed,
                    tax_type_is_state,
                    tax_type_is_local,
                    idwc_code,
                    iddeduction_type,
                    deduction_type,
                    deduction_type_description,
                    work_date,
                    work_state,
                    line_type,
                    billing_description,
                    amount,
                    fee_amount,
                    tax_amount,
                    wc_amount,
                    deduction_amount,
                    er_fica,
                    er_medicare,
                    ee_fica,
                    ee_medicare,
                    er_futa,
                    er_suta,
                    ee_futa,
                    ee_suta,
                    idunionlocal,
                    union_id,
                    union_description,
                    idcontract,
                    contract_name,
                    contract_description,
                    contract_type,
                    idproject_employee,
                    ideor_employee,
                    pay_card_is_corp,
                    eor_employee_last_name,
                    eor_employee_first_name,
                    eor_employee_middle_initial,
                    eor_employee_ssn,
                    eor_loan_out_corp_name,
                    eor_loan_out_corp_fed_id,
                    am_employee_num,
                    ideor,
                    eor_corp_code,
                    eor_corp_name,
                    idoffice,
                    process_center_name,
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
                    idproject,
                    proj_name,
                    job_number,
                    idclient_prod_job_num,
                    is_checks_printed,
                    is_sent_to_accounting
                )
                        SELECT
                                bwc.Timecard_Billing_Workers_Comp_Id                                                 AS timecard_billing_id,
                                tch.Timecard_Header_Id,
                                ps.Pay_Sheet_Id,
                                ps.Pay_Date                                                                          AS pay_sheet_pay_date,
                                invg.Invoice_Group_Id,
                                tch.Timecard_Header_Id                                                               AS pay_card_id,
                                pb.Batch_Id,
                                inv.Invoice_Id,
                                inv.Invoice_Num,
                                invg.Pay_Date                                                                        AS invoice_date,
                                TRIM(bwc.Tk1_Val)                                                                    AS TK1_val,
                                TRIM(bwc.Tk2_Val)                                                                    AS tk2_val,
                                TRIM(bwc.Tk3_Val)                                                                    AS tk3_val,
                                TRIM(bwc.Tk4_Val)                                                                    AS tk4_val,
                                TRIM(bwc.Tk5_Val)                                                                    AS tk5_val,
                                TRIM(bwc.Tk6_Val)                                                                    AS tk6_val,
                                TRIM(bwc.Tk7_Val)                                                                    AS tk7_val,
                                TRIM(bwc.Tk8_Val)                                                                    AS tk8_val,
                                TRIM(bwc.Tk9_Val)                                                                    AS tk9_val,
                                TRIM(bwc.Tk10_Val)                                                                   AS tk10_val,
                                TRIM(bwc.Tk1_Val_Fringe)                                                             AS tk1_val_fringe,
                                TRIM(hgsch_occ.Occ_Code),
                                TRIM(hgsch_occ.Description)                                                          AS occ_description,
                                NULL                                                                                 AS idFeeType,
                                ''                                                                                   AS fee_type,
                                ''                                                                                   AS fee_description,
                                NULL                                                                                 AS idoverhead_type,
                                NULL                                                                                 AS idTax_type,
                                ''                                                                                   AS tax_type,
                                NULL                                                                                 AS tax_type_overhead_type,
                                ''                                                                                   AS tax_type_mastertax_code,
                                ''                                                                                   AS tax_type_description,
                                ''                                                                                   AS tax_type_state,
                                0                                                                                    AS tax_type_is_employer,
                                0                                                                                    AS tax_type_is_fed,
                                0                                                                                    AS tax_type_is_state,
                                0                                                                                    AS tax_type_is_local,
                                bwc.Wc_Code_Id                                                                       AS idwc_code,
                                NULL                                                                                 AS deduction_type_id,
                                ''                                                                                   AS deduction_type,
                                ''                                                                                   AS deduction_type_description,
                                COALESCE(bwc.Work_Date, pb.Work_Start_Date)                                          AS work_date,
                                TRIM(COALESCE(bwc.Work_State, ''))                                                   AS work_state,
                                'W'                                                                                  AS line_type,
                                TRIM(IIF(LEN(RTRIM(LTRIM(ISNULL(bwc.Description, '')))) = 0, 'WC', bwc.Description)) AS billing_description,
                                COALESCE(bwc.Amount, 0)                                                              AS amount,
                                0.00                                                                                 AS fee_amount,
                                0.00                                                                                 AS tax_amount,
                                COALESCE(bwc.Amount, 0)                                                              AS wc_amount,
                                0.00                                                                                 AS deduction_amount,
                                0.00                                                                                 AS er_fica,
                                0.00                                                                                 AS er_medicare,
                                0.00                                                                                 AS ee_fica,
                                0.00                                                                                 AS ee_fica,
                                0.00                                                                                 AS er_futa,
                                0.00                                                                                 AS er_suta,
                                0.00                                                                                 AS ee_futa,
                                0.00                                                                                 AS ee_suta,
                                ulocal.Union_Local_Id                                                                AS idUnionLocal,
                                ulocal.Union_Id,
                                TRIM(ulocal.Description)                                                             AS union_description,
                                con.Contract_Id,
                                TRIM(con.Contract_Name),
                                TRIM(con.Description)                                                                AS contract_description,
                                TRIM(cont_type.Contract_Type),
                                ps.Project_Employee_Id                                                               AS idproject_employee,
                                ps.Eor_Employee_Id                                                                   AS ideor_employee,
                                CASE ISNULL(eor_corp.Eor_Loan_Out_Corp_Id, 0)
                                    WHEN 0
                                        THEN
                                        0
                                    ELSE
                                        1
                                END                                                                                  AS pay_card_is_corp,
                                TRIM(emp_master.Last_Name)                                                           AS eor_employee_last_name,
                                TRIM(emp_master.First_Name)                                                          AS eor_employee_first_name,
                                TRIM(emp_master.Middle_Initial)                                                      AS eor_employee_middle_initial,
                                TRIM(emp_master.SSN)                                                                 AS eor_employee_ssn,
                                TRIM(eor_corp.Corp_Name)                                                             AS eor_loan_out_corp_name,
                                eor_corp.Fed_Id                                                                      AS eor_loan_out_corp_fed_id,
                                TRIM(em.Am_Employee_Num)                                                             AS am_employee_num,
                                invg.Eor_Id,
                                TRIM(eor.Corp_Code)                                                                  AS eor_corp_code,
                                TRIM(eor.Corp_Name)                                                                  AS eor_corp_name,
                                invg.Office_Id,
                                TRIM(ofce.Process_Center_Name),
                                TRIM(ofce.Process_Center_Name)                                                       AS office_process_center_name,
                                TRIM(ofce.Addr_Line_1)                                                               AS office_addr_line_1,
                                TRIM(ofce.Addr_Line_2)                                                               AS office_addr_line_2,
                                TRIM(ofce.Addr_City)                                                                 AS office_addr_city,
                                TRIM(ofce.Addr_State)                                                                AS office_addr_state,
                                TRIM(ofce.Addr_Zip)                                                                  AS office_addr_zip,
                                TRIM(ofce.Addr_Country)                                                              AS office_addr_country,
                                TRIM(ofce.Phone)                                                                     AS office_phone,
                                invg.Client_Id,
                                TRIM(cli.Client_Name),
                                invg.Project_Id,
                                TRIM(proj.Proj_Name),
                                TRIM(proj.Job_Number),
                                cpjn.Client_Prod_Job_Num_Id                                                          AS client_prod_job_num,
                                invg.Is_Checks_Printed,
                                invg.Is_Sent_To_Accounting
                        FROM
                                #tmp_billingkeys                         bkey
                            INNER JOIN
                                CapsPay.Tc_Timecard_Billing_Workers_Comp bwc
                                    ON bkey.Tcbillingkey_id = bwc.Timecard_Billing_Workers_Comp_Id
                                       AND bwc.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Tc_Timecard_Header               tch
                                    ON tch.Timecard_Header_Id = bwc.Timecard_Header_Id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Ps_Pay_Sheet                     ps
                                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                       AND ps.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pa_Batch                         pb
                                    ON pb.Batch_Id = tch.Batch_Id
                                       AND pb.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cl_Project                       proj
                                    ON pb.Project_Id = proj.Project_Id
                            INNER JOIN
                                CapsPay.Cl_Client                        cli
                                    ON proj.Client_Id = cli.Client_Id
                            INNER JOIN
                                CapsPay.Pr_Invoice                       inv
                                    ON pb.Invoice_Id = inv.Invoice_Id
                                       AND inv.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pr_Invoice_Group                 invg
                                    ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND invg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Aa_Eor                           eor
                                    ON invg.Eor_Id = eor.Eor_Id
                            LEFT JOIN
                                CapsPay.Hg_Schedule_Occupation           hgsch_occ
                                    ON hgsch_occ.Schedule_Occupation_Id = bwc.Schedule_Occupation_Id
                            LEFT JOIN
                                CapsPay.Hg_Schedule                      hg_sch
                                    ON hg_sch.Schedule_Id = hgsch_occ.Schedule_Id
                            LEFT JOIN
                                CapsPay.Hg_Union_Contract                hgUnCon
                                    ON hgUnCon.Union_Contract_Id = hg_sch.Union_Contract_Id
                            LEFT JOIN
                                CapsPay.Ax_Union_Local                   ulocal
                                    ON ulocal.Union_Local_Id = hgUnCon.Union_Local_Id
                            --INNER JOIN
                            --    CapsPay.Pr_Tax_Type
                            --        ON Pr_Tax_Type.tax_type_id = bwc.tax_type_id
                            LEFT JOIN
                                CapsPay.Hg_Contract                      con
                                    ON con.Contract_Id = hgUnCon.Contract_Id
                            LEFT JOIN
                                CapsPay.Hg_Contract_Type                 cont_type
                                    ON con.Contract_Type_Id = cont_type.Contract_Type_Id
                            INNER JOIN
                                CapsPay.Ax_Office                        ofce
                                    ON invg.Invoice_Office_Id = ofce.Office_Id
                            INNER JOIN
                                CapsPay.Eo_Eor_Employee                  emp
                                    ON ps.Eor_Employee_Id = emp.Eor_Employee_Id
                            INNER JOIN
                                CapsPay.Eo_Eor_Employee_Master           emp_master
                                    ON emp.Eor_Employee_Master_Id = emp_master.Eor_Employee_Master_Id
                            INNER JOIN
                                CapsPay.Em_Project_Employee              proj_emp
                                    ON tch.Project_Employee_Id = proj_emp.Project_Employee_Id
                            INNER JOIN
                                CapsPay.Em_Employee                      em
                                    ON em.Employee_Id = proj_emp.Employee_Id
                            LEFT JOIN
                                CapsPay.Eo_Eor_Loan_Out_Corp             eor_corp
                                    ON ps.Eor_Loan_Out_Corp_Id = eor_corp.Eor_Loan_Out_Corp_Id
                            LEFT JOIN
                                CapsPay.Cl_Client_Prod_Job_Num           cpjn
                                    ON cpjn.Client_Prod_Job_Num_Id = COALESCE(bwc.Client_Prod_Job_Num_Id, NULL)
                        WHERE
                                bkey.Line_Type = 'W';


            /* billing deductions */
            INSERT INTO #stt_billings
                (
                    idtimecard_billing,
                    idtimecard_header,
                    idpay_sheet,
                    pay_sheet_pay_date,
                    idinvoice_group,
                    idpay_card,
                    idbatch,
                    idinvoice,
                    invoice_num,
                    invoice_date,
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
                    tk1_val_fringe,
                    occ_code,
                    occ_description,
                    idfee_type,
                    fee_type,
                    fee_description,
                    idoverhead_type,
                    idtax_type,
                    tax_type,
                    tax_type_overhead_type,
                    tax_type_mastertax_code,
                    tax_type_description,
                    tax_type_state,
                    tax_type_is_employer,
                    tax_type_is_fed,
                    tax_type_is_state,
                    tax_type_is_local,
                    idwc_code,
                    iddeduction_type,
                    deduction_type,
                    deduction_type_description,
                    work_date,
                    work_state,
                    line_type,
                    billing_description,
                    amount,
                    fee_amount,
                    tax_amount,
                    wc_amount,
                    deduction_amount,
                    er_fica,
                    er_medicare,
                    ee_fica,
                    ee_medicare,
                    er_futa,
                    er_suta,
                    ee_futa,
                    ee_suta,
                    idunionlocal,
                    union_id,
                    union_description,
                    idcontract,
                    contract_name,
                    contract_description,
                    contract_type,
                    idproject_employee,
                    ideor_employee,
                    pay_card_is_corp,
                    eor_employee_last_name,
                    eor_employee_first_name,
                    eor_employee_middle_initial,
                    eor_employee_ssn,
                    eor_loan_out_corp_name,
                    eor_loan_out_corp_fed_id,
                    am_employee_num,
                    ideor,
                    eor_corp_code,
                    eor_corp_name,
                    idoffice,
                    process_center_name,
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
                    idproject,
                    proj_name,
                    job_number,
                    idclient_prod_job_num,
                    is_checks_printed,
                    is_sent_to_accounting
                )
                        SELECT
                                ded.Timecard_Billing_Deduction_Id                                                           AS timecard_billing_id,
                                tch.Timecard_Header_Id,
                                ps.Pay_Sheet_Id,
                                ps.Pay_Date                                                                                 AS pay_sheet_pay_date,
                                invg.Invoice_Group_Id,
                                tch.Timecard_Header_Id                                                                      AS pay_card_id,
                                pb.Batch_Id,
                                inv.Invoice_Id,
                                inv.Invoice_Num,
                                invg.Pay_Date                                                                               AS invoice_date,
                                TRIM(ded.Tk1_Val)                                                                           AS TK1_val,
                                TRIM(ded.Tk2_Val)                                                                           AS tk2_val,
                                TRIM(ded.Tk3_Val)                                                                           AS tk3_val,
                                TRIM(ded.Tk4_Val)                                                                           AS tk4_val,
                                TRIM(ded.Tk5_Val)                                                                           AS tk5_val,
                                TRIM(ded.Tk6_Val)                                                                           AS tk6_val,
                                TRIM(ded.Tk7_Val)                                                                           AS tk7_val,
                                TRIM(ded.Tk8_Val)                                                                           AS tk8_val,
                                TRIM(ded.Tk9_Val)                                                                           AS tk9_val,
                                TRIM(ded.Tk10_Val)                                                                          AS tk10_val,
                                TRIM(COALESCE(ded.Tk1_Val, ded.Tk1_Val_Fringe))                                             AS tk1_val_fringe,
                                TRIM(hgsch_occ.Occ_Code),
                                TRIM(hgsch_occ.Description)                                                                 AS occ_description,
                                NULL                                                                                        AS idFeeType,
                                ''                                                                                          AS fee_type,
                                ''                                                                                          AS fee_description,
                                NULL                                                                                        AS idoverhead_type,
                                NULL                                                                                        AS idTax_type,
                                ''                                                                                          AS tax_type,
                                NULL                                                                                        AS tax_type_overhead_type,
                                ''                                                                                          AS tax_type_mastertax_code,
                                ''                                                                                          AS tax_type_description,
                                ''                                                                                          AS tax_type_state,
                                0                                                                                           AS tax_type_is_employer,
                                0                                                                                           AS tax_type_is_fed,
                                0                                                                                           AS tax_type_is_state,
                                0                                                                                           AS tax_type_is_local,
                                NULL                                                                                        AS idwc_code,
                                ded_type.Deduction_Type_Id                                                                  AS deduction_type_id,
                                TRIM(ded_type.Deduction_Type)                                                               AS deduction_type,
                                TRIM(ded_type.Description)                                                                  AS deduction_type_description,
                                COALESCE(ded.Work_Date, pb.Work_Start_Date)                                                 AS work_date,
                                TRIM(COALESCE(ded.Work_State, ''))                                                          AS work_state,
                                'D'                                                                                         AS line_type,
                                TRIM(IIF(LEN(RTRIM(LTRIM(ISNULL(ded.Description, '')))) = 0, 'DEDUCTION', ded.Description)) AS billing_description,
                                COALESCE(ded.Amount, 0)                                                                     AS amount,
                                0.00                                                                                        AS fee_amount,
                                0.00                                                                                        AS tax_amount,
                                0.00                                                                                        AS wc_amount,
                                COALESCE(ded.Amount, 0)                                                                     AS deduction_amount,
                                0.00                                                                                        AS er_fica,
                                0.00                                                                                        AS er_medicare,
                                0.00                                                                                        AS ee_fica,
                                0.00                                                                                        AS ee_fica,
                                0.00                                                                                        AS er_futa,
                                0.00                                                                                        AS er_suta,
                                0.00                                                                                        AS ee_futa,
                                0.00                                                                                        AS ee_suta,
                                ulocal.Union_Local_Id                                                                       AS idUnionLocal,
                                ulocal.Union_Id,
                                TRIM(ulocal.Description)                                                                    AS union_description,
                                con.Contract_Id,
                                TRIM(con.Contract_Name),
                                TRIM(con.Description)                                                                       AS contract_description,
                                TRIM(cont_type.Contract_Type),
                                ps.Project_Employee_Id                                                                      AS idproject_employee,
                                ps.Eor_Employee_Id                                                                          AS ideor_employee,
                                CASE ISNULL(eor_corp.Eor_Loan_Out_Corp_Id, 0)
                                    WHEN 0
                                        THEN
                                        0
                                    ELSE
                                        1
                                END                                                                                         AS pay_card_is_corp,
                                TRIM(emp_master.Last_Name)                                                                  AS eor_employee_last_name,
                                TRIM(emp_master.First_Name)                                                                 AS eor_employee_first_name,
                                TRIM(emp_master.Middle_Initial)                                                             AS eor_employee_middle_initial,
                                TRIM(emp_master.SSN)                                                                        AS eor_employee_ssn,
                                TRIM(eor_corp.Corp_Name)                                                                    AS eor_loan_out_corp_name,
                                TRIM(eor_corp.Fed_Id)                                                                       AS eor_loan_out_corp_fed_id,
                                TRIM(em.Am_Employee_Num)                                                                    AS am_employee_num,
                                invg.Eor_Id,
                                TRIM(eor.Corp_Code)                                                                         AS eor_corp_code,
                                TRIM(eor.Corp_Name)                                                                         AS eor_corp_name,
                                invg.Office_Id,
                                TRIM(ofce.Process_Center_Name),
                                TRIM(ofce.Process_Center_Name)                                                              AS office_process_center_name,
                                TRIM(ofce.Addr_Line_1)                                                                      AS office_addr_line_1,
                                TRIM(ofce.Addr_Line_2)                                                                      AS office_addr_line_2,
                                TRIM(ofce.Addr_City)                                                                        AS office_addr_city,
                                TRIM(ofce.Addr_State)                                                                       AS office_addr_state,
                                TRIM(ofce.Addr_Zip)                                                                         AS office_addr_zip,
                                TRIM(ofce.Addr_Country)                                                                     AS office_addr_country,
                                TRIM(ofce.Phone)                                                                            AS office_phone,
                                invg.Client_Id,
                                TRIM(cli.Client_Name),
                                invg.Project_Id,
                                TRIM(proj.Proj_Name),
                                TRIM(proj.Job_Number),
                                cpjn.Client_Prod_Job_Num_Id                                                                 AS client_prod_job_num,
                                invg.Is_Checks_Printed,
                                invg.Is_Sent_To_Accounting
                        FROM
                                #tmp_billingkeys                      bkey
                            INNER JOIN
                                CapsPay.Tc_Timecard_Billing_Deduction ded
                                    ON bkey.Tcbillingkey_id = ded.Timecard_Billing_Deduction_Id
                                       AND ded.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Tc_Timecard_Header            tch
                                    ON tch.Timecard_Header_Id = ded.Timecard_Header_Id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Ps_Pay_Sheet                  ps
                                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                       AND ps.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pa_Batch                      pb
                                    ON pb.Batch_Id = tch.Batch_Id
                                       AND pb.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cl_Project                    proj
                                    ON pb.Project_Id = proj.Project_Id
                            INNER JOIN
                                CapsPay.Cl_Client                     cli
                                    ON proj.Client_Id = cli.Client_Id
                            INNER JOIN
                                CapsPay.Pr_Invoice                    inv
                                    ON pb.Invoice_Id = inv.Invoice_Id
                                       AND inv.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pr_Invoice_Group              invg
                                    ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND invg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Aa_Eor                        eor
                                    ON invg.Eor_Id = eor.Eor_Id
                            LEFT JOIN
                                CapsPay.Hg_Schedule_Occupation        hgsch_occ
                                    ON hgsch_occ.Schedule_Occupation_Id = ded.Schedule_Occupation_Id
                            LEFT JOIN
                                CapsPay.Hg_Schedule                   hg_sch
                                    ON hg_sch.Schedule_Id = hgsch_occ.Schedule_Id
                            LEFT JOIN
                                CapsPay.Hg_Union_Contract             hgUnCon
                                    ON hgUnCon.Union_Contract_Id = hg_sch.Union_Contract_Id
                            LEFT JOIN
                                CapsPay.Ax_Union_Local                ulocal
                                    ON ulocal.Union_Local_Id = hgUnCon.Union_Local_Id
                            --INNER JOIN
                            --    CapsPay.Pr_Tax_Type
                            --        ON Pr_Tax_Type.tax_type_id = ded.tax_type_id
                            INNER JOIN
                                CapsPay.Pr_Deduction_Type             ded_type
                                    ON ded_type.Deduction_Type_Id = ded.Deduction_Type_Id
                            LEFT JOIN
                                CapsPay.Hg_Contract                   con
                                    ON con.Contract_Id = hgUnCon.Contract_Id
                            LEFT JOIN
                                CapsPay.Hg_Contract_Type              cont_type
                                    ON con.Contract_Type_Id = cont_type.Contract_Type_Id
                            INNER JOIN
                                CapsPay.Ax_Office                     ofce
                                    ON invg.Invoice_Office_Id = ofce.Office_Id
                            INNER JOIN
                                CapsPay.Eo_Eor_Employee               emp
                                    ON ps.Eor_Employee_Id = emp.Eor_Employee_Id
                            INNER JOIN
                                CapsPay.Eo_Eor_Employee_Master        emp_master
                                    ON emp.Eor_Employee_Master_Id = emp_master.Eor_Employee_Master_Id
                            INNER JOIN
                                CapsPay.Em_Project_Employee           proj_emp
                                    ON tch.Project_Employee_Id = proj_emp.Project_Employee_Id
                            INNER JOIN
                                CapsPay.Em_Employee                   em
                                    ON em.Employee_Id = proj_emp.Employee_Id
                            LEFT JOIN
                                CapsPay.Eo_Eor_Loan_Out_Corp          eor_corp
                                    ON ps.Eor_Loan_Out_Corp_Id = eor_corp.Eor_Loan_Out_Corp_Id
                            LEFT JOIN
                                CapsPay.Cl_Client_Prod_Job_Num        cpjn
                                    ON cpjn.Client_Prod_Job_Num_Id = COALESCE(ded.Client_Prod_Job_Num_Id, NULL)
                        WHERE
                                bkey.Line_Type = 'D';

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


