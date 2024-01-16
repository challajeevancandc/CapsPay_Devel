BEGIN TRY	
    BEGIN TRAN temp;
UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '01-000-0000-SIT-000'
WHERE stateabbrev = 'AL'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '05-000-0000-SIT-000'
WHERE stateabbrev = 'AR'


UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '60-000-0000-SIT-000'
WHERE stateabbrev = 'AS'


UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '04-000-0000-SIT-000'
WHERE stateabbrev = 'AZ'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '06-000-0000-SIT-000'
WHERE stateabbrev = 'CA'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '08-000-0000-SIT-000'
WHERE stateabbrev = 'CO' AND id IN (13,14,269,274)

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '08-000-0000-ER_SUTA-000'
WHERE stateabbrev = 'CO' AND id = 142


UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '11-000-0000-SIT-000'
WHERE stateabbrev = 'DC' 

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '10-000-0000-SIT-000'
WHERE stateabbrev = 'DE' AND id IN (19,20)--AIP

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '00-000-0000-FIT-000'
WHERE stateabbrev = 'FED' --AIP

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '13-000-0000-SIT-000'
WHERE stateabbrev = 'GA' --AIP
AND id IN (21,22,24,25,294)


UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '66-000-0000-SIT-000'
WHERE stateabbrev = 'GU' --AIP'GU'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '15-000-0000-SIT-000'
WHERE stateabbrev = 'HI' --AIP'HI'
AND id IN (28,29)

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '19-000-0000-SIT-000'
WHERE stateabbrev = 'IA' --AIP'IA'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '16-000-0000-SIT-000'
WHERE stateabbrev = 'ID' --AIP'ID'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '17-000-0000-SIT-000'
WHERE stateabbrev = 'IL' --AIP'IL'
AND id IN (34,35)

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '18-000-0000-SIT-000'
WHERE stateabbrev = 'IN' --AIP'IN'
AND id IN (36,38)

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '20-000-0000-SIT-000'
WHERE stateabbrev = 'KS'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '21-000-0000-SIT-000'
WHERE stateabbrev = 'KY' --AIP'KY'
AND id = 42

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '22-000-0000-SIT-000'
WHERE stateabbrev = 'LA' --AIP'LA'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '25-000-0000-SIT-000'
WHERE stateabbrev = 'MA' --AIP'MA'
AND id IN (46,47,48,49,50)

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '24-000-0000-SIT-000'
WHERE stateabbrev = 'MD' --AIP'MD'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '23-000-0000-SIT-000'
WHERE stateabbrev = 'ME' --AIP'ME'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '26-000-0000-SIT-000'
WHERE stateabbrev = 'MI' --AIP'MI' --IMP
AND id IN (59,141)

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '27-000-0000-SIT-000'
WHERE stateabbrev = 'MN'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '29-000-0000-SIT-000'
WHERE stateabbrev = 'MO' --AIP'MI' --IMP
AND id IN (62,64,279,292)

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '69-000-0000-SIT-000'
WHERE stateabbrev = 'MP' 

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '28-000-0000-SIT-000'
WHERE stateabbrev = 'MS'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '30-000-0000-SIT-000'
WHERE stateabbrev = 'MT' 
AND id IN (69,70)

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '37-000-0000-SIT-000'
WHERE stateabbrev = 'NC' 

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '38-000-0000-SIT-000'
WHERE stateabbrev = 'ND'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '31-000-0000-SIT-000'
WHERE stateabbrev = 'NE'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '34-000-0000-SIT-000'
WHERE stateabbrev = 'NJ'
AND id IN (78,79,80,238,299)

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '35-000-0000-SIT-000'
WHERE stateabbrev = 'NM'
AND id IN (81,82,275,278,290,301)

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '36-000-0000-SIT-000'
WHERE stateabbrev = 'NY'
AND id IN (85,88)

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '36-000-975772-CITY-000'
WHERE stateabbrev = 'NY'
AND id IN (83,84,89)

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '39-000-0000-SIT-000'
WHERE stateabbrev = 'OH'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '40-000-0000-SIT-000'
WHERE stateabbrev = 'OK'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '41-000-0000-SIT-000'
WHERE stateabbrev = 'OR'
AND id IN (84,95)

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '41-000-1120527-ER_CSPT-000'
WHERE stateabbrev = 'OR'
AND id IN (295,297,298)

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '41-000-1120527-CSPT-000'
WHERE stateabbrev = 'OR'
AND id =296
 
 UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '42-001-1214758-EIT-013753'
WHERE stateabbrev = 'PA'
AND id =300---many changes

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '72-000-0000-SIT-000'
WHERE stateabbrev = 'PR'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '44-000-0000-SIT-000'
WHERE stateabbrev = 'RI'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '45-000-0000-SIT-000'
WHERE stateabbrev = 'SC'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '49-000-0000-SIT-000'
WHERE stateabbrev = 'UT'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '51-000-0000-SIT-000'
WHERE stateabbrev = 'VA'

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '78-000-0000-SIT-000'
WHERE stateabbrev = 'VI'


UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '50-000-0000-SIT-000'
WHERE stateabbrev = 'VT'
AND id IN (3114,115,116,283)

UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '55-000-0000-SIT-000'
WHERE stateabbrev = 'WI'
AND id IN (127,128)
 
UPDATE CapsPay.Symmetry_Taxes_State_Parms
SET uTaxID = '54-000-0000-SIT-000'
WHERE stateabbrev = 'WV'

    COMMIT TRAN temp;
END TRY
BEGIN CATCH
    ROLLBACK TRAN temp;
    THROW;
END CATCH;

 
 --'WA','WY' no match found
--NV,TX is not present

--stateabbrev = 
--'CAN_AB',
--'CAN_BC',
--'CAN_FED',
--'CAN_MB',
--'CAN_NB',
--'CAN_NL',
--'CAN_NS',
--'CAN_NT',
--'CAN_NU',
--'CAN_ON',
--'CAN_PE',
--'CAN_QC',
--'CAN_SK',
--'CAN_YT'-- doesnot exisit in table

