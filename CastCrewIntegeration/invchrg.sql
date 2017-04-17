--Invoice
DELETE FROM dbo.invchrg;

IF Object_id('tempdb..#zz_invchrg') IS NOT NULL
  DROP TABLE #zz_invchrg;

SELECT DISTINCT inv.Invoice_Num								AS INVOICE_NUMBER, 
				'POSTAGE'									AS PAY_CODE,
				pb.Batch_Description						AS DESCRIPTION , 
				NULL										AS RATE_DESCRIPTION, /*need to understand what this field is*/ 
				inv.invoice_balance							AS CHARGE_AMOUNT, 
				NULL										AS ACCOUNT_NUMBER, /*need to understand what this field is*/ 
				NULL										AS SERIES_CODE, 
				loc.Loc_Code								AS LOCATION_CODE,
				NULL										AS SET_CODE, /*no clue what this field is*/
				NULL										AS INSURANCE_CODE, /*no clue what this field is*/
				NULL										AS FREE_FIELD_CODE , /*no clue what this field is*/
				NULL										AS FREE_FIELD_CODE2, /*no clue what this field is*/
				NULL										AS FREE_FIELD_CODE3, /*no clue what this field is*/
				NULL										AS FREE_FIELD_CODE4, /*no clue what this field is*/
				NULL										AS FREE_FIELD_CODE5, /*no clue what this field is*/
				NULL										AS FREE_FIELD_CODE6, /*no clue what this field is*/
				NULL										AS FREE_FIELD_CODE7, /*no clue what this field is*/
				NULL										AS FREE_FIELD_CODE8, /*no clue what this field is*/
				NULL										AS EPISODE_ID, /*no clue what this field is*/
				NULL										AS DATE_CALCULATED, /*no clue what this field is*/    
				NULL										AS SPECIAL_OPTIONS, /*no clue what this field is*/ 
				'caps'										AS ENTRY_LOGIN_NAME, /*no clue what this field is*/ 
				Upper(Format(inv.Updated_On, 'dd-MMM-yy'))  AS DATE_ENTERED,       
				Upper(Format(inv.Updated_On, 'hh:mm'))		AS TIME_ENTERED, 
				0 AS IN_USE                  
INTO   #zz_invchrg
FROM CapsPay.Pr_Invoice inv
INNER JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0
INNER JOIN CapsPay.Su_Location loc ON loc.Location_Id = pb.Location_Id AND loc.Is_Deleted=0
WHERE inv.Is_Deleted=0

INSERT INTO dbo.invchrg
			(
			INVOICE_NUMBER,        
			PAY_CODE,              
			DESCRIPTION,          
			RATE_DESCRIPTION,     
			CHARGE_AMOUNT,         
			ACCOUNT_NUMBER,        
			SERIES_CODE,           
			LOCATION_CODE,         
			SET_CODE,              
			INSURANCE_CODE,        
			FREE_FIELD_CODE,       
			FREE_FIELD_CODE2,      
			FREE_FIELD_CODE3,      
			FREE_FIELD_CODE4,      
			FREE_FIELD_CODE5,      
			FREE_FIELD_CODE6,      
			FREE_FIELD_CODE7,      
			FREE_FIELD_CODE8,      
			EPISODE_ID,            
			DATE_CALCULATED,       
			SPECIAL_OPTIONS,       
			ENTRY_LOGIN_NAME,      
			DATE_ENTERED,          
			TIME_ENTERED,          
			IN_USE                
			)
SELECT INVOICE_NUMBER,        
	   PAY_CODE,              
	   DESCRIPTION,          
	   RATE_DESCRIPTION,     
	   CHARGE_AMOUNT,         
	   ACCOUNT_NUMBER,        
	   SERIES_CODE,           
	   LOCATION_CODE,         
	   SET_CODE,              
	   INSURANCE_CODE,        
	   FREE_FIELD_CODE,       
	   FREE_FIELD_CODE2,      
	   FREE_FIELD_CODE3,      
	   FREE_FIELD_CODE4,      
	   FREE_FIELD_CODE5,      
	   FREE_FIELD_CODE6,      
	   FREE_FIELD_CODE7,      
	   FREE_FIELD_CODE8,      
	   EPISODE_ID,            
	   DATE_CALCULATED,       
	   SPECIAL_OPTIONS,       
	   ENTRY_LOGIN_NAME,      
	   DATE_ENTERED,          
	   TIME_ENTERED,          
	   IN_USE     
FROM   #zz_invchrg;


