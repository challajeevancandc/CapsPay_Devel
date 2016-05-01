DROP PROCEDURE [CapsPay].[usp_gtn_get_eor_sui_rate_list];

GO
CREATE PROCEDURE [CapsPay].[usp_gtn_get_eor_sui_rate_list]
    @P_Eor_Id TINYINT,
    @P_Invoice_Group_Id BIGINT,
    @P_Eff_Date DATE
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        DECLARE @V_Eff_Date CHAR(30);

        BEGIN TRY
            IF @P_Eor_Id = 0
                RETURN;

          -- Check for actual pay date for w2 adjustment 
            SELECT  @V_Eff_Date = COALESCE(MAX(sheet1.Pay_date), @P_Eff_Date)
            FROM    Capspay.Ps_Pay_Sheet sheet1
                    INNER JOIN Capspay.Tc_Timecard_Header tch1 ON tch1.pay_sheet_id = sheet1.Pay_sheet_id
                    INNER JOIN ( SELECT MAX(tch.timecard_header_adjusted_from_id) AS Timecard_Header_Adjusted_From_Id
                                 FROM   Capspay.Tc_Timecard_Header tch
                                        INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                              AND sheet.is_deleted = 0
                                 WHERE  sheet.invoice_group_id = @P_Invoice_Group_Id
                               ) cur ON cur.timecard_header_adjusted_from_id = tch1.timecard_header_id
            WHERE   tch1.is_deleted = 0
                    AND sheet1.Is_deleted = 0;

          -- If null and not w2 adjustment, use current pay date
            IF @V_Eff_Date IS NULL
                OR YEAR(@V_Eff_Date) = YEAR(GETDATE())
                SET @V_Eff_Date = @P_Eff_Date;

            SELECT  tax_states.State_Num AS stateNum,
                    tax_states.state_code AS stateCode,
                    eor_sui.rate rate
                     --eor_sui.Is_Include_Other_State_Sui_Wages_In_Ytd AS includeOtherStateSuiWagesInYtd
            FROM    Capspay.Aa_Eor_Sui eor_sui
                    INNER JOIN Capspay.Pr_Tax_States tax_states ON eor_sui.[state] = tax_states.state_code
            WHERE   eor_sui.eor_id = @P_Eor_Id
                    AND eor_sui.[year] = YEAR(@V_Eff_Date)
                    AND eor_sui.effective_date <= @V_Eff_Date
                    AND eor_sui.is_deleted = 0
                    AND eor_sui.eor_sui_id = ( SELECT TOP ( 1 )
                                                        ieor_sui.Eor_Sui_Id
                                               FROM     Capspay.Aa_Eor_Sui ieor_sui
                                               WHERE    ieor_sui.[state] = eor_sui.[state]
                                                        AND ieor_sui.eor_id = eor_sui.eor_id
                                                        AND ieor_sui.[year] = YEAR(@V_Eff_Date)
                                                        AND ieor_sui.is_deleted = 0
                                                        AND ieor_sui.effective_date <= @V_Eff_Date
                                               ORDER BY ieor_sui.effective_date DESC,
                                                        ieor_sui.updated_on DESC
                                             )
            ORDER BY tax_states.state_code,
                    eor_sui.effective_date DESC;
        END TRY

        BEGIN CATCH
            THROW;
        END CATCH;
    END;

GO 
