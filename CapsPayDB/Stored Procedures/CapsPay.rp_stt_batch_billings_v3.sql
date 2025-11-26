SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;

GO
CREATE PROCEDURE [CapsPay].[rp_stt_batch_billings_v3]
    @P_Eor_Id              TINYINT,
    @P_Invoice_Number_From BIGINT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        BEGIN TRY

            DROP TABLE IF EXISTS #tmp_batch_billing_key;
            CREATE TABLE #tmp_batch_billing_key
                (
                    batch_billing_key BIGINT
                );

            CREATE NONCLUSTERED INDEX Ix_tmp_batch_billing_key_batch_billing_key
                ON #tmp_batch_billing_key (batch_billing_key);

            INSERT INTO #tmp_batch_billing_key
                (
                    batch_billing_key
                )
                        SELECT
                                Batch_Billing_Id
                        FROM
                                CapsPay.Pr_Invoice       inv
                            INNER JOIN
                                CapsPay.Pr_Invoice_Group invg
                                    ON inv.Invoice_Group_Id = invg.Invoice_Group_Id
                                       AND invg.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pa_Batch         pb
                                    ON pb.Invoice_Id = inv.Invoice_Id
                                       AND inv.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pa_Batch_Billing billing
                                    ON pb.Batch_Id = billing.Batch_Id
                                       AND pb.Is_Deleted = 0
                                       AND billing.Is_Deleted = 0
                        WHERE
                                invg.Eor_Id = @P_Eor_Id
                                AND inv.Invoice_Num = @P_Invoice_Number_From;


            INSERT INTO #stt_batch_billings
                (
                    idbatch_billing,
                    idinvoice_group,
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
                    idfee_type,
                    fee_type,
                    fee_description,
                    idoverhead_type,
                    work_date,
                    billing_description,
                    amount,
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
                                Pa_Batch_Billing.Batch_Billing_Id,
                                Pr_Invoice_Group.Invoice_Group_Id,
                                Pa_Batch.Batch_Id,
                                Pr_Invoice.Invoice_Id,
                                Pr_Invoice.Invoice_Num,
                                Pr_Invoice_Group.Pay_Date           AS invoice_date,
                                TRIM(Pa_Batch_Billing.Tk1_Val),
                                TRIM(Pa_Batch_Billing.Tk2_Val),
                                TRIM(Pa_Batch_Billing.Tk3_Val),
                                TRIM(Pa_Batch_Billing.Tk4_Val),
                                TRIM(Pa_Batch_Billing.Tk5_Val),
                                TRIM(Pa_Batch_Billing.Tk6_Val),
                                TRIM(Pa_Batch_Billing.Tk7_Val),
                                TRIM(Pa_Batch_Billing.Tk8_Val),
                                TRIM(Pa_Batch_Billing.Tk9_Val),
                                TRIM(Pa_Batch_Billing.Tk10_Val),
                                Pa_Batch_Billing.Fee_Type_Id,
                                TRIM(Cf_Fee_Type.Fee_Type),
                                TRIM(Cf_Fee_Type.Description)       AS fee_description,
                                Cf_Fee_Type.Overhead_Type_Id        AS overhead_type_id,
                                Pa_Batch.Work_Start_Date            AS work_date,
                                TRIM(Pa_Batch_Billing.Description)  AS billing_description,
                                Pa_Batch_Billing.Amount             AS amount,
                                Pr_Invoice_Group.Eor_Id,
                                TRIM(Aa_Eor.Corp_Code)              AS eor_corp_code,
                                TRIM(Aa_Eor.Corp_Name)              AS eor_corp_name,
                                Pr_Invoice_Group.Office_Id,
                                TRIM(Ax_Office.Process_Center_Name),
                                TRIM(Ax_Office.Process_Center_Name) AS office_process_center_name,
                                TRIM(Ax_Office.Addr_Line_1)         AS office_addr_line_1,
                                TRIM(Ax_Office.Addr_Line_2)         AS office_addr_line_2,
                                TRIM(Ax_Office.Addr_City)           AS office_addr_city,
                                TRIM(Ax_Office.Addr_State)          AS office_addr_state,
                                TRIM(Ax_Office.Addr_Zip)            AS office_addr_zip,
                                TRIM(Ax_Office.Addr_Country)        AS office_addr_country,
                                TRIM(Ax_Office.Phone)               AS office_phone,
                                Pr_Invoice_Group.Client_Id,
                                TRIM(Cl_Client.Client_Name),
                                Pr_Invoice_Group.Project_Id,
                                TRIM(Cl_Project.Proj_Name),
                                TRIM(Cl_Project.Job_Number),
                                Pa_Batch.Client_Prod_Job_Num_Id,
                                Pr_Invoice_Group.Is_Checks_Printed,
                                Pr_Invoice_Group.Is_Sent_To_Accounting
                        FROM
                                #tmp_batch_billing_key
                            INNER JOIN
                                CapsPay.Pa_Batch_Billing
                                    ON batch_billing_key = batch_billing_key
                                       AND Pa_Batch_Billing.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pa_Batch
                                    ON Pa_Batch.Batch_Id = Pa_Batch_Billing.Batch_Id
                                       AND Pa_Batch.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pr_Invoice
                                    ON Pa_Batch.Invoice_Id = Pr_Invoice.Invoice_Id
                                       AND Pr_Invoice.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Pr_Invoice_Group
                                    ON Pr_Invoice.Invoice_Group_Id = Pr_Invoice_Group.Invoice_Group_Id
                                       AND Pr_Invoice_Group.Is_Deleted = 0
                            INNER JOIN
                                CapsPay.Cf_Fee_Type
                                    ON Pa_Batch_Billing.Fee_Type_Id = Cf_Fee_Type.Fee_Type_Id
                            INNER JOIN
                                CapsPay.Aa_Eor
                                    ON Aa_Eor.Eor_Id = Pr_Invoice_Group.Eor_Id
                            INNER JOIN
                                CapsPay.Ax_Office
                                    ON Ax_Office.Office_Id = Pr_Invoice_Group.Invoice_Office_Id
                            INNER JOIN
                                CapsPay.Cl_Project
                                    ON Pa_Batch.Project_Id = Cl_Project.Project_Id
                            INNER JOIN
                                CapsPay.Cl_Client
                                    ON Cl_Project.Client_Id = Cl_Client.Client_Id;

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



