UPDATE  CapsPay.Rp_Report_Group_Detail
SET     Report_Id = 1023,
        Updated_On = GETDATE()
WHERE   Report_Id = 1025
        AND Is_Deleted = 0;