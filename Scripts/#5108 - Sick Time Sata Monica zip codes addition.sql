INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (   State ,
                                                        City ,
                                                        County ,
                                                        zip_from ,
                                                        zip_to ,
                                                        effective_date
                                                    )
VALUES (   'CA' ,      -- State - varchar(50)
           'SANTA MONICA' ,      -- City - varchar(100)
           '' ,      -- County - varchar(100)
           '90401' ,      -- zip_from - varchar(10)
           '90401' ,      -- zip_to - varchar(10)
           '2017-01-01' -- effective_date - date
       )

INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (   State ,
                                                        City ,
                                                        County ,
                                                        zip_from ,
                                                        zip_to ,
                                                        effective_date
                                                    )
VALUES (   'CA' ,      -- State - varchar(50)
           'SANTA MONICA' ,      -- City - varchar(100)
           '' ,      -- County - varchar(100)
           '90403' ,      -- zip_from - varchar(10)
           '90405' ,      -- zip_to - varchar(10)
           '2017-01-01' -- effective_date - date
       )

UPDATE CapsPay.Sick_Time_City_Zip_Code_Mapping
SET City='SANTA MONICA',effective_date='2017-01-01'
WHERE '90402' BETWEEN zip_from AND zip_to