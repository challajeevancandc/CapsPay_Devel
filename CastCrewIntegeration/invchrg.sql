--Invoice
DELETE FROM dbo.invchrg;

IF Object_id('tempdb..#zz_invchrg') IS NOT NULL
  DROP TABLE #zz_invchrg;

SELECT  DISTINCT inv.Invoice_Num							AS INVOICE_NUMBER, 
				feetype.Fee_Type							AS PAY_CODE,
				feetype.Description						    AS DESCRIPTION , 
				NULL										AS RATE_DESCRIPTION, /*Found all null values in C&C table, no relevant column found in Capspay.*/   
				billfee.Amount							    AS CHARGE_AMOUNT, 
				billfee.Tk1_Val								AS ACCOUNT_NUMBER, 
				NULL										AS SERIES_CODE, /*need to understand what this field is*/ 
				null								        AS LOCATION_CODE,/*Capspay location code is different when comparing with C&C tables*/ 
				NULL										AS SET_CODE, /*no clue what this field is*/
				NULL										AS INSURANCE_CODE, /*Found all null values in C&C table, no relevant column found in Capspay.*/  
				NULL										AS FREE_FIELD_CODE , /*no clue what this field is*/
				NULL										AS FREE_FIELD_CODE2, /*no clue what this field is*/
				NULL										AS FREE_FIELD_CODE3, /*no clue what this field is*/
				NULL										AS FREE_FIELD_CODE4, /*no clue what this field is*/
				NULL										AS FREE_FIELD_CODE5, /*no clue what this field is*/
				NULL										AS FREE_FIELD_CODE6, /*no clue what this field is*/
				NULL										AS FREE_FIELD_CODE7, /*no clue what this field is*/
				NULL										AS FREE_FIELD_CODE8, /*no clue what this field is*/
				NULL										AS EPISODE_ID, /*Found all null values in C&C table, no relevant column found in Capspay.*/  
				NULL										AS DATE_CALCULATED,  /*Found all null values in C&C table, no relevant column found in Capspay.*/  
				NULL										AS SPECIAL_OPTIONS, /*Found all null values in C&C table, no relevant column found in Capspay.*/
				'caps'										AS ENTRY_LOGIN_NAME, 
				Upper(Format(inv.Updated_On, 'dd-MMM-yy'))  AS DATE_ENTERED,       
				Upper(Format(inv.Updated_On, 'hh:mm'))		AS TIME_ENTERED, 
				0 AS IN_USE                  
INTO   #zz_invchrg
FROM CapsPay.Pr_Invoice inv
INNER JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0
INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Batch_Id = pb.Batch_Id AND tch.Is_Deleted=0
INNER JOIN CapsPay.Tc_Timecard_Billing_Fee billfee ON tch.Timecard_Header_Id=billfee.Timecard_Header_Id AND billfee.Is_Deleted=0
INNER JOIN CapsPay.Cf_Fee_Type feetype ON feetype.Fee_Type_Id = billfee.Fee_Type_Id AND feetype.Is_Deleted=0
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


