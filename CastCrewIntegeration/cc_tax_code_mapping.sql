CREATE TABLE cc_tax_code_mapping
  (
     id          INT IDENTITY (1, 1),
     description VARCHAR(200),     
     cc_tax_code VARCHAR(10)
  );


INSERT INTO dbo.cc_tax_code_mapping VALUES('Employer FICA Tax', 'USSSE');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Federal Unemployment Tax', 'USFUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Employer Medicare Tax', 'USMCE');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Aurora - Employer OPT', 'AUROPTER');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Denver - Employer OPT', 'DVCWTE');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Lane Transit Tax', 'ORLANETX');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Massachusetts Employer Medical Assistance Contrib.', 'MASUI2');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Nevada MBT General Business', 'NVBUS');
INSERT INTO dbo.cc_tax_code_mapping VALUES('New York MCTMT Employer Payroll Tax', 'NYMCTMT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Newark Employer Payroll Tax', 'NEWCITY');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Oregon Workers Compensation - Employer', 'ORWBFER');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Pittsburgh Payroll Tax', 'PITCWTER');
INSERT INTO dbo.cc_tax_code_mapping VALUES('San Francisco Health Care', 'SFHLTH');
INSERT INTO dbo.cc_tax_code_mapping VALUES('San Francisco Payroll Expense', 'SFCITYTX');
INSERT INTO dbo.cc_tax_code_mapping VALUES('St Louis Payroll Expense', 'SLTAXE');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Trimet Excise Tax', 'TRIMET');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Wilsonville Transit Tax', 'WILTRNTX');
INSERT INTO dbo.cc_tax_code_mapping VALUES('New Jersey Employer SDI', 'NJSDI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('New York Employer SDI', 'NYSDIER');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Washington Industrial Insurance - Employer', 'WASUI2');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Alabama State Unemployment Tax', 'ALSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Alaska State Unemployment Tax', 'AKSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Arizona State Unemployment Tax', 'AZSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Arkansas State Unemployment Tax', 'ARSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('California State Unemployment Tax', 'CASUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Colorado State Unemployment Tax', 'COSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Connecticut State Unemployment Tax', 'CTSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Delaware State Unemployment Tax', 'DESUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('District of Columbia State Unemployment Tax', 'DCSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Florida State Unemployment Tax', 'FLSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Georgia State Unemployment Tax', 'GASUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Hawaii Employer TDI', 'HITDI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Hawaii State Unemployment Tax', 'HISUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Idaho State Unemployment Tax', 'IDSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Illinois State Unemployment Tax', 'ILSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Indiana State Unemployment Tax', 'INSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Iowa State Unemployment Tax', 'IASUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Kansas State Unemployment Tax', 'KSSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Kentucky State Unemployment Tax', 'KYSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Louisiana Social Charge', 'LASOCIAL');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Louisiana State Unemployment Tax', 'LASUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Maine State Unemployment Tax', 'MESUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Maryland State Unemployment Tax', 'MDSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Massachusetts State Unemployment Tax', 'MASUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Michigan State Unemployment Tax', 'MISUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Minnesota State Unemployment Tax', 'MNSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Mississippi State Unemployment Tax', 'MSSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Missouri State Unemployment Tax', 'MOSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Montana State Unemployment Tax', 'MTSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Nebraska State Unemployment Tax', 'NESUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Nevada Bond Contribution', 'NVSUIINT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Nevada State Unemployment Tax', 'NVSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('New Hampshire State Unemployment Tax', 'NHSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('New Jersey Employer Catastrophic Illness', 'NJCATILL');
INSERT INTO dbo.cc_tax_code_mapping VALUES('New Jersey State Unemployment Tax', 'NJSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('New Mexico State Unemployment Tax', 'NMSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('New York Assessment Tax', 'NYSUIINT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('New York State Unemployment Tax', 'NYSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('North Carolina State Unemployment Tax', 'NCSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Ohio State Unemployment Tax', 'OHSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Oklahoma State Unemployment Tax', 'OKSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Oregon State Unemployment Tax', 'ORSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Pennsylvania State Unemployment Tax', 'PASUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Rhode Island State Unemployment Tax', 'RISUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('South Carolina State Unemployment Tax', 'SCSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Tennessee State Unemployment Tax', 'TNSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Texas State Unemployment Tax', 'TXSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Utah State Unemployment Tax', 'UTSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Vermont State Unemployment Tax', 'VTSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Virginia State Unemployment Tax', 'VASUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Washington State Unemployment Tax', 'WASUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('West Virginia State Unemployment Tax', 'WVSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Wisconsin State Unemployment Tax', 'WISUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Wyoming State Unemployment Tax', 'WYSUI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Canadian FWT', 'CAFEDTAX');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Federal Income Tax', 'USFWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('FICA', 'USSS');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Medicare', 'USMC');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Medicare 2', 'USMCA');
INSERT INTO dbo.cc_tax_code_mapping VALUES('CA Non Res Corp Tax', 'CASWTC');
INSERT INTO dbo.cc_tax_code_mapping VALUES('CT Corp Tax', 'CTSWTNR');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Georgia Corp Tax', 'GALOBWH');
INSERT INTO dbo.cc_tax_code_mapping VALUES('MA Corp Tax', 'MACWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('MI Non Res Corp Tax', 'MILOTAX');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Mississippi Corp Tax', 'MSCWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('NC Non Res Corp Tax', 'NCSWTNR');
INSERT INTO dbo.cc_tax_code_mapping VALUES('New Mexico Corp Tax', 'NMBWH');
INSERT INTO dbo.cc_tax_code_mapping VALUES('PR Non Res Corp Tax', 'PRTAX');
INSERT INTO dbo.cc_tax_code_mapping VALUES('SC Non Res Corp Tax', 'SCBWH');
INSERT INTO dbo.cc_tax_code_mapping VALUES('California SDI', 'CASDI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Hawaii SDI', 'HISDIEE');
INSERT INTO dbo.cc_tax_code_mapping VALUES('New Jersey SDI', 'NJOST');
INSERT INTO dbo.cc_tax_code_mapping VALUES('New York SDI', 'NYOST');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Rhode Island SDI', 'RIOST');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Alaska SUI', 'AKOST');
INSERT INTO dbo.cc_tax_code_mapping VALUES('New Jersey Family Leave Insurance', 'NJFLI');
INSERT INTO dbo.cc_tax_code_mapping VALUES('New Jersey SUI', 'NJSUIEE');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Pennsylvania SUI', 'PAOST');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Alabama State Tax', 'ALSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Alaska State Tax', 'AKSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Arizona State Tax', 'AZSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Arkansas State Tax', 'ARSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('California State Tax', 'CASWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Colorado State Tax', 'COSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Connecticut State Tax', 'CTSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Delaware State Tax', 'DESWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('District of Columbia Tax', 'DCSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Florida State Tax', 'FLSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Georgia State Tax', 'GASWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Hawaii State Tax', 'HISWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Idaho State Tax', 'IDSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Illinois State Tax', 'ILSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Indiana State Tax', 'INSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Iowa State Tax', 'IASWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Kansas State Tax', 'KSSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Kentucky State Tax', 'KYSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Louisiana State Tax', 'LASWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Maine State Tax', 'MESWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Maryland State Tax', 'MDSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Massachusetts State Tax', 'MASWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Michigan State Tax', 'MISWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Minnesota State Tax', 'MNSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Mississippi State Tax', 'MSSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Missouri State Tax', 'MOSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Montana State Tax', 'MTSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Nebraska State Tax', 'NESWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Nevada State Tax', 'NVSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('New Hampshire State Tax', 'NHSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('New Jersey State Tax', 'NJSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('New Mexico State Tax', 'NMSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('New Mexico Workers Compensation', 'NMWCFEE');
INSERT INTO dbo.cc_tax_code_mapping VALUES('New York State Tax', 'NYSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('North Carolina State Tax', 'NCSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('North Dakota State Tax', 'NDSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Ohio State Tax', 'OHSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Oklahoma State Tax', 'OKSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Oregon State Tax', 'ORSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Oregon Workers Compensation', 'ORWBFE');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Pennsylvania State Tax', 'PASWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Rhode Island State Tax', 'RISWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('South Carolina State Tax', 'SCSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('South Dakota State Tax', 'SDSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Tennessee State Tax', 'TNSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Texas State Tax', 'TXSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Utah State Tax', 'UTSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Vermont State Tax', 'VTSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Virginia State Tax', 'VASWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Washington State Tax', 'WASWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('West Virginia State Tax', 'WVSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Wisconsin State Tax', 'WISWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Wyoming State Tax', 'WYSWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Pittsburgh Non Resident Sports Facility Usage Fee', 'PTNRSFUF');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Akron City Tax', 'AKRCWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Aurora City Tax', 'AUOHTAX');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Canton City Tax', 'CANCWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Cincinnati City Tax', 'CINCWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Cleveland City Tax', 'CLECWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Columbus City Tax', 'COLCWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Dayton City Tax', 'DAYCWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Denver City Tax', 'DVCWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Detroit City Tax', 'DTCWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Fayette County - OLF', 'FCOLF');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Fayette County - OLTS', 'FCOLTS');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Grand Rapids City Tax', 'GRMICWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Kansas City City Tax', 'KCCWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Louisville / Jefferson County - OLF', 'LVMOLF');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Louisville / Jefferson County - OLTS', 'LVMOLTS');
INSERT INTO dbo.cc_tax_code_mapping VALUES('New York City Tax', 'NYCWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Philadelphia City Tax', 'PHICWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Pittsburgh - LST', 'PITEMST');
INSERT INTO dbo.cc_tax_code_mapping VALUES('St Louis City Tax', 'SLTAX');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Toledo City Tax', 'TOLCWT');
INSERT INTO dbo.cc_tax_code_mapping VALUES('Westerville City Tax', 'WESCWT');




UPDATE CapsPay.Pr_Tax_Type
SET psd_code = '480202', psd_rate = '0.0100'
WHERE Tax_Type_Id = 8321; -- Bethlehem, City of - EIT - Bethlehem Area S D (481002)

UPDATE CapsPay.Pr_Tax_Type
SET psd_code = '700102', psd_rate = '0.0300'
WHERE Tax_Type_Id = 6468; -- Pittsburgh


UPDATE CapsPay.Pr_Tax_Type
SET psd_code = '220401', psd_rate = '0.0200'
WHERE Tax_Type_Id = 7400; -- Harrisburg


UPDATE CapsPay.Pr_Tax_Type
SET psd_code = '361702', psd_rate = '0.0115'
WHERE Tax_Type_Id = 7841; -- Lititz

UPDATE CapsPay.Pr_Tax_Type
SET psd_code = '460101', psd_rate = '0.0100'
WHERE Tax_Type_Id = 8234; -- Abington, Township of - EIT - Abington S D (460302)


UPDATE CapsPay.Pr_Tax_Type
SET psd_code = '650105', psd_rate = '0.0100'
WHERE Tax_Type_Id = 6864; -- Bristol, Township of - EIT - Bristol Township S D (091352)

UPDATE CapsPay.Pr_Tax_Type
SET psd_code = '220401', psd_rate = '0.0200'
WHERE Tax_Type_Id = 6865; -- Buckingham, Township of - EIT - Central Bucks S D (092102)

UPDATE CapsPay.Pr_Tax_Type
SET psd_code = '220401', psd_rate = '0.0200'
WHERE Tax_Type_Id = 7437; -- Chester, City of - EIT - Chester-Upland S D (231232)

UPDATE CapsPay.Pr_Tax_Type
SET psd_code = '711204', psd_rate = '0.0100'
WHERE Tax_Type_Id = 8891; -- Derry, Township of - EIT - Derry Area S D (651603)

UPDATE CapsPay.Pr_Tax_Type
SET psd_code = '650105', psd_rate = '0.0100'
WHERE Tax_Type_Id = 7801; -- Dunmore, Borough of - EIT - Dunmore S D (352203)


UPDATE CapsPay.Pr_Tax_Type
SET psd_code = '220401', psd_rate = '0.0200'
WHERE Tax_Type_Id = 6870; -- Haycock, Township of - EIT - Quakertown Comm S D (098403)

-- TODO
UPDATE CapsPay.Pr_Tax_Type
SET psd_code = '220401', psd_rate = '0.011'
WHERE Tax_Type_Id = 7840; -- Lancaster, City of - EIT - Lancaster S D (364002)

UPDATE CapsPay.Pr_Tax_Type
SET psd_code = '220401', psd_rate = '0.0200'
WHERE Tax_Type_Id = 6455; -- Lincoln, Borough of - EIT - South Allegheny S D (028653)

UPDATE CapsPay.Pr_Tax_Type
SET psd_code = '220401', psd_rate = '0.0200'
WHERE Tax_Type_Id = 6909; -- Middlesex, Township of - EIT - Mars Area S D (105003)


--  TODO
UPDATE CapsPay.Pr_Tax_Type
SET psd_code = '650105', psd_rate = '0.0100'
WHERE Tax_Type_Id = 8840; -- Rostraver, Township of - EIT - Belle Vernon Area S D (650603)

UPDATE CapsPay.Pr_Tax_Type
SET psd_code = '220401', psd_rate = '0.0200'
WHERE Tax_Type_Id = 8832; -- Salem, Township of - EIT - Western Wayne S D (648903)

UPDATE CapsPay.Pr_Tax_Type
SET psd_code = '711204', psd_rate = '0.0100'
WHERE Tax_Type_Id = 6529; -- Shaler, Township of - EIT - Shaler Area S D (028302)


UPDATE CapsPay.Pr_Tax_Type
SET psd_code = '650105', psd_rate = '0.0100'
WHERE Tax_Type_Id = 8192; -- Stroudsburg, Borough of - EIT - Stroudsburg Area S D (456003)

UPDATE CapsPay.Pr_Tax_Type
SET psd_code = '220401', psd_rate = '0.0200'
WHERE Tax_Type_Id = 7968; -- Upper Macungie, Township of - EIT - Parkland S D (395103)

UPDATE CapsPay.Pr_Tax_Type
SET psd_code = '090603', psd_rate = '0.0100'
WHERE Tax_Type_Id = 6888; -- Upper Southampton, Township of - EIT - Centennial S D (092002)