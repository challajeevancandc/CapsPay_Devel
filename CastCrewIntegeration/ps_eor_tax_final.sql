IF OBJECT_ID('tempdb..#tmp_tch_tax_type_count') IS NOT NULL
    DROP TABLE #tmp_tch_tax_type_count;

IF OBJECT_ID('tempdb..#tmp_tax_amounts') IS NOT NULL
    DROP TABLE #tmp_tax_amounts;

IF OBJECT_ID('tempdb..#tmp_tch_tax_type_count') IS NOT NULL
    DROP TABLE #tmp_tch_tax_type_count;

SELECT  tax.Timecard_Header_Id ,
        tax.Tax_Type_Id ,
        COUNT(*) AS dividedby
INTO    #tmp_tch_tax_type_count
FROM    CapsPay.Ps_Eor_Tax tax
        JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
                                               AND tch.Is_Deleted = 0
        JOIN dbo.timecard_final tcfinal ON tcfinal.timecard_number = tch.Timecard_Header_Id
                                           AND ISNULL(tcfinal.work_state, '') = COALESCE(tax.State,
                                                              tcfinal.work_state,
                                                              '')
WHERE   tch.Batch_Id = 516584
        AND tax.Is_Deleted = 0
GROUP BY tax.Timecard_Header_Id ,
        tax.Tax_Type_Id;

SELECT  tax.Timecard_Header_Id ,
        tcfinal.Occupation_Id ,
        COALESCE(tax.State, tcfinal.work_state, '') AS [state] ,
        tax.Tax_Type_Id ,
        SUM(Amount) AS amount ,
        SUM(tax.Amount_Calculated_On) AS Amount_Calculated_On ,
        SUM(tax.Taxable_Amount) AS Taxable_Amount ,
        MAX(a.dividedby) AS dividedby
INTO    #tmp_tax_amounts
FROM    CapsPay.Ps_Eor_Tax tax
        JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
                                               AND tch.Is_Deleted = 0
        JOIN dbo.timecard_final tcfinal ON tcfinal.timecard_number = tch.Timecard_Header_Id
                                           AND ISNULL(tcfinal.work_state, '') = COALESCE(tax.State,
                                                              tcfinal.work_state,
                                                              '')
        JOIN #tmp_tch_tax_type_count AS a ON a.Timecard_Header_Id = tax.Timecard_Header_Id
                                             AND a.Tax_Type_Id = tax.Tax_Type_Id
WHERE   tch.Batch_Id = 516584
        AND tax.Is_Deleted = 0
GROUP BY tax.Timecard_Header_Id ,
        tcfinal.Occupation_Id ,
        COALESCE(tax.State, tcfinal.work_state, '') ,
        tax.Tax_Type_Id;

		

INSERT INTO [CapsPay].[Ps_Eor_Tax_Final]
SELECT  tax.Timecard_Header_Id ,
        tax.Tax_Type_Id ,
        tax.State_W4_Effective_Date ,
        tax.Is_Employee_Tax ,
        tax.Is_Supplemental_Pay ,
        tax.Is_Pending ,
        tax.Country ,
        ta.[state] ,
        ta.amount / ta.dividedby AS Amount ,
        ta.Amount_Calculated_On / ta.dividedby AS Amount_Calculated_On ,
        ta.Taxable_Amount / ta.dividedby AS Taxable_Amount ,
        tax.Tax_Rate ,
        tax.Geocode ,
        tax.Pay_Year_Month ,
        tax.Orig_Pay_Year_Month ,
        tax.Tax_Type ,
        tax.Is_Deleted ,
        tax.Update_Count ,
        tax.Created_On ,
        tax.Updated_On ,
        tax.Updated_By ,
        tax.Timecard_Header_Void_Id ,
        ta.Occupation_Id
FROM    CapsPay.Ps_Eor_Tax tax
        JOIN #tmp_tax_amounts ta ON tax.Timecard_Header_Id = ta.Timecard_Header_Id
                                    AND tax.Tax_Type_Id = ta.Tax_Type_Id;


