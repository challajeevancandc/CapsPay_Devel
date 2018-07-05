INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping (   State ,
                                                        City ,
                                                        County ,
                                                        zip_from ,
                                                        zip_to ,
                                                        effective_date
                                                    )
VALUES (   'CA' ,      -- State - varchar(50)
           'SAN FRANCISCO' ,      -- City - varchar(100)
           '' ,      -- County - varchar(100)
           '94016' ,      -- zip_from - varchar(10)
           '94016' ,      -- zip_to - varchar(10)
           '2015-07-01' -- effective_date - date
       )