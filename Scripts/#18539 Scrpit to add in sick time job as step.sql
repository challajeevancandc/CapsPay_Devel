declare @startDate Date=FORMAT(GETDATE() - 8, 'yyyy-MM-dd'),
@toDate Date= FORMAT(GETDATE()+1 ,'yyyy-MM-dd')


 

EXEC [CapsPay].[usp_sick_time_process_chicago] @P_Invoice_Group_Ids = NULL ,
                                       @P_Rerun_Start_Date = @startDate ,
                                       @P_Rerun_End_Date = @toDate ,
                                       @P_SSN = NULL;