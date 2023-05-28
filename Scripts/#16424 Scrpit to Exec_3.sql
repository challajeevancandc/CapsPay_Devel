


EXEC CapsPay.usp_sick_time_process @P_Invoice_Group_Ids = '', -- varchar(max)
                                   @P_Rerun_Start_Date = '01-01-2023',  -- varchar(100)
                                   @P_Rerun_End_Date = '05-26-2023',    -- varchar(100)
                                   @P_SSN = ''                -- varchar(20)
