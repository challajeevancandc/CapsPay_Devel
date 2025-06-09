SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;

GO

CREATE PROCEDURE [CapsPay].[rp_stt_fringes_v5]
    @P_Eor_Id              TINYINT,
    @P_Invoice_Number_From BIGINT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        BEGIN TRY

            DROP TABLE IF EXISTS #tmp_fringe_Id;
            CREATE TABLE #tmp_fringe_Id
                (
                    Fringe_Id BIGINT
                );

            INSERT INTO #tmp_fringe_Id
                (
                    Fringe_Id
                )
                        SELECT  DISTINCT
                                tcf.Tc_Fringe_Id
                        FROM
                                CapsPay.Pr_Invoice_Group   ig
                            INNER JOIN
                                CapsPay.Ps_Pay_Sheet       ps
                                    ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                                       AND ps.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pr_Invoice         inv
                                    ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                       AND inv.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pa_Batch           pb
                                    ON pb.Invoice_Id = inv.Invoice_Id
                                       AND pb.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Ax_Office          ofc
                                    ON ig.Invoice_Office_Id = ofc.Office_Id
                            INNER JOIN
                                CapsPay.Tc_Timecard_Header tch
                                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                       AND pb.Batch_Id = tch.Batch_Id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Tc_Fringe          tcf
                                    ON tch.Timecard_Header_Id = tcf.Timecard_Header_Id
                                       AND tcf.Is_Deleted = 0
                        WHERE
                                inv.Is_Deleted = 0
                                AND ig.Eor_Id = @P_Eor_Id
                                AND inv.Invoice_Num = @P_Invoice_Number_From;


            INSERT INTO #stt_fringes
                (
                    idtc_fringe,
                    idfr_fringe_line,
                    idfr_fringe_type,
                    idtimecard_header,
                    idtimecard_day,
                    idpay_sheet,
                    idinvoice_group,
                    idpay_card,
                    idbatch,
                    idinvoice,
                    batch_type,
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
                    idscheduleoccupation,
                    occ_code,
                    occ_description,
                    fringe_type,
                    fringe_sub_type,
                    fringe_type_is_vacation,
                    fringe_type_is_holiday,
                    fringe_type_is_pension,
                    fringe_type_is_welfare,
                    fringe_type_is_annuity,
                    fringe_type_is_401k,
                    fringe_type_description,
                    fringe_quantity,
                    fringe_rate,
                    fringe_multiplier_code,
                    fringe_amount,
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
                    is_sent_to_accounting,
                    fringe_line_pay_to_employee,
                    idfr_fringe_rule,
                    pay_type_code,
                    effective_date,
                    idcost_group
                )
                        SELECT
                                tcf.Tc_Fringe_Id,
                                frl.Fr_Fringe_Line_Id,
                                frt.Fr_Fringe_Type_Id,
                                tch.Timecard_Header_Id,
                                tcf.Timecard_Day_Id,
                                --	tc_timecard_day.idTimecard_day,
                                ps.Pay_Sheet_Id,
                                ig.Invoice_Group_Id,
                                --	pc_pay_card.idPay_Card,
                                tch.Timecard_Header_Id                         AS idpay_card,
                                pb.Batch_Id,
                                inv.Invoice_Id,
                                pb.Batch_Type,
                                inv.Invoice_Num,
                                ig.Pay_Date                                    AS invoice_date,
                                tcf.Tk1_Val,
                                tcf.Tk2_Val,
                                tcf.Tk3_Val,
                                tcf.Tk4_Val,
                                tcf.Tk5_Val,
                                tcf.Tk6_Val,
                                tcf.Tk7_Val,
                                tcf.Tk8_Val,
                                tcf.Tk9_Val,
                                tcf.Tk10_Val,
                                tcf.Tk1_Val_Fringe,
                                Hg_Schedule_Occupation.Schedule_Occupation_Id,
                                Hg_Schedule_Occupation.Occ_Code,
                                Hg_Schedule_Occupation.Description             AS occ_description,
                                --	hg_schedule_occupation.occ_code as occ_code,
                                --	hg_schedule_occupation.description as occ_description,
                                frt.Fringe_Type,
                                frt.Fringe_Sub_Type,
                                ISNULL(frt.Is_Vacation, 0)                     AS fringe_type_is_vacation,
                                ISNULL(frt.Is_Holiday, 0)                      AS fringe_type_is_holiday,
                                ISNULL(frt.Is_Pension, 0)                      AS fringe_type_is_pension,
                                ISNULL(frt.Is_Welfare, 0)                      AS fringe_type_is_welfare,
                                ISNULL(frt.Is_Annuity, 0)                      AS fringe_type_is_annuity,
                                ISNULL(frt.Is_401K, 0)                         AS fringe_type_is_401k,
                                frt.Description                                AS fringe_type_description,
                                tcf.Fringe_Quantity,
                                tcf.Fringe_Rate,
                                tcf.Multiplier_Code                            AS fringe_multiplier_code,
                                tcf.Fringe_Amount                              AS fringe_amount,
                                Ax_Union_Local.Union_Local_Id,
                                --	tch.union_id,
                                Ax_Union_Local.Union_Id,
                                Ax_Union_Local.Description                     AS union_description,
                                --	tch.idContract,
                                Hg_Contract.Contract_Id,
                                Hg_Contract.Contract_Name,
                                Hg_Contract.Description                        AS contract_description,
                                Hg_Contract_Type.Contract_Type,
                                ps.Project_Employee_Id                         AS idproject_employee,
                                ps.Eor_Employee_Id                             AS ideor_employee,
                                -- pc_pay_card.is_corp AS pay_card_is_corp,
                                Em_Employee.Is_Corp_Ind                        AS pay_card_is_corp,
                                Eo_Eor_Employee_Master.Last_Name               AS eor_employee_last_name,
                                Eo_Eor_Employee_Master.First_Name              AS eor_employee_first_name,
                                Eo_Eor_Employee_Master.Middle_Initial          AS eor_employee_middle_initial,
                                Eo_Eor_Employee_Master.SSN                     AS eor_employee_ssn,
                                Eo_Eor_Loan_Out_Corp.Corp_Name                 AS eor_loan_out_corp_name,
                                Eo_Eor_Loan_Out_Corp.Fed_Id                    AS eor_loan_out_corp_fed_id,
                                Em_Employee.Am_Employee_Num                    AS am_employee_num,
                                ig.Eor_Id,
                                Aa_Eor.Corp_Code                               AS eor_corp_code,
                                Aa_Eor.Corp_Name                               AS eor_corp_name,
                                ig.Office_Id,
                                Ax_Office.Process_Center_Name,
                                Ax_Office.Process_Center_Name                  AS office_process_center_name,
                                Ax_Office.Addr_Line_1                          AS office_addr_line_1,
                                Ax_Office.Addr_Line_2                          AS office_addr_line_2,
                                Ax_Office.Addr_City                            AS office_addr_city,
                                Ax_Office.Addr_State                           AS office_addr_state,
                                Ax_Office.Addr_Zip                             AS office_addr_zip,
                                Ax_Office.Addr_Country                         AS office_addr_country,
                                Ax_Office.Phone                                AS office_phone,
                                ig.Client_Id,
                                cl.Client_Name,
                                ig.Project_Id,
                                proj.Proj_Name,
                                proj.Job_Number,
                                tcf.Client_Prod_Job_Num_Id,
                                ig.Is_Checks_Printed,
                                ig.Is_Sent_To_Accounting,
                                frl.Is_Pay_To_Employee                         AS fringe_line_pay_to_employee,
                                frl.Fr_Fringe_Rule_Id,
                                frl.Pay_Type_Code,
                                tcf.Fringe_Effective_Date,
                                COALESCE(proj.Cost_Group_Id, cl.Cost_Group_Id) idcost_group
                        FROM
                                #tmp_fringe_Id             t
                            INNER JOIN
                                CapsPay.Tc_Fringe          tcf
                                    ON t.Fringe_Id = tcf.Tc_Fringe_Id
                            INNER JOIN
                                CapsPay.Tc_Timecard_Header tch
                                    ON tch.Timecard_Header_Id = tcf.Timecard_Header_Id
                                       AND tch.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Ps_Pay_Sheet       ps
                                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                       AND ps.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Fr_Fringe_Line     frl
                                    ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
                                       AND frl.Is_Info_Only = 0
                            INNER JOIN
                                CapsPay.Fr_Fringe_Type     frt
                                    ON frt.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id
                                       AND frt.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pa_Batch           pb
                                    ON pb.Batch_Id = tch.Batch_Id
                                       AND pb.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cl_Project         proj
                                    ON pb.Project_Id = proj.Project_Id
                            INNER JOIN
                                CapsPay.Cl_Client          cl
                                    ON proj.Client_Id = cl.Client_Id
                            INNER JOIN
                                CapsPay.Pr_Invoice         inv
                                    ON pb.Invoice_Id = inv.Invoice_Id
                                       AND inv.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pr_Invoice_Group   ig
                                    ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                       AND ig.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Aa_Eor
                                    ON ig.Eor_Id = Aa_Eor.Eor_Id
                            LEFT JOIN
                                CapsPay.Hg_Schedule_Occupation
                                    ON Hg_Schedule_Occupation.Schedule_Occupation_Id = tcf.Schedule_Occupation_Id
                            LEFT JOIN
                                CapsPay.Hg_Schedule
                                    ON Hg_Schedule.Schedule_Id = Hg_Schedule_Occupation.Schedule_Id
                            LEFT JOIN
                                CapsPay.Hg_Union_Contract
                                    ON Hg_Union_Contract.Union_Contract_Id = Hg_Schedule.Union_Contract_Id
                            LEFT JOIN
                                CapsPay.Ax_Union_Local
                                    ON Ax_Union_Local.Union_Local_Id = Hg_Union_Contract.Union_Local_Id
                            LEFT JOIN
                                CapsPay.Hg_Contract
                                    ON Hg_Contract.Contract_Id = Hg_Union_Contract.Contract_Id
                            LEFT JOIN
                                CapsPay.Hg_Contract_Type
                                    ON Hg_Contract_Type.Contract_Type_Id = Hg_Contract.Contract_Type_Id
                            LEFT JOIN
                                CapsPay.Ax_Office
                                    ON ig.Invoice_Office_Id = Ax_Office.Office_Id
                            LEFT JOIN
                                CapsPay.Eo_Eor_Employee
                                    ON ps.Eor_Employee_Id = Eo_Eor_Employee.Eor_Employee_Id
                            LEFT JOIN
                                CapsPay.Eo_Eor_Employee_Master
                                    ON Eo_Eor_Employee_Master.Eor_Employee_Master_Id = Eo_Eor_Employee.Eor_Employee_Master_Id
                            LEFT JOIN
                                CapsPay.Eo_Eor_Loan_Out_Corp
                                    ON ps.Eor_Loan_Out_Corp_Id = Eo_Eor_Loan_Out_Corp.Eor_Loan_Out_Corp_Id
                            LEFT JOIN
                                CapsPay.Em_Project_Employee
                                    ON ps.Project_Employee_Id = Em_Project_Employee.Project_Employee_Id
                            LEFT JOIN
                                CapsPay.Em_Employee
                                    ON Em_Employee.Employee_Id = Em_Project_Employee.Employee_Id;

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

