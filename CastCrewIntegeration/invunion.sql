--Invoice
DELETE FROM Dbo.Invunion;

IF OBJECT_ID('tempdb..#zz_invunion') IS NOT NULL
  DROP TABLE #zz_invunion;

SELECT DISTINCT
       inv.invoice_num								AS INVOICE_NUMBER, 
       tcg.union_id									AS UNION_ID,  
       NULL											AS INTERFACE_TO_AP, /*no clue what this field is*/
       NULL											AS POSTED_TO_AP, /*no clue what this field is*/      
       NULL											AS DISPLAY_ON_RPTS, /*no clue what this field is*/  
       NULL											AS SPECIAL_OPTIONS, /*no clue what this field is*/ 
       'caps'										AS ENTRY_LOGIN_NAME, 
       UPPER(format(inv.created_on, 'dd-MMM-yy'))   AS DATE_ENTERED, 
       UPPER(format(inv.created_on, 'hh:mm'))       AS TIME_ENTERED,						
       NULL											AS IN_USE /*no clue what this field is*/
INTO   #zz_invunion
FROM   Capspay.Pr_Invoice inv
JOIN   Capspay.Pa_batch Pb ON Pb.Invoice_id = Inv.Invoice_id
                              AND Pb.Is_deleted = 0
JOIN   Capspay.Tc_timecard_header Tch ON Tch.Batch_id = Pb.Batch_id
                                         AND Tch.Is_deleted = 0
JOIN   Capspay.Tc_timecard_gross Tcg ON Tcg.Timecard_header_id = Tch.Timecard_header_id
                                        AND Tcg.Is_deleted = 0

WHERE  inv.is_deleted = 0 


INSERT INTO invunion
			(
			INVOICE_NUMBER,    
			UNION_ID,         
			INTERFACE_TO_AP,  
			POSTED_TO_AP,      
			DISPLAY_ON_RPTS,   
			SPECIAL_OPTIONS,   
			ENTRY_LOGIN_NAME,  
			DATE_ENTERED,      
			TIME_ENTERED,      
			IN_USE            
			)
SELECT  INVOICE_NUMBER,    
		UNION_ID,         
		INTERFACE_TO_AP,  
		POSTED_TO_AP,      
		DISPLAY_ON_RPTS,   
		SPECIAL_OPTIONS,   
		ENTRY_LOGIN_NAME,  
		DATE_ENTERED,      
		TIME_ENTERED,      
		IN_USE  
FROM #zz_invunion