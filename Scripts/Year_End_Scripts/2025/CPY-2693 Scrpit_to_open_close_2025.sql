UPDATE st SET st.Eor_Status='Closed',st.Updated_On=GETDATE(),st.Updated_By=53042
FROM CapsPay.Aa_Eor_Status st
WHERE Eor_Year=2025
 
INSERT INTO CapsPay.Aa_Eor_Status
    (
        Eor_Id,
        Eor_Year,
        Eor_Status,
        Update_Count,
        Updated_On,
        Updated_By,
        W2_Period_Last_Work_Date
    )
SELECT Eor_Id,
        2026 Eor_Year,
        'Open' AS Eor_Status,
        0 AS Update_Count,
        GETDATE() AS Updated_On,
        53042 Updated_By,
        '2026-12-31' AS W2_Period_Last_Work_Date
FROM CapsPay.Aa_Eor_Status
WHERE Eor_Year=2025



