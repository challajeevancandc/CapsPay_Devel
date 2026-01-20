DECLARE @pay_year INT = 2025,
@eor_id INT =1
BEGIN

DROP TABLE IF EXISTS #StateTaxCodes
-- Create temp table
CREATE TABLE #StateTaxCodes (
    StateCode VARCHAR(2),
    TaxCode VARCHAR(50),
    Eor TINYINT
);

DROP TABLE IF EXISTS #states
-- Create a temporary table
CREATE TABLE #states (
    state_code VARCHAR(2)
);

-- Insert the given state codes
INSERT INTO #states (state_code)
VALUES 
    ('GA'), ('HI'), ('LA'), ('MA'), ('MS'),
('MT'),('NC'),('NE'),('NJ'),('NM'),('SC')


IF(@eor_id=1)
BEGIN
-- Insert values
INSERT INTO #StateTaxCodes (StateCode, TaxCode)
VALUES
('AL', 'R007606369'),
('AR', '69660460-WHW'),
('AZ', '27-4217142'),
('CA', '004-4568-4'),
('CO', '01469795'),
('CT', '53876231-000'),
('DC', '3E+11'),
('DE', '1-274217142-001'),
('GA', '3042796-FQ'),
('HI', 'WH-179-496-3456-01'),
('IA', '11204478'),
('ID', '003797763'),
('IL', '27-4217142'),
('IN', '0141049391 001'),
('KS', '036274217142F01'),
('KY', '322025'),
('LA', '7699853001'),
('MA', 'WTH-12041785-003'),
('MD', '14485068'),
('ME', '27-421714200'),
('MI', '27-4217142'),
('MN', '2079843'),
('MO', '21173214'),
('MS', '1213-8981'),
('MT', '6479397002'),
('NC', '600814683'),
('ND', '274217142 01'),
('NE', '21-010989749'),
('NJ', '274-217-142/000'),
('NM', '03-218303-00-8'),
('NY', '274217142'),
('OH', '52-777728'),
('OK', 'WTH1015209802'),
('OR', '01487079-4'),
('PA', '94651493'),
('RI', '27421714200'),
('SC', '25558501-2'),
('UT', '13412922003WTH'),
('VA', '30-274217142F-001'),
('VT', 'WHT10062074'),
('WI', '036-1027352791-02'),
('WV', '2257-4900');


END
ELSE
BEGIN
INSERT INTO #StateTaxCodes (StateCode, TaxCode)
VALUES
('AL', 'R007883442'),
('AR', '72061096-WHW'),
('AZ', '27-4217256'),
('CA', '004-4358-0'),
('CO', '01469797'),
('CT', '53638573-000'),
('DC', '3E+11'),
('DE', '1-274217256-001'),
('GA', '3042597-JR'),
('HI', 'WH-132-693-8112-01'),
('IA', '11204479'),
('ID', '003850297'),
('IL', '27-4217256'),
('IN', '0141049260 001'),
('KS', '036274217256F01'),
('KY', '322024'),
('LA', '5977004001'),
('MA', 'WTH274217256'),
('MD', '14485075'),
('ME', '27-421725600'),
('MI', '27-4217256'),
('MN', '2079406'),
('MO', '21173206'),
('MS', '1210-2812'),
('MT', '6445881002'),
('NC', '600813654'),
('ND', '274217256 01'),
('NE', '010990054'),
('NJ', '274-217-256/000'),
('NM', '03-216258-00-8'),
('NY', '274217256'),
('OH', '52-777456'),
('OK', 'WTH1016310102'),
('OR', '01487317-6'),
('PA', '94651420'),
('RI', '27421725600'),
('SC', '25558496-9'),
('UT', '10010060002WTH'),
('VA', '30-274217256F-001'),
('VT', 'WHT10067164'),
('WI', '036-1027379488-02'),
('WV', '2256-3539');
END

UPDATE #StateTaxCodes SET Eor=@eor_id


SELECT CONCAT('CastCrew_TCAPSState_1099MISC_Data_File',IIF(@eor_id=1,1,2),'_',FORMAT(GETDATE(),'MMddyyyyhhmm')) AS fileName

