DELETE FROM dbo.corpres;

INSERT INTO dbo.corpres
        ( TAX_ID_NUMBER,
          STATE,
          STATE_ID_NUMBER,
          VALIDATE_DATE,
          VALIDATE_STATUS,
          SPECIAL_OPTIONS,
          ENTRY_LOGIN_NAME,
          DATE_ENTERED,
          TIME_ENTERED,
          IN_USE
        )
SELECT DISTINCT CONCAT(Substring(eocc.Fed_Id, 0, 3), '-', Substring(eocc.Fed_Id, 3, Len(eocc.Fed_Id))) AS tax_id_number,
       eocs.State                                                                             AS STATE,
       eocs.State_Registration_Id                                                             AS STATE_ID_NUMBER,
       Upper(Format(eocs.Updated_On, 'MM/dd/yyyy'))                                            VALIDATE_DATE,
       'V'                                                                                    VALIDATE_STATUS,
       NULL                                                                                   SPECIAL_OPTIONS,
       'caps'                                                                                 ENTRY_LOGIN_NAME,
       Upper(Format(eocs.Updated_On, 'MM/dd/yyyy'))                                            AS DATE_ENTERED,
       Upper(Format(eocs.Updated_On, 'hh:mm'))                                                AS TIME_ENTERED,
       0                                                                                      AS IN_USE
FROM   Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Loan_Out_Corp_State eocs
       INNER JOIN Caps_Pay_Payroll_Dev_Redesign_Patil.Capspay.Eo_Eor_Loan_Out_Corp eocc ON eocc.Eor_Loan_Out_Corp_Id = eocs.Eor_Loan_Out_Corp_Id
	  INNER JOIN dbo.corp co ON co.TAX_ID_NUMBER  = Concat(Substring(eocc.Fed_Id, 0, 3), '-', Substring(eocc.Fed_Id, 3, Len(eocc.Fed_Id))) 
WHERE  eocs.Status = 'ACT' 

