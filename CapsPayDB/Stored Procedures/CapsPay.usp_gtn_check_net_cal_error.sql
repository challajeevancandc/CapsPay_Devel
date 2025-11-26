SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[usp_gtn_check_net_cal_error]
    @P_Invoice_Group_Id BIGINT,
    @P_Eor_id           TINYINT
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        BEGIN TRY
            IF @P_Invoice_Group_Id = 0
                RETURN;

            DROP TABLE IF EXISTS [#tmp_Net_Cal];

            CREATE TABLE [#tmp_Net_Cal]
                (
                    [Idpay_sheet]           BIGINT        NOT NULL,
                    [Is_negative]           BIT,
                    [Order_col1]            TINYINT,
                    [Idinvoice_group]       BIGINT,
                    [Process_center_name]   VARCHAR(45),
                    [Addr_line_1]           VARCHAR(50),
                    [Addr_line_2]           VARCHAR(50),
                    [Addr_city]             VARCHAR(50),
                    [Addr_state]            VARCHAR(20),
                    [Addr_zip]              VARCHAR(20),
                    [Addr_country]          VARCHAR(20),
                    [Phone]                 VARCHAR(20),
                    [Idclient]              INT           NULL,
                    [Am_customer_num]       VARCHAR(20),
                    [Client_name]           VARCHAR(200),
                    [Proj_name]             VARCHAR(200),
                    [Ssn]                   VARCHAR(20),
                    [Ssn_masked]            VARCHAR(20),
                    [Employee_number]       VARCHAR(20),
                    [Payee]                 VARCHAR(200),
                    [Corp_name]             VARCHAR(45),
                    [Fed_id]                VARCHAR(45),
                    [batches]               VARCHAR(200),
                    [Pay_date]              DATE,
                    [invoice_date]          DATE,
                    [Invoice_numbers]       VARCHAR(200),
                    [Check_number]          INT,
                    [Min_work_date]         DATE,
                    [Max_work_date]         DATE,
                    [Union_id]              VARCHAR(100),
                    [Taxable_gross]         DECIMAL(18, 6),
                    [Nontaxable_gross]      DECIMAL(18, 6),
                    [Corp_gross]            DECIMAL(18, 6),
                    [Total_gross]           DECIMAL(18, 6),
                    [Tax_fica]              DECIMAL(18, 6),
                    [Tax_medi]              DECIMAL(18, 6),
                    [Tax_fit]               DECIMAL(18, 6),
                    [Tax_sit]               DECIMAL(18, 6),
                    [Tax_local]             DECIMAL(18, 6),
                    [Tax_other]             DECIMAL(18, 6),
                    [Deduction_amount]      DECIMAL(18, 6),
                    [Check_amount]          DECIMAL(18, 6),
                    [Deposit_amount]        DECIMAL(18, 6),
                    [Calcd_net]             DECIMAL(18, 2),
                    [Is_reissued_from]      SMALLINT,
                    [Is_reissued_to]        SMALLINT,
                    [Payment_type]          VARCHAR(10),
                    [Payment_status]        VARCHAR(10),
                    [Reissued_check_detail] VARCHAR(500),
                    [Aggregate_by_header]   VARCHAR(50),
                    [Aggregate_by]          VARCHAR(50),
                    [Order_by_1]            VARCHAR(50),
                    [Order_by_2]            VARCHAR(50),
                    [Payment_order]         VARCHAR(200),
                    [Username]              VARCHAR(100),
                    [Eor_name]              VARCHAR(45),
                    [Logo_path]             VARCHAR(50),
                    [Is_Paper_Less]         TINYINT,
                    params                  VARCHAR(500)
                );
            INSERT INTO #tmp_Net_Cal
                (
                    Idpay_sheet,
                    Is_negative,
                    Order_col1,
                    Idinvoice_group,
                    Process_center_name,
                    Addr_line_1,
                    Addr_line_2,
                    Addr_city,
                    Addr_state,
                    Addr_zip,
                    Addr_country,
                    Phone,
                    Idclient,
                    Am_customer_num,
                    Client_name,
                    Proj_name,
                    Ssn,
                    Ssn_masked,
                    Employee_number,
                    Payee,
                    Corp_name,
                    Fed_id,
                    batches,
                    Pay_date,
                    invoice_date,
                    Invoice_numbers,
                    Check_number,
                    Min_work_date,
                    Max_work_date,
                    Union_id,
                    Taxable_gross,
                    Nontaxable_gross,
                    Corp_gross,
                    Total_gross,
                    Tax_fica,
                    Tax_medi,
                    Tax_fit,
                    Tax_sit,
                    Tax_local,
                    Tax_other,
                    Deduction_amount,
                    Check_amount,
                    Deposit_amount,
                    Calcd_net,
                    Is_reissued_from,
                    Is_reissued_to,
                    Payment_type,
                    Payment_status,
                    Reissued_check_detail,
                    Aggregate_by_header,
                    Aggregate_by,
                    Order_by_1,
                    Order_by_2,
                    Payment_order,
                    Username,
                    Eor_name,
                    Logo_path,
                    Is_Paper_Less,
                    params
                )
            --*/ for simple check register 2 paramerters are hardcoded in generating reports
            EXEC CapsPay.rp_simple_check_register
                @P_Office = NULL,                               -- tinyint
                @P_Client_Id = NULL,                            -- varchar(max)
                @P_Project_Id = NULL,                           -- varchar(max)
                @P_Invoice_Group_Id_From = @P_Invoice_Group_Id, -- bigint
                @P_Invoice_Group_Id_To = @P_Invoice_Group_Id,   -- bigint
                @P_Invoice_Num_From = NULL,                     -- bigint
                @P_Invoice_Num_To = NULL,                       -- bigint
                @P_Bank_Id = NULL,                              -- varchar(max)
                @P_Ssn_From = NULL,                             -- varchar(10)
                @P_Ssn_To = NULL,                               -- varchar(10)
                @P_Invoice_Date_From = NULL,                    -- date
                @P_Invoice_Date_To = NULL,                      -- date
                @P_Check_Date_From = NULL,                      -- date
                @P_Check_Date_To = NULL,                        -- date
                @P_Aggregate_By = NULL,                         -- varchar(50)
                @P_Is_Show_Adjustment = 1,                      -- bit
                @P_Eor_Id = @P_Eor_id,                          -- tinyint
                @P_User_Id = NULL,                              -- int
                @P_Is_Reissue_Detail = 1;                       -- bit

            DROP TABLE IF EXISTS #tmp_result;
            SELECT
                 Ssn_masked,
                 Payee,
                 SUM(   CASE
                            WHEN (
                                     Check_amount IS NULL
                                     AND Deposit_amount IS NULL
                                 )
                                 OR
                                     (
                                         Payment_status IS NOT NULL
                                         AND Payment_status = 'V'
                                         AND
                                             (
                                                 (Check_amount < 0)
                                                 OR (Deposit_amount < 0)
                                             )
                                     )
                                THEN
                                0
                            WHEN Payment_status = 'V'
                                THEN
                                CASE
                                    WHEN Payment_type = 'C'
                                        THEN
                                        Check_amount
                                        - (COALESCE(Total_gross, 0)
                                           - (COALESCE(Tax_fica, 0) + COALESCE(Tax_medi, 0) + COALESCE(Tax_fit, 0)
                                              + COALESCE(Tax_sit, 0) + COALESCE(Tax_local, 0) + COALESCE(Tax_other, 0)
                                              + COALESCE(Deduction_amount, 0)
                                             )
                                          )
                                    ELSE
                                        Deposit_amount
                                        - (COALESCE(Total_gross, 0)
                                           - (COALESCE(Tax_fica, 0) + COALESCE(Tax_medi, 0) + COALESCE(Tax_fit, 0)
                                              + COALESCE(Tax_sit, 0) + COALESCE(Tax_local, 0) + COALESCE(Tax_other, 0)
                                              + COALESCE(Deduction_amount, 0)
                                             )
                                          )
                                END
                            ELSE
                        (COALESCE(Check_amount, 0) + COALESCE(Deposit_amount, 0))
                        - (COALESCE(Total_gross, 0)
                           - (COALESCE(Tax_fica, 0) + COALESCE(Tax_medi, 0) + COALESCE(Tax_fit, 0)
                              + COALESCE(Tax_sit, 0) + COALESCE(Tax_local, 0) + COALESCE(Tax_other, 0)
                              + COALESCE(Deduction_amount, 0)
                             )
                          )
                        END
                    ) AS calculated_value
            INTO #tmp_result
            FROM
                 #tmp_Net_Cal
            GROUP BY
                 Ssn_masked,
                 Payee;

            IF EXISTS
                (
                    SELECT
                        1
                    FROM
                        #tmp_result
                    WHERE
                        ISNULL(calculated_value, 0.00) != 0.00
                )
                BEGIN


                    SELECT
                        ISNULL(CONCAT(
                                         'Check printing is not allowed, Invoice contains a Net Calculation Error for ',
                                         Ssn_masked, ' ', Payee, CONVERT(DECIMAL(18, 2), calculated_value),
                                         '  Please resolve before proceeding.'
                                     ),' '
                              ) AS Msg
                    FROM
                        #tmp_result
                    WHERE
                        ISNULL(calculated_value, 0.00) != 0.00
                    UNION ALL
                    SELECT DISTINCT
                           CONCAT(
                                     'calculated Net does not match total of Net on check(s). Total difference of : ',
                                     SUM(CASE
                                             -- Logic for subTotal10 (Total Check/Deposit Amount)
                                             WHEN t1.Payment_status = 'V'
                                                 THEN
                                                 CASE
                                                     WHEN t1.Check_amount < 0
                                                          OR t1.Deposit_amount < 0
                                                         THEN
                                                         0
                                                     WHEN t1.Payment_type = 'C'
                                                         THEN
                                                         t1.Check_amount
                                                     ELSE
                                                         t1.Deposit_amount
                                                 END
                                             ELSE
                                                 ISNULL(t1.Check_amount, 0) + ISNULL(t1.Deposit_amount, 0)
                                         END
                                        ) -- This is V{subTotal10}
                                     - (SUM(ISNULL(t1.Total_gross, 0)) -- This is V{subTotal12}
                                        - (SUM(ISNULL(t1.Tax_medi, 0)) + SUM(ISNULL(t1.Tax_fit, 0))
                                           + SUM(ISNULL(t1.Tax_sit, 0)) + SUM(ISNULL(t1.Tax_local, 0))
                                           + SUM(ISNULL(t1.Tax_other, 0)) + SUM(ISNULL(t1.Deduction_amount, 0))
                                           + SUM(ISNULL(t1.Tax_fica, 0))
                                          ) -- Sum of V{subTotal4}..V{subTotal9} + V{subTotal3}
                                       )
                                 ) AS Msg
                    FROM
                           #tmp_Net_Cal t1;
                END;
            ELSE
                BEGIN
                    SELECT
                        '' AS msg;

                END;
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
