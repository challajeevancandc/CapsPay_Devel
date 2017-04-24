SELECT 												
Batch_Id AS BATCH_NUMBER,  									
NULL AS HTG_BATCH_NUMBER,									 /*should we map the same batch number?*/
invc.Invoice_Num AS INVOICE_NUMBER,							 
loc.Country AS WORK_COUNTRY,								 
loc.State AS WORK_STATE,									 
null AS WORK_COUNTY,										 /*No relevant column found in Capspay. No default Value provided. Please provide info.*/
loc.City AS WORK_CITY,										 
'S' AS ON_LOCATION,											 
invg.Pay_Date AS PAY_DATE,      							
YEAR(invg.Pay_Date) AS PAY_YEAR,							 
NULL AS PAY_WEEK,											 /**/
MONTH(invg.Pay_Date) AS PAY_MONTH,							 
NULL AS WEEK_ENDING_DATE,									 /**/
NULL AS SERIES_CODE,										 /**/
NULL AS LOCATION_CODE,										/*Capspay location code is different when comparing with C&C tables*/ 
NULL AS SET_CODE,											 /*No relevant column found in Capspay. No default Value provided. Please provide info.*/
NULL AS INSURANCE_CODE,										/*No relevant column found in Capspay. No default Value provided. Please provide info.*/
NULL AS FREE_FIELD_CODE,									/*No relevant column found in Capspay. No default Value provided. Please provide info.*/
NULL AS FREE_FIELD_CODE2,									/*No relevant column found in Capspay. No default Value provided. Please provide info.*/
NULL AS FREE_FIELD_CODE3,									/*No relevant column found in Capspay. No default Value provided. Please provide info.*/
NULL AS FREE_FIELD_CODE4,									/*No relevant column found in Capspay. No default Value provided. Please provide info.*/
NULL AS FREE_FIELD_CODE5,									/*No relevant column found in Capspay. No default Value provided. Please provide info.*/
NULL AS FREE_FIELD_CODE6,									/*No relevant column found in Capspay. No default Value provided. Please provide info.*/
NULL AS FREE_FIELD_CODE7,									/*No relevant column found in Capspay. No default Value provided. Please provide info.*/
NULL AS FREE_FIELD_CODE8,									/*No relevant column found in Capspay. No default Value provided. Please provide info.*/
NULL AS EPISODE_ID,											/*No relevant column found in Capspay. No default Value provided. Please provide info.*/
NULL AS USAGE_TYPE,											 /*Found all null values in C&C table, no relevant column found in Capspay.*/
NULL AS USAGE_NUMBER,										 /*Found all null values in C&C table, no relevant column found in Capspay.*/
NULL AS DATES_WORKED,										 /*should we concat all work dates?*/
'N' AS ON_PRODUCTION,										
'N' AS PAY_FREQUENCY,										
'N' AS PENSION_ONLY,										
'N' AS USE_RESIDENT,										
'N' AS ON_CAMERA,											
NULL AS EXPECT_TIMECARDS,									 /*need to disscuss about this*/
NULL AS ACCEPT_TIMECARDS,									 /*Found all null values in C&C table, no relevant column found in Capspay.*/
NULL AS SEPARATE_CHECKS ,									 /*Found all null values in C&C table, no relevant column found in Capspay.*/
NULL AS HTG_BATCH_STATUS,									 /**/
CASE WHEN pb.Batch_Status='APPROVED'
THEN 'A'
ELSE 'N' END AS APPROVED,										 
NULL AS APPROVED_BY,										 /**/
NULL AS DATE_APPROVED,										 /**/
NULL AS EMPR_PAYS_PEN,										 /**/
NULL AS ERROR_COUNT  ,										 /**/
NULL AS ERROR_MESSAGE,										 /**/
NULL AS DESCRIPTION  ,										 /**/
pb.Batch_Description AS TC_DESCRIPTION,						 /**/
NULL AS AFM_CONTRACT_ID ,									 /*Found all null values in C&C table, no relevant column found in Capspay.*/
NULL AS WRK_SUB_DIV_TYPE,									 /*No relevant column found in Capspay. No default Value provided. Please provide info.*/
NULL AS WRK_SUB_DIV_CODE,									 /*No relevant column found in Capspay. No default Value provided. Please provide info.*/
NULL AS SPECIAL_OPTIONS ,									 /*No relevant column found in Capspay. No default Value provided. Please provide info.*/
'CAPS' AS ENTRY_LOGIN_NAME,									 
Upper(Format(pb.Created_On, 'dd-MMM-yy')) AS DATE_ENTERED,   
Upper(Format(pb.Created_On, 'hh:mm')) AS TIME_ENTERED,		 
0 AS IN_USE-- NUMBER(11)   									 
FROM CapsPay.Pa_Batch pb 									 
JOIN CapsPay.Pr_Invoice invc ON invc.Invoice_Id = pb.Invoice_Id AND invc.Is_Deleted=0
JOIN CapsPay.Pr_Invoice_Group invg ON invg.Invoice_Group_Id = invc.Invoice_Group_Id AND invg.Is_Deleted=0
JOIN CapsPay.Su_Location loc ON loc.Location_Id = pb.Location_Id AND loc.Is_Deleted=0




