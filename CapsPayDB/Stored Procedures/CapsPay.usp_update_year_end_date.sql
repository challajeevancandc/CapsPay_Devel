SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
 
CREATE PROCEDURE [CapsPay].[usp_update_year_end_date]
    @P_Invoice_Group_Id BIGINT,
    @P_Return_Code      INT OUTPUT,
    @P_Error_Message    VARCHAR(255) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
 
    DECLARE @V_Previous_Year          INT           = 0;
    DECLARE @V_Eor_Status             VARCHAR(20)   = 'Open';
    DECLARE @V_Eor_W2_Last_Work_Date  DATE          = NULL;
 
    -- Initialize return values
    SET @P_Return_Code   = 0;
    SET @P_Error_Message = '';
 
    BEGIN TRY
        ------------------------------------------------------------------------------------
        -- Determine prior year from existing EOR employee taxes
        ------------------------------------------------------------------------------------
        SELECT
            @V_Previous_Year = MIN(CONVERT(INT, LEFT(CONVERT(CHAR(8), pt.orig_pay_year_month), 4)))
        FROM CapsPay.Ps_Pay_Sheet ps
        JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
        JOIN CapsPay.Ps_Eor_Tax               AS pt ON tch.timecard_header_id = pt.timecard_header_id
        AND pt.Is_Deleted=0
        WHERE ps.invoice_group_id     = @P_Invoice_Group_Id
          AND ps.is_deleted           = 0
          AND pt.orig_pay_year_month IS NOT NULL
          AND pt.is_employee_tax      = 1;
 
        ------------------------------------------------------------------------------------
        -- For CORP employyes who does not have employee taxes and doing adjustment.
        -- Will remove below if block after Jan 31.
        ------------------------------------------------------------------------------------
        IF @V_Previous_Year IS NULL
        BEGIN
            SELECT @V_Previous_Year = YEAR(ps1.pay_date)
            FROM   CapsPay.Ps_Pay_Sheet AS ps1
            INNER JOIN CapsPay.Tc_Timecard_Header AS tch1
                    ON tch1.pay_sheet_id = ps1.pay_sheet_id
            INNER JOIN (
                SELECT MAX(tch.timecard_header_adjusted_from_id) AS timecard_header_adjusted_from_id
                FROM   CapsPay.Tc_Timecard_Header AS tch
                INNER JOIN CapsPay.Ps_Pay_Sheet AS ps
                        ON ps.pay_sheet_id = tch.pay_sheet_id
                       AND ps.is_deleted   = 0
                WHERE  tch.is_deleted     = 0
                  AND  ps.invoice_group_id = @P_Invoice_Group_Id
            ) AS cur ON cur.timecard_header_adjusted_from_id = tch1.timecard_header_id
            WHERE  tch1.is_deleted = 0
              AND  ps1.is_deleted  = 0;
        END;
 
        ------------------------------------------------------------------------------------
        -- Load EOR status & W2 last work date for this invoice group & year
        ------------------------------------------------------------------------------------
        SELECT
            @V_Eor_Status            = CONVERT(VARCHAR(20), st.eor_status),
            @V_Eor_W2_Last_Work_Date = st.W2_Period_Last_Work_Date
        FROM CapsPay.Aa_Eor_Status AS st
        INNER JOIN CapsPay.Pr_Invoice_Group AS ig
                ON ig.eor_id = st.eor_id
        WHERE ig.invoice_group_id = @P_Invoice_Group_Id
          AND st.eor_year         = @V_Previous_Year;
 
        ------------------------------------------------------------------------------------
        -- If EOR year is not Pre-Close/PreClose
        ------------------------------------------------------------------------------------
        IF (
            @V_Eor_Status NOT IN ('Pre-Close', 'PreClose')
        )
        BEGIN
            RETURN;
        END;
 
        ------------------------------------------------------------------------------------
        -- If EOR year is Pre-Close/PreClose, W2 last work date must be set
        ------------------------------------------------------------------------------------
        IF (
            @V_Eor_Status IN ('Pre-Close', 'PreClose')
              AND @V_Eor_W2_Last_Work_Date IS NULL
        )
        BEGIN
            SET @P_Return_Code   = -1;
            SET @P_Error_Message = 'Error: W2 Last Work Date is not setup for '
                                   + CONVERT(VARCHAR(10), @V_Previous_Year);
            RETURN;
        END;
 
        ------------------------------------------------------------------------------------
        -- Apply prior-year reset when EOR status is Pre-Close/PreClose
        ------------------------------------------------------------------------------------
        IF (@V_Eor_Status IN ('Pre-Close','PreClose'))
        BEGIN
            -- Flags on invoice group
            UPDATE CapsPay.Pr_Invoice_Group
            SET    is_prior_year_w2         = 1,
                   is_adjusted_pre_close_w2 = 1,
                   pay_date       = @V_Eor_W2_Last_Work_Date,
                   finalized_date = finalized_date = DATEADD(
                                           DAY,
                                           DATEDIFF(DAY, CAST(GETDATE() AS DATE), @V_Eor_W2_Last_Work_Date),
                                           GETDATE()
                                       )
            WHERE  invoice_group_id         = @P_Invoice_Group_Id;
 
            -- Re-date pay sheet rows to the W2 last work date and prior-year periods
            UPDATE CapsPay.Ps_Pay_Sheet
            SET    pay_date      = @V_Eor_W2_Last_Work_Date,
                   pay_year_month= CONCAT(@V_Previous_Year, MONTH(@V_Eor_W2_Last_Work_Date)),
                   pay_year      = @V_Previous_Year,
                   pay_period_d  = CONCAT(@V_Previous_Year, '365'),
                   pay_period_w  = CONCAT(@V_Previous_Year, '52'),
                   pay_period_bw = CONCAT(@V_Previous_Year, '26'),
                   pay_period_sm = CONCAT(@V_Previous_Year, '24'),
                   pay_period_m  = CONCAT(@V_Previous_Year, MONTH(@V_Eor_W2_Last_Work_Date)),
                   pay_period_q  = CONCAT(@V_Previous_Year, '04'),
                   pay_period_sa = CONCAT(@V_Previous_Year, '02')
            WHERE  invoice_group_id = @P_Invoice_Group_Id;
 
            -- Update employee tax rows’ pay_year_month for this invoice group
            UPDATE tax
            SET    pay_year_month = CONCAT(@V_Previous_Year, MONTH(@V_Eor_W2_Last_Work_Date)) -- yearly W2 adjustment
            FROM   CapsPay.Ps_Eor_Tax AS tax
            INNER JOIN CapsPay.Tc_Timecard_Header AS tch
                    ON tch.timecard_header_id = tax.timecard_header_id AND tch.is_deleted = 0
            INNER JOIN CapsPay.Ps_Pay_Sheet AS ps
                    ON ps.pay_sheet_id = tch.pay_sheet_id
            WHERE  ps.invoice_group_id = @P_Invoice_Group_Id
              AND  ps.is_deleted       = 0
              AND  tax.is_deleted      = 0;
        END;
 
        RETURN;  -- success
    END TRY
    BEGIN CATCH
        SET @P_Return_Code   = -1;
        SET @P_Error_Message = CONCAT(
            'usp_update_year_end_date failed: ',
            ERROR_MESSAGE(), ' (', ERROR_NUMBER(), ') at ', ERROR_PROCEDURE(), ':', ERROR_LINE()
        );
        RETURN;
    END CATCH
END;
GO