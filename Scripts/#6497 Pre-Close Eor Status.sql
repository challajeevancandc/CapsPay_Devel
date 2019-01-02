UPDATE CapsPay.Aa_Eor_Status
SET    Eor_Status = 'Pre-Close'
WHERE  Eor_Year = 2018;

--CAPS
INSERT INTO CapsPay.Aa_Eor_Status (   Eor_Id ,
                                      Eor_Year ,
                                      Eor_Status ,
                                      Update_Count ,
                                      Updated_On ,
                                      Updated_By
                                  )
VALUES (   1 ,         -- Eor_Id - tinyint
           2019 ,      -- Eor_Year - varchar(4)
           'Open' ,    -- Eor_Status - varchar(20)
           0 ,         -- Update_Count - int
           GETDATE() , -- Updated_On - datetime
           10347       -- Updated_By - int
       );

--PAI
INSERT INTO CapsPay.Aa_Eor_Status (   Eor_Id ,
                                      Eor_Year ,
                                      Eor_Status ,
                                      Update_Count ,
                                      Updated_On ,
                                      Updated_By
                                  )
VALUES (   3 ,         -- Eor_Id - tinyint
           2019 ,      -- Eor_Year - varchar(4)
           'Open' ,    -- Eor_Status - varchar(20)
           0 ,         -- Update_Count - int
           GETDATE() , -- Updated_On - datetime
           10347       -- Updated_By - int
       );