SELECT UPPER(eor.Corp_Name) Payer_Name1,
       '' Payer_Name2,
       UPPER(CONCAT(eor.Addr_Line_1, ' ', eor.Addr_Line_2)) Payer_Street_Address,
       UPPER(eor.City) Payer_City,
       UPPER(eor.State) Payer_State,
       UPPER(eor.Zip) Payer_Zip,
       '8188486022' Payer_Phone,
       eor.Fed_Id Payer_TIN,
       CONCAT(SUBSTRING(loc.Fed_Id, 1, 2), '-', SUBSTRING(loc.Fed_Id, 3, LEN(loc.Fed_Id))) Recipient_TIN,
       UPPER(loc.Corp_Name) Recipient_Name1,
       UPPER(CONCAT(
                 empm.First_Name,
                 ' ',
                 IIF(ISNULL(empm.Middle_Initial, '') != '', ISNULL(empm.Middle_Initial, ''), ''),
                 IIF(ISNULL(empm.Middle_Initial, '') != '', ' ', ''),
                 empm.Last_Name
             )) Recipient_Name2,
       UPPER(CONCAT(loc.Addr_Line_1, ' ', ISNULL(loc.Addr_Line_2, ''))) Recipient_Street_Address,
       UPPER(loc.City) Recipient_City,
       UPPER(loc.State) Recipient_State,
       UPPER(loc.Zip) Recipient_Zip,
       '' Account_Number,
       '' FATCA,
       '' [2nd_TIN],
       '' Box1_Rents,
       '' Box2_Royalties,
       '' Box3_OtherInc,
       '' Box4_FedIncTax,
       '' Box5_Boat,
       '' Box6_Medical,
       '' Box7_NonEmp,
       '' Box8_SubstPmt,
       '' Box9_Sales,
       '' Box10_Crop,
       '' Box13_Gpara,
       '' Box14_PmtAtty,
       '' Box15A_409ADefer,
       '' Box15B_409AInc,
       SUM(tax.Amount) Box16A_State1Tax,
       '' Box16B_State2Tax,
       CONCAT(loc.State,'/',st.TaxCode) Box17A_State1PayerNum,
       '' Box17B_State2PayerNum,
       SUM(tax.Amount_Calculated_On) Box18A_State1Inc,
       '' Box18B_State2Inc
FROM CapsPay.Aa_Eor eor
    JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc
        ON loc.Eor_Id = eor.Eor_Id
           AND loc.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee emp
        ON emp.Eor_Loan_Out_Corp_Id = loc.Eor_Loan_Out_Corp_Id
           AND emp.Is_Deleted = 0
    JOIN CapsPay.Eo_Eor_Employee_Master empm
        ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
           AND empm.Is_Deleted = 0
    JOIN CapsPay.Ps_Pay_Sheet ps
        ON ps.Eor_Employee_Id = emp.Eor_Employee_Id
           AND ps.Is_Deleted = 0
    JOIN CapsPay.Pr_Invoice_Group ig
        ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
           AND ig.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Header tch
        ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
           AND tch.Is_Deleted = 0
    JOIN CapsPay.Ps_Eor_Tax tax
        ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tax.Is_Deleted = 0
    LEFT JOIN #StateTaxCodes st ON st.Eor=@eor_id
    AND st.StateCode=loc.State
    JOIN #states states ON states.state_code=loc.State
WHERE eor.Is_Deleted = 0
      AND eor.Eor_Id = @eor_id
      AND ps.Pay_Year = @pay_year
      AND ig.Is_Sent_To_Accounting = 1
GROUP BY eor.Corp_Name,
         CONCAT(eor.Addr_Line_1, ' ', eor.Addr_Line_2),
         eor.City,
         eor.State,
         eor.Zip,
         eor.Fed_Id,
         CONCAT(SUBSTRING(loc.Fed_Id, 1, 2), '-', SUBSTRING(loc.Fed_Id, 3, LEN(loc.Fed_Id))),
         loc.Corp_Name,
         CONCAT(
                   empm.First_Name,
                   ' ',
                   IIF(ISNULL(empm.Middle_Initial, '') != '', ISNULL(empm.Middle_Initial, ''), ''),
                   IIF(ISNULL(empm.Middle_Initial, '') != '', ' ', ''),
                   empm.Last_Name
               ),
         CONCAT(loc.Addr_Line_1, ' ', ISNULL(loc.Addr_Line_2, '')),
         loc.City,
         CONCAT(loc.State,'/',st.TaxCode),
         loc.State,
         loc.Zip
         HAVING SUM(tax.Amount)!=0
END


