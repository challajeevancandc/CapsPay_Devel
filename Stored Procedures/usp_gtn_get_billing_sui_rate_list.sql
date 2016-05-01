DROP PROCEDURE [CapsPay].[usp_gtn_get_billing_sui_rate_list];

GO

CREATE PROCEDURE [CapsPay].[usp_gtn_get_billing_sui_rate_list]
    @P_Eor_Id TINYINT,
    @P_Client_Id INT,
    @P_Invoice_Group_Id BIGINT,
    @P_Eff_Date DATE
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        DECLARE @V_Eff_Date DATE;

        BEGIN TRY
            IF @P_Eor_Id IS NULL
                OR @P_Client_Id IS NULL
                RETURN;

          -- Check for actual pay date for w2 adjustment 
            SELECT  @V_Eff_Date = COALESCE(MAX(sheet1.pay_date), @P_Eff_Date)
            FROM    Capspay.Ps_Pay_Sheet sheet1
                    INNER JOIN Capspay.Tc_Timecard_Header tch1 ON tch1.pay_sheet_id = sheet1.pay_sheet_id
                    INNER JOIN ( SELECT MAX(tch.timecard_header_adjusted_from_id) AS Timecard_Header_Adjusted_From_Id
                                 FROM   Capspay.Tc_Timecard_Header tch
                                        INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = tch.pay_sheet_id
                                                              AND sheet.is_deleted = 0
                                 WHERE  sheet.invoice_group_id = @P_Invoice_Group_Id
                                        AND tch.is_deleted = 0
                               ) cur ON cur.timecard_header_adjusted_from_id = tch1.timecard_header_id
            WHERE   tch1.is_deleted = 0
                    AND sheet1.is_deleted = 0;

          -- If null and not w2 adjustment, use current pay date
            IF @V_Eff_Date IS NULL
                OR YEAR(@V_Eff_Date) = YEAR(GETDATE())
                SET @V_Eff_Date = @P_Eff_Date;

            SELECT  st.state_code AS stateCode,
                    st.state_num AS stateNum,
                    COALESCE(stsui.rate, defsui.rate, 0) AS rate
                          --COALESCE(stsui.is_include_other_state_sui_wages_in_ytd, defsui.is_include_other_state_sui_wages_in_ytd) AS includeOtherStateSuiWagesInYtd
            FROM    Capspay.Pr_Tax_States st
                    LEFT OUTER JOIN Capspay.Cl_Client_Sui defsui ON defsui.[state] = st.state_code
                                                              AND defsui.[year] = YEAR(@V_Eff_Date)
                                                              AND defsui.eor_id = @P_Eor_Id
                                                              AND defsui.client_id IS NULL
                                                              AND defsui.is_deleted = 0
                    LEFT OUTER JOIN Capspay.Cl_Client_Sui stsui ON stsui.[state] = st.state_code
                                                              AND stsui.[year] = YEAR(@V_Eff_Date)
                                                              AND stsui.eor_id = @P_Eor_Id
                                                              AND stsui.client_id = @P_Client_Id
                                                              AND stsui.is_deleted = 0
                    INNER JOIN ( SELECT COALESCE(stsui2.[state],
                                                 defsui2.[state], '') AS [state],
                                        MAX(COALESCE(stsui2.effective_date,
                                                     defsui2.effective_date,
                                                     '2000-01-01')) AS effective_date
                                 FROM   Capspay.Cl_Client_Sui defsui2
                                        LEFT OUTER JOIN Capspay.Cl_Client_Sui stsui2 ON defsui2.[state] = stsui2.[state]
                                                              AND stsui2.[year] = YEAR(@V_Eff_Date)
                                                              AND stsui2.eor_id = @P_Eor_Id
                                                              AND stsui2.client_id = @P_Client_Id
                                                              AND stsui2.effective_date <= @V_Eff_Date
                                                              AND stsui2.is_deleted = 0
                                 WHERE  defsui2.[year] = YEAR(@V_Eff_Date)
                                        AND defsui2.eor_id = @P_Eor_Id
                                        AND defsui2.client_id IS NULL
                                        AND defsui2.effective_date <= @V_Eff_Date
                                        AND defsui2.is_deleted = 0
                                 GROUP BY COALESCE(stsui2.[state],
                                                   defsui2.[state], ''),
                                        COALESCE(stsui2.client_id,
                                                 defsui2.client_id, -1)
                               ) xx ON xx.[state] = st.[state_code]
                                       AND COALESCE(stsui.effective_date,
                                                    defsui.effective_date,
                                                    '2000-01-01') = xx.effective_date
            WHERE   COALESCE(stsui.year, defsui.year) = YEAR(@V_Eff_Date)
                    AND COALESCE(stsui.effective_date, defsui.effective_date,
                                 '2099-12-31') <= @V_Eff_Date
                    AND ( COALESCE(stsui.rate, defsui.rate, 0) > 0.00
                          OR st.state_code = 'GU'
                        )
            ORDER BY st.state_num;
        END TRY

        BEGIN CATCH
            THROW;
        END CATCH;
    END;

GO 
