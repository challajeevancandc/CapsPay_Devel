
--update script for Verification dates

UPDATE eelocs
SET eelocs.Verification_Effective_Date = ISNULL(eee.LOI_Received_Date, CAST(eee.Valid_From AS DATE) ),
    eelocs.Verification_Expiry_Date = ISNULL(eee.LOI_Expiry_Date, (DATEADD(YEAR, 1 , CAST(eee.Valid_From AS DATE)))),
    eelocs.Updated_On = GETDATE(),
    eelocs.Updated_By = 10347
-- SELECT   eee.Eor_Loan_Out_Corp_Id, eee.Is_LOI_Received, eee.LOI_Received_Date, eee.LOI_Expiry_Date,eelocs.Updated_On   'State Activation Date'
FROM CapsPay.Eo_Eor_Loan_Out_Corp AS eeloc
    INNER JOIN CapsPay.Eo_Eor_Loan_Out_Corp_State AS eelocs
        ON eelocs.Eor_Loan_Out_Corp_Id = eeloc.Eor_Loan_Out_Corp_Id
           AND eeloc.Is_Deleted = 0
    INNER JOIN CapsPay.Eo_Eor_Employee AS eee
        ON eee.Eor_Loan_Out_Corp_Id = eelocs.Eor_Loan_Out_Corp_Id
           AND eee.Is_Deleted = 0
           AND eelocs.Is_Deleted = 0
WHERE eelocs.Status = 'ACT';